#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=tools/lib/path_guard.sh
source "$script_dir/lib/path_guard.sh"

usage() {
  cat <<'EOF'
Usage: tools/build_mod.sh [options]

Build a Plutonium T6 mod.ff + mod.iwd package without touching the game tree.

Options:
  --source DIR       Source directory (default: mod)
  --output DIR       Build output directory (default: build/mod)
  --linker PATH      OpenAssetTools Linker executable (or OAT_LINKER)
  --gsc-tool PATH    gsc-tool executable (or GSC_TOOL; required)
  --name NAME        Value written to generated mod.json (default: T6 Save & Quit)
  --author NAME      Value written to generated mod.json (default: t6-zm-savequit)
  --version VERSION  Value written to generated mod.json (default: 0.1.0-dev)
  --source-gsc       Ship GSC source instead of compiled bytecode. That is the
                     Plutonium PC route (Plutonium loads raw source); it is not
                     usable on the Android port.
  --compile-gsc      Ship compiled bytecode (the default). Accepted so existing
                     commands keep their meaning; gsc-tool -m comp -g t6 -s pc.
  --keep-work        Keep the temporary staging directory and print its path
  -h, --help         Show this help

Source layout:
  *.gsc              Packaged as scripts/zm/<filename>, unless bundles.json exists
  bundles.json       Fuse the *.gsc modules into the release files it declares
                     (tools/gsc_bundle.py); only those are packaged (64-script
                     cap, research/release-packaging.md)
  iwd/**             Copied verbatim to the root of mod.iwd
  mod.json           Used verbatim instead of generating metadata

Output: mod.ff, mod.iwd, mod.json, and scripts/ (the packaged scripts tree as
it goes into the game root, the drop-in folder). A source tree that carries
_savequit_declare.gsc also gets players/t6sq_declare.cfg, the drop-in save-key
declarations (tools/render_declare_cfg.py, research/release-packaging.md).

Compiled bytecode is the default because the Android port loads compiled scripts
only: a plain-text .gsc on the phone is silently ignored (research/RECON.md
§2.7, research/t6requiem-port.md). A compiled build fails closed when a packaged
script is not T6 bytecode, when two packaged scripts share a basename (gsc-tool
flattens its output to compiled/t6/<basename>), or when an #include target is
not shipped in the same package. Use --source-gsc for the Plutonium PC route.

The FF contains only a project-owned build marker. GSC is deliberately kept in
the IWD rather than in the fastfile.
EOF
}

source_dir=mod
output_dir=build/mod
linker=${OAT_LINKER:-}
gsc_tool=${GSC_TOOL:-}
mod_name='T6 Save & Quit'
mod_author='t6-zm-savequit'
mod_version='0.1.0-dev'
keep_work=0
# Compiled bytecode is the default: it is the only format the Android port loads.
compile_gsc=1

while (($#)); do
  case "$1" in
    --source) source_dir=${2:?missing value for --source}; shift 2 ;;
    --output) output_dir=${2:?missing value for --output}; shift 2 ;;
    --linker) linker=${2:?missing value for --linker}; shift 2 ;;
    --gsc-tool) gsc_tool=${2:?missing value for --gsc-tool}; shift 2 ;;
    --name) mod_name=${2:?missing value for --name}; shift 2 ;;
    --author) mod_author=${2:?missing value for --author}; shift 2 ;;
    --version) mod_version=${2:?missing value for --version}; shift 2 ;;
    --source-gsc) compile_gsc=0; shift ;;
    --compile-gsc) compile_gsc=1; shift ;;
    --keep-work) keep_work=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -d "$source_dir" ]] || { printf 'error: source directory not found: %s\n' "$source_dir" >&2; exit 1; }
output_dir=$(guard_output_path "$output_dir" 'build output') || exit 1
[[ -n "$linker" ]] || linker=$(command -v Linker || true)
# Default install location used by this project on the development host (see research/tooling.md).
tool_root=${T6_MODTOOLS_DIR:-$HOME/.local/share/t6-savequit/tools}
if [[ -z "$linker" && -x "$tool_root/oat/Linker" ]]; then
  linker=$tool_root/oat/Linker
fi
[[ -n "$linker" && -x "$linker" ]] || {
  printf 'error: OpenAssetTools Linker not found; use --linker, OAT_LINKER, or install it in %s/oat\n' "$tool_root" >&2
  exit 1
}
[[ -n "$gsc_tool" ]] || gsc_tool=$(command -v gsc-tool || true)
if [[ -z "$gsc_tool" && -x "$tool_root/gsc/gsc-tool" ]]; then
  gsc_tool=$tool_root/gsc/gsc-tool
fi
[[ -n "$gsc_tool" && -x "$gsc_tool" ]] || {
  printf 'error: gsc-tool is required; use --gsc-tool, GSC_TOOL, or install it in %s/gsc\n' "$tool_root" >&2
  exit 1
}
command -v python3 >/dev/null || { printf 'error: python3 is required\n' >&2; exit 1; }

work_dir=$(mktemp -d)
cleanup() {
  if ((keep_work)); then
    printf 'kept work directory: %s\n' "$work_dir"
  else
    rm -rf -- "$work_dir"
  fi
}
trap cleanup EXIT

mkdir -p "$work_dir/gsc" "$work_dir/project/zone_source" \
  "$work_dir/project/zone_raw/mod/savequit" \
  "$work_dir/iwd/scripts/zm" "$work_dir/artifacts"

marker="savequit build ${mod_version}"
printf '%s\n' "$marker" > "$work_dir/project/zone_raw/mod/savequit/build.txt"
printf '>game,T6\n>name,mod\nrawfile,savequit/build.txt\n' > "$work_dir/project/zone_source/mod.zone"

"$linker" --no-color --base-folder "$work_dir/project" \
  --output-folder "$work_dir/zone_out" mod
[[ -f "$work_dir/zone_out/mod.ff" ]] || { printf 'error: Linker did not create mod.ff\n' >&2; exit 1; }

if [[ -d "$source_dir/iwd" ]]; then
  cp -a "$source_dir/iwd/." "$work_dir/iwd/"
fi

# A source tree with bundles.json ships its fused release files (64-script cap,
# research/release-packaging.md), never its modules one by one.
package_dir=$source_dir
if [[ -f "$source_dir/bundles.json" ]]; then
  python3 "$script_dir/gsc_bundle.py" build --source "$source_dir" --output "$work_dir/fused"
  package_dir=$work_dir/fused
fi

while IFS= read -r -d '' script; do
  destination="$work_dir/iwd/scripts/zm/$(basename "$script")"
  if [[ -e "$destination" || -L "$destination" ]]; then
    printf 'error: IWD collision at scripts/zm/%s\n' "$(basename "$script")" >&2
    exit 1
  fi
  cp -- "$script" "$destination"
done < <(find "$package_dir" -maxdepth 1 -type f -name '*.gsc' -print0 | sort -z)

# Parse what will actually be published, including scripts supplied through
# iwd/**. The assembled IWD root is the include root seen by packaged scripts.
while IFS= read -r -d '' script; do
  "$gsc_tool" -m parse -g t6 -s pc -w "$work_dir/iwd" -y "$script"
done < <(find "$work_dir/iwd" -type f -name '*.gsc' -print0 | sort -z)

# Fail closed unless every packaged script really is T6 compiled bytecode. The
# header is "GSC" + version word 0d0a0006, byte-identical to the compiled scripts
# of the mobile DLC5 package (research/t6requiem-port.md §"Compiled format
# confirmed locally", research/RECON.md §2.7). Source text that reaches the phone
# is silently ignored, so a half-compiled package must never be published.
verify_compiled_tree() {
  python3 - "$1" <<'PY'
import pathlib
import sys

magic = bytes.fromhex("804753430d0a0006")
root = pathlib.Path(sys.argv[1])
scripts = sorted(root.rglob("*.gsc"))
bad = [(path, path.read_bytes()[:8]) for path in scripts if path.read_bytes()[:8] != magic]
for path, head in bad:
    sys.stderr.write(
        "error: not T6 bytecode: %s (head %s, expected 804753430d0a0006)\n"
        % (path.relative_to(root).as_posix(), head.hex() or "empty")
    )
if bad:
    sys.exit(1)
print("verified %d packaged script(s) as T6 bytecode" % len(scripts))
PY
}

# Compiled bytecode records its #include targets as paths the engine links at
# load, so every included module has to ship in the same package. The scan skips
# comments: a fused release keeps `// ... #include scripts\zm\x;` in prose
# (tools/lib/release_fusion.py) without meaning it.
check_package_includes() {
  python3 - "$1" <<'PY'
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])
scripts = sorted(root.rglob("*.gsc"))
shipped = {path.name.lower() for path in scripts}
directive = re.compile(r"^[ \t]*#include[ \t]+([^;\s]+)\s*;", re.M)
block = re.compile(r"/\*.*?\*/", re.S)
missing = []
for path in scripts:
    text = block.sub("", path.read_text(encoding="utf-8", errors="replace"))
    text = re.sub(r"//[^\n]*", "", text)
    for target in directive.findall(text):
        name = pathlib.PureWindowsPath(target).name
        if not name.lower().endswith(".gsc"):
            name += ".gsc"
        if name.lower() in shipped:
            continue
        missing.append((path.relative_to(root).as_posix(), target))
for owner, target in missing:
    sys.stderr.write(
        "error: %s includes %s, which this package does not ship; add the module, "
        "a compiled include cannot be linked from the fastfiles\n" % (owner, target)
    )
if missing:
    sys.exit(1)
PY
}

# The Android port only loads compiled bytecode (gsc-tool `-s pc` format), so the
# shipped form of every packaged script is the compiled one by default.
if ((compile_gsc)); then
  # gsc-tool writes <cwd>/compiled/t6/<basename> whatever the source path was:
  # two packaged scripts sharing a basename would silently share one bytecode.
  declare -A basename_owner=()
  packaged=()
  while IFS= read -r -d '' script; do
    packaged+=("$script")
    base=$(basename "$script")
    if [[ -n ${basename_owner[$base]:-} ]]; then
      printf 'error: gsc-tool flattens compiled output to the basename; two packaged scripts are both %s:\n  %s\n  %s\n' \
        "$base" "${basename_owner[$base]}" "$script" >&2
      exit 1
    fi
    basename_owner[$base]=$script
  done < <(find "$work_dir/iwd" -type f -name '*.gsc' -print0 | sort -z)

  check_package_includes "$work_dir/iwd"

  for script in "${packaged[@]}"; do
    base=$(basename "$script")
    compiled="$work_dir/gsc/compiled/t6/$base"
    # Never let a stale output from another script be copied as this one's.
    rm -f -- "$compiled"
    ( cd "$work_dir/gsc" && "$gsc_tool" -m comp -g t6 -s pc -w "$work_dir/iwd" "$script" >/dev/null )
    [[ -f "$compiled" ]] || { printf 'error: gsc-tool did not produce compiled/t6/%s for %s\n' "$base" "$script" >&2; exit 1; }
    cp -- "$compiled" "$script"
  done

  verify_compiled_tree "$work_dir/iwd"
fi

cp -- "$work_dir/zone_out/mod.ff" "$work_dir/artifacts/mod.ff"
python3 - "$work_dir/iwd" "$work_dir/artifacts/mod.iwd" <<'PY'
import pathlib
import sys
import zipfile

source = pathlib.Path(sys.argv[1])
destination = pathlib.Path(sys.argv[2])
with zipfile.ZipFile(destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
    for path in sorted(item for item in source.rglob("*") if item.is_file()):
        info = zipfile.ZipInfo(path.relative_to(source).as_posix(), date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o100644 << 16
        archive.writestr(info, path.read_bytes(), compresslevel=9)
PY

if [[ -f "$source_dir/mod.json" ]]; then
  cp -- "$source_dir/mod.json" "$work_dir/artifacts/mod.json"
else
  python3 - "$work_dir/artifacts/mod.json" "$mod_name" "$mod_author" "$mod_version" <<'PY'
import json
import sys

path, name, author, version = sys.argv[1:]
with open(path, "w", encoding="utf-8") as stream:
    json.dump({"name": name, "author": author, "description": "Inter-round Save & Quit for solo Zombies.", "version": version}, stream, indent=2)
    stream.write("\n")
PY
fi

for artifact in mod.ff mod.iwd mod.json; do
  [[ -f "$work_dir/artifacts/$artifact" ]] || {
    printf 'error: staging did not create %s\n' "$artifact" >&2
    exit 1
  }
done

mkdir -p -- "$output_dir"
for artifact in mod.ff mod.iwd mod.json; do
  install -m 0644 -- "$work_dir/artifacts/$artifact" "$output_dir/$artifact"
done
# The drop-in folder: the packaged scripts/ tree exactly as it goes into the
# game root (Android: the BO2 folder), ready to paste. Replaced as a whole so a
# script dropped from the build cannot linger from a previous one.
rm -rf -- "$output_dir/scripts"
cp -a -- "$work_dir/iwd/scripts" "$output_dir/scripts"
chmod -R u=rwX,go=rX -- "$output_dir/scripts"
# The drop-in declaration file (route R3, research/release-packaging.md §A.2):
# players/t6sq_declare.cfg, rendered from the storage contract, ships with any
# source tree that carries the module issuing its one `exec`. Replaced as a
# whole like scripts/, so a tree without that module leaves no stale file.
rm -rf -- "$output_dir/players"
if [[ -f "$source_dir/_savequit_declare.gsc" ]]; then
  python3 "$script_dir/render_declare_cfg.py" --output "$output_dir"
  chmod -R u=rwX,go=rX -- "$output_dir/players"
fi
if ((compile_gsc)); then
  # The drop-in scripts/ tree is the Android deliverable: loose compiled scripts
  # pasted under the game root. Verify the bytes that were actually published,
  # not only the staged ones.
  printf 'scripts format: compiled T6 bytecode (gsc-tool -s pc)\n'
  verify_compiled_tree "$output_dir/scripts"
else
  printf 'scripts format: GSC source (--source-gsc); the Android port ignores source\n'
fi
sha256sum "$output_dir/mod.ff" "$output_dir/mod.iwd" "$output_dir/mod.json"
find "$output_dir/scripts" -type f -name '*.gsc' -print0 | sort -z | xargs -0 sha256sum
if [[ -d "$output_dir/players" ]]; then
  find "$output_dir/players" -type f -print0 | sort -z | xargs -0 sha256sum
fi
