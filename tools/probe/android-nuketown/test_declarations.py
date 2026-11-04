import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / 'tools/lib'))
import savequit_contract as contract

INSTALL = ROOT / 'tools/install_save_keys.py'


def run(path, *args):
    return subprocess.run([sys.executable, str(INSTALL), '--config', str(path), *args],
                          text=True, capture_output=True)


class ProbeTests(unittest.TestCase):
    def test_declarations_reset_and_missing_key(self):
        keys = contract.NUKETOWN_PROBE_KEYS
        self.assertEqual(len(keys), len(set(keys)))
        self.assertFalse(set(keys) & set(contract.install_declarations()))
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / 'config.cfg'
            config.write_text('seta unrelated "preserve"\n')
            self.assertEqual(run(config, '--nuketown-probe').returncode, 0)
            declared = config.read_text()
            for key in keys:
                self.assertIn(f'seta {key} ""', declared)
            config.write_text(declared.replace('seta sq_nk_event_63 ""\n', ''))
            before = config.read_text()
            self.assertNotEqual(run(config, '--nuketown-reset').returncode, 0)
            self.assertEqual(config.read_text(), before)
            config.write_text(declared.replace('""', '"old"'))
            self.assertEqual(run(config, '--nuketown-reset').returncode, 0)
            reset = config.read_text()
            self.assertIn('seta unrelated "preserve"', reset)
            for key in keys:
                if key != 'sq_nk_run':
                    self.assertIn(f'seta {key} ""', reset)
            self.assertRegex(reset, r'seta sq_nk_run "\d{8}T\d{12}Z"')

    def test_inert_and_freshness_before_any_write(self):
        source = (HERE / 'zzz_sq_nuketown.gsc').read_text()
        init = source.split('init()\n{', 1)[1].split('\n}', 1)[0]
        self.assertLess(init.index('if (getdvar("sq_nk_gate") != "arm") return;'), init.index('level.sq_nk_started = 1'))
        self.assertLess(init.index('!sq_nk_fresh()'), init.index('setdvar("sq_nk_probe_run"'))
        self.assertIn('for (;;)', source)
        self.assertIn('wait 0.05;', source)
        self.assertIn('current[j].record != previous[found].record', source)
        self.assertIn('if (!found) events = sq_nk_event(events, "disappear"', source)
        self.assertIn('((events - 1) % 64)', source)
        self.assertNotRegex(source.lower(), r'\b(?:printline|println|iprintln)\s*\(')


    def test_change_journal_model(self):
        # Model the GSC identity-based comparison and bounded sequence ring.
        previous, ring, events = {}, [None] * 64, 0
        def tick(now, timestamp):
            nonlocal previous, events
            changes = []
            for identity, record in now.items():
                if identity not in previous:
                    changes.append(('appear', record))
                elif previous[identity] != record:
                    changes.append(('change', previous[identity] + '>' + record))
            for identity, record in previous.items():
                if identity not in now:
                    changes.append(('disappear', record))
            for kind, record in changes:
                events += 1
                ring[(events - 1) % 64] = (events, timestamp, kind, record)
            previous = dict(now)
        tick({'a': 'jugg|0'}, 0)
        tick({'a': 'jugg|0'}, 121000)
        self.assertEqual(events, 1)
        tick({'a': 'jugg|1'}, 122000)
        tick({}, 123000)
        self.assertEqual([ring[i][2] for i in range(3)], ['appear', 'change', 'disappear'])
        for i in range(64):
            tick({'a': str(i)}, 124000 + i * 50)
        self.assertEqual(events, 67)
        self.assertEqual(ring[0][0], 65)
        self.assertEqual(ring[2][0], 67)
        self.assertGreater(ring[2][1], 120000)

if __name__ == '__main__':
    unittest.main()
