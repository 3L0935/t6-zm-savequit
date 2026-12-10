"""Save bank layout 2: ceiling, engine bounds, named refusal and compatibility.

Design and evidence: research/storage.md (wt/t_8a60606f 4298eac).
Every case runs through the real mod/*.gsc store and the Python contract, and
compares the complete dvar tables when both write.
"""
import base64
import hashlib
import json
import os
import re
import subprocess
import tempfile

from savequit_contract import (BANK_CAPACITY, CAPACITY_ERROR, CHUNK_SIZE, DECLARED_VALUE_CAP,
                               ENGINE_STRING_MAX, ENGINE_VALUE_MAX, LAYOUT, LEGACY_CHUNK_SIZE,
                               MAX_CHUNKS, ROWS, SCHEMA, SLOTS, VERSION, Store, declarations,
                               deserialize, dump, layout1_chunk, serialize, slot_key, write_call)
from gsc_testkit import GSCRunner, ROOT, state, tokens

FIXTURES = ROOT / 'tools/lib/fixtures'
DEVICE_V7 = FIXTURES / 'save-v7-ccube-u-device-2026-11-10.json'
PHONE = FIXTURES / 'phone-saves-layout1-2026-11-11.json'
MOB = FIXTURES / 'save-v8-mob-late-19-doors.json'
VALUE_CAP_ERROR = 'value exceeds declared capacity'


def payload_size(value):
    """Size of the payload serialize() would build, without its capacity check."""
    return len(dump({'version': VERSION, 'schema': SCHEMA,
                     'fields': [[r[0], value[r[0]]] for r in ROWS]}))


def sized_state(size, map='zm_test', **changes):
    """A valid current-registry state whose payload is exactly `size` bytes.

    Filled with unique door ids of at most 120 characters (a door adds its
    length + 3 bytes); the last two doors leave no gap a short id cannot fill.
    """
    value = state(map, **changes)
    doors = list(value['doors'])
    total = payload_size(value)
    index = 0
    while total < size:
        gap = size - total
        length = min(120, gap - 3)
        if 0 < gap - 123 < 7:
            length = gap - 13
        assert length >= 4, (size, gap)
        doors.append(f'{index:03d}' + 'x' * (length - 3))
        index += 1
        total += length + 3
    value['doors'] = doors
    assert payload_size(value) == size, (size, payload_size(value))
    return value


def meta_edge(token):
    """Two saves of one map whose second meta row is `token` characters long.

    The meta row indexes both banks; `character` escapes `"` to two bytes.
    Values found by search on the Python model, re-checked in each test.
    """
    first_map, quotes, plain = {1020: ('zm_xxxxx', 126, 2), 1022: ('zm_xxxxx', 127, 1),
                                1023: ('zm_xxxxx', 128, 0), 1024: ('zm_xxxxxx', 125, 3)}[token]
    first = state(first_map, character='"' * 128)
    second = state(first_map, character='"' * quotes + 'c' * plain, round=24)
    return first, second


def b64_len(text):
    return len(base64.urlsafe_b64encode(text.encode()).decode().rstrip('='))


class BankCase(GSCRunner):
    def bank(self, *actions, **extra):
        return self.run_gsc(op='bank', actions=list(actions), **extra)['result']

    @staticmethod
    def key(value):
        from savequit_contract import state_key
        return state_key(value)

    def two_chunk_save(self):
        value = sized_state(1200)
        model = Store(); model.write(value)
        return value, model

    def read_both(self, model, value):
        gsc = self.sequence([{'op': 'read', 'map': self.key(value)}], tokens(model.keys))['result'][0]
        try:
            python = model.read(self.key(value))
        except ValueError as exc:
            python = str(exc)
        return gsc, python


class BankLayoutTests(BankCase):
    # --- layout and constants ------------------------------------------------

    def test_constants_match_the_report_and_add_no_key(self):
        """Layout 2 of research/storage.md §A.4.2-A.4.3, both sides."""
        constants = self.bank({'op': 'constants'})[0]
        self.assertEqual(constants, {'slots': 16, 'chunks': 8, 'layout': 2, 'slice': 752,
                                     'legacy_slice': 256, 'capacity': 6016, 'value_cap': 1020,
                                     'capacity_error': 'payload exceeds bank capacity (6016 bytes)'})
        self.assertEqual((LAYOUT, CHUNK_SIZE, MAX_CHUNKS, BANK_CAPACITY, LEGACY_CHUNK_SIZE),
                         (2, 752, 8, 6016, 256))
        self.assertEqual(CAPACITY_ERROR, 'payload exceeds bank capacity (6016 bytes)')
        self.assertEqual(BANK_CAPACITY, MAX_CHUNKS * CHUNK_SIZE)
        self.assertEqual((DECLARED_VALUE_CAP, ENGINE_VALUE_MAX, ENGINE_STRING_MAX), (1020, 1023, 8191))
        # Zero new keys: the pool is still the installer's 304 (16 x 19).
        keyset = self.run_gsc(op='keyset')['result']
        self.assertEqual(len(keyset), 304)
        self.assertEqual(set(keyset), set(declarations()))
        # Worst chunk token: generation 2147483647 and a full slice.
        self.assertEqual(b64_len('2147483647:' + 'x' * CHUNK_SIZE), 1018)
        self.assertLessEqual(1018, DECLARED_VALUE_CAP)

    def test_written_marker_names_layout_2_and_keeps_the_schema_version(self):
        value = state()
        out = self.sequence([{'op': 'write', 'state': value},
                             {'op': 'write', 'state': state(round=24), 'pending': True}])
        model = Store(); model.write(value); model.write(state(round=24), True)
        self.assertEqual(out['keys'], tokens(model.keys))
        head = json.loads(model.keys[slot_key(0, 'gen')])
        # The payload revision is unchanged (layout is a store property): a
        # layout-2 save says what it is through its marker, never by passing
        # itself off as another schema version.
        self.assertEqual((head['layout'], head['version'], head['schema']), (2, VERSION, SCHEMA))
        self.assertEqual(head['pending']['layout'], 2)
        payload = json.loads(serialize(value))
        self.assertEqual((payload['version'], payload['schema']), (VERSION, SCHEMA))
        chunk = model.keys[slot_key(0, 'c0')]
        self.assertTrue(chunk.startswith(f'{head["generation"]}:{{"version":{VERSION},'), chunk[:40])

    # --- engine bound 1: 1023 characters per dvar value ---------------------------

    def test_setdvar_shim_models_the_engine_truncation(self):
        """Harness CleanDvarValue: 1022 and 1023 kept, 1024 silently cut to 1023."""
        kept = self.bank(*[{'op': 'setdvar', 'key': 'sq_probe', 'value': 'A' * n}
                           for n in (1020, 1022, 1023, 1024, 4096)])
        self.assertEqual([len(k['kept']) for k in kept], [1020, 1022, 1023, 1023, 1023])
        self.assertEqual(self.bank({'op': 'setdvar', 'key': 'sq_probe', 'value': 'a"b'})[0]['kept'], "a'b")

    def test_value_cap_edges_at_append(self):
        """A token at our cap (1020) is planned; 1022, 1023 and 1024 refuse, unwritten."""
        cases = {765: 1020, 766: 1022, 767: 1023, 768: 1024}
        out = self.bank(*[{'op': 'append', 'value': 'v' * n} for n in cases])
        for (size, token), result in zip(cases.items(), out):
            with self.subTest(token=token):
                if token <= DECLARED_VALUE_CAP:
                    self.assertEqual(result['ok'], 1)
                    self.assertEqual(len(result['rows'][0][1]), token)
                    self.assertEqual(len(write_call('sq_slot00_meta', 'v' * size)[2]), token)
                else:
                    self.assertIsNone(result['ok'])
                    self.assertEqual(result['rows'], [])
                    self.assertEqual(result['error'], VALUE_CAP_ERROR)
                    with self.assertRaisesRegex(ValueError, 'value exceeds the declared capacity'):
                        write_call('sq_slot00_meta', 'v' * size)

    def test_value_cap_edges_through_a_real_save(self):
        """A meta row just under the engine bound writes and reads back; over it refuses."""
        for token in (1020, 1022, 1023, 1024):
            first, second = meta_edge(token)
            with self.subTest(token=token):
                model = Store(); model.write(first)
                before = tokens(model.keys)
                out = self.sequence([{'op': 'write', 'state': second}], before)
                if token <= DECLARED_VALUE_CAP:
                    meta = dict(out['writes'])[slot_key(0, 'meta')]
                    self.assertEqual(len(meta), token)
                    model.write(second)
                    self.assertEqual(out['keys'], tokens(model.keys))
                    # The engine shim kept every character: the row and the
                    # save read back intact.
                    self.assertEqual(out['keys'][slot_key(0, 'meta')], meta)
                    read = self.sequence([{'op': 'read', 'map': self.key(second)},
                                          {'op': 'index'}], out['keys'])
                    self.assertEqual(read['result'][0]['value'], second)
                    self.assertEqual(read['result'][1]['value'][0]['round'], 24)
                else:
                    self.assertEqual(out['writes'], [])
                    self.assertEqual(out['keys'], before)
                    self.assertEqual(out['result'][0]['error'], VALUE_CAP_ERROR)
                    with self.assertRaisesRegex(ValueError, 'declared capacity'):
                        model.write(second)
                    self.assertEqual(tokens(model.keys), before)
                    read = self.sequence([{'op': 'read', 'map': self.key(first)}], out['keys'])
                    self.assertEqual(read['result'][0]['value'], first)

    def test_every_chunk_token_stays_under_the_cap_up_to_the_last_generation(self):
        value = sized_state(BANK_CAPACITY)
        model = Store(); model.write(state())
        head = json.loads(model.keys[slot_key(0, 'gen')]); head['generation'] = 2147483646
        model.keys[slot_key(0, 'gen')] = dump(head)
        out = self.sequence([{'op': 'write', 'state': value}], tokens(model.keys))
        model.write(value)
        self.assertEqual(out['keys'], tokens(model.keys))
        chunks = [v for k, v in out['writes'] if re.search(r'_c\d+$', k) and v]
        self.assertEqual(len(chunks), 8)
        self.assertEqual([len(c) for c in chunks], [1018] * 8)
        self.assertTrue(all(len(v) <= DECLARED_VALUE_CAP for k, v in out['writes']))

    # --- engine bound 2: 8191 characters per GSC string -----------------------------

    def test_string_guard_models_the_engine_concat_bound(self):
        """Harness Scr_EvalPlus bound: a built string of 8191 passes, 8192 raises."""
        for size, raises in ((8188, False), (8189, False), (8190, True)):
            with self.subTest(quoted=size + 2):
                out = self.run_gsc(op='bank', string_guard=True,
                                   actions=[{'op': 'quote', 'value': 'q' * size}])
                if raises:
                    self.assertIsNone(out['result'])
                    self.assertIn('max string length exceeded', out['string_error'])
                else:
                    self.assertNotIn('string_error', out)
                    self.assertEqual(out['result'][0]['size'], size + 2)

    def test_bounded_encoder_never_builds_past_its_budget(self):
        for size in (6015, 6016, 6017, 8190, 8191, 8192, 9000):
            value = sized_state(size)
            with self.subTest(payload=size):
                out = self.run_gsc(op='bank', string_guard=True, actions=[
                    {'op': 'encode', 'state': value, 'budget': BANK_CAPACITY},
                    {'op': 'encode', 'state': value, 'budget': 7000},
                    {'op': 'snapshot', 'state': value}])
                self.assertNotIn('string_error', out)
                encoded, wider, snapshot = out['result']
                state_size = len(dump(value))
                for result, budget in ((encoded, BANK_CAPACITY), (wider, 7000)):
                    if state_size <= budget:
                        self.assertEqual(result['size'], state_size)
                    else:
                        self.assertIsNone(result['value'])
                        self.assertEqual(result['error'], f'payload exceeds bank capacity ({budget} bytes)')
                if state_size <= BANK_CAPACITY:
                    self.assertEqual(snapshot['value'], value)
                else:
                    self.assertIsNone(snapshot['value'])
                    self.assertEqual(snapshot['error'], CAPACITY_ERROR)

    # --- the ceiling and the named refusal ----------------------------------------

    def test_capacity_edge_writes_6016_and_refuses_6017_leaving_the_save_intact(self):
        previous = state(round=22)
        model = Store(); model.write(previous)
        committed = tokens(model.keys)
        fits = sized_state(BANK_CAPACITY, round=23)
        over = sized_state(BANK_CAPACITY + 1, round=23)
        with self.assertRaisesRegex(ValueError, re.escape(CAPACITY_ERROR)):
            serialize(over)
        with self.assertRaisesRegex(ValueError, re.escape(CAPACITY_ERROR)):
            model.write(over)
        self.assertEqual(tokens(model.keys), committed)
        refused = self.run_gsc(op='sequence', string_guard=True, keys=committed, actions=[
            {'op': 'write', 'state': over}, {'op': 'read', 'map': self.key(previous)},
            {'op': 'read_restore', 'map': self.key(previous)}])
        self.assertNotIn('string_error', refused)
        self.assertIsNone(refused['result'][0]['value'])
        self.assertEqual(refused['result'][0]['error'], CAPACITY_ERROR)
        self.assertEqual(refused['writes'], [])
        self.assertEqual(refused['keys'], committed)
        self.assertEqual(refused['result'][1]['value'], previous)
        self.assertEqual(refused['result'][2]['value'], previous)
        written = self.run_gsc(op='sequence', string_guard=True, keys=committed, actions=[
            {'op': 'write', 'state': fits}, {'op': 'read', 'map': self.key(fits)}])
        self.assertNotIn('string_error', written)
        model.write(fits)
        self.assertEqual(written['keys'], tokens(model.keys))
        self.assertEqual(written['result'][1]['value'], fits)
        head = json.loads(model.keys[slot_key(0, 'gen')])
        self.assertEqual((head['count'], head['bank'], head['layout']), (8, 1, 2))

    def test_payload_just_under_the_string_bound_is_refused_by_name_not_by_the_engine(self):
        """8190 and 9000-byte states: the named refusal, never a script error."""
        model = Store(); model.write(state())
        committed = tokens(model.keys)
        for size in (ENGINE_STRING_MAX - 1, 9000):
            with self.subTest(payload=size):
                out = self.run_gsc(op='sequence', string_guard=True, keys=committed,
                                   actions=[{'op': 'write', 'state': sized_state(size)},
                                            {'op': 'read', 'map': self.key(state())}])
                self.assertNotIn('string_error', out)
                self.assertEqual(out['result'][0]['error'], CAPACITY_ERROR)
                self.assertEqual(out['writes'], [])
                self.assertEqual(out['result'][1]['value'], state())

    def test_boundary_seam_reports_the_named_refusal(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        out = self.run_gsc(op='seams', keys=keys, actions=['round_boundary'], round=2,
                           adapters=[{'capture': 'ok'}], panel=None,
                           state=sized_state(BANK_CAPACITY + 1), status=False)
        self.assertEqual(out['result'], [0])
        self.assertEqual(out['error'], 'round_boundary: ' + CAPACITY_ERROR)
        self.assertEqual(out['confirmation']['text'], 'ROUND 2 NOT SAVED')
        self.assertFalse([k for k, _ in out['writes'] if k.startswith('sq_slot')])

    # --- the functional case: a late Mob save -------------------------------------

    def test_late_mob_save_of_2240_bytes_is_written_and_read_back(self):
        fixture = json.loads(MOB.read_text())
        # The fixture is the v8 measurement (2240 bytes, generic.switch power).
        # A v9 capture of the same game adds the afterlife row and writes the
        # prison.perk_shockbox model instead of the switch
        # (research/prison.md §A.5.2, §A.8): the bridge-return case, all
        # five boxes lit, gondola and tower lit as `others`.
        self.assertEqual(fixture['payload_bytes'], 2240)
        value = dict(fixture['state'])
        value['afterlife'] = {'forever_solo': 1, 'round_offset': 2, 'deaths': 3}
        # v10: a Mob box at its third location, a drop bag, no dog tracker.
        value['pacing'] = {'box': {'chest': 'start_chest@120000_-80000_6400', 'moves': 2, 'accessed': 3,
                                   'ray': 5, 'tesla': None},
                           'drops': {'increment': 4887, 'index': 3,
                                     'order': ['full_ammo', 'insta_kill', 'double_points', 'nuke', 'fire_sale']},
                           'dogs': None, 'leapers': None}
        value['power'] = {'model': 'prison.perk_shockbox', 'version': 1, 'data': {
            'iteration': 2,
            'boxes': {'sleight_on': 1, 'electric_cherry_on': 1, 'deadshot_on': 1,
                      'doubletap_on': 1, 'juggernog_on': 1},
            'others': ['gondola_powered_on_roof', 'tower_trap_upgraded']}}
        payload = serialize(value)
        self.assertEqual(len(payload), 2701)  # 2460 in v9, + the v10 pacing row
        self.assertGreater(len(payload), 8 * 256)  # the layout-1 bank refused it
        self.assertLess(len(payload), BANK_CAPACITY)
        self.assertEqual(len(value['doors']), 19)
        model = Store(); model.write(value)
        out = self.run_gsc(op='sequence', string_guard=True, actions=[
            {'op': 'write', 'state': value}, {'op': 'read', 'map': fixture['key']},
            {'op': 'read_restore', 'map': fixture['key']}, {'op': 'index'}])
        self.assertNotIn('string_error', out)
        self.assertEqual(out['result'][0]['error'], '')
        self.assertEqual(out['keys'], tokens(model.keys))
        self.assertEqual(out['result'][1]['value'], value)
        self.assertEqual(out['result'][2]['value'], value)
        self.assertEqual(out['result'][3]['value'][0]['round'], 38)
        self.assertEqual(model.read(fixture['key']), value)
        head = json.loads(model.keys[slot_key(0, 'gen')])
        self.assertEqual((head['count'], head['layout']), (4, 2))
        # Generation 1: 752 + 752 + 752 + 445 bytes, each behind "1:", base64url.
        stored = [len(v) for k, v in out['writes'] if re.search(r'_c\d+$', k) and v]
        self.assertEqual(stored, [1006, 1006, 1006, 596])

    # --- compatibility: layout 1 stays readable -------------------------------------

    def test_device_v7_save_reads_and_rebuilds_byte_for_byte(self):
        """The real 2026-11-10 device save (layout 1) after the writer flip."""
        fixture = json.loads(DEVICE_V7.read_text())
        keys, key = fixture['keys'], fixture['key']
        head = json.loads(keys['sq_slot05_gen'])
        self.assertNotIn('layout', head)
        payload = fixture['payload'].encode()
        self.assertEqual(hashlib.sha256(payload).hexdigest(), head['digest'])
        # Rebuild: the layout-1 chunk rows from the payload equal the device's.
        for i in range(MAX_CHUNKS):
            piece = payload[i * LEGACY_CHUNK_SIZE:(i + 1) * LEGACY_CHUNK_SIZE]
            index = f'sq_slot05_c{head["bank"] * MAX_CHUNKS + i}'
            expected = layout1_chunk(head['generation'], piece) if i < head['count'] else ''
            self.assertEqual(write_call(index, expected)[2], tokens(keys)[index], index)
        expected = deserialize(fixture['payload'])
        model = Store(); model.keys = dict(keys)
        self.assertEqual(model.read(key), expected)
        out = self.run_gsc(op='sequence', string_guard=True, keys=tokens(keys), actions=[
            {'op': 'read', 'map': key}, {'op': 'read_restore', 'map': key}])
        self.assertNotIn('string_error', out)
        self.assertEqual(out['result'][0]['value'], expected)
        self.assertEqual(out['result'][1]['value'], expected)
        self.assertEqual(out['writes'], [])
        self.assertEqual(out['keys'], tokens(keys))

    def test_device_slot_takes_a_layout_2_pending_bank_and_keeps_its_committed_bank(self):
        """Mixed slot: layout-1 committed bank 0, layout-2 pending then promoted bank 1."""
        fixture = json.loads(DEVICE_V7.read_text())
        key = fixture['key']
        old = deserialize(fixture['payload'])
        new = dict(old, round=3, emulated_perks=[])
        committed = tokens(fixture['keys'])
        bank0 = {k: v for k, v in committed.items() if re.search(r'_c[0-7]$', k)}
        model = Store(); model.keys = dict(fixture['keys'])
        model.write(new, True)
        out = self.sequence([{'op': 'write', 'state': new, 'pending': True},
                             {'op': 'read', 'map': key}], committed)
        self.assertEqual(out['keys'], tokens(model.keys))
        self.assertEqual(out['result'][1]['value'], old)
        head = json.loads(model.keys['sq_slot05_gen'])
        self.assertNotIn('layout', head)
        self.assertEqual((head['pending']['layout'], head['pending']['bank']), (2, 1))
        self.assertEqual({k: out['keys'][k] for k in bank0}, bank0)
        discarded = self.sequence([{'op': 'discard_pending', 'map': key}, {'op': 'read', 'map': key}],
                                  out['keys'])
        model.discard_pending(key)
        self.assertEqual(discarded['keys'], tokens(model.keys))
        self.assertEqual(discarded['result'][1]['value'], old)
        self.assertEqual({k: discarded['keys'][k] for k in bank0}, bank0)
        promoted = self.sequence([{'op': 'write', 'state': new, 'pending': True},
                                  {'op': 'promote', 'state': new}, {'op': 'read', 'map': key}],
                                 discarded['keys'])
        model.write(new, True); model.promote(new)
        self.assertEqual(promoted['keys'], tokens(model.keys))
        self.assertEqual(promoted['result'][2]['value'], new)
        self.assertEqual(json.loads(model.keys['sq_slot05_gen'])['layout'], 2)

    def test_six_phone_saves_read_with_their_digest(self):
        """Every live phone save of 2026-11-11 (v5, v6, v7) reads unchanged."""
        fixture = json.loads(PHONE.read_text())
        self.assertEqual(sorted(fixture['slots']), ['00', '01', '02', '03', '04', '05'])
        keys = {}
        for slot in fixture['slots'].values():
            keys.update(slot['keys'])
        model = Store(); model.keys = dict(keys)
        actions = [{'op': 'read', 'map': s['key']} for s in fixture['slots'].values()]
        out = self.run_gsc(op='sequence', string_guard=True, keys=tokens(keys), actions=actions)
        self.assertNotIn('string_error', out)
        for (number, slot), result in zip(sorted(fixture['slots'].items()), out['result']):
            with self.subTest(slot=number, version=slot['version']):
                head = json.loads(slot['keys'][f'sq_slot{number}_gen'])
                self.assertNotIn('layout', head)
                payload = b''.join(bytes.fromhex(json.loads(slot['keys'][f'sq_slot{number}_c{head["bank"] * 8 + i}'])[1])
                                   for i in range(head['count']))
                self.assertEqual(len(payload), slot['payload_bytes'])
                self.assertEqual(hashlib.sha256(payload).hexdigest(), slot['payload_sha256'])
                self.assertEqual(result['error'], '')
                self.assertEqual(result['value'], deserialize(payload))
                self.assertEqual(model.read(slot['key']), deserialize(payload))
        self.assertEqual(out['writes'], [])

    def test_full_pool_mixing_both_layouts_buries_nothing_readable(self):
        fixture = json.loads(PHONE.read_text())
        model = Store()
        for slot in fixture['slots'].values():
            model.keys.update(slot['keys'])
        actions = []
        for i in range(SLOTS - len(fixture['slots'])):
            value = state('fill_' + str(i), timestamp=1793300000 + i)
            model.write(value)
            actions.append({'op': 'write', 'state': value})
        base = {}
        for slot in fixture['slots'].values():
            base.update(slot['keys'])
        out = self.sequence(actions, tokens(base))
        self.assertEqual(out['keys'], tokens(model.keys))
        readable = {s['key'] for s in fixture['slots'].values()}
        extra = state('extra_map', timestamp=1793400000)
        evicted = self.sequence([{'op': 'write', 'state': extra}], out['keys'])
        model.write(extra)
        self.assertEqual(evicted['keys'], tokens(model.keys))
        self.assertNotIn('buried', evicted['result'][0]['error'])
        self.assertFalse([d for d in model.diagnostics if 'buried' in d])
        # One slot was reused: the oldest by publication clock, a legacy slot
        # without an order; every other phone save still reads back.
        survivors = [k for k in readable if model.locate(k) is not None]
        self.assertEqual(len(survivors), len(readable) - 1)
        for key in survivors:
            read = self.sequence([{'op': 'read', 'map': key}], evicted['keys'])
            self.assertIsNotNone(read['result'][0]['value'], (key, read['result'][0]['error']))

    # --- layout-2 reader refusals ---------------------------------------------------

    def test_layout_2_reader_refuses_by_name(self):
        value, model = self.two_chunk_save()
        gen = slot_key(0, 'gen')
        c0, c1 = slot_key(0, 'c0'), slot_key(0, 'c1')
        head = json.loads(model.keys[gen])
        g = head['generation']
        payload = serialize(value).decode()
        good = dict(model.keys)
        cases = {
            'mixed generation': {c0: f'{g + 1}:' + payload[:CHUNK_SIZE]},
            # No generation prefix: colon-free bytes, else a ':' in the first
            # 11 characters of the slice reads as a foreign generation.
            'missing/corrupt chunk': {c1: payload[CHUNK_SIZE:].replace(':', ';')},
            # Same bytes, shifted boundary: the digest still matches, only the
            # full-slice rule catches the short middle chunk.
            'corrupt chunk': {c0: f'{g}:' + payload[:CHUNK_SIZE - 1], c1: f'{g}:' + payload[CHUNK_SIZE - 1:]},
            'unknown bank layout 3': {gen: dump(dict(head, layout=3))},
            'unknown bank layout 1': {gen: dump(dict(head, layout=1))},
            'unknown bank layout "2"': {gen: dump(dict(head, layout='2'))},
        }
        self.assertEqual(self.read_both(model, value)[0]['value'], value)
        for message, change in cases.items():
            with self.subTest(message=message):
                model.keys = dict(good, **change)
                gsc, python = self.read_both(model, value)
                self.assertIsNone(gsc['value'])
                self.assertEqual(gsc['error'], message)
                self.assertEqual(python, message)

    def test_a_layout_2_bank_never_reads_as_layout_1(self):
        """Without its layout key a layout-2 bank is refused, never decoded."""
        value, model = self.two_chunk_save()
        head = json.loads(model.keys[slot_key(0, 'gen')])
        del head['layout']
        model.keys[slot_key(0, 'gen')] = dump(head)
        gsc, python = self.read_both(model, value)
        self.assertIsNone(gsc['value'])
        self.assertEqual(gsc['error'], 'missing/corrupt chunk')
        self.assertEqual(python, 'missing/corrupt chunk')


class BankLayoutMutationTests(BankCase):
    """Each guard removed alone: the case that names it must change."""
    MUTATIONS = {
        'value-cap': ('_savequit_store.gsc', 'token.size > value_cap()', 'token.size > 1024'),
        'serialize-budget': ('_savequit_codec.gsc', 'return encode(out, scripts\\zm\\_savequit_store::capacity());',
                             'return encode(out);'),
        'generation-prefix': ('_savequit_store.gsc', ' || int(getsubstr(text, 0, colon)) != generation)', ')'),
        'full-slice': ('_savequit_store.gsc', ' || (!last && part.size != slice())', ''),
        'unknown-layout': ('_savequit_store.gsc', '    return fail("unknown bank layout " + encode(v));',
                           '    return layout();'),
    }

    @classmethod
    def setUpClass(cls):
        cls.node = None

    @classmethod
    def tearDownClass(cls):
        pass

    def mutated(self, key, request):
        file, old, new = self.MUTATIONS[key]
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted: ' + key)
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        with tempfile.TemporaryFile(mode='w+') as stderr:
            node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                    stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                    stderr=stderr, text=True, env=env)
            self.node = node
            try:
                return request()
            finally:
                if node.stdin:
                    node.stdin.close()
                node.wait(timeout=10)
                if node.stdout:
                    node.stdout.close()
                self.node = None

    def test_every_mutation_fragment_is_unique(self):
        for key, (file, old, new) in self.MUTATIONS.items():
            with self.subTest(mutation=key):
                self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1)

    def test_mutant_value_cap_lets_a_truncated_row_through(self):
        first, second = meta_edge(1024)
        model = Store(); model.write(first)
        out = self.mutated('value-cap', lambda: self.run_gsc(
            op='sequence', keys=tokens(model.keys), actions=[{'op': 'write', 'state': second}]))
        meta = dict(out['writes'])[slot_key(0, 'meta')]
        self.assertEqual(len(meta), 1024)
        self.assertEqual(len(out['keys'][slot_key(0, 'meta')]), 1023)  # cut by the engine

    def test_mutant_serialize_budget_hits_the_engine_string_bound(self):
        out = self.mutated('serialize-budget', lambda: self.run_gsc(
            op='sequence', string_guard=True, actions=[{'op': 'write', 'state': sized_state(9000)}]))
        self.assertIn('max string length exceeded', out['string_error'])

    def mutated_read(self, mutation, change):
        value, model = self.two_chunk_save()
        keys = dict(model.keys, **change(model))
        return self.mutated(mutation, lambda: self.sequence(
            [{'op': 'read', 'map': self.key(value)}], tokens(keys)))['result'][0], value

    def test_mutant_generation_prefix_accepts_another_generation(self):
        def change(model):
            g = json.loads(model.keys[slot_key(0, 'gen')])['generation']
            piece = model.keys[slot_key(0, 'c0')].split(':', 1)[1]
            return {slot_key(0, 'c0'): f'{g + 1}:{piece}'}
        result, value = self.mutated_read('generation-prefix', change)
        self.assertEqual(result['value'], value)

    def test_mutant_full_slice_accepts_a_shifted_boundary(self):
        def change(model):
            g = json.loads(model.keys[slot_key(0, 'gen')])['generation']
            payload = (model.keys[slot_key(0, 'c0')].split(':', 1)[1]
                       + model.keys[slot_key(0, 'c1')].split(':', 1)[1])
            return {slot_key(0, 'c0'): f'{g}:' + payload[:CHUNK_SIZE - 1],
                    slot_key(0, 'c1'): f'{g}:' + payload[CHUNK_SIZE - 1:]}
        result, value = self.mutated_read('full-slice', change)
        self.assertEqual(result['value'], value)

    def test_mutant_unknown_layout_is_guessed(self):
        def change(model):
            return {slot_key(0, 'gen'): dump(dict(json.loads(model.keys[slot_key(0, 'gen')]), layout=3))}
        result, value = self.mutated_read('unknown-layout', change)
        self.assertEqual(result['value'], value)
