"""Restart ordering regressions, executing the actual GSC storage and index."""
import json

from gsc_testkit import GSCRunner, state, tokens
from savequit_contract import SLOTS, Store, decode_token, dump, slot_key



def fixture_key(name):
    from savequit_contract import launch_key
    return launch_key({'asset': name, 'mode': 'zclassic', 'location': 'transit'})


class ClockTests(GSCRunner):
    def rows(self, keys):
        result = self.run_gsc(op='index', keys=keys)
        self.assertFalse(any('_c' in key for key in result['reads']))
        return result['result']['rows']

    def test_two_processes_over_pool_capacity(self):
        # First process has large uptime. Every sequence request creates a new
        # GSC environment; only the archived keys cross the process boundary.
        first = self.sequence([{'op': 'write', 'state': state(f'old_{i}', timestamp=1000000+i)}
                               for i in range(SLOTS)])
        keys = first['keys']
        expected = [f'old_{i}' for i in reversed(range(SLOTS))]
        for i in range(SLOTS * 2):
            name = f'fresh_{i}'
            # New process uptime starts at zero. Also covers equal timestamps.
            result = self.sequence([{'op': 'write', 'state': state(name, timestamp=i // 2)}], keys)
            self.assertEqual(result['result'][0]['value'], 1, result['error'])
            keys = result['keys']
            expected = [name] + expected[:SLOTS-1]
            self.assertEqual([r['map'] for r in self.rows(keys)], expected)
        self.assertEqual(len(self.rows(keys)), SLOTS)

    def test_legacy_payload_and_index_repair_preserve_migration(self):
        store = Store()
        for i in range(SLOTS):
            store.write(state(f'legacy_{i}', timestamp=1000000+i))
            key = slot_key(i, 'gen')
            head = json.loads(store.keys[key]); head.pop('order')
            store.keys[key] = dump(head)
        keys = tokens(store.keys)
        read = self.sequence([{'op': 'read', 'map': fixture_key('legacy_0')}], keys)
        self.assertEqual(read['result'][0]['value'], state('legacy_0', timestamp=1000000))
        for i in range(SLOTS + 2):
            keys = self.sequence([{'op': 'write', 'state': state(f'new_{i}', timestamp=0)}], keys)['keys']
            rows = self.rows(keys)
            self.assertEqual(rows[0]['map'], f'new_{i}')
            if i < SLOTS-1:
                self.assertEqual(rows[-1]['map'], f'legacy_{i+1}')
        self.assertEqual([r['map'] for r in self.rows(keys)],
                         [f'new_{i}' for i in reversed(range(2, SLOTS+2))])
        # Force rebuild from payload and prove it retains marker ordering.
        before = self.rows(keys)
        keys = self.sequence([{'op': 'prune'}], keys)['keys']
        self.assertEqual(self.rows(keys), before)

    def test_pending_clock_and_exhaustion(self):
        store = Store(); store.write(state('old'))
        store.write(state('old', round=1), pending=True)
        result = self.sequence([{'op': 'write', 'state': state('fresh', timestamp=0)}], tokens(store.keys))
        head = json.loads(decode_token(result['keys'][slot_key(1, 'gen')]))
        self.assertEqual(head['order'], 3)
        self.assertEqual([r['map'] for r in self.rows(result['keys'])], ['fresh', 'old'])
        for value in (2147483647, -1, 'bad'):
            head = store.head(fixture_key('old')); head['order'] = value
            store.keys[slot_key(0, 'gen')] = dump(head)
            keys = tokens(store.keys)
            refused = self.sequence([{'op': 'write', 'state': state('fresh')}], keys)
            self.assertIsNone(refused['result'][0]['value'])
            self.assertEqual(refused['writes'], [])
            self.assertEqual(refused['keys'], keys)

    def test_empty_identity_ignores_stale_corrupt_marker(self):
        # Slot 10 is unrelated; slot 1 is the next allocation itself.
        for slot in (10, 1):
            with self.subTest(slot=slot):
                store = Store(); store.write(state('old'))
                store.keys[slot_key(slot, 'gen')] = '{'
                result = self.sequence([{'op': 'write', 'state': state('new', timestamp=0)}],
                                       tokens(store.keys))
                self.assertEqual(result['result'][0]['value'], 1, result['error'])
                self.assertEqual(result['error'], '')
                self.assertEqual([r['map'] for r in self.rows(result['keys'])], ['new', 'old'])
                read = self.sequence([{'op': 'read', 'map': fixture_key('old')},
                                      {'op': 'read', 'map': fixture_key('new')}], result['keys'])
                self.assertEqual([r['value'] for r in read['result']],
                                 [state('old'), state('new', timestamp=0)])

    def test_occupied_corrupt_marker_refuses_until_explicit_repair(self):
        store = Store(); store.write(state('old'))
        store.keys[slot_key(0, 'gen')] = '{'
        keys = tokens(store.keys)
        refused = self.sequence([{'op': 'write', 'state': state('new')}], keys)
        self.assertIsNone(refused['result'][0]['value'])
        self.assertEqual(refused['error'], 'corrupt marker')
        self.assertEqual(refused['writes'], [])
        self.assertEqual(refused['keys'], keys)
        # Explicit existing rebuild buries the unreadable occupied save.
        repaired = self.sequence([{'op': 'prune'}, {'op': 'write', 'state': state('new')}], keys)
        self.assertEqual(repaired['result'][1]['value'], 1, repaired['error'])
        self.assertEqual([r['map'] for r in self.rows(repaired['keys'])], ['new'])
