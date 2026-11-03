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
