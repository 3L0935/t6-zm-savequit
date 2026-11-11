// Mob of the Dead craftables world for the offline runner (tools/lib/gsc_offline.js).
//
// Local, extracted PC x86 bodies supply the oracle; never ship them. The
// `_zm_craftables` framework is one compiled asset, byte-identical in
// zm_prison_patch and zm_tomb_patch (research/craftables-shared.md §1), so the
// bodies below are read once from the Mob copy and serve both maps. On top of
// them, the Mob map callbacks are read from zm_alcatraz_craftables.gsc. What is
// mocked: engine primitives (sounds, models, clientfields, notifies, stats),
// the unitrigger system, the registration (built here as the stock
// registration leaves it, research/prison-craftables.md §2.1-§2.2), and the one
// Mob door body (open_custom_door_master_key, P/zm_alcatraz_sq.gsc:534-606,
// mirrored below with its line numbers). Every call into a stock body runs the
// extracted text through the same translator as mod/.
//
// P/  = artifacts/map-compatibility/source/zm_prison_patch/maps/mp/
// C/  = artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/
const fs = require('fs');
const path = require('path');

const PREFIX = 'craft_stock__';
// Extracted bodies, by file.
const CORE = ['player_take_piece', 'piece_unspawn', 'player_craft', 'craftable_set_piece_crafted',
  'get_actual_craftablespawn', 'craftable_transfer_data', 'update_open_table_status',
  'player_finish_craftable', 'craftable_all_crafted', 'craftablestub_remove',
  'open_craftablestub_update_prompt', 'craftable_can_use_shared_piece',
  'track_craftable_piece_pickedup', 'track_craftable_pieces_crafted', 'track_craftables_crafted',
  'add_map_craftable_stat', 'is_part_crafted', 'get_craftable_model', 'get_craftable_piece_model'];
const MOB = ['onpickup_common', 'onpickup_key', 'onpickup_plane', 'check_if_newly_found',
  'oncrafted_plane', 'onfullycrafted_plane', 'onfullycrafted_packasplat',
  'prison_open_craftablestub_update_prompt', 'onbuyweapon_riotshield', 'onpickup_fuel',
  'oncrafted_fuel', 'onfullycrafted_refueled', 'ondrop_common', 'ondrop_plane', 'ondrop_fuel'];
// Engine primitives and map helpers the bodies call; each is a logged mock.
const PRIMITIVES = ['playsound', 'pickupfrommover', 'droponmover', 'setclientfield',
  'setclientfieldtoplayer', 'clientnotify', 'notify', 'delete', 'ghost', 'show', 'hide', 'hidepart',
  'showpart', 'notsolid', 'setmodel', 'ghostindemo', 'getentitynumber', 'adddstat',
  'do_player_general_vox', 'flag_set', 'flag_clear', 'flag', 'getstruct', 'getstructarray',
  'playfxontag', 'isinarray', 'in_game_checklist_plane_piece_picked_up',
  'in_game_checklist_plane_piece_crafted', 'in_game_checklist_plane_piece_dropped', 'roof_nag_vo',
  'play_plane_piece_call_and_response_vo', 'ondisconnect_common', 'choose_open_craftable',
  'player_destroy_piece', 'player_drop_piece_on_death', 'player_drop_piece', 'stub_uncraft_craftable',
  'onfullycrafted_refueled_think'];
const KEYWORDS = new Set(['return', 'if', 'else', 'while', 'for', 'foreach', 'switch', 'case',
  'wait', 'thread', 'in', 'do', 'break', 'continue', 'default', 'waittill', 'endon']);

function body(text, symbol, file) {
  const match = new RegExp('^' + symbol + '\\([^\\n]*\\)\\s*\\{', 'm').exec(text);
  if (!match) throw Error('Missing stock body: ' + file + ':' + symbol);
  let end = match.index + match[0].length, depth = 1;
  for (; depth && end < text.length; end++) {
    if (text[end] === '{') depth++;
    if (text[end] === '}') depth--;
  }
  if (depth) throw Error('Unclosed stock body: ' + symbol);
  return text.slice(match.index, end) + '\n';
}

// The receiver expression that ends right before `at`, or '' when the call
// has none (statement start, operator, keyword).
function receiverBefore(src, at) {
  let q = at;
  while (q > 0 && /\s/.test(src[q - 1])) q--;
  const end = q;
  for (;;) {
    if (q > 0 && src[q - 1] === ']') {
      let depth = 0;
      do {
        q--;
        if (src[q] === ']') depth++;
        if (src[q] === '[') depth--;
      } while (depth && q > 0);
      continue;
    }
    if (q > 0 && /[\w.\\]/.test(src[q - 1])) { q--; continue; }
    break;
  }
  const receiver = src.slice(q, end).trim();
  if (!receiver || !/^[A-Za-z_]/.test(receiver)) return null;
  const head = receiver.split(/[.\[]/)[0];
  if (KEYWORDS.has(head) || receiver.includes('::')) return null;
  return {start: q, text: receiver};
}

// GSC -> the translator's subset: no /# #/ blocks, no localized-string `&`,
// foreach as for-of, and every call with a receiver (`recv fn(...)`,
// `recv [[ ptr ]](...)`, `recv path::fn(...)`, each optionally `thread`)
// rewritten to the runner's __invoke so `self` is the receiver.
function rewrite(src, known) {
  src = src.replace(/\/#[\s\S]*?#\//g, '').replace(/&"/g, '"');
  src = src.replace(/^(\s*)thread\s+(?=maps\\)/gm, '$1');
  for (;;) {
    const m = /foreach\s*\(/.exec(src);
    if (!m) break;
    let i = m.index + m[0].length, depth = 1;
    const open = i;
    for (; depth; i++) {
      if (src[i] === '(') depth++;
      if (src[i] === ')') depth--;
    }
    const inner = src.slice(open, i - 1);
    const parts = /^\s*(?:(\w+)\s*,\s*)?(\w+)\s+in\s+([\s\S]+?)\s*$/.exec(inner);
    if (!parts) throw Error('foreach shape: ' + inner);
    const head = parts[1] ? `for (const [${parts[1]}, ${parts[2]}] of (__entries(${parts[3]})))`
      : `for (const ${parts[2]} of (__each(${parts[3]})))`;
    src = src.slice(0, m.index) + head + src.slice(i);
  }
  const name = '(?:' + known.join('|') + ')';
  const call = new RegExp('(thread\\s+)?(\\[\\[\\s*([^\\]]+?)\\s*\\]\\]|[A-Za-z_]\\w*(?:\\\\\\w+)*::\\w+|\\b' + name + '\\b)\\s*\\(', 'g');
  let out = '', last = 0, m;
  while ((m = call.exec(src))) {
    let receiver = receiverBefore(src, m.index);
    // A bare qualified call inherits `self`; the translator would read
    // `) path::fn(` as a method of the closing parenthesis, so it is made an
    // explicit __invoke on self.
    if (!receiver && m[2].includes('::')) receiver = {start: m.index, text: 'self'};
    if (!receiver) continue;
    const fn = m[3] !== undefined ? m[3] : m[2].includes('::') ? m[2] : PREFIX + m[2];
    const after = src.slice(call.lastIndex).trimStart();
    const sep = after.startsWith(')') ? '' : ', ';
    out += src.slice(last, receiver.start) + `${m[1] ? '__invoke_thread' : '__invoke'}(${receiver.text}, ${fn}${sep}`;
    last = call.lastIndex;
  }
  return out + src.slice(last);
}

let loaded = false;
function load(root, modules, translate, ctx, vm) {
  if (loaded) return;
  const P = path.join(root, 'artifacts/map-compatibility/source/zm_prison_patch/maps/mp');
  let source = '';
  for (const [file, symbols] of [[path.join(P, 'zombies/_zm_craftables.gsc'), CORE],
    [path.join(P, 'zm_alcatraz_craftables.gsc'), MOB]]) {
    const text = fs.readFileSync(file, 'utf8');
    for (const symbol of symbols) source += body(text, symbol, file);
  }
  const names = [...CORE, ...MOB, ...PRIMITIVES];
  modules.craft_stock = {source: rewrite(source, names), names};
  ctx.__each = x => (x === undefined || x === null ? [] : Object.values(x));
  ctx.__entries = x => (x === undefined || x === null ? [] : Object.entries(x));
  vm.runInContext(translate('craft_stock'), ctx, {filename: 'extracted-craftables-stock.gsc.js'});
  loaded = true;
}

// Craftable rows as the stock registers them (P/zm_alcatraz_craftables.gsc).
// spawns: spawn struct count per piece (zm_prison.d3dbsp.ents, PC §2.1).
const DEFS = [
  {name: 'alcatraz_shield_zm', pieces: ['dolly', 'door', 'clamp'], spawns: [3, 3, 4], need_all: 1,
   open: 1, persistent: 1, source: 'riotshield_zm_craftable_trigger', pickup: 'onpickup_common',
   drop: 'ondrop_common', buy: 'onbuyweapon_riotshield', taken: 'ZOMBIE_BOUGHT_RIOT', vox: 'build_zs',
   field: p => 'piece_riotshield_' + p},
  {name: 'packasplat', pieces: ['case', 'fuse', 'blood'], spawns: [3, 3, 3], need_all: 1, open: 1,
   persistent: 0, source: 'packasplat_craftable_trigger', pickup: 'onpickup_common', drop: 'ondrop_common',
   full: 'onfullycrafted_packasplat', vox: 'build_bsm', field: p => 'piece_packasplat_' + p},
  {name: 'quest_key1', pieces: ['p6_zm_al_key'], spawns: [1], key: 1, pickup: 'onpickup_key'},
  {name: 'plane', pieces: ['cloth', 'engine', 'fueltanks', 'steering', 'rigging'], spawns: [1, 1, 1, 1, 1],
   persistent: 0, fixed: 'plane_craftable_trigger', pickup: 'onpickup_plane', drop: 'ondrop_plane',
   crafted: 'oncrafted_plane', full: 'onfullycrafted_plane', solo: 1, crafting: 'ZM_PRISON_CRAFTING_PLANE',
   state: {cloth: 1, fueltanks: 2, engine: 3, steering: 4, rigging: 5}},
  {name: 'refuelable_plane', pieces: ['fuel1', 'fuel2', 'fuel3', 'fuel4', 'fuel5'], spawns: [1, 1, 1, 1, 1],
   persistent: 0, fixed: 'plane_fuelable_trigger', late: 1, pickup: 'onpickup_fuel', drop: 'ondrop_fuel',
   crafted: 'oncrafted_fuel', full: 'onfullycrafted_refueled', solo: 1, crafting: 'ZM_PRISON_REFUELING_PLANE',
   state: {fuel1: 6, fuel2: 7, fuel3: 8, fuel4: 9, fuel5: 10}},
];
// Open tables (zm_prison.d3dbsp.ents, PC §2.1), deliberately out of order.
const OPEN = [[1335, 9733, 1600], [3363, 9399, 1392], [423, 6236, 112]];
const FINAL = ['final_quest_plane_built', 'final_quest_plane_boarded', 'final_quest_plane_departed',
  'final_quest_plane_zapped', 'final_quest_plane_crashed', 'final_quest_final_battle_started',
  'final_quest_good_wins', 'final_quest_evil_wins'];

function world(out, cfg, log, env) {
  const {ctx} = env;
  load(env.root, env.modules, env.translate, ctx, env.vm);
  const stock = name => ctx[PREFIX + name];
  const L = out.level;
  const player = out.player;
  const solo = cfg.forever_solo === 0 ? 0 : 1;
  L.is_forever_solo_game = solo;
  L.n_quest_iteration_count = cfg.iteration === null ? undefined : (cfg.iteration ?? 1);
  L.n_plane_fuel_count = 5;
  L.n_plane_pieces_found = 0;
  L.is_master_key_west = 0;
  L.flag = Object.assign({}, L.flag || {});
  for (const f of ['key_found', 'plane_built', 'docks_gates_remain_open', 'plane_is_away',
    'spawn_fuel_tanks', 'story_vo_playing', 'docks_inner_gate_unlocked', 'docks_inner_gate_open',
    'cloth_found', 'engine_found', 'fueltanks_found', 'steering_found', 'rigging_found', ...FINAL])
    if (L.flag[f] === undefined) L.flag[f] = 0;
  L.craftables_crafted = {};
  L.zombie_include_craftables = {};
  L.zombie_craftablestubs = L.zombie_include_craftables;
  L.a_uts_craftables = [];
  L.zombie_equipment_list = Object.assign({}, L.zombie_equipment_list || {}, {alcatraz_shield_zm: 'alcatraz_shield_zm'});
  const fields = {piece_key_warden: 0, quest_plane_craft_complete: 0};
  for (let n = 1; n <= 5; n++) fields['quest_state' + n] = 0;
  for (let n = 1; n <= 4; n++) fields['piece_player' + n] = 0;
  const events = [];
  const trace = (...e) => { events.push(e); log.push(e); };
  let elapsed = 0, timers = [];
  const at = (delay, fn) => timers.push({due: elapsed + delay, fn});
  const entities = {};
  const entity = (name, extra) => (entities[name] = Object.assign({targetname: name, origin: [0, 0, 0]}, extra || {}));
  for (const name of ['plane_hideable_engine', 'plane_hideable_clothes_pile', 'plane_craftable',
    'fake_veh_t6_dlc_zombie_part_control']) entity(name);
  entity('blundergat_upgrade', {origin: [-1000, -2000, -3000]});
  for (let n = 1; n <= 5; n++) entity('masterkey_lock_' + n);
  const unregistered = [];
  // Engine primitives. Receiver-agnostic, logged; the stat and voice gates
  // are the stock lines they mirror.
  const p = {};
  p.playsound = function (alias) { trace('sound', alias); };
  for (const n of ['pickupfrommover', 'droponmover', 'ghost', 'show', 'hide', 'hidepart', 'showpart',
    'notsolid', 'setmodel', 'ghostindemo', 'playfxontag', 'in_game_checklist_plane_piece_picked_up',
    'in_game_checklist_plane_piece_crafted', 'in_game_checklist_plane_piece_dropped', 'ondisconnect_common',
    'roof_nag_vo'])
    p[n] = function (...args) { log.push([n, ...args.filter(a => typeof a !== 'object')]); };
  p.delete = function () { const e = ctx.self; e.deleted = true; log.push(['delete', e.targetname || e.modelname || null]); };
  p.getentitynumber = () => 0;
  p.isinarray = (a, v) => (a || []).includes(v);
  // cfg.stuck_field: a clientfield that ignores every write once the played
  // history is over (a replay whose stock call did not land), so a readback
  // test can see the restore end terminal.
  let history = true;
  p.setclientfield = function (name, value) {
    if (!(name in fields)) throw Error('clientfield not registered: ' + name);
    if (!history && cfg.stuck_field === name) return;
    fields[name] = value;
    log.push(['clientfield', name, value]);
  };
  p.setclientfieldtoplayer = (name, value) => log.push(['playerfield', name, value]);
  p.clientnotify = name => log.push(['clientnotify', name]);
  p.flag = name => {
    if (L.flag[name] === undefined) throw Error('read of undeclared flag: ' + name);
    return L.flag[name];
  };
  p.flag_set = name => {
    if (L.flag[name] === undefined) throw Error('flag_set before flag_init: ' + name);
    // cfg.frozen_flag: a flag the replay's stock writes cannot raise.
    if (!history && cfg.frozen_flag === name) return;
    L.flag[name] = 1;
    trace('flag_set', name);
  };
  p.flag_clear = name => { L.flag[name] = 0; };
  // add_map_craftable_stat is extracted (gate :2821); the engine write:
  p.adddstat = function (...args) { trace('stat', ...args.filter(a => typeof a !== 'object')); };
  // do_player_general_vox -> create_and_play_dialog returns on dontspeak
  // (C/zombies/_zm_audio.gsc:479-480).
  p.do_player_general_vox = function (category, type) {
    if (ctx.self && ctx.self.dontspeak) return;
    trace('vox', category, type);
  };
  p.play_plane_piece_call_and_response_vo = function (who, alias) {
    ctx.__invoke(who, p.do_player_general_vox, 'quest', alias);
  };
  p.choose_open_craftable = function () { trace('chooser', ctx.self.a_uts_open_craftables_available.length); };
  p.notify = function (event, ...args) {
    const e = ctx.self;
    log.push(['notify', e === L ? 'level' : (e.craftable_name || e.equipname || 'entity'), event]);
    if (e !== L) return;
    // blundergat_upgrade_station resumes on packasplat_crafted and reads the
    // machine onfullycrafted_packasplat sets (P/zm_alcatraz_utility.gsc:168-173).
    if (event === 'packasplat_crafted') at(0, () => {
      const t = entities.blundergat_upgrade;
      if (t.m_upgrade_machine === undefined) trace('script_error', 'blundergat_upgrade.m_upgrade_machine undefined');
      else trace('blundergat_station_ready');
    });
  };
  // Key door structs, and the model structs of the open tables (player_craft
  // spawns the table model at getstruct(stub.target), :1474-1491).
  p.getstruct = (name, key) => structs[name] || (name && name.startsWith('open_table_model_') ? {origin: [0, 0, 0], angles: [0, 0, 0]} : undefined);
  p.getstructarray = (name, key) => (key === 'script_noteworthy' && name === 'quest_trigger')
    ? Object.values(structs) : [];
  for (const [k, v] of Object.entries(p)) ctx[PREFIX + k] = v;
  ctx.common_scripts_utility__getstruct = p.getstruct;
  ctx.arrayremovevalue = (a, v) => { const i = a.indexOf(v); if (i >= 0) a.splice(i, 1); };
  ctx.assert = (ok, message) => { if (!ok) throw Error(message); };
  ctx.maps_mp_zombies__zm_unitrigger__unregister_unitrigger = stub => {
    unregistered.push(stub);
    log.push(['unregister', stub && (stub.equipname || stub.n_door_index)]);
  };
  ctx.maps_mp_zombies__zm_unitrigger__run_visibility_function_for_all_triggers = function () {
    log.push(['visibility', ctx.self.n_door_index || ctx.self.equipname || null]);
  };
  ctx.maps_mp_zombies__zm_audio__sndmusicstingerevent = name => log.push(['stinger', name]);
  ctx.maps_mp_zm_alcatraz_sq_vo__escape_flight_vo = () => trace('story_vo', 'escape_flight_vo');
  ctx.maps_mp_zombies__zm_craftables__open_craftablestub_update_prompt = (...a) => stock('open_craftablestub_update_prompt')(...a);
  // The stat writers of C/zombies/_zm_stats.gsc:529-551, gate included.
  const gated = () => L.zm_disable_recording_stats;
  ctx.maps_mp_zombies__zm_stats__increment_client_stat = name => { if (!gated()) trace('stat', 'client', name); };
  ctx.maps_mp_zombies__zm_stats__increment_player_stat = name => { if (!gated()) trace('stat', 'player', name); };
  player.maps_mp_zombies__zm_equipment__equipment_buy = name => trace('equipment_buy', name);
  player.setactionslot = (slot, kind, name) => trace('setactionslot', slot, name);
  player.dontspeak = cfg.dontspeak;
  if (cfg.stats_disabled !== undefined) L.zm_disable_recording_stats = cfg.stats_disabled;

  // Registration (P/zm_alcatraz_craftables.gsc:14-136 and _zm_craftables.gsc
  // add_zombie_craftable :141-181, generate_zombie_craftable_piece :200-265).
  // Every stock entry the layer or a stock body can reach is one memoized
  // tracing wrapper, so a pointer the registration holds equals what
  // getfunction returns (the #9 comparison), and each call is an event the
  // tests count: a take per piece, a craft per craftable, a callback once.
  const traced = {};
  const tracer = {
    player_take_piece: piece => ['take', piece.craftablename + '.' + piece.piecename],
    player_craft: spawn => ['craft', spawn.craftable_name],
    craftablestub_remove: () => ['remove', ctx.self.equipname],
  };
  // Replay knobs (post-history only, readback tests): cfg.inert_take, a
  // "<craftable>.<piece>" whose player_take_piece has no effect;
  // cfg.craft_skips, a held piece player_craft does not see (it stays held).
  const pieceId = x => x && x.craftablename + '.' + x.piecename;
  const knob = {
    player_take_piece: (f, args) => (!history && pieceId(args[0]) === cfg.inert_take ? undefined : f(...args)),
    player_craft: (f, args) => {
      if (history || !cfg.craft_skips) return f(...args);
      const held = piece(...cfg.craft_skips.split('.'));
      const was = held.in_shared_inventory;
      held.in_shared_inventory = 0;
      try { return f(...args); } finally { held.in_shared_inventory = was; }
    },
  };
  const entry = name => {
    if (traced[name]) return traced[name];
    const f = stock(name);
    if (!f) return undefined;
    traced[name] = function (...args) {
      trace(...(tracer[name] ? tracer[name](...args) : ['callback', name]));
      return knob[name] ? knob[name](f, args) : f(...args);
    };
    return traced[name];
  };
  const fn = n => (n ? entry(n) : undefined);
  const openTable = {name: 'open_table', a_piecestubs: [],
    custom_craftablestub_update_prompt: entry('prison_open_craftablestub_update_prompt')};
  L.zombie_include_craftables.open_table = openTable;
  for (const d of DEFS) {
    const c = {name: d.name, a_piecestubs: [], need_all_pieces: d.need_all, onfullycrafted: fn(d.full),
      onbuyweapon: fn(d.buy), str_taken: d.taken, str_crafting: d.crafting, vox_id: d.vox};
    if (d.open) { c.is_open_table = 1; c.str_model = 'model_' + d.name; }
    d.pieces.forEach((piece, i) => {
      const shared = d.solo ? solo : 1;
      const stub = {craftablename: d.name, piecename: piece, modelname: d.key ? piece : 'model_' + piece,
        onpickup: fn(d.pickup), ondrop: fn(d.drop), oncrafted: fn(d.crafted), is_shared: shared,
        vox_id: d.vox, max_instances: 256,
        spawns: Array.from({length: d.spawns[i]}, (_, k) => ({origin: [i, k, 0], angles: [0, 0, 0]}))};
      if (d.field) stub.client_field_id = d.field(piece);
      if (d.state && !shared) stub.client_field_state = d.state[piece];
      c.a_piecestubs.push(stub);
    });
    L.zombie_include_craftables[d.name] = c;
  }
  for (const d of DEFS) if (d.field) for (const piece of d.pieces) fields[d.field(piece)] = 0;

  // Spawn (craftable_piece_unitriggers :1042-1081, piece_spawn_in :858-901).
  const spawnPiece = stub => {
    const piece = {spawns: stub.spawns, current_spawn: 0, piecestub: stub, craftablename: stub.craftablename,
      piecename: stub.piecename, modelname: stub.modelname, is_shared: stub.is_shared,
      client_field_state: stub.client_field_state, onpickup: stub.onpickup, ondrop: stub.ondrop,
      oncrafted: stub.oncrafted, model: {modelname: stub.modelname, origin: [0, 0, 0]}, unitrigger: {}};
    piece.unitrigger.piece = piece;
    stub.generated_instances = (stub.generated_instances || 0) + 1;
    stub.piecespawn = piece;
    return piece;
  };
  const craftablespawn = (name, stub) => ({craftable_name: name, stub,
    a_piecespawns: L.zombie_include_craftables[name].a_piecestubs.map(spawnPiece)});
  // setup_unitrigger_craftable_internal :1123-1218.
  const makeStub = (trig, equipname, persistent) => {
    const include = L.zombie_include_craftables[equipname];
    const stub = {craftablestub: include, origin: trig.origin.slice(), angles: [0, 0, 0], equipname,
      weaponname: equipname === 'open_table' ? '' : equipname, crafted: 0, persistent, targetname: trig.targetname,
      target: trig.target, usetime: 3000, hint_string: include.str_to_craft, delete_trigger: 1};
    if (include.custom_craftablestub_update_prompt)
      stub.custom_craftablestub_update_prompt = include.custom_craftablestub_update_prompt;
    if (equipname === 'open_table') {
      stub.a_uts_open_craftables_available = [];
      stub.n_open_craftable_choice = -1;
      stub.b_open_craftable_checking_input = 0;
    }
    stub.craftablespawn = craftablespawn(equipname, stub);
    L.a_uts_craftables.push(stub);
    return stub;
  };
  const spawnStubs = () => {
    OPEN.forEach((o, i) => makeStub({origin: o, targetname: 'open_craftable_trigger', target: 'open_table_model_' + i}, 'open_table', 0));
    for (const d of DEFS) {
      if (d.late) continue;
      if (d.open) makeStub({origin: [d.name.length, 0, -1208], targetname: d.source}, d.name, d.persistent);
      else if (d.fixed) makeStub({origin: [0, d.name.length, 900], targetname: d.fixed, target: d.fixed}, d.name, d.persistent);
      else {
        // setup_craftable_pieces :1220-1228: no origin, no trigger.
        const stub = {craftablestub: L.zombie_include_craftables[d.name], equipname: d.name};
        stub.craftablespawn = craftablespawn(d.name, stub);
        L.a_uts_craftables.push(stub);
      }
    }
    // planecraftable :173-180 sets the five plane piece fields to 2.
    for (let n = 1; n <= 5; n++) fields['quest_state' + n] = 2;
  };
  // planefuelable_think :190-197, once spawn_fuel_tanks.
  const spawnFuel = () => {
    const d = DEFS.find(x => x.name === 'refuelable_plane');
    makeStub({origin: [0, 99, 900], targetname: d.fixed}, d.name, d.persistent);
    for (let n = 1; n <= 5; n++) fields['quest_state' + n] = 5;
  };
  // Key doors (P/zm_alcatraz_sq.gsc:472-488).
  const structs = {};
  for (let n = 1; n <= 5; n++) {
    const s = {targetname: 'key_door_' + n + '_trigger', unitrigger_stub: {n_door_index: n, prompt_and_visibility_func: 1}};
    s.unitrigger_stub.maps_mp_zombies__zm_unitrigger__run_visibility_function_for_all_triggers =
      () => log.push(['visibility', n]);
    structs[s.targetname] = s;
  }
  if (cfg.no_key_door) delete structs['key_door_' + cfg.no_key_door + '_trigger'];
  // open_custom_door_master_key (P/zm_alcatraz_sq.gsc:534-606): the lock
  // goes 0.5 s later, then the door; door 4 sets its two flags, door 5 raises
  // the steering model (get_craftable_piece_model, :595-597, unguarded).
  const openDoor = function (n, who) {
    trace('key_door', n);
    at(0.5, () => {
      // cfg.stuck_lock: a key door whose lock the replay cannot remove.
      if (!history && cfg.stuck_lock === n) return;
      entities['masterkey_lock_' + n].deleted = true;
      if (n === 4) { p.flag_set('docks_inner_gate_unlocked'); p.flag_set('docks_inner_gate_open'); }
      if (n === 5) {
        const model = stock('get_craftable_piece_model')('plane', 'steering');
        if (model === undefined) throw Error("script error: m_plane_steering undefined (zm_alcatraz_sq.gsc:596)");
        model.raised = 1;
        trace('steering_raised');
      }
    });
  };
  const lookupTable = {
    'maps/mp/zombies/_zm_craftables': ['player_take_piece', 'player_craft', 'craftablestub_remove', 'open_craftablestub_update_prompt'],
    'maps/mp/zm_alcatraz_craftables': MOB,
  };
  out.craftGetfunction = (file, name) => {
    log.push(['getfunction', file, name]);
    if ((cfg.unresolved || []).includes(name)) return undefined;
    if (file === 'maps/mp/zm_alcatraz_sq' && name === 'open_custom_door_master_key') return openDoor;
    if ((lookupTable[file] || []).includes(name)) return entry(name);
    return undefined;
  };
  out.craftField = name => {
    if (!(name in fields)) throw Error('clientfield not registered: ' + name);
    return fields[name];
  };
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    const e = entities[name];
    if (e && !e.deleted) return e;
    if (e) return undefined;
    return priorLookup ? priorLookup(name, field) : undefined;
  };
  const priorEntarray = out.entarray;
  out.entarray = (name, field) => (name === 'plane_checklist' ? [] : priorEntarray ? priorEntarray(name, field) : undefined);
  const priorAdvance = out.advance;
  out.advance = seconds => {
    if (priorAdvance) priorAdvance(seconds);
    const target = elapsed + seconds;
    for (;;) {
      const due = timers.filter(t => t.due <= target + 1e-9).sort((a, b) => a.due - b.due)[0];
      if (!due) break;
      timers = timers.filter(t => t !== due);
      elapsed = Math.max(elapsed, due.due);
      due.fn();
    }
    elapsed = target;
  };

  const piece = (name, part) => L.zombie_include_craftables[name].a_piecestubs.find(s => s.piecename === part).piecespawn;
  const invoke = (recv, f, ...args) => ctx.__invoke(recv, f, ...args);
  const sorted = () => L.a_uts_craftables.filter(s => s.targetname === 'open_craftable_trigger')
    .sort((a, b) => { const x = a.realorigin || a.origin, y = b.realorigin || b.origin;
      return x[0] - y[0] || x[1] - y[1] || x[2] - y[2]; });
  // What the stock trigger threads do when a player plays (the oracle that
  // builds a played world): pickup, a hold at a table (prompt, then
  // player_craft, then the place_think tail :2033-2051), a key door, the serve
  // loop of a persistent table.
  const tail = stub => {
    if (stub.craftablestub.onfullycrafted && !invoke(stub, stub.craftablestub.onfullycrafted)) return;
    if (stub.persistent === 0) { invoke(stub, stock('craftablestub_remove')); ctx.maps_mp_zombies__zm_unitrigger__unregister_unitrigger(stub); }
  };
  const play = {
    take: (name, part) => invoke(player, stock('player_take_piece'), piece(name, part)),
    craft: (name, index) => {
      const d = DEFS.find(x => x.name === name);
      if (d.open) {
        const table = sorted()[index];
        invoke(table, table.custom_craftablestub_update_prompt, player);
        invoke(player, stock('player_craft'), table.craftablespawn);
        if (table.crafted) tail(table);
      } else {
        const stub = L.a_uts_craftables.find(s => s.equipname === name);
        invoke(player, stock('player_craft'), stub.craftablespawn);
        if (stub.crafted) tail(stub);
      }
    },
    door: n => { structs['key_door_' + n + '_trigger'].unitrigger_stub.master_key_door_opened = 1; openDoor(n, player); out.advance(0.5); },
    equip: name => { player.giveweapon(name); },
    spawn_fuel: () => spawnFuel(),
    flag: name => { L.flag[name] = 1; },
    trigger_off: index => { const s = sorted()[index]; s.realorigin = s.origin.slice(); s.origin = [s.origin[0], s.origin[1], s.origin[2] - 10000]; },
  };
  if (cfg.nixie === 0) L.a_nixie_tube_solution = [];
  else L.a_nixie_tube_solution = [undefined, 1, 2, 3];
  // Run once the runner installed this world (getent, getfunction and
  // level resolve against it): spawn, then play the fixture's history.
  out.craftPlay = () => {
    if (!cfg.not_spawned && !cfg.spawn_after) spawnStubs();
    if (cfg.spawn_after) at(cfg.spawn_after, spawnStubs);
    for (const step of cfg.play || []) play[step[0]](...step.slice(1));
    // The boundary is a fresh frame: the played world's timers have fired.
    if (!cfg.spawn_after) out.advance(1);
    events.length = 0;
    for (const change of cfg.changes || []) applyChange(change);
    history = false;
    // Readback knobs: a ledger entry no stock write moves, a giveweapon the
    // engine ignores, an acid kit machine that never records its model.
    if (cfg.frozen_ledger) Object.defineProperty(L.craftables_crafted, cfg.frozen_ledger,
      {get: () => 0, set: () => {}, enumerable: true, configurable: true});
    if (cfg.ignore_give) {
      const give = player.giveweapon;
      player.giveweapon = function (name, ...rest) {
        if (name === cfg.ignore_give) { log.push(['giveweapon_ignored', name]); return; }
        return give.call(this, name, ...rest);
      };
    }
    if (cfg.no_machine) Object.defineProperty(entities.blundergat_upgrade, 'm_upgrade_machine',
      {get: () => undefined, set: () => {}, configurable: true});
  };
  // Named anomalies a test applies after the play (values, not code).
  const applyChange = c => {
    // A null value removes the field (GSC undefined), as JSON cannot carry it.
    if (c.op === 'piece' && c.value === null) delete piece(c.name, c.piece)[c.field];
    else if (c.op === 'piece') piece(c.name, c.piece)[c.field] = c.value;
    if (c.op === 'piecestub') L.zombie_include_craftables[c.name].a_piecestubs.find(s => s.piecename === c.piece)[c.field] = c.value;
    if (c.op === 'carry') player.current_craftable_piece = piece(c.name, c.piece);
    if (c.op === 'flag') L.flag[c.name] = c.value;
    if (c.op === 'level') L[c.field] = c.value;
    if (c.op === 'ledger') L.craftables_crafted[c.name] = c.value;
    if (c.op === 'drop_craftable') delete L.zombie_include_craftables[c.name];
    if (c.op === 'extra_piece') L.zombie_include_craftables[c.name].a_piecestubs.push({...L.zombie_include_craftables[c.name].a_piecestubs[0], piecename: 'extra'});
    if (c.op === 'drop_open_table') L.a_uts_craftables.splice(L.a_uts_craftables.indexOf(sorted()[c.index]), 1);
    if (c.op === 'stub') L.a_uts_craftables.find(s => s.equipname === c.name)[c.field] = c.value;
    if (c.op === 'callback') L.zombie_include_craftables[c.name].a_piecestubs[0][c.field] = () => {};
    // Craftable-level fields (need_all_pieces) and pointers (onfullycrafted,
    // onbuyweapon: a foreign function), and the prompt pointer of one open
    // table (sorted index).
    if (c.op === 'craftable') L.zombie_include_craftables[c.name][c.field] = c.value;
    if (c.op === 'craftable_callback') L.zombie_include_craftables[c.name][c.field] = () => true;
    if (c.op === 'open_prompt') sorted()[c.index].custom_craftablestub_update_prompt = () => {};
    if (c.op === 'door') structs['key_door_' + c.n + '_trigger'].unitrigger_stub.master_key_door_opened = 1;
    if (c.op === 'trigger_off') play.trigger_off(c.index);
  };
  out.craftSummary = () => {
    const letters = DEFS.map(d => (L.zombie_include_craftables[d.name]?.a_piecestubs || []).map(s => {
      const x = s.piecespawn;
      if (!x) return 'N';
      if (x.crafted) return 'C';
      if (x.in_shared_inventory) return 'H';
      if (x.model && x.unitrigger) return 'F';
      return '?';
    }).join('')).join('');
    return {letters, ledger: Object.keys(L.craftables_crafted).filter(k => L.craftables_crafted[k]).sort(),
      stubs: L.a_uts_craftables.map(s => s.equipname), open: sorted().map(s => s.equipname),
      events: events.slice(), fields: {...fields},
      stats: L.zm_disable_recording_stats === undefined ? null : L.zm_disable_recording_stats,
      dontspeak: player.dontspeak === undefined ? null : player.dontspeak,
      found: L.n_plane_pieces_found ?? null, picked: L.plane_pieces_picked_up ?? null,
      iteration: L.n_quest_iteration_count ?? null,
      flags: Object.fromEntries(['key_found', 'plane_built', 'docks_inner_gate_open'].map(f => [f, L.flag[f]])),
      doors: [1, 2, 3, 4, 5].map(n => structs['key_door_' + n + '_trigger']?.unitrigger_stub.master_key_door_opened ? 1 : 0),
      machine: entities.blundergat_upgrade.m_upgrade_machine !== undefined ? 1 : 0,
      unregistered: unregistered.map(s => s.equipname || s.n_door_index),
      held: (player.getweaponslist ? player.getweaponslist() : [])};
  };
}

module.exports = {world, rewrite, DEFS, OPEN};
