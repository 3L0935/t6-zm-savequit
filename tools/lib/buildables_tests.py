"""Execute live-graph, count replay and refusal branches from the GSC sources."""
from gsc_testkit import GSCRunner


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
        body = restore.split('apply_irreversible(plan, player, adapter)\n{', 1)[1].split('// Core world replay', 1)[0]
        # Core world replay (doors/debris) runs through apply_world before the
        # buildable/deployed tables; the body of apply_world owns restore_debris.
        self.assertLess(body.index('apply_world(plan'), body.index('plan.apply_extension_world'))
        self.assertNotIn('_savequit_buildables_plan', body)
        self.assertNotIn('_savequit_deployed', body)
        self.assertIn('plan.apply_extension_world = scripts\\zm\\_savequit_transit::apply_world', transit)
        world_body = restore.split('apply_world(plan, player, report)\n{', 1)[1].split('// --- shared', 1)[0]
        self.assertIn('restore_debris(plan', world_body)
        self.assertLess(body.index('plan.apply_extension_world'), body.index('restore_solo_counters(plan'))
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


class TransitTurbineTests(GSCRunner):
    """Gate and dispatch-unit tests, NOT acceptance of an enabled bench route."""
    def test_live_hook_identity_and_missing_exports(self):
        good = self.run_gsc(op='transit_gate')['result']
        self.assertEqual(good['identities'], 1)
        self.assertEqual(good['preconditions'], 1)
        for hook in ('onuse', 'begin', 'end', 'plant', 'timed', 'done', 'pickup'):
            for missing in (False, True):
                with self.subTest(hook=hook, missing=missing):
                    out = self.run_gsc(op='transit_gate', hook=hook, missing=missing)
                    self.assertEqual(out['result']['identities'], 0, out)
                    self.assertTrue(out['result']['unchanged'], out)
                    self.assertEqual(out['calls'], [])
        for export in ('plant', 'timed', 'done', 'pickup'):
            out = self.run_gsc(op='transit_gate', absent_export=export)
            self.assertEqual(out['result']['identities'], 0, out)
            self.assertTrue(out['result']['unchanged'])

    def test_other_maps_do_not_resolve_transit_exports(self):
        for map in ('zm_prison','zm_tomb','zm_buried','zm_highrise','zm_nuked','zm_custom'):
            out = self.run_gsc(op='transit_gate', map=map)['result']
            self.assertEqual(out['identities'], 0, out)
            self.assertEqual(out['resolutions'], [])
            self.assertTrue(out['unchanged'])

    def test_world_preconditions_are_read_only(self):
        changes = [
            dict(target='stub', field='model', remove=True),
            dict(target='stub', field='build_start_time', value=0),
            dict(target='level', field='turbine_buildable', value={}),
            dict(target='piece', field='part_name', value='wrong'),
            dict(target='piece', field='modelname', value='unknown'),
            dict(target='piece', field='building', value=1),
            dict(target='piece', field='piece_owner', value={}),
            dict(target='piece', field='linked_to_bus', value=1),
            dict(target='trigger', field='link_parent', value={}),
        ]
        for change in changes:
            with self.subTest(change=change):
                out = self.run_gsc(op='transit_gate', change=change)
                self.assertEqual(out['result']['preconditions'], 0, out)
                self.assertTrue(out['result']['unchanged'], out)
                self.assertEqual(out['calls'], [])
        for field in ('onbeginuse','onenduse'):
            out = self.run_gsc(op='transit_gate', change=dict(target='definition',field=field,value='custom'))
            self.assertEqual(out['result']['identities'], 0)

    def test_source_backed_missing_subsets_and_double_finish(self):
        import itertools
        for size in range(4):
            for target in itertools.combinations(range(3), size):
                with self.subTest(target=target):
                    out = self.run_gsc(op='transit_stock', target=target)['result']
                    self.assertEqual(out['built'], [i in target for i in range(3)])
                    self.assertIsNone(out['held'])
                    self.assertEqual(out['complete'], size == 3)
                    self.assertEqual(out['ledger'], int(size == 3))
                    dispatch = [e for e in out['trace'] if e[0] in ('T','H','P','B')]
                    self.assertEqual(dispatch, [e for n,i in enumerate(target)
                        for e in (['T',i],['H',n],['P',i],['B',i])])
                    self.assertEqual(out['trace'].count(['zone_notify','built']), 2 if size == 3 else 0)
                    self.assertEqual(out['trace'].count(['level_notify','turbine_built']), 2 if size == 3 else 0)
                    self.assertEqual(out['trace'].count(['player_notify','bomb_planted']), size)

    def test_source_backed_tag_mutators_exact_order(self):
        for first in (0, 1):
            out = self.run_gsc(op='transit_stock', target=[first])['result']
            tags = [e for e in out['trace'] if e[0] in ('showpart','hidepart')]
            self.assertEqual(tags, [
                ['showpart' if first == 0 else 'hidepart','tag_part_02'],
                ['showpart' if first == 0 else 'hidepart','tag_part_03'],
                ['showpart' if first == 1 else 'hidepart','tag_part_04'],
                ['hidepart','tag_part_01']])

    def test_partial_prefix_not_replayed_and_complete_noop(self):
        for initial in ([0], [0,1], [0,1,2]):
            out = self.run_gsc(op='transit_stock', initial=initial, target=[0,1,2])['result']
            self.assertEqual([e[1] for e in out['trace'] if e[0]=='T'], [i for i in range(3) if i not in initial])
            self.assertEqual(out['built'], [True]*3)
            if len(initial) == 3:
                self.assertEqual(out['trace'], [])

    def test_stock_maxis_branch_is_allowed_without_mod_suppression(self):
        for power in (False, True):
            out = self.run_gsc(op='transit_stock', target=[0,1,2], power_on=power)['result']
            self.assertEqual(out['maxis'], 0 if power else 1)
            self.assertEqual(out['complete'], True)

    def test_runtime_planner_replays_partial_and_complete_bench(self):
        for target in ([0], [0, 1], [0, 1, 2]):
            with self.subTest(target=target):
                out = self.run_gsc(op='transit_runtime', target=target)
                got = out['result']
                self.assertEqual(out['error'], '', out)
                self.assertTrue(got['prepared'] and got['applied'], out)
                self.assertEqual(got['built'], [i in target for i in range(3)])
                self.assertIsNone(got['held'])
                self.assertEqual(got['complete'], len(target) == 3)
                self.assertEqual(got['ledger'], int(len(target) == 3))
                self.assertEqual(got['maxis'], int(len(target) == 3))
                dispatch = [e for e in got['trace'] if e[0] in ('T', 'H', 'P', 'B')]
                self.assertEqual(dispatch, [e for n, i in enumerate(target)
                    for e in (['T', i], ['H', n], ['P', i], ['B', i])])
                self.assertEqual(got['trace'].count(['completion']), int(len(target) == 3))
                self.assertEqual(got['trace'].count(['player_notify', 'bomb_planted']), len(target))

    def test_runtime_partial_prefix_replays_only_the_missing_suffix(self):
        for initial, missing in (([0], [1, 2]), ([0, 1], [2]), ([0, 1, 2], [])):
            with self.subTest(initial=initial):
                out = self.run_gsc(op='transit_runtime', target=[0, 1, 2], initial=initial)
                got = out['result']
                self.assertEqual(out['error'], '', out)
                self.assertTrue(got['applied'], out)
                self.assertEqual([e[1] for e in got['trace'] if e[0] == 'T'], missing)
                self.assertEqual(got['built'], [True, True, True])
                self.assertEqual(got['trace'].count(['completion']), 1 if missing else 0)

    def test_runtime_post_effect_failure_is_terminal(self):
        cases = {
            'pickup': ([0, 1], [False, False, False], [0]),
            'plant': ([0, 1], [False, False, False], [0]),
            'build': ([0, 1], [False, False, False], [0]),
            'sentinel': ([0, 1], [True, False, False], [0]),
            'tag_trace': ([0, 1], [True, False, False], [0]),
            'completion_timeout': ([0, 1, 2], [True, True, True], [0, 1, 2]),
        }
        for inject, (target, built, taken) in cases.items():
            with self.subTest(inject=inject):
                out = self.run_gsc(op='transit_runtime', target=target, inject=inject)
                got = out['result']
                self.assertFalse(got['applied'], out)
                self.assertEqual(out['error'], 'buildable-table:replay-failed', out)
                self.assertEqual(got['built'], built, out)
                # No next model group is started after the failed effect.
                self.assertEqual([e[1] for e in got['trace'] if e[0] == 'T'], taken)
                self.assertEqual(got['trace'].count(['completion']), 0)

    def test_runtime_stale_world_fails_before_any_dispatch(self):
        out = self.run_gsc(op='transit_runtime', target=[0, 1], stale=True)
        self.assertFalse(out['result']['applied'], out)
        self.assertEqual(out['error'], 'buildable-table:replay-failed', out)
        self.assertEqual([e for e in out['result']['trace'] if e[0] in ('T', 'H', 'P', 'B')], [])

    def test_runtime_other_map_keeps_the_named_refusal(self):
        out = self.run_gsc(op='transit_runtime', target=[0], map='zm_prison')
        got = out['result']
        self.assertEqual(out['error'], '', out)
        self.assertEqual([e for e in got['trace'] if e[0] in ('T', 'H', 'P', 'B')], [])
        self.assertEqual(got['built'], [False, False, False])
        self.assertNotIn('buildable-table:approximate', got['report']['unsupported'])
        self.assertIn('buildable-table:callback-unsupported', got['report']['unsupported'])

    def test_forged_equipname_and_custom_prompt_refused(self):
        for change in (dict(target='stub', field='equipname', value='stone_tombstone'),
                       dict(target='stub', field='custom_buildablestub_update_prompt', value='custom')):
            with self.subTest(change=change):
                out = self.run_gsc(op='transit_gate', change=change)
                self.assertEqual(out['result']['identities'], 0, out)
                self.assertEqual(out['result']['resolutions'], [], out)
                self.assertTrue(out['result']['unchanged'], out)
                self.assertEqual(out['calls'], [])
