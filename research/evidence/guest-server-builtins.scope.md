# Scope of the guest server builtin inventory

`guest-server-builtins.tsv` inventories conventional resolver tables, not all
GSC language operations. Its 1,516 rows are not a complete language API list.
Do not add synthetic `getdvar` rows: there is no conventional row/handler pair
for this VM operation in those tables. See `../panel-hud-static-audit.md`,
“Guest engine inspection”, for the bytecode dispatch and exact addresses.

The addresses are reconstructed guest virtual addresses, **not ELF file
offsets**. `extract_guest_tables.py` loads allocated sections, applies RELA
entries, then reconstructs the recompiled image using the 46,357 copy records
at `0x17e2598` (source blob `0x1231a10`) and fixup records at `0x186bfd0`.
The native initialization implementation is `ghidra_copy_image_data 0x1000280`.
The ELF RW LOAD starts at VA `0x17e1000`, file offset `0x17d1000`, with file
size `0x1485f8` and memory size `0x30fecb4`. Tables such as `0x1ed8048`
are in its zero-initialized memory tail, populated by initialization, so
subtracting a constant base and reading the ELF directly does not read rows.

The server function table is `0x1ed8048` (334 records, stride 24), the common
function table `0x1d052b0` (220 records). `Scr_GetFunction 0xa696ac` searches
them; existing class method tables are documented in `../engine-notes.md` §3.
A row has six 32-bit words: name pointer, ID, minimum/maximum argument counts,
handler, flags. Example: entry `0x1ed8048`, name pointer `0x1ac10b8` reads
`getatrloaded`, handler `0x7815a4` (`GScr_GetAnimTreesLoaded`).

Verified source: Android acceptance guest ELF SHA-256
`6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
Corroborating bytes: `guest-panel-memory.txt`; initialization body:
`guest-panel-engine.asm`. No PC parity is asserted by this follow-up.
