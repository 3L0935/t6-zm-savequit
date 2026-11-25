"""The shared `_zm_craftables` layer on Mob of the Dead: capture, plan, replay.

Designs (read in place, not restated): research/craftables-shared.md §8 (the
common test names) and research/prison-craftables.md §10 (PC T8, T9, T13, T14,
T19, T23, the Mob-only tests). The tests execute the real registry, the Mob
adapter (mod/_savequit_prison.gsc), the layer (_savequit_craft*.gsc), the Mob
hooks (_savequit_prison_craft.gsc) and the core restore through the offline
runner, on tools/lib/craftables_stock_fixture.js, a Mob world that runs the
EXTRACTED stock bodies of _zm_craftables.gsc and zm_alcatraz_craftables.gsc
(player_take_piece, player_craft, the open prompt, onpickup_*, oncrafted_plane,
onfullycrafted_*). They are not device acceptance: research/craftables-shared.md
§9 lists the device experiments that remain.

Every test runs on the Mob header row only: the Origins rows (drone, shield,
gramophone) and the tests marked "Origins only" in craftables-shared.md §8
(`craft_precraft_validate_sets_pickup_trig`, `tomb_drone_*`,
`tomb_gramophone_crafted_records_replayed`) arrive with the tomb table of the
S2 card (research/tomb-staffs-s2.md §10), outside this card's scope (R8). The
Origins half of `craft_capture_refuses_not_shared` (a gem in
`current_craftable_piece` must not refuse) is exercised here with a non-row
piece held: the rule only reads row pieces.

Mutants (SQ_OFFLINE_MUTATION, CraftMutationTests) remove or invert one guard
each and run the case it protects; each must turn red.

The Mob adapter is one adapter for the craftables and the afterlife lane
(research/prison-afterlife.md): every world here is the combined Mob world
(the craftables fixture plus the afterlife fixture `prison`, alive, every
perk box off, the same iteration and cap), and every save carries
`prison.world` v1 {perk, craft} (research/prison-craftables.md §9.1) and a v9
`afterlife` row.
"""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from gsc_testkit import GSCRunner, restore_state, restore_world

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / 'mod'
STOCK = ROOT / 'artifacts/map-compatibility/source/zm_prison_patch/maps/mp/zm_alcatraz_craftables.gsc'
LAYER = '_savequit_craft.gsc'
REPLAY = '_savequit_craft_replay.gsc'
FORMAT = '_savequit_craft_format.gsc'
MOB = '_savequit_prison_craft.gsc'
ADAPTER = '_savequit_prison.gsc'
WORLD = '_savequit_prison_world.gsc'
LAUNCH = {'asset': 'zm_prison', 'mode': 'zclassic', 'location': 'prison'}
KEYS = {'sq_ready': '1', 'mapname': 'zm_prison'}
DVARS = {'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'prison'}
# Table order: shield(3) packasplat(3) quest_key1(1) plane(5) refuelable_plane(5).
FRESH = 'FFFFFFFFFFFFNNNNN'

SHIELD = [['take', 'alcatraz_shield_zm', p] for p in ('dolly', 'door', 'clamp')]
ACID = [['take', 'packasplat', p] for p in ('case', 'fuse', 'blood')]
KEY_DOOR5 = [['take', 'quest_key1', 'p6_zm_al_key'], ['door', 5]]
# The solo carry: shield crafted on open table 1, two acid pieces, the key,
# key door 5, the steering and the engine, all held at once.
CARRY = SHIELD + [['craft', 'alcatraz_shield_zm', 1]] + ACID[:2] + KEY_DOOR5 + \
    [['take', 'plane', 'steering'], ['take', 'plane', 'engine']]
# The acid kit crafted (persistent 0: its open table leaves the registry), the
# plane partly crafted on its fixed table, the cloth held.
ACID_PLANE = ACID + [['craft', 'packasplat', 0]] + KEY_DOOR5 + \
    [['take', 'plane', 'engine'], ['take', 'plane', 'steering'], ['craft', 'plane'],
     ['take', 'plane', 'cloth']]

# Unknown live state -> refusal before the first mutation (craftables-shared
# §3.2 expectations, #7; §6.1 #9 for every pointer the replay runs).
# name -> (fixture changes, label)
UNKNOWN = {
    'need_all': ([{'op': 'craftable', 'name': 'alcatraz_shield_zm', 'field': 'need_all_pieces', 'value': 0}],
                 'craft-live-mismatch:alcatraz_shield_zm.need_all'),
    'persistent': ([{'op': 'stub', 'name': 'alcatraz_shield_zm', 'field': 'persistent', 'value': 0}],
                   'craft-live-mismatch:alcatraz_shield_zm.persistent'),
    'instances': ([{'op': 'piecestub', 'name': 'plane', 'piece': 'engine', 'field': 'generated_instances', 'value': 2}],
                  'craft-live-mismatch:plane.instances'),
    'oncrafted': ([{'op': 'callback', 'name': 'plane', 'field': 'oncrafted'}], 'craft-callback-unknown:plane.cloth'),
    'onfullycrafted': ([{'op': 'craftable_callback', 'name': 'plane', 'field': 'onfullycrafted'}],
                       'craft-callback-unknown:plane.onfullycrafted'),
    'onbuyweapon': ([{'op': 'craftable_callback', 'name': 'alcatraz_shield_zm', 'field': 'onbuyweapon'}],
                    'craft-callback-unknown:alcatraz_shield_zm.onbuyweapon'),
    # A row that names no callback expects none (packasplat buys nothing).
    'onbuyweapon_none': ([{'op': 'craftable_callback', 'name': 'packasplat', 'field': 'onbuyweapon'}],
                         'craft-callback-unknown:packasplat.onbuyweapon'),
    'prompt': ([{'op': 'open_prompt', 'index': 1}], 'craft-callback-unknown:open_table.prompt'),
}


def prison_world(**cfg):
    value = restore_world()
    value['map'] = 'zm_prison'
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['player']['held'] = ['knife_zm']
    player = cfg.pop('player', None)
    if player:
        value['player'].update(player)
    value['craftables'] = cfg
    # The afterlife fixture of the same Mob world owns the quest iteration and
    # the cap (gsc_offline.js makeWorld applies it last): it mirrors the
    # craftables fixture's.
    # `prison_solo` overrides the live cap alone (a craft registration
    # mismatch under the save's own cap).
    prison = {'solo': cfg.pop('prison_solo', 0 if cfg.get('forever_solo') == 0 else 1)}
    if 'iteration' in cfg and cfg['iteration'] is None:
        prison['unset_level'] = ['n_quest_iteration_count']
    else:
        prison['iteration'] = cfg.get('iteration', 1)
    value['prison'] = prison
    return value


# The `perk` part of a fresh Mob world (prison_afterlife_tests.perk()):
# iteration 1, every perk box off, no other box lit.
PERK = {'iteration': 1, 'boxes': {p: 0 for p in ('sleight_on', 'electric_cherry_on', 'deadshot_on',
                                                 'doubletap_on', 'juggernog_on')}, 'others': []}


def world_node(pieces=FRESH, tables='--', keydoors=0, extra=None, perk=None, quest=None):
    """prison.world v1 {perk, craft}; v2 {perk, craft, quest} when `quest` is
    given (research/prison-quest.md §5). The capture writes v2."""
    data = {'perk': json.loads(json.dumps(perk or PERK)),
            'craft': {'pieces': pieces, 'tables': tables, 'keydoors': keydoors}}
    if quest is not None:
        data['quest'] = dict(quest)
    if extra:
        data.update(extra)
    return {'model': 'prison.world', 'version': 2 if quest is not None else 1, 'data': data}


# The quest part the craft fixture's Mob world captures: nothing played.
CAPTURED_QUEST = {'generator': 0, 'wolves': '000', 'gondola': 0, 'brutus': [0, 0, 5]}


def saved_state(power=None, **changes):
    saved = restore_state(map='zm_prison', launch=dict(LAUNCH),
                          power=power if power is not None else world_node(),
                          craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []},
                          afterlife={'forever_solo': 1, 'round_offset': 0, 'deaths': 0})
    saved['weapons'][0]['upgrade'] = 0
    saved['equipment'] = []  # the shield is a grant row; others are not Mob's
    saved.update(changes)
    return saved


def named(out, name):
    return [c for c in out['calls'] if c[0] == name]


def events(out, kind):
    return [e[1] for e in out['craft']['events'] if e[0] == kind]


def code(name):
    return '\n'.join(line.split('//', 1)[0] for line in (MOD / name).read_text().splitlines())


class CraftCase(GSCRunner):
    def capture(self, **cfg):
        return self.run_gsc(op='craft_capture', world=prison_world(**cfg),
                            keys=dict(KEYS), launch_dvars=dict(DVARS))['result']

    def transaction(self, saved, ticks=None, **cfg):
        request = dict(op='transaction', world=prison_world(**cfg), state=saved,
                       keys=dict(KEYS, sq_intent='resume'), launch_dvars=dict(DVARS))
        if ticks:
            request['ticks'] = ticks
        return self.run_gsc(**request)

    def fmt(self, **request):
        return self.run_gsc(op='craft_format', **request)['result']

    # The state a played world captures, through the real capture path.
    def played(self, play, **cfg):
        out = self.capture(play=play, **cfg)
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['extension_id'], 'prison')
        return out

    # Capture a played world, restore it on a fresh one, check it replayed.
    def restore(self, play, **cfg):
        captured = self.played(play)
        out = self.transaction(captured['state'], **cfg)
        self.check_replayed(out, captured)
        return captured, out

    def check_refused(self, out, label):
        self.assertIsNone(out['state'], out)
        self.assertEqual(out['error'], 'prison: ' + label)

    # A restore that replayed, read back, and ended in the saved craftables.
    def check_replayed(self, out, captured):
        self.assertFalse(out.get('suspended'), out)
        self.assertEqual(out['steps'][0], ['map_start', 1], out.get('failure_error') or out['error'])
        self.assertIn('craftables', out['report']['restored'])
        craft = out['craft']
        for key in ('letters', 'ledger', 'open', 'doors', 'found', 'machine', 'iteration'):
            self.assertEqual(craft[key], captured['craft'][key], key)
        self.assertFalse([k for k in out['report']['skipped'] if 'craft' in k], out['report'])

    # The replay ran and a step or the readback (§3.3 step 9) found the
    # world off the save: named, terminal, the level exits (design §8
    # craft_readback_terminal; the round gate stays held, the request
    # suspends on the exit).
    def check_terminal(self, out, detail):
        self.assertIn('unrecoverable', out['failure_error'] or '', out['trace'])
        self.assertEqual(out['exits'], ['exitlevel'], out['trace'])
        self.assertIn('prison: craft-readback:' + detail, out['trace'])

    # One READBACK case: the save restores cleanly, then with its knob the
    # restore ends terminal on the named detail.
    def check_readback(self, name):
        play, knobs, detail = READBACK[name]
        captured = self.played(play)
        self.check_replayed(self.transaction(captured['state']), captured)
        self.check_terminal(self.transaction(captured['state'], **knobs), detail)

    # A prison.world envelope with another `version`: the parser names it,
    # and when the codec's map_state row admits it (a natural > 0,
    # _savequit_codec.gsc:139) the restore refuses it untouched.
    def check_version(self, version):
        node = world_node()
        node['version'] = version
        out = self.fmt(world_node=node)
        self.assertIsNone(out['world'])
        self.assertEqual(out['error'], 'prison: refuse:craft-bad-shape:prison.world version')
        if isinstance(version, int) and version > 0:
            self.check_untouched(self.transaction(saved_state(power=node)),
                                 'refuse:craft-bad-shape:prison.world version')

    # One PLAYED world: it restores, keeps its stubs, and reports exactly its
    # named craft omissions.
    def check_played(self, name):
        captured, out = self.restore(PLAYED[name])
        self.assertEqual(sorted(out['craft']['stubs']), sorted(captured['craft']['stubs']))
        omitted = sorted(u for u in out['report']['unsupported'] if u.startswith(('craft:', 'prison-craft:')))
        self.assertEqual(omitted, OMISSIONS[name])

    # One UNKNOWN case: a save that crafts the shield on an open table and
    # holds it (EQUIP: the prompt, player_craft and the serve loop's
    # onbuyweapon would all run) is refused untouched on that world.
    def check_unknown(self, name):
        changes, label = UNKNOWN[name]
        self.check_untouched(self.transaction(self.played(EQUIP)['state'], changes=changes), 'refuse:' + label)

    # Refused before the first mutation: no write of any kind; only the
    # read-only lookups may appear.
    def check_untouched(self, out, label, letters=FRESH):
        self.assertFalse(out.get('suspended'), out)
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out)
        self.assertIn('prison: ' + label, out['failure_error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual([c for c in out['calls'] if c[0] != 'getfunction'], [])
        self.assertEqual(out['craft']['letters'], letters)
        self.assertEqual(out['craft']['events'], [])
        self.assertFalse(out['exits'])

    # Run one request against the mod source carrying one mutation; a runner
    # that died mid-request is the device's script error and is kept as the
    # evidence (tomb_tests.TombCase.mutated).
    def mutated(self, file, old, new, request):
        self.assertEqual((MOD / file).read_text().count(old), 1, 'mutation fragment drifted: ' + old)
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        stderr = tempfile.TemporaryFile(mode='w+')
        previous = self.node
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=stderr, text=True,
                                     env=env)
        try:
            try:
                return request()
            except (AssertionError, BrokenPipeError, json.JSONDecodeError):
                # A live runner means a genuine assertion; only a dead one is
                # the script error. Never wait on a live runner (it would sit
                # on its stdin until the timeout).
                try:
                    code = self.node.wait(timeout=2)
                except subprocess.TimeoutExpired:
                    code = None
                if code is None or code == 0:
                    raise
                stderr.seek(0)
                return {'crashed': '\n'.join(line for line in stderr.read().splitlines() if 'Error' in line)}
        finally:
            stderr.close()
            if self.node.stdin and not self.node.stdin.closed:
                try:
                    self.node.stdin.close()
                except BrokenPipeError:
                    pass
            self.node.wait(timeout=10)
            self.node.stdout.close()
            self.node = previous


def stock_registration():
    """{craftable: (pieces in add_craftable_piece order, need_all, persistent)}
    read from the extracted zm_alcatraz_craftables.gsc (-1 = not set)."""
    text = STOCK.read_text()
    out, var_piece, struct_name, name = {}, {}, {}, None
    for line in text.splitlines():
        m = re.match(r'\s*craftable_name = "(\w+)";', line)
        if m:
            name = m.group(1)
        m = re.match(r'\s*(\w+) = generate_zombie_craftable_piece\( craftable_name, "(\w+)"', line)
        if m:
            var_piece[m.group(1)] = m.group(2)
        m = re.match(r'\s*(\w+)\.name = craftable_name;', line)
        if m and name:
            struct_name[m.group(1)] = name
        m = re.match(r'\s*(\w+) add_craftable_piece\( (\w+) \);', line)
        if m and m.group(1) in struct_name:
            out.setdefault(struct_name[m.group(1)], [[], 0, -1])[0].append(var_piece[m.group(2)])
    # include_key_craftable(name, model): its one piece is named by its model
    # (generate_zombie_craftable_piece with an undefined piece name).
    for key, model in re.findall(r'include_key_craftable\( "(\w+)", "(\w+)" \)', text):
        out[key] = [[model], -1, -1]
    for craftable, args in re.findall(r'add_zombie_craftable\( "(\w+)"([^;]*)\);', text):
        parts = [a.strip() for a in args.split(',')]
        if craftable in out and out[craftable][1] != -1:
            out[craftable][1] = 1 if len(parts) > 5 and parts[5] == '1' else 0
    for craftable, persistent in re.findall(
            r'craftable_trigger_think\( "\w+", "(\w+)", "\w+", [^,]+, 1, (\d) \)', text):
        if craftable in out:
            out[craftable][2] = int(persistent)
    return {k: (tuple(v[0]), v[1], v[2]) for k, v in out.items()}


def mod_rows():
    text = (MOD / '_savequit_craft_rows.gsc').read_text()
    return {name: (tuple(pieces.split(';')), int(need_all), int(persistent))
            for name, pieces, need_all, persistent in re.findall(
                r'row\(t, "zm_prison", "(\w+)", "([\w;]+)", "\w+", (-?\d), (-?\d)\)', text)}


class CraftFormatTests(CraftCase):
    """craft_format_roundtrip, craft_format_rejects (#5),
    craft_world_models_keep_power_row (§7.1; PC T1, T2, T21)."""

    VALID = [(FRESH, '--', 0), ('CCCHHFHFHFHFNNNNN', '1-', 16), ('FFFCCCHHCFCFNNNNN', '-0', 16),
             ('CCCCCCHCCCCCNNNNN', '20', 31), ('CCCCCCHCCCCCFFFFF', '01', 31),
             ('HHHFFFFFFFFFNNNNN', '--', 0), ('CCCFFFHFFHFFNNNNN', '2-', 1)]

    def test_craft_format_roundtrip(self):
        for pieces, tables, ext in self.VALID:
            with self.subTest(pieces=pieces, tables=tables):
                out = self.fmt(build={'pieces': pieces, 'tables': tables, 'ext': ext})
                node = {'pieces': pieces, 'tables': tables, 'keydoors': ext}
                self.assertEqual(out['built'], node)
                self.assertEqual(out['size'], len(json.dumps(node, separators=(',', ':'))))
                back = self.fmt(node=out['built'])
                self.assertEqual(back['error'], '')
                self.assertEqual(back['parsed'], {'pieces': pieces, 'tables': tables, 'ext': ext})
                self.assertEqual(self.fmt(world_node=world_node(pieces, tables, ext))['world'], node)
        # A played world, through the real capture, reads back the same way.
        for play in (CARRY, ACID_PLANE):
            craft = self.played(play)['state']['power']['data']['craft']
            self.assertEqual(self.fmt(node=craft)['parsed'],
                             {'pieces': craft['pieces'], 'tables': craft['tables'], 'ext': craft['keydoors']})

    BAD = {
        'short': {'pieces': FRESH[:-1], 'tables': '--', 'keydoors': 0},
        'alphabet': {'pieces': 'X' + FRESH[1:], 'tables': '--', 'keydoors': 0},
        'N on a non-late row': {'pieces': 'N' + FRESH[1:], 'tables': '--', 'keydoors': 0},
        'mixed N on the late row': {'pieces': FRESH[:12] + 'FNNNN', 'tables': '--', 'keydoors': 0},
        'CHC on a need_all row': {'pieces': 'CHC' + FRESH[3:], 'tables': '--', 'keydoors': 0},
        'C on a table-less row': {'pieces': FRESH[:6] + 'C' + FRESH[7:], 'tables': '--', 'keydoors': 0},
        'table without CCC': {'pieces': FRESH, 'tables': '1-', 'keydoors': 0},
        'CCC without table': {'pieces': 'CCC' + FRESH[3:], 'tables': '--', 'keydoors': 0},
        'two equal tables': {'pieces': 'CCCCCC' + FRESH[6:], 'tables': '11', 'keydoors': 0},
        'table out of range': {'pieces': 'CCC' + FRESH[3:], 'tables': '3-', 'keydoors': 0},
        'ext out of range': {'pieces': FRESH, 'tables': '--', 'keydoors': 32},
        'ext negative': {'pieces': FRESH, 'tables': '--', 'keydoors': -1},
        'foreign ext key': {'pieces': FRESH, 'tables': '--', 'gen': 0},
        'null': {'pieces': None, 'tables': '--', 'keydoors': 0},
        'extra key': {'pieces': FRESH, 'tables': '--', 'keydoors': 0, 'x': 1},
        'not an object': [],
    }

    def test_craft_format_rejects(self):
        for name, node in sorted(self.BAD.items()):
            with self.subTest(name):
                out = self.fmt(node=node)
                self.assertIsNone(out['parsed'], out)
                self.assertTrue(out['error'].startswith('prison: refuse:craft-bad-shape:'), out['error'])

    def test_craft_format_rejects_saved_implications(self):
        # PC V1 implications (plan side, ext_shape) and the shield id held
        # without its craft: refused at plan time, nothing mutated.
        cases = {'keydoors without the key': world_node(FRESH, '--', 1),
                 'steering without door 5': world_node('FFFFFFHFFFHFNNNNN', '--', 0),
                 'fuel before the plane': world_node('FFFFFFHFFFFFFFFFF', '--', 0)}
        for name, power in cases.items():
            with self.subTest(name):
                out = self.transaction(saved_state(power=power))
                self.check_untouched(out, 'refuse:craft-bad-shape:')
        out = self.transaction(saved_state(equipment=['alcatraz_shield_zm']))
        self.check_untouched(out, 'refuse:craft-bad-shape:equipment alcatraz_shield_zm')

    def test_saved_iteration_bounds_the_fuel_and_the_plane(self):
        # PC §5.2 V1: fuel NNNNN iff the perk part's iteration is 1, and
        # iteration >= 2 implies the plane crafted. The craft part never stores
        # the iteration (§7): the plan reads the perk part's.
        lit = dict.fromkeys(PERK['boxes'], 1)
        flown = world_node('FFFFFFHCCCCCFFFFF', '--', 16)  # perk part: iteration 1
        cases = {
            'fuel spawned at iteration 1': (flown, 'refuelable_plane'),
            'no fuel at iteration 2': (world_node('FFFFFFHCCCCCNNNNN', '--', 16,
                                                  perk={'iteration': 2, 'boxes': lit, 'others': []}), 'refuelable_plane'),
            'plane not crafted at iteration 3': (world_node('FFFFFFHCCCCHNNNNN', '--', 16,
                                                            perk={'iteration': 3, 'boxes': lit, 'others': []}), 'plane'),
        }
        for name, (power, rule) in cases.items():
            with self.subTest(name):
                out = self.transaction(saved_state(power=power))
                self.check_untouched(out, 'refuse:craft-bad-shape:' + rule)
        # A pre-merge {craft} save holds no perk part: its iteration is
        # unknown and only the iteration-free rules apply.
        pre_merge = json.loads(json.dumps(flown))
        del pre_merge['data']['perk']
        out = self.transaction(saved_state(power=pre_merge))
        self.assertNotIn('craft-bad-shape', out.get('failure_error') or '', out)
        self.assertIn('prison:machines-unobserved', out['report']['unsupported'])

    def test_craft_world_models_keep_power_row(self):
        craft = {'pieces': FRESH, 'tables': '--', 'keydoors': 0}
        # prison.world v1 is exactly {perk, craft}; the craft parser also
        # reads the pre-merge {craft} alone (the craftables lane's own writer
        # before the afterlife lane joined the adapter).
        self.assertEqual(self.fmt(world_node=world_node())['world'], craft)
        pre_merge = world_node()
        del pre_merge['data']['perk']
        self.assertEqual(self.fmt(world_node=pre_merge)['world'], craft)
        # No key, `perk` alone, or a third key: a shape error for this parser
        # (the adapter names the first two #11 before it, test below).
        perk_only = world_node()
        del perk_only['data']['craft']
        cases = {'no key': dict(world_node(), data={}), 'perk alone': perk_only,
                 'third key': world_node(extra={'x': 1})}
        for name, node in cases.items():
            with self.subTest(name):
                out = self.fmt(world_node=node)
                self.assertIsNone(out['world'])
                self.assertEqual(out['error'], 'prison: refuse:craft-bad-shape:prison.world data keys')
        self.check_untouched(self.transaction(saved_state(power=cases['third key'])),
                             'refuse:craft-bad-shape:prison.world')
        # Only versions 1 and 2 (numbers) are this envelope: a later, zero or
        # textual version is a shape error, never read as v1 or v2.
        for version in (3, 0, '1'):
            with self.subTest(version=version):
                self.check_version(version)
        # The `power` row text is the v8 one: no row or codec change for this
        # model (schema v9 is the afterlife lane's `afterlife` row only).
        base = subprocess.run(['git', 'show', 'a47dbbf:mod/_savequit_schema.gsc'], cwd=ROOT,
                              capture_output=True, text=True)
        row = [line for line in (MOD / '_savequit_schema.gsc').read_text().splitlines()
               if 'field(rows, "power",' in line]
        self.assertEqual(len(row), 1)
        if base.returncode == 0:
            self.assertEqual([line for line in base.stdout.splitlines() if 'field(rows, "power",' in line], row)


class CraftRowsTests(CraftCase):
    """craft_rows_match_stock_registration, craft_no_static_craftables_ref,
    craft_rows_guest_safe (§3.1-§3.2; PC T22)."""

    def test_craft_rows_match_stock_registration(self):
        stock, rows = stock_registration(), mod_rows()
        self.assertEqual(sorted(rows), sorted(stock))
        for name, (pieces, need_all, persistent) in rows.items():
            with self.subTest(name):
                self.assertEqual(pieces, stock[name][0])
                if need_all >= 0:
                    self.assertEqual(need_all, stock[name][1])
                if persistent >= 0:
                    self.assertEqual(persistent, stock[name][2])

    def test_craft_no_static_craftables_ref(self):
        for path in sorted(MOD.glob('*.gsc')):
            text = code(path.name)
            with self.subTest(path.name):
                self.assertNotIn('_zm_craftables::', text)
                self.assertNotIn('zm_alcatraz', text.replace('"maps/mp/zm_alcatraz', ''))
        # Lookups only after the map key matched a header: the layer's entry
        # points are reached from the Mob adapter only, which the registry
        # selects on zm_prison only.
        callers = [p.name for p in MOD.glob('*.gsc')
                   if re.search(r'_savequit_craft::(capture|plan|wait_ready)\(', code(p.name))]
        self.assertEqual(callers, ['_savequit_prison.gsc'])
        self.assertRegex(code('_savequit_registry.gsc'), r'"prison", "zm_prison"')

    def test_craft_rows_guest_safe(self):
        for name in (LAYER, REPLAY, FORMAT, MOB, '_savequit_craft_rows.gsc'):
            text = code(name)
            with self.subTest(name):
                # No struct subscript by string (OP_EvalArray on a struct).
                self.assertIsNone(re.search(r'\w\["', text))
                # No plain array built and handed to another function to fill.
                self.assertIsNone(re.search(r'\w+\(\s*\[\]', text))


class CraftCaptureTests(CraftCase):
    """Capture rules 1-4 (#1-#4), G-origin and the Mob refusals C6-C8
    (PC T3-T9)."""

    def test_craft_capture_reads_the_solo_carry(self):
        # §4: every piece held at once is one shared inventory; the stock
        # already allows it (is_shared 1), the mod writes the letters.
        out = self.played(CARRY)
        self.assertEqual(out['state']['power'], world_node('CCCHHFHFHFHFNNNNN', '1-', 16, quest=CAPTURED_QUEST))
        out = self.played(ACID_PLANE)
        self.assertEqual(out['state']['power'], world_node('FFFCCCHHCFCFNNNNN', '-0', 16, quest=CAPTURED_QUEST))
        self.assertEqual(self.played([])['state']['power'], world_node(quest=CAPTURED_QUEST))

    def test_craft_capture_table_uses_realorigin(self):
        play = SHIELD + [['craft', 'alcatraz_shield_zm', 1]]
        for index in (0, 1, 2):
            with self.subTest(trigger_off=index):
                out = self.played(play, changes=[{'op': 'trigger_off', 'index': index}])
                self.assertEqual(out['state']['power']['data']['craft']['tables'], '1-')

    def test_craft_capture_refuses_unobservable(self):
        for change in ({'op': 'drop_craftable', 'name': 'plane'},
                       {'op': 'extra_piece', 'name': 'alcatraz_shield_zm'},
                       {'op': 'drop_open_table', 'index': 2},
                       {'op': 'piecestub', 'name': 'plane', 'piece': 'engine', 'field': 'piecename', 'value': 'x'}):
            with self.subTest(change['op']):
                self.check_refused(self.capture(changes=[change]), 'refuse:craft-unobservable:zm_prison')
        self.check_refused(self.capture(no_key_door=3), 'refuse:craft-unobservable:zm_prison')
        # The quest iteration is the perk part's (PC §7): undefined, the
        # afterlife lane's C10 names it first, before any row is read.
        out = self.capture(iteration=None)
        self.assertIsNone(out['state'], out)
        self.assertEqual(out['error'], 'refuse:prison-power-unobservable')
        # The §3.2 registration expectations the rows pin (need_all,
        # persistent, one instance per piece): a modified map is refused.
        for name in ('need_all', 'persistent', 'instances'):
            with self.subTest(name):
                self.check_refused(self.capture(changes=UNKNOWN[name][0]), 'refuse:craft-unobservable:zm_prison')

    def test_craft_capture_refuses_not_shared(self):
        self.check_refused(self.capture(forever_solo=0), 'refuse:craft-not-shared:plane.cloth')
        self.check_refused(self.capture(changes=[{'op': 'carry', 'name': 'alcatraz_shield_zm', 'piece': 'door'}]),
                           'refuse:craft-not-shared:alcatraz_shield_zm.door')
        # A held piece of another lane (an Origins gem) is not a row piece.
        out = self.capture(player={'current_craftable_piece': {'craftablename': 'elemental_staff_fire',
                                                               'piecename': 'gem'}})
        self.assertEqual(out['error'], '')

    def test_craft_capture_refuses_crafting(self):
        for name, part in (('alcatraz_shield_zm', 'clamp'), ('plane', 'rigging'), ('quest_key1', 'p6_zm_al_key')):
            with self.subTest(name):
                out = self.capture(changes=[{'op': 'piece', 'name': name, 'piece': part, 'field': 'crafting', 'value': 1}])
                self.check_refused(out, 'refuse:craft-crafting:' + name)

    def test_craft_capture_refuses_incoherent(self):
        cases = {
            'alcatraz_shield_zm': [{'op': 'piece', 'name': 'alcatraz_shield_zm', 'piece': 'dolly', 'field': 'crafted', 'value': 1}],
            'plane': [{'op': 'ledger', 'name': 'plane', 'value': 1}],
            'packasplat': [{'op': 'piece', 'name': 'packasplat', 'piece': 'fuse', 'field': 'unitrigger', 'value': None}],
            'quest_key1': [{'op': 'door', 'n': 2}],
        }
        for name, changes in cases.items():
            with self.subTest(name):
                self.check_refused(self.capture(changes=changes), 'refuse:craft-incoherent:' + name)
        # Mob implications (PC C5): the steering held while key door 5 is shut.
        self.check_refused(self.capture(play=[['take', 'plane', 'steering']]), 'refuse:craft-incoherent:plane')

    def test_t8_capture_refuses_plane_away(self):
        self.check_refused(self.capture(changes=[{'op': 'flag', 'name': 'plane_is_away', 'value': 1}]),
                           'refuse:prison-plane-away')

    def test_t9_capture_refuses_fuel_before_reset_and_final_quest(self):
        self.check_refused(self.capture(iteration=2), 'refuse:prison-fuel-before-reset')
        self.check_refused(self.capture(play=[['spawn_fuel']]), 'refuse:prison-fuel-before-reset')
        for flag in ('final_quest_plane_built', 'final_quest_evil_wins'):
            with self.subTest(flag):
                self.check_refused(self.capture(changes=[{'op': 'flag', 'name': flag, 'value': 1}]),
                                   'refuse:prison-final-quest')


class CraftRestoreTests(CraftCase):
    """Restore refusals #5-#11 before the first mutation (PC T10, T20)."""

    def setUp(self):
        self.saved = self.played(CARRY)['state']

    def test_craft_restore_refusals_before_mutation(self):
        cases = [
            ('craft-world-not-ready', dict(not_spawned=True), 'NNNNNNNNNNNNNNNNN'),
            ('craft-live-mismatch:alcatraz_shield_zm.count',
             dict(changes=[{'op': 'extra_piece', 'name': 'alcatraz_shield_zm'}]), FRESH + ''),
            # Plane pieces not shared under the save's own (solo) cap. A live
            # co-op game is the afterlife lane's V1 first (test below).
            ('craft-live-mismatch:plane.cloth', dict(forever_solo=0, prison_solo=1), FRESH),
            ('craft-live-not-fresh:plane.engine', dict(changes=[{'op': 'piece', 'name': 'plane', 'piece': 'engine',
                                                                 'field': 'in_shared_inventory', 'value': 1}]),
             'FFFFFFFFHFFFNNNNN'),
            ('craft-live-not-fresh:key door 3', dict(changes=[{'op': 'door', 'n': 3}]), FRESH),
            ('craft-live-not-fresh:plane.ledger', dict(changes=[{'op': 'ledger', 'name': 'plane', 'value': 1}]), FRESH),
            ('craft-entry-unresolved:player_craft', dict(unresolved=['player_craft']), FRESH),
            ('craft-entry-unresolved:open_custom_door_master_key',
             dict(unresolved=['open_custom_door_master_key']), FRESH),
            ('craft-callback-unknown:alcatraz_shield_zm.dolly',
             dict(changes=[{'op': 'callback', 'name': 'alcatraz_shield_zm', 'field': 'onpickup'}]), FRESH),
        ]
        for label, cfg, letters in cases:
            with self.subTest(label):
                out = self.transaction(self.saved, **cfg)
                if label == 'craft-live-mismatch:alcatraz_shield_zm.count':
                    letters = 'F' * 13 + 'NNNNN'
                self.check_untouched(out, 'refuse:' + label, letters)
        bad = world_node('CHC' + FRESH[3:], '--', 0)
        self.check_untouched(self.transaction(saved_state(power=bad)), 'refuse:craft-bad-shape:partial alcatraz_shield_zm')
        # A solo save on a live co-op game: the afterlife lane's V1 speaks
        # before any craft rule, nothing written.
        out = self.transaction(self.saved, forever_solo=0)
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out)
        self.assertIn('refuse:prison-afterlife-cap-mismatch', out['failure_error'])
        self.assertEqual([c for c in out['calls'] if c[0] != 'getfunction'], [])

    def test_craft_restore_refuses_unknown_state(self):
        # §3.2 registration expectations (#7) and every pointer the layer or
        # a stock body it calls would run (#9): onpickup, oncrafted,
        # onfullycrafted (replay.gsc complete), onbuyweapon (grant), the open
        # table prompt (craft_open). A foreign one refuses before anything runs.
        for name in sorted(UNKNOWN):
            with self.subTest(name):
                self.check_unknown(name)

    def test_craft_legacy_save_refused(self):
        # #11: no craft part. `perk` alone (one key) and no key are refused
        # here, by name, whatever the perk part holds.
        perk_only = world_node()
        del perk_only['data']['craft']
        for power in ({}, {'model': 'generic.switch', 'version': 1, 'data': {'state': 'off'}},
                      {'model': 'generic.switch', 'version': 1, 'data': {'state': 'on'}},
                      {'model': 'prison.world', 'version': 1, 'data': {'perk': 0}},
                      {'model': 'prison.world', 'version': 1, 'data': {}}, perk_only):
            with self.subTest(power=power):
                self.check_untouched(self.transaction(saved_state(power=power)),
                                     'refuse:craft-save-predates-craftables')

    def test_craft_world_perk_and_craft_accepted(self):
        # The three shapes the parser reads all replay the craft part: the
        # capture's v2 {perk, craft, quest}, v1 {perk, craft} with the quest
        # part named absent, and the pre-merge v1 {craft} with its boxes
        # named instead of replayed.
        captured = self.played(CARRY)
        self.assertEqual(sorted(captured['state']['power']['data']), ['craft', 'perk', 'quest'])
        self.check_replayed(self.transaction(captured['state']), captured)
        v1 = json.loads(json.dumps(captured['state']))
        v1['power']['version'] = 1
        del v1['power']['data']['quest']
        out = self.transaction(v1)
        self.check_replayed(out, captured)
        self.assertIn('prison-quest:save-predates-quest', out['report']['unsupported'])
        pre_merge = json.loads(json.dumps(v1))
        del pre_merge['power']['data']['perk']
        out = self.transaction(pre_merge)
        self.check_replayed(out, captured)
        self.assertIn('prison:machines-unobserved', out['report']['unsupported'])


# Piece ids in table order (the identity the letters stand for).
PIECE_IDS = ['alcatraz_shield_zm.' + p for p in ('dolly', 'door', 'clamp')] + \
    ['packasplat.' + p for p in ('case', 'fuse', 'blood')] + ['quest_key1.p6_zm_al_key'] + \
    ['plane.' + p for p in ('cloth', 'engine', 'fueltanks', 'steering', 'rigging')] + \
    ['refuelable_plane.fuel%d' % n for n in range(1, 6)]
PLANE_FULL = KEY_DOOR5 + [['take', 'plane', p] for p in ('cloth', 'engine', 'fueltanks', 'steering', 'rigging')] + \
    [['craft', 'plane']]
EQUIP = CARRY + [['equip', 'alcatraz_shield_zm']]

# The replay ran but the world does not follow (design §8
# craft_readback_terminal, "a flipped letter"): a fixture knob makes one stock
# channel miss, and the restore must end terminal with the detail named.
# name -> (play, knobs, detail)
READBACK = {
    # A take that lands nowhere: the step's own check (piece not held).
    'take_inert': (CARRY, dict(inert_take='plane.engine'), 'held plane.engine'),
    # player_craft does not see a held piece: it stays H where the save says C.
    'pieces': (ACID_PLANE, dict(craft_skips='plane.steering'), 'pieces plane'),
    # The ledger write of player_craft is lost.
    'ledger': (PLANE_FULL, dict(frozen_ledger='plane'), 'ledger plane'),
    # The serve loop's giveweapon is ignored by the engine.
    'grant': (EQUIP, dict(ignore_give='alcatraz_shield_zm'), 'grant alcatraz_shield_zm'),
    # Mob: the plane counter of the fresh world is off by one.
    'mob_counters': (CARRY, dict(changes=[{'op': 'level', 'field': 'n_plane_pieces_found', 'value': 1}]),
                     'plane counters'),
    # Mob: onpickup_key's flag_set("key_found") does not land.
    'mob_keyfound': (CARRY, dict(frozen_flag='key_found'), 'key_found'),
    # Mob: key door 5's lock is never removed (the door step gives up).
    'mob_lock': (CARRY, dict(stuck_lock=5), 'key door 5'),
    # Mob: onfullycrafted_packasplat cannot record the machine model.
    'mob_machine': (ACID_PLANE, dict(no_machine=1), 'blundergat_upgrade'),
    # Mob: a plane piece clientfield ignores the replay's write.
    'mob_field': (CARRY, dict(stuck_field='quest_state3'), 'quest_state3'),
}


# The named omissions (craftables-shared §6.3, PC §6.4, §8) each played
# world must report, derived from its letters: a floor F with several
# spawns rerolls; a revealed-row F (cloth, rigging) hides again; the key H
# leaves the pulley; the cloth H/C keeps the dryer hazard; a crafted plane
# may replay story VO; a held shield loses its damage.
OMISSIONS = {
    'carry': ['craft:floor-spawn-rerolled:packasplat', 'craft:reveal-not-replayed:plane.cloth',
              'craft:reveal-not-replayed:plane.rigging', 'prison-craft:key-pulley-not-replayed'],
    'acid_plane': ['craft:floor-spawn-rerolled:alcatraz_shield_zm', 'craft:reveal-not-replayed:plane.rigging',
                   'prison-craft:dryer-rerun-hazard', 'prison-craft:key-pulley-not-replayed'],
    'equip': ['craft:floor-spawn-rerolled:packasplat', 'craft:reveal-not-replayed:plane.cloth',
              'craft:reveal-not-replayed:plane.rigging', 'craft:shield-damage-reset',
              'prison-craft:key-pulley-not-replayed'],
    'plane': ['craft:floor-spawn-rerolled:alcatraz_shield_zm', 'craft:floor-spawn-rerolled:packasplat',
              'craft:story-vo-may-play', 'prison-craft:dryer-rerun-hazard', 'prison-craft:key-pulley-not-replayed'],
}
PLAYED = {'carry': CARRY, 'acid_plane': ACID_PLANE, 'equip': EQUIP, 'plane': PLANE_FULL}


class CraftReplayTests(CraftCase):
    """R0, the completion tail, the take guard, the gates, the grant, the
    readback (§3.3 replay; PC T11, T12, T15-T18)."""

    def test_craft_replay_restores_played_worlds(self):
        for name in sorted(PLAYED):
            with self.subTest(name):
                self.check_played(name)

    def test_craft_replay_crafts_before_holds(self):
        _, out = self.restore(CARRY)
        ev = out['craft']['events']
        craft = ev.index(['craft', 'open_table'])
        takes = [(i, e[1]) for i, e in enumerate(ev) if e[0] == 'take']
        self.assertTrue(all(i < craft for i, p in takes if p.startswith('alcatraz_shield_zm.')))
        self.assertTrue(all(i > craft for i, p in takes if p.split('.')[0] in ('packasplat', 'plane')), ev)
        # The open prompt saw one available craftable: no chooser.
        self.assertEqual(events(out, 'chooser'), [])
        _, out = self.restore(ACID_PLANE)
        ev = out['craft']['events']
        plane = ev.index(['craft', 'plane'])
        self.assertLess(ev.index(['take', 'plane.engine']), plane)
        self.assertGreater(ev.index(['take', 'plane.cloth']), plane)

    def test_craft_replay_onfullycrafted_once_same_slice(self):
        _, out = self.restore(ACID_PLANE, ticks=[{'advance': 1}])
        self.assertEqual(out['craft']['events'].count(['callback', 'onfullycrafted_packasplat']), 1)
        self.assertEqual(events(out, 'remove'), ['packasplat'])
        self.assertIn(['blundergat_station_ready'], out['craft']['events'])
        self.assertEqual(events(out, 'script_error'), [])
        self.assertEqual(out['craft']['machine'], 1)

    def test_craft_each_piece_taken_once(self):
        for play in (CARRY, ACID_PLANE, PLANE_FULL):
            captured, out = self.restore(play)
            letters = captured['state']['power']['data']['craft']['pieces']
            want = sorted(PIECE_IDS[i] for i, c in enumerate(letters) if c in 'HC')
            self.assertEqual(sorted(events(out, 'take')), want)

    def test_craft_no_double_craft_or_reward(self):
        _, out = self.restore(EQUIP)
        self.assertEqual(events(out, 'craft'), ['open_table'])
        self.assertEqual(len([c for c in out['calls'] if c == ['giveweapon', 'alcatraz_shield_zm']]), 1)
        self.assertEqual(events(out, 'equipment_buy'), ['alcatraz_shield_zm'])
        self.assertEqual(out['craft']['events'].count(['callback', 'onbuyweapon_riotshield']), 1)
        _, out = self.restore(PLANE_FULL)
        self.assertEqual(events(out, 'craft'), ['plane'])
        self.assertEqual(out['craft']['events'].count(['callback', 'onfullycrafted_plane']), 1)

    def test_craft_guards_gated_and_restored(self):
        for stats, speak in ((None, None), (0, 0), (1, 1)):
            with self.subTest(stats=stats, speak=speak):
                cfg = {}
                if stats is not None:
                    cfg = dict(stats_disabled=stats, dontspeak=speak)
                _, out = self.restore(ACID_PLANE, **cfg)
                self.assertEqual(events(out, 'stat'), [])
                self.assertEqual(events(out, 'vox'), [])
                self.assertEqual((out['craft']['stats'], out['craft']['dontspeak']), (stats, speak))

    def test_craft_grant_mirrors_serve_loop(self):
        captured, out = self.restore(EQUIP)
        self.assertEqual(captured['state']['equipment'], ['alcatraz_shield_zm'])
        self.assertIn('alcatraz_shield_zm', out['craft']['held'])
        self.assertEqual(named(out, 'sethintstring'), [])
        # The core equipment path never saw the shield id: one grant, the
        # serve loop's (equipment_buy, giveweapon, onbuyweapon).
        self.assertEqual(len([c for c in out['calls'] if c == ['giveweapon', 'alcatraz_shield_zm']]), 1)
        self.assertIn('craft:shield-damage-reset', out['report']['unsupported'])

    def test_craft_readback_terminal(self):
        for name in sorted(READBACK):
            with self.subTest(name):
                self.check_readback(name)


class MobCraftTests(CraftCase):
    """Mob only: PC T13, T14, T19, T23 (T8, T9 are in CraftCaptureTests)."""

    def test_t13_replay_never_grants_trip_reward(self):
        captured = self.played(PLANE_FULL)
        out = self.transaction(captured['state'])
        self.check_replayed(out, captured)
        self.assertEqual([c for c in out['calls'] if c[:3] == ['notify', 'level', 'unlock_all_perk_machines']], [])
        # The trip reward is the flag and the iteration (sq.gsc:1345-1357):
        # neither the stock bodies (fixture trace) nor the mod's own
        # common_scripts flag_set (the runner's call log) may raise the flag,
        # and the iteration stays the fresh world's.
        self.assertNotIn('plane_trip_to_nml_successful', events(out, 'flag_set'))
        self.assertNotIn(['flag_set', 'plane_trip_to_nml_successful'], out['calls'])
        self.assertEqual(captured['craft']['iteration'], 1)
        self.assertEqual(out['craft']['iteration'], 1)
        self.assertIn('craft:story-vo-may-play', out['report']['unsupported'])

    def test_t14_replay_door5_before_steering(self):
        _, out = self.restore(CARRY)
        ev = out['craft']['events']
        self.assertLess(ev.index(['key_door', 5]), ev.index(['steering_raised']))
        self.assertLess(ev.index(['steering_raised']), ev.index(['take', 'plane.steering']))
        self.assertLess(ev.index(['take', 'quest_key1.p6_zm_al_key']), ev.index(['key_door', 5]))

    def test_t19_p2_projection_names_fuel_and_keeps_count(self):
        # P2 means iteration >= 2 (V1: fuel spawned iff the perk part's
        # iteration is not 1); at n >= 2 every box is saved lit.
        flown = {'iteration': 2, 'boxes': dict.fromkeys(PERK['boxes'], 1), 'others': []}
        power = world_node('FFFFFFHCCCCCHHFFF', '--', 31, perk=flown)
        out = self.transaction(saved_state(power=power))
        self.assertEqual(out['steps'][0], ['map_start', 1], out.get('failure_error'))
        self.assertIn('prison-craft:fuel-cycle-projected', out['report']['unsupported'])
        self.assertEqual([p for p in events(out, 'take') if p.startswith('refuelable_plane.')], [])
        self.assertEqual(out['craft']['letters'][12:], 'NNNNN')
        self.assertEqual(out['craft']['doors'], [1, 1, 1, 1, 1])

    def test_t23_late_mob_payload_size_reported(self):
        from savequit_contract import serialize, ROWS, BANK_CAPACITY, CAPACITY_ERROR
        worst = self.fmt(build={'pieces': 'CCCCCCHCCCCCHHHHF', 'tables': '21', 'ext': 31})
        self.assertEqual(worst['size'], 58)  # craftables-shared.md §7.2: +0 vs PC
        state = {k: json.loads(d) for k, s, t, d in ROWS}
        state.update(launch=dict(LAUNCH), map='zm_prison', round=38, timestamp=4294967, character='3',
                     points=154320, kills=4123, downs=3, headshots=1890, equipment=['alcatraz_shield_zm'],
                     perks=['specialty_armorvest', 'specialty_rof', 'specialty_fastreload',
                            'specialty_deadshot', 'specialty_grenadepulldeath'],
                     doors=['zombie_door_%02d@-123456_1234567_123456' % n for n in range(19)],
                     debris=['zombie_debris_%02d@-123456_1234567_123456' % n for n in range(8)],
                     afterlife={'forever_solo': 1, 'round_offset': 37, 'deaths': 99},
                     # The worst perk part: iteration 4, five boxes, eight others.
                     power=world_node(perk={'iteration': 4, 'boxes': dict.fromkeys(PERK['boxes'], 1),
                                            'others': ['cable_puzzle_gate_afterlife', 'cell_1_powerup_activate',
                                                       'cell_2_powerup_activate', 'gondola_powered_on_docks',
                                                       'gondola_powered_on_roof', 'intro_powerup_activate',
                                                       'laundry_power_switch_afterlife', 'tower_trap_upgraded']}))
        state['power']['data']['craft'] = worst['built']
        size = len(serialize(state))
        self.assertLessEqual(size, BANK_CAPACITY)  # layout 2: written, size known
        state['doors'] = ['zombie_door_%03d@-123456_1234567_123456' % n for n in range(200)]
        with self.assertRaisesRegex(ValueError, re.escape(CAPACITY_ERROR)):
            serialize(state)


def _ok_stats(self):
    _, out = self.restore(ACID_PLANE, stats_disabled=0, dontspeak=0)
    self.assertEqual(events(out, 'stat'), [])
    self.assertEqual((out['craft']['stats'], out['craft']['dontspeak']), (0, 0))


def _ok_same_slice(self):
    _, out = self.restore(ACID_PLANE, ticks=[{'advance': 1}])
    self.assertEqual(events(out, 'script_error'), [])
    self.assertIn(['blundergat_station_ready'], out['craft']['events'])


def _ok_terminal(self):
    out = self.transaction(self.played(CARRY)['state'], stuck_field='quest_state3')
    self.assertEqual(out['exits'], ['exitlevel'])


def _ok_grant(self):
    _, out = self.restore(EQUIP)
    self.assertEqual(events(out, 'equipment_buy'), ['alcatraz_shield_zm'])


def _ok_legacy(self):
    out = self.transaction(saved_state(power={'model': 'generic.switch', 'version': 1, 'data': {'state': 'off'}}))
    self.check_untouched(out, 'refuse:craft-save-predates-craftables')


def _ok_fresh(self):
    out = self.transaction(self.played(CARRY)['state'], changes=[{'op': 'ledger', 'name': 'plane', 'value': 1}])
    self.check_untouched(out, 'refuse:craft-live-not-fresh:plane.ledger')


def _ok_partial(self):
    self.assertIsNone(self.fmt(node={'pieces': 'CHC' + FRESH[3:], 'tables': '--', 'keydoors': 0})['parsed'])


def _ok_t13(self):
    MobCraftTests.test_t13_replay_never_grants_trip_reward(self)


# Mutant fragments (one place, so a drift fails the fragment count check).
GUARDS_ON = '    saved = guards_on(player);\n'


DOORS = """    // Step 3: the map's doors and reveals.
    if (ok && isdefined(hooks.before_crafts)) ok = [[hooks.before_crafts]](plan, player);
"""
HOLDS = """    // Step 5: every remaining hold.
    for (i = 0; ok && i < rows.size; i++)
        if (!rows[i].early && rows[i].replay != "none") ok = take_letters(craft, rows, i, "H", player);
"""
_REPLAY_TEXT = (MOD / REPLAY).read_text()
# Steps 3 to 5 as written, and the same text with the doors moved after the
# holds (door 5 opened once the steering was already picked up).
STEPS_3_TO_5 = _REPLAY_TEXT[_REPLAY_TEXT.index(DOORS):_REPLAY_TEXT.index(HOLDS) + len(HOLDS)]
DOORS_AFTER_HOLDS = STEPS_3_TO_5[len(DOORS):] + DOORS


class CraftMutationTests(CraftCase):
    """One mutant per guard: green on the real source, red once the guard is
    removed or inverted (an assertion, or the runner's script error)."""

    # guard -> (file, exact fragment, replacement, check)
    MUTANTS = {
        'early_hold_once': (REPLAY, 'if (!rows[i].early && rows[i].replay != "none") ok = take_letters',
                            'if (rows[i].replay != "none") ok = take_letters', lambda s: s.restore(CARRY)),
        'onfullycrafted_same_slice': (REPLAY, '        result = stub [[stub.craftablestub.onfullycrafted]]();',
                                      '        wait 0.05;\n        result = stub [[stub.craftablestub.onfullycrafted]]();',
                                      _ok_same_slice),
        'stats_gate': (REPLAY, '    level.zm_disable_recording_stats = 1;\n', '', _ok_stats),
        'stats_restore': (REPLAY, '    level.zm_disable_recording_stats = saved.stats;\n', '', _ok_stats),
        'door5_before_steering': (REPLAY, STEPS_3_TO_5, DOORS_AFTER_HOLDS,
                                  lambda s: s.restore(CARRY)),
        'grant_serve_loop': (REPLAY, '    player maps\\mp\\zombies\\_zm_equipment::equipment_buy(table.weaponname);\n', '',
                             _ok_grant),
        'not_shared': (LAYER, 'if (!isdefined(live[j].is_shared) || live[j].is_shared != 1)', 'if (0)',
                       lambda s: s.check_refused(s.capture(forever_solo=0), 'refuse:craft-not-shared:plane.cloth')),
        'crafting': (LAYER, 'if (isdefined(live[j].piecespawn) && on(live[j].piecespawn.crafting)) return keys[i];',
                     'if (0) return keys[i];',
                     lambda s: s.check_refused(s.capture(changes=[{'op': 'piece', 'name': 'plane', 'piece': 'cloth',
                                                                   'field': 'crafting', 'value': 1}]),
                                               'refuse:craft-crafting:plane')),
        'fresh_ledger': (LAYER, '        if (ledger(rows[i].name)) return rows[i].name + ".ledger";\n', '', _ok_fresh),
        'plane_away': (MOB, '    if (flag_on("plane_is_away")) return "refuse:prison-plane-away";\n', '',
                       lambda s: s.check_refused(s.capture(changes=[{'op': 'flag', 'name': 'plane_is_away', 'value': 1}]),
                                                 'refuse:prison-plane-away')),
        'mob_readback': (MOB, 'if (codegetworldclientfield("quest_state" + fields[i]) != want) return',
                         'if (0) return', _ok_terminal),
        'legacy_save': (ADAPTER, 'if (!scripts\\zm\\_savequit_prison_world::has_craft(power))', 'if (0)', _ok_legacy),
        'need_all_partial': (FORMAT, 'if (r.need_all == 1 && crafted && crafted != mine.size) return bad',
                             'if (0) return bad', _ok_partial),
        # F1 (review t_a488d7fc): the trip reward replayed by the mod itself.
        'reward_flag': (REPLAY, GUARDS_ON,
                        GUARDS_ON + '    common_scripts\\utility::flag_set("plane_trip_to_nml_successful");\n', _ok_t13),
        'reward_iteration': (REPLAY, GUARDS_ON,
                             GUARDS_ON + '    level.n_quest_iteration_count = level.n_quest_iteration_count + 1;\n',
                             _ok_t13),
        # F2: the readback of step 9, common and Mob (one knob each).
        'rb_pieces': (REPLAY, 'if (have != want) return', 'if (0) return', lambda s: s.check_readback('pieces')),
        'rb_ledger': (REPLAY, 'if (scripts\\zm\\_savequit_craft::ledger(r.name) != done) return',
                      'if (0) return', lambda s: s.check_readback('ledger')),
        'rb_grant': (REPLAY, 'if (!player hasweapon(craft.grants[i])) return', 'if (0) return',
                     lambda s: s.check_readback('grant')),
        'take_held': (REPLAY, '    if (!scripts\\zm\\_savequit_craft::on(piece.in_shared_inventory))\n        return failed',
                      '    if (0)\n        return failed', lambda s: s.check_readback('take_inert')),
        'mob_counters': (MOB, 'if (found != taken || picked != taken) return', 'if (0) return',
                         lambda s: s.check_readback('mob_counters')),
        'mob_keyfound': (MOB, 'if (flag_on("key_found") != (row_letters(craft.data, rows, "quest_key1") == "H")) return',
                         'if (0) return', lambda s: s.check_readback('mob_keyfound')),
        'mob_lock_readback': (MOB, '        if (isdefined(getent("masterkey_lock_" + n, "targetname")))\n',
                              '        if (0)\n', lambda s: s.check_readback('mob_lock')),
        'mob_machine': (MOB, 'if (!isdefined(machine) || !isdefined(machine.m_upgrade_machine)) return', 'if (0) return',
                        lambda s: s.check_readback('mob_machine')),
        # F3: unknown registration or pointer -> refusal (#7, #9).
        'reg_need_all': (LAYER, 'if (r.need_all >= 0 && on(c.need_all_pieces) != r.need_all) return', 'if (0) return',
                         lambda s: s.check_unknown('need_all')),
        'reg_persistent': (LAYER, '                return r.name + ".persistent";', '                continue;',
                           lambda s: s.check_unknown('persistent')),
        'reg_instances': (LAYER, 'if (isdefined(live[j].generated_instances) && live[j].generated_instances > 1) return',
                          'if (0) return', lambda s: s.check_unknown('instances')),
        'cb_oncrafted': (LAYER, 'if (!same(live[j].oncrafted, header.script, r.crafted)) return', 'if (0) return',
                         lambda s: s.check_unknown('oncrafted')),
        'cb_full': (LAYER, 'if (!same(c.onfullycrafted, header.script, r.full)) return', 'if (0) return',
                    lambda s: s.check_unknown('onfullycrafted')),
        'cb_buy': (LAYER, 'if (!same(c.onbuyweapon, header.script, r.buy)) return', 'if (0) return',
                   lambda s: s.check_unknown('onbuyweapon')),
        'cb_expect_none': (LAYER, '    if (!name.size) return !isdefined(live);', '    if (!name.size) return 1;',
                           lambda s: s.check_unknown('onbuyweapon_none')),
        'cb_prompt': (LAYER, '            return "open_table.prompt";', '            continue;',
                      lambda s: s.check_unknown('prompt')),
        # F5: the named omissions the played worlds already reach (the call
        # becomes an empty statement under its `if`).
        'om_reveal': (LAYER, 'scripts\\zm\\_savequit_generic::add_unsupported(plan, "craft:reveal-not-replayed:" + r.name + "." + names[j]);',
                      ';', lambda s: s.check_played('carry')),
        'om_reroll': (LAYER, 'scripts\\zm\\_savequit_generic::add_unsupported(plan, "craft:floor-spawn-rerolled:" + r.name);', ';',
                      lambda s: s.check_played('carry')),
        'om_dryer': (MOB, 'scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison-craft:dryer-rerun-hazard");', ';',
                     lambda s: s.check_played('acid_plane')),
        'om_pulley': (MOB, 'scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison-craft:key-pulley-not-replayed");', ';',
                      lambda s: s.check_played('acid_plane')),
        # F6: the prison.world envelope version.
        'world_version': (WORLD, 'if (revision.value == "2") return 2;',
                          'if (revision.value == "2" || revision.value == "3") return 2;',
                          lambda s: s.check_version(3)),
    }

    def test_each_guard_bites(self):
        log = os.environ.get('SQ_CRAFT_MUTANT_LOG')
        for guard, (file, old, new, check) in sorted(self.MUTANTS.items()):
            with self.subTest(guard=guard):
                check(self)  # green on the real source
                try:
                    result = self.mutated(file, old, new, lambda: check(self))
                    red = result.get('crashed') if isinstance(result, dict) else None
                except AssertionError as error:
                    red = 'AssertionError: ' + str(error).splitlines()[0]
                self.assertTrue(red, guard + ': the mutant survived')
                if log:
                    with open(log, 'a') as handle:
                        handle.write('%s\t%s\tgreen -> red: %s\n' % (guard, file, red[:300]))
