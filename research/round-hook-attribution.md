# Round hook attribution verification (iteration 2)

Read-only source/log comparison on 2026-10-29. No game run was performed.

Source root: `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/storage/t6`.

## Artifact identity

- `usermaps/zm_moon/scripts/zm/zzz_protoround.gsc`: SHA-256 `e668ba53216c17f490bf4d2838f6935edd1fd11dac81ac7ecc30803fcb502632`.
- `usermaps/zm_moon/scripts/zm/zzz_zm_moonsplash.gsc`: SHA-256 `77d2661a9462e8f474e8ce64ee462661ef01935e06d92034b537f14908063366`.
- `mods/dlc5/console_zm.log`: SHA-256 `83e519ddf7f9e987a3799b73f21fc77bed7c7a03b92be94bd085b428403bc5ef`.

## Matched log lines

```text
4265: PROTOROUND >> initial_round_wait_func installed
4298: MOONSPLASH >> moon round driver wrapped at 0s - round 1 now waits for the blackscreen
4523: MOONSPLASH >> blackscreen passed at 8.05001s - releasing moon's round driver
```

Exact substring `PROTOROUND >> blackscreen passed`: 0 occurrences in this log.
This bounded absence does not prove the callback never runs in another session.

## Tool limitation

Historical limitation of the source iteration, not a probe of the current
mission: no REA MCP tools were advertised in that revision. `rea doctor --client codex
--json` reported that mission registration missing (`config_drift`).
No configuration was changed and no new REA Evidence was produced. Existing
native instruction findings are retained; this revision verifies script/log
attribution only.

## Unverified

These are PC/Plutonium Moon usermap observations, not Android runtime evidence.
MOONSPLASH wraps `level.round_think_func`; PROTOROUND installs a different
callback, `level.initial_round_wait_func`. The matched messages establish
MOONSPLASH wrapper entry and its print, not PROTOROUND callback execution,
first-spawn ordering, a save hook or round-N re-entry. Android/PC behavioral
parity remains unconfirmed. For the stock PC driver and its remaining runtime
experiments, [resume-sequence.md](resume-sequence.md) is authoritative.

## Additional usermap observations (ported from commits 3c1d6c9 / 4ab42db)

Folded from the superseded `round lifecycle` documentation rather than kept in a
second engine-notes file.

- `usermaps/zm_moon/scripts/zm/zzz_zm_roundfix.gsc:18-25` replaces
  `level._round_start_func` with a no-op; `console_zm.log:4313` records
  `ROUNDFIX >> map-side round driver no-opped (gametype driver remains)`.
  That field belongs to the map-side driver of these BO1-remaster usermaps and
  is not evidence that stock BO2 maps expose it.
- A rotated runtime log records `ROUNDWATCH >> round 0 -> 1 enemies=0 actors=0`
  at `console_zm.log.007:4288`: the probe can observe `level.round_number`, and
  the initial 0-to-1 transition was seen with no live enemy or actor at the
  sampling instant. It does not establish the ordering of later round-end
  cleanup, counter increment, inter-round wait and next spawn.

Neither observation extends the claims above: no stock save hook, no round-N
re-entry, no Android parity.
