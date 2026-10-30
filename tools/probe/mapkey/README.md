# Map-key probe

Answers one question before trusting `map_key()`: at custom-init time, does
`getdvar( "mapname" )` return the map asset name, and is `level.script` already
filled in?

## PC (Plutonium)

1. Close the game. Copy this folder as a mod named `mapkey` so the config path is
   `players/mods/mapkey/plutonium_zm.cfg` (same layout as
   `tools/probe/phase.sh`).
2. Launch any Zombies map, read `players/mods/mapkey/plutonium_zm.cfg`.
3. Expect `t6sq_mk_name` to hold the asset name (`zm_transit`, `zm_prison`, …),
   `t6sq_mk_script` the same value (or `UNDEFINED`), and `t6sq_mk_ready "yes"`.

## Port (T6Requiem)

`cmdexec` is unreliable there and a dvar only persists when the installer already
declared it with the archive bit. Declare `t6sq_mk_name`, `t6sq_mk_script`,
`t6sq_mk_ready` in `players/config_zm.cfg`, compile the script with
`gsc-tool -m comp -g t6 -s pc`, drop the bytecode in `scripts/zm/`, and replace
`sq_write` with `setdvar( key, value )` (no console, no explicit flush).

## Reading the result

- `t6sq_mk_name` = `MISSING` → `map_key()` must rely on `level.script`, or the
  level stays inert; a non-empty value proves the dvar read works at custom init.
- `t6sq_mk_script` = `UNDEFINED` → the `level.script` fallback is not available
  that early; `mapname` is the only source.
- Both `MISSING`/`UNDEFINED` → the map key is unavailable at init on that target
  and the seam contract must move earlier or read the name from an adapter.

This probe was **not run** for task `36ccef6d`; it is a supporting map-key check for
`research/integration-seams.md` §10.
