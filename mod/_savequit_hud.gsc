#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_index;
#include scripts\zm\_savequit_panel;
#include scripts\zm\_savequit_input;

// Engine adapter for the Saved Games panel: HUD elements, button polling and
// the per-player think loop. Everything decidable lives in _savequit_panel /
// _savequit_input (offline-tested); this file is compiled by gsc-tool and is
// uses mocked HUD methods offline; VM scheduling still needs a real game.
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
// so the panel starts at 1002: backdrop 1002, body 1003, status 1004, and the
// boundary notice 1005. Two elements at the same sort have no defined order, so
// the four layers never share a value. Notice over panel is a real overlap (the
// entry volume is armed at the boundary, so the panel can open inside the
// notice window); it is resolved by both this sort and by not drawing the
// notice while the panel is open (see confirmation_tick).
layer_back() { return 1002; }
layer_body() { return 1003; }
layer_front() { return 1004; }
layer_notice() { return 1005; }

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
choice_message_y() { return 188; }

// Inventory summary, between the last choice row (the third two-line label is
// centred at 38 and reaches 60.5) and the footer (three centred lines at 188,
// i.e. 163..213 at the declared line height; see "Text fallback block" in
// research/hud-provider.md).
//
// Without a text fallback: three weapon/equipment lines at 70/90/110 and one
// centred icon row at 140 (32-unit icons reach 124..156).
//
// Any perk with no proven material switches the block to its fallback layout:
// two weapon lines (the text block owns the third), the icon row moves up to 114
// with 28-unit icons (100..128), and the text labels go in a 2x4 grid at 138 and
// 154 at fontscale 0.9 (131..161). Text never sits on the 40-unit icon step: a
// label is up to 14 characters (~101 units at the declared advance) and would
// overlap its neighbours there. Everything ends before the footer band at 163.
inv_y() { return 70; }
inv_step() { return 20; }
inv_max() { return 3; }
inv_max_fallback() { return 2; }
perk_y() { return 140; }
perk_y_fallback() { return 114; }
perk_size() { return 32; }
perk_size_fallback() { return 28; }
perk_step() { return 40; }
perk_max() { return 8; }
perk_text_y() { return 138; }
perk_text_step() { return 16; }
perk_text_cols() { return 4; }
perk_text_col() { return 150; }
perk_text_scale() { return 0.9; }
perk_text_max() { return 8; }

// Boundary notice: centred, 90 units below the HUD centre. Chosen so it clears
// the stock match-start banner, which is CENTER/CENTER at y=-40 (title) and
// y=0 (body) per the recovered _hostmigration.gsc:231/238. The zombies round
// banner and the timer are not covered by that evidence and stay unverified;
// the notice is suppressed while the panel is open so the save-list rows
// (row0_y() -80 plus n * row_step() 30, seventh row at 100) are never under it.
notice_y() { return 90; }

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
    if (mode == "list") player thread watch_boundary(player.sq_panel_session);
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
    player.sq_panel_session = session(player) + 1;
    release(player);
    return 1;
}

// Replace the choice banner ("TRANZIT - ROUND 7") after open() drew the generic
// caption. The provider builds the text; the label itself stays in the model.
set_header(player, text)
{
    if (!isdefined(player) || !isdefined(player.sq_panel_hud)) return 0;
    m = player.sq_panel_model;
    if (!isdefined(m)) return 0;
    m.header = text;
    text_elem(player.sq_panel_hud.title, scripts\zm\_savequit_panel::title(m), 1);
    return 1;
}

// Inventory TLDR: weapons with clip/reserve first, equipment only while it fits,
// then the perk block. A perk with a proven material is an icon in a centred
// row; every perk without one is text in a dedicated grid, never a label on the
// icon step. The fallback block owns the third weapon line so the whole thing
// stays above the footer (research/hud-provider.md). Called once per open;
// elements are released with the rest of the panel.
show_inventory(player, inv)
{
    if (!isdefined(player) || !isdefined(inv) || !isdefined(player.sq_panel_hud)) return 0;
    p = player.sq_panel_hud;
    if (p.inv.size) return 0;
    labels = text_perks( inv );
    limit = inv_max();
    icon_y = perk_y();
    icon_size = perk_size();
    if (labels.size)
    {
        limit = inv_max_fallback();
        icon_y = perk_y_fallback();
        icon_size = perk_size_fallback();
    }
    count = inv.rows.size;
    if (count > limit) count = limit;
    for (i = 0; i < count; i++)
    {
        e = make(player, "center", 0, inv_y() + i * inv_step(), 1.1, 1, layer_front());
        text_elem(e, inv.rows[i], 1);
        p.inv[p.inv.size] = e;
    }
    icons = icon_perks( inv );
    n = icons.size;
    if (n > perk_max()) n = perk_max();
    if (n)
    {
        start = 0;
        if (n > 1) start = -int((n - 1) * perk_step() / 2);
        for (i = 0; i < n; i++)
            p.inv[p.inv.size] = make_icon(player, start + i * perk_step(), icon_y, icon_size, icons[i].material);
    }
    draw_text_perks( player, labels );
    return 1;
}

// The perk list is split once here, so the icon row and the text grid are laid
// out independently without a second pass over the save.
icon_perks( inv )
{
    out = [];
    for (i = 0; i < inv.perks.size; i++)
    {
        perk = inv.perks[i];
        if (isdefined(perk.material) && perk.material.size) out[out.size] = perk;
    }
    return out;
}

text_perks( inv )
{
    out = [];
    for (i = 0; i < inv.perks.size; i++)
    {
        perk = inv.perks[i];
        if (!isdefined(perk.material) || !perk.material.size) out[out.size] = perk;
    }
    return out;
}

// Two rows of at most four, each row centred on its own length: one text perk
// sits in the middle of the screen, four fill the row. The y band ends where the
// footer begins and the label budget is provider::perk_text_max().
draw_text_perks(player, perks)
{
    p = player.sq_panel_hud;
    n = perks.size;
    if (n > perk_text_max()) n = perk_text_max();
    for (i = 0; i < n; i++)
    {
        row = int(i / perk_text_cols());
        first = row * perk_text_cols();
        in_row = n - first;
        if (in_row > perk_text_cols()) in_row = perk_text_cols();
        col = i - first;
        x = -int((in_row - 1) * perk_text_col() / 2) + col * perk_text_col();
        y = perk_text_y() + row * perk_text_step();
        e = make(player, "center", x, y, perk_text_scale(), 1, layer_front());
        text_elem(e, perks[i].label, 1);
        p.inv[p.inv.size] = e;
    }
    return 1;
}

make_icon(player, x, y, size, material)
{
    e = layer_elem(player, layer_front());
    e.horzalign = "center";
    e.vertalign = "middle";
    e.x = x;
    e.y = y;
    e.alpha = 1;
    // A perk icon is part of the map-start question, which can be on screen
    // while the stock pause menu opens: an element hidden in the menu would
    // leave a hole in the row. Same field the text elements set in make().
    e.hidewheninmenu = 0;
    e setshader(material, size, size);
    return e;
}

// A list is consultation during play. The map-start choice must survive the
// boundary that opened it. Token ownership also guards queued input callbacks.
watch_boundary(token)
{
    self endon("disconnect");
    level waittill("between_round_over");
    boundary(self, token);
}

boundary(player, token)
{
    if (!scripts\zm\_savequit_panel::live(is_open(player), token, session(player))) return 0;
    if (player.sq_panel_model.mode != "list") return 0;
    callback = player.sq_panel_back;
    close(player);
    if (isdefined(callback)) [[callback]](player);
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
        close(self);
        if (isdefined(callback)) [[callback]](self);
    }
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
    if (button == "melee") return player meleebuttonpressed();
    if (button == "frag") return player fragbuttonpressed();
    if (button == "aim") return player adsbuttonpressed();
    if (button == "attack") return player attackbuttonpressed();
    return 0;
}

// Five fixed list elements plus at most seven rows = 12. Choice shares
// message and prompts in one footer: three fixed elements plus <=3 rows = 6.
build(player, mode)
{
    p = spawnstruct();
    p.bg = backdrop(player);
    p.cells = [];
    p.prompt = [];
    p.inv = [];
    if (mode == "choice")
    {
        p.title = make(player, "center", 0, choice_title_y(), 1.8, 1, layer_body());
        p.message = make(player, "center", 0, choice_message_y(), 1.1, 1, layer_front());
        return p;
    }
    p.title = make(player, "center", 0, title_y(), 2.2, 1, layer_body());
    p.message = make(player, "center", 0, scroll_y(), 1.1, 1, layer_front());
    p.prompt[0] = make(player, "center", 0, prompt_y(), 1.1, 0.7, layer_body());
    p.prompt[1] = make(player, "center", 0, prompt_y() + prompt_step(), 1.1, 0.7, layer_body());
    return p;
}

// Allocate only displayed rows, including after a stale index is replaced.
sync_rows(player)
{
    m = player.sq_panel_model;
    p = player.sq_panel_hud;
    count = m.rows.size;
    if (count > m.visible) count = m.visible;
    if (p.cells.size == count) return;
    for (i = 0; i < p.cells.size; i++) discard_elem(p.cells[i]);
    p.cells = [];
    for (i = 0; i < count; i++)
    {
        if (m.mode == "choice")
            p.cells[i] = make(player, "center", 0, choice_row0_y() + i * choice_step(), 1.5, 1, layer_body());
        else
        {
            p.cells[i] = make(player, "left", edge(), row0_y() + i * row_step(), 1.1, 1, layer_body());
            p.cells[i].horzalign = "left";
        }
    }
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

    text_elem(p.title, scripts\zm\_savequit_panel::title(m), 1);
    sync_rows(player);
    for (pos = 0; pos < p.cells.size; pos++)
    {
        e = p.cells[pos];
        text_elem(e, scripts\zm\_savequit_panel::line(m, pos), 1);
        if (m.top + pos == m.cursor) e.color = (1, 0.82, 0.35);
        else e.color = (0.82, 0.82, 0.82);
    }

    // One composed status line: scrolling caption, then the lifecycle message
    // (restore error or skipped-power warning included), or the empty caption.
    text = scripts\zm\_savequit_panel::status(m);
    prompts = scripts\zm\_savequit_panel::prompts();
    if (m.mode == "choice") text = text + "\n" + prompts[0] + "\n" + prompts[1];
    text_elem(p.message, text, 1);
    for (i = 0; i < p.prompt.size; i++) text_elem(p.prompt[i], prompts[i], 0.7);
}

// Empty text can retain its previous glyphs in the HUD pool.
text_elem(e, text, alpha)
{
    e settext(text);
    e.alpha = alpha * scripts\zm\_savequit_panel::opacity(text);
}

release(player)
{
    p = player.sq_panel_hud;
    if (isdefined(p))
    {
        discard_elem(p.bg);
        discard_elem(p.title);
        discard_elem(p.message);
        for (i = 0; i < p.cells.size; i++) discard_elem(p.cells[i]);
        for (i = 0; i < p.prompt.size; i++) discard_elem(p.prompt[i]);
        if (isdefined(p.inv))
            for (i = 0; i < p.inv.size; i++) discard_elem(p.inv[i]);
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

// Called by the existing 50 ms engine poll. Reuse one element for rapid notices.
// The panel wins the frame: the notice element is dropped while the panel is
// open (its rows sit at the notice's y) and comes back on the next tick if the
// window is still live, so a consultation inside the window does not lose it.
confirmation_tick(player, now)
{
    if (!isdefined(player)) return;
    m = level.sq_confirmation;
    if (!isalive(player) || !scripts\zm\_savequit_panel::confirmation_live(m, now))
    {
        confirmation_clear(player);
        return;
    }
    if (is_open(player))
    {
        confirmation_clear(player);
        return;
    }
    if (!isdefined(player.sq_confirmation_hud))
        player.sq_confirmation_hud = make(player, "center", 0, notice_y(), 1.2, 1, layer_notice());
    e = player.sq_confirmation_hud;
    text_elem(e, m.text, 1);
    e.color = (1, 0.82, 0.35);
    if (!m.ok) e.color = (1, 0.3, 0.3);
}

confirmation_clear(player)
{
    if (!isdefined(player)) return;
    discard_elem(player.sq_confirmation_hud);
    player.sq_confirmation_hud = undefined;
}
