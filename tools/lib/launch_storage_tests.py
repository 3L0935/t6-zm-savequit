"""Launch slot isolation using the actual GSC storage and index."""
from gsc_testkit import GSCRunner, state
from savequit_contract import Store, identity_key


class LaunchStorageTests(GSCRunner):
    def test_bus_and_town_are_independent_and_listed(self):
        bus = state('zm_transit')
        town = state('zm_transit', launch={'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'}, round=9)
        saved = self.sequence([{'op': 'write', 'state': bus}, {'op': 'write', 'state': town}])
        self.assertEqual([r['value'] for r in saved['result']], [1, 1])
        rows = self.run_gsc(op='index', keys=saved['keys'])['result']['rows']
        self.assertEqual(len(rows), 2)
        self.assertNotEqual(rows[0]['key'], rows[1]['key'])
        reads = self.sequence([{'op': 'read', 'map': row['key']} for row in rows], saved['keys'])
        self.assertEqual([r['value'] for r in reads['result']], [town, bus])

    def test_missing_identity_and_lifecycle_isolation(self):
        from savequit_contract import launch_key
        bus = state('zm_transit')
        town = state('zm_transit', launch={'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'}, round=9)
        bus_key = launch_key(bus['launch'])
        town_key = launch_key(town['launch'])
        saved = self.sequence([{'op': 'write', 'state': bus}])
        absent = self.sequence([{'op': 'read', 'map': town_key}], saved['keys'])
        self.assertIsNone(absent['result'][0]['value'])
        saved = self.sequence([{'op': 'write', 'state': town}, {'op': 'destroy', 'map': town_key},
                               {'op': 'read', 'map': bus_key}, {'op': 'read', 'map': town_key}], saved['keys'])
        self.assertEqual(saved['result'][2]['value'], bus)
        self.assertIsNone(saved['result'][3]['value'])

    def test_full_pool_evicts_oldest_publication(self):
        from savequit_contract import launch_key
        states = [state('map_' + str(i), timestamp=1000-i) for i in range(17)]
        saved = self.sequence([{'op': 'write', 'state': item} for item in states])
        self.assertTrue(all(row['value'] == 1 for row in saved['result']))
        reads = self.sequence([{'op': 'read', 'map': launch_key(item['launch'])} for item in states], saved['keys'])
        self.assertIsNone(reads['result'][0]['value'])
        self.assertEqual([row['value'] for row in reads['result'][1:]], states[1:])

    def test_identity_key_capacity_boundary_and_exact_lookup(self):
        # 40 ASCII characters plus prefixes and the two other components = 64.
        fits = state('a' * 40)
        too_long = state('a' * 41)
        key = identity_key(fits['launch'])
        self.assertEqual(len(key), 64)
        with self.assertRaisesRegex(ValueError, 'launch identity exceeds slot key capacity'):
            identity_key(too_long['launch'])
        store = Store(); store.write(fits)
        self.assertIsNone(store.locate(fits['map']))
        self.assertIsNotNone(store.locate(key))
        result = self.sequence([{'op': 'write', 'state': fits},
                                {'op': 'write', 'state': too_long}])
        self.assertEqual(result['result'][0]['value'], 1)
        self.assertIsNone(result['result'][1]['value'])
        self.assertIn('launch identity exceeds slot key capacity', result['result'][1]['error'])
        self.assertEqual(self.sequence([{'op': 'write', 'state': too_long}])['writes'], [])
