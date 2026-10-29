# PC round source recovery

Recovered on 2026-10-29 for forge after the historical worktree disappeared.
Owner: ghost. This note supplements `gsc-sources.md`; no runtime report is changed.

## Reproduction and verification

From the repository root:

```sh
python3 tools/gsc_sources.py \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output /home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/patch_zm.ff
```

Exit 0: `199 scripts; 0 errors`. Evidence root:
`/home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered`.
The manifest and logs retain input identity, tool commands and extraction checks.
No game launch or deployment occurred.

Paths relative to that root and SHA-256:

| Artifact | SHA-256 |
|---|---|
| `raw/patch_zm/maps/mp/zombies/_zm.gsc` | `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |
| `source/patch_zm/maps/mp/zombies/_zm.gsc` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `assembly/patch_zm/maps/mp/zombies/_zm.gscasm` | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |

All three match the historical identities in `gsc-sources.md`.
Fresh `gsc-tool -m parse -g t6 -s pc -y` on the recovered source exits 0,
reporting `parsed t6/_zm.gsc`.

## Exact PC x86 source names

Line numbers refer to the source digest above, from PC game-data bytecode.

| Concern | Exact names and source evidence |
|---|---|
| Remaining spawn budget | `level.zombie_total`: initialized at 844; assigned through `level.max_zombie_func` at 2947; decremented at 3061. The default callback is `::default_max_zombie_func` at 2943. |
| Budget calculation inputs | `level.zombie_vars["zombie_max_ai"]` at 2926, `level.round_number` at 2927, `level.zombie_vars["zombie_ai_per_player"]` at 2939–2941. |
| Speed | `level.zombie_move_speed`: initialization at 904–909, round-end assignments at 3504/3506. Multiplier keys are `zombie_move_speed_multiplier_easy` and `zombie_move_speed_multiplier`. |
| Spawn delay | `level.zombie_vars["zombie_spawn_delay"]`: default 2.0 at 863, initialization adjustment at 914–923, spawning wait at 3066, round-end adjustment at 3496–3501. |
| Between-round wait | `level.zombie_vars["zombie_between_round_time"]`: default 10 at 872; read by `round_over` at 3363. |

In `round_think`, delay and speed updates precede `level.round_number++`
at 3508. These are static source observations, not runtime scheduling evidence.

## Unverified

Android equivalence and runtime restore behavior are outside this recovery.
The next checks remain the existing project experiments: PC hook scheduling,
map callback overrides, and Android script/runtime parity.
