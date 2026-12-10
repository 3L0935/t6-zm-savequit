#!/usr/bin/env bash

# Shared fail-closed path checks for repository tooling. Callers must use the
# canonical path returned by canonicalize_path after validating it.

# The protected roots come from the environment or the repo's .t6paths
# (T6_GAME_DATA_ROOT, T6_PLUTONIUM_PREFIX, T6_STORAGE_ROOT). An unset root
# protects nothing; there is no built-in host path.
# shellcheck source=tools/lib/local_paths.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/local_paths.sh"

canonicalize_path() {
  local path=${1:?path is required}
  realpath -m -- "$path"
}

path_is_within() {
  local path=${1:?path is required}
  local root=${2-}
  [[ -n $root ]] || return 1
  [[ "$path" == "$root" || "$path" == "$root/"* ]]
}

load_protected_roots() {
  command -v realpath >/dev/null || {
    printf 'error: realpath is required for output-path safety checks\n' >&2
    return 1
  }

  T6_GAME_DATA_ROOT_CANON=
  T6_PLUTONIUM_PREFIX_CANON=
  T6_STORAGE_ROOT_CANON=
  [[ -n ${T6_GAME_DATA_ROOT:-} ]] && T6_GAME_DATA_ROOT_CANON=$(canonicalize_path "$T6_GAME_DATA_ROOT")
  [[ -n ${T6_PLUTONIUM_PREFIX:-} ]] && T6_PLUTONIUM_PREFIX_CANON=$(canonicalize_path "$T6_PLUTONIUM_PREFIX")
  if [[ -n ${T6_STORAGE_ROOT:-} ]]; then
    T6_STORAGE_ROOT_CANON=$(canonicalize_path "$T6_STORAGE_ROOT")
  elif [[ -n $T6_PLUTONIUM_PREFIX_CANON ]]; then
    T6_STORAGE_ROOT_CANON=$T6_PLUTONIUM_PREFIX_CANON/storage/t6
  fi
  readonly T6_GAME_DATA_ROOT_CANON T6_PLUTONIUM_PREFIX_CANON T6_STORAGE_ROOT_CANON
}

guard_output_path() {
  local requested=${1:?output path is required}
  local label=${2:-output}
  local canonical
  canonical=$(canonicalize_path "$requested") || return 1

  local root
  for root in "$T6_GAME_DATA_ROOT_CANON" "$T6_PLUTONIUM_PREFIX_CANON" "$T6_STORAGE_ROOT_CANON"; do
    if path_is_within "$canonical" "$root"; then
      printf 'error: %s resolves inside protected root %s: %s\n' "$label" "$root" "$canonical" >&2
      return 1
    fi
  done

  printf '%s\n' "$canonical"
}

guard_deploy_destination() {
  local requested=${1:?destination is required}
  local allow_storage=${2:-0}
  local canonical
  canonical=$(canonicalize_path "$requested") || return 1

  if path_is_within "$canonical" "$T6_GAME_DATA_ROOT_CANON"; then
    printf 'error: deployment into the game-data root is forbidden: %s\n' "$canonical" >&2
    return 1
  fi

  if path_is_within "$canonical" "$T6_STORAGE_ROOT_CANON"; then
    if ((allow_storage)); then
      printf '%s\n' "$canonical"
      return 0
    fi
    printf 'error: storage/t6 write blocked; add --allow-storage-write only for an explicitly authorized test run\n' >&2
    return 1
  fi

  if path_is_within "$canonical" "$T6_PLUTONIUM_PREFIX_CANON"; then
    printf 'error: deployment into the Plutonium prefix outside storage/t6 is forbidden: %s\n' "$canonical" >&2
    return 1
  fi

  printf '%s\n' "$canonical"
}

load_protected_roots
