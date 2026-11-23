# Fusion and builtin shadowing: why the choice rows were empty

Owner: session 2026-11-23 (device on T6Requiem Beta 2.4, versionCode 28).
Target: Android port, guest `t6zm_guest.elf` sha256 `41254eea…` (2.4).

## Symptom (elo, device)

The map-start choice panel opens (backdrop, title, LOADOUT column on the
right) but the three buttons on the left (RESUME / NEW GAME REPLACE / NEW GAME
NO SAVING) never render, with saves present in `config_zm.cfg`.

## Evidence

`artifacts/device-2026-11-23/t6requiem_log.txt` (pulled 2026-11-23, gitignored),
TranZit session at t=39.2 s, the exact moment the panel draws:

```
WARNING: server script error in sq_interface::draw +313: type int is not a vector
WARNING: server script error in sq_interface::bounded +43: size cannot be applied to undefined
...  (bounded +44/+45/+60/+73/+74/+93, once per row)
WARNING: server script error in sq_interface::text_elem +15: cannot cast undefined to string
```

The device copy of `sq_interface.gsc` (sha256 `165d077f…`, build of
2026-11-12) disassembled with gsc-tool 1.6.2 (`-m disasm -g t6 -s pc`) calls
the row text as a bare local function:

```
OP_ScriptFunctionCall "" line 2 2      ; in sub:draw, text = line( m, pos )
```

`line` is also a global builtin of the guest VM:
`research/evidence/guest-server-builtins.tsv`, `common_functions 0x1d05388
line GScr_line() min 2 max 6`. The error is raised inside `draw` itself (not
in `panel::line`), with a vector type check, and the call returns undefined:
that is `GScr_line(start, end, ...)` receiving `(m, pos)`, not the mod
function. So on the port a bare call to a name that is a global builtin links
to the builtin **even when the calling file defines that name**.

In the split sources the call was qualified
(`scripts\zm\_savequit_panel::line(m, pos)`, `mod/_savequit_hud.gsc:448`), so
the bug only exists in the fused release: `tools/lib/release_fusion.py` turns
every same-bundle reference into a bare call and assumed "own function before
builtin" (true for method names like `destroy`, see below; false for globals).

## Fix

`release_fusion.Fusion._rename_all` renames every definition whose name is a
global builtin (tables other than `methods*` in the TSV) to
`<module>_<name>`. On the current tree that is two functions:

| source | release name | surface it broke |
|---|---|---|
| `_savequit_panel.gsc::line` | `sq_interface.gsc::panel_line` | choice and list rows (this bug) |
| `_savequit_prison_transport.gsc::box` | `sq_maps.gsc::prison_transport_box` | Mob gondola/quest replay (added after the device build, never shipped) |

Guard: `tools/test_release_fusion.py::test_no_release_function_shadows_a_global_builtin`.

## Unverified

- Method-name collisions (`destroy`, `launch`, `teleport`, `ghost`, called as
  bare functions in the release) are left as they are: the method tables are
  separate and nothing on the device shows them misrouted, but no device frame
  proves them either. `store::destroy` runs on every save replacement; a
  device save that replaces an existing slot and reads back clean is the proof.
- The rows rendering after the fix was confirmed by elo on the device
  (2026-11-23, TranZit, bundle sha256 `90778ca7…` for `sq_interface.gsc`);
  the run's `t6requiem_log.txt` holds no `script error in sq_` line
  (`artifacts/device-2026-11-23/run2/`). No screenshot was captured.

## Next experiments

1. Done 2026-11-23: rows render on TranZit, no `sq_interface` error in the log.
2. Grep every later device log for `server script error in sq_` (2.4 prints
   function + bytecode offset, which makes this class of bug visible at once).
3. One Mob of the Dead run reaching the gondola before shipping prison v2.
