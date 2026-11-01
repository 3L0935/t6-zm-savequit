#!/usr/bin/env bash
# Regenerate research/evidence/integration-seams-offline.txt for the current tree.
#
#   tools/collect_integration_evidence.sh > research/evidence/integration-seams-offline.txt
#
# Nothing here launches the game, installs a mod or writes a profile: the build
# goes to build/mod, the installer marker is applied to a copy of an empty config
# under a temporary directory.
set -u
cd "$(dirname "$0")/.."

work=$(mktemp -d /tmp/sq-evidence.XXXXXX) || exit 1
trap 'rm -rf "$work"' EXIT

echo "Integration seams — offline evidence, $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "Host: $(uname -srm); no game launched, no install/profile written."
echo "GSC source runs through tools/lib/gsc_offline.js (source translation, not a"
echo "T6 VM)."

tool_root=${T6_TOOLS:-$HOME/.local/share/t6-savequit/tools}
gsc_tool=${GSC_TOOL:-$(command -v gsc-tool || true)}
[[ -z $gsc_tool && -x $tool_root/gsc/gsc-tool ]] && gsc_tool=$tool_root/gsc/gsc-tool
if [[ -n ${gsc_tool:-} ]]; then
  echo "Bytecode is produced and disassembled by gsc-tool ($("$gsc_tool" --version 2>&1 | head -1))."
fi
echo

echo "== Source digests =="
sha256sum mod/*.gsc mod/mod.json mod/README.md \
          tools/lib/gsc_offline.js tools/lib/gsc_storage_tests.py \
          tools/lib/gsc_restore_tests.py tools/lib/gsc_testkit.py \
          tools/lib/savequit_contract.py \
          tools/test_mod_builtins.py tools/lib/mod_builtins.py \
          tools/lib/mod_builtins_exceptions.tsv \
          tools/lib/mod_stock_refs.tsv tools/collect_integration_evidence.sh \
          tools/install_save_keys.py tools/install_savequit.py \
          research/integration-seams.md research/RECON.md
echo

echo "== tools/test_roundtrip =="
timeout 600 tools/test_roundtrip 2>&1 | grep -E '^(Ran |OK|FAILED|ERROR)'
echo

echo "== tools/test_mod_builtins.py (call-surface guard) =="
guard_log="$work/guard.log"
timeout 600 python3 tools/test_mod_builtins.py > "$guard_log" 2>&1
guard_status=$?
grep -E '^(note:|Ran |OK|FAILED|ERROR)' "$guard_log" || true
if (( guard_status != 0 )); then
  echo "CALL-SURFACE GUARD FAILED (exit $guard_status)"
fi
echo

echo "== tools/build_mod.sh --compile-gsc (tail) =="
timeout 600 tools/build_mod.sh --compile-gsc > "$work/build.log" 2>&1 || {
  echo "BUILD FAILED"; tail -20 "$work/build.log"; }
grep -E 'Finished with|^[0-9a-f]{64}  ' "$work/build.log"
echo

echo "== tools/test_build_mod.sh =="
timeout 600 tools/test_build_mod.sh 2>&1 | tail -3
echo

echo "== python3 tools/test_install_savequit.py =="
timeout 600 python3 tools/test_install_savequit.py 2>&1 | grep -E '^(Ran |OK|FAILED|ERROR)'
echo

echo "== Nothing installed: every seam through the actual GSC =="
python3 - "$PWD" <<'PY'
import json, subprocess, sys
from pathlib import Path
root = Path(sys.argv[1])
proc = subprocess.Popen(['node', str(root / 'tools/lib/gsc_offline.js')],
                        stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
request = dict(op='seams', keys={'sq_intent': 'resume'}, round=2,
               actions=['install', 'map_start', 'round_boundary', 'final_death',
                        'voluntary_quit', 'panel_open'],
               adapters=[{'capture': 'ok', 'restore': 'ok'}], panel='ok',
               status=True)
proc.stdin.write(json.dumps(request) + '\n'); proc.stdin.flush()
out = json.loads(proc.stdout.readline())
proc.stdin.close(); proc.wait(timeout=30)
print('sq_ready absent; sq_intent=resume; adapters and panel registered')
print('seam returns      : %s (install, map_start, boundary, death, quit, panel)'
      % out['result'])
print('dvar writes       : %s' % out['writes'])
print('adapter captures  : %s' % out['captured'])
print('adapter restores  : %s' % out['restored'])
print('flushes           : %s' % out['flushes'])
print('exit calls        : %s' % out['exits'])
print('panel calls       : %s' % out['panel'])
print('available         : %s' % out['status']['available'])
print('trace             : %s' % out['status']['trace'])
PY
echo

echo "== Installer readiness marker =="
mkdir -p "$work/players"
printf 'seta sv_maxclients "8"\n// tail line\n' > "$work/players/config_zm.cfg"
before=$(wc -c < "$work/players/config_zm.cfg")
python3 tools/install_save_keys.py --config "$work/players/config_zm.cfg"
after=$(wc -c < "$work/players/config_zm.cfg")
echo "config grew from $before to $after bytes"
grep -n 'sq_ready' "$work/players/config_zm.cfg"
python3 tools/install_save_keys.py --config "$work/players/config_zm.cfg" --dry-run 2>&1 | tail -2
echo

echo "== Compiled package =="
sha256sum build/mod/mod.iwd build/mod/mod.ff
python3 - "$PWD" <<'PY'
import sys, zipfile, hashlib
from pathlib import Path
iwd = Path(sys.argv[1]) / 'build/mod/mod.iwd'
with zipfile.ZipFile(iwd) as z:
    for name in sorted(z.namelist()):
        data = z.read(name)
        print('%-46s %6d B  %s' % (name, len(data), data[:8].hex()))
    print('files: %d' % len(z.namelist()))
PY
echo

echo "== Function pointers and waits in the compiled entry scripts =="
rm -rf "$work/disasm"; mkdir -p "$work/disasm"
python3 - "$PWD" "$work/disasm" <<'PY'
import sys, zipfile
from pathlib import Path
out = Path(sys.argv[2])
with zipfile.ZipFile(Path(sys.argv[1]) / 'build/mod/mod.iwd') as z:
    for name in ('scripts/zm/main.gsc', 'scripts/zm/_savequit_main.gsc'):
        target = out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(z.read(name))
PY
if [[ -n ${gsc_tool:-} ]]; then
  ( cd "$work/disasm" && "$gsc_tool" -m disasm -g t6 -s pc scripts/zm/main.gsc -w . >/dev/null 2>&1
    "$gsc_tool" -m disasm -g t6 -s pc scripts/zm/_savequit_main.gsc -w . >/dev/null 2>&1 )
  for f in main _savequit_main; do
    echo "-- $f.gsc --"
    grep -E 'OP_GetFunction|OP_ScriptFunctionCallPointer|OP_WaitTill|OP_EndOn|OP_Cmdexec|OP_SetDvar' \
      "$work/disasm/disassembled/t6/$f.gscasm" || echo "(no match)"
  done
else
  echo "gsc-tool not found; no disassembly"
fi

# The bundle is written to stdout, so the verdict must also live in the exit
# status: a guard failure is printed above as CALL-SURFACE GUARD FAILED and
# fails the regeneration even when the rest of the sections succeeded.
if (( guard_status != 0 )); then
  exit "$guard_status"
fi
