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
                  doors=['d'], power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}}, craftables={'c': False})
    result.update(changes)
    return result


def tokens(keys):
    return {k: write_call(k, v)[2] for k, v in keys.items()}


class GSCRunner(unittest.TestCase):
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

class GSCStorageTests(GSCRunner):
    def seams(self, keys, actions, round_number=2, adapters=None, panel=None,
              status=False, value=None, **extra):
        request = dict(op='seams', keys=keys, actions=actions, round=round_number,
                       adapters=adapters or [], panel=panel,
                       state=value or state(), status=status)
        request.update(extra)
        return self.run_gsc(**request)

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
        # One storage write site plus the cross-level intent clear, which is not
        # a save key. One console command site, the PC flush.
        self.assertEqual(sources.count('setdvar('),2)
        self.assertEqual(sources.count('cmdexec('),1)
        runtime = (ROOT/'mod/_savequit_main.gsc').read_text()
        self.assertIn('setdvar( "sq_intent", "" )',runtime)
        self.assertIn('cmdexec( "writeconfig" )',runtime)

    # --- integration seams -------------------------------------------------

    def test_gsc_installer_marker_matches_runtime(self):
        from savequit_contract import install_declarations, READY_KEY, READY_VALUE
        block = install_declarations()
        self.assertEqual(block[READY_KEY], READY_VALUE)
        self.assertTrue(READY_VALUE)
        self.assertNotIn(READY_KEY, declarations())
        source = (ROOT / 'mod/_savequit_integration.gsc').read_text()
        self.assertIn('getdvar( "' + READY_KEY + '" )', source)
        self.assertIn('"' + READY_VALUE + '"', source)

    def test_gsc_json_and_diag_fail_are_never_in_one_script(self):
        """json::fail returns undefined, diag::fail returns 0; both are load-bearing."""
        import re
        sources = {p.stem: p.read_text() for p in sorted((ROOT / 'mod').glob('*.gsc'))}
        includes = {}
        for name, text in sources.items():
            includes[name] = [m.rsplit('\\', 1)[-1].rsplit('/', 1)[-1]
                              for m in re.findall(r'#include\s+(\S+);', text)]
        for name in sources:
            seen, todo = set(), [name]
            while todo:
                current = todo.pop()
                for child in includes.get(current, []):
                    if child not in seen:
                        seen.add(child)
                        todo.append(child)
            self.assertFalse({'_savequit_json', '_savequit_diag'} <= seen,
                             name + ' pulls in both fail() definitions')

    def test_gsc_sources_emit_no_developer_prints(self):
        # Strip comments: the ban is on calls, not on naming the constraint.
        code = ''
        for path in sorted((ROOT / 'mod').glob('*.gsc')):
            for line in path.read_text().splitlines():
                stripped = line.strip()
                if stripped.startswith('#') or stripped.startswith('/*'):
                    continue
                code += line.split('//', 1)[0] + '\n'
        lowered = code.lower()
        for banned in ('println(', 'printline', 'iprintln', 'printf(', 'bbprint('):
            self.assertNotIn(banned, lowered)
        # Storage writes go through the single setdvar in the store; the wiring
        # module owns the one cross-level control dvar (the launch intent) and the
        # one console call (the PC flush). main.gsc only starts the three loops.
        storage = '\n'.join(p.read_text() for p in (ROOT / 'mod').glob('_savequit_*.gsc'))
        self.assertEqual(storage.count('setdvar('), 2)
        wiring = (ROOT / 'mod/_savequit_main.gsc').read_text()
        self.assertEqual(wiring.count('setdvar('), 1)
        self.assertEqual(storage.count('cmdexec('), 1)
        self.assertEqual(wiring.count('cmdexec('), 1)
        self.assertIn('cmdexec( "writeconfig" )', wiring)
        entry = (ROOT / 'mod/main.gsc').read_text()
        self.assertNotIn('setdvar(', entry)
        self.assertNotIn('cmdexec(', entry)
        self.assertEqual(entry.count('level thread '), 3)

    def test_gsc_integration_seams_are_inert_without_installer(self):
        result = self.seams({'mapname': 'zm_test'},
                            ['install', 'map_start', 'round_boundary', 'final_death',
                             'voluntary_quit', 'panel_open'],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}], panel='ok')
        self.assertEqual(result['result'], [1, 0, 0, 0, 0, 1])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])
        # The panel seam stays callable so its provider can say "not installed";
        # it is the provider's job to read available().
        self.assertEqual(result['panel'], [1])
        # The quit seam still leaves the match: it must never trap the player.
        self.assertEqual(result['exits'], ['exitlevel'])

    def test_gsc_integration_seams_are_inert_without_intent(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start', 'round_boundary', 'final_death'],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0, 0, 0])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])

    def test_gsc_integration_unknown_intent_is_inert(self):
        keys = {'sq_ready': '1', 'sq_intent': 'bogus', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start', 'round_boundary'])
        self.assertEqual(result['result'], [0, 0])
        self.assertEqual(result['writes'], [])

    def test_gsc_integration_without_saving_preserves_an_existing_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='new_nosave', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'final_death'])
        self.assertEqual(result['result'], [0, 0, 0])
        self.assertEqual(result['writes'], [])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], keys)
        self.assertEqual(read['result'][0]['value'], state())

    def test_gsc_integration_resume_restore_save_destroy(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'saves', 'final_death'],
                            round_number=24, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)
        self.assertEqual(result['restored'], [state()])
        self.assertEqual(result['result'][2][0]['map'], 'zm_test')
        self.assertEqual(result['result'][2][0]['round'], 23)
        self.assertTrue(result['status']['restored'])
        self.assertEqual(result['result'][3], 1)
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_gsc_integration_resume_without_save_does_not_restore(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start'], adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['restored'], [])
        self.assertEqual(result['writes'], [])
        self.assertIn('no committed save', result['error'])

    def test_gsc_integration_replacing_run_round_one_keeps_old_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='new_replace', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'final_death'], round_number=1,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0, 1])
        self.assertTrue(result['writes'])
        self.assertEqual(result['restored'], [])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], result['keys'])
        self.assertEqual(read['result'][0]['value'], state())

    def test_gsc_integration_replacing_run_promotes_after_round_one(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='new_replace', mapname='zm_test')
        pending = self.seams(keys, ['map_start'], round_number=1, adapters=[{'capture': 'ok'}])
        self.assertEqual(pending['result'], [0])
        fresh = state(round=2, points=500)
        promoted = self.seams(pending['keys'], ['round_boundary'], round_number=2,
                              adapters=[{'capture': 'ok'}], value=fresh)
        self.assertEqual(promoted['result'], [1])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], promoted['keys'])
        self.assertEqual(read['result'][0]['value'], fresh)

    def test_gsc_integration_voluntary_quit_flushes_without_writing(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        result = self.seams(keys, ['voluntary_quit'], round_number=5,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])
        self.assertEqual(result['flushes'], ['flush'])
        self.assertEqual(result['exits'], ['exitlevel'])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], keys)
        self.assertEqual(read['result'][0]['value'], state())

    def test_gsc_integration_panel_provider_receives_state(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['panel_open', 'panel_close'], panel='ok')
        self.assertEqual(result['result'], [1, 1])
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(self.seams(keys, ['panel_open'])['result'], [0])

    # --- wiring (main.gsc / _savequit_main.gsc) -------------------------

    def test_gsc_arm_installs_nothing_without_installer(self):
        result = self.seams({}, ['arm', 'arm'], round_number=1, previous_wait=True)
        self.assertEqual(result['result'], [0, 0])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['previous_calls'], 0)
        self.assertEqual(result['keys'], {})
        self.assertEqual(result['flushes'], [])

    def test_gsc_arm_chains_the_wait_callback_once(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['arm', 'arm', 'map_start_hold', 'flusher'],
                            round_number=5, previous_wait=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)
        self.assertEqual(result['result'][1], 1)     # idempotent, second arming
        self.assertEqual(result['previous_calls'], 1)
        self.assertEqual(result['writes'], [['sq_intent', '']])
        self.assertEqual(result['flushes'], ['writeconfig'])
        self.assertEqual(result['spawned'], 0)

    def test_gsc_port_has_no_console_flush(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test',
                't6r_modspath': '/sdcard/BO2'}
        result = self.seams(keys, ['arm', 'flusher'], round_number=2)
        self.assertEqual(result['result'], [1, 0])
        self.assertEqual(result['flushes'], [])

    # --- match end: stock quit vs game over ------------------------------

    def test_gsc_stock_menu_quit_keeps_the_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['final_death'], round_number=5, host_ended=1)
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['keys'], keys)
        self.assertEqual(result['error'], '')
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], keys)
        self.assertEqual(read['result'][0]['value'], state())
        self.assertIn('voluntary end', ' '.join(result['trace']))

    def test_gsc_game_over_still_destroys_the_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['final_death'], round_number=5)
        self.assertEqual(result['result'], [1])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    # --- intent decided in game (SPEC §3.2) ------------------------------

    def test_gsc_panel_can_set_the_intent_before_the_gate(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, ['install', {'op': 'set_intent', 'value': 'resume'},
                                   'map_start'], round_number=5,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 1])
        self.assertEqual(result['restored'], [state()])

    def test_gsc_intent_after_the_gate_is_refused(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start',
                                   {'op': 'set_intent', 'value': 'new_replace'},
                                   'round_boundary', 'saves'],
                            round_number=1, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0, 0, 0, []])
        self.assertEqual(result['writes'], [])
        self.assertFalse(result['status']['late'])
        self.assertEqual(result['status']['intent'], 'none')
        self.assertFalse(result['status']['intent_decidable'])

    def test_gsc_unknown_intent_value_is_refused(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, [{'op': 'set_intent', 'value': 'bogus'}])
        self.assertEqual(result['result'], [0])
        self.assertIn('unknown value', result['error'])

    # --- map key ---------------------------------------------------------

    def test_gsc_map_key_falls_back_to_level_script(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume'}
        result = self.seams(keys, ['map_start'], round_number=3, status=True,
                            script='ZM_Test')
        self.assertEqual(result['status']['map'], 'zm_test')

    def test_gsc_empty_or_invalid_map_key_leaves_the_level_stock(self):
        for mapname, script in (('', None), ('x;quit', None), ('', 'not a map')):
            with self.subTest(mapname=mapname, script=script):
                keys = {'sq_ready': '1', 'sq_intent': 'resume'}
                if mapname:
                    keys['mapname'] = mapname
                result = self.seams(keys, ['map_start', 'round_boundary'],
                                    round_number=3, script=script,
                                    adapters=[{'capture': 'ok'}])
                self.assertEqual(result['result'], [0, 0])
                self.assertEqual(result['writes'], [])
                self.assertEqual(result['status'] if result['status'] else None,
                                 None)

    def test_gsc_store_with_undefined_identity_is_inert(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start', 'round_boundary'], round_number=3,
                            status=True, undefined_keys=['sq_slot00_id'])
        self.assertEqual(result['result'], [0, 0])
        self.assertFalse(result['status']['available'])
        self.assertEqual(result['writes'], [])

    # --- restore is all or nothing ---------------------------------------

    def test_gsc_restore_refusal_writes_nothing(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        refused = self.seams(keys, ['map_start'], round_number=5,
                             adapters=[{'validate': 'fail', 'restore': 'ok'}])
        self.assertEqual(refused['result'], [0])
        self.assertEqual(refused['restored'], [])
        self.assertIn('validation', refused['error'])
        self.assertEqual(refused['world'], state())

    def test_gsc_late_intent_preserves_active_lifecycle(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, [
            {'op': 'set_intent', 'value': 'resume'}, 'map_start',
            {'op': 'set_intent', 'value': 'new_nosave'}, 'active',
            'round_boundary', 'final_death', 'saves'], round_number=5,
            status=True, adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 0, 1, 1, 1, []])
        self.assertEqual(result['status']['intent'], 'resume')
        self.assertFalse(result['status']['disabled'])
        self.assertFalse(result['status']['late'])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_gsc_restore_rolls_back_world_mutation(self):
        before = state(points=42, round=5)
        result = self.seams({'sq_ready': '1', 'mapname': 'zm_test'},
                            ['apply_restore'], restore_world=before,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'partial'}])
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['world'], before)
        self.assertEqual(result['restored'], [state(), before])
        self.assertIn('apply exploded; rollback succeeded', result['error'])
        self.assertEqual(result['writes'], [])

    def test_gsc_restore_requires_validation_and_snapshot(self):
        for spec, diagnostic in (
                ({'capture': 'ok', 'restore': 'partial'}, 'validation required'),
                ({'validate': 'ok', 'restore': 'partial'}, 'capture required'),
                ({'capture': 'ok', 'pre_restore': 'absent', 'validate': 'ok',
                  'restore': 'partial'}, 'snapshot absent')):
            with self.subTest(spec=spec):
                before = state(points=42)
                result = self.seams({'sq_ready': '1', 'mapname': 'zm_test'},
                                    ['apply_restore'], restore_world=before, adapters=[spec])
                self.assertEqual(result['result'], [0])
                self.assertEqual(result['world'], before)
                self.assertEqual(result['restored'], [])
                self.assertIn(diagnostic, result['error'])

    def test_gsc_failed_rollback_is_terminal_and_disarms_entry(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, [
            {'op': 'entry_arm', 'map': 'zm_test'}, 'entry_poll',
            'apply_restore', 'active', 'round_boundary', 'apply_restore',
            {'op': 'entry_arm', 'map': 'zm_test'}],
            restore_world=state(points=42), status=True, panel='ok',
            players=[{'origin': [0, 0, 0]}], buttons=[1],
            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'rollback_fail'}])
        self.assertEqual(result['result'], [1, 1])
        self.assertTrue(result['suspended'])
        self.assertEqual(result['exits'], ['exitlevel'])
        self.assertTrue(result['status']['restore_failed'])
        self.assertEqual(len(result['restored']), 2)
        self.assertIn('apply exploded; rollback failed: rollback exploded; unrecoverable',
                      ' '.join(result['trace']))
        self.assertFalse(result['status']['entry_armed'])
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(result['writes'], [])

    def test_gsc_successful_rollback_releases_gate_only_with_initial_world(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        before = state(points=42)
        result = self.seams(keys, ['arm', 'map_start_hold'],
                            restore_world=before, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok',
                                       'restore': 'partial'}])
        self.assertEqual(result['world'], before)
        self.assertEqual(result['result'], [1, 0])
        self.assertFalse(result['suspended'])
        self.assertEqual(result['exits'], [])
        self.assertIn('rollback succeeded', result['error'])
        self.assertFalse(result['status']['restored'])

    def test_gsc_failed_rollback_never_releases_map_start_gate(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        before = state(points=42)
        result = self.seams(keys, ['arm', 'map_start_hold', 'round_boundary'],
                            restore_world=before, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok',
                                       'restore': 'rollback_fail', 'exit': 'ok'}])
        self.assertNotEqual(result['world'], before)
        self.assertEqual(result['result'], [1])  # Gate never returned.
        self.assertTrue(result['suspended'])
        self.assertEqual(result['exits'], ['exitlevel'])  # No adapter override.
        self.assertEqual(result['writes'], [['sq_intent', '']])
        self.assertIn('exiting level; round gate held', result['error'])
        self.assertFalse(result['status']['restored'])

    # --- in-world save entry (SPEC §3.3) ----------------------------------

    def test_gsc_entry_is_armed_at_the_boundary_and_debounces_the_press(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'entry_poll',
                                   'entry_poll', 'entry_poll', 'entry_poll'],
                            round_number=5, panel='ok',
                            players=[{'origin': [0, 0, 0]}],
                            buttons=[1, 1, 0, 1],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)      # map_start restores
        self.assertEqual(result['result'][1], 1)      # boundary writes
        self.assertEqual(result['spawned'], 1)
        self.assertEqual(result['result'][2:], [1, 0, 0, 0])
        self.assertEqual(result['panel'], [1])
        self.assertEqual(result['status'] if result['status'] else None, None)

    def test_gsc_entry_does_nothing_without_a_player_or_a_provider(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        no_player = self.seams(keys, ['round_boundary', 'entry_poll'],
                                round_number=2, adapters=[{'capture': 'ok'}])
        self.assertEqual(no_player['result'], [1, 0])
        self.assertEqual(no_player['spawned'], 0)
        no_provider = self.seams(keys, ['round_boundary', 'entry_poll'],
                                 round_number=2, players=[{'origin': [0, 0, 0]}],
                                 buttons=[1], status=True,
                                 adapters=[{'capture': 'ok'}])
        self.assertEqual(no_provider['result'], [1, 0])
        self.assertEqual(no_provider['spawned'], 1)
        self.assertEqual(no_provider['panel'], [])
        self.assertEqual(no_provider['status']['entry_open'], 0)

    def test_gsc_entry_confirm_requires_release_before_reopening(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'entry_poll', 'entry_confirm',
                                  'entry_poll', 'entry_poll', 'entry_poll'],
                            panel='ok', players=[{'origin': [0, 0, 0]}],
                            buttons=[1, 1, 0, 1], adapters=[{'capture': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 1, 0, 0, 1])
        self.assertEqual(result['panel'], [1, 0, 1])

    def test_gsc_entry_rearm_closes_provider(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'entry_poll',
                                  {'op': 'entry_arm', 'map': 'zm_test'}],
                            panel='ok', players=[{'origin': [0, 0, 0]}],
                            buttons=[1], adapters=[{'capture': 'ok'}], status=True)
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(result['status']['entry_open'], 0)

    def test_gsc_entry_confirm_keeps_the_save_and_stays_in_game(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'entry_confirm'],
                            round_number=6, panel='ok',
                            players=[{'origin': [0, 0, 0]}],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}],
                            status=True)
        self.assertEqual(result['result'][-1], 1)
        self.assertEqual(result['flushes'], ['flush', 'flush'])
        self.assertEqual(result['exits'], [])
        self.assertEqual(result['panel'], [0])
        self.assertFalse(result['status']['entry_open'])
        read = self.sequence([{'op': 'read', 'map': 'zm_test'}], result['keys'])
        self.assertEqual(read['result'][0]['value']['map'], 'zm_test')

    def test_gsc_status_exposes_the_trace_and_the_intent_window(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['install', 'map_start'], round_number=2,
                            status=True)
        self.assertTrue(result['status']['trace'])
        self.assertFalse(result['status']['intent_decidable'])
        self.assertIn('install: pc zm_test none', result['status']['trace'][0])

    def test_gsc_integration_listing_isolates_a_stale_index(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        # The committed marker points at bank 0; index it under bank 1 instead.
        keys['sq_slot00_meta'] = write_call('sq_slot00_meta', json.dumps({
            '1': {'map': 'zm_test', 'round': 23, 'timestamp': 0, 'character': '',
                  'generation': 1}}))[2]
        result = self.seams(keys, ['saves'])
        self.assertEqual(result['result'], [[]])

    def test_gsc_integration_listing_rejects_wrong_map(self):
        store = Store()
        store.write(state())
        meta = json.loads(store.keys['sq_slot00_meta'])
        meta['0']['map'] = 'zm_other'
        meta['0']['round'] = 23
        store.keys['sq_slot00_meta'] = dump(meta)
        result = self.seams(dict(tokens(store.keys), sq_ready='1'), ['saves'])
        self.assertEqual(result['result'], [[]])

    def test_gsc_integration_listing_rejects_old_schema(self):
        store = Store()
        store.write(state())
        head = json.loads(store.keys['sq_slot00_gen'])
        head['schema'] = 'old-schema'
        store.keys['sq_slot00_gen'] = dump(head)
        result = self.seams(dict(tokens(store.keys), sq_ready='1'), ['saves'])
        self.assertEqual(result['result'], [[]])

def world():
    """Synthetic TranZit-shaped world. Values are fixtures, not map claims."""
    return {
        'map': 'zm_transit',
        'time': 1234567,
        'player': {
            'characterindex': 2, 'score': 12540, 'kills': 313, 'downs': 2,
            'headshots': 127, 'origin': [-4835.125, -7493.5, -15],
            'angles': [0, 179.875, 0],
            'perks': ['specialty_armorvest', 'specialty_fastreload'],
            'primaries': ['ak74u_zm', 'pnz_zm_up'],
            'ammo': {'ak74u_zm': [17, 123], 'pnz_zm_up': [3, 0]},
            'held': ['riotshield_zm', 'bowie_knife_zm'],
        },
        'level': {
            'round_number': 23,
            'zombie_melee_weapon_list': {'knife_zm': 'knife_zm',
                                         'bowie_knife_zm': 'bowie_knife_zm'},
            'buildables_built': {'turbine': 1, 'shield': 0, 'jetgun_zm': 1},
            'zombie_equipment_list': {'riotshield_zm': 'riotshield_zm',
                                      'equip_turbine_zm': 'equip_turbine_zm'},
            'zombie_weapons_upgraded': {'pnz_zm_up': 'pnz_zm'},
            'flag': {'power_on': 1, 'door_can_close': 0},
            'zombie_move_speed': 1.15,
            'zombie_vars': {'zombie_spawn_delay': 1.26},
        },
        'doors': [
            {'script_flag': 'OnGasDoorGar', 'origin': [-4835, -7493, -15], '_door_open': 1},
            {'script_flag': 'OnGasDoorGar', 'origin': [-5187, -7873, -15], '_door_open': 1},
            {'script_flag': 'OnFarm_enter', 'origin': [7031, -5724, -6], '_door_open': 0},
            {'script_flag': 'OnPriDoorYar2', 'target': 'busstop_doors',
             'origin': [-6851, 5058, -14], '_door_open': 1},
            {'target': 'auto2279', 'origin': [1, 2, 3], '_door_open': 1},
            {'origin': [4, 5, 6], '_door_open': 1},
            {'script_flag': 'NoOrigin', '_door_open': 1},
        ],
    }


def expected_capture():
    result = {key: json.loads(default) for key, source, kind, default in ROWS}
    result.update(
        map='zm_transit', round=23, timestamp=1234567, character='2',
        points=12540, kills=313, downs=2, headshots=127,
        perks=['specialty_armorvest', 'specialty_fastreload'],
        equipment=['riotshield_zm'],
        weapons=[{'id': 'ak74u_zm', 'clip': 17, 'reserve': 123, 'upgrade': 0},
                 {'id': 'pnz_zm_up', 'clip': 3, 'reserve': 0, 'upgrade': 1}],
        melee='bowie_knife_zm',
        origin=[-4835.125, -7493.5, -15], angles=[0, 179.875, 0], zone='',
        doors=['OnGasDoorGar@-483500_-749300_-1500',
               'OnGasDoorGar@-518700_-787300_-1500',
               'OnPriDoorYar2@-685100_505800_-1400',
               'auto2279@100_200_300', 'entity@400_500_600'],
        power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}},
        craftables={'turbine': True, 'jetgun_zm': True},
        wonder_quest={}, spawn_speed=1.15, spawn_delay=1.26)
    return result


def restore_state(**changes):
    result = {key: json.loads(default) for key, source, kind, default in ROWS}
    result.update(
        map='zm_transit', round=10, timestamp=1234567, character='2',
        points=5400, kills=120, downs=1, headshots=30,
        perks=['specialty_armorvest'], equipment=['riotshield_zm'],
        weapons=[{'id': 'ak74u_zm', 'clip': 17, 'reserve': 123, 'upgrade': 1}, None],
        melee='bowie_knife_zm',
        origin=[-4835.125, -7493.5, -15], angles=[0, 179.875, 0], zone='',
        doors=['OnGasDoorGar@-483500_-749300_-1500'],
        debris=['junk@100_100_100'],
        power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'unbuilt'}}, craftables={}, wonder_quest={},
        spawn_speed=1.15, spawn_delay=1.197474)
    result.update(changes)
    return result


def restore_world():
    return {
        'map': 'zm_transit', 'time': 1000,
        'player': {'characterindex': 2, 'score': 0, 'kills': 0, 'downs': 0,
                   'headshots': 0, 'origin': [0, 0, 0], 'angles': [0, 0, 0],
                   'perks': [], 'primaries': [], 'ammo': {}, 'held': []},
        'level': {'round_number': 1, 'first_round': 1, 'zombie_move_speed': 1,
                  'zombie_melee_weapon_player_init': 'knife_zm',
                  'zombie_vars': {'zombie_spawn_delay': 2}},
        'doors': [
            {'script_flag': 'OnGasDoorGar', 'target': 'g1',
             'origin': [-4835, -7493, -15], '_door_open': 0},
            {'script_flag': 'OnGasDoorGar', 'target': 'g1',
             'origin': [-4836, -7493, -15], '_door_open': 0},
            {'script_flag': 'Untouched', 'target': 'g2',
             'origin': [0, 0, 0], '_door_open': 0},
        ],
        'debris': [{'script_flag': 'junk', 'origin': [1, 1, 1], 'zombie_cost': 750},
                   {'script_flag': 'solid', 'origin': [2, 2, 2], 'zombie_cost': 750}],
    }


class GSCRestoreTests(GSCRunner):
    def restore(self, state=None, world_value=None, **request):
        request.setdefault('state', state if state is not None else restore_state())
        request.setdefault('world', world_value if world_value is not None else restore_world())
        result = self.run_gsc(op='restore', **request)
        return result

    def transaction(self, saved=None, **changes):
        value = restore_world()
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1, 'equip_turbine_zm': 1}
        value['player'].update(primaries=['m1911_zm'], ammo={'m1911_zm': [5, 19]},
                               perks=['specialty_fastreload'])
        value['player']['held'] = ['knife_zm', 'm1911_zm', 'equip_turbine_zm']
        value['player']['current_melee_weapon'] = 'knife_zm'
        value.update(changes)
        desired = restore_state(spawn_delay=1.197)
        if saved: desired.update(saved)
        desired['weapons'][0]['upgrade'] = 0
        return self.run_gsc(op='transaction', world=value, state=desired,
                            keys={'sq_ready': '1', 'sq_intent': 'resume',
                                  'mapname': 'zm_transit'}, publish=True)

    def test_transaction_unknown_craftable_skips(self):
        out = self.transaction(saved={'craftables': {'unknown_buildable': True, 'powerswitch': True}})
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertIn('craftable:unknown_buildable', out['warning'])
        self.assertNotIn('craftable:powerswitch', out['warning'])

    def test_transit_power_three_states_capture_and_conforming_restore(self):
        for state_name, built, on in (('unbuilt', 0, 0), ('built_off', 1, 0),
                                      ('built_on', 1, 1)):
            with self.subTest(state=state_name):
                envelope = {'model': 'transit.switch', 'version': 1,
                            'data': {'state': state_name}}
                live = restore_world()['level']
                live.update(zombie_equipment_list={'riotshield_zm': 1, 'equip_turbine_zm': 1},
                            buildables_built={'powerswitch': built},
                            flag={'power_on': on})
                captured = self.run_gsc(op='capture',
                    world=dict(restore_world(), level=live))
                self.assertEqual(captured['result']['power'], envelope)
                out = self.transaction(saved={'power': envelope}, level=live)
                self.assertEqual(out['steps'][0], ['map_start', 1])
                self.assertEqual(out['after']['power'], envelope)
                self.assertEqual(out['live_power_on'], on)
                self.assertEqual(out['steps'][2][1]['power'], envelope)
                if state_name == 'built_off':
                    self.assertIn('power-built-not-reproduced', out['warning'])
                else:
                    self.assertNotIn('power', out['report']['unsupported'])
                self.assertFalse(out['exits'])

    def test_transit_power_on_refuses_off_without_mutation(self):
        out = self.transaction(saved={'power': {
            'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}}})
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['steps'][0], ['map_start', 0])
        self.assertIn('save with power on: not replayable', out['error'])
        self.assertFalse([c for c in out['calls'] if c[0] in
                          ('takeallweapons', 'door_opened', 'notify', 'setorigin')])
        self.assertFalse(out['exits'])
        self.assertFalse(out['suspended'])

    def test_transit_built_off_loads_without_switching_either_direction(self):
        for on in (0, 1):
            with self.subTest(on=on):
                live = restore_world()['level']
                live.update(zombie_equipment_list={'riotshield_zm': 1, 'equip_turbine_zm': 1},
                            buildables_built={}, flag={'power_on': on})
                out = self.transaction(saved={'power': {
                    'model': 'transit.switch', 'version': 1,
                    'data': {'state': 'built_off'}}}, level=live)
                self.assertEqual(out['steps'][0], ['map_start', 1])
                self.assertIn('power-built-not-reproduced', out['warning'])
                self.assertFalse([c for c in out['calls'] if c[0] == 'adapter_power'])
                self.assertEqual(out['live_power_on'], on)

    def test_transaction_unknown_world_identities_skip(self):
        out = self.transaction(saved={'doors': ['missing@0_0_0'],
                                      'debris': ['missing@0_0_0']})
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertIn('door:missing@0_0_0', out['warning'])
        self.assertIn('debris:missing@0_0_0', out['warning'])
        self.assertFalse(out['exits'])

    def test_transaction_foreign_power_skips_without_guess_and_preserves_payload(self):
        envelope = {'model': 'other.generators', 'version': 3,
                    'data': {'generators': [True, False], 'required': 2}}
        out = self.transaction(saved={'power': envelope})
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertFalse(out['exits'])
        self.assertIn('power', out['report']['unsupported'])
        self.assertIn('power', out['warning'])
        self.assertEqual(out['after']['power'], envelope)
        self.assertEqual(out['steps'][2][1]['power'], envelope)
        self.assertFalse([c for c in out['calls'] if c[0] == 'adapter_power'])

    def test_power_envelope_rejects_malformed_metadata_before_mutation(self):
        for power in ({'model': 'transit.switch', 'data': {}},
                      {'model': 'transit.switch', 'version': 0, 'data': {}},
                      {'model': 'transit.switch', 'version': 1, 'data': []},
                      {'model': 'transit.switch', 'version': 1,
                       'data': {'state': 'maybe_on'}}):
            with self.subTest(power=power):
                out = self.transaction(saved={'power': power})
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['steps'][0], ['map_start', 0])
                self.assertFalse([c for c in out['calls'] if c[0] in
                    ('takeallweapons', 'door_opened', 'notify', 'setorigin')])

    def test_power_capture_refuses_transition(self):
        value = restore_world()
        value['level']['power_event_in_progress'] = 1
        out = self.run_gsc(op='capture', world=value)
        self.assertIsNone(out['result'])
        self.assertTrue(out['error'])

    def test_transaction_already_open_door_succeeds(self):
        doors = restore_world()['doors']
        doors[0]['_door_open'] = 1
        out = self.transaction(doors=doors)
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertFalse(out['exits'])
        self.assertEqual(out['report']['skipped'], [])
        self.assertEqual(out['error'], '')
        self.assertFalse([c for c in out['calls'] if c[0] == 'door_opened'])

    def test_transaction_pre_world_failure_restores_independent_snapshot(self):
        out = self.transaction(fail_position_once=True)
        self.assertFalse(out['suspended'])
        self.assertEqual(out['exits'], [])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['first_round'], 1)
        self.assertFalse([c for c in out['calls'] if c[0] in ('door_opened', 'notify')])
        self.assertIn('rollback succeeded', '\n'.join(out['trace']))

    def test_transaction_world_failure_exits_holds_gate_and_refuses_retry(self):
        out = self.transaction(fail_debris=True)
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertEqual(out['retry'], 0)
        self.assertEqual(out['steps'], [])
        self.assertIn('rollback forbidden', '\n'.join(out['trace']))
        self.assertEqual(sum(c[0] == 'takeallweapons' for c in out['calls']), 1)

    def test_transaction_nominal_reaches_publication_and_readback(self):
        out = self.transaction()
        self.assertFalse(out['suspended'])
        self.assertEqual(out['exits'], [])
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertEqual(out['steps'][1], ['boundary', 1])
        saved = out['steps'][2][1]
        self.assertEqual(saved, out['after'])
        expected = restore_state(timestamp=1000, spawn_delay=1.197)
        expected['weapons'][0]['upgrade'] = 0
        self.assertEqual(saved, expected)
        trace = '\n'.join(out['trace'])
        for tag in ('reversible verified', 'irreversible entered', 'world verified',
                    'map_start: restored', 'boundary: saved round 10'):
            self.assertIn(tag, trace)

    def test_restore_replays_in_order_and_reasserts_score(self):
        result = self.restore()
        self.assertEqual(result['error'], '')
        report = result['result']['report']
        self.assertEqual(report['unsupported'], ['power', 'character'])
        self.assertEqual(report['skipped'], [])
        for entry in ('round', 'scoreboard', 'weapons', 'perks', 'equipment',
                      'doors', 'debris', 'position'):
            self.assertIn(entry, report['restored'])

        calls = result['calls']
        names = [call[0] for call in calls]
        self.assertLess(names.index('takeallweapons'), names.index('giveweapon'))
        # The saved melee weapon removed by takeallweapons is granted again,
        # not replaced by the stock knife.
        self.assertIn(['giveweapon', 'bowie_knife_zm'], calls)
        self.assertNotIn(['giveweapon', 'knife_zm'], calls)
        self.assertLess(names.index('takeallweapons'),
                        min(i for i, call in enumerate(calls)
                            if call == ['giveweapon', 'bowie_knife_zm']))
        self.assertLess(names.index('setweaponammostock'), names.index('give_perk'))
        self.assertLess(names.index('give_perk'), names.index('door_opened'))
        self.assertLess(names.index('door_opened'), names.index('notify'))
        self.assertLess(names.index('setorigin'), names.index('door_opened'))

        # Weapons: the saved slot was re-given with its own ammo.
        self.assertIn(['giveweapon', 'ak74u_zm'], calls)
        self.assertIn(['setweaponammoclip', 'ak74u_zm', 17], calls)
        self.assertIn(['setweaponammostock', 'ak74u_zm', 123], calls)
        self.assertIn(['switchtoweaponimmediate', 'ak74u_zm'], calls)

        # The door group opened once even though two triggers belong to it, and
        # the unrelated closed door was left alone.
        opened = [call for call in calls if call[0] == 'door_opened']
        self.assertEqual(len(opened), 1)
        self.assertEqual(opened[0][1], 'OnGasDoorGar')
        self.assertFalse([call for call in calls if call[0] == 'door_opened'
                          and call[1] == 'Untouched'])

        # Only the saved debris was forced open; the other one stays closed.
        notified = [call for call in calls if call[0] == 'notify']
        self.assertEqual(len(notified), 1)
        self.assertEqual(notified[0][2], 'junk')

        level = result['result']['level']
        self.assertEqual(level['round_number'], 10)
        self.assertEqual(level['first_round'], 0)
        self.assertAlmostEqual(level['zombie_move_speed'], 1.15, places=6)
        self.assertAlmostEqual(level['zombie_vars']['zombie_spawn_delay'], 1.197474, places=6)

        player = result['result']['player']
        self.assertEqual(player['score'], 5400)
        self.assertEqual(player['kills'], 120)
        self.assertEqual(player['downs'], 1)
        self.assertEqual(player['headshots'], 30)
        self.assertEqual(player['origin'], [-4835.125, -7493.5, -15])
        self.assertEqual(player['angles'], [0, 179.875, 0])
        # The world replay charged the debris cost before the final re-assert.
        scores = [call[1] for call in calls if call[0] == 'score']
        self.assertGreater(len(scores), 1)
        self.assertEqual(scores[-1], 5400)
        self.assertLess(scores.index(6150), len(scores) - 1)

    def test_restore_falls_back_to_the_map_melee_when_none_was_saved(self):
        world_value = restore_world()
        world_value['level']['zombie_melee_weapon_player_init'] = 'bowie_knife_zm'
        result = self.restore(state=restore_state(melee=''), world_value=world_value)
        calls = result['calls']
        self.assertIn(['giveweapon', 'bowie_knife_zm'], calls)
        self.assertNotIn(['giveweapon', 'knife_zm'], calls)

    def test_restore_reports_unknown_ids_without_aborting(self):
        state = restore_state(doors=['OnGasDoorGar@-483500_-749300_-1500', 'gone@1_2_3'],
                              debris=['junk@100_100_100', 'gone@4_5_6'])
        result = self.restore(state=state)
        self.assertEqual(result['error'], '')
        self.assertIsNotNone(result['result']['report'])
        self.assertIn('door:gone@1_2_3', result['result']['report']['skipped'])
        self.assertIn('debris:gone@4_5_6', result['result']['report']['skipped'])
        self.assertEqual(result['result']['level']['round_number'], 10)

    def test_restore_clamped_position_is_reported(self):
        world_value = restore_world()
        world_value['player']['clamped'] = 1
        world_value['player']['origin'] = [0, 0, 0]
        result = self.restore(world_value=world_value)
        # The mock keeps the stock origin when the saved spot is refused.
        self.assertIn('position', result['result']['report']['skipped'])

    def test_restore_refuses_plan_and_writes_nothing(self):
        bad = {
            'no round': restore_state(round=0),
            'round too high': restore_state(round=256),
            'negative points': restore_state(points=-1),
            'short origin': restore_state(origin=[1, 2]),
            'non-numeric angle': restore_state(angles=['a', 0, 0]),
            'negative speed': restore_state(spawn_speed=-1),
            'missing spawn delay': {k: v for k, v in restore_state().items()
                                    if k != 'spawn_delay'},
            'bad weapons': restore_state(weapons=[None]),
            'bad perks': restore_state(perks=[1]),
        }
        for label, state in bad.items():
            with self.subTest(label):
                result = self.restore(state=state)
                self.assertIsNone(result['result']['report'], result)
                self.assertTrue(result['error'], result)
                self.assertEqual(result['calls'], [])
                self.assertEqual(result['writes'], [])
                self.assertEqual(result['result']['level']['round_number'], 1)

    def test_restore_routes_map_state_through_an_adapter(self):
        state = restore_state(power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}},
                              craftables={'turbine': True, 'jetgun_zm': True})
        without = self.restore(state=state)
        self.assertEqual(without['result']['report']['unsupported'],
                         ['power', 'craftable:turbine', 'craftable:jetgun_zm', 'character'])
        self.assertFalse([call for call in without['calls']
                          if call[0].startswith('adapter_') or call[0] == 'craftable_known'])

        with_adapter = self.restore(state=state,
                                    adapter={'name': 'fake',
                                             'known': ['turbine', 'jetgun_zm']})
        self.assertEqual(with_adapter['result']['report']['unsupported'], ['character'])
        calls = with_adapter['calls']
        self.assertIn(['adapter_power'], calls)
        self.assertIn(['adapter_craftables', ['turbine', 'jetgun_zm']], calls)
        self.assertEqual([call for call in calls if call[0] == 'craftable_known'],
                         [['craftable_known', 'turbine'],
                          ['craftable_known', 'jetgun_zm']])

    def test_restore_refuses_unknown_craftable_with_an_adapter(self):
        state = restore_state(craftables={'mystery': True})
        result = self.restore(state=state, adapter={'name': 'fake', 'known': ['turbine']})
        self.assertIsNone(result['result']['report'])
        self.assertIn('unknown craftable mystery', result['error'])
        self.assertEqual([call for call in result['calls'] if call[0] != 'craftable_known'], [])

    def test_restore_already_open_door_is_not_toggled_closed(self):
        world_value = restore_world()
        world_value['doors'][0]['_door_open'] = 1
        result = self.restore(world_value=world_value)
        self.assertFalse([call for call in result['calls'] if call[0] == 'door_opened'])
        self.assertTrue(any(entry.startswith('door-already-open:')
                            for entry in result['result']['report']['restored']))

    def test_debris_snapshot_recovers_deleted_triggers(self):
        captured = self.run_gsc(op='capture', world=restore_world(), snapshot=True)
        self.assertEqual(captured['result']['debris'], [])
        # The snapshot is taken at init; an opened debris deletes its trigger
        # afterwards, so capture recovers it from the difference.
        captured = self.run_gsc(op='capture', world=restore_world(), snapshot=True,
                                open_debris=['junk'])
        self.assertEqual(captured['result']['debris'], ['junk@100_100_100'])


class GSCCaptureTests(GSCRunner):
    def capture(self, world_value=None, **request):
        request.setdefault('world', world_value if world_value is not None else world())
        return self.run_gsc(op='capture', **request)

    def test_capture_fills_every_schema_field(self):
        result = self.capture()
        self.assertEqual(result['error'], '')
        self.assertEqual(result['result'], expected_capture())
        self.assertEqual(set(result['result']), {row[0] for row in ROWS})
        self.assertEqual(result['skipped'], 1)

    def test_capture_write_then_read_matches(self):
        captured = self.run_gsc(op='capture_write', world=world())
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result'], {'state': expected_capture(), 'write': 1})
        self.assertTrue(captured['writes'])
        for key, value in captured['writes']:
            self.assertIn(key, declarations())
            decode_token(value)
        read = self.sequence([{'op': 'read', 'map': 'zm_transit'}], captured['keys'])
        self.assertEqual(read['result'][0]['value'], expected_capture())

    def test_capture_skips_duplicate_and_unidentifiable_entities(self):
        value = world()
        value['doors'] = value['doors'][:1] + [
            {'script_flag': 'OnGasDoorGar', 'origin': [-4835, -7493, -15], '_door_open': 1},
            {'script_flag': 'NoOrigin', '_door_open': 1},
            {'script_flag': 'Closed', 'origin': [9, 9, 9], '_door_open': 0},
        ]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['doors'], ['OnGasDoorGar@-483500_-749300_-1500'])
        self.assertEqual(captured['skipped'], 2)

    def test_capture_aborts_on_required_field_errors(self):
        cases = {
            'no map': lambda w: w.update(map=''),
            'bad map': lambda w: w.update(map='zm transit'),
            'no round': lambda w: w['level'].pop('round_number'),
            'round zero': lambda w: w['level'].update(round_number=0),
            'no score': lambda w: w['player'].pop('score'),
            'no character': lambda w: w['player'].pop('characterindex'),
            'no origin': lambda w: w['player'].pop('origin'),
            'no angles': lambda w: w['player'].pop('angles'),
            'negative clip': lambda w: w['player']['ammo'].update(ak74u_zm=[-1, 123]),
            'short origin': lambda w: w['player'].update(origin=[1, 2]),
            'no ammo entry': lambda w: w['player']['ammo'].pop('ak74u_zm'),
            'non-array perks': lambda w: w['player'].update(perks=7),
            'non-array primaries': lambda w: w['player'].update(primaries='ak74u_zm'),
            'no spawn speed': lambda w: w['level'].pop('zombie_move_speed'),
            'no spawn delay': lambda w: w['level'].pop('zombie_vars'),
            'negative spawn speed': lambda w: w['level'].update(zombie_move_speed=-1),
        }
        for label, mutate in cases.items():
            with self.subTest(label):
                value = world()
                mutate(value)
                captured = self.run_gsc(op='capture_write', world=value)
                self.assertIsNone(captured['result']['state'], captured)
                self.assertIsNone(captured['result']['write'], captured)
                self.assertTrue(captured['error'], captured)
                self.assertEqual(captured['writes'], [])

    def test_capture_rejects_three_primaries(self):
        value = world()
        value['player']['primaries'] = ['ak74u_zm', 'pnz_zm_up', 'third_zm']
        value['player']['ammo']['third_zm'] = [1, 2]
        captured = self.run_gsc(op='capture_write', world=value)
        self.assertIsNone(captured['result']['state'])
        self.assertIn('more than two primaries', captured['error'])
        self.assertEqual(captured['writes'], [])

    def test_capture_minimal_world(self):
        value = {'map': 'zm_test', 'time': 1,
                 'player': {'characterindex': 0, 'score': 0, 'kills': 0, 'downs': 0,
                            'headshots': 0, 'origin': [0, 0, 0], 'angles': [0, 0, 0],
                            'perks': [], 'primaries': [], 'ammo': {}, 'held': []},
                 'level': {'round_number': 1, 'zombie_move_speed': 1,
                           'zombie_vars': {'zombie_spawn_delay': 2}}}
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        empty = expected_capture()
        empty.update(map='zm_test', round=1, timestamp=1, character='0',
                     points=0, kills=0, downs=0, headshots=0, perks=[], equipment=[],
                     weapons=[None, None], melee='', origin=[0, 0, 0], angles=[0, 0, 0],
                     doors=[], power={}, craftables={}, spawn_speed=1, spawn_delay=2)
        self.assertEqual(captured['result'], empty)
        self.assertEqual(captured['skipped'], 0)

    def test_capture_equipment_in_slot_is_not_duplicated(self):
        value = world()
        value['player']['primaries'] = ['riotshield_zm', 'ak74u_zm']
        value['player']['ammo']['riotshield_zm'] = [0, 0]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['equipment'], [])
        self.assertEqual(captured['result']['weapons'][0]['id'], 'riotshield_zm')

    def test_capture_deduplicates_perks(self):
        value = world()
        value['player']['perks'] = ['specialty_armorvest', 'specialty_armorvest',
                                    'specialty_fastreload']
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['perks'],
                         ['specialty_armorvest', 'specialty_fastreload'])

    def test_capture_skips_unrepresentable_craftable_key(self):
        oversized = 'x' * 129
        value = world()
        value['level']['buildables_built'][oversized] = 1
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['craftables'],
                         {'turbine': True, 'jetgun_zm': True})
        # One unidentifiable door plus the oversized key, skipped individually.
        self.assertEqual(captured['skipped'], 2)

    def test_capture_rejects_out_of_range_decimal(self):
        value = world()
        value['player']['origin'] = [1e39, 0, 0]
        captured = self.run_gsc(op='capture_write', world=value)
        self.assertIsNone(captured['result']['state'])
        self.assertIn('out of range', captured['error'])
        self.assertEqual(captured['writes'], [])

    def test_capture_never_measures_a_vector(self):
        """A vector has no size on the T6 VM: measuring one kills the caller."""
        source = (ROOT / 'mod/_savequit_capture.gsc').read_text()
        for name in ('origin', 'angles', 'value'):
            self.assertNotRegex(source, rf'\b{name}\.size')

    def test_capture_decimal_representation(self):
        value = world()
        value['player']['origin'] = [0.0004, -12345.6789, 12345.6789]
        value['player']['angles'] = [-179.9999, 179.9994, 0.0004]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['origin'], [0, -12345.679, 12345.679])
        self.assertEqual(captured['result']['angles'], [-180, 179.999, 0])
