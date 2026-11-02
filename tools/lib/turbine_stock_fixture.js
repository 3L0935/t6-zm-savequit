// Local, extracted PC x86 bodies supply the oracle. Never ship these bodies.
// Only engine primitives and synchronous thread dispatch are mocked here.
const fs = require('fs');
const path = require('path');
module.exports = function load(root, modules, translate, ctx, vm) {
  const core = path.join(root, 'artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_buildables.gsc');
  const transit = path.join(root, 'artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp');
  const groups = [
    [core, ['player_take_piece','player_destroy_piece','piece_unspawn','piece_destroy',
      'buildable_set_piece_built','buildable_all_built','player_build',
      'player_finish_buildable','buildablestub_finish_build','sndbuildablecompletealias','onuseplantobjectuts']],
    [path.join(transit,'zm_transit_buildables.gsc'), ['onpickup_common','pickupfrombus','onuseplantobject_turbine','check_for_buildable_turbine_vox']],
    [path.join(transit,'zm_transit.gsc'), ['buildable_build_custom_func']],
    [path.join(transit,'zm_transit_sq.gsc'), ['builable_built_custom_func']],
  ];
  let source = '';
  const names = [];
  for (const [file, symbols] of groups) {
    const text = fs.readFileSync(file,'utf8').replace(/\/#.*?#\//gs, '');
    for (const symbol of symbols) {
      const match = new RegExp('^' + symbol + '\\([^\\n]*\\)\\s*\\{','m').exec(text);
      if (!match) throw Error('Missing stock body: ' + file + ':' + symbol);
      let end = match.index + match[0].length, depth = 1;
      for (; depth && end < text.length; end++) {
        if (text[end] === '{') depth++;
        if (text[end] === '}') depth--;
      }
      if (depth) throw Error('Unclosed stock body: ' + symbol);
      source += text.slice(match.index,end) + '\n'; names.push(symbol);
    }
  }
  source = source.replace(/^(\s*)thread\s+(?=maps\\)/gm, '$1');
  source = source.replaceAll('maps\\mp\\zombies\\_zm_unitrigger::unregister_unitrigger', 'maps_mp_zombies__zm_unitrigger__unregister_unitrigger');
  const primitives = ['player_get_buildable_piece','player_set_buildable_piece',
    'set_buildable_clientfield','clear_buildable_clientfield','player_drop_piece_on_death',
    'track_buildable_piece_pickedup','track_buildable_pieces_built','track_buildables_built',
    'do_player_general_vox','richtofensay'];
  // Preserve the receiver for ordinary GSC helper methods as well as pointers.
  const methods = [...names, ...primitives].join('|');
  source = source.replace(new RegExp('([A-Za-z_]\\w*(?:\\.\\w+)*)\\s+(thread\\s+)?(' + methods + ')\\(\\s*([^;\\n]*)\\)', 'g'),
    (_, receiver, thread, fn, args) => `${thread ? '__invoke_thread' : '__invoke'}(${receiver}, bench_stock__${fn}${args.trim() ? ', ' + args : ''})`);
  // Nested getter method syntax is transformed separately by the same rewrite.
  modules.bench_stock = {source, names};
  vm.runInContext(translate('bench_stock'), ctx, {filename:'extracted-bench-stock.gsc.js'});
  return {names, primitives};
};
