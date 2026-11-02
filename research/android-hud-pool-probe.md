# Android HUD pool observation preparation

Owner: task 25134b78. Protocol: `tools/probe/android-hud-pool/README.md`.
No device access or runtime measurement was performed. This observation asks
how many of the 31 per-category client-copy positions are occupied by eligible
stock and panel elements at each captured instant, and which pool indices the
static copy logic predicts will be omitted. It does not establish rendering or
an enduring icon budget.

The guest aarch64 ELF and static evidence are identified in
`research/panel-hud-static-audit.md` §2 and
`research/evidence/guest-panel-engine.asm`: allocation exhaustion is a distinct
global pool error, not a client-copy refusal. Saturation cannot measure this
budget and risks aborting cleanup.

The retained disassembly also qualifies the prior shorthand: the loop pointer
starts at `g_hudelems + 0x80` (`0xa2b7ec..7f8`), the word at that pointer is
filtered against client state (`0xa2b89c..8cc`), and the word four bytes later
selects category (`0xa2b908..91c`). Thus the fields are `+0x80` and `+0x84`
respectively, not category at `+0x80`. The state-9 exception checks flag
`0x20000` at `+0x4c` and another client's state (`0xa2b830..898`). Category
mask bits also gate copying (`0xa2b920..96c`). Owner alone cannot determine
eligibility. This finding is static, specific to the digest cited in the protocol.

## Unverified

Read-only access under actual device permissions, translation of guest virtual
addresses into process addresses, coherent captures, runtime filter inputs,
and all occupancy counts remain unknown. Next experiments, in a separately
planned device session:

1. Check authorized read-only process inspection and retain the permission result.
2. Resolve and validate guest mapping and GOT against known bytes and the pool;
   stop if unavailable or inconsistent.
3. Capture closed/list/choice/closed snapshots with client filter inputs and
   repeat stable captures; classify indices only after validating the complete
   runtime filters and retain raw evidence.
