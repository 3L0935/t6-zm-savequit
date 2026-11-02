"""Deployed-equipment capture and stock-path replay, executed from mod/*.gsc."""
from gsc_testkit import GSCRunner, ROOT


def item(equipment='equip_turbine_zm', owner='2', zone='', origin=(100, 200, 300),
         angles=(0, 0, 0), parent='world'):
    return dict(equipment=equipment, owner=owner, zone=zone,
                origin=list(origin), angles=list(angles), parent=parent)


class DeployedReplayTests(GSCRunner):
    def replay(self, payload, **changes):
        request = dict(op='deployed_replay', payload=payload,
                       registered=['equip_turbine_zm'],
                       zones={'100,200,300': 'zone_a'},
                       zone='zone_a', player_origin=[0, 0, 0], player_angles=[0, 0, 0],
                       character=2, character_text='2')
        request.update(changes)
        return self.run_gsc(**request)

    def test_stock_order_stages_and_restores_the_player_transform(self):
        out = self.replay({'items': [item()]})
        self.assertEqual(out['error'], '', out)
        self.assertTrue(out['result']['planned'])
        self.assertTrue(out['result']['applied'])
        sequence = [call for call in out['calls']
                    if call[0] not in ('player_origin', 'player_angles')]
        self.assertEqual(sequence, [
            ['drop_to_planted', 'equip_turbine_zm'],
            ['staged_origin', [100, 200, 300]],
            ['place', 'equip_turbine_zm'],
            ['owner', 'equip_turbine_zm'],
            ['planted', 'equip_turbine_zm'],
            ['player_notify', 'equipment_placed'],
            ['watch', 'equip_turbine_zm'],
            ['deploy', 'equip_turbine_zm'],
            ['track', 'equip_turbine_zm'],
        ])
        self.assertEqual(out['result']['buildableturbine'], 'equip_turbine_zm')
        self.assertEqual(out['result']['player_origin'], [0, 0, 0])
        self.assertEqual(out['result']['player_angles'], [0, 0, 0])
        self.assertIn('deployed:equip_turbine_zm', out['result']['report']['restored'])
        # The mod never writes the ownership slot itself: the watcher does.
        source = (ROOT / 'mod/_savequit_deployed.gsc').read_text()
        for field in ('buildableturbine', 'owner', 'original_owner', 'name'):
            self.assertNotRegex(source, r'\.' + field + r'\s*=(?!=)')
        self.assertIn('equipment_drop_to_planted', source)

    def test_unknown_equipment_is_named_without_global_failure(self):
        out = self.replay({'items': [item(), item('equip_unknown_zm', origin=(9, 9, 9))]})
        self.assertEqual(out['error'], '', out)
        self.assertTrue(out['result']['applied'])
        self.assertEqual([call[0] for call in out['calls']].count('drop_to_planted'), 1)
        self.assertIn({'key': 'buildable-table:deployed-unsupported',
                       'context': 'equip_unknown_zm'},
                      out['result']['report']['buildables'])

    def test_empty_payload_triggers_nothing(self):
        out = self.replay({'items': []})
        self.assertEqual(out['error'], '', out)
        self.assertTrue(out['result']['planned'])
        self.assertTrue(out['result']['applied'])
        self.assertEqual(out['calls'], [])
        self.assertEqual(out['result']['report']['unsupported'], [])

    def test_quest_progress_is_reported_without_blocking_the_turbine(self):
        out = self.replay({'items': [item()]}, sq_progress={'maxis': {'A_turbine_1': 1}})
        self.assertEqual(out['error'], '', out)
        self.assertTrue(out['result']['applied'])
        self.assertIn({'key': 'buildable-table:quest-unsupported', 'context': 'deployed'},
                      out['result']['report']['buildables'])
        self.assertIn(['deploy', 'equip_turbine_zm'], out['calls'])

    def test_null_payload_is_reported_as_legacy(self):
        out = self.replay(None)
        self.assertTrue(out['result']['planned'])
        self.assertEqual(out['calls'], [])
        self.assertIn({'key': 'buildable-table:deployed-unsupported', 'context': 'legacy'},
                      out['result']['report']['buildables'])
        self.assertIn('Deployed equipment not restored', out['result']['warning'])

    def test_bus_parent_is_refused_before_any_call(self):
        out = self.replay({'items': [item(parent='bus')]})
        self.assertEqual(out['calls'], [])
        self.assertIn({'key': 'buildable-table:deployed-unsupported',
                       'context': 'equip_turbine_zm'},
                      out['result']['report']['buildables'])

    def test_live_turbine_is_refused(self):
        out = self.replay({'items': [item()]}, old_turbine=[5, 5, 5])
        self.assertEqual(out['calls'], [])
        self.assertIn({'key': 'buildable-table:deployed-unsupported', 'context': 'turbine'},
                      out['result']['report']['buildables'])

    def test_zone_and_owner_mismatch_are_refused(self):
        for payload, changes in (({'items': [item(zone='zone_a')]}, {'zone': 'zone_b', 'zones': {}}),
                                 ({'items': [item(owner='9')]}, {})):
            out = self.replay(payload, **changes)
            self.assertEqual(out['calls'], [], out)
            self.assertIn('buildable-table:deployed-unsupported',
                          out['result']['report']['unsupported'])

    def test_missing_watcher_is_terminal_after_the_stock_call(self):
        out = self.replay({'items': [item()]}, no_watcher=True)
        self.assertFalse(out['result']['applied'])
        self.assertIn('buildable-table:replay-failed', out['error'])
        names = [call[0] for call in out['calls']]
        self.assertIn('drop_to_planted', names)
        self.assertNotIn('deploy', names)
        self.assertIn(['player_origin', [0, 0, 0]], out['calls'])

    def test_failed_placement_is_terminal(self):
        out = self.replay({'items': [item()]}, fail_place=True)
        self.assertFalse(out['result']['applied'])
        self.assertIn('buildable-table:replay-failed', out['error'])
        self.assertIn(['player_origin', [0, 0, 0]], out['calls'])


class DeployedCaptureTests(GSCRunner):
    def capture(self, **changes):
        request = dict(op='deployed_capture', registered=['equip_turbine_zm'],
                       deployed=['equip_turbine_zm'], character=2,
                       models=[{'equipname': 'equip_turbine_zm',
                                'origin': [100.25, 200.5, 300], 'angles': [0, 90, 0],
                                'owner': 'player'}],
                       turbine=0, zones={'100.25,200.5,300': 'zone_a'}, zone='zone_a')
        request.update(changes)
        return self.run_gsc(**request)

    def test_capture_records_stable_fields_and_no_entity_reference(self):
        out = self.capture()
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['result']['snapshot'], {'items': [{
            'equipment': 'equip_turbine_zm', 'owner': '2', 'zone': 'zone_a',
            'origin': [100.25, 200.5, 300], 'angles': [0, 90, 0], 'parent': 'world'}]})

    def test_capture_marks_bus_attachment(self):
        out = self.capture(models=[{'equipname': 'equip_turbine_zm',
                                    'origin': [1, 2, 3], 'angles': [0, 0, 0],
                                    'owner': 'player', 'isonbus': 1}], turbine=0)
        self.assertEqual(out['result']['snapshot']['items'][0]['parent'], 'bus')

    def test_capture_uses_the_turbine_slot_even_without_the_deployed_list(self):
        out = self.capture(deployed=[])
        self.assertEqual(out['error'], '', out)
        self.assertEqual([row['equipment'] for row in out['result']['snapshot']['items']],
                         ['equip_turbine_zm'])

    def test_capture_refuses_missing_and_ambiguous_models(self):
        out = self.capture(models=[])
        self.assertIsNone(out['result']['snapshot'])
        self.assertIn('model not found', out['error'])
        out = self.capture(models=[{'equipname': 'equip_turbine_zm', 'origin': [1, 2, 3],
                                    'angles': [0, 0, 0], 'owner': 'player'},
                                   {'equipname': 'equip_turbine_zm', 'origin': [4, 5, 6],
                                    'angles': [0, 0, 0], 'owner': 'player'}], turbine=0)
        self.assertIsNone(out['result']['snapshot'])
        self.assertIn('ambiguous', out['error'])

    def test_capture_of_an_empty_world_is_observed_empty(self):
        out = self.capture(deployed=[], models=[], turbine=None)
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['result']['snapshot'], {'items': []})


class DeployedSchemaTests(GSCRunner):
    def test_deployed_payload_roundtrips_and_rejects_malformed_values(self):
        from savequit_contract import serialize, deserialize
        from gsc_testkit import state
        value = {'items': [item()]}
        saved = state(deployed=value)
        self.assertEqual(deserialize(serialize(saved)), saved)
        self.assertEqual(self.run_gsc(op='codec', state=saved)['result'],
                         serialize(saved).decode())
        for bad in ({}, {'items': {}}, {'items': [item(owner='')]},
                    {'items': [item(parent='map')]}, {'items': [item(origin=[0, 0])]},
                    {'items': [item(), item()]}):
            with self.subTest(bad=bad):
                with self.assertRaises(ValueError):
                    serialize(state(deployed=bad))
                self.assertIsNone(self.run_gsc(op='codec', state=state(deployed=bad))['result'])
