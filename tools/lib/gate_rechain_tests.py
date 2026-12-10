"""Offline acceptance tests for the gate re-chain (research/release-packaging.md §C.2.4).

Freeing slots under the 64-script cap brings back DLC5's `zzz_protoround` on
its nine maps. Its `init()` runs after ours and assigns
`level.initial_round_wait_func = ::proto_initial_round_wait` without chaining,
so the round driver would never call our gate: no question, no resume.

What runs here: the real `_savequit_main::arm()`, `sq_gate_rechain()`,
`sq_gate_release_tick()` and `sq_map_start_hold()`, the real provider, HUD,
integration seam and store reader, through the `provider` op of
tools/lib/gsc_offline.js. Mocked: the map's own wait callback (`map_wait`), the
third-party `init()` assignment (`third_party_wait`, protoround's shape;
`third_party_chain`, a waiter that chains what it finds) and the round driver's
call (`round_think`, `_zm.gsc:3397-3401`).

The wiring the VM owns (main.gsc's `waittillframeend` thread, the entry tick)
cannot execute offline; it is checked on the source and on the fused release
file, and the init order on the nine DLC5 maps is read from the loader model
(tools/lib/cap_model.py, checked against two 2.3 logs by tools/test_script_budget.py).

Each piece of the re-chain is removed in turn (`SQ_OFFLINE_MUTATION`) and the
case that depends on it must then fail.

What this cannot prove: that `waittillframeend` in a thread started by a custom
init() resumes after every other custom init() of the same `scrcustom_run` loop
on the port. The entry tick re-asserts the chain every 50 ms anyway, before the
round driver reaches the callback; the in-game check is the
`sq_gate|rechained|1` logprint line in games_mp.log on a DLC5 map.
"""
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import unittest

from savequit_contract import Store
from provider_tests import state, tokens
from session_guard_tests import ask, close

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from cap_model import collect, parse_listing, replace_ours  # noqa: E402
from release_fusion import Fusion  # noqa: E402

MAIN = '_savequit_main.gsc'
LISTING = ROOT / 'research' / 'evidence' / 'script-cap' / 'device-gsc-sha256-2026-11-10.txt'
DLC5_MAPS = ('zm_prototype', 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater',
             'zm_cosmodrome', 'zm_pentagon', 'zm_temple', 'zm_moon')
OURS = re.compile(r'^scripts/zm/(main|_savequit_[a-z0-9_]+|zzz_sq_[a-z0-9_]+|sq_[a-z0-9_]+)\.gsc$')

# The fragments the mutations remove. Each must exist exactly once.
MUTATIONS = {
    'reassert': ('    level.initial_round_wait_func = scripts\\zm\\_savequit_main::sq_map_start_hold;\n'
                 '    if (!isdefined( level.sq_gate_rechained ))',
                 '    if (!isdefined( level.sq_gate_rechained ))'),
    'tick': ('    sq_gate_rechain();\n    return released;', '    return released;'),
    'reentry': ('    if (isdefined( level.sq_gate_entered )) return sq_map_start_nested();\n', ''),
}


def runner(mutation=None):
    # A mutation may recurse without bound; the runner's stack trace is the
    # expected failure, not test output.
    env = dict(os.environ)
    env.pop('SQ_OFFLINE_MUTATION', None)
    if mutation:
        env['SQ_OFFLINE_MUTATION'] = json.dumps(mutation)
    return subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL if mutation else None,
                            text=True, env=env)


def moon_request(actions):
    store = Store()
    store.write(state('zm_moon'))
    return dict(op='provider', keys=dict(tokens(store), sq_ready='1'), map='zm_moon',
                round=1, actions=list(actions), gate_fixture=state('zm_moon'),
                gate_answer='resume')


def run(actions, mutation=None, **facts):
    node = runner(mutation)
    try:
        request = moon_request(actions)
        request.update(facts)
        return ask(node, request)['result']
    finally:
        close(node)


def events(out):
    return [e for e in out['gateEvents'] if isinstance(e, str)]


GATE_WITH_PROTOROUND = ['question', 'choice_complete', 'third_party',
                        'read_restore', 'validate', 'pre_restore', 'restore']


class GateRechainTests(unittest.TestCase):
    def test_without_rechain_protoround_takes_the_gate(self):
        # The reproduction: protoround's init() after ours and nothing else.
        out = run(['map_wait', 'arm', 'third_party_wait', 'round_think'])
        self.assertEqual(out['steps'][1]['value'], 1)
        self.assertEqual(events(out), ['third_party'])
        self.assertEqual(out['chained'], 0)
        self.assertEqual(out['intent'], 'none')

    def test_rechain_after_init_restores_the_gate(self):
        out = run(['map_wait', 'arm', 'third_party_wait', 'rechain', 'round_think'])
        self.assertEqual(out['steps'][3]['value'], 1)
        # Protoround's waiter runs inside the gate, after the question and
        # before the replay: where the map's own callback ran before.
        self.assertEqual(events(out), GATE_WITH_PROTOROUND)
        self.assertEqual(out['chained'], 1)
        self.assertEqual(out['intent'], 'resume')
        self.assertEqual(out['entered'], 1)
        self.assertEqual(out['logs'], ['sq_gate|rechained|1\n'])
        self.assertIn('main: gate re-chained 1', out['trace'])

    def test_entry_tick_rechains_a_late_assignment(self):
        out = run(['map_wait', 'arm', 'third_party_wait', 'tick', 'round_think'])
        self.assertEqual(events(out), GATE_WITH_PROTOROUND)
        self.assertEqual(out['logs'], ['sq_gate|rechained|1\n'])

    def test_rechain_is_a_no_op_while_the_gate_is_on_top(self):
        out = run(['map_wait', 'arm', 'rechain', 'tick', 'round_think'])
        self.assertEqual(out['steps'][2]['value'], 0)
        self.assertEqual(events(out), ['question', 'choice_complete', 'map_wait',
                                       'read_restore', 'validate', 'pre_restore', 'restore'])
        self.assertEqual(out['logs'], [])

    def test_a_chaining_third_party_runs_the_map_wait_once(self):
        out = run(['map_wait', 'arm', 'third_party_chain', 'rechain', 'round_think'])
        self.assertEqual(events(out), ['question', 'choice_complete', 'third_party_before',
                                       'map_wait', 'third_party_after',
                                       'read_restore', 'validate', 'pre_restore', 'restore'])
        self.assertEqual(out['logs'], ['sq_gate|rechained|1\n'])

    def test_the_gate_body_runs_once(self):
        out = run(['map_wait', 'arm', 'round_think', 'round_think'])
        self.assertEqual(out['steps'][3]['value'], 0)
        self.assertEqual(events(out).count('question'), 1)
        self.assertEqual(events(out).count('map_wait'), 1)

    def test_no_rechain_once_the_gate_was_entered(self):
        out = run(['map_wait', 'arm', 'round_think', 'third_party_wait', 'rechain', 'tick'])
        self.assertEqual(out['steps'][4]['value'], 0)
        self.assertEqual(out['chained'], 0)
        self.assertEqual(out['logs'], [])

    def test_an_inert_session_never_rechains(self):
        out = run(['map_wait', 'arm', 'third_party_wait', 'rechain', 'tick', 'round_think'],
                  clients=2, clients_at_arm=2)
        self.assertEqual(out['steps'][1]['value'], 0)
        self.assertEqual(out['steps'][3]['value'], 0)
        self.assertEqual(events(out), ['third_party'])
        self.assertEqual([l for l in out['logs'] if l.startswith('sq_gate')], [])

    def test_no_installer_never_rechains(self):
        out = run(['map_wait', 'arm', 'third_party_wait', 'rechain', 'round_think'],
                  keys={})
        self.assertEqual(out['steps'][1]['value'], 0)
        self.assertEqual(out['steps'][3]['value'], 0)
        self.assertEqual(events(out), ['third_party'])


class GateRechainMutationTests(unittest.TestCase):
    """Remove one piece of the re-chain: the case that depends on it must fail."""

    def test_every_fragment_exists_once(self):
        source = (ROOT / 'mod' / MAIN).read_text()
        for case, (old, _) in MUTATIONS.items():
            with self.subTest(case=case):
                self.assertEqual(source.count(old), 1)

    def mutated(self, case, actions):
        old, new = MUTATIONS[case]
        return run(actions, {'file': MAIN, 'old': old, 'new': new})

    def test_without_the_reassertion_protoround_wins(self):
        out = self.mutated('reassert', ['map_wait', 'arm', 'third_party_wait', 'rechain',
                                        'round_think'])
        self.assertNotEqual(events(out), GATE_WITH_PROTOROUND)
        self.assertNotIn('question', events(out))
        self.assertEqual(out['intent'], 'none')

    def test_without_the_tick_call_a_late_assignment_wins(self):
        out = self.mutated('tick', ['map_wait', 'arm', 'third_party_wait', 'tick',
                                    'round_think'])
        self.assertEqual(events(out), ['third_party'])

    def test_without_the_reentry_guard_a_chaining_waiter_reenters_the_gate(self):
        try:
            out = self.mutated('reentry', ['map_wait', 'arm', 'third_party_chain', 'rechain',
                                           'round_think'])
        except AssertionError:
            return  # unbounded recursion: the runner died, which is the failure
        self.assertNotEqual(events(out).count('question'), 1)


class GateRechainWiringTests(unittest.TestCase):
    """The VM-only wiring, read on the source and on the fused release."""

    @classmethod
    def setUpClass(cls):
        cls.fusion = Fusion(ROOT / 'mod')
        cls.files = cls.fusion.emit_all()

    @staticmethod
    def body(text, name):
        match = re.search(r'^' + name + r'\(\)\s*\{(.*?)^\}', text, re.M | re.S)
        assert match, name
        return '\n'.join(line.split('//', 1)[0] for line in match.group(1).splitlines())

    def test_main_starts_the_frame_end_rechain_after_arming(self):
        source = (ROOT / 'mod/main.gsc').read_text()
        init = self.body(source, 'init')
        arm = init.index('::arm()')
        thread = init.index('level thread sq_rechain_after_init();')
        self.assertLess(arm, thread)
        late = self.body(source, 'sq_rechain_after_init').split()
        self.assertEqual(late, ['waittillframeend;', 'scripts\\zm\\_savequit_main::sq_gate_rechain();'])
        entry = self.body(source, 'sq_watch_entry')
        self.assertIn('scripts\\zm\\_savequit_main::sq_gate_release_tick();', entry)

    def test_release_entry_keeps_the_wiring(self):
        runtime = self.files['sq_runtime.gsc']
        init = self.body(runtime, 'init')
        # `arm` collides with other modules of the file: fused as `main_arm`.
        self.assertLess(init.index('main_arm()'), init.index('level thread sq_rechain_after_init();'))
        self.assertEqual(self.body(runtime, 'sq_rechain_after_init').split(),
                         ['waittillframeend;', 'sq_gate_rechain();'])
        tick = self.body(runtime, 'sq_gate_release_tick').split()
        self.assertEqual(tick[-3:], ['sq_gate_rechain();', 'return', 'released;'])
        rechain = self.body(runtime, 'sq_gate_rechain')
        self.assertIn('level.initial_round_wait_func = ::sq_map_start_hold;', rechain)
        self.assertIn('current == ::sq_map_start_hold', rechain)
        # The pointer the gate compares is the one arm() installed.
        self.assertIn('level.initial_round_wait_func = ::sq_map_start_hold;',
                      self.body(runtime, 'main_arm'))

    def test_dlc5_init_order_puts_protoround_after_our_entry(self):
        # Static proof on the nine DLC5 maps: with the release installed,
        # nothing is refused, both protoround copies load, and both run their
        # init() after sq_runtime's (scrcustom_run walks the set in order).
        release = sorted('scripts/zm/' + name for name in self.files)
        paths = replace_ours(parse_listing(LISTING.read_text()), OURS.match, release)
        for mapname in DLC5_MAPS:
            with self.subTest(map=mapname):
                budget = collect(paths, mapname, 'mods/DLC5')
                self.assertEqual(budget.refused, [])
                order = [e.path for e in budget.loaded]
                ours = order.index('scripts/zm/sq_runtime.gsc')
                proto = [i for i, p in enumerate(order) if p.endswith('/zzz_protoround.gsc')]
                self.assertEqual(len(proto), 2)
                self.assertTrue(all(i > ours for i in proto))


if __name__ == '__main__':
    unittest.main(verbosity=2)
