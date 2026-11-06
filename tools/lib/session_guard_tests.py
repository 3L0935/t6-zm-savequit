"""Offline acceptance tests for the session guard (docs/SPEC-v1.md §1.0).

The mod must be inert outside local solo zombies: one reason logged, nothing
chained, no thread work, no dvar touched. The real `_savequit_main::arm()`,
the real round gate, provider, HUD and seams run through the `provider` op of
tools/lib/gsc_offline.js; only the engine facts are mocked (`session`,
`clients`, `clients_at_arm`, `g_gametype`).

Each check of `mod/_savequit_session.gsc` is also removed one at a time
(`SQ_OFFLINE_MUTATION`), and the case that names it must then stop refusing:
a guard whose removal no test notices is not tested.

What this cannot prove: the values the engine really returns in a co-op lobby,
an online session or a multiplayer match, on PC or on the port. Those need a
real session (see the task report and mod/README.md, "Session guard").
"""
import json
import os
from pathlib import Path
import subprocess
import unittest

from savequit_contract import Store
from provider_tests import state, tokens

ROOT = Path(__file__).resolve().parents[2]
SESSION = '_savequit_session.gsc'


def runner(mutation=None):
    env = dict(os.environ)
    env.pop('SQ_OFFLINE_MUTATION', None)
    if mutation:
        env['SQ_OFFLINE_MUTATION'] = json.dumps(mutation)
    return subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            text=True, env=env)


def ask(node, request):
    node.stdin.write(json.dumps(request) + '\n')
    node.stdin.flush()
    line = node.stdout.readline()
    if not line:
        raise AssertionError('offline runner exited')
    return json.loads(line)


def close(node):
    node.stdin.close()
    node.wait(timeout=10)
    node.stdout.close()
    if node.returncode:
        raise AssertionError('GSC offline runner failed')


def seeded():
    store = Store()
    store.write(state('zm_transit'))
    return dict(tokens(store), sq_ready='1')


def request(actions, **facts):
    """A provider run over a committed TranZit save, with engine facts."""
    out = dict(op='provider', keys=seeded(), map='zm_transit', round=1,
               actions=actions)
    out.update(facts)
    return out


# One refused session per check. `clients_at_arm=0` is the realistic init of a
# solo game: custom init() runs before any client connects.
REFUSED_AT_INIT = {
    'two_clients': (dict(clients=2, clients_at_arm=2), 'init: 2 clients'),
    'two_expected': (dict(clients_at_arm=0, session={'expected': 2}), 'init: 2 expected clients'),
    'online': (dict(clients_at_arm=0, session={'online': 1}), 'init: online session'),
    'private_online': (dict(clients_at_arm=0, session={'private_online': 1}),
                       'init: private online session'),
    'multiplayer': (dict(clients_at_arm=0, launch_dvars={'g_gametype': 'tdm'}),
                    'init: gametype "tdm" is not zombies'),
    'no_gametype': (dict(clients_at_arm=0, launch_dvars={'g_gametype': ''}),
                    'init: gametype "" is not zombies'),
    # Fail-closed: a builtin that pushes no value (a guest `nop; ret` stub)
    # must refuse, never read as "not online" or "one client".
    'online_unreadable': (dict(clients_at_arm=0, session={'online': None}),
                          'init: online state unreadable'),
    'private_unreadable': (dict(clients_at_arm=0, session={'private_online': None}),
                           'init: private online state unreadable'),
    'expected_unreadable': (dict(clients_at_arm=0, session={'expected': None}),
                            'init: expected clients unreadable'),
}

# The check each case depends on, as it reads in the source. Removing it must
# make the case arm (init) or pass the gate (gate).
MUTATIONS = {
    'two_clients': ('else if (count > 1) return "" + count + " clients";', ''),
    'two_expected': ('if (expected > 1) return "" + expected + " expected clients";', ''),
    'online': ('if (online) return "online session";', ''),
    'private_online': ('if (private_online) return "private online session";', ''),
    'online_unreadable': ('if (!isdefined( online )) return "online state unreadable";', ''),
    'private_unreadable': ('if (!isdefined( private_online )) return "private online state unreadable";', ''),
    'expected_unreadable': ('if (!isdefined( expected )) return "expected clients unreadable";', ''),
    'multiplayer': ('|| getsubstr( gametype, 0, 1 ) != "z"', ''),
    # The size test only keeps getsubstr off an empty string; an empty
    # gametype is refused by the condition as a whole.
    'no_gametype': ('if (!gametype.size || getsubstr( gametype, 0, 1 ) != "z")',
                    'if (0)'),
    'gate_clients': ('if (count != 1) return "" + count + " clients";', ''),
}

# Refused only at the round gate: nobody is visible at init, so these arm.
REFUSED_AT_GATE = {
    'coop_at_gate': (dict(clients=2, clients_at_arm=0), 'gate: 2 clients'),
    'empty_gate': (dict(clients=0), 'gate: 0 clients'),
}


class SessionGuardTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.node = runner()

    @classmethod
    def tearDownClass(cls):
        close(cls.node)

    def run_gsc(self, req):
        return ask(self.node, req)['result']

    def assert_inert_at_init(self, out, reason):
        self.assertEqual(out['steps'][0]['value'], 0)
        self.assertEqual(out['armed'], 0)
        self.assertEqual(out['chained'], 0, 'the round gate must stay the stock one')
        self.assertEqual(out['writes'], [], 'no dvar may be touched')
        self.assertEqual(out['keys'], seeded(), 'sq_intent and the store stay as found')
        self.assertEqual(out['logs'], ['sq_session|inert|' + reason + '\n'])
        self.assertEqual(out['session_refused'], reason)
        self.assertEqual(set(out['order']), {'arm'}, 'no seam may run')

    # --- the supported session ------------------------------------------

    def test_solo_local_zombies_arms_and_the_panel_opens(self):
        for at_arm in (0, 1):
            with self.subTest(clients_at_arm=at_arm):
                out = self.run_gsc(request(['arm', 'open'], clients_at_arm=at_arm))
                self.assertEqual(out['steps'][0]['value'], 1)
                self.assertEqual(out['armed'], 1)
                self.assertEqual(out['chained'], 1)
                self.assertEqual(out['steps'][1]['value'], 1)
                self.assertEqual(out['steps'][1]['open'], 1)
                self.assertEqual(out['steps'][1]['mode'], 'choice')
                self.assertEqual(out['writes'], [['sq_intent', '']])
                self.assertEqual(out['logs'], [])
                self.assertIsNone(out['session_refused'])

    def test_solo_gate_asks_then_restores_as_before(self):
        out = self.run_gsc(request(['arm', 'hold'], clients_at_arm=0,
                                   gate_fixture=state('zm_transit'), gate_answer='resume'))
        self.assertEqual(out['order'], ['arm', 'choice', 'map_start'])
        self.assertIn('question', out['gateEvents'])
        self.assertEqual(out['gateEvents'].count('restore'), 1)
        self.assertLess(out['gateEvents'].index('previous'), out['gateEvents'].index('restore'))
        self.assertEqual(out['previous_calls'], 1)
        self.assertEqual(out['intent'], 'resume')
        self.assertEqual(out['logs'], [])

    def test_every_zombies_gametype_is_admitted(self):
        for gametype in ('zclassic', 'zstandard', 'zgrief', 'zcleansed', 'ZCLASSIC'):
            with self.subTest(gametype=gametype):
                out = self.run_gsc(request(['arm'], launch_dvars={'g_gametype': gametype}))
                self.assertEqual(out['steps'][0]['value'], 1)

    # --- refused at script init -----------------------------------------

    def test_refused_sessions_stay_inert_at_init(self):
        for case, (facts, reason) in REFUSED_AT_INIT.items():
            with self.subTest(case=case):
                out = self.run_gsc(request(['arm', 'arm', 'open'], **facts))
                self.assert_inert_at_init(out, reason)
                self.assertEqual(out['steps'][1]['value'], 0, 'a second arm() stays refused')
                # Nothing registered a provider: the panel cannot open.
                self.assertEqual(out['steps'][2]['value'], 0)
                self.assertEqual(out['steps'][2]['open'], 0)

    # --- refused at the round gate --------------------------------------

    def test_coop_invisible_at_init_is_refused_at_the_gate(self):
        facts, reason = REFUSED_AT_GATE['coop_at_gate']
        out = self.run_gsc(request(['arm', 'hold', 'open', 'prompt', 'boundary', 'death'],
                                   gate_fixture=state('zm_transit'), gate_answer='resume',
                                   **facts))
        self.assertEqual(out['steps'][0]['value'], 1, 'nothing at init tells co-op apart')
        self.assertEqual(out['steps'][1]['value'], 0)
        # The stock callback still runs, so the round driver resumes as stock.
        self.assertEqual(out['previous_calls'], 1)
        self.assertEqual(out['gateEvents'], ['previous'], 'no question, no capture, no restore')
        self.assertEqual(out['order'], ['arm'])
        self.assertEqual(out['invulnerable'], 0)
        self.assertEqual(out['armed'], 0)
        for step in out['steps'][2:]:
            self.assertEqual(step['value'], 0)
            self.assertEqual(step['open'], 0)
        # arm() consumed the launch dvar before the gate could know; nothing else.
        self.assertEqual(out['writes'], [['sq_intent', '']])
        self.assertEqual(out['logs'], ['sq_session|inert|' + reason + '\n'])
        self.assertIn('session: inert (2 clients)', out['trace'])
        self.assertNotIn('death: save destroyed', out['trace'])

    def test_gate_without_a_client_is_refused(self):
        facts, reason = REFUSED_AT_GATE['empty_gate']
        out = self.run_gsc(request(['arm', 'hold'], gate_fixture=state('zm_transit'),
                                   gate_answer='resume', **facts))
        self.assertEqual(out['steps'][0]['value'], 1)
        self.assertEqual(out['gateEvents'], ['previous'])
        self.assertEqual(out['logs'], ['sq_session|inert|' + reason + '\n'])

    def test_refused_session_gets_no_boundary_protection(self):
        # The diagnostic eager boundary calls the begin half before the write
        # checks active(): a refused co-op session must not be made invulnerable.
        facts, _ = REFUSED_AT_GATE['coop_at_gate']
        out = self.run_gsc(request(['arm', 'hold', 'boundary_begin'],
                                   gate_fixture=state('zm_transit'), gate_answer='resume',
                                   **facts))
        self.assertEqual(out['steps'][2]['value'], 0)
        self.assertEqual(out['invulnerable'], 0)

    def test_solo_boundary_protection_is_unchanged(self):
        out = self.run_gsc(request(['arm', 'boundary_begin'], clients_at_arm=0))
        self.assertEqual(out['steps'][1]['value'], 1)
        self.assertEqual(out['invulnerable'], 1)
        self.assertIsNone(out['session_refused'])


class SessionGuardMutationTests(unittest.TestCase):
    """Remove each check in turn: the case that names it must arm again."""

    def armed_with(self, mutation, facts, actions=('arm',)):
        node = runner(mutation)
        try:
            return ask(node, request(list(actions), **facts))['result']
        finally:
            close(node)

    def test_every_fragment_exists_in_the_source(self):
        source = (ROOT / 'mod' / SESSION).read_text()
        for case, (old, _) in MUTATIONS.items():
            with self.subTest(case=case):
                self.assertEqual(source.count(old), 1)

    def test_removing_a_check_lets_its_session_arm(self):
        for case, (facts, _) in REFUSED_AT_INIT.items():
            with self.subTest(case=case):
                old, new = MUTATIONS[case]
                out = self.armed_with({'file': SESSION, 'old': old, 'new': new}, facts)
                self.assertEqual(out['steps'][0]['value'], 1,
                                 case + ': the refusal does not depend on its check')
                self.assertEqual(out['logs'], [])

    def test_removing_the_gate_count_lets_the_gate_through(self):
        old, new = MUTATIONS['gate_clients']
        for case, (facts, _) in REFUSED_AT_GATE.items():
            with self.subTest(case=case):
                out = self.armed_with({'file': SESSION, 'old': old, 'new': new},
                                      dict(facts, gate_fixture=state('zm_transit'),
                                           gate_answer='resume'),
                                      actions=('arm', 'hold'))
                self.assertEqual(out['steps'][0]['value'], 1)
                self.assertNotEqual(out['gateEvents'], ['previous'],
                                    case + ': the refusal does not depend on the gate count')
                self.assertEqual(out['logs'], [])

    def test_removing_the_boundary_guard_protects_a_refused_session(self):
        facts, _ = REFUSED_AT_GATE['coop_at_gate']
        mutation = {'file': '_savequit_main.gsc',
                    'old': 'if (scripts\\zm\\_savequit_session::refused()) return 0;',
                    'new': ''}
        out = self.armed_with(mutation, dict(facts, gate_fixture=state('zm_transit'),
                                             gate_answer='resume'),
                              actions=('arm', 'hold', 'boundary_begin'))
        self.assertEqual(out['invulnerable'], 1,
                         'the boundary guard is not what keeps a refused session unprotected')

if __name__ == '__main__':
    unittest.main(verbosity=2)
