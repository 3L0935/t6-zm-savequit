# Origins : sonde E1-E7, fixtures et protocole de neuf lancements

Propriétaire : coder, carte t_f25f8235, 2026-11-11. Protocole en français (demande
de la carte). Ce fichier possède la sonde `mod/_savequit_tomb_probe.gsc`, le
générateur `tools/tomb_fixtures.py` et `tools/lib/fixtures/tomb/*.json`.
Mesures : E1-E2 de [tomb-generators-staffs.md](tomb-generators-staffs.md) §9,
E3-E7 de [tomb-staffs-s2.md](tomb-staffs-s2.md) §14 (dans main depuis `a47dbbf`,
blob identique à `95a6621`).

## 1. La sonde

* Un fichier source fusionné dans `sq_maps` (`mod/bundles.json`) : **aucun slot
  ajouté**, 6 fichiers livrés. Démarrée par `main.gsc` `init()`
  (`level thread scripts\zm\_savequit_tomb_probe::tp_start()`), elle rend la main immédiatement si
  `mapname != zm_tomb`, ou si le dvar `sq_tomb_probe` vaut `"0"` (non déclaré =
  `""` = active). Elle ne démarre que si `_savequit_main::arm()` a réussi :
  `main.gsc:16` teste `arm()` avant le thread de la sonde. Sans installeur,
  `arm()` logge `main: inert (no installer)` (`_savequit_main.gsc:47`) et
  `init()` rend la main : **la sonde n'écrit rien**. Session refusée : une
  seule ligne `sq_session|inert|…` (`_savequit_session.gsc:103`) puis
  silence. Donc « 0 ligne `sq_tomb_` » n'est pas une preuve en soi : le grep
  §3 sur `sq_session|sq_tomb_` dit laquelle des trois situations on regarde
  (sonde muette, session refusée, sonde absente).
* Lecture seule : aucun setter, aucun `flag_set`, aucun `notify`, aucun
  `setdvar`, aucune arme donnée ou retirée ; la seule écriture est sa propre
  struct `level.sq_tomb`. Canal unique : `logprint`, comme le journal Nuketown
  (`_savequit_nuketown_schedule.gsc` `event()`), qui atterrit dans le
  `games_mp.log` du mod actif.
* Format : `sq_tomb_<topic>|<seq>|<gettime ms>|r=<manche>|<charge>`.
* Moments : un recensement au démarrage (`when=start`, après
  `capture_zones_init_done`) et à chaque `between_round_over` (`when=boundary`) ;
  un tick de 0,5 s qui ne logge que ce qui a changé ; un écouteur par notify
  stock (`ev|<nom>|a=|b=`).

Hors critères des neuf lancements (INFO de la revue, conservés) : `e1_level`
`mechz_left`/`next_mechz`/`ee_step`, `e6_held`, et les `ev`
`player_teleported`, `staff_piece_capture_complete`,
`zone_captured_by_player` n'alimentent aucun attendu L1-L9 ni critère
« falsifié si ». Ils portent les variantes « complet » d'E4/E5 (code S2) et
les rejeux suivants ; aucun log ne sert à rien, certains à rien *encore*.

| Topic | Mesure | Moment | Contenu |
|---|---|---|---|
| `e1_launch` | E1 | start, boundary | `mapname`, `ui_gametype`, `ui_zm_mapstartlocation`, `g_gametype`, clé de registre retenue, id d'extension |
| `e1_zone` (x6) | E1 | start, boundary | par générateur : `pc cont att tgt init` (ent_flags), `prog last`, clientfields `state bar hud crystal smoke` |
| `e1_level` | E1 | start, boundary | les 9 flags générateurs, `packapunch_anim`, `hud_all`, `total`, `rtarget`, `mechz_left`, `next_mechz`, `ee_step` |
| `e2_locks` (x6), `e2_pap` | E2 | boundary + changement après restore | `is_locked` de chaque machine, machine aléatoire et boîte ; `trigger_off` du PaP, `power_on`, `all`, `lost`, `anim` |
| `e2_report`, `e2_err`, `e2_trace` | E2 | changement | rapport de restore (`restored/skipped/unsupported`), `level.sq_error`, le ring diag **en entier** : `tp_join` des 8 dernières notes — une note suivie par d'autres dans la même frame (cas de « origins: generators replayed (N) ») reste visible au moment du rapport |
| `ev` | E2, E5 | notify | `all_zones_captured_none_lost`, `zone_captured_by_player`, `mechz_killed` (origine), `player_teleported` (enum), `biplane_down`, `staff_piece_capture_complete` |
| `flag` | E2, E4 | changement | ~50 flags (générateurs, porte, gramophone, puzzles, unlock, `_enabled`, `charger_ready_n`, `teleporter_building_n`), horodatés |
| `e3_ammo` | E3 | changement | arme courante + `clip/stock` de chaque arme `staff*` tenue (dont `staff_revive_zm`) |
| `e4_staff` (x4) | E4 | changement | chargeur : `ins charges charged full`, `up_owner`, `staffs_charged` |
| `e5_piece` (x5) | E5, E6 | changement | chaque pièce des 4 staffs et du gramophone : `w` monde, `r@origine` révélée, `t` prise, `h` tenue, `c` craftée |
| `e5_ice`, `e5_plane`, `e5_ready` | E5 | changement | tableau de fouille (index, `zone_substr`, misses), biplan (`vehicletype biplane_zm`, `biplane_down`), porte d'entrée du pipeline S2 §9 étape 1 |
| `e6_cf`, `e6_held`, `e6_table` | E6 | changement | bits HUD des pièces + compteurs, disques, `quest_state1-4`, `staff_player1` ; pièce portée ; joueur à la table du gramophone + touche use |
| `e7_list` | E7 | changement | `getcurrentweapon`, `getweaponslistprimaries`, `getweaponslist` verbatim |

## 2. Fixtures

`tools/tomb_fixtures.py` construit 4 sauvegardes complètes (schéma v9, banque
layout 2) avec le contrat du store (`tools/lib/savequit_contract.py`). Elles
étaient en v8 jusqu'à `35108ee` ; la fusion de main `e733e41` (schéma v9,
afterlife Mob, `b9690f7`) les a régénérées (carte t_a034ead9) : `version 9`,
schéma `817de792…ff33`, champ `"afterlife": null` ajouté, `power` inchangé.
`--check` régénère et compare octet pour octet. Spawn = struct
`initial_spawn_points` 1 du mapents (`2752 5504 -340`, ents sha256
`3085e6c9…69de9`). Clé : `7_zm_tomb_8_zclassic_4_tomb` (`--location` si E1
mesure autre chose que `tomb`).

| Fixture | Mesure | Payload | `power` | Chunks | Attendu sur le build actuel |
|---|---|---|---|---|---|
| `e2-six` | E2 | 1169 o | 225 o | 2 | rejeu des six, PaP, notify `all_zones_captured_none_lost` |
| `e2-six-lost` | E2 | 1168 o | 224 o | 2 | rejeu des six, **pas** de notify |
| `e4-v2-fire-upgraded` | E4 | 1202 o | 228 o | 2 | refus avant mutation : `origins: invalid tomb.world version` (le parseur v1 strict refuse v2, `_savequit_tomb_format.gsc:79`) |
| `e5-v2-pieces-taken` | E5 | 1169 o | 224 o | 2 | même refus |

Tailles relues dans la sortie de `python3 tools/tomb_fixtures.py --check`
(`payload=…B power=…B chunks=2 layout=2`, digests `8a6cc30b…`, `c21a817b…`,
`0e4544f7…`, `8e58dd59…`).

**Version du build et version des fixtures** (mesuré offline sur le vrai
store GSC, op `read_restore` de `tools/lib/gsc_offline.js`, t_a034ead9) :

* fixture v9 sur un build **antérieur** à la fusion (schéma v8, dont le
  `sq_maps` `2c7d38bf…` encore sur le téléphone, §6) : refus à la porte de
  rejeu, avant toute mutation, `save revision 9 is not replayable by schema
  v8; start a fresh run` (`_savequit_store.gsc:148`, note diag
  `map_start: no replayable save: …`). La sauvegarde est conservée, pas
  enterrée (la réconciliation de ce build saute une révision non rejouable,
  `_savequit_store.gsc:298` à `35108ee`). Les quatre fixtures donnent ce même refus : L3-L6 ne mesureraient
  rien. D'où l'étape 0 de l'installation ci-dessous.
* fixture v8 (un JSON d'avant `t_a034ead9`) sur le build v9 : **aucun refus**,
  la porte l'accepte (`replayable` = 6, 7, 8, 9, `_savequit_schema.gsc:13`),
  `afterlife` est inconnu et ne se nomme que sur Mob
  (`afterlife:round-deaths-unknown`, `_savequit_prison_afterlife.gsc:182`).
  Ce cas n'a donc pas de nom de refus sur `zm_tomb`. Il ne se produit pas avec
  la procédure ci-dessous : `--install` régénère la fixture en mémoire depuis
  le générateur courant (v9), il ne lit pas les JSON.

Le format v2 suit S2 §11 ; l'ordre des chiffres de `parts` (haut×9 + milieu×3 +
bas) est ma lecture, le module de format S2 la fixera. **E4 et E5 complets
exigent le code S2** : sur ce build, ces fixtures mesurent le refus nommé sans
mutation (E4a/E5a), la sonde mesure en jeu libre les préconditions des
neutraliseurs et les durées stock (E4b/E5b).

Installer une fixture (application arrêtée, écriture validée par elo). Les
commandes se lancent depuis la racine d'un checkout qui contient la fusion de
main (schéma v9) :

```sh
R=/sdcard/Emu/pluto_t6_full_game; APP=com.t6requiem.bo2arm
# A="adb -s <série>" est défini une fois, en tête du §3 ; reprenez-le tel quel
# 0. le téléphone doit porter CE build (schéma v9), sinon les quatre fixtures
#    sont refusées par « save revision 9 is not replayable by schema v8 »
bash tools/build_mod.sh --compile-gsc
sha256sum build/mod/scripts/zm/sq_*.gsc
$A shell "cd $R/scripts/zm && sha256sum sq_*.gsc"   # les six empreintes doivent être identiques au local ; sinon repush (§6) d'abord
$A shell am force-stop $APP
$A pull $R/players/config_zm.cfg cfg-before.cfg          # sauvegarde, à garder
python3 tools/tomb_fixtures.py --install cfg-before.cfg --fixture e2-six --out cfg-e2-six.cfg
# attendu : « e2-six: key 7_zm_tomb_8_zclassic_4_tomb written to slot00 (11 keys), read back OK -> cfg-e2-six.cfg »
#           (slot00 si la banque est vide ; sinon le slot de la sauvegarde zm_tomb existante, ou le premier libre)
$A push cfg-e2-six.cfg $R/players/config_zm.cfg          # ÉCRITURE
# retour arrière : $A push cfg-before.cfg $R/players/config_zm.cfg
```

`--install` construit la fixture en mémoire depuis le générateur (même
`--location` que §2), donc toujours dans la version du schéma du checkout ;
les JSON de `tools/lib/fixtures/tomb/` ne servent qu'aux tests. Vérifié
offline (t_a034ead9) sur un `config_zm.cfg` synthétique portant les 304 clés
déclarées : les quatre fixtures s'installent en `slot00`, 11 clés, relecture
OK, marqueur `version 9`, `generation 1`, banque 0 ; installée par-dessus
l'ancienne `e2-six` v8 au même slot, elle écrit l'autre banque (`generation
2`, banque 1, `version 9`).

## 3. Lecture des logs

```sh
# Une seule définition du device pour §2, §3 et §4. La série est la 1re colonne
# de `adb devices -l` ; le débogage sans fil est en mDNS (l'ancienne IP
# 192.168.1.134:40805 refuse la connexion). Valeur du 2026-11-11 :
adb devices -l
A="adb -s adb-R3GL800KSKV-kwQgf5._adb-tls-connect._tcp"
```

```sh
$A shell grep -E "sq_session|sq_tomb_" /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log
$A shell grep -E "sq_maps|NOT loaded|script error" /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt
```

`sq_session` est retenu avec `sq_tomb_` : sans installeur la sonde reste muette
(§1), et une session refusée n'écrit qu'une ligne `sq_session|inert|…`.

Mod actif lu le 2026-11-11 : `mods/active_mod.txt` = `DLC5`. Avant chaque
lancement, noter `$A shell wc -l /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log`
(N) : les
lignes du lancement sont après N (`seq` repart de 1 à chaque carte).

## 4. Neuf lancements, dans l'ordre

0. **Préalable** (tous) : t6requiem_log contient `loaded` pour les six `sq_*.gsc`
   et aucun `NOT loaded`, et les six empreintes sur le téléphone sont celles
   du build local (étape 0 du §2). Falsifié si : `sq_maps` absent ou `NOT loaded` → stop,
   rien d'autre n'est mesurable (sq_maps fait 154 351 o depuis la fusion de
   main, §5 ; le plus gros objet vu charger sur 2.3 fait 38 Ko).
1. **L1 E1** Origins, nouvelle partie. Capturer `generator_start_bunker`, finir
   la manche, faire le geste de sauvegarde (visée + mêlée pendant les 15 s).
   Attendu : `e1_launch` `mapname=zm_tomb|gametype=zclassic|location=tomb|...|registry=zm_tomb/zclassic/*|ext=tomb` ;
   `e1_zone generator_start_bunker|pc=1|cont=0|att=0|tgt=0|init=1|prog=100|last=100|state=2|bar=1|hud=1|crystal=0|smoke=1` ;
   les cinq autres `pc=0 ... prog=0|state=0` ; `e1_level` flags à 0 sauf
   `capture_zones_init_done=1`, `packapunch_anim=1`. Falsifié si : `location`
   ≠ `tomb` (régénérer les fixtures avec `--location`), un champ diffère,
   ou `e2_err` montre `round_boundary: capture failed`.
2. **L2 E2 partiel** relancer Origins, répondre RESUME (sauvegarde de L1).
   Attendu : `e2_report` avec `power` dans `restored` et aucun `tomb-*` dans
   `skipped` ; `e2_locks generator_start_bunker|pc=1` tout à 0, les cinq autres
   tout à 1 ; `e2_pap trigger_off=1|power_on=0` (un PaP jamais coupé lit
   `0`, pas `u` : `tp_pap_text` rend 0 si le champ est indéfini et `u`
   seulement si l'entité est absente, `_savequit_tomb_probe.gsc:309-317`).
   Falsifié si : une zone non rejouée déverrouillée, ou `e2_err`
   non vide.
3. **L3 E2 six** installer `e2-six`, lancer, RESUME. Attendu : `ev|all_zones_captured_none_lost`,
   `flag|all_zones_captured=1`, `flag|power_on=1`, `e2_pap trigger_off=0|power_on=1|all=1|lost=0|anim=6|hud_all=1`,
   six `e2_locks pc=1` tout à 0, et le ring `e2_trace` **contient**
   `origins: generators replayed (6)` (la note est suivie dans la même frame
   par les autres notes de restore ; on cherche donc une sous-chaîne du
   `tp_join`, pas une ligne exacte). Utiliser le PaP une fois. Falsifié si :
   une de ces valeurs manque ou diffère.
4. **L4 E2 lost** installer `e2-six-lost`, lancer, RESUME. Attendu : comme L3
   mais `lost=1`, `flag|generator_lost_to_recapture_zombies=1` **avant**
   `flag|all_zones_captured=1`, et **aucune** ligne
   `ev|all_zones_captured_none_lost`. À `gettime` égal, l'ordre du `seq` suit
   `tp_flag_names` (`all_zones_captured` avant `lost`,
   `_savequit_tomb_probe.gsc:206`) et n'est pas significatif : seule
   l'absence de `ev|all_zones_captured_none_lost` tranche (comme L3, le ring
   d'`e2_trace` contient `origins: generators replayed (6)`). Falsifié si :
   cette ligne `ev` apparaît.
5. **L5 E4a** installer `e4-v2-fire-upgraded`, lancer, RESUME. Attendu :
   `e2_err` contenant `origins: invalid tomb.world version`, aucun générateur
   tenu (`e1_zone ... pc=0` partout au premier boundary), aucune arme `staff`
   dans `e7_list`. Falsifié si : un générateur ou un staff réapparaît
   (mutation malgré le refus).
6. **L6 E5a** installer `e5-v2-pieces-taken`, RESUME. Attendu : même refus ;
   puis `e5_ready staff_stubs=4|unspawned=0|ice2=1|church_box=1` dans la
   première minute (porte d'entrée S2 §9 étape 1). Falsifié si : `staff_stubs`
   ≠ 4, `ice2=0` après la manche 1, ou `church_box=0`.
7. **L7 E5b + E6** nouvelle partie, session continue (une sauvegarde est
   refusée dès qu'un staff progresse, R8). Porter 3 pièces de deux staffs,
   fouiller l'eau, tuer un Panzer, abattre le biplan, aller à la table du
   gramophone et appuyer sur use. Attendu E6 : `e5_piece` avec 6 pièces `t`
   en même temps et `e6_cf` montrant les bits allumés ; E5 : `ev|mechz_killed|a=(x, y, z)`
   puis `e5_piece elemental_staff_fire|...|lower_staff=r@(x, y, z')` avec
   z' − z ≈ 32 (sol), `e5_plane biplanes=1|down=0` puis `biplanes=0`,
   `ev|biplane_down`, `e5_ice` qui perd un index par pièce trouvée ; E6 table :
   `e6_table near=1|use=1` et le `crafted` qui suit. `down=1` n'est jamais
   observable : `main_quest` supprime le biplan dans la frame du
   `ent_flag_wait("biplane_down")` (`O/zm_tomb_main_quest.gsc:728-741` :
   le `ent_flag_wait` rend la main puis playsound, fx sur les pièces et
   `delete` du véhicule et de son tag s'enchaînent sans wait), seul le notify
   instantané `ev|biplane_down` et la disparition du véhicule tranchent. Falsifié si :
   une pièce partagée retombe `w` après une autre prise, `vehicletype` jamais
   `biplane_zm`, z' − z hors 0..64, ou `e6_table near=1|use=1` vu sans
   réaction du stub (`crafted` inchangé) alors que les pièces requises sont
   tenues.
8. **L8 E3 + E4b + E7** session staff (feu de préférence) jusqu'au staff
   amélioré, tirer, passer en mode alternatif, puis foudre si possible.
   Attendu E3 : `e3_ammo` avec `staff_fire_upgraded_zm=c/s` et
   `staff_revive_zm=c/s` ; pools partagés si le stock de revive dépasse 3 ou
   bouge avec celui du staff (feu/air/eau), indépendants sinon ; foudre jamais
   couplée. E4b : écarts `gettime` entre `flag|chamber_entrance_opened`,
   `staff_fire_zm_upgrade_unlocked`, `e4_staff fire|ins=1`, `charged=1`,
   `up_owner=1` (durées stock de référence). E7 : `e7_list` en mode alt.
   Falsifié si (E3) : `staff_revive_zm` est absent de `e3_ammo` alors que le
   staff amélioré est tenu (le pickup stock donne les deux), qu'une valeur vaut
   `u`, ou que le revive bouge avec la foudre améliorée (ammoName couplé,
   S2 §8). Falsifié si (E4b) : une des étapes `chamber_entrance_opened` →
   `_upgrade_unlocked` → `ins=1` → `charged=1` → `up_owner=1` manque ou sort
   de l'ordre de S2 §7. Falsifié si (E7) : `staff_revive_zm` ou
   `staff_*_upgraded2_zm` apparaît dans
   `prim=` (il atteindrait les slots du core).
9. **L9 contrôle** une autre map (TranZit). Attendu : **zéro** ligne `sq_tomb_`
   ajoutée. Falsifié si : une ligne apparaît (la sonde ne serait pas confinée).

## 5. Vérifications faites (2026-11-11)

* **Après fusion de main `e733e41` (t_a034ead9, merge `83a4691`)** : schéma
  v9 (afterlife Mob) et couche craftables sous la sonde. Conflits additifs
  seulement (`mod/bundles.json` : sonde après `_savequit_tomb_power.gsc` puis
  le bloc craft/prison, 34 entrées dans `sq_maps` ; imports de
  `tools/test_roundtrip`). Fixtures régénérées en v9 (§2), `--check` OK.
  Build `bash tools/build_mod.sh --compile-gsc` : 6 fichiers parsés,
  `Finished with 0 warnings, 0 errors`, `fused 79 modules, 1068 functions
  into 6 files (193 renamed); verified`. `sq_maps.gsc` **154 351 o**
  `1ac00b74…7ed41`, `sq_runtime` 37 574 `08bd2d0c…9c28` ; `sq_b2w` 22 917,
  `sq_interface` 35 014, `sq_restore` 51 168, `sq_storage` 43 478 identiques à
  main `e733e41` (docs/INSTALL-BUNDLE.md). `sh tools/test_build_mod.sh
  --compile-gsc` : PASS. `tools/test_roundtrip` : 1037 OK, 0 skip (main 1031 ;
  liste des ids comparée : 0 perdu, 6 ajoutés, ceux de `tomb_probe_tests`).
  `script_budget --map zm_tomb --release build/mod/scripts`, listings 11-10 et
  11-11 : sans fs_game `demanded 7 (ours 6, third party 1) … margin 57`, avec
  `mods/DLC5` `demanded 25 (ours 6, third party 19) … margin 39`, refused 0 ;
  sortie identique (au chemin de `--release` près) à la même commande sur la
  release de main.

* **Après F1 (17:45, ring complet dans `e2_trace`)** : build
  `tools/build_mod.sh --compile-gsc` vert, `fused 69 modules, 904 functions
  into 6 files (132 renamed); verified`, 0 warning, 0 erreur. Nouveau
  `sq_maps.gsc` 109 939 o `b04b085a…9efb1` (`e2_trace` y passe par
  `tp_join(rt.trace)`, `_savequit_tomb_probe.gsc:338`) ; `sq_runtime`
  inchangé `199009b0…1a88`, les quatre autres identiques.
  `tools/test_roundtrip` : 937 OK, 0 skip, sondes comprises.
  `script_budget --listing …device-gsc-sha256-2026-11-11.txt --release
  build/mod/scripts --map zm_tomb --fs-game mods/DLC5` : `demanded 25
  (ours 6, third party 19), cap 64, loaded 25, refused 0, margin 39`,
  identique au run du 17:02. `tools/test_script_budget` 10 OK,
  `tools/test_mod_builtins` 35 OK, `tools/test_release_fusion` 13 OK.

* Build `tools/build_mod.sh --compile-gsc` (17:02) : 6 fichiers parsés,
  0 warning, 0 erreur, `fused 69 modules, 904 functions into 6 files (132 renamed)`.
  `sq_maps.gsc` 109 943 o `2c7d38bf…b5ff`, `sq_runtime.gsc` 36 910 o
  `199009b0…a883`, les quatre autres identiques à main (`sq_b2w` 22 917,
  `sq_interface` 34 874, `sq_restore` 50 740, `sq_storage` 43 190).
  `sh tools/test_build_mod.sh --compile-gsc` : PASS.
* Garde des builtins `tools/test_mod_builtins.py` 35 OK ; contrôle négatif : un
  appel `sq_bogus_builtin_probe()` injecté dans la sonde (copie) fait échouer
  le garde sur `_savequit_tomb_probe.gsc:50`.
* `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt
  --fs-game mods/DLC5 --release build/mod/scripts` sur 13 maps : 0 refus, marges
  35 (`zm_moon`), 36 (asylum, cosmodrome), 37 (factory, pentagon, prototype,
  sumpf, temple, theater), 39 (`zm_transit`, `zm_nuketown`, `zm_dierise`,
  `zm_tomb`) : identique au handoff de main `3eaac91`, aucun slot ajouté.
* `--release` remplace **tous** nos fichiers, `zzz_sq_*` compris : il ne voit
  donc pas une sonde résiduelle sur le téléphone. État modélisé sans
  `--release` (listing de référence, nos fichiers remplacés par les six de la
  release) : `zm_tomb` 25 demandés, marge **39** ; le même plus
  `scripts/zm/zzz_sq_diag.gsc` : 26 demandés, marge **38**. Le retrait de
  `zzz_sq_diag.gsc` rend donc le slot.
* Tests : `tools/test_roundtrip` 937 OK (931 de main + 6 de
  `tools/lib/tomb_probe_tests.py`). `GSCStorageTests.test_gsc_sources_emit_no_developer_prints`
  figeait `main.gsc` à 6 `level thread` : le pin passe à 7 et épingle la ligne
  exacte de la sonde (échec reproduit à 7 ≠ 6 avec l'ancien test).
* `tools/tomb_fixtures.py --check` : 4 fixtures identiques octet pour octet,
  tailles du tableau §2 relues.
* Déploiement : voir §6.

## 6. Déploiement

**Premier push (run 1, 2026-11-11 ~15:50)** : téléphone joignable sur
`192.168.1.134:40805`. Sauvegarde des six fichiers précédents (release
antérieure, `sq_maps` 84 549 o) dans le scratch du worker, puis `adb push` des
six fichiers vers `/sdcard/Emu/pluto_t6_full_game/scripts/zm/`, relus sur place
(tailles et sha256 identiques au build de ce moment). Ce build-là
(`sq_maps` 109 847 o `fc17825e…832f`, `sq_runtime` 36 918 o `20d5c645…8b41`)
est une itération **antérieure** au commit `71e59f8` : le téléphone ne porte
donc pas la release actuelle (§5).

**Résidu de sonde précédente** : `scripts/zm/zzz_sq_diag.gsc` (7 494 o, sonde
v7 `SQDIAG7` de la carte t_51da119b, sha256 `efc08e9f…7e186`). Elo a tranché :
elle doit être retirée, la sonde tomb la remplace (marge Origins 38 → 39, §5).

**Run 3 (2026-11-11 17:00-17:10) : téléphone injoignable.** `adb connect
192.168.1.134:40805` → `No route to host`, ping 100 % de perte, `ip neigh` =
`INCOMPLETE` (l'appareil n'est pas sur le LAN : écran éteint, Wi-Fi coupé ou
autre IP ; ce n'est pas un simple changement de port du débogage sans fil).
Ni le retrait ni le repush n'ont pu être faits. Commandes exactes, à lancer
depuis la racine du dépôt après `bash tools/build_mod.sh --compile-gsc`
(mises à jour par t_a034ead9 : `$A` vient du §3, le retrait est déjà fait au
run 5, les empreintes attendues sont celles du build local) :

```sh
R=/sdcard/Emu/pluto_t6_full_game   # $A : la définition du §3, rien d'autre
# 1. retrait de l'ancienne sonde (fait au run 5 ; -f : sans effet si absente)
$A shell rm -f $R/scripts/zm/zzz_sq_diag.gsc
$A shell ls $R/scripts/zm/                  # attendu : six sq_*.gsc + les tiers déjà là (listing 11-10 : reviveIconFIX.gsc), aucun zzz_sq_*
# 2. repush de la release actuelle
for f in build/mod/scripts/zm/sq_*.gsc; do $A push "$f" $R/scripts/zm/; done
# 3. relecture sur place, à comparer à `sha256sum build/mod/scripts/zm/sq_*.gsc`
$A shell "cd $R/scripts/zm && ls -l sq_*.gsc && sha256sum sq_*.gsc"
# attendu (fusion de main, §5) : sq_maps.gsc 154351 1ac00b74…, sq_runtime.gsc 37574 08bd2d0c…
$A shell grep -l sq_tomb_ $R/scripts/zm/*.gsc   # attendu : sq_maps.gsc seul
# 4. budget sur le listing vivant (lecture seule)
$A shell "cd $R && find scripts raw mods usermaps -iname '*.gsc' -exec sha256sum {} +" > listing-live.txt
python3 tools/script_budget.py --listing listing-live.txt --map zm_tomb --fs-game mods/DLC5
# attendu : demanded 25 (ours 6, ...), margin 39
```

**Run 5 (2026-11-11 ~17:25) : fait.** Le débogage sans fil a changé de port ;
`192.168.1.134:40805` refuse, l'appareil est joint par son nom mDNS
`adb -s adb-R3GL800KSKV-kwQgf5._adb-tls-connect._tcp` (`getprop
ro.product.model` = `SM-F971B`). Pour le protocole §3, remplacer
`-s 192.168.1.134:40805` par le numéro de série affiché par `adb devices -l`.

* Avant : `zzz_sq_diag.gsc` présent, sha256 `efc08e9f…7e186` (la sonde v7).
  `rm -f` rc 0 ; `ls .../scripts/zm/zzz_sq_diag.gsc` → `No such file or
  directory`. `scripts/zm/` = `reviveIconFIX.gsc` + six `sq_*.gsc` + les neuf
  dossiers `zm_*` (seul fichier supprimé).
* Repush des six fichiers de `build/mod/scripts/zm/` (commit `88c3b78`), relus
  sur place : tailles et sha256 identiques au local, fichier par fichier
  (`sq_b2w` 22 917 `be2b0553…`, `sq_interface` 34 874 `02e50b3b…`, `sq_maps`
  109 943 `2c7d38bf…`, `sq_restore` 50 740 `c4b1e154…`, `sq_runtime` 36 910
  `199009b0…`, `sq_storage` 43 190 `87213d8c…`).
* `grep -l sq_tomb_ scripts/zm/*.gsc` → `sq_maps.gsc` seul.
* Résidus : aucun `zzz_sq_*` nulle part sous `scripts`, `mods`, `raw`,
  `usermaps`. Les `zzz_*` restants sont des tiers (dossiers
  `scripts/zm/zm_*/zzz_protoround|zzz_zm_roundfix`, `mods/DLC5/scripts/zm/zzz_dlc5_*`
  etc., `usermaps/zm_moon/.../zzz_zm_moonroundhud.gsc`) ; les seuls `*sq_*` hors
  nos six sont `mods/DLC5/maps/mp/zm_temple_sq_{oafc,std}.gsc` (quête Shangri-La).
* Budget sur le listing vivant (66 fichiers,
  `research/evidence/script-cap/device-gsc-sha256-2026-11-11.txt`) :
  `--map zm_tomb --fs-game mods/DLC5` → `demanded 25 (ours 6, third party 19),
  cap 64, loaded 25, refused 0, margin 39`.

**Après F1 (2026-11-11 17:45) : le téléphone est en retard.** Le `sq_maps.gsc`
déployé au run 5 (109 943 o `2c7d38bf…b5ff`) date d'avant le correctif F1 —
l'`e2_trace` y logge encore la dernière note seule.

**Après la fusion de main (t_a034ead9) : le retard est aussi de schéma.** Le
téléphone porte toujours le build du run 5, schéma v8 ; les fixtures sont
désormais v9 et ce build les refuse toutes (§2). La release à pousser avant
tout lancement L1-L9 est celle du §5 « Après fusion de main » : **cinq
fichiers sur six changent** par rapport au run 5 (`sq_b2w` seul inchangé,
`be2b0553…`), dont `sq_maps` 154 351 o `1ac00b74…`. Commandes : le bloc du
run 3 ci-dessus, puis l'étape 0 du §2. Aucun déploiement n'est fait par cette
carte.

## Unverified

* Que `sq_maps` à 154 351 o (fusion de main ; 109 943 o au run 5) charge sur
  T6Requiem 2.3 (préalable 0) : le plus gros objet prouvé au chargement fait
  38 Ko (`research/RECON.md`, Unverified).
* Que lire `codegetworldclientfield` sur les clientfields listés ne lève rien
  sur le guest (ce sont ceux que l'adaptateur lit déjà).
* La tolérance z du Panzer (L7) et la détection du biplan par `vehicletype`.
* Que la sonde ne coûte pas de frame perceptible (tick 0,5 s, lignes sur
  changement seulement) ; non mesuré.
* Pas de test offline exécutant la sonde : ses boucles exigent une VM
  (`tools/lib/gsc_offline.js` ENGINE_ONLY). Elle n'est vérifiée que par
  gsc-tool, le garde des builtins et le lint statique de
  `tools/lib/tomb_probe_tests.py` (aucun builtin d'écriture, aucun `notify`,
  aucune affectation `level.*` hors `level.sq_tomb`, préfixe `sq_tomb_`, aucune
  référence `maps\`), chaque règle montrée mordante sur une copie mutée. Les
  fixtures sont relues par le contrat Python **et** par le store GSC réel ;
  elles ne sont pas rejouées offline (v2 sans implémentation, rejeu v1 couvert
  par `tools/lib/tomb_tests.py`).
* Le jeu n'a pas été lancé après le repush du run 5 : le chargement réel des
  six fichiers et la première ligne `sq_tomb_` restent à voir (lancement 1).
