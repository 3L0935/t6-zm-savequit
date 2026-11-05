// Shared player lookups for the entry, the resume hook and the map adapters.
//
// `get_players()` is a stock *script* helper (`maps/mp/_utility.gsc`:
// `players = getplayers(); return players;`), not a builtin: the Android guest
// has no `get_players` row, so a mod script that calls it does not resolve on
// the phone. `getplayers()` is the builtin the stock helper wraps (guest table
// row 0x1ed8210, PC 0xd42d90, builtin 0x2ae) and it exists on both targets.
//
// It yields one element per connected client, so solo has exactly one and there
// is no duplicate to filter. The isdefined/size guard covers a build that
// returns undefined instead of an empty array when no client exists.
//
// Callers `#include scripts\zm\_savequit_players;` and call these bare names.
// One definition, so the entry, the resume hook and transit cannot drift.

sq_players()
{
    players = getplayers();
    if (!isdefined( players ) || !players.size) return undefined;
    return players;
}

sq_first_player()
{
    players = sq_players();
    if (!isdefined( players )) return undefined;
    return players[0];
}

// The solo map adapters replay one player. A co-op level is not a solo player,
// so an adapter that needs the solo contract refuses instead of picking one.
sq_solo_player()
{
    players = sq_players();
    if (!isdefined( players ) || players.size != 1) return undefined;
    return players[0];
}
