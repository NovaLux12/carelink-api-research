# Area CM — What sets `maxAutoBasalRate`, and does it change between days?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED FROM REPOSITORY EVIDENCE — the premise "changes between days" is contradicted; the field changes within a single day, and what sets it is not derivable offline.
**Requests: 0 of a 0 cap.** Offline review of already-committed observations.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction to complete the remaining areas; this lane needed no call.

## What is established (OBSERVED, committed)

- The field is constant across every `AUTO_BASAL_DELIVERY` marker **within one fetch** and re-stamped onto the whole returned window at fetch time: across 149 common 5-minute slots, `bolusAmount` was identical in 149/149 while `maxAutoBasalRate` changed `2.4635 U/h` (23:53:20Z) → `2.4489 U/h` (00:20:47Z) on 2026-12-15, 27 minutes apart [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md §Correction].
- Earlier reads: `2.3859 U/h` (2026-12-06) and `2.4635 U/h` (2026-12-14 23:53:20Z) [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md].
- The field does not bound the per-slot amount on a ×12 basis: 17/153 markers at 0.225 U/5 min = 2.70 U/h exceed 2.4489–2.4635 U/h (grid quantisation, INFERRED reading) [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md §Correction].

## Verdict

The question asked whether it changes **between days**. It changes **within 27 minutes**, so day-boundary variation is not the only mechanism and could not be isolated. What sets the value — a rolling total daily dose, a scheduled recalculation, or a settings change — is **not derivable from repository evidence**: no committed body assigns it, and no pump settings snapshot was captured alongside a fetch.

## Successor DP

**Does `maxAutoBasalRate` track the pump's Max basal rate setting (2.40 U/h) or a different pump parameter?** Blocker: one fetch paired with a pump-settings read-back (the field hovers near 2.4: 2.3859, 2.4489, 2.4635). Closes when a setting value and the field are compared in the same window. Non-duplicate: CM asked what sets it and whether it varies by day; DP compares it to a defined setting.
