"""Differential execution of actual GSC sources against the Python contract.

Node supplies only language/builtin shims. JSON, SHA, framing, validation and
slot algorithms execute from mod/*.gsc; they are not reimplemented in the shim.
"""
import base64
import copy
import hashlib
import json
from pathlib import Path
import subprocess
import unittest
from savequit_contract import (Store, ROWS, SCHEMA, SLOTS, MAX_CHUNKS, declarations,
                               dump, serialize, decode_token, write_call, slot_key)

ROOT = Path(__file__).resolve().parents[2]


def state(map='zm_test', **changes):
    result = {key: json.loads(default) for key, source, kind, default in ROWS}
    result.update(map=map, round=23, timestamp=1793300000, character='test_character',
                  points=12540, perks=['p'], equipment=['e'],
                  weapons=[{'id': 'w', 'clip': 17, 'reserve': 123, 'upgrade': 1}, None],
                  origin=[-123.125, 2048.5, 72], angles=[0, 179.875, 0],
                  doors=['d'], power={'p': True}, craftables={'c': False})
    result.update(changes)
    return result


def tokens(keys):
    return {k: write_call(k, v)[2] for k, v in keys.items()}


class GSCStorageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                    stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                    text=True)

    @classmethod
    def tearDownClass(cls):
        cls.node.stdin.close()
        cls.node.wait(timeout=10)
        cls.node.stdout.close()
        if cls.node.returncode:
            raise AssertionError('GSC offline runner failed')

    def run_gsc(self, **request):
        self.node.stdin.write(json.dumps(request, allow_nan=False) + '\n')
        self.node.stdin.flush()
        line = self.node.stdout.readline()
        self.assertTrue(line, 'offline runner exited')
        return json.loads(line)

    def sequence(self, actions, keys=None):
        result = self.run_gsc(op='sequence', actions=actions, keys=keys or {})
        for key, value in result['writes']:
            self.assertIn(key, declarations())
            self.assertLessEqual(len(value), 1024)
            decode_token(value)
        return result

    def test_gsc_sha_and_schema(self):
        self.assertEqual(self.run_gsc(op='fingerprint')['result'], SCHEMA)
        for text in ('', 'abc', 'x' * 55, 'x' * 56, 'x' * 64, 'x' * 2048):
            self.assertEqual(self.run_gsc(op='hash', text=text)['result'],
                             hashlib.sha256(text.encode()).hexdigest())

    def test_gsc_all_fields_and_null_weapons(self):
        for weapons in ([None, None], [None, state()['weapons'][0]], state()['weapons']):
            value = state(weapons=weapons, character='quote" slash\\ ;',
                          wonder_quest={'z': False, 'a': True})
            self.assertEqual(self.run_gsc(op='codec', state=value)['result'], serialize(value).decode())
            result = self.sequence([{'op': 'write', 'state': value}, {'op': 'read', 'map': value['map']}])
            self.assertEqual(result['result'][-1]['value'], value)
            model = Store(); model.write(value)
            self.assertEqual(result['keys'], tokens(model.keys))
        for key, *_ in ROWS:
            value = state(); del value[key]
            result = self.sequence([{'op': 'write', 'state': value}])
            self.assertIsNone(result['result'][0]['value'])
            self.assertEqual(result['writes'], [])

    def test_gsc_strict_payload_rejection(self):
        envelope = json.loads(serialize(state()))
        bads = ['{', 'null', '[]', '{"version":1,"version":1}', serialize(state()).decode()[:-1]]
        for key, value in [('version', 2), ('schema', 'wrong')]:
            bad = dict(envelope, **{key: value}); bads.append(dump(bad))
        bad = copy.deepcopy(envelope); bad['fields'].reverse(); bads.append(dump(bad))
        bad = copy.deepcopy(envelope); bad['fields'][0] = ['map']; bads.append(dump(bad))
        for bad in bads:
            self.assertIsNone(self.run_gsc(op='deserialize', payload=bad)['result'])
        for key, value in [('round', 0), ('points', True), ('points', 2147483648),
                           ('perks', ['x', 'x']), ('power', {'x': 1}), ('weapons', [{}]),
                           ('origin', [1e39, 0, 0]), ('character', '\n')]:
            result = self.sequence([{'op': 'write', 'state': state(**{key: value})}])
            self.assertIsNone(result['result'][0]['value'])
            self.assertFalse(result['writes'])
        result = self.sequence([{'op': 'write', 'state': state(doors=['x'*120+str(i) for i in range(30)])}])
        self.assertFalse(result['writes'])

    def test_gsc_pending_promotion_discard_tombstone(self):
        model = Store(); keys = {}
        actions = [('write', state(), False), ('write', state(round=1), True),
                   ('discard_pending', None, None), ('write', state(round=1), True),
                   ('promote', state(round=2), None), ('destroy', None, None),
                   ('write', state(round=3), False)]
        for op, value, pending in actions:
            action = dict(op=op, map='zm_test')
            if value: action.update(state=value, pending=pending)
            if op == 'write': model.write(value, pending)
            elif op == 'promote': model.promote(value)
            else: getattr(model, op)('zm_test')
            result = self.sequence([action], keys)
            self.assertIsNotNone(result['result'][0]['value'], result['error'])
            keys = result['keys']
            self.assertEqual(keys, tokens(model.keys))
        # A pending-only new run disappears without publishing a committed head.
        result = self.sequence([{'op':'write','state':state(),'pending':True},
                                {'op':'read','map':'zm_test'},
                                {'op':'discard_pending','map':'zm_test'}])
        self.assertIsNone(result['result'][1]['value'])
        model = Store(); model.write(state(), True); model.discard_pending('zm_test')
        self.assertEqual(result['keys'], tokens(model.keys))

    def test_gsc_publication_and_destruction_cuts(self):
        model = Store(); model.write(state())
        for pending in (False, True):
            new = state(round=24)
            result = self.sequence([{'op':'plan', 'state':new, 'pending':pending}], tokens(model.keys))
            plan = [(x['key'], x['value']) for x in result['result'][0]['value']]
            self.assertEqual(plan, [(k,write_call(k,v)[2]) for k,v in model.plan(new,pending)])
            for cut in range(len(plan)+1):
                keys = tokens(model.keys); keys.update(plan[:cut])
                read = self.sequence([{'op':'read','map':'zm_test'}], keys)
                self.assertEqual(read['result'][0]['value'], new if cut == len(plan) and not pending else state())
        destroyed = self.sequence([{'op':'destroy','map':'zm_test'}],tokens(model.keys))
        for cut in range(len(destroyed['writes'])+1):
            keys = tokens(model.keys); keys.update(destroyed['writes'][:cut])
            read = self.sequence([{'op':'read','map':'zm_test'}],keys)
            self.assertEqual(read['result'][0]['value'], None if cut else state())
        # Reuse after an interrupted burial must not leak a slot.
        keys = tokens(model.keys); keys.update(destroyed['writes'][:1])
        result = self.sequence([{'op':'write','state':state('replacement')}], keys)
        self.assertEqual(decode_token(result['keys'][slot_key(0,'id')]), 'replacement')

    def test_gsc_marker_chunk_digest_and_transport_corruption(self):
        model = Store(); model.write(state())
        for field, value in [('version', 2), ('schema','bad'), ('generation',0),
                             ('generation',True), ('bank',2), ('count',9), ('digest','bad')]:
            keys = dict(model.keys); h = json.loads(keys[slot_key(0,'gen')]); h[field] = value
            keys[slot_key(0,'gen')] = dump(h)
            self.assertIsNone(self.sequence([{'op':'read','map':'zm_test'}],tokens(keys))['result'][0]['value'])
        for value in ('', '[0,"00"]', '[1,"xx"]', '[1,"20"]'):
            keys = dict(model.keys); keys[slot_key(0,'c0')] = value
            self.assertIsNone(self.sequence([{'op':'read','map':'zm_test'}],tokens(keys))['result'][0]['value'])
        for token in ('!', 'a', 'A'*1025, 'Zh'):
            keys = tokens(model.keys); keys[slot_key(0,'gen')] = token
            self.assertIsNone(self.sequence([{'op':'read','map':'zm_test'}], keys)['result'][0]['value'])

    def test_gsc_full_pool_repair_oldest_and_prune(self):
        model = Store()
        for i in range(SLOTS): model.write(state('m_'+str(i),timestamp=i))
        for unreadable in (False, True):
            m = copy.deepcopy(model); m.keys[slot_key(1,'meta')] = '{'
            if unreadable: m.keys[slot_key(1,'c0')] = ''
            keys = tokens(m.keys)
            result = self.sequence([{'op':'write','state':state('extra',timestamp=100)}],keys)
            m.write(state('extra',timestamp=100))
            self.assertEqual(result['keys'],tokens(m.keys))
            result = self.sequence([{'op':'prune','installed':['extra']}],result['keys'])
            m.prune(installed={'extra'})
            self.assertEqual(result['keys'], tokens(m.keys))

    def test_gsc_numeric_edges_and_generation_exhaustion(self):
        for value in (3.4028235e38, -3.4028235e38, 1e-40, -0.0):
            value_state = state(origin=[value, 0, 0])
            # Node JSON.stringify erases negative zero; feed the Python wire
            # directly to test the lossless GSC number representation.
            payload = serialize(value_state).decode()
            result = self.run_gsc(op='deserialize', payload=payload)
            self.assertEqual(result['result'], value_state)
        for value in (3.40282351e38, -3.40282351e38):
            result = self.sequence([{'op':'write','state':state(origin=[value,0,0])}])
            self.assertFalse(result['writes'])
        model = Store(); model.write(state())
        h = model.head('zm_test'); h['generation'] = 2147483647
        model.keys[slot_key(0,'gen')] = dump(h)
        original = tokens(model.keys)
        result = self.sequence([{'op':'write','state':state(round=24)}],original)
        self.assertFalse(result['writes'])
        self.assertEqual(result['keys'], original)

    def test_gsc_pending_only_full_pool_and_repeated_pending(self):
        model = Store()
        actions = []
        for i in range(SLOTS):
            value = state('p_'+str(i)); model.write(value,True)
            actions.append({'op':'write','state':value,'pending':True})
        result = self.sequence(actions)
        self.assertEqual(result['keys'],tokens(model.keys))
        failed = self.sequence([{'op':'write','state':state('extra')}],result['keys'])
        self.assertIsNone(failed['result'][0]['value'])
        self.assertEqual(failed['keys'],result['keys'])
        model = Store(); model.write(state()); model.write(state(round=1),True)
        new = state(round=1,points=500)
        result = self.sequence([{'op':'plan','state':new,'pending':True}],tokens(model.keys))
        plan = [(x['key'],x['value']) for x in result['result'][0]['value']]
        for cut in range(len(plan)+1):
            keys = tokens(model.keys); keys.update(plan[:cut])
            result = self.sequence([{'op':'read','map':'zm_test'}],keys)
            self.assertEqual(result['result'][0]['value'],state())

    def test_gsc_key_pool_matches_installer_and_only_setdvar(self):
        self.assertEqual(set(self.run_gsc(op='keyset')['result']),set(declarations()))
        actions = []
        for i in range(SLOTS+3):
            actions += [{'op':'write','state':state('custom_'+str(i))},
                        {'op':'destroy','map':'custom_'+str(i)}]
        result = self.sequence(actions)
        self.assertEqual(len(result['keys']),3+2*MAX_CHUNKS)
        sources = '\n'.join(p.read_text() for p in (ROOT/'mod').glob('_savequit_*.gsc'))
        self.assertNotIn('println(',sources.lower())
        self.assertNotIn('cmdexec(',sources.lower())
        self.assertEqual(sources.count('setdvar('),1)
