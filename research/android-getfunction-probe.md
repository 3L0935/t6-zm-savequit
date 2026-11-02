# Android guest dynamic function probe

`tools/probe/android-getfunction/` prepares isolated device trials of dynamic
lookup and equality; its README specifies capability preflight, controls,
artifacts and interpretation. The guest aarch64 extension inventory
`research/evidence/guest-pluto-builtins.json` records `getfunction` with two
arguments and server handler `0x90b8dc`. The required dynamic-resolution and
exact-equality gate is specified in `research/buildables.md`, “Normative
TranZit bench replay contract”. This is static registration evidence only.

## Unverified

No device run is included. Neither nonfatal missing-module/export lookup nor
exact function-pointer equality has been established by preparing or compiling
this probe. Consequently no prerequisite of the TranZit bench replay contract is
lifted. Run the README's stock control, two negative trials and equality/hook
trials on the audited Android guest; preserve the specified evidence. PC x86 is
outside this experiment.
