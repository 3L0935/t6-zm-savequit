#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: tools/deploy_mod.sh --destination DIR [options]

Copy a built mod package to a mod directory. The default is a dry run.

Options:
  --build DIR             Build directory (default: build/mod)
  --destination DIR       Exact destination mod directory (required)
  --write                 Perform the copy instead of a dry run
  --allow-storage-write   Required with --write when destination contains /storage/t6/
  -h, --help              Show this help

This script never launches the game and never deletes unrelated destination files.
EOF
}

build_dir=build/mod
destination=
write=0
allow_storage=0

while (($#)); do
  case "$1" in
    --build) build_dir=${2:?missing value for --build}; shift 2 ;;
    --destination) destination=${2:?missing value for --destination}; shift 2 ;;
    --write) write=1; shift ;;
    --allow-storage-write) allow_storage=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$destination" ]] || { printf 'error: --destination is required\n' >&2; exit 2; }
for artifact in mod.ff mod.iwd mod.json; do
  [[ -f "$build_dir/$artifact" ]] || { printf 'error: missing artifact: %s/%s\n' "$build_dir" "$artifact" >&2; exit 1; }
done

printf 'source:      %s\n' "$build_dir"
printf 'destination: %s\n' "$destination"
for artifact in mod.ff mod.iwd mod.json; do
  printf '  %s -> %s/%s\n' "$build_dir/$artifact" "$destination" "$artifact"
done

if ((!write)); then
  printf 'dry run only; pass --write to copy\n'
  exit 0
fi

case "/${destination#/}/" in
  */storage/t6/*)
    ((allow_storage)) || {
      printf 'error: storage/t6 write blocked; add --allow-storage-write only for an explicitly authorized test run\n' >&2
      exit 1
    }
    ;;
esac

mkdir -p -- "$destination"
for artifact in mod.ff mod.iwd mod.json; do
  install -m 0644 -- "$build_dir/$artifact" "$destination/$artifact"
done
printf 'deployed three artifacts; game was not launched\n'
