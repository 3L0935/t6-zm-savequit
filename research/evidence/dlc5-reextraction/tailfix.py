#!/usr/bin/env python3
"""Iteratively neutralise inter-function tail bytes that gsc-tool mis-decodes.

Loop: run `gsc-tool -m <mode>` on an analysis COPY; if the reported index lies
in the last 8 bytes before an export start (a function tail), zero the bytes
from that index up to the export start, record the patch, and retry. Stop on
success, on an error outside a tail, on an error without index, or after 200
patches. Usage: tailfix.py <buffer.gsc> <gsc-tool> <workdir> <out.json> [all]
With `all`, every tail (bytes after the last 4-aligned 0x00000000 word before
each export) is zeroed up-front instead; used for the Factory control.
"""
import json, os, re, shutil, struct, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from xref import parse  # noqa: E402

src, tool, work, outp = sys.argv[1:5]
upfront = len(sys.argv) > 5 and sys.argv[5] == "all"
data = bytearray(open(src, "rb").read())
starts = sorted(e["offset"] for e in parse(bytes(data))["exports"])
shutil.rmtree(work, ignore_errors=True); os.makedirs(work)
name = os.path.basename(src)
patches, log = [], []


def run(mode):
    f = os.path.join(work, name)
    open(f, "wb").write(data)
    p = subprocess.run([tool, "-m", mode, "-g", "t6", "-s", "pc", f], cwd=work,
                       capture_output=True, text=True, timeout=120)
    return (p.stdout + p.stderr).strip()


if upfront:
    for s in starts:
        for k in range(s - 8, s):
            if data[k]:
                patches.append({"at": k, "export_start": s, "old": data[k]})
                data[k] = 0
verdict = {}
for mode in ("disasm", "decomp"):
    for _ in range(200):
        out = run(mode)
        err = [l for l in out.splitlines() if "ERROR" in l or "map::at" in l]
        if not err:
            verdict[mode] = "ok"; break
        m = re.search(r"(?:index|pos '?)\s*([0-9A-Fa-f]{3,})", err[0])
        log.append({"mode": mode, "error": err[0].split(" at /")[0]})
        if not m or upfront:
            verdict[mode] = "fail: " + log[-1]["error"]; break
        at = int(m.group(1), 16)
        nxt = min((s for s in starts if s > at), default=None)
        if nxt is None or nxt - at > 8:
            verdict[mode] = "fail-outside-tail: " + log[-1]["error"]; break
        for k in range(at, nxt):
            if data[k]:
                patches.append({"at": k, "export_start": nxt, "old": data[k]})
                data[k] = 0
    else:
        verdict[mode] = "fail: patch cap"
open(os.path.join(work, name + ".patched"), "wb").write(data)
json.dump({"verdict": verdict, "patches": patches, "log": log}, open(outp, "w"), indent=1)
print(name, verdict, "patched bytes:", len(patches), "tails:", len({p["export_start"] for p in patches}))
