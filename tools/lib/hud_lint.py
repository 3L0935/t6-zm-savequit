"""Offline lint for the engine surface of the Saved Games panel HUD.

_savequit_hud.gsc cannot run outside the game, so this lint checks the one
thing that can be checked without it: every engine function or method it calls
is registered in the extracted builtin tables of BOTH builds. That turns
"Android rendering unverified" into "the calls exist in the Android guest
image"; it says nothing about what the engine draws.

Tables:
    research/evidence/guest-builtins.json  (Android aarch64 guest)
    research/evidence/pc-builtins.json     (Plutonium PC t6zm.exe)
"""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / 'mod'

# GSC language operators and keywords, not builtin table entries.
LANGUAGE = {'isdefined', 'int', 'float', 'if', 'else', 'while', 'for',
            'switch', 'case', 'default', 'return', 'wait', 'break', 'continue',
            'endon'}


def definitions():
    """Every function defined by the mod's own scripts."""
    names = set()
    for path in MOD.glob('*.gsc'):
        names.update(re.findall(r'^([A-Za-z_]\w*)\s*\([^)\n]*\)\s*\{',
                                path.read_text(), re.M))
    return names


def engine_calls(source):
    """Identifiers used as a call and not defined by the mod itself."""
    local = definitions()
    # Strip comments: prose mentions module names followed by a parenthesis.
    source = re.sub(r'//[^\n]*', '', source)
    # Drop namespace qualifiers (scripts\zm\_savequit_x::fn) so only the called
    # function name remains; those are mod functions and are not engine calls.
    source = re.sub(r'[A-Za-z_][\w\\]*::', '', source)
    called = set(re.findall(r'([A-Za-z_]\w*)\s*\(', source))
    return {name for name in called if name not in local and name not in LANGUAGE}


def table_names(path):
    data = json.loads(path.read_text())
    rows = data['rows'] if isinstance(data, dict) else data
    return {row['name']: row for row in rows}


class HudLintTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = (MOD / '_savequit_hud.gsc').read_text()
        cls.guest = table_names(ROOT / 'research/evidence/guest-builtins.json')
        cls.pc = table_names(ROOT / 'research/evidence/pc-builtins.json')

    def test_every_engine_call_is_registered_on_both_builds(self):
        calls = engine_calls(self.source)
        # A guard against the lint silently matching nothing.
        self.assertIn('newclienthudelem', calls)
        self.assertIn('settext', calls)
        for name in sorted(calls):
            with self.subTest(call=name):
                self.assertTrue(name in self.guest,
                                f'{name} is not in the Android guest builtin table')
                self.assertTrue(name in self.pc,
                                f'{name} is not in the PC builtin table')
                for label, table in (('guest', self.guest), ('pc', self.pc)):
                    self.assertRegex(table[name]['entry'], r'^0x[0-9a-f]+$',
                                     f'{name} has no entry address in the {label} table')

    def test_every_bound_button_has_a_polling_branch(self):
        bound = set(re.findall(r'add\(out, "(\w+)",', (MOD / '_savequit_input.gsc').read_text()))
        pressed = re.search(r'\npressed\(player, button\)\s*\{(.*?)\n\}', self.source, re.S)
        self.assertIsNotNone(pressed, 'pressed() not found in _savequit_hud.gsc')
        handled = set(re.findall(r'button == "(\w+)"', pressed.group(1)))
        self.assertTrue(bound)
        self.assertEqual(bound, handled)


if __name__ == '__main__':
    unittest.main(verbosity=2)
