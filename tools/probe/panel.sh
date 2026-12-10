#!/usr/bin/env bash
# Build and deploy the Saved Games panel rendering probe.
#
#   tools/probe/panel.sh            # build + deploy to the Plutonium mods dir
#   tools/probe/panel.sh --build-only
#
# The probe is never part of mod/: it is assembled here from the real library
# plus tools/probe/panel/{main,zzz_sq_panel}.gsc, so the panel code under test is
# the shipped one. Run protocol: tools/probe/panel/README.md.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$script_dir/../.." && pwd -P)
# shellcheck source=tools/lib/local_paths.sh
source "$root/tools/lib/local_paths.sh"
mods_dir=${T6_MODS_DIR:?set T6_MODS_DIR (Plutonium storage/t6/mods) in the environment or .t6paths}
# Same correction as tools/probe/phase.sh: the real storage root is the parent
# of mods/, not ${Plutonium prefix}/storage/t6.
export T6_STORAGE_ROOT="${T6_STORAGE_ROOT:-$(cd -- "$mods_dir/.." && pwd -P)}"

build_only=0
[[ "${1:-}" == "--build-only" ]] && build_only=1

stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
# Every shipped script except the inert mod/main.gsc, which the probe replaces.
for file in "$root"/mod/*.gsc; do
  [[ $(basename -- "$file") == main.gsc ]] && continue
  cp -- "$file" "$stage/"
done
cp -- "$script_dir/panel/main.gsc" "$script_dir/panel/zzz_sq_panel.gsc" "$stage/"

build_dir="$root/build/probe-panel"
bash "$root/tools/build_mod.sh" --source "$stage" --output "$build_dir" --compile-gsc \
  --name "SQ Panel Probe"

if ((build_only)); then
  printf '\nprobe built in %s (not deployed)\n' "$build_dir"
  exit 0
fi

bash "$root/tools/deploy_mod.sh" --build "$build_dir" --destination "$mods_dir/panel-probe" \
  --write --allow-storage-write
printf '\nprobe deployed to %s/panel-probe (select it as the mod in the launcher)\n' "$mods_dir"
printf 'run protocol: tools/probe/panel/README.md\n'
