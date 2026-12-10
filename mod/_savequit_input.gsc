// Input mapping for the Saved Games panel: the single place where a physical
// button becomes a panel event.
//
// The panel is drawn by GSC and driven by button bits, because the T6 builtin
// surface has nothing else (research/input-and-quit.md §A.1.1-§A.1.5, measured
// on both builds: 2,069 inventory rows per build, identical id sets, and no
// name containing dpad, axis, stick, thumb, mouse or input):
//   - `buttonpressed` (0x83) is hard-wired to 0 — guest 0xa15b3c is
//     `mov w1,#0; mov w0,#0; bl Scr_AddInt; ret`, PC 0x857ff0 is the same
//     `push 0; push 0; call Scr_AddInt; ret`;
//   - `getnormalizedmovement`, `getnormalizedcameramovement` and
//     `getcontrollertype` are the shared stub (guest 0x3941cc `nop; ret`, PC
//     0xa30d90 `ret`);
//   - the 16 real reads (`usebuttonpressed`, `attackbuttonpressed`,
//     `adsbuttonpressed`, `meleebuttonpressed`, `fragbuttonpressed`,
//     `throwbuttonpressed`, `secondaryoffhandbuttonpressed`,
//     `inventorybuttonpressed`, `sprintbuttonpressed`, `stancebuttonpressed`,
//     `jumpbuttonpressed`, `changeseatbuttonpressed`,
//     `actionslotone..fourbuttonpressed`) each test one or more bits of the
//     current AND previous button word and return one bool — e.g. `use`
//     (guest 0xa1bef4) OR-s `client+0x0c & 0x00200000`,
//     `*(client+0x56b4) & 0x10000000`, `*(client+0x569c) & 0x10000000`,
//     `*(client+0x56b4) & 0x04000000`, `*(client+0x569c) & 0x04000000`.
//     One bit per physical action, sampled per server frame, and the OR with the
//     previous word means a press stays true for at least two frames.
//
// Grounded part: on PC, E3 (research/input-and-quit.md) proved that `use`
// (+activate/E), `melee` (Q) and `ads` (right mouse) produce press and release
// edges while a hudelem panel is on screen, including inside `freezecontrols(1)`;
// the panel there kept drawing with the held row highlighted.
//
// NOT PROVEN, and therefore not claimed: which physical control each name is on
// the Android port (no port run exists — E3 Android is still blocked,
// notes/STATUS.md), whether `attack` and `frag` are reachable from a keyboard or
// a pad at all, and whether those two ever report an edge. The mapping below is
// a design decision over the proven surface, not a measurement. A proven
// mapping replaces bindings() and nothing else: the model, the HUD, the footer
// labels and the offline tests do not change, and hud_lint fails if a bound name
// stops being one of the 16 real reads or reaches for a dead/stub builtin.
//
// The debounce is "press, then wait while still held" as in _zm_devgui.gsc, but
// it is driven by a frame counter, not by game time, so it keeps working when
// the game clock is paused.

delay() { return 8; }
rate() { return 3; }

bindings()
{
    out = spawnstruct();
    out.rows = [];
    // Five buttons for the four panel events: aim and fire walk the list, use
    // and melee both confirm (one for a pad, one for a keyboard), frag goes
    // back. Which physical button lands on which event is provisional — only
    // `use`, `melee` and `aim` have an observed press (E3, PC). A held button
    // is suppressed until released (state/step), so entering a map with a
    // trigger down does not scroll by itself.
    add(out, "aim", "up", "AIM");
    add(out, "attack", "down", "FIRE");
    add(out, "use", "confirm", "USE");
    add(out, "frag", "back", "FRAG");
    add(out, "melee", "confirm", "MELEE");
    return out.rows;
}

add(out, button, event, label)
{
    row = spawnstruct();
    row.button = button;
    row.event = event;
    row.label = label;
    out.rows[out.rows.size] = row;
}

// down is optional and parallel to rows: the buttons already held when the
// panel opened. Without it a held "use" would confirm on the very first poll,
// which reads as the game acting on its own; such a button is marked held and
// suppressed until it is released, so only a released-to-pressed transition
// produces an event.
state(rows, down)
{
    s = spawnstruct();
    s.held = [];
    s.next = [];
    for (i = 0; i < rows.size; i++)
    {
        s.held[i] = 0;
        s.next[i] = 0;
        if (isdefined(down) && isdefined(down[i]) && down[i])
        {
            s.held[i] = 1;
            s.next[i] = -1;
        }
    }
    return s;
}

// down is parallel to bindings() (1 while the button is held). tick is a frame
// counter, not a clock: it keeps repeating when the game clock is paused.
// next < 0 means "held at open": no event until the button is released.
step(rows, down, s, tick)
{
    events = [];
    for (i = 0; i < rows.size; i++)
    {
        if (!down[i])
        {
            s.held[i] = 0;
            s.next[i] = 0;
            continue;
        }
        if (!s.held[i])
        {
            s.held[i] = 1;
            s.next[i] = tick + delay();
            events[events.size] = rows[i].event;
            continue;
        }
        if (s.next[i] < 0) continue;
        if (repeats(rows[i].event) && tick >= s.next[i])
        {
            s.next[i] = tick + rate();
            events[events.size] = rows[i].event;
        }
    }
    return events;
}

repeats(event) { return event == "up" || event == "down"; }
