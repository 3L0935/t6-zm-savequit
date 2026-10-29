// Execute the project's restricted GSC subset offline. This is a source-level
// oracle, NOT a T6 VM emulator. Compilation is verified separately by gsc-tool.
//
// Only the modules exercised here are translated; the round-gate integration
// (threads, waits on notifications) is not part of the offline contract.
const fs = require('fs');
const vm = require('vm');
const path = require('path');
const root = path.resolve(__dirname, '../..');
const MODULES = ['json', 'bytes', 'codec', 'schema', 'store', 'capture', 'ids', 'restore'];
const modules = {};
// GSC entity-method builtins. The translator rewrites `player <builtin>()` to
// the JS mock's method form.
const entityBuiltins = new Set(['getweaponslistprimaries', 'getweaponammoclip',
  'getweaponammostock', 'hasweapon', 'getperks', 'takeallweapons', 'giveweapon',
  'setweaponammoclip', 'setweaponammostock', 'switchtoweaponimmediate',
  'setorigin', 'setplayerangles', 'notify']);
const tokenPattern = /"(?:\\.|[^"\\])*"|\/\/[^\n]*|#[^\n]*|\[\[|\]\]|[A-Za-z_][A-Za-z_0-9]*(?:\\[A-Za-z_][A-Za-z_0-9]*)*::[A-Za-z_][A-Za-z_0-9]*|[A-Za-z_][A-Za-z_0-9]*|\s+|./gs;
for (const name of MODULES) {
  const source = fs.readFileSync(path.join(root, 'mod', '_savequit_' + name + '.gsc'), 'utf8');
  const names = [...source.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1]);
  modules[name] = {source, names};
}
function translate(name) {
  const {source, names} = modules[name];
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
  const KEYWORDS = new Set(['return', 'if', 'else', 'while', 'for', 'switch', 'case',
    'default', 'break', 'continue', 'wait', 'thread']);
  const expressionEnd = i => (/^[A-Za-z_]\w*$/.test(tokens[prev[i]] || '') &&
    !KEYWORDS.has(tokens[prev[i]])) || tokens[prev[i]] === ']' || tokens[prev[i]] === ')';
  let depth = 0, waiting = 0;
  return tokens.map((t, i) => {
    if (t === '{') depth++;
    if (t === '}') depth--;
    if (t.startsWith('//') || t.startsWith('#')) return '';
    if (t.startsWith('"')) return t;
    if (t === '[[') return '(';
    if (t === ']]') return ')';
    if (t === 'wait' && prev[i] !== '.' && next[i] !== '(' && !expressionEnd(i)) { waiting++; return 'wait('; }
    if (t === ';' && waiting) { waiting--; return ');'; }
    if (t.includes('::')) {
      const own = t.match(/^scripts\\zm\\_savequit_(\w+)::(\w+)$/);
      const fn = own ? own[1] + '__' + own[2] : sanitize(t);
      return expressionEnd(i) && tokens[next[i]] === '(' ? '.' + fn : fn;
    }
    if (t === 'size' && tokens[prev[i]] === '.') return 'length';
    if (entityBuiltins.has(t) && tokens[next[i]] === '(' && expressionEnd(i))
      return '.' + t;
    if (tokens[next[i]] === '(' && tokens[prev[i]] !== '.') {
      let owner = names.includes(t) ? name : imports.find(x => modules[x].names.includes(t));
      if (owner) {
        return depth === 0 ? 'function ' + owner + '__' + t : owner + '__' + t;
      }
    }
    if (t === '(' && vector.has(i)) return 'vec(';
    return t;
  }).join('').replace(/(function \w+\([^)]*\)\s*\{)/g, (s) => {
    const params = s.slice(s.indexOf('(')+1,s.indexOf(')')).split(',').map(x=>x.trim());
    const vars = [...locals].filter(x => !params.includes(x));
    // Measured on the T6Requiem VM: appending to a plain array argument does
    // not reach the caller. Model that by giving every array parameter a copy,
    // so a builder that mutates its argument fails here too.
    const copies = params.filter(x => x).map(x =>
      `${x} = Array.isArray(${x}) ? ${x}.slice() : ${x};`).join('\n');
    return s + '\nvar ' + vars.join(',') + ';\n' + copies + '\n';
  });
}
let world = null;
const calls = [];
const ctx = {
  level: {}, spawnstruct: () => ({}),
  isdefined: x => x !== undefined,
  getsubstr: (s,a,b) => s.substring(Math.min(a,s.length),Math.min(b,s.length)),
  int: x => Number(x) | 0, float: x => Number(x),
  vec: (x, y, z) => [x, y, z],
  distancesquared: (a, b) => {
    if (!a || !b) return Infinity;
    return (a[0]-b[0])**2 + (a[1]-b[1])**2 + (a[2]-b[2])**2;
  },
  wait: () => {},
};
let keys = {}, writes = [], worldDvars = {};
ctx.getdvar = key => key in worldDvars ? worldDvars[key] : (keys[key] || '');
ctx.setdvar = (key, value) => { keys[key] = value; writes.push([key,value]); };
ctx.getarraykeys = value => Object.keys(value);
ctx.getentarray = () => [];
ctx.gettime = () => 0;
ctx.getplayers = () => world ? world.players : [];
ctx.isarray = value => Array.isArray(value);
vm.createContext(ctx);
for (const name of MODULES) {
  const code = translate(name);
  try { vm.runInContext(code,ctx,{filename:name+'.gsc.js'}); }
  catch(e) { console.error(code); throw e; }
}
function call(module, fn, ...args) { return ctx[module+'__'+fn](...args); }
function tree(x) { return call('json','parse',JSON.stringify(x)); }
function plain(x) { return x === undefined ? null : JSON.parse(call('json','encode',x)); }
// Mock world for the capture adapter: only the engine calls the adapter makes.
function makeWorld(input) {
  const w = input;
  const log = calls;
  const player = {
    kills: w.player.kills, downs: w.player.downs,
    headshots: w.player.headshots, characterindex: w.player.characterindex,
    origin: w.player.origin, angles: w.player.angles,
    getweaponslistprimaries: () => Array.isArray(w.player.primaries) ? w.player.primaries.slice() : w.player.primaries,
    getweaponammoclip: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][0] : undefined,
    getweaponammostock: name => (w.player.ammo && name in w.player.ammo) ? w.player.ammo[name][1] : undefined,
    hasweapon: name => (w.player.held || []).includes(name),
    getperks: () => Array.isArray(w.player.perks) ? w.player.perks.slice() : w.player.perks,
    takeallweapons: () => { log.push(['takeallweapons']); (w.player.held || []).length = 0; },
    giveweapon: (name) => { log.push(['giveweapon', name]); if (!(w.player.held || []).includes(name)) (w.player.held = w.player.held || []).push(name); },
    setweaponammoclip: (name, n) => log.push(['setweaponammoclip', name, n]),
    setweaponammostock: (name, n) => log.push(['setweaponammostock', name, n]),
    switchtoweaponimmediate: (name) => log.push(['switchtoweaponimmediate', name]),
    setorigin: (origin) => { log.push(['setorigin', origin]); if (!w.player.clamped) player.origin = origin; },
    setplayerangles: (angles) => { log.push(['setplayerangles', angles]); player.angles = angles; },
    maps_mp_zombies__zm_perks__give_perk: (perk) => log.push(['give_perk', perk]),
  };
  let scoreValue = w.player.score;
  Object.defineProperty(player, 'score', {
    get: () => scoreValue,
    set: (value) => { scoreValue = value; log.push(['score', value]); },
  });
  const out = {level: Object.assign({}, w.level || {}), players: [player], player,
               time: w.time};
  const entities = (list, kind) => (list || []).map(e => {
    const ent = e;
    ent.maps_mp_zombies__zm_blockers__door_opened = function (cost, quick) {
      log.push(['door_opened', ent.script_flag || ent.target || null, cost, quick]);
      ent._door_open = 1;
    };
    ent.notify = function (event, who, force) {
      log.push(['notify', kind, ent.script_flag || ent.target || null, event, force]);
      if (kind === 'debris') {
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
  return out;
}
function execute(input) {
  keys = {...(input.keys || {})}; writes = []; calls.length = 0;
  worldDvars = input.world && input.world.map !== undefined ? {mapname: input.world.map} : {};
  world = input.world ? makeWorld(input.world) : null;
  ctx.level = world ? world.level : {};
  ctx.level.sq_error = '';
  ctx.gettime = () => (world ? world.time : 0);
  ctx.getentarray = (name) => {
    if (!world) return [];
    if (name === 'zombie_door') return world.doors;
    if (name === 'zombie_debris') return world.debris;
    return [];
  };
  let result;
  let state;
  if (input.op === 'hash') result = call('bytes','sha256',input.text);
  if (input.op === 'codec') result = call('codec','serialize',tree(input.state));
  if (input.op === 'deserialize') result = plain(call('codec','deserialize',input.payload));
  if (input.op === 'fingerprint') result = call('codec','fingerprint');
  if (input.op === 'capture' || input.op === 'capture_write') {
    if (!world) throw new Error('capture requires a world');
    if (input.snapshot) call('capture','snapshot_debris');
    for (const flag of (input.open_debris || [])) {
      const index = world.debris.findIndex(ent => ent.script_flag === flag);
      if (index >= 0) world.debris.splice(index, 1);
    }
    state = call('capture','capture_state',world.player);
    if (input.op === 'capture') result = plain(state);
    else
    {
      const written = call('capture','capture_and_write',world.player,input.pending ? 1 : 0);
      result = {state: plain(state), write: written === undefined ? null : written};
    }
  }
  if (input.op === 'restore') {
    if (!world) throw new Error('restore requires a world');
    const spec = input.adapter;
    const adapter = spec ? {
      name: spec.name,
      restore_power: () => calls.push(['adapter_power']),
      craftable_known: (id) => { calls.push(['craftable_known', id]);
                                 return (spec.known || []).includes(id) ? 1 : 0; },
      restore_craftables: (who, ids) => calls.push(['adapter_craftables', ids.slice()]),
    } : undefined;
    const report = call('restore','restore_state',tree(input.state),world.player,adapter);
    result = {report: report === undefined ? null : JSON.parse(JSON.stringify(report)),
              level: Object.assign({}, ctx.level),
              player: {score: world.player.score, kills: world.player.kills,
                       downs: world.player.downs, headshots: world.player.headshots,
                       origin: world.player.origin, angles: world.player.angles}};
  }
  if (input.op === 'snapshot') {
    if (!world) throw new Error('snapshot requires a world');
    result = call('capture','snapshot_debris');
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
  return {result:result === undefined ? null : result, keys, writes,
          error:ctx.level.sq_error, calls,
          skipped:ctx.level.sq_capture_skipped === undefined ? null : ctx.level.sq_capture_skipped};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try { process.stdout.write(JSON.stringify(execute(JSON.parse(line)))+'\n'); }
  catch(e) { console.error(e.stack); process.exit(1); }
});
