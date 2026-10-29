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
// foreground/fontscale/alpha/color/hidewheninmenu/settext), _zm_game_module.gsc
// 373 (fullscreen black shader) and _zm_utility.gsc 313 (create_simple_hud).
// No PrintLine: failures stay in level.sq_error / level.sq_index_diag.

rows_y() { return 34; }
choice_y() { return 54; }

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
    player.sq_panel_input = scripts\zm\_savequit_input::state(player.sq_panel_bindings);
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
// the previous loop stop without releasing the new panel's HUD.
panel_loop(token)
{
    self endon("disconnect");
    while (is_open(self) && session(self) == token && isalive(self))
    {
        self.sq_panel_tick++;
        events = scripts\zm\_savequit_input::step(self.sq_panel_bindings, read_buttons(self), self.sq_panel_input, self.sq_panel_tick);
        for (i = 0; i < events.size; i++) handle(self, events[i]);
        wait 0.05;
    }
    if (session(self) == token) release(self);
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

pressed(player, button)
{
    if (button == "use") return player usebuttonpressed();
    if (button == "frag") return player fragbuttonpressed();
    if (button == "actionslotone") return player actionslotonebuttonpressed();
    if (button == "actionslotthree") return player actionslotthreebuttonpressed();
    if (button == "melee") return player meleebuttonpressed();
    if (button == "ads") return player adsbuttonpressed();
    return 0;
}

// Fixed element pool built once per open; drawing only rewrites texts/colours.
build(player, mode)
{
    p = spawnstruct();
    p.bg = make(player, "center", 0, 0, 1, 1);
    p.bg.horzalign = "fullscreen";
    p.bg.vertalign = "fullscreen";
    p.bg setshader("black", 640, 480);
    p.bg.alpha = 0.62;

    if (mode == "choice")
    {
        p.title = make(player, "center", 0, -140, 2.2, 1);
        p.head = [];
        p.head[0] = make(player, "center", 0, -100, 1.1, 0.6);
        p.head[1] = make(player, "center", 0, -100, 1.1, 0.6);
        p.head[2] = make(player, "center", 0, -100, 1.1, 0.6);
        p.cells = [];
        for (i = 0; i < scripts\zm\_savequit_panel::visible(); i++)
        {
            y = -40 + i * choice_y();
            p.cells[i * 3] = make(player, "center", 0, y, 1.7, 1);
            p.cells[i * 3 + 1] = make(player, "center", 0, y, 1.7, 0);
            p.cells[i * 3 + 2] = make(player, "center", 0, y, 1.7, 0);
        }
        p.scroll = make(player, "center", 0, 120, 1.1, 0.7);
        p.message = make(player, "center", 0, 120, 1.2, 1);
        p.prompt = [];
        p.prompt[0] = make(player, "center", 0, 160, 1.1, 0.7);
        p.prompt[1] = make(player, "center", 0, 187, 1.1, 0.7);
        p.empty = make(player, "center", 0, 0, 1.8, 0);
        return p;
    }

    p.title = make(player, "center", 0, -170, 2.2, 1);
    p.head = [];
    p.head[0] = make(player, "left", -350, -126, 1.1, 0.6);
    p.head[1] = make(player, "center", 80, -126, 1.1, 0.6);
    p.head[2] = make(player, "right", 350, -126, 1.1, 0.6);
    p.cells = [];
    for (i = 0; i < scripts\zm\_savequit_panel::visible(); i++)
    {
        y = -88 + i * rows_y();
        p.cells[i * 3] = make(player, "left", -350, y, 1.5, 1);
        p.cells[i * 3 + 1] = make(player, "center", 80, y, 1.5, 1);
        p.cells[i * 3 + 2] = make(player, "right", 350, y, 1.5, 1);
    }
    p.scroll = make(player, "center", 0, 152, 1.1, 0.7);
    p.message = make(player, "center", 0, 178, 1.2, 1);
    p.prompt = [];
    p.prompt[0] = make(player, "center", 0, 212, 1.1, 0.7);
    p.prompt[1] = make(player, "center", 0, 239, 1.1, 0.7);
    p.empty = make(player, "center", 0, 0, 1.8, 0);
    return p;
}

make(player, alignx, x, y, scale, alpha)
{
    e = newclienthudelem(player);
    e.alignx = alignx;
    e.aligny = "middle";
    e.horzalign = "center";
    e.vertalign = "middle";
    e.x = x;
    e.y = y;
    e.foreground = 1;
    e.font = "default";
    e.fontscale = scale;
    e.alpha = alpha;
    e.color = (1, 1, 1);
    e.sort = 2;
    e.hidewheninmenu = 0;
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

    p.scroll settext(scripts\zm\_savequit_panel::scroll(m));
    p.message settext(m.message);
    p.empty settext(scripts\zm\_savequit_panel::empty_text(m));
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
