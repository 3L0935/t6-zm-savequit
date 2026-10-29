// Execute the project's restricted GSC subset offline. This is a source-level
// oracle, NOT a T6 VM emulator. Compilation is verified separately by gsc-tool.
const fs = require('fs');
const vm = require('vm');
const path = require('path');
const root = path.resolve(__dirname, '../..');
const modules = {};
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
let keys = {}, writes = [];
ctx.getdvar = key => keys[key] || '';
ctx.setdvar = (key, value) => { keys[key] = value; writes.push([key,value]); };
vm.createContext(ctx);
// Runtime probe sources are executed from their real file, so the state
// machine the game runs is the one under test (no reimplementation).
const probes = {};
for (const file of fs.readdirSync(path.join(root, 'tools/probe/input')).filter(x => /^_sq_input_.*\.gsc$/.test(x))) {
  const name = file.slice(0, -4);
  const source = fs.readFileSync(path.join(root, 'tools/probe/input', file), 'utf8');
  probes[name] = {source, names: [...source.matchAll(/^([a-zA-Z_]\w*)\([^\n]*\)\s*\{/gm)].map(x => x[1])};
}
Object.assign(modules, probes);

for (const name of Object.keys(modules)) {
  const code = transform(name);
  try { vm.runInContext(code,ctx,{filename:name+'.gsc.js'}); }
  catch(e) { console.error(code); throw e; }
}
function call(module, fn, ...args) { return ctx['_savequit_'+module+'__'+fn](...args); }
function probe(fn, ...args) { return ctx['_sq_input_edges__'+fn](...args); }
function tree(x) { return call('json','parse',JSON.stringify(x)); }
function plain(x) { return x === undefined ? null : JSON.parse(call('json','encode',x)); }
function execute(input) {
  keys = {...(input.keys || {})}; writes = []; ctx.level.sq_error = '';
  let result;
  if (input.op === 'hash') result = call('bytes','sha256',input.text);
  if (input.op === 'codec') result = call('codec','serialize',tree(input.state));
  if (input.op === 'deserialize') result = plain(call('codec','deserialize',input.payload));
  if (input.op === 'fingerprint') result = call('codec','fingerprint');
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
      if (action.op === 'destroy' || action.op === 'discard_pending') value = call('store',action.op,action.map);
      if (action.op === 'rebuild') value = call('store','rebuild');
      if (action.op === 'prune') value = call('store','prune',action.installed);
      result.push({value: value === undefined ? null : value, error:ctx.level.sq_error});
    }
  }
  return {result:result === undefined ? null : result, keys, writes, error:ctx.level.sq_error};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try { process.stdout.write(JSON.stringify(execute(JSON.parse(line)))+'\n'); }
  catch(e) { console.error(e.stack); process.exit(1); }
});
