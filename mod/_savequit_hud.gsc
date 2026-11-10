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
// The phase banner outranks the boundary notice: "SAVING…" and "ROUND N SAVED"
// are live together (the notice is published right after the write), and two
// elements at the same sort have no defined order.
layer_status() { return 1006; }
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
prompt_y() { return 188; }
prompt_step() { return 24; }
choice_title_y() { return -150; }
choice_head_y() { return -110; }
choice_row0_y() { return -70; }
choice_step() { return 50; }
choice_message_y() { return 150; }
choice_x() { return -105; }
inv_x() { return 105; }
inv_y() { return -70; }
inv_max() { return 4; }
perk_y() { return 30; }
perk_max() { return 8; }
// Perks have priority; weapon names and ammunition remain text.
ICON_BUDGET() { return 8; }
perk_slots() { n = ICON_BUDGET() + 2; if (n > perk_max()) n = perk_max(); return n; }
// Boundary notice: centred, 90 units below the HUD centre. Chosen so it clears
// the stock match-start banner, which is CENTER/CENTER at y=-40 (title) and
// y=0 (body) per the recovered _hostmigration.gsc:231/238. The zombies round
// banner and the timer are not covered by that evidence and stay unverified;
// the notice is suppressed while the panel is open so the save-list rows
// (row0_y() -80 plus n * row_step() 30, seventh row at 100) are never under it.
notice_y() { return 90; }
// Phase banner: centred, 70 units above the centre. It must not sit on the
// boundary notice (90) nor on the stock match-start banner (-40 and 0). A
// second line "(invincible)" extends downward from this anchor (about -47 at
// fontscale 1.5); overlap with the stock banner is checked in game.
status_y() { return -70; }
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
    // Opt-in latency timeline: the accepted request, before any HUD work. This
    // is the only open path, so the startup gate and the in-world entry share it.
    scripts\zm\_savequit_latency::panel_request();
    if (is_open(player)) close(player);
    rows = scripts\zm\_savequit_panel::with_warning(rows);
    player.sq_panel_session = session(player) + 1;
    player.sq_panel_model = scripts\zm\_savequit_panel::model(rows, mode);
    player.sq_panel_select = on_select;
    player.sq_panel_back = on_close;
    player.sq_panel_bindings = scripts\zm\_savequit_input::bindings();
    // Seed the debounce with the buttons held right now: a use already down
    // when the panel opens must not confirm an intent on the first poll.
    player.sq_panel_input = scripts\zm\_savequit_input::state(player.sq_panel_bindings, read_buttons(player));
    player.sq_panel_tick = 0;
    if (!isdefined(player.sq_panel_pool)) player.sq_panel_pool = build(player);
    player.sq_panel_hud = player.sq_panel_pool;
    configure(player.sq_panel_hud, mode);
    player.sq_panel_hud.bg.alpha = 0.62;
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
    text_elem(player.sq_panel_hud.title, scripts\zm\_savequit_panel::bounded(scripts\zm\_savequit_panel::title(m), 40, 1), 1);
    return 1;
}
// Perks use the retained pool; unresolved materials fall back to text.
show_inventory(player, inv)
{
    if (!isdefined(player) || !isdefined(inv) || !isdefined(player.sq_panel_hud)) return 0;
    p = player.sq_panel_hud;
    if (p.inv_shown) return 0;
    p.inv_shown = 1;
    heading = "LOADOUT";
    if (isdefined(inv.equipment) && inv.equipment.size) heading = heading + "\n" + inv.equipment;
    text_elem(p.inv_heading, heading, 1);
    text = "";
    for (i = 0; i < inv.rows.size && i < inv_max(); i++)
    {
        if (i) text = text + "\n";
        text = text + inv.rows[i];
    }
    text_elem(p.inv, text, 1);
    // Reserve two slots for multiline overflow when the icon budget is lowered.
    individual = ICON_BUDGET();
    if (individual > perk_max()) individual = perk_max();
    for (i = 0; i < inv.perks.size && i < individual; i++)
    {
        e = p.perks[i];
        e.x = inv_x() - 45 + (i % 2) * 90;
        e.y = perk_y() + int(i / 2) * 26;
        perk = inv.perks[i];
        if (isdefined(perk.material) && perk.material.size)
        {
            e setshader(perk.material, 20, 20);
            e.alpha = 1;
        }
        else text_elem(e, scripts\zm\_savequit_panel::bounded(perk.label, 11, 1), 1);
    }
    for (col = 0; col < 2 && individual + col < p.perks.size; col++)
    {
        text = "";
        for (i = individual + col; i < inv.perks.size && i < perk_max(); i += 2)
        {
            if (i >= individual + 2) text = text + "\n";
            text = text + scripts\zm\_savequit_panel::bounded(inv.perks[i].label, 11, 1);
        }
        e = p.perks[individual + col];
        e.x = inv_x() - 45 + col * 90;
        e.y = perk_y() + int(individual / 2) * 26;
        text_elem(e, text, 1);
    }
    return 1;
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
    if (player.sq_panel_model.mode != "list" && !(player.sq_panel_model.mode == "warnings" && player.sq_choice_model.mode == "list")) return 0;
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
        if (!self.sq_panel_tick) scripts\zm\_savequit_latency::panel_first_tick();
        if (self.sq_panel_model.mode == "warnings") scripts\zm\_savequit_panel::keep_warning_open();
        if (!self.sq_panel_tick) scripts\zm\_savequit_diag::note("panel: polling " + token);
        self.sq_panel_tick++;
        events = scripts\zm\_savequit_input::step(self.sq_panel_bindings, read_buttons(self), self.sq_panel_input, self.sq_panel_tick);
        if (events.size) scripts\zm\_savequit_latency::panel_first_input();
        for (i = 0; i < events.size; i++)
        {
            if (!scripts\zm\_savequit_panel::live(is_open(self), token, session(self))) break;
            scripts\zm\_savequit_diag::note("panel: input " + events[i]);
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
    m = player.sq_panel_model;
    if (m.mode == "warnings" && event == "back")
    {
        player.sq_panel_model = player.sq_choice_model;
        configure(player.sq_panel_hud, player.sq_panel_model.mode);
        p = player.sq_panel_hud;
        if (p.inv_shown) { p.inv_heading.alpha = 1; p.inv.alpha = 1; for (i = 0; i < p.perks.size; i++) p.perks[i].alpha = 1; }
        draw(player);
        return;
    }
    result = scripts\zm\_savequit_panel::action(m, event);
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
    if (m.mode == "warnings") return;
    if (isdefined(row.key) && row.key == "sq_warnings")
    {
        player.sq_choice_model = m;
        player.sq_panel_model = scripts\zm\_savequit_panel::model(scripts\zm\_savequit_panel::warning_rows(level.sq_restore_warning), "warnings");
        configure(player.sq_panel_hud, "list");
        draw(player);
        return;
    }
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
        scripts\zm\_savequit_panel::replace(m, scripts\zm\_savequit_panel::with_warning(scripts\zm\_savequit_index::scan()));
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
// One retained pool for both modes. The constant includes the backdrop.
pool_limit() { return 15 + perk_slots(); }
build(player)
{
    p = spawnstruct();
    p.bg = backdrop(player);
    p.title = make(player, "center", 0, title_y(), 1.0, 0, layer_body());
    p.heading = make(player, "center", 0, head_y(), 1.0, 0, layer_body());
    p.message = make(player, "center", 0, scroll_y(), 1.0, 0, layer_front());
    p.cells = [];
    for (i = 0; i < 7; i++) p.cells[i] = make(player, "center", 0, 0, 1.0, 0, layer_body());
    p.prompt = [];
    for (i = 0; i < 2; i++) p.prompt[i] = make(player, "center", 0, 0, 1.0, 0, layer_body());
    p.inv_heading = make(player, "center", inv_x(), choice_head_y(), 1.0, 0, layer_front());
    p.inv = make(player, "center", inv_x(), inv_y(), 1.0, 0, layer_front());
    p.perks = [];
    for (i = 0; i < perk_slots(); i++) p.perks[i] = make(player, "center", inv_x() - 45 + i * 90, perk_y(), 1.0, 0, layer_front());
    p.inv_shown = 0;
    return p;
}
configure(p, mode)
{
    choice = mode == "choice";
    p.title.y = title_y();
    p.title.fontscale = 2.2;
    p.message.y = scroll_y();
    if (choice)
    {
        p.title.y = choice_title_y();
        p.title.fontscale = 1.8;
        p.message.y = choice_message_y();
    }
    p.message.fontscale = 1.1;
    p.heading.x = choice_x();
    p.heading.y = choice_head_y();
    for (i = 0; i < p.cells.size; i++)
    {
        e = p.cells[i];
        e.alignx = "left";
        e.horzalign = "left";
        e.x = edge();
        e.y = row0_y() + i * row_step();
        if (choice)
        {
            e.alignx = "center";
            e.horzalign = "center";
            e.x = choice_x();
            e.y = choice_row0_y() + i * choice_step();
        }
    }
    for (i = 0; i < p.prompt.size; i++)
    {
        p.prompt[i].y = prompt_y() + i * prompt_step();
        p.prompt[i].fontscale = 1.1;
    }
}
sync_rows(player)
{
    p = player.sq_panel_hud;
    for (i = 0; i < p.cells.size; i++) text_elem(p.cells[i], "", 0);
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
    text_elem(p.title, scripts\zm\_savequit_panel::bounded(scripts\zm\_savequit_panel::title(m), 40, 1), 1);
    if (m.mode == "choice") text_elem(p.heading, "ACTIONS", 1);
    else text_elem(p.heading, "", 0);
    if (m.mode == "warnings")
    {
        p.inv_heading.alpha = 0; p.inv.alpha = 0;
        for (i = 0; i < p.perks.size; i++) p.perks[i].alpha = 0;
    }
    sync_rows(player);
    count = m.rows.size;
    if (count > m.visible) count = m.visible;
    for (pos = 0; pos < count; pos++)
    {
        e = p.cells[pos];
        text = scripts\zm\_savequit_panel::line(m, pos);
        if (m.mode == "choice") text = scripts\zm\_savequit_panel::bounded(text, 25, 3);
        else text = scripts\zm\_savequit_panel::bounded(text, 70, 1);
        text_elem(e, text, 1);
        if (m.top + pos == m.cursor) e.color = (1, 0.82, 0.35);
        else e.color = (0.82, 0.82, 0.82);
    }
    text_elem(p.message, scripts\zm\_savequit_panel::footer(m), 1);
    if (m.mode == "list" || m.mode == "choice" || m.mode == "warnings")
    {
        prompts = scripts\zm\_savequit_panel::prompts();
        for (i = 0; i < p.prompt.size; i++) text_elem(p.prompt[i], prompts[i], 0.7);
    }
}
// Clear both text and opacity when hiding a pooled element.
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
        p.bg.alpha = 0;
        text_elem(p.title, "", 0);
        if (isdefined(p.heading)) text_elem(p.heading, "", 0);
        text_elem(p.message, "", 0);
        for (i = 0; i < p.cells.size; i++) text_elem(p.cells[i], "", 0);
        for (i = 0; i < p.prompt.size; i++) text_elem(p.prompt[i], "", 0);
        text_elem(p.inv_heading, "", 0);
        text_elem(p.inv, "", 0);
        for (i = 0; i < p.perks.size; i++) text_elem(p.perks[i], "", 0);
        p.inv_shown = 0;
    }
    player.sq_panel_hud = undefined;
    player.sq_panel_model = undefined;
    player.sq_choice_model = undefined;
    player.sq_panel_bindings = undefined;
    player.sq_panel_select = undefined;
    player.sq_panel_back = undefined;
    player.sq_panel_open = 0;
}
discard_elem(e)
{
    if (!isdefined(e)) return;
    e.alpha = 0;
    e destroy();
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
    {
        player.sq_confirmation_hud = make(player, "center", 0, notice_y(), 1.2, 1, layer_notice());
        player.sq_confirmation_text = undefined;
    }
    e = player.sq_confirmation_hud;
    // settext only when the text changes (perf-audit T1): the notice is redrawn
    // every 50 ms tick for its whole window with the same string.
    if (!isdefined(player.sq_confirmation_text) || player.sq_confirmation_text != m.text)
    {
        text_elem(e, m.text, 1);
        player.sq_confirmation_text = m.text;
    }
    // A completed save is the green end-of-phase line; a refusal stays red.
    e.color = (0.35, 1, 0.45);
    if (!m.ok) e.color = (1, 0.3, 0.3);
}
confirmation_clear(player)
{
    if (!isdefined(player)) return;
    discard_elem(player.sq_confirmation_hud);
    player.sq_confirmation_hud = undefined;
    player.sq_confirmation_text = undefined;
}

// Phase banner: "LOADING..." while the gate restores, "SAVING..." across the
// save write, the inter-round invitation, and the mod's invulnerability window
// as a second line "(invincible)" (or "INVINCIBLE" alone when no phase is
// live). One element carries all of it: the decisions are in
// _savequit_status.gsc, this adapter reads the engine facts and draws.
// Design: research/hud-status-accuracy.md.
//
// The freezes stop every script, so no rule can end or update the line during
// one: the engine keeps drawing the last frame. The line is drawn at the call
// site, before a freeze starts; the 50 ms entry poll (status_tick) decides when
// it changes. `until` is a game-time deadline.
status(player, text, kind, until)
{
    return status_set(player, text, kind, until, gettime());
}

status_set(player, text, kind, until, now)
{
    if (!isdefined(player)) return 0;
    if (status_ended()) return 0;
    if (is_open(player)) return 0;
    level.sq_status_text = text;
    level.sq_status_kind = kind;
    level.sq_status_until = until;
    status_render(player, now);
    return 1;
}

status_tick(player, now)
{
    if (!isdefined(player) || status_ended()) return 0;
    changed = 0;
    if (is_open(player))
    {
        // The panel owns the screen: the phase line goes, as before. The
        // indicator comes back on the first tick after the panel closed.
        changed = isdefined(level.sq_status_kind);
        status_forget();
    }
    else
    {
        // LOADING ends on the gate's completion only, never on a press.
        step = scripts\zm\_savequit_status::phase_step(level.sq_status_kind, level.sq_status_until,
            isdefined(level.sq_map_start_complete),
            scripts\zm\_savequit_status::resume_kept(level.sq_runtime), now);
        if (step == "loaded")
        {
            level.sq_status_text = "LOADED";
            level.sq_status_kind = "loaded";
            level.sq_status_until = now + scripts\zm\_savequit_status::loaded_hold_ms();
            changed = 1;
        }
        else if (step == "clear")
        {
            status_forget();
            changed = 1;
        }
    }
    status_render(player, now);
    return changed;
}

// Draw the composed line, or drop the element when it is empty. One element
// for the whole sequence: LOADED -> INVINCIBLE is a text change, not a
// destroy/create, and settext runs only when the string changes.
status_render(player, now)
{
    text = "";
    shade = "phase";
    if (!status_ended() && !is_open(player))
    {
        claim = scripts\zm\_savequit_status::guard_claim(now, isalive(player),
            scripts\zm\_savequit_main::sq_player_downed(player), level.sq_claim_rule);
        text = scripts\zm\_savequit_status::compose(level.sq_status_text, claim);
        shade = scripts\zm\_savequit_status::tone(level.sq_status_kind, claim);
    }
    if (text == "")
    {
        status_discard(player);
        return 0;
    }
    if (!isdefined(player.sq_status_hud))
    {
        player.sq_status_hud = make(player, "center", 0, status_y(), 1.5, 1, layer_status());
        player.sq_status_text = undefined;
    }
    e = player.sq_status_hud;
    if (!isdefined(player.sq_status_text) || player.sq_status_text != text)
    {
        text_elem(e, text, 1);
        player.sq_status_text = text;
    }
    e.color = (1, 0.82, 0.35);
    // LOADED is the only green state: the phase is over, not running.
    if (shade == "loaded") e.color = (0.35, 1, 0.45);
    if (shade == "invincible") e.color = (0.55, 0.85, 1);
    return 1;
}

// Drop the phase; the indicator stays while the mod window still holds.
status_clear(player)
{
    status_forget();
    if (!isdefined(player)) return;
    status_render(player, gettime());
}

// end_game: the entry loop dies with it, so nothing could expire the line
// afterwards. Nothing is drawn again in this level.
status_end(player)
{
    level.sq_status_ended = 1;
    status_forget();
    if (isdefined(player)) status_discard(player);
}

status_ended()
{
    return isdefined(level.sq_status_ended) && level.sq_status_ended;
}

status_forget()
{
    level.sq_status_text = undefined;
    level.sq_status_kind = undefined;
    level.sq_status_until = undefined;
}

status_discard(player)
{
    discard_elem(player.sq_status_hud);
    player.sq_status_hud = undefined;
    player.sq_status_text = undefined;
}
