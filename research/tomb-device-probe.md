# Origins : sonde E1-E7, fixtures et protocole de neuf lancements

Propriétaire : coder, carte t_f25f8235, 2026-11-11. Protocole en français (demande
de la carte). Ce fichier possède la sonde `mod/_savequit_tomb_probe.gsc`, le
générateur `tools/tomb_fixtures.py` et `tools/lib/fixtures/tomb/*.json`.
Mesures : E1-E2 de [tomb-generators-staffs.md](tomb-generators-staffs.md) §9,
E3-E7 de `research/tomb-staffs-s2.md` §14. **Ce second document n'est pas dans
main** : il vit sur `wt/t_1426f1e7` (commit `95a6621`), lu via `git show`.

## 1. La sonde

* Un fichier source fusionné dans `sq_maps` (`mod/bundles.json`) : **aucun slot
  ajouté**, 6 fichiers livrés. Démarrée par `main.gsc` `init()`
  (`level thread ..._tomb_probe::start()`), elle rend la main immédiatement si
  `mapname != zm_tomb`, ou si le dvar `sq_tomb_probe` vaut `"0"` (non déclaré =
  `""` = active).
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

| Topic | Mesure | Moment | Contenu |
|---|---|---|---|
| `e1_launch` | E1 | start, boundary | `mapname`, `ui_gametype`, `ui_zm_mapstartlocation`, `g_gametype`, clé de registre retenue, id d'extension |
| `e1_zone` (x6) | E1 | start, boundary | par générateur : `pc cont att tgt init` (ent_flags), `prog last`, clientfields `state bar hud crystal smoke` |
| `e1_level` | E1 | start, boundary | les 9 flags générateurs, `packapunch_anim`, `hud_all`, `total`, `rtarget`, `mechz_left`, `next_mechz`, `ee_step` |
| `e2_locks` (x6), `e2_pap` | E2 | boundary + changement après restore | `is_locked` de chaque machine, machine aléatoire et boîte ; `trigger_off` du PaP, `power_on`, `all`, `lost`, `anim` |
| `e2_report`, `e2_err`, `e2_trace` | E2 | changement | rapport de restore (`restored/skipped/unsupported`), `level.sq_error`, dernière note du ring diag |
| `ev` | E2, E5 | notify | `all_zones_captured_none_lost`, `zone_captured_by_player`, `mechz_killed` (origine), `player_teleported` (enum), `biplane_down`, `staff_piece_capture_complete` |
| `flag` | E2, E4 | changement | ~50 flags (générateurs, porte, gramophone, puzzles, unlock, `_enabled`, `charger_ready_n`, `teleporter_building_n`), horodatés |
| `e3_ammo` | E3 | changement | arme courante + `clip/stock` de chaque arme `staff*` tenue (dont `staff_revive_zm`) |
| `e4_staff` (x4) | E4 | changement | chargeur : `ins charges charged full`, `up_owner`, `staffs_charged` |
| `e5_piece` (x5) | E5, E6 | changement | chaque pièce des 4 staffs et du gramophone : `w` monde, `r@origine` révélée, `t` prise, `h` tenue, `c` craftée |
| `e5_ice`, `e5_plane`, `e5_ready` | E5 | changement | tableau de fouille (index, `zone_substr`, misses), biplan (`vehicletype biplane_zm`, `biplane_down`), porte d'entrée du pipeline S2 §9 étape 1 |
| `e6_cf`, `e6_held`, `e6_table` | E6 | changement | bits HUD des pièces + compteurs, disques, `quest_state1-4`, `staff_player1` ; pièce portée ; joueur à la table du gramophone + touche use |
| `e7_list` | E7 | changement | `getcurrentweapon`, `getweaponslistprimaries`, `getweaponslist` verbatim |

## 2. Fixtures

`tools/tomb_fixtures.py` construit 4 sauvegardes complètes (schéma v8, banque
layout 2) avec le contrat du store (`tools/lib/savequit_contract.py`).
`--check` régénère et compare octet pour octet. Spawn = struct
`initial_spawn_points` 1 du mapents (`2752 5504 -340`, ents sha256
`3085e6c9…69de9`). Clé : `7_zm_tomb_8_zclassic_4_tomb` (`--location` si E1
mesure autre chose que `tomb`).

| Fixture | Mesure | Payload | `power` | Chunks | Attendu sur le build actuel |
|---|---|---|---|---|---|
| `e2-six` | E2 | 1150 o | 225 o | 2 | rejeu des six, PaP, notify `all_zones_captured_none_lost` |
| `e2-six-lost` | E2 | 1149 o | 224 o | 2 | rejeu des six, **pas** de notify |
| `e4-v2-fire-upgraded` | E4 | 1183 o | 228 o | 2 | refus avant mutation : `origins: invalid tomb.world version` (le parseur v1 strict refuse v2, `_savequit_tomb_format.gsc:79`) |
| `e5-v2-pieces-taken` | E5 | 1150 o | 224 o | 2 | même refus |

Le format v2 suit S2 §11 ; l'ordre des chiffres de `parts` (haut×9 + milieu×3 +
bas) est ma lecture, le module de format S2 la fixera. **E4 et E5 complets
exigent le code S2** : sur ce build, ces fixtures mesurent le refus nommé sans
mutation (E4a/E5a), la sonde mesure en jeu libre les préconditions des
neutraliseurs et les durées stock (E4b/E5b).

Installer une fixture (application arrêtée, écriture validée par elo) :

```sh
A="adb -s 192.168.1.134:40805"; R=/sdcard/Emu/pluto_t6_full_game; APP=com.t6requiem.bo2arm
$A shell am force-stop $APP
$A pull $R/players/config_zm.cfg cfg-before.cfg          # sauvegarde, à garder
python3 tools/tomb_fixtures.py --install cfg-before.cfg --fixture e2-six --out cfg-e2-six.cfg
$A push cfg-e2-six.cfg $R/players/config_zm.cfg          # ÉCRITURE
# retour arrière : $A push cfg-before.cfg $R/players/config_zm.cfg
```

## 3. Lecture des logs

```sh
adb -s 192.168.1.134:40805 shell grep sq_tomb_ /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log
adb -s 192.168.1.134:40805 shell grep -E "sq_maps|NOT loaded|script error" /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt
```

Mod actif lu le 2026-11-11 : `mods/active_mod.txt` = `DLC5`. Avant chaque
lancement, noter `adb ... shell wc -l .../mods/DLC5/games_mp.log` (N) : les
lignes du lancement sont après N (`seq` repart de 1 à chaque carte).

## 4. Neuf lancements, dans l'ordre

0. **Préalable** (tous) : t6requiem_log contient `loaded` pour les six `sq_*.gsc`
   et aucun `NOT loaded`. Falsifié si : `sq_maps` absent ou `NOT loaded` → stop,
   rien d'autre n'est mesurable (sq_maps fait 109 847 o, le plus gros objet vu
   charger sur 2.3 fait 38 Ko).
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
   tout à 1 ; `e2_pap trigger_off=1|power_on=0` (ou `u` si l'entité n'a jamais
   été coupée). Falsifié si : une zone non rejouée déverrouillée, ou `e2_err`
   non vide.
3. **L3 E2 six** installer `e2-six`, lancer, RESUME. Attendu : `ev|all_zones_captured_none_lost`,
   `flag|all_zones_captured=1`, `flag|power_on=1`, `e2_pap trigger_off=0|power_on=1|all=1|lost=0|anim=6|hud_all=1`,
   six `e2_locks pc=1` tout à 0, `e2_trace origins: generators replayed (6)`.
   Utiliser le PaP une fois. Falsifié si : une de ces valeurs manque ou diffère.
4. **L4 E2 lost** installer `e2-six-lost`, lancer, RESUME. Attendu : comme L3
   mais `lost=1`, `flag|generator_lost_to_recapture_zombies=1` **avant**
   `flag|all_zones_captured=1` (seq plus petit), et **aucune** ligne
   `ev|all_zones_captured_none_lost`. Falsifié si : cette ligne apparaît.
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
   z' − z ≈ 32 (sol), `e5_plane biplanes=1|down=0` puis `down=1`,
   `ev|biplane_down`, `e5_ice` qui perd un index par pièce trouvée ; E6 table :
   `e6_table near=1|use=1` et le `crafted` qui suit. Falsifié si : une pièce
   partagée retombe `w` après une autre prise, `vehicletype` jamais
   `biplane_zm`, ou z' − z hors 0..64.
8. **L8 E3 + E4b + E7** session staff (feu de préférence) jusqu'au staff
   amélioré, tirer, passer en mode alternatif, puis foudre si possible.
   Attendu E3 : `e3_ammo` avec `staff_fire_upgraded_zm=c/s` et
   `staff_revive_zm=c/s` ; pools partagés si le stock de revive dépasse 3 ou
   bouge avec celui du staff (feu/air/eau), indépendants sinon ; foudre jamais
   couplée. E4b : écarts `gettime` entre `flag|chamber_entrance_opened`,
   `staff_fire_zm_upgrade_unlocked`, `e4_staff fire|ins=1`, `charged=1`,
   `up_owner=1` (durées stock de référence). E7 : `e7_list` en mode alt.
   Falsifié si (E7) : `staff_revive_zm` ou `staff_*_upgraded2_zm` apparaît dans
   `prim=` (il atteindrait les slots du core).
9. **L9 contrôle** une autre map (TranZit). Attendu : **zéro** ligne `sq_tomb_`
   ajoutée. Falsifié si : une ligne apparaît (la sonde ne serait pas confinée).

## 5. Vérifications faites (2026-11-11)

* Build `tools/build_mod.sh --compile-gsc` : 6 fichiers parsés, 0 warning,
  0 erreur, `fused 69 modules, 904 functions into 6 files (137 renamed)`.
  `sq_maps.gsc` 109 847 o `fc17825e…832f`, `sq_runtime.gsc` 36 918 o
  `20d5c645…8b41`, les quatre autres inchangés.
* Garde des builtins `tools/test_mod_builtins.py` 35 OK ; contrôle négatif : un
  appel `sq_bogus_builtin_probe()` injecté dans la sonde (copie) fait échouer
  le garde sur `_savequit_tomb_probe.gsc:50`.
* `tools/script_budget.py --release` : identique à main sur 23 cas (voir
  carte), Origins+DLC5 = 25 demandés, marge 39.
* Déploiement : voir §6.

## 6. Déploiement (fait le 2026-11-11)

Téléphone joignable sur `192.168.1.134:40805`. Sauvegarde des six fichiers
précédents (release antérieure, `sq_maps` 84 549 o) dans le scratch du worker,
puis `adb push` des six fichiers de `build/mod/scripts/zm/` vers
`/sdcard/Emu/pluto_t6_full_game/scripts/zm/`. Relu sur place : tailles et
sha256 identiques au build local (six sur six). `sq_tomb_` n'apparaît que dans
`scripts/zm/sq_maps.gsc` ; `games_mp.log` contient 0 ligne `sq_tomb_`.

Résidu de sonde précédente : `scripts/zm/zzz_sq_diag.gsc` (7 494 o, sonde v7
`SQDIAG7` de la carte t_51da119b, sha256 `efc08e9f…7e186` = `zzz_sq_diag_v7.gsc`
de `7b6de0f`). **Laissé en place** : c'est l'instrument d'une autre campagne
encore non jouée (0 ligne `SQDIAG7` dans le log), ce n'est pas une version de
cette sonde, son préfixe ne collisionne pas, et il coûte 1 slot (Origins+DLC5 :
marge 38 au lieu de 39). Pour le retirer : `adb -s 192.168.1.134:40805 shell rm
/sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_diag.gsc` (décision d'elo).

## Unverified

* Que `sq_maps` à 109 847 o charge sur T6Requiem 2.3 (préalable 0).
* Que lire `codegetworldclientfield` sur les clientfields listés ne lève rien
  sur le guest (ce sont ceux que l'adaptateur lit déjà).
* La tolérance z du Panzer (L7) et la détection du biplan par `vehicletype`.
* Que la sonde ne coûte pas de frame perceptible (tick 0,5 s, lignes sur
  changement seulement) ; non mesuré.
* Pas de test offline exécutant la sonde (ses fonctions ne sont vérifiées que
  par gsc-tool et le garde des builtins) ; relecture GSC des fixtures non faite,
  seule la relecture par le contrat Python l'est.
