// Origins (zm_tomb) elemental staffs for the offline runner
// (tools/lib/gsc_offline.js, tombWorld): the stock threads and bodies the staff
// capture (mod/_savequit_tomb_staffs.gsc) reads and the staff replay
// (_savequit_tomb_staffs_replay.gsc, _savequit_tomb_staffs_charger.gsc) drives,
// reduced to their observable effects. A model, not the stock code: every
// branch cites the body it stands for. Map: research/tomb-save-points.md.
//
// O/ = artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/, OZ/ = O/zombies/.
//   pieces    stubs of elemental_staff_<e> (O/zm_tomb_craftables.gsc:222-326):
//             parts shared with a world clientfield, gems not shared;
//             player_take_piece (OZ/_zm_craftables.gsc:667-703) with the
//             onpickup bodies (craftables:654-708) and piece_unspawn (OZ:981-995);
//   threads   the four one-shot drop threads (main_quest:551-612 plinths,
//             :624-644 Panzer, :696-751 biplane, :782-816 church, :888-903 ice);
//   craft     player_craft / player_finish_craftable (OZ:1461-1585) and
//             staff_fullycrafted with its `inused` guard (craftables:776-798);
//   charger   staff_upgrade_watch -> place_staff_in_charger ->
//             waittill_staff_inserted (main_quest:419-429, :965-1041),
//             staff_charger_check (:1111-1137), spawn_upgraded_staff_triggers
//             (:1162-1188), watch_for_player_pickup_staff (:479-518),
//             staff_upgraded_reload_monitor (:1191-1230);
//   owner     set_player_staff / clear_player_staff (craftables:1333-1376),
//             update_staff_accessories (zm_tomb_utility.gsc:1639-1721),
//             track_staff_weapon_respawn (craftables:1243-1331),
//             watch_staff_usage on weapon_change (zm_tomb_utility.gsc:611-664).
// Ammo defaults: the W/ dump of research/tomb-staffs-s2.md §8.
//
// Every stock contract a replay can break is recorded as a `violation` (a
// later real event would dereference a deleted model, reward a piece twice,
// shift the dig index, ...), so a test can show the guard that prevents it.
//
// cfg.staffs knobs:
//   live {element: {stage, q, parts: [u, m, l], gem, tp, charges, held_ammo,
//         book}}  the original run, driven through this model before capture
//   revealed [fire_lower | fire_middle | fire_upper | water_<slot>]
//   in_flight, crafting <e>, charge_tick <e>, transit <e>, alt_mode <e>,
//   gem_dropped <e>, held_twice   one capture-refusal signal each
//   fn_absent <name>   getfunction finds no stock body of that name
//   no_church_box, ice_unassigned, charge_dead, pickup_dead, weapon_limit
//   misses [lower, middle, upper]   live water num_misses
//   pickup_delay       seconds before an upgraded pickup listens (stock 0.65)
const ELEMENTS = ['fire', 'air', 'lightning', 'water'];
const PUZZLE = {fire: 'fire', air: 'air', lightning: 'electric', water: 'ice'};
const SHORT = {upper_staff: 'ustaff', middle_staff: 'mstaff', lower_staff: 'lstaff', gem: 'gem'};
const PARTS = ['upper_staff', 'middle_staff', 'lower_staff'];
const AMMO = {staff_fire_zm: [9, 90], staff_air_zm: [3, 40], staff_lightning_zm: [12, 120],
  staff_water_zm: [6, 60], staff_fire_upgraded_zm: [12, 120], staff_air_upgraded_zm: [6, 60],
  staff_lightning_upgraded_zm: [18, 180], staff_water_upgraded_zm: [9, 90], staff_revive_zm: [1, 3]};
const isStaff = name => typeof name === 'string' && /^staff_\w+_zm$/.test(name) && !name.includes('_melee_') && name !== 'staff_revive_zm';

function world(out, cfg, log, h) {
  const {ctx, fields, setField, flagSet, flagClear, at, onLevel, levelEvent, flagHooks} = h;
  const level = out.level;
  const player = out.player;
  const sc = cfg.staffs || {};
  const violations = [];
  const events = [];
  const violate = (...what) => { violations.push(what); log.push(['violation', ...what]); };
  const note = (...what) => { events.push(what); log.push(['tomb_staff', ...what]); };
  for (const e of ELEMENTS) {
    for (const f of ['staff_' + e + '_zm_enabled', 'charger_ready_' + (ELEMENTS.indexOf(e) + 1)])
      if (level.flag[f] === undefined) level.flag[f] = 0;
  }
  for (const f of ['ee_all_staffs_upgraded', 'any_crystal_picked_up', 'start_zombie_round_logic'])
    if (level.flag[f] === undefined) level.flag[f] = 0;
  level.flag.start_zombie_round_logic = 1;

  // --- the player's weapons ---------------------------------------------------
  // giveweapon: a staff is a primary and comes with its asset ammo; the revive
  // staff is an `item` (W/), kept out of the primaries.
  const give = player.giveweapon;
  player.giveweapon = (name, ...rest) => {
    give(name, ...rest);
    if (isStaff(name) && name !== 'staff_revive_zm' && !player.getweaponslistprimaries().includes(name))
      out.primaries().push(name);
    if (AMMO[name] && !(player.getweaponammoclip(name) !== undefined)) out.ammo()[name] = AMMO[name].slice();
  };
  player.takeweapon = name => {
    log.push(['takeweapon', name]);
    const held = out.held();
    if (held.includes(name)) held.splice(held.indexOf(name), 1);
    const primaries = out.primaries();
    if (primaries.includes(name)) primaries.splice(primaries.indexOf(name), 1);
    delete out.ammo()[name];
    if (player.current_weapon === name) {
      player.current_weapon = primaries[0] || 'none';
      weaponChange(player.current_weapon);
    }
  };
  const priorSwitch = player.switchtoweaponimmediate;
  player.switchtoweaponimmediate = name => {
    priorSwitch(name);
    player.current_weapon = name;
    weaponChange(name);
  };
  player.getcurrentweapon = () => player.current_weapon || 'none';
  const holds = name => out.held().includes(name);
  const upgradedHeld = () => ELEMENTS.map(e => 'staff_' + e + '_upgraded_zm').find(holds);
  // watch_staff_usage (zm_tomb_utility.gsc:611-664): an upgraded staff without
  // the revive staff is taken on weapon_change, a revive staff alone too.
  const weaponChange = weapon => {
    const up = upgradedHeld();
    const revive = holds('staff_revive_zm');
    if (up && !revive) { note('staff_usage_took', up); player.takeweapon(up); }
    else if (!up && revive) player.takeweapon('staff_revive_zm');
  };

  // --- registry ---------------------------------------------------------------
  const byElement = {};
  for (const s of level.a_elemental_staffs) {
    const e = s.element;
    const n = ELEMENTS.indexOf(e) + 1;
    s.weapname = 'staff_' + e + '_zm';
    s.enum = n;
    s.quest_clientfield = 'quest_state' + n;
    s.charger = {charges_received: 0, is_inserted: 0, is_charged: 0, origin: [n * 300, 0, -700]};
    // main_quest:126-138: the base staffs inherit the last upgraded staff's
    // clip/max of the init loop (water upgraded).
    s.prev_ammo_clip = AMMO.staff_water_upgraded_zm[0];
    s.prev_ammo_stock = AMMO.staff_water_upgraded_zm[1];
    const up = 'staff_' + e + '_upgraded_zm';
    s.upgrade = {element: e, enum: n, weapname: up, base_weapname: s.weapname, melee: 'staff_' + e + '_melee_zm',
      charger: s.charger, prev_ammo_clip: AMMO[up][0], prev_ammo_stock: AMMO[up][1], downgrade: s};
    byElement[e] = s;
  }
  const staffOf = weapon => Object.values(byElement).find(s => s.weapname === weapon || s.upgrade.weapname === weapon);
  const stubs = {};
  for (const e of ELEMENTS) {
    const craftable = level.zombie_include_craftables?.['elemental_staff_' + e];
    if (!craftable) continue;
    for (const stub of craftable.a_piecestubs) {
      stub.is_shared = stub.piecename === 'gem' ? 0 : 1;
      if (stub.is_shared) stub.client_field_id = 'piece_staff_zm_' + SHORT[stub.piecename] + '_' + e;
      const home = [ELEMENTS.indexOf(e) * 1000 + PARTS.indexOf(stub.piecename) * 100, 500, 0];
      stub.origin = home.slice();
      if (stub.piecespawn) {
        stub.piecespawn.model = {origin: home.slice(), ghosted: true};
        stub.piecespawn.craftablename = stub.craftablename;
        stub.piecespawn.piecename = stub.piecename;
      }
      (stubs[e] ||= {})[stub.piecename] = stub;
    }
  }
  const stubOf = (e, piece) => stubs[e] && stubs[e][piece];
  // Biplane home (main_quest:701-704): the model sinks 500 below it at load.
  const biplane = stubOf('fire', 'middle_staff');
  if (biplane && biplane.piecespawn) biplane.piecespawn.model.origin[2] = biplane.origin[2] - 500;
  // Gem home: under the plinth (main_quest:554-556).
  const plinths = ELEMENTS.map((e, i) => ({targetname: 'crystal_plinth' + (i + 1),
    origin: [i * 1000, 900, -78], v_start: [i * 1000, 900, -78]}));
  for (const e of ELEMENTS) {
    const gem = stubOf(e, 'gem');
    if (!gem) continue;
    gem.origin = plinths[ELEMENTS.indexOf(e)].origin.slice();
    if (gem.piecespawn) gem.piecespawn.model.origin = gem.origin.slice();
  }
  const staffModels = Object.fromEntries(ELEMENTS.map(e => ['craftable_staff_' + e + '_zm',
    {targetname: 'craftable_staff_' + e + '_zm', ghosted: true,
     ghost() { this.ghosted = true; }, show() { this.ghosted = false; }}]));
  level.n_staffs_crafted = 0;
  level.staffs_charged = 0;
  level.staff_part_count = Object.fromEntries(ELEMENTS.map(e => ['elemental_staff_' + e, 3]));
  level.zombie_craftablestubs = Object.fromEntries(ELEMENTS.map(e => ['elemental_staff_' + e, {str_taken: '&ZM_TOMB_BO'}]));
  level.a_uts_craftables = ELEMENTS.filter(e => stubs[e]).map(e => {
    const uts = {equipname: 'elemental_staff_' + e, weaponname: 'staff_' + e + '_zm', origin: [0, 0, -722],
      persistent: 1, crafted: 0};
    uts.craftablespawn = {craftable_name: uts.equipname, stub: uts,
      a_piecespawns: Object.values(stubs[e]).map(s => s.piecespawn).filter(Boolean)};
    uts.craftablestub = {name: uts.equipname, onfullycrafted: fullyCrafted(e)};
    return uts;
  });
  // The church box of the fire upper reward (main_quest:805-813) and the
  // ice dig array (:888-903).
  level.a_uts_challenge_boxes = sc.no_church_box ? [] : [{str_location: 'church_capture', origin: [7, 7, 7]}];
  const ice = ['lower_staff', 'middle_staff', 'upper_staff'].map(p => stubOf('water', p)).filter(Boolean);
  level.ice_staff_pieces = ice.slice();
  if (!sc.ice_unassigned && ice.length === 3) {
    ice[0].zone_substr = 'bunker'; ice[1].zone_substr = 'nml'; ice[2].zone_substr = 'village';
    ice[2].num_misses = 2;
  }
  (sc.misses || []).forEach((n, i) => { if (ice[i] && n !== null) ice[i].num_misses = n; });

  // --- one-shot threads ----------------------------------------------------------
  const lower = stubOf('fire', 'lower_staff');
  let mechzListening = true;
  onLevel('mechz_killed', origin => {
    if (!mechzListening || !lower || !lower.piecespawn) return;
    mechzListening = false;
    const piece = lower.piecespawn;
    piece.canmove = 1;
    if (piece.model) piece.model.origin = [origin[0], origin[1], origin[2] + 32];
    note('mechz_piece_revealed');
  });
  const upper = stubOf('fire', 'upper_staff');
  let churchListening = true;
  onLevel('zone_captured_by_player', zone => {
    if (!churchListening || zone !== 'zone_church') return;
    churchListening = false;
    levelEvent('staff_piece_capture_complete');
    const box = level.a_uts_challenge_boxes.find(b => b.str_location === 'church_capture');
    if (!box) { note('church_thread_no_box'); return; }
    box.s_staff_piece = upper;
    note('church_box_open');
    if (upper.piecespawn.in_shared_inventory || upper.piecespawn.crafted) violate('church_double_reward');
  });
  onLevel('player_teleported', (who, n) => {
    const plinth = plinths[n - 1];
    if (!plinth || plinth.origin[2] > plinth.v_start[2] + 1) return;
    plinth.origin = [plinth.origin[0], plinth.origin[1], plinth.v_start[2] + 38];
    note('plinth_raised', n);
  });

  // --- stock bodies ------------------------------------------------------------
  // player_take_piece for staff pieces (OZ:667-703, onpickup bodies).
  const takeStaffPiece = (who, piece, setup) => {
    const stub = piece.piecestub;
    const e = stub.craftablename.replace('elemental_staff_', '');
    if (piece.in_shared_inventory || piece.crafted) violate('double_take', e, stub.piecename);
    if (!setup) {
      if (stub === lower && !piece.canmove) violate('mechz_thread_armed');
      if (stub === upper && churchListening) note('church_thread_armed');
      if (e === 'water' && level.ice_staff_pieces.includes(stub)) violate('ice_in_array', stub.piecename);
      if (stub.piecename === 'gem') {
        const plinth = plinths[ELEMENTS.indexOf(e)];
        if (!(plinth.origin[2] > plinth.v_start[2] + 1)) violate('gem_before_teleport', e);
      }
    }
    if (!stub.is_shared && who.current_craftable_piece) {
      const other = who.current_craftable_piece;
      other.model = {origin: (who.origin || [0, 0, 0]).slice()};
      who.current_craftable_piece = undefined;
      note('drop_piece', other.piecename);
    }
    if (stub.is_shared) {
      level.num_staffpieces_picked_up[stub.craftablename] = (level.num_staffpieces_picked_up[stub.craftablename] || 0) + 1;
      level.staff_part_count[stub.craftablename]--;
      setField(stub.client_field_id, 1);
      piece.in_shared_inventory = 1;
    } else {
      const n = ELEMENTS.indexOf(e) + 1;
      setField('quest_state' + n, 2);
      setField('piece_staff_zm_gem_' + e, 1);
      setField('staff_player1', n);
      who.crystal_id = n;
      who.current_craftable_piece = piece;
    }
    piece.model = undefined;
    note('take_piece', e, stub.piecename);
  };
  // player_craft (OZ:1461-1541) on a staff craftablespawn, self = player.
  const playerCraft = function (spawn) {
    const who = ctx.self;
    const e = spawn.craftable_name.replace('elemental_staff_', '');
    for (const piece of spawn.a_piecespawns) {
      if (piece === who.current_craftable_piece) piece.crafted = 1;
      else if (piece.in_shared_inventory) { piece.crafted = 1; piece.in_shared_inventory = 0; }
    }
    if (who.current_craftable_piece && who.current_craftable_piece.crafted) who.current_craftable_piece = undefined;
    note('player_craft', e);
    if (spawn.a_piecespawns.every(p => p.crafted)) {
      spawn.crafted = 1;
      spawn.stub.crafted = 1;
      (level.craftables_crafted ||= {})[spawn.craftable_name] = 1;
    } else violate('craft_incomplete', e);
  };
  // staff_fullycrafted (craftables:776-798), self = the pedestal stub.
  function fullyCrafted(e) {
    return function () {
      const model = staffModels['craftable_staff_' + e + '_zm'];
      note('staff_fullycrafted', e);
      if (!model.inused) {
        model.show();
        model.inused = 1;
        level.n_staffs_crafted++;
        if (level.n_staffs_crafted === 4) flagSet('ee_all_staffs_crafted');
      }
      setField('quest_state' + (ELEMENTS.indexOf(e) + 1), 3);
      return 1;
    };
  }
  // update_staff_accessories (zm_tomb_utility.gsc:1639-1721).
  const accessories = (who, n) => {
    let melee = 'knife_zm';
    if (n) {
      const s = byElement[ELEMENTS[n - 1]];
      if (s.charger.is_charged) melee = s.upgrade.melee;
    }
    const current = who.current_melee_weapon || 'knife_zm';
    if (current !== melee) {
      player.takeweapon(current);
      player.giveweapon(melee);
      who.current_melee_weapon = melee;
    }
    const revive = holds('staff_revive_zm');
    const up = player.getweaponslistprimaries().find(w => w.includes('_upgraded_zm'));
    if (revive && !up) player.takeweapon('staff_revive_zm');
    else if (!revive && up) {
      player.giveweapon('staff_revive_zm');
      const s = n ? byElement[ELEMENTS[n - 1]] : undefined;
      if (s && s.upgrade.revive_ammo_stock !== undefined) {
        out.ammo().staff_revive_zm = [s.upgrade.revive_ammo_clip, s.upgrade.revive_ammo_stock];
      }
    }
  };
  // set_player_staff / clear_player_staff (craftables:1333-1376).
  const setPlayerStaff = (weapon, who) => {
    const s = staffOf(weapon);
    s.e_owner = who;
    who.staff_enum = s.enum;
    setField('staff_player1', s.enum);
    accessories(who, s.enum);
    note('set_player_staff', s.element);
  };
  const clearPlayerStaff = (weapon, owner) => {
    const s = staffOf(weapon);
    if (owner && s.e_owner && owner !== s.e_owner) return;
    owner = owner || s.e_owner;
    if (owner && owner.staff_enum === s.enum) {
      owner.staff_enum = 0;
      setField('staff_player1', 0);
      accessories(owner, 0);
    }
    s.e_owner = undefined;
  };
  // track_staff_weapon_respawn (craftables:1243-1331): one loop per `self`, a
  // new call ends the previous one (`kill_track_staff_weapon_respawn`).
  const loops = new Map();
  const trackRespawn = (self, who) => {
    const token = {};
    loops.set(self, token);
    const weapon = self.weaponname || self.weapname;
    const s = staffOf(weapon);
    flagClear(s.weapname + '_enabled');
    const tick = () => {
      if (loops.get(self) !== token) return;
      let has = 0;
      if (s.charger.is_inserted) has = 1;
      else {
        if (holds(s.weapname)) {
          s.prev_ammo_clip = player.getweaponammoclip(s.weapname);
          s.prev_ammo_stock = player.getweaponammostock(s.weapname);
          has = 1;
        }
        if (holds(s.upgrade.weapname)) {
          s.upgrade.prev_ammo_clip = player.getweaponammoclip(s.upgrade.weapname);
          s.upgrade.prev_ammo_stock = player.getweaponammostock(s.upgrade.weapname);
          has = 1;
        }
        if (has && holds('staff_revive_zm')) {
          s.upgrade.revive_ammo_clip = player.getweaponammoclip('staff_revive_zm');
          s.upgrade.revive_ammo_stock = player.getweaponammostock('staff_revive_zm');
        }
      }
      if (has) { at(0.5, tick); return; }
      loops.delete(self);
      if (!holds(s.weapname) && !holds(s.upgrade.weapname)) {
        staffModels['craftable_' + s.weapname].show();
        flagSet(s.weapname + '_enabled');
      }
      clearPlayerStaff(s.weapname, who);
      note('respawn_loop_end', s.element);
    };
    at(0.5, tick);
  };
  // A tomb unitrigger stub; `mode` is what the thread waiting on it does.
  const chargerStub = (s, staff) => {
    const stub = {origin: s.charger.origin.slice(), radius: 120, mode: 'insert', staff};
    stub.notify = function (event, who) {
      if (event !== 'trigger') return;
      note('stub_trigger', staff.element, stub.mode);
      if (stub.mode === 'insert') insert(stub, who);
      else if (stub.mode === 'pickup' || stub.mode === 'refill') pickup(stub, who);
      else note('trigger_lost', staff.element);
    };
    return stub;
  };
  // place_staff_in_charger (main_quest:965-979), self = base or upgraded.
  const placeInCharger = staff => {
    flagSet('charger_ready_' + staff.enum);
    staff.charge_trigger = chargerStub(byElement[staff.element], staff);
  };
  // waittill_staff_inserted (main_quest:1007-1041).
  const insert = (stub, who) => {
    const staff = stub.staff;
    if (!holds(staff.weapname)) return;
    player.takeweapon(staff.weapname);
    staff.charger.is_inserted = 1;
    clearPlayerStaff(staff.weapname);
    stub.mode = 'off';
    note('staff_inserted', staff.element, staff.weapname);
    // staff_upgraded_reload_monitor: the refill pickup on the old stub.
    if (staff.weapname.includes('_upgraded_zm')) staff.trigger.mode = 'refill';
  };
  // staff_charger_check (main_quest:1111-1137) for one base staff.
  const chargerCheck = s => {
    const tick = () => {
      if (s.charger.charges_received >= 20 && !sc.charge_dead) {
        at(0.5, () => {
          s.charger.is_charged = 1;
          s.charger.full = 1;
          setField(s.quest_clientfield, 4);
          level.staffs_charged++;
          if (level.staffs_charged === 4) flagSet('ee_all_staffs_upgraded');
          note('staff_charged', s.element);
          // spawn_upgraded_staff_triggers (:1162-1176).
          s.upgrade.trigger = s.charge_trigger;
          s.charge_trigger.mode = 'off';
          if (!sc.pickup_dead) at(sc.pickup_delay ?? 0.65, () => { s.charge_trigger.mode = 'pickup'; });
        });
        return;
      }
      at(1.0, tick);
    };
    at(1.0, tick);
  };
  for (const s of Object.values(byElement)) {
    (flagHooks['staff_' + s.element + '_zm_upgrade_unlocked'] ||= []).push(() => {
      placeInCharger(s);
      chargerCheck(s);
    });
  }
  // watch_for_player_pickup_staff (main_quest:479-518) and, for a refill, the
  // tail of staff_upgraded_reload_monitor (:1215-1230).
  const limit = () => sc.weapon_limit ?? 2;
  const pickup = (stub, who) => {
    const s = byElement[stub.staff.element];
    const up = s.upgrade;
    const primaries = player.getweaponslistprimaries();
    const hasStaff = primaries.some(isStaff);
    const current = player.getcurrentweapon();
    if (hasStaff && !isStaff(current)) { note('pickup_refused_has_staff', s.element); return; }
    if (primaries.length > limit() - 1 || isStaff(current)) {
      note('pickup_took', current);
      player.takeweapon(current);
    }
    const refill = stub.mode === 'refill';
    stub.mode = 'off';
    player.giveweapon(up.weapname);
    player.current_weapon = up.weapname;
    out.ammo()[up.weapname] = [AMMO[up.weapname][0], AMMO[up.weapname][1]];
    up.owner = who;
    s.charger.is_inserted = 0;
    s.charger.full = 1;
    setPlayerStaff(up.weapname, who);
    if (refill) out.ammo()[up.weapname] = [up.prev_ammo_clip, Math.min(AMMO[up.weapname][1], up.prev_ammo_stock)];
    note('staff_pickup', s.element, refill ? 'refill' : 'charged');
    // switchtoweapon, delivered after the block (design §6).
    weaponChange(up.weapname);
    trackRespawn(up, who);
    placeInCharger(up);
  };
  // The pedestal claim of tomb_check_crafted_weapon_persistence
  // (craftables:1133-1170), used to drive the original run only.
  const claim = (e, who) => {
    const s = byElement[e];
    const uts = level.a_uts_craftables.find(u => u.equipname === 'elemental_staff_' + e);
    player.giveweapon(s.weapname);
    out.ammo()[s.weapname] = [s.prev_ammo_clip, s.prev_ammo_stock];
    staffModels['craftable_' + s.weapname].ghost();
    trackRespawn(uts, who);
    setPlayerStaff(s.weapname, who);
  };

  // --- getfunction ----------------------------------------------------------------
  const functions = {
    'maps/mp/zombies/_zm_craftables::player_craft': playerCraft,
    'maps/mp/zm_tomb_craftables::set_player_staff': (weapon, who) => setPlayerStaff(weapon, who),
    'maps/mp/zm_tomb_craftables::track_crafted_staff_trigger': function () { note('track_crafted_staff_trigger', ctx.self.equipname); },
    'maps/mp/zm_tomb_craftables::track_staff_weapon_respawn': function (who) { trackRespawn(ctx.self, who); },
    'maps/mp/zombies/_zm_zonemgr::get_zone_from_position': origin =>
      (upper && origin && origin[0] === upper.origin[0] && origin[1] === upper.origin[1] ? 'zone_church' : 'zone_elsewhere'),
  };
  const lookupFunction = (file, fn) => {
    if (sc.fn_absent === fn) return null;
    return functions[file + '::' + fn];
  };
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    const plinth = plinths.find(p => p.targetname === name);
    if (plinth) return plinth;
    if (staffModels[name]) return staffModels[name];
    return priorLookup ? priorLookup(name, field) : undefined;
  };

  // --- the original run ------------------------------------------------------------
  const drive = (e, spec) => {
    const s = byElement[e];
    const i = ELEMENTS.indexOf(e);
    const parts = spec.parts || (spec.stage >= 1 ? [2, 2, 2] : [0, 0, 0]);
    PARTS.forEach((p, slot) => {
      const stub = stubOf(e, p);
      if (parts[slot] === 2) {
        if (stub === lower) { mechzListening = false; stub.piecespawn.canmove = 1; }
        if (stub === upper) { churchListening = false; level.a_uts_challenge_boxes.forEach(b => { if (b.str_location === 'church_capture') b.s_staff_piece = upper; }); }
        if (e === 'water') level.ice_staff_pieces.splice(level.ice_staff_pieces.indexOf(stub), 1);
        takeStaffPiece(player, stub.piecespawn, true);
      }
    });
    const tp = spec.tp ?? (spec.gem >= 1 || spec.stage >= 1 ? 1 : 0);
    if (tp) levelEvent('player_teleported', player, i + 1);
    const gem = spec.gem ?? (spec.stage >= 1 ? 2 : 0);
    if (gem >= 1) takeStaffPiece(player, stubOf(e, 'gem').piecespawn, true);
    if (spec.stage >= 1) {
      const uts = level.a_uts_craftables.find(u => u.equipname === 'elemental_staff_' + e);
      ctx.self = player;
      playerCraft(uts.craftablespawn);
      uts.craftablestub.onfullycrafted.call(uts);
    }
    const q = spec.q ?? (spec.stage >= 3 ? 3 : 0);
    if (q >= 1) flagSet(PUZZLE[e] + '_puzzle_1_complete');
    if (q >= 2) flagSet(PUZZLE[e] + '_puzzle_2_complete');
    if (q >= 3) flagSet('staff_' + e + '_zm_upgrade_unlocked');
    const stage = spec.stage || 0;
    if (stage >= 2) claim(e, player);
    if (stage >= 3) {
      s.charge_trigger.notify('trigger', player);
      s.charger.charges_received = spec.charges ?? (stage >= 4 ? 20 : 7);
    }
    if (stage >= 4) out.advance(2.5);
    if (stage >= 5) { s.upgrade.trigger.notify('trigger', player); out.advance(1.0); }
    if (stage === 6) s.upgrade.charge_trigger.notify('trigger', player);
    if (stage === 7) {
      player.takeweapon(s.upgrade.weapname);
      if (holds('staff_revive_zm')) player.takeweapon('staff_revive_zm');
    }
    out.advance(1.5);
    if (spec.held_ammo) for (const [w, a] of Object.entries(spec.held_ammo)) out.ammo()[w] = a.slice();
    if (spec.book) {
      // A null value removes the field (a book the stock loop never wrote).
      const apply = (target, values) => {
        for (const [k, v] of Object.entries(values || {})) { if (v === null) delete target[k]; else target[k] = v; }
      };
      apply(s, spec.book.base);
      apply(s.upgrade, spec.book.upgraded);
    }
  };
  for (const e of ELEMENTS) if (sc.live && sc.live[e]) drive(e, sc.live[e]);
  if (sc.live) out.advance(1.0);
  // Capture-refusal signals.
  // A church held at load was captured by the original run: its one-shot
  // thread already ran and filled the box (main_quest:799-813) unless the
  // part was taken since.
  const church = level.zone_capture && level.zone_capture.zones && level.zone_capture.zones.generator_church;
  if (church && church.ent_flag && church.ent_flag.player_controlled && churchListening) {
    churchListening = false;
    const box = level.a_uts_challenge_boxes.find(b => b.str_location === 'church_capture');
    if (box && upper && !(upper.piecespawn.in_shared_inventory || upper.piecespawn.crafted)) box.s_staff_piece = upper;
  }
  for (const what of sc.revealed || []) {
    if (what === 'fire_lower') { mechzListening = false; lower.piecespawn.canmove = 1; }
    if (what === 'fire_middle') biplane.piecespawn.model.origin[2] = biplane.origin[2];
    if (what === 'fire_upper') { churchListening = false; level.a_uts_challenge_boxes[0].s_staff_piece = upper; }
    const water = /^water_(\w+)$/.exec(what);
    if (water) {
      const stub = stubOf('water', water[1]);
      level.ice_staff_pieces.splice(level.ice_staff_pieces.indexOf(stub), 1);
    }
  }
  if (sc.in_flight) biplane.e_fx = {model: 'tag_origin'};
  if (sc.crafting) stubOf(sc.crafting, 'gem').piecespawn.crafting = 1;
  if (sc.charge_tick) {
    const s = byElement[sc.charge_tick];
    s.charger.is_inserted = 1;
    s.charger.charges_received = 20;
  }
  if (sc.transit) byElement[sc.transit].e_owner = player;
  if (sc.alt_mode) { out.held().push('staff_' + sc.alt_mode + '_upgraded2_zm'); }
  if (sc.gem_dropped) {
    const gem = stubOf(sc.gem_dropped, 'gem').piecespawn;
    gem.model = {origin: [-5000, -5000, 0]};
  }
  if (sc.held_twice) for (const e of sc.held_twice) player.giveweapon('staff_' + e + '_zm');

  // The fresh chamber log is the replay's own.
  events.length = 0;
  const summary = () => ({
    elements: Object.fromEntries(ELEMENTS.filter(e => byElement[e]).map(e => {
      const s = byElement[e];
      return [e, {
        crafted: (level.craftables_crafted || {})['elemental_staff_' + e] ? 1 : 0,
        parts: PARTS.map(p => { const piece = stubOf(e, p)?.piecespawn; return piece && (piece.in_shared_inventory || piece.crafted) ? 1 : 0; }),
        gem: stubOf(e, 'gem')?.piecespawn?.crafted ? 2 : (player.current_craftable_piece === stubOf(e, 'gem')?.piecespawn ? 1 : 0),
        plinth: plinths[ELEMENTS.indexOf(e)].origin[2] > plinths[ELEMENTS.indexOf(e)].v_start[2] + 1 ? 1 : 0,
        inserted: s.charger.is_inserted, charged: s.charger.is_charged, charges: s.charger.charges_received,
        owner: s.e_owner ? 1 : 0, upgraded_owner: s.upgrade.owner ? 1 : 0,
        enabled: level.flag['staff_' + e + '_zm_enabled'],
        prev: [s.prev_ammo_clip, s.prev_ammo_stock, s.upgrade.prev_ammo_clip, s.upgrade.prev_ammo_stock],
        revive_book: [s.upgrade.revive_ammo_clip ?? null, s.upgrade.revive_ammo_stock ?? null],
        quest: fields['quest_state' + (ELEMENTS.indexOf(e) + 1)],
      }];
    })),
    held: out.held().slice(), primaries: player.getweaponslistprimaries(), ammo: JSON.parse(JSON.stringify(out.ammo())),
    current: player.getcurrentweapon(), melee: player.current_melee_weapon || null,
    staff_player1: fields.staff_player1,
    n_staffs_crafted: level.n_staffs_crafted, staffs_charged: level.staffs_charged,
    picked_up: {...level.num_staffpieces_picked_up}, part_count: {...level.staff_part_count},
    ice: level.ice_staff_pieces.map(s => s.piecename), misses: ice.map(s => s.num_misses ?? null),
    church_box: level.a_uts_challenge_boxes.map(b => b.str_location),
    church_reward: level.a_uts_challenge_boxes.some(b => b.s_staff_piece) ? 1 : 0,
    sentinel: biplane && biplane.piecespawn && biplane.piecespawn.model
      ? {model: biplane.piecespawn.model.model ?? null, ghosted: biplane.piecespawn.model.ghosted ? 1 : 0} : null,
    violations: violations.slice(),
    events: events.slice(),
  });
  return {takeStaffPiece, lookupFunction, summary, isStaffPiece: piece => !!(piece && piece.piecestub
    && String(piece.piecestub.craftablename).startsWith('elemental_staff_'))};
}

module.exports = {world};
