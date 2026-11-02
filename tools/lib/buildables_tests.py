"""Execute live-graph, count replay and refusal branches from the GSC sources."""
import re
import unittest
from pathlib import Path

from gsc_testkit import GSCRunner

MODULE = Path(__file__).resolve().parents[2] / 'mod' / '_savequit_buildables_replay.gsc'


class TransitGateSourceTests(unittest.TestCase):
    """Static guard for the only map-scoped route in the replay module.

    The JS harness executes the GSC sources with plain objects, so it cannot
    model `getfunction` identity. These assertions pin the gate instead: the
    route stays map-scoped, keeps equality with the installed hook, keeps the
    refusal fallback and never grows a static TranZit script reference. Runtime
    behaviour is an Android acceptance item, not an offline claim.
    """

    def setUp(self):
        self.source = MODULE.read_text()

    def body(self, name, args='stub'):
        return re.search(r'\n' + name + r'\(' + args + r'\)\s*\{(.*?)\n\}', self.source, re.S).group(1)

    def test_transit_route_is_map_scoped_and_identity_checked(self):
        body = self.body('transit')
        self.assertIn('getdvar("mapname") != "zm_transit"', body)
        self.assertIn('getfunction("maps/mp/zm_transit_buildables", "onuseplantobject_turbine")', body)
        self.assertIn('plant != stub.buildablestruct.onuseplantobject', body)
        self.assertIn('timed != level.buildable_build_custom_func', body)
        self.assertIn('transit_piece', body)

    def test_no_static_tranzit_script_reference(self):
        self.assertNotIn('maps\\mp\\zm_transit', self.source)

    def test_plant_uses_the_map_hook_with_self_and_suppresses_the_quest_voice(self):
        apply = self.body('apply', 'entry, player')
        self.assertIn('stub [[stub.buildablestruct.onuseplantobject]](player)', apply)
        self.assertIn('level.maxis_turbine_vox_played = 1', apply)
        self.assertIn('maps\\mp\\zombies\\_zm_buildables::onuseplantobjectuts(player)', apply)

    def test_generic_route_still_refuses_map_callbacks(self):
        callbacks = self.body('callbacks')
        self.assertIn('transit(stub)', callbacks)
        self.assertIn('isdefined(stub.buildablestruct.onuseplantobject)) return 0', callbacks)


class BuildablesReplayTests(GSCRunner):
    def fixture(self, status='partial', counts=None, **changes):
        request = dict(op='buildables_replay',
            pieces={'a': {'modelname': 'a', 'buildablename': 'bench', 'buildable_slot': 'default'},
                    'b': {'modelname': 'b', 'buildablename': 'bench', 'buildable_slot': 'default'}},
            tables=[{'equipname': 'bench', 'origin': [0, 0, 0], 'pieces': ['a', 'b']}],
            payload={'tables': [{'id': 'bench@0_0_0', 'state': status,
                                 'counts': {'a': 1} if counts is None else counts}], 'carried': []})
        request.update(changes)
        return request

    def test_none_partial_complete_use_stock_path(self):
        for state, counts, builds in [('none', {}, 0), ('partial', {'a': 1}, 1),
                                      ('complete', {'a': 1, 'b': 1}, 2)]:
            out = self.run_gsc(**self.fixture(state, counts))
            self.assertEqual(out['error'], '', out)
            self.assertTrue(out['result']['planned'])
            self.assertEqual(out['result']['tables'][0]['state'], state)
            self.assertEqual([c[0] for c in out['calls']].count('build'), builds)
            sequence = [c[0] for c in out['calls'] if c[0] != 'built_notify']
            self.assertEqual(sequence, ['take', 'place', 'build'] * builds)
            self.assertIn('buildable-table:approximate', out['result']['report']['unsupported'])

    def test_shared_component_excluded_independent_table_replayed(self):
        request = self.fixture()
        request['tables'] += [dict(request['tables'][0], origin=[1, 0, 0]),
                              {'equipname': 'other', 'origin': [2, 0, 0], 'pieces': ['c']}]
        request['pieces']['c'] = {'modelname': 'c', 'buildablename': 'other', 'buildable_slot': 'default'}
        request['payload']['tables'] += [{'id': 'bench@1_0_0', 'state': 'none', 'counts': {}},
                                          {'id': 'other@2_0_0', 'state': 'complete', 'counts': {'c': 1}}]
        out = self.run_gsc(**request)
        self.assertEqual(out['error'], '', out)
        self.assertEqual([c for c in out['calls'] if c[0] == 'build'], [['build', 'other']])
        contexts = [r['context'] for r in out['result']['report']['buildables'] if r['key'] == 'buildable-table:shared-instances']
        self.assertEqual(contexts, ['bench@0_0_0', 'bench@1_0_0'])

    def test_unreachable_and_occupied_slot_make_zero_calls(self):
        request = self.fixture()
        request['pieces']['b']['modelname'] = 'a'
        for value in (request, self.fixture(held={'default': {'modelname': 'held'}})):
            out = self.run_gsc(**value)
            self.assertEqual(out['calls'], [], out)
            self.assertTrue(out['result']['report']['unsupported'])

    def test_carried_unique_last_and_occupied_refused(self):
        request = self.fixture()
        request['payload']['carried'] = [{'slot': 'default', 'buildable': 'bench', 'model': 'b'}]
        out = self.run_gsc(**request)
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['calls'][-1], ['take', 'b'])
        self.assertEqual(out['result']['held'], {'default': 'b'})
        request['held'] = {'default': {'modelname': 'occupied'}}
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertIn('buildable-table:carried-unsupported', out['result']['report']['unsupported'])

    def test_carried_matches_include_excluded_shared_component(self):
        request = self.fixture('none', {})
        request['tables'] += [dict(request['tables'][0], origin=[1, 0, 0]),
                              {'equipname': 'bench', 'origin': [2, 0, 0], 'pieces': ['c']}]
        request['pieces']['c'] = dict(request['pieces']['b'])
        request['payload']['carried'] = [{'slot': 'default', 'buildable': 'bench', 'model': 'b'}]
        out = self.run_gsc(**request)
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['calls'], [], out)
        self.assertEqual(out['result']['held'], {})
        self.assertIn({'key': 'buildable-table:carried-unsupported', 'context': 'default'},
                      out['result']['report']['buildables'])

    def test_carried_single_shared_object_is_still_refused(self):
        request = self.fixture('none', {})
        request['tables'].append(dict(request['tables'][0], origin=[1, 0, 0]))
        request['payload']['carried'] = [{'slot': 'default', 'buildable': 'bench', 'model': 'b'}]
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [], out)
        self.assertIn({'key': 'buildable-table:carried-unsupported', 'context': 'default'},
                      out['result']['report']['buildables'])

    def test_unknown_table_is_named_without_global_failure(self):
        request = self.fixture()
        request['payload']['tables'].append({'id': 'unknown@0_0_0', 'state': 'none', 'counts': {}})
        out = self.run_gsc(**request)
        self.assertTrue(out['result']['planned'])
        self.assertIn({'key': 'buildable-table:missing', 'context': 'unknown@0_0_0'}, out['result']['report']['buildables'])
        self.assertIn(['build', 'bench'], out['calls'])

    def test_power_conflicts_have_zero_mutations(self):
        request = self.fixture(power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}})
        out = self.run_gsc(**request)
        self.assertFalse(out['result']['planned'])
        self.assertIn('power-model-mismatch', out['error'])
        self.assertEqual(out['calls'], [])

    def test_failed_build_readback_is_terminal_error(self):
        out = self.run_gsc(**self.fixture(fail_build=True))
        self.assertIn('buildable-table:replay-failed', out['error'])

    def test_shared_unsaved_neighbour_still_excludes_saved_table(self):
        request = self.fixture()
        request['tables'].append(dict(request['tables'][0], origin=[9, 0, 0]))
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertIn('buildable-table:shared-instances', out['result']['report']['unsupported'])

    def test_incomplete_discovery_and_unknown_callback_exclude_without_calls(self):
        request = self.fixture()
        request['tables'].append({'equipname': 'broken', 'origin': [9, 0, 0], 'pieces': ['missing']})
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertIn('buildable-table:ambiguous', out['result']['report']['unsupported'])
        request = self.fixture()
        request['pieces']['a']['onpickup'] = 'custom_map_callback'
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertIn('buildable-table:callback-unsupported', out['result']['report']['unsupported'])

    def test_power_owned_table_without_envelope_is_global_conflict(self):
        request = self.fixture()
        request['tables'][0]['equipname'] = 'powerswitch'
        for piece in request['pieces'].values(): piece['buildablename'] = 'powerswitch'
        request['payload']['tables'][0]['id'] = 'powerswitch@0_0_0'
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['result']['planned'])
        self.assertIn('power-conflict', out['error'])

    def test_report_deduplicates_context_and_approximation_is_warning(self):
        out = self.run_gsc(**self.fixture(repeat_report=True))
        self.assertEqual(len(out['result']['report']['buildables']), 2)
        self.assertIn('Parts restored by count; ground locations reset', out['result']['warning'])
        self.assertNotIn('not restored', out['result']['warning'])
        row = out['result']['report']['buildables'][0]
        self.assertEqual(row, {'key': 'buildable-table:approximate', 'context': 'bench@0_0_0'})
        self.assertEqual(out['result']['report']['skipped'], [])

    def test_power_before_tables_and_counters_before_gate_release(self):
        # Assert the executed integration call sites, not a separate planner model.
        from gsc_testkit import ROOT
        transit = (ROOT / 'mod/_savequit_transit.gsc').read_text()
        restore = (ROOT / 'mod/_savequit_restore.gsc').read_text()
        body = transit.split('restore(state)', 1)[1].split('// Stock perk_think', 1)[0]
        self.assertLess(body.index('_savequit_transit_power::replay'), body.index('::apply_irreversible'))
        body = restore.split('apply_irreversible(plan, player, adapter)\n{', 1)[1]
        self.assertLess(body.index('restore_debris(plan'), body.index('_savequit_buildables_plan::apply'))
        self.assertLess(body.index('_savequit_buildables_plan::apply'), body.index('restore_solo_counters(plan'))
        self.assertLess(body.index('restore_solo_counters(plan'), body.index('restore_score(plan'))

    def test_shared_power_component_refuses_before_mutation(self):
        request = self.fixture()
        request['tables'].append({'equipname': 'powerswitch', 'origin': [2, 0, 0], 'pieces': ['a']})
        out = self.run_gsc(**request)
        self.assertFalse(out['result']['planned'])
        self.assertEqual(out['calls'], [])
        self.assertIn('power-conflict', out['error'])

    def test_full_duplicate_model_group_does_not_leave_ground_orphans(self):
        request = self.fixture('complete', {'a': 2})
        request['pieces']['b']['modelname'] = 'a'
        out = self.run_gsc(**request)
        self.assertEqual(out['calls'], [])
        self.assertIn('buildable-table:count-unreachable', out['result']['report']['unsupported'])
