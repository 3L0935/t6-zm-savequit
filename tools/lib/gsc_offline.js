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
    }
    return t;
  }).join('').replace(/(function \w+\([^)]*\)\s*\{)/g, (s) => {
    const params = s.slice(s.indexOf('(')+1,s.indexOf(')')).split(',').map(x=>x.trim());
    const vars = [...locals].filter(x => !params.includes(x));
    return s + '\nvar ' + vars.join(',') + ';\n';
  });
}
const ctx = {
  level: {}, spawnstruct: () => ({}),
  isdefined: x => x !== undefined,
  getsubstr: (s,a,b) => s.substring(Math.min(a,s.length),Math.min(b,s.length)),
  int: x => Number(x) | 0, float: x => Math.fround(Number(x)),
};
let keys = {}, writes = [], worldDvars = {};
ctx.getdvar = key => key in worldDvars ? worldDvars[key] : (keys[key] || '');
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
  keys = {...(input.keys || {})}; writes = [];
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
  return {result:result === undefined ? null : result, keys, writes,
          error:ctx.level.sq_error,
          skipped:ctx.level.sq_capture_skipped === undefined ? null : ctx.level.sq_capture_skipped};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try { process.stdout.write(JSON.stringify(execute(JSON.parse(line)))+'\n'); }
  catch(e) { console.error(e.stack); process.exit(1); }
});
