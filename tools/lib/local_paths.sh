#!/usr/bin/env bash
# Load host-specific paths from the repo's .t6paths (KEY=VALUE lines, gitignored;
# see .t6paths.example). A variable already set in the environment wins.
# Source this file; it exports every key it reads.

t6_load_local_paths() {
  local repo file key value
  repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
  file=${T6_PATHS_FILE:-$repo/.t6paths}
  [[ -f $file ]] || return 0
  while IFS='=' read -r key value || [[ -n $key ]]; do
    [[ $key =~ ^[A-Z_][A-Z0-9_]*$ ]] || continue
    [[ -n ${!key:-} ]] && continue
    export "$key=$value"
  done < "$file"
}

t6_load_local_paths
