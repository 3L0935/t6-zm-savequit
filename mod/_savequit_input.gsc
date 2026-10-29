// Input mapping for the Saved Games panel: the single place where a physical
// button becomes a panel event.
//
// PROVEN on PC stock scripts: usebuttonpressed, fragbuttonpressed,
// actionslotonebuttonpressed, actionslotthreebuttonpressed and the
// "press, then wait while still held" debounce used by _zm_devgui.gsc.
// NOT PROVEN: that these four actions are the d-pad/left stick on the Android
// port, and any keyboard-specific primitive. No directional or axis builtin is
// registered, so this fixed table is the whole mapping. Replace bindings() when
// research/entry-input.md (task b8406a41) proves the real directional input;
// the panel model and the offline tests do not change.

delay() { return 8; }
rate() { return 3; }

bindings()
{
    out = [];
    add(out, "actionslotone", "up", "UP");
    add(out, "actionslotthree", "down", "DOWN");
    add(out, "use", "confirm", "USE");
    add(out, "frag", "back", "FRAG");
    return out;
}

add(out, button, event, label)
{
    row = spawnstruct();
    row.button = button;
    row.event = event;
    row.label = label;
    out[out.size] = row;
}

state(rows)
{
    s = spawnstruct();
    s.held = [];
    s.next = [];
    for (i = 0; i < rows.size; i++)
    {
        s.held[i] = 0;
        s.next[i] = 0;
    }
    return s;
}

// down is parallel to bindings() (1 while the button is held). tick is a frame
// counter, not a clock: it keeps repeating when the game clock is paused.
step(rows, down, s, tick)
{
    events = [];
    for (i = 0; i < rows.size; i++)
    {
        if (!down[i])
        {
            s.held[i] = 0;
            continue;
        }
        if (!s.held[i])
        {
            s.held[i] = 1;
            s.next[i] = tick + delay();
            events[events.size] = rows[i].event;
            continue;
        }
        if (repeats(rows[i].event) && tick >= s.next[i])
        {
            s.next[i] = tick + rate();
            events[events.size] = rows[i].event;
        }
    }
    return events;
}

repeats(event) { return event == "up" || event == "down"; }
