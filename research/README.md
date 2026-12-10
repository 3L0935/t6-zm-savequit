# Research index

Ground truth and evidence for the Save & Quit mod. `RECON.md` holds the verified
paths, hashes and the running journal; every other file covers one topic.
Merged files are split into lettered parts (one per former document): `§B.3` is
section 3 of part B. Raw evidence lives in `evidence/` and is cited by path.
PC means Plutonium `t6zm.exe` (x86); Android or guest means the T6Requiem
aarch64 recompilation.

## Ground truth and engine

- [RECON.md](RECON.md): verified paths, digests and dated findings for both targets.
- [engine-notes.md](engine-notes.md): T6 zombies structures, builtin table, persistence candidates.
- [plutonium-gsc-api.md](plutonium-gsc-api.md): Plutonium script surface and persistence on PC.
- [gsc-sources.md](gsc-sources.md): where the stock GSC sources come from and how the PC round sources were recovered.
- [android-guest-gsc.md](android-guest-gsc.md): what GSC can call on the Android guest (call surface, replacefunc, getfunction, extension loader, builtin shadowing).
- [t6requiem-port.md](t6requiem-port.md): the T6Requiem port from 2.1 to 2.4.1 (deltas, 2.3 loader, APK inventory, 2.1 loader and persistence).

## Core design

- [generic-core-design.md](generic-core-design.md): generic core and optional map extensions.
- [integration-seams.md](integration-seams.md): `main.gsc` wiring and lifecycle seams.
- [storage.md](storage.md): bank layout, GSC store, save format, lifecycle, confirmation, ordering, Android persistence proof.
- [capture.md](capture.md): player state capture (weapons, offhand, Mule Kick).
- [restore.md](restore.md): replay, position restore, launch identity, prompt cache.
- [resume.md](resume.md): round lifecycle, resume injection point, startRound gap, spawn hold, gate release, Android round probes.
- [input-and-quit.md](input-and-quit.md): GSC input surface, pause menu, input probes, native pause hook, voluntary end paths.

## Interface

- [panel.md](panel.md): Saved Games panel (model, HUD audit, text scale, input, startup choice, frontend study).
- [hud.md](hud.md): HUD provider, phase banner, invulnerability indicator, perk icons.

## Maps

- [stock-maps.md](stock-maps.md): stock BO2 conventions, restore boundaries and compatibility.
- [map-families.md](map-families.md): adapter families and the B2W sample.
- [power.md](power.md): generic and TranZit power replay, power visuals.
- [buildables.md](buildables.md): TranZit buildables, deployed equipment, shared craftables layer.
- [quick-revive.md](quick-revive.md): solo Quick Revive counters and their restore.
- [emulated-perks.md](emulated-perks.md): emulated and hidden perks on B2W and DLC5 maps.
- [nuketown.md](nuketown.md): Nuketown perk arrival, Quick Revive after resume, delivery queue.
- [die-rise.md](die-rise.md): Die Rise mechanics and adapter design.
- [buried.md](buried.md): Buried mechanics and the stock time bomb.
- [prison.md](prison.md): Mob of the Dead afterlife, craftables and quest.
- [tomb.md](tomb.md): Origins save points, staffs, generators and the device probe.
- [dlc5.md](dlc5.md): DLC5 port maps (adapter, mechanics, script recovery, identity).

## Release, tooling and audits

- [release-packaging.md](release-packaging.md): drop-in install, family bundles, script-cap fusion, installer.
- [tooling.md](tooling.md): build and deployment tooling.
- [perf-audit.md](perf-audit.md): performance audit on the Android target.
- [AUDIT-2026-11-16.md](AUDIT-2026-11-16.md): dated snapshot of code structure, refusals and test coverage.

## Prior art

- [prior-art.md](prior-art.md): BO3 and BO1 save/quit references.
- [openblops-zmsaver-review.md](openblops-zmsaver-review.md): OpenBLOPS-NX ZMSaver (T5) review.
