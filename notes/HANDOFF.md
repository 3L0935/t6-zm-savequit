# HANDOFF — resume here

One page to restart the project without replaying the conversation. Read this,
then `docs/SPEC-v1.md`, then `research/RECON.md`. Everything else is detail.

Repo: `/home/elo/github/t6-zm-savequit` (branch `main`, no remote, nothing pushed).

## État au 2026-11-02 (soir) — buildables mergés, rien de validé en jeu

`main` = `4b500ef`. Le chantier **buildables** est dans `main`, schéma **v5**, en
deux lots revus et mergés :

- `17fa9fcd` → comptes de pièces par table (identité nom + origine arrondie),
  pièces portées (slot/buildable/modèle), rejeu stock `take` → placement → build
  avec lecture en retour, exclusions **avant** mutation et refus global en cas de
  conflit de power partagé. Pièces ambiguës ou liées à un composant partagé →
  `buildable-table:carried-unsupported`, jamais un choix arbitraire.
- `336d13fd` → **turbine posée** : capture (nom, propriétaire, zone, origine,
  angles, parent monde/bus) sans sérialiser de référence d'entité ; restauration
  par `equipment_give` → `equipment_drop_to_planted` → `equipment_to_deployed`,
  succès asserté par `has_player_equipment`. Les saves **antérieures à v5 sont
  refusées avant mutation**.

Vérifié offline : 289 tests, 27 contrôles stock, build GSC 0 warning, preuves
régénérées (58 + 10 empreintes).

**Non vérifié, et c'est tout ce qui reste** : la preuve physique — turbine
fonctionnelle en jeu, refus quand bus/turbine existent déjà, parité stock sur
Android. Les trois expériences sont listées dans `research/buildables.md`.

## État au 2026-11-02 (session de reprise, sans appareil)

`main` = `ef45d97`. Deux lots mergés depuis le parking, tous deux testés offline,
compilés (OAT 0 warning, 26 GSC) et approuvés en revue :

- **Rework du panneau** (`59bc2b67` → `c59cd6f`) : pool unique de **17 éléments**
  réutilisés, aucune allocation après la première ouverture, texte `fontscale >= 1.0`,
  contenu recalculé pour tenir dans 210 unités par colonne, `bounded()` dans
  `_savequit_panel.gsc`, HUD à 496 lignes. Le diagnostic du footer survit sur une
  liste paginée (`48ad7ad`). Cause racine établie dans `research/panel-text-scale.md` :
  **le port ignore tout `fontscale` < 1.0** — 0.8 et 0.35 rendent la même taille
  géante, et la géométrie 640x480 est correcte (le 4:3 n'y est pour rien).
- **`sq_skip_write`** (`74eeefa8` → `0b0e707`) : interrupteur de diagnostic qui
  capture et affiche sans rien écrire, pour trancher en une partie de 2 min si le
  re-TP à la frontière vient du flush de config ou de la transition de manche.
  Protocole dans `research/save-format-v1.md`.

**Reste ouvert, et rien de tout cela n'est vérifié à l'écran :** rendu réel PC puis
Android, occupation du HUD stock dans le budget de 31 éléments par catégorie, cause
moteur des résidus (`destroy()`), et les deux runs Android comparant `sq_skip_write`
0/1. Le seul chaînon manquant reste **elo, Fold déplié, app installée**.

### Pourquoi les captures du téléphone sortent noires (mesuré 2026-11-02 13:15)

Ne pas conclure « le port ne rend rien » depuis un `screencap` noir : c'était le
téléphone en veille sur l'écran de verrouillage. Relevé brut ce jour-là, jeu non
lancé, aucune sonde déployée :

```
adb shell dumpsys power   → mWakefulness=Dozing
adb shell dumpsys display → les DEUX écrans en mState=OFF
                            (interne 2448x1848 local:4630947004648141459
                             et couverture 1248x1972 local:4630947123231501204)
adb shell dumpsys window policy → showing=true inputRestricted=true
                                   interactiveState=INTERACTIVE_STATE_SLEEP
adb shell dumpsys window  → isKeyguardShowing=true mDreamingLockscreen=true
adb shell dumpsys activity activities → topResumedActivity = com.zhiliaoapp.musically
```

Un `screencap` (avec ou sans `-d`) sur un écran `mState=OFF` rend du noir par
construction, et l'écran de verrouillage est protégé en capture. `KEYCODE_WAKEUP`
passe `mWakefulness` à `Awake` sans lever le keyguard (`inputRestricted=true`
reste) : c'est exactement ce qu'a vu la sonde E3/E2 du 2026-10-31.

Porte d'entrée avant toute session téléphone, en plus du `mState` de l'écran
interne exigé par la task `e7a3f5fd` :

```
adb shell dumpsys window | grep -E 'isKeyguardShowing|inputRestricted'
```

`isKeyguardShowing=true` ou `inputRestricted=true` → s'arrêter et demander à elo
de déverrouiller (aucun agent ne connaît le code). Seul un geste humain (déplier,
déverrouiller, laisser l'écran allumé) débloque `e7a3f5fd` (E3/E2 tactiles),
`8ed2833e` (recette Android) et les deux runs `sq_skip_write`.

## État au 2026-11-01 (fin de session, tout est en pause)

`main` = `6c8cf2e`. Tout ce qui est mergé est testé offline (236 tests) et compilé.
Le téléphone tourne ce build + `SQPROF` armé (`sq_diag_keys = "-1"` dans la config).

**Acquis sur appareil, à ne pas re-prouver :**
- Reprise complète vérifiée (round, scoreboard, armes, munitions, perks, équipement,
  position, scalaires de spawn) ; la boucle capture → reprise → save survit à la
  fermeture complète de l'app.
- La porte du bus se rouvre physiquement (rejeu de la séquence stock, plus d'appel à
  `_zm_blockers::door_opened`) ; l'ID hérité empoisonné (`…_-1001400`) est résolu
  via `realorigin` (31 portes inventoriées dans `mods/DLC5/games_mp.log`).
- `setdvar` sur une dvar archivée déclarée atteint le fichier **pendant** la partie
  (nonce vu en adb avec PID vivant) : un `map_restart` ne perd pas l'intention,
  à condition de laisser passer une frame. Voir mémoire projet #151.
- `logprint` écrit dans `mods/DLC5/games_mp.log` du match actif, pas dans
  `t6requiem_log.txt`.

**Trois chantiers ouverts, dans l'ordre :**
1. **Re-TP / lenteur à la frontière.** Ce n'est pas notre code : les 68 marqueurs
   `SQPROF` tiennent dans la même seconde du log, `gettime()` est inutilisable.
   Le geste suivant est un interrupteur `sq_skip_write` (capturer et afficher la
   notice, ne rien écrire) : pas de TP → c'est le flush de config du moteur ;
   TP identique → c'est la transition de manche. Une partie de 2 minutes tranche.
   `research/save-format-v1.md` porte le protocole.
2. **Panneau illisible.** Deux captures rejetées, archivées dans
   `research/evidence/panel-layout/`. **`fontscale` n'est pas le levier sur ce
   port** : 1.1 et 0.35 rendent la même taille énorme, alors que le titre à 1.8
   rend normal. Prochaine étape = sonde d'échelle (0.2/0.5/1.0/2.0 sur une même
   chaîne) et une capture, pas un troisième réglage à l'aveugle.
3. **`map_restart`** : implémenté (`19d9bfe`, intention + compteur + attente 0.1 s
   + repli), jamais essayé sur appareil. Deux essais suffisent (choix « nouvelle
   partie », vérifier que la map repart seule et que le rechargement ne rouvre pas
   le panneau).

**Décisions d'elo prises cette session** (déjà en mémoire projet) : priorité Android
toutes maps DLC5 incluses ; PC différé ; solo zombies **local** uniquement (garde
pas encore codée, SPEC §1.0) ; capturer l'observé et jamais recalculer ; approximer
explicitement (bus au dernier arrêt, pièces rendues à l'inventaire) et refuser
bruyamment le reste ; générique + adapter par map.

**Bloquées et à ne pas relancer sans GO** : `8ed2833e` (recette Android),
`e7a3f5fd` (sonde tactile E3/E2), `fe096315` (blocage du spawn pendant le panneau),
`df713aa2` (map_restart iter:3, terminale). Idées parquées : `#22` garde solo,
`#23` collision de save TranZit/zones survie, `#24` inventaire des mécaniques DLC5.

## Goal

Add a **Save & Quit** to Call of Duty: Black Ops II Zombies, **solo only**.
The **acceptance target is the Android port (T6Requiem)**; the PC Plutonium T6
client is the development and evidence target.

- One save per map (modded maps included), listed in a diegetic `Saved Games`
  panel **drawn in game from GSC** (the phone loads no frontend Lua: measured,
  `docs/SPEC-v1.md` §3.1). At map start the panel asks the three intents; the
  consultation list and the save entry are in world, **not** in the pause menu
  (arbitration 2026-10-29, `docs/SPEC-v1.md` §3.3).
- Snapshot at the inter-round boundary; loading resumes at the start of that round.
- Launching a map that already has a save asks three ways: resume / new game that
  replaces it at the end of round 1 / new game without saving.
- **Voluntary quit keeps the save, a game over destroys it.** Being downed and
  revived is not a game over. Details in `docs/SPEC-v1.md` §4.
- ~~Pause menu's Quit becomes **Save & Quit**~~ — superseded by the arbitration:
  the pause menu's Quit has no script hook and keeps its stock behaviour. The save
  entry is an in-world `trigger_use` volume plus `usebuttonpressed()` at the
  inter-round boundary (`docs/SPEC-v1.md` §3.3,
  `research/gsc-input-and-pause.md` §4.3). A stock menu quit must never destroy the
  save: it sets `level.host_ended_game` before notifying `end_game`, which is the
  discriminator the lifecycle code uses (`research/integration-seams.md` §2.3).

## What is proven (with evidence)

| Fact | Evidence |
|---|---|
| The PC T6 round driver is script, fully read | `research/resume-sequence.md`, 5,425-line decompiled `_zm.gsc` |
| Starting at round N is native: `level.start_round = getgametypesetting("startRound")` | `_zm.gsc:835-836` |
| There is a hold before the first spawn: `flag_wait("start_zombie_round_logic")` | `_zm.gsc:933`, set at 349/513, init 1130 |
| `start_of_round` fires **after** the spawner launches | `_zm.gsc:3459-3460` |
| `startRound` is close but not identical (spawn-delay decay and speed differ) | `research/resume-sequence.md` |
| **GSC can write to disk on PC**: `cmdexec("seta k v")` + `cmdexec("writeconfig")` lands archived dvars in the mod's own `players/mods/<mod>/plutonium_zm.cfg` | file read 2026-10-29, lines 203-208, sha256 `73b79a1b…c9d833` |
| **A value written earlier is readable with `getdvar` in a later match**: `t6sq_v3_read = "early"`, and `t6sq_v3_alive`/`t6sq_v3_late` prove the flush of that same run | same file; `tools/probe/zzz_sq_probe.gsc` |
| **That read crosses a full process restart — PROVEN 2026-10-29**: a nonce written and flushed by one game process was read back by a later process minutes later, after the game had been fully closed, with two further processes in between. `tools/probe/phase.sh w` then `r` | `research/plutonium-gsc-api.md` §“PC restart round trip: verified”; config sha256 `1653d01c…` |
| Each mod gets its own player dir on PC: `players/mods/<modname>/` | same evidence |
| **A save is a key set, not a file**: archived dvars land in the mod's own config, so "destroy" empties that map's keys and the next run reuses the same slot verbatim. Atomicity comes from write ordering plus a generation/committed marker, not from temp-file+rename (unreachable, the file is the engine's) | `docs/SPEC-v1.md` §4.1 and §4.3 |
| No script file IO anywhere: `openfile`/`closefile`/`freadln`/`fprintln`/`fprintfields` are one shared stub (`0x3941cc` port, `0xa30d90` PC) | `research/engine-notes.md` §4 |
| Doors are ordinary entities: `getentarray("zombie_door","targetname")` | `zzz_zm_theaterdoor.gsc` (DLC5) |
| Frontend Lua LUI does not load from loose files on the phone; the panel is in-game GSC | `docs/SPEC-v1.md` §3.1 (measured), `research/frontend-menu.md` §4 (no frontend GSC bridge) |
| `.menu` assets are not buildable for T6 by OAT 0.34.0 | `research/frontend-menu.md` §1 |
| The port loads **PC T6 bytecode**: DLC5 scripts decompile with `gsc-tool -s pc`, and `-m comp -g t6 -s pc` produces the same header | `research/android-port.md` |
| Mod toolchain works: build, deploy, FF extract, GSC decompile, 209 scripts recovered | `research/tooling.md`, `research/gsc-sources.md` |

## What is open, in priority order

0. ~~PC: does the archived dvar survive a process restart?~~ **Answered on
   2026-10-29, yes.** The writer/reader pair in `tools/probe/restart/` proves the
   full chain across a complete game restart; see `research/plutonium-gsc-api.md`.
   What is left on PC is only the capacity/crash behaviour of `writeconfig`, not
   the round trip.

1. ~~Phone probe: does the persistence chain exist on the port?~~ **Answered on
   2026-10-29, yes, and not through `cmdexec`.** Compiled scripts in
   `scripts/zm/` run (a mod's iwd scripts do not), and `setdvar` on a dvar
   already declared with the archive bit persists through the engine's own
   config flush. The installer declares the pool once in
   `players/config_zm.cfg`; runtime never touches the console. See
   `research/android-port.md`. What is left on the phone is capacity, crash
   behaviour and the capture/restore work itself.
2. **1,022-byte per-command cap** (`cmdexec` formats at most that much). The save
   format must be chunked; this constrains the schema design, not just the code.
3. **Atomicity under an app kill.** Android kills apps routinely; a half-written
   config must never read as valid. Unknown whether temp-file+rename is possible.
4. **Stock BO2 map conventions.** Our door/craftable knowledge comes from the
   DLC5 (BO1/WaW) maps only. Stock maps are unextracted: `zm_<map>.ff` under
   `zone/all/` have never been opened. Task parked.
5. **Reforged/UEM `.ff` decompile** — low priority, reference only.
6. **Verdict document** (`research/FEASIBILITY.md`) never written; it now depends
   only on item 1.

## Board state

All eight tasks are **BLOCKED** with an explicit reason, all pinned to
`backend_override: codex`, `fallback_backend_override: none`. Nothing runs.
To resume: unblock the ones you want and clear `model_override` if the quota is
back (or set it explicitly to `gpt-6.1-sol`).

## Environment gotchas (each one cost a cycle)

- **OAT + gsc-tool** live in `~/.local/share/t6-savequit/tools/{oat,gsc}` and
  `tools/build_mod.sh` finds them automatically. Do not re-download them into
  `/tmp`; they vanish and break merges.
- **Ghidra 12.1.4** is installed in `~/Applications/ghidra_12.1.4_PUBLIC`, but
  `GHIDRA_INSTALL_DIR` only exists in the fish config, so daemon-spawned shells
  do not see it. Prefix any `rea` CLI call with
  `GHIDRA_INSTALL_DIR=... JAVA_HOME=/usr/lib/jvm/java-25-microsoft-openjdk`.
  An `~/.config/environment.d/ghidra.conf` was written but needs a Timon restart.
- **A code mission can close DONE without committing.** Commit its worktree
  yourself before the review runs, or the review sees an empty branch.
- **A fallback that fired is baked into the task**: Timon writes
  `backend_override`/`model_override`. Setting `fallback_backend_override: none`
  does not undo it; rewrite the two overrides.
- **Merge worktrees are cut from an older `main`.** Merge `main` into the merge
  branch and re-run the build before advancing `main`.
- **Documents have one owner.** Two tasks once wrote `research/engine-notes.md`
  and a reviewer judged the weaker copy. `AGENTS.md` now says so.
- After a fast-forward merge, the "branch has no commits beyond its base" gate
  fires as a **false positive**.

## Where things are

```
mod/            storage core + main.gsc (installs hooks) + integration seams;
                capture/restore adapters and the HUD panel are still missing
tools/          build_mod.sh (compiled bytecode by default, --source-gsc for PC),
                deploy_mod.sh, extract_ff.sh, dump_guest_symbols.sh,
                gsc_sources.py, probe/
docs/SPEC-v1.md the product contract
research/       RECON (ground truth), + one file per topic, + evidence/
notes/STATUS.md current state      notes/BACKLOG.md deferred items
```

Game paths: data `/home/elo/SSD2TB/Games/pluto_t6_full_game`; PC exe
`/home/elo/HDD/jeux/Plutonium/drive_c/users/*/AppData/Local/Plutonium/games/t6zm.exe`;
mods `…/storage/t6/mods/`; mobile DLC5 reference `/home/elo/Downloads/Requiem_DLC5`.

## The probe (how to run it again)

`tools/probe/zzz_sq_probe.gsc` writes three markers via
`cmdexec("seta …")` + `cmdexec("writeconfig")`, staggered at 0.5 s and 4.5 s, and
reports what `getdvar` returned across a relaunch.

- PC: `tools/build_mod.sh --source tools/probe --output build/probe --source-gsc`,
  copy to `storage/t6/mods/probe/`, start a solo map, wait ~10 s, quit.
- Port: `tools/build_mod.sh --source tools/probe --output build/probe-android`
  (compiled bytecode is the default), copy to `<BO2 root>/mods/probe/`.

## Next three actions, in order

1. Run the Android probe (item 1 above). It decides everything else.
2. If it works, design the chunked save format (≤1 KB per command, versioned,
   pending/committed states) and write `research/FEASIBILITY.md`.
3. Then resume the stock-map extraction to size the per-map adapter work.
