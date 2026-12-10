#!/usr/bin/env bash
# Deploy one phase of the restart probe into the Plutonium mods folder.
#
#   tools/probe/phase.sh w      # writer, launch this one first
#   tools/probe/phase.sh r      # reader, only after the game was fully closed
#
# The game must be closed before either phase: the package is copied over
# players/../mods/probe, and the mod keeps its folder name so both phases share
# the same players/mods/probe/plutonium_zm.cfg.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$script_dir/../.." && pwd -P)
# shellcheck source=tools/lib/local_paths.sh
source "$root/tools/lib/local_paths.sh"
mods_dir=${T6_MODS_DIR:?set T6_MODS_DIR (Plutonium storage/t6/mods) in the environment or .t6paths}
# The guard compares against ${Plutonium prefix}/storage/t6, which is not this
# install's real storage root (Plutonium's own folder, %LOCALAPPDATA%\Plutonium on Windows). Point it at the
# directory that actually contains mods/, so the check stays meaningful.
export T6_STORAGE_ROOT="${T6_STORAGE_ROOT:-$(cd -- "$mods_dir/.." && pwd -P)}"

case "${1:-}" in
  w|W) phase=writer ;;
  r|R) phase=reader ;;
  *) printf 'usage: %s w|r\n' "$0" >&2; exit 2 ;;
esac

source_dir="$script_dir/restart/$phase"
build_dir="$root/build/probe-restart-$phase"

bash "$root/tools/build_mod.sh" --source "$source_dir" --output "$build_dir" \
  --source-gsc --name "SQ Restart Probe ($phase)"

bash "$root/tools/deploy_mod.sh" --build "$build_dir" --destination "$mods_dir/probe" \
  --write --allow-storage-write

printf '\nphase %s deployed to %s/probe\n' "$phase" "$mods_dir"
