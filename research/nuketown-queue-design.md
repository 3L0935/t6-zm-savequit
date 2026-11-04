# Nuketown delivery reconciliation: conditional design (2026-11-04)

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
`research/evidence/guest-pluto-builtins.json`. A prospective replacement of
`perks_from_the_sky` would have to reproduce its initialization and its
separate `turn_perks_on` thread, not merely replace the later queue loop.
No supported interception that preserves those effects has been demonstrated.

`tools/lib/gsc_offline.js` translates `thread` to a synchronous call and treats
`endon` as a mock; it explicitly does not emulate scheduling. Thus it cannot
prove interception or notification ordering. The counterexample in
`tools/lib/nuketown_queue_tests.py` shows a duplicate is possible if the old
queue remains live. It is a model of that precondition, not a T6 VM trace.

## Experiment 2: conditional queue prototype

`tools/probe/nuketown_queue.gsc` is executed by the offline GSC translator.
It partitions synthetic machine/trigger pairs by landed state and removes each
selected remaining pair. The tests enumerate all 32 landed subsets, verify pair
identity, exhaustion, invalid indices, and at-most-once delivery **within the
replacement queue**. The prototype assumes a unique complete input and exclusive
ownership; it does not preflight real entities or replace the stock thread.

Stock `bring_perk` also hides or deletes the blocker, offsets `original_pos`,
enables the trigger, sends machine and level notifications, manages effects,
and sets revive-specific state (`zm_nuked_perks.gsc:159-252`). Those effects
are not executed or simulated by this queue prototype. In particular, a model
which marks a machine landed does not establish playable stock interactions.
Reconstructing these side effects and proving their timing remains open.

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
2. In an isolated candidate, model and verify all initialization, landing
   effects, location/trigger/blocker relocation, and interception before any
   stock delivery. Extend the offline oracle with explicit fault cases; do not
   claim it models VM scheduling.
3. Perform the Android protocol above, including repeated randomized revive
   locations and all remaining delivery windows, before acceptance.
