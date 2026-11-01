# TranZit power replay

Owner: forge, task 7cc5717f. 2026-11-01. This supersedes the power fallback
in `restore-replay.md`; other craftables retain their existing unsupported report.

## Source evidence (PC x86, static)

Owned game bytecode, locally decompiled with gsc-tool; no game source is shipped.
Paths below are relative to `artifacts/transit-power-source/source/zm_transit_patch/maps/mp/`:

- `zm_transit_buildables.gsc:43–54,210–213,271–296`: three powerswitch pieces,
  stock workbench registration and per-piece placement callback showing its model.
- `zm_transit_power.gsc:30–104`: waits for `powerswitch_built`, then receives
  `trigger` on `powerswitch_buildable_trigger_power`. On and off each rotate
  the lever and run the stock event before changing `power_on`.
- `zm_transit_power.gsc:382–424`: `powerevent` uses 30 seconds in each direction.

Common source root:
`/home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/`:

- `_zm_buildables.gsc:1250–1307,1345–1425`: stub owns `buildablezone`, which
  owns the generated piece instances and the back-reference to the stub.
- `_zm_buildables.gsc:789–836`: `player_take_piece` calls pickup, removes the
  world pickup, installs the carried piece and clientfield; destroy clears it.
- `_zm_buildables.gsc:1937–1991,2555–2565`: normal build calls the stub's
  placement callback before `player_build`.
- `_zm_buildables.gsc:1535–1589,1617–1630`: `player_build` handles piece
  completion/destruction, model parts, stats, final callback and sounds;
  `player_finish_buildable` sets both built markers and emits `powerswitch_built`.
- `_zm_utility.gsc:2840–2844`: `wait_for_buildable` waits for that notification.

SHA-256 of raw bytecode (same relative map paths below `raw/`):

| Script | SHA-256 |
|---|---|
| zm_transit_power.gsc | d02edf7b08137ebbf04f47e1ac7484731d739dad8bc5353a796f623d17c85bb4 |
| zm_transit_buildables.gsc | 059a8675d88073239293f593f390c3fca8941c44b9c657ad7b3cec176064b58e |
| _zm_buildables.gsc | d6aac0b96a0c9b6d90ac09dc3b4a05fcec7cfc3ae5d29e8b30cb0c445c6f78c3 |

## Implementation

Only the TranZit adapter interprets `transit.switch/1`. The opaque envelope and
schema are unchanged. Preflight waits at most five seconds for stock buildable
registration, checks the three generated pieces, model entities, free carried
slot and switch trigger. For a fresh world it also waits for the stock
hand-to-lever link, using `islinkedto`. Missing prerequisites refuse before
restore mutation.

### Listener ordering correction (iteration 2)

The stub alone did not prove listener readiness. In the PC x86 body
`zm_transit_power.gsc:30-38`, `elecswitchbuildable` performs `hand linkto(lever)`,
three synchronous hide calls, then `wait_for_buildable`; that helper immediately
executes `level waittill` (`_zm_utility.gsc:2840-2844`). There is no script wait
or thread dispatch between link and waittill. Thus observing this stock link
from the restore thread establishes that the switch thread reached its build
wait, rather than inferring readiness from independently registered buildables.
The adapter does not create this link. The stock map source above contains its
creation site. `islinkedto` is exported in `evidence/pc-builtins.tsv:1101`
(PC method 0x848df0) and `evidence/guest-server-builtins.tsv:1101`
(guest `ScrCmd_IsLinkedTo`, 0x4e4a5c). Guest stock ordering still needs runtime
acceptance; method availability alone does not establish map-script parity.

The bounded preflight now waits for this milestone before any restore mutation.
A missing/late-beyond-budget listener refuses without pickups, player replay,
or construction. The post-craft yield remains only for entry into the trigger
wait; it is not used to recover a lost build notification.
An unbuilt save against an already built world refuses instead of pretending to
unbuild it. Unknown models/versions keep their existing opaque skip behavior.

After the reversible player replay has been verified, the transaction marks
itself irreversible. `_savequit_transit_power.gsc` then takes each unbuilt piece
through `player_take_piece`, `onuseplantobjectuts`, `player_build`, in stock
order. It reads back built/off, yields 0.1 seconds for the stock switch waiter,
and only sends a trigger if the saved on/off intention still differs. Thus a
fresh `built_off` never activates power. A live on world with saved `built_off`
uses the stock off interaction. Transition readback waits up to 40 seconds and
requires `power_event_in_progress` to be clear. A craft/readback failure uses
the existing terminal exit, held round gate and no-retry behavior. Power
finishes before door/debris and generic craftable replay; powerswitch remains
power-owned. No direct assignments to stock power or construction flags exist.

## Offline evidence

`tools/lib/gsc_restore_tests.py` executes the actual adapter GSC through the
source translator. Engine calls are explicit synthetic shims in
`tools/lib/gsc_offline.js`, not a VM or reproduction of the full stock scripts.
The shim records take/callback/build separately, consumes all three pieces,
models independent listener registration, lost build notifications,
and a 30.3-second transition, and supports craft/switch
failure injection. Tests check virgin-world built_off and built_on, off
publication and second virgin-world resume, live-on to off, conforming states,
missing primitives and terminal failures. Ordering is checked before world replay. Iteration 2 adds a listener arriving
at 1.5 seconds, both off/on replays, a listener beyond the five-second budget
with zero mutation, and manual trigger use after the restored off snapshot is
published. The manual-use check asserts that the switch can actually turn on,
not merely that construction flags read back correctly.

`evidence/transit-power-replay/before-after.json` records the same built_on
transaction with the original adapter from baseline HEAD (6152dc9) and the new
adapter. Baseline: map_start=0, `save with power on: not replayable`, no craft
calls. Revised: map_start=1, three take/callback/build sequences, one switch
trigger, live power on, successful publication. This is a source-level regression
trace, not an in-game log.

Iteration 2 trace: `evidence/transit-power-replay/listener-order.json` records
late-ready off/on success, manual-on after off publication, and an absent
listener refusing before mutation. Red/green verification: removing only the
new preflight milestone makes the two new tests fail; restored fix passes all
155 tests. GSC compilation and packaging checks also pass.

Reproduce: `timeout 600 tools/test_roundtrip`,
`timeout 600 tools/build_mod.sh --compile-gsc`,
`timeout 600 tools/test_build_mod.sh`.

## Unverified

1. PC runtime with elo: naturally build the switch without activating it,
   finish a round, save/quit, restart and resume. Check all three installed
   models, absent pickup pieces, off hint/flag and that manual on still works.
2. PC runtime with elo: save built_on after a played round, resume fresh;
   capture craft → lever rotation → 30-second event → world replay → round
   release. Test an injected missing prerequisite and a transition timeout.
3. Android acceptance: repeat off and on cases on T6Requiem with a played round,
   process restart and lifecycle checks. Export availability and stock scheduling
   parity are not proven by PC bytecode compilation or offline shims.

No runtime launch, game/profile writes, installation or dependency changes were
performed. Other craftable reconstruction and secret quest history remain open;
the three-state payload records present switch state, not the full quest.
