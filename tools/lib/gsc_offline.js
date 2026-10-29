// Execute the project's restricted GSC subset offline. This is a source-level
// oracle, NOT a T6 VM emulator. Compilation is verified separately by gsc-tool.
const fs = require('fs');
const vm = require('vm');
const path = require('path');
const root = path.resolve(__dirname, '../..');
const modules = {};
// GSC entity-method builtins used by the capture adapter. The translator
// rewrites `player getweaponslistprimaries()` to the JS mock's method form.
const entityBuiltins = new Set(['getweaponslistprimaries', 'getweaponammoclip',
  'getweaponammostock', 'hasweapon', 'getperks']);
const tokenPattern = /"(?:\\.|[^"\\])*"|\/\/[^\n]*|#[^\n]*|[A-Za-z_][A-Za-z_0-9]*(?:\\[A-Za-z_][A-Za-z_0-9]*)*::[A-Za-z_][A-Za-z_0-9]*|[A-Za-z_][A-Za-z_0-9]*|\s+|./gs;
for (const file of fs.readdirSync(path.join(root, 'mod')).filter(x => /^_savequit_.*\.gsc$/.test(x))) {
  const name = file.slice(0, -4);
  const source = fs.readFileSync(path.join(root, 'mod', file), 'utf8');
  const names = [...source.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1]);
  modules[name] = {source, names};
}
function transform(name) {
  const {source, names} = modules[name];
  const imports = [...source.matchAll(/#include scripts\\zm\\(\w+);/g)].map(x => x[1]);
  const tokens = [...source.matchAll(tokenPattern)].map(x => x[0]);
  const significant = tokens.map((s, i) => /^\s+$/.test(s) ? null : i).filter(x => x !== null);
  const prev = {}, next = {};
  significant.forEach((index, j) => { prev[index] = significant[j-1]; next[index] = significant[j+1]; });
  const locals = new Set();
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (/^[A-Za-z_]\w*$/.test(t) && tokens[prev[i]] !== '.' &&
        (tokens[next[i]] === '=' || (tokens[next[i]] === '+' && tokens[next[next[i]]] === '+'))) locals.add(t);
  }
  // A separate JS function scope per GSC function; declarations include all
  // assigned locals from this file (harmless unused names, never global leakage).
  let depth = 0;
  return tokens.map((t, i) => {
    if (t === "{") depth++;
    if (t === "}") depth--;
    if (t.startsWith('//') || t.startsWith('#')) return '';
    if (t.startsWith('"')) return t;
    if (t.includes('::')) return t.replace(/^scripts\\zm\\/, '').replace('::', '__');
    if (t === 'size' && tokens[prev[i]] === '.') return 'length';
    if (entityBuiltins.has(t) && tokens[next[i]] === '(' && tokens[prev[i]] !== '.' &&
        (/^[A-Za-z_]\w*$/.test(tokens[prev[i]] || '') || tokens[prev[i]] === ']' || tokens[prev[i]] === ')'))
      return '.' + t;
    if (tokens[next[i]] === '(' && tokens[prev[i]] !== '.') {
      let owner = names.includes(t) ? name : imports.find(x => modules[x].names.includes(t));
      if (owner) {
        // Function definition occurs at the beginning of a source line.
        if (depth === 0) return 'function ' + owner + '__' + t;
        return owner + '__' + t;
      }
      // GSC method call (`self foo()`, `player usebuttonpressed()`): the receiver
      // is the previous significant token. Keep it a JS method call.
      const notReceiver = new Set(['if', 'else', 'while', 'for', 'return', 'switch',
        'case', 'default', 'wait', 'thread', 'endon', 'break', 'continue', 'in']);
      if (/^[A-Za-z_]\w*$/.test(t) && !notReceiver.has(t) && !notReceiver.has(tokens[prev[i]]) &&
          (/^[A-Za-z_]\w*$/.test(tokens[prev[i]]) || tokens[prev[i]] === ']'))
        return '.' + t;
    }
    return t;
  }).join('').replace(/\[\[([^\]]+?)\]\]\(/g, '($1)(')
    .replace(/(function \w+\([^)]*\)\s*\{)/g, (s) => {
    const params = s.slice(s.indexOf('(')+1,s.indexOf(')')).split(',').map(x=>x.trim());
    const vars = [...locals].filter(x => !params.includes(x));
    return s + '\nvar ' + vars.join(',') + ';\n';
  });
}
let exits = [], flushes = [];
let spawned = [], deleted = 0, buttons = [], players = [], previousCalls = 0;
let undefinedKeys = new Set();
const ctx = {
  level: {}, spawnstruct: () => ({}),
  isdefined: x => x !== undefined,
  getsubstr: (s,a,b) => s.substring(Math.min(a,s.length),Math.min(b,s.length)),
  int: x => Number(x) | 0, float: x => Math.fround(Number(x)),
  tolower: x => String(x).toLowerCase(),
  exitlevel: () => { exits.push('exitlevel'); },
  cmdexec: cmd => { flushes.push(cmd); },
  get_players: () => players,
  distance: (a,b) => Math.hypot(a[0]-b[0], a[1]-b[1], a[2]-b[2]),
  spawn: (name, origin) => {
    const ent = {classname: name, origin, delete: () => { deleted++; }};
    spawned.push(ent);
    return ent;
  },
};
let keys = {}, writes = [], worldDvars = {};
ctx.getdvar = key => undefinedKeys.has(key) ? undefined
  : (key in worldDvars ? worldDvars[key] : (keys[key] || ''));
ctx.setdvar = (key, value) => { keys[key] = value; writes.push([key,value]); };
ctx.getarraykeys = value => Object.keys(value);
ctx.getentarray = () => [];
ctx.gettime = () => 0;
ctx.isarray = value => Array.isArray(value);
vm.createContext(ctx);
for (const name of Object.keys(modules)) {
  const code = transform(name);
  try { vm.runInContext(code,ctx,{filename:name+'.gsc.js'}); }
  catch(e) { console.error(code); throw e; }
}
function call(module, fn, ...args) { return ctx['_savequit_'+module+'__'+fn](...args); }
function tree(x) { return call('json','parse',JSON.stringify(x)); }
function plain(x) { return x === undefined ? null : JSON.parse(call('json','encode',x)); }
// Mock world for the capture adapter: only the engine calls the adapter makes.
function makeWorld(input) {
  const w = input;
  const player = {
    score: w.player.score, kills: w.player.kills, downs: w.player.downs,
    headshots: w.player.headshots, characterindex: w.player.characterindex,
    origin: w.player.origin, angles: w.player.angles,
    getweaponslistprimaries: () => Array.isArray(w.player.primaries) ? w.player.primaries.slice() : w.player.primaries,
    getweaponammoclip: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][0] : undefined,
    getweaponammostock: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][1] : undefined,
    hasweapon: name => (w.player.held || []).includes(name),
    getperks: () => Array.isArray(w.player.perks) ? w.player.perks.slice() : w.player.perks,
  };
  return {level: Object.assign({}, w.level || {}), player,
          doors: (w.doors || []).map(door => Object.assign({}, door)), time: w.time};
}
function execute(input) {
  keys = {...(input.keys || {})}; writes = []; exits = []; flushes = [];
  spawned = []; deleted = 0; previousCalls = 0;
  undefinedKeys = new Set(input.undefined_keys || []);
  buttons = [...(input.buttons || [])];
  players = (input.players || []).map(p => ({
    origin: p.origin,
    usebuttonpressed: () => buttons.length ? buttons.shift() : false,
  }));
  worldDvars = input.world && input.world.map !== undefined ? {mapname: input.world.map} : {};
  const world = input.world ? makeWorld(input.world) : null;
  ctx.level = world ? world.level : {};
  ctx.level.sq_error = '';
  ctx.gettime = () => (world ? world.time : 0);
  ctx.getentarray = name => (world && name === 'zombie_door') ? world.doors : [];
  let result;
  let state;
  if (input.op === 'hash') result = call('bytes','sha256',input.text);
  if (input.op === 'codec') result = call('codec','serialize',tree(input.state));
  if (input.op === 'deserialize') result = plain(call('codec','deserialize',input.payload));
  if (input.op === 'fingerprint') result = call('codec','fingerprint');
  if (input.op === 'capture' || input.op === 'capture_write') {
    if (!world) throw new Error('capture requires a world');
    state = call('capture','capture_state',world.player);
    if (input.op === 'capture') result = plain(state);
    else
    {
      const written = call('capture','capture_and_write',world.player,input.pending ? 1 : 0);
      result = {state: plain(state), write: written === undefined ? null : written};
    }
  }
  if (input.op === 'keyset') {
    result = [];
    for(let i=0;i<call('store','slots');i++)
      for(const suffix of ['id','gen','meta',...Array.from({length:2*call('store','chunks')},(_,j)=>'c'+j)])
        result.push(call('store','key',i,suffix));
  }
  if (input.op === 'sequence') {
    result = [];
    for (const action of input.actions) {
      let value;
      if (action.op === 'write' || action.op === 'plan') value = call('store',action.op,tree(action.state),action.pending ? 1:0);
      if (action.op === 'promote') value = call('store','promote',tree(action.state));
      if (action.op === 'read') value = plain(call('store','read',action.map));
      if (action.op === 'destroy' || action.op === 'discard_pending') value = call('store',action.op,action.map);
      if (action.op === 'rebuild') value = call('store','rebuild');
      if (action.op === 'prune') value = call('store','prune',action.installed);
      result.push({value: value === undefined ? null : value, error:ctx.level.sq_error});
    }
  }
  if (input.op === 'seams') {
    ctx.level = {sq_error: ''};
    if (input.round !== undefined) ctx.level.round_number = input.round;
    if (input.script) ctx.level.script = input.script;
    if (input.host_ended) ctx.level.host_ended_game = 1;
    if (input.previous_wait) ctx.level.initial_round_wait_func = () => { previousCalls++; };
    const captured = [], restored = [], panelCalls = [];
    const adapterOf = spec => {
      const a = {};
      if (spec.map) a.map = spec.map;
      if (spec.validate === 'ok') a.validate = state => { captured.push('validate'); return 1; };
      if (spec.validate === 'fail') a.validate = () => { captured.push('validate-refused'); return 0; };
      if (spec.capture === 'ok') a.capture = phase => { captured.push(phase); return tree(input.state); };
      if (spec.capture === 'fail') a.capture = () => { captured.push('declined'); return undefined; };
      if (spec.restore === 'ok') a.restore = state => { restored.push(plain(state)); return 1; };
      if (spec.restore === 'fail') a.restore = () => 0;
      if (spec.restore === 'partial') a.restore = state => {
        // Models an adapter that writes and then reports failure: the seam must
        // still report a refusal and must not publish anything.
        restored.push('partial'); return 0;
      };
      if (spec.exit === 'ok') a.exit = () => { exits.push('adapter'); return 1; };
      return a;
    };
    call('adapters','register_flusher', () => { flushes.push('flush'); return 1; });
    for (const spec of input.adapters || []) call('adapters','register_adapter',adapterOf(spec));
    if (input.panel === 'ok') call('adapters','register_panel', open => { panelCalls.push(open); return 1; });
    result = [];
    for (const action of input.actions || []) {
      const name = typeof action === 'string' ? action : action.op;
      let value;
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
    const status = input.status ? JSON.parse(JSON.stringify(call('listing','status'))) : null;
    return {result, keys, writes, error:ctx.level.sq_error, captured, restored, exits,
            flushes, panel:panelCalls, status, trace:ctx.level.sq_runtime ? ctx.level.sq_runtime.trace : [],
            spawned:spawned.length, deleted, previous_calls:previousCalls};
  }
  return {result:result === undefined ? null : result, keys, writes,
          error:ctx.level.sq_error,
          skipped:ctx.level.sq_capture_skipped === undefined ? null : ctx.level.sq_capture_skipped};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try { process.stdout.write(JSON.stringify(execute(JSON.parse(line)))+'\n'); }
  catch(e) { console.error(e.stack); process.exit(1); }
});
