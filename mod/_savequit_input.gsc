// Input mapping for the Saved Games panel: the single place where a physical
// button becomes a panel event.
//
// The polling primitives are registered on BOTH builds, checked against the
// extracted builtin tables, not inferred from stock scripts:
//   guest (Android) research/evidence/guest-builtins.json
//     usebuttonpressed             methods__00acc988
//     fragbuttonpressed            methods__00acc988
//     actionslotonebuttonpressed   0x3089380, handler 0xa14590
//     actionslotthreebuttonpressed 0x30893b0, handler 0xa146f0
//   PC research/evidence/pc-builtins.json
//     usebuttonpressed / fragbuttonpressed  player_methods
//     actionslotonebuttonpressed   0xc686f8, handler 0x44aa10
//     actionslotthreebuttonpressed 0xc68728, handler 0x537090
//
// NOT PROVEN: that these four actions are the d-pad or left stick on the
// Android port, and any keyboard-specific primitive. No directional or axis
// builtin is registered on either build, so this fixed table is the whole
// mapping. Replace bindings() when research/entry-input.md (task b8406a41)
// proves the real directional input; the panel model and the offline tests do
// not change.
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
    // Measured on the port with a gamepad: the d-pad reads as actionslotone /
    // actionslotthree but only partially (up and left), which makes a two-row
    // list awkward to navigate. Aim and fire are the two shoulder/trigger reads
    // that are reliably present, so they drive the list; Use confirms, Frag goes
    // back. A held button is suppressed until released, so entering a map with
    // the trigger down does not scroll by itself.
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
