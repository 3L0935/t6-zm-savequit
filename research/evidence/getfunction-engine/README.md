# getfunction engine evidence

Owner: owl. Captured 2026-11-02, static analysis only. Findings and limitations:
[`../../getfunction-engine-semantics.md`](../../getfunction-engine-semantics.md).

`identities.json` binds source binaries. `guest-locations.json` records exact
symbol body ranges, file offsets and body SHA-256. `pc-locations.json` maps
the cited PC virtual addresses to file offsets. `SHA256.json` binds the
captured evidence files (excluding itself).

Reproduce guest disassembly with the matching guest extracted from the APK:

```sh
nm -S -C /tmp/owl-getfunction-guest.elf
llvm-objdump -d --demangle --start-address=0x90b540 --stop-address=0x90b714 /tmp/owl-getfunction-guest.elf
llvm-objdump -d --demangle --start-address=0x90aec0 --stop-address=0x90b04c /tmp/owl-getfunction-guest.elf
llvm-objdump -d --demangle --start-address=0x9194f0 --stop-address=0x919b34 /tmp/owl-getfunction-guest.elf
```

`guest-symbols.txt` lists the other captured complete ranges; the wrapper is
captured separately in `guest-wrapper.asm`. Every listed range was taken from
the ELF symbol address and size, not an assumed boundary.

Reproduce PC disassembly:

```sh
objdump -d -Mintel --start-address=0x5add50 --stop-address=0x5adfac /home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe
objdump -d -Mintel --start-address=0x8f6b58 --stop-address=0x8f6b71 /home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe
```

`pc-equality-types.json` reads 13 little-endian pointer entries at virtual
`0xd64d38` (type names) and `0x5adf78` (comparison branches). PE image base
is `0x400000`; convert each VA to a file offset using the PE section table.

Verification performed: source sizes and SHA-256 for all three binaries;
PC type 10 string `function`, branch pointer `0x5adf4c`, bytes
`3b46040f94c1` at `0x5adf57`; guest bytes `3f00006be0179f1a` at `0x919ab8`;
all eleven guest body digests; `git diff --check`. All passed. No game build
or runtime acceptance is claimed.

Follow-up: `lookup-static-followup.json` records the two suffix literals and
the bounded full-file LE32 VA/RVA/file-offset reference scan for both PC
bootstrapper strings. Zero occurrences do not establish a missing handler.
