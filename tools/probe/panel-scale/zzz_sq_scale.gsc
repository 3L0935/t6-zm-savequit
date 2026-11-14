// HUD text scale / anchor / destroy probe. Spec: research/panel-text-scale.md.
// Not part of mod/. Deployed as a loose scripts/zm/ script, compiled bytecode.

main()
{
}

init()
{
    level thread sq_scale();
}

edge()    { return -310; }
top()     { return -210; }
step()    { return 70; }
witness() { return "|XXXXXXXXXX|"; }

sq_player()
{
    players = getplayers();
    if (!isdefined( players ) || !players.size) return undefined;
    return players[0];
}

sq_elem(player, x, y, scale, ha, va, ax, sort)
{
    e = newclienthudelem( player );
    e.foreground = 1;
    e.sort = sort;
    e.font = "default";
    e.horzalign = ha;
    e.vertalign = va;
    e.alignx = ax;
    e.aligny = "middle";
    e.x = x;
    e.y = y;
    e.fontscale = scale;
    e.alpha = 1;
    e.color = (1, 1, 1);
    e.hidewheninmenu = 0;
    return e;
}

sq_status(player, text)
{
    e = sq_elem(player, 0, -230, 1.0, "center", "middle", "center", 1004);
    e.color = (1, 0.82, 0.35);
    e settext( text );
    return e;
}

sq_drop(list)
{
    for (i = 0; i < list.size; i++)
    {
        if (isdefined( list[i] ))
        {
            list[i].alpha = 0;
            list[i] destroy();
        }
    }
}

sq_scale()
{
    wait 2.0;
    while (1)
    {
        page_size();
        page_font();
        page_anchor();
        page_destroy();
        page_width();
        page_pool();
    }
}

// P1 — the ladder. Left column sub-1, right column >= 1, 70-unit rows so a
// 52-unit cap never touches its neighbour. Left-aligned: even an overflowing
// line keeps its token on screen.
page_size()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P1 SIZE 10");
    els = [];
    els[els.size] = sq_row(player, edge(), top() + 0 * step(), 0.01, "S0.01 ");
    els[els.size] = sq_row(player, edge(), top() + 1 * step(), 0.30, "S0.30 ");
    els[els.size] = sq_row(player, edge(), top() + 2 * step(), 0.60, "S0.60 ");
    els[els.size] = sq_row(player, edge(), top() + 3 * step(), 0.90, "S0.90 ");
    els[els.size] = sq_row(player, edge(), top() + 4 * step(), 0.99, "S0.99 ");
    els[els.size] = sq_row(player, edge(), top() + 5 * step(), 1.00, "S1.00 ");
    els[els.size] = sq_row(player, -10, top() + 0 * step(), 1.01, "S1.01 ");
    els[els.size] = sq_row(player, -10, top() + 1 * step(), 1.20, "S1.20 ");
    els[els.size] = sq_row(player, -10, top() + 2 * step(), 1.80, "S1.80 ");
    els[els.size] = sq_row(player, -10, top() + 3 * step(), 2.00, "S2.00 ");
    els[els.size] = sq_row(player, -10, top() + 4 * step(), 3.00, "S3.00 ");
    els[els.size] = sq_row(player, -10, top() + 5 * step(), 6.00, "S6.00 ");
    wait 7.0;
    s settext( "P1 SIZE 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_row(player, x, y, scale, token)
{
    e = sq_elem(player, x, y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    e.color = (1, 1, 1);
    return e;
}

sq_drop_one(e)
{
    if (!isdefined( e )) return;
    e.alpha = 0;
    e destroy();
}

// P2 — font lever, and one row recreated mid-page at the same fontscale.
page_font()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P2 FONT 10");
    els = [];
    e = sq_elem(player, edge(), -180, 1.0, "left", "top", "left", 1003);
    e.font = "default"; e settext( "Fdefault WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -120, 1.0, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall   WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -60, 1.0, "left", "top", "left", 1003);
    e.font = "big";     e settext( "Fbig     WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), 0, 0.9, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall0.9 WITNESS " + witness() ); els[els.size] = e;
    // three alignx values on one x, two-line text: reveals per-line alignment
    e = sq_elem(player, 0, 70, 1.0, "center", "top", "left", 1003);
    e settext( "ALLEFT\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 120, 1.0, "center", "top", "center", 1003);
    e settext( "ALCENTER\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 170, 1.0, "center", "top", "right", 1003);
    e settext( "ALRIGHT\nXXXXXXXX" ); els[els.size] = e;
    // lifetime control: same fontscale 1.0, created early vs recreated mid-page
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m settext( "M1.0 EARLY " + witness() );
    wait 4.0;
    s settext( "P2 FONT 6" );
    m.alpha = 0;
    m destroy();
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m.color = (1, 0.82, 0.35);
    m settext( "M1.0 LATE " + witness() ); els[els.size] = m;
    wait 3.0;
    s settext( "P2 FONT 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

// P3 — four corners + centre, then five ticks at known x.
page_anchor()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P3 ANCHOR 10");
    els = [];
    els[els.size] = sq_marker(player, "left",   "top",    20, 20, 2.0, "TL");
    els[els.size] = sq_marker(player, "right",  "top",    20, 20, 2.0, "TR");
    els[els.size] = sq_marker(player, "left",   "bottom", 20, 20, 2.0, "BL");
    els[els.size] = sq_marker(player, "right",  "bottom", 20, 20, 2.0, "BR");
    els[els.size] = sq_marker(player, "center", "middle",  0,  0, 2.0, "C");
    els[els.size] = sq_tick(player, -300);
    els[els.size] = sq_tick(player, -150);
    els[els.size] = sq_tick(player,    0);
    els[els.size] = sq_tick(player,  150);
    els[els.size] = sq_tick(player,  300);
    wait 7.0;
    s settext( "P3 ANCHOR 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_marker(player, ha, va, x, y, scale, text)
{
    e = sq_elem(player, x, y, scale, ha, va, "center", 1003);
    if (ha == "left")  e.alignx = "left";
    if (ha == "right") e.alignx = "right";
    e settext( text );
    e.color = (1, 0.82, 0.35);
    return e;
}

sq_tick(player, x)
{
    e = sq_elem(player, x, 200, 1.0, "center", "middle", "center", 1003);
    if (x < 0) e settext( "T" + x );
    else e settext( "T+" + x );
    return e;
}

// P4 — destroy, recreate on the same anchor, empty text, reuse.
page_destroy()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P4 DESTROY S1");
    a = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    a settext( "GEN1 ALIVE" );
    wait 2.0;
    s settext( "P4 DESTROY S2" );
    a.alpha = 0;
    a destroy();
    b = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    b.color = (1, 0.82, 0.35);
    b settext( "GEN2 AFTER DESTROY" );
    wait 2.0;
    s settext( "P4 DESTROY S3" );
    c = sq_elem(player, 0, 165, 1.5, "center", "middle", "center", 1003);
    c settext( "GEN3 THIRD" );
    wait 2.0;
    s settext( "P4 DESTROY S4" );
    b settext( "" );              // empty text must leave nothing painted
    wait 2.0;
    s settext( "P4 DESTROY S5" );
    d = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    d.color = (1, 0.3, 0.3);
    d settext( "GEN4 REUSE" );
    wait 2.0;
    sq_drop_one( a );
    sq_drop_one( b );
    sq_drop_one( c );
    sq_drop_one( d );
    sq_drop_one( s );
}

// P5 — the engine's own metric next to the drawn glyphs.
page_width()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P5 WIDTH 10");
    els = [];
    els[els.size] = sq_width_row(player, top() + 0 * step(), 0.50, "W0.50 ");
    els[els.size] = sq_width_row(player, top() + 1 * step(), 1.00, "W1.00 ");
    els[els.size] = sq_width_row(player, top() + 2 * step(), 2.00, "W2.00 ");
    wait 7.0;
    s settext( "P5 WIDTH 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_width_row(player, y, scale, token)
{
    e = sq_elem(player, edge(), y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    w = e gettextwidth();
    e settext( token + "W=" + w + " " + witness() );
    return e;
}

// P6 — 40 elements in one category: does the client cap drop any?
page_pool()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P6 POOL 10");
    els = [];
    for (i = 0; i < 40; i++)
    {
        x = -300 + (i % 10) * 66;
        y = -180 + int( i / 10 ) * 60;
        e = sq_elem(player, x, y, 1.0, "center", "middle", "center", 1003);
        e settext( "E" + i );
        els[els.size] = e;
    }
    wait 7.0;
    s settext( "P6 POOL 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}
