# Save & Quit v1: feasibility and implementation decision

Synthesis of merged research at `0a16938` (2026-10-29); no new investigation.
Owner: forge. Scope: solo, inter-round, including custom maps; Android is the
acceptance target ([SPEC §§1–3](../docs/SPEC-v1.md)).

## 1. Verdict by target

- **PC / Plutonium T6, x86: blocked for acceptance; GSC-only gameplay/storage is the recommended candidate.** The storage round trip is now **verified on PC**, including a read after a full process restart (`plutonium-gsc-api.md`, “PC restart round trip: verified”). `replaceFunc`/custom-main ordering and `_zm.gsc::round_think` provide intervention candidates, but runtime capture/restore is unverified; no demonstrated blocker justifies a new native hook ([API](plutonium-gsc-api.md), [resume sequence](resume-sequence.md), [contract, Unverified](save-format-v1.md#unverified)).
- **Android / T6Requiem 2.1.0-beta, AArch64 guest: storage verified on the phone; blocked for acceptance only on capture/restore.** Compiled scripts dropped in `scripts/zm/` run, and `setdvar` on a pre-declared archived dvar survives through the engine's own config flush, with no `cmdexec` involved (`android-port.md`, “Persistence on the port”); script loading from a mod's iwd does not happen. Runtime capture/restore, LUI acceptance and capacity limits remain open; “native patch required” is not established ([Android §§1–4](android-port.md), [frontend verdict](frontend-menu.md)).

“GSC-only” concerns gameplay/storage, not the full frontend: the recommended
Saved Games UI is Lua LUI/`CoD.ListBox` ([frontend](frontend-menu.md)).

## 2. Recommended v1 path

**Capture:** implement a synchronous inter-round handshake after round increment
and speed/delay updates, before the next spawner; preserve map callbacks and
validate empty-world/readiness conditions. `end_of_round` precedes those updates;
`start_of_round` follows spawning, so neither alone is the required barrier
([resume sequence, `_zm.gsc::round_think:3475–3528`](resume-sequence.md)).

**Store/read:** port the offline codec to GSC, driven by the sole
`mod/_savequit_schema.gsc` registry. Use archived dvars via `cmdexec` → `seta` →
`writeconfig`, then `getdvar` after restart, subject to the probes below. The
contract fixes **64 physical slots**, `sq_slot<ii>_*`, two banks of 32 chunks,
**4,288 keys** maximum; write `_c<j>`, `_id`/`_meta`, then publish `_gen` last.
When full, bury the oldest live slot on allocation. Listing reads identity,
marker and metadata; payload validation rejects version/schema/missing-field
errors before gameplay ([storage contract](save-format-v1.md), [README](../mod/README.md)).

**Publication order is not durability.** `_gen` last protects the logical key
protocol, not the engine's whole-file rewrite of the config: a kill inside
`writeconfig` can take both banks and the identities with it. Before this path
is treated as implementable, a persistence barrier has to be established and
observed: command queue drained and flush acknowledged, chunks durable, and only
then the head published; a failed barrier must report and refuse to quit as if
saved, never claim a save it did not make. That barrier is unverified on both
targets ([contract Unverified](save-format-v1.md#unverified)).

PC's observed output is `players/mods/probe/plutonium_zm.cfg`; Android's traced
config is `players/config_zm.cfg`, not a proven equivalent mod namespace
([API](plutonium-gsc-api.md), [Android §4](android-port.md)). The port runs one
mod at a time, so the shipped artifact is a tree of compiled scripts in
`scripts/zm/`, which composes with the DLC5 package; the mod package stays the
PC and probe shape ([SPEC §1.2](../docs/SPEC-v1.md)).

**Restore/build remaining:** hold a verified pre-spawn hook, initialize round N
and saved scalars, replay player/map consequences, then release spawning once.
Runtime codec, persistence adapter, capture, restore, map adapters, frontend
handoff and save/quit/death lifecycle remain to build; `main.gsc` is inert
([README](../mod/README.md), [resume sequence](resume-sequence.md),
[frontend](frontend-menu.md), [SPEC §§3–4](../docs/SPEC-v1.md)).

## 3. Unverified

Costs below are planning estimates in isolated test sessions, not measured durations.

| Remaining question | Experiment that resolves it / estimated cost |
|---|---|
| Android shim persistence and command permissions (PC half closed on 2026-10-29) | Same nonce writer/cold-reader pair on the phone; PC already passed, including a read after a full process restart ([API](plutonium-gsc-api.md)) / 1 phone session. |
| Real engine dvar capacity | Sweep key/value counts through the 4,288-key bound, including existing settings; cold-read every value / 1 session per target. |
| Crash during `writeconfig` | Interrupt actual config output and command/flush boundaries; verify both banks and unrelated settings after restart / several runs per target. |
| Capture/restore never executed; legal hook and custom-map effects | Instrument a held round-N launch, verify spawn health/budget/speed, inventory and door/power/buildable consequences / several sessions per map. |
| Android packaging and frontend index/launch transport | Compiled marker, then LUI list/controller and cold-start index-to-map handoff on stock, DLC5 and custom maps / several phone sessions. |

Experiment definitions: [contract, next three experiments](save-format-v1.md#unverified),
[resume sequence](resume-sequence.md), [Android](android-port.md),
[frontend](frontend-menu.md). The first three rows are the next three experiments.

Evidence conflicts remain explicit: SPEC's “proven” storage wording exceeds the
API audit's contradictory PC restart accounts; Android's old source-IWD warning
is superseded by its final compiled-format confirmation. API's “rejected”
stock-map pointer predates the corrected [stock inventory](stock-maps.md), which
still proves static mechanisms, not runtime restoration. BO3 provides no usable
T6 serializer ([BO3](bo3-savequit.md)).

## 4. Implementation order

1. **One task:** build an isolated compiled nonce writer/reader probe with hashes, cold-restart acceptance and safe dvar diagnostics; stop expansion if storage fails ([API experiments](plutonium-gsc-api.md)).
2. Validate Android package/shim, capacity and physical crash behavior; decide whether a precise native blocker exists ([Android](android-port.md), [contract](save-format-v1.md)).
3. Port codec/storage and lifecycle from the offline reference; preserve schema-driven validation, and wire the persistence barrier first — drain, flush acknowledgement, chunks durable before the head, fail closed ([contract](save-format-v1.md#unverified)). Without it, publishing `_gen` last is only a logical order.
4. Prove synchronous capture and round-N gate; implement generic restore, then map adapters on both targets ([resume sequence](resume-sequence.md), [stock maps](stock-maps.md)).
5. Integrate LUI Saved Games, launch intents and direct voluntary quit; accept on Android with cold restart, death/revive and custom-map cases ([frontend](frontend-menu.md), [SPEC](../docs/SPEC-v1.md)).
