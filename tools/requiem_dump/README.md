# T6Requiem full local decompilation

One command turns a T6Requiem APK into a searchable, durable tree so later
sessions grep the port instead of re-digging the phone.

    python3 tools/requiem_dump/run_dump.py --version 2.4.1 --apk "requiem app/T6Requiem.apk"

Output: `artifacts/t6requiem-<version>/` (gitignored, local only, never
redistributed):

| Path | Content |
|---|---|
| `input/` | the APK as given, plus its sha256 |
| `apk/` | every APK member (guest ELFs, native libs, resources) |
| `jadx/sources/` | launcher / UI Java (JADX 1.5.7) |
| `jadx/resources/` | decoded manifest, layouts, strings |
| `decompiled/<bin>/_INDEX.tsv` | entry, name, size, chunk, line, status |
| `decompiled/<bin>/chunks/` | 400 functions per C file, `rg`-friendly |
| `decompiled/<bin>/functions/` | one C file per function |
| `decompiled/<bin>/retry/` | llvm-objdump fallback for bodies Ghidra failed |
| `projects/<bin>/` | analysed Ghidra projects (re-export with `-noanalysis`) |
| `mods/<name>/` | launcher-delivered mod packages (e.g. Project Kennel) |
| `logs/`, `_RUN.tsv`, `VERIFICATION.md` | exact logs and measured counts |

Targets: `t6zm_guest.elf`, `t6mp_guest.elf` and the first-party native libs
(`libt6host`, `libt6gsc`, `libt6android`, the four hooks). Third-party libs
(SDL3, DXVK, libc++) are not decompiled.

Tooling: Ghidra 12.1.4 headless (`~/.local/bin/analyzeHeadless`), JADX in
`~/.local/share/t6-savequit/tools/jadx`, `llvm-objdump` (GNU objdump cannot
disassemble this ELF32/AArch64 combination). At most two Ghidra jobs run at
once (`--jobs 2`, 8 GiB heap per guest) under `nice`/`ionice`.

Re-running skips binaries whose `_INDEX.tsv` exists; `--force` re-exports.
`python3 tools/requiem_dump/test_dump_tools.py` checks the chunk packer.

Decompiled C is Ghidra's approximation, not source: a claim still cites the
entry address and the binary sha256 (`AGENTS.md` evidence rules).
