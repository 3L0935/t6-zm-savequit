# Panel layout, Android evidence

`android-2327-rejected.jpg` — first device capture of the composition revision
(branch `timon/task/0f349b49`, build of 49cc2a5), TranZit, the three-intent
surface with the loadout column on the right.

Verdict: **rejected.** Text scale is far too large: the action labels are cut
off at the left edge, the two columns overlap, several captions from earlier
frames stay superimposed, and the whole surface is unreadable over the scene.
Screen is 2448x1848 (4:3), not the 16:9 the geometry note assumed.

The captured frame is the only accepted proof of a rendering claim here; the
offline geometry tests did not and could not catch this.

## Second capture, 2026-11-01 23:40 — still rejected

`android-2340-rejected-after-fix.jpg` — build of the composition candidate
(288c592, merged in c05c38f), same surface, same map.

Outcome: unchanged for the player. The row text is still enormous, still
clipped at the left edge, still overlapping the loadout column, and the stale
captions from earlier frames are still superimposed.

The candidate lowered the row `fontscale` from 1.1 to 0.35 (mod/_savequit_hud.gsc
choice rows) and the rendered size did not move. Meanwhile the title at 1.8 and
the status/prompt lines at 1.1 render at a normal size. A larger scale value
rendering smaller than a smaller one means **fontscale is not the lever on this
port**, and no further tuning of that number can fix the layout.

Next experiment must measure the real mapping instead of guessing it again: draw
a ladder of known strings at scales 0.2 / 0.5 / 1.0 / 2.0 at known positions and
capture it, then read which parameter actually changes size and anchoring.
