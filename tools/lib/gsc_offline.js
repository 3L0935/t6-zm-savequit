// Execute the project's restricted GSC subset offline. This is a source-level
// oracle, NOT a T6 VM emulator. Compilation is verified separately by gsc-tool.
//
// Engine-only modules are excluded on purpose: _savequit_hud.gsc uses HUD
// elements, button methods, function pointers and threads, none of which exist
// offline. Their syntax/semantics are checked by gsc-tool compile, and the
// panel model they drive is tested here through the same functions.
const fs = require('fs');
const vm = require('vm');
const path = require('path');
const root = path.resolve(__dirname, '../..');
const modules = {};
// GSC entity-method builtins. The translator rewrites `player <builtin>()` to
// the JS mock's method form.
const entityBuiltins = new Set(['getweaponslistprimaries', 'getweaponammoclip',
  'getweaponammostock', 'hasweapon', 'getweaponslist', 'getperks', 'setperk', 'takeallweapons', 'giveweapon',
  'setweaponammoclip', 'setweaponammostock', 'switchtoweaponimmediate', 'takeweapon', 'ghost', 'setmodel',
  'setorigin', 'setplayerangles', 'notify', 'trigger_off', 'playsound', 'showpart', 'hidepart', 'show', 'delete', 'notsolid', 'connectpaths', 'rotateto', 'moveto']);
// Modules whose VM loops (threads, button polling) cannot run here. They are
// compiled by gsc-tool; their source text is still loaded for that check.
// The Origins device probe (_savequit_tomb_probe) is threads and logprint only.
const ENGINE_ONLY = new Set(['_savequit_resume.gsc', '_savequit_boundary.gsc', '_savequit_tomb_probe.gsc']);
const tokenPattern = /"(?:\\.|[^"\\])*"|\/\/[^\n]*|#[^\n]*|\[\[|\]\]|[A-Za-z_][A-Za-z_0-9]*(?:\\[A-Za-z_][A-Za-z_0-9]*)*::[A-Za-z_][A-Za-z_0-9]*|[A-Za-z_][A-Za-z_0-9]*|\s+|./gs;
// Mutation testing: SQ_OFFLINE_MUTATION = {"file", "old", "new"} replaces one
// exact fragment of one mod file before it is translated, so a test can prove
// that removing a check makes its own case fail. An absent fragment is an
// error: a mutation that changes nothing would make the test vacuous.
const mutation = process.env.SQ_OFFLINE_MUTATION ? JSON.parse(process.env.SQ_OFFLINE_MUTATION) : null;
for (const file of fs.readdirSync(path.join(root, 'mod')).filter(x => /^_savequit_.*\.gsc$/.test(x) && !ENGINE_ONLY.has(x))) {
  const name = file.slice(0, -4).replace(/^_savequit_/, '');
  let source = fs.readFileSync(path.join(root, 'mod', file), 'utf8');
  if (mutation && mutation.file === file) {
    if (!source.includes(mutation.old)) throw new Error('mutation fragment not found in ' + file);
    source = source.replace(mutation.old, mutation.new);
  }
  // Execute the real renderer with HUD mocks; only VM scheduling is omitted.
  // `panel_loop` is kept: its tail is the death path the provider must survive,
  // and an op can run it with `isalive` mocked false. `watch_boundary` waits on
  // a level notification, which has no offline equivalent.
  if (name === 'hud') {
    source = source.replace(/^watch_boundary\(token\)[\s\S]*?^}\n/gm, '')
      .replace(/^.*player thread .*;$/gm, '');
  }
  const names = [...source.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1]);
  modules[name] = {source, names};
}
// The rendering probe executes from its real file, so the state machine the
// game runs is the one under test (no reimplementation).
const probeSource = fs.readFileSync(path.join(root, 'tools/probe/panel/zzz_sq_panel.gsc'), 'utf8')
  .replace(/^sq_panel_probe\(\)[\s\S]*?^}\n/gm, '');
modules.probe = {source: probeSource,
  names: [...probeSource.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1])};
// Execute the probe's actual polling decision without its VM-only watch loop.
const restoreProbeSource = fs.readFileSync(path.join(root, 'tools/probe/restore-android/reader/zzz_sq_restore.gsc'), 'utf8')
  .match(/^sq_restore_status\(\)[\s\S]*?^}/m)[0];
modules.restore_probe = {source: restoreProbeSource, names: ['sq_restore_status']};
const nuketownSource = fs.readFileSync(path.join(root, 'tools/probe/nuketown_queue.gsc'), 'utf8');
modules.nuketown_probe = {source: nuketownSource,
  names: [...nuketownSource.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1])};
function translate(name) {
  let {source, names} = modules[name];
  // Dynamic GSC methods retain their receiver. Threads run synchronously in
  // this oracle; event logs distinguish dispatch from actual VM scheduling.
  // GSC dynamic call `recv [[ ptr ]](args)` on any non-keyword receiver (an
  // entity, an array slot: `crypt[i] [[move]]()`); `return [[ptr]]()` keeps its
  // own form for the later pass.
  // The lookbehind anchors the receiver at a token start, so `return [[f]]()`
  // can not be read as receiver `eturn`.
  source = source.replace(/(?<![\w.\[\]])(?!(?:return|thread|else|if|while|for|wait|endon|case|default)\b)([A-Za-z_][\w.\[\]]*)\s+(thread\s+)?\[\[\s*([^\]]+?)\s*\]\]\(([^\n;]*)\)/g,
    (_, receiver, threaded, fn, args) => `${threaded ? '__invoke_thread' : '__invoke'}(${receiver}, ${fn}${args.trim() ? ', ' + args : ''})`);
  const imports = [...source.matchAll(/#include scripts\\zm\\(\w+);/g)]
    .map(x => x[1].replace(/^_savequit_/, ''));
  const tokens = [...source.matchAll(tokenPattern)].map(x => x[0]);
  const significant = tokens.map((s, i) => /^\s+$/.test(s) ? null : i).filter(x => x !== null);
  const prev = {}, next = {};
  significant.forEach((index, j) => { prev[index] = significant[j-1]; next[index] = significant[j+1]; });
  // Mark parenthesised triples returned as GSC vectors: `return (a, b, c)`.
  const vector = new Set();
  for (let i = 0; i < tokens.length; i++) {
    if (tokens[i] !== '(' || tokens[prev[i]] !== 'return') continue;
    let depth = 0, commas = 0, j = i;
    for (; j < tokens.length; j++) {
      if (tokens[j] === '(') depth++;
      if (tokens[j] === ')' && --depth === 0) break;
      if (tokens[j] === ',' && depth === 1) commas++;
    }
    if (commas === 2) vector.add(i);
  }
  const locals = new Set();
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (/^[A-Za-z_]\w*$/.test(t) && tokens[prev[i]] !== '.' &&
        (tokens[next[i]] === '=' || (tokens[next[i]] === '+' && tokens[next[next[i]]] === '+'))) locals.add(t);
  }
  const sanitize = t => t.replace(/\\/g, '_').replace('::', '__');
  // `of` only appears in the for-of loops the craftables fixture emits for
  // the stock `foreach` (tools/lib/craftables_stock_fixture.js).
  const KEYWORDS = new Set(['return', 'if', 'else', 'while', 'for', 'switch', 'case',
    'default', 'break', 'continue', 'wait', 'thread', 'of']);
  const expressionEnd = i => (/^[A-Za-z_]\w*$/.test(tokens[prev[i]] || '') &&
    !KEYWORDS.has(tokens[prev[i]])) || tokens[prev[i]] === ']' || tokens[prev[i]] === ')';
  let depth = 0, waiting = 0;
  // The tokenizer reads `]]` as one token, but `e[values[0]][2]` closes two
  // subscripts with it. Track which opener each closer matches: only the
  // `]]` closing a `[[` (function pointer) becomes `)`.
  const brackets = [];
  const chain = tokens.map((t, i) => {
    if (t === '{') depth++;
    if (t === '}') depth--;
    // The position probe waits on the real timer (zone poll, settle frames).
    if (name === 'position' && t === 'wait' && tokens[prev[i]] !== '.' && tokens[next[i]] !== '(' && !expressionEnd(i)) { waiting++; return 'wait('; }
    if (t.startsWith('//') || t.startsWith('#')) return '';
    if (t.startsWith('"')) return t;
    // ccube_power's preflight really waits for the map's listeners. Its own
    // line, so the shared wait list below stays untouched by this lane.
    if (t === 'wait' && name === 'ccube_power' && tokens[prev[i]] !== '.' && tokens[next[i]] !== '(' && !expressionEnd(i)) { waiting++; return 'wait('; }
    // The DLC5 rows wait for their own map's listener (readback) and space
    // notifies by a frame, like the switch threads they complete.
    if (t === 'wait' && name === 'dlc5' && tokens[prev[i]] !== '.' && tokens[next[i]] !== '(' && !expressionEnd(i)) { waiting++; return 'wait('; }
    if (t === '[[') { brackets.push('ptr'); return '('; }
    if (t === ']]') {
      if (brackets[brackets.length - 1] === 'ptr') { brackets.pop(); return ')'; }
      // Two subscript closers (`a[b[c]]`, `e[v[0]][2]`).
      brackets.pop();
      if (brackets[brackets.length - 1] === 'ptr') throw new Error('ambiguous `]]` in ' + name + ' at token ' + i);
      brackets.pop();
      return ']]';
    }
    if (t === ']') brackets.pop();
    if (t === 'wait' && tokens[prev[i]] !== '.' && tokens[next[i]] !== '(' && !expressionEnd(i)) { waiting++; return REAL_WAIT.includes(name) ? 'wait(' : '__wait('; }
    if (t === ';' && waiting) { waiting--; return ');'; }
    if (t.includes('::')) {
      const own = t.match(/^scripts\\zm\\_savequit_(\w+)::(\w+)$/);
      const fn = own ? own[1] + '__' + own[2] : sanitize(t);
      return !own && (expressionEnd(i) || tokens[prev[i]] === 'thread') && tokens[next[i]] === '(' ? '.' + fn : fn;
    }
    if (t === 'thread') return ''; // Scheduling is not an offline oracle.
    // `self endon("event")` is a notification guard, not a call in the GSC
    // grammar; the offline mocks expose it as a no-op method.
    if (t === 'endon' && tokens[next[i]] === '(' && tokens[prev[i]] !== '.') return '.endon';
    if (t === 'size' && tokens[prev[i]] === '.') return 'length';
    if (entityBuiltins.has(t) && tokens[next[i]] === '(' && expressionEnd(i))
      return '.' + t;
    if (tokens[next[i]] === '(' && tokens[prev[i]] !== '.') {
      let owner = names.includes(t) ? name : imports.find(x => modules[x] && modules[x].names.includes(t));
      if (owner) {
        return depth === 0 ? 'function ' + owner + '__' + t : owner + '__' + t;
      }
      // GSC method call (`self foo()`, `player usebuttonpressed()`): the receiver
      // is the previous significant token. Keep it a JS method call.
      const notReceiver = new Set(['if', 'else', 'while', 'for', 'return', 'switch',
        'case', 'default', 'wait', 'thread', 'endon', 'break', 'continue', 'in', 'of']);
      if (/^[A-Za-z_]\w*$/.test(t) && !notReceiver.has(t) && !notReceiver.has(tokens[prev[i]]) &&
          (/^[A-Za-z_]\w*$/.test(tokens[prev[i]]) || tokens[prev[i]] === ']'))
        return '.' + t;
    }
    if (t === '(' && vector.has(i)) return 'vec(';
    // Every subscript compiles to OP_EvalArray whatever the key (see
    // GUESTINDEX below): route it through the guest index check.
    if (t === '[') brackets.push('sub');
    if (t === '[' && expressionEnd(i)) return '[__IX][';
    return t;
  }).join('').replace(/\bwait\s+([0-9.]+);/g, (w, n) => {
    // A module on the real-timer list must never fall back to the suspending
    // __wait: an unbraced `for (...) wait n;` reads as a method call after `)`
    // and would silently suspend the whole transaction (steps []).
    if (REAL_WAIT.includes(name)) throw new Error('unbraced wait in real-timer module ' + name + ': ' + w);
    return '__wait(' + n + ');';
  }).replace(/\[\[([^\]]+?)\]\]\(/g, '($1)(')
    .replace(/(function \w+\([^)]*\)\s*\{)/g, (s) => {
    const params = s.slice(s.indexOf('(')+1,s.indexOf(')')).split(',').map(x=>x.trim());
    const vars = [...locals].filter(x => !params.includes(x));
    // Measured on the T6Requiem VM: appending to a plain array argument does
    // not reach the caller. Model that by giving every array parameter a copy,
    // so a builder that mutates its argument fails here too.
    const copies = params.filter(x => x).map(x =>
      `${x} = Array.isArray(${x}) ? ${x}.slice() : ${x};`).join('\n');
    return s + '\n' + (vars.length ? 'var ' + vars.join(',') + ';\n' : '') + copies + '\n';
  });
  return chain;
}

// The T6Requiem guest VM raises "struct is not an array" when a struct is
// subscripted (measured on zm_ccube_u_waw, 2026-11-10: eight debris entities,
// the registry read and the registry write of snapshot_debris each failed per
// entity, engine offsets +133 and +195). gsc-tool 1.6.2.364 compiles EVERY
// subscript to OP_EvalArray, whatever the key: `s["lit"]`, `s[name]` and
// `s[name + ""]` all emit the key then OP_EvalArray; only `s.field` emits
// OP_EvalFieldVariable (comp + disasm, research/RECON.md 2026-11-10). So the
// unsafe shape is "subscript on a struct", not "runtime key": a literal key on
// a struct is the same OP_EvalArray. The one literal-key read that worked on
// that run, level.zombie_vars["zombie_spawn_delay"], subscripts an ARRAY
// (stock _zm.gsc:853 `level.zombie_vars = [];`), like the runtime keys on
// plain arrays that also worked (level.sq_lookup tables, _savequit_json::put).
// The oracle models exactly that: the translator turns every subscript
// `x[k]` into `x[__IX][k]`, and the __IX getter throws on a spawnstruct
// product and returns the receiver everywhere else (arrays, fixtures,
// strings), for reads and writes alike, so code subscripting a struct fails
// here the way it fails on the device.
const GUESTSTRUCT = Symbol('gueststruct');
const GUESTINDEX = Symbol('guestindex');
function guestIndex() {
  'use strict';
  if (this !== null && this !== undefined && this[GUESTSTRUCT])
    throw new Error('struct is not an array');
  return this;
}
let world = null;
const calls = [];
const gateHeld = Symbol('suspended GSC call');
// Modules whose `wait` advances the world's real timer instead of suspending.
const REAL_WAIT = ['restore', 'transit', 'transit_power', 'highrise_power', 'highrise_machines',
  'nuketown_machines', 'nuketown_schedule', 'tomb', 'tomb_power', 'tomb_world', 'tomb_staffs',
  'tomb_staffs_replay', 'tomb_staffs_charger', 'craft', 'craft_replay', 'prison',
  'prison_craft', 'prison_machines', 'prison_quest', 'prison_transport', 'prison_brutus',
  'declare'];
let exits = [], flushes = [];
let spawned = [], deleted = 0, buttons = [], players = [], previousCalls = 0;
let undefinedKeys = new Set();
const ctx = {
  // Suspend the call at its first wait; exitlevel intentionally returns.
  __wait: () => { throw gateHeld; },
  level: {}, spawnstruct: () => { const s = {}; s[GUESTSTRUCT] = true; return s; },
  isdefined: x => x !== undefined,
  getsubstr: (s,a,b) => s.substring(Math.min(a,s.length),Math.min(b,s.length)),
  vec: (x, y, z) => [x, y, z],
  distancesquared: (a, b) => {
    if (!a || !b) return Infinity;
    return (a[0]-b[0])**2 + (a[1]-b[1])**2 + (a[2]-b[2])**2;
  },
  wait: seconds => world?.advance?.(seconds),
  int: x => Number(x) | 0, float: x => Math.fround(Number(x)),
  tolower: x => String(x).toLowerCase(),
  toupper: x => String(x).toUpperCase(),
  exitlevel: () => { exits.push('exitlevel'); },
  cmdexec: cmd => { flushes.push(cmd); },
  // The mock exposes only the builtin the mod actually calls: the Android guest
  // has no `get_players` row (research/android-guest-gsc.md), so a stray
  // stock-helper call must fail here instead of passing offline.
  getplayers: () => players,
  distance: (a,b) => Math.hypot(a[0]-b[0], a[1]-b[1], a[2]-b[2]),
  spawn: (name, origin) => {
    const ent = {classname: name, origin, deleted: false,
                 delete: () => { deleted++; ent.deleted = true; },
                 // A script_model's own model and visibility (the Origins
                 // biplane sentinel, _savequit_tomb_staffs_replay::sentinel).
                 setmodel: model => { ent.model = model; },
                 ghost: () => { ent.ghosted = true; },
                 // A point entity: touching means inside the volume box.
                 istouching: vol => (world?.positionTouch ? world.positionTouch(origin, false, vol) : 0)};
    spawned.push(ent);
    return ent;
  },
};
let keys = {}, writes = [], reads = [], worldDvars = {}, logs = [];
ctx.logprint = message => logs.push(message);
// Session facts read by _savequit_session (SPEC §1.0). The default is the one
// session the mod supports: local (not online), solo, zombies gametype
// (worldDvars.g_gametype). An op overrides them with `session`:
// {online, private_online, expected}; `expected` defaults to 1, the count stock
// waits for in a solo game (_zm.gsc:283-340). A JSON null makes the builtin
// return undefined, as a guest `nop; ret` stub would (it pushes no value).
let session = {};
const sessionFact = (key, fallback) => !(key in session) ? fallback
  : session[key] === null ? undefined : session[key];
const sessionFlag = key => {
  const value = sessionFact(key, 0);
  return value === undefined ? undefined : (value ? 1 : 0);
};
ctx.sessionmodeisonlinegame = () => sessionFlag('online');
ctx.sessionmodeisprivateonlinegame = () => sessionFlag('private_online');
ctx.getnumexpectedplayers = () => sessionFact('expected', 1);
ctx.getdvar = key => {
  reads.push(key);
  return undefinedKeys.has(key) ? undefined : key in worldDvars ? worldDvars[key] : (keys[key] || '');
};
// Engine setdvar copies the value through CleanDvarValue: at most 1023
// characters are kept, the rest is dropped without an error, and `"` becomes
// `'` (guest 2.3 0x64280c, loop bound 0x6428a4; PC 0x83cf3a;
// research/storage.md §A.1). `writes` records what the script asked
// for, `keys` what the engine keeps: a too-long value reads back truncated.
const ENGINE_VALUE_MAX = 1023;
const cleanDvarValue = value => typeof value !== 'string' ? value
  : value.slice(0, ENGINE_VALUE_MAX).replace(/"/g, "'");
ctx.setdvar = (key, value) => { keys[key] = cleanDvarValue(value); writes.push([key,value]); };
ctx.getarraykeys = value => Object.keys(value);
// Stock builtin (guest table 0x4dd1bc) used by debris capture and by stock
// blockers. It must exist before any op, not only the capture branch.
ctx.strtok = (value, delimiter) => value.split(delimiter);
ctx.getentarray = () => [];
ctx.gettime = () => 0;
ctx.getplayers = () => world ? world.players : players;
ctx.isarray = value => Array.isArray(value);
ctx.__invoke = (receiver, fn, ...args) => {
  const previous = ctx.self;
  ctx.self = receiver;
  try { return fn(...args); } finally { ctx.self = previous; }
};
// __invoke_thread marks a GSC thread spawn: mocks may refuse a synchronous
// call where the stock export is a spawned thread (the b2w perk_think waits
// for a down; a restore that calls it inline would park on that wait).
ctx.__thread_depth = 0;
ctx.__invoke_thread = (receiver, fn, ...args) => {
  ctx.__thread_depth++;
  try { return ctx.__invoke(receiver, fn, ...args); } finally { ctx.__thread_depth--; }
};
// Captured before any op can shadow it: the transit oracles undo a leaked
// injection by reinstalling this, so the reset must keep the depth-tracking
// version (a "neutral" stub that never marks a thread would turn the next
// operation's threaded calls red, review ).
const defaultInvokeThread = ctx.__invoke_thread;
// GSC trigonometry takes degrees; issubstr is a plain substring test.
ctx.cos = deg => Math.cos(deg * Math.PI / 180);
ctx.sin = deg => Math.sin(deg * Math.PI / 180);
ctx.issubstr = (s, sub) => String(s).includes(sub);
// Array builtins (guest common_functions 0x94a, 0x951): remove every element
// equal to the value in place, and membership.
ctx.arrayremovevalue = (array, value) => {
  for (let i = array.length - 1; i >= 0; i--) if (array[i] === value) array.splice(i, 1);
  return array;
};
ctx.isinarray = (array, value) => (Array.isArray(array) && array.includes(value) ? 1 : 0);
// Deterministic draws: the low end by default, the high end on request.
let randomPick = 'low';
ctx.randomintrange = (a, b) => (randomPick === 'high' ? b - 1 : a);
ctx.randomfloatrange = (a, b) => (randomPick === 'high' ? b : a);
vm.createContext(ctx);
// Guest index model (see GUESTINDEX above). Installed on both realms: fixtures
// and `level` are host objects, `[]`/`{}` literals in translated code belong to
// the context realm. Non-enumerable symbol, so key walks never see it.
for (const proto of [Object.prototype, vm.runInContext('Object.prototype', ctx)])
  Object.defineProperty(proto, GUESTINDEX, {get: guestIndex, configurable: true});
ctx.__IX = GUESTINDEX;
const probes = {};
for (const file of fs.readdirSync(path.join(root, 'tools/probe/input')).filter(x => /^_sq_input_.*\.gsc$/.test(x))) {
  const name = file.slice(0, -4);
  const source = fs.readFileSync(path.join(root, 'tools/probe/input', file), 'utf8');
  probes[name] = {source, names: [...source.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1])};
}
Object.assign(modules, probes);

for (const name of Object.keys(modules)) {
  const code = translate(name);
  try { vm.runInContext(code,ctx,{filename:name+'.gsc.js'}); }
  catch(e) { console.error(code); throw e; }
}
function call(module, fn, ...args) { return ctx[module+'__'+fn](...args); }
// Opt-in engine string bound (request field `string_guard`). The guest VM
// refuses a concatenation whose result exceeds 8191 characters (guest 2.3
// Scr_EvalPlus 0x920ebc, "max string length exceeded"), a script error that
// killed the port in probe v1. While a request runs under the guard, every
// translated function that returns a longer string throws that error; the
// request reports it as `string_error` instead of a result.
const ENGINE_STRING_MAX = 8191;
class StringBoundError extends Error {}
function installStringGuard() {
  const originals = {};
  for (const key of Object.keys(ctx)) {
    const fn = ctx[key];
    if (typeof fn !== 'function' || key.startsWith('__') || !key.includes('__')) continue;
    originals[key] = fn;
    ctx[key] = function (...args) {
      const value = fn.apply(this, args);
      if (typeof value === 'string' && value.length > ENGINE_STRING_MAX)
        throw new StringBoundError('max string length exceeded: ' + key + ' built ' + value.length + ' characters');
      return value;
    };
  }
  return () => Object.assign(ctx, originals);
}
function probe(fn, ...args) { return call('_sq_input_edges', fn, ...args); }
function tree(x) { return call('json','parse',JSON.stringify(x)); }
function plain(x) { return x === undefined ? null : JSON.parse(call('json','encode',x)); }
// Collision world for the generic position probe
// (research/restore.md §B.4, §B.7). It models the design's
// HYPOTHESIS about T6 traces (axis-aligned solids, convex start-inside rule);
// the suite tests the decision logic, not the engine. Spec fields:
//   solids   [{min, max, entity?}]  world brushes, or brush models with `entity`
//   volumes  [{kind, targetname?, min, max}]  player_volume/kill_brush/life_brush
//   zones    {name: {is_enabled, enable_after?}}  -> level.zones
//   bodies   [[x, y, z]]  other bodies for positionwouldtelefrag
//   onground false        isonground() after the move
//   drift    [dx, dy, dz] applied once at the first wait after the teleport
//   teleport_error / angles_error  added to the first setorigin/setplayerangles
//   origin_errors [[dx, dy, dz], ...]  added to successive setorigin writes
//                (null = exact); supersedes teleport_error
const HULL_MIN = [-15, -15, 0], HULL_MAX = [15, 15, 70];
function sweepBox(a, b, lo, hi) {
  // Slab test of segment a->b against [lo, hi]; strict inside, touching is free.
  let t0 = 0, t1 = 1;
  for (let i = 0; i < 3; i++) {
    const d = b[i] - a[i];
    if (Math.abs(d) < 1e-9) { if (a[i] <= lo[i] || a[i] >= hi[i]) return null; continue; }
    let ta = (lo[i] - a[i]) / d, tb = (hi[i] - a[i]) / d;
    if (ta > tb) [ta, tb] = [tb, ta];
    t0 = Math.max(t0, ta); t1 = Math.min(t1, tb);
    if (t0 >= t1) return null;
  }
  return t0;
}
function traceSolids(a, b, solids, mins, maxs) {
  let best = 1, hit = null;
  for (const s of solids) {
    const lo = s.min.map((v, i) => v - maxs[i]), hi = s.max.map((v, i) => v - mins[i]);
    const inside = p => p.every((v, i) => v > lo[i] && v < hi[i]);
    if (inside(a)) {
      if (inside(b)) return {fraction: 0, solid: s};   // all-solid
      continue;                                         // leaving: not cut
    }
    const t = sweepBox(a, b, lo, hi);
    if (t !== null && t < best) { best = t; hit = s; }
  }
  return {fraction: best, solid: hit};
}
function positionWorld(out, spec, log) {
  const player = out.player;
  const solids = spec.solids || [];
  const bodies = spec.bodies || [];
  let elapsed = 0, teleported = false, drifted = false;
  let originErrors = (spec.origin_errors || (spec.teleport_error ? [spec.teleport_error] : [])).slice();
  let angleErrors = spec.angles_error ? 1 : 0;
  out.level.zones = {};
  for (const [name, zone] of Object.entries(spec.zones || {}))
    out.level.zones[name] = {is_enabled: zone.is_enabled ? 1 : 0};
  out.positionVolumes = (spec.volumes || []).map(v => ({
    script_noteworthy: v.kind, targetname: v.targetname, min: v.min, max: v.max}));
  out.positionTouch = (origin, hull, vol) => {
    const lo = hull ? origin.map((v, i) => v + HULL_MIN[i]) : origin;
    const hi = hull ? origin.map((v, i) => v + HULL_MAX[i]) : origin;
    return lo.every((v, i) => v <= vol.max[i] && hi[i] >= vol.min[i]) ? 1 : 0;
  };
  out.positionTrace = (a, b) => {
    const r = traceSolids(a, b, solids, HULL_MIN, HULL_MAX);
    log.push(['playerphysicstrace', a, b]);
    return a.map((v, i) => v + (b[i] - v) * r.fraction);
  };
  out.positionGround = (a, b) => {
    const r = traceSolids(a, b, solids, [0, 0, 0], [0, 0, 0]);
    log.push(['groundtrace', a, b]);
    const position = a.map((v, i) => v + (b[i] - v) * r.fraction);
    return r.solid && r.solid.entity ? {position, entity: {targetname: r.solid.entity}} : {position};
  };
  out.positionTelefrag = v => {
    log.push(['positionwouldtelefrag', v]);
    return bodies.some(p => Math.abs(p[0] - v[0]) < 30 && Math.abs(p[1] - v[1]) < 30
      && p[2] < v[2] + 70 && p[2] + 70 > v[2]) ? 1 : 0;
  };
  out.positionSetOrigin = origin => {
    let v = [origin[0], origin[1], origin[2] + 1];
    const error = originErrors.shift();
    if (error) v = v.map((x, i) => x + error[i]);
    teleported = true;
    return v;
  };
  out.positionSetAngles = angles => {
    if (angleErrors) { angleErrors--; return angles.map((x, i) => x + spec.angles_error[i]); }
    return angles;
  };
  const previous = out.advance;
  out.advance = seconds => {
    if (previous) previous(seconds);
    elapsed += seconds;
    for (const [name, zone] of Object.entries(spec.zones || {}))
      if (zone.enable_after !== undefined && elapsed + 1e-9 >= zone.enable_after)
        out.level.zones[name].is_enabled = 1;
    if (teleported && spec.drift && !drifted) {
      drifted = true;
      player.origin = player.origin.map((x, i) => x + spec.drift[i]);
    }
    if (teleported && !drifted && !spec.drift) {
      // The engine settles the 1.0 lift back onto the floor.
      const g = out.positionTrace(player.origin, [player.origin[0], player.origin[1], player.origin[2] - 2]);
      log.pop();
      player.origin = g;
    }
  };
}

// Mock world for the capture adapter: only the engine calls the adapter makes.
function makeWorld(input) {
  const w = input;
  const log = calls;
  // A perk_think exists only for a perk granted by give_perk
  // (_zm_perks.gsc:2062,2152-2176). The map's setperk (Die Rise fastmantle)
  // installs none, so a "<perk>_stop" notify is inert for that perk. A fixture
  // may declare think-less initial perks; by default every perk already held
  // was bought from a machine earlier in this session and has a think.
  const noThink = new Set(Array.isArray(w.player.perks_without_think)
    ? w.player.perks_without_think : []);
  const withThink = new Set((Array.isArray(w.player.perks) ? w.player.perks : [])
    .filter(perk => !noThink.has(perk)));
  const player = addInvulnerability({
    lives: w.player.lives,
    current_melee_weapon: w.player.current_melee_weapon,
    kills: w.player.kills, downs: w.player.downs,
    headshots: w.player.headshots, characterindex: w.player.characterindex,
    origin: w.player.origin, angles: w.player.angles,
    getweaponslistprimaries: () => Array.isArray(w.player.primaries) ? w.player.primaries.slice() : w.player.primaries,
    getweaponammoclip: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][0] : undefined,
    getweaponammostock: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][1] : undefined,
    hasweapon: name => (w.player.held || []).includes(name),
    // Every held record: the primaries plus everything else held (melee,
    // equipment, offhands). Offhands live only in `held`, like the engine.
    getweaponslist: () => [...new Set([...(Array.isArray(w.player.primaries) ? w.player.primaries : []), ...(w.player.held || [])])],
    getperks: () => Array.isArray(w.player.perks) ? w.player.perks.slice() : w.player.perks,
    takeallweapons: () => { log.push(['takeallweapons']); w.player.held = []; w.player.primaries = []; w.player.ammo = {};
      // A map that hands an offhand back right after the take (a respawn-time
      // grant): the restore must neither give it twice nor leave an extra one.
      for (const name of (w.regrant_after_take || [])) { w.player.held.push(name); w.player.ammo[name] = [0, 0]; } },
    giveweapon: (name) => { log.push(['giveweapon', name]); if (!(w.player.held || []).includes(name)) (w.player.held = w.player.held || []).push(name); if (w.primary_ids && w.primary_ids.includes(name)) w.player.primaries.push(name);
      // An engine grant comes with the asset's default ammunition; a fixture
      // declares it so the restore must overwrite it with the saved count.
      if (w.give_ammo && w.give_ammo[name]) (w.player.ammo ||= {})[name] = w.give_ammo[name].slice(); },
    setweaponammoclip: (name, n) => { log.push(['setweaponammoclip', name, n]);
      // An engine that clamps the write (offhand_clip_cap): only readback sees it.
      if (w.offhand_clip_cap && name in w.offhand_clip_cap) n = Math.min(n, w.offhand_clip_cap[name]);
      (w.player.ammo[name] ||= [0,0])[0] = n; },
    setweaponammostock: (name, n) => { log.push(['setweaponammostock', name, n]); (w.player.ammo[name] ||= [0,0])[1] = n; },
    switchtoweaponimmediate: (name) => log.push(['switchtoweaponimmediate', name]),
    // Stock offhand helpers, bodies as read (research/capture.md Q2):
    // set_player_tactical_grenade (_zm_utility.gsc:3297-3301),
    // player_give_cymbal_monkey (_zm_weap_cymbal_monkey.gsc:31-36),
    // claymore_setup (_zm_weap_claymore.gsc:198-207, every map patch).
    maps_mp_zombies__zm_utility__set_player_tactical_grenade: (name) => {
      log.push(['player_notify', 'new_tactical_grenade', name]);
      player.current_tactical_grenade = name;
    },
    maps_mp_zombies__zm_weap_cymbal_monkey__player_give_cymbal_monkey: () => {
      log.push(['stock_give_cymbal_monkey']);
      player.giveweapon('cymbal_monkey_zm');
      player.maps_mp_zombies__zm_utility__set_player_tactical_grenade('cymbal_monkey_zm');
      log.push(['stock_monkey_watcher']);
    },
    maps_mp_zombies__zm_weap_claymore__claymore_setup: () => {
      log.push(['stock_claymore_setup']);
      log.push(['stock_claymore_watch']);
      player.giveweapon('claymore_zm');
      player.current_placeable_mine = 'claymore_zm';
      player.setweaponammostock('claymore_zm', 2);
    },
    setorigin: (origin) => { log.push(['setorigin', origin]);
      // Position world: the engine body as read (design §1), z += 1.0, plus
      // an optional fixture error on the first write only.
      if (w.position) { player.origin = out.positionSetOrigin(origin); return; }
      if (w.fail_position_once) { w.fail_position_once = false; } else if (!w.player.clamped) player.origin = origin; },
    setplayerangles: (angles) => { log.push(['setplayerangles', angles]);
      player.angles = w.position ? out.positionSetAngles(angles) : angles; },
    // Position probe player surface (design §2). Inert outside a position world.
    setvelocity: (v) => { log.push(['setvelocity', v]); },
    isonground: () => (w.position ? (w.position.onground === false ? 0 : 1) : 1),
    arecontrolsfrozen: () => (player.frozen ? 1 : 0),
    freezecontrols: (b) => { log.push(['freezecontrols', b ? 1 : 0]); player.frozen = b ? 1 : 0; },
    istouching: (vol) => (out.positionTouch ? out.positionTouch(player.origin, true, vol) : 0),
    notify: event => {
      log.push(['player_notify', event]);
      w.player.perks = w.player.perks.filter(perk => {
        if (event !== perk + '_stop' || !withThink.has(perk)) return true;
        withThink.delete(perk);
        return false;
      });
    },
    setperk: perk => {
      // Stock map grant: installs no perk_think, so notify cannot remove it.
      log.push(['setperk', perk]);
      if (!w.player.perks.includes(perk)) w.player.perks.push(perk);
    },
    maps_mp_zombies__zm_perks__give_perk: (perk) => {
      log.push(['give_perk', perk]);
      if (!w.player.perks.includes(perk)) w.player.perks.push(perk);
      withThink.add(perk);
      if (perk === 'specialty_quickrevive') {
        player.lives = 1;
        if (out.level.solo_game_free_player_quickrevive !== undefined)
          out.level.solo_game_free_player_quickrevive = undefined;
        else out.level.solo_lives_given = (out.level.solo_lives_given || 0) + 1;
        if (out.level.solo_lives_given >= 3) {
          log.push(['stock_solo_revive_flag']);
          // ZP:2029-2030 on the Nuketown world, which models the reaction.
          if (out.nuketownEntries) out.level.flag.solo_revive = 1;
        }
        player.maps_mp_zombies__zm_perks__solo_revive_buy_trigger_move(perk);
      }
    },
    maps_mp_zombies__zm_perks__solo_revive_buy_trigger_move: perk => {
      log.push(['stock_quickrevive_triggers', perk, out.level.solo_lives_given]);
      // solo_revive_buy_trigger_move_trigger (ZP:1937-1949): at the quota the
      // revive use trigger goes off for good.
      if (out.nuketownBuyTriggerMove) out.nuketownBuyTriggerMove();
    },
  });
  // Carried buildable pieces live on this stock field; a world that sets it is
  // captured as a real hand-carried piece instead of an empty hand.
  if (w.player.current_buildable_pieces)
    player.current_buildable_pieces = w.player.current_buildable_pieces;
  // Script-side offhand identities (_zm_utility.gsc:3213-3345).
  for (const field of ['current_lethal_grenade', 'current_tactical_grenade', 'current_placeable_mine'])
    if (w.player[field] !== undefined) player[field] = w.player[field];
  // DLC5 perk fields (research/emulated-perks.md §3.2-3.3): the perma-perk
  // table rebuilt from stats, and the Easter-egg retention flag.
  for (const field of ['pers_upgrades_awarded', '_retain_perks'])
    if (w.player[field] !== undefined) player[field] = w.player[field];
  let scoreValue = w.player.score;
  Object.defineProperty(player, 'score', {
    get: () => scoreValue,
    set: (value) => { scoreValue = value; log.push(['score', value]); },
  });
  const out = {level: Object.assign({}, w.level || {}), players: [player], player,
               time: w.time,
               // The live weapon records of the player mock, for a map world
               // that models its own grants and takes (tomb_staffs_fixture.js).
               held: () => (w.player.held ||= []), primaries: () => (w.player.primaries ||= []),
               ammo: () => (w.player.ammo ||= {})};
  // Moon's offhand give hook (zm_moon.gsc:1150-1173): a level function pointer,
  // so a JSON world can only ask for it.
  if (w.offhand_override)
    out.level.zombiemode_offhand_weapon_give_override = function (name) {
      log.push(['map_offhand_override', name]);
      if (name !== 'zombie_black_hole_bomb' && name !== 'zombie_quantum_bomb') return 0;
      player.giveweapon(name);
      player.maps_mp_zombies__zm_utility__set_player_tactical_grenade(name);
      return 1;
    };
  // Stock Mystery Box chests (_zm_magicbox.gsc hide_chest/show_chest): the
  // pacing replay moves the box through these two calls only.
  for (const chest of (out.level.chests || [])) {
    chest.maps_mp_zombies__zm_magicbox__hide_chest = () => { log.push(['hide_chest', chest.script_noteworthy]); chest.hidden = 1; };
    chest.maps_mp_zombies__zm_magicbox__show_chest = () => { log.push(['show_chest', chest.script_noteworthy]); chest.hidden = 0; };
  }
  const entities = (list, kind) => (list || []).map(e => {
    const ent = e;
    ent.common_scripts_utility__trigger_off = () => {
      log.push(['trigger_off', ent.target]);
      if (!ent.trigger_off) {
        ent.realorigin = ent.origin.slice();
        ent.origin = [ent.origin[0], ent.origin[1], ent.origin[2] - 10000];
        ent.trigger_off = 1;
      }
    };
    for (const model of (ent.doors || [])) {
      for (const op of ['notsolid', 'connectpaths', 'rotateto', 'moveto'])
        model[op] = (...args) => { log.push([op, model.id, ...args]); model[op + '_called'] = true; };
    }
    // An engine that refuses the write: the script sets 1 but the field keeps
    // reading 0, so only the readback can notice.
    if (kind === 'door' && w.fail_door_open)
      Object.defineProperty(ent, '_door_open', {get: () => 0, set: () => {}, configurable: true});
    ent.notify = function (event, who, force) {
      log.push(['notify', kind, ent.script_flag || ent.target || null, event, force]);
      if (kind === 'debris' && !w.fail_debris) {
        // Stock debris_think charges the purchaser, then deletes its trigger.
        player.score = player.score - (ent.zombie_cost === undefined ? 1000 : ent.zombie_cost);
        const index = out.debris.indexOf(ent);
        if (index >= 0) out.debris.splice(index, 1);
      }
    };
    return ent;
  });
  out.doors = entities(w.doors, 'door');
  out.debris = entities(w.debris, 'debris');
  out.powerEntities = {};
  if (w.power_lab) {
    const pieces = ['hand', 'body', 'lever'].map(part => ({
      buildablename: 'powerswitch', modelname: 'p6_zm_buildable_pswitch_' + part,
      buildable_slot: 0, built: out.level.buildables_built?.powerswitch ? 1 : 0,
    }));
    const zone = {pieces, buildable_slot: 0, built: out.level.buildables_built?.powerswitch ? 1 : 0};
    const stub = {equipname: 'powerswitch', origin: [0, 0, 0], built: zone.built, buildablezone: zone};
    out.level.buildable_stubs = [stub];
    out.level.buildables_built ||= {};
    out.level.flag ||= {power_on: 0};
    for (const piece of pieces) out.powerEntities['powerswitch_' + piece.modelname] = {};
    let held, elapsed = 0, switchReady = Infinity, completes;
    const listenerAt = w.power_listener_at ?? 0;
    const hand = out.powerEntities.powerswitch_p6_zm_buildable_pswitch_hand;
    const lever = out.powerEntities.powerswitch_p6_zm_buildable_pswitch_lever;
    hand.islinkedto = target => elapsed >= listenerAt && target === lever;
    if (out.level.buildables_built.powerswitch) switchReady = 0;
    out.advance = seconds => {
      elapsed += seconds;
      if (completes !== undefined && elapsed >= completes && !w.fail_power_switch) {
        out.level.flag.power_on = out.level.flag.power_on ? 0 : 1;
        out.level.power_event_in_progress = 0;
        completes = undefined;
      }
    };
    player.maps_mp_zombies__zm_buildables__player_get_buildable_piece = () => held;
    player.maps_mp_zombies__zm_buildables__player_take_piece = piece => {
      log.push(['stock_take_piece', piece.modelname]); held = piece;
    };
    stub.maps_mp_zombies__zm_buildables__onuseplantobjectuts = () => {
      log.push(['stock_place_callback', held.modelname]);
    };
    player.maps_mp_zombies__zm_buildables__player_build = () => {
      log.push(['stock_player_build', held.modelname]);
      if (!w.fail_power_craft) held.built = 1;
      held = undefined;
      if (pieces.every(p => p.built)) {
        out.level.buildables_built.powerswitch = 1; zone.built = 1; stub.built = 1;
        log.push(['stock_built_notify', elapsed, elapsed >= listenerAt]);
        if (elapsed >= listenerAt) switchReady = elapsed + 0.05;
      }
    };
    out.powerEntities.powerswitch_buildable_trigger_power = {notify: event => {
      log.push(['stock_power_trigger', event]);
      if (elapsed < switchReady) return; // notification before listener is lost
      out.level.power_event_in_progress = 1;
      completes = elapsed + 30.3;
    }};
    if (w.missing_power_entity) delete out.powerEntities[w.missing_power_entity];
  }
  player.frozen = w.player.frozen ? 1 : 0;
  if (w.position) positionWorld(out, w.position, log);
  if (w.highrise) highriseWorld(out, w.highrise, log);
  if (w.nuketown) nuketownWorld(out, w.nuketown, log);
  if (w.ccube) ccubeWorld(out, w.ccube, log);
  // After ccube: zm_ccube_u_waw is both, and b2w chains its entity lookup.
  if (w.b2w) b2wWorld(out, w.b2w, log);
  if (w.dlc5) dlc5World(out, w.map, w.dlc5, log);
  if (w.tomb) tombWorld(out, w.tomb, log);
  // Mob craftables: extracted _zm_craftables and Mob bodies
  // (tools/lib/craftables_stock_fixture.js).
  if (w.craftables) require('./craftables_stock_fixture').world(out, w.craftables, log, {ctx, translate, modules, vm, root});
  // Mob afterlife and perk shockboxes. After the craftables: both worlds write
  // level.n_quest_iteration_count and level.is_forever_solo_game, which the
  // perk part owns (research/prison.md §B.7), so a combined Mob
  // world takes them, and their `unset_level` removals, from the prison
  // fixture.
  if (w.prison) prisonWorld(out, w.prison, log);
  return out;
}

// waw2bo2 (B2W) perk layer, bodies as read (research/emulated-perks.md §3.1):
// the 0.2.14/0.2.15 switch of waw_perk_emulated (U/waw/_waw2bo2_compat.gsc:
// 1358-1381, C:1965-1985), waw_setperk (U:1383-1405: an emulated id goes to
// self.waw2bo2_perks, any other to the engine setperk), and the purchase tail
// of the module that sells the perk (perk_hud_create writes
// self.perk_hud[perk], U/waw/_zombiemode_perks.gsc:770-828; perk_think is a
// thread that waits for a down). Spec fields:
//   marker false        no level.waw2bo2_compat_ready (B1)
//   table [ids]         self.waw2bo2_perks held at load (a map grant)
//   emulated [ids]      what waw_perk_emulated answers (default: the switch)
//   vending {targetname: [ids]}  live machines; a targetname present proves
//                       its module (zombie_vending -> _zombiemode_perks,
//                       zombie_vending_black_ops -> _zombiemode_perks_black_ops)
//   absent ["module:fn"]  exports getfunction resolves to undefined
//   drop [ids]          ids waw_setperk does not record (a failed grant)
// A lookup into a module no live trigger proves is logged as
// getfunction_unproven: the guest never measured a missing-module lookup.
const B2W_SWITCH = ['specialty_altmelee', 'specialty_boost', 'specialty_exposeenemy',
  'specialty_fraggrenade', 'specialty_gas_mask', 'specialty_greased_barrings', 'specialty_leadfoot',
  'specialty_null', 'specialty_ordinance', 'specialty_shades', 'specialty_specialgrenade',
  'specialty_water_cooled', 'specialty_weapon_bazooka', 'specialty_weapon_bouncing_betty',
  'specialty_weapon_flamethrower'];
const B2W_MODULES = {zombie_vending: 'maps/mp/waw/_zombiemode_perks',
                     zombie_vending_black_ops: 'maps/mp/waw/_zombiemode_perks_black_ops'};
const B2W_COMPAT = 'maps/mp/waw/_waw2bo2_compat';
function b2wWorld(out, cfg, log) {
  const level = out.level, player = out.player;
  if (cfg.marker !== false) level.waw2bo2_compat_ready = 1;
  const emulated = new Set(cfg.emulated || B2W_SWITCH);
  // Names T6's perk table lacks (research §1): setperk raises `Unknown perk`.
  const unknownToEngine = new Set(B2W_SWITCH);
  const vending = cfg.vending || {};
  const absent = new Set(cfg.absent || []);
  if (cfg.table) {
    player.waw2bo2_perks = {};
    player.perk_hud = {};
    for (const id of cfg.table) { player.waw2bo2_perks[id] = 1; player.perk_hud[id] = {perk: id}; }
  }
  const receiver = (name) => { if (ctx.self !== player) throw new Error(name + ' called on a non-player receiver'); };
  const fns = {};
  fns[B2W_COMPAT + ':waw_perk_emulated'] = perk => (emulated.has(perk) ? 1 : 0);
  fns[B2W_COMPAT + ':waw_setperk'] = perk => {
    receiver('waw_setperk');
    log.push(['waw_setperk', perk]);
    if (!emulated.has(perk)) {
      if (unknownToEngine.has(perk)) { log.push(['unknown_perk', perk]); return; }
      player.setperk(perk);
      return;
    }
    // `drop`: a map whose waw_setperk did not record the id (readback case).
    if ((cfg.drop || []).includes(perk)) return;
    player.waw2bo2_perks ||= {};
    player.waw2bo2_perks[perk] = 1;
  };
  for (const [targetname, module] of Object.entries(B2W_MODULES)) {
    if (!(targetname in vending)) continue;
    fns[module + ':perk_hud_create'] = perk => {
      receiver('perk_hud_create');
      log.push(['perk_hud_create', targetname, perk]);
      player.perk_hud ||= {};
      if (player.perk_hud[perk]) log.push(['perk_hud_overwritten', perk]);
      player.perk_hud[perk] = {perk};
    };
    fns[module + ':perk_think'] = perk => {
      receiver('perk_think');
      // Stock perk_think is a spawned thread that waits for a down (a grant the
      // replay made synchronous would hang the restore on that wait). The
      // replay threads it (_savequit_emulated_perks.gsc:224); refuse otherwise.
      if (!(ctx.__thread_depth > 0)) throw new Error('perk_think must run as a thread');
      log.push(['perk_think', targetname, perk]);
    };
  }
  const proven = new Set([B2W_COMPAT, ...Object.keys(vending).map(t => B2W_MODULES[t])]);
  out.b2wGetfunction = (file, fn) => {
    log.push(['getfunction', file, fn]);
    if (cfg.marker === false || !proven.has(file)) { log.push(['getfunction_unproven', file, fn]); return undefined; }
    const key = file + ':' + fn;
    return absent.has(key) ? undefined : fns[key];
  };
  const prior = out.entarray;
  out.entarray = (name, field) => {
    if (field === 'targetname' && name in B2W_MODULES)
      return (vending[name] || []).map(id => ({targetname: name, script_noteworthy: id}));
    return prior ? prior(name, field) : undefined;
  };
  out.b2wSummary = () => ({table: Object.keys(player.waw2bo2_perks || {}),
                           hud: Object.keys(player.perk_hud || {})});
}

// Stock-shaped Die Rise machine world (PC x86 GSC sources, see
// research/die-rise.md Q1/Q2). Positions are fixture values, not
// map claims: what the oracle checks is which anchor/elevator each machine
// ends on, never a coordinate.
const HIGHRISE_KEYS = ['bldg1b', 'bldg1c', 'bldg1d', 'bldg3', 'bldg3b', 'bldg3c', 'bldg3d'];
// init_elevator_perks (zm_highrise_elevators.gsc:746-784) and the machine
// targetnames of perk_machine_spawn_init (_zm_perks.gsc:2935-3038).
const HIGHRISE_PERKS = {
  specialty_quickrevive: ['zombie_vending_revive', 'revive_on', 'vending_revive'],
  specialty_finalstand: ['p6_zm_vending_chugabud', 'chugabud_on', 'vending_chugabud'],
  specialty_fastreload: ['zombie_vending_sleight', 'sleight_on', 'vending_sleight'],
  specialty_additionalprimaryweapon: ['zombie_vending_three_gun', 'specialty_additionalprimaryweapon_power_on', 'vending_additionalprimaryweapon'],
  specialty_armorvest: ['zombie_vending_jugg', 'juggernog_on', 'vending_jugg'],
  specialty_rof: ['zombie_vending_doubletap2', 'doubletap_on', 'vending_doubletap'],
  specialty_weapupgrade: ['p6_anim_zm_buildable_pap', 'Pack_A_Punch_on', 'vending_packapunch'],
};
function highriseWorld(out, hr, log) {
  const level = out.level;
  level.flag = Object.assign({}, level.flag || {}, {power_on: hr.power_on ? 1 : 0, perks_ready: 0});
  level.elevators = {};
  const anchors = {};
  HIGHRISE_KEYS.forEach((key, k) => {
    const body = {targetname: 'elevator_' + key + '_body', origin: [1000 * k, 500, 0]};
    level.elevators[key] = {name: key.slice(4), body};
    anchors[key] = {targetname: 'zm_perk_machine_override', script_parameters: key,
                    script_linkent: body, origin: [1000 * k, 500, 100], angles: [0, 45 * k, 0]};
  });
  const machines = {}, triggers = [], byTarget = {};
  const linker = ent => {
    ent.islinkedto = target => ent.linkedTo !== undefined && ent.linkedTo === target;
    return ent;
  };
  for (const [perk, key] of Object.entries(hr.layout)) {
    const anchor = anchors[key];
    const [model, notify, vending] = HIGHRISE_PERKS[perk];
    Object.assign(anchor, {model, script_noteworthy: perk, turn_on_notify: notify});
    const machine = linker({targetname: vending, model, origin: anchor.origin.slice(),
                            angles: anchor.angles.slice()});
    if (perk === 'specialty_weapupgrade' && hr.pap_flag) machine.target = 'pack_flag';
    const bump = linker({targetname: 'audio_bump_trigger', origin: anchor.origin.slice()});
    const trigger = linker({targetname: 'zombie_vending', target: vending, script_noteworthy: perk,
                            origin: [anchor.origin[0], anchor.origin[1], anchor.origin[2] + 30],
                            bump, machine});
    machines[vending] = machine; byTarget[vending] = trigger; triggers.push(trigger);
  }
  // Index 0 is the forced Quick Revive struct (zm_highrise_elevators.gsc:819).
  const qr = anchors[hr.layout.specialty_quickrevive];
  level.random_perk_structs = [qr, ...HIGHRISE_KEYS.map(k => anchors[k]).filter(a => a !== qr)];
  if (hr.anchor_count !== undefined) level.random_perk_structs = level.random_perk_structs.slice(0, hr.anchor_count);
  level.powered_items = triggers.map(trigger => ({target: trigger,
    power: hr.power_on || trigger.script_noteworthy === 'specialty_quickrevive' ? 1 : 0}));
  out.vending = triggers;
  out.highriseAnchors = anchors;
  out.highriseMachines = machines;
  out.highriseTriggers = byTarget;
  // random_elevator_perks (zm_highrise_elevators.gsc:840-912): get_perk_elevator
  // matches the anchor script_noteworthy to the machine targetname, then links.
  out.highriseLink = () => {
    for (const [vending, machine] of Object.entries(machines)) {
      const trigger = byTarget[vending];
      const anchor = level.random_perk_structs.find(s => s.script_noteworthy
        && HIGHRISE_PERKS[s.script_noteworthy][2] === vending);
      trigger.linkedTo = machine;
      if (vending !== 'vending_packapunch') trigger.bump.linkedTo = machine;
      if (!anchor || hr.unlinked === anchor.script_noteworthy) continue;
      anchor.script_linkent.perk_type = vending === 'vending_packapunch' ? 'specialty_weapupgrade' : vending;
      machine.linkedTo = anchor.script_linkent;
      if (vending !== 'vending_packapunch') machine._linked_ent = anchor.script_linkent;
      if (vending === 'vending_revive') level.quick_revive_linked_ent = anchor.script_linkent;
    }
    level.flag.perks_ready = 1;
    if (hr.qr_exhausted) {
      // A match saved after the third solo Quick Revive: the stock counters
      // as give_perk leaves them (_zm_perks.gsc:2017-2030), then the machine
      // threads below.
      const q = Object.assign({flag: true, given: 3}, hr.qr_exhausted === true ? {} : hr.qr_exhausted);
      level.solo_lives_given = q.given;
      if (q.flag) level.flag.solo_revive = 1;
      out.highriseExhaustRevive(q.keep_linked_ent !== false);
    }
  };
  // The stock reaction to flag solo_revive on Die Rise: revive_solo_fx unlinks
  // the machine and lifts it 40 units (_zm_perks.gsc:1158-1172),
  // disable_quickrevive hides it (_zm_perks.gsc:3317-3384), and
  // quick_revive_solo_watch unlinks and drops the use trigger on revive_hide
  // (zm_highrise_elevators.gsc:28-47). unlink() leaves _linked_ent in place.
  out.highriseExhaustRevive = (keepLinkedEnt = true) => {
    const machine = machines.vending_revive, trigger = byTarget.vending_revive;
    if (!machine || out.highriseRevivePoofed) return;
    out.highriseRevivePoofed = true;
    machine.linkedTo = undefined;
    machine.origin = [machine.origin[0], machine.origin[1], machine.origin[2] + 40];
    machine.ishidden = 1;
    if (!keepLinkedEnt) machine._linked_ent = undefined;
    trigger.linkedTo = undefined;
    trigger.origin = [trigger.origin[0], trigger.origin[1], trigger.origin[2] - 10000];
  };
  // revive_solo_fx waits on the flag (_zm_perks.gsc:1158); the restore raises
  // it through give_perk or flag_set once solo_lives_given reaches 3.
  out.highriseReviveFx = () => {
    if (level.flag.perks_ready && level.solo_lives_given >= 3) {
      level.flag.solo_revive = 1;
      out.highriseExhaustRevive();
    }
  };
  if (hr.linked) out.highriseLink();
  // electric_switch (zm_highrise.gsc:1112-1140) waits on use_elec_switch; the
  // flag drives the _zm_power cascade one network frame per item.
  let elapsed = 0, pressed;
  const sw = {targetname: 'use_elec_switch', notify: (event, ...args) => {
    log.push(['stock_switch_notify', event, args.length]);
    if (event !== 'trigger' || hr.listener === false || pressed !== undefined) return;
    pressed = elapsed;
  }};
  out.advance = seconds => {
    elapsed += seconds;
    if (pressed === undefined || hr.fail_power) return;
    if (elapsed + 1e-9 >= pressed + 0.3) level.flag.power_on = 1;
    level.powered_items.forEach((item, i) => {
      if (!hr.fail_machines_power && elapsed + 1e-9 >= pressed + 0.3 + 0.05 * (i + 1)) item.power = 1;
    });
  };
  // Which anchor an entity stands on, by position (anchor origin + offset).
  const keyAt = (origin, dz) => HIGHRISE_KEYS.find(k => {
    const a = anchors[k].origin;
    return origin[0] === a[0] && origin[1] === a[1] && origin[2] === a[2] + dz;
  }) ?? null;
  const bodyKey = body => HIGHRISE_KEYS.find(k => level.elevators[k].body === body) ?? null;
  out.highriseSummary = () => {
    const result = {machines: {}, structs: {}, power_on: level.flag.power_on,
                    perks_ready: level.flag.perks_ready,
                    powered: level.powered_items.filter(item => item.power).length};
    for (const [perk, row] of Object.entries(HIGHRISE_PERKS)) {
      const machine = machines[row[2]];
      if (!machine) continue;
      const trigger = byTarget[row[2]];
      const anchor = machine.angles === undefined ? null
        : HIGHRISE_KEYS.find(k => anchors[k].angles[1] === machine.angles[1]) ?? null;
      result.machines[perk] = {anchor: keyAt(machine.origin, 0), angles: anchor,
        trigger: keyAt(trigger.origin, 30), bump: keyAt(trigger.bump.origin, 0),
        linked: bodyKey(machine.linkedTo), linked_ent: bodyKey(machine._linked_ent),
        hidden: machine.ishidden ? 1 : 0,
        perk_type: machine.linkedTo ? machine.linkedTo.perk_type ?? null : null};
    }
    for (const k of HIGHRISE_KEYS)
      result.structs[k] = {script_noteworthy: anchors[k].script_noteworthy ?? null,
                           model: anchors[k].model ?? null, turn_on_notify: anchors[k].turn_on_notify ?? null};
    return result;
  };
  const named = {use_elec_switch: sw, elec_switch: {targetname: 'elec_switch'}};
  if (hr.missing_entity) delete named[hr.missing_entity];
  out.lookup = (name, field) => {
    if (field === 'target') return byTarget[name];
    if (name in machines) return machines[name];
    return named[name];
  };
}

// Stock-shaped Nuketown machine world (PC x86 GSC, research/nuketown.md;
// NP = zm_nuked_perks.gsc, ZP = _zm_perks.gsc). Ten location keys as measured in
// the map entities (solo revive pool 1..4, the others 5..10). Coordinates are
// fixture values derived from the key, so a summary can say which location an
// entity stands on; they are not map claims.
const NUKETOWN_PERKS = {
  specialty_quickrevive: ['vending_revive', 'revive_on', 10],
  specialty_fastreload: ['vending_sleight', 'sleight_on', 5],
  specialty_rof: ['vending_doubletap', 'doubletap_on', 20],
  specialty_armorvest: ['vending_jugg', 'juggernog_on', 0],
  specialty_weapupgrade: ['vending_packapunch', 'Pack_A_Punch_on', 0],
};
const NUKETOWN_FLAG = 'perk_vehicle_bringing_in_perk';
function nuketownLoc(loc) {
  return {origin: [100 * loc, 50 * loc, 0], angles: [0, 30 * loc, 0]};
}
// bring_perk's offset (NP:183-209), computed independently of the mod: the
// mock uses Math on radians, the mod cos/sin in degrees.
function nuketownOffset(name, angles) {
  const k = name.includes('doubletap') ? 20 : name.includes('sleight') ? 5
    : name.includes('revive') ? 10 : name.includes('jugger') ? 10 : 0;
  const yaw = (angles[1] - 90) * Math.PI / 180, pitch = angles[0] * Math.PI / 180;
  return [-k * Math.cos(pitch) * Math.cos(yaw), -k * Math.cos(pitch) * Math.sin(yaw)];
}
function nuketownWorld(out, nk, log) {
  const level = out.level;
  level.flag = Object.assign({}, level.flag || {});
  if (!nk.flag_undeclared) level.flag[NUKETOWN_FLAG] = nk.flag ? 1 : 0;
  // revive_solo_fx declares it at the first turn_revive_on pass (ZP:1149-1153).
  if (level.flag.solo_revive === undefined) level.flag.solo_revive = 0;
  if (nk.blackscreen !== undefined) level.flag.initial_blackscreen_passed = nk.blackscreen ? 1 : 0;
  const revivePool = nk.revive_pool || [1, 2, 3, 4];
  const perkPool = nk.perk_pool || [5, 6, 7, 8, 9, 10];
  // Every pool struct targets its key's crate-pile blocker, drawn or not
  // (NP:51,58,75,85: getent(struct.target, "targetname")). `untargeted` lists
  // keys whose struct has no target.
  const poolStruct = loc => {
    const s = {script_int: loc, ...nuketownLoc(loc), target: 'blocker_' + loc};
    if ((nk.untargeted || []).includes(loc)) delete s.target;
    return s;
  };
  if (!nk.pools_unreadable) {
    // array_randomize then index 0 becomes the solo revive override (NP:55-60).
    const drawn = nk.draw.specialty_quickrevive;
    const order = [drawn, ...revivePool.filter(loc => loc !== drawn)];
    level.random_revive_structs = order.map(poolStruct);
    if (revivePool.includes(drawn)) level.random_revive_structs[0].script_noteworthy = 'specialty_quickrevive';
    level.random_perk_structs = perkPool.map(poolStruct);
  }
  const blockers = {};
  const blocker = loc => {
    if (blockers[loc]) return blockers[loc];
    const b = {id: 'blocker_' + loc, hidden: 0, deleted: 0};
    b.hide = () => { log.push(['blocker_hide', b.id]); b.hidden = 1; };
    b.show = () => { log.push(['blocker_show', b.id]); b.hidden = 0; };
    // A method on a deleted entity is a script error in the VM.
    b.delete = () => {
      if (b.deleted) throw new Error('delete on a deleted blocker ' + b.id);
      log.push(['blocker_delete', b.id]); b.deleted = 1;
    };
    return (blockers[loc] = b);
  };
  // A map script_model per key: undrawn keys keep theirs shown.
  for (const loc of [...revivePool, ...perkPool]) blocker(loc);
  let elapsed = 0;
  const lifting = new Set(nk.lifting || []);
  const liftDone = nk.lift_seconds ?? 1;
  const triggers = [], entries = {};
  const lifted = (pos, fraction) => [pos[0], pos[1], pos[2] + 8000 * fraction];
  for (const [perk, [vending, notify]] of Object.entries(NUKETOWN_PERKS)) {
    if (nk.missing === perk) continue;
    const loc = nk.draw[perk];
    const place = nuketownLoc(loc);
    const machine = {targetname: vending, script_int: loc, turn_on_notify: notify,
                     original_pos: place.origin.slice(), original_angles: place.angles.slice(),
                     origin: lifted(place.origin, lifting.has(perk) ? 0.5 : 1), angles: place.angles.slice()};
    if (nk.no_loc === perk) delete machine.script_int;
    if (perk === 'specialty_weapupgrade' && nk.pap_flag) machine.target = 'pack_flag';
    machine.notify = event => log.push(['machine_notify', perk, event]);
    machine.hide = () => { log.push(['machine_hide', perk]); machine.hidden = 1; };
    machine.show = () => { machine.hidden = 0; };
    machine.maps_mp_zombies__zm_perks__perk_fx = (fx, off) =>
      log.push(['perk_fx', perk, fx === undefined ? null : fx, off === undefined ? null : off]);
    const clip = {origin: place.origin.slice(), angles: place.angles.slice()};
    clip.connectpaths = () => log.push(['connectpaths', perk, clip.origin.slice()]);
    clip.disconnectpaths = () => log.push(['disconnectpaths', perk, clip.origin.slice()]);
    clip.common_scripts_utility__trigger_off = () => {
      log.push(['clip_trigger_off', perk]);
      if (!clip.trigger_off) {
        clip.realorigin = clip.origin.slice();
        clip.origin = [clip.origin[0], clip.origin[1], clip.origin[2] - 10000];
        clip.trigger_off = 1;
      }
    };
    const bump = {origin: place.origin.slice()};
    const real = [place.origin[0], place.origin[1], place.origin[2] + 30];
    const trigger = {targetname: 'zombie_vending', script_noteworthy: nk.rename?.[perk] ?? perk,
                     target: vending, machine, clip, bump, blocker_model: blocker(loc),
                     realorigin: real, origin: [real[0], real[1], real[2] - 10000], trigger_off: 1};
    if (nk.no_machine === perk) delete trigger.machine;
    trigger.common_scripts_utility__trigger_off = () => {
      log.push(['trigger_off', perk]);
      if (!trigger.trigger_off) {
        trigger.realorigin = trigger.origin.slice();
        trigger.origin = [trigger.origin[0], trigger.origin[1], trigger.origin[2] - 10000];
        trigger.trigger_off = 1;
      }
    };
    trigger.common_scripts_utility__trigger_on = () => {
      log.push(['trigger_on', perk]);
      if (trigger.realorigin !== undefined) trigger.origin = trigger.realorigin.slice();
      trigger.trigger_off = undefined;
    };
    triggers.push(trigger);
    entries[perk] = {machine, trigger, clip, bump};
  }
  if (nk.duplicate) triggers.push({...triggers[0]});
  // The stock end state of bring_perk (NP:182-247), damage marker included, for
  // machines the stock delivery landed before the mod could act.
  const stockLand = perk => {
    const {machine, trigger} = entries[perk];
    const [dx, dy] = nuketownOffset(machine.targetname, machine.original_angles);
    if (perk === 'specialty_quickrevive') trigger.blocker_model.hide();
    else trigger.blocker_model.delete();
    machine.original_pos = [machine.original_pos[0] + dx, machine.original_pos[1] + dy, machine.original_pos[2]];
    machine.origin = machine.original_pos.slice();
    trigger.origin = trigger.realorigin.slice();
    trigger.trigger_off = undefined;
    log.push(['stock_landing', perk]);
  };
  for (const perk of (nk.landed || [])) stockLand(perk);
  // The stock solo Quick Revive exhaustion (ZP = _zm_perks.gsc): at the quota
  // the use trigger goes off (ZP:1937-1949); revive_solo_fx, waiting on flag
  // solo_revive, flies the machine 40 units up, turns its clip off and opens
  // the paths, shows the blocker (ZP:1158-1206); revive_hide then makes
  // turn_revive_on replace the machine by a hidden copy with the same
  // targetname and none of its fields (turn_perk_off, ZP:1124-1136,1496-1509).
  const replacements = {};
  const revive = entries.specialty_quickrevive;
  let poofed = false;
  // turn_revive_on, after flag start_zombie_round_logic (ZP:1042) and so
  // before any place() of the mod, reads the drawn key's blocker into a local
  // (ZP:1104-1105) and threads revive_solo_fx with it as an ARGUMENT (ZP:1112);
  // at exhaustion that thread shows the blocker it was given (ZP:1204-1205),
  // never the trigger's current blocker_model. Captured here, at world
  // creation, so a relocation that rewrites trigger.blocker_model does not
  // reach the stock poof unless the thread is started again.
  // No thread at all on a co-op load (`solo: false`, ZP:1111).
  let soloFx = revive && nk.solo !== false ? {clip: revive.trigger.clip, blocker: revive.trigger.blocker_model} : null;
  if (revive) {
    // A new revive_solo_fx call notifies revive_solo_fx, which ends the waiting
    // one through level endon (ZP:1155-1156): the new arguments replace the
    // captured ones. Only the revive machine carries this thread.
    revive.machine.maps_mp_zombies__zm_perks__revive_solo_fx = (clip, blockerModel) => {
      level.notify('revive_solo_fx');
      log.push(['stock_revive_solo_fx', blockerModel ? blockerModel.id : null]);
      soloFx = {clip, blocker: blockerModel};
    };
  }
  // use_solo_revive (ZP:1016-1029): cached, else one player or forced solo.
  // `solo: false` models a co-op load, where turn_revive_on never threads
  // revive_solo_fx (ZP:1111).
  if (nk.solo === false) level.using_solo_revive = 0;
  ctx.maps_mp_zombies__zm_perks__use_solo_revive = () => {
    if (level.using_solo_revive !== undefined) return level.using_solo_revive;
    level.using_solo_revive = (out.players.length === 1 || !!level.force_solo_quick_revive) ? 1 : 0;
    return level.using_solo_revive;
  };
  out.nuketownBuyTriggerMove = () => {
    if (revive && level.solo_lives_given >= 3) revive.trigger.common_scripts_utility__trigger_off();
  };
  const poof = () => {
    if (!revive || !soloFx || poofed || nk.revive_fx === false) return;
    poofed = true;
    const {machine, trigger} = revive;
    const {clip, blocker: blockerModel} = soloFx;
    machine.origin = [machine.origin[0], machine.origin[1], machine.origin[2] + 40];
    if (clip) {
      clip.common_scripts_utility__trigger_off();
      clip.connectpaths();
    }
    if (blockerModel) blockerModel.show();
    log.push(['stock_revive_poof']);
    if (nk.keep_machine) { machine.hidden = 1; machine.ishidden = 1; return; }
    replacements.vending_revive = {targetname: machine.targetname, origin: machine.origin.slice(),
                                   angles: machine.angles.slice(), hidden: 1, ishidden: 1, replacement: true};
    machine.deleted = 1;
    trigger.machine = undefined;
  };
  if (nk.counters) {
    // The solo counters as a restore leaves them before the machines.
    level.solo_lives_given = nk.counters.given;
    if (nk.counters.flag) level.flag.solo_revive = 1;
  }
  if (nk.qr_exhausted) {
    // A match saved after the third solo Quick Revive, with the QR held
    // ('held') or every life spent ('spent'): the level side is the same.
    if (revive.trigger.trigger_off) stockLand('specialty_quickrevive');
    level.solo_lives_given = nk.qr_exhausted.given ?? 3;
    if (nk.qr_exhausted.flag !== false) level.flag.solo_revive = 1;
    out.nuketownBuyTriggerMove();
    if (nk.qr_exhausted.flag !== false) poof();
  }
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    if (field === 'targetname' && replacements[name]) return replacements[name];
    if (field === 'targetname')
      for (const b of Object.values(blockers)) if (b.id === name && !b.deleted) return b;
    if (field === 'targetname')
      for (const e of Object.values(entries)) if (!e.machine.deleted && e.machine.targetname === name) return e.machine;
    return priorLookup ? priorLookup(name, field) : out.powerEntities?.[name];
  };
  out.vending = triggers;
  out.nuketownEntries = entries;
  out.nuketownBlockers = blockers;
  // perks_from_the_sky (NP:357-384), reduced to what the tests observe: the
  // solo revive is due at `stock_revive_at` seconds of world time, a stock
  // delivery in flight lands after `in_flight_seconds`; both wait on the lock.
  let flightEnds = nk.in_flight_seconds;
  const flightPerk = nk.in_flight_perk || 'specialty_quickrevive';
  if (flightEnds !== undefined) level.flag[NUKETOWN_FLAG] = 1;
  const baseTime = out.time || 0;
  out.advance = seconds => {
    elapsed += seconds;
    out.time = baseTime + Math.round(elapsed * 1000);
    for (const perk of [...lifting])
      if (elapsed + 1e-9 >= liftDone) {
        const m = entries[perk].machine;
        m.origin = lifted(m.original_pos, 1);
        lifting.delete(perk);
      }
    if (flightEnds !== undefined && elapsed + 1e-9 >= flightEnds) {
      flightEnds = undefined;
      level.flag[NUKETOWN_FLAG] = 0;
      if (entries[flightPerk].trigger.trigger_off) stockLand(flightPerk);
    }
    // revive_solo_fx reacts to the flag the restore raises (2 s + 3 s moveto).
    if (level.flag.solo_revive && level.solo_lives_given >= 3) poof();
    if (nk.stock_revive_at !== undefined && elapsed + 1e-9 >= nk.stock_revive_at
        && !level.flag[NUKETOWN_FLAG] && entries.specialty_quickrevive.trigger.trigger_off)
      stockLand('specialty_quickrevive');
  };
  level.notify = event => log.push(['level_notify', event]);
  const keyAt = (pos, dz) => {
    for (let loc = 1; loc <= 10; loc++) {
      const o = nuketownLoc(loc).origin;
      if (Math.abs(pos[0] - o[0]) < 1e-6 && Math.abs(pos[1] - o[1]) < 1e-6 && Math.abs(pos[2] - o[2] - dz) < 1e-6) return loc;
    }
    return null;
  };
  out.nuketownSummary = () => {
    const result = {machines: {}, flag: level.flag[NUKETOWN_FLAG] ?? null,
                    revive_machine_spawned: level.revive_machine_spawned ?? null,
                    quick_revive_final_pos: level.quick_revive_final_pos ?? null,
                    blockers: Object.fromEntries(Object.entries(blockers).map(([k, b]) => [k, {hidden: b.hidden, deleted: b.deleted}]))};
    for (const [perk, e] of Object.entries(entries)) {
      const {trigger, clip, bump} = e;
      const replaced = !trigger.machine && !!replacements[e.machine.targetname];
      const machine = e.machine;
      const live = replaced ? replacements[e.machine.targetname] : e.machine;
      const loc = machine.script_int ?? null;
      const home = loc === null ? null : nuketownLoc(loc);
      const [dx, dy] = nuketownOffset(machine.targetname, machine.original_angles);
      const landed = !trigger.trigger_off;
      let pose = null;
      if (home) {
        const ground = [home.origin[0] + dx, home.origin[1] + dy, home.origin[2]];
        const close = (a, b) => a.every((v, i) => Math.abs(v - b[i]) < 1e-3);
        const up = [ground[0], ground[1], ground[2] + 40];
        if (landed && close(live.origin, ground)) pose = 'landed';
        else if (!landed && close(live.origin, lifted(home.origin, 1))) pose = 'sky';
        else if (!landed && close(live.origin, ground)) pose = 'ground';
        else if (!landed && close(live.origin, up)) pose = 'poofed';
        else pose = 'elsewhere';
      }
      result.machines[perk] = {loc, landed, pose, hidden: !!live.hidden, replaced,
        angles: home ? machine.angles[1] === home.angles[1] && machine.original_angles[1] === home.angles[1] : null,
        trigger: keyAt(trigger.realorigin, 30), trigger_hidden: !landed && trigger.origin[2] === trigger.realorigin[2] - 10000,
        clip: keyAt(clip.realorigin ?? clip.origin, 0), clip_off: !!clip.trigger_off, bump: keyAt(bump.origin, 0),
        offset: home ? Math.hypot(machine.origin[0] - home.origin[0], machine.origin[1] - home.origin[1]) : null,
        blocker: trigger.blocker_model ? trigger.blocker_model.id : null};
    }
    return result;
  };
}
// zm_ccube_u_waw power build, reduced to what the replay touches. Entity
// names and the state each map step leaves come from the decompiled map
// (research/power.md Q2: _power_build.gsc main 9-18,
// lets_build 20-40, build_part 63-115, power_ready 42-61; _waw2bo2_compat.gsc
// power_bridge 176-205, power_bridge_bo2_to_waw 217-223). Coordinates are
// fixture values. `cfg`:
//   parts {panel|handle|wire: floor|carried|placed} (default floor),
//   switch locked|ready|pulled, arm locked|open|taken, cage (count),
//   counter (level.power_build, default = placed parts), electricity_on,
//   power_on, lever (handle_build origin), listener_at (seconds until
//   lets_build runs; null = never), bridge (false = the map bridge is absent),
//   missing [names deleted before the run], no_power_build, no_flags.
const CCUBE_PARTS = ['panel', 'handle', 'wire'];
const CCUBE_LEVER = [205, 246, 40];
function ccubeWorld(out, cfg, log) {
  const level = out.level;
  level.flag ||= {};
  const ents = {};
  const cages = [];
  let elapsed = 0, listenersRan = false, bridgeStarted = false, bridgeDue;
  const make = (name, spec = {}) => {
    const e = {targetname: name, origin: (spec.origin || [0, 0, 0]).slice(),
               classname: spec.classname || 'script_model', hidden: !!spec.hidden, deleted: false};
    e.delete = () => { e.deleted = true; log.push(['ccube_delete', name]); };
    e.show = () => { e.hidden = false; log.push(['ccube_show', name]); };
    e.hide = () => { e.hidden = true; };
    // Stock enable_trigger, _zm_utility.gsc:1762-1769.
    e.maps_mp_zombies__zm_utility__enable_trigger = () => {
      log.push(['ccube_enable_trigger', name]);
      if (!e.disabled) return;
      e.disabled = 0;
      e.origin[2] += 10000;
    };
    if (spec.register !== false) ents[name] = e;
    return e;
  };
  // Stock disable_trigger, _zm_utility.gsc:1753-1760.
  const disable = e => { if (e && !e.disabled) { e.disabled = 1; e.origin[2] -= 10000; } };
  const enable = e => { if (e && e.disabled) { e.disabled = 0; e.origin[2] += 10000; } };
  const parts = cfg.parts || {};
  const partState = p => parts[p] || 'floor';
  const switchState = cfg.switch || 'locked';
  const armState = cfg.arm || 'locked';
  let placed = 0;
  for (const p of CCUBE_PARTS) {
    const state = partState(p);
    const origin = p === 'handle' ? (cfg.lever || (switchState === 'pulled'
      ? [CCUBE_LEVER[0], CCUBE_LEVER[1], CCUBE_LEVER[2] - 9] : CCUBE_LEVER)) : [200, 240, 30];
    make(p + '_build', {origin, hidden: state !== 'placed'});
    if (state === 'floor') {
      make(p + '_pick');
      make(p + '_pick_trig', {classname: 'trigger_use'});
    }
    if (state !== 'placed') make(p + '_build_trig', {classname: 'trigger_use', origin: [205, 246, 50]});
    if (state === 'placed') placed++;
  }
  // main() disables the switch at map init (16); power_ready enables it (47)
  // and deletes it once used (52).
  if (switchState !== 'pulled') {
    disable(make('turn_power_on', {classname: 'trigger_use', origin: [189, 226, 66]}));
    if (switchState === 'ready') enable(ents.turn_power_on);
  }
  if (armState !== 'taken') make('pick_arm_r_trig', {classname: 'trigger_use', origin: [-37, -295, 60]});
  const cageCount = cfg.cage ?? (switchState === 'pulled' ? 0 : 1);
  for (let i = 0; i < cageCount; i++)
    cages.push(make('spawn_part_cage', {classname: 'script_brushmodel', origin: [-37, -295, 61], register: false}));
  if (!cfg.no_power_build) level.power_build = cfg.counter ?? placed;
  if (!cfg.no_flags) {
    level.flag.electricity_on = cfg.electricity_on ?? (switchState === 'pulled' ? 1 : 0);
    level.flag.power_on = cfg.power_on ?? level.flag.electricity_on;
    // A save taken with the power on already ran the bridge.
    bridgeStarted = !!level.flag.electricity_on;
  }
  // lets_build (after all_players_connected): every parked build_part
  // prologue disables its place trigger (67), then the arm trigger (39). A
  // carried part's place trigger was re-enabled at pickup (85); an open arm
  // was re-enabled by power_ready (60).
  const runListeners = () => {
    listenersRan = true;
    for (const p of CCUBE_PARTS) {
      if (partState(p) !== 'placed') disable(ents[p + '_build_trig']);
      if (partState(p) === 'carried') enable(ents[p + '_build_trig']);
    }
    disable(ents.pick_arm_r_trig);
    if (armState === 'open') enable(ents.pick_arm_r_trig);
  };
  const listenerAt = cfg.listener_at === undefined ? 0 : cfg.listener_at;
  if (listenerAt === 0) runListeners();
  for (const name of (cfg.missing || [])) if (ents[name]) ents[name].deleted = true;
  const bridgeTick = () => {
    if (cfg.bridge === false || cfg.no_flags) return;
    if (level.flag.power_on && !level.flag.electricity_on) {
      level.flag.electricity_on = 1;
      log.push(['ccube_bridge', 'electricity_on']);
    }
    if (level.flag.electricity_on && !bridgeStarted) {
      bridgeStarted = true;
      bridgeDue = elapsed + 0.25; // five network frames (183-192)
    }
    if (bridgeDue !== undefined && elapsed >= bridgeDue) {
      bridgeDue = undefined;
      if (!level.flag.power_on) {
        level.flag.power_on = 1;
        log.push(['ccube_bridge', 'power_on']);
      }
    }
  };
  out.ccubeBridge = bridgeTick;
  const priorAdvance = out.advance;
  out.advance = seconds => {
    if (priorAdvance) priorAdvance(seconds);
    elapsed += seconds;
    if (!listenersRan && listenerAt !== null && elapsed >= listenerAt) runListeners();
    bridgeTick();
  };
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    const e = ents[name];
    if (field === 'targetname' && e) return e.deleted ? undefined : e;
    return priorLookup ? priorLookup(name, field) : out.powerEntities?.[name];
  };
  out.entarray = (name, field) => (name === 'spawn_part_cage' && field === 'targetname')
    ? cages.filter(c => !c.deleted) : undefined;
  out.ccubeSummary = () => ({
    counter: level.power_build ?? null,
    electricity_on: level.flag.electricity_on ?? null,
    power_on: level.flag.power_on ?? null,
    cages: cages.filter(c => !c.deleted).length,
    entities: Object.fromEntries(Object.entries(ents).map(([n, e]) => [n, e.deleted ? 'deleted'
      : {hidden: e.hidden, disabled: e.disabled ?? null, origin: e.origin.slice()}])),
  });
}

function struct(x) { return x === undefined ? null : JSON.parse(JSON.stringify(x)); }
// DLC5 (Zombies Declassified) maps, reduced to what a row touches: the switch
// trigger(s), the map's own switch body when a live trigger is pressed, the
// power_on listener chain, the automatic call of the two switchless maps, and
// the tail targets. Each behaviour is the map body cited by the row in
// mod/_savequit_dlc5_rows.gsc; entity counts and labels are fixture values.
// The stock primitive (_zm_game_module.gsc:119-138) is reduced to its flag and
// the one field it alone writes (power_local_doors_globally, :122).
// Every map-side primitive call is logged `dlc5_map_primitive`, the mod's own
// `generic_power_on`, so a test counts both.
//   cfg: early_gate (an auto map's start_zombie_round_logic thread runs after
//        the restore instead of before it), power_on (live flag at restore),
//        missing [targetnames gone before the run], no_flags [flags never
//        initialised], no_zones, chain_dead (Shangri-La's chain or Five's
//        power_on listener never runs), press (after the restore, press every
//        switch still alive).
const DLC5_MAPS = {
  zm_prototype: {power: 'auto', switches: []},
  zm_sumpf: {power: 'auto', switches: []},
  zm_asylum: {switches: ['use_master_switch'], flags: ['electric_switch_used']},
  zm_factory: {switches: ['use_power_switch']},
  zm_theater: {switches: ['use_elec_switch']},
  zm_pentagon: {switches: ['use_elec_switch']},
  zm_cosmodrome: {switches: ['use_elec_switch']},
  zm_temple: {switches: ['power_trigger_left', 'power_trigger_right'],
              flags: ['left_switch_pulled', 'right_switch_pulled', 'left_switch_done', 'right_switch_done']},
  zm_moon: {switches: ['use_elec_switch']},
};
function dlc5World(out, map, cfg, log) {
  const spec = DLC5_MAPS[map];
  if (!spec) throw new Error('dlc5 fixture: unknown map ' + map);
  const level = out.level;
  level.flag = Object.assign({}, level.flag || {});
  let elapsed = 0;
  let timers = [];
  const at = (delay, fn) => timers.push({due: elapsed + delay, fn});
  const ents = {};
  const make = (name, extra = {}) => {
    const e = {targetname: name, deleted: false, ...extra};
    e.delete = () => { e.deleted = true; log.push(['dlc5_delete', name]); };
    ents[name] = e;
    return e;
  };
  for (const f of ['power_on', ...(spec.flags || [])])
    if (!(cfg.no_flags || []).includes(f)) level.flag[f] = 0;
  for (const name of spec.switches) make(name, {classname: 'trigger_use'});
  const once = new Set();
  const first = key => (once.has(key) ? false : (once.add(key), true));
  const setFlag = name => {
    if (level.flag[name] === undefined) throw new Error('flag_set before flag_init: ' + name);
    level.flag[name] = 1;
    onFlag(name);
  };
  // The field only the stock primitive writes (:122), read back on a "flags" row.
  const primitive = () => { level.power_local_doors_globally = 1; setFlag('power_on'); };
  const mapPrimitive = who => { log.push(['dlc5_map_primitive', who]); primitive(); };
  const notifyAll = (who, events) => { for (const e of events) log.push(['dlc5_listener', who, e]); };
  // flag_wait("power_on") listeners and Shangri-La's two-switch chain.
  function onFlag(name) {
    if (name === 'power_on' && first('power_on')) {
      if (map === 'zm_pentagon' && !cfg.chain_dead) {  // D/pentagon/zm_pentagon.gsc:301-324
        mapPrimitive('listener');
        notifyAll('listener', ['revive_on', 'juggernog_on', 'sleight_on', 'doubletap_on', 'Pack_A_Punch_on']);
      }
      if (map === 'zm_theater' || map === 'zm_cosmodrome' || map === 'zm_moon')
        notifyAll('listener', ['revive_on', 'perks']);
      if (map === 'zm_factory') notifyAll('listener', ['bridge']);  // :418-448
      if (map === 'zm_temple' && !cfg.chain_dead) {  // on_power_on :87-103
        for (const f of ['left_switch_pulled', 'right_switch_pulled'])
          if (level.flag[f] !== undefined) setFlag(f);
        notifyAll('listener', ['juggernog_on', 'perks']);
      }
    }
    if (map !== 'zm_temple' || cfg.chain_dead) return;
    // wait_for_power_switch :67-77 (0.5 s rotation), wait_for_power :79-85.
    for (const side of ['left', 'right'])
      if (name === side + '_switch_pulled' && first(side + '_rotate'))
        at(0.5, () => setFlag(side + '_switch_done'));
    if (level.flag.left_switch_done && level.flag.right_switch_done && first('chain'))
      at(1.0, () => mapPrimitive('chain'));
  }
  // The map's switch thread, run only through a trigger still alive.
  const press = name => {
    const e = ents[name];
    if (!e || e.deleted) return;
    log.push(['dlc5_press', name]);
    if (map === 'zm_pentagon') { e.delete(); setFlag('power_on'); return; }
    if (map === 'zm_temple') { setFlag(name.endsWith('left') ? 'left_switch_pulled' : 'right_switch_pulled'); e.delete(); return; }
    if (map === 'zm_factory' || map === 'zm_asylum') { mapPrimitive('switch'); e.delete(); return; }
    e.delete();
    mapPrimitive('switch');
  };
  // Verrueckt tail targets: two electric traps (electric_trap_think clears
  // is_available at init), audio bump triggers of two labels.
  const traps = map === 'zm_asylum' ? [0, 1].map(i => ({targetname: 'gas_access', id: i})) : [];
  const bumps = map === 'zm_asylum' ? [['switch_door_trig', 1], ['switch_door_trig', 1], ['other_door', 1]]
    .map(([script_label, script_activated]) => ({targetname: 'audio_bump_trigger', script_label, script_activated})) : [];
  if (map === 'zm_factory' && !cfg.no_zones) {
    level.zones = {};
    for (const z of ['outside_east_zone', 'outside_west_zone', 'outside_south_zone', 'receiver_zone'])
      level.zones[z] = {is_enabled: z === 'receiver_zone' ? 1 : 0, adjacent_zones: {}};
  }
  // Stock connect_zones (_zm_zonemgr.gsc:626-650).
  out.dlc5Connect = (a, b, oneWay) => {
    log.push(['connect_zones', a, b, oneWay]);
    for (const z of [a, b]) {
      level.zones[z] ||= {adjacent_zones: {}};
      level.zones[z].is_enabled = 1;
    }
    level.zones[a].adjacent_zones[b] ||= {is_connected: 1};
    if (!oneWay) level.zones[b].adjacent_zones[a] ||= {is_connected: 1};
  };
  // Live power at restore: a fresh load leaves every switch unpulled; an auto
  // map already ran its own call 2 s before the round driver reaches the gate
  // (_zm.gsc round_start wait), unless the fixture puts the gate first.
  if (spec.power === 'auto' && !cfg.early_gate) mapPrimitive('round_logic');
  if (cfg.power_on) primitive();
  for (const name of (cfg.missing || [])) if (ents[name]) ents[name].deleted = true;
  const priorAdvance = out.advance;
  // Timers fire in time order, each at its own due time, so a timer that
  // schedules another inside the same advance still lands in it.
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
  out.dlc5Primitive = primitive;
  out.dlc5SetFlag = setFlag;
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    const e = ents[name];
    if (field === 'targetname' && e) return e.deleted ? undefined : e;
    return priorLookup ? priorLookup(name, field) : out.powerEntities?.[name];
  };
  out.entarray = (name, field) => {
    if (field !== 'targetname') return undefined;
    if (name === 'gas_access') return traps;
    if (name === 'audio_bump_trigger') return bumps;
    return undefined;
  };
  level.notify = event => log.push(['level_notify', event]);
  out.dlc5After = () => {
    if (spec.power === 'auto' && cfg.early_gate) mapPrimitive('round_logic');
    if (cfg.press) for (const name of spec.switches) press(name);
    out.advance(5);
  };
  out.dlc5Summary = () => ({
    map, power_on: level.flag.power_on ?? null,
    flags: Object.fromEntries((spec.flags || []).map(f => [f, level.flag[f] ?? null])),
    entities: Object.fromEntries(Object.entries(ents).map(([n, e]) => [n, e.deleted ? 'deleted' : 'live'])),
    traps: traps.map(t => t.is_available ?? null),
    bumps: bumps.map(b => [b.script_label, b.script_activated]),
    zones: level.zones ? Object.fromEntries(Object.entries(level.zones).map(([n, z]) =>
      [n, {enabled: z.is_enabled ?? null, adjacent: Object.fromEntries(Object.entries(z.adjacent_zones || {})
        .map(([k, v]) => [k, v.is_connected ?? null]))}])) : null,
  });
}
// Origins (zm_tomb) generators, reduced to what the tomb adapter reads and the
// one stock transition it calls (research/tomb.md; O/ =
// artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/):
// - registry level.zone_capture.zones keyed by script_noteworthy (:532), the
//   five entity flags (:527-531), n_current_progress / n_last_progress, the
//   per-zone machines, random machines and boxes with their is_locked (:348-
//   400, :410-485);
// - world clientfields read by codegetworldclientfield; a read of a field the
//   map never registered throws (the engine has no value for it);
// - set_player_controlled_area (:1362-1367 with set_player_controlled_zone
//   :1403-1420, update_captured_zone_count :1369-1377, play_pap_anim :1444-
//   1447), resolved only through getfunction; each call is logged
//   `tomb_set_player_controlled_area`;
// - pack_a_punch_think (:298-318): one frame after all_zones_captured, the
//   enable raises power_on and notifies all_zones_captured_none_lost when no
//   generator was lost (logged `level_notify`).
// The stock power primitive keeps the shared mock (`generic_power_on`): the
// tomb path must never call it.
//   cfg: held [names] (stable held state at load), zones {name: {field: v,
//        ent_flag: {...}}} overrides, flags {name: v}, fields {name: v},
//        registry ('missing' | 'five' | 'extra' | 'no_flags'), ai [{is_mechz,
//        alive}], mechz_left_to_spawn, n_ee_step, craftables_crafted,
//        num_staffpieces_picked_up, init_delay (seconds before the zones set
//        zone_initialized), no_transition (getfunction finds nothing),
//        stuck_locked (a zone whose machines the transition leaves locked),
//        pap_dead (pack_a_punch_think never wakes), recapture_target;
//        staffs_unreadable, ee_stage, ee_planted, teleporting, take_absent,
//        records / gramo / discs / door_first (live chamber history),
//        disc_random, mechz_next / mechz_count / mechz_delay (the chamber
//        block below documents each).
const TOMB_NAMES = ['generator_start_bunker', 'generator_tank_trench', 'generator_mid_trench',
  'generator_nml_right', 'generator_nml_left', 'generator_church'];
// register_elements_powered_by_zone_capture_generators (:330-345).
const TOMB_PERKS = {generator_start_bunker: ['revive'], generator_tank_trench: [],
  generator_mid_trench: ['sleight'], generator_nml_right: ['juggernog'],
  generator_nml_left: ['marathon'], generator_church: []};
const TOMB_FLAGS = ['zone_capture_in_progress', 'recapture_event_in_progress', 'capture_zones_init_done',
  'recapture_zombies_cleared', 'generator_under_attack', 'all_zones_captured',
  'generator_lost_to_recapture_zombies', 'pack_machine_in_use', 'power_on', 'gramophone_placed',
  'chamber_entrance_opened', 'ee_all_staffs_crafted',
  'fire_puzzle_1_complete', 'fire_puzzle_2_complete', 'air_puzzle_1_complete', 'air_puzzle_2_complete',
  'electric_puzzle_1_complete', 'electric_puzzle_2_complete', 'ice_puzzle_1_complete', 'ice_puzzle_2_complete',
  'staff_fire_zm_upgrade_unlocked', 'staff_air_zm_upgrade_unlocked',
  'staff_lightning_zm_upgrade_unlocked', 'staff_water_zm_upgrade_unlocked',
  // The chamber half (research/tomb.md §B.4): the crypt zone flag a
  // portal asserts, the four teleporter builds and the disc rotation windows.
  'activate_zone_crypt', 'activate_zone_chamber', 'disc_rotation_active',
  'teleporter_building_1', 'teleporter_building_2', 'teleporter_building_3',
  'teleporter_building_4'];
function tombWorld(out, cfg, log) {
  const level = out.level;
  // The staff half (tools/lib/tomb_staffs_fixture.js), built after the chamber.
  let staffWorld = null;
  level.zombie_team = 'axis';
  level.flag = Object.assign({}, level.flag || {});
  for (const f of TOMB_FLAGS) if (level.flag[f] === undefined) level.flag[f] = 0;
  level.flag.capture_zones_init_done = 1;
  const held0 = new Set(cfg.held || []);
  // A saved run that held all six had its PaP enabled, hence power_on.
  if (held0.size === 6) { level.flag.all_zones_captured = 1; level.flag.power_on = 1; }
  Object.assign(level.flag, cfg.flags || {});
  const fields = {packapunch_anim: held0.size, zone_capture_hud_all_generators_captured: held0.size === 6 ? 1 : 0};
  for (const e of ['air', 'fire', 'lightning', 'water']) {
    for (const part of ['gem', 'ustaff', 'mstaff', 'lstaff']) fields['piece_staff_zm_' + part + '_' + e] = 0;
    fields['piece_record_zm_vinyl_' + e] = 0;
  }
  fields.piece_record_zm_player = 0;
  fields.piece_record_zm_vinyl_master = 0;
  for (let n = 1; n <= 4; n++) { fields['quest_state' + n] = 0; fields['staff_player' + n] = 0; }
  let elapsed = 0, timers = [];
  const at = (delay, fn) => timers.push({due: elapsed + delay, fn});
  const zones = {};
  TOMB_NAMES.forEach((name, i) => {
    const held = held0.has(name);
    const lock = held ? 0 : 1;
    const perks = {};
    for (const perk of TOMB_PERKS[name]) perks[perk] = {targetname: 'vending_' + perk, is_locked: lock};
    const spec = (cfg.zones || {})[name] || {};
    const z = {script_noteworthy: name, script_int: i + 1,
      str_zone: name === 'generator_church' ? 'zone_church' : 'zone_' + name,
      n_current_progress: held ? 100 : 0, n_last_progress: held ? 100 : 0,
      ent_flag: {attacked_by_recapture_zombies: 0, current_recapture_target_zone: 0,
                 player_controlled: held ? 1 : 0, zone_contested: 0, zone_initialized: cfg.init_delay ? 0 : 1},
      perk_machines: perks, perk_machines_random: [{is_locked: lock}], mystery_boxes: [{is_locked: lock}]};
    for (const [k, v] of Object.entries(spec)) {
      if (k === 'ent_flag') Object.assign(z.ent_flag, v);
      else z[k] = v;
    }
    fields['state_' + name] = held ? 2 : 0;
    fields[name] = held ? 1 : 0;
    fields['zone_capture_hud_generator_' + (i + 1)] = held ? 1 : 0;
    fields['zone_capture_monolith_crystal_' + (i + 1)] = held ? 0 : 1;
    fields['zone_capture_perk_machine_smoke_fx_' + (i + 1)] = held ? 1 : 0;
    zones[name] = z;
  });
  Object.assign(fields, cfg.fields || {});
  level.zone_capture = {zones};
  if (cfg.recapture_target) level.zone_capture.recapture_target = zones[cfg.recapture_target];
  if (cfg.registry === 'missing') delete level.zone_capture;
  if (cfg.registry === 'five') delete zones.generator_church;
  if (cfg.registry === 'extra') zones.generator_unknown = {script_noteworthy: 'generator_unknown', ent_flag: {}};
  // R4 'renamed': still six keys (the size count passes), one outside the six
  // known names, so only the name check can refuse it. Remove that check and
  // the capture falls through to the flag reads and dies on the missing key:
  // the script error a device shows instead of the named refusal.
  if (cfg.registry === 'renamed') {
    const renamed = {script_noteworthy: 'generator_chapel', ...zones.generator_church};
    delete zones.generator_church;
    zones.generator_chapel = renamed;
  }
  if (cfg.registry === 'no_flags') delete zones.generator_church.ent_flag;
  if (cfg.init_delay)
    at(cfg.init_delay, () => { for (const z of Object.values(zones)) z.ent_flag.zone_initialized = 1; });
  level.mechz_left_to_spawn = cfg.mechz_left_to_spawn ?? 0;
  level.n_ee_step = cfg.n_ee_step ?? 0;
  level.craftables_crafted = cfg.craftables_crafted || {};
  level.num_staffpieces_picked_up = cfg.num_staffpieces_picked_up || {};
  const ai = (cfg.ai || []).map(a => ({...a}));
  const setField = (name, value) => {
    if (!(name in fields)) throw new Error('clientfield not registered: ' + name);
    fields[name] = value;
    log.push(['clientfield', name, value]);
  };
  // A tomb flag the map never initialised is a fixture error; door script
  // flags (zombie_door script_flag) are the shared fixture's own.
  // flagHooks: the stock threads that wait for a flag (the staff charger,
  // tomb_staffs_fixture.js), run once when it rises.
  const flagHooks = {};
  const flagSet = name => {
    if (level.flag[name] === undefined && TOMB_FLAGS.includes(name)) throw new Error('flag_set before flag_init: ' + name);
    const was = level.flag[name];
    level.flag[name] = 1;
    // pack_a_punch_think: flag_wait wakes on the next frame.
    if (name === 'all_zones_captured' && !was && !cfg.pap_dead) at(0.05, papEnable);
    if (!was && flagHooks[name]) for (const fn of flagHooks[name]) fn();
  };
  const flagClear = name => { level.flag[name] = 0; };
  const papEnable = () => {
    log.push(['tomb_pap_enable']);
    flagSet('power_on');
    setField('zone_capture_hud_all_generators_captured', 1);
    if (!level.flag.generator_lost_to_recapture_zombies) log.push(['level_notify', 'all_zones_captured_none_lost']);
  };
  const count = () => Object.values(zones).filter(z => z.ent_flag && z.ent_flag.player_controlled).length;
  const transition = function () {
    const z = ctx.self;
    log.push(['tomb_set_player_controlled_area', z.script_noteworthy]);
    level.zone_capture.last_zone_captured = z;
    z.ent_flag.player_controlled = 1;
    z.ent_flag.attacked_by_recapture_zombies = 0;
    setField('zone_capture_hud_generator_' + z.script_int, 1);
    setField('zone_capture_monolith_crystal_' + z.script_int, 0);
    setField('zone_capture_perk_machine_smoke_fx_' + z.script_int, 1);
    level.total_capture_zones = count();
    if (level.total_capture_zones === 6) flagSet('all_zones_captured'); else flagClear('all_zones_captured');
    const stuck = cfg.stuck_locked === z.script_noteworthy;
    for (const perk of Object.keys(z.perk_machines)) log.push(['level_notify', perk + '_on']);
    for (const m of Object.values(z.perk_machines)) if (!stuck) m.is_locked = 0;
    for (const m of z.perk_machines_random) if (!stuck) m.is_locked = 0;
    for (const m of z.mystery_boxes) if (!stuck) m.is_locked = 0;
    // capture_zones:1425, with the zone's own name: the church staff
    // thread listens for it (tomb_staffs_fixture.js).
    levelEvent('zone_captured_by_player', z.str_zone);
    setField('packapunch_anim', count());
  };
  out.tombGetfunction = (file, fn) => {
    log.push(['getfunction', file, fn]);
    if (cfg.no_transition) return undefined;
    if (file === 'maps/mp/zm_tomb_capture_zones' && fn === 'set_player_controlled_area') return transition;
    if (cfg.take_absent && file === 'maps/mp/zombies/_zm_craftables' && fn === 'player_take_piece') return undefined;
    if (file === 'maps/mp/zombies/_zm_craftables' && fn === 'player_take_piece') return takePiece;
    if (file === 'maps/mp/zm_tomb_quest_crypt' && fn === 'chamber_disc_move_to_position') return discMove;
    const staffFn = staffWorld ? staffWorld.lookupFunction(file, fn) : undefined;
    if (staffFn) return staffFn;
    return undefined;
  };
  out.tombField = name => {
    if (!(name in fields)) throw new Error('clientfield not registered: ' + name);
    return fields[name];
  };
  out.tombSetField = setField;
  out.tombFlagSet = flagSet;
  out.tombAi = () => ai;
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
  // --- staff registry (read by the R8 gate, never written) -----------------
  // level.a_elemental_staffs (O/zm_tomb_main_quest.gsc:67-74) and the four
  // piece stubs of each elemental_staff_<e> craftable (O/zm_tomb_craftables.gsc
  // :222-234). `staffs_unreadable`: 'struct' | 'pieces' | 'spawn' | 'ledger'
  // removes one dependency, so the capture names it.
  const STAFF_ELEMENTS = ['air', 'fire', 'lightning', 'water'];
  level.a_elemental_staffs = STAFF_ELEMENTS
    .filter(e => !(cfg.staffs_unreadable === 'struct' && e === 'fire'))
    .map(e => ({element: e}));
  const staffCraftables = {};
  for (const e of STAFF_ELEMENTS) {
    const stubs = ['gem', 'upper_staff', 'middle_staff', 'lower_staff'].map(p => {
      const stub = {craftablename: 'elemental_staff_' + e, piecename: p};
      stub.piecespawn = {piecestub: stub};
      return stub;
    });
    if (cfg.staffs_unreadable === 'pieces' && e === 'air') stubs.pop();
    if (cfg.staffs_unreadable === 'spawn' && e === 'water') delete stubs[2].piecespawn;
    staffCraftables['elemental_staff_' + e] = {name: 'elemental_staff_' + e, a_piecestubs: stubs};
  }
  if (cfg.staffs_unreadable === 'ledger') delete level.craftables_crafted;
  // The Easter egg's own progress (O/zm_tomb_ee_main.gsc:70-81): the stage
  // name and the planted-staff count.
  level._cur_stage_name = cfg.ee_stage ?? 'step_0';
  level.n_ee_robot_staffs_planted = cfg.ee_planted ?? 0;
  // A player inside a teleport (engine field read by the capture refusal).
  if (cfg.teleporting) out.player.teleporting = 1;

  // --- the chamber: records, door, gramophone, portals, discs --------------
  // O/ = artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/, the stock
  // threads reduced to the states the adapter reads and drives:
  // - the gramophone craftable holds six SHARED pieces, one per world
  //   clientfield (O/zm_tomb_craftables.gsc:293-317, :358-363). The stock
  //   `player_take_piece` (OZ/_zm_craftables.gsc) sets the clientfield, marks
  //   `piecespawn.in_shared_inventory` and notifies `pickup`, on which
  //   watch_part_pickup fires `gramophone_<piece>_picked_up` and, for an
  //   element record, quest_state<n> = 1 (craftables:295-298);
  // - the door position and the four stargates are STRUCTS (getstruct /
  //   getstructarray, main_quest:189, :333); the door is an entity deleted at
  //   the end of its sequence (:382);
  // - the door thread stores its unitrigger stub on the position once the
  //   player record is picked up (:338-343) and listens only after has_vinyl
  //   (master record, :227-233, polled every 0.05 s :345-346). A use with no
  //   model places the gramophone, turns the stub off (trigger_off keeps
  //   realorigin), 6 s later opens the door, sets the position's script_flag
  //   (activate_zone_crypt) and the disc randomizer; at 16 s the door entity is
  //   deleted and the stub is back on (:357-383). A use with the model there
  //   hands it back and ends the thread, clearing the stub (:392-404). A use
  //   while the thread is not listening is lost (logged `trigger_lost`);
  // - each portal's radius stub sits in level._unitriggers.dynamic_stubs from
  //   load (:262-263); it listens after the player record and its own record
  //   (:213-226, :264-271). A use places the gramophone, runs
  //   teleporter_building_<n> for 2 s, then sets the portal's script_flag
  //   (activate_zone_chamber); a second use hands it back (:275-315);
  // - the randomizer raises disc_rotation_active, writes the four positions
  //   and clears it 0.3 s later (quest_crypt:45-46, :222-233, :284-298);
  //   `disc_random` sets the positions it draws (default [1, 2, 3, 0]).
  // Live-capture knobs (built by driving the same model, then settling every
  // timer): `records` [piece names taken], `gramo` 'held' | 'door' |
  // 'door_held' | 'door_opening' | 'portal<n>' | 'portal<n>_building' |
  // 'transit', `discs` [4 positions after the door opened].
  const RECORD_FIELDS = ['piece_record_zm_player', 'piece_record_zm_vinyl_master',
    'piece_record_zm_vinyl_air', 'piece_record_zm_vinyl_water',
    'piece_record_zm_vinyl_fire', 'piece_record_zm_vinyl_lightning'];
  const RECORD_PIECES = ['vinyl_player', 'vinyl_master', 'vinyl_air', 'vinyl_ice',
    'vinyl_fire', 'vinyl_elec'];
  const RECORD_QUEST = {vinyl_air: 'quest_state2', vinyl_ice: 'quest_state4',
    vinyl_fire: 'quest_state1', vinyl_elec: 'quest_state3'};
  const recordStubs = RECORD_FIELDS.map((field, i) => {
    const stub = {craftablename: 'gramophone', piecename: RECORD_PIECES[i],
      client_field_id: field, is_shared: 1};
    stub.piecespawn = {piecestub: stub, in_shared_inventory: 0};
    return stub;
  });
  if (!cfg.craftables_absent) {
    level.zombie_include_craftables = Object.assign({}, staffCraftables, cfg.craftables || {},
      {gramophone: {name: 'gramophone', a_piecestubs: recordStubs}});
  }
  // A record clientfield a test sets by hand is a record in the shared
  // inventory: keep the two in step, as the stock only ever sets both.
  for (const stub of recordStubs) if (fields[stub.client_field_id]) stub.piecespawn.in_shared_inventory = 1;
  // The chamber's own event list (the shared call log may be reset per op).
  const chamberLog = [];
  const watchers = {};
  const onLevel = (event, fn) => { (watchers[event] = watchers[event] || []).push(fn); };
  const levelEvent = (event, ...args) => {
    log.push(['level_notify', event]);
    for (const fn of watchers[event] || []) fn(...args);
  };
  const takePiece = function (piecespawn) {
    if (staffWorld && staffWorld.isStaffPiece(piecespawn)) return staffWorld.takeStaffPiece(ctx.self, piecespawn, false);
    const stub = piecespawn && piecespawn.piecestub;
    if (!stub || piecespawn.in_shared_inventory) return;
    if (stub.client_field_id) setField(stub.client_field_id, 1);
    log.push(['take_piece', stub.piecename]);
    chamberLog.push(['take_piece', stub.piecename]);
    piecespawn.in_shared_inventory = 1;
    // watch_part_pickup, woken by the `pickup` notify.
    levelEvent(stub.craftablename + '_' + stub.piecename + '_picked_up');
    if (RECORD_QUEST[stub.piecename]) setField(RECORD_QUEST[stub.piecename], 1);
  };
  const doorPosition = {targetname: 'chamber_entrance_position', origin: [-1000, -2000, 0],
    angles: [0, 0, 0], script_flag: 'activate_zone_crypt', has_vinyl: 0, gramophone_model: undefined};
  let chamberDoor = {targetname: 'chamber_entrance', origin: [-1000, -2000, 0]};
  const cryptDiscs = [1, 2, 3, 4].map(n => ({targetname: 'crypt_puzzle_disc_' + n,
    script_noteworthy: 'crypt_puzzle_disc', script_int: n, origin: [0, 100 * n, 0],
    angles: [0, 0, 0], position: 0}));
  const randomize = () => {
    flagSet('disc_rotation_active');
    at(0.3, () => {
      const drawn = cfg.disc_random || [1, 2, 3, 0];
      cryptDiscs.forEach((d, i) => { d.position = drawn[i]; });
      flagClear('disc_rotation_active');
    });
  };
  const trigOff = stub => { stub.realorigin = stub.origin; };
  const trigOn = stub => { delete stub.realorigin; };
  const doorStub = {origin: doorPosition.origin, radius: 60};
  let doorState = 'idle';
  const doorListen = () => {
    if (doorState !== 'wait_vinyl') return;
    at(0.05, () => { if (doorState === 'wait_vinyl') doorState = 'listen'; });
  };
  onLevel('gramophone_vinyl_master_picked_up', () => { doorPosition.has_vinyl = 1; doorListen(); });
  onLevel('gramophone_vinyl_player_picked_up', () => {
    if (doorState !== 'idle') return;
    doorPosition.trigger = doorStub;
    doorState = 'wait_vinyl';
    if (doorPosition.has_vinyl) doorListen();
  });
  doorStub.notify = function (event, player) {
    if (event !== 'trigger') return;
    if (doorState !== 'listen') { chamberLog.push(['trigger_lost', 'door', doorState]); return; }
    log.push(['door_trigger']);
    if (doorPosition.gramophone_model === undefined) {
      if (level.flag.gramophone_placed) { log.push(['door_gramophone_elsewhere_hint']); return; }
      doorPosition.gramophone_model = {model: 'p6_zm_tm_gramophone', origin: doorPosition.origin};
      flagSet('gramophone_placed');
      setField('piece_record_zm_player', 0);
      trigOff(doorStub);
      doorState = 'busy';
      log.push(['door_opening']);
      at(6.0, () => {
        flagSet('chamber_entrance_opened');
        flagSet(doorPosition.script_flag);
        randomize();
      });
      at(16.0, () => {
        chamberDoor = undefined;
        trigOn(doorStub);
        doorState = 'listen';
      });
    } else {
      doorPosition.gramophone_model = undefined;
      flagClear('gramophone_placed');
      setField('piece_record_zm_player', 1);
      doorState = 'done';
      delete doorPosition.trigger;
      log.push(['door_gramophone_pickup']);
    }
  };
  const gateRecords = {1: 'vinyl_fire', 2: 'vinyl_air', 3: 'vinyl_elec', 4: 'vinyl_ice'};
  const gates = [1, 2, 3, 4].map(n => ({targetname: 'stargate_gramophone_pos', script_int: n,
    script_flag: 'activate_zone_chamber', origin: [100 * n, 0, 0], angles: [0, 0, 0],
    has_vinyl: 0, gramophone_model: undefined}));
  level._unitriggers = {dynamic_stubs: []};
  for (const gate of gates) {
    let state = 'idle';
    const listen = () => {
      if (state === 'idle' && gate.player_record && gate.has_vinyl) {
        state = 'wait';
        at(0.05, () => { state = 'listen'; });
      }
    };
    onLevel('gramophone_vinyl_player_picked_up', () => { gate.player_record = 1; listen(); });
    onLevel('gramophone_' + gateRecords[gate.script_int] + '_picked_up', () => { gate.has_vinyl = 1; listen(); });
    const stub = {origin: gate.origin, radius: 60};
    stub.notify = function (event, player) {
      if (event !== 'trigger') return;
      if (state !== 'listen') { chamberLog.push(['trigger_lost', 'portal' + gate.script_int, state]); return; }
      log.push(['portal_trigger', gate.script_int]);
      if (gate.gramophone_model === undefined) {
        if (level.flag.gramophone_placed) { log.push(['door_gramophone_elsewhere_hint']); return; }
        gate.gramophone_model = {model: 'p6_zm_tm_gramophone', origin: gate.origin};
        setField('piece_record_zm_player', 0);
        flagSet('gramophone_placed');
        trigOff(stub);
        state = 'busy';
        flagSet('teleporter_building_' + gate.script_int);
        at(2.0, () => {
          flagClear('teleporter_building_' + gate.script_int);
          trigOn(stub);
          state = 'listen';
          flagSet(gate.script_flag);
        });
      } else {
        gate.gramophone_model = undefined;
        flagClear('gramophone_placed');
        setField('piece_record_zm_player', 1);
        log.push(['portal_gramophone_pickup', gate.script_int]);
      }
    };
    gate.stub = stub;
    level._unitriggers.dynamic_stubs.push(stub);
  }
  // chamber_disc_move_to_position on the disc it is invoked on (self).
  const discMove = function () {
    log.push(['disc_move', ctx.self.script_int, ctx.self.position]);
    chamberLog.push(['disc_move', ctx.self.script_int, ctx.self.position]);
    // A turn while the randomizer runs is overwritten by its draw (it writes
    // the positions at the end of its window): recorded, not modelled twice.
    if (level.flag.disc_rotation_active) chamberLog.push(['disc_move_racing', ctx.self.script_int]);
  };
  // Entities (getent / getentarray): the door while it stands, the discs.
  // Anything else falls through to the shared world (doors, debris).
  const own = (name, field) => [chamberDoor, ...cryptDiscs].filter(Boolean).filter(e => (field === 'script_noteworthy'
    ? e.script_noteworthy === name : e.targetname === name));
  const ownName = name => name === 'chamber_entrance' || name === 'crypt_puzzle_disc' || /^crypt_puzzle_disc_\d$/.test(name);
  const priorLookup = out.lookup;
  out.lookup = (name, field) => ownName(name) ? own(name, field)[0]
    : (priorLookup ? priorLookup(name, field) : out.powerEntities?.[name]);
  const priorEntarray = out.entarray;
  out.entarray = (name, field) => ownName(name) ? own(name, field)
    : (priorEntarray ? priorEntarray(name, field) : undefined);
  // Structs (common_scripts\utility::getstruct / getstructarray).
  const structs = [doorPosition, ...gates];
  out.tombStruct = (name, key) => structs.find(s => s[key || 'targetname'] === name);
  out.tombStructArray = (name, key) => structs.filter(s => s[key || 'targetname'] === name);
  // The Panzer tracker publishes next_mechz_round once the run passes round 8
  // (OZ/_zm_ai_mechz.gsc:326-336); `mechz_delay` models a late publish.
  if (cfg.mechz_next !== undefined) {
    const publish = () => { level.next_mechz_round = cfg.mechz_next; level.mechz_round_count = cfg.mechz_count ?? 0; };
    if (cfg.mechz_delay) at(cfg.mechz_delay, publish); else publish();
  }
  // --- live-capture history: drive the model above, then settle ------------
  const settle = () => {
    while (timers.length) {
      const due = timers.slice().sort((a, b) => a.due - b.due)[0];
      timers = timers.filter(t => t !== due);
      due.fn();
    }
    elapsed = 0;
  };
  const pieceOf = name => recordStubs.find(s => s.piecename === name);
  for (const name of cfg.records || []) {
    if (!pieceOf(name)) throw new Error('unknown record piece: ' + name);
    takePiece(pieceOf(name).piecespawn);
  }
  if (cfg.records) settle();
  const gramo = cfg.gramo;
  if (gramo === 'transit') level.flag.gramophone_placed = 1;
  else if (gramo && gramo !== 'held') {
    const portal = /^portal(\d)(_building)?$/.exec(gramo);
    if (gramo.startsWith('door')) {
      doorStub.notify('trigger');
      if (gramo !== 'door_opening') settle();
      if (gramo === 'door_held') { doorStub.notify('trigger'); settle(); }
      if (cfg.discs && gramo !== 'door_opening') cryptDiscs.forEach((d, i) => { d.position = cfg.discs[i]; });
    } else if (portal) {
      if (cfg.door_first) {
        doorStub.notify('trigger'); settle(); doorStub.notify('trigger'); settle();
        if (cfg.discs) cryptDiscs.forEach((d, i) => { d.position = cfg.discs[i]; });
      }
      gates[portal[1] - 1].stub.notify('trigger');
      if (!portal[2]) settle();
    } else throw new Error('unknown gramo knob: ' + gramo);
    if (chamberLog.some(l => l[0] === 'trigger_lost')) throw new Error('gramo knob without its records: ' + gramo);
  }
  // Only the replay's own events are reported; the history above is setup.
  chamberLog.length = 0;
  // The staff half: built last, on the chamber's event bus and flag hooks.
  level.notify = (event, ...args) => levelEvent(event, ...args);
  staffWorld = require('./tomb_staffs_fixture').world(out, cfg, log,
    {ctx, fields, setField, flagSet, flagClear, at, onLevel, levelEvent, flagHooks});
  out.tombSummary = () => ({
    held: TOMB_NAMES.filter(n => zones[n] && zones[n].ent_flag && zones[n].ent_flag.player_controlled),
    zones: Object.fromEntries(TOMB_NAMES.filter(n => zones[n]).map(n => [n, {
      progress: zones[n].n_current_progress, last: zones[n].n_last_progress,
      state: fields['state_' + n], bar: fields[n],
      locked: [...Object.values(zones[n].perk_machines || {}), ...(zones[n].perk_machines_random || []),
               ...(zones[n].mystery_boxes || [])].map(m => m.is_locked)}])),
    flags: Object.fromEntries(['all_zones_captured', 'power_on', 'generator_lost_to_recapture_zombies',
      'chamber_entrance_opened', 'gramophone_placed', 'activate_zone_chamber', 'activate_zone_crypt',
      'disc_rotation_active'].map(f => [f, level.flag[f]])),
    packapunch_anim: fields.packapunch_anim,
    total_capture_zones: level.total_capture_zones ?? null,
    chamber: {
      door_model: doorPosition.gramophone_model !== undefined,
      door_entity: chamberDoor !== undefined,
      door_trigger: doorPosition.trigger !== undefined,
      door_trigger_off: doorStub.realorigin !== undefined,
      portal_model: gates.filter(g => g.gramophone_model !== undefined).map(g => g.script_int),
      records: Object.fromEntries(RECORD_FIELDS.map(f => [f, fields[f]])),
      inventory: recordStubs.filter(s => s.piecespawn.in_shared_inventory).map(s => s.piecename),
      quest: [1, 2, 3, 4].map(n => fields['quest_state' + n]),
      discs: cryptDiscs.map(d => d.position),
      mechz_next: level.next_mechz_round ?? null,
      mechz_count: level.mechz_round_count ?? null,
      takes: chamberLog.filter(l => l[0] === 'take_piece').map(l => l[1]),
      lost: chamberLog.filter(l => l[0] === 'trigger_lost').map(l => l.slice(1)),
      moves: chamberLog.filter(l => l[0] === 'disc_move').map(l => l.slice(1)),
      racing: chamberLog.filter(l => l[0] === 'disc_move_racing').map(l => l[1]),
    },
    staffs: staffWorld.summary(),
  });
}
// Mob of the Dead (zm_prison) afterlife and perk power, reduced to what the
// prison modules read and the stock paths they drive
// (research/prison.md; P/ = artifacts/map-compatibility/source/
// zm_prison_patch/maps/mp/, E/ = zm_prison.d3dbsp.ents sha256 30a2a7f6...):
// - the sixteen shockboxes of E/ with their targetname, script_noteworthy,
//   script_string and model; a box hit by `attacker == level` notifies its
//   script_string, turns `_on` and, script_int 1, ignores every later hit
//   (afterlife_interact_object_think, P/zombies/_zm_afterlife.gsc:1760-1831);
// - the vending triggers of the five perks, whose power_on the perk thread
//   sets in the notify frame (C/zombies/_zm_perks.gsc:984-1002 and peers);
// - the `player_lives` toplayer clientfield behind
//   codeset/codegetplayerstateclientfield, 3 on a fresh load (the :150 refill);
// - player.lives as a logged field, so a test sees the last write;
// - level notify: `unlock_all_perk_machines` runs power_on_perk_machines
//   (P/zm_alcatraz_classic.gsc:275-285), logged `level_notify`, so a replayed
//   reward is visible.
//   cfg: solo (1), iteration (1), boxes {id: 'on'|'off'|model}, power
//        {target: 0|1|null} (default: the box model), others_lit [ids],
//        box_set ('missing'|'duplicate'|'unknown'), stuck_box id, hud (3),
//        hud_stuck, hud_absent, flags {}, characters_in_nml n,
//        final_flight 0|1, brutus_locked [targets], player {afterlife,
//        corpse: {..}, afterliferound, afterlifedeaths, afterlife_revived,
//        on_a_plane, lives, manacur, infinite_mana, keep_perks,
//        beingrevived}, unset [player fields], unset_level [level
//        fields]. Weapons (lightning_hands_zm) are the base world player's.
const PRISON_PERKS = [['sleight_on', 'vending_sleight'], ['electric_cherry_on', 'vending_electriccherry'],
  ['deadshot_on', 'vending_deadshot'], ['doubletap_on', 'vending_doubletap'], ['juggernog_on', 'vending_jugg']];
const PRISON_BOXES = [
  ['afterlife_interact', undefined, 'gondola_powered_on_roof', 1],
  ['afterlife_interact', undefined, 'gondola_powered_on_docks', 1],
  ['pf3663_auto2550', 'afterlife_door_shock_box', 'wires_admin_door', undefined],
  ['pf3687_auto2563', 'afterlife_door_shock_box', undefined, undefined],
  ['afterlife_interact', undefined, 'laundry_power_switch_afterlife', 1],
  ['docks_panel', undefined, 'cable_puzzle_gate_afterlife', 0],
  ['afterlife_interact', 'tower_trap_upgrade_trigger', 'tower_trap_upgraded', 0],
  ...PRISON_PERKS.map(([id]) => ['afterlife_interact', 'perk_afterlife_trigger', id, 1]),
  ['afterlife_interact', undefined, 'intro_powerup_activate', 1],
  ['afterlife_interact', undefined, 'cell_1_powerup_activate', 1],
  ['afterlife_interact', undefined, 'cell_2_powerup_activate', 1],
  ['pf3765_auto2557', 'afterlife_door_shock_box', 'wires_shower_door', undefined]];
const SHOCK_OFF = 'p6_zm_al_shock_box_off', SHOCK_ON = 'p6_zm_al_shock_box_on';
function prisonWorld(out, cfg, log) {
  const level = out.level;
  const player = out.player;
  level.zombiemode_using_afterlife = 1;
  level.is_forever_solo_game = cfg.solo ?? 1;
  level.n_quest_iteration_count = cfg.iteration ?? 1;
  level.final_flight_activated = cfg.final_flight ?? 0;
  level.characters_in_nml = Array.from({length: cfg.characters_in_nml || 0}, () => ({}));
  level.flag = Object.assign({}, level.flag || {}, {plane_trip_to_nml_successful: 0}, cfg.flags || {});
  for (const f of cfg.unset_level || []) delete level[f];
  // Player afterlife fields (init_player :186-199), alive by default.
  const p = Object.assign({afterlife: 0, afterliferound: 1, afterlifedeaths: 0,
                           lives: (cfg.solo ?? 1) ? 3 : 1}, cfg.player || {});
  let lives = p.lives;
  Object.defineProperty(player, 'lives', {
    get: () => lives,
    set: value => { lives = value; log.push(['lives', value]); },
    configurable: true, enumerable: true,
  });
  for (const f of ['afterlife', 'afterliferound', 'afterlifedeaths', 'afterlife_revived', 'on_a_plane',
                   'manacur', 'infinite_mana', 'keep_perks', 'beingrevived'])
    if (p[f] !== undefined) player[f] = p[f];
  if (p.corpse) player.e_afterlife_corpse = Object.assign({}, p.corpse);
  for (const f of cfg.unset || []) delete player[f];
  // Vending triggers: power_on mirrors the box unless the fixture says.
  const triggers = {};
  const boxes = [];
  const hits = {};
  const vend = id => PRISON_PERKS.find(([b]) => b === id);
  for (const [targetname, noteworthy, id, scriptInt] of PRISON_BOXES) {
    const spec = id !== undefined && cfg.boxes ? cfg.boxes[id] : undefined;
    const model = spec === 'on' ? SHOCK_ON : spec === undefined || spec === 'off' ? SHOCK_OFF : spec;
    const box = {targetname, script_noteworthy: noteworthy, script_string: id, script_int: scriptInt, model};
    if (noteworthy !== 'perk_afterlife_trigger' && (cfg.others_lit || []).includes(id)) box.model = SHOCK_ON;
    box.notify = (event, amount, attacker) => {
      log.push(['shockbox_damage', id ?? null, attacker === level ? 'level' : 'other', out.prisonClock()]);
      if (event !== 'damage' || attacker !== level || cfg.stuck_box === id) return;
      if (box.done) return; // script_int 1: the loop broke after the first hit
      log.push(['level_notify', id]);
      if (box.model === SHOCK_OFF) box.model = SHOCK_ON;
      if (box.script_int === 1) box.done = 1;
      const v = vend(id);
      if (v) for (const t of triggers[v[1]]) t.power_on = 1;
    };
    // A box already lit by the player has ended its loop (design §5.2).
    if (box.model === SHOCK_ON && scriptInt === 1) box.done = 1;
    boxes.push(box);
  }
  for (const [id, target] of PRISON_PERKS) {
    const box = boxes.find(b => b.script_string === id && b.script_noteworthy === 'perk_afterlife_trigger');
    const given = cfg.power && target in cfg.power ? cfg.power[target] : (box.model === SHOCK_ON ? 1 : 0);
    const t = {target, is_locked: (cfg.brutus_locked || []).includes(target) ? 1 : 0};
    if (given !== null) t.power_on = given;
    triggers[target] = [t];
  }
  if (cfg.box_set === 'missing') boxes.splice(boxes.findIndex(b => b.script_string === 'deadshot_on'), 1);
  if (cfg.box_set === 'duplicate') boxes.push({...boxes.find(b => b.script_string === 'sleight_on')});
  if (cfg.box_set === 'unknown') boxes.find(b => b.script_string === 'doubletap_on').script_string = 'speedcola_on';
  const perkBoxes = () => boxes.filter(b => b.script_noteworthy === 'perk_afterlife_trigger');
  // The replay's spacing is real game time: `wait` advances this clock.
  let elapsed = 0;
  const priorAdvance = out.advance;
  out.advance = seconds => { if (priorAdvance) priorAdvance(seconds); elapsed += seconds; };
  out.prisonClock = () => elapsed;
  const prior = out.entarray;
  out.entarray = (name, field) => {
    if (field === 'script_noteworthy' && name === 'perk_afterlife_trigger') return perkBoxes();
    if (field === 'targetname' && (name === 'afterlife_interact' || name === 'docks_panel'))
      return boxes.filter(b => b.targetname === name);
    if (field === 'target' && triggers[name]) return triggers[name].slice();
    return prior ? prior(name, field) : undefined;
  };
  // The stock reward (bestow_quest_rewards at n == 2, sq:1349-1352): if the
  // mod ever notified it, power_on_perk_machines would damage every box.
  level.notify = event => {
    log.push(['level_notify', event]);
    if (event === 'unlock_all_perk_machines') for (const b of perkBoxes()) b.notify('damage', 1, level);
  };
  // `player_lives`, toplayer, 2 bits (:41).
  const fields = {player_lives: cfg.hud ?? 3};
  out.prisonSetField = (who, name, value) => {
    if (who !== player) throw new Error('player clientfield on another entity');
    if (!(name in fields)) throw new Error('clientfield not registered: ' + name);
    log.push(['player_clientfield', name, value]);
    if (!cfg.hud_stuck) fields[name] = value;
  };
  out.prisonGetField = (who, name) => {
    if (who !== player) throw new Error('player clientfield on another entity');
    if (!(name in fields)) throw new Error('clientfield not registered: ' + name);
    return cfg.hud_absent ? undefined : fields[name];
  };
  out.prisonSummary = () => ({
    iteration: level.n_quest_iteration_count,
    boxes: Object.fromEntries(perkBoxes().map(b => [b.script_string, b.model === SHOCK_ON ? 1 : 0])),
    power: Object.fromEntries(PRISON_PERKS.map(([, t]) => [t, triggers[t][0].power_on ?? null])),
    others: boxes.filter(b => b.script_noteworthy !== 'perk_afterlife_trigger' && b.model === SHOCK_ON)
      .map(b => b.script_string ?? null),
    hud: fields.player_lives,
    lives,
    afterlife: player.afterlife ?? null,
    afterliferound: player.afterliferound ?? null,
    afterlifedeaths: player.afterlifedeaths ?? null,
    quest: questSummary(),
  });
  const questSummary = prisonQuestWorld(out, cfg.quest || {}, cfg, boxes, log);
}
// The quest part of a Mob world (research/prison.md §C.3-§C.5), reduced to
// what _savequit_prison_quest/_transport/_brutus read and the stock threads
// their replay drives (P/ = artifacts/map-compatibility/source/
// zm_prison_patch/maps/mp/):
// - generator: three panels `generator_panel_<n>` whose shockbox think
//   notifies `generator_panel_<n>_afterlife` on a level hit (afterlife:
//   1773-1781); the stock panel thread counts it and sets the model
//   (sq:1002-1008); the main thread sets the flag on its next 0.1 s poll
//   (sq:969-977);
// - soul catchers: level.soul_catchers, three structs; a count of 6 is
//   charged by the 0.05 s check (weap_quest:370-378) and the level flag
//   follows on the 1 s poll (weap_quest:398-406); `first_zombie_killed_in_zone`
//   is logged (the wolf's intro, weap_quest:103);
// - gondola: level.e_gondola at the roof, unpowered; a level hit on the roof
//   box lights the docks box (travel:100-112) and sets gondola_initialized
//   after the ~1 s door move (travel:83-94); a hit on the docks box starts the
//   ride (travel:88-91) and flips the location 11 s later (travel:403-433);
// - Brutus: the tracker's three ints and the live count (_zm_ai_brutus:76-78,
//   752-759).
//   cfg (prison.quest): generator {n, done, missing, stuck}, wolves {souls
//   [3], charged [3], eating index, counter, flag, size, unset, stuck},
//   gondola {powered, location, moving, in_motion, stuck}, brutus
//   {round_count, last, next, alive, enabled, unset, stuck}. `stuck`: the
//   stock reaction (or the engine write) never happens.
function prisonQuestWorld(out, q, cfg, boxes, log) {
  const level = out.level;
  let elapsed = 0;
  const timers = [];
  const after = (seconds, fn) => timers.push({at: elapsed + seconds, fn});
  const priorAdvance = out.advance;
  out.advance = seconds => {
    if (priorAdvance) priorAdvance(seconds);
    const end = elapsed + seconds;
    // Poll threads run at every step of the wait, timers when they are due.
    for (;;) {
      timers.sort((a, b) => a.at - b.at);
      if (!timers.length || timers[0].at > end) break;
      const t = timers.shift();
      elapsed = Math.max(elapsed, t.at);
      t.fn();
    }
    elapsed = end;
    wolfPoll();
  };
  const flag = level.flag;
  // Generator (sq:956-1012).
  const g = q.generator || {};
  level.n_generator_panels_active = g.n ?? 0;
  flag.generator_challenge_completed = g.done ?? ((g.n ?? 0) === 3 ? 1 : 0);
  const panels = [1, 2, 3].map(i => {
    const panel = {targetname: 'generator_panel_' + i, script_string: 'generator_panel_' + i + '_afterlife',
                   model: (g.n ?? 0) >= i ? 'p6_zm_al_power_station_panels_03' : 'p6_zm_al_power_station_panels'};
    let done = (g.n ?? 0) >= i;
    panel.notify = (event, amount, attacker) => {
      log.push(['generator_damage', i, attacker === level ? 'level' : 'other']);
      if (event !== 'damage' || attacker !== level || g.stuck || done) return;
      done = true;
      log.push(['level_notify', panel.script_string]);
      level.n_generator_panels_active++;
      panel.model = 'p6_zm_al_power_station_panels_03';
      if (level.n_generator_panels_active === 3) after(0.1, () => { flag.generator_challenge_completed = 1; });
    };
    return panel;
  });
  if (g.missing) panels.splice(g.missing - 1, 1);
  // Soul catchers (weap_quest:17-56).
  const w = q.wolves || {};
  const souls = w.souls || [0, 0, 0];
  const size = w.size ?? 3;
  level.soul_catchers = Array.from({length: size}, (_, i) => {
    const c = {script_noteworthy: 'rune_' + (i + 1), souls_received: souls[i] ?? 0,
               is_eating: w.eating === i ? 1 : 0};
    c.is_charged = w.charged ? w.charged[i] : (c.souls_received >= 6 ? 1 : 0);
    c.notify = event => log.push(['wolf_notify', i, event]);
    return c;
  });
  for (const f of w.unset || []) for (const c of level.soul_catchers) delete c[f];
  level.soul_catchers_charged = w.counter ?? level.soul_catchers.filter(c => c.is_charged).length;
  flag.soul_catchers_charged = w.flag ?? (level.soul_catchers_charged >= 3 ? 1 : 0);
  let allChargedAt = flag.soul_catchers_charged ? -Infinity : undefined;
  const wolfPoll = () => {
    if (w.stuck) return;
    for (const c of level.soul_catchers) {
      if (c.souls_received >= 6 && !c.is_charged) {
        c.is_charged = 1;
        level.soul_catchers_charged++;
        log.push(['wolf_charged', c.script_noteworthy, elapsed]);
      }
    }
    if (level.soul_catchers_charged >= level.soul_catchers.length && allChargedAt === undefined) allChargedAt = elapsed;
    if (allChargedAt !== undefined && elapsed - allChargedAt >= 1 && !flag.soul_catchers_charged) {
      flag.soul_catchers_charged = 1;
      log.push(['flag', 'soul_catchers_charged', elapsed]);
    }
  };
  // Gondola (travel:13-98). Powered by default when the fixture lit one of
  // its boxes (an afterlife fixture's `others_lit`).
  const gq = q.gondola || {};
  const lit = cfg.others_lit || [];
  const powered = gq.powered ?? ((lit.includes('gondola_powered_on_roof') || lit.includes('gondola_powered_on_docks')) ? 1 : 0);
  level.e_gondola = {location: gq.location || 'roof', is_moving: gq.moving ? 1 : 0};
  flag.gondola_initialized = powered ? 1 : 0;
  flag.gondola_in_motion = gq.in_motion ? 1 : 0;
  const gbox = id => boxes.find(b => b.script_string === id);
  if (powered) for (const id of ['gondola_powered_on_roof', 'gondola_powered_on_docks']) {
    gbox(id).model = SHOCK_ON; gbox(id).done = 1;
  }
  for (const [id, other] of [['gondola_powered_on_roof', 'gondola_powered_on_docks'],
                             ['gondola_powered_on_docks', 'gondola_powered_on_roof']]) {
    const box = gbox(id);
    const notify = box.notify;
    box.notify = (event, amount, attacker) => {
      const first = !box.done && event === 'damage' && attacker === level;
      notify(event, amount, attacker);
      if (!first || flag.gondola_initialized || gq.stuck) return;
      // waittill_any_array_return fires once (travel:81).
      if (level.e_gondola.powering) return;
      level.e_gondola.powering = 1;
      gbox(other).notify('damage', 1, level);
      if (id === 'gondola_powered_on_roof') after(1.0, () => { flag.gondola_initialized = 1; });
      else {
        flag.gondola_in_motion = 1; level.e_gondola.is_moving = 1;
        after(10, () => { flag.gondola_in_motion = 0; });
        after(11.5, () => { level.e_gondola.location = 'docks'; level.e_gondola.is_moving = 0; flag.gondola_initialized = 1; });
      }
    };
  }
  // Brutus (_zm_ai_brutus:73-115, 750-759).
  const b = q.brutus || {};
  if (b.enabled !== 0) level.brutus_rounds_enabled = 1;
  level.brutus_round_count = b.round_count ?? 0;
  level.brutus_last_spawn_round = b.last ?? 0;
  level.next_brutus_round = b.next ?? 5;
  level.brutus_count = b.alive ? 1 : 0;
  for (const f of b.unset || []) delete level[f];
  // `stuck`: a write the engine drops (the readback must see it).
  if (b.stuck) {
    const kept = level.brutus_round_count;
    Object.defineProperty(level, 'brutus_round_count', {get: () => kept, set: () => {}, configurable: true});
  }
  const priorLookup = out.lookup;
  out.lookup = (name, field) => {
    if (field === 'targetname') {
      const panel = panels.find(p => p.targetname === name);
      if (panel) return panel;
    }
    return priorLookup ? priorLookup(name, field) : out.powerEntities?.[name];
  };
  return () => ({
    generator: level.n_generator_panels_active ?? null,
    generator_done: flag.generator_challenge_completed,
    wolves: level.soul_catchers.map(c => c.souls_received ?? null),
    wolves_charged: level.soul_catchers.map(c => c.is_charged ?? null),
    wolves_counter: level.soul_catchers_charged,
    wolves_flag: flag.soul_catchers_charged,
    gondola: flag.gondola_initialized, gondola_location: level.e_gondola.location,
    brutus: [level.brutus_round_count ?? null, level.brutus_last_spawn_round ?? null,
             level.next_brutus_round ?? null],
  });
}
function choice_rows(labels) { return (labels || []).map(x => ({key: x.key, label: x.label})); }
function cells(m) {
  const out = [];
  for (let pos = 0; pos < m.visible; pos++)
    out.push([0, 1, 2].map(col => call('panel','cell',m,pos,col)));
  return out;
}
function panel_state(m, action, event) {
  return {event, action: action === undefined ? null : action, cursor: m.cursor,
          top: m.top, scroll: call('panel','scroll',m),
          empty: call('panel','empty_text',m),
          opacity: {scroll: call('panel','opacity',call('panel','scroll',m)),
                    message: call('panel','opacity',m.message),
                    empty: call('panel','opacity',call('panel','empty_text',m))},
          selected: struct(call('panel','selected',m)), cells: cells(m)};
}
function hud_mocks() {
  const allocated = [];
  ctx.newclienthudelem = () => {
    const e = {destroyed: 0, settext(text) { this.text = text; delete this.material; },
      setshader(material, width, height) {
        delete this.text; this.material = material; this.width = width; this.height = height;
      },
      destroy() { if (this.destroyed) throw new Error('double destroy'); this.alphaAtDestroy = this.alpha; this.destroyed++; }};
    allocated.push(e);
    return e;
  };
  return allocated;
}
function hud_player() {
  // `origin` and a settable Use button: the provider ops drive the real
  // _savequit_entry::poll(), which measures the distance to the armed volume and
  // reads the press edge.
  const player = addInvulnerability({origin: [0, 0, 0], use_down: 0, endon: () => 1});
  for (const b of ['use', 'frag', 'melee', 'actionslotone', 'actionslotthree'])
    player[b + 'buttonpressed'] = () => (b === 'use' ? player.use_down : 0);
  // The panel binds aim and fire on the port, where the d-pad reads only
  // partially. They are idle here: the harness drives events, not raw buttons.
  player.adsbuttonpressed = () => 0;
  player.attackbuttonpressed = () => 0;
  return player;
}
function panel_summary(player, allocated, value) {
  const m = player.sq_panel_model;
  const live = allocated.filter(e => !e.destroyed && e.alpha > 0);
  return {value: value === undefined ? null : value,
          open: call('hud', 'is_open', player),
          header: m ? m.header : null,
          mode: m ? m.mode : null,
          rows: m ? struct(m.rows) : null,
          title: m ? call('panel', 'title', m) : null,
          status: m ? call('panel', 'status', m) : null,
          texts: live.map(e => e.text).filter(x => x !== undefined),
          materials: live.map(e => e.material).filter(x => x !== undefined),
          // Placement of every live element: the text-fallback budget is checked
          // against x/y/scale, not against a screenshot (no frame exists).
          elements: live.map(e => ({text: e.text, material: e.material,
                                    x: e.x, y: e.y, sort: e.sort,
                                    fontscale: e.fontscale, alpha: e.alpha, alignx: e.alignx,
                                    horzalign: e.horzalign, vertalign: e.vertalign,
                                    width: e.width, height: e.height})),
          intent: ctx.level.sq_runtime ? ctx.level.sq_runtime.intent : null,
          entry_open: ctx.level.sq_runtime ? ctx.level.sq_runtime.entry_open : null,
          cells: m ? m.cells : 0,
          count: live.length,
          allocations: allocated.length,
          hidden: allocated.filter(e => !e.destroyed && e.alpha === 0).map(e => ({text: e.text || "", material: e.material || "", alpha: e.alpha})),
          destroyed: allocated.filter(e => e.destroyed).length,
          destroyedAlphas: allocated.filter(e => e.destroyed).map(e => e.alphaAtDestroy)};
}
function addInvulnerability(player) {
  if (!player.enableinvulnerability)
    player.enableinvulnerability = () => { player.invulnerable = 1; };
  if (!player.disableinvulnerability)
    player.disableinvulnerability = () => { player.invulnerable = 0; };
  return player;
}

// One connected client as the mock engine exposes it.
function offlinePlayer(p) {
  const player = {
    origin: p.origin,
    invulnerable: 0,
    usebuttonpressed: () => buttons.length ? buttons.shift() : false,
    adsbuttonpressed: () => 0,
    attackbuttonpressed: () => 0,
    enableinvulnerability: () => { player.invulnerable = 1; },
    disableinvulnerability: () => { player.invulnerable = 0; },
  };
  return player;
}

let baseFlagSet, baseFlagClear, baseFlagsSaved = false;
function execute(input) {
  if (!baseFlagsSaved) {
    baseFlagSet = ctx.common_scripts_utility__flag_set;
    baseFlagClear = ctx.common_scripts_utility__flag_clear;
    baseFlagsSaved = true;
  }
  ctx.common_scripts_utility__flag_set = baseFlagSet;
  ctx.common_scripts_utility__flag_clear = baseFlagClear;
  // The phase line is raised from the round gate itself (a resume decided
  // before the gate, _savequit_provider::loading_decided), so every op that
  // runs sq_map_start_hold draws through the HUD. Per-request defaults, so an
  // earlier op's override never leaks into the next one; hud ops replace them.
  ctx.isalive = () => 1;
  ctx.newclienthudelem = () => ({settext(text) { this.text = text; },
    setshader(material) { this.material = material; },
    destroy() { this.destroyed = true; }});
  randomPick = input.random || 'low';
  keys = {...(input.keys || {})}; writes = []; reads = []; logs = []; exits = []; flushes = [];
  spawned = []; deleted = 0; previousCalls = 0;
  undefinedKeys = new Set(input.undefined_keys || []);
  buttons = [...(input.buttons || [])];
  players = (input.players || []).map(p => offlinePlayer(p));
  calls.length = 0;
  ctx.__wait = () => { throw gateHeld; };
  session = {...(input.session || {})};
  worldDvars = {ui_gametype: "zclassic", ui_zm_mapstartlocation: "transit", g_gametype: "zclassic", ...(input.world && input.world.map !== undefined ? {mapname: input.world.map, g_gametype: input.world.gametype || "zclassic"} : {}), ...(input.launch_dvars || {})};
  // Installed by the Nuketown world only; never left over from a previous run.
  delete ctx.maps_mp_zombies__zm_perks__use_solo_revive;
  world = input.world ? makeWorld(input.world) : null;
  ctx.level = world ? world.level : {};
  // The B2W world owns a resolver for this request only; a transit op still
  // installs its own inside its branch.
  if (world && world.b2wGetfunction) ctx.getfunction = Object.assign(world.b2wGetfunction, {b2w: true});
  else if (ctx.getfunction && ctx.getfunction.b2w) delete ctx.getfunction;
  // The tomb world owns its resolver, clientfields and AI list for this
  // request only (the `b2w` tag is the request-scoped marker above).
  if (world && world.tombGetfunction) ctx.getfunction = Object.assign(world.tombGetfunction, {b2w: true});
  if (world && world.craftGetfunction) ctx.getfunction = Object.assign(world.craftGetfunction, {b2w: true});
  const noTombWorld = name => () => { throw new Error(name + ' called without a tomb world'); };
  ctx.codegetworldclientfield = world?.tombField || world?.craftField || noTombWorld('codegetworldclientfield');
  ctx.codesetworldclientfield = world?.tombSetField || noTombWorld('codesetworldclientfield');
  ctx.getaispeciesarray = world?.tombAi || noTombWorld('getaispeciesarray');
  const noPrisonWorld = name => () => { throw new Error(name + ' called without a prison world'); };
  ctx.codesetplayerstateclientfield = world?.prisonSetField || noPrisonWorld('codesetplayerstateclientfield');
  ctx.codegetplayerstateclientfield = world?.prisonGetField || noPrisonWorld('codegetplayerstateclientfield');
  // An AI fixture may be dead; every other entity (the player) stays alive.
  if (world && world.tombAi) ctx.isalive = e => (e && e.alive === 0 ? 0 : 1);
  ctx.level.flag_exists = name => ctx.level.flag?.[name] !== undefined;
  ctx.flag = name => {
    if (!ctx.level.flag_exists(name)) throw new Error('read of undeclared flag: ' + name);
    return ctx.level.flag[name];
  };
  const powerCallInert = !!(input.world && input.world.power_call_inert);
  ctx.maps_mp_zombies__zm_game_module__turn_power_on_and_open_doors = () => {
    calls.push(['generic_power_on']);
    // `power_call_inert`: a map whose flag the stock call does not reach, so
    // only the generic readback can tell.
    if (!powerCallInert) ctx.level.flag.power_on = 1;
  };
  ctx.level.sq_error = '';
  if (world && world.nuketownEntries) {
    // Stock flag helpers (CU:706-772) on the fixture's level.flag.
    ctx.common_scripts_utility__flag_set = name => {
      calls.push(['flag_set', name]);
      if (ctx.level.flag[name] === undefined) throw new Error('flag_set before flag_init: ' + name);
      ctx.level.flag[name] = 1;
    };
    ctx.common_scripts_utility__flag_clear = name => {
      calls.push(['flag_clear', name]);
      if (ctx.level.flag[name] === undefined) throw new Error('flag_clear before flag_init: ' + name);
      ctx.level.flag[name] = 0;
    };
  }
  // Stock helpers a DLC5 row calls (_utility.gsc:91, _zm_zonemgr.gsc:626).
  ctx.maps_mp__utility__exploder = n => calls.push(['exploder', n]);
  ctx.maps_mp_zombies__zm_zonemgr__connect_zones = (a, b, oneWay) => {
    if (!world || !world.dlc5Connect) throw new Error('connect_zones called without a dlc5 world');
    world.dlc5Connect(a, b, oneWay);
  };
  if (world && world.dlc5Primitive) {
    // The stock primitive and flag_set on the DLC5 fixture: the map's own
    // listeners react to the flags they set.
    ctx.maps_mp_zombies__zm_game_module__turn_power_on_and_open_doors = () => {
      calls.push(['generic_power_on']);
      world.dlc5Primitive();
    };
    ctx.common_scripts_utility__flag_set = name => {
      calls.push(['flag_set', name]);
      world.dlc5SetFlag(name);
    };
  }
  if (world && world.tombFlagSet) {
    // Stock flag_set on the tomb fixture: pack_a_punch_think reacts.
    ctx.common_scripts_utility__flag_set = name => {
      calls.push(['flag_set', name]);
      world.tombFlagSet(name);
    };
    // The chamber's structs (door position, stargates).
    ctx.common_scripts_utility__getstruct = world.tombStruct;
    ctx.common_scripts_utility__getstructarray = world.tombStructArray;
  }
  if (world && world.ccubeBridge) {
    // Stock flag_set on the fixture's level.flag; the map's bridge reacts.
    ctx.common_scripts_utility__flag_set = name => {
      calls.push(['flag_set', name]);
      if (ctx.level.flag[name] === undefined) throw new Error('flag_set before flag_init: ' + name);
      ctx.level.flag[name] = 1;
      world.ccubeBridge();
    };
  }
  ctx.gettime = () => (world ? world.time : 0);
  ctx.getent = (name, field) => world?.lookup ? world.lookup(name, field) : world?.powerEntities[name];
  ctx.getentarray = (name, field) => {
    if (!world) return [];
    if (world.entarray) {
      const found = world.entarray(name, field);
      if (found !== undefined) return found;
    }
    if (name === 'zombie_vending') return world.vending || [];
    if (field === 'target') return world.doors.filter(e => e.target === name);
    if (name === 'zombie_door') return world.doors;
    if (name === 'zombie_debris') return world.debris;
    // Position probe volumes (player_volume/kill_brush/life_brush).
    if (field === 'script_noteworthy' && world.positionVolumes)
      return world.positionVolumes.filter(v => v.script_noteworthy === name);
    return [];
  };
  // Position probe traces (design §2). Outside a position world a call is a
  // fixture error, never a silent pass.
  const noPositionWorld = name => () => { throw new Error(name + ' called without a position world'); };
  ctx.playerphysicstrace = (a, b) => (world?.positionTrace || noPositionWorld('playerphysicstrace'))(a, b);
  ctx.groundtrace = (a, b) => (world?.positionGround || noPositionWorld('groundtrace'))(a, b);
  ctx.positionwouldtelefrag = v => (world?.positionTelefrag || noPositionWorld('positionwouldtelefrag'))(v);
  // The craftables world plays its history once getent/getfunction/level
  // resolve against it.
  if (world && world.craftPlay) world.craftPlay();
  // A handled operation may legitimately return undefined; an untouched result
  // means its handler is missing (including a block lost during a merge).
  const unhandled = Symbol('unhandled operation');
  let result = unhandled;
  if (input.op === 'power_capability') {
    const adapter = {};
    if (input.capture_override) adapter.capture_power = () => { calls.push(['extension_capture_power']); return tree(input.capture_override); };
    if (input.restore_override) adapter.restore_power = () => calls.push(['extension_restore_power']);
    const selectedAdapter = ctx.adapters__adapter;
    ctx.adapters__adapter = () => adapter;
    const captured = plain(call('capture', 'power_flags'));
    const plan = {report: call('restore', 'new_report'), replay_power: !!input.restore_override,
                  power: tree(input.power), has_power: true};
    if (input.plan_override) { adapter.plan_world = () => {}; plan.power = tree(input.plan_override); }
    call('power', 'plan', plan, tree({map: world.map, power: input.power}), adapter);
    if (input.restore_override) call('restore', 'apply_irreversible', {...plan, survival:1, doors:[], debris:[], points:0, solo_lives:0, solo_lives_given:0, solo_free:tree(null)}, world.player, adapter);
    else { call('power', 'apply', plan); call('power', 'apply', plan); }
    ctx.adapters__adapter = selectedAdapter;
    result = {captured, report: plan.report};
  }
  if (input.op === 'nuketown_queue') {
    const plan = call('nuketown_probe', 'rebuild', input.machines);
    const delivered = [];
    for (const index of input.deliveries) {
      const item = call('nuketown_probe', 'deliver', plan, index);
      delivered.push(item === undefined ? null : item);
    }
    result = {queue: plan.queue, landed: plan.landed, delivered};
  }
  if (input.op === 'nuketown_lifecycle') {
    // Explicit dispatch model: replacement is installed before the stock call.
    // Android VM scheduling and replacefunc semantics are intentionally external.
    const machines = input.machines;
    const state = call('nuketown_probe', 'initialize', machines,
                       input.intercept ? 'replacement' : 'stock');
    const stock = call('nuketown_probe', 'rebuild', machines.map(m => ({...m, landed: false})));
    // Both queues must address the same entities, as in the stock script.
    stock.queue = machines.slice();
    const replacement = call('nuketown_probe', 'rebuild', machines);
    call('nuketown_probe', 'replay', state, replacement);
    for (const index of input.replacement_deliveries || [])
      call('nuketown_probe', 'step', state, replacement, 'replacement', index);
    if (!input.intercept)
      for (const index of input.stock_deliveries || [])
        call('nuketown_probe', 'step', state, stock, 'stock', index);
    result = {state, replacement, stock, active_owners: input.intercept ? ['replacement'] : ['stock', 'replacement']};
  }
  if (input.op === 'restore_probe_gate') {
    // Keep the full runtime shape: the gate now refreshes launch state before
    // the probe's intentionally stubbed restore callback.
    ctx.level = {sq_error: ''};
    // Stock reaches the round gate with every client connected: solo is one.
    if (!players.length) players = [offlinePlayer({origin: [0, 0, 0]})];
    call('integration', 'install');
    const observed = [];
    const resume = ctx.provider__hold_choice;
    const mapStart = ctx.integration__map_start;
    ctx.provider__hold_choice = () => 0;
    ctx.integration__map_start = () => {
      ctx.level.sq_runtime.entered = 1;
      // Simulate the observer running while the replay callback has yielded.
      observed.push(call('restore_probe', 'sq_restore_status'));
      if (input.success) ctx.level.sq_runtime.restored = 1;
      return input.success ? 1 : 0;
    };
    observed.push(call('restore_probe', 'sq_restore_status'));
    try {
      const value = call('main', 'sq_map_start_hold');
      observed.push(call('restore_probe', 'sq_restore_status'));
      result = {observed, value};
    } finally {
      ctx.provider__hold_choice = resume;
      ctx.integration__map_start = mapStart;
    }
  }
  let state;
  if (input.op === 'probe_seed') {
    const engaged = call('probe', 'sq_engaged');
    const before = {...keys};
    if (engaged) result = {engaged, rows: [], restored: JSON.stringify(before) === JSON.stringify(keys)};
    else {
      const snapshot = call('probe', 'sq_snapshot');
      const maps = call('probe', 'sq_maps');
      for (let i = 0; i < maps.length; i++) call('probe', 'sq_seed', maps[i], 12 + i, 1793300000 - i * 3600);
      const rows = struct(call('index', 'scan'));
      call('probe', 'sq_restore', snapshot);
      result = {engaged, rows, restored: Object.keys(keys).every(k => keys[k] === (before[k] || ''))};
    }
  }
  if (input.op === 'confirmation') {
    const allocated = [];
    let settexts = 0;
    ctx.newclienthudelem = () => {
      const e = {settext(t) { settexts++; this.text = t; }, destroy() { this.destroyed = true; }};
      allocated.push(e); return e;
    };
    const player = addInvulnerability({});
    ctx.isalive = () => true;
    result = [];
    for (const event of input.events) {
      if (event.ok !== undefined)
        ctx.level.sq_confirmation = call('panel', 'confirmation', event.ok, 23, event.now);
      if (event.panel !== undefined) player.sq_panel_open = event.panel;
      call('hud', 'confirmation_tick', player, event.now);
      const row = {count: allocated.length, destroyed: allocated.filter(e => e.destroyed).length,
        text: player.sq_confirmation_hud?.text || '',
        sort: player.sq_confirmation_hud?.sort ?? null,
        y: player.sq_confirmation_hud?.y ?? null};
      if (input.count_settext) row.settexts = settexts;
      result.push(row);
    }
  }
  if (input.op === 'boundary_prompt') {
    // The inter-round window: the real arm/tick seams, a mocked one-bit pad and
    // the real write path, so a confirmed gesture publishes through the store.
    const allocated = hud_mocks();
    const flags = {time: 0, aim: 0, melee: 0, alive: 1};
    const player = hud_player();
    player.sq_panel_open = 0;
    player.adsbuttonpressed = () => (flags.aim ? 1 : 0);
    player.meleebuttonpressed = () => (flags.melee ? 1 : 0);
    ctx.isalive = () => flags.alive;
    ctx.getplayers = () => [player];
    ctx.gettime = () => flags.time;
    ctx.level = {sq_error: ''};
    players = [player];
    call('adapters','register_flusher', () => { flushes.push('flush'); return input.flush_result ?? 1; });
    for (const spec of input.adapters || []) {
      const adapter = {};
      if (spec.capture === 'ok') adapter.capture = () => tree(input.state);
      if (spec.capture === 'fail') adapter.capture = () => undefined;
      call('adapters','register_adapter', adapter);
    }
    // Model the initialized round gate before inter-round notifications.
    call('integration', 'refresh_launch');
    const observed = [];
    for (const event of input.events || []) {
      if (event.now !== undefined) flags.time = event.now;
      if (event.aim !== undefined) flags.aim = event.aim;
      if (event.melee !== undefined) flags.melee = event.melee;
      if (event.alive !== undefined) flags.alive = event.alive;
      if (event.downed !== undefined) player.laststand = event.downed ? 1 : undefined;
      if (event.panel !== undefined) player.sq_panel_open = event.panel;
      // Mob of the Dead ghost phase (research/prison.md §A.3.3): the
      // level discriminant and the player's afterlife flag.
      if (event.afterlife !== undefined) {
        ctx.level.zombiemode_using_afterlife = 1;
        player.afterlife = event.afterlife;
        player.hasweapon = () => 0;
      }
      if (event.round !== undefined) ctx.level.round_number = event.round;
      let arm = null, tick = null, saved = null, auto = null;
      if (event.auto) auto = call('main','sq_boundary_auto');
      if (event.disarm) call('main','sq_boundary_prompt_disarm');
      const readStart = reads.length;
      if (event.arm) arm = call('main','sq_boundary_prompt_arm');
      const armReads = reads.slice(readStart);
      if (event.tick) {
        tick = call('main','sq_boundary_prompt_tick', player, flags.time);
        // The entry loop's confirm branch, unchanged: begin, one frame, write.
        if (event.write && tick === 1) {
          const held = call('main','sq_on_round_boundary_begin');
          saved = call('main','sq_on_round_boundary_write', held);
        }
      }
      observed.push({
        arm, tick, saved, auto, arm_reads: armReads,
        save_known: ctx.level.sq_runtime?.save_known ?? null,
        window: ctx.level.sq_boundary_until !== undefined,
        until: ctx.level.sq_boundary_until ?? null,
        status: ctx.level.sq_status_kind ?? null,
        text: player.sq_status_hud ? player.sq_status_hud.text : '',
        writes: writes.filter(row => String(row[0]).startsWith('sq_slot')).length,
        armed: ctx.level.sq_runtime ? ctx.level.sq_runtime.entry_armed : 0,
        invulnerable: player.invulnerable || 0,
        panel: !!player.sq_panel_open,
        allocations: allocated.length});
    }
    return {steps: observed, keys, writes, error: ctx.level.sq_error,
            confirmation: struct(ctx.level.sq_confirmation), flushes};
  }
  if (input.op === 'status') {
    // The real phase line and indicator (_savequit_hud status/status_tick over
    // _savequit_status), the real void latch (_savequit_main
    // sq_gate_release_tick) and mocked engine facts. The mod windows are set as
    // the fields S1/S2/S3 write (research/hud.md §B.5.1), with
    // the mock's invulnerable bit moved in the same event, so the invariant
    // "claim implies invulnerable" can be asserted on every step. The real
    // gate and boundary paths are covered by the provider and boundary_prompt
    // ops.
    const allocated = [];
    let settexts = 0;
    ctx.newclienthudelem = () => {
      const e = {settext(t) { settexts++; this.text = t; }, destroy() { this.destroyed = true; }};
      allocated.push(e); return e;
    };
    const player = hud_player();
    const flags = {alive: 1, time: 0};
    // The map and gametype the audit's display rule reads (claim_rule): the
    // default is a MENTION VRAIE map in zclassic.
    worldDvars.mapname = input.map ?? 'zm_transit';
    if (input.gametype !== undefined) worldDvars.g_gametype = input.gametype;
    // The gate computes it once (sq_map_start_hold); here, the same function.
    if (input.rule !== false) call('main', 'sq_claim_rule_init');
    ctx.isalive = () => flags.alive;
    ctx.gettime = () => flags.time;
    ctx.getplayers = () => [player];
    const window = (name, value) => {
      // value: null = no window, 0 = open with no deadline, n = open until n.
      if (value === null) {
        ctx.level[`sq_${name}_protected`] = undefined;
        ctx.level[`sq_${name}_protected_until`] = undefined;
        return;
      }
      if (ctx.level[`sq_${name}_protected`] === undefined) {
        // S1 / S3: the engine call and the field. The void reset is the mod's
        // own (S1 sq_map_start_hold, S3 sq_on_round_boundary_begin) and is
        // tested through those paths, never assumed here.
        player.enableinvulnerability();
        ctx.level[`sq_${name}_protected`] = 1;
      }
      ctx.level[`sq_${name}_protected_until`] = value === 0 ? undefined : value;
    };
    result = [];
    for (const event of input.events) {
      if (event.now !== undefined) flags.time = event.now;
      if (event.alive !== undefined) flags.alive = event.alive;
      if (event.laststand !== undefined) player.laststand = event.laststand ? 1 : undefined;
      if (event.gate !== undefined) window('gate', event.gate);
      if (event.boundary !== undefined) window('boundary', event.boundary);
      // A stock path the mod does not see (out of the playable area, Who's Who
      // revive) drops the engine bit while the mod field stays set.
      if (event.stock_disable) player.disableinvulnerability();
      if (event.complete) ctx.level.sq_map_start_complete = 1;
      if (event.runtime !== undefined) ctx.level.sq_runtime = event.runtime;
      if (event.panel !== undefined) player.sq_panel_open = event.panel;
      const press = event.press ? 1 : 0;
      for (const b of ['use', 'frag', 'melee', 'attack', 'ads'])
        player[b + 'buttonpressed'] = () => press;
      if (event.text !== undefined)
        call('hud', 'status', player, event.text, event.kind, event.until);
      if (event.clear) call('hud', 'status_clear', player);
      if (event.end) call('hud', 'status_end', player);
      // The entry loop's order: the release tick (and its void latch) first,
      // then the HUD tick with the same clock (mod/main.gsc sq_watch_entry).
      if (event.release) call('main', 'sq_gate_release_tick');
      if (event.tick !== false) call('hud', 'status_tick', player, flags.time);
      const row = {shown: !!player.sq_status_hud,
        text: player.sq_status_hud?.text || '',
        sort: player.sq_status_hud?.sort ?? null,
        y: player.sq_status_hud?.y ?? null,
        kind: ctx.level.sq_status_kind ?? null,
        until: ctx.level.sq_status_until ?? null};
      if (input.detail) Object.assign(row, {
        // The mock collapses a GSC vector literal to its last component:
        // amber 0.35, green 0.45, light blue 1.
        color: player.sq_status_hud?.color ?? null,
        invulnerable: player.invulnerable ? 1 : 0,
        void: ctx.level.sq_guard_void ? 1 : 0,
        settexts, allocations: allocated.length,
        live: allocated.filter(e => !e.destroyed).length});
      result.push(row);
    }
  }
  if (input.op === 'hud') {
    const allocated = hud_mocks();
    let backs = 0, selects = 0;
    const player = hud_player();
    // Let a hud run carry the lifecycle diagnostic the panel would see, so the
    // footer composition is exercised, not just the empty case.
    ctx.level = ctx.level || {};
    ctx.level.sq_error = input.error || '';
    ctx.level.sq_restore_warning = input.warning || '';
    const rows = input.mode === 'choice' ? choice_rows(input.labels) : call('index', 'scan');
    call('hud', 'open', player, input.mode || 'list', rows, () => { selects++; }, () => { backs++; });
    const token = player.sq_panel_session;
    const initial = {count: allocated.filter(e => e.alpha > 0).length, allocations: allocated.length, rows: Math.min(rows.length, player.sq_panel_model.visible),
      texts: allocated.map(e => e.text).filter(x => x !== undefined),
      elements: allocated.map(e => ({text:e.text, x:e.x, y:e.y, alpha:e.alpha, fontscale:e.fontscale, horzalign:e.horzalign, vertalign:e.vertalign}))};
    // Exercise the actual helper on the very same prompt allocated and drawn
    // by the adapter, preserving its requested opacity across updates.
    let promptTransitions;
    if (input.prompt_transitions) {
      const prompt = player.sq_panel_hud.prompt[0];
      if (!prompt) throw new Error('prompt transition requires a list prompt');
      promptTransitions = [];
      for (const text of input.prompt_transitions) {
        call('hud', 'text_elem', prompt, text, 0.7);
        promptTransitions.push({text: prompt.text, alpha: prompt.alpha});
      }
    }
    for (const action of input.actions || []) {
      if (action === 'reopen') { call('hud', 'open', player, input.mode || 'list', rows, () => { selects++; }, () => { backs++; }); continue; }
      if (action && action.frame) {
        if (!call('panel', 'live', call('hud', 'is_open', player), token, player.sq_panel_session)) continue;
        const events = call('input', 'step', player.sq_panel_bindings, action.frame, player.sq_panel_input, ++player.sq_panel_tick);
        for (const event of events)
          if (call('panel', 'live', call('hud', 'is_open', player), token, player.sq_panel_session))
            call('hud', 'handle', player, event);
      }
      else if (action === 'death_tail') { ctx.isalive = () => 0; ctx.self = player; call('hud', 'panel_loop', token); ctx.isalive = () => 1; }
      else if (action === 'boundary') call('hud', 'boundary', player, token);
      else if (action === 'destroy_selected') call('store', 'destroy', call('panel', 'selected', player.sq_panel_model).key);
      else if (action === 'close') call('hud', 'close', player);
      else if (call('panel', 'live', call('hud', 'is_open', player), token, player.sq_panel_session))
        call('hud', 'handle', player, action);
    }
    result = {initial, promptTransitions, allocations: allocated.length, texts: allocated.filter(e => !e.destroyed && e.alpha > 0).map(e => e.text).filter(x => x !== undefined),
      rows: player.sq_panel_hud ? Math.min(player.sq_panel_model.rows.length, player.sq_panel_model.visible) : 0,
      backs, selects, open: call('hud', 'is_open', player),
      token, current: player.sq_panel_session, destroyed: allocated.filter(e => e.destroyed).length,
      remaining: allocated.filter(e => !e.destroyed && e.alpha > 0).length};
  }
  if (input.op === 'pool_cycles') {
    const allocated = hud_mocks();
    const player = hud_player();
    ctx.isalive = () => 1;
    const list = call('index', 'scan');
    const choice = choice_rows([{key:'resume',label:'RESUME'}, {key:'new',label:'NEW GAME'}]);
    const steps = [];
    for (let i = 0; i < 20; i++) {
      for (const [mode, rows] of [['list', list], ['choice', choice], ['list', list]]) {
        call('hud', 'open', player, mode, rows, () => {}, () => {});
        if (mode === 'choice') call('hud', 'show_inventory', player, {rows:['WEAPON'], perks:[{label:'REVIVE'}, {label:'JUGGER-NOG'}]});
        steps.push(panel_summary(player, allocated, 1));
        call('hud', 'close', player);
        steps.push(panel_summary(player, allocated, 1));
      }
    }
    result = steps;
  }
  if (input.op === 'provider') {
    // The real provider, the real HUD renderer, the real integration seam and
    // the real store reader; only the VM (threads, frame clock) is absent, so a
    // selection is delivered by calling the callback the HUD would call.
    const allocated = hud_mocks();
    const player = hud_player();
    let providerTime = 0;
    ctx.gettime = () => providerTime;
    // `clients` connected clients (default solo); `clients_at_arm` is what
    // getplayers() shows during arm(), i.e. at script init, where a solo game
    // may show nobody yet. The first client is always the HUD player.
    const clientList = n => [player, ...Array.from({length: Math.max(0, n - 1)},
      () => offlinePlayer({origin: [0, 0, 0]}))].slice(0, n);
    const clients = input.clients ?? 1;
    players = clientList(clients);
    ctx.getplayers = () => players;
    ctx.level = {sq_error: ''};
    if (input.round !== undefined) ctx.level.round_number = input.round;
    // The stock round driver's stamp (`_zm.gsc:840` zeroes it, `:3454` sets it).
    if (input.round_start_time !== undefined) ctx.level.round_start_time = input.round_start_time;
    if (input.map) worldDvars.mapname = input.map;
    // panel_loop polls isalive; the death op flips this to 0 for the run.
    ctx.isalive = () => 1;
    const gateEvents = [];
    const holdChoice = ctx.provider__hold_choice;
    ctx.provider__hold_choice = (...args) => {
      gateEvents.push('question');
      const value = holdChoice(...args);
      gateEvents.push('choice_complete');
      return value;
    };
    const order = [];
    const orderOriginals = {};
    for (const [name, label] of [['main__arm','arm'], ['integration__map_start','map_start'], ['provider__startup_tick','startup_tick'], ['provider__provider_open_choice','choice']]) {
      const original = ctx[name];
      orderOriginals[name] = original;
      ctx[name] = (...args) => { order.push(label); return original(...args); };
    }
    const hudOpen = ctx.hud__open;
    let openFailures = input.open_failures || 0;
    ctx.hud__open = (...args) => { if (openFailures > 0) { openFailures--; return 0; } return hudOpen(...args); };
    let gateTicks = 0;
    // A capture that fails from now on (capture_fail_fixture): a refused save.
    let captureFails = false;
    const replayRead = ctx.store__read_restore;
    ctx.store__read_restore = (...args) => { gateEvents.push('read_restore'); return replayRead(...args); };
    if (input.gate_fixture) {
      call('adapters', 'register_adapter', {map: input.map,
        validate: () => { gateEvents.push('validate'); return 1; },
        capture: phase => { gateEvents.push(phase); return captureFails ? undefined : tree(input.gate_fixture); },
        restore: () => { gateEvents.push('restore'); return 1; }});
    }
    ctx.__wait = () => {
      providerTime += 50;
      gateTicks++;
      if (gateTicks === 1) {
        gateEvents.push({open: call('hud','is_open',player), entered: ctx.level.sq_runtime.entered,
          restored: ctx.level.sq_runtime.restored, writes: writes.slice()});
      }
      if (input.warning_tick === gateTicks) call('panel', 'keep_warning_open');
      if (input.gate_answer && call('hud','is_open',player)) {
        call('hud','close',player);
        call('provider','choice_selected',player,input.gate_answer);
      }
    };
    const steps = [];
    let mark = 0, lastBegin = 0;
    for (const action of input.actions || []) {
      const name = typeof action === 'string' ? action : action.op;
      let value;
      if (name === 'launch_cache') { call('integration','install').launch = tree(action.value); value = 1; }
      if (name === 'arm') {
        players = clientList(input.clients_at_arm ?? clients);
        try { value = call('main', 'arm') ? 1 : 0; }
        finally { players = clientList(clients); }
      }
      if (name === 'boundary') value = call('integration', 'round_boundary');
      if (name === 'boundary_begin') { value = call('main', 'sq_on_round_boundary_begin'); lastBegin = value; }
      if (name === 'prompt') value = call('main', 'sq_boundary_prompt_arm');
      if (name === 'death') value = call('integration', 'final_death');
      if (name === 'open') value = call('integration', 'panel', 1);
      if (name === 'close') value = call('integration', 'panel', 0);
      if (name === 'select') {
        call('hud', 'close', player); // the HUD closes before the callback
        value = call('provider', 'choice_selected', player, action.key || 'resume');
      }
      if (name === 'dismiss') {
        call('hud', 'close', player);
        value = call('provider', 'choice_dismissed', player);
      }
      if (name === 'die') {
        // The real HUD think loop, not a shortcut: isalive is 0, so the while
        // body never runs and panel_loop's tail executes restore_back + close +
        // the provider's on_close. `self` is the loop's receiver.
        ctx.isalive = () => 0;
        ctx.self = player;
        call('hud', 'panel_loop', player.sq_panel_session);
        ctx.isalive = () => 1;
        // A provider that still believed the panel was open would report 1 here.
        value = call('integration', 'panel', 0);
      }
      // Round wait chain as the loader builds it on a DLC5 map
      // (research/release-packaging.md §C.2.4): the map's own callback exists
      // before our init(); a third-party init() runs after ours and assigns the
      // field, either replacing it (zzz_protoround) or chaining it; the round
      // driver calls whatever is left (`_zm.gsc:3397-3401`).
      if (name === 'map_wait') {
        ctx.level.initial_round_wait_func = () => { gateEvents.push('map_wait'); };
        value = 1;
      }
      if (name === 'third_party_wait') {
        // zzz_protoround::init(): `level.initial_round_wait_func = ::proto_initial_round_wait;`
        ctx.level.initial_round_wait_func = () => { gateEvents.push('third_party'); };
        value = 1;
      }
      if (name === 'third_party_chain') {
        const chained = ctx.level.initial_round_wait_func;
        ctx.level.initial_round_wait_func = () => {
          gateEvents.push('third_party_before');
          if (chained !== undefined) chained();
          gateEvents.push('third_party_after');
        };
        value = 1;
      }
      // What main.gsc's sq_rechain_after_init thread and the entry tick call.
      if (name === 'rechain') value = call('main', 'sq_gate_rechain');
      if (name === 'tick') value = call('main', 'sq_gate_release_tick');
      if (name === 'round_think') {
        const wait = ctx.level.initial_round_wait_func;
        value = wait === undefined ? null : wait();
        value = value === undefined ? null : value;
      }
      if (name === 'hold') {
        // Record the actual callback order through the gate.
        ctx.level.sq_previous_round_wait = () => {
          previousCalls++; gateEvents.push('previous');
          // `status_in_previous`: the entry loop ticks the phase line while
          // the map's own callback runs, with the confirming press still down.
          if (input.status_in_previous) {
            player.use_down = 1;
            // A stock path dropping the protection while the gate holds the
            // player (Moon pad reset, Ascension lander), then the entry loop's
            // release tick (the enforcer) before its HUD tick.
            if (input.stock_disable_in_previous) player.disableinvulnerability();
            if (input.release_in_previous) call('main', 'sq_gate_release_tick');
            call('hud', 'status_tick', player, providerTime);
            gateEvents.push({status: player.sq_status_hud ? player.sq_status_hud.text : '',
                             invulnerable: player.invulnerable ? 1 : 0});
            player.use_down = 0;
          }
        };
        value = call('main', 'sq_map_start_hold');
      }
      // One entry-loop tick of the phase line / indicator, and of the release.
      if (name === 'status_tick') {
        call('hud', 'status_tick', player, providerTime);
        value = {text: player.sq_status_hud ? player.sq_status_hud.text : '',
                 invulnerable: player.invulnerable ? 1 : 0};
      }
      if (name === 'release_tick') value = call('main', 'sq_gate_release_tick');
      // A void latched by an earlier window (a down the release tick saw): the
      // real S1/S3 must clear it, not this harness.
      if (name === 'void_fixture') { ctx.level.sq_guard_void = 1; value = 1; }
      if (name === 'stock_disable') { player.disableinvulnerability(); value = 0; }
      // The save's second half (sq_on_round_boundary_write), fed what the last
      // boundary_begin returned, exactly as main.gsc does after its one frame.
      if (name === 'boundary_write') value = call('main', 'sq_on_round_boundary_write', lastBegin);
      if (name === 'capture_fail_fixture') { captureFails = true; value = 1; }
      // Window bounds are judged against the clock the mod read, never set by
      // the harness: `mark` remembers now (typically the gate return), and a
      // `tick` moves the clock to mark + after, then runs one entry-loop tick in
      // main.gsc's order (release/enforcer, then confirmation, then status).
      // `stock_disable` drops the engine bit first (a stock path firing while
      // the player is free); `move` displaces him (he walks: the maintainer's decision of
      // 2026-11-11 says it changes nothing).
      if (name === 'mark') { mark = providerTime; value = providerTime; }
      if (name === 'tick') {
        const at = mark + action.after;
        if (at < providerTime) throw new Error(`tick goes back in time: ${at} < ${providerTime}`);
        providerTime = at;
        if (action.move) player.origin = [player.origin[0] + 64, player.origin[1], player.origin[2]];
        // Stock sequence state (research/resume.md §E.5):
        // `fields` are player fields (null removes one), `flags` level.flag
        // entries, `laststand` downs or raises the player (_zm_laststand.gsc:172),
        // all applied before this tick's stock disable and release.
        for (const [k, v] of Object.entries(action.fields || {})) player[k] = v === null ? undefined : v;
        if (action.flags) {
          ctx.level.flag ||= {};
          for (const [k, v] of Object.entries(action.flags)) ctx.level.flag[k] = v;
        }
        if (action.laststand !== undefined) player.laststand = action.laststand ? 1 : undefined;
        if (action.stock_disable) player.disableinvulnerability();
        call('main', 'sq_gate_release_tick');
        call('hud', 'status_tick', player, providerTime);
        const notice = ctx.level.sq_confirmation;
        value = {after: action.after,
                 text: player.sq_status_hud ? player.sq_status_hud.text : '',
                 invulnerable: player.invulnerable ? 1 : 0,
                 notice: notice && call('panel', 'confirmation_live', notice, providerTime) ? notice.text : ''};
      }
      if (name === 'bounds') {
        const rel = v => v === undefined ? null : v - mark;
        value = {gate: ctx.level.sq_gate_protected ? 1 : 0, gate_until: rel(ctx.level.sq_gate_protected_until),
                 boundary: ctx.level.sq_boundary_protected ? 1 : 0,
                 boundary_until: rel(ctx.level.sq_boundary_protected_until)};
      }
      if (name === 'gate') value = call('integration', 'map_start');
      // The round driver reaching `_zm.gsc:3454` (gettime() stamp before the spawner).
      if (name === 'round_start') { ctx.level.round_start_time = action.value; value = action.value; }
      if (name === 'restored_fixture') { ctx.level.sq_runtime.restored = 1; value = 1; }
      if (name === 'restore_failed_fixture') { ctx.level.sq_runtime.restore_failed = 1; value = 1; }
      if (name === 'disabled_fixture') { ctx.level.sq_runtime.disabled = 1; value = 1; }
      if (name === 'clear_failure_fixture') { ctx.level.sq_runtime.restore_failed = 0; ctx.level.sq_runtime.disabled = 0; value = 1; }
      if (name === 'startup') value = call('provider', 'startup_tick');
      if (name === 'timeout') value = call('provider', 'startup_timeout_tick');
      if (name === 'warning_fixture') { ctx.level.sq_restore_warning = 'Test warning'; value = 1; }
      if (name === 'warning_keep') value = call('panel', 'keep_warning_open');
      if (name === 'advance') { providerTime += action.ms; value = providerTime; }
      if (name === 'shutdown') value = call('provider', 'provider_shutdown');
      if (name === 'status') value = plain(call('listing', 'status'));
      if (name === 'hudclose') {
        // The HUD is closed behind the provider's back (the boundary watcher and
        // the death tail both do this): panel(0) must report what the HUD did.
        value = call('hud', 'close', player);
      }
      if (name === 'replace_hud') {
        const rows = call('index', 'scan');
        value = call('hud', 'open', player, 'list', rows, undefined, undefined);
      }
      if (name === 'buttons') {
        const down = new Set(action.down || []);
        for (const b of ['use', 'frag', 'melee', 'attack'])
          player[b + 'buttonpressed'] = () => down.has(b) ? 1 : 0;
        player.adsbuttonpressed = () => down.has('aim') ? 1 : 0;
        ctx.self = player;
        // Run the actual loop body for one frame, then suspend at its wait.
        // No GSC scheduler or Android input delivery is claimed by this mock.
        ctx.__wait = () => { throw gateHeld; };
        try { call('hud', 'panel_loop', player.sq_panel_session); }
        catch (e) { if (e !== gateHeld) throw e; }
        value = call('hud', 'is_open', player);
      }
      if (name === 'confirm') {
        // The real HUD key handler: the selection stays where the model put it
        // (RESUME by default) and handle('confirm') is what the poll loop calls.
        call('hud', 'handle', player, 'confirm');
        value = call('hud', 'is_open', player);
      }
      if (name === 'down') {
        // Gamepad/keyboard navigation is the model's own move(), driven by the
        // same handle() the poll loop calls on an actionslotone/three edge.
        call('hud', 'handle', player, 'down');
        value = call('hud', 'is_open', player);
      }
      if (name === 'entry_arm') {
        // The real in-world entry: it spawns its volume at the player and sets
        // rt.entry_open from its own poll, not from a test shortcut.
        player.use_down = 0;
        value = call('entry', 'arm', input.map);
      }
      if (name === 'entry') {
        player.use_down = 1;
        value = call('entry', 'poll');
      }
      if (name === 'entry_release') {
        // One release edge (poll clears the consumed press), then a fresh press:
        // this is exactly the sequence entry::poll() requires to reopen.
        player.use_down = 0;
        call('entry', 'poll');
        player.use_down = 1;
        value = call('entry', 'poll');
      }
      const summary = panel_summary(player, allocated, value);
      summary.pending = ctx.level.sq_runtime?.provider?.startup_pending || 0;
      summary.startup_error = ctx.level.sq_runtime?.provider?.startup_error || '';
      steps.push(summary);
    }
    ctx.hud__open = hudOpen;
    for (const [name, original] of Object.entries(orderOriginals)) ctx[name] = original;
    ctx.store__read_restore = replayRead;
    result = {steps, gateEvents, gateTicks, order,
              intent: ctx.level.sq_runtime ? ctx.level.sq_runtime.intent : null,
              entered: ctx.level.sq_runtime ? ctx.level.sq_runtime.entered : null,
              entry_open: ctx.level.sq_runtime ? ctx.level.sq_runtime.entry_open : null,
              previous_calls: previousCalls,
              keys,
              writes,
              logs,
              armed: ctx.level.sq_armed ?? null,
              chained: ctx.level.initial_round_wait_func === ctx.main__sq_map_start_hold ? 1 : 0,
              session_refused: ctx.level.sq_session_refused ?? null,
              invulnerable: player.invulnerable ? 1 : 0,
              error: ctx.level.sq_error,
              trace: ctx.level.sq_runtime ? ctx.level.sq_runtime.trace : []};
  }
  if (input.op === 'highrise_profile') result = plain(call('highrise','profile'));
  if (input.op === 'hash') result = call('bytes','sha256',input.text);
  // perf-audit P1: the same primitives through the lookup tables or, with
  // `linear`, through the fallback scans a failed self-test selects.
  if (input.op === 'char_primitives') {
    ctx.level = {sq_error: ''};
    if (input.linear) ctx.level.sq_lookup = {ok: 0};
    const selftest = ctx.json__lookup_selftest;
    if (input.selftest_fails) ctx.json__lookup_selftest = () => 0;
    const printable = call('json', 'printable');
    const probes = [...printable, '\t', '', 'ab', 'g', 'G', '+', '/', '='];
    const text = input.text;
    const b64 = call('bytes', 'b64', text);
    result = {ok: ctx.level.sq_lookup === undefined ? null : ctx.level.sq_lookup.ok,
              ord: probes.map(c => call('json', 'ord', c)),
              hex_digit: probes.map(c => call('json', 'hex_digit', c)),
              hex: call('bytes', 'hex', text),
              unhex: call('bytes', 'unhex', call('bytes', 'hex', text)),
              unhex_upper: call('bytes', 'unhex', call('bytes', 'hex', text).toUpperCase()),
              b64, unb64: call('bytes', 'unb64', b64) ?? null,
              unb64_bad: call('bytes', 'unb64', 'AA+A') ?? null,
              sha256: call('bytes', 'sha256', text),
              logs: logs.slice()};
    ctx.json__lookup_selftest = selftest;
    if (ctx.level.sq_lookup) result.ok = ctx.level.sq_lookup.ok;
  }
  // The self-test must reject a table a case-folding VM would build.
  if (input.op === 'char_selftest') {
    ctx.level = {sq_error: ''};
    const t = call('json', 'char_tables');
    const verdicts = {built: call('json', 'lookup_selftest', t)};
    const fold = (table, from, to) => { const copy = Object.assign([], table); copy[from] = copy[to]; return copy; };
    verdicts.ord_folded = call('json', 'lookup_selftest', {...t, ord: fold(t.ord, 'A', 'a')});
    verdicts.b64_folded = call('json', 'lookup_selftest', {...t, b64: fold(t.b64, 'A', 'a')});
    verdicts.hex_folded = call('json', 'lookup_selftest', {...t, hex: fold(t.hex, 'a', 'A')});
    verdicts.hex_extra = call('json', 'lookup_selftest', {...t, hex: Object.assign(Object.assign([], t.hex), {g: 16})});
    verdicts.ord_missing = call('json', 'lookup_selftest', {...t, ord: Object.assign([], t.ord, {'~': undefined})});
    verdicts.b64_missing = call('json', 'lookup_selftest', {...t, b64: undefined});
    result = verdicts;
  }
  if (input.op === 'codec') result = call('codec','serialize',tree(input.state));
  if (input.op === 'deserialize') result = plain(call('codec','deserialize',input.payload));
  if (input.op === 'fingerprint') result = call('codec','fingerprint', input.revision);
  if (input.op === 'transit_gate' || input.op === 'transit_stock' || input.op === 'transit_runtime') {
    // Polling/yield primitives are neutral in this oracle unless an op replaces
    // them: a leaked injection must not change the next operation's outcome.
    // Reset to the default invoke_thread (not to a stub): the default keeps
    // marking threads, which the next op's mocks may check.
    ctx.__wait = () => {};
    ctx.__invoke_thread = defaultInvokeThread;
    const noop = () => {};
    const place = 'maps_mp_zombies__zm_buildables__onuseplantobjectuts';
    ctx[place] = noop;
    ctx.maps_mp_zombies__zm_buildables__onbeginuseuts = () => {};
    ctx.maps_mp_zombies__zm_buildables__onenduseuts = () => {};
    const exports = {plant: () => {}, timed: () => {}, done: () => {}, pickup: () => {}};
    const lookup = {
      'maps/mp/zm_transit_buildables:onuseplantobject_turbine': 'plant',
      'maps/mp/zm_transit:buildable_build_custom_func': 'timed',
      'maps/mp/zm_transit_sq:builable_built_custom_func': 'done',
      'maps/mp/zm_transit_buildables:onpickup_common': 'pickup',
    };
    const resolutions = [];
    ctx.getfunction = (file, fn) => {
      resolutions.push([file, fn]);
      const key = lookup[file + ':' + fn];
      return input.absent_export === key ? undefined : exports[key];
    };
    worldDvars.mapname = input.map || 'zm_transit';
    const who = {};
    const pieces = ['fan', 'rudder', 'mannequin'].map((name, i) => ({
      modelname: 'p6_zm_buildable_turbine_' + name, part_name: ['tag_part_03','tag_part_04','tag_part_01'][i],
      buildablename: 'turbine', buildable_slot: 'default', onpickup: exports.pickup,
      model: {}, unitrigger: {}, built: 0,
    }));
    const stub = {equipname:'turbine', model:{}, origin:[0,0,0], onuse:noop,
      onbeginuse:ctx.maps_mp_zombies__zm_buildables__onbeginuseuts,
      onenduse:ctx.maps_mp_zombies__zm_buildables__onenduseuts,
      target:'fixture_turbine_model', buildablestruct:{onuseplantobject:exports.plant}, buildablezone:{pieces}};
    players = [who];
    ctx.getent = name => name === stub.target ? stub.model : undefined;
    ctx.level.zombie_include_buildables = {turbine:stub.buildablestruct};
    ctx.level.turbine_buildable = stub;
    ctx.level.buildable_build_custom_func = exports.timed;
    ctx.level.buildable_built_custom_func = exports.done;
    const targets = {onuse:[stub,'onuse'], begin:[stub,'onbeginuse'], end:[stub,'onenduse'],
      plant:[stub.buildablestruct,'onuseplantobject'], timed:[ctx.level,'buildable_build_custom_func'],
      done:[ctx.level,'buildable_built_custom_func'], pickup:[pieces[0],'onpickup']};
    if (input.hook) {
      const [object,key] = targets[input.hook];
      object[key] = input.missing ? undefined : () => {};
    }
    if (input.change) {
      const c = input.change;
      const object = c.target === 'piece' ? pieces[c.index || 0] : c.target === 'trigger' ? pieces[0].unitrigger : c.target === 'level' ? ctx.level : c.target === 'definition' ? stub.buildablestruct : stub;
      object[c.field] = c.remove ? undefined : c.value;
    }
    // A pure gate must not invoke any live/exported hook or entity method.
    // Function identities are retained in the comparison snapshot.
    const objects = [stub, stub.buildablestruct, ...pieces, ...pieces.map(p=>p.unitrigger), ctx.level];
    const before = objects.map(o => Object.entries(o));
    const identities = call('buildables_replay','callbacks',stub);
    const preconditions = call('buildables_replay','transit_world',stub,who);
    const unchanged = objects.every((o,i) => Object.entries(o).length === before[i].length && before[i].every(([k,v])=>o[k]===v));
    result = {identities, preconditions, resolutions, unchanged};
    if (input.op === 'transit_stock' || input.op === 'transit_runtime') {
      const stock = require('./turbine_stock_fixture')(root, modules, translate, ctx, vm);
      const trace = [];
      let held;
      const invoke = (receiver, fn, ...args) => ctx.__invoke(receiver, fn, ...args);
      for (const primitive of stock.primitives) ctx['bench_stock__' + primitive] = (...args) => {
        trace.push([primitive, ...args.map(a => a?.modelname || a?.buildable_name || a)]);
        if (primitive === 'player_get_buildable_piece') return held;
        if (primitive === 'player_set_buildable_piece') held = args[0];
      };
      ctx.isplayer = p => p === who;
      ctx.assert = (ok, message) => { if (!ok) throw Error(message); };
      ctx.flag = name => !!input.power_on;
      who.playsound = name => trace.push(['sound',name]);
      who.notify = name => trace.push(['player_notify',name]);
      ctx.level.notify = name => trace.push(['level_notify',name]);
      ctx.level.maps_mp_zm_transit_sq__maxissay = name => trace.push(['maxis',name]);
      ctx.maps_mp_zombies__zm_unitrigger__unregister_unitrigger = () => trace.push(['unregister']);
      stub.model.notsolid = () => trace.push(['notsolid']);
      stub.model.show = () => trace.push(['show']);
      for (const op of ['showpart','hidepart']) stub.model[op] = tag => trace.push([op,input.inject === 'tag_trace' ? 'injected_wrong_tag' : tag]);
      stub.buildablezone.stub = stub;
      stub.buildablezone.buildable_name = 'turbine';
      stub.buildablezone.buildable_slot = 'default';
      stub.buildablezone.notify = name => trace.push(['zone_notify',name]);
      ctx.level.buildables_built = {};
      ctx.level.zombie_buildables = {turbine:{building:'building'}};
      ctx.level.buildable_built_custom_func = (...args) => { trace.push(['completion']); return ctx.bench_stock__builable_built_custom_func(...args); };
      ctx.level.buildable_build_custom_func = ctx.bench_stock__buildable_build_custom_func;
      stub.buildablestruct.onuseplantobject = ctx.bench_stock__onuseplantobject_turbine;
      exports.plant = stub.buildablestruct.onuseplantobject;
      exports.timed = ctx.level.buildable_build_custom_func;
      exports.done = ctx.level.buildable_built_custom_func;
      exports.pickup = ctx.bench_stock__onpickup_common;
      // Unqualified map helpers use the stock getter shim as a method too.
      who.player_get_buildable_piece = () => held;
      for (const p of pieces) {
        p.onpickup = ctx.bench_stock__onpickup_common;
        p.notify = name => trace.push(['piece_notify',p.modelname,name]);
        p.model.delete = () => trace.push(['delete_model',p.modelname]);
        p.unitrigger.name = p.modelname;
      }
      for (const i of input.initial || []) { pieces[i].built = 1; pieces[i].model = undefined; pieces[i].unitrigger = undefined; }
      ctx.level.buildable_stubs = [stub];
      // Execute the actual planner/apply path separately from the dispatch-unit
      // oracle. Runtime mocks expose identities, engine primitives and clock.
      if (input.op === 'transit_runtime') {
        stub.buildablezone.buildable_slot = 'default';
        if (pieces.every(p=>p.built)) { stub.built=1; stub.buildablezone.built=1; ctx.level.buildables_built.turbine=1; }
        const heldPiece = () => held;
        who.maps_mp_zombies__zm_buildables__player_get_buildable_piece = heldPiece;
        who.maps_mp_zombies__zm_buildables__player_take_piece = p => {
          trace.push(['T',pieces.indexOf(p)]); invoke(who,ctx.bench_stock__player_take_piece,p);
          if (input.inject === 'pickup') p.model = {};
        };
        stub.maps_mp_zombies__zm_buildables__onuseplantobjectuts = p => {
          trace.push(['P',pieces.indexOf(held)]); invoke(stub,ctx.bench_stock__onuseplantobjectuts,p);
          if (input.inject === 'plant') held = undefined;
        };
        who.maps_mp_zombies__zm_buildables__player_build = zone => {
          const index = pieces.indexOf(held);
          const begin = trace.map(e=>e[0]).lastIndexOf('P');
          trace.push(['B',index]); invoke(who,ctx.bench_stock__player_build,zone);
          // Offline-only oracle: actual calls came from extracted stock bodies.
          // Runtime has no tag trace API; this asserts the instrumented fixture.
          const actualTags = trace.slice(begin).filter(e=>e[0]==='showpart'||e[0]==='hidepart');
          const expectedTags = [['showpart', 'tag_part_02']];
          if (!pieces[0].built) expectedTags[0][0] = 'hidepart';
          pieces.forEach(p=>expectedTags.push([p.built?'showpart':'hidepart',p.part_name]));
          if (JSON.stringify(actualTags)!==JSON.stringify(expectedTags)) call('buildables_replay','failed');
          if (input.inject === 'build') pieces[0].built=0;
          if (input.inject === 'sentinel') ctx.level.sq_jetgun_built=1;
        };
        const timed = ctx.bench_stock__buildable_build_custom_func;
        ctx.level.buildable_build_custom_func = exports.timed = (...args) => {
          trace.push(['H',pieces.filter(p=>p.built).length]); return timed(...args);
        };
        const counts = Object.fromEntries((input.target || []).map(i=>[pieces[i].modelname,1]));
        const row = {id:'turbine@0_0_0',state:input.target?.length===3?'complete':input.target?.length?'partial':'none',counts};
        const plan = {report:call('restore','new_report'),has_power:false,power:tree({})};
        const prepared = call('buildables_plan','prepare',plan,tree({tables:[row],carried:[]}),who);
        if (input.stale) pieces[0].model = {};
        if (input.inject === 'completion_timeout') ctx.__invoke_thread = (receiver,fn,...args) => {
          if (fn === ctx.buildables_replay__completion) return;
          // Delegate, do not call invoke: other calls must still be marked as
          // threads (depth-tracked), or the next op mis-reads its mocks.
          return defaultInvokeThread(receiver,fn,...args);
        };
        const applied = prepared && call('buildables_plan','apply',plan,who);
        result = {prepared:!!prepared,applied:!!applied,report:plan.report,trace,
          built:pieces.map(p=>!!p.built),held:held?.modelname || null,complete:!!stub.built,
          ledger:ctx.level.buildables_built.turbine || 0,maxis:ctx.level.maxis_turbine_vox_played || 0};
      }
      else for (const i of input.target || []) {
        const p = pieces[i];
        if (p.built) continue;
        const attach = (object, symbol, tag) => {
          const key = 'maps_mp_zombies__zm_buildables__' + symbol;
          object[key] = (...args) => { trace.push([tag,i]); return invoke(object,ctx['bench_stock__'+symbol],...args); };
        };
        attach(who,'player_take_piece','T');
        attach(stub,'onuseplantobjectuts','P');
        attach(who,'player_build','B');
        who.maps_mp_zombies__zm_buildables__player_get_buildable_piece = () => held;
        const timed = ctx.bench_stock__buildable_build_custom_func;
        ctx.level.buildable_build_custom_func = exports.timed = (...args) => {
          trace.push(['H',pieces.filter(p=>p.built).length]); return timed(...args);
        };
        if (!call('buildables_replay','step',stub,p,who)) break;
      }
      if (input.op !== 'transit_runtime') result = {trace, built:pieces.map(p=>!!p.built), held:held?.modelname || null,
        complete:!!stub.built, ledger:ctx.level.buildables_built.turbine || 0,
        maxis:ctx.level.maxis_turbine_vox_played || 0};
    }
  }
  if (input.op === 'buildables_replay') {
    // Real reference aliases, callbacks and stock equivalence-group effects.
    // The fixture is not a T6 VM, but all planning/replay code is the GSC source.
    const pieces = {};
    for (const [id, value] of Object.entries(input.pieces || {})) pieces[id] = {...value, model: {}, unitrigger: {}};
    const held = {...input.held};
    const who = {current_buildable_pieces: held};
    const take = 'maps_mp_zombies__zm_buildables__player_take_piece';
    const get = 'maps_mp_zombies__zm_buildables__player_get_buildable_piece';
    const build = 'maps_mp_zombies__zm_buildables__player_build';
    const place = 'maps_mp_zombies__zm_buildables__onuseplantobjectuts';
    ctx[place] = () => {};
    ctx.maps_mp_zombies__zm_buildables__onpickuputs = () => {};
    const tables = (input.tables || []).map(value => {
      const stub = {...value, buildablestruct: {}, onuse: ctx[place]};
      const zone = {pieces: value.pieces.map(id => pieces[id]), buildable_name: value.equipname,
                    buildable_slot: value.slot || 'default', stub};
      stub.buildablezone = zone;
      stub[place] = () => calls.push(['place', value.equipname]);
      return stub;
    });
    ctx.level.buildable_stubs = tables;
    ctx.level.zombie_buildables = Object.fromEntries(tables.map(t => [t.equipname, {building: 'building'}]));
    ctx.level.buildables_built = {};
    who[get] = slot => held[slot];
    who[take] = piece => {
      calls.push(['take', piece.modelname]); held[piece.buildable_slot] = piece;
      piece.model = undefined; piece.unitrigger = undefined;
    };
    who[build] = zone => {
      const piece = held[zone.buildable_slot]; calls.push(['build', zone.buildable_name]);
      for (const other of zone.pieces)
        if (other.modelname === piece.modelname && other.buildablename === piece.buildablename && !input.fail_build) other.built = 1;
      held[zone.buildable_slot] = undefined;
      if (zone.pieces.every(p => p.built)) {
        zone.built = 1; zone.stub.built = 1; ctx.level.buildables_built[zone.buildable_name] = 1;
        calls.push(['built_notify', zone.buildable_name]);
      }
    };
    worldDvars.mapname = input.map || 'zm_test';
    const plan = {report: call('restore', 'new_report'), power: tree(input.power || {}), has_power: !!input.power};
    const ok = call('buildables_plan', 'prepare', plan, tree(input.payload), who);
    if (ok && input.apply !== false) call('buildables_plan', 'apply', plan, who);
    if (input.repeat_report && plan.report.buildables?.length) {
      const row = plan.report.buildables[0];
      call('buildables_report', 'note', plan.report, row.key, row.context);
      call('buildables_report', 'note', plan.report, row.key, row.context + '_second');
    }
    call('buildables_report', 'warning', plan.report);
    result = {planned: !!ok, report: plan.report, warning: ctx.level.sq_restore_warning, held: Object.fromEntries(Object.entries(held).map(([slot,p]) => [slot, p?.modelname])),
              tables: tables.map(stub => plain(call('buildables_capture', 'table', stub, call('buildables_capture', 'table_id', stub))))};
  }
  if (input.op === 'buildables_snapshot') {
    ctx.level.buildable_stubs = input.tables;
    result = plain(call('buildables_capture', 'snapshot', {current_buildable_pieces: input.carried}));
  }
  if (input.op === 'deployed_capture') {
    // Live stock registry, not a VM: models are plain objects and identity is
    // reference identity, exactly what the capture code must not serialize.
    ctx.level = {sq_error: '', turbine_name: input.turbine_name || 'equip_turbine_zm',
                 zombie_equipment: {}, destructible_equipment: [], zones: {fixture: {}}};
    for (const name of (input.registered || []))
      ctx.level.zombie_equipment[name] = {place_fn: () => {}};
    const player = {characterindex: input.character ?? 2,
                    deployed_equipment: input.deployed || [],
                    origin: [0, 0, 0], angles: [0, 0, 0]};
    const models = (input.models || []).map(m => ({...m}));
    models.forEach((model, index) => {
      if (model.owner === 'player') model.owner = player;
      if (model.original_owner === 'player') model.original_owner = player;
      ctx.level.destructible_equipment.push(model);
      if (input.turbine === index) player.buildableturbine = model;
    });
    ctx.maps_mp_zombies__zm_zonemgr__get_zone_from_position = origin =>
      input.zones && origin.join(',') in input.zones ? input.zones[origin.join(',')] : input.zone;
    result = {snapshot: plain(call('deployed', 'snapshot', player)),
              error: ctx.level.sq_error};
  }
  if (input.op === 'deployed_replay') {
    ctx.level = {sq_error: '', turbine_name: input.turbine_name || 'equip_turbine_zm',
                 zombie_equipment: {}, destructible_equipment: [], zones: {fixture: {}}};
    const names = input.registered || ['equip_turbine_zm'];
    for (const name of names) ctx.level.zombie_equipment[name] = {};
    const who = {characterindex: input.character ?? 2,
                 origin: (input.player_origin || [0, 0, 0]).slice(),
                 angles: (input.player_angles || [0, 0, 0]).slice()};
    if (input.current) who.current_equipment = input.current;
    if (input.deployed_list) who.deployed_equipment = input.deployed_list.slice();
    who.setorigin = origin => { calls.push(['player_origin', origin.slice()]); who.origin = origin.slice(); };
    who.setplayerangles = angles => { calls.push(['player_angles', angles.slice()]); who.angles = angles.slice(); };
    const pending = [];
    who.notify = (event, weapon, name) => {
      calls.push(['player_notify', event]);
      if (event !== 'equipment_placed') return;
      calls.push(['watch', name]);
      if (input.no_watcher) return;
      // A waiting thread resumes on a later frame, not inside notify(): the
      // slot stays empty until the next wait yields.
      pending.push(() => {
        calls.push(['watch_resume', name]);
        if (name === ctx.level.turbine_name) {
          who.buildableturbine = weapon;
          calls.push(['deploy', name]);
        }
      });
    };
    ctx.__wait = () => { if (pending.length) pending.shift()(); };
    // Stock predicates from `C/_zm_utility.gsc:3429-3445`.
    who.maps_mp_zombies__zm_utility__has_player_equipment = equipment =>
      who.current_equipment === equipment || (who.deployed_equipment || []).includes(equipment);
    for (const name of names)
      ctx.level.zombie_equipment[name].place_fn = (origin, angles) => {
        if (input.fail_place) return undefined;
        const model = {equipname: name, origin: origin.slice(), angles: angles.slice(),
                       owner: who, original_owner: who};
        ctx.level.destructible_equipment.push(model);
        return model;
      };
    if (input.old_turbine) who.buildableturbine = {equipname: ctx.level.turbine_name,
                                                   origin: input.old_turbine, owner: who};
    // Stock `equipment_give` (`C/_zm_equipment.gsc:247-277`): early return when
    // the player already has the equipment, otherwise it sets current_equipment.
    // It also calls equipment_take() with no argument, which drops whatever was
    // current; the GSC refuses that case before calling, so reaching it here is
    // a visible defect in the call order.
    who.maps_mp_zombies__zm_equipment__equipment_give = equipment => {
      calls.push(['equipment_give', equipment]);
      if (who.maps_mp_zombies__zm_utility__has_player_equipment(equipment)) return;
      if (who.current_equipment !== undefined) {
        calls.push(['equipment_take', who.current_equipment]);
        who.current_equipment = undefined;
      }
      who.current_equipment = equipment;
      calls.push(['equipment_current', equipment]);
    };
    // The stock composition order, transcribed from `_zm_equipment.gsc:628-658`
    // plus the watcher at `_zm_equip_turbine.gsc:63-80`. The conditional
    // `equipment_to_deployed` is modelled from `:638-639`/`:769-786`: without a
    // matching current equipment, the model is placed but the player does not
    // own it, which the test must be able to see.
    who.maps_mp_zombies__zm_equipment__equipment_drop_to_planted = (equipment, player) => {
      calls.push(['drop_to_planted', equipment]);
      if (player.current_equipment === equipment) {
        calls.push(['equipment_to_deployed', equipment]);
        player.deployed_equipment = player.deployed_equipment || [];
        player.deployed_equipment.push(equipment);
        player.current_equipment = undefined;
      } else {
        calls.push(['equipment_to_deployed_skipped', equipment]);
      }
      calls.push(['staged_origin', player.origin.slice()]);
      const entry = ctx.level.zombie_equipment[equipment];
      if (!entry || !entry.place_fn) return;
      const model = entry.place_fn(player.origin, player.angles);
      if (!model) return;
      calls.push(['place', equipment]);
      model.owner = player; model.original_owner = player; model.name = equipment;
      calls.push(['owner', equipment]);
      calls.push(['planted', equipment]);
      player.notify('equipment_placed', model, equipment);
      calls.push(['track', equipment]);
    };
    ctx.maps_mp_zombies__zm_zonemgr__get_zone_from_position = origin =>
      input.zones && origin.join(',') in input.zones ? input.zones[origin.join(',')] : input.zone;
    const plan = {report: call('restore', 'new_report'),
                  character: input.character_text || String(who.characterindex)};
    if (input.sq_progress) ctx.level.sq_progress = input.sq_progress;
    const planned = call('deployed', 'prepare', plan, tree(input.payload), who);
    const applied = planned ? call('deployed', 'apply', plan, who) : undefined;
    call('buildables_report', 'warning', plan.report);
    result = {planned: !!planned, applied: !!applied, error: ctx.level.sq_error,
              report: plan.report, warning: ctx.level.sq_restore_warning, calls,
              player_origin: who.origin, player_angles: who.angles,
              player_current: who.current_equipment ?? null,
              player_deployed: (who.deployed_equipment || []).slice(),
              has_player_equipment:
                who.maps_mp_zombies__zm_utility__has_player_equipment(input.payload?.items?.[0]?.equipment ?? 'equip_turbine_zm'),
              buildableturbine: who.buildableturbine ? who.buildableturbine.equipname : null};
  }
  if (input.op === 'buildables_preflight') {
    result = call('buildables_preflight', 'check', input.table, tree(input.row));
  }
  if (input.op === 'capture' || input.op === 'capture_write') {
    if (!world) throw new Error('capture requires a world');
    // Init-time dvar readability on the port (research/restore.md
    // E1): arm() runs with the launch tuple unreadable, then the dvars resolve
    // before the first adapter use. The init debris snapshot therefore comes
    // from arm(), never from the capture that follows.
    const absentAtArm = input.absent_at_arm || [];
    if (absentAtArm.length) {
      for (const key of absentAtArm) undefinedKeys.add(key);
      try { call('main','arm'); }
      finally {
        for (const key of absentAtArm) {
          undefinedKeys.delete(key);
          if (input.launch_dvars && key in input.launch_dvars)
            worldDvars[key] = input.launch_dvars[key];
        }
      }
    }
    if (input.snapshot) call('capture','snapshot_debris');
    for (const flag of (input.open_debris || [])) {
      const index = world.debris.findIndex(ent => ent.script_flag === flag);
      if (index >= 0) world.debris.splice(index, 1);
    }
    // The first adapter use after the tuple resolved: registry::select retries
    // here, so a tuple that was unreadable at arm() still registers its
    // extension at the boundary.
    if (absentAtArm.length) call('adapters','adapter');
    // A capture that follows a core-only resume sees the payload the runtime
    // retained. Seed it before capture_state, but only after the real arming
    // path registered the mandatory fallback, so a map extension still wins.
    if (input.retained !== undefined) {
      call('main','arm');
      call('integration','install').retained_state = tree(input.retained);
    }
    // Optional live deployed-equipment fixture: the stock registry holds
    // placement functions, so a JSON world cannot carry it. Shape matches the
    // deployed_capture fixture; `owner: "player"` resolves to the world player.
    if (input.equipment) {
      const spec = input.equipment;
      ctx.level.turbine_name = spec.turbine_name || 'equip_turbine_zm';
      ctx.level.zombie_equipment = {};
      for (const name of (spec.registered || []))
        ctx.level.zombie_equipment[name] = {place_fn: () => undefined};
      ctx.level.destructible_equipment = [];
      (spec.models || []).map(model => ({...model})).forEach((model, index) => {
        if (model.owner === 'player') model.owner = world.player;
        if (model.original_owner === 'player') model.original_owner = world.player;
        ctx.level.destructible_equipment.push(model);
        if (spec.turbine === index) world.player.buildableturbine = model;
      });
      world.player.deployed_equipment = (spec.deployed || []).slice();
    }
    state = call('capture','capture_state',world.player);
    if (input.op === 'capture') result = plain(state);
    else
    {
      const written = call('capture','capture_and_write',world.player,input.pending ? 1 : 0);
      result = {state: plain(state), write: written === undefined ? null : written};
    }
  }
  // The Nuketown fixture owns a stateful flag_set (the delivery lock); every
  // other world only records the call.
  if (!(world && (world.nuketownEntries || world.ccubeBridge || world.dlc5Primitive || world.tombFlagSet))) ctx.common_scripts_utility__flag_set = name => calls.push(['flag_set', name]);
  if (input.op === 'restore' && input.world) {
    if (!world) throw new Error('restore requires a world');
    // Deployed replay waits for the stock watcher to resume; advance the same
    // world clock a real frame would.
    ctx.__wait = seconds => { if (world && world.advance) world.advance(seconds); };
    const spec = input.adapter;
    const adapter = spec ? {
      name: spec.name,
      restore_power: () => { calls.push(['adapter_power']); if (spec.reenable_quickrevive) { world.player.lives++; ctx.level.solo_lives_given++; } },
      craftable_known: (id) => { calls.push(['craftable_known', id]);
                                 return (spec.known || []).includes(id) ? 1 : 0; },
      restore_craftables: (who, ids) => calls.push(['adapter_craftables', ids.slice()]),
    } : undefined;
    const report = call('restore','restore_state',tree(input.state),world.player,adapter);
    result = {report: report === undefined ? null : JSON.parse(JSON.stringify(report)),
              level: Object.assign({}, ctx.level),
              player: {lives: world.player.lives, score: world.player.score, kills: world.player.kills,
                       downs: world.player.downs, headshots: world.player.headshots,
                       origin: world.player.origin, angles: world.player.angles}};
  }
  if (input.op === 'trigger_off_repeat') {
    const ent = world.doors[0];
    const states = [];
    for (let i = 0; i < 2; i++) {
      ent.common_scripts_utility__trigger_off();
      states.push({origin: ent.origin.slice(), realorigin: ent.realorigin.slice(), trigger_off: ent.trigger_off});
    }
    result = states;
  }
  if (input.op === 'snapshot') {
    if (!world) throw new Error('snapshot requires a world');
    result = call('capture','snapshot_debris');
  }
  if (input.op === 'date') result = call('panel','date',input.seconds);
  if (input.op === 'index') {
    result = {rows: struct(call('index','scan')),
              corrupt: ctx.level.sq_index_corrupt || 0,
              diag: ctx.level.sq_index_diag || ''};
  }
  if (input.op === 'panel') {
    ctx.level.sq_restore_warning = input.warning;
    const mode = input.mode || 'list';
    const rows = mode === 'choice' ? choice_rows(input.labels) : call('index','scan');
    const m = call('panel','model', rows, mode);
    if (input.message) call('panel','set_message', m, input.message);
    const states = [];
    for (const event of (input.events || [])) {
      const action = call('panel','action', m, event);
      states.push(panel_state(m, action, event));
    }
    result = {mode, rows: struct(rows), visible: m.visible, message: m.message,
              diagnostic: call('panel','diagnostic',m,input.error), states};
  }
  if (input.op === 'input') {
    const bindings = call('input','bindings');
    const s = call('input','state', bindings, input.initial_down);
    let tick = 0;
    result = [];
    for (const frame of (input.frames || [])) {
      tick += frame.dt || 1;
      result.push({tick, events: call('input','step', bindings, frame.down, s, tick)});
    }
  }
  if (input.op === 'guard') {
    result = (input.cases || []).map(c => call('panel','live', c.open ? 1 : 0, c.token, c.current));
  }
  if (input.op === 'restore' && !input.world) {
    result = (input.cases || []).map(c => call('panel','restore_back', c.was_open ? 1 : 0, c.token, c.current));
  }
  if (input.op === 'bank') {
    // Bank layout primitives (mod/_savequit_store.gsc, _savequit_json.gsc),
    // one result per action: constants, the value cap at append time, the
    // bounded encoder, the capture snapshot, and the engine setdvar shim.
    result = (input.actions || []).map(action => {
      ctx.level.sq_error = '';
      if (action.op === 'constants') {
        call('store','capacity_error');
        return {slots: call('store','slots'), chunks: call('store','chunks'), layout: call('store','layout'),
                slice: call('store','slice'), legacy_slice: call('store','legacy_slice'),
                capacity: call('store','capacity'), value_cap: call('store','value_cap'),
                capacity_error: ctx.level.sq_error};
      }
      if (action.op === 'append') {
        const plan = call('store','new_plan');
        const ok = call('store','append', plan, 0, 'meta', action.value);
        return {ok: ok === undefined ? null : ok, rows: plan.rows.map(r => [r.key, r.value]), error: ctx.level.sq_error};
      }
      if (action.op === 'quote' || action.op === 'encode' || action.op === 'snapshot') {
        let value;
        if (action.op === 'quote') value = call('json','quote', action.value, action.budget === undefined ? undefined : action.budget);
        if (action.op === 'encode') value = call('json','encode', tree(action.state), action.budget === undefined ? undefined : action.budget);
        if (action.op === 'snapshot') value = plain(call('core','independent_snapshot', tree(action.state)));
        if (typeof value === 'string') return {size: value.length, value, error: ctx.level.sq_error};
        return {value: value === undefined ? null : value, error: ctx.level.sq_error};
      }
      if (action.op === 'setdvar') {
        ctx.setdvar(action.key, action.value);
        return {kept: ctx.getdvar(action.key)};
      }
      throw new Error('unknown bank action ' + action.op);
    });
  }
  if (input.op === 'keyset') {
    result = [];
    for(let i=0;i<call('store','slots');i++)
      for(const suffix of ['id','gen','meta',...Array.from({length:2*call('store','chunks')},(_,j)=>'c'+j)])
        result.push(call('store','key',i,suffix));
  }
  if (input.op === 'edges') {
    // input.series: {slot: [0/1 per sample]}; executes mod-independent probe code.
    result = {};
    for (const slot of Object.keys(input.series)) {
      let st = probe('sq_edges_init');
      const events = [];
      input.series[slot].forEach((value, index) => {
        st = probe('sq_edges_step', st, value);
        if (st[7]) events.push({index, event: st[7]});
      });
      result[slot] = {events, stats: st.slice(0, 7)};
    }
  }
  if (input.op === 'sequence') {
    result = [];
    for (const action of input.actions) {
      let value;
      if (action.op === 'write' || action.op === 'plan') value = call('store',action.op,tree(action.state),action.pending ? 1:0);
      if (action.op === 'promote') value = call('store','promote',tree(action.state));
      if (action.op === 'read') value = plain(call('store','read',action.map));
      if (action.op === 'read_restore') value = plain(call('store','read_restore',action.map));
      if (action.op === 'destroy' || action.op === 'discard_pending') value = call('store',action.op,action.map);
      if (action.op === 'rebuild') value = call('store','rebuild');
      if (action.op === 'prune') value = call('store','prune',action.installed);
      if (action.op === 'index') value = struct(call('index','scan'));
      if (action.op === 'find') value = struct(call('index','find', call('index','scan'), action.map));
      if (action.op === 'recheck') value = call('index','recheck',
        {slot: action.slot, key: action.key, map: action.map, generation: action.generation});
      result.push({value: value === undefined ? null : value, error:ctx.level.sq_error});
    }
  }
  if (input.op === 'transaction') {
    // Restore transactions also cross the real pre-restore question. Supply
    // idle HUD input and select RESUME at its first yield; provider tests own
    // the other answers and the full deadline.
    hud_mocks();
    const idle = hud_player();
    for (const [key, value] of Object.entries(idle))
      if (typeof value === 'function' && key.endsWith('buttonpressed')) world.player[key] = value;
    ctx.__wait = () => {
      if (call('hud','is_open',world.player)) {
        call('hud','close',world.player);
        call('provider','choice_selected',world.player,'resume');
        return;
      }
      // Preserve terminal restore-failure suspension after the question ends.
      throw gateHeld;
    };
    const trace = [];
    const operations = [];
    let planView = null;
    const planRestore = ctx.restore__plan_restore;
    ctx.restore__plan_restore = (...args) => {
      const value = planRestore(...args);
      if (value !== undefined)
        // Projection only: the plan carries live entity references, which are
        // never serialized. Tests assert what planning decided, not the world.
        planView = {has_craftables: value.has_craftables, has_power: value.has_power,
                    replay_power: value.replay_power,
                    craftables: value.craftables ? value.craftables.slice() : null,
                    // The planning report proves a capability omission was named
                    // BEFORE the first mutation, not patched in after apply.
                    report: value.report ? {unsupported: value.report.unsupported.slice(),
                                            retained: value.report.retained.slice()} : null,
                    world: ['power', 'craftables', 'buildables', 'deployed']
                      .filter(key => value[key] !== undefined),
                    emulated: value.emulated ? value.emulated.map(r => r.id) : null,
                    emulated_verify: value.emulated_verify ?? null};
      return value;
    };
    const wrapped = {};
    for (const name of ['restore__plan_restore', 'restore__sync_perks', 'restore__apply_restore',
                        'restore__verify_player', 'transit_power__replay', 'restore__apply_irreversible',
                        'nuketown__report_world']) {
      const original = ctx[name];
      wrapped[name] = original;
      ctx[name] = (...args) => { operations.push(name); return original(...args); };
    }
    const originalNote = ctx.diag__note;
    ctx.diag__note = tag => { trace.push(tag); return originalNote(tag); };
    // The guard is scoped to its request: leaving a throwing override installed
    // would poison every later request in the same runner process.
    const forbidden = {};
    if (input.world.forbid_power_access) {
      for (const name of ['transit__live_power', 'transit__validate_power', 'transit_power__replay', 'buildables_power__check', 'buildables_power__verify']) {
        forbidden[name] = ctx[name];
        ctx[name] = () => { throw new Error('forbidden power access: ' + name); };
      }
    }
    call('store','write',tree(input.state),0);
    // A v1 installation may ship without any registry row: core alone must
    // still run. The override is restored before the request returns so one
    // test cannot leak into the next.
    const registryEntries = ctx.registry__entries;
    if (input.registry_absent) ctx.registry__entries = () => [];
    // Hypothetical rows retain real entry points but change tuple data. Both
    // row_for() and register_for() execute the production matching loops.
    if (input.registry_rows) {
      const rows = registryEntries();
      ctx.registry__entries = () => input.registry_rows.map(spec => ({
        ...rows.find(row => row.id === spec.entrypoint), ...spec,
      }));
    }
    // Init-time dvar readability on the port is measured separately
    // (research/restore.md E1). This models a tuple that only becomes
    // readable after arm(): the extension selection must retry, not stay lost.
    const absentAtArm = input.absent_at_arm || [];
    for (const key of absentAtArm) undefinedKeys.add(key);
    // A previous game can leave a readable but stale UI tuple. Model it by
    // installing those values for arm() only; the launch_dvars take over once
    // the level is up. Selection must not latch the stale answer.
    const staleAtArm = input.stale_at_arm || {};
    for (const [key, value] of Object.entries(staleAtArm)) worldDvars[key] = value;
    try { call('main','arm'); }
    finally {
      for (const key of absentAtArm) {
        undefinedKeys.delete(key);
        if (input.launch_dvars && key in input.launch_dvars)
          worldDvars[key] = input.launch_dvars[key];
      }
      for (const [key, value] of Object.entries(staleAtArm))
        worldDvars[key] = input.launch_dvars && key in input.launch_dvars
          ? input.launch_dvars[key] : value;
    }
    // A co-op client that connects after custom init (SPEC §1.0, two phases):
    // arm() saw the solo player only, the round gate sees `clients_at_gate`.
    if (input.clients_at_gate !== undefined)
      world.players = [world.player, ...Array.from({length: Math.max(0, input.clients_at_gate - 1)},
        () => offlinePlayer({origin: [0, 0, 0]}))].slice(0, input.clients_at_gate);
    // Die Rise: the stock linkage runs after custom init (design Q6), unless
    // the fixture closed the window before arm() or never links.
    if (world.highriseLink && !input.world.highrise.linked && !input.world.highrise.never_link)
      world.highriseLink();
    if (input.reselect_after_arm) {
      call('registry', 'select');
      call('registry', 'select'); // Repeated positive reads stay idempotent.
    }
    const initial = plain(call('capture','capture_state',world.player));
    const steps = [];
    let suspended = false;
    let boundaryView = null;
    try {
      steps.push(['map_start',call('main','sq_map_start_hold')]);
      if (world.highriseReviveFx && steps[0][1]) world.highriseReviveFx();
      if (input.publish && steps[0][1]) {
        // The save path runs on the entry loop, not in a held round driver:
        // while the boundary yields, the round and the player keep moving.
        // `boundary_drift` models that, so a capture that yields between its
        // snapshot reads would publish a mixed state the test can see.
        const plainWait = ctx.wait;
        const boundaryStart = world.time ?? 0;
        let boundaryWaits = 0;
        if (input.boundary_drift)
          ctx.wait = seconds => {
            boundaryWaits++;
            ctx.level.round_number = (ctx.level.round_number ?? 0) + 1;
            world.player.score = (world.player.score ?? 0) + 10;
            return plainWait(seconds);
          };
        try { steps.push(['boundary',call('main','sq_on_round_boundary')]); }
        finally { ctx.wait = plainWait; }
        boundaryView = {waits: boundaryWaits, elapsed_ms: (world.time ?? 0) - boundaryStart,
                        error: ctx.level.sq_error ?? ''};
        steps.push(['readback',plain(call('store','read',call('store','launch_key',tree(input.state.launch))))]);
      }
    } catch (error) {
      if (error !== gateHeld) throw error;
      suspended = true;
    }
    const failure_error = ctx.level.sq_error;
    // Entry-loop ticks after the gate (main.gsc sq_watch_entry): the Nuketown
    // parking release, the mod-owned schedule and the arrival probe.
    const delivered = [];
    for (const t of (input.ticks || [])) {
      if (t.round !== undefined) ctx.level.round_number = t.round;
      if (t.advance) world.advance(t.advance);
      const before = world.nuketownSummary ? JSON.stringify(world.nuketownSummary().machines) : null;
      call('main', 'sq_map_tick');
      if (world.nuketownSummary && JSON.stringify(world.nuketownSummary().machines) !== before)
        delivered.push([world.time, ctx.level.round_number,
          Object.entries(world.nuketownSummary().machines).filter(([, m]) => m.landed).map(([p]) => p)]);
    }
    // A second round boundary after the ticks: the save the next reload reads.
    if (input.boundary_after_ticks && steps[0]?.[1]) {
      steps.push(['boundary_after_ticks', call('main','sq_on_round_boundary')]);
      steps.push(['readback_after_ticks', plain(call('store','read',call('store','launch_key',tree(input.state.launch))))]);
    }
    const after = plain(call('capture','capture_state',world.player));
    let manual_power_on;
    if (input.world.manual_power_after_restore && steps[0]?.[1]) {
      world.powerEntities.powerswitch_buildable_trigger_power.notify('trigger');
      world.advance(31);
      manual_power_on = ctx.level.flag?.power_on;
    }
    // DLC5: what the map does after the gate (an auto map's late round logic,
    // a player pressing every switch still alive), then five seconds of its
    // listeners.
    if (world.dlc5After && steps[0]?.[1]) world.dlc5After();
    ctx.diag__note = originalNote;
    const retry = ctx.level.sq_runtime.restore_failed ? call('adapters','apply_restore',tree(input.state)) : null;
    // The absent-registry installation stays absent for the whole request: a
    // late `select()` retry must see the same table, not the real one.
    const selectedAdapter = call('adapters', 'adapter');
    ctx.registry__entries = registryEntries;
    for (const name of Object.keys(wrapped)) ctx[name] = wrapped[name];
    for (const name of Object.keys(forbidden)) ctx[name] = forbidden[name];
    return {initial, after, steps, suspended, exits, retry, calls, keys, operations, plan: planView,
            boundary: boundaryView,
            core_only: !!selectedAdapter?.core_only,
            extension_selected:ctx.level.sq_runtime
              ? (ctx.level.sq_runtime.extension_selected ?? null) : null,
            extension_id:ctx.level.sq_runtime.extension_id ?? null,
            extension_key:ctx.level.sq_runtime.extension_key ?? null,
            extension_disagreement:ctx.level.sq_runtime.extension_disagreement ?? null,
            manual_power_on,
            live_power_on:ctx.level.flag?.power_on,
            first_round:ctx.level.first_round, error:ctx.level.sq_error,
            trace, failure_error, report:ctx.level.sq_restore_report, warning:ctx.level.sq_restore_warning, runtime_trace:ctx.level.sq_runtime.trace,
            live_perks: world.player.getperks(),
            // Probe entities still alive after the request (design §7 case 13).
            live_probe_entities: spawned.filter(e => e.classname === 'script_origin' && !e.deleted).length,
            probe_entities: spawned.filter(e => e.classname === 'script_origin').length,
            position_diag: keys.sq_diag_position ?? null,
            frozen: world.player.frozen ?? 0,
            highrise: world.highriseSummary ? world.highriseSummary() : null,
            highrise_layout: ctx.level.sq_runtime.highrise_layout ?? null,
            nuketown: world.nuketownSummary ? world.nuketownSummary() : null,
            nuketown_park: ctx.level.sq_runtime.nk_park_decision ?? null,
            ccube: world.ccubeSummary ? world.ccubeSummary() : null,
            b2w: world.b2wSummary ? world.b2wSummary() : null,
            dlc5: world.dlc5Summary ? world.dlc5Summary() : null,
            tomb: world.tombSummary ? world.tombSummary() : null,
            prison: world.prisonSummary ? world.prisonSummary() : null,
            craft: world.craftSummary ? world.craftSummary() : null,
            delivered, logs};
  }
  if (input.op === 'tomb_format') {
    // tomb.world through its one declaration (_savequit_tomb_format), v1 and
    // v2; the v2 builder takes the staff object and the Panzer cadence.
    const parsed = input.node === undefined ? undefined : call('tomb_format', 'parse', tree(input.node));
    let built = null, size = null;
    if (input.build) {
      const staffs = call('tomb_format', 'default_staffs');
      for (const [key, value] of Object.entries(input.build.staffs || {})) staffs[key] = value;
      const node = call('tomb_format', 'build', input.build.generators, input.build.lost ? 1 : 0,
        input.build.mechz || [0, 0], staffs);
      built = plain(node);
      size = call('json', 'encode', node).length;
    }
    result = {parsed: parsed === undefined ? null : {
                version: parsed.version, generators: [...parsed.generators], gen: parsed.gen,
                lost: !!parsed.lost, mechz: [...parsed.mechz], g: [...parsed.g], e: parsed.e.map(r => [...r]),
                r: parsed.r.map(r => [...r]), i: [...parsed.i]},
              built, size, error: ctx.level.sq_error};
  }
  if (input.op === 'tomb_capture') {
    // The selected adapter's own capture, after the real arming path.
    if (!world || !world.tombSummary) throw new Error('tomb_capture requires a tomb world');
    if (input.advance) world.advance(input.advance);
    call('main', 'arm');
    ctx.level.sq_error = '';
    const state = call('adapters', 'capture', input.phase || 'round_boundary');
    const power = state === undefined ? undefined : call('json', 'at', state, 'power');
    result = {state: plain(state), error: ctx.level.sq_error,
              extension_id: ctx.level.sq_runtime.extension_id ?? null,
              power_bytes: power === undefined ? null : call('json', 'encode', power).length,
              state_bytes: state === undefined ? null : call('json', 'encode', state).length,
              tomb: world.tombSummary()};
  }
  if (input.op === 'prison_capture') {
    // The selected adapter's own capture, after the real arming path. With
    // `core: true` the core capture runs alone (capture_state, the path a
    // generic adapter takes), with or without a registry row.
    if (!world || !world.prisonSummary) throw new Error('prison_capture requires a prison world');
    const registryEntries = ctx.registry__entries;
    if (input.registry_absent) ctx.registry__entries = () => [];
    try {
      call('main', 'arm');
      // `boundary: true` runs the real round seam. That seam is inert until
      // the map-start gate has resolved whether a save exists for this launch
      // (_savequit_integration::active: intent "none", no write yet and
      // save_known undefined). The gate's own resolution is refresh_launch,
      // so it runs here as it does on a fresh map, unless the request models
      // the unresolved gate (`gate_unresolved`).
      if (input.boundary && !input.gate_unresolved) call('integration', 'refresh_launch');
      ctx.level.sq_error = '';
      let saved = null;
      if (input.boundary) saved = call('integration', 'round_boundary');
      const state = input.boundary ? undefined : input.core ? call('capture', 'capture_state', world.player)
        : call('adapters', 'capture', input.phase || 'round_boundary');
      const power = state === undefined ? undefined : call('json', 'at', state, 'power');
      result = {state: plain(state), error: ctx.level.sq_error,
                extension_id: ctx.level.sq_runtime.extension_id ?? null,
                power_bytes: power === undefined ? null : call('json', 'encode', power).length,
                state_bytes: state === undefined ? null : call('json', 'encode', state).length,
                calls: calls.slice(), prison: world.prisonSummary(),
                saved, notice: ctx.level.sq_confirmation ? ctx.level.sq_confirmation.text : null,
                slot_writes: writes.filter(row => String(row[0]).startsWith('sq_slot')).length,
                trace: (ctx.level.sq_runtime.trace || []).slice()};
    } finally { ctx.registry__entries = registryEntries; }
  }
  if (input.op === 'tomb_power_plan') {
    // The core power planner and slot with the selected adapter, on a saved
    // power envelope handed in directly (design T14).
    call('main', 'arm');
    const adapter = call('adapters', 'adapter');
    const plan = {report: call('restore', 'new_report')};
    call('power', 'plan', plan, tree({map: world.map, power: input.power}), adapter);
    const planned = plan.generic_power;
    call('power', 'apply', plan);
    result = {generic_power: planned, extension_id: ctx.level.sq_runtime.extension_id ?? null,
              restore_power: adapter && adapter.restore_power !== undefined ? 1 : 0,
              unsupported: plan.report.unsupported.slice()};
  }
  if (input.op === 'craft_format') {
    // The `craft` object of zm_prison through its one declaration.
    const header = call('craft_rows', 'header_for', 'zm_prison');
    const rows = call('craft_rows', 'rows_for', 'zm_prison');
    ctx.level.sq_error = '';
    const parsed = input.node === undefined ? undefined : call('craft_format', 'parse', tree(input.node), header, rows);
    let built = null, size = null;
    if (input.build) {
      const node = call('craft_format', 'build', header, rows, input.build.pieces, input.build.tables, input.build.ext);
      built = plain(node);
      size = call('json', 'encode', node).length;
    }
    let world_ = null;
    if (input.world_node !== undefined) {
      const craft = call('prison_world', 'craft_of', tree(input.world_node));
      world_ = craft === undefined ? null : plain(craft);
    }
    result = {parsed: parsed === undefined ? null : {pieces: parsed.pieces, tables: parsed.tables, ext: parsed.ext},
              built, size, world: world_, error: ctx.level.sq_error};
  }
  if (input.op === 'prison_quest_format') {
    // The `quest` part of prison.world v2 through its one declaration
    // (_savequit_prison_format::build_quest / parse_quest).
    ctx.level.sq_error = '';
    const parsed = input.node === undefined ? undefined
      : call('prison_format', 'parse_quest', tree(input.node), input.round ?? 20);
    let built = null;
    if (input.build) {
      const b = input.build;
      const brutus = Object.assign(ctx.spawnstruct(), {round_count: b.brutus[0], last_round: b.brutus[1],
                                                        next_round: b.brutus[2]});
      built = plain(call('prison_format', 'build_quest', b.generator, b.wolves, b.gondola, brutus));
    }
    result = {parsed: parsed === undefined ? null : {
                generator: parsed.generator, wolves: [...parsed.wolves], gondola: parsed.gondola,
                brutus: [parsed.brutus.round_count, parsed.brutus.last_round, parsed.brutus.next_round]},
              built, error: ctx.level.sq_error};
  }
  if (input.op === 'craft_capture') {
    // The selected adapter's own capture, after the real arming path.
    if (!world || !world.craftSummary) throw new Error('craft_capture requires a craftables world');
    call('main', 'arm');
    ctx.level.sq_error = '';
    const state = call('adapters', 'capture', input.phase || 'round_boundary');
    const power = state === undefined ? undefined : call('json', 'at', state, 'power');
    result = {state: plain(state), error: ctx.level.sq_error,
              extension_id: ctx.level.sq_runtime.extension_id ?? null,
              power_bytes: power === undefined ? null : call('json', 'encode', power).length,
              state_bytes: state === undefined ? null : call('json', 'encode', state).length,
              craft: world.craftSummary()};
  }
  if (input.op === 'dlc5_rows') {
    // The DLC5 table as the adapter reads it (_savequit_dlc5_rows::rows),
    // with each ";" list split by the module's own list().
    const split = text => [...call('dlc5_rows', 'list', text)];
    result = call('dlc5_rows', 'rows').map(r => ({
      asset: r.asset, name: r.name, power: r.power, flags: split(r.flags), tail: split(r.tail),
      machines: r.machines, entities: split(r.entities), cosmetic: split(r.cosmetic)}));
  }
  if (input.op === 'nuketown_format') {
    const parsed = input.node === undefined ? undefined : call('nuketown_format', 'parse', tree(input.node));
    let built = null;
    if (input.build)
      built = plain(call('nuketown_format', 'build',
        input.build.map(r => call('nuketown_format', 'row', r.perk, r.landed, r.loc))));
    result = {parsed: parsed === undefined ? null : parsed.rows.map(r => ({perk: r.perk, landed: r.landed, loc: r.loc})),
              built, error: ctx.level.sq_error};
  }
  if (input.op === 'nuketown_machines') {
    // Direct driver: each step calls one entry point of the machine modules on
    // the stock-shaped world, then records the world.
    call('integration', 'install');
    const steps = [];
    for (const step of input.steps) {
      ctx.level.sq_error = '';
      if (step.round !== undefined) ctx.level.round_number = step.round;
      if (step.advance) world.advance(step.advance);
      let value = null;
      const callsBefore = calls.length;
      if (step.do === 'capture') value = plain(call('nuketown_machines', 'capture_world'));
      if (step.do === 'park') value = call('nuketown_machines', 'park');
      if (step.do === 'release') value = call('nuketown_machines', 'release');
      if (step.do === 'recall') {
        const entries = call('nuketown_machines', 'live');
        value = call('nuketown_machines', 'recall', call('nuketown_machines', 'entry', entries, step.perk));
      }
      if (step.do === 'write_bundle') {
        // The location move alone (write_bundle onto the key's live struct),
        // without relocate()'s thread restart: the stock baseline of F1.
        const e = call('nuketown_machines', 'entry', call('nuketown_machines', 'live'), step.perk);
        const pool = call('nuketown_machines', 'pool_structs', call('nuketown_machines', 'pool_of', step.loc));
        call('nuketown_machines', 'write_bundle', e,
             call('nuketown_machines', 'struct_bundle', call('nuketown_machines', 'pool_struct', pool, step.loc)));
      }
      if (step.do === 'resume') {
        const parsed = call('nuketown_format', 'parse', tree(step.payload));
        const report = call('restore', 'new_report');
        value = parsed === undefined ? null : call('nuketown_machines', 'resume', parsed, report);
        value = {value, unsupported: report.unsupported.slice(), restored: report.restored.slice(),
                 irreversible: ctx.level.sq_runtime.restore_irreversible ?? null,
                 owned: ctx.level.sq_runtime.nk_owned ?? null};
      }
      if (step.do === 'advance') world.advance(step.seconds);
      if (step.do === 'tick') value = call('nuketown_schedule', 'tick');
      if (step.do === 'exhaust') {
        // The third solo purchase in this session: give_perk raises flag
        // solo_revive at solo_lives_given == 3 (ZP:2017-2030), the buy-trigger
        // thread turns the revive use trigger off (ZP:1937-1949); the next
        // advance runs revive_solo_fx and the stock replacement.
        ctx.level.solo_lives_given = 3;
        ctx.level.flag.solo_revive = 1;
        world.nuketownBuyTriggerMove();
      }
      if (step.do === 'complete') ctx.level.sq_map_start_complete = 1;
      if (step.do === 'gate') ctx.level.sq_gate_started = world.time;
      if (step.do === 'blackscreen') ctx.level.flag.initial_blackscreen_passed = 1;
      steps.push({do: step.do, value, error: ctx.level.sq_error, time: world.time,
                  calls: calls.slice(callsBefore), world: world.nuketownSummary(),
                  parked: ctx.level.sq_runtime.nk_parked ?? null});
    }
    result = {steps, logs, trace: ctx.level.sq_runtime.trace};
  }
  if (input.op === 'highrise_init') {
    // Init-time layout replay only: an optional committed save, arm() (which
    // registers the Die Rise extension), then the stock linkage.
    if (input.state) call('store', 'write', tree(input.state), 0);
    if (input.pending_state) call('store', 'write', tree(input.pending_state), 1);
    // The replay must leave level.sq_error as it found it: wrap the real
    // function and seed a sentinel right before it runs.
    const error = 'left by an earlier seam';
    const applySaved = ctx.highrise_machines__apply_saved;
    let errorAfterArm, applyCalls = 0;
    ctx.highrise_machines__apply_saved = (...args) => {
      applyCalls++;
      ctx.level.sq_error = error;
      const value = applySaved(...args);
      errorAfterArm = ctx.level.sq_error;
      return value;
    };
    try { call('main', 'arm'); } finally { ctx.highrise_machines__apply_saved = applySaved; }
    const before = world.highriseSummary();
    if (!input.world.highrise.linked && !input.world.highrise.never_link) world.highriseLink();
    let captured;
    if (input.capture) {
      // The adapter's own boundary capture, after the stock linkage.
      ctx.level.sq_error = '';
      captured = plain(call('highrise', 'capture', 'round_boundary'));
    }
    result = {status: ctx.level.sq_runtime.highrise_layout ?? null, before, captured,
              capture_error: input.capture ? ctx.level.sq_error : null,
              after: world.highriseSummary(), calls, error_preserved: errorAfterArm === error,
              apply_calls: applyCalls,
              trace: ctx.level.sq_runtime.trace};
  }
  if (input.op === 'highrise_format') {
    const parsed = input.node === undefined ? undefined : call('highrise_format', 'parse', tree(input.node));
    let built = null;
    if (input.build) {
      const layout = call('highrise_format', 'layout');
      for (const [id, key] of Object.entries(input.build.machines))
        call('highrise_format', 'layout_add', layout, id, key);
      built = plain(call('highrise_format', 'build', input.build.power, layout, input.build.bought ? 1 : 0));
    }
    result = {parsed: parsed === undefined ? null : {power: parsed.power, bought: !!parsed.bought,
              machines: Object.fromEntries(parsed.layout.ids.map((id, i) => [id, parsed.layout.keys[i]]))},
              built, error: ctx.level.sq_error};
  }
  if (input.op === 'generic_verify') {
    // The shared player tail with NO map extension: plan, apply, then the same
    // readback an adapter calls. This is the code a generic adapter reaches, so
    // a per-map defect (a character-granted perk) must be caught here.
    // Mutant switch: drop the offhand identity-field writes, so a test can
    // prove its assertion fails without them (research/capture.md Q7).
    const writeField = ctx.offhand__write_field;
    if (input.mutant_no_offhand_fields) ctx.offhand__write_field = () => undefined;
    const plan = call('restore','plan_restore',tree(input.state),world.player,undefined);
    // The mock keeps held records and ammunition on the input player.
    const live = input.world.player;
    const offhandView = () => ({
      held: (live.held || []).slice(), ammo: JSON.parse(JSON.stringify(live.ammo || {})),
      lethal: world.player.current_lethal_grenade ?? null,
      tactical: world.player.current_tactical_grenade ?? null,
      mine: world.player.current_placeable_mine ?? null});
    if (plan === undefined) result = {planned: 0, verified: 0, error: ctx.level.sq_error,
                                      live_perks: world.player.getperks(), offhand: offhandView()};
    else {
      const report = call('restore','apply_restore',plan,world.player,undefined);
      const irreversible = report === undefined ? undefined : call('restore','apply_irreversible',plan,world.player,undefined);
      const verified = irreversible === undefined ? undefined : call('restore','verify_player',plan,world.player,'generic');
      const restored = offhandView();
      // The stock round-start award threaded after the hold
      // (award_grenades_for_survivors, _zm.gsc:3533-3563); `input.award` is
      // the asset's maximum, standing in for getfractionmaxammo.
      let award = null;
      if (input.award) {
        const player = world.player;
        const lethal = player.current_lethal_grenade ?? '';
        if (!player.hasweapon(lethal)) { player.giveweapon(lethal); player.setweaponammoclip(lethal, 0); }
        const fraction = (live.ammo[lethal] || [0, 0])[0] / input.award;
        player.setweaponammoclip(lethal, fraction < 0.25 ? 2 : fraction < 0.5 ? 3 : 4);
        award = offhandView();
      }
      result = {planned: 1, verified: verified === 1 ? 1 : 0, error: ctx.level.sq_error,
                plan_perks: plan.perks.slice(), live_perks: world.player.getperks(),
                unsupported: plan.report.unsupported.slice(), restored_entries: plan.report.restored.slice(),
                warning: ctx.level.sq_restore_warning ?? null, offhand: restored, award};
    }
    ctx.offhand__write_field = writeField;
  }
  if (input.op === 'declare') {
    // Route R3 first launch (_savequit_declare.gsc). `exec` models what the
    // engine does with the one command: "apply" runs the rendered cfg
    // (`input.cfg`, the bytes the build ships) line by line into the dvars,
    // "drop" loses it. Any other command, or a second exec, is recorded so a
    // test can refuse it.
    const baseCmdexec = ctx.cmdexec;
    const baseStatus = ctx.hud__status;
    const baseClear = ctx.hud__status_clear;
    const hud = [];
    ctx.cmdexec = cmd => {
      flushes.push(cmd);
      if (input.exec !== 'apply' || cmd !== 'exec t6sq_declare') return;
      for (const line of String(input.cfg || '').split('\n')) {
        if (!line) continue;
        const m = /^seta ([A-Za-z0-9_]+) "([^"]*)"$/.exec(line);
        if (!m) throw new Error('cfg line the engine would not read as one seta: ' + line);
        keys[m[1]] = m[2];
      }
    };
    ctx.hud__status = (player, text, ...rest) => { hud.push(['status', text]); return baseStatus(player, text, ...rest); };
    ctx.hud__status_clear = player => { hud.push(['clear']); return baseClear(player); };
    try {
      if (input.preinstall) call('integration', 'install');
      const before = ctx.level.sq_runtime ? ctx.level.sq_runtime.available : null;
      const value = call('declare', 'declare_run');
      result = {value, before, pending: call('declare', 'declare_pending') ? 1 : 0,
                available: ctx.level.sq_runtime ? ctx.level.sq_runtime.available : null,
                flushes: [...flushes], logs: [...logs], hud, keys, writes};
    } finally {
      ctx.cmdexec = baseCmdexec;
      ctx.hud__status = baseStatus;
      ctx.hud__status_clear = baseClear;
    }
  }
  if (input.op === 'seams') {
    // Synthetic adapter fixtures use zm_test; the launch gate now compares the
    // complete tuple, so no support allowlist is stubbed here.
    ctx.level = {sq_error: input.stale_error || ''};
    if (input.round !== undefined) ctx.level.round_number = input.round;
    if (input.script) ctx.level.script = input.script;
    if (input.host_ended !== undefined) ctx.level.host_ended_game = input.host_ended;
    if (input.previous_wait) ctx.level.initial_round_wait_func = () => { previousCalls++; };
    const captured = [], restored = [], panelCalls = [];
    let payloadWrites = 0;
    const storeEvents = [];
    const storeDestroy = ctx.store__destroy;
    ctx.store__destroy = key => { storeEvents.push(`destroy:${key}`); return storeDestroy(key); };
    const storeWrite = ctx.store__write;
    ctx.store__write = (...args) => { payloadWrites++; storeEvents.push('write'); return storeWrite(...args); };
    let world = JSON.parse(JSON.stringify(input.restore_world || input.state || {}));
    const adapterOf = spec => {
      const a = {};
      if (spec.map) a.map = spec.map;
      if (spec.validate === 'ok') a.validate = state => { captured.push('validate'); return 1; };
      if (spec.validate === 'fail') a.validate = () => { captured.push('validate-refused'); return 0; };
      if (spec.capture === 'ok') a.capture = phase => {
        captured.push(phase);
        if (phase === 'pre_restore' && spec.pre_restore === 'absent') return undefined;
        return tree(phase === 'pre_restore' ? JSON.parse(JSON.stringify(world)) : input.state);
      };
      if (spec.capture === 'fail') a.capture = () => { captured.push('declined'); return undefined; };
      if (spec.restore === 'ok') a.restore = state => { world = plain(state); restored.push(plain(state)); return 1; };
      if (spec.restore === 'fail') a.restore = () => 0;
      if (spec.restore === 'partial' || spec.restore === 'rollback_fail') {
        let calls = 0;
        a.restore = state => {
          calls++;
          world = plain(state);
          restored.push(plain(state));
          if (calls === 1 || spec.restore === 'rollback_fail') {
            world.points = -999;
            ctx.level.sq_error = calls === 1 ? 'apply exploded' : 'rollback exploded';
            return 0;
          }
          return 1;
        };
      }
      if (spec.exit === 'ok') a.exit = () => { exits.push('adapter'); return 1; };
      return a;
    };
    call('adapters','register_flusher', () => { flushes.push('flush'); return input.flush_result ?? 1; });
    for (const spec of input.adapters || []) call('adapters','register_adapter',adapterOf(spec));
    if (input.panel === 'ok') call('adapters','register_panel', open => { panelCalls.push(open); return 1; });
    // Direct seam tests start after the initialized launch gate by default.
    if (!input.raw_launch) call('integration', 'refresh_launch');
    result = [];
    let suspended = false;
    try {
      for (const action of input.actions || []) {
        const name = typeof action === 'string' ? action : action.op;
        let value;
        if (name === 'launch_cache') { call('integration','install').launch = tree(action.value); value = 1; }
        if (name === 'launch_dvars') { Object.assign(worldDvars, action.value); value = 1; }
        if (name === 'refresh_launch') value = plain(call('integration','refresh_launch'));
        if (name === 'slot_key') value = call('integration','slot_key');
        if (name === 'save_row') value = struct(call('provider','save_row', call('integration','slot_key')));
        if (name === 'active') value = call('integration','active');
        if (name === 'apply_restore') value = call('adapters','apply_restore', tree(input.state));
        if (name === 'install') value = call('integration','install') ? 1 : 0;
        if (name === 'arm') value = call('main','arm') ? 1 : 0;
        if (name === 'map_start_hold') value = call('main','sq_map_start_hold');
        if (name === 'flusher') value = call('main','sq_flush');
        if (name === 'set_intent') value = call('integration','set_intent', action.value);
        if (name === 'map_start') value = call('integration','map_start');
        if (name === 'enter') value = call('integration','map_start');
        if (name === 'round_boundary') value = call('integration','round_boundary');
        if (name === 'on_round_boundary') value = call('main','sq_on_round_boundary');
        if (name === 'final_death') value = call('integration','final_death');
        if (name === 'on_end_game') value = call('main','sq_on_end_game');
        if (name === 'keep_save') value = call('integration','keep_save');
        if (name === 'voluntary_quit') value = call('integration','voluntary_quit');
        if (name === 'panel_open') value = call('integration','panel',1);
        if (name === 'panel_close') value = call('integration','panel',0);
        if (name === 'entry_arm') value = call('entry','arm', action.map || keys.mapname || '');
        if (name === 'entry_poll') value = call('entry','poll');
        if (name === 'entry_confirm') value = call('entry','confirm');
        if (name === 'entry_close') value = call('entry','close');
        if (name === 'entry_disarm') value = call('entry','disarm');
        if (name === 'saves') value = JSON.parse(JSON.stringify(call('listing','saves')));
        if (name === 'status') value = JSON.parse(JSON.stringify(call('listing','status')));
        result.push(value === undefined ? null : value);
      }
    } catch (error) {
      if (error !== gateHeld) throw error;
      suspended = true;
    }
    const status = input.status ? JSON.parse(JSON.stringify(call('listing','status'))) : null;
    ctx.store__write = storeWrite;
    return {result, suspended, confirmation:struct(ctx.level.sq_confirmation), keys, writes, logs, error:ctx.level.sq_error, calls, world, captured, restored, exits, payloadWrites, storeEvents,
            quitting:ctx.level.sq_runtime ? ctx.level.sq_runtime.quitting : null,
            flushes, panel:panelCalls, status, trace:ctx.level.sq_runtime ? ctx.level.sq_runtime.trace : [],
            spawned:spawned.length, deleted, previous_calls:previousCalls};
  }
  if (result === unhandled) throw new Error('Unsupported offline operation: ' + input.op);
  return {result:result === undefined ? null : result, keys, writes, reads,
          error:ctx.level.sq_error, calls,
          skipped:ctx.level.sq_capture_skipped === undefined ? null : ctx.level.sq_capture_skipped};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try {
    const input = JSON.parse(line);
    const release = input.string_guard ? installStringGuard() : null;
    let output;
    try { output = execute(input); }
    catch (e) {
      if (!(e instanceof StringBoundError)) throw e;
      output = {result: null, string_error: e.message, keys, writes, error: ctx.level.sq_error};
    }
    finally { if (release) release(); }
    process.stdout.write(JSON.stringify(output)+'\n');
  }
  catch(e) { console.error(e && e.stack ? e.stack : e); process.exit(1); }
});
