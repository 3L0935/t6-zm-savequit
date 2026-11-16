#!/usr/bin/env python3
"""Kill check for the Mob of the Dead afterlife guards (card t_5e60cba3).

Design: research/prison-afterlife.md §9. Applies each mutant fragment to mod/
for real, runs the non-mutation prison suites (tools/lib/prison_afterlife_tests.py)
against it, prints how many tests turn red and which, then restores the file.
The first row, `none`, is the unmutated source: it must be 0 red. A mutant
with 0 red is a guard no test notices. Run from the repo root.

It rewrites mod/*.gsc IN PLACE (restored in a finally, but a kill -9 leaves a
mutant behind), so it refuses to run unless SQ_OFFLINE_MUTATION=1 is set. Run
it in a scratch copy of the repo, never in a checkout you commit from:

    S="$TMPDIR/sq-mut"; mkdir -p "$S" && cp -a mod tools "$S"/ && \\
        ln -s "$PWD/artifacts" "$S"/artifacts && cd "$S" && \\
        SQ_OFFLINE_MUTATION=1 python3 tools/prison_afterlife_mutants.py
"""
import io
import os
from pathlib import Path
import sys
import unittest

if os.environ.get('SQ_OFFLINE_MUTATION') != '1':
    sys.exit('refused: this script rewrites mod/*.gsc in place. Copy the repo to a '
             'scratch directory (copy mod/ and tools/, symlink artifacts/; see the '
             'docstring) and run it there with '
             'SQ_OFFLINE_MUTATION=1.')
# The same variable carries a JSON fragment to tools/lib/gsc_offline.js; the
# suites set it per call, so the gate value must not leak into their children.
del os.environ['SQ_OFFLINE_MUTATION']
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools/lib'))
import prison_afterlife_tests as m  # noqa: E402

CLASSES = [m.PrisonGhostTests, m.PrisonPromptTests, m.PrisonLivesTests, m.PrisonMachineTests,
           m.PrisonRefusalTests, m.PrisonSchemaTests, m.PrisonWorldTests]

HOOK = ('    if (isdefined(plan.extension_resync))\n'
        '        if (![[plan.extension_resync]](plan, who)) return 0;\n')
ANCHOR = '    rt.restore_irreversible = 1;\n    planning_skips = plan.report.skipped.size;\n'


def early_resync():
    source = (ROOT / 'mod/_savequit_generic.gsc').read_text()
    old = source[source.index(ANCHOR):source.index(HOOK) + len(HOOK)]
    return ('_savequit_generic.gsc', old, HOOK + old[:-len(HOOK)])


# key: (file, old, new). Fragments are the ones PrisonMutationTests uses.
MUTANTS = {
    'g_afterlife': (m.AFTERLIFE, m.PrisonMutationTests.G_LINES['g_afterlife'][0], ''),
    'g_corpse': (m.AFTERLIFE, m.PrisonMutationTests.G_LINES['g_corpse'][0], ''),
    'g_hands': (m.AFTERLIFE, m.PrisonMutationTests.G_LINES['g_hands'][0], ''),
    'g_core_hook': ('_savequit_capture.gsc',
                    '    refusal = scripts\\zm\\_savequit_prison_afterlife::capture_refusal(player);\n',
                    '    refusal = "";\n'),
    'g_own_name': (m.AFTERLIFE,
                   '    if (ghost(player)) return scripts\\zm\\_savequit_prison_format::ghost_label();\n',
                   '    if (ghost(player) && !isdefined(player.e_afterlife_corpse)) return "refuse:prison-afterlife-entering";\n'
                   '    if (ghost(player)) return scripts\\zm\\_savequit_prison_format::ghost_label();\n'),
    'prompt_arm': ('_savequit_main.gsc',
                   '    if (sq_player_in_afterlife(player))\n    {\n        sq_afterlife_notice(player, gettime() + sq_prompt_ms());\n        return 0;\n    }\n',
                   ''),
    'resync_removed': (m.AFTERLIFE, '    codesetplayerstateclientfield(player, "player_lives", plan.solo_lives);\n', ''),
    'resync_early': early_resync(),
    'hud_readback': (m.AFTERLIFE,
                     '    else if (hud != plan.solo_lives) return lives_fail("hud " + hud + " lives " + plan.solo_lives);\n',
                     ''),
    'others_dropped': (m.MACHINES, '        if (lit(e) == 1) on[pos] = 1;\n', ''),
    'docks_panel': m.PrisonMutationTests.DOCKS_PANEL,
    'perk_by_targetname': (m.MACHINES,
                           '    boxes = getentarray("perk_afterlife_trigger", "script_noteworthy");\n    if (!isdefined(boxes) || boxes.size != ids.size)\n',
                           '    boxes = getentarray("afterlife_interact", "targetname");\n    if (!isdefined(boxes) || boxes.size != ids.size)\n'),
    'notify_others': (m.MACHINES,
                      '    if (level.n_quest_iteration_count != power.iteration) return power_fail("iteration");\n',
                      '    for (i = 0; i < power.others.size; i++) level notify(power.others[i]);\n'
                      '    if (level.n_quest_iteration_count != power.iteration) return power_fail("iteration");\n'),
    'normalisation': (m.MACHINES,
                      '        if (out.iteration >= 2) out.boxes[i] = 1;\n        else if (state != power)\n',
                      '        if (state != power)\n'),
    'reward_notified': (m.MACHINES, '    level.n_quest_iteration_count = power.iteration;\n',
                        '    level.n_quest_iteration_count = power.iteration;\n    level notify("unlock_all_perk_machines");\n'),
    'iteration_unwritten': (m.MACHINES, '    level.n_quest_iteration_count = power.iteration;\n', ''),
    'box_hit_twice': (m.MACHINES, '        if (lit(box) != 0) continue;\n', ''),
    'grace_note': (m.AFTERLIFE,
                   '        scripts\\zm\\_savequit_json::put(copy, grace_note(), scripts\\zm\\_savequit_json::boolean(1));\n',
                   '        copy = copy;\n'),
    'brutus_note': (m.AFTERLIFE,
                    '                scripts\\zm\\_savequit_json::put(copy, brutus_note(targets[i]), scripts\\zm\\_savequit_json::boolean(1));\n',
                    '                copy = copy;\n'),
    'legacy_power_omission': (m.MACHINES,
                              '        scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison:machines-unobserved");\n', ''),
    'round_deaths_omission': (m.AFTERLIFE,
                              '    if (legacy) scripts\\zm\\_savequit_generic::add_unsupported(plan, "afterlife:round-deaths-unknown");\n', ''),
    'others_omission': (m.MACHINES,
                        '        scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison:shockbox-unreplayed:" + parsed.others[i]);\n', ''),
    'intro_omission': (m.MACHINES,
                       '    if (parsed.iteration >= 2) scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison:intro-powerup-restore-not-replayed");\n', ''),
    'quest_omission': (m.MACHINES,
                       '    if (parsed.iteration >= 4) scripts\\zm\\_savequit_generic::add_unsupported(plan, "refuse:prison-quest:quest_completed_thrice");\n', ''),
    't_m_unnamed': ('_savequit_generic.gsc',
                    '        if (isdefined(plan.extension_failure))\n'
                    '            return scripts\\zm\\_savequit_diag::fail(plan.extension_failure);\n', ''),
}
for key, (file, old, new, *_rest) in m.PrisonMutationTests.CAPTURE_GUARDS.items():
    MUTANTS[key] = (file, old, new)
for key, (file, old, new, *_rest) in m.PrisonMutationTests.RESTORE_GUARDS.items():
    MUTANTS[key] = (file, old, new)
MUTANTS.update(m.PrisonMutationTests.SCHEMA_GATE)
# The pre-port model and slot order (prison.world {perk, craft}, boxes first).
for key, (file, old, new, _test) in m.PrisonMutationTests.MODEL_ORDER.items():
    MUTANTS[key] = (file, old, new)


def run_suite():
    suite = unittest.TestSuite(unittest.defaultTestLoader.loadTestsFromTestCase(c) for c in CLASSES)
    result = unittest.TextTestRunner(stream=io.StringIO(), verbosity=0).run(suite)
    failed = sorted({t.id().split('.')[-1] for t, _ in result.failures + result.errors})
    return result.testsRun, len(result.failures) + len(result.errors), failed


def main():
    only = set(sys.argv[1:])
    rows = []
    ran, red, failed = run_suite()
    rows.append(('none', ran, red, failed))
    for key, (file, old, new) in MUTANTS.items():
        if only and key not in only:
            continue
        path = ROOT / 'mod' / file
        original = path.read_text()
        assert original.count(old) == 1, 'fragment drifted: ' + key
        path.write_text(original.replace(old, new))
        try:
            ran, red, failed = run_suite()
        finally:
            path.write_text(original)
        rows.append((key, ran, red, failed))
    for key, ran, red, failed in rows:
        print((f'{key:20} ran={ran:3} red={red:2}  ' + ', '.join(failed)).rstrip())
    surviving = [k for k, _, n, _ in rows[1:] if n == 0]
    print('surviving mutants:', surviving)
    return 1 if surviving or rows[0][2] else 0


if __name__ == '__main__':
    sys.exit(main())
