# Map-entry marker observer: runbook only

This standalone probe reads `t6sq_map_entry_marker`, records its value with
`logprint`, writes `sq_probe_written` with `setdvar`, and logs the write. It
has no restart action, callback, thread, command execution or production
scripts. This marker is independent of `sq_intent` and save storage. No result
is assumed to survive a map restart.

## Prepare offline

1. Run `python3 tools/probe/map-restart-observer/check.py`. It fails unless the
   complete set of GSC files in this source directory is exactly the reviewed
   standalone source, byte for byte. Do not add production scripts or other
   loose scripts to the test environment.
2. Run `tools/build_mod.sh --source tools/probe/map-restart-observer --output build/map-restart-observer --compile-gsc`.
   Inspect `unzip -l build/map-restart-observer/mod.iwd`: it must contain exactly
   `scripts/zm/zzz_sq_restart_observer.gsc`. Record source and package hashes.
   Re-run the guard immediately before any eventual deployment. Verify that no
   other custom scripts or packages load in the isolated lab; otherwise stop.

## Future authorized experiment

1. Obtain the separate authorization needed for the lab, device, deployment,
   process and operator actions. Back up configuration, saves and scripts; use
   an isolated offline profile. Record build/device, package hashes, log path,
   and the established external command transport and its prior evidence. If
   a transport for one external `map_restart` command is not already proven on
   the target, stop at this runbook; do not invent or test a transport here.
2. On a fresh map entry, capture the `SQMAPENTRY before=[...]` and
   `SQMAPENTRY wrote=sq_probe_written` lines. The isolated lab config must declare `seta t6sq_map_entry_marker "sq_probe_initial"`
   before launch; confirm it appears exactly once. This lab declaration is not
   installed by the production installer. Start a 60-second timer at the fresh
   map entry and record both lines before it expires. If either line is missing
   at the deadline, stop collecting and do not send a restart command. Both lines
   must be recorded before proceeding. If either line is absent, stop; there is no
   automatic retry. The write line confirms script execution, not persistence.
3. The operator sends **exactly one** `map_restart` command through that proven
   external transport. No loop, retry, GSC counter or marker triggers it. Capture
   the next entry's `before` line and compare to `sq_probe_written`, together
   with a continuous timestamped log and recording. Empty, reset, absent or
   inconclusive observations are not survival evidence. Start a second 60-second
   timer immediately when the command is sent. At that deadline the operator
   stops the log collection and marks a missing entry inconclusive; do not retry
   or send another command or process input. The timers bound observation only;
   the single external action and restart-free script provide the anti-loop
   safeguard independently of marker survival.
4. Stop observation without hot-removing a loaded script. Restore the lab
   backup only under separately authorized procedures. Preserve raw logs,
   command transcript, timestamps, build identity and package hashes.

An external console command does not establish the behavior of the GSC builtin
`map_restart(1)`. This probe tests only its dedicated marker over a map restart. It cannot prove
`sq_intent` persistence, a process-restart guarantee, save durability, or game
acceptance. If logs are unavailable, do not infer a result.
