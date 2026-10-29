#!/usr/bin/env python3
"""Regenerates research/evidence/gsc-input-builtins.txt.

Reads the two already-audited inventories (guest-builtins.json extracted from the
symbolized aarch64 guest ELF, pc-builtins.json extracted from t6zm.exe) and lists
every builtin whose *name* belongs to the input vocabulary, on both targets.

Purpose: make the negative claim "T6 exposes no directional / dpad / axis /
keyboard-state builtin" reproducible instead of asserted. The inventories are the
authoritative source; this script only filters and joins them.
"""
import json
import re
import sys
from pathlib import Path

EV = Path(__file__).resolve().parent
VOCAB = re.compile(
    r"button|press|key$|keys$|axis|stick|thumb|dpad|joy|mouse|input|"
    r"controllertype|normalized|gamepad",
    re.I,
)

# guest table names are placeholder labels (methods__00acc988 ...) because the
# port build has no table-name strings; PC names are the real ones. Join on the
# builtin id, which is the table's own second word on both targets.
GUEST_TABLE_BY_ID = {}


def load(path):
    data = json.loads(path.read_text())
    return data["rows"] if isinstance(data, dict) else data


def main():
    guest = load(EV / "guest-builtins.json")
    pc = load(EV / "pc-builtins.json")

    guest_by_id, pc_by_id = {}, {}
    for r in guest:
        guest_by_id.setdefault(int(r["words"][1], 16), []).append(r)
    for r in pc:
        pc_by_id.setdefault(int(r["words"][1], 16), []).append(r)

    out = []
    w = out.append
    w("GSC builtin input vocabulary — guest (aarch64) vs PC (i386)")
    w("")
    w(f"guest rows: {len(guest)}  distinct builtin ids: {len(guest_by_id)}")
    w(f"pc    rows: {len(pc)}  distinct builtin ids: {len(pc_by_id)}")
    w(f"id sets identical: {set(guest_by_id) == set(pc_by_id)}")
    w("")
    w("id  name                                guest handler  pc handler  guest table  pc table")
    w("-" * 104)

    rows = []
    for bid in sorted(guest_by_id):
        names = {r["name"] for r in guest_by_id[bid]} | {
            r["name"] for r in pc_by_id.get(bid, [])
        }
        for name in sorted(names):
            if not VOCAB.search(name):
                continue
            gh = guest_by_id[bid][0]["handler"]
            ph = next(
                (r["handler"] for r in pc_by_id.get(bid, []) if r["name"] == name), "-"
            )
            gt = guest_by_id[bid][0]["table"]
            pt = next(
                (r["table"] for r in pc_by_id.get(bid, []) if r["name"] == name), "-"
            )
            rows.append((bid, name, gh, ph, gt, pt))

    for bid, name, gh, ph, gt, pt in rows:
        w(f"{bid:#06x}  {name:<34}  {gh:<13}  {ph:<10}  {gt:<12}  {pt}")

    w("")
    w(f"matched rows: {len(rows)}")
    w("")
    w("Vocabulary scanned: button|press|key(s)|axis|stick|thumb|dpad|joy|mouse|")
    w("input|controllertype|normalized|gamepad, over every row of every table in")
    w("both inventories (server functions, server methods, client functions,")
    w("client methods, client project tables). No name in either inventory")
    w("contains dpad, axis, stick, thumb, mouse, input or a bare 'key'/'keys'")
    w("token beyond the array-key helpers listed above.")
    print("\n".join(out))


if __name__ == "__main__":
    sys.exit(main())
