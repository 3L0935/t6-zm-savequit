#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_input;
#include scripts\zm\_savequit_labels;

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
    // Optional banner supplied by the provider ("TRANZIT - ROUND 7"). Empty
    // keeps the generic caption, so the model stays usable without a caller.
    m.header = "";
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

with_warning(rows)
{
    if (!isdefined(level.sq_restore_warning) || !level.sq_restore_warning.size) return rows;
    copy = [];
    for (i = 0; i < rows.size; i++) copy[i] = rows[i];
    row = spawnstruct(); row.key = "sq_warnings"; row.label = "VIEW WARNINGS";
    copy[copy.size] = row;
    return copy;
}

// Keep the lifecycle refusal visible even after a cursor movement.
diagnostic(m, error)
{
    if (isdefined(error) && error.size) return error;
    if (isdefined(level.sq_restore_warning) && level.sq_restore_warning.size)
    {
        // Both surfaces carry the VIEW WARNINGS row (with_warning), so the
        // caption must name that action, never a list that may not exist.
        if (m.mode == "choice" || level.sq_restore_warning.size > 60) return "Restore warnings: see VIEW WARNINGS";
        return level.sq_restore_warning;
    }
    return m.message;
}

// A callback may close this panel, or open a new one on the same player. The
// think loop owns one session token, so it must re-check both facts before it
// handles the next event of the same frame: otherwise it would act on a panel
// it no longer owns (or on the model of the panel that just replaced it).
live(open, token, current)
{
    if (!open) return 0;
    return token == current;
}

// The think loop stops without the panel being closed when the player dies.
// The caller froze its controls and expects on_close to give them back, so the
// final cleanup must know whether the panel was already closed by a confirm, a
// back or a replacing panel (then the caller already ran) or is still open
// (then restore_back fires). Session identity keeps a replacing panel's HUD out
// of the old loop's hands.
restore_back(was_open, token, current)
{
    if (!was_open) return 0;
    return token == current;
}

// The HUD pool is fixed at open, so an empty string must also drop its alpha:
// a text element left visible keeps the previous frame's caption painted. The
// same rule applies to the empty-list caption, the message and the scroll label.
opacity(text)
{
    if (!isdefined(text)) return 0;
    if (text.size) return 1;
    return 0;
}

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

title(m)
{
    if (m.mode == "warnings") return "RESTORE WARNINGS";
    if (m.mode == "choice")
    {
        if (isdefined(m.header) && m.header.size) return m.header;
        return "START GAME";
    }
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
//
// The map column is truncated to MAP_WIDTH characters: modded map keys are in
// scope and _savequit_store::map_valid accepts up to 64, so a long key would
// run through the ROUND and DATE columns. ASCII "..." rather than an ellipsis
// glyph, which is not proven present in the game font.
cell(m, position, column)
{
    index = m.top + position;
    if (index < 0 || index >= m.rows.size) return "";
    row = m.rows[index];
    selected_here = index == m.cursor;
    if (m.mode == "list" && isdefined(row.key) && row.key == "sq_warnings")
    {
        if (column != 0) return "";
        if (selected_here) return ">  " + row.label;
        return "   " + row.label;
    }
    if (m.mode == "warnings")
    {
        if (column != 0) return "";
        return row.label;
    }
    if (m.mode == "choice")
    {
        if (column != 0) return "";
        if (selected_here) return ">  " + row.label;
        return "   " + row.label;
    }
    if (column == 0)
    {
        if (selected_here) return ">  " + map_text(row);
        return "   " + map_text(row);
    }
    if (column == 1) return "ROUND " + row.round;
    if (column == 2) return date(row.timestamp);
    return "";
}

map_width() { return 16; }

// The MAP column names the save from its stored identity (the same function the
// choice header uses), never the raw slot key. A long fallback asset is still
// cut to the column width.
map_text(row)
{
    text = scripts\zm\_savequit_labels::map_label(row.key, row.map);
    if (text.size <= map_width()) return text;
    return getsubstr(text, 0, map_width() - 3) + "...";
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

// One composed text per save. The index admits committed rows only.
line(m, position)
{
    text = cell(m, position, 0);
    if (text != "" && m.mode == "list" && isdefined(m.rows[m.top + position].key) && m.rows[m.top + position].key == "sq_warnings") return text;
    if (m.mode == "choice" || m.mode == "warnings" || text == "") return text;
    return text + " | " + cell(m, position, 1) + " | " + cell(m, position, 2) + " | SAVED";
}

status(m)
{
    text = scroll(m);
    if (m.mode == "warnings") return text;
    notice = diagnostic(m, level.sq_error);
    if (notice != "")
    {
        if (text != "") text = text + "\n";
        return text + notice;
    }
    if (text != "") return text;
    return empty_text(m);
}

// The choice caption and prompts occupy separate HUD elements. List mode
// reserves two lines for pagination and a diagnostic.
footer(m)
{
    if (m.mode == "choice")
    {
        return bounded(status(m), 60, 1);
    }
    return bounded(status(m), 60, 2);
}

// Bound every rendered line without cutting its beginning. The estimate is
// eight HUD units per glyph; the device probe must still measure real widths.
bounded(text, width, maxlines)
{
    out = "";
    column = 0;
    lines = 1;
    for (i = 0; i < text.size; i++)
    {
        c = getsubstr(text, i, i + 1);
        if (c == "\n")
        {
            if (lines >= maxlines) break;
            out = out + c;
            lines++;
            column = 0;
        }
        else if (column < width)
        {
            out = out + c;
            column++;
        }
    }
    return out;
}

// Boundary notice is separate from panel selection and never takes controls.
// `delay` is how long the success notice waits before showing: the save phase
// banner owns the screen until the write/flush stalls are over.
// `reason` (optional) is the named capture refusal's sentence, appended to the
// failure line on the same line (research/prison-afterlife.md §6, Q2).
confirmation(ok, round, now, delay, reason)
{
    if (!isdefined(delay)) delay = 1000;
    m = spawnstruct();
    m.ok = ok;
    m.starts = now;
    if (ok) m.starts = now + delay;
    m.expires = m.starts + 2500;
    m.text = not_saved_text(round, reason);
    if (ok) m.text = "ROUND " + round + " SAVED";
    return m;
}

not_saved_text(round, reason)
{
    text = "ROUND " + round + " NOT SAVED";
    if (isdefined(reason) && reason.size) text = text + ": " + reason;
    return text;
}

confirmation_live(m, now)
{
    if (!isdefined(m)) return 0;
    return now >= m.starts && now < m.expires;
}

// Split without discarding any character, including long unbroken identifiers.
warning_rows(text)
{
    rows = [];
    start = 0;
    for (i = 0; i <= text.size; i++)
    {
        if (i < text.size && getsubstr(text, i, i + 1) != "\n" && i - start < 60) continue;
        if (i > start)
        {
            row = spawnstruct(); row.label = getsubstr(text, start, i);
            rows[rows.size] = row;
        }
        start = i;
        if (i < text.size && getsubstr(text, i, i + 1) == "\n") start++;
    }
    return rows;
}

// Keep the deferred choice deadline alive while its warning page is read.
keep_warning_open()
{
    if (!isdefined(level.sq_runtime) || !isdefined(level.sq_runtime.provider)) return;
    p = level.sq_runtime.provider;
    if (isdefined(p.startup_gate) && p.startup_gate && isdefined(p.startup_started))
        p.startup_started = gettime();
}
