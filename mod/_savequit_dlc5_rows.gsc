// DLC5 (Zombies Declassified, Logo2K/Fr0sty 2.0.5): the nine-row table.
//
// One row per map. The shared base of the nine (stock power primitive, stock
// doors, no buildables: research/adapter-families.md §2.2, D1-D4) is the
// generic core; a row only says what that base misses on its own map. The
// interpreter is _savequit_dlc5; design and evidence: research/dlc5-adapter.md.
//
// Fields:
//   power     how the map's own switch reaches `power_on`:
//             "auto"      the map calls the stock primitive itself at
//                         start_zombie_round_logic; the row replays nothing;
//             "primitive" the switch thread calls the stock primitive: the row
//                         calls it once through _savequit_power::primitive;
//             "flags"     the switch thread only sets `flags`; the map's own
//                         listener then calls the primitive. The row sets the
//                         same flags and never calls the primitive (a second
//                         call would double the map's own).
//   flags     ";" list, "flags" rows only.
//   tail      ";" list of the work the switch thread does after `trigger`
//             that the base skips, one op per item (_savequit_dlc5::run):
//             delete <targetname> | notify <event> | flag <name> | frame |
//             exploder <n> | connect <zone a> <zone b> <one_way> |
//             available <targetname> | unbump <script_label>.
//   machines  how the perk machines come on: "listener" (the map's own
//             power_on listener sends the notifies, the base reaches it),
//             "tail" (the notifies are in the tail above), "fixed" (no
//             producer in the recovered bodies), "random" (the layout is drawn
//             at load: named, never replayed).
//   entities  ";" list of the map's own state no row replays, named in the
//             restore report.
//   cosmetic  ";" list of switch-thread dressing not replayed (lever, sparks,
//             sounds, voice): named once the power replay ran.
//
// Bodies are [pc-bc] gsc-tool decompiles of the package the phone loads
// (byte-identical PC/device, research/dlc5-reextraction.md §1), cited by the
// keys of research/adapter-families.md §2.2: D/<map>/ =
// artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/source/maps/mp/,
// A/ = artifacts/dlc5/. Line numbers are those of the cited file.

rows()
{
    // A plain array argument is not shared on the T6Requiem VM, so the builder
    // carries it in a struct, like _savequit_registry::entries.
    t = spawnstruct();
    t.rows = [];

    // Nacht der Untoten. Automatic power: A/extraction-probe/nacht-final/
    // source/maps/mp/zm_prototype.gsc:68-70 (flag_wait start_zombie_round_logic,
    // notify tombstone_on, primitive). No switch, nothing after it.
    r = row(t, "zm_prototype", "Nacht der Untoten", "auto", "");
    r.tail = "";
    r.machines = "fixed";
    r.entities = "cabinet";

    // Verrueckt. Tail switch: A/reextraction/assembly/zm_asylum.gscasm
    // master_electric_switch 3403-3749: primitive at 3498, then notify
    // switch_flipped 3501, disable_bump_trigger(switch_door_trig) 3505,
    // flag electric_switch_used 3582, trigger delete, gas_access is_available
    // 3591-3623, notify master_switch_activated 3647, the four perk notifies
    // 3704-3725, exploder(101).
    r = row(t, "zm_asylum", "Verrueckt", "primitive", "");
    r.tail = "notify switch_flipped;unbump switch_door_trig;flag electric_switch_used;delete use_master_switch;available gas_access;notify master_switch_activated;notify sleight_on;frame;notify revive_on;frame;notify doubletap_on;frame;notify juggernog_on;exploder 101";
    r.machines = "tail";
    r.entities = "box-location";
    r.cosmetic = "lever;sparks;generator-fx;lights;pa-system";

    // Shi No Numa. Automatic power: D/sumpf/zm_sumpf.gsc:121-128. Machines
    // drawn into four slots at load (D/sumpf/zm_sumpf_perks.gsc:8-57) and
    // revealed per hut (:62-86, :241-284).
    r = row(t, "zm_sumpf", "Shi No Numa", "auto", "");
    r.tail = "";
    r.machines = "random";
    r.entities = "zipline;hut-reveal";

    // Der Riese. Tail switch: D/factory/zm_factory.gsc:654-683, primitive at
    // :676, then wait_network_frame, exploder(600), trigger delete, and the
    // two zone links :677-682. Bridges are a power_on listener (:418-448).
    r = row(t, "zm_factory", "Der Riese", "primitive", "");
    r.tail = "frame;exploder 600;delete use_power_switch;connect outside_east_zone outside_south_zone 0;connect outside_west_zone outside_south_zone 1";
    r.machines = "fixed";
    r.entities = "teleporters;pack-door";
    r.cosmetic = "lever;sparks";

    // Kino der Toten. Listener: A/reextraction/source/zm_theater.gsc:422-460;
    // the switch thread deletes its trigger, then calls the primitive.
    r = row(t, "zm_theater", "Kino der Toten", "primitive", "");
    r.tail = "delete use_elec_switch";
    r.machines = "listener";
    r.entities = "teleporter";

    // Five. The switch only sets power_on; the listener calls the primitive:
    // D/pentagon/zm_pentagon.gsc:290-324.
    r = row(t, "zm_pentagon", "Five", "flags", "power_on");
    r.tail = "delete use_elec_switch";
    r.machines = "listener";
    r.entities = "elevators;thief-rounds;defcon;trap-pieces";

    // Ascension. Listener: A/reextraction/source/zm_cosmodrome.gsc:539-573;
    // trigger delete, primitive, zmb_poweron_front sound.
    r = row(t, "zm_cosmodrome", "Ascension", "primitive", "");
    r.tail = "delete use_elec_switch";
    r.machines = "listener";
    r.entities = "landers;rocket;power-cells";
    r.cosmetic = "sound";

    // Shangri-La. Two switches, each only sets its *_switch_pulled flag
    // (D/temple/zm_temple_power.gsc:36-55); the map's own chain rotates both
    // levers, then calls the primitive (:67-85); on_power_on back-fills both
    // flags and sends the machines' notifies (:87-122). Machines drawn at load
    // (A/reextraction/source/zm_temple.gsc:88, 626-677).
    r = row(t, "zm_temple", "Shangri-La", "flags", "left_switch_pulled;right_switch_pulled");
    r.tail = "delete power_trigger_left;delete power_trigger_right";
    r.machines = "random";
    r.entities = "minecart;geysers;maze";
    r.cosmetic = "voice";

    // Moon. Listener: D/moon/zm_moon.gsc:1203-1252; trigger delete, primitive,
    // voice. Airlocks are not stock zombie_door triggers
    // (D/moon/zm_moon_utility.gsc:15-35,147-160); A51 machine picked at load.
    r = row(t, "zm_moon", "Moon", "primitive", "");
    r.tail = "delete use_elec_switch";
    r.machines = "random";
    r.entities = "airlocks;excavators;no-mans-land";
    r.cosmetic = "voice";

    return t.rows;
}

row(t, asset, name, power, flags)
{
    r = spawnstruct();
    r.asset = asset;
    r.name = name;
    r.power = power;
    r.flags = flags;
    r.tail = "";
    r.machines = "";
    r.entities = "";
    r.cosmetic = "";
    t.rows[t.rows.size] = r;
    return r;
}

// The row of an asset; undefined for any map outside the table.
row_for(asset)
{
    if (!isdefined(asset)) return undefined;
    all = rows();
    for (i = 0; i < all.size; i++)
        if (all[i].asset == asset) return all[i];
    return undefined;
}

// A ";" list as an array; an empty string is an empty list.
list(text)
{
    if (!isdefined(text) || !text.size) return [];
    return strtok(text, ";");
}
