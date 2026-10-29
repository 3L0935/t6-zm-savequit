#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=tools/lib/path_guard.sh
source "$script_dir/lib/path_guard.sh"

usage() {
  cat <<'EOF'
Usage: tools/extract_ff.sh [options] FASTFILE

Inspect or extract a fastfile with OpenAssetTools Unlinker. The input fastfile
is opened read-only by policy; output is written only when --output is given.

Options:
  --unlinker PATH   OpenAssetTools Unlinker executable (or OAT_UNLINKER)
  --output DIR      Extract assets into DIR (default: list only)
  --search-path DIR Additional read-only asset search path; repeatable
  --minimal-zone    Ask Unlinker for a minimal zone definition
  -h, --help        Show this help
EOF
}

unlinker=${OAT_UNLINKER:-}
output=
minimal=0
fastfile=
search_paths=()
while (($#)); do
  case "$1" in
    --unlinker) unlinker=${2:?missing value for --unlinker}; shift 2 ;;
    --output) output=${2:?missing value for --output}; shift 2 ;;
    --search-path) search_paths+=("${2:?missing value for --search-path}"); shift 2 ;;
    --minimal-zone) minimal=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'error: unknown argument: %s\n' "$1" >&2; exit 2 ;;
    *) [[ -z "$fastfile" ]] || { printf 'error: only one fastfile may be specified\n' >&2; exit 2; }; fastfile=$1; shift ;;
  esac
done

[[ -n "$fastfile" && -f "$fastfile" ]] || { printf 'error: FASTFILE is required\n' >&2; usage >&2; exit 2; }
[[ -n "$unlinker" ]] || unlinker=$(command -v Unlinker || true)
[[ -n "$unlinker" && -x "$unlinker" ]] || {
  printf 'error: OpenAssetTools Unlinker not found; use --unlinker or OAT_UNLINKER\n' >&2
  exit 1
}

args=(--no-color)
if ((${#search_paths[@]})); then
  joined=$(IFS=';'; printf '%s' "${search_paths[*]}")
  args+=(--search-path "$joined")
fi
((minimal)) && args+=(--minimal-zone)
if [[ -n "$output" ]]; then
  output=$(guard_output_path "$output" 'fastfile extraction output') || exit 1
  args+=(--output-folder "$output")
else
  args+=(--list)
fi
"$unlinker" "${args[@]}" "$fastfile"
