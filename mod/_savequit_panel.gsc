#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_input;

// Pure view model for the Saved Games panel: selection, window, texts.
// No HUD, no engine call, no IO: the offline harness runs this file as is.
//
// Two surfaces share it: a scrolling list (pause menu) and a short choice
// (the three intents asked at map start). Same model, same renderer, only the
// row source and the visible count differ.

visible() { return 7; }

model(rows, mode)
{
    m = spawnstruct();
    m.rows = rows;
    m.mode = mode;
    m.cursor = 0;
    m.top = 0;
    m.message = "";
    m.visible = visible();
    if (mode == "choice" && rows.size < m.visible) m.visible = rows.size;
    if (m.visible < 1) m.visible = 1;
    follow(m);
    return m;
}

// The index can change while the panel is open (invalid row, map removed).
replace(m, rows)
{
    m.rows = rows;
    if (!rows.size) m.cursor = 0;
    else if (m.cursor >= rows.size) m.cursor = rows.size - 1;
    follow(m);
}

set_message(m, text) { m.message = text; }

move(m, delta)
{
    if (!m.rows.size) return;
    m.cursor += delta;
    while (m.cursor < 0) m.cursor += m.rows.size;
    while (m.cursor >= m.rows.size) m.cursor -= m.rows.size;
    follow(m);
}

follow(m)
{
    if (m.cursor < m.top) m.top = m.cursor;
    if (m.cursor >= m.top + m.visible) m.top = m.cursor - m.visible + 1;
    limit = m.rows.size - m.visible;
    if (limit < 0) limit = 0;
    if (m.top > limit) m.top = limit;
    if (m.top < 0) m.top = 0;
}

// Returns "", "confirm" or "back". Movement is applied here, so the HUD only
// has to redraw; a failed confirm is decided by the caller which alone may
// recheck the persisted generation.
action(m, event)
{
    if (event == "up") { move(m, -1); return ""; }
    if (event == "down") { move(m, 1); return ""; }
    if (event == "confirm")
    {
        if (!m.rows.size) return "";
        return "confirm";
    }
    if (event == "back") return "back";
    return "";
}

selected(m)
{
    if (!m.rows.size) return undefined;
    return m.rows[m.cursor];
}

position(m, index) { return index - m.top; }

title(m)
{
    if (m.mode == "choice") return "START GAME";
    return "SAVED GAMES";
}

columns(m)
{
    out = [];
    if (m.mode == "choice")
    {
        out[0] = "";
        out[1] = "";
        out[2] = "";
        return out;
    }
    out[0] = "MAP";
    out[1] = "ROUND";
    out[2] = "DATE";
    return out;
}

// One visible cell. position is the on-screen row (0..visible-1).
cell(m, position, column)
{
    index = m.top + position;
    if (index < 0 || index >= m.rows.size) return "";
    row = m.rows[index];
    selected_here = index == m.cursor;
    if (m.mode == "choice")
    {
        if (column != 0) return "";
        if (selected_here) return ">  " + row.label;
        return "   " + row.label;
    }
    if (column == 0)
    {
        if (selected_here) return ">  " + row.map;
        return "   " + row.map;
    }
    if (column == 1) return "ROUND " + row.round;
    if (column == 2) return date(row.timestamp);
    return "";
}

scroll(m)
{
    if (m.mode == "choice" || m.rows.size <= m.visible) return "";
    last = m.top + m.visible;
    if (last > m.rows.size) last = m.rows.size;
    return "" + (m.top + 1) + "-" + last + " / " + m.rows.size;
}

empty_text(m)
{
    if (m.mode == "choice") return "";
    if (m.rows.size) return "";
    return "NO SAVED GAMES";
}

// Footer prompts come from the binding table, never from a second copy.
prompts()
{
    b = scripts\zm\_savequit_input::bindings();
    out = [];
    out[0] = label(b, "up") + " / " + label(b, "down") + "    MOVE";
    out[1] = label(b, "confirm") + "    SELECT        " + label(b, "back") + "    BACK";
    return out;
}

label(bindings, event)
{
    for (i = 0; i < bindings.size; i++) if (bindings[i].event == event) return bindings[i].label;
    return "?";
}

// Epoch seconds to "YYYY-MM-DD HH:MM", UTC. The timestamp source is still a
// schema TODO (see _savequit_schema.gsc); 0 means the capture has no clock and
// renders as "--" instead of pretending to be 1970.
date(seconds)
{
    if (seconds <= 0) return "--";
    days = idiv(seconds, 86400);
    rest = seconds - days * 86400;
    hour = idiv(rest, 3600);
    minute = idiv(rest - hour * 3600, 60);
    z = days + 719468;
    era = idiv(z, 146097);
    doe = z - era * 146097;
    yoe = idiv(doe - idiv(doe, 1460) + idiv(doe, 36524) - idiv(doe, 146096), 365);
    year = yoe + era * 400;
    doy = doe - (365 * yoe + idiv(yoe, 4) - idiv(yoe, 100));
    mp = idiv(5 * doy + 2, 153);
    day = doy - idiv(153 * mp + 2, 5) + 1;
    month = mp + 3;
    if (mp >= 10) month = mp - 9;
    if (month <= 2) year++;
    return "" + year + "-" + pad2(month) + "-" + pad2(day) + " " + pad2(hour) + ":" + pad2(minute);
}

idiv(a, b) { return int(a / b); }

pad2(n)
{
    if (n < 10) return "0" + n;
    return "" + n;
}
