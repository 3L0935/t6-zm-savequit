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
