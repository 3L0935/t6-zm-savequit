"""Phase banner accuracy and the invulnerability indicator, executed offline.

Design: research/hud-status-accuracy.md (task t_29322312). One test per
decision branch, all through the real sources (_savequit_status,
_savequit_hud, _savequit_main, _savequit_provider) via tools/lib/gsc_offline.js:

- LOADING is held until the round gate returns, whatever the buttons do;
- LOADED is raised by level.sq_map_start_complete, not by a timer or a press;
- "(invincible)" is only said while a mod window holds and nothing observable
  can have revoked it; every doubt mutes it;
- the map rule of research/invulnerability-paths.md §3: a MENTION VRAIE map
  claims the whole window, a MENTION FAUSSE map only while the gate enforcer
  re-asserts the protection, an INCERTAIN or unknown map never;
- G1: a gate that was not asked to resume, or cannot act, raises no LOADING.

Each guard is then removed one at a time (SQ_OFFLINE_MUTATION) and the case
that names it must show the forbidden output: a guard whose removal no test
notices is not tested.

What this cannot prove: what the engine draws, the timing of the real entry
loop against the gate thread, and the engine's invulnerability itself (no
getter exists on either build). Those are the in-game checks of design 8.2.
"""
import json
import os
from pathlib import Path
import subprocess
import unittest

from gsc_testkit import GSCRunner
from provider_tests import state, tokens
from savequit_contract import Store

ROOT = Path(__file__).resolve().parents[2]

LOADING = {'text': 'LOADING...', 'kind': 'loading', 'until': 60000}
# Design 6.2: the closed set of strings the one element can show.
TEXTS = {base + suffix
         for base in ('LOADING...', 'LOADED', 'SAVING...', 'AIM + MELEE TO SAVE')
         for suffix in ('', '\n(invincible)')} | {'INVINCIBLE'}
# The mock collapses a GSC vector literal to its last component.
AMBER, GREEN, BLUE = 0.35, 0.45, 1


def status_run(events, mutation=None, **world):
    """One `status` request, on a fresh (optionally mutated) runner."""
    return request(dict(world, op='status', detail=True, events=events), mutation)


def request(body, mutation=None):
    env = dict(os.environ)
    env.pop('SQ_OFFLINE_MUTATION', None)
    if mutation:
        env['SQ_OFFLINE_MUTATION'] = json.dumps(mutation)
    done = subprocess.run(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                          input=json.dumps(body) + '\n', capture_output=True,
                          text=True, env=env, timeout=60)
    if done.returncode or not done.stdout.strip():
        raise AssertionError('offline runner failed: ' + done.stderr[-2000:])
    return json.loads(done.stdout)['result']


def seeded():
    store = Store()
    store.write(state('zm_transit'))
    return dict(tokens(store), sq_ready='1')


# --- scenarios: each returns the steps a decision is judged on -------------

def held_through_presses():
    """LOADING with presses at every tick, 30 s without a gate exit, then the exit."""
    return [dict(LOADING, now=0, press=1), {'now': 50, 'press': 1},
            {'now': 1150, 'press': 1}, {'now': 16000, 'press': 1},
            {'now': 30000, 'press': 1}, {'now': 30050, 'complete': True, 'press': 1},
            {'now': 32049}, {'now': 32050}]


def fail_open():
    """No gate exit within the bound: cleared, never LOADED."""
    return [dict(LOADING, now=0), {'now': 59999}, {'now': 60000},
            {'now': 60050, 'complete': True}]


def refused_resume(runtime):
    return [dict(LOADING, now=0, runtime=runtime), {'now': 1150, 'complete': True},
            {'now': 1200}]


def resume_window():
    """Design 8.1 #4: S1 at the gate, S2 at its exit, R2 twenty seconds later."""
    return [{'now': 0, 'gate': 0, 'release': True},
            dict(LOADING, now=100, release=True, press=1),
            {'now': 1150, 'complete': True, 'gate': 21150, 'release': True},
            {'now': 3149, 'release': True}, {'now': 3150, 'release': True},
            {'now': 21149, 'release': True}, {'now': 21150, 'release': True}]


def downed_in_window():
    """A last stand inside the window, then a self-revive: never claimed again."""
    return [{'now': 0, 'boundary': 10000, 'release': True},
            {'now': 50, 'laststand': 1, 'release': True},
            {'now': 100, 'laststand': 0, 'release': True},
            {'now': 9999, 'release': True}]


def dead_in_window():
    return [{'now': 0, 'gate': 0, 'release': True},
            {'now': 50, 'alive': 0, 'stock_disable': True, 'tick': True}]


def deadline_without_release():
    """The window's `until` passed, the release tick has not run yet."""
    return [{'now': 0, 'boundary': 1000}, {'now': 999}, {'now': 1000}]


def panel_over_window():
    return [{'now': 0, 'gate': 0}, {'now': 50, 'panel': 1}, {'now': 100, 'panel': 0}]


def after_end_game():
    return [{'now': 0, 'gate': 0}, {'now': 50, 'end': True},
            {'now': 100}, dict(LOADING, now=150)]


# The audit's display rule (research/invulnerability-paths.md §3, t_f917cc28,
# 7a5369c), one list per verdict. Every map name the audit settled is played.
MENTION_VRAIE = ('zm_transit', 'zm_nuked', 'zm_pentagon', 'zm_prototype',
                 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater')
MENTION_FAUSSE = ('zm_buried', 'zm_prison', 'zm_tomb', 'zm_moon', 'zm_temple',
                  'zm_cosmodrome')
# INCERTAIN, plus what the audit could not see at all: a custom map, an
# unknown name, an unreadable mapname.
INCERTAIN = ('zm_highrise', 'zm_coast', 'zm_ccube_u_waw', 'zm_unknown', '')


def gate_then_tail(stock_in_gate=False, stock_in_tail=False):
    """S1 open with the gate holding, the gate return, the resume tail, R2.

    `stock_in_gate` / `stock_in_tail`: a stock disableinvulnerability() with
    the player standing (the review's F1 scenario) before that tick's release.
    """
    return [{'now': 0, 'gate': 0, 'release': True},
            {'now': 50, 'stock_disable': stock_in_gate, 'release': True},
            {'now': 100, 'complete': True, 'gate': 20100, 'release': True},
            {'now': 150, 'stock_disable': stock_in_tail, 'release': True},
            {'now': 20100, 'release': True}]


def downed_in_gate():
    """A down while the gate holds, then a stock disable: the enforcer must
    leave a downed player as stock left him."""
    return [{'now': 0, 'gate': 0, 'release': True},
            {'now': 50, 'laststand': 1, 'stock_disable': True, 'release': True}]


def provider_gate(map_key, *actions, mutation=None, **extra):
    """A real resume through sq_map_start_hold on `map_key`, the entry loop
    ticking inside the map's callback after a stock disable."""
    store = Store()
    store.write(state(map_key))
    keys = dict(tokens(store), sq_ready='1', sq_intent='resume')
    body = dict(op='provider', keys=keys, map=map_key, round=1,
                gate_fixture=state(map_key), status_in_previous=True,
                stock_disable_in_previous=True, release_in_previous=True,
                actions=['arm', 'hold', *actions])
    body.update(extra)
    return request(body, mutation)


def g1_run(case, mutation=None):
    """G1 (_savequit_provider::loading_decided): a gate that was not asked to
    resume, or whose session cannot act, must raise no LOADING."""
    nosave = dict(tokens(Store()), sq_ready='1')
    keys, before = {
        'no_save': (nosave, ()),
        'launch_new_replace': (dict(seeded(), sq_intent='new_replace'), ()),
        'launch_new_nosave': (dict(seeded(), sq_intent='new_nosave'), ()),
        'resume_disabled': (dict(seeded(), sq_intent='resume'), ('disabled_fixture',)),
        'resume_restore_failed': (dict(seeded(), sq_intent='resume'), ('restore_failed_fixture',)),
    }[case]
    out = request({'op': 'provider', 'keys': keys, 'map': 'zm_transit', 'round': 1,
                   'gate_fixture': state('zm_transit'), 'status_in_previous': True,
                   'actions': ['arm', *before, 'hold', 'status_tick']}, mutation)
    during = [e['status'] for e in out['gateEvents'] if isinstance(e, dict) and 'status' in e]
    return during, out['steps'][-1]['value']['text']


G1_CASES = ('no_save', 'launch_new_replace', 'launch_new_nosave', 'resume_disabled',
            'resume_restore_failed')


class HudStatusTests(GSCRunner):
    def run_status(self, events, **world):
        rows = self.run_gsc(op='status', detail=True, events=events, **world)['result']
        for row in rows:
            # Never over-report: a claim implies the mock engine bit.
            if '(invincible)' in row['text'] or row['text'] == 'INVINCIBLE':
                self.assertEqual(row['invulnerable'], 1, row)
            if row['text']:
                self.assertIn(row['text'], TEXTS)
        return rows

    # --- LOADING held until the restore ends -------------------------------

    def test_loading_is_held_through_presses_until_the_gate_returns(self):
        rows = self.run_status(held_through_presses())
        self.assertEqual([r['text'] for r in rows[:5]], ['LOADING...'] * 5)
        self.assertEqual(rows[5]['text'], 'LOADED')
        self.assertEqual(rows[5]['until'], 32050)
        self.assertEqual(rows[6]['text'], 'LOADED')
        self.assertFalse(rows[7]['shown'])

    def test_loading_without_a_gate_exit_fails_open_without_loaded(self):
        rows = self.run_status(fail_open())
        self.assertEqual(rows[1]['text'], 'LOADING...')
        self.assertFalse(rows[2]['shown'])
        self.assertFalse(rows[3]['shown'], 'a late gate exit must not raise LOADED')
        self.assertNotIn('LOADED', [r['text'] for r in rows])

    def test_loading_through_the_real_gate_with_the_confirm_press_down(self):
        # The entry loop ticks while the map's callback runs (before map_start),
        # with the confirming USE still held: LOADING stays; the first tick
        # after the gate returned says LOADED.
        for answer in ('resume', 'new_replace', 'new_nosave'):
            with self.subTest(answer=answer):
                out = self.run_gsc(op='provider', keys=seeded(), map='zm_transit', round=1,
                                   gate_fixture=state('zm_transit'), gate_answer=answer,
                                   status_in_previous=True,
                                   actions=['arm', 'hold', 'status_tick'])['result']
                during = [e for e in out['gateEvents'] if isinstance(e, dict) and 'status' in e]
                self.assertEqual(len(during), 1)
                self.assertTrue(during[0]['status'].startswith('LOADING...'))
                after = out['steps'][-1]['value']['text']
                self.assertTrue(after.startswith('LOADED'), after)

    def test_a_resume_decided_before_the_gate_raises_loading_too(self):
        # Defect G1: no panel, no hold_choice() line; the gate raises it.
        out = self.run_gsc(op='provider', keys=dict(seeded(), sq_intent='resume'),
                           map='zm_transit', round=1, gate_fixture=state('zm_transit'),
                           status_in_previous=True,
                           actions=['arm', 'hold', 'status_tick'])['result']
        self.assertNotIn('provider: choice open', out['trace'])
        during = [e for e in out['gateEvents'] if isinstance(e, dict) and 'status' in e]
        self.assertEqual(during[0]['status'], 'LOADING...\n(invincible)')
        self.assertEqual(out['steps'][-1]['value']['text'], 'LOADED\n(invincible)')

    # --- LOADED on the map-start signal -------------------------------------

    def test_loaded_follows_the_completion_signal_not_a_timer(self):
        # The measured run: gate exit 1150 ms after the input (RECON.md:1635).
        rows = self.run_status([dict(LOADING, now=0), {'now': 1149},
                                {'now': 1150, 'complete': True},
                                {'now': 3149}, {'now': 3150}, {'now': 16000}])
        self.assertEqual(rows[1]['text'], 'LOADING...')
        self.assertEqual((rows[2]['text'], rows[2]['kind'], rows[2]['color']),
                         ('LOADED', 'loaded', GREEN))
        self.assertEqual(rows[3]['text'], 'LOADED')
        self.assertFalse(rows[4]['shown'])
        self.assertFalse(rows[5]['shown'])

    def test_a_refused_resume_never_says_loaded(self):
        for runtime, said in (({'intent': 'resume', 'restored': 0}, False),
                              ({'intent': 'resume', 'restored': 1}, True),
                              ({'intent': 'new_replace', 'restored': 0}, True),
                              ({'intent': 'new_nosave', 'restored': 0}, True)):
            with self.subTest(runtime=runtime):
                rows = self.run_status(refused_resume(runtime))
                self.assertEqual(rows[1]['text'] == 'LOADED', said)
                if not said:
                    self.assertFalse(rows[1]['shown'])

    # --- the indicator --------------------------------------------------------

    def test_indicator_tracks_the_resume_window_and_drops_with_its_release(self):
        rows = self.run_status(resume_window())
        self.assertEqual((rows[0]['text'], rows[0]['color']), ('INVINCIBLE', BLUE))
        self.assertEqual((rows[1]['text'], rows[1]['color']), ('LOADING...\n(invincible)', AMBER))
        self.assertEqual((rows[2]['text'], rows[2]['color']), ('LOADED\n(invincible)', GREEN))
        self.assertEqual(rows[3]['text'], 'LOADED\n(invincible)')
        self.assertEqual((rows[4]['text'], rows[4]['color']), ('INVINCIBLE', BLUE))
        self.assertEqual(rows[5]['text'], 'INVINCIBLE')
        # The release tick and the HUD tick share the clock: both drop together.
        self.assertEqual((rows[6]['shown'], rows[6]['invulnerable']), (False, 0))
        # One element for the whole sequence, one settext per distinct string.
        self.assertEqual([r['allocations'] for r in rows], [1] * 6 + [1])
        self.assertEqual(rows[5]['settexts'], 4)

    def test_no_window_no_claim(self):
        # A NEW GAME releases at the gate (R1): the line never claims.
        rows = self.run_status([dict(LOADING, now=0), {'now': 50, 'complete': True}])
        self.assertEqual([r['text'] for r in rows], ['LOADING...', 'LOADED'])
        self.assertEqual([r['invulnerable'] for r in rows], [0, 0])

    def test_indicator_is_muted_by_a_down_and_does_not_come_back(self):
        rows = self.run_status(downed_in_window())
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')
        self.assertFalse(rows[1]['shown'])
        self.assertEqual(rows[1]['void'], 1)
        # Up again, the mock still invulnerable: under-report is allowed.
        self.assertFalse(rows[2]['shown'])
        self.assertEqual(rows[2]['invulnerable'], 1)
        self.assertFalse(rows[3]['shown'])

    def test_indicator_is_muted_when_the_player_is_dead(self):
        rows = self.run_status(dead_in_window())
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')
        self.assertFalse(rows[1]['shown'])

    def test_indicator_is_muted_past_the_window_deadline(self):
        rows = self.run_status(deadline_without_release())
        self.assertEqual(rows[1]['text'], 'INVINCIBLE')
        self.assertFalse(rows[2]['shown'])

    def test_indicator_yields_to_the_panel_and_comes_back(self):
        rows = self.run_status(panel_over_window())
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')
        self.assertFalse(rows[1]['shown'])
        self.assertEqual(rows[2]['text'], 'INVINCIBLE')

    def test_end_game_drops_the_line_for_the_rest_of_the_level(self):
        rows = self.run_status(after_end_game())
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')
        self.assertEqual([r['shown'] for r in rows[1:]], [False, False, False])
        self.assertEqual(rows[-1]['live'], 0)

    def test_a_void_outlives_its_window_in_the_harness(self):
        # The harness opens windows without touching the void: only the mod's
        # S1 / S3 may clear it (the two tests below).
        rows = self.run_status([{'now': 0, 'gate': 0, 'release': True},
                                {'now': 50, 'laststand': 1, 'release': True},
                                {'now': 100, 'laststand': 0, 'gate': None, 'release': True},
                                {'now': 150, 'boundary': 10000, 'release': True}])
        self.assertFalse(rows[2]['shown'])
        self.assertEqual(rows[3]['void'], 1)
        self.assertFalse(rows[3]['shown'])

    def test_the_real_gate_window_clears_an_old_void(self):
        out = self.run_gsc(op='provider', keys=dict(seeded(), sq_intent='resume'),
                           map='zm_transit', round=1, gate_fixture=state('zm_transit'),
                           status_in_previous=True,
                           actions=['arm', 'void_fixture', 'hold', 'status_tick'])['result']
        during = [e for e in out['gateEvents'] if isinstance(e, dict) and 'status' in e]
        self.assertEqual(during[0]['status'], 'LOADING...\n(invincible)')
        self.assertEqual(out['steps'][-1]['value']['text'], 'LOADED\n(invincible)')

    def test_the_real_save_window_clears_an_old_void(self):
        out = self.run_gsc(op='provider', keys=seeded(), map='zm_transit', round=1,
                           gate_fixture=state('zm_transit'), gate_answer='resume',
                           actions=['arm', 'hold', {'op': 'advance', 'ms': 20000},
                                    'release_tick', 'void_fixture', 'boundary_begin',
                                    'status_tick'])['result']
        self.assertEqual(out['steps'][-1]['value'],
                         {'text': 'SAVING...\n(invincible)', 'invulnerable': 1})

    def test_a_last_stand_mutes_the_claim_before_any_release_tick(self):
        # F4: the render reads the down itself, not only through the latch.
        rows = self.run_status([{'now': 0, 'boundary': 10000},
                                {'now': 50, 'laststand': 1}])
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')
        self.assertEqual(rows[1]['void'], 0)
        self.assertFalse(rows[1]['shown'])

    # --- G1: LOADING only for a resume the session can act on -----------------

    def test_a_gate_without_an_active_resume_raises_no_loading(self):
        for case in G1_CASES:
            with self.subTest(case=case):
                during, after = g1_run(case)
                self.assertTrue(during, 'the entry loop ticked inside the gate')
                self.assertFalse([t for t in during if 'LOADING' in t], during)
                self.assertNotIn('LOADED', after)

    # --- the audit's display rule, map by map -------------------------------

    def test_mention_vraie_maps_claim_the_whole_window(self):
        for map_key in MENTION_VRAIE + ('ZM_TRANSIT',):
            with self.subTest(map=map_key):
                rows = self.run_status(gate_then_tail(), map=map_key)
                self.assertEqual([r['text'] for r in rows[:4]], ['INVINCIBLE'] * 4)
                self.assertFalse(rows[4]['shown'])
        rows = self.run_status(gate_then_tail(), map='zm_transit', gametype='zstandard')
        self.assertEqual(rows[3]['text'], 'INVINCIBLE')

    def test_mention_fausse_maps_claim_only_while_the_enforcer_runs(self):
        for map_key in MENTION_FAUSSE + ('ZM_BURIED',):
            with self.subTest(map=map_key):
                rows = self.run_status(gate_then_tail(stock_in_gate=True, stock_in_tail=True),
                                       map=map_key)
                # Inside the gate: re-asserted on the tick after the stock disable.
                self.assertEqual([r['text'] for r in rows[:2]], ['INVINCIBLE'] * 2)
                self.assertEqual(rows[1]['invulnerable'], 1)
                # The gate returned: the enforcer stopped, the claim with it.
                self.assertEqual([r['shown'] for r in rows[2:]], [False] * 3)
                # And it does not survive the gate: a stock disable in the
                # tail is left alone.
                self.assertEqual(rows[3]['invulnerable'], 0)
                self.assertEqual(rows[4]['invulnerable'], 0)

    def test_uncertain_maps_never_claim(self):
        for map_key in INCERTAIN:
            with self.subTest(map=map_key):
                rows = self.run_status(gate_then_tail(stock_in_gate=True), map=map_key)
                self.assertEqual([r['shown'] for r in rows], [False] * 5)
                # The enforcer still protects the frozen player, silently.
                self.assertEqual(rows[1]['invulnerable'], 1)

    def test_grief_and_turned_never_claim(self):
        for gametype in ('zgrief', 'zcleansed', ''):
            with self.subTest(gametype=gametype):
                rows = self.run_status(gate_then_tail(), map='zm_transit', gametype=gametype)
                self.assertEqual([r['shown'] for r in rows], [False] * 5)

    def test_no_rule_no_claim(self):
        # Before the gate computed the rule, nothing is claimed.
        rows = self.run_status([{'now': 0, 'boundary': 10000}], rule=False)
        self.assertFalse(rows[0]['shown'])
        self.assertEqual(rows[0]['invulnerable'], 1)

    def test_the_enforcer_leaves_a_downed_player_alone(self):
        rows = self.run_status(downed_in_gate(), map='zm_moon')
        self.assertEqual((rows[1]['shown'], rows[1]['invulnerable'], rows[1]['void']),
                         (False, 0, 1))

    def test_the_enforcer_through_the_real_gate(self):
        # sq_map_start_hold opens S1, the entry loop ticks inside the map's
        # callback after a stock disable; then the gate returns.
        for map_key, during_text, after_text in (
                ('zm_transit', 'LOADING...\n(invincible)', 'LOADED\n(invincible)'),
                ('zm_buried', 'LOADING...\n(invincible)', 'LOADED'),
                ('zm_highrise', 'LOADING...', 'LOADED')):
            with self.subTest(map=map_key):
                out = provider_gate(map_key, 'release_tick', 'status_tick', 'stock_disable',
                                    'release_tick', 'status_tick')
                during = [e for e in out['gateEvents'] if isinstance(e, dict) and 'status' in e]
                self.assertEqual(during, [{'status': during_text, 'invulnerable': 1}])
                values = [s['value'] for s in out['steps']]
                self.assertEqual(values[3], {'text': after_text, 'invulnerable': 1})
                # Past the gate a stock disable stays: the enforcer stopped.
                self.assertEqual(values[6]['invulnerable'], 0)

    def test_the_save_window_reads_saving_then_invincible(self):
        # Design 8.1 #7 through the real boundary path: S3 plus "SAVING...".
        out = self.run_gsc(op='provider', keys=seeded(), map='zm_transit', round=1,
                           gate_fixture=state('zm_transit'), gate_answer='resume',
                           actions=['arm', 'hold', {'op': 'advance', 'ms': 20000},
                                    'release_tick', 'status_tick', 'boundary_begin',
                                    'status_tick'])['result']
        values = [s['value'] for s in out['steps']]
        self.assertEqual(values[4]['invulnerable'], 0)
        self.assertNotIn('(invincible)', values[4]['text'])
        self.assertEqual(values[5], 1)
        self.assertEqual(values[6], {'text': 'SAVING...\n(invincible)', 'invulnerable': 1})

    def test_clearing_a_phase_keeps_a_live_claim_without_a_gap(self):
        # A refused save clears "SAVING..." inside its window: the indicator is
        # drawn in the same call, on the same element (no destroy/create).
        rows = self.run_status([{'now': 0, 'boundary': 0},
                                {'now': 10, 'text': 'SAVING...', 'kind': 'saving',
                                 'until': 600000, 'tick': False},
                                {'now': 20, 'clear': True, 'tick': False}])
        self.assertEqual(rows[1]['text'], 'SAVING...\n(invincible)')
        self.assertEqual(rows[2]['text'], 'INVINCIBLE')
        self.assertEqual(rows[2]['allocations'], 1)


# Each guard, the fragment that removes it, and the scenario that must then
# show the forbidden output.
MUTATIONS = {
    'loading_waits_for_the_gate': (
        '_savequit_status.gsc', 'if (kind == "loading" && complete)', 'if (kind == "loading")'),
    'loaded_reads_the_completion_signal': (
        '_savequit_hud.gsc', 'isdefined(level.sq_map_start_complete),', '0,'),
    'refused_resume_is_not_loaded': (
        '_savequit_status.gsc', 'if (kept) return "loaded";', 'return "loaded";'),
    'fail_open_does_not_say_loaded': (
        '_savequit_status.gsc', 'if (isdefined(until) && now >= until) return "clear";',
        'if (isdefined(until) && now >= until) { if (kind == "loading") return "loaded"; return "clear"; }'),
    'claim_needs_alive_and_up': (
        '_savequit_status.gsc', 'if (!alive || downed) return 0;', ''),
    'claim_reads_the_void': (
        '_savequit_status.gsc', 'if (isdefined(level.sq_guard_void)) return 0;', ''),
    'release_tick_latches_the_void': (
        '_savequit_main.gsc', 'level.sq_guard_void = 1;', '{}'),
    'claim_reads_the_deadline': (
        '_savequit_status.gsc', 'return now < until;', 'return 1;'),
    'render_yields_to_the_panel': (
        '_savequit_hud.gsc', 'if (!status_ended() && !is_open(player))', 'if (!status_ended())'),
    'end_game_is_final': (
        '_savequit_hud.gsc', '    level.sq_status_ended = 1;\n', ''),
    'claim_needs_up': (
        '_savequit_status.gsc', 'if (!alive || downed) return 0;', 'if (!alive) return 0;'),
    'void_reset_s1': (
        '_savequit_main.gsc',
        '        level.sq_gate_protected = 1;\n'
        '        // A new window starts unvoided (_savequit_status::guard_claim).\n'
        '        level.sq_guard_void = undefined;\n',
        '        level.sq_gate_protected = 1;\n'),
    'void_reset_s3': (
        '_savequit_main.gsc',
        '        level.sq_boundary_protected = 1;\n        level.sq_guard_void = undefined;\n',
        '        level.sq_boundary_protected = 1;\n'),
    'g1_intent_guard': (
        '_savequit_provider.gsc', 'if (rt.intent != "resume" || !scripts', 'if (!scripts'),
    'g1_active_guard': (
        '_savequit_provider.gsc',
        'if (rt.intent != "resume" || !scripts\\zm\\_savequit_integration::active()) return 0;',
        'if (rt.intent != "resume") return 0;'),
    'hud_reads_the_rule': (
        '_savequit_hud.gsc', 'sq_player_downed(player), level.sq_claim_rule);',
        'sq_player_downed(player), "window");'),
    'rule_silences_the_uncertain': (
        '_savequit_status.gsc',
        '    if (!isdefined(rule) || (rule != "window" && rule != "enforced")) return 0;\n', ''),
    'rule_bounds_the_enforced_maps': (
        '_savequit_status.gsc', '    if (rule != "window") return 0;\n', ''),
    'rule_reads_the_gametype': (
        '_savequit_status.gsc',
        '    if (gametype != "zclassic" && gametype != "zstandard") return "silent";\n', ''),
    'rule_lists_the_vraie_maps': (
        '_savequit_status.gsc', '        return "window";\n', '        return "silent";\n'),
    'rule_lists_the_fausse_maps': (
        '_savequit_status.gsc', '        return "enforced";\n', '        return "window";\n'),
    'enforcer_reasserts': (
        '_savequit_main.gsc', '            who enableinvulnerability();\n', ''),
    'enforcer_stops_at_gate_exit': (
        '_savequit_main.gsc',
        'isdefined(level.sq_gate_protected) && !isdefined(level.sq_map_start_complete)',
        'isdefined(level.sq_gate_protected)'),
    'enforcer_flag_is_per_tick': (
        '_savequit_main.gsc', '    level.sq_guard_enforced = undefined;\n', ''),
    'enforcer_spares_a_downed_player': (
        '_savequit_main.gsc', 'if (isdefined(who) && isalive(who) && !sq_player_downed(who))',
        'if (isdefined(who))'),
}


class HudStatusMutationTests(unittest.TestCase):
    def mutation(self, case):
        file, old, new = MUTATIONS[case]
        return {'file': file, 'old': old, 'new': new}

    def mutated(self, case, events, **world):
        return status_run(events, self.mutation(case), **world)

    def test_every_fragment_exists_once(self):
        for case, (file, old, _) in MUTATIONS.items():
            with self.subTest(case=case):
                self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1)

    def test_removing_the_completion_wait_ends_loading_early(self):
        rows = self.mutated('loading_waits_for_the_gate', held_through_presses())
        self.assertEqual(rows[0]['text'], 'LOADED')

    def test_ignoring_the_completion_signal_never_says_loaded(self):
        rows = self.mutated('loaded_reads_the_completion_signal', held_through_presses())
        self.assertNotIn('LOADED', [r['text'] for r in rows])

    def test_removing_the_restore_check_says_loaded_after_a_refusal(self):
        rows = self.mutated('refused_resume_is_not_loaded',
                            refused_resume({'intent': 'resume', 'restored': 0}))
        self.assertEqual(rows[1]['text'], 'LOADED')

    def test_a_loaded_fail_open_is_caught(self):
        rows = self.mutated('fail_open_does_not_say_loaded', fail_open())
        self.assertIn('LOADED', [r['text'] for r in rows])

    def test_removing_the_alive_check_claims_while_dead(self):
        rows = self.mutated('claim_needs_alive_and_up', dead_in_window())
        self.assertEqual(rows[1]['text'], 'INVINCIBLE')
        self.assertEqual(rows[1]['invulnerable'], 0, 'the forbidden over-report')

    def test_removing_the_void_read_claims_after_a_down(self):
        rows = self.mutated('claim_reads_the_void', downed_in_window())
        self.assertEqual(rows[2]['text'], 'INVINCIBLE')

    def test_removing_the_void_latch_claims_after_a_down(self):
        rows = self.mutated('release_tick_latches_the_void', downed_in_window())
        self.assertEqual(rows[2]['text'], 'INVINCIBLE')

    def test_removing_the_deadline_claims_past_the_window(self):
        rows = self.mutated('claim_reads_the_deadline', deadline_without_release())
        self.assertEqual(rows[2]['text'], 'INVINCIBLE')

    def test_removing_the_panel_check_draws_over_the_panel(self):
        rows = self.mutated('render_yields_to_the_panel', panel_over_window())
        self.assertEqual(rows[1]['text'], 'INVINCIBLE')

    def test_removing_the_end_latch_redraws_after_end_game(self):
        rows = self.mutated('end_game_is_final', after_end_game())
        self.assertTrue(any(r['shown'] for r in rows[2:]))

    def test_ignoring_the_down_claims_in_last_stand(self):
        rows = self.mutated('claim_needs_up', [{'now': 0, 'boundary': 10000},
                                               {'now': 50, 'laststand': 1}])
        self.assertEqual(rows[1]['text'], 'INVINCIBLE')

    def test_without_the_s1_reset_an_old_void_mutes_the_gate(self):
        out = request({'op': 'provider', 'keys': dict(seeded(), sq_intent='resume'),
                       'map': 'zm_transit', 'round': 1, 'gate_fixture': state('zm_transit'),
                       'status_in_previous': True,
                       'actions': ['arm', 'void_fixture', 'hold', 'status_tick']},
                      self.mutation('void_reset_s1'))
        self.assertEqual(out['steps'][-1]['value']['text'], 'LOADED')

    def test_without_the_s3_reset_an_old_void_mutes_the_save(self):
        out = request({'op': 'provider', 'keys': seeded(), 'map': 'zm_transit', 'round': 1,
                       'gate_fixture': state('zm_transit'), 'gate_answer': 'resume',
                       'actions': ['arm', 'hold', {'op': 'advance', 'ms': 20000},
                                   'release_tick', 'void_fixture', 'boundary_begin',
                                   'status_tick']},
                      self.mutation('void_reset_s3'))
        self.assertEqual(out['steps'][-1]['value']['text'], 'SAVING...')

    def test_without_the_intent_half_of_g1_a_new_game_says_loading_then_loaded(self):
        for case in ('no_save', 'launch_new_replace'):
            with self.subTest(case=case):
                during, after = g1_run(case, self.mutation('g1_intent_guard'))
                self.assertTrue(during[0].startswith('LOADING...'), during)
                self.assertEqual(after, 'LOADED')

    def test_without_the_active_half_of_g1_an_inert_resume_says_loading(self):
        for case in ('resume_disabled', 'resume_restore_failed'):
            with self.subTest(case=case):
                during, _ = g1_run(case, self.mutation('g1_active_guard'))
                self.assertTrue(during[0].startswith('LOADING...'), during)

    def test_ignoring_the_rule_claims_on_fausse_and_uncertain_maps(self):
        rows = self.mutated('hud_reads_the_rule', gate_then_tail(stock_in_tail=True),
                            map='zm_buried')
        self.assertEqual((rows[3]['text'], rows[3]['invulnerable']), ('INVINCIBLE', 0))
        rows = self.mutated('hud_reads_the_rule', gate_then_tail(), map='zm_highrise')
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')

    def test_without_the_silent_rule_an_uncertain_map_claims_in_the_gate(self):
        rows = self.mutated('rule_silences_the_uncertain', gate_then_tail(), map='zm_highrise')
        self.assertEqual(rows[0]['text'], 'INVINCIBLE')

    def test_without_the_window_bound_a_fausse_map_claims_after_the_gate(self):
        rows = self.mutated('rule_bounds_the_enforced_maps', gate_then_tail(stock_in_tail=True),
                            map='zm_prison')
        self.assertEqual((rows[3]['text'], rows[3]['invulnerable']), ('INVINCIBLE', 0))

    def test_without_the_gametype_check_grief_claims(self):
        rows = self.mutated('rule_reads_the_gametype', gate_then_tail(), map='zm_transit',
                            gametype='zgrief')
        self.assertEqual(rows[3]['text'], 'INVINCIBLE')

    def test_dropping_the_vraie_list_silences_a_proven_map(self):
        rows = self.mutated('rule_lists_the_vraie_maps', gate_then_tail(), map='zm_nuked')
        self.assertFalse(rows[3]['shown'])

    def test_listing_a_fausse_map_as_vraie_claims_after_the_gate(self):
        rows = self.mutated('rule_lists_the_fausse_maps', gate_then_tail(stock_in_tail=True),
                            map='zm_tomb')
        self.assertEqual((rows[3]['text'], rows[3]['invulnerable']), ('INVINCIBLE', 0))

    def test_an_enforcer_that_does_not_reassert_over_reports(self):
        rows = self.mutated('enforcer_reasserts', gate_then_tail(stock_in_gate=True),
                            map='zm_moon')
        self.assertEqual((rows[1]['text'], rows[1]['invulnerable']), ('INVINCIBLE', 0))

    def test_an_enforcer_that_outlives_the_gate_gives_the_protection_back(self):
        rows = self.mutated('enforcer_stops_at_gate_exit', gate_then_tail(stock_in_tail=True),
                            map='zm_cosmodrome')
        self.assertEqual(rows[3]['invulnerable'], 1, 'the protection survived the gate')

    def test_a_stale_enforcer_flag_claims_after_the_gate(self):
        rows = self.mutated('enforcer_flag_is_per_tick', gate_then_tail(stock_in_tail=True),
                            map='zm_temple')
        self.assertEqual((rows[3]['text'], rows[3]['invulnerable']), ('INVINCIBLE', 0))

    def test_an_enforcer_that_ignores_a_down_reenables_it(self):
        rows = self.mutated('enforcer_spares_a_downed_player', downed_in_gate(), map='zm_moon')
        self.assertEqual(rows[1]['invulnerable'], 1)


if __name__ == '__main__':
    unittest.main(verbosity=2)
