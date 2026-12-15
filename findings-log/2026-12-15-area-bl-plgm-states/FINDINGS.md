# Area BL — Does `plgmLgsState`'s fourth member exist, and what distinguishes the two fired states from each other in a way `pumpBannerState` does not already tell us?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED — needs a continuous capture through a PLGM suspend/resume cycle; `SUSPEND_FIRED_LGS` remains unobserved.
**Requests: 0 of a 0 cap.** Offline review.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction; no call required.

## What is established (OBSERVED)

- `therapyAlgorithmState` is populated with exactly 5 keys; `plgmLgsState` observed in `MONITORING`, `REFRACTORY_PERIOD` and `SUSPEND_FIRED_PLGM` — three members, 5 payloads over ~24 h on manual mode; `pumpBannerState` independently carried `[{type: SUSPENDED_BEFORE_LOW}]` and notification `messageId`s naming the low-SG suspend and 2-hour-maximum banners [source: findings-log/2026-11-28-account-gated-closures/FINDINGS.md].
- The recovered vocabulary has 7 tokens across two disjoint groups; only 3 are observed; `SUSPEND_FIRED_LGS` and the remainder are unobserved [source: docs/11-suggested-research-areas.md].

## Verdict

Without a captured PLGM suspend/resume event, the fourth member and the fired-vs-fired distinction cannot be established. Closing UNDETERMINED.

## Successor DU

**Across a captured PLGM suspend and resume on SmartGuard, what sequence of `plgmLgsState` values appears and does `pumpBannerState` distinguish the two fired states?** Blocker: a continuous capture spanning an actual suspend/resume (one polling loop, or bridge devicestatus history around a `SUSPENDED_BEFORE_LOW` banner). Closes when the sequence is recorded; a negative (no other member appears) counts. Non-duplicate: BL asked whether a fourth member exists from five static payloads; DU is the longitudinal capture.
