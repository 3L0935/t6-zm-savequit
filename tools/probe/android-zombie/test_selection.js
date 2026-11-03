// Execute the selector and deletion functions extracted from the actual probe.
const fs = require('fs');
const vm = require('vm');
const assert = require('assert');
const source = fs.readFileSync(__dirname + '/zzz_sq_zombie.gsc', 'utf8');
function extract(name) {
  const start = source.indexOf('\n' + name + '(') + 1;
  assert(start >= 0);
  const body = source.indexOf('{', start);
  let depth = 1, end = body + 1;
  while (depth && end < source.length) {
    if (source[end] === '{') depth++;
    if (source[end] === '}') depth--;
    end++;
  }
  assert.strictEqual(depth, 0);
  return 'function ' + source.slice(start, end)
    .replace(/\.size\b/g, '.length')
    .replace(/ents\[i\] delete\(\)/g, 'remove(ents[i])');
}
const context = { isdefined: x => x !== undefined && x !== null && !x.deleted,
  remove: x => { x.deleted = true; } };
vm.createContext(context);
vm.runInContext(extract('sq_zombie_alternate') + '\n' + extract('sq_zombie_delete'), context);
const sleeper = {classname: 'observed_sleeper'}, other = {classname: 'other'};
const select = () => context.sq_zombie_alternate([sleeper, other], 'observed_sleeper');
assert.strictEqual(select().length, 1);
assert.strictEqual(context.sq_zombie_delete([]) + context.sq_zombie_delete([]) +
  context.sq_zombie_delete(select()), 1);
assert.strictEqual(select().length, 0);
assert.strictEqual(other.deleted, undefined);
const replacement = {classname: 'observed_sleeper'};
assert.strictEqual(context.sq_zombie_alternate([replacement], 'observed_sleeper').length, 1);
assert.strictEqual(context.sq_zombie_alternate([replacement], 'none').length, 0);
assert.match(source, /alternate = sq_zombie_alternate\(actors, selected\);[\s\S]*?deleted \+= sq_zombie_delete\(alternate\)/);
assert.match(source, /for \(seconds = 1; seconds <= 60; seconds\+\+\)[\s\S]*?alternate = sq_zombie_alternate\(actors, selected\)/);
console.log('Zombie alternate selection and respawn sampling: OK');
