"""Shared harness for the offline GSC differential tests.

Node supplies only language/builtin shims; JSON, SHA, framing, validation and
slot algorithms execute from mod/*.gsc.
"""
import json
import subprocess
import unittest
from pathlib import Path

from savequit_contract import DECLARED_VALUE_CAP, ROWS, declarations, decode_token, write_call

ROOT = Path(__file__).resolve().parents[2]


# A current-registry save observed with no offhand identity at all. A missing
# row (None) is a pre-v7 legacy payload, named `offhand` by the restore.
EMPTY_OFFHAND = {'lethal': None, 'tactical': None, 'mine': None}
# A v10 pacing row from a world that runs none of the three stock systems.
EMPTY_PACING = {'box': None, 'drops': None, 'dogs': None, 'leapers': None}


def state(map='zm_test', **changes):
    result = {key: json.loads(default) for key, source, kind, default in ROWS}
    result.update(launch={'asset': map, 'mode': 'zclassic', 'location': 'transit'})
    result.update(map=map, round=23, timestamp=1793300000, character='test_character',
                  points=12540, perks=['p'], equipment=['e'],
                  weapons=[{'id': 'w', 'clip': 17, 'reserve': 123, 'upgrade': 1}, None, None],
                  origin=[-123.125, 2048.5, 72], angles=[0, 179.875, 0],
                  doors=['d'], power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}}, craftables={'c': False})
    result.update(solo_lives=0, solo_lives_given=0)
    # A current-registry fixture always carries the observed deployed row; a
    # missing row is a pre-v5 legacy payload, never assumed empty.
    result.update(deployed={"items": []}, offhand=dict(EMPTY_OFFHAND))
    result.update(changes)
    return result


def tokens(keys):
    return {k: write_call(k, v)[2] for k, v in keys.items()}



STOCK_ORACLE_OPS = frozenset({'transit_stock', 'transit_runtime'})
# Extracted PC stock bodies consumed by tools/lib/turbine_stock_fixture.js to
# build the transit stock oracle. `artifacts/` is gitignored and lives only in
# the primary checkout, so a fresh git worktree has neither tree.
STOCK_ORACLE_TREES = ('artifacts/pc-round-source-recovered/source/patch_zm',
                      'artifacts/deployed-replay-transit/source/zm_transit_patch')
# One-step rebuild of both trees (tools/regen_stock_oracle.py ORACLES).
STOCK_ORACLE_COMMAND = 'python3 tools/regen_stock_oracle.py'


def stock_oracle_missing():
    """Skip reason when an extracted stock tree is absent, else None.

    Returns the reason naming the missing paths and the uncommitted symlink
    that restores them from the primary checkout, so a red-free run is never
    mistaken for a regression and the fix is one command away.
    """
    missing = [tree for tree in STOCK_ORACLE_TREES if not (ROOT / tree).is_dir()]
    if not missing:
        return None
    return ('extracted stock oracle tree absent: ' + ', '.join(missing) +
            '; rebuild both from the game fastfiles with `' + STOCK_ORACLE_COMMAND +
            '` (in a git worktree, `ln -s ../../artifacts artifacts` reuses the '
            "primary checkout's trees instead)")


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
        if request.get('op') in STOCK_ORACLE_OPS:
            # Narrow, per-request skip: only the ops that execute the extracted
            # stock bodies stop here, and only when the tree is actually gone.
            # A broken tree (present but wrong) still runs and red-fails.
            reason = stock_oracle_missing()
            if reason:
                self.skipTest(reason)
        self.node.stdin.write(json.dumps(request, allow_nan=False) + '\n')
        self.node.stdin.flush()
        line = self.node.stdout.readline()
        self.assertTrue(line, 'offline runner exited')
        return json.loads(line)

    def sequence(self, actions, keys=None):
        result = self.run_gsc(op='sequence', actions=actions, keys=keys or {})
        for key, value in result['writes']:
            self.assertIn(key, declarations())
            self.assertLessEqual(len(value), DECLARED_VALUE_CAP)
            decode_token(value)
        return result


def world():
    """Synthetic TranZit-shaped world. Values are fixtures, not map claims."""
    return {
        'map': 'zm_transit',
        'time': 1234567,
        'player': {
            'lives': 0, 'characterindex': 2, 'score': 12540, 'kills': 313, 'downs': 2,
            'headshots': 127, 'origin': [-4835.125, -7493.5, -15],
            'angles': [0, 179.875, 0],
            'perks': ['specialty_armorvest', 'specialty_fastreload'],
            'primaries': ['ak74u_zm', 'pnz_zm_up'],
            'ammo': {'ak74u_zm': [17, 123], 'pnz_zm_up': [3, 0]},
            'held': ['riotshield_zm', 'bowie_knife_zm'],
        },
        'level': {
            'solo_lives_given': 0, 'round_number': 23,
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
    result.update(buildables={"tables": [], "carried": []})
    result.update(deployed={"items": []}, offhand=dict(EMPTY_OFFHAND), pacing=dict(EMPTY_PACING))
    result.update(solo_lives=0, solo_lives_given=0)
    result.update(
        launch={'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'},
        map='zm_transit', round=23, timestamp=1234567, character='2',
        points=12540, kills=313, downs=2, headshots=127,
        perks=['specialty_armorvest', 'specialty_fastreload'],
        equipment=['riotshield_zm'],
        weapons=[{'id': 'ak74u_zm', 'clip': 17, 'reserve': 123, 'upgrade': 0},
                 {'id': 'pnz_zm_up', 'clip': 3, 'reserve': 0, 'upgrade': 1}, None],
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
        launch={'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'},
        map='zm_transit', round=10, timestamp=1234567, character='2',
        points=5400, kills=120, downs=1, headshots=30,
        perks=['specialty_armorvest'], equipment=['riotshield_zm'],
        weapons=[{'id': 'ak74u_zm', 'clip': 17, 'reserve': 123, 'upgrade': 1}, None, None],
        melee='bowie_knife_zm',
        origin=[-4835.125, -7493.5, -15], angles=[0, 179.875, 0], zone='',
        doors=['OnGasDoorGar@-483500_-749300_-1500'],
        debris=['junk@100_100_100'],
        power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'unbuilt'}}, craftables={}, wonder_quest={},
        spawn_speed=1.15, spawn_delay=1.197474)
    result.update(solo_lives=0, solo_lives_given=0, deployed={"items": []},
                  offhand=dict(EMPTY_OFFHAND), pacing=dict(EMPTY_PACING))
    result.update(changes)
    return result


def restore_world():
    return {
        'map': 'zm_transit', 'time': 1000,
        'player': {'lives': 0, 'characterindex': 2, 'score': 0, 'kills': 0, 'downs': 0,
                   'headshots': 0, 'origin': [0, 0, 0], 'angles': [0, 0, 0],
                   'perks': [], 'primaries': [], 'ammo': {}, 'held': []},
        'level': {'solo_lives_given': 0, 'round_number': 1, 'first_round': 1, 'zombie_move_speed': 1,
                  'zombie_melee_weapon_player_init': 'knife_zm',
                  'zombie_vars': {'zombie_spawn_delay': 2}},
        'doors': [
            {'script_flag': 'OnGasDoorGar', 'target': 'g1',
             'origin': [-4835, -7493, -15], '_door_open': 0,
             'doors': [{'id': 'leaf', 'classname': 'script_brushmodel', 'script_string': 'move', 'origin': [0, 0, 0], 'script_vector': [0, 0, 10]}]},
            {'script_flag': 'OnGasDoorGar', 'target': 'g1',
             'origin': [-4836, -7493, -15], '_door_open': 0},
            {'script_flag': 'Untouched', 'target': 'g2',
             'origin': [0, 0, 0], '_door_open': 0},
        ],
        'debris': [{'script_flag': 'junk', 'origin': [1, 1, 1], 'zombie_cost': 750},
                   {'script_flag': 'solid', 'origin': [2, 2, 2], 'zombie_cost': 750}],
    }


# The five Nuketown machines in payload order, and a stock-shaped solo draw:
# the revive on a `solo_revive` key (1..4), the others on four of the six other
# keys (5..10), all lifted 8000 units with their trigger off (NP:327-356).
NUKETOWN_PERKS = ['specialty_quickrevive', 'specialty_fastreload', 'specialty_rof',
                  'specialty_armorvest', 'specialty_weapupgrade']
NUKETOWN_DRAW = {'specialty_quickrevive': 1, 'specialty_fastreload': 5, 'specialty_rof': 6,
                 'specialty_armorvest': 7, 'specialty_weapupgrade': 8}


def nuketown_machines(**changes):
    spec = {'draw': dict(NUKETOWN_DRAW), 'flag': 0, 'blackscreen': 1}
    spec.update(changes)
    return spec


def nuketown_payload(machines=None):
    """nuketown.world v1; machines maps perk -> (landed, loc), default the draw, none landed."""
    machines = machines or {perk: (0, loc) for perk, loc in NUKETOWN_DRAW.items()}
    return {'model': 'nuketown.world', 'version': 1, 'data': {'machines': [
        {'perk': perk, 'landed': machines[perk][0], 'loc': machines[perk][1]}
        for perk in NUKETOWN_PERKS]}}
