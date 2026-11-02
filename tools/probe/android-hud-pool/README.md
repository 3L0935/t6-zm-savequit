# Android HUD pool observation protocol

Preparation only. No device access, probe deployment, game modification, or
runtime address has been verified. This procedure requires an authorized,
read-only process-memory inspection mechanism on the actual device. Stop if
it is unavailable; do not root, change permissions, patch the game, exhaust
HUD allocations, or assume the ELF virtual address is a host address.

## Prerequisites and address validation

1. Record UTC time, device/build, Android package and process identity, map,
   game mode, client number, panel state, and exact SHA-256 of the running guest
   ELF and compiled mod scripts. The static interpretation below applies only
   to guest SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
   Save the sources and acquisition method for these hashes. Do not proceed
   against a different build without re-auditing it.
2. Determine whether authorized read-only process inspection is available;
   retain the actual permission result. Resolve the ELF's guest virtual
   addresses into the process address space using the actual loader's mappings,
   not `host base + 0x281f1d0` by assumption. Preserve mappings and the method.
   Validate the translation against multiple known mapped ELF code/data bytes
   and, independently, the runtime GOT value at guest `0x1905e54` against the
   translated symbol `g_hudelems` at `0x281f1d0`. Validate the entire
   `0x250e0`-byte range is readable and belongs to the expected mapping.
   If any check fails, stop without reading the pool.
3. Identify the actual client number and the `HudElem_UpdateClient` arguments,
   including its category mask and client state at `gclient + 0x5504`, from
   independently validated runtime evidence. Also determine the relevant
   secondary client state used by the team-9 exception. If these cannot be
   established, report candidate entries only, not transmitted counts.

## Capture and analysis

On solo `zm_transit`, capture four timestamped raw snapshots: stock HUD with
panel closed, list open, choice open, and closed again. Preserve the complete
pool bytes, mapping evidence, metadata, client/filter inputs, capture method,
scenario and timestamps for each. Capture any dynamic client state required by
the filters consistently with each pool snapshot. A non-atomic read may race
updates: take repeated captures, document the acquisition window, and discard
unstable or internally inconsistent comparisons. Never claim that a pool dump
alone proves rendering or that two separately captured structures are atomic.

Decode 1,116 records in ascending index, stride `0x88`, little-endian:

| Offset | Representation | Use |
| --- | --- | --- |
| `0x4c` | 32-bit word | flags, including bit `0x20000` |
| `0x70` | byte | nonzero means active |
| `0x7c` | 32-bit word | owner; 1023 is global |
| `0x80` | 32-bit word | client-state/team filter |
| `0x84` | 32-bit word | copy category: zero versus nonzero |

For every active record retain index, type, owner, filter word, flags and raw
category. Apply **all** filters in `HudElem_UpdateClient`, not just owner:
`0xa2b81c..8cc` filters the word at `+0x80`, with an exception for client
state 9, flag `0x20000`, and the secondary client-state comparison; then
`0xa2b8d0..904` requires owner 1023 or the actual client. Apply the category
mask at `0xa2b920..96c`. For each enabled category list eligible indices in
pool order, count them, and label the first 31 as **predicted copied**, the
remainder **predicted omitted**, based on the audited code. Verify the complete
filter logic and runtime arguments against the actual capture before reporting
these classifications. For each category the instantaneous headroom is
`max(0, 31 - eligible_count)`; it is not a guarantee for later allocations,
since pool order and competing HUD entries can change.

Differences between closed/open captures are candidates for panel attribution,
not proof: stock elements can change and slots can be reused. Establish identity
separately with repeated controlled captures and source/runtime evidence. Keep
raw snapshots and analysis together; do not publish game binaries or private
profile data. Report uncertainty, time elapsed, and whether captures were stable.

## Unverified

Actual device permission, loader mapping, coherent capture, client identity,
client-state inputs, category mask and all four runtime measurements remain
unverified. A reader that cannot resolve and validate these inputs cannot safely
produce the requested measurement. Tool preparation alone does not unblock the
icon task. No GSC script, archive dvars, or native patch is required or supplied.
