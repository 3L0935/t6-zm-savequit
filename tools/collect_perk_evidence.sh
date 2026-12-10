#!/usr/bin/env bash
# Regenerate research/evidence/hud-provider/perk-materials.txt.
#
#   tools/collect_perk_evidence.sh > research/evidence/hud-provider/perk-materials.txt
#
# Read-only: the extracted PC script tree and the game's fastfiles are opened for
# listing only, nothing is written next to them. The two English fastfiles are
# unlinked into a temporary directory to read the localized strings, then removed.
set -u
cd "$(dirname "$0")/.."

tool_root=${T6_TOOLS:-$HOME/.local/share/t6-savequit/tools}
unlinker=${OAT_UNLINKER:-$tool_root/oat/Unlinker}
# shellcheck source=tools/lib/local_paths.sh
source tools/lib/local_paths.sh
game=${T6_GAME:-${T6_GAME_DATA_ROOT:?set T6_GAME_DATA_ROOT in the environment or .t6paths}}
source_tree=${T6_STOCK_SOURCE:-$PWD/artifacts/pc-round-source-recovered/source}

work=$(mktemp -d /tmp/sq-perks.XXXXXX) || exit 1
trap 'rm -rf "$work"' EXIT

perks_gsc="$source_tree/patch_zm/maps/mp/zombies/_zm_perks.gsc"
cherry_gsc="$source_tree/patch_zm/maps/mp/zombies/_zm_perk_electric_cherry.gsc"

printf '# Perk icon materials and labels, from the extracted stock scripts and the game fastfiles\n\n'
printf 'Generated %s on the host.\n\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '## Digests of the files this evidence describes\n\n'
sha256sum "$perks_gsc" "$cherry_gsc" mod/_savequit_provider.gsc mod/_savequit_hud.gsc
printf '\nThe localized strings are read from the game fastfiles, which are only\n'
printf 'listed/unlinked into a temporary directory and never modified.\n\n'

printf '## Labels: perk id -> localized hint string\n\n'
printf 'File: %s (decompiled with gsc-tool 1.6.2.364, -s pc)\n\n' "$perks_gsc"
grep -n 'case "specialty_\|sethintstring' "$perks_gsc" | sed -n '/16[0-4][0-9]:/p'
printf '\n'
printf 'File: %s\n\n' "$cherry_gsc"
grep -n 'register_perk_basic_info' "$cherry_gsc"
printf '\n'

for zone in en_patch_zm en_zm_prison; do
  "$unlinker" --no-color --search-path "$game/zone" \
      --output-folder "$work/$zone" "$game/zone/english/$zone.ff" >/dev/null 2>&1
done
for zone in en_patch_zm en_zm_prison; do
  str="$work/$zone/english/localizedstrings/$zone.str"
  printf '### %s\n\n' "$zone/english/localizedstrings/$zone.str"
  if [[ -f $str ]]; then
    grep -n -A1 -E '^REFERENCE  *ZOMBIE_PERK_(JUGGERNAUT|QUICKREVIVE|FASTRELOAD|DOUBLETAP|MARATHON|DEADSHOT|ADDITIONALPRIMARYWEAPON|TOMBSTONE|CHUGABUD)$|^REFERENCE  *ZM_PRISON_PERK_CHERRY$' "$str" |
      grep -E 'REFERENCE|LANG_ENGLISH'
  else
    printf '(not extracted)\n'
  fi
  printf '\n'
done

printf '## Map shaders precached by the stock perk machines\n\n'
printf 'File: %s\n\n' "$perks_gsc"
grep -n 'precacheshader( "specialty' "$perks_gsc"
printf '\n'

printf '## specialty materials present in each map zone\n'
printf 'Command: Unlinker --no-color --list <zone>/<ff>, grep ^material, specialty\n\n'
for f in zm_transit zm_prison zm_tomb zm_buried zm_highrise zm_nuked; do
  ff="$game/zone/all/$f.ff"
  [[ -f $ff ]] || { printf '### %s\n(missing)\n\n' "$f"; continue; }
  printf '### %s.ff\n' "$f"
  sha256sum "$ff"
  "$unlinker" --no-color --list "$ff" 2>/dev/null | grep -E '^material, specialty' | sort -u
  printf '\n'
done

printf 'Unlinker: %s\n' "$("$unlinker" --version 2>&1 | head -1 | sed 's/\x1b\[[0-9;]*m//g')"
