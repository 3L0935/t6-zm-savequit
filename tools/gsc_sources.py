#!/usr/bin/env python3
"""Extract and decompile owned T6 PC fastfiles; never writes beside inputs."""

import argparse
import atexit
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import tempfile


MAGIC = bytes.fromhex("804753430d0a0006")
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from local_paths import game_zone_dir  # noqa: E402


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def run(command, cwd, log, timeout):
    with log.open("w") as stream:
        stream.write("argv: " + json.dumps([str(x) for x in command]) + "\n")
        stream.flush()
        try:
            result = subprocess.run(command, cwd=cwd, stdout=stream,
                                    stderr=subprocess.STDOUT, timeout=timeout,
                                    check=False)
            return result.returncode
        except subprocess.TimeoutExpired:
            stream.write("\nTIMEOUT\n")
            return 124


def executable(value):
    found = shutil.which(value)
    if not found:
        raise ValueError(f"executable not found: {value}")
    return Path(found).resolve()


def exports(data):
    """T6 PC v6: LE export offset at 0x1c, count at 0x34, 12-byte entries."""
    if data[:8] != MAGIC or len(data) < 0x40:
        raise ValueError("not a T6 PC v6 script header")
    start = struct.unpack_from("<I", data, 0x1c)[0]
    count = struct.unpack_from("<H", data, 0x34)[0]
    if start + count * 12 > len(data):
        raise ValueError("export table outside script")
    result = []
    for index in range(count):
        entry = start + index * 12
        _, code, name, params, flags = struct.unpack_from("<IIHBB", data, entry)
        result.append({"name": data[name:data.index(0, name)].decode("utf-8"),
                       "table_offset": entry, "bytecode_offset": code,
                       "params": params, "flags": flags})
    return result


def guarded_output(path):
    # Reuse the repository's symlink-aware protection of game/prefix/storage.
    result = subprocess.run(
        ["bash", "-c", 'source "$1"; guard_output_path "$2" "GSC output"',
         "bash", str(ROOT / "tools/lib/path_guard.sh"), str(path)],
        capture_output=True, text=True, check=False)
    if result.returncode:
        raise ValueError(result.stderr.strip() or "output-path guard failed")
    return Path(result.stdout.strip())


def compare_public(public, output, records):
    target = "maps/mp/zombies/_zm.gsc"
    candidates = []
    for record in records:
        if (record["asset"] != target or not record.get("decompiled")
                or not record.get("disassembled")):
            continue
        local = output / record["decompiled"]
        assembly = output / record["disassembled"]
        exported = re.findall(r"^sub:(\w+) ", assembly.read_text(), re.M)
        for source in sorted(public.rglob("_zm.gsc")):
            text = source.read_text()
            functions = re.findall(r"^(\w+)\([^\n]*\)\s*\n\{", text, re.M)
            candidates.append({
                "zone": record["zone"], "public_file": str(source),
                "public_sha256": digest(source),
                "local_sha256": digest(local),
                "bytes_equal": source.read_bytes() == local.read_bytes(),
                "function_order_equal": functions == exported,
                "local_exports": exported, "public_functions": functions,
            })
    return candidates


def main():
    parser = argparse.ArgumentParser(description=__doc__, epilog=(
        "Output must not exist. Logs, manifest.json, raw/<zone>/, "
        "source/<zone>/ and assembly/<zone>/ are retained even on failure. "
        "No game launch, network access or dependency installation occurs."))
    parser.add_argument("fastfiles", nargs="*", type=Path,
                        help="FFs to process; default: three core Zombies FFs")
    parser.add_argument("--zone-dir", type=Path, default=game_zone_dir(),
                        help="default: <T6_GAME_DATA_ROOT>/zone/all (environment or .t6paths)")
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts/gsc-sources")
    parser.add_argument("--unlinker", default=os.getenv("OAT_UNLINKER", "Unlinker"))
    parser.add_argument("--gsc-tool", default=os.getenv("GSC_TOOL", "gsc-tool"))
    parser.add_argument("--public-dump", type=Path,
                        help="Optional local checkout to compare _zm.gsc function order")
    parser.add_argument("--timeout", type=int, default=60,
                        help="Timeout per subprocess in seconds (default: 60)")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    unlinker, gsc = executable(args.unlinker), executable(args.gsc_tool)
    output = guarded_output(args.output)
    if output.exists():
        parser.error("output already exists; choose a fresh directory")
    if not args.fastfiles and args.zone_dir is None:
        parser.error("no zone folder; set T6_GAME_DATA_ROOT (environment or .t6paths) or pass --zone-dir")
    fastfiles = [p.resolve(strict=True) for p in (args.fastfiles or [
        args.zone_dir / f"{name}.ff" for name in
        ("common_zm", "patch_zm", "code_post_gfx_zm")])]
    if len({p.stem for p in fastfiles}) != len(fastfiles):
        parser.error("fastfiles must have distinct zone names")
    public = args.public_dump.resolve(strict=True) if args.public_dump else None
    output.mkdir(parents=True)
    logs = output / "logs"
    logs.mkdir()
    manifest = {"target": "T6 PC x86 fastfiles (not Android/Wii U)",
                "tools": {}, "fastfiles": [], "scripts": [], "errors": []}
    for name, tool in (("unlinker", unlinker), ("gsc-tool", gsc)):
        manifest["tools"][name] = {"path": str(tool), "sha256": digest(tool)}
        run([tool, "--version"], output, logs / f"{name}.version.txt", args.timeout)

    def save_manifest():
        # Replacement, not truncation: an interrupted write must never leave a
        # half manifest where the epilog promises a retained one.
        staged = output / "manifest.json.staged"
        staged.write_text(json.dumps(manifest, indent=2) + "\n")
        os.replace(staged, output / "manifest.json")

    # Every exit path, an unexpected raise included, flushes what was learned.
    atexit.register(save_manifest)

    # List ALL requested zones before extracting any of them.
    for ff in fastfiles:
        listing = logs / f"{ff.stem}.list.txt"
        entry = {"path": str(ff), "sha256": digest(ff), "zone": ff.stem}
        manifest["fastfiles"].append(entry)
        rc = run([unlinker, "--no-color", "--list", ff], output, listing, args.timeout)
        entry["list_exit"] = rc
        # "script, path" is present in this zone; "script, ,path" carries an
        # empty second field and is not part of this zone's extraction. The
        # empty-field semantics are not documented here: record those entries
        # separately instead of failing the inventory comparison.
        expected, marked = [], []
        for row in listing.read_text().splitlines():
            if not row.startswith("script, "):
                continue
            fields = [field.strip() for field in row[len("script, "):].split(",")]
            if not fields[-1]:
                continue
            (expected if len(fields) == 1 else marked).append(fields[-1])
        entry["listed_scripts"] = expected
        entry["marked_not_extracted"] = marked
        if rc:
            manifest["errors"].append(f"listing failed: {ff}")
    save_manifest()
    if manifest["errors"]:
        return 1

    for ff, zone in zip(fastfiles, manifest["fastfiles"]):
        raw = output / "raw" / ff.stem
        rc = run([unlinker, "--no-color", "--include-assets", "script",
                  "--output-folder", raw, ff], output,
                 logs / f"{ff.stem}.extract.txt", args.timeout)
        zone["extract_exit"] = rc
        assets = sorted(p for p in raw.rglob("*")
                        if p.is_file() and p.relative_to(raw).parts[0] != "zone_source")
        actual = {p.relative_to(raw).as_posix() for p in assets}
        if rc or actual != set(zone["listed_scripts"]):
            manifest["errors"].append(f"extraction failed or inventory mismatch: {ff}")
        for asset in assets:
            relative = asset.relative_to(raw)
            record = {"zone": ff.stem, "asset": relative.as_posix(),
                      "raw": str(asset.relative_to(output)), "sha256": digest(asset)}
            manifest["scripts"].append(record)
            data = asset.read_bytes()
            if data[:8] != MAGIC:
                manifest["errors"].append(f"not T6 v6 bytecode: {asset}")
                continue
            try:
                record["exports"] = exports(data)
            except ValueError as error:
                # A buffer can carry the v6 magic and still have an unusable
                # export table. That is zone data, not a harness fault: record
                # it and keep going, so one asset cannot cost the manifest of
                # everything already extracted (the epilog promises it is kept).
                manifest["errors"].append(f"malformed export table: {asset}: {error}")
            instance = "client" if asset.suffix == ".csc" else "server"
            # gsc-tool writes below cwd and drops parent directories for a file
            # input; isolate every invocation then restore the exact asset path.
            with tempfile.TemporaryDirectory(dir=output) as temporary:
                # Retail also has an extensionless, empty ScriptParseTree
                # common_scripts/default. Only the CLI extension is normalized;
                # the raw bytes and original asset name remain untouched.
                input_file = asset
                suffix = asset.suffix or ".gsc"
                if not asset.suffix:
                    input_file = Path(temporary) / (asset.name + suffix)
                    shutil.copyfile(asset, input_file)
                for mode, generated, destination, extension in (
                    ("disasm", "disassembled", "assembly", suffix + "asm"),
                    ("decomp", "decompiled", "source", suffix),
                ):
                    log = logs / ff.stem / relative.parent / (asset.name + f".{mode}.txt")
                    log.parent.mkdir(parents=True, exist_ok=True)
                    rc = run([gsc, "-m", mode, "-g", "t6", "-s", "pc", "-i",
                              instance, input_file], temporary, log, args.timeout)
                    produced = Path(temporary) / generated / "t6" / input_file.with_suffix(extension).name
                    key = "disassembled" if mode == "disasm" else "decompiled"
                    if rc or not produced.is_file() or not produced.stat().st_size:
                        manifest["errors"].append(f"{mode} failed: {asset}; see {log}")
                        continue
                    dest = output / destination / ff.stem / relative.with_suffix(extension)
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    shutil.move(produced, dest)
                    record[key] = str(dest.relative_to(output))
                    record[key + "_sha256"] = digest(dest)
                    if mode == "disasm":
                        names = re.findall(r"^sub:(\w+) ", dest.read_text(), re.M)
                        if "exports" in record and names != [
                                e["name"] for e in record["exports"]]:
                            manifest["errors"].append(f"export order mismatch: {asset}")
        zone["sha256_after"] = digest(ff)
        if zone["sha256_after"] != zone["sha256"]:
            manifest["errors"].append(f"input changed during run: {ff}")
        save_manifest()
        print(f"{ff.stem}: {len(assets)} bytecode scripts", flush=True)
    if public:
        manifest["public_comparison"] = compare_public(public, output, manifest["scripts"])
    save_manifest()
    print(f"{len(manifest['scripts'])} scripts; {len(manifest['errors'])} errors; {output}")
    return bool(manifest["errors"])


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"error: {error}")
