"""Mob of the Dead (zm_prison): afterlife refusal, afterlives HUD, perk shockboxes.

Design (read in place, not restated): research/prison.md (revision
a4682f7), named tests of its §9.1 and §9.2. These tests run
the real core capture, registry, prison adapter (mod/_savequit_prison.gsc),
afterlife module (_savequit_prison_afterlife.gsc), machines module
(_savequit_prison_machines.gsc), format (_savequit_prison_format.gsc), the
prompt seams of _savequit_main.gsc and the core restore through the offline
runner, on a fixture of the sixteen shockboxes of the stock mapents, the five
vending triggers, the `player_lives` clientfield and the player afterlife
fields (tools/lib/gsc_offline.js, prisonWorld). They are not device
acceptance: measurements 1-4 of design §11 remain to be run.

Guarantees, each with its mutants (SQ_OFFLINE_MUTATION, PrisonMutationTests;
tools/prison_afterlife_mutants.py prints the red count of each mutant):
- a ghost is never saved, under one name, for every transient of design §3.2,
  on the prison adapter, on the core alone (the pre-design bug path) and on
  the real round seam with its notice (PrisonGhostTests);
- the prompt is not armed in afterlife and shows the same sentence
  (PrisonPromptTests);
- the afterlives HUD equals the last write of player.lives (PrisonLivesTests);
- the five perk boxes are captured one by one, the lit non-perk boxes are
  named and never notified, the bridge return replays the counter and the
  boxes without the reward (PrisonMachineTests);
- every capture refusal C5-C10 and restore refusal V1-V6 is reachable, named,
  and refuses before any mutation; T-L and T-M are terminal
  (PrisonRefusalTests);
- schema v9 keeps v1-v8 readable and v6-v8 Mob saves through the load gate;
  the Mob adapter then refuses them by #11 (no craft part), and the one Mob
  power model is `prison.world` (v2 {perk, craft, quest} written, v1 {perk,
  craft} read; research/prison.md §B.9.1, research/prison.md
  §C.5), whose slot replays the boxes before the craftables (PrisonSchemaTests,
  PrisonWorldTests; the quest part: tools/lib/prison_quest_tests.py).

Every Mob world here is the combined one (gsc_offline.js makeWorld): the
afterlife fixture `prison` plus a fresh craftables fixture `craftables`
(tools/lib/craftables_stock_fixture.js), as the one Mob adapter reads both.
"""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from gsc_testkit import GSCRunner, restore_state, restore_world, tokens, world as transit_world
from savequit_contract import (CHUNK_SIZE, LEGACY_CHUNK_SIZE, MAX_CHUNKS, REPLAYABLE, ROWS, SCHEMA,
                               V6_ROWS, V6_SCHEMA, V7_ROWS, V7_SCHEMA, V8_ROWS, V8_SCHEMA, V9_ROWS, VERSION,
                               deserialize, dump, launch_key, layout1_chunk, layout2_chunk)

ROOT = Path(__file__).resolve().parents[2]
# A late Mob save as the schema-v8 writer of main a47dbbf stores it (2240 B).
MOB_V8 = ROOT / 'tools/lib/fixtures/save-v8-mob-late-19-doors.json'
ADAPTER = '_savequit_prison.gsc'
AFTERLIFE = '_savequit_prison_afterlife.gsc'
MACHINES = '_savequit_prison_machines.gsc'
FORMAT = '_savequit_prison_format.gsc'
PRISON_FILES = (ADAPTER, AFTERLIFE, MACHINES, FORMAT)

LAUNCH = {'asset': 'zm_prison', 'mode': 'zclassic', 'location': 'prison'}
KEYS = {'sq_ready': '1', 'mapname': 'zm_prison'}
DVARS = {'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'prison'}

# Design §5.1: the five perk boxes in payload order, and the eight non-perk,
# non-door boxes in `others` order.
PERKS = ('sleight_on', 'electric_cherry_on', 'deadshot_on', 'doubletap_on', 'juggernog_on')
VENDING = ('vending_sleight', 'vending_electriccherry', 'vending_deadshot', 'vending_doubletap',
           'vending_jugg')
OTHERS = ('cable_puzzle_gate_afterlife', 'cell_1_powerup_activate', 'cell_2_powerup_activate',
          'gondola_powered_on_docks', 'gondola_powered_on_roof', 'intro_powerup_activate',
          'laundry_power_switch_afterlife', 'tower_trap_upgraded')
DOOR_BOXES = ('wires_admin_door', 'wires_shower_door')

GHOST = 'refuse:prison-afterlife-ghost'
C9 = 'refuse:prison-afterlife-unobservable'
C5 = 'refuse:prison-final-flight'
C7 = 'refuse:prison-trip-in-progress'
C8 = 'refuse:prison-trip-reward-pending'
C10 = 'refuse:prison-power-unobservable'
V1 = 'refuse:prison-afterlife-cap-mismatch'
V2 = 'refuse:prison-afterlife-legacy-ghost'
V3 = 'refuse:prison-afterlife-bad-shape'
V5 = 'refuse:prison-afterlife-live-not-settled'
V6 = 'refuse:prison-machines-inconsistent'
TL = 'restore: prison lives readback'
TM = 'restore: prison perk power readback'
SENTENCES = {
    GHOST: 'IN AFTERLIFE', C9: 'AFTERLIFE STATE UNREADABLE', C5: 'FINAL BATTLE, GAME ENDING',
    C7: 'PLANE TRIP IN PROGRESS', C8: 'TRIP REWARD PENDING', C10: 'PERK POWER UNREADABLE',
    V1: 'RESUME REFUSED: SAVE MADE IN ANOTHER PLAYER MODE',
    V2: 'RESUME REFUSED: SAVE TAKEN IN AFTERLIFE', V3: 'RESUME REFUSED: AFTERLIFE DATA INVALID',
    V5: 'RESUME REFUSED: AFTERLIFE STILL ACTIVE', V6: 'RESUME REFUSED: PERK POWER DATA INVALID',
    TL: 'RESUME FAILED: AFTERLIFE COUNT NOT RESTORED', TM: 'RESUME FAILED: PERK POWER NOT RESTORED',
}
ROUND = 12  # live round of every capture fixture

# The live inventory a ghost-phase capture would see (design §2.3): score 0
# (:1417), no perk (:1529-1537), lightning hands the only primary (:1415).
HANDS = {'score': 0, 'perks': [], 'primaries': ['lightning_hands_zm'],
         'held': ['lightning_hands_zm'], 'ammo': {'lightning_hands_zm': [0, 0]}}
# ENTERING before :536: real points, no weapon yet (:1373), no perk.
ENTERING = {'score': 5400, 'perks': [], 'primaries': [], 'held': [], 'ammo': {}}
CORPSE = {'origin': [1200, 9800, 1336]}

# Design §3.2, the nine ghost rows. Each: (prison fixture, live inventory).
GHOST_ROWS = {
    'entering_before_corpse': ({'player': {'afterlife': 1}}, ENTERING),
    'entering_corpse_spawned': ({'player': {'afterlife': 1, 'corpse': CORPSE, 'manacur': 200}}, HANDS),
    'ghost_idle': ({'player': {'afterlife': 1, 'corpse': CORPSE, 'manacur': 140}}, HANDS),
    'ghost_being_revived': ({'player': {'afterlife': 1, 'corpse': CORPSE, 'manacur': 90,
                                        'beingrevived': 1}}, HANDS),
    'corpse_on_gondola': ({'player': {'afterlife': 1, 'manacur': 60,
                                      'corpse': dict(CORPSE, linked_to='gondola')}}, HANDS),
    'leaving': ({'player': {'afterlife': 1, 'corpse': CORPSE, 'manacur': 30,
                            'afterlife_revived': 1}}, HANDS),
    'expiring': ({'player': {'afterlife': 1, 'corpse': CORPSE, 'manacur': 0}}, HANDS),
    # sq_final:434-442, same frame: infinite mana and the final-flight flag.
    'final_flight_ghost': ({'final_flight': 1, 'player': {'afterlife': 1, 'corpse': CORPSE,
                                                          'infinite_mana': 1}}, HANDS),
    # sq:1940-1943 after the chair (sq:1837): keep_perks, the trip flag still
    # set, the bridge character list already emptied (sq:1890).
    'chair_ghost_after_bridge': ({'flags': {'plane_trip_to_nml_successful': 1},
                                  'player': {'afterlife': 1, 'corpse': CORPSE, 'keep_perks': 1}},
                                 HANDS),
}


# The craft part of a fresh Mob world (craft_tests.FRESH): no piece taken.
FRESH_CRAFT = {'pieces': 'FFFFFFFFFFFFNNNNN', 'tables': '--', 'keydoors': 0}
# The craft part a save at iteration >= 2 must hold (V1, prison.md
# §5.2): the plane crafted (key held, door 5 open for the steering) and the
# fuel stub spawned at the first post-flight reset, cans on the floor.
FLOWN_CRAFT = {'pieces': 'FFFFFFHCCCCCFFFFF', 'tables': '--', 'keydoors': 16}
# A played craftables history that a capture at iteration >= 2 needs: the
# fuel stub spawns at the first post-flight reset and a flight needs the plane
# crafted (_savequit_prison_craft::ext_check C7 and implications).
PLANE_FLOWN = [['take', 'quest_key1', 'p6_zm_al_key'], ['door', 5]] + \
    [['take', 'plane', p] for p in ('cloth', 'engine', 'fueltanks', 'steering', 'rigging')] + \
    [['craft', 'plane'], ['spawn_fuel']]
PREDATES = 'refuse:craft-save-predates-craftables'


def perk(iteration=1, on=(), others=()):
    """The `perk` part of prison.world (design §5.2 data, unchanged)."""
    return {'iteration': iteration, 'boxes': {p: int(p in on) for p in PERKS}, 'others': list(others)}


def power(iteration=1, on=(), others=(), craft=None, quest=None):
    """The Mob power envelope: prison.world v1 {perk, craft}, or v2 {perk,
    craft, quest} when `quest` is given (research/prison.md §C.5). The
    default craft part is the one coherent with the iteration (V1)."""
    if craft is None and isinstance(iteration, (int, float)) and iteration >= 2:
        craft = FLOWN_CRAFT
    if quest is not None:
        return {'model': 'prison.world', 'version': 2,
                'data': {'perk': perk(iteration, on, others), 'craft': dict(craft or FRESH_CRAFT),
                         'quest': dict(quest)}}
    return {'model': 'prison.world', 'version': 1,
            'data': {'perk': perk(iteration, on, others), 'craft': dict(craft or FRESH_CRAFT)}}


# The quest part a fresh Mob world captures (research/prison.md §C.5.1):
# no panel, no soul, gondola unpowered, the Brutus tracker's fixture draw.
FRESH_QUEST = {'generator': 0, 'wolves': '000', 'gondola': 0, 'brutus': [0, 0, 5]}


def craft_cfg(cfg, captured):
    """The craftables fixture beside an afterlife fixture: fresh, same cap;
    at a capture with iteration >= 2 the plane has flown (PLANE_FLOWN)."""
    out = {'forever_solo': cfg.get('solo', 1)}
    iteration = cfg.get('iteration', 1)
    if captured and isinstance(iteration, (int, float)) and iteration >= 2:
        out['play'] = list(PLANE_FLOWN)
    return out


def generic_switch(state='unknown'):
    return {'model': 'generic.switch', 'version': 1, 'data': {'state': state}}


AFTERLIFE_ROW = {'forever_solo': 1, 'round_offset': 2, 'deaths': 1}


def saved_state(**changes):
    """A v9 Mob save at round 10: two afterlives left, one perk box lit."""
    saved = restore_state(map='zm_prison', launch=dict(LAUNCH), power=power(1, ['sleight_on']),
                          craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []},
                          afterlife=dict(AFTERLIFE_ROW), solo_lives=2)
    saved['weapons'][0]['upgrade'] = 0
    saved.update(changes)
    return saved


def capture_world(cfg, inventory=None):
    value = restore_world()
    value['map'] = 'zm_prison'
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm', 'lightning_hands_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['level']['round_number'] = ROUND
    value['player'].update(score=5400, perks=['specialty_armorvest'], primaries=['ak74u_zm'],
                           held=['knife_zm'], ammo={'ak74u_zm': [17, 123]})
    if inventory:
        value['player'].update(inventory)
    value['prison'] = cfg
    value['craftables'] = craft_cfg(cfg, True)
    return value


def v8_keys(value, layout):
    """Committed store keys holding a real revision-8 payload.

    Built from the frozen v8 registry (V8_ROWS, V8_SCHEMA) and chunked like the
    writer that produced it: layout 2 is the schema-v8 build of main a47dbbf,
    layout 1 every pre-layout-2 build (256-byte hex slices, no "layout" key).
    The load gate (_savequit_schema::replayable) then sees a real v8 envelope,
    not an already decoded state. Returns (keys, map key, payload).
    """
    payload = dump({'version': 8, 'schema': V8_SCHEMA,
                    'fields': [[r[0], value[r[0]]] for r in V8_ROWS]}).encode('ascii')
    size = CHUNK_SIZE if layout == 2 else LEGACY_CHUNK_SIZE
    chunks = [payload[i:i + size] for i in range(0, len(payload), size)]
    assert len(chunks) <= MAX_CHUNKS, 'payload does not fit layout %d' % layout
    key = launch_key(value['launch'])
    marker = {'state': 'committed', 'version': 8, 'schema': V8_SCHEMA, 'generation': 1,
              'bank': 0, 'count': len(chunks), 'digest': hashlib.sha256(payload).hexdigest()}
    if layout == 2:
        marker.update(order=1, layout=2)
    chunk = layout2_chunk if layout == 2 else layout1_chunk
    keys = {'sq_slot00_id': key,
            'sq_slot00_meta': dump({'0': {'map': value['map'], 'key': key, 'round': value['round'],
                                          'timestamp': value['timestamp'],
                                          'character': value['character'], 'generation': 1}}),
            'sq_slot00_gen': dump(marker)}
    for i in range(MAX_CHUNKS):
        keys[f'sq_slot00_c{i}'] = chunk(1, chunks[i]) if i < len(chunks) else ''
    return keys, key, payload


def v8_saves():
    """(layout, decoded v8 state) for both v8 writers: the late Mob fixture in
    layout 2 (it overflows layout 1) and a short Mob save in layout 1."""
    late = dict(json.loads(MOB_V8.read_text())['state'])
    short = saved_state(afterlife=None, power=generic_switch('on'), solo_lives=1)
    return ((2, late), (1, short))


def restore_world_prison(cfg):
    value = restore_world()
    value['map'] = 'zm_prison'
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    value['prison'] = cfg
    value['craftables'] = craft_cfg(cfg, False)
    return value


def named(out, *names):
    return [c for c in out['calls'] if c[0] in names]


def writes(out):
    """Every call but the read-only stock lookups (craft planner, #9)."""
    return [c for c in out['calls'] if c[0] != 'getfunction']


def code(name):
    return '\n'.join(line.split('//', 1)[0] for line in (ROOT / 'mod' / name).read_text().splitlines())


class PrisonCase(GSCRunner):
    maxDiff = None

    def capture(self, cfg=None, inventory=None, **request):
        return self.run_gsc(op='prison_capture', world=capture_world(cfg or {}, inventory),
                            keys=dict(KEYS), launch_dvars=dict(DVARS), **request)['result']

    def transaction(self, saved, cfg=None):
        return self.run_gsc(op='transaction', world=restore_world_prison(cfg or {}), state=saved,
                            keys=dict(KEYS, sq_intent='resume'), launch_dvars=dict(DVARS))

    def prompt(self, events):
        return self.run_gsc(op='boundary_prompt', events=events, adapters=[{'capture': 'ok'}],
                            keys={'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_prison'},
                            state=saved_state())

    # A capture refused with exactly this label: nothing written.
    def check_refused(self, out, label):
        self.assertIsNone(out['state'], out['state'] and out['state']['points'])
        self.assertEqual(out['error'], label)
        self.assertEqual(out['slot_writes'], 0)

    # A capture that wrote a living save.
    def check_captured(self, out):
        self.assertEqual(out['error'], '', out['error'])
        self.assertIsNotNone(out['state'])
        return out['state']

    # The real round seam: no write, the notice carries the sentence.
    def check_boundary_refused(self, out, label):
        self.assertEqual(out['saved'], 0)
        self.assertEqual(out['slot_writes'], 0)
        self.assertEqual(out['notice'], 'ROUND %d NOT SAVED: %s' % (ROUND, SENTENCES[label]))
        self.assertEqual(out['error'], 'round_boundary: capture failed: ' + label)

    # A restore refused before any mutation, under its name and sentence.
    def check_untouched(self, out, label):
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out['failure_error'])
        self.assertIn(label + ': ' + SENTENCES[label], out['failure_error'])
        self.assertEqual(writes(out), [])
        self.assertFalse(out['exits'])

    # A Mob restore refused untouched by a craft-layer name (no sentence).
    def check_refused_restore(self, out, label):
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out['failure_error'])
        self.assertIn('prison: ' + label, out['failure_error'])
        self.assertEqual(writes(out), [])
        self.assertFalse(out['exits'])

    # A failure after the irreversible step: terminal, under its name.
    def check_terminal(self, out, label):
        self.assertTrue(out['suspended'], out['failure_error'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn(label + ': ' + SENTENCES[label], out['failure_error'])
        self.assertIn('irreversible phase entered; rollback forbidden', out['failure_error'])

    def check_resumed(self, out):
        self.assertEqual(out['steps'][0], ['map_start', 1], out['failure_error'] or out['error'])
        self.assertFalse(out['exits'])
        self.assertEqual(out['extension_id'], 'prison')

    # Run one request against the mod source carrying one mutation. A runner
    # that died mid-request keeps its error line as the evidence.
    def mutated(self, file, old, new, request):
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted: ' + old)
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
                if self.node.wait(timeout=10) == 0:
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


# --- the maintainer point 1: no save in afterlife ----------------------------------------

class PrisonGhostTests(PrisonCase):
    def test_ghost_phase_refused_with_one_name(self):
        self.assertEqual(len(GHOST_ROWS), 9)
        for row, (cfg, inventory) in GHOST_ROWS.items():
            with self.subTest(row=row, path='prison adapter'):
                out = self.capture(cfg, inventory)
                self.assertEqual(out['extension_id'], 'prison')
                self.check_refused(out, GHOST)
            # The path of the bug (design §2.3): no registry row, the generic
            # adapter alone. The refusal is the core's, not the adapter's.
            with self.subTest(row=row, path='core alone'):
                out = self.capture(cfg, inventory, registry_absent=True)
                self.assertIsNone(out['extension_id'])
                self.check_refused(out, GHOST)
            with self.subTest(row=row, path='round seam'):
                self.check_boundary_refused(self.capture(cfg, inventory, boundary=True), GHOST)

    def test_ghost_each_signal_sufficient(self):
        # afterlife == 0 with a corpse, or with lightning hands, is still G.
        cases = {'corpse only': ({'player': {'afterlife': 0, 'corpse': CORPSE}}, None),
                 'hands only': ({'player': {'afterlife': 0}}, HANDS),
                 'flag only': ({'player': {'afterlife': 1}}, ENTERING)}
        for case, (cfg, inventory) in cases.items():
            with self.subTest(case=case):
                self.check_refused(self.capture(cfg, inventory, registry_absent=True), GHOST)

    def test_ghost_decided_before_any_row(self):
        # A generic row that fails (no character index) must not speak first:
        # G runs before the first read (design §3.1, §6 order).
        cfg, inventory = GHOST_ROWS['ghost_idle']
        out = self.capture(dict(cfg, unset=['characterindex']), inventory)
        self.check_refused(out, GHOST)
        alive = self.capture({'unset': ['characterindex']})
        self.assertEqual(alive['error'], 'capture: no character index')

    def test_living_boundary_writes_and_says_saved(self):
        out = self.capture({}, boundary=True)
        self.assertEqual(out['saved'], 1, out['error'])
        self.assertGreater(out['slot_writes'], 0)
        self.assertEqual(out['notice'], 'ROUND %d SAVED' % ROUND)

    def test_boundary_before_the_gate_resolved_is_inert_not_a_refusal(self):
        # The cause of the earlier `saved = 0, no notice` of this op: the round
        # seam stays inert until the map-start gate resolved the launch's save
        # (_savequit_integration::active). Inert is silent by design, and
        # distinct from a refusal, which always names itself.
        cfg, inventory = GHOST_ROWS['ghost_idle']
        for case in ((), (cfg, inventory)):
            with self.subTest(ghost=bool(case)):
                out = self.capture(*case, boundary=True, gate_unresolved=True)
                self.assertEqual(out['saved'], 0)
                self.assertIsNone(out['notice'])
                self.assertEqual(out['slot_writes'], 0)
                self.assertEqual(out['trace'][-1], 'boundary: inert')

    def test_revived_grace_captures_as_alive_with_grace_omission(self):
        out = self.capture({'player': {'afterlife': 0, 'afterlife_revived': 1}})
        state = self.check_captured(out)
        self.assertEqual(state['points'], 5400)
        self.assertEqual(state['weapons'][0]['id'], 'ak74u_zm')
        self.assertEqual(state['wonder_quest'], {'afterlife:grace-not-replayed': True})
        restored = self.transaction(state)
        self.check_resumed(restored)
        self.assertIn('afterlife:grace-not-replayed', restored['report']['unsupported'])
        # The note never outlives its state: the next living capture drops it.
        again = self.check_captured(self.capture({}))
        self.assertEqual(again['wonder_quest'], {})

    def test_afterlife_row_null_off_mob(self):
        live = transit_world()
        live['player'].update(afterlife=1, afterliferound=3, afterlifedeaths=2, lives=0)
        state = self.run_gsc(op='capture', world=live)['result']
        self.assertIsNotNone(state)
        self.assertIsNone(state['afterlife'])

    def test_prison_files_call_no_getfunction(self):
        for name in PRISON_FILES:
            with self.subTest(file=name):
                self.assertNotIn('getfunction', code(name))


# --- the maintainer point 1, prompt side (design §3.3) ------------------------------------

class PrisonPromptTests(PrisonCase):
    def test_prompt_not_armed_in_afterlife_and_shows_reason(self):
        sentence = 'ROUND 7 NOT SAVED: IN AFTERLIFE'
        ghost = self.prompt([{'arm': 1, 'now': 0, 'round': 7, 'afterlife': 1},
                             {'tick': 1, 'now': 100, 'aim': 1, 'melee': 1, 'write': 1}])
        self.assertEqual(ghost['steps'][0]['arm'], 0)
        self.assertFalse(ghost['steps'][0]['window'])
        self.assertEqual(ghost['steps'][0]['text'], sentence)
        self.assertEqual(ghost['steps'][0]['status'], 'refused')
        self.assertEqual(ghost['steps'][1]['tick'], 0)
        self.assertEqual(ghost['writes'], [])
        # Armed alive, entered afterlife before the confirm: dropped, same line.
        late = self.prompt([{'arm': 1, 'now': 0, 'round': 7},
                            {'tick': 1, 'now': 100},
                            {'tick': 1, 'now': 200, 'afterlife': 1},
                            {'tick': 1, 'now': 300, 'aim': 1, 'melee': 1, 'write': 1}])
        steps = late['steps']
        self.assertEqual((steps[0]['arm'], steps[0]['text']), (1, 'AIM + MELEE TO SAVE'))
        self.assertEqual(steps[2]['tick'], -1)
        self.assertFalse(steps[2]['window'])
        self.assertEqual(steps[2]['text'], sentence)
        self.assertEqual(steps[3]['tick'], 0)
        self.assertEqual(late['writes'], [])

    def test_prompt_unchanged_off_mob_and_alive(self):
        out = self.prompt([{'arm': 1, 'now': 0, 'round': 7}])
        self.assertEqual(out['steps'][0]['arm'], 1)
        self.assertEqual(out['steps'][0]['text'], 'AIM + MELEE TO SAVE')


# --- the maintainer point 2: afterlives left and the HUD ----------------------------------

class PrisonLivesTests(PrisonCase):
    def test_lives_hud_resynced_after_last_lives_write(self):
        for lives in (0, 1, 2, 3):
            with self.subTest(lives=lives):
                out = self.transaction(saved_state(solo_lives=lives), {'hud': 3})
                self.check_resumed(out)
                self.assertEqual(out['prison']['hud'], lives)
                self.assertEqual(out['prison']['lives'], lives)
                trace = named(out, 'lives', 'player_clientfield')
                self.assertEqual(trace[-1], ['player_clientfield', 'player_lives', lives], trace)
                writes = [i for i, c in enumerate(trace) if c[0] == 'lives']
                self.assertGreaterEqual(len(writes), 2, trace)  # player phase, then the world's last
                self.assertEqual(len(named(out, 'player_clientfield')), 1)
                self.assertIn('afterlife', out['report']['restored'])

    def test_round_offset_and_deaths_roundtrip(self):
        state = self.check_captured(self.capture({'player': {'afterliferound': 9, 'afterlifedeaths': 2,
                                                             'lives': 1}}))
        self.assertEqual(state['afterlife'], {'forever_solo': 1, 'round_offset': ROUND - 9, 'deaths': 2})
        self.assertEqual(state['solo_lives'], 1)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['afterliferound'], state['round'] - (ROUND - 9))
        self.assertEqual(out['prison']['afterlifedeaths'], 2)
        self.assertEqual(out['prison']['hud'], 1)

    def test_lives_hud_readback_mismatch_is_terminal(self):
        self.check_terminal(self.transaction(saved_state(), {'hud_stuck': 1}), TL)

    def test_lives_hud_getter_absent_is_a_named_omission(self):
        # Design §11 measurement 2: a getter that returns nothing on the guest
        # is named, not a terminal failure of every Mob resume.
        out = self.transaction(saved_state(), {'hud_absent': 1})
        self.check_resumed(out)
        self.assertIn('prison:lives-hud-unverified', out['report']['unsupported'])


# --- the maintainer points 3 and 4: perk shockboxes, bridge return ------------------------

class PrisonMachineTests(PrisonCase):
    def test_non_perk_lit_box_named_never_notified(self):
        # cable_puzzle_gate_afterlife is the dock panel: the only box read
        # through the docks_panel targetname, not afterlife_interact. (The
        # gondola boxes are the quest part's on a v2 world: prison_quest_tests.)
        lit = ['cable_puzzle_gate_afterlife', 'laundry_power_switch_afterlife', 'tower_trap_upgraded']
        state = self.check_captured(self.capture({'boxes': {'sleight_on': 'on'}, 'others_lit': lit}))
        self.assertEqual(state['power'], power(1, ['sleight_on'], lit, quest=FRESH_QUEST))
        out = self.transaction(state)
        self.check_resumed(out)
        for box in lit:
            self.assertIn('prison:shockbox-unreplayed:' + box, out['report']['unsupported'])
        touched = [c[1] for c in named(out, 'shockbox_damage', 'level_notify')]
        self.assertEqual(touched, ['sleight_on', 'sleight_on'], touched)
        self.assertEqual(out['prison']['others'], [])

    def test_door_boxes_are_not_others(self):
        state = self.check_captured(self.capture({'others_lit': list(DOOR_BOXES)}))
        self.assertEqual(state['power']['data']['perk']['others'], [])

    def test_bridge_return_saves_five_lit_and_replays_without_reward(self):
        # n = 2, the reward still lighting the last two boxes (<= 5 s after
        # the bestow): models off, machines unpowered.
        mid_unlock = {'iteration': 2, 'boxes': {p: 'on' for p in PERKS[:3]}}
        state = self.check_captured(self.capture(mid_unlock))
        self.assertEqual(state['power']['data']['perk'], perk(2, PERKS))
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['iteration'], 2)
        self.assertEqual(out['prison']['boxes'], {p: 1 for p in PERKS})
        self.assertEqual(out['prison']['power'], {v: 1 for v in VENDING})
        notified = [c[1] for c in named(out, 'level_notify')]
        self.assertNotIn('unlock_all_perk_machines', notified)
        self.assertNotIn('intro_powerup_restored', notified)
        self.assertIn('prison:intro-powerup-restore-not-replayed', out['report']['unsupported'])
        self.assertNotIn('refuse:prison-quest:quest_completed_thrice', out['report']['unsupported'])

    def test_iteration_four_names_the_final_quest(self):
        out = self.transaction(saved_state(power=power(4, PERKS)))
        self.check_resumed(out)
        self.assertEqual(out['prison']['iteration'], 4)
        self.assertIn('refuse:prison-quest:quest_completed_thrice', out['report']['unsupported'])

    def test_perk_box_capture_state_by_state(self):
        # Design §5.2 table, sleight's box; the four others stay off.
        rows = {
            'never hit': ({}, 0),
            'lit by the player': ({'boxes': {'sleight_on': 'on'}}, 1),
            'lit by the trip reward': ({'iteration': 2, 'boxes': {p: 'on' for p in PERKS}}, 1),
            'reward still lighting it': ({'iteration': 2, 'boxes': {p: 'on' for p in PERKS[1:]}}, 1),
        }
        for row, (cfg, value) in rows.items():
            with self.subTest(row=row):
                state = self.check_captured(self.capture(cfg))
                self.assertEqual(state['power']['data']['perk']['boxes']['sleight_on'], value)
        refused = {
            '_on with power_on 0 at n = 1': {'boxes': {'sleight_on': 'on'}, 'power': {'vending_sleight': 0}},
            '_off with power_on 1 at n = 1': {'power': {'vending_sleight': 1}},
            'other model': {'boxes': {'sleight_on': 'p6_zm_al_shock_box_broken'}},
        }
        for row, cfg in refused.items():
            with self.subTest(row=row):
                self.check_refused(self.capture(cfg), C10)

    def test_boxes_replayed_through_level_damage_only_when_off(self):
        saved = saved_state(power=power(1, ['sleight_on', 'doubletap_on', 'juggernog_on']))
        out = self.transaction(saved, {'boxes': {'sleight_on': 'on'}})
        self.check_resumed(out)
        hits = named(out, 'shockbox_damage')
        self.assertEqual([h[1] for h in hits], ['doubletap_on', 'juggernog_on'], hits)
        self.assertEqual({h[2] for h in hits}, {'level'})
        self.assertAlmostEqual(hits[1][3] - hits[0][3], 1.0)
        self.assertEqual(out['prison']['boxes'], {p: int(p in ('sleight_on', 'doubletap_on', 'juggernog_on'))
                                                  for p in PERKS})
        self.assertIn('power', out['report']['restored'])

    def test_brutus_lock_noted_at_capture_and_named_on_resume(self):
        state = self.check_captured(self.capture({'brutus_locked': ['vending_jugg']}))
        self.assertEqual(state['wonder_quest'], {'prison:brutus-lock:vending_jugg': True})
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertIn('prison:brutus-lock:vending_jugg', out['report']['unsupported'])

    def test_perk_power_readback_mismatch_is_terminal(self):
        self.check_terminal(self.transaction(saved_state(), {'stuck_box': 'sleight_on'}), TM)


# --- refusals C5-C10, V1-V6 (design §6) ----------------------------------------

class PrisonRefusalTests(PrisonCase):
    # Capture refusals: (fixture, label). Each must name itself and write nothing.
    CAPTURE = {
        'c9_lives': ({'unset': ['lives']}, C9),
        'c9_afterlife': ({'unset': ['afterlife']}, C9),
        'c9_afterliferound': ({'unset': ['afterliferound']}, C9),
        'c9_afterlifedeaths': ({'unset': ['afterlifedeaths']}, C9),
        'c9_forever_solo': ({'unset_level': ['is_forever_solo_game']}, C9),
        'c5': ({'final_flight': 1}, C5),
        'c7_nml': ({'characters_in_nml': 1}, C7),
        'c7_plane': ({'player': {'on_a_plane': 1}}, C7),
        'c8': ({'flags': {'plane_trip_to_nml_successful': 1}}, C8),
        'c10_undefined': ({'unset_level': ['n_quest_iteration_count']}, C10),
        'c10_zero': ({'iteration': 0}, C10),
        'c10_fraction': ({'iteration': 1.5}, C10),
        'c10_four_boxes': ({'box_set': 'missing'}, C10),
        'c10_duplicate': ({'box_set': 'duplicate'}, C10),
        'c10_unknown': ({'box_set': 'unknown'}, C10),
        'c10_on_unpowered': ({'boxes': {'sleight_on': 'on'}, 'power': {'vending_sleight': 0}}, C10),
        'c10_vending_unreadable': ({'power': {'vending_jugg': None}}, C10),
    }

    def test_capture_refusals_name_themselves(self):
        for case, (cfg, label) in self.CAPTURE.items():
            with self.subTest(case=case):
                self.check_refused(self.capture(cfg), label)
            with self.subTest(case=case, path='round seam'):
                self.check_boundary_refused(self.capture(cfg, boundary=True), label)

    def test_refuse_unobservable(self):
        self.check_refused(self.capture({'unset': ['afterlife']}), C9)

    def test_refuse_trip_in_progress(self):
        self.check_refused(self.capture({'characters_in_nml': 1}), C7)
        self.check_refused(self.capture({'player': {'on_a_plane': 1}}), C7)

    def test_refuse_trip_reward_pending(self):
        self.check_refused(self.capture({'flags': {'plane_trip_to_nml_successful': 1}}), C8)

    def test_refuse_power_unobservable(self):
        for case in ('c10_undefined', 'c10_zero', 'c10_four_boxes', 'c10_on_unpowered'):
            with self.subTest(case=case):
                self.check_refused(self.capture(self.CAPTURE[case][0]), C10)

    def test_final_flight_alive_showdown_refused(self):
        # The showdown runs alive (sq_final:508-525): G is silent, C5 speaks.
        self.check_refused(self.capture({'final_flight': 1, 'player': {'afterlife': 0}}), C5)

    def test_order_c9_g_c5_c7_c8_c10(self):
        everything = {'unset_level': ['n_quest_iteration_count'], 'final_flight': 1, 'characters_in_nml': 1,
                      'flags': {'plane_trip_to_nml_successful': 1}, 'player': {'afterlife': 1}}
        self.check_refused(self.capture(dict(everything, unset=['afterliferound'])), C9)
        self.check_refused(self.capture(everything), GHOST)
        everything['player'] = {'afterlife': 0}
        for label, drop in ((C5, 'final_flight'), (C7, 'characters_in_nml'), (C8, 'flags')):
            self.check_refused(self.capture(everything), label)
            everything.pop(drop)
        self.check_refused(self.capture(everything), C10)

    def test_refuse_cap_mismatch(self):
        self.check_untouched(self.transaction(saved_state(afterlife=dict(AFTERLIFE_ROW, forever_solo=0))), V1)
        self.check_untouched(self.transaction(saved_state(solo_lives=1), {'solo': 0}), V1)

    def test_refuse_legacy_ghost(self):
        hands = {'id': 'lightning_hands_zm', 'clip': 0, 'reserve': 0, 'upgrade': 0}
        legacy = dict(afterlife=None, power=generic_switch())
        cases = {'v8 lightning hands': saved_state(weapons=[hands, None, None], points=0, perks=[], **legacy),
                 'v8 three empty slots': saved_state(weapons=[None, None, None], perks=[], **legacy),
                 'v9 lightning hands': saved_state(weapons=[hands, None, None])}
        for case, saved in cases.items():
            with self.subTest(case=case):
                self.check_untouched(self.transaction(saved), V2)

    def test_refuse_bad_shape_including_empty_object_and_ghost_keys(self):
        cases = {'empty object': {},
                 'missing key': {'forever_solo': 1, 'round_offset': 2},
                 'ghost key state': dict(AFTERLIFE_ROW, state='ghost'),
                 'ghost key ghost': dict(AFTERLIFE_ROW, ghost=1),
                 'forever_solo 2': dict(AFTERLIFE_ROW, forever_solo=2),
                 'round_offset at the round': dict(AFTERLIFE_ROW, round_offset=10),
                 'negative deaths': dict(AFTERLIFE_ROW, deaths=-1)}
        for case, row in cases.items():
            with self.subTest(case=case):
                self.check_untouched(self.transaction(saved_state(afterlife=row)), V3)
        with self.subTest(case='not an object'):
            # Below the planner: the codec's optional_afterlife type itself.
            self.assertIsNone(self.run_gsc(op='codec', state=saved_state(afterlife=[1, 2, 3]))['result'])
        with self.subTest(case='solo_lives above the cap'):
            self.check_untouched(self.transaction(saved_state(solo_lives=4)), V3)
        with self.subTest(case='solo_lives above the co-op cap'):
            self.check_untouched(self.transaction(saved_state(
                solo_lives=2, afterlife=dict(AFTERLIFE_ROW, forever_solo=0)), {'solo': 0}), V3)

    def test_refuse_live_not_settled(self):
        self.check_untouched(self.transaction(saved_state(), {'player': {'afterlife': 1}}), V5)
        self.check_untouched(self.transaction(saved_state(), {'player': {'corpse': CORPSE}}), V5)

    def test_refuse_machines_inconsistent(self):
        def raw(**data):
            node = power(1, ['sleight_on'])
            node['data']['perk'].update(data)
            return node
        boxes = perk(1)['boxes']
        cases = {'iteration 0': raw(iteration=0),
                 'iteration text': raw(iteration='2'),
                 'four boxes': raw(boxes={k: v for k, v in boxes.items() if k != 'deadshot_on'}),
                 'box value 2': raw(boxes=dict(boxes, sleight_on=2)),
                 'n 2 with a box at 0': power(2, PERKS[1:]),
                 'unknown other': raw(others=['wires_admin_door']),
                 'others out of order': raw(others=['tower_trap_upgraded', 'cable_puzzle_gate_afterlife']),
                 'extra perk key': raw(ghost=1),
                 'perk not an object': dict(power(1), data={'perk': [1], 'craft': dict(FRESH_CRAFT)})}
        for case, node in cases.items():
            with self.subTest(case=case):
                self.check_untouched(self.transaction(saved_state(power=node)), V6)

    def test_world_envelope_errors_are_the_world_parsers(self):
        # The envelope and its data keys belong to _savequit_prison_world,
        # which names them before the perk part is read. (An extra envelope
        # key never gets this far: the codec's map_state row refuses it.)
        cases = {'version 3': (dict(power(1), version=3), 'version'),
                 # v2 is {perk, craft, quest}: a v1 data object under v2 is short.
                 'v2 without quest': (dict(power(1), version=2), 'data keys'),
                 'third data key': (dict(power(1), data=dict(power(1)['data'], ghost=1)), 'data keys'),
                 # Two keys, but not {perk, craft}: only the member loop names it.
                 'craft and a stranger': (dict(power(1), data={'craft': dict(FRESH_CRAFT), 'ghost': 1}), 'data keys')}
        for case, (node, rule) in cases.items():
            with self.subTest(case=case):
                self.check_refused_restore(self.transaction(saved_state(power=node)),
                                           'refuse:craft-bad-shape:prison.world ' + rule)

    def test_save_without_a_craft_part_refused_by_name(self):
        # #11: a transit.switch, a world without data keys or with `perk`
        # alone, and the afterlife lane's own model before this port all hold
        # no craft object.
        flat = {'model': 'prison.perk_shockbox', 'version': 1, 'data': perk(1, ['sleight_on'])}
        cases = {'foreign model': {'model': 'transit.switch', 'version': 1, 'data': {'state': 'unbuilt'}},
                 'no data key': {'model': 'prison.world', 'version': 1, 'data': {}},
                 'perk only': {'model': 'prison.world', 'version': 1, 'data': {'perk': perk(1)}},
                 'pre-port afterlife model': flat}
        for case, node in cases.items():
            with self.subTest(case=case):
                self.check_refused_restore(self.transaction(saved_state(power=node)), PREDATES)

    def test_live_boxes_unreadable_refused_before_mutation(self):
        out = self.transaction(saved_state(), {'box_set': 'missing'})
        self.assertEqual(out['steps'][:1], [['map_start', 0]])
        self.assertIn(C10 + ': ' + SENTENCES[C10] + ' (live deadshot_on)', out['failure_error'])
        self.assertEqual(writes(out), [])

    def test_every_label_has_its_sentence(self):
        source = code(FORMAT)
        for label, sentence in SENTENCES.items():
            with self.subTest(label=label):
                self.assertIn('"%s"' % label, source)
                self.assertIn('"%s"' % sentence, source)


# --- schema v9 and v1-v8 compatibility (design §8) -----------------------------

class PrisonSchemaTests(PrisonCase):
    def test_power_model_prison_does_not_change_v7_fingerprint(self):
        # The fingerprints of main a47dbbf (schema v8): v7 and v8 unchanged.
        self.assertEqual(V7_SCHEMA, 'cba161470b9f5e6c264c92624d352eb0ff72cceaa346e9c89628f0a541e82646')
        self.assertEqual(V8_SCHEMA, '135cc56b2695159236eac62f122590bb4fb09302f95917616aab4e16083dfde3')
        self.assertEqual(VERSION, 10)
        self.assertEqual(V9_ROWS[:-1], V8_ROWS)
        self.assertEqual(V9_ROWS[-1][0], 'afterlife')
        self.assertEqual(V9_ROWS[-1][2:], ('optional_afterlife', 'null'))
        self.assertEqual(ROWS[:-1], V9_ROWS)
        power_row = [r for r in ROWS if r[0] == 'power'][0]
        self.assertEqual(power_row[1], 'map adapter: opaque model/version/data envelope; no global power semantics')
        self.assertEqual(REPLAYABLE, (6, 7, 8, 9, 10))

    def test_v1_to_v8_payloads_still_decode_with_afterlife_unknown(self):
        base = saved_state(afterlife=None, power=generic_switch())
        for version, rows, schema in ((8, V8_ROWS, V8_SCHEMA), (7, V7_ROWS, V7_SCHEMA), (6, V6_ROWS, V6_SCHEMA)):
            with self.subTest(version=version):
                payload = dump({'version': version, 'schema': schema,
                                'fields': [[r[0], base[r[0]]] for r in rows]})
                expected = deserialize(payload)
                self.assertIsNone(expected['afterlife'])
                self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], expected)
        # A v9 payload declaring the v8 fingerprint is refused (and vice versa).
        bad = dump({'version': 9, 'schema': V8_SCHEMA, 'fields': [[r[0], base[r[0]]] for r in V8_ROWS]})
        self.assertIsNone(self.run_gsc(op='deserialize', payload=bad)['result'])

    def test_v6_v7_v8_mob_saves_decode_then_refused_without_craft(self):
        # research/prison.md §B.9.1: a v6-v8 Mob save holds no craft
        # part (generic.switch or {}), so a full run and an empty one are
        # indistinguishable: #11, before any mutation.
        for version, rows in ((8, V8_ROWS), (7, V7_ROWS), (6, V6_ROWS)):
            for envelope in (generic_switch('on'), {}):
                with self.subTest(version=version, power=envelope):
                    schema = {8: V8_SCHEMA, 7: V7_SCHEMA, 6: V6_SCHEMA}[version]
                    base = saved_state(afterlife=None, power=envelope, solo_lives=1)
                    payload = dump({'version': version, 'schema': schema,
                                    'fields': [[r[0], base[r[0]]] for r in rows]})
                    value = self.run_gsc(op='deserialize', payload=payload)['result']
                    out = self.transaction(value)
                    self.check_refused_restore(out, PREDATES)
                    self.assertEqual(named(out, 'shockbox_damage', 'generic_power_on'), [])

    def test_v8_pre_merge_craft_world_replays_lives_and_names_unknowns(self):
        # The one older prison.world: `{craft}` alone, written by the
        # craftables lane on schema v8 before the lanes were one adapter. Its
        # craft part is read, the boxes are named, not replayed.
        base = saved_state(afterlife=None, solo_lives=1,
                           power={'model': 'prison.world', 'version': 1, 'data': {'craft': dict(FRESH_CRAFT)}})
        payload = dump({'version': 8, 'schema': V8_SCHEMA, 'fields': [[r[0], base[r[0]]] for r in V8_ROWS]})
        value = self.run_gsc(op='deserialize', payload=payload)['result']
        out = self.transaction(value)
        self.check_resumed(out)
        unsupported = out['report']['unsupported']
        self.assertIn('afterlife:round-deaths-unknown', unsupported)
        self.assertIn('prison:machines-unobserved', unsupported)
        self.assertIn('craftables', out['report']['restored'])
        self.assertNotIn('power', out['report']['restored'])
        self.assertEqual(named(out, 'shockbox_damage', 'generic_power_on'), [])
        self.assertEqual(out['prison']['hud'], 1)
        self.assertEqual(out['prison']['lives'], 1)
        self.assertEqual(out['prison']['afterliferound'], 1)  # stock value kept

    def test_v8_mob_save_keys_pass_the_load_gate(self):
        # read_restore on keys written in v8: the gate itself is exercised,
        # unlike the transaction test above that starts from a decoded state.
        for layout, value in v8_saves():
            with self.subTest(layout=layout):
                keys, key, payload = v8_keys(value, layout)
                if layout == 2:
                    fixture = json.loads(MOB_V8.read_text())
                    self.assertEqual((len(payload), key), (fixture['payload_bytes'], fixture['key']))
                out = self.sequence([{'op': 'read_restore', 'map': key}], tokens(keys))
                self.assertEqual(out['result'][0]['error'], '', out['result'][0])
                self.assertEqual(out['result'][0]['value'], dict(value, afterlife=None, pacing=None))

    def test_empty_power_envelope_is_refused_too(self):
        self.check_refused_restore(self.transaction(saved_state(afterlife=None, power={})), PREDATES)

    def test_v9_mob_capture_roundtrips_through_the_store(self):
        state = self.check_captured(self.capture({'boxes': {'juggernog_on': 'on'},
                                                  'others_lit': ['laundry_power_switch_afterlife']}))
        self.assertEqual(state['afterlife'], {'forever_solo': 1, 'round_offset': ROUND - 1, 'deaths': 0})
        out = self.sequence([{'op': 'write', 'state': state}, {'op': 'read', 'map': state['map']}])
        self.assertEqual(out['result'][0]['error'], '')


# --- one Mob power model, one slot (research/prison.md §B.9.1) --------

WORLD = '_savequit_prison_world.gsc'
# The key piece held: the craft replay takes it (event `take`).
KEY_HELD = {'pieces': 'FFFFFFHFFFFFNNNNN', 'tables': '--', 'keydoors': 0}


class PrisonWorldTests(PrisonCase):
    def test_capture_writes_one_world_model_perk_then_craft(self):
        state = self.check_captured(self.capture({'boxes': {'sleight_on': 'on'}}))
        node = state['power']
        self.assertEqual((node['model'], node['version']), ('prison.world', 2))
        self.assertEqual(list(node['data']), ['perk', 'craft', 'quest'])
        self.assertEqual(node['data']['perk'], perk(1, ['sleight_on']))
        self.assertEqual(node['data']['craft'], FRESH_CRAFT)
        self.assertEqual(node['data']['quest'], FRESH_QUEST)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertIn('power', out['report']['restored'])
        self.assertIn('craftables', out['report']['restored'])
        self.assertIn('quest', out['report']['restored'])

    def test_slot_replays_boxes_before_craft(self):
        # The maintainer's order for the one plan.extension_power: power before the world
        # and the key doors. Every box hit precedes the first craft take.
        saved = saved_state(power=power(1, ['sleight_on', 'juggernog_on'], craft=KEY_HELD))
        out = self.transaction(saved)
        self.check_resumed(out)
        calls = [c[0] for c in out['calls']]
        hits = [i for i, c in enumerate(calls) if c == 'shockbox_damage']
        takes = [i for i, c in enumerate(calls) if c == 'take']
        self.assertEqual(len(hits), 2, out['calls'])
        self.assertEqual(len(takes), 1, out['calls'])
        self.assertLess(hits[-1], takes[0])
        restored = out['report']['restored']
        self.assertLess(restored.index('power'), restored.index('craftables'))

    def test_box_readback_failure_stops_the_slot_before_craft(self):
        out = self.transaction(saved_state(power=power(1, ['sleight_on'], craft=KEY_HELD)),
                               {'stuck_box': 'sleight_on'})
        self.check_terminal(out, TM)
        self.assertEqual(named(out, 'take'), [])


# --- mutants: each guard turns its test red -------------------------------------

def _ghost_core_capture(case):
    cfg, inventory = GHOST_ROWS['ghost_idle']
    return case.capture(cfg, inventory, registry_absent=True)


class PrisonMutationTests(PrisonCase):
    """Each guard of the design, removed or moved, turns its named test red."""

    G_LINES = {
        'g_afterlife': ('    if (isdefined(player.afterlife) && player.afterlife == 1) return 1;\n',
                        'entering_before_corpse'),
        'g_corpse': ('    if (isdefined(player.e_afterlife_corpse)) return 1;\n', None),
        'g_hands': ('    if (player hasweapon("lightning_hands_zm")) return 1;\n', None),
    }

    def test_each_ghost_signal_bites(self):
        for key, (line, row) in self.G_LINES.items():
            with self.subTest(mutant=key):
                if row:
                    cfg, inventory = GHOST_ROWS[row]
                elif key == 'g_corpse':
                    cfg, inventory = {'player': {'afterlife': 0, 'corpse': CORPSE}}, None
                else:
                    cfg, inventory = {'player': {'afterlife': 0}}, HANDS
                out = self.mutated(AFTERLIFE, line, '', lambda: self.capture(cfg, inventory, registry_absent=True))
                with self.assertRaises(AssertionError):
                    self.check_refused(out, GHOST)

    def test_core_hook_removed_writes_the_bug(self):
        # Without the core refusal the generic capture writes exactly the
        # pre-design bug of §2.3: points 0, lightning hands, no perk.
        old = '    refusal = scripts\\zm\\_savequit_prison_afterlife::capture_refusal(player);\n'
        out = self.mutated('_savequit_capture.gsc', old, '    refusal = "";\n',
                           lambda: _ghost_core_capture(self))
        self.assertEqual(out['error'], '')
        self.assertEqual(out['state']['points'], 0)
        self.assertEqual(out['state']['weapons'][0]['id'], 'lightning_hands_zm')
        self.assertEqual(out['state']['perks'], [])

    def test_g_after_a_row_bites(self):
        cfg, inventory = GHOST_ROWS['ghost_idle']
        old = ('    refusal = scripts\\zm\\_savequit_prison_afterlife::capture_refusal(player);\n'
               '    if (!refusal.size) refusal = extension_refusal(player);\n'
               '    if (refusal.size) return fail(refusal);\n'
               '    launch = scripts\\zm\\_savequit_integration::launch_identity();\n'
               '    if (!isdefined(launch)) return fail("capture: launch identity unavailable");\n'
               '    map_key = scripts\\zm\\_savequit_store::string(launch, "asset");\n'
               '    if (!isdefined(level.round_number)) return fail("capture: no round number");\n'
               '    if (!isdefined(player.characterindex)) return fail("capture: no character index");\n')
        new = ('    launch = scripts\\zm\\_savequit_integration::launch_identity();\n'
               '    if (!isdefined(launch)) return fail("capture: launch identity unavailable");\n'
               '    map_key = scripts\\zm\\_savequit_store::string(launch, "asset");\n'
               '    if (!isdefined(level.round_number)) return fail("capture: no round number");\n'
               '    if (!isdefined(player.characterindex)) return fail("capture: no character index");\n'
               '    refusal = scripts\\zm\\_savequit_prison_afterlife::capture_refusal(player);\n'
               '    if (!refusal.size) refusal = extension_refusal(player);\n'
               '    if (refusal.size) return fail(refusal);\n')
        out = self.mutated('_savequit_capture.gsc', old, new,
                           lambda: self.capture(dict(cfg, unset=['characterindex']), inventory))
        with self.assertRaises(AssertionError):
            self.check_refused(out, GHOST)

    def test_a_transient_with_its_own_name_bites(self):
        old = '    if (ghost(player)) return scripts\\zm\\_savequit_prison_format::ghost_label();\n'
        new = ('    if (ghost(player) && !isdefined(player.e_afterlife_corpse)) return "refuse:prison-afterlife-entering";\n'
               + old)
        cfg, inventory = GHOST_ROWS['entering_before_corpse']
        out = self.mutated(AFTERLIFE, old, new, lambda: self.capture(cfg, inventory))
        with self.assertRaises(AssertionError):
            self.check_refused(out, GHOST)

    def test_prompt_predicate_bites(self):
        old = '    if (sq_player_in_afterlife(player))\n    {\n        sq_afterlife_notice(player, gettime() + sq_prompt_ms());\n        return 0;\n    }\n'
        out = self.mutated('_savequit_main.gsc', old, '',
                           lambda: self.prompt([{'arm': 1, 'now': 0, 'round': 7, 'afterlife': 1}]))
        self.assertEqual(out['steps'][0]['arm'], 1)

    # The load gate of the previous revision: a v8 save must stay replayable
    # under schema v9 (design §8).
    SCHEMA_GATE = {
        'replayable-v8': ('_savequit_schema.gsc', 'revision == 7 || revision == 8 ||', 'revision == 7 ||'),
    }

    def test_without_v8_replayable_the_v8_mob_save_is_refused(self):
        file, old, new = self.SCHEMA_GATE['replayable-v8']
        for layout, value in v8_saves():
            with self.subTest(layout=layout):
                keys, key, _ = v8_keys(value, layout)
                out = self.mutated(file, old, new, lambda: self.sequence(
                    [{'op': 'read_restore', 'map': key}], tokens(keys)))
                self.assertIn('save revision 8 is not replayable by schema v10', out['result'][0]['error'], out)

    def test_resync_removed_bites(self):
        old = '    codesetplayerstateclientfield(player, "player_lives", plan.solo_lives);\n'
        out = self.mutated(AFTERLIFE, old, '', lambda: self.transaction(saved_state(solo_lives=1), {'hud': 3}))
        self.assertEqual(out['prison']['hud'], 3)
        self.check_terminal(out, TL)

    def test_resync_before_the_last_lives_write_bites(self):
        # Moved before apply_core_world: the HUD would no longer follow the
        # last write. The order check of the point-2 test catches it.
        hook = ('    if (isdefined(plan.extension_resync))\n'
                '        if (![[plan.extension_resync]](plan, who)) return 0;\n')
        anchor = '    rt.restore_irreversible = 1;\n    planning_skips = plan.report.skipped.size;\n'
        source = (ROOT / 'mod' / '_savequit_generic.gsc').read_text()
        start, end = source.index(anchor), source.index(hook) + len(hook)
        old = source[start:end]
        new = hook + old[:-len(hook)]
        out = self.mutated('_savequit_generic.gsc', old, new,
                           lambda: self.transaction(saved_state(solo_lives=1), {'hud': 3}))
        trace = named(out, 'lives', 'player_clientfield')
        self.assertNotEqual(trace[-1][0], 'player_clientfield', trace)

    def test_hud_readback_removed_bites(self):
        old = '    else if (hud != plan.solo_lives) return lives_fail("hud " + hud + " lives " + plan.solo_lives);\n'
        out = self.mutated(AFTERLIFE, old, '', lambda: self.transaction(saved_state(), {'hud_stuck': 1}))
        self.assertFalse(out['exits'])

    def test_others_dropped_bites(self):
        old = '        if (lit(e) == 1) on[pos] = 1;\n'
        out = self.mutated(MACHINES, old, '', lambda: self.capture({'others_lit': ['gondola_powered_on_roof']}))
        self.assertEqual(out['state']['power']['data']['perk']['others'], [])

    # The dock panel is the only `others` box under the docks_panel targetname.
    DOCKS_PANEL = (MACHINES, '    panels = getentarray("docks_panel", "targetname");\n'
                   '    for (i = 0; i < panels.size; i++) ents[ents.size] = panels[i];\n', '')

    def test_docks_panel_dropped_bites(self):
        file, old, new = self.DOCKS_PANEL
        out = self.mutated(file, old, new, lambda: self.capture({'others_lit': ['cable_puzzle_gate_afterlife']}))
        self.assertEqual(out['state']['power']['data']['perk']['others'], [])

    def test_perk_selector_by_targetname_bites(self):
        old = '    boxes = getentarray("perk_afterlife_trigger", "script_noteworthy");\n    if (!isdefined(boxes) || boxes.size != ids.size)\n'
        new = '    boxes = getentarray("afterlife_interact", "targetname");\n    if (!isdefined(boxes) || boxes.size != ids.size)\n'
        out = self.mutated(MACHINES, old, new, lambda: self.capture({'boxes': {'sleight_on': 'on'}}))
        self.check_refused(out, C10)

    def test_notify_to_an_other_box_bites(self):
        old = '    if (level.n_quest_iteration_count != power.iteration) return power_fail("iteration");\n'
        new = '    for (i = 0; i < power.others.size; i++) level notify(power.others[i]);\n' + old
        saved = saved_state(power=power(1, ['sleight_on'], ['gondola_powered_on_roof']))
        out = self.mutated(MACHINES, old, new, lambda: self.transaction(saved))
        self.assertIn('gondola_powered_on_roof', [c[1] for c in named(out, 'level_notify')])

    def test_normalisation_removed_bites(self):
        old = '        if (out.iteration >= 2) out.boxes[i] = 1;\n        else if (state != power)\n'
        new = '        if (state != power)\n'
        mid_unlock = {'iteration': 2, 'boxes': {p: 'on' for p in PERKS[:3]}}
        out = self.mutated(MACHINES, old, new, lambda: self.capture(mid_unlock))
        self.assertNotEqual((out['state'] or {}).get('power', {}).get('data', {}).get('perk'), perk(2, PERKS))

    def test_reward_notified_bites(self):
        old = '    level.n_quest_iteration_count = power.iteration;\n'
        new = old + '    level notify("unlock_all_perk_machines");\n'
        out = self.mutated(MACHINES, old, new, lambda: self.transaction(saved_state(power=power(2, PERKS))))
        self.assertIn('unlock_all_perk_machines', [c[1] for c in named(out, 'level_notify')])

    def test_iteration_not_written_bites(self):
        old = '    level.n_quest_iteration_count = power.iteration;\n'
        out = self.mutated(MACHINES, old, '', lambda: self.transaction(saved_state(power=power(2, PERKS))))
        self.check_terminal(out, TM)

    def test_box_hit_twice_bites(self):
        old = '        if (lit(box) != 0) continue;\n'
        out = self.mutated(MACHINES, old, '', lambda: self.transaction(
            saved_state(power=power(1, ['sleight_on'])), {'boxes': {'sleight_on': 'on'}}))
        self.assertEqual([c[1] for c in named(out, 'shockbox_damage')], ['sleight_on'])

    # Capture refusal guards: (file, old, new, fixture, label).
    CAPTURE_GUARDS = {
        # The row writer re-checks C9 late (capture_row), so the early guard
        # is seen through the order: without it C5 speaks first.
        'c9': (AFTERLIFE, '    if (unobservable(player)) return scripts\\zm\\_savequit_prison_format::unobservable_label();\n',
               '', {'unset': ['afterliferound'], 'final_flight': 1}, C9),
        'c5': (ADAPTER, '    if (scripts\\zm\\_savequit_prison_afterlife::final_flight())\n',
               '    if (0)\n', {'final_flight': 1}, C5),
        'c7_nml': (MACHINES, '    if (isdefined(level.characters_in_nml) && level.characters_in_nml.size > 0)\n',
                   '    if (0)\n', {'characters_in_nml': 1}, C7),
        'c7_plane': (MACHINES, '    if (isdefined(player) && isdefined(player.on_a_plane) && player.on_a_plane == 1)\n',
                     '    if (0)\n', {'player': {'on_a_plane': 1}}, C7),
        'c8': (MACHINES, '    if (flag_on("plane_trip_to_nml_successful")) return scripts\\zm\\_savequit_prison_format::reward_label();\n',
               '', {'flags': {'plane_trip_to_nml_successful': 1}}, C8),
        # A fractional counter is undeterminable: never truncated to 1.
        'c10_fraction': (MACHINES, '    if (!isdefined(n) || n != int(n) || n < 1)\n',
                         '    if (!isdefined(n) || n < 1)\n', {'iteration': 1.5}, C10),
    }

    def test_each_capture_refusal_guard_bites(self):
        for key, (file, old, new, cfg, label) in self.CAPTURE_GUARDS.items():
            with self.subTest(mutant=key):
                self.check_refused(self.capture(cfg), label)
                out = self.mutated(file, old, new, lambda: self.capture(cfg))
                with self.assertRaises(AssertionError):
                    self.check_refused(out, label)

    # Restore refusal guards: (file, old, new, saved, live fixture, label).
    RESTORE_GUARDS = {
        'v1': (AFTERLIFE, '        if (!isdefined(level.is_forever_solo_game) || parsed.forever_solo != solo)\n',
               '        if (0)\n', {'afterlife': dict(AFTERLIFE_ROW, forever_solo=0)}, {}, V1),
        'v2_hands': (AFTERLIFE, '    if (saved_lightning(plan)) return refuse(scripts\\zm\\_savequit_prison_format::legacy_ghost_label());\n',
                     '', {'weapons': [{'id': 'lightning_hands_zm', 'clip': 0, 'reserve': 0, 'upgrade': 0}, None, None]},
                     {}, V2),
        'v2_empty': (AFTERLIFE, '    if (legacy && saved_no_primary(plan)) return refuse(scripts\\zm\\_savequit_prison_format::legacy_ghost_label());\n',
                     '', {'weapons': [None, None, None], 'afterlife': None, 'power': generic_switch()}, {}, V2),
        'v3_cap': (AFTERLIFE, '    if (plan.solo_lives > cap(solo))\n', '    if (0)\n', {'solo_lives': 4}, {}, V3),
        'v3_keys': (FORMAT, '    if (node.keys.size != 3) return bad_afterlife("keys");\n', '',
                    {'afterlife': dict(AFTERLIFE_ROW, state='ghost')}, {}, V3),
        'v5': (AFTERLIFE, '    if (ghost(player)) return refuse(scripts\\zm\\_savequit_prison_format::live_not_settled_label());\n',
               '', {}, {'player': {'afterlife': 1}}, V5),
        'v6_n2': (FORMAT, '        if (iteration >= 2 && boxes[i] != 1) return bad_power("box " + ids[i] + " off at iteration " + iteration);\n',
                  '', {'power': power(2, PERKS[1:])}, {}, V6),
    }

    # The port to prison.world {perk, craft} and the slot order: each mutant
    # puts back one piece of the pre-port design. (file, old, new, test).
    MODEL_ORDER = {
        # The afterlife lane's old model name.
        'model_name_reverted': (WORLD, 'model() { return "prison.world"; }',
                                'model() { return "prison.perk_shockbox"; }',
                                'test_capture_writes_one_world_model_perk_then_craft'),
        # The afterlife lane's old flat envelope, perk data at the top.
        'flat_perk_envelope': (ADAPTER,
                               '    if (isdefined(quest)) return scripts\\zm\\_savequit_prison_world::build(perk, craft, quest);\n',
                               '    if (isdefined(quest))\n    {\n'
                               '        out = scripts\\zm\\_savequit_json::obj();\n'
                               '        scripts\\zm\\_savequit_json::put(out, "model", scripts\\zm\\_savequit_json::str("prison.perk_shockbox"));\n'
                               '        scripts\\zm\\_savequit_json::put(out, "version", scripts\\zm\\_savequit_json::num(1));\n'
                               '        scripts\\zm\\_savequit_json::put(out, "data", perk);\n'
                               '        return out;\n    }\n',
                               'test_capture_writes_one_world_model_perk_then_craft'),
        # The craftables lane's old one-key world: `perk` never written.
        'perk_not_written': (WORLD, '    scripts\\zm\\_savequit_json::put(data, "perk", perk);\n', '',
                             'test_capture_writes_one_world_model_perk_then_craft'),
        # The quest lane's part never written (a v1 data object under v2).
        'quest_not_written': (WORLD, '    scripts\\zm\\_savequit_json::put(data, "quest", quest);\n', '',
                              'test_capture_writes_one_world_model_perk_then_craft'),
        # The craft replay before the boxes in the one slot.
        'craft_before_boxes': (ADAPTER, '    if (!replay_boxes(plan)) return 0;\n    if (!replay_craft(plan)) return 0;\n',
                               '    if (!replay_craft(plan)) return 0;\n    if (!replay_boxes(plan)) return 0;\n',
                               'test_slot_replays_boxes_before_craft'),
    }

    def test_old_model_or_old_order_bites(self):
        for key, (file, old, new, test) in self.MODEL_ORDER.items():
            with self.subTest(mutant=key):
                check = getattr(PrisonWorldTests, test)
                check(self)  # green on the real source

                def red():
                    try:
                        check(self)
                    except AssertionError as error:
                        return str(error).splitlines()[0]
                    return None
                self.assertTrue(self.mutated(file, old, new, red), key + ': the mutant survived')

    def test_each_restore_refusal_guard_bites(self):
        for key, (file, old, new, changes, cfg, label) in self.RESTORE_GUARDS.items():
            with self.subTest(mutant=key):
                self.check_untouched(self.transaction(saved_state(**changes), cfg), label)
                out = self.mutated(file, old, new, lambda: self.transaction(saved_state(**changes), cfg))
                with self.assertRaises(AssertionError):
                    self.check_untouched(out, label)
