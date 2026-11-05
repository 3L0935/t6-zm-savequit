# Nuketown delivery reconciliation: conditional design (2026-11-04)

> **v6 refusal superseded for the player-only route (2026-11-05).** The
> "Keep the existing `v6-map-unsupported` refusal" decision below still applies
> to a machine-restoring adapter, but the whole-map refusal is gone with the
> static registry: the shipped player-only `_savequit_nuketown` adapter accepts
> the measured tuple, and the four machines and Pack-a-Punch remain named
> omissions (`nuketown-machines`), not a resume refusal.

> **Status update 2026-11-04 (later the same day).** The user scoped a first,
> player-only Nuketown step: `mod/_savequit_nuketown.gsc` now ships that adapter
> and the measured launch tuple is accepted. It replays the player and the round
> only; the four perk machines and the Pack-a-Punch are still **not** restored and a
> resume names that gap (`nuketown-machines`). The "no production adapter"
> decision below applied to a machine-restoring adapter and remains true for it:
> this document still owns the queue/interception experiment and its Android
> protocol. A later machine-restoring adapter must not treat the player-only
> adapter as evidence that delivery interception works.

## Decision

Keep the existing `v6-map-unsupported` refusal. No production adapter is
justified by these experiments. The stock source below is the decompiled **PC
x86** patch; Android runtime equivalence is not established. This report owns
the design experiment; `RECON.md` indexes the finding.

## Experiment 1: thread interception

`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked.gsc:126,169`
calls `init_nuked_perks` separately, then starts `perks_from_the_sky` directly as
a level thread. In `zm_nuked_perks.gsc:327-385`, that same delivery function
initializes machine positions and disables triggers before waiting; it contains
no `endon` registration. Sending a new notification cannot be assumed to stop
it, and killing it after it has entered `bring_perk` risks leaving the vehicle,
flag, FX, or linked machine in flight (`:159-252,308-325`).

The documented PC `replaceFunc` redirects calls when installed before the first
call; the Android extension table registers `replacefunc`, but registration is
not proof of equivalent semantics or installation timing. See
`research/plutonium-gsc-api.md`, “What Plutonium documents adding”, and
`research/evidence/guest-pluto-builtins.json`. The candidate replaces the whole
`perks_from_the_sky` call before it starts, reproduces its initialization and
`turn_perks_on` launch, then owns the remaining delivery schedule. It does not
kill an already running thread. The separate map initialization and vehicle
are represented as retained prerequisites, not replaced.

Experiment 1 executes this candidate as a **discrete lifecycle model** in
`tools/probe/nuketown_queue.gsc`, dispatched by `tools/lib/gsc_offline.js` and
asserted in `tools/lib/nuketown_queue_tests.py`. The model explicitly chooses
one owner at dispatch, records initialization and activation of `turn_perks_on`,
and preserves the vehicle marker. Its unsafe control actually executes both
replacement and stock delivery paths: machine 1 receives two landing events,
one from each owner. With interception the stock path is not dispatched and the
model records one owner. This establishes the model's invariant conditional on
pre-call interception, not VM behavior: the offline translator does not emulate
threads, waits, function replacement, or device scheduling.

## Experiment 2: conditional queue and landing model

The same GSC model partitions five machine/trigger pairs by saved state, replays
landed machines and removes each subsequent delivery from the remaining queue.
For all 32 landed subsets the test verifies five total landing events, no second
landing, preserved trigger association, and exhaustion. It records symbolic
markers for the vehicle path, offset, trigger, blocker (hidden for revive,
deleted otherwise), machine/level notifications, landing FX and revive state.
These markers model effects described by stock `bring_perk` (:159-252); they do
not execute those operations or establish their ordering, geometry, or gameplay
behavior. The offline result is therefore insufficient to implement a safe
production adapter. In particular, replaying a landed machine through stock
`bring_perk` would animate the arrival and apply its positional offset; preserving
an already offset saved position and its linked trigger/blocker needs an exact,
verified reconstruction. Initialization and `turn_perks_on` ordering relative
to the resume gate also remain unproved. The existing named refusal stays in
place and schema v6 is unchanged.

## Experiment 3: proposed Android protocol, not executed

Only after an instrumented candidate exists and is installed by the device
operator in an isolated test profile, record the build digest, device log and
save slot. With the candidate's structured event log capture machine identity,
original position and angles, trigger and blocker identity, landing count, and
each queue removal. Verify no unresolved builtin or failed script load first.

1. Start solo Nuketown repeatedly until two different revive locations are
   observed. Record all five actual machine locations and trigger/blocker
   associations before saving at an inter-round boundary; record each machine's
   landed state. Include one run where additional machines have landed.
2. Save, quit, restart the same launch identity and choose RESUME. Compare all
   five identity/location/landed tuples and usable trigger behavior with the
   recorded state, particularly the randomized revive location. Retain logs and
   screenshots for both location variants. A mismatch, missing machine or
   refusal is a failed run, not an accepted approximation.
3. Continue beyond all remaining delivery windows, logging every landing and
   queue removal. Each previously landed machine must receive zero subsequent
   landings; each remaining machine must land exactly once and have a working
   associated trigger. Observe the PaP and revive-specific notifications and
   interactions. Compare the final event counts with the pre-resume record.
   Also run NEW GAME to check normal stock scheduling. Stop and preserve logs on
   double delivery or incomplete interaction.

## Unverified

1. On PC and Android, test a minimal pre-map `replacefunc` probe against this
   exact stock call, recording ordering, original function resolution and
   whether initialization continues. Do not infer success from registration.
2. Verify the real initialization and `turn_perks_on` ordering against the
   resume gate, and determine exact location/trigger/blocker relocation and
   offset handling without a duplicate stock arrival.
3. Perform the Android protocol above, including repeated randomized revive
   locations and all remaining delivery windows, before acceptance.
