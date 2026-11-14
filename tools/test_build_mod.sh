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
mode=
script=
while (($#)); do
  case "$1" in
    -m) mode=$2; shift 2 ;;
    -g|-s|-w|-i) shift 2 ;;
    *) script=$1; shift ;;
  esac
done
case "$mode" in
  parse)
    printf '%s\n' "$script" >> "${GSC_PARSE_LOG:?}"
    [[ $(basename "$script") != zz_invalid.gsc ]] || exit 1
    ;;
  comp)
    # gsc-tool writes <cwd>/compiled/t6/<basename>, whatever the input path was.
    base=$(basename "$script")
    mkdir -p compiled/t6
    case "$base" in
      zz_nocomp.gsc) exit 0 ;;                       # exits 0, writes nothing
      zz_srcpass.gsc) printf 'main() {}\n' > "compiled/t6/$base" ;;  # not bytecode
      *) printf '\x80GSC\r\n\x00\x06%s\n' "$base" > "compiled/t6/$base" ;;
    esac
    ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$test_root/bin/gsc-tool"

# Bytecode header assertion, shared by the format tests below.
assert_bytecode() {
  local script=$1 label=$2
  [[ $(head -c 8 "$script" | od -An -tx1 | tr -d ' \n') == 804753430d0a0006 ]] \
    || fail "$label is not T6 bytecode: $script"
}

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
  --source "$source_bundled" --output "$output_bundled" --source-gsc \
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

# --- Shipped script format -------------------------------------------------
# The Android port loads compiled bytecode only (research/RECON.md §2.7), so a
# plain build must publish bytecode and a compiled build must fail closed rather
# than ship source or a half-compiled set.

source_format="$test_root/source-format"
output_default="$test_root/output-default"
make_source "$source_format"
GSC_PARSE_LOG="$test_root/default.log" "$build_script" \
  --source "$source_format" --output "$output_default" \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'default build failed'
assert_bytecode "$output_default/scripts/zm/main.gsc" 'default build drop-in'
iwd_head=$(python3 -c 'import sys, zipfile; print(zipfile.ZipFile(sys.argv[1]).read("scripts/zm/main.gsc")[:8].hex())' \
  "$output_default/mod.iwd")
[[ $iwd_head == 804753430d0a0006 ]] || fail "default build IWD holds: $iwd_head"

output_source="$test_root/output-source"
GSC_PARSE_LOG="$test_root/source.log" "$build_script" \
  --source "$source_format" --output "$output_source" --source-gsc \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'source build failed'
[[ $(cat "$output_source/scripts/zm/main.gsc") == 'main() {}' ]] \
  || fail '--source-gsc did not publish source'
iwd_source=$(python3 -c 'import sys, zipfile; print(zipfile.ZipFile(sys.argv[1]).read("scripts/zm/main.gsc").decode())' \
  "$output_source/mod.iwd")
[[ $iwd_source == 'main() {}' ]] || fail "--source-gsc IWD holds: $iwd_source"

output_legacy="$test_root/output-legacy"
GSC_PARSE_LOG="$test_root/legacy.log" "$build_script" \
  --source "$source_format" --output "$output_legacy" --compile-gsc \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'legacy --compile-gsc build failed'
assert_bytecode "$output_legacy/scripts/zm/main.gsc" 'legacy --compile-gsc drop-in'

# A compile that returns success but writes source instead of bytecode must not
# reach the package.
source_srcpass="$test_root/source-srcpass"
output_srcpass="$test_root/output-srcpass"
make_source "$source_srcpass"
mkdir -p "$source_srcpass/iwd/scripts/zm" "$output_srcpass"
printf 'main() {}\n' > "$source_srcpass/iwd/scripts/zm/zz_srcpass.gsc"
printf 'sentinel\n' > "$output_srcpass/mod.iwd"
if GSC_PARSE_LOG="$test_root/srcpass.log" "$build_script" \
    --source "$source_srcpass" --output "$output_srcpass" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'a source script smuggled through comp unexpectedly succeeded'
fi
[[ $(cat "$output_srcpass/mod.iwd") == sentinel ]] || fail 'bytecode failure replaced an artifact'
[[ ! -e "$output_srcpass/scripts" ]] || fail 'bytecode failure published scripts/'

# A compile that exits 0 without producing output is a failure, not a pass.
source_nocomp="$test_root/source-nocomp"
output_nocomp="$test_root/output-nocomp"
make_source "$source_nocomp"
mkdir -p "$source_nocomp/iwd/scripts/zm" "$output_nocomp"
printf 'main() {}\n' > "$source_nocomp/iwd/scripts/zm/zz_nocomp.gsc"
printf 'sentinel\n' > "$output_nocomp/mod.iwd"
if GSC_PARSE_LOG="$test_root/nocomp.log" "$build_script" \
    --source "$source_nocomp" --output "$output_nocomp" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'a compile that produced no output unexpectedly succeeded'
fi
[[ $(cat "$output_nocomp/mod.iwd") == sentinel ]] || fail 'silent comp failure replaced an artifact'

# gsc-tool flattens its output to the basename: two packaged scripts with the
# same name would silently publish one script's bytecode under both paths.
source_dup="$test_root/source-dup"
output_dup="$test_root/output-dup"
make_source "$source_dup"
mkdir -p "$source_dup/iwd/scripts/zm/zm_moon" "$output_dup"
printf 'main() {}\n' > "$source_dup/iwd/scripts/zm/dup.gsc"
printf 'other() {}\n' > "$source_dup/iwd/scripts/zm/zm_moon/dup.gsc"
printf 'sentinel\n' > "$output_dup/mod.iwd"
if GSC_PARSE_LOG="$test_root/dup.log" "$build_script" \
    --source "$source_dup" --output "$output_dup" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'colliding compiled basenames unexpectedly succeeded'
fi
[[ $(cat "$output_dup/mod.iwd") == sentinel ]] || fail 'basename collision replaced an artifact'

# A nested script keeps its path and is compiled in place (the per-map folder
# convention the mobile DLC5 package uses, research/RECON.md §2.7).
source_nested="$test_root/source-nested"
output_nested="$test_root/output-nested"
make_source "$source_nested"
mkdir -p "$source_nested/iwd/scripts/zm/zm_moon"
printf 'sub()\n{\n}\n' > "$source_nested/iwd/scripts/zm/zm_moon/zz_sub.gsc"
GSC_PARSE_LOG="$test_root/nested.log" "$build_script" \
  --source "$source_nested" --output "$output_nested" \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'nested-script build failed'
assert_bytecode "$output_nested/scripts/zm/zm_moon/zz_sub.gsc" 'nested drop-in script'

# Compiled bytecode stores an #include target as a path the engine links at load,
# so an included module that does not ship is a package defect.
source_inc="$test_root/source-inc"
output_inc="$test_root/output-inc"
make_source "$source_inc"
mkdir -p "$source_inc/iwd/scripts/zm" "$output_inc"
printf '#include scripts\\zm\\_absent;\n\nmain()\n{\n}\n' > "$source_inc/iwd/scripts/zm/zz_inc.gsc"
printf 'sentinel\n' > "$output_inc/mod.iwd"
if GSC_PARSE_LOG="$test_root/inc.log" "$build_script" \
    --source "$source_inc" --output "$output_inc" \
    --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1; then
  fail 'an include whose module is missing unexpectedly succeeded'
fi
[[ $(cat "$output_inc/mod.iwd") == sentinel ]] || fail 'missing include replaced an artifact'

# A fused release keeps `// ... #include scripts\zm\x;` in prose: a commented
# include must not be read as a link request.
source_comment="$test_root/source-comment"
output_comment="$test_root/output-comment"
make_source "$source_comment"
mkdir -p "$source_comment/iwd/scripts/zm"
printf '// Callers `#include scripts\\zm\\_absent;` and call these bare names.\nsub()\n{\n}\n' \
  > "$source_comment/iwd/scripts/zm/zz_comment.gsc"
GSC_PARSE_LOG="$test_root/comment.log" "$build_script" \
  --source "$source_comment" --output "$output_comment" \
  --linker "$test_root/bin/Linker" --gsc-tool "$test_root/bin/gsc-tool" >/dev/null 2>&1 \
  || fail 'a commented-out include blocked the build'
assert_bytecode "$output_comment/scripts/zm/zz_comment.gsc" 'commented-include drop-in'

printf 'PASS: shipped format is compiled T6 bytecode by default (source on --source-gsc); a non-bytecode, silent or colliding compile, and a missing include module, fail closed\n'
