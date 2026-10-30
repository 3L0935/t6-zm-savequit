# Saved Games HUD: static audit and acceptance runbook

Scope: static inspection on 2026-10-30. No game, installation, deploy or in-game test. PC means x86; guest means Android aarch64. A source match is not evidence of rendering. Stock source below is the locally present, ignored `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` tree; it is a PC decompilation, not an Android script dump. Paths and recovery provenance: `research/pc-round-source-recovery.md`. This document owns this audit.

## Stock citations

Line numbers below refer to that tree; paths are relative to its root. Each row checks the citation in `mod/_savequit_hud.gsc:12-31`.

| Citation | Actual line(s), observation | Match / layout consequence |
| --- | --- | --- |
| `_zm.gsc:4588` | `zombies/_zm.gsc:4588-4601`, creation and listed fields, settext | Match across block, not all at 4588. Supports field spelling, not appearance. |
| `_zm_gametype:946/950` | `gametypes_zm/_zm_gametype.gsc:946,950`, black shader 640×480, sort 0 | Match; backdrop shape and base layer. |
| `_zm_utility:313/329` | `zombies/_zm_utility.gsc:313` is closing brace; function starts 315, sort 329 | Line 313 is stale/off by two for function; 329 matches. No demonstrated layout defect. |
| `_zm_timer:26-30` | `zombies/_zm_timer.gsc:26-30`, top/left anchors and x | Match as block; left anchoring precedent. |
| `_zm_laststand:495-496` | `zombies/_zm_laststand.gsc:495-496`, bottom and y=-170 | Match; bottom-anchor precedent, not proof panel's centered footer is safe. |
| `_hud_util:490/545,506,464/525` | `gametypes_zm/_hud_util.gsc:490,545` -3; 506 -2; 464,525 -1 | Match; frame layers. |
| `_zm_gametype:950,733,1162` | same file at 950=0, 733/1162=1 | Match. |
| `_zm_utility:329` | `zombies/_zm_utility.gsc:329` =1 | Match. |
| `_zm_timer:31,39` | `zombies/_zm_timer.gsc:31` =2, 39=3 | Match. |
| `_zm_laststand:1256` | `zombies/_zm_laststand.gsc:1256` =2 | Match. |
| `_zm_sidequests:711` | `zombies/_zm_sidequests.gsc:711` =20 | Match. |
| `_createfx.gsc` | `_createfx.gsc:1935,2828` =21; 301=20; 322=20-p | Match for 21; citation lacked lines. Variable expression cannot be bounded from this assignment alone. |
| `_hud.gsc:109` | `gametypes_zm/_hud.gsc:109` sets `n_sort=50`; 126 assigns it | Match for default, not a bound on callers supplying a sort. |
| `_zm.gsc:4784` | `zombies/_zm.gsc:4784` =100 | Match. |
| `_hostmigration:232/239` | `gametypes_zm/_hostmigration.gsc:232,239` =1001 | Match. |
| `_hud_message:1229` | `gametypes_zm/_hud_message.gsc:1229` =1001 | Match. |

Searching literal numeric `.sort` assignments in this recovered `patch_zm` tree found no literal greater than 1001. Dynamic assignments, caller-supplied values, other zones, modded maps, native HUD and actual sort interpretation are not bounded. Therefore 1002/1003/1004 exceed the observed literal values, not all possible stock or modded sorts. Screen aspect, safe area, clipping and compositing require rendering evidence.

## Builtins and lifetime

Exact-name comparison against `research/evidence/guest-server-builtins.tsv` and `research/evidence/pc-builtins.tsv`: `spawnstruct` (line 11 in both), `newclienthudelem` (94), `isalive` (424), `settext` (782), `setshader` (784), HUD `destroy` (799), `usebuttonpressed` (860), `actionslotonebuttonpressed` (863), `actionslotthreebuttonpressed` (865), `fragbuttonpressed` (872) are present on both. `isdefined` is a GSC language intrinsic, not a table builtin; `endon`, `wait`, threading and indirect calls are script constructs. Fields are not builtins. No direct renderer builtin is missing from the guest table; registration does not establish semantics. Transitive `getdvar` used by the probe/store is absent from the guest table and remains a potential Android startup blocker (`tools/probe/panel/README.md`, Limits).

`visible()` is 7 (`mod/_savequit_panel.gsc:11`). Both modes allocate **30** elements: backdrop 1, title 1, headers 3, cells 21, scroll 1, message 1, prompts 2, empty 1 (`mod/_savequit_hud.gsc:214-272`). Choice also allocates seven rows, including transparent unused cells. `release` enumerates all 30 (`mod/_savequit_hud.gsc:341-359`).

| Exit | Static path / conclusion |
| --- | --- |
| Confirm choice or valid save | `select` closes before callback (lines 165-190); all elements passed to destroy. |
| Back | `handle` closes before callback (lines 150-157); all passed to destroy. |
| Invalid/stale selection | Lines 178-184 redraw and stay open; no exit and no release expected. |
| Death | Loop ends on `isalive`, releases current session and calls back (lines 117-140); all passed to destroy if loop reaches cleanup. |
| Replacement | `open` closes existing session first (line 80); token prevents old loop from releasing the new pool (lines 135-140). |
| Round end | No round-end listener in renderer; no automatic release on that event. If player remains alive and no caller closes or replaces it, all 30 remain until another exit. This is a lifecycle gap, not evidence of a permanent engine leak. |
| Disconnect | `self endon("disconnect")` at 117 terminates the thread before its cleanup; all 30 lack explicit script destruction on this path. Whether engine ownership cleanup frees them is unverified. |
| Failed allocation/script interruption | No guarded partial-build cleanup (lines 214-272); engine failure behavior unverified. |

## Unverified

* Per-player HUD element ceiling: no supporting allocator body or authoritative constant was found in the inspected decompilation. `research/frontend-menu.md:223` records `HudElem_Alloc(1023, 0)` for a *global* element; 1023 is an argument and cannot establish a per-player limit. Do not infer a limit from it. Next experiment: ask the engine-research owner to inspect guest and PC `HudElem_Alloc`, its array bounds and per-client snapshot serialization, citing body/offsets.
* Whether disconnect automatically destroys client-owned elements; inspect the guest disconnect teardown and `HudElem_DestroyAll` ownership before claiming a leak.
* Sort order, fullscreen coverage, glyph extents, physical bindings and runtime registration of `getdvar` remain unproven on both actual targets. Android is the acceptance target.

## Runbook for the planned test session

Do not execute during this audit. Use a disposable profile with no saves or a separately backed-up config. The probe writes real save dvars; interruption before `t6sq_panel_done restored` leaves fabricated saves (`tools/probe/panel/README.md`). The script default at `tools/probe/panel.sh:14` points to `steamuser`, whereas `research/RECON.md` identifies `elo`: set `T6_MODS_DIR` explicitly to the verified disposable profile's actual mods directory, and verify `T6_STORAGE_ROOT` too before deploying. With game closed, the existing command `tools/probe/panel.sh` builds and deploys; `--build-only` does not deploy. Follow the session's explicitly authorized install procedure, PC first then Android compiled build.

1. Launch solo, wait for spawn plus approximately two seconds. Capture the two-row list with round 12 and 7 and timestamps specified in `tools/probe/panel/README.md:57-60`.
2. Try `1`/`3` (up/down), `F` (select), `G` (back), recording actual bindings. Move to the second row and capture the selected list before selecting. **This is selection, not scrolling**: two rows fit in seven visible slots. Actual scrolling requires a separately prepared probe with at least eight committed rows; the existing probe cannot produce the requested scrolled capture. Do not claim it did.
3. Select once; verify HUD clears. Play to next `start_of_round`, then wait four seconds (`tools/probe/panel/zzz_sq_panel.gsc:70-72`). Capture the three-intent choice, move and confirm. Check cleanup and `t6sq_panel_done restored` in the script log. Test back on a separate run, and death/round-end/replace in dedicated controlled runs; the normal probe does not exercise all those paths. PC console log / Android `players/mods/panel-probe/games_mp.log` are documented in the probe README.
4. Repeat on Android and report input device, resolution, captures and log. A PC success is not Android acceptance.

| Symptom | First diagnostic and local adjustment site |
| --- | --- |
| Stock HUD appears in front | Capture offending element and timing; compare layer constants `mod/_savequit_hud.gsc:32-34` and backdrop `:276-287`. Ordering is an unproven runtime assumption; do not blindly raise values. |
| 1/3/F/G do nothing | Record actual binds/platform; check polling `mod/_savequit_hud.gsc:200-208` and binding table `mod/_savequit_input.gsc:30-37`; Android physical mapping is unverified. |
| Text clipped/overlapping | Capture resolution and safe-area settings; layout constants `mod/_savequit_hud.gsc:40-55`, list anchors `:239-266`, truncation `mod/_savequit_panel.gsc` cell formatting. Adjust only after observing which constraint failed. |
| Residual elements after close | Identify exit and pool field; `mod/_savequit_hud.gsc:341-359`, loop `:117-140`; round end and disconnect do not explicitly close as above. |
| No panel | Check probe seed/refusal and log, `tools/probe/panel/zzz_sq_panel.gsc:47-68`, guest `getdvar` limitation, then construction `mod/_savequit_hud.gsc:75-94,214-272`. A missing trace does not distinguish failed registration from failure before logging. |

## Verdict: runtime-only questions, cheapest first

1. Two captures and actual button mapping on PC: do layout, highlight and all four actions behave as intended?
2. Observe closure after confirm/back and controlled death/round transition; separately test replacement and disconnect if the harness supports them.
3. Run on Android, establish whether guest `getdvar` and inputs work, then repeat visual and lifecycle checks. A scrolling capture needs a probe change and a fresh controlled run; it is not available from the current two-row fixture.
