#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_index;
#include scripts\zm\_savequit_panel;
#include scripts\zm\_savequit_input;

// Engine adapter for the Saved Games panel: HUD elements, button polling and
// the per-player think loop. Everything decidable lives in _savequit_panel /
// _savequit_input (offline-tested); this file is compiled by gsc-tool and is
// the only part that needs a real game.
//
// Field names and element calls are copied from PC stock scripts:
// _zm.gsc 4588 (newclienthudelem, alignx/aligny/horzalign/vertalign/y/
// foreground/fontscale/alpha/color/hidewheninmenu/settext), _zm_gametype.gsc
// 946/950 (fullscreen black backdrop; the panel raises its sort, see Layers),
// _zm_utility.gsc 313/329 (create_simple_hud), _zm_timer.gsc 26-30 (edge
// anchoring: horzalign left + x = 10) and _zm_laststand.gsc 495-496
// (vertalign bottom + negative y).
// No PrintLine: failures stay in level.sq_error / level.sq_index_diag.

// Layers. The panel is opened while the stock gameplay HUD is live: nothing in
// the extracted scripts hides it, so every layer must outrank it. Observed
// stock sorts, verified in the local decompilation: -3..-1 (_hud_util.gsc:490/
// 545 backdrop -3, 506 bar -2, 464/525 frame -1), 0 (_zm_gametype.gsc:950
// fade-to-black), 1 (_zm_utility.gsc:329 create_simple_hud, _zm_gametype.gsc:733
// and 1162 team icons), 2 (_zm_timer.gsc:31 chrono, _zm_laststand.gsc:1256
// get-up bar), 3 (_zm_timer.gsc:39 chrono glass), 20 (_zm_sidequests.gsc:711
// stage text), 21 (_createfx.gsc), 50
// (_hud.gsc:109 fade default), 100 (_zm.gsc:4784 game-over background) and 1001
// for the transient match-start banner (_hostmigration.gsc:232/239,
// _hud_message.gsc:1229). The map-start choice can coincide with that banner,
// so the panel starts at 1002: backdrop 1002, body 1003, status 1004. Two
// elements at the same sort have no defined order, so the three layers never
// share a value.
layer_back() { return 1002; }
layer_body() { return 1003; }
layer_front() { return 1004; }

// Layout inside the 640x480 HUD space (-320..320 horizontally, -240..240
// vertically). Anchors follow the stock pattern rather than absolute x values:
// left/right columns are pinned to the safe-area edge, the footer stays 26
// units above the bottom edge so no line straddles it.
edge() { return 40; }
title_y() { return -160; }
head_y() { return -112; }
row0_y() { return -80; }
row_step() { return 30; }
scroll_y() { return 128; }
message_y() { return 156; }
prompt_y() { return 188; }
prompt_step() { return 24; }

choice_title_y() { return -150; }
choice_head_y() { return -110; }
choice_row0_y() { return -70; }
choice_step() { return 54; }
choice_scroll_y() { return 110; }
choice_message_y() { return 140; }

is_open(player)
{
    return isdefined(player) && isdefined(player.sq_panel_open) && player.sq_panel_open;
}

open_list(player, on_select, on_close)
{
    return open(player, "list", scripts\zm\_savequit_index::scan(), on_select, on_close);
}

open_choice(player, entries, on_select, on_close)
{
    return open(player, "choice", entries, on_select, on_close);
}

open(player, mode, rows, on_select, on_close)
{
    if (!isdefined(player) || !isdefined(rows)) return 0;
    // The short choice is fixed at three intents; more would not fit and its
    // scroll label is deliberately disabled.
    if (mode == "choice" && rows.size > 3) return 0;
    if (is_open(player)) close(player);
    player.sq_panel_session = session(player) + 1;
    player.sq_panel_model = scripts\zm\_savequit_panel::model(rows, mode);
    player.sq_panel_select = on_select;
    player.sq_panel_back = on_close;
    player.sq_panel_bindings = scripts\zm\_savequit_input::bindings();
    // Seed the debounce with the buttons held right now: a use already down
    // when the panel opens must not confirm an intent on the first poll.
    player.sq_panel_input = scripts\zm\_savequit_input::state(player.sq_panel_bindings, read_buttons(player));
    player.sq_panel_tick = 0;
    player.sq_panel_hud = build(player, mode);
    player.sq_panel_open = 1;
    draw(player);
    player thread panel_loop(player.sq_panel_session);
    return 1;
}

session(player)
{
    if (!isdefined(player.sq_panel_session)) return 0;
    return player.sq_panel_session;
}

close(player)
{
    if (!isdefined(player) || !is_open(player)) return 0;
    player.sq_panel_open = 0;
    release(player);
    return 1;
}

// A callback may open a new panel on the same player. The session token makes
// the previous loop stop without releasing the new panel's HUD. Every event of
// a frame is re-checked against both facts: an event queued after a confirm or
// a back must not be delivered to a model the panel no longer owns.
panel_loop(token)
{
    self endon("disconnect");
    while (scripts\zm\_savequit_panel::live(is_open(self), token, session(self)) && isalive(self))
    {
        self.sq_panel_tick++;
        events = scripts\zm\_savequit_input::step(self.sq_panel_bindings, read_buttons(self), self.sq_panel_input, self.sq_panel_tick);
        for (i = 0; i < events.size; i++)
        {
            if (!scripts\zm\_savequit_panel::live(is_open(self), token, session(self))) break;
            handle(self, events[i]);
        }
        wait 0.05;
    }
    // The loop can also end without a confirm or a back: the player died, so
    // the panel is still open and nobody has run the caller's restore hook.
    // Read both facts before release() clears them, then hand control back
    // when the same session is still the owner and the panel was not already
    // closed by a confirm, a back or a replacing panel.
    was_open = is_open(self);
    callback = self.sq_panel_back;
    if (scripts\zm\_savequit_panel::restore_back(was_open, token, session(self)))
    {
        release(self);
        if (isdefined(callback)) [[callback]](self);
    }
    else if (session(self) == token) release(self);
}

handle(player, event)
{
    result = scripts\zm\_savequit_panel::action(player.sq_panel_model, event);
    if (result == "confirm")
    {
        select(player);
        return;
    }
    if (result == "back")
    {
        callback = player.sq_panel_back;
        close(player);
        if (isdefined(callback)) [[callback]](player);
        return;
    }
    // Any other event means the selection moved; a stale hint no longer applies.
    scripts\zm\_savequit_panel::set_message(player.sq_panel_model, "");
    draw(player);
}

select(player)
{
    m = player.sq_panel_model;
    row = scripts\zm\_savequit_panel::selected(m);
    if (!isdefined(row)) return;
    if (m.mode == "choice")
    {
        callback = player.sq_panel_select;
        key = row.key;
        close(player);
        if (isdefined(callback)) [[callback]](player, key);
        return;
    }
    // The list row is a snapshot. Recheck the persisted marker before handing
    // a map to the loader; a replaced or destroyed save must not resume.
    if (!scripts\zm\_savequit_index::recheck(row))
    {
        scripts\zm\_savequit_panel::set_message(m, "SAVE NO LONGER AVAILABLE");
        scripts\zm\_savequit_panel::replace(m, scripts\zm\_savequit_index::scan());
        draw(player);
        return;
    }
    callback = player.sq_panel_select;
    map = row.map;
    generation = row.generation;
    close(player);
    if (isdefined(callback)) [[callback]](player, map, generation);
}

read_buttons(player)
{
    rows = player.sq_panel_bindings;
    down = [];
    for (i = 0; i < rows.size; i++) down[i] = pressed(player, rows[i].button);
    return down;
}

// Only the buttons present in bindings(); the mapping stays the single table.
pressed(player, button)
{
    if (button == "use") return player usebuttonpressed();
    if (button == "frag") return player fragbuttonpressed();
    if (button == "actionslotone") return player actionslotonebuttonpressed();
    if (button == "actionslotthree") return player actionslotthreebuttonpressed();
    return 0;
}

// Fixed element pool built once per open; drawing only rewrites texts/colours.
build(player, mode)
{
    p = spawnstruct();
    p.bg = backdrop(player);

    if (mode == "choice")
    {
        p.title = make(player, "center", 0, choice_title_y(), 2.2, 1, layer_body());
        p.head = [];
        p.head[0] = make(player, "center", 0, choice_head_y(), 1.1, 0.6, layer_body());
        p.head[1] = make(player, "center", 0, choice_head_y(), 1.1, 0.6, layer_body());
        p.head[2] = make(player, "center", 0, choice_head_y(), 1.1, 0.6, layer_body());
        p.cells = [];
        for (i = 0; i < scripts\zm\_savequit_panel::visible(); i++)
        {
            y = choice_row0_y() + i * choice_step();
            p.cells[i * 3] = make(player, "center", 0, y, 1.7, 1, layer_body());
            p.cells[i * 3 + 1] = make(player, "center", 0, y, 1.7, 0, layer_body());
            p.cells[i * 3 + 2] = make(player, "center", 0, y, 1.7, 0, layer_body());
        }
        p.scroll = make(player, "center", 0, choice_scroll_y(), 1.1, 0.7, layer_body());
        p.message = make(player, "center", 0, choice_message_y(), 1.2, 1, layer_front());
        p.prompt = [];
        p.prompt[0] = make(player, "center", 0, prompt_y(), 1.1, 0.7, layer_body());
        p.prompt[1] = make(player, "center", 0, prompt_y() + prompt_step(), 1.1, 0.7, layer_body());
        p.empty = make(player, "center", 0, 0, 1.8, 0, layer_front());
        return p;
    }

    p.title = make(player, "center", 0, title_y(), 2.2, 1, layer_body());
    p.head = [];
    p.head[0] = make(player, "left", edge(), head_y(), 1.1, 0.6, layer_body());
    p.head[1] = make(player, "center", 0, head_y(), 1.1, 0.6, layer_body());
    p.head[2] = make(player, "right", -edge(), head_y(), 1.1, 0.6, layer_body());
    p.head[0].horzalign = "left";
    p.head[1].horzalign = "center";
    p.head[2].horzalign = "right";
    p.cells = [];
    for (i = 0; i < scripts\zm\_savequit_panel::visible(); i++)
    {
        y = row0_y() + i * row_step();
        p.cells[i * 3] = make(player, "left", edge(), y, 1.5, 1, layer_body());
        p.cells[i * 3 + 1] = make(player, "center", 0, y, 1.5, 1, layer_body());
        p.cells[i * 3 + 2] = make(player, "right", -edge(), y, 1.5, 1, layer_body());
        p.cells[i * 3].horzalign = "left";
        p.cells[i * 3 + 1].horzalign = "center";
        p.cells[i * 3 + 2].horzalign = "right";
    }
    p.scroll = make(player, "center", 0, scroll_y(), 1.1, 0.7, layer_body());
    p.message = make(player, "center", 0, message_y(), 1.2, 1, layer_front());
    p.prompt = [];
    p.prompt[0] = make(player, "center", 0, prompt_y(), 1.1, 0.7, layer_body());
    p.prompt[1] = make(player, "center", 0, prompt_y() + prompt_step(), 1.1, 0.7, layer_body());
    p.empty = make(player, "center", 0, 0, 1.8, 0, layer_front());
    return p;
}

// Full-screen dimmed black, the stock fade-to-black shader raised above the
// gameplay HUD (layer_back(), see Layers).
backdrop(player)
{
    e = layer_elem(player, layer_back());
    e.horzalign = "fullscreen";
    e.vertalign = "fullscreen";
    e.x = 0;
    e.y = 0;
    e.color = (0, 0, 0);
    e.alpha = 0.62;
    e setshader("black", 640, 480);
    return e;
}

make(player, alignx, x, y, scale, alpha, sort)
{
    e = layer_elem(player, sort);
    e.alignx = alignx;
    e.aligny = "middle";
    e.horzalign = "center";
    e.vertalign = "middle";
    e.x = x;
    e.y = y;
    e.font = "default";
    e.fontscale = scale;
    e.alpha = alpha;
    e.color = (1, 1, 1);
    e.hidewheninmenu = 0;
    return e;
}

layer_elem(player, sort)
{
    e = newclienthudelem(player);
    e.foreground = 1;
    e.sort = sort;
    return e;
}

draw(player)
{
    m = player.sq_panel_model;
    p = player.sq_panel_hud;
    if (!isdefined(m) || !isdefined(p)) return;

    p.title settext(scripts\zm\_savequit_panel::title(m));
    heads = scripts\zm\_savequit_panel::columns(m);
    for (c = 0; c < 3; c++) p.head[c] settext(heads[c]);

    for (pos = 0; pos < m.visible; pos++)
    {
        index = m.top + pos;
        for (col = 0; col < 3; col++)
        {
            e = p.cells[pos * 3 + col];
            e settext(scripts\zm\_savequit_panel::cell(m, pos, col));
            if (index == m.cursor && index < m.rows.size) e.color = (1, 0.82, 0.35);
            else e.color = (0.82, 0.82, 0.82);
        }
    }

    // The pool is fixed at open, so every spare line must also drop its alpha:
    // an empty caption left opaque keeps the previous text on screen.
    text = scripts\zm\_savequit_panel::scroll(m);
    p.scroll settext(text);
    p.scroll.alpha = scripts\zm\_savequit_panel::opacity(text) * 0.7;

    text = scripts\zm\_savequit_panel::diagnostic(m, level.sq_error);
    p.message settext(text);
    p.message.alpha = scripts\zm\_savequit_panel::opacity(text);

    text = scripts\zm\_savequit_panel::empty_text(m);
    p.empty settext(text);
    p.empty.alpha = scripts\zm\_savequit_panel::opacity(text);

    prompts = scripts\zm\_savequit_panel::prompts();
    p.prompt[0] settext(prompts[0]);
    p.prompt[1] settext(prompts[1]);
}

release(player)
{
    p = player.sq_panel_hud;
    if (isdefined(p))
    {
        discard_elem(p.bg);
        discard_elem(p.title);
        discard_elem(p.scroll);
        discard_elem(p.message);
        discard_elem(p.empty);
        for (i = 0; i < p.head.size; i++) discard_elem(p.head[i]);
        for (i = 0; i < p.cells.size; i++) discard_elem(p.cells[i]);
        for (i = 0; i < p.prompt.size; i++) discard_elem(p.prompt[i]);
    }
    player.sq_panel_hud = undefined;
    player.sq_panel_model = undefined;
    player.sq_panel_bindings = undefined;
    player.sq_panel_select = undefined;
    player.sq_panel_back = undefined;
    player.sq_panel_open = 0;
}

discard_elem(e)
{
    if (isdefined(e)) e destroy();
}
