"""Executable offline format contract, NOT an engine persistence implementation.

Reads the actual GSC schema; there is no second field registry. Standard library
only. The engine adapter must implement this protocol after Android IO is proven.
"""
import base64
import hashlib
import json
import math
from pathlib import Path
import re

SCHEMA_PATH = Path(__file__).resolve().parents[2] / 'mod/_savequit_schema.gsc'
SOURCE = SCHEMA_PATH.read_text()
VERSION = int(re.search(r'version\(\)\s*\{ return (\d+);', SOURCE)[1])
ROWS = [tuple(json.loads('"' + part + '"') for part in match)
        for match in re.findall(r'field\(rows, "((?:\\.|[^"\\])*)", "((?:\\.|[^"\\])*)", "((?:\\.|[^"\\])*)", "((?:\\.|[^"\\])*)"\);', SOURCE)]
assert ROWS and len({r[0] for r in ROWS}) == len(ROWS)
SCHEMA = hashlib.sha256(json.dumps(ROWS, separators=(',', ':')).encode()).hexdigest()
V9_ROWS = [r for r in ROWS if r[0] != "pacing"]
V9_SCHEMA = hashlib.sha256(json.dumps(V9_ROWS, separators=(',', ':')).encode()).hexdigest()
V8_ROWS = [r for r in V9_ROWS if r[0] != "afterlife"]
V8_SCHEMA = hashlib.sha256(json.dumps(V8_ROWS, separators=(',', ':')).encode()).hexdigest()
V7_ROWS = [r for r in V8_ROWS if r[0] != "emulated_perks"]
V7_SCHEMA = hashlib.sha256(json.dumps(V7_ROWS, separators=(',', ':')).encode()).hexdigest()
V6_ROWS = [r for r in V7_ROWS if r[0] != "offhand"]
V6_SCHEMA = hashlib.sha256(json.dumps(V6_ROWS, separators=(',', ':')).encode()).hexdigest()
V5_ROWS = [r for r in V6_ROWS if r[0] != "launch"]
V5_SCHEMA = hashlib.sha256(json.dumps(V5_ROWS, separators=(',', ':')).encode()).hexdigest()
V4_ROWS = [r for r in V5_ROWS if r[0] != "deployed"]
V4_SCHEMA = hashlib.sha256(json.dumps(V4_ROWS, separators=(',', ':')).encode()).hexdigest()
V3_ROWS = [r for r in V4_ROWS if r[0] != "buildables"]
V3_SCHEMA = hashlib.sha256(json.dumps(V3_ROWS, separators=(',', ':')).encode()).hexdigest()
V2_ROWS = [r for r in V3_ROWS if not r[0].startswith("solo_")]
V2_SCHEMA = hashlib.sha256(json.dumps(V2_ROWS, separators=(',', ':')).encode()).hexdigest()
LEGACY_ROWS = [(k, s, "weapons2", "[null,null]") if k == "weapons" else (k, s, t, d)
               for k, s, t, d in V2_ROWS]
LEGACY_SCHEMA = hashlib.sha256(json.dumps(LEGACY_ROWS, separators=(',', ':')).encode()).hexdigest()


def compatible(version, schema):
    return type(version) is int and ((version == VERSION and schema == SCHEMA)
                                       or (version == 9 and schema == V9_SCHEMA)
                                       or (version == 8 and schema == V8_SCHEMA)
                                       or (version == 7 and schema == V7_SCHEMA)
                                       or (version == 6 and schema == V6_SCHEMA)
                                       or (version == 5 and schema == V5_SCHEMA)
                                       or (version == 4 and schema == V4_SCHEMA)
                                       or (version == 3 and schema == V3_SCHEMA)
                                       or (version == 2 and schema == V2_SCHEMA)
                                       or (version == 1 and schema == LEGACY_SCHEMA))


# Revisions the load gate replays (_savequit_schema::replayable): v6 lacks the
# offhand row, v7 the emulated_perks row, v8 the afterlife row and v9 the
# pacing row; the restore names them instead of refusing.
REPLAYABLE = (6, 7, 8, 9, VERSION)


# Bank layout 2 (research/storage.md §A.4.2, mod/_savequit_store.gsc):
# a chunk is "<generation>:" + up to CHUNK_SIZE raw payload bytes, base64url.
LAYOUT = 2
CHUNK_SIZE = 752
MAX_CHUNKS = 8  # Per bank, unchanged: the installer's 304 keys stay the pool.
BANK_CAPACITY = MAX_CHUNKS * CHUNK_SIZE  # 6016 bytes of payload per save.
CAPACITY_ERROR = f'payload exceeds bank capacity ({BANK_CAPACITY} bytes)'
# Layout 1, every save written before layout 2 (no "layout" in its marker):
# JSON [generation, "hex"] of a 256-byte slice. Read, never written.
LEGACY_CHUNK_SIZE = 256
# Engine setdvar keeps 1023 characters, silently (guest 2.3 CleanDvarValue
# 0x6428a4, PC 0x83cf3a). Our cap is under it on a multiple of 4; the worst
# layout-2 chunk token (generation 2147483647, full slice) is 1018.
DECLARED_VALUE_CAP = 1020
ENGINE_VALUE_MAX = 1023
# Engine GSC string bound (guest 2.3 Scr_EvalPlus 0x920ebc): len + 1 <= 0x2000.
ENGINE_STRING_MAX = 8191


def layout1_chunk(generation, piece):
    """Decoded layout-1 chunk value, as every pre-layout-2 build wrote it."""
    return dump([generation, piece.hex()])


def layout2_chunk(generation, piece):
    """Decoded layout-2 chunk value: "<generation>:" + the raw slice."""
    return f'{generation}:' + piece.decode('ascii')


def dump(value):
    return json.dumps(value, ensure_ascii=True, allow_nan=False, separators=(',', ':'))


def valid(kind, value):
    natural = lambda x: type(x) is int and 0 <= x <= 2147483647
    text = lambda x: type(x) is str and len(x) <= 128 and all(32 <= ord(c) <= 126 for c in x)
    if kind == 'launch':
        return type(value) is dict and set(value) == {'asset', 'mode', 'location'} and all(text(v) and v for v in value.values())
    if kind == 'optional_buildables':
        if value is None:
            return True
        if type(value) is not dict or set(value) != {'tables', 'carried'}:
            return False
        tables, carried = value['tables'], value['carried']
        if type(tables) is not list or type(carried) is not list:
            return False
        for row in tables:
            if (type(row) is not dict or set(row) != {'id', 'state', 'counts'}
                    or not text(row['id']) or not row['id']
                    or row['state'] not in ('none', 'partial', 'complete')
                    or type(row['counts']) is not dict
                    or any(not text(k) or not k or not natural(v) or v == 0 for k, v in row['counts'].items())
                    or (row['state'] == 'none') != (not row['counts'])):
                return False
        for row in carried:
            if (type(row) is not dict or set(row) != {'slot', 'buildable', 'model'}
                    or any(not text(v) or not v for v in row.values())):
                return False
        return (len({r['id'] for r in tables}) == len(tables)
                and len({r['slot'] for r in carried}) == len(carried))
    if kind == 'optional_deployed':
        if value is None:
            return True
        if type(value) is not dict or set(value) != {'items'} or type(value['items']) is not list:
            return False
        for row in value['items']:
            if (type(row) is not dict
                    or set(row) != {'equipment', 'owner', 'zone', 'origin', 'angles', 'parent'}
                    or not text(row['equipment']) or not row['equipment']
                    or not text(row['owner']) or not row['owner']
                    or not text(row['zone'])
                    or not valid('vector3', row['origin']) or not valid('vector3', row['angles'])
                    or row['parent'] not in ('world', 'bus')):
                return False
        return (len({(r['equipment'], r['owner']) for r in value['items']})
                == len(value['items']))
    if kind == 'optional_offhand':
        if value is None:
            return True
        if type(value) is not dict or set(value) != {'lethal', 'tactical', 'mine'}:
            return False
        ids = []
        for slot in (value['lethal'], value['tactical'], value['mine']):
            if slot is None:
                continue
            if (type(slot) is not dict or set(slot) != {'id', 'held', 'clip', 'reserve'}
                    or not text(slot['id']) or not slot['id'] or type(slot['held']) is not bool
                    or not natural(slot['clip']) or not natural(slot['reserve'])
                    or (not slot['held'] and (slot['clip'] or slot['reserve']))):
                return False
            ids.append(slot['id'])
        return len(set(ids)) == len(ids)
    if kind == 'optional_natural':
        return value is None or natural(value)
    if kind == 'natural':
        return natural(value)
    if kind == 'positive':
        return natural(value) and value > 0
    if kind == 'text':
        return text(value)
    if kind == 'optional_ids':
        return value is None or valid('ids', value)
    if kind == 'optional_afterlife':
        # The exact shape is the Mob planner's (V3, research/prison.md).
        return value is None or type(value) is dict
    if kind == 'optional_pacing':
        return value is None or valid_pacing(value)
    if kind == 'ids':
        return type(value) is list and all(text(x) and x for x in value) and len(set(value)) == len(value)
    if kind == 'vector3':
        return type(value) is list and len(value) == 3 and all(type(x) in (int, float) and -3.4028235e38 <= x <= 3.4028235e38 and math.isfinite(x) for x in value)
    if kind == 'decimal':
        return type(value) in (int, float) and 0 <= value <= 3.4028235e38 and math.isfinite(value)
    if kind == 'map_state':
        return type(value) is dict and (not value or
            set(value) == {'model', 'version', 'data'} and
            text(value['model']) and bool(value['model']) and
            natural(value['version']) and value['version'] > 0 and
            type(value['data']) is dict)
    if kind == 'flags':
        return type(value) is dict and all(text(k) and k and type(v) is bool for k, v in value.items())
    if kind in ('weapons2', 'weapons3'):
        return type(value) is list and len(value) == int(kind[-1]) and all(
            w is None or type(w) is dict and set(w) == {'id', 'clip', 'reserve', 'upgrade'}
            and text(w['id']) and w['id'] and natural(w['clip'])
            and natural(w['reserve']) and natural(w['upgrade']) for w in value)
    raise ValueError('unknown schema type: ' + kind)


def valid_pacing(value):
    # Mirror of _savequit_pacing::valid: three parts, each null or exact.
    if type(value) is not dict or set(value) != {'box', 'drops', 'dogs', 'leapers'}:
        return False
    box, drops = value['box'], value['drops']
    if box is not None and not (
            type(box) is dict and set(box) == {'chest', 'moves', 'accessed', 'ray', 'tesla'}
            and valid('text', box['chest']) and box['chest'] and valid('natural', box['moves'])
            and valid('natural', box['accessed']) and valid('optional_natural', box['ray'])
            and valid('optional_natural', box['tesla'])):
        return False
    if drops is not None and not (
            type(drops) is dict and set(drops) == {'increment', 'index', 'order'}
            and valid('natural', drops['increment']) and valid('natural', drops['index'])
            and valid('ids', drops['order']) and drops['order']
            and drops['index'] < len(drops['order'])):
        return False
    for schedule in (value['dogs'], value['leapers']):
        if schedule is not None and not (
                type(schedule) is dict and set(schedule) == {'next', 'count'}
                and valid('natural', schedule['next']) and schedule['next'] > 0
                and valid('natural', schedule['count'])):
            return False
    return True


def validate(state):
    if type(state) is not dict or set(state) != {r[0] for r in ROWS}:
        raise ValueError('missing or unexpected field')
    for key, source, kind, fallback in ROWS:
        if not valid(kind, state[key]):
            raise ValueError('invalid field: ' + key)
    return state


def serialize(state):
    validate(state)
    payload = dump({'version': VERSION, 'schema': SCHEMA,
                    'fields': [[r[0], state[r[0]]] for r in ROWS]}).encode('ascii')
    if len(payload) > BANK_CAPACITY:
        raise ValueError(CAPACITY_ERROR)
    return payload


def deserialize(payload):
    def unique(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError('duplicate JSON key')
            result[key] = value
        return result
    try:
        envelope = json.loads(payload, object_pairs_hook=unique)
        if set(envelope) != {'version', 'schema', 'fields'} or not compatible(envelope['version'], envelope['schema']):
            raise ValueError('incompatible version/schema')
        rows = ROWS if envelope['version'] == VERSION else (
            V9_ROWS if envelope['version'] == 9 else
            V8_ROWS if envelope['version'] == 8 else
            V7_ROWS if envelope['version'] == 7 else
            V6_ROWS if envelope['version'] == 6 else
            V5_ROWS if envelope['version'] == 5 else
            V4_ROWS if envelope['version'] == 4 else
            V3_ROWS if envelope['version'] == 3 else V2_ROWS if envelope['version'] == 2 else LEGACY_ROWS)
        fields = envelope['fields']
        if type(fields) is not list or [x[0] for x in fields] != [r[0] for r in rows] or any(len(x) != 2 for x in fields):
            raise ValueError('missing, duplicate or reordered field')
        state = dict(fields)
        if any(not valid(kind, state[key]) for key, source, kind, fallback in rows):
            raise ValueError('invalid historical field')
        if envelope["version"] == 1:
            if not valid("weapons2", state["weapons"]):
                raise ValueError("invalid v1 weapons")
            state["weapons"] = state["weapons"] + [None]
        # Revision registries are prefixes of the current one: a field added
        # later is unknown, never an inferred empty value.
        for key, source, kind, fallback in ROWS:
            state.setdefault(key, json.loads(fallback))
        return validate(state) if envelope["version"] == VERSION else state
    except (TypeError, KeyError, IndexError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError('malformed save') from exc


SLOTS = 16


def slot_key(slot, suffix):
    if type(slot) is not int or not 0 <= slot < SLOTS:
        raise ValueError('invalid physical slot')
    return f'sq_slot{slot:02d}_{suffix}'


def identity_key(launch):
    if not valid('launch', launch):
        raise ValueError('invalid launch identity')
    parts = [launch[k] for k in ('asset', 'mode', 'location')]
    if any(not re.fullmatch(r'[a-zA-Z0-9_]{1,64}', part) for part in parts):
        raise ValueError('invalid launch identity')
    key = '_'.join(f'{len(part)}_{part}' for part in parts)
    if len(key) > 64:
        raise ValueError('launch identity exceeds slot key capacity')
    return key


# Kept for callers that mirror the GSC function name.
launch_key = identity_key


def state_key(state):
    if state['map'] != state['launch']['asset']:
        raise ValueError('payload identity mismatch')
    return identity_key(state['launch'])


def bank_layout(head):
    """Absent is layout 1 (every v1-v8 save before layout 2); unknown refuses."""
    if 'layout' not in head:
        return 1
    if type(head['layout']) is int and head['layout'] == LAYOUT:
        return LAYOUT
    raise ValueError('unknown bank layout ' + dump(head['layout']))


def read_layout1_chunk(value, generation):
    try:
        stored, chunk = json.loads(value)
        if type(stored) is not int or stored != generation:
            raise ValueError('mixed generation')
        if type(chunk) is not str or len(chunk) > 2 * LEGACY_CHUNK_SIZE:
            raise ValueError('invalid chunk')
        return bytes.fromhex(chunk)
    except (TypeError, json.JSONDecodeError) as exc:
        raise ValueError('missing/corrupt chunk') from exc


def read_layout2_chunk(value, generation, last):
    colon = (value or '').find(':', 0, 11)
    if colon < 1:
        raise ValueError('missing/corrupt chunk')
    prefix = value[:colon]
    if not re.fullmatch(r'[1-9][0-9]{0,9}', prefix) or int(prefix) != generation:
        raise ValueError('mixed generation')
    piece = value[colon + 1:]
    if not piece or len(piece) > CHUNK_SIZE or (not last and len(piece) != CHUNK_SIZE):
        raise ValueError('corrupt chunk')
    return piece.encode('ascii')


class Store:
    """Fixed physical pool; decoded dvar values, serialized writers only."""
    def __init__(self):
        self.keys = {}
        self.index = {}
        self.diagnostics = []

    def marker(self, slot):
        try:
            marker = json.loads(self.keys.get(slot_key(slot, 'gen'), '') or '{}')
            if type(marker) is not dict:
                raise ValueError('invalid marker')
            return marker
        except (TypeError, json.JSONDecodeError) as exc:
            raise ValueError('corrupt marker') from exc

    def locate(self, map_key):
        if type(map_key) is not str or not re.fullmatch(r'[a-zA-Z0-9_]{1,64}', map_key):
            raise ValueError('unsupported map key')
        return next((i for i in range(SLOTS)
                     if self.keys.get(slot_key(i, 'id')) == map_key), None)

    def head(self, map_key):
        slot = self.locate(map_key)
        return self.marker(slot) if slot is not None else {'state': 'dead', 'generation': 0}

    def live(self, slot):
        marker = self.marker(slot)
        return (bool(self.keys.get(slot_key(slot, 'id')))
                and marker.get('state') == 'committed'
                and type(marker.get('generation')) is int
                and 1 <= marker['generation'] <= 2147483647)

    def reserved(self, slot):
        """Whether a slot may not be handed to another map.

        A positively dead marker with no pending reservation is free, even when
        its identity key survived an interrupted burial: clearing writes the
        dead marker first and the identity last, so an interruption leaves a
        slot that is dead but still named. Treating it as occupied would leak
        the slot for good and, after 64 such interruptions, leave the pool with
        nothing allocatable.
        """
        if not self.keys.get(slot_key(slot, 'id')):
            return False
        try:
            marker = self.marker(slot)
        except ValueError:
            return True
        return marker.get('state') == 'committed' or bool(marker.get('pending'))

    @staticmethod
    def order(head):
        value = head.get('order', 0)
        if type(value) is not int or not 0 <= value <= 2147483647:
            raise ValueError('invalid save clock')
        return value

    def next_order(self):
        maximum = 0
        for slot in range(SLOTS):
            if not self.keys.get(slot_key(slot, 'id')):
                continue
            head = self.marker(slot)
            maximum = max(maximum, self.order(head), self.order(head.get('pending', {})))
        if maximum == 2147483647:
            raise ValueError('save clock exhausted')
        return maximum + 1

    def allocate(self, map_key):
        slot = self.locate(map_key)
        if slot is not None:
            return slot
        for i in range(SLOTS):
            if not self.reserved(i):
                return i
        # Repair indexes from payloads before choosing the oldest. An unreadable
        # live slot is counted, diagnosed and buried, never silently ignored.
        self.rebuild()
        for i in range(SLOTS):
            if not self.reserved(i):
                return i
        live = [i for i in range(SLOTS) if self.live(i)]
        if not live:
            raise ValueError('no slot available and no live save to bury')
        return min(live, key=lambda i: (
            self.order(self.marker(i)),
            self.index[self.keys[slot_key(i, 'id')]]['timestamp'], i))

    def plan(self, state, pending=False):
        payload = serialize(state)
        identity = state_key(state)
        self.locate(identity)
        chunks = [payload[i:i+CHUNK_SIZE] for i in range(0, len(payload), CHUNK_SIZE)]
        if len(payload) > BANK_CAPACITY or len(chunks) > MAX_CHUNKS:
            raise ValueError(CAPACITY_ERROR)
        clock = self.next_order()
        slot = self.allocate(identity)
        old = self.marker(slot) if self.keys.get(slot_key(slot, 'id')) else {}
        same = self.keys.get(slot_key(slot, 'id')) == identity
        generation = max(old.get('generation', 0), old.get('pending_generation', 0)) + 1
        if generation > 2147483647:
            raise ValueError('generation exhausted')
        bank = 1 - old.get('bank', 1) if same else 0
        marker = {'state': 'pending' if pending else 'committed',
                  'version': VERSION, 'schema': SCHEMA, 'generation': generation,
                  'order': clock, 'bank': bank, 'count': len(chunks), 'layout': LAYOUT,
                  'digest': hashlib.sha256(payload).hexdigest()}
        meta = {k: state[k] for k in ('map', 'round', 'timestamp', 'character')}
        try:
            indexes = json.loads(self.keys.get(slot_key(slot, 'meta'), '') or '{}') if same else {}
            if type(indexes) is not dict:
                indexes = {}
        except (TypeError, json.JSONDecodeError):
            indexes = {}
        indexes[str(bank)] = dict(map=meta['map'], key=identity, round=meta['round'], timestamp=meta['timestamp'], character=meta['character'], generation=generation)
        writes = []
        if not same and self.keys.get(slot_key(slot, 'id')):
            writes.extend(self.clear_plan(slot))
        writes += [(slot_key(slot, f'c{bank * MAX_CHUNKS + i}'),
                    layout2_chunk(generation, chunks[i]) if i < len(chunks) else '')
                   for i in range(MAX_CHUNKS)]
        writes += [(slot_key(slot, 'id'), identity),
                   (slot_key(slot, 'meta'), dump(indexes))]
        if pending:
            marker = dict(old if same else {}, pending=marker,
                          pending_generation=generation)
        writes.append((slot_key(slot, 'gen'), dump(marker)))
        for key, value in writes:
            write_call(key, value)
        return writes

    def write(self, state, pending=False):
        for key, value in self.plan(state, pending):
            self.keys[key] = value
        self.list_saves()

    def read(self, map_key):
        slot = self.locate(map_key)
        head = self.head(map_key)
        if head.get('state') != 'committed':
            raise ValueError('no committed save')
        if (not compatible(head.get('version'), head.get('schema'))
                or type(head.get('generation')) is not int or not 1 <= head['generation'] <= 2147483647
                or type(head.get('count')) is not int or not 1 <= head['count'] <= MAX_CHUNKS
                or type(head.get('bank')) is not int or head['bank'] not in (0, 1)):
            raise ValueError('invalid marker')
        layout = bank_layout(head)
        chunks = []
        for i in range(head['count']):
            value = self.keys.get(slot_key(slot, f'c{head["bank"] * MAX_CHUNKS + i}'))
            if layout == 1:
                chunks.append(read_layout1_chunk(value, head['generation']))
            else:
                chunks.append(read_layout2_chunk(value, head['generation'], i == head['count'] - 1))
        payload = b''.join(chunks)
        if hashlib.sha256(payload).hexdigest() != head.get('digest'):
            raise ValueError('corrupt payload')
        state = deserialize(payload)
        if state['map'] != map_key and state_key(state) != map_key:
            raise ValueError('marker identity mismatch')
        return state

    def clear_plan(self, slot):
        return [(slot_key(slot, 'gen'), dump({'state': 'dead', 'generation': 0}))] + [
            (slot_key(slot, f'c{i}'), '') for i in range(2 * MAX_CHUNKS)] + [
            (slot_key(slot, 'meta'), ''), (slot_key(slot, 'id'), '')]

    def destroy(self, map_key):
        slot = self.locate(map_key)
        if slot is not None:
            self.keys.update(self.clear_plan(slot))
        self.index.pop(map_key, None)

    def discard_pending(self, map_key):
        slot = self.locate(map_key)
        if slot is None:
            return
        marker = self.marker(slot)
        pending = marker.pop('pending', None)
        marker.pop('pending_generation', None)
        if marker.get('state') != 'committed':
            self.destroy(map_key)
        else:
            self.keys[slot_key(slot, 'gen')] = dump(marker)
            if pending:
                for i in range(MAX_CHUNKS):
                    self.keys[slot_key(slot, f'c{pending["bank"] * MAX_CHUNKS + i}')] = ''

    def promote(self, state):
        self.write(state)

    def event(self, map_key, intent, round_number, event):
        if intent == 'without_saving' or event in ('down', 'revive', 'app_killed'):
            return
        if intent == 'new' and round_number == 1:
            if event in ('quit', 'game_over', 'exfill'):
                self.discard_pending(map_key)
            return
        if event in ('game_over', 'exfill'):
            self.destroy(map_key)

    def list_saves(self):
        self.index = {}
        for slot in range(SLOTS):
            map_key = self.keys.get(slot_key(slot, 'id'))
            if not map_key:
                continue
            try:
                head = self.marker(slot)
                if not self.live(slot):
                    continue
                meta = json.loads(self.keys.get(slot_key(slot, 'meta'), ''))[str(head['bank'])]
                if ((set(meta) != {'map', 'key', 'round', 'timestamp', 'character', 'generation'}
                         and not (head['version'] < VERSION and set(meta) == {'map', 'round', 'timestamp', 'character', 'generation'}))
                        or meta['generation'] != head['generation'] or meta.get('key', meta['map']) != map_key
                        or not compatible(head['version'], head['schema'])):
                    raise ValueError('invalid index')
                for key, source, kind, fallback in ROWS:
                    if key in meta and not valid(kind, meta[key]):
                        raise ValueError('invalid index field')
                self.index[map_key] = dict({k: v for k, v in meta.items() if k != 'generation'},
                                           version=VERSION, state='committed')
            except (ValueError, TypeError, KeyError):
                self.diagnostics.append('index repair required: ' + map_key)
        return self.index

    def rebuild(self):
        for slot in range(SLOTS):
            map_key = self.keys.get(slot_key(slot, 'id'))
            if not map_key:
                continue
            if not self.reserved(slot):
                # Interrupted burial: finish it so the slot stops carrying a name.
                self.keys.update(self.clear_plan(slot))
                continue
            try:
                if not self.live(slot):
                    continue
                head = self.marker(slot)
                if head.get('version') not in REPLAYABLE:
                    continue
                state = self.read(map_key)
                meta = {k: state[k] for k in ('map', 'round', 'timestamp', 'character')}
                self.keys[slot_key(slot, 'meta')] = dump({str(head['bank']):
                    dict(map=meta['map'], key=state_key(state), round=meta['round'], timestamp=meta['timestamp'], character=meta['character'], generation=head['generation'])})
            except (ValueError, KeyError, TypeError):
                self.diagnostics.append('unloadable slot buried: ' + map_key)
                self.destroy(map_key)
        return self.list_saves()

    def prune(self, installed=None):
        self.rebuild()
        if installed is not None:
            for map_key in list(self.index):
                if self.index[map_key]['map'] not in installed:
                    self.destroy(map_key)
        self.list_saves()


def replay_ids(ids, discovered, log):
    """Plan only; never invoke engine operations. Used for each adapter namespace."""
    result = []
    for identity in ids:
        if identity in discovered:
            result.append(identity)
        else:
            log.append('unknown map id skipped: ' + identity)
    return result


def console_command(key, value):
    """PC and fallback route: one archived dvar set through cmdexec."""
    # URL-safe base64 without padding: no quotes, spaces, semicolons or newlines.
    token = base64.urlsafe_b64encode(value.encode('ascii')).decode().rstrip('=')
    result = 'seta ' + key + ' ' + (token if token else '""')
    if len(result.encode('ascii')) > 1022:
        raise ValueError('console command exceeds 1022 bytes')
    return result


def write_call(key, value):
    """Port route: setdvar on a key the installer already declared.

    No console command, so no 1,022-byte budget: the engine flushes archived
    dvars itself once the value is set. The binding is expressed as a call so the
    GSC adapter can emit `setdvar( "key", "value" )` literally.
    """
    if not re.fullmatch(r'[a-z0-9_]+', key):
        raise ValueError('unsupported dvar name: ' + key)
    token = base64.urlsafe_b64encode(value.encode('ascii')).decode().rstrip('=')
    if len(token) > DECLARED_VALUE_CAP:
        raise ValueError('value exceeds the declared capacity')
    return ('setdvar', key, token)


def declarations(slots=SLOTS, max_chunks=MAX_CHUNKS):
    """The installer block: every key must exist in the config with archive bit.

    A save key that was never declared does not persist, so the pool is written
    once by the installer and updated with setdvar afterwards. The list is
    deterministic and sorted, which makes the install idempotent.
    """
    keys = set()
    for slot in range(slots):
        keys.add(slot_key(slot, 'id'))
        keys.add(slot_key(slot, 'gen'))
        keys.add(slot_key(slot, 'meta'))
        for i in range(2 * max_chunks):
            keys.add(slot_key(slot, f'c{i}'))
    return sorted(keys)


# Runtime readiness marker. getdvar cannot tell an undeclared dvar from a
# declared empty one (guest Scr_GetDvar resolves a missing name to ""), so the
# installer writes this key with a non-empty value and the runtime stays inert
# without it. It is deliberately outside declarations(): the store never writes
# it, and the storage key set must stay exactly the pool above.
READY_KEY = 'sq_ready'
READY_VALUE = '1'

# Launch intent: the answer the player gave before the level loaded ("resume",
# "new", "without_saving"), and the deferred choice the in-world panel writes
# for the next launch. The port drops a setdvar whose dvar was never declared
# with the archive bit, so it must be installed like the readiness marker.
# Outside declarations() for the same reason as READY_KEY: the store never
# writes it, and the storage key set stays exactly the slot pool.
INTENT_KEY = 'sq_intent'
SKIP_WRITE_KEY = 'sq_skip_write'
PROFILE_KEYS = tuple('sq_diag_' + name for name in (
    'capture_ms', 'json_ms', 'plan_ms', 'encode_ms', 'write_ms', 'flush_ms',
    'chunks', 'identical', 'keys', 'payload_bytes', 'stored_bytes'))

# Generic position replay (mod/_savequit_position.gsc). `sq_pos_probe` is read
# only: "" or "1" dry-run, "0" off, "2" live. `sq_diag_position` is the one
# diagnostic line the probe writes per resume. Declared so both survive a
# restart on the port; the installer only adds missing keys, so a value the
# player set is kept.
POSITION_MODE_KEY = 'sq_pos_probe'
POSITION_DIAG_KEY = 'sq_diag_position'
POSITION_KEYS = (POSITION_MODE_KEY, POSITION_DIAG_KEY)


# Opt-in lab keys; never part of the production save pool.
GETFUNCTION_PROBE_KEYS = tuple('sq_gf_' + name for name in (
    'enable', 'case', 'stage', 'stock', 'missing_module', 'missing_function',
    'first', 'second', 'equal', 'unequal', 'hook', 'hook_resolved',
    'hook_equal', 'hook_unequal'))


RESTART_PROBE_KEYS = tuple('sq_restart_' + name for name in (
    'gate', 'probe', 'marker', 'after', 'intent', 'round_before'))


PANEL_PROBE_KEYS = tuple('sq_panelprobe_' + name for name in (
    'gate', 'open', 'tick', 'session', 'alive', 'use', 'melee', 'aim',
    'attack', 'frag', 'samples'))

ZOMBIE_PROBE_KEYS = tuple('sq_zombie_' + name for name in (
    'gate', 'stage', 'class', 'target', 'actors', 'filter', 'selected', 'deleted', 'round', 'seconds'))


# Startup latency timeline (tools/probe/android-latency). The arm key plus one
# key per measured point and counter; every key stays out of the save pool.
# The split is the writer contract: the mod helper emits one clock per point,
# the standalone probe emits its own start and the sampled counters.
LATENCY_MOD_POINTS = tuple('sq_lat_' + name for name in (
    'mod_init', 'gate_enter', 'panel_request', 'panel_first_tick',
    'panel_first_input', 'restore_end', 'gate_exit', 'entry_first_tick'))
# `run` is the token written by `--latency-reset`; the probe copies it into
# `probe_run`. `repeat` marks a probe instance that found an older timeline and
# refused to overwrite it (see the README protocol).
LATENCY_PROBE_POINTS = tuple('sq_lat_' + name for name in (
    'run', 'probe_run', 'probe_init', 'probe_mod', 'probe_ticks', 'probe_ms',
    'probe_done', 'probe_repeat', 'gate_ready', 'entry_ticks', 'panel_ticks'))
LATENCY_PROBE_KEYS = ('sq_latency_gate',) + LATENCY_MOD_POINTS + LATENCY_PROBE_POINTS


# Standalone replacefunc semantics probe (tools/probe/android-replacefunc).
# `main`/`init` record which of the two custom-script entry points the port
# called at all; `stage` is the last install step reached; `hit` is the token a
# replacement writes only when it is actually invoked; `calls`/`recursion` and
# `delegate` describe the saved-original call; `utility` counts a replaced
# stock flag_set; `power` is the observable original effect at the end.
REPLACEFUNC_PROBE_KEYS = tuple('sq_rf_' + name for name in (
    'gate', 'when', 'mode', 'run', 'probe_run', 'repeat', 'main', 'init',
    'stage', 'found', 'hit', 'calls', 'recursion', 'delegate', 'utility',
    'power', 'doors', 'calls_final', 'ms', 'done'))


def replacefunc_probe_declarations():
    return {key: '' for key in REPLACEFUNC_PROBE_KEYS}


# Standalone Nuketown census: a bounded ring of timestamped change events.
NUKETOWN_PROBE_KEYS = tuple('sq_nk_' + name for name in (
    'gate', 'run', 'probe_run', 'repeat', 'ticks', 'events', 'count', 'mapname',
    'ui_gametype', 'location', 'level_mode', 'script', 'gametype')) + tuple(
    f'sq_nk_event_{i}' for i in range(64))


def nuketown_probe_declarations():
    return {key: '' for key in NUKETOWN_PROBE_KEYS}


def latency_probe_declarations():
    return {key: '' for key in LATENCY_PROBE_KEYS}


def zombie_probe_declarations():
    return {key: '' for key in ZOMBIE_PROBE_KEYS}


def panel_probe_declarations():
    return {key: '' for key in PANEL_PROBE_KEYS}


def restart_probe_declarations():
    return {key: '' for key in RESTART_PROBE_KEYS}


def getfunction_probe_declarations():
    return {key: '' for key in GETFUNCTION_PROBE_KEYS}


def install_declarations(slots=SLOTS, max_chunks=MAX_CHUNKS):
    """Name -> declared value for the installer's managed block."""
    block = {key: '' for key in declarations(slots, max_chunks)}
    block[READY_KEY] = READY_VALUE
    block[INTENT_KEY] = ''
    block[SKIP_WRITE_KEY] = '0'
    block.update({key: '' for key in PROFILE_KEYS})
    block.update({key: '' for key in POSITION_KEYS})
    return block


def decode_token(token):
    if not re.fullmatch(r'[A-Za-z0-9_-]*', token):
        raise ValueError('unsafe console token')
    return base64.b64decode(token + '=' * (-len(token) % 4), altchars=b'-_', validate=True).decode('ascii')
