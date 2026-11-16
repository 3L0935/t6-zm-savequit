# Persistence route: what is proven, what is missing, and the probe that closes it

Owner: card `t_b26aceda`, 2026-11-14. Read-only work: repo, previous evidence
files, one `adb` attempt against the phone. No game launched, no phone file
written (`mod/` untouched). This file claims its own name; `notes/STATUS.md`
is edited by other cards and is not touched here.

Acceptance criterion of the card: **on the phone, a save survives a full app
relaunch.** This file says exactly how far the evidence goes, and ships the
instrument that closes the last step (`tools/probe/android-persist/`).

## 1. The route, settled

The card named two candidates. Static tracing plus the 2026-10-29 phone run
settle it:

| Candidate | Status | Evidence |
|---|---|---|
| A. `cmdexec` → Cbuf → `seta` → `writeconfig` | **Demoted.** Works on PC, unreliable on the port: the first pair of a run applied, a second pair in the same run did not, and a 20-key `;` batch was rejected with no script error. `writeconfig` is not a builtin there. | `research/android-port.md` §"Persistence on the port", items 3–4; guest chain `0x90b9bc` → `0x90b82c` in `research/RECON.md` |
| B. a writer for an already-declared saved dvar (`setsaveddvar`, flag `0x1000`) | **Superseded by its own prerequisite, met a simpler way.** The port's `setdvar` on a key that already exists with the archive bit (i.e. declared by a `seta` line in `players/config_zm.cfg`) is written by the engine itself (`CL_WriteUserConfigIfModified`, guest `0x10203d0`). No console command, no `writeconfig`, no per-command 1022-byte cap. | `research/android-port.md` §"Persistence on the port", item 4: `g_banIPs` → config, `t6sq_probe_key` (declared, empty) → config, `t6sq_ghost` (never declared) → **absent** |

So the route under test is: **declared archived key + `setdvar` + the engine's
own dirty-config flush.** That is also the production route: the installer
declares the pool (`tools/lib/savequit_contract.py`, `install_declarations()`,
applied by `tools/install_savequit.py`), and
`mod/_savequit_store.gsc` writes with `setdvar` only (`apply()`, `:246-251`).

**Consequence for the acceptance criterion:** if this route round-trips on the
phone, a real save round-trips, because a save is 304 declared keys written by
the same call. No native patch is justified by anything found so far.

## 2. What is already proven (and what it does not cover)

1. **The write half, on the phone, 2026-10-29** — one solo map, then the config
   contains the values for the declared keys, and the undeclared one is absent
   (`android-port.md`, above).
2. **The file survives and is re-emitted by the engine, 2026-11-11** — after the
   T6Requiem `2.3` install at 12:03, the engine rewrote `players/config_zm.cfg`
   at 12:56 and the rewritten file still holds the six real saves (v5–v7) with
   their marker digests intact, plus a 1023-character probe value on a
   1043-byte line (`research/save-bank-extension.md` §2, audit
   `research/evidence/save-bank-extension/config-audit-2026-11-11.txt`, config
   sha256 `450bd6ab…f58c`). The writer emits what is in memory, and the only way
   those values were in memory is the boot read of this file.
3. **The engine's bounds** — 1023 characters per value (`CleanDvarValue`, guest
   `0x6428a4` / PC `0x83cf3a`), 8191 per GSC string (`Scr_EvalPlus`, guest
   `0x920ebc`). Same file §1.
4. **The route is the only one** — `openfile`/`freadln` are stubs on the port
   (shared handler `0x3941cc`) and T6 has no write builtin at all
   (`notes/STATUS.md` §Persistence, first paragraph).

What none of that measures: **a process reading back its own write.** Point 2 is
an inference from an artifact produced by a *later* process (the engine's own
config writer), not a logged `getdvar` in a fresh process. That gap is small but
it is the one the criterion is about, and it is cheap to close.

## 3. The instrument (delivered with this card)

`tools/probe/android-persist/` — a two-launch probe on the settled route:

- `zzz_sq_persist.gsc` — phase chosen by a declared key, so one compiled file
  serves both launches. Writer stamps a fixed nonce (`k9w3-persist-v1`), a
  1020-character value and `phase=w` (last, so a truncated run cannot look
  complete). Reader compares what it reads to the nonce it was built with and
  records `MATCH`/`MISSING`/`OTHER:<value>` plus the length it saw of the long
  value. It never writes the nonce: a `MATCH` can only come from the config
  reloaded at startup. One guard matters: the writer also sets `sqp_p_mem`,
  which is deliberately **not** declared, so it lives in memory and dies with
  the process — a second level load in the same process sees it and stays
  silent instead of reading back its own write.
- `prepare.py` — prepends the six `seta t6sq_p_* ""` declarations to a copy of
  the pulled config, byte-preserving and idempotent, and refuses a copy where a
  probe key already holds a value (that would confound the verdict). This is the
  step the `t6sq_ghost` failure mode requires and is easy to skip by hand.
- `check.py` — turns the pulled config into `PASS` / `FAIL` / `INCONCLUSIVE`
  with an exit code, so the verdict is not a matter of reading 800 `seta` lines.
- `tests.py` — 18 offline tests: every key the script touches is declared, no
  console route sneaks back in, `prepare.py` is idempotent and preserves all
  original bytes, and each verdict path (pass, write-side failure, not-reloaded,
  truncated value, dirty pre-state, reader never ran) is pinned.
- `README.md` — the runbook: exact `adb` commands, what to expect after launch
  1 (`INCONCLUSIVE`, phase `w`), what a green result means, and the restore.

Verified offline on 2026-11-14 in this worktree:

```
python3 tools/probe/android-persist/tests.py           -> Ran 18 tests ... OK
gsc-tool -m parse -g t6 -s pc                          -> parsed
gsc-tool -m comp  -g t6 -s pc                          -> 1798 B, magic 80 47 53 43 0d 0a 00 06
   (the port's expected bytecode header, research/android-port.md §"Compiled format confirmed locally")
strings on the bytecode                                -> six t6sq_p_* keys, sqp_p_mem, the nonce
```

The probe is **not** run: see §4.

## 4. Why the phone run did not happen on 2026-11-14

The phone is on the LAN and its adb daemon is up, but this host is no longer
trusted by it:

```
$ adb mdns services
adb-R3GL800KSKV-kwQgf5  _adb-tls-connect._tcp  192.168.1.134:33103
$ nc -z -w3 192.168.1.134 33103            -> open
$ adb connect 192.168.1.134:33103          -> failed to connect
$ (server log) tls_connection.cpp:291 [client]:
    Post-handshake SSL_peek failed [SSLV3_ALERT_CERTIFICATE_UNKNOWN]
```

`~/.android/adbkey` was regenerated at 03:14 on 2026-11-14 (home recovery), so
the device still holds the pre-recovery public key. Recovering needs a human at
the phone: accept the "Allow USB debugging?" prompt with the cable plugged in,
or turn wireless debugging off/on and pair again with the 6-digit code
(`adb pair <ip>:<pairing port>`; only `_adb-tls-connect` is advertised today, so
pairing mode is not active). `tailscale status` also shows the phone `offline,
last seen 8d ago`, so no network path either. No credential was guessed.

## 5. Next three experiments, in order

1. **Route proof on the port** (≈20 min of human time, 2 launches):
   `tools/probe/android-persist/README.md` §1–§4. Green = `PASS` from
   `check.py`; that is this card's criterion as far as a route can carry it.
2. **Real-save acceptance** (same session, production install): install the
   release, save a round on a stock map, read `sq_slotNN_gen` with the installer
   state or `tools/probe/android-persist/check.py`-style parse, close the app
   completely, relaunch, enter the same map, open the Saved Games panel and
   verify the slot lists the saved round. Compare the `sq_slotNN_gen` value and
   the chunk digests pulled before and after the relaunch: they must be
   byte-identical. This is the criterion in its literal form, and it depends on
   the panel card for the on-screen half.
3. **Interrupt the flush**: while the writer launch is live, `adb shell
   am force-stop com.t6requiem.bo2arm` within a second of the probe's HUD line
   (`T6SQP W:`), then relaunch and read. Expected: either the old value or the
   new one, but a *parseable* config. A half-written `config_zm.cfg` would put a
   ceiling on how safe an immediate restart is, which matters for save-and-quit.

## Unverified

- No `getdvar` read-back has ever been logged on the phone after a full app
  relaunch. Point 2 of §2 is an artifact inference, not a measurement.
- The engine's flush schedule on the port (per frame? on exit? both?) and
  whether a kill inside it can leave a truncated config. `tools/probe/android-flush/`
  was written for this and its results were never recorded.
- Whether the port re-reads `players/config_zm.cfg` on every launch or only when
  the profile changed (`user_*.cgp` interplay).
- The same round trip through `setdvar` on **PC** was never run: the PC route on
  record is `cmdexec` → `seta` → `writeconfig`
  (`research/plutonium-gsc-api.md`). If the port passes, PC should be re-proven
  on the same call so the two platforms share one code path with one proof.
- Any claim about a save larger than 6016 bytes, or about more than 304 declared
  keys, on the port's config.
