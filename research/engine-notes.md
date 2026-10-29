# T6 Zombies engine notes

All addresses below are linked virtual addresses unless explicitly identified as
file offsets. Static analysis does not establish that a path executed at runtime.

## Round lifecycle and consistent save point

### Evidence boundary

The round driver is not a named native function in either executable. It is GSC
bytecode loaded from the Zombies fastfiles. The symbolized Android guest ELF is
therefore useful for proving native builtins and their effects, but it does not
by itself contain the body of `maps/mp/zombies/_zm.gsc`. Searches of both
executables found `setroundsplayed`, but did not find the NUL-terminated script
identifiers `start_of_round`, `end_of_round`, `between_round_over`,
`zombie_between_round_time`, `round_number`, or `zombie_total`. This is a bounded
negative search over the two executable files, not over the fastfiles.

Artifacts:

- Android/Wii U guest: `/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf`,
  SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
- PC/Plutonium: `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe`,
  SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3`.

REA opened the guest ELF as `arm64`, but two focused Ghidra requests exceeded
the client 300-second tool deadline before returning Evidence. Consequently,
this section has no REA Evidence ID; the native claims below are tied to the
ELF symbol table and instruction/file offsets instead.

### Native round counter builtin is not a round-forcing primitive

The guest ELF exports `GScr_SetRoundsPlayed()` at `0x0079dd60`, size `0x30`
(`nm -S -C`; ELF symbol `_Z20GScr_SetRoundsPlayedv`). Its relevant instructions are:

```text
0x0079dd68  mov w1, #0
0x0079dd6c  mov w0, #0
0x0079dd70  bl  0x009224c8 <Scr_GetInt(int, unsigned int)>
0x0079dd74  mov w1, w0
0x0079dd78  adrp x0, 0x01905000
0x0079dd7c  ldr w0, [x0, #0xe58]
0x0079dd80  str w1, [x0, #0x2f90]
0x0079dd8c  ret
```

Relocation `0x01905e58` resolves the loaded pointer to the native `level`
global at `0x02f9da00`; the store is therefore `level + 0x2f90`. There is no
call to the spawner, script VM notification, or round-transition function.
Observation: the builtin copies its integer argument to one native level field.
The observed store does not establish how this field relates to the HUD or
the script round counter. No round-transition operation appears in this body.

The exact builtin name `setroundsplayed` occurs in the PC PE at file offset
`0x007e85c4` and in the guest ELF at file offsets `0x0129e284`, `0x0171dee5`,
`0x018fb0d5`, and `0x019071ff`. This confirms name-level parity only. The
stripped PC handler address and its field offset remain unverified.

No dedicated round-forcing dvar or native function was identified. In
particular, `GScr_EnableZombies()` (`0x0077fefc`, size `0x18`) and
`GScr_DisableZombies()` (`0x0077f680`, size `0x14`) exist, but their names and
sizes alone do not establish a clean round transition and they are not treated
as such here.

### Runtime-observed script gates

Existing read-only Plutonium artifacts provide two runtime observations.
Artifact hashes and matched log lines rechecked for iteration 2 are retained in
[round-hook-attribution.md](round-hook-attribution.md).

1. `scripts/zm/zzz_zm_moonsplash.gsc::moonsplash_watch` saves
   `level.round_think_func` in `level.moonsplash_orig` and replaces it with
   `::moonsplash_round_think` (lines 15-19). The wrapper polls
   `level.flag["initial_blackscreen_passed"]` until true or until its local
   30-second timeout, prints its message, then conditionally calls the saved
   callback (lines 29-48). `storage/t6/mods/dlc5/console_zm.log:4298,4523`
   records installation and `MOONSPLASH >> blackscreen passed at 8.05001s -
   releasing moon's round driver`. This establishes entry into the wrapper and
   arrival at its print statement on the tested Moon usermap. It does not
   establish the first-spawn ordering or the body of the saved callback.
   Separately, `scripts/zm/zzz_protoround.gsc::init:10-11` assigns
   `level.initial_round_wait_func = ::proto_initial_round_wait`, with its
   installation logged at `console_zm.log:4265`. That function prints
   `PROTOROUND >> blackscreen passed` (lines 14-27), which is absent from this
   log. Installation is observed; execution and usefulness as a pre-spawn
   barrier remain unverified. Script paths above are relative to
   `storage/t6/usermaps/zm_moon/`.
2. The same test set observes `level._round_start_func` and replaces it with a
   no-op. The console reports `ROUNDFIX >> map-side round driver no-opped
   (gametype driver remains)`. Evidence:
   `storage/t6/usermaps/zm_moon/scripts/zm/zzz_zm_roundfix.gsc:18-25` and
   `storage/t6/mods/dlc5/console_zm.log:4313`. This field belongs to the
   map-side driver of these BO1-remaster usermaps; it is not evidence that stock
   BO2 maps expose the same field.

A rotated runtime log records `ROUNDWATCH >> round 0 -> 1 enemies=0 actors=0`
at `storage/t6/mods/dlc5/console_zm.log.007:4288`. This proves that the probe can
observe `level.round_number` and that the initial 0-to-1 transition was seen
with no live enemy/actor at the sampling instant. It does not establish the
ordering of later round-end cleanup, counter increment, inter-round wait, and
the next spawn.

### Save boundary and resume decision

The exact consistent save instant, the stock GSC hook at that instant, and
re-entry at the start of round N remain unresolved. The native store and the
Moon wrapper observation above do not establish last-death/cleanup/counter/wait/
spawn ordering. No clean round-forcing dvar or function has been verified, and
PC parity is limited to the builtin-name occurrence cited above.

## Unverified

- **Save hook hypothesis:** `level` notification `end_of_round` is a candidate
  to investigate, not a verified core notification or preferred save hook.
  Whether last-zombie death precedes pending cleanup is also unverified here.
  Experiments 1 and 2 must establish emitter, ordering and state stability.
- **Counter hypothesis:** `setroundsplayed(N)` might affect the visible counter;
  its relation to the HUD and `level.round_number` requires caller/reader xrefs
  and a controlled observation. Only the native store is established.
- **Resume hypothesis:** assigning a script round before health/count/delay
  calculation and releasing a pre-spawn barrier is a candidate strategy, not a
  necessary or sufficient sequence established by these artifacts.
  `initial_round_wait_func` execution, pre-spawn semantics and suitability for
  round N are unverified. Experiment 3 must first prove callback entry and
  ordering, then test the candidate sequence.

The next three concrete experiments (not executed in this revision) are:

1. **Extract and decompile the actual T6 round driver.** Decompress
   `zone/all/common_zm.ff` and the relevant `patch_zm.ff`, recover
   `maps/mp/zombies/_zm.gsc`, and cite the bytecode offsets for the writes to
   `level.round_number`, `level.zombie_total`,
   `level.zombie_total_subtract`, the `end_of_round`/`start_of_round`
   notifications, the inter-round wait, and the call that launches spawning.
   The local `atian-cod-tools` T6 decompressor is incomplete and cannot perform
   this experiment as-is.
2. **Run a bounded stock-map instrumentation test.** Add a temporary read-only
   observer mod which logs, on `start_of_round`, `end_of_round`, and every
   `level.round_number` change: `gettime()`, the round, `level.zombie_total`,
   `level.zombie_total_subtract`, `getaiarray(level.zombie_team).size`, and
   `getentarray("actor", "classname").size`. Complete two rounds on one stock
   BO2 map and retain `console_zm.log`. This distinguishes last-zombie death,
   cleanup, counter increment, wait, and first next-round spawn.
3. **Test resume injection before first spawn.** On a disposable stock-map run,
   first instrument callback entry/exit and first spawn to determine whether
   `level.initial_round_wait_func` executes before spawning. Only if that is
   established, set the candidate script round value
   to N, call `setroundsplayed(N)`, release the gate, and log the first spawned
   zombie's health plus `level.zombie_total`. Compare those values with a
   naturally reached round N. Equality is the acceptance criterion; a counter
   that only changes the HUD is a rejection.

