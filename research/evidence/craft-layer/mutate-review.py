"""Mutant runner for t_3d8283b3, after the reviewer's mutate.py (t_a488d7fc).

usage: python3 mutate-review.py <tree> [mutant ...]
<tree> is an exported checkout (git archive) with `artifacts` reachable.
Copies <tree>, applies one mutant (fragments must occur exactly once), runs
the six behavioural craft_tests classes (not CraftMutationTests), prints
KILLED/SURVIVED with the failing test names. Runs mutants in parallel.
"""
import concurrent.futures as cf
import os
import shutil
import subprocess
import sys
import tempfile

# Mutant copies go to the temp dir (TMPDIR), never next to this file.
S = tempfile.gettempdir()
TREE = os.path.abspath(sys.argv[1])
CLASSES = ['craft_tests.' + c for c in ('CraftFormatTests', 'CraftRowsTests', 'CraftCaptureTests',
                                         'CraftRestoreTests', 'CraftReplayTests', 'MobCraftTests')]
L, R, F, M, A, W = ('_savequit_craft.gsc', '_savequit_craft_replay.gsc', '_savequit_craft_format.gsc',
                    '_savequit_prison_craft.gsc', '_savequit_prison.gsc', '_savequit_prison_world.gsc')
MUT = {
    # F1
    'reward_flag': [(R, '    saved = guards_on(player);\n', '    saved = guards_on(player);\n    common_scripts\\utility::flag_set("plane_trip_to_nml_successful");\n')],
    'reward_iteration': [(R, '    saved = guards_on(player);\n', '    saved = guards_on(player);\n    level.n_quest_iteration_count = level.n_quest_iteration_count + 1;\n')],
    # F2
    'rb_pieces': [(R, '        if (have != want) return "pieces " + r.name;', '        if (0) return "pieces " + r.name;')],
    'rb_ledger': [(R, '        if (scripts\\zm\\_savequit_craft::ledger(r.name) != done) return "ledger " + r.name;', '        if (0) return "ledger " + r.name;')],
    'rb_grant': [(R, '        if (!player hasweapon(craft.grants[i])) return "grant " + craft.grants[i];', '        if (0) return "";')],
    'mob_counters': [(M, '    if (found != taken || picked != taken) return "plane counters";', '    if (0) return "plane counters";')],
    'mob_keyfound': [(M, '    if (flag_on("key_found") != (row_letters(craft.data, rows, "quest_key1") == "H")) return "key_found";', '    if (0) return "key_found";')],
    'mob_lock_readback': [(M, '        if (isdefined(getent("masterkey_lock_" + n, "targetname")))\n', '        if (0)\n')],
    'mob_machine': [(M, '        if (!isdefined(machine) || !isdefined(machine.m_upgrade_machine)) return "blundergat_upgrade";', '        if (0) return "blundergat_upgrade";')],
    # take post-check (the "player_take_piece without effect" knob)
    'take_held': [(R, '    if (!scripts\\zm\\_savequit_craft::on(piece.in_shared_inventory))\n        return failed(craft, "held "', '    if (0)\n        return failed(craft, "held "')],
    # F3
    'reg_need_all': [(L, 'if (r.need_all >= 0 && on(c.need_all_pieces) != r.need_all) return r.name + ".need_all";', '')],
    'reg_persistent': [(L, '                return r.name + ".persistent";', '                continue;')],
    'reg_instances': [(L, 'if (isdefined(live[j].generated_instances) && live[j].generated_instances > 1) return r.name + ".instances";', '')],
    'cb_oncrafted': [(L, 'if (!same(live[j].oncrafted, header.script, r.crafted)) return r.name + "." + live[j].piecename;', '')],
    'cb_full': [(L, 'if (!same(c.onfullycrafted, header.script, r.full)) return r.name + ".onfullycrafted";', '')],
    'cb_buy': [(L, 'if (!same(c.onbuyweapon, header.script, r.buy)) return r.name + ".onbuyweapon";', '')],
    'cb_prompt': [(L, '            return "open_table.prompt";', '            continue;')],
    'cb_expect_none': [(L, '    if (!name.size) return !isdefined(live);', '    if (!name.size) return 1;')],
    # F5
    'om_reveal': [(L, '                scripts\\zm\\_savequit_generic::add_unsupported(plan, "craft:reveal-not-replayed:" + r.name + "." + names[j]);', '                ;')],
    'om_reroll': [(L, '                scripts\\zm\\_savequit_generic::add_unsupported(plan, "craft:floor-spawn-rerolled:" + r.name);', '                ;')],
    'om_dryer': [(M, '        scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison-craft:dryer-rerun-hazard");', '        ;')],
    'om_pulley': [(M, '        scripts\\zm\\_savequit_generic::add_unsupported(plan, "prison-craft:key-pulley-not-replayed");', '        ;')],
    # F6
    'world_version': [(W, 'revision.value != "1") return bad("version");', '0) return bad("version");')],
}


def run(name):
    d = os.path.join(S, 'm_%s_%s' % (os.path.basename(TREE), name))
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(TREE, d, symlinks=True)
    try:
        for f, old, new in MUT[name]:
            p = os.path.join(d, 'mod', f)
            t = open(p).read()
            if t.count(old) != 1:
                return '%-20s FRAGMENT COUNT %d %s' % (name, t.count(old), old[:60])
            open(p, 'w').write(t.replace(old, new))
        r = subprocess.run(['python3', '-m', 'unittest'] + CLASSES, cwd=os.path.join(d, 'tools/lib'),
                           capture_output=True, text=True, timeout=900)
        bad = [l for l in r.stderr.splitlines() if l.startswith(('FAIL:', 'ERROR:'))]
        ran = [l for l in r.stderr.splitlines() if l.startswith('Ran ')]
        return '%-20s %s %s | %s' % (name, 'KILLED' if r.returncode else 'SURVIVED', ran[-1] if ran else '',
                                     '; '.join(b.split(' (')[0] + ' (' + b.split(' (')[1].split('.')[-1] for b in bad)[:400])
    finally:
        shutil.rmtree(d, ignore_errors=True)


names = sys.argv[2:] or list(MUT)
with cf.ThreadPoolExecutor(max_workers=int(os.environ.get('JOBS', '8'))) as pool:
    for line in pool.map(run, names):
        print(line, flush=True)
