#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
build_script="$script_dir/build_mod.sh"
test_root=$(mktemp -d)
trap 'rm -rf -- "$test_root"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

make_source() {
  local directory=$1
  mkdir -p "$directory"
  printf 'main() {}\n' > "$directory/main.gsc"
}

mkdir -p "$test_root/bin"
cat > "$test_root/bin/Linker" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
output=
while (($#)); do
  case "$1" in
    --output-folder) output=$2; shift 2 ;;
    *) shift ;;
  esac
done
mkdir -p "$output"
printf 'fake ff\n' > "$output/mod.ff"
EOF
chmod +x "$test_root/bin/Linker"

cat > "$test_root/bin/gsc-tool" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
script=${!#}
printf '%s\n' "$script" >> "${GSC_PARSE_LOG:?}"
[[ $(basename "$script") != zz_invalid.gsc ]] || exit 1
EOF
chmod +x "$test_root/bin/gsc-tool"

source_missing="$test_root/source-missing"
output_missing="$test_root/output-missing"
make_source "$source_missing"
mkdir -p "$output_missing"
printf 'sentinel\n' > "$output_missing/mod.iwd"
if "$build_script" --source "$source_missing" --output "$output_missing" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/missing-gsc-tool" \
    >/dev/null 2>&1; then
  fail 'build without gsc-tool unexpectedly succeeded'
fi
[[ $(cat "$output_missing/mod.iwd") == sentinel ]] || fail 'missing-tool failure replaced an artifact'
[[ ! -e "$output_missing/mod.ff" ]] || fail 'missing-tool failure published mod.ff'

source_collision="$test_root/source-collision"
output_collision="$test_root/output-collision"
make_source "$source_collision"
mkdir -p "$source_collision/iwd/scripts/zm" "$output_collision"
printf 'main() {}\n' > "$source_collision/iwd/scripts/zm/main.gsc"
printf 'sentinel\n' > "$output_collision/mod.iwd"
if GSC_PARSE_LOG="$test_root/collision.log" "$build_script" \
    --source "$source_collision" --output "$output_collision" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'colliding IWD script unexpectedly succeeded'
fi
[[ $(cat "$output_collision/mod.iwd") == sentinel ]] || fail 'collision failure replaced an artifact'
[[ ! -e "$test_root/collision.log" ]] || fail 'collision reached GSC validation'

source_invalid="$test_root/source-invalid"
output_invalid="$test_root/output-invalid"
make_source "$source_invalid"
mkdir -p "$source_invalid/iwd/scripts/zm" "$output_invalid"
printf 'not valid\n' > "$source_invalid/iwd/scripts/zm/zz_invalid.gsc"
printf 'sentinel\n' > "$output_invalid/mod.iwd"
if GSC_PARSE_LOG="$test_root/invalid.log" "$build_script" \
    --source "$source_invalid" --output "$output_invalid" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'invalid overlaid GSC unexpectedly succeeded'
fi
[[ $(cat "$output_invalid/mod.iwd") == sentinel ]] || fail 'parse failure replaced an artifact'
grep -q '/main.gsc$' "$test_root/invalid.log" || fail 'generated GSC was not parsed'
grep -q '/zz_invalid.gsc$' "$test_root/invalid.log" || fail 'IWD GSC was not parsed'

# bundles.json: the release files are packaged and published as the drop-in
# scripts/ folder, the split modules are not.
make_bundled() {
  local directory=$1
  mkdir -p "$directory"
  printf 'main()\n{\n}\n\ninit()\n{\n    scripts\\zm\\_savequit_x::f();\n}\n' > "$directory/main.gsc"
  printf 'f()\n{\n    return 1;\n}\n' > "$directory/_savequit_x.gsc"
  printf '{"bundles": {"sq_one.gsc": ["main.gsc", "_savequit_x.gsc"]}}\n' > "$directory/bundles.json"
}
source_bundled="$test_root/source-bundled"
output_bundled="$test_root/output-bundled"
make_bundled "$source_bundled"
mkdir -p "$output_bundled/scripts/zm"
printf 'stale\n' > "$output_bundled/scripts/zm/_savequit_stale.gsc"
GSC_PARSE_LOG="$test_root/bundled.log" "$build_script" \
  --source "$source_bundled" --output "$output_bundled" \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'bundled build failed'
listed=$(python3 -c 'import sys, zipfile; print(" ".join(sorted(zipfile.ZipFile(sys.argv[1]).namelist())))' \
  "$output_bundled/mod.iwd")
[[ $listed == 'scripts/zm/sq_one.gsc' ]] || fail "bundled IWD holds: $listed"
published=$(cd "$output_bundled" && find scripts -type f | sort | tr '\n' ' ')
[[ $published == 'scripts/zm/sq_one.gsc ' ]] || fail "drop-in folder holds: $published"
grep -q '^    f();$' "$output_bundled/scripts/zm/sq_one.gsc" || fail 'fused call not local'
grep -q '/sq_one.gsc$' "$test_root/bundled.log" || fail 'fused GSC was not parsed'

source_unlisted="$test_root/source-unlisted"
output_unlisted="$test_root/output-unlisted"
make_bundled "$source_unlisted"
printf '{"bundles": {"sq_one.gsc": ["main.gsc"]}}\n' > "$source_unlisted/bundles.json"
mkdir -p "$output_unlisted"
printf 'sentinel\n' > "$output_unlisted/mod.iwd"
if GSC_PARSE_LOG="$test_root/unlisted.log" "$build_script" \
    --source "$source_unlisted" --output "$output_unlisted" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'bundle plan missing a module unexpectedly succeeded'
fi
[[ $(cat "$output_unlisted/mod.iwd") == sentinel ]] || fail 'fusion failure replaced an artifact'
[[ ! -e "$output_unlisted/scripts" ]] || fail 'fusion failure published scripts/'

printf 'PASS: build fails closed for missing tools, collisions, unparsed IWD scripts and bad bundle plans; bundled builds publish only the release files\n'
