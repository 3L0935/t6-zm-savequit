# Resume injection point: the stock seam before the round spawner

2026-11-14, task `t_8565ac16`. Offline analysis of the **PC x86** scripts, plus
the Android runtime observation already on file. No game launch, no device, no
install or profile write in this task. This file owns the *injection point*
claim; it does not own the round lifecycle (`resume-sequence.md`) nor the
candidate ranking (`zombie-spawn-hold.md`), and it does not re-litigate them.

Supersedes the open item 2 of `notes/STATUS.md` ("Prove the resume injection
point: before the spawner, not on `start_of_round`").

## 0. Verdict

**`level.initial_round_wait_func` is the only stock point that runs before the
round spawner and that a mod can occupy.** It is a *synchronous* call inside
`round_think()` at `_zm.gsc:3400-3401`; the spawner is a *thread* created
sixteen statements later, at `_zm.gsc:3459`, and `start_of_round` is notified
right after it (`:3460`). A hook on the notification is therefore too late by
construction, and the two candidates named on the card are dead ends:

| Candidate on the card | What it really is | Why it cannot hold the spawner |
|---|---|---|
| the `wait` at `_zm.gsc:933` | `flag_wait( "start_zombie_round_logic" )` in `init_player_levelvars()`, threaded from `:900` | waits for the *startup* flag, not for the spawner; the round driver never waits on it |
| the gate at `_zm.gsc:1130` | `flag_init( "start_zombie_round_logic" )` in `init_flags()` (declaration, value 0) | declaration only; six waiters in the tree, none in `round_think` / `round_start` / `round_spawning` |

The proof is executable: `tools/check_resume_seam.py` re-checks seven
invariants on an extracted `patch_zm` tree and refuses to run on any tree other
than the pinned one. Evidence: [evidence/resume-injection/seam.txt](evidence/resume-injection/seam.txt).

## 1. Artifact identity

Re-extracted for this task from the game's own fastfile on this host
(`tools/gsc_sources.py`, Unlinker v0.34.0 + gsc-tool 1.6.2.364). Every digest
below matches the table in `resume-sequence.md` §Evidence, so the line numbers
here are the same artifact and not a different dump.

| Artifact | SHA-256 |
|---|---|
| `patch_zm.ff` (input) | `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47` |
| `source/…/zombies/_zm.gsc` (5,425 lines) | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `assembly/…/zombies/_zm.gscasm` (19,049 lines) | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |
| `raw/…/zombies/_zm.gsc` (extracted bytecode) | `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |

199 scripts extracted, 0 errors (`artifacts/gsc-sources/manifest.json`).

## 2. The exact ordering, in source and in opcodes

`round_start()` (`_zm.gsc:3219-3266`) is the driver entry: optional prestart
callback or a 2 s wait (`:3225-3235`), health reset to the base value (`:3237`),
`begin_spawning` (`:3249`), default pointers if absent (`:3251-3263`), then
`level thread [[ level.round_think_func ]]()` (`:3265`).

Inside `round_think( restart )` (`:3388`):

```text
3396    level endon( "end_round_think" );
3398    if ( !( isdefined( restart ) && restart ) )
3400        if ( isdefined( level.initial_round_wait_func ) )
3401            [[ level.initial_round_wait_func ]]();      <- the seam, synchronous
...
3424    for (;;)                                            <- the per-round loop
3454        level.round_start_time = gettime();
3456        while ( level.zombie_spawn_locations.size <= 0 ) wait 0.1;
3459        level thread [[ level.round_spawn_func ]]();    <- the spawner
3460        level notify( "start_of_round" );                <- observation only
```

The disassembly says the same thing at the same sites:

```text
11968   OP_EvalFieldVariable initial_round_wait_func
11969   OP_ScriptFunctionCallPointer 0                      <- called, not threaded
...
12160   OP_EvalFieldVariable round_spawn_func
12161   OP_ScriptMethodThreadCallPointer 0                  <- threaded
12164   OP_GetString "start_of_round"
12166   OP_Notify
```

Corpus-wide, on the whole extracted `patch_zm` tree (199 scripts):

- one and only one reader of the field — `_zm.gsc:3400-3401`;
- **no stock assignment** to it: the seam is free for a mod or a map script;
- one and only one spawner thread — `_zm.gsc:3459`;
- one and only one `start_of_round` notification — `_zm.gsc:3460`.

That last pair is what makes the claim structural rather than anecdotal: no
other code path in the tree reaches the round spawner, so "before the spawner"
and "before line 3459 in this thread" are the same statement.

## 3. What the seam does and does not control

Semantics, all from the same file:

- **Once per driver invocation, not once per round.** The call sits above the
  `for (;;)` loop, so it runs on the first round only. Rounds 2..N reach `:3459`
  without it. A resume therefore restores *at load*, not between rounds — which
  is what v1 needs, and why the inter-round save uses the other seam
  (`between_round_over`, `:3527-3528`).
- **Skipped when `restart` is truthy.** The only caller that passes 1 is
  `_zm_game_module.gsc:248`, in `wait_for_team_death_and_round_end()` — the
  two-team Grief reset. Solo never takes it; a restore must not rely on the
  gate in a level that came through it.
- **It runs after the driver's own health reset.** `round_start` sets
  `level.zombie_health` to the base value at `:3237`, before the callback. A
  write of a saved health value there would be pointless anyway: `round_spawning`
  calls `ai_calculate_health( level.round_number )` at `:2919`, which recomputes
  and overwrites it (`:3566-3586`).
- **What survives the callback.** The spawner derives health (`:2919`) and the
  spawn budget (`:2926-2948`) from `level.round_number`, and reads
  `level.zombie_move_speed` and `level.zombie_vars["zombie_spawn_delay"]` as
  fields set once in `init_levelvars` (`:896-925`, `:908-925`). So a restore
  writes the round number plus the saved speed and delay, and lets the spawner
  compute health and budget — exactly the split the Android run measured
  (`health 1045` after `round_number = 10`, but `speed 1 / delay 2` when the
  scalars were not restored).
- **The player exists.** The gate is entered from `round_think`, after
  `post_all_players_connected` and after `onallplayersready`; `_savequit_main`
  reads `player.origin` there, and the Android probe entered at t=2050 ms with a
  live player.
- **Holding it holds the intro blackscreen too.** The stock map callback this
  seam chains is often a blackscreen wait, which is why the mod asks its
  question *before* calling the map's callback (`_savequit_main.gsc:116-118`).

## 4. The mod occupies it correctly (offline)

`_savequit_main::arm()` chains and never replaces
(`mod/_savequit_main.gsc:64-65`), `sq_map_start_hold()` calls the map's own
callback first and then `integration::map_start()` (`:116-118`), and
`sq_gate_rechain()` keeps the gate on top when a loose script assigns the field
after our `init()` (DLC5 `zzz_protoround` on nine maps, `:190-209`).

Verified in this task:

- `tools/check_resume_seam.py` → every invariant PASS on the pinned tree
  (I1..I7, see the evidence file);
- `tools/lib/gate_rechain_tests.py` + `tools/lib/provider_tests.py` → 60 tests
  green (real `arm()`, `sq_gate_rechain()`, `sq_map_start_hold()`, real
  provider/HUD/store, mocked map callbacks);
- `tools/build_mod.sh --compile-gsc` → `mod.ff` + `mod.iwd`, exit 0.

The full `tools/test_roundtrip` cannot run as-is on this host: the offline
fixtures for the craftables/prison/world ops read extracted stock trees under
`artifacts/` that are gitignored and absent here. Those modules failed with
`ENOENT` before touching this task's claim; the count is in
`tools/lib/gsc_testkit.py::stock_oracle_missing`, which skips only the two
`STOCK_ORACLE_OPS`. Re-extracting those trees is a separate job, not evidence
against the seam.

## 5. What is proven, and what is not

Proven:

1. **Statics (PC x86, bytecode + source):** the seam is a synchronous call
   inside the only driver thread that reaches the only round spawner, and it
   precedes that spawner and the `start_of_round` notification.
2. **Runtime (Android aarch64, Town, 2026-10-29):** a custom callback on that
   field is entered at t=2050 ms, held to t=27450 ms with **0 axis actors**, and
   the first `start_of_round` arrives at t=35700 ms, after release
   (`round-gate-android.md`, `evidence/android-gate/markers.log`). That run used
   a bare probe script, not this mod.
3. **Offline:** the mod's chaining, re-chaining and restore-call order, and its
   compilation.

Not proven (and not claimed):

- the **mod's** gate — panel, then map callback, then restore — observed at
  runtime on PC or on the port; nothing has logged `sq_map_start_hold` entry
  against a first-actor sample yet;
- the **order between our `init()` and a later loose script's assignment** with
  the real loader and the real mod (the re-chain is modelled, not observed);
- that a restore of the saved scalars inside the gate reproduces a naturally
  progressed round (`round-gate-android.md` §Unverified 2);
- Android/PC parity of any of the above.

## 6. Next three experiments, in order

1. **PC solo, 15 minutes, one map.** Install the built mod, launch TranZit solo
   with a save, and log at gate entry, gate exit, first `start_of_round`, and
   `getaiarray( "axis" ).size` at each. Success: the gate line precedes the
   first actor sample, no actor exists before release, exactly one
   `start_of_round`, and the restored round appears in the tally.
2. **Same on the port (Town), with the shipped build.** Same markers through
   `logprint` into `mods/<mod>/games_mp.log`, plus the 60 s panel-open check
   already specified in `zombie-spawn-hold.md` §5.1. Success: identical
   ordering, no zombie and no damage while the panel is open.
3. **A DLC5 map with `zzz_protoround`.** Success: `sq_gate|rechained|1` appears
   before the gate line, the panel still opens before round 1, and protoround's
   waiter runs inside the gate (its blackscreen wait does not swallow ours).

If experiment 1 fails, the failure is in the loader/init ordering, not in the
seam: the seam itself is settled by §2 and cannot move.

## How to re-run

```sh
# 1. extract once (needs the game data read-only; output is gitignored)
OAT_UNLINKER=$HOME/.local/share/t6-savequit/tools/oat/Unlinker \
GSC_TOOL=$HOME/.local/share/t6-savequit/tools/gsc/gsc-tool \
  tools/gsc_sources.py /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/patch_zm.ff

# 2. check the invariants (exit 0 pass, 1 fail, 77 tree absent/other digest)
tools/check_resume_seam.py --report

# 3. regenerate the committed evidence
tools/collect_resume_seam_evidence.sh > research/evidence/resume-injection/seam.txt
```

Host note: neither Unlinker nor gsc-tool was installed on this machine when the
task started. Both were installed to the paths `research/tooling.md` documents
(`$HOME/.local/share/t6-savequit/tools/{oat,gsc}`) from the 0.34.0 / 1.6.2.364
release archives whose SHA-256 that file records, and the reported versions
match. Without them the extraction — and therefore any re-verification of a
stock GSC claim — is impossible.
