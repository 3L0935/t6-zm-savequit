#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=tools/lib/path_guard.sh
source "$script_dir/lib/path_guard.sh"

usage() {
  cat <<'EOF'
Usage: tools/dump_guest_symbols.sh [options] ELF

Dump the symbol table of a T6Requiem guest ELF without modifying it.

Options:
  --output FILE   Write the report to FILE instead of stdout
  --filter REGEX  Keep symbol lines matching the extended regular expression
  -h, --help      Show this help
EOF
}

output=
filter=
elf=
while (($#)); do
  case "$1" in
    --output) output=${2:?missing value for --output}; shift 2 ;;
    --filter) filter=${2:?missing value for --filter}; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'error: unknown argument: %s\n' "$1" >&2; exit 2 ;;
    *) [[ -z "$elf" ]] || { printf 'error: only one ELF may be specified\n' >&2; exit 2; }; elf=$1; shift ;;
  esac
done

[[ -n "$elf" && -f "$elf" ]] || { printf 'error: ELF file is required\n' >&2; usage >&2; exit 2; }
command -v readelf >/dev/null || { printf 'error: readelf is required\n' >&2; exit 1; }

if [[ -n "$filter" ]]; then
  set +e
  printf '' | grep -E -- "$filter" >/dev/null 2>&1
  grep_status=$?
  set -e
  if ((grep_status == 2)); then
    printf 'error: invalid extended regular expression: %s\n' "$filter" >&2
    exit 2
  fi
  ((grep_status == 1)) || {
    printf 'error: unexpected grep status while validating filter: %d\n' "$grep_status" >&2
    exit 1
  }
fi

emit() {
  printf '# file: %s\n' "$elf"
  printf '# sha256: '
  sha256sum "$elf" | awk '{print $1}'
  readelf -hW "$elf" | sed 's/^/# /'
  if [[ -n "$filter" ]]; then
    set +e
    readelf -Ws --demangle "$elf" | grep -E -- "$filter"
    grep_status=${PIPESTATUS[1]}
    set -e
    if ((grep_status == 2)); then
      printf 'error: invalid extended regular expression: %s\n' "$filter" >&2
      return 2
    fi
    ((grep_status == 0 || grep_status == 1)) || return "$grep_status"
  else
    readelf -Ws --demangle "$elf"
  fi
}

if [[ -n "$output" ]]; then
  output=$(guard_output_path "$output" 'symbol report output') || exit 1
  mkdir -p -- "$(dirname -- "$output")"
  emit > "$output"
else
  emit
fi
