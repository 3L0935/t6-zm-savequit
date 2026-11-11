#!/usr/bin/env python3
"""Hand-built Origins saves for the device experiments E2, E4 and E5.

Protocol: research/tomb-device-probe.md (owner of these fixtures). Designs:
research/tomb-generators-staffs.md §3.1 and §9 (tomb.world v1, E2) and
research/tomb-staffs-s2.md §11 and §14 (tomb.world v2, E4, E5; in main since
a47dbbf, blob identical to 95a6621).

Every fixture is a complete current-schema save of `zm_tomb`, serialised and
chunked by the one offline contract of the store (tools/lib/savequit_contract.py,
bank layout 2), so the dvar values below are exactly what the mod would have
written. tools/lib/tomb_probe_tests.py checks them against this generator and
reads their tokens back through the Python contract and the real mod/*.gsc
store. They are not replayed offline: v2 has no implementation yet, and the v1
replay is covered by tools/lib/tomb_tests.py.

Usage:
  tools/tomb_fixtures.py                 write tools/lib/fixtures/tomb/*.json
  tools/tomb_fixtures.py --check         regenerate in memory, compare, exit 1 on drift
  tools/tomb_fixtures.py --install CFG --fixture NAME --out OUT [--location tomb]
      read a config_zm.cfg pulled from the phone, write NAME into its save pool
      as the store would (same slot for an existing zm_tomb save, else the first
      free one) and write the result to OUT. CFG is never modified; OUT must
      differ from CFG. Pushing OUT to the phone is the operator's step.

`--location` changes the launch tuple of every fixture (default `tomb`, design
§6 assumption). If experiment E1 measures another `ui_zm_mapstartlocation`,
pass it here: the slot key is derived from the tuple.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools/lib'))
from savequit_contract import (BANK_CAPACITY, CHUNK_SIZE, LAYOUT, ROWS, VERSION, Store,  # noqa: E402
                               decode_token, declarations, dump, serialize, state_key, validate,
                               write_call)

OUT_DIR = ROOT / 'tools/lib/fixtures/tomb'

# Registration order, O/zm_tomb_capture_zones.gsc:330-345 (= mod/_savequit_tomb_format.gsc names()).
NAMES = ('generator_start_bunker', 'generator_tank_trench', 'generator_mid_trench',
         'generator_nml_right', 'generator_nml_left', 'generator_church')

# Player spawn: `initial_spawn_points` struct, script_int 1, of zm_tomb.d3dbsp.ents
# (OAT 0.34.0 mapents dump of zone/all/zm_tomb.ff, ents sha256 3085e6c9c263fac2...69de9,
# the `E/` artifact of research/tomb-staffs-s2.md). A spawn point passes the
# position replay checks; if it did not, the core keeps the engine spawn and
# names `position` (mod/_savequit_position.gsc header), nothing else changes.
SPAWN_ORIGIN = [2752, 5504, -340]
SPAWN_ANGLES = [0, 270, 0]
ENTS_SHA256 = '3085e6c9c263fac28335f5fee070da6b017f681ccf126ce57b3bc662a4069de9'


def v1(generators, lost):
    """tomb.world v1, design §3.1, the shipped format (_savequit_tomb_format)."""
    return {'model': 'tomb.world', 'version': 1,
            'data': {'generators': list(generators), 'lost': lost, 'staffs': 'pristine'}}


def mask(generators):
    return sum(1 << NAMES.index(n) for n in generators)


def parts(upper, middle, lower):
    """S2 §11 `parts`: base 3 over (upper, middle, lower), 0 world, 1 revealed,
    2 taken; read as upper*9 + middle*3 + lower (all taken = 26, the value the
    design's consistency rule names). Digit order is this generator's reading
    of §11; the S2 format module, once written, owns it."""
    return upper * 9 + middle * 3 + lower


# Stock ammo defaults at load (S2 §1 last paragraph and §8 table): base staffs
# inherit the last upgraded staff of the init loop (water upgraded, 9/90);
# upgraded staffs start at their own clip/max.
UPGRADED_DEFAULT = {'fire': (12, 120), 'air': (6, 60), 'lightning': (18, 180), 'water': (9, 90)}
ELEMENTS = ('fire', 'air', 'lightning', 'water')  # enum order, main_quest:67-70


def element(name, stage=0, q=0, part_code=0, gem=0, tp=0, charges=0, base=(9, 90), up=None, revive=None):
    """One `e` row of S2 §11: [stage, q, parts, gem, tp, charges, bc, bs, uc, us(, rc, rs)]."""
    up = up or UPGRADED_DEFAULT[name]
    row = [stage, q, part_code, gem, tp, charges, base[0], base[1], up[0], up[1]]
    if revive is not None:
        row += [revive[0], revive[1]]
    return row


def v2(gen, lost, g, e, r=(), i=(0, 0, 2)):
    """tomb.world v2, S2 §11 (positional arrays). Not parsed by the current
    build: its strict v1 parser refuses version 2 (S2 §11 compatibility)."""
    return {'model': 'tomb.world', 'version': 2,
            'data': {'gen': gen, 'lost': lost,
                     'staffs': {'g': list(g), 'e': [list(x) for x in e],
                                'r': [list(x) for x in r], 'i': list(i)}}}


def base_state(location, round_number, power, **changes):
    """A complete current-schema zm_tomb save: starting pistol plus the MP40 wall
    buy, knife, frags, no perk, no door. Every row of the schema is present."""
    state = {key: json.loads(default) for key, source, kind, default in ROWS}
    state.update(
        map='zm_tomb', round=round_number, timestamp=300000, character='0',
        points=2500, kills=60, downs=0, headshots=12, perks=[], equipment=[],
        weapons=[{'id': 'c96_zm', 'clip': 6, 'reserve': 40, 'upgrade': 0},
                 {'id': 'mp40_stalker_zm', 'clip': 32, 'reserve': 160, 'upgrade': 0}, None],
        melee='knife_zm', origin=list(SPAWN_ORIGIN), angles=list(SPAWN_ANGLES), zone='',
        doors=[], debris=[], power=power, craftables={}, wonder_quest={},
        # level.zombie_move_speed = round * 4 and zombie_spawn_delay = 2 * 0.95^(round-1),
        # the progression the device ccube save shows at round 2 (8, 1.9).
        spawn_speed=round_number * 4, spawn_delay=round(2 * 0.95 ** (round_number - 1), 3),
        solo_lives=0, solo_lives_given=0, solo_free_quickrevive=None,
        buildables={'tables': [], 'carried': []}, deployed={'items': []},
        launch={'asset': 'zm_tomb', 'mode': 'zclassic', 'location': location},
        offhand={'lethal': {'id': 'frag_grenade_zm', 'held': True, 'clip': 2, 'reserve': 2},
                 'tactical': None, 'mine': None},
        emulated_perks=None)
    state.update(changes)
    return validate(state)


def fixtures(location='tomb'):
    """name -> (experiment, comment, state). Order is the protocol's."""
    out = {}
    out['e2-six'] = ('E2', 'tomb.world v1, the six generators held, lost=false, round 5 (design §9 E2).',
                     base_state(location, 5, v1(NAMES, False)))
    out['e2-six-lost'] = ('E2', 'tomb.world v1, the six generators held, lost=true, round 5: the replay must '
                          'raise generator_lost_to_recapture_zombies before the sixth generator, so no '
                          'all_zones_captured_none_lost notify (design §4.2 step 3, §9 E2 variant).',
                          base_state(location, 5, v1(NAMES, True)))
    # E4: stage 5 fire (upgraded staff held), chamber door open, gramophone held,
    # records player+master+fire (bits 0,1,2 of S2 §11 `g`), six generators.
    fire = element('fire', stage=5, q=3, part_code=parts(2, 2, 2), gem=2, tp=1, charges=20,
                   base=(9, 90), up=(10, 96), revive=(1, 3))
    out['e4-v2-fire-upgraded'] = (
        'E4', 'tomb.world v2 (S2 §11): fire staff at stage 5 (upgraded, held), door open, gramophone '
        'held, records player+master+fire, six generators, round 12 (S2 §14 E4). The loadout carries '
        'the upgraded staff and its melee as a capture would.',
        base_state(location, 12, v2(mask(NAMES), False, g=(1, 1, 0b000111, 0, 1, 3, 0, 2),
                                    e=(fire, element('air'), element('lightning'), element('water')),
                                    i=(0, 0, 2)),
                   weapons=[{'id': 'mp40_stalker_zm', 'clip': 32, 'reserve': 160, 'upgrade': 0},
                            {'id': 'staff_fire_upgraded_zm', 'clip': 10, 'reserve': 96, 'upgrade': 0}, None],
                   melee='staff_fire_melee_zm', points=8200, kills=310, headshots=70))
    # E5: fire lower, middle and upper taken (upper through the church capture),
    # water lower and middle dug; church and bunker generators held.
    out['e5-v2-pieces-taken'] = (
        'E5', 'tomb.world v2 (S2 §11): fire lower/middle/upper taken (generator_church held for the '
        'upper), water lower and middle taken, water upper still buried with 3 misses, generators '
        'start_bunker + church, round 9 (S2 §14 E5).',
        base_state(location, 9, v2(mask(('generator_start_bunker', 'generator_church')), False,
                                    g=(0, 0, 0, 0, 0, 0, 0, 0),
                                    e=(element('fire', part_code=parts(2, 2, 2)), element('air'),
                                       element('lightning'), element('water', part_code=parts(0, 2, 2))),
                                    i=(0, 0, 3)),
                   points=4100, kills=150, headshots=33))
    return out


def slot_keys(state):
    """The 19 keys of slot 0 written into an empty pool, decoded values."""
    store = Store()
    writes = store.plan(state)
    return {k: v for k, v in writes}


def document(name, experiment, comment, state):
    payload = serialize(state)
    keys = slot_keys(state)
    marker = json.loads(keys['sq_slot00_gen'])
    return {
        'source': {
            'comment': comment,
            'experiment': experiment,
            'generator': 'tools/tomb_fixtures.py',
            'protocol': 'research/tomb-device-probe.md',
            'spawn': {'ents_sha256': ENTS_SHA256, 'struct': 'initial_spawn_points script_int 1'},
        },
        'name': name,
        'key': state_key(state),
        'state': state,
        'payload': payload.decode('ascii'),
        'payload_bytes': len(payload),
        'power_bytes': len(dump(state['power'])),
        'chunks': marker['count'],
        'digest': marker['digest'],
        'layout': marker['layout'],
        'schema_version': VERSION,
        'keys': keys,
        'tokens': {k: write_call(k, v)[2] for k, v in keys.items()},
    }


def render(doc):
    return json.dumps(doc, indent=1, sort_keys=False) + '\n'


def generate(location='tomb'):
    return {name: render(document(name, *spec)) for name, spec in fixtures(location).items()}


def summary(docs):
    lines = []
    for name, text in docs.items():
        d = json.loads(text)
        lines.append(f"{name}: {d['source']['experiment']} key={d['key']} payload={d['payload_bytes']}B "
                     f"power={d['power_bytes']}B chunks={d['chunks']} layout={d['layout']} "
                     f"sha256={d['digest'][:16]}")
    return '\n'.join(lines)


# --- install into a pulled config ------------------------------------------------

SETA = re.compile(r'^seta[ \t]+([A-Za-z0-9_]+)[ \t]+"([^"]*)"[ \t]*$')


def read_pool(text):
    """Decoded values of every declared save key present in a config."""
    declared = set(declarations())
    keys = {}
    for line in text.splitlines():
        m = SETA.match(line.rstrip('\r'))
        if m and m[1] in declared:
            keys[m[1]] = decode_token(m[2]) if m[2] else ''
    missing = declared - set(keys)
    if missing:
        raise SystemExit(f'config lacks {len(missing)} declared save keys (installer not run?), e.g. {sorted(missing)[0]}')
    return keys


def install(text, state):
    store = Store()
    store.keys = read_pool(text)
    store.list_saves()
    writes = dict(store.plan(state))
    out = []
    seen = set()
    for line in text.splitlines(keepends=True):
        body = line.rstrip('\r\n')
        m = SETA.match(body)
        if m and m[1] in writes:
            ending = line[len(body):]
            out.append(f'seta {m[1]} "{write_call(m[1], writes[m[1]])[2]}"' + ending)
            seen.add(m[1])
        else:
            out.append(line)
    assert seen == set(writes), sorted(set(writes) - seen)
    # Read back through the contract: the patched pool holds exactly `state`.
    check = Store()
    check.keys = read_pool(''.join(out))
    assert check.read(state_key(state)) == state
    slot = sorted(writes)[0].split('_')[1]
    return ''.join(out), slot, len(writes)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--location', default='tomb')
    parser.add_argument('--install')
    parser.add_argument('--fixture')
    parser.add_argument('--out')
    args = parser.parse_args()
    if args.install:
        if not args.fixture or not args.out:
            parser.error('--install needs --fixture and --out')
        if Path(args.out).resolve() == Path(args.install).resolve():
            parser.error('--out must differ from --install (the pulled config is kept as backup)')
        specs = fixtures(args.location)
        if args.fixture not in specs:
            parser.error('unknown fixture; one of ' + ', '.join(specs))
        text = Path(args.install).read_text(encoding='latin-1')
        patched, slot, count = install(text, specs[args.fixture][2])
        Path(args.out).write_text(patched, encoding='latin-1')
        state = specs[args.fixture][2]
        print(f'{args.fixture}: key {state_key(state)} written to {slot} ({count} keys), read back OK -> {args.out}')
        return 0
    docs = generate(args.location)
    if args.check:
        drift = [n for n, t in docs.items() if not (OUT_DIR / f'{n}.json').is_file()
                 or (OUT_DIR / f'{n}.json').read_text() != t]
        extra = sorted(p.stem for p in OUT_DIR.glob('*.json') if p.stem not in docs)
        print(summary(docs))
        if drift or extra:
            print('DRIFT: ' + ', '.join(drift + extra))
            return 1
        print(f'OK: {len(docs)} fixtures byte-identical to {OUT_DIR.relative_to(ROOT)}')
        return 0
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for name, text in docs.items():
        (OUT_DIR / f'{name}.json').write_text(text)
    print(summary(docs))
    print(f'wrote {len(docs)} fixtures to {OUT_DIR.relative_to(ROOT)} (bank layout {LAYOUT}, '
          f'capacity {BANK_CAPACITY} B, slice {CHUNK_SIZE} B)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
