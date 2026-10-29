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
  }).join('').replace(/\[\[([^\]]+?)\]\]\(/g, '($1)(')
    .replace(/(function \w+\([^)]*\)\s*\{)/g, (s) => {
    const params = s.slice(s.indexOf('(')+1,s.indexOf(')')).split(',').map(x=>x.trim());
    const vars = [...locals].filter(x => !params.includes(x));
    return s + '\nvar ' + vars.join(',') + ';\n';
  });
}
let exits = [], flushes = [];
const ctx = {
  level: {}, spawnstruct: () => ({}),
  isdefined: x => x !== undefined,
  getsubstr: (s,a,b) => s.substring(Math.min(a,s.length),Math.min(b,s.length)),
  int: x => Number(x) | 0, float: x => Math.fround(Number(x)),
  tolower: x => String(x).toLowerCase(),
  exitlevel: () => { exits.push('exitlevel'); },
  cmdexec: cmd => { flushes.push(cmd); },
};
let keys = {}, writes = [];
ctx.getdvar = key => keys[key] || '';
ctx.setdvar = (key, value) => { keys[key] = value; writes.push([key,value]); };
vm.createContext(ctx);
for (const name of Object.keys(modules)) {
  const code = transform(name);
  try { vm.runInContext(code,ctx,{filename:name+'.gsc.js'}); }
  catch(e) { console.error(code); throw e; }
}
function call(module, fn, ...args) { return ctx['_savequit_'+module+'__'+fn](...args); }
function tree(x) { return call('json','parse',JSON.stringify(x)); }
function plain(x) { return x === undefined ? null : JSON.parse(call('json','encode',x)); }
function execute(input) {
  keys = {...(input.keys || {})}; writes = []; exits = []; flushes = []; ctx.level.sq_error = '';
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
    const captured = [], restored = [], panelCalls = [];
    const adapterOf = spec => {
      const a = {};
      if (spec.map) a.map = spec.map;
      if (spec.capture === 'ok') a.capture = phase => { captured.push(phase); return tree(input.state); };
      if (spec.capture === 'fail') a.capture = () => { captured.push('declined'); return undefined; };
      if (spec.restore === 'ok') a.restore = state => { restored.push(plain(state)); return 1; };
      if (spec.restore === 'fail') a.restore = () => 0;
      if (spec.exit === 'ok') a.exit = () => { exits.push('adapter'); return 1; };
      return a;
    };
    call('integration','register_flusher', () => { flushes.push('flush'); return 1; });
    for (const spec of input.adapters || []) call('integration','register_adapter',adapterOf(spec));
    if (input.panel === 'ok') call('integration','register_panel', open => { panelCalls.push(open); return 1; });
    result = [];
    for (const action of input.actions || []) {
      let value;
      if (action === 'install') value = call('integration','install') ? 1 : 0;
      if (action === 'map_start') value = call('integration','map_start');
      if (action === 'round_boundary') value = call('integration','round_boundary');
      if (action === 'final_death') value = call('integration','final_death');
      if (action === 'voluntary_quit') value = call('integration','voluntary_quit');
      if (action === 'panel_open') value = call('integration','panel',1);
      if (action === 'panel_close') value = call('integration','panel',0);
      if (action === 'saves') value = JSON.parse(JSON.stringify(call('integration','saves')));
      result.push(value === undefined ? null : value);
    }
    const status = input.status ? JSON.parse(JSON.stringify(call('integration','status'))) : null;
    return {result, keys, writes, error:ctx.level.sq_error, captured, restored, exits,
            flushes, panel:panelCalls, status, trace:ctx.level.sq_runtime ? ctx.level.sq_runtime.trace : []};
  }
  return {result:result === undefined ? null : result, keys, writes, error:ctx.level.sq_error};
}
const readline = require('readline').createInterface({input:process.stdin});
readline.on('line', line => {
  try { process.stdout.write(JSON.stringify(execute(JSON.parse(line)))+'\n'); }
  catch(e) { console.error(e.stack); process.exit(1); }
});
