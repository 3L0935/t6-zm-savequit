# Android guest dynamic function probe

`tools/probe/android-getfunction/` prepares isolated device trials of dynamic
lookup and equality; its README specifies capability preflight, controls,
artifacts and interpretation. The guest aarch64 extension inventory
`research/evidence/guest-pluto-builtins.json` records `getfunction` with two
arguments and server handler `0x90b8dc`. The required dynamic-resolution and
exact-equality gate is specified in `research/buildables.md`, “Normative
TranZit bench replay contract”. This is static registration evidence only.

## Measured on the audited Android guest, 2026-11-02

One launch on the Samsung SM-F971B (`com.t6requiem.bo2arm`), TranZit, probe case
`safe` which chains the three non-fatal trials in a single run. Values read from
`players/config_zm.cfg` after the session, `sq_gf_stage = safe_returned`:

| Key | Value | Meaning |
|---|---|---|
| `sq_gf_stock` | 1 | `getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func")` resolves: the two-argument form works on the guest |
| `sq_gf_first` / `sq_gf_second` | 1 / 1 | both lookups defined |
| `sq_gf_equal` / `sq_gf_unequal` | 1 / 0 | two resolutions of the same function compare **exactly equal**, and the negation is consistently false |
| `sq_gf_hook` | 1 | `level.buildable_built_custom_func` is installed by the map at map start |
| `sq_gf_hook_resolved` | 1 | the dynamic lookup returns a defined value for the installed hook |
| `sq_gf_hook_equal` / `sq_gf_hook_unequal` | 1 / 0 | the resolved function **equals the installed hook**, so a replay can identify a map hook by resolution + `==` |

This lifts the identity half of the TranZit bench replay contract prerequisite:
a map hook can be found by path without a static script reference to that map,
and identified by exact equality. It does not depend on a missing-path lookup,
which the contract only needs to probe *optional* hooks; a hook guarded by
`isdefined(level.<hook>)` never requires one.

## Unverified

Missing-module and missing-export lookups (`sq_gf_case = module` / `function`, one
case per launch, opt-in through `sq_gf_enable`) were **not** run: a fatal engine
reaction there would be lost with the crash, so they stay isolated. Whether the
guest tolerates them is unknown; no code may rely on a failed lookup. PC x86 is
outside this experiment.

The probe keys stay lab-only: `tools/install_save_keys.py --getfunction-probe`
declares them outside the production save pool, and `sq_gf_enable` must be
cleared after a session.
