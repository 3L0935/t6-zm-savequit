#!/usr/bin/env bash
# Regenerate research/evidence/hud-provider/offline.txt for the current tree.
#
#   tools/collect_hud_provider_evidence.sh > research/evidence/hud-provider/offline.txt
#
# Nothing here launches the game, deploys a mod or writes a profile. The build
# goes to build/mod; every test is the offline suite.
set -u
cd "$(dirname "$0")/.."

echo "# Offline evidence for the HUD provider (task f1034dff)"
echo
echo "Generated $(date -u +%Y-%m-%dT%H:%M:%SZ) on the host."
echo "git: $(git describe --always --dirty 2>/dev/null || echo 'not a repository')"
echo "The digests below identify the exact files these results come from; verify"
echo "with 'sha256sum -c' after the commit that adds them."
echo

echo "## Digests of the files touched"
sha256sum mod/_savequit_provider.gsc mod/_savequit_hud.gsc mod/_savequit_panel.gsc \
          mod/_savequit_players.gsc mod/_savequit_main.gsc \
          tools/lib/provider_tests.py tools/lib/hud_lint.py tools/lib/gsc_offline.js \
          tools/collect_hud_provider_evidence.sh tools/collect_perk_evidence.sh
echo

echo "## Round-trip suite (provider and HUD lint included)"
timeout 600 tools/test_roundtrip 2>&1 | grep -E '^(Ran |OK|FAILED|ERROR)'
echo

echo "## Compiled GSC build"
build_log=$(mktemp /tmp/sq-build.XXXXXX.log)
timeout 600 tools/build_mod.sh --compile-gsc > "$build_log" 2>&1
build_status=$?
grep -E 'Finished with|^[0-9a-f]{64}  ' "$build_log" | sed 's#^\([0-9a-f]\{64\}  \)/.*/#\1  #'
if (( build_status != 0 )); then
  echo "BUILD FAILED (exit $build_status)"
  tail -20 "$build_log"
fi
rm -f "$build_log"
echo

echo "## Build guard and installer"
timeout 600 tools/test_build_mod.sh 2>&1 | tail -2
timeout 600 python3 tools/test_install_savequit.py 2>&1 | grep -E '^(Ran |OK|FAILED|ERROR)'
echo

echo "## Provider cases"
(cd tools/lib && timeout 600 python3 -m unittest provider_tests -v 2>&1 | grep -E '\.\.\. (ok|FAIL|ERROR)$|^Ran |^OK|^FAILED')
echo

echo "## HUD and provider lint"
(cd tools/lib && timeout 600 python3 -m unittest hud_lint -v 2>&1 | grep -E '\.\.\. (ok|FAIL|ERROR)$|^Ran |^OK|^FAILED')
