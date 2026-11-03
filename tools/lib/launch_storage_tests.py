"""Launch slot isolation using the actual GSC storage and index."""
from gsc_testkit import GSCRunner, state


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
