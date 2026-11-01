# Plan — 2e vague Android (2026-11-01)

Décisions d'elo, ordre imposé. Base `main`, un lot à la fois, merge avant le
lot suivant. Les briefs complets vivent dans les tasks Kanban ; ce fichier fixe
l'ordre, les dépendances et le protocole de vérification pour qu'aucune décision
ne reste dans une conversation.

## Prérequis (défauts téléphone, avant la vague)

| Task | Sujet | État |
|---|---|---|
| `5371f1a5` | revue du panneau de démarrage (fermeture 10 s) | relancée |
| `e8476988` | map_restart auto après « nouvelle partie » (2 P1 de revue) | relancée |
| `0f349b49` | panneau : agencement + thème BO2 (wip `466ad1e`) | relancée |
| `a4d1ec70` | save de frontière : mesurer puis réduire le blocage | relancée |
| `fe096315` | bloquer le spawn pendant le panneau (`start_zombie_round_logic`) | après les 3 code ci-dessus |

`8ed2833e` (recette Android de bout en bout) et `e7a3f5fd` (sonde tactile
E3/E2) restent bloquées sur un geste humain : ne pas les relancer sans elo.

## Vague, dans cet ordre

1. **Garde solo/local zombies** — SPEC §1.0, dans `_savequit_main.gsc::arm`,
   avant `level.sq_armed = 1` : un seul client, pas de session en ligne, gametype
   zombies. Refus = un motif, aucun hook, aucun dvar touché.
2. **Conformité power avant la phase irréversible** — un désaccord power
   prévisible doit refuser proprement (pas d'`exitlevel`, pas de lobby, save
   intacte) et jamais après `rt.restore_irreversible = 1`.
3. **Discriminant de zone** — Town/Farm/Bus Depot/Diner chargent `zm_transit` :
   même `mapname`, même slot. Trouver un discriminant observé ; l'empreinte de
   portes ne discrimine pas. Alimente le champ `zone` et la clé de save §7.2.
4. **Adapter générique** — toutes les maps : round, scoreboard, armes, perks,
   équipement, position, portes, debris, scalaires de spawn. Ordre de
   restauration repris du time bomb (`research/buried-time-bomb.md`).
5. **NukeTown + Die Rise** — placement observé des machines et du PaP
   (emplacement, origine, manche), jamais rejoué.
6. **Moon** — perk alternée Speed Cola/Juggernog enregistrée ; temps écoulé et
   force des zombies : levier prouvé ou limite nommée et refus explicite.
7. **Buried** — géant (famille portes/debris), ancre de la sorcière (manche
   d'arrivée), time bomb comme référence d'ordre.
8. **MotD + Origins** — avion pris = map allumée ; générateurs par zone, staffs
   construits/améliorés.
9. **Craftables partiels** — état par buildable (pièces insérées, pièces
   portées) ; build non fini = pièces rendues à l'inventaire.
10. **Inventaire DLC5** — extraire les paquets du port (OAT Unlinker +
    gsc-tool), lister par map l'état à capturer. Aucune mémoire de BO1.
11. **DLC5 mécaniques** — Der Riese (3 téléporteurs), Kino (téléporteur avant
    PaP), slots de perks Shangri-La/Shi No Numa : restaurer la position courante
    de la chaîne, pas la présence de la machine.

Dépendances : 2, 3 et 4 supposent 1 mergée ; 5 à 8 supposent 4 ; 9 est
indépendant ; 11 suppose 10.

## Vérification (chaque lot)

`timeout 600 tools/test_roundtrip`, `tools/test_input_probe`,
`tools/test_build_mod.sh`, `python3 tools/test_mod_builtins.py`,
`python3 tools/test_install_savequit.py`, puis
`bash tools/build_mod.sh --compile-gsc` sans warning.
Aucune revendication appareil sans les lignes `sq_diag_map`, `trace`, `warn`,
`skipped`, `doors` et `SQDIAG door[...]` du log.

## Modèles

Code `codex/gpt-6.1-terra` (repli `gpt-6.1-sol`), revue `codex/gpt-6.1-sol`,
merge/doc `codex/gpt-6-luna`. Jamais `gpt-5.6-sol` ni `gpt-5.6-terra`.
