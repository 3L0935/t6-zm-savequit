#!/usr/bin/env bash
# Regenerate research/evidence/resume-injection/seam.txt for the current tree.
#
#   tools/collect_resume_seam_evidence.sh > research/evidence/resume-injection/seam.txt
#
# Nothing here launches the game, deploys a mod or writes a profile. The stock
# side is the extracted PC `patch_zm` fastfile already on disk; the mod side is
# the offline suite and the compiled build.
#
# The extraction itself is a separate, deliberate step (it needs the game data
# read-only plus Unlinker/gsc-tool):
#   OAT_UNLINKER=... GSC_TOOL=... tools/gsc_sources.py \
#       <BO2>/zone/all/patch_zm.ff
set -u
cd "$(dirname "$0")/.."
# shellcheck source=tools/lib/local_paths.sh
source tools/lib/local_paths.sh

echo "# Stock seam evidence — resume injection point (task t_8565ac16)"
echo
echo "Generated $(date -u +%Y-%m-%dT%H:%M:%SZ) on the host."
echo "git: $(git describe --always --dirty 2>/dev/null || echo 'not a repository')"
echo "No game launched, no install or profile written. PC x86 bytecode only."
echo

echo "## Tools"
for tool in "${OAT_UNLINKER:-$HOME/.local/share/t6-savequit/tools/oat/Unlinker}" \
            "${GSC_TOOL:-$HOME/.local/share/t6-savequit/tools/gsc/gsc-tool}"; do
  if [[ -x $tool ]]; then
    printf '%s  %s\n' "$(sha256sum "$tool" | cut -d' ' -f1)" "$tool"
    "$tool" --version 2>&1 | head -1 | sed 's/\x1b\[[0-9;]*m//g;s/^/  /'
  else
    echo "  absent: $tool"
  fi
done
echo

echo "## Stock artifact identity"
patch_ff=${T6_GAME_DATA_ROOT:-/nonexistent}/zone/all/patch_zm.ff
if [[ -f $patch_ff ]]; then
  sha256sum "$patch_ff"
fi
for tree in artifacts/pc-round-source-recovered artifacts/gsc-sources; do
  if [[ -d $tree ]]; then
    echo "  tree: $tree"
    sha256sum "$tree"/source/patch_zm/maps/mp/zombies/_zm.gsc \
              "$tree"/raw/patch_zm/maps/mp/zombies/_zm.gsc 2>/dev/null
    sha256sum "$tree"/assembly/patch_zm/maps/mp/zombies/_zm.gscasm 2>/dev/null
    if [[ -f $tree/manifest.json ]]; then
      grep -c '"asset"' "$tree/manifest.json" | sed 's/^/  scripts in manifest: /'
      grep -m1 -A2 '"errors"' "$tree/manifest.json" | tr -d '\n' | sed 's/  */ /g;s/^/  manifest /'
      echo
    fi
  fi
done
echo

echo "## Invariants (tools/check_resume_seam.py --report)"
python3 tools/check_resume_seam.py --report
echo "check_resume_seam exit: $?"
echo

echo "## Mod binding (the code that occupies the seam)"
sha256sum mod/_savequit_main.gsc mod/_savequit_integration.gsc \
          tools/check_resume_seam.py tools/lib/gate_rechain_tests.py \
          tools/lib/provider_tests.py tools/lib/gsc_offline.js
echo
echo '```'
sed -n '60,66p;116,119p' mod/_savequit_main.gsc
echo '```'
echo

echo "## Offline acceptance of the binding (gate re-chain + provider)"
( cd tools/lib && PYTHONPATH=. python3 -m unittest gate_rechain_tests provider_tests 2>&1 | tail -4 )
echo

echo "## Compiled build"
build_log=$(mktemp "${TMPDIR:-/tmp}/sq-seam-build.XXXXXX.log")
timeout 600 tools/build_mod.sh --compile-gsc > "$build_log" 2>&1
build_status=$?
grep -E '^[0-9a-f]{64}  ' "$build_log" | sed -E 's#^([0-9a-f]{64})  .*/(.*)$#\1  \2#'
grep -cE '^parsed t6/' "$build_log" | sed 's/^/sources parsed by gsc-tool: /'
echo "build_mod.sh --compile-gsc exit: $build_status"
if (( build_status != 0 )); then
  echo "BUILD FAILED"
  tail -20 "$build_log"
fi
rm -f "$build_log"
echo

echo "## Existing Android runtime observation (research/evidence/android-gate)"
sha256sum research/evidence/android-gate/markers.log
echo '```'
cat research/evidence/android-gate/markers.log
echo '```'
echo
echo "That probe used a bare custom callback, not this mod: it proves the seam"
echo "holds the spawner on the port, not the mod's restore."
