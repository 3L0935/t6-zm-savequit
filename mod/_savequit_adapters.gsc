// Optional per-map replay for state the generic core cannot re-apply.
//
// Contract, consumed by _savequit_restore:
//   {
//     name: "..."                 // diagnostic only
//     restore_power: ::fn         // self = player; replays the map's own sequence
//     craftable_known: ::fn       // (id) -> 1 when this map owns the saved id
//     restore_craftables: ::fn    // (player, ids) rebuilds the built items
//   }
//
// The core never branches on a map name: it asks this dispatcher for an adapter
// and reports every saved field the adapter does not cover. Without an adapter,
// power, craftables and character identity are left manual and named in
// level.sq_restore_report.unsupported; they are never half-applied.
adapter(map)
{
    if (!isdefined(map)) return undefined;
    // v1 has no installed adapter. TranZit power is a station/switch sequence
    // owned by zm_transit_power.gsc and its buildables are map entities, so
    // replaying the generic power_on flag there would be a half-apply (see
    // research/stock-maps.md §TranZit).
    return undefined;
}
