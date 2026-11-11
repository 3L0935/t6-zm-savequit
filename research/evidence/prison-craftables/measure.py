"""Measure the serialized size of a late-game Mob solo save with prison.world.
Read-only: uses the repo's offline contract and the re-extracted Mob mapents."""
import json, re, sys
sys.path.insert(0, '/home/elo/github/t6-zm-savequit/.worktrees/t_9ffdb08e/tools/lib')
from savequit_contract import ROWS, serialize, dump, MAX_CHUNKS, CHUNK_SIZE, VERSION
ENTS = '/home/elo/.hermes/profiles/researcher/cache/scratch/prison-ents/maps/mp/zm_prison.d3dbsp.ents'
txt = open(ENTS, encoding='latin-1').read()
ents = [dict(re.findall(r'"([^"]+)"\s+"([^"]*)"', b)) for b in re.findall(r'\{([^{}]*)\}', txt)]
def eid(e):
    label = e.get('script_flag') or e.get('target') or e.get('script_noteworthy') or 'entity'
    x, y, z = (float(v) for v in e['origin'].split())
    return f"{label}@{int(x*100)}_{int(y*100)}_{int(z*100)}"
doors = sorted({eid(e) for e in ents if e.get('targetname') == 'zombie_door'})
debris = sorted({eid(e) for e in ents if e.get('targetname') == 'zombie_debris'})
print('doors', len(doors), 'debris', len(debris), 'longest door id', max(map(len, doors)))
state = {k: json.loads(d) for k, s, t, d in ROWS}
state.update(launch={'asset': 'zm_prison', 'mode': 'zclassic', 'location': 'prison'},
    map='zm_prison', round=38, timestamp=4294967, character='3', points=154320, kills=4123, downs=3, headshots=1890,
    perks=['specialty_armorvest', 'specialty_rof', 'specialty_fastreload', 'specialty_deadshot', 'specialty_grenadepulldeath'],
    equipment=['alcatraz_shield_zm'],
    weapons=[{'id': 'blundersplat_upgraded_zm', 'clip': 8, 'reserve': 168, 'upgrade': 1},
             {'id': 'raygun_mark2_upgraded_zm', 'clip': 40, 'reserve': 280, 'upgrade': 1},
             {'id': 'thompson_upgraded_zm', 'clip': 100, 'reserve': 300, 'upgrade': 1}],
    melee='spoon_zm_alcatraz', origin=[-1234.125, 10123.5, 1336.875], angles=[0, -179.875, 0],
    doors=doors, debris=debris, spawn_speed=1.75, spawn_delay=0.08,
    solo_lives=3, solo_lives_given=0, solo_free_quickrevive=None,
    buildables={'tables': [], 'carried': []}, deployed={'items': []},
    offhand={'lethal': {'id': 'frag_grenade_zm', 'held': True, 'clip': 4, 'reserve': 0},
             'tactical': {'id': 'upgraded_tomahawk_zm', 'held': True, 'clip': 1, 'reserve': 0},
             'mine': {'id': 'claymore_zm', 'held': True, 'clip': 2, 'reserve': 0}},
    emulated_perks=None)
perk = {'iteration': 3, 'boxes': {b: 1 for b in ('sleight_on', 'electric_cherry_on', 'deadshot_on', 'doubletap_on', 'juggernog_on')}}
craft_full = {'shield': {'pieces': 'CCC', 'table': 'open_table@1335_9727_1600'},
              'acid': {'pieces': 'CCC', 'table': 'open_table@3363_9393_1392'},
              'key': 'H', 'doors': [1, 2, 3, 4, 5], 'plane': 'CCCCC', 'fuel': 'CCHHF'}
afterlife_ghost = {'state': 'ghost', 'forever_solo': 1, 'round_offset': 12, 'deaths': 3,
    'ghost': {'keep_perks': 1, 'mana': 137.5, 'corpse': [-1234.125, 10123.5, 1336.875], 'corpse_angles': [0, -179.875, 0]}}
def size(power, extra_row=None):
    state['power'] = power
    base = serialize(state)
    n = len(base)
    if extra_row is not None:
        n += len(dump(['afterlife', extra_row])) + 1  # ',' + row
    return n
gen = {'model': 'generic.switch', 'version': 1, 'data': {'state': 'unknown'}}
shock = {'model': 'prison.perk_shockbox', 'version': 1, 'data': perk}
world = {'model': 'prison.world', 'version': 1, 'data': {'perk': perk, 'craft': craft_full}}
cap = MAX_CHUNKS * CHUNK_SIZE
print('schema version', VERSION, 'cap bytes', cap)
for name, p, a in (('v8 today (generic.switch)', gen, None),
                   ('afterlife design (prison.perk_shockbox + afterlife ghost row)', shock, afterlife_ghost),
                   ('this design (prison.world perk+craft + afterlife ghost row)', world, afterlife_ghost)):
    n = size(p, a)
    print(f'{name}: {n} bytes, margin {cap - n}')
print('craft part alone:', len(dump(craft_full)), 'bytes; perk part alone:', len(dump(perk)))
print('prison.world minus prison.perk_shockbox:', len(dump(world)) - len(dump(shock)))

print('--- per-field breakdown (v8 today)')
state['power'] = gen
for k, s, t, d in ROWS:
    print(f'{k:24s}{len(dump([k, state[k]])):5d}')
print(doors[:3])
# Minimal-door variant: how many doors fit today
for nd in (0, 5, 10, 14, 19):
    state['doors'] = doors[:nd]
    print('doors', nd, 'v8 today', size(gen), 'this design', size(world, afterlife_ghost), 'this design alive', size(world, {'state': 'alive', 'forever_solo': 1, 'round_offset': 12, 'deaths': 3, 'ghost': None}))

print('--- compact prison.world')
craft_c = {'pieces': 'CCCCCCHCCCCCCCHHF', 'tables': '21', 'keydoors': 31}
perk_c = {'iteration': 3, 'boxes': '11111'}
world_c = {'model': 'prison.world', 'version': 1, 'data': {'perk': perk_c, 'craft': craft_c}}
world_c_verbose_perk = {'model': 'prison.world', 'version': 1, 'data': {'perk': perk, 'craft': craft_c}}
print('craft compact', len(dump(craft_c)), 'world compact', len(dump(world_c)), 'world (perk as t_2f692f41)', len(dump(world_c_verbose_perk)), 'generic.switch', len(dump(gen)), 'perk_shockbox', len(dump(shock)))
alive = {'state': 'alive', 'forever_solo': 1, 'round_offset': 12, 'deaths': 3, 'ghost': None}
for nd in (0, 10, 13, 14, 15, 19):
    state['doors'] = doors[:nd]
    print('doors', nd, '| v8 today', size(gen), '| +afterlife(alive)+shockbox', size(shock, alive), '| +afterlife(alive)+world compact', size(world_c_verbose_perk, alive), '| ghost', size(world_c_verbose_perk, afterlife_ghost))
