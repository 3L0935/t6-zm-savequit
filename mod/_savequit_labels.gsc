// T6 Save & Quit — the on-screen name of a save.
//
// A save is identified by its launch identity, which the store encodes as
// "<asset.size>_<asset>_<mode.size>_<mode>_<location.size>_<location>". The
// asset alone cannot name a save any more: zm_transit carries the bus run and
// every survival zone, so two saves with the same asset would read the same.
//
// This module is the only place that turns a stored identity into a label. The
// panel list and the choice header both call it; there is no second lookup and
// no dvar read (the identity is already in the index row).
//
// An unknown combination falls back to the asset display the panel used before
// identities existed (uppercase, no leading "zm_", underscores as spaces). It
// never guesses a zone name.

// ASCII digit. Kept local instead of calling _savequit_json::ord: the provider
// includes diag and this module, and json + diag must never meet in one script
// (the two fail() definitions differ).
digit(c)
{
    for (i = 0; i < 10; i++)
        if (c == getsubstr("0123456789", i, i + 1)) return 1;
    return 0;
}

// One "<length>_<text>" component at `start`, or undefined when the key does
// not hold one. `next` is the index of the separator (or the key length for the
// last component).
field(key, start)
{
    end = start;
    while (end < key.size && getsubstr(key, end, end + 1) != "_")
    {
        if (!digit(getsubstr(key, end, end + 1))) return undefined;
        end = end + 1;
    }
    if (end == start || end >= key.size) return undefined;
    length = int(getsubstr(key, start, end));
    if (length < 1 || length > 64) return undefined;
    to = end + 1 + length;
    if (to > key.size) return undefined;
    if (to < key.size && getsubstr(key, to, to + 1) != "_") return undefined;
    out = spawnstruct();
    out.text = getsubstr(key, end + 1, to);
    out.next = to;
    return out;
}

// The three components of a slot key, or undefined for a key that is not an
// identity (a historical map-only id, a foreign value).
launch(key)
{
    if (!isdefined(key) || !key.size) return undefined;
    asset = field(key, 0);
    if (!isdefined(asset)) return undefined;
    mode = field(key, asset.next + 1);
    if (!isdefined(mode)) return undefined;
    location = field(key, mode.next + 1);
    if (!isdefined(location)) return undefined;
    if (location.next != key.size) return undefined;
    out = spawnstruct();
    out.asset = asset.text;
    out.mode = mode.text;
    out.location = location.text;
    return out;
}

// The zone a known combination names, or "" when this table has no row.
zone(key)
{
    l = launch(key);
    if (!isdefined(l)) return "";
    if (l.asset != "zm_transit") return "";
    if (l.mode == "zclassic")
    {
        if (l.location == "transit") return "TRANZIT";
        return "";
    }
    if (l.mode != "zstandard") return "";
    if (l.location == "transit") return "BUS DEPOT";
    if (l.location == "town") return "TOWN";
    if (l.location == "farm") return "FARM";
    if (l.location == "diner") return "DINER";
    return "";
}

// The pre-identity display: an asset name as the panel showed it. Kept verbatim
// as the fallback so an unknown or modded map never gets an invented label.
asset_label(asset)
{
    if (!isdefined(asset) || !asset.size) return "";
    text = toupper(asset);
    if (text.size > 3 && getsubstr(text, 0, 3) == "ZM_") text = getsubstr(text, 3, text.size);
    out = "";
    for (i = 0; i < text.size; i++)
    {
        c = getsubstr(text, i, i + 1);
        if (c == "_") out = out + " ";
        else out = out + c;
    }
    return out;
}

// The label for one save: its zone when the identity names one, its asset
// display otherwise.
map_label(key, asset)
{
    text = zone(key);
    if (text.size) return text;
    return asset_label(asset);
}
