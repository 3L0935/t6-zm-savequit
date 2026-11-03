"""The startup latency probe stays opt-in, its keys stay out of the save pool, and
a stale or partial run can never be read as a measurement.

The two failure modes this file guards against, both found in review:

* the installer preserves existing values on purpose, so without the mandatory
  pre-run reset a second run that dies early keeps the previous run's stamps;
* a single flat counter proves nothing (a closed panel loop and an ended
  sampler both freeze it), so the reader must refuse a partial timeline instead
  of computing deltas from it.
"""
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE.parents[1] / 'lib'))
import savequit_contract as contract

# The writer split is declared once in the contract: the mod helper emits one
# clock per point, the standalone probe its own start and the sampled counters.
MOD_POINTS = set(contract.LATENCY_MOD_POINTS)
PROBE_ONLY = set(contract.LATENCY_PROBE_POINTS)
ALL_KEYS = tuple(contract.LATENCY_PROBE_KEYS)
RESET = ROOT / 'tools/install_save_keys.py'
READER = HERE / 'read_latency.py'


def function_bodies(source):
    """Map function name -> body, for the flat GSC files used here."""
    return {match.group(1): match.group(2) for match in
            re.finditer(r'^([a-z_]\w*)\([^)]*\)\s*\n\{(.*?)^\}', source, re.S | re.M)}


def config_text(values, extra='seta unrelated "1"\n'):
    return extra + ''.join(f'seta {key} "{values.get(key, "")}"\n' for key in ALL_KEYS)


def complete_run(token='20261103T101500Z', arm='arm'):
    """A fully populated, monotonic archive, in the order the mod stamps it."""
    points = [
        ('sq_lat_probe_init', 900),
        ('sq_lat_mod_init', 1000),
        ('sq_lat_gate_enter', 1100),
        ('sq_lat_gate_ready', 2500),
        ('sq_lat_panel_request', 3000),
        ('sq_lat_panel_first_tick', 9000),
        ('sq_lat_panel_first_input', 12000),
        ('sq_lat_restore_end', 25000),
        ('sq_lat_gate_exit', 25050),
        ('sq_lat_entry_first_tick', 26000),
    ]
    values = {key: str(stamp) for key, stamp in points}
    values.update({
        'sq_latency_gate': arm,
        'sq_lat_run': token,
        'sq_lat_probe_run': token,
        'sq_lat_probe_mod': '1',
        'sq_lat_probe_ticks': '1200',
        'sq_lat_probe_ms': '60000',
        'sq_lat_probe_done': '0',
        'sq_lat_entry_ticks': '1100',
        'sq_lat_panel_ticks': '40',
    })
    return values


def run(*args):
    return subprocess.run([sys.executable, *map(str, args)],
                          capture_output=True, text=True, check=False)


class LatencyProbeDeclarationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.probe = (HERE / 'zzz_sq_latency.gsc').read_text()
        cls.helper = (ROOT / 'mod/_savequit_latency.gsc').read_text()
        cls.readme = (HERE / 'README.md').read_text()

    def test_lab_keys_are_declared_and_outside_the_pool(self):
        lab = contract.latency_probe_declarations()
        self.assertEqual(sorted(lab), sorted(contract.LATENCY_PROBE_KEYS))
        production = contract.install_declarations()
        for key in lab:
            self.assertNotIn(key, production, f'{key} leaked into the save pool')

    def test_every_key_is_declared_empty_in_the_readme(self):
        for key in contract.LATENCY_PROBE_KEYS:
            self.assertIn(f'seta {key} "', self.readme,
                          f'{key} is not in the README protocol')

    def test_the_two_writers_split_the_keys_exactly(self):
        probe_names = set(re.findall(r'\b(?:setdvar|getdvar)\s*\(\s*"([^"]+)"', self.probe))
        # The mod half goes through the first-wins helper: the key is the
        # argument of stamp(), and stamp() writes the value it is given.
        helper_names = set(re.findall(r'\bstamp\s*\(\s*"([^"]+)"', self.helper))
        self.assertEqual(probe_names, PROBE_ONLY | {'sq_latency_gate'})
        self.assertEqual(helper_names, MOD_POINTS)
        self.assertEqual(probe_names | helper_names, set(contract.LATENCY_PROBE_KEYS))

    def test_every_mod_stamp_is_armed_by_the_probe_gate(self):
        bodies = function_bodies(self.helper)
        writers = sorted(name for name, body in bodies.items() if 'setdvar(' in body)
        self.assertEqual(writers, ['stamp'],
                         'a measured point writes outside the armed stamp helper')
        stamp = bodies['stamp']
        self.assertIn('!armed()', stamp,
                      'stamp() writes a dvar without the armed() guard')
        self.assertLess(stamp.index('!armed()'), stamp.index('setdvar('),
                        'the arm verdict must be tested before the write')
        armed = bodies['armed']
        self.assertIn('getdvar("sq_latency_gate")', armed)
        self.assertIn('!= "arm"', armed)

    def test_no_level_field_is_written_while_unarmed(self):
        """The claim next to armed() is asserted, not just commented.

        The cached verdict is the one level field an unarmed build may create,
        and it is written only after the arm key was read. Every other level
        field of the helper sits behind the armed() guard.
        """
        bodies = function_bodies(self.helper)
        verdict = bodies['armed']
        read = verdict.index('getdvar("sq_latency_gate")')
        assignments = list(re.finditer(
            r'level\.sq_lat_\w+\s*(?:=(?!=)|\+\+)', verdict))
        self.assertTrue(assignments, 'armed() no longer caches its verdict')
        for match in assignments:
            self.assertLess(read, match.start(),
                            'the cached verdict is written before the arm key '
                            'is read')
        for name, body in bodies.items():
            if name == 'armed':
                continue
            for match in re.finditer(
                    r'level\.sq_lat_\w+\s*(?:=(?!=)|\+\+)', body):
                self.assertIn('!armed()', body[:match.start()],
                              f'{name} writes a level field before the '
                              'armed() guard')

    def test_every_mod_stamp_is_first_wins_across_a_launch(self):
        """A second map load in the same process must not rewrite the timeline.

        The probe keeps its own level-1 stamps and refuses the second level, so
        a mod stamp written again there would leave the run half-updated and the
        reader misdiagnosing it. `stamp()` refuses a non-empty key, and the
        helper never arms at all once the first level stamped its init point.
        """
        bodies = function_bodies(self.helper)
        stamp = bodies['stamp']
        self.assertRegex(stamp, r'getdvar\s*\(\s*key\s*\)\s*!=\s*""',
                         'stamp() can rewrite an existing value')
        for key in sorted(MOD_POINTS):
            self.assertIn(f'stamp("{key}")', self.helper,
                          f'{key} is not stamped through the first-wins helper')
        self.assertIn('getdvar("sq_lat_mod_init") != ""', bodies['armed'],
                      'the helper must refuse a second level of the same launch')

    def test_the_probe_is_inert_without_the_gate(self):
        init = function_bodies(self.probe)['init']
        self.assertIn('getdvar("sq_latency_gate") != "arm"', init)
        self.assertLess(init.index('getdvar('), init.index('setdvar('),
                        'the probe must test the gate before its first write')
        self.assertNotRegex(self.probe.lower(), r'\b(?:printline|println|iprintln|logprint)\b')

    def test_the_probe_refuses_to_overwrite_an_older_timeline(self):
        """The reset is the only way to clear the keys; the probe must not do it.

        A reset at probe init would run at an unknown point of the script load
        order and could erase a mod stamp written earlier in this same level.
        So the probe refuses instead: every probe-owned key is inspected before
        any write, and the refusal leaves the older timeline untouched.
        """
        bodies = function_bodies(self.probe)
        fresh = bodies['fresh']
        for key in sorted(PROBE_ONLY - {'sq_lat_run'}):
            self.assertIn(f'getdvar("{key}")', fresh,
                          f'{key} is not inspected by fresh()')
        init = bodies['init']
        first_write = init.index('setdvar(')
        self.assertIn('!fresh()', init[:first_write],
                      'the residue check must run before the first write')
        self.assertIn('getdvar("sq_lat_run")', init[:first_write],
                      'an absent run token must also refuse')
        self.assertIn('sq_lat_probe_repeat', init[first_write:first_write + 80])
        self.assertNotIn('setdvar("sq_lat_probe_init"', init[:init.index('!fresh()')])

    def test_all_eight_points_are_wired_in_the_mod(self):
        call_sites = {
            'mod/_savequit_main.gsc': (
                '::arm()', '::gate_enter()', '::restore_end()', '::gate_exit()'),
            'mod/_savequit_hud.gsc': (
                '::panel_request()', '::panel_first_tick()', '::panel_first_input()'),
            'mod/main.gsc': ('::entry_tick()',),
        }
        for relative, calls in call_sites.items():
            source = (ROOT / relative).read_text()
            for call in calls:
                self.assertIn('_savequit_latency' + call, source,
                              f'{relative} does not call {call}')

    def test_installer_option_declares_only_the_lab_keys(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text('seta unrelated "1"\n')
            result = run(RESET, '--config', config, '--latency-probe', '--dry-run')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn(f'would add {len(contract.LATENCY_PROBE_KEYS)} declarations',
                          result.stdout)


class LatencyResetTests(unittest.TestCase):
    """The mandatory pre-run reset: the installer preserves values, so only this
    command makes a short second run distinguishable from a valid measurement."""

    def test_reset_clears_a_populated_prior_run(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text(config_text(complete_run()))
            result = run(RESET, '--config', config, '--latency-reset')
            self.assertEqual(result.returncode, 0, result.stderr)
            text = config.read_text()
            for key in ALL_KEYS:
                match = re.search(r'^seta ' + re.escape(key) + r' "([^"]*)"$', text, re.M)
                self.assertIsNotNone(match, f'{key} vanished from the config')
                if key == 'sq_lat_run':
                    self.assertRegex(match[1], r'^\d{8}T\d{6}Z$')
                else:
                    self.assertEqual(match[1], '', f'{key} kept a stale value')
            self.assertIn('seta unrelated "1"', text)
            token = re.search(r'^seta sq_lat_run "([^"]+)"$', text, re.M)[1]
            self.assertIn(f'run token {token}', result.stdout)

    def test_reset_is_idempotent_and_renews_only_the_token(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text(config_text(complete_run()))
            self.assertEqual(run(RESET, '--config', config, '--latency-reset').returncode, 0)
            second = run(RESET, '--config', config, '--latency-reset')
            self.assertEqual(second.returncode, 0, second.stderr)
            self.assertIn('cleared', second.stdout)
            text = config.read_text()
            for key in ALL_KEYS:
                if key != 'sq_lat_run':
                    self.assertRegex(text, r'(?m)^seta ' + re.escape(key) + r' ""$',
                                     msg=key)
            self.assertRegex(text, r'(?m)^seta sq_lat_run "\d{8}T\d{6}Z"$')

    def test_reset_preserves_line_endings_and_foreign_lines(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            original = config_text(complete_run(), extra='')
            config.write_bytes(original.replace('\n', '\r\n').encode())
            result = run(RESET, '--config', config, '--latency-reset')
            self.assertEqual(result.returncode, 0, result.stderr)
            data = config.read_bytes()
            self.assertNotIn(b'\n', data.replace(b'\r\n', b''),
                             'the reset wrote a bare LF into a CRLF config')
            self.assertIn(b'seta sq_lat_mod_init ""\r\n', data)

    def test_reset_refuses_a_config_without_the_declarations(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            original = 'seta sq_latency_gate "arm"\nseta unrelated "1"\n'
            config.write_text(original)
            result = run(RESET, '--config', config, '--latency-reset')
            self.assertEqual(result.returncode, 1)
            self.assertIn('reset refused', result.stderr)
            self.assertIn('sq_lat_probe_init', result.stderr)
            self.assertEqual(config.read_text(), original,
                             'a refused reset must not write a partial key set')


class LatencyReaderTests(unittest.TestCase):
    """A failed second run must not inherit the first run's stamps, and an
    incomplete timeline must not yield deltas."""

    def read(self, values):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text(config_text(values))
            return run(READER, '--config', config)

    def test_reader_accepts_a_complete_run(self):
        result = self.read(complete_run())
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('intervals (ms):', result.stdout)
        self.assertRegex(result.stdout,
                         r'sq_lat_entry_first_tick - sq_lat_gate_exit:\s+950\b')
        self.assertIn('run token 20261103T101500Z', result.stdout)

    def test_an_incomplete_second_run_is_rejected_after_a_real_reset(self):
        """Populated prior results, reset, then a run that dies at the gate."""
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text(config_text(complete_run(token='20261101T080000Z')))
            self.assertEqual(run(RESET, '--config', config, '--latency-reset').returncode, 0)

            text = config.read_text().replace('seta sq_latency_gate ""',
                                              'seta sq_latency_gate "arm"')
            token = re.search(r'seta sq_lat_run "([^"]+)"', text)[1]
            partial = {
                'sq_latency_gate': 'arm',
                'sq_lat_run': token,
                'sq_lat_probe_run': token,
                'sq_lat_probe_init': '900',
                'sq_lat_mod_init': '1000',
                'sq_lat_gate_enter': '1100',
                'sq_lat_probe_mod': '1',
            }
            for key, value in partial.items():
                text = re.sub(r'^seta ' + key + r' "[^"]*"$',
                              f'seta {key} "{value}"', text, count=1, flags=re.M)
            config.write_text(text)

            result = run(READER, '--config', config)
            self.assertEqual(result.returncode, 1)
            self.assertIn('INCOMPLETE RUN', result.stderr)
            self.assertIn('sq_lat_panel_request', result.stderr)
            self.assertIn('sq_lat_gate_exit', result.stderr)
            self.assertNotIn('intervals', result.stdout,
                             'an incomplete run must not print deltas')
            # None of the first run's stamps survived: the previous run used a
            # later panel request (3000) and a different token.
            self.assertNotIn('20261101T080000Z', text)

    def test_reader_rejects_a_stale_token(self):
        values = complete_run()
        values['sq_lat_run'] = '20261103T120000Z'
        result = self.read(values)
        self.assertEqual(result.returncode, 1)
        self.assertIn('STALE RUN', result.stderr)

    def test_reader_reports_a_reset_that_never_produced_a_run(self):
        values = complete_run()
        values['sq_lat_probe_run'] = ''
        result = self.read(values)
        self.assertEqual(result.returncode, 1)
        self.assertIn('NO RUN', result.stderr)
        self.assertNotIn('intervals', result.stdout)

    def test_reader_rejects_a_skipped_reset(self):
        values = complete_run()
        values['sq_lat_probe_repeat'] = '1'
        result = self.read(values)
        self.assertEqual(result.returncode, 1)
        self.assertIn('PROBE REFUSED', result.stderr)

    def test_reader_rejects_an_unarmed_config(self):
        result = self.read(complete_run(arm=''))
        self.assertEqual(result.returncode, 1)
        self.assertIn('NOT ARMED', result.stderr)

    def test_reader_rejects_a_non_numeric_stamp(self):
        values = complete_run()
        values['sq_lat_panel_first_tick'] = 'fast'
        result = self.read(values)
        self.assertEqual(result.returncode, 1)
        self.assertIn('CORRUPT RUN', result.stderr)

    def test_reader_rejects_a_timeline_that_goes_backwards(self):
        values = complete_run()
        values['sq_lat_gate_exit'] = '2000'
        result = self.read(values)
        self.assertEqual(result.returncode, 1)
        self.assertIn('INCONSISTENT RUN', result.stderr)

    def test_reader_reports_undeclared_keys(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text('seta sq_latency_gate "arm"\n')
            result = run(READER, '--config', config)
            self.assertEqual(result.returncode, 2)
            self.assertIn('DECLARATIONS MISSING', result.stderr)


if __name__ == '__main__':
    unittest.main()
