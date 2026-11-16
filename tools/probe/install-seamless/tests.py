#!/usr/bin/env python3
"""Offline tests of the install-seamless probe (no game, no phone)."""
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import check  # noqa: E402
import gen_cfg  # noqa: E402

GSC = re.sub(r'//[^\n]*', '', (HERE / 'zzz_sq_declare.gsc').read_text())


def literal_keys(source):
    return set(re.findall(r'\b(?:setdvar|getdvar)\s*\(\s*"([^"]+)"', source))


def launch1_config(base=b''):
    """What the engine is expected to write after a successful launch 1."""
    lines = [base.rstrip(b'\n')] if base else []
    for i in range(gen_cfg.pool_size()):
        lines.append(('seta %s "%s"' % (gen_cfg.pool_key(i), check.expected(i))).encode())
    lines += [b'seta sq_dp_exec_ms "250"', b'seta sq_dp_phase "w"',
              b'seta sq_dp_verdict ""', b'seta sq_dp_biglen ""', b'seta sq_dp_ready "1"']
    return check.values(b'\n'.join(lines) + b'\n')


class Cfg(unittest.TestCase):
    def test_committed_file_is_current(self):
        self.assertEqual(gen_cfg.CFG.read_bytes(), gen_cfg.render())

    def test_pool_matches_production_declaration_count(self):
        from lib import savequit_contract
        self.assertEqual(gen_cfg.pool_size(), len(savequit_contract.install_declarations()))
        self.assertEqual(gen_cfg.pool_size(), 320)

    def test_ready_is_last_and_pending(self):
        last = gen_cfg.render().decode().rstrip('\n').splitlines()[-1]
        self.assertEqual(last, 'seta sq_dp_ready "d"')

    def test_every_line_is_a_plain_seta(self):
        for line in gen_cfg.render().decode().splitlines():
            self.assertRegex(line, r'^seta sq_dp_[a-z0-9_]+ "[a-z]?"$')
        self.assertNotIn(b';', gen_cfg.render())

    def test_file_parses_back_to_declared_keys(self):
        self.assertEqual(sorted(check.values(gen_cfg.render())),
                         sorted(gen_cfg.declared_keys()))


class Gsc(unittest.TestCase):
    def test_count_constant_matches_cfg(self):
        self.assertIn('return %d;' % gen_cfg.pool_size(), GSC)

    def test_literal_keys_are_declared_except_the_volatile_one(self):
        declared = set(gen_cfg.declared_keys())
        keys = literal_keys(GSC)
        self.assertEqual(keys - declared, {gen_cfg.VOLATILE_KEY})
        self.assertNotIn(gen_cfg.VOLATILE_KEY, declared)

    def test_dynamic_keys_use_the_cfg_prefix(self):
        self.assertIn('return "sq_dp_k" + s;', GSC)
        self.assertEqual(gen_cfg.pool_key(7), 'sq_dp_k007')

    def test_single_cmdexec_naming_the_file(self):
        calls = re.findall(r'\bcmdexec\s*\(\s*"([^"]*)"\s*\)', GSC)
        self.assertEqual(calls, ['exec ' + gen_cfg.EXEC_NAME])
        self.assertEqual(len(re.findall(r'\bcmdexec\s*\(', GSC)), 1)

    def test_no_print_family(self):
        self.assertNotRegex(GSC, r'\b(?:PrintLine|println|iprintln|iprintlnbold)\s*\(')

    def test_ready_flipped_after_the_pool(self):
        body = GSC[GSC.index('sq_dp_run()\n{'):GSC.index('sq_dp_read()\n{')]
        self.assertLess(body.index('setdvar( sq_dp_key( i )'),
                        body.index('setdvar( "sq_dp_ready", "1" )'))

    def test_nonce_and_big_value_agree_with_checker(self):
        self.assertIn('return "%s";' % check.NONCE, GSC)
        self.assertEqual(len(check.expected(1)), 1020)
        self.assertTrue(check.expected(1).startswith(check.NONCE))


class Verdicts(unittest.TestCase):
    def test_stage1_pass(self):
        self.assertEqual(check.check(1, launch1_config())[0], 0)

    def test_exec_never_ran(self):
        code, verdict, lines = check.check(1, check.values(b'seta cg_fov "65"\n'))
        self.assertEqual((code, verdict), (1, 'FAIL'))
        self.assertIn('exec never ran', '\n'.join(lines))

    def test_exec_ran_writes_lost(self):
        cfg = check.values(gen_cfg.render())
        code, _, lines = check.check(1, cfg)
        self.assertEqual(code, 1)
        self.assertIn('"d"', '\n'.join(lines))

    def test_volatile_key_archived_is_a_contradiction(self):
        cfg = launch1_config(b'seta sq_dp_mem "1"')
        code, _, lines = check.check(1, cfg)
        self.assertEqual(code, 1)
        self.assertIn('0x79dc98', '\n'.join(lines))

    def test_dirty_pre_state(self):
        code, verdict, _ = check.check(1, launch1_config(), before=launch1_config())
        self.assertEqual((code, verdict), (2, 'INCONCLUSIVE'))

    def test_truncated_value(self):
        cfg = launch1_config()
        cfg['sq_dp_k001'] = cfg['sq_dp_k001'][:1000]
        self.assertEqual(check.check(1, cfg)[0], 1)

    def test_stage2_pass(self):
        cfg = launch1_config()
        cfg.update({'sq_dp_phase': 'r', 'sq_dp_verdict': 'PASS', 'sq_dp_biglen': '1020'})
        self.assertEqual(check.check(2, cfg)[0], 0)

    def test_stage2_on_launch1_config(self):
        self.assertEqual(check.check(2, launch1_config())[0], 2)

    def test_stage2_reader_failed(self):
        cfg = launch1_config()
        cfg.update({'sq_dp_phase': 'r', 'sq_dp_verdict': 'FAIL:sq_dp_k000',
                    'sq_dp_biglen': '0'})
        self.assertEqual(check.check(2, cfg)[0], 1)


if __name__ == '__main__':
    unittest.main()
