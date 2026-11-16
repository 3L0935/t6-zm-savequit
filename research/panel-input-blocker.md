# Android startup panel blocker audit (2026-11-03)

Baseline: `b24efde`; branch: `fix/panel-input`. No runtime code change,
deployment, phone access or runtime acceptance. This note owns this follow-up;
`startup-panel-input.md` describes the earlier timeout-removal experiment.

## Verified project-source findings

These are shared GSC source findings, not Android aarch64 or PC x86 engine
findings. The supplied incident summaries are not locally inspected log files.

- **Correction (2026-11-16, audit §3.3):** `resume_if_saved()` had no caller in
  `mod/` and was deleted as dead code; nothing sets `startup_pending = 1` now.
  The bullet below is the state at the time of this note.
- `_savequit_provider.gsc:101-112`: only `resume_if_saved()` sets
  `startup_pending`. It requires availability, no disabled/failed flag, intent
  `none`, an undecided gate and a committed row. Explicit launch intent `resume`
  returns at line 105 without scheduling a panel. Existing
  `test_startup_only_after_success_and_not_with_launch_intent` covers this
  behaviour. It does not establish the affected launch's cached intent.
- `_savequit_provider.gsc:118-147`: pending, entered, successful restore and a
  living first player precede opening. Pending is consumed before checking an
  existing panel or looking up the save row. Those branches can also prevent
  opening. `main.gsc:44-53` must actually reach `startup_tick()` for any of this
  to run. The supplied restore-complete trace alone cannot distinguish these
  conditions or establish execution of the entry loop.
- `_savequit_hud.gsc:204-219`: ownership and liveness guard the polling loop;
  `read_buttons` (line 300) dispatches use/melee/frag/aim/attack to the five
  requested builtins. `_savequit_input.gsc:83-108` emits on a new press, clears
  held state on release, and repeats only navigation. A held-at-open button is
  suppressed until release. The source contains no round-gate predicate here.
- `_savequit_diag.gsc:15-34`: the trace retains only eight entries. Absence of
  an old opening tag alone is not proof the opening call never ran.
- `git diff 71ca664 b24efde -- mod/`: the input module and engine entry loop
  are unchanged; the HUD loop adds only two diagnostic notes. Startup's
  predicate chain is unchanged. These changes alone do not identify a new
  failed predicate in the reported later run.
- `_savequit_provider.gsc:30-34,151-166` retains a 30000 ms default timeout.
  `_savequit_hud.gsc:209` invokes `_savequit_panel::keep_warning_open`, which
  refreshes the timestamp while reading warnings. No deadline was removed.

## Offline coverage produced

The earlier deadline test checked source text and BACK, but never called the
actual timeout function. The harness now exposes `timeout` and a synthetic
warning fixture. Two behavioural tests execute the real provider/HUD/model:

- Still open at 29999 ms; closed at 30000 ms; current intent and persisted
  next-launch intent unchanged.
- Warning polling refreshes the deadline past the original expiry; BACK returns
  to choice; a fresh 30000 ms interval closes it without changing intent.

Existing tests exercise deferred opening after simulated restore success,
release/press navigation and confirmation before the gate returns, held-at-open
suppression, and BACK closing immediately. Button values, player liveness,
restore-complete fixture and VM scheduling remain mocked. These checks do not
reproduce either device incident or prove runtime input delivery.

## Unverified

Inspected Android log: `/tmp/opencode/logs/t6requiem_log.txt`, SHA-256
`9818c29d08d449230cb4bdf956f15e9ef93294eb919621c8c0b239187b002781`.
Lines 6168-6248 record module loading, including `main.gsc` with init and the
diag/flush/getfunction probes. No `sq_diag_trace`, `provider:`, `map_start:`,
`panel:` or `sq_intent` record was found. The file does not establish loaded
bytecode identity for either reported build or the cached launch intent.

Neither incident has an established root cause. In particular explicit launch
`resume`, stale ownership, missing metadata, stopped scheduling and zero raw
button reads are alternatives, not conclusions. No speculative runtime patch
was applied, as requested.

Next three experiments for a separately authorized device run:

1. Hash the loaded scripts against both source builds; capture cached intent,
   pending/entered/restored/disabled/restore_failed, first-player liveness,
   provider/HUD ownership and save-row existence on the first post-restore
   entry-loop iteration. Use a bounded one-shot `diag::note` record, not prints.
   This identifies the exact failing startup predicate or missing iteration.
2. On the visible-panel build, record one bounded sample of session/tick,
   bindings size and raw five-button values before/after release and press;
   compare with emitted events. Use the existing trace transport, preserving
   the eight-entry limit. This separates missing polling, absent engine reads
   and debounce suppression without changing the bindings speculatively.
3. After the evidenced correction, repeat a held-round scenario and successful
   restore, then measure 30-second expiry, warnings refresh and BACK on PC and
   Android. Capture the full trace before it rolls over and verify intent and
   save markers remain unchanged on expiry/BACK.

Validation output: `research/evidence/panel-input-blocker/`.
`tools/test_roundtrip`: 303 tests passed; `python3 tools/test_mod_builtins.py`:
27 passed; `tools/build_mod.sh --compile-gsc --output build/panel-input-audit`:
exit 0, 37 compiled sources (gsc-tool 1.6.2.364); `git diff --check`: clean.
