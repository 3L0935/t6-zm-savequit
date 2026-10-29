# MODLOG

## 2026-10-29 — BO3 Save & Quit reference research

Produced `research/bo3-savequit.md`, which inspects the two references the task
named: **UEM** (Workshop 2942053577, Public and Beta) and **BO3 Reforged**
(3667377161, plus Beta 3694474709), both by Sphynx. What the material shows:

- UEM's inspected material demonstrates **persistent progression** (its site
  advertises cloud saves and an "IO Saving Method" credit), not an active-match
  save.
- Reforged Beta advertises **Save & Quit for an active match**, with weapons,
  perks, equipment, player progression and "match state" restored; the exact
  serialized fields, the persistence primitive and the resume choreography are
  not public.

The document records local package identities, the acquisition status (compiled
fastfiles only, no GSC source shipped), the persistence and choreography gaps,
and three concrete experiments that would close them.

Evidence: `research/bo3-savequit.md` (source URLs embedded per claim).
Open: controlled, authorised black-box validation of Reforged for individual
fields and resume ordering; T6's schema still needs T6-specific evidence.
