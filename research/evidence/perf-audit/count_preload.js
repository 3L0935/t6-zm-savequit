// Offline operation counter for the perf audit (research/perf-audit.md).
//
// Loaded with `node -r <this> tools/lib/gsc_offline.js`. It does not change the
// harness or mod/: it wraps the context the harness builds so every builtin
// call (getsubstr, getdvar, setdvar, spawnstruct, ...) and every translated
// mod function call is counted, attributed inclusively to every distinct mod
// function on the call stack. Counts are appended to each response line as
// `__perf` and reset per request. It also adds `perf_*` ops that drive the
// 20 Hz entry tick and the gate store reads with minimal mocks.
//
// These are COUNTS of script-level operations in the offline oracle, not T6
// VM timings. The JS wall time is reported only as a relative indicator.
const vm = require('vm');
const readline = require('readline');
let ctxRef = null;
let builtin = {}, fn = {}, inclusive = {};
const stack = [];
const isMod = name => /^[a-z0-9_]+__[a-zA-Z0-9_]+$/.test(name) && !name.startsWith('maps_mp') && !name.startsWith('common_scripts');
function bump(name) {
  builtin[name] = (builtin[name] || 0) + 1;
  const seen = new Set();
  for (const f of stack) {
    if (seen.has(f)) continue;
    seen.add(f);
    const row = inclusive[f] || (inclusive[f] = {});
    row[name] = (row[name] || 0) + 1;
  }
}
function wrapBuiltin(name, f) {
  if (typeof f !== 'function' || f.__perf) return f;
  const w = function (...args) { bump(name); return f.apply(this, args); };
  w.__perf = true;
  return w;
}
function wrapMod(name, f) {
  if (typeof f !== 'function' || f.__perf) return f;
  const w = function (...args) {
    fn[name] = (fn[name] || 0) + 1;
    const seen = stack.includes(name);
    stack.push(name);
    if (!seen) { const row = inclusive[name] || (inclusive[name] = {}); row.__calls = (row.__calls || 0) + 1; }
    try { return f.apply(this, args); } finally { stack.pop(); }
  };
  w.__perf = true;
  return w;
}
const BUILTINS = ['getsubstr', 'getdvar', 'setdvar', 'spawnstruct', 'gettime', 'logprint', 'int', 'tolower',
  'toupper', 'getplayers', 'isdefined', 'distance', 'spawn', 'getentarray', 'strtok', 'cmdexec', 'getarraykeys',
  'isarray', 'newclienthudelem', 'isalive'];
function wrapAll(ctx) {
  for (const name of Object.keys(ctx)) {
    if (BUILTINS.includes(name)) ctx[name] = wrapBuiltin(name, ctx[name]);
    else if (isMod(name)) ctx[name] = wrapMod(name, ctx[name]);
  }
}
const origCreate = vm.createContext;
vm.createContext = function (ctx, ...rest) {
  ctxRef = ctx;
  // Builtins reassigned later by an op stay counted.
  const out = origCreate.call(this, ctx, ...rest);
  return out;
};
const origRun = vm.runInContext;
vm.runInContext = function (code, ctx, ...rest) {
  const r = origRun.call(this, code, ctx, ...rest);
  wrapAll(ctx);
  return r;
};
function snapshot() {
  const top = {};
  for (const [k, v] of Object.entries(inclusive)) top[k] = v;
  return JSON.parse(JSON.stringify({builtin, functions: fn, inclusive: top}));
}
function reset() { builtin = {}; fn = {}; inclusive = {}; }
// --- perf ops ------------------------------------------------------------
function withDvars(dvars, body) {
  const saved = {getdvar: ctxRef.getdvar, setdvar: ctxRef.setdvar};
  const writes = [];
  ctxRef.getdvar = wrapBuiltin('getdvar', k => (k in dvars ? dvars[k] : ''));
  ctxRef.setdvar = wrapBuiltin('setdvar', (k, v) => { dvars[k] = v; writes.push(k); });
  try { return body(writes); } finally { Object.assign(ctxRef, saved); }
}
function hudPlayer(buttons) {
  const p = {origin: [0, 0, 0], angles: [0, 0, 0], characterindex: 0};
  for (const b of ['usebuttonpressed', 'meleebuttonpressed', 'fragbuttonpressed', 'adsbuttonpressed', 'attackbuttonpressed'])
    p[b] = wrapBuiltin(b, () => (buttons[b] ? 1 : 0));
  p.enableinvulnerability = wrapBuiltin('enableinvulnerability', () => {});
  p.disableinvulnerability = wrapBuiltin('disableinvulnerability', () => {});
  return p;
}
function mockHud() {
  const allocated = [];
  ctxRef.newclienthudelem = wrapBuiltin('newclienthudelem', () => {
    const e = {settext: wrapBuiltin('settext', function (t) { this.text = t; }),
      setshader: wrapBuiltin('setshader', () => {}), destroy: wrapBuiltin('destroy', function () { this.destroyed = 1; })};
    allocated.push(e); return e;
  });
  return allocated;
}
const call = (m, f, ...a) => ctxRef[m + '__' + f](...a);
function entryTick(player, now) {
  // Body of main.gsc::sq_watch_entry, one iteration, in source order.
  call('main', 'sq_gate_release_tick');
  const first = () => call('players', 'sq_first_player');
  if (call('main', 'sq_boundary_prompt_tick', first(), now) === 1) {
    const held = call('main', 'sq_on_round_boundary_begin');
    call('main', 'sq_on_round_boundary_write', held);
  }
  call('hud', 'confirmation_tick', first(), now);
  call('hud', 'status_tick', first(), now);
  call('entry', 'poll');
  call('provider', 'startup_timeout_tick');
  call('provider', 'startup_tick');
  call('latency', 'entry_tick');
}
function perf(input) {
  const dvars = Object.assign({sq_ready: '1', mapname: 'zm_transit', ui_gametype: 'zclassic',
    ui_zm_mapstartlocation: 'transit', t6r_modspath: '/sdcard/x'}, input.dvars || {});
  return withDvars(dvars, writes => {
    const allocated = mockHud();
    const buttons = {};
    const player = hudPlayer(buttons);
    player.sq_panel_open = 0;
    let time = 1000;
    ctxRef.gettime = wrapBuiltin('gettime', () => time);
    ctxRef.getplayers = wrapBuiltin('getplayers', () => [player]);
    ctxRef.isalive = wrapBuiltin('isalive', () => 1);
    ctxRef.level = {sq_error: '', round_number: 5};
    const phases = {};
    const measure = (label, body) => {
      reset();
      const t0 = process.hrtime.bigint();
      const w0 = writes.length;
      const value = body();
      const ms = Number(process.hrtime.bigint() - t0) / 1e6;
      phases[label] = {js_ms: +ms.toFixed(3), setdvar_keys: writes.length - w0, ...snapshot(), value: value === undefined ? null : (typeof value === 'object' ? '[object]' : value)};
      return value;
    };
    measure('arm', () => call('main', 'arm'));
    call('integration', 'refresh_launch');
    if (input.op === 'perf_tick') {
      // Idle tick (no window, no status), then a tick with a live prompt window,
      // then a tick with a live confirmation.
      measure('tick_idle', () => entryTick(player, time));
      ctxRef.level.sq_runtime.save_known = 0;
      measure('prompt_arm', () => call('main', 'sq_boundary_prompt_arm'));
      time += 50;
      measure('tick_prompt_window', () => entryTick(player, time));
      call('main', 'sq_boundary_prompt_disarm');
      ctxRef.level.sq_confirmation = call('panel', 'confirmation', 1, 5, time, 0);
      time += 50;
      measure('tick_confirmation_live', () => entryTick(player, time));
      time += 50;
      measure('tick_confirmation_live_2', () => entryTick(player, time));
      call('hud', 'status', player, 'LOADING...', 'loading', time + 16000);
      time += 50;
      measure('tick_loading_status', () => entryTick(player, time));
      return {phases, hud_allocations: allocated.length};
    }
    if (input.op === 'perf_gate') {
      // Seed the store through the real write path, then the gate's reads.
      for (const s of input.seed || []) call('store', 'write', call('json', 'parse', JSON.stringify(s)), 0);
      measure('refresh_launch', () => call('integration', 'refresh_launch'));
      const key = call('integration', 'slot_key');
      measure('index_scan', () => call('index', 'scan'));
      measure('listing_saves', () => call('listing', 'saves'));
      measure('save_row', () => call('provider', 'save_row', key));
      measure('store_read', () => call('store', 'read', key));
      measure('store_read_restore', () => call('store', 'read_restore', key));
      measure('store_locate', () => call('store', 'locate', key));
      measure('next_order', () => call('store', 'next_order'));
      return {phases, key};
    }
    if (input.op === 'perf_snapshot') {
      const state = call('json', 'parse', JSON.stringify(input.state));
      measure('encode', () => call('json', 'encode', state));
      measure('parse', () => call('json', 'parse', JSON.stringify(input.state)));
      measure('independent_snapshot', () => call('core', 'independent_snapshot', state));
      measure('codec_validate', () => call('codec', 'validate', state));
      measure('schema_fields', () => call('schema', 'fields'));
      return {phases};
    }
    if (input.op === 'perf_primitives') {
      const ascii = Array.from({length: 95}, (_, i) => String.fromCharCode(32 + i)).join('');
      measure('ord_x95_all_printable', () => { for (const c of ascii) call('json', 'ord', c); });
      const text256 = ascii.repeat(3).slice(0, 256);
      measure('hex_256', () => call('bytes', 'hex', text256));
      const hex = call('bytes', 'hex', text256);
      measure('unhex_512', () => call('bytes', 'unhex', hex));
      const json530 = '[7,"' + hex + '"]';
      measure('b64_' + json530.length, () => call('bytes', 'b64', json530));
      const tok = call('bytes', 'b64', json530);
      measure('unb64_' + tok.length, () => call('bytes', 'unb64', tok));
      measure('sha256_256', () => call('bytes', 'sha256', text256));
      return {phases, token_chars: tok.length};
    }
    throw new Error('unknown perf op');
  });
}
const origCreateInterface = readline.createInterface;
readline.createInterface = function (...args) {
  const rl = origCreateInterface.apply(this, args);
  const origOn = rl.on.bind(rl);
  rl.on = (event, handler) => {
    if (event !== 'line') return origOn(event, handler);
    return origOn('line', line => {
      const input = JSON.parse(line);
      if (String(input.op).startsWith('perf_')) {
        try { process.stdout.write(JSON.stringify(perf(input)) + '\n'); }
        catch (e) { console.error(e.stack); process.exit(1); }
        return;
      }
      reset();
      const t0 = process.hrtime.bigint();
      const origWrite = process.stdout.write.bind(process.stdout);
      process.stdout.write = chunk => {
        process.stdout.write = origWrite;
        const out = JSON.parse(chunk);
        out.__perf = {js_ms: +(Number(process.hrtime.bigint() - t0) / 1e6).toFixed(3), ...snapshot()};
        return origWrite(JSON.stringify(out) + '\n');
      };
      handler(line);
    });
  };
  return rl;
};
