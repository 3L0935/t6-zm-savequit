"""Phase banner accuracy and the invulnerability indicator, executed offline.

Design: research/hud-status-accuracy.md (task t_29322312). One test per
decision branch, all through the real sources (_savequit_status,
_savequit_hud, _savequit_main, _savequit_provider) via tools/lib/gsc_offline.js:

- LOADING is held until the round gate returns, whatever the buttons do;
- LOADED is raised by level.sq_map_start_complete, not by a timer or a press;
- "(invincible)" is only said while a mod window holds and nothing observable
  can have revoked it; every doubt mutes it.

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


def status_run(events, mutation=None):
    """One `status` request, on a fresh (optionally mutated) runner."""
    return request({'op': 'status', 'detail': True, 'events': events}, mutation)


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


class HudStatusTests(GSCRunner):
    def run_status(self, events):
        rows = self.run_gsc(op='status', detail=True, events=events)['result']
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

    def test_a_new_window_clears_an_old_void(self):
        rows = self.run_status([{'now': 0, 'gate': 0, 'release': True},
                                {'now': 50, 'laststand': 1, 'release': True},
                                {'now': 100, 'laststand': 0, 'gate': None, 'release': True},
                                {'now': 150, 'boundary': 10000, 'release': True}])
        self.assertFalse(rows[2]['shown'])
        self.assertEqual(rows[3]['text'], 'INVINCIBLE')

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
}


class HudStatusMutationTests(unittest.TestCase):
    def mutated(self, case, events):
        file, old, new = MUTATIONS[case]
        return status_run(events, {'file': file, 'old': old, 'new': new})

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


if __name__ == '__main__':
    unittest.main(verbosity=2)
