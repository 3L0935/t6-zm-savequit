"""Serialized cost of the common `craft` object on Mob and Origins.

Read-only: drives the repo's offline storage contract (tools/lib/savequit_contract.py)
and the re-extracted stock mapents. Reproduce from the repo root:

    python3 research/evidence/craftables-shared/measure.py

The two .ents paths below are scratch re-extractions (see stock-maps.md for the
OAT command); their SHA-256 are printed and must match research/craftables-shared.md §1.
"""
import hashlib, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'lib'))
from savequit_contract import ROWS, serialize, dump, MAX_CHUNKS, CHUNK_SIZE, VERSION  # noqa: E402

SCRATCH = '/home/elo/.hermes/profiles/researcher/cache/scratch'
ENTS = {
    'zm_prison': SCRATCH + '/prison-ents/maps/mp/zm_prison.d3dbsp.ents',
    'zm_tomb': SCRATCH + '/tomb-ents/maps/mp/zm_tomb.d3dbsp.ents',
}
CAP = MAX_CHUNKS * CHUNK_SIZE


def ents(path):
    raw = open(path, 'rb').read()
    txt = raw.decode('latin-1')
    rows = [dict(re.findall(r'"([^"]+)"\s+"([^"]*)"', b)) for b in re.findall(r'\{([^{}]*)\}', txt)]
    return hashlib.sha256(raw).hexdigest(), rows


def eid(e):
    # mod/_savequit_ids.gsc entity_id rule (label@origin in centi-units).
    label = e.get('script_flag') or e.get('target') or e.get('script_noteworthy') or 'entity'
    x, y, z = (float(v) for v in e['origin'].split())
    return f"{label}@{int(x * 100)}_{int(y * 100)}_{int(z * 100)}"


def late_state(asset, location, doors, debris, weapons, equipment, melee, tactical):
    state = {k: json.loads(d) for k, s, t, d in ROWS}
    state.update(launch={'asset': asset, 'mode': 'zclassic', 'location': location},
                 map=asset, round=38, timestamp=4294967, character='3', points=154320, kills=4123,
                 downs=3, headshots=1890,
                 perks=['specialty_armorvest', 'specialty_rof', 'specialty_fastreload',
                        'specialty_deadshot', 'specialty_grenadepulldeath'],
                 equipment=equipment, weapons=weapons, melee=melee,
                 origin=[-1234.125, 10123.5, 1336.875], angles=[0, -179.875, 0],
                 doors=doors, debris=debris, spawn_speed=1.75, spawn_delay=0.08,
                 solo_lives=3, solo_lives_given=0, solo_free_quickrevive=None,
                 buildables={'tables': [], 'carried': []}, deployed={'items': []},
                 offhand={'lethal': {'id': 'frag_grenade_zm', 'held': True, 'clip': 4, 'reserve': 0},
                          'tactical': {'id': tactical, 'held': True, 'clip': 1, 'reserve': 0},
                          'mine': {'id': 'claymore_zm', 'held': True, 'clip': 2, 'reserve': 0}},
                 emulated_perks=None)
    return state


def size(state, power):
    state['power'] = power
    return len(serialize(state))


# ---- the common craft object (craftables-shared.md §4) -------------------------
# Mob: 17 letters (shield 3, acid 3, key 1, plane 5, fuel 5), tables "shield acid",
# extension int keydoors (declared by the Mob header row).
craft_mob = {'pieces': 'CCCCCCHCCCCCCCHHF', 'tables': '21', 'keydoors': 31}
# Origins: 12 letters (drone 3, shield 3, gramophone 6), tables "drone shield",
# extension int drone (0 on its table or projected, 1 held), declared by the Origins header row.
craft_tomb = {'pieces': 'CCCCCCHHHHHH', 'tables': '20', 'drone': 1}
craft_tomb_fresh = {'pieces': 'FFFFFFFFFFFF', 'tables': '--', 'drone': 0}
# A per-map, named-key alternative for Origins (what a dedicated tomb.craft model would carry).
craft_tomb_named = {'drone': {'pieces': 'CCC', 'table': 2, 'held': 1}, 'shield': {'pieces': 'CCC', 'table': 0},
                    'gramophone': 'HHHHHH'}

print('schema version', VERSION, 'bank', CAP, 'bytes')
print('craft object, Mob (worst, prison-craftables §5.1 shape):', len(dump(craft_mob)))
print('craft object, Origins (late):', len(dump(craft_tomb)), '| fresh:', len(dump(craft_tomb_fresh)))
print('Origins per-map named alternative:', len(dump(craft_tomb_named)))
print('cost of the "craft" key + separator inside a world model:', len(dump({'craft': craft_tomb})) - len(dump(craft_tomb)) - 2 + 1)

# ---- Mob whole save, reproduced from prison-craftables §9.2 with the common shape ----
h, rows = ents(ENTS['zm_prison'])
print('\nzm_prison ents sha256', h)
doors = sorted({eid(e) for e in rows if e.get('targetname') == 'zombie_door'})
debris = sorted({eid(e) for e in rows if e.get('targetname') == 'zombie_debris'})
perk = {'iteration': 3, 'boxes': {b: 1 for b in ('sleight_on', 'electric_cherry_on', 'deadshot_on', 'doubletap_on', 'juggernog_on')}}
mob = late_state('zm_prison', 'prison', doors, debris,
                 [{'id': 'blundersplat_upgraded_zm', 'clip': 8, 'reserve': 168, 'upgrade': 1},
                  {'id': 'raygun_mark2_upgraded_zm', 'clip': 40, 'reserve': 280, 'upgrade': 1},
                  {'id': 'thompson_upgraded_zm', 'clip': 100, 'reserve': 300, 'upgrade': 1}],
                 ['alcatraz_shield_zm'], 'spoon_zm_alcatraz', 'upgraded_tomahawk_zm')
gen = {'model': 'generic.switch', 'version': 1, 'data': {'state': 'unknown'}}
pworld = {'model': 'prison.world', 'version': 1, 'data': {'perk': perk, 'craft': craft_mob}}
print('Mob doors', len(doors), 'debris', len(debris))
for nd in (0, 10, 14, 19):
    mob['doors'] = doors[:nd]
    print(f'  Mob doors {nd:2d}: v8 today {size(mob, gen)} | prison.world (perk+craft) {size(mob, pworld)}')

# ---- Origins whole save ------------------------------------------------------
h, rows = ents(ENTS['zm_tomb'])
print('\nzm_tomb ents sha256', h)
doors = sorted({eid(e) for e in rows if e.get('targetname') == 'zombie_door'})
debris = sorted({eid(e) for e in rows if e.get('targetname') == 'zombie_debris'})
print('Origins doors', len(doors), 'debris', len(debris), 'longest door id', max(map(len, doors)) if doors else 0)
# tomb.world v2 worst case, shape of tomb-staffs-s2.md §11 (S2 owns it; reproduced only to size it).
staffs_worst = {'g': [1, 6, 63, 1, 3, 3, 3, 3],
                'e': [[7, 3, 26, 2, 1, 20, 9, 90, 12, 120, 1, 3]] * 4,
                'r': [[1, 2, 12345.125, -2345.5, 345.25]] * 5,
                'i': [3, 3, 3]}
tworld_s2 = {'model': 'tomb.world', 'version': 2, 'data': {'gen': 63, 'lost': False, 'staffs': staffs_worst}}
tworld = {'model': 'tomb.world', 'version': 2, 'data': {'gen': 63, 'lost': False, 'staffs': staffs_worst, 'craft': craft_tomb}}
tworld_named = {'model': 'tomb.world', 'version': 2, 'data': {'gen': 63, 'lost': False, 'staffs': staffs_worst, 'craft': craft_tomb_named}}
print('tomb.world S2 worst', len(dump(tworld_s2)), '| + common craft', len(dump(tworld)),
      f'(+{len(dump(tworld)) - len(dump(tworld_s2))})', '| + per-map named craft', len(dump(tworld_named)),
      f'(+{len(dump(tworld_named)) - len(dump(tworld_s2))})')
tomb = late_state('zm_tomb', 'tomb', doors, debris,
                  [{'id': 'staff_fire_upgraded_zm', 'clip': 12, 'reserve': 120, 'upgrade': 1},
                   {'id': 'raygun_mark2_upgraded_zm', 'clip': 40, 'reserve': 280, 'upgrade': 1},
                   {'id': 'mp40_upgraded_zm', 'clip': 64, 'reserve': 192, 'upgrade': 1}],
                  ['tomb_shield_zm'], 'one_inch_punch_fire_zm', 'beacon_zm')
# A typical late object: four upgraded staffs, no revealed part pending, revive bookkeeping on one.
staffs_typical = {'g': [1, 1, 63, 1, 0, 0, 0, 0],
                  'e': [[5, 3, 26, 2, 1, 20, 9, 90, 12, 120, 1, 3]] + [[7, 3, 26, 2, 1, 20, 9, 90, 12, 120]] * 3,
                  'r': [], 'i': [0, 0, 0]}
tworld_s2_typ = {'model': 'tomb.world', 'version': 2, 'data': {'gen': 63, 'lost': False, 'staffs': staffs_typical}}
tworld_typ = {'model': 'tomb.world', 'version': 2, 'data': {'gen': 63, 'lost': False, 'staffs': staffs_typical, 'craft': craft_tomb}}
print('tomb.world S2 typical', len(dump(tworld_s2_typ)), '| + common craft', len(dump(tworld_typ)))
for nd, nb in ((0, 0), (3, 3), (7, 6)):
    tomb['doors'] = doors[:nd]
    tomb['debris'] = debris[:nb]
    print(f'  Origins doors {nd} debris {nb}: v8 today {size(tomb, gen)}'
          f' | S2 typical {size(tomb, tworld_s2_typ)} | + craft {size(tomb, tworld_typ)}'
          f' | S2 worst {size(tomb, tworld_s2)} | + craft {size(tomb, tworld)}')
print('\nbank capacity', CAP)
