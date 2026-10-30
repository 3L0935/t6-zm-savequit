// Panel rendering probe: entry point.
//
// Built only by tools/probe/panel.sh, never shipped in mod/. The probe script
// seeds two saves from the schema's own fallbacks and opens the two panel
// surfaces; see tools/probe/panel/README.md for the run protocol.

main()
{
}

init()
{
    level thread scripts\zm\zzz_sq_panel::sq_panel_probe();
}
