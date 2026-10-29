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
CHUNK_SIZE = 320  # Hex payload, then base64 console token; budget checked below.
MAX_CHUNKS = 32  # Per bank; explicit payload bound, not a count of save slots.


def dump(value):
    return json.dumps(value, ensure_ascii=True, allow_nan=False, separators=(',', ':'))


def valid(kind, value):
    natural = lambda x: type(x) is int and 0 <= x <= 2147483647
    text = lambda x: type(x) is str and len(x) <= 128 and all(32 <= ord(c) <= 126 for c in x)
    if kind == 'natural':
        return natural(value)
    if kind == 'positive':
        return natural(value) and value > 0
    if kind == 'text':
        return text(value)
    if kind == 'ids':
        return type(value) is list and all(text(x) and x for x in value) and len(set(value)) == len(value)
    if kind == 'vector3':
        return type(value) is list and len(value) == 3 and all(type(x) in (int, float) and -3.4028235e38 <= x <= 3.4028235e38 and math.isfinite(x) for x in value)
    if kind == 'flags':
        return type(value) is dict and all(text(k) and k and type(v) is bool for k, v in value.items())
    if kind == 'weapons2':
        return type(value) is list and len(value) == 2 and all(
            w is None or type(w) is dict and set(w) == {'id', 'clip', 'reserve', 'upgrade'}
            and text(w['id']) and w['id'] and natural(w['clip'])
            and natural(w['reserve']) and natural(w['upgrade']) for w in value)
    raise ValueError('unknown schema type: ' + kind)


def validate(state):
    if type(state) is not dict or set(state) != {r[0] for r in ROWS}:
        raise ValueError('missing or unexpected field')
    for key, source, kind, fallback in ROWS:
        if not valid(kind, state[key]):
            raise ValueError('invalid field: ' + key)
    return state


def serialize(state):
    validate(state)
    return dump({'version': VERSION, 'schema': SCHEMA,
                 'fields': [[r[0], state[r[0]]] for r in ROWS]}).encode('ascii')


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
        if set(envelope) != {'version', 'schema', 'fields'} or type(envelope['version']) is not int or envelope['version'] != VERSION or envelope['schema'] != SCHEMA:
            raise ValueError('incompatible version/schema')
        fields = envelope['fields']
        if type(fields) is not list or [x[0] for x in fields] != [r[0] for r in ROWS] or any(len(x) != 2 for x in fields):
            raise ValueError('missing, duplicate or reordered field')
        return validate(dict(fields))
    except (TypeError, KeyError, IndexError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError('malformed save') from exc


class Store:
    """In-memory archived-dvar model. Flush durability is explicitly not simulated.

    Two fixed banks per map. Head selects committed bank; other bank stages the
    next generation (including pending round 1). Names never depend on run/time.
    Directory is metadata needed because getdvar cannot enumerate arbitrary keys.
    """
    def __init__(self):
        self.keys = {'sq_directory_count': '0', 'sq_directory_highwater': '0'}
        self.index = {}
        self.diagnostics = []

    def directory_count(self):
        counts = []
        for key in ('sq_directory_count', 'sq_directory_highwater'):
            raw = self.keys.get(key)
            if raw is None:
                self.diagnostics.append('missing directory counter: ' + key)
                continue
            if type(raw) is str and re.fullmatch(r'0|[1-9][0-9]{0,3}', raw) and int(raw) <= 4096:
                counts.append(int(raw))
            else:
                self.diagnostics.append('invalid directory counter: ' + key)
        if not counts:
            raise ValueError('directory bounds unavailable; supply map catalogue for recovery')
        return max(counts, default=0)

    @property
    def directory(self):
        result = set()
        for i in range(self.directory_count()):
            value = self.keys.get('sq_directory_' + str(i))
            try:
                self.prefix(value)
            except ValueError:
                self.diagnostics.append('invalid directory entry: ' + str(i))
                continue
            if value in result:
                self.diagnostics.append('duplicate directory entry: ' + str(i))
            result.add(value)
        return result

    def register(self, map_key):
        self.prefix(map_key)
        if map_key not in self.directory:
            count = self.directory_count()  # Append after holes, never overwrite survivors.
            if count == 4096:
                raise ValueError('directory capacity exhausted')
            self.keys['sq_directory_' + str(count)] = map_key
            self.keys['sq_directory_highwater'] = str(count + 1)
            self.keys['sq_directory_count'] = str(count + 1)

    def prefix(self, map_key):
        if type(map_key) is not str or not re.fullmatch(r'[a-zA-Z0-9_]{1,64}', map_key):
            raise ValueError('unsupported map key; adapter must supply stable asset id')
        return 'sq_' + map_key.encode().hex() + '_'

    def head(self, map_key):
        raw = self.keys.get(self.prefix(map_key) + 'head')
        try:
            marker = json.loads(raw) if raw else {'state': 'dead', 'generation': 0}
            if type(marker) is not dict or marker.get('state') not in ('dead', 'committed') or type(marker.get('generation')) is not int or not 0 <= marker['generation'] <= 2147483647:
                raise ValueError('invalid marker')
            if marker['state'] == 'committed' and set(marker) != {'state', 'generation', 'version', 'schema', 'bank', 'count', 'digest', 'meta'}:
                raise ValueError('incomplete marker')
            return marker
        except (TypeError, json.JSONDecodeError) as exc:
            raise ValueError('corrupt marker') from exc

    def plan(self, state, pending=False):
        payload = serialize(state)
        map_key = state['map']
        prefix = self.prefix(map_key)
        head = self.head(map_key)
        generation = head['generation'] + 1
        if generation > 2147483647:
            raise ValueError('generation exhausted')
        bank = 1 - head.get('bank', 1)
        chunks = [payload[i:i+CHUNK_SIZE].hex() for i in range(0, len(payload), CHUNK_SIZE)]
        if len(chunks) > MAX_CHUNKS:
            raise ValueError('payload exceeds fixed bank capacity')
        writes = [(prefix + f'b{bank}_{i}', dump([generation, chunks[i]]) if i < len(chunks) else '') for i in range(MAX_CHUNKS)]
        marker = {'state': 'pending' if pending else 'committed', 'version': VERSION, 'schema': SCHEMA,
                  'generation': generation, 'bank': bank, 'count': len(chunks),
                  'digest': hashlib.sha256(payload).hexdigest(),
                  'meta': {k: state[k] for k in ('map', 'round', 'timestamp', 'character')}}
        writes.append((prefix + ('pending' if pending else 'head'), dump(marker)))
        for key, value in writes:
            command(key, value)  # Reject the entire plan before any mutation.
        return writes

    def write(self, state, pending=False):
        writes = self.plan(state, pending)
        self.register(state['map'])  # Persist directory BEFORE publishing head.
        for key, value in writes:
            self.keys[key] = value
        if not pending:
            self.prune()

    def read(self, map_key):
        head = self.head(map_key)
        if head['state'] != 'committed':
            raise ValueError('no committed save')
        if type(head['version']) is not int or head['version'] != VERSION or head['schema'] != SCHEMA or type(head['count']) is not int or not 1 <= head['count'] <= MAX_CHUNKS or type(head['bank']) is not int or head['bank'] not in (0, 1):
            raise ValueError('invalid marker')
        chunks = []
        for i in range(head['count']):
            try:
                generation, chunk = json.loads(self.keys[self.prefix(map_key) + f'b{head["bank"]}_{i}'])
                if type(generation) is not int or generation != head['generation']:
                    raise ValueError('mixed generation')
                chunks.append(bytes.fromhex(chunk))
            except (KeyError, TypeError, json.JSONDecodeError) as exc:
                raise ValueError('missing/corrupt chunk') from exc
        payload = b''.join(chunks)
        if hashlib.sha256(payload).hexdigest() != head['digest']:
            raise ValueError('corrupt payload')
        state = deserialize(payload)
        if state['map'] != map_key or head['meta'] != {k: state[k] for k in ('map', 'round', 'timestamp', 'character')}:
            raise ValueError('marker identity mismatch')
        return state

    def discard_pending(self, map_key):
        prefix = self.prefix(map_key)
        raw = self.keys.get(prefix + 'pending')
        if raw:
            marker = json.loads(raw)
            # A crash after promotion may leave the pending alias: never clear head.
            if marker.get('bank') != self.head(map_key).get('bank'):
                for i in range(MAX_CHUNKS):
                    self.keys[prefix + f'b{marker["bank"]}_{i}'] = ''
            self.keys[prefix + 'pending'] = ''

    def promote(self, state):
        # End of round 1 snapshots start of round 2, then publishes head last.
        self.write(state, pending=True)
        prefix = self.prefix(state['map'])
        marker = json.loads(self.keys[prefix + 'pending'])
        marker['state'] = 'committed'
        self.keys[prefix + 'head'] = dump(marker)
        self.keys[prefix + 'pending'] = ''
        self.prune()

    def destroy(self, map_key):
        if map_key not in self.directory:
            return
        prefix = self.prefix(map_key)
        generation = self.head(map_key)['generation']
        # Invalidate first. An interruption while clearing cannot resurrect data.
        self.keys[prefix + 'head'] = dump({'state': 'dead', 'generation': generation})
        for bank in range(2):
            for i in range(MAX_CHUNKS):
                self.keys[prefix + f'b{bank}_{i}'] = ''
        self.keys[prefix + 'pending'] = ''
        self.index.pop(map_key, None)

    def event(self, map_key, intent, round_number, event):
        if intent == 'without_saving' or event in ('down', 'revive', 'app_killed'):
            return
        if intent == 'new' and round_number == 1:
            if event in ('quit', 'game_over', 'exfill'):
                self.discard_pending(map_key)
            return
        if event in ('game_over', 'exfill'):
            self.destroy(map_key)

    def rebuild(self, candidates=()):
        self.index = {}
        try:
            maps = self.directory
        except ValueError as exc:
            self.diagnostics.append(str(exc))
            maps = set()
        # Explicit known-map catalogue only: no model-only arbitrary dvar scan.
        for map_key in candidates:
            try:
                self.prefix(map_key)
                maps.add(map_key)
            except ValueError:
                self.diagnostics.append('invalid recovery map identity')
        for map_key in sorted(maps):
            try:
                self.read(map_key)
                self.index[map_key] = dict(self.head(map_key)['meta'], version=VERSION)
            except (ValueError, KeyError):
                self.diagnostics.append('unloadable: ' + map_key)
        return self.index

    def prune(self, installed=None):
        self.rebuild()
        if installed is not None:
            for map_key in list(self.index):
                if map_key not in installed:
                    self.destroy(map_key)
        ordered = sorted(self.index, key=lambda k: (self.index[k]['timestamp'], k))
        for map_key in ordered[:-64]:
            self.destroy(map_key)


def replay_ids(ids, discovered, log):
    """Plan only; never invoke engine operations. Used for each adapter namespace."""
    result = []
    for identity in ids:
        if identity in discovered:
            result.append(identity)
        else:
            log.append('unknown map id skipped: ' + identity)
    return result


def command(key, value):
    # URL-safe base64 without padding: no quotes, spaces, semicolons or newlines.
    token = base64.urlsafe_b64encode(value.encode('ascii')).decode().rstrip('=')
    result = 'seta ' + key + ' ' + (token if token else '""')
    if len(result.encode('ascii')) > 1022:
        raise ValueError('console command exceeds 1022 bytes')
    return result


def decode_token(token):
    if not re.fullmatch(r'[A-Za-z0-9_-]*', token):
        raise ValueError('unsafe console token')
    return base64.b64decode(token + '=' * (-len(token) % 4), altchars=b'-_', validate=True).decode('ascii')
