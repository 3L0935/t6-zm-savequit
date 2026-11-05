"""Storage regressions for generic launch identities."""
from gsc_testkit import GSCRunner, state, world
from savequit_contract import launch_key


class GenericIdentityTests(GSCRunner):
    def test_unknown_tuple_capture_write_and_read(self):
        live = world()
        live['map'] = 'zm_custom_test'
        launch = {'asset': live['map'], 'mode': 'zstandard', 'location': 'custom'}
        captured = self.run_gsc(op='capture_write', world=live,
                                launch_dvars={'ui_gametype': launch['mode'],
                                              'ui_zm_mapstartlocation': launch['location']})
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['write'], 1)
        self.assertEqual(captured['result']['state']['launch'], launch)
        read = self.sequence([{'op': 'read', 'map': launch_key(launch)},
                              {'op': 'read', 'map': live['map']}], captured['keys'])
        self.assertEqual(read['result'][0]['value'], captured['result']['state'])
        self.assertIsNone(read['result'][1]['value'])

    def test_unknown_tuple_is_isolated_and_has_no_legacy_alias(self):
        launches = [
            {'asset': 'zm_custom_test', 'mode': 'zstandard', 'location': 'custom'},
            {'asset': 'zm_custom_test', 'mode': 'zstandard', 'location': 'other'},
            {'asset': 'zm_other', 'mode': 'zstandard', 'location': 'custom'},
        ]
        values = [state(v['asset'], launch=v, points=100 + i) for i, v in enumerate(launches)]
        keys = [launch_key(v) for v in launches]
        actions = [{'op': 'write', 'state': v} for v in values]
        actions += [{'op': 'read', 'map': k} for k in keys + ['zm_custom_test']]
        result = self.sequence(actions)['result']
        self.assertEqual([r['value'] for r in result[3:6]], values)
        self.assertIsNone(result[6]['value'])
