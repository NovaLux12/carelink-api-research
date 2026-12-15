# Area BL — Does `plgmLgsState`'s fourth member exist, and what distinguishes the two fired states from each other in a way `pumpBannerState` does not already tell us?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED — no committed capture spans a PLGM suspend/resume transition; the observed-member count is unsettled and `SUSPEND_FIRED_LGS` is unobserved.
**Requests: 0 of a 0 cap.** Offline review.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction; no call required.

## What is established (OBSERVED / SOURCE-OBSERVED)

- DP recovered the two `therapyAlgorithmState` vocabularies from a client chunk — `autoModeShieldState` (3 tokens: `AUTO_BASAL`, `SAFE_BASAL`, `FEATURE_OFF`) and `plgmLgsState` (5 tokens: `FEATURE_OFF`, `REFRACTORY_PERIOD`, `MONITORING`, `SUSPEND_FIRED_PLGM`, `SUSPEND_FIRED_LGS`) — and notes the strings are read from a response object, with no live response in the repository at that time showing either field [source: findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md].
- Alarm semantics, analysing **8** `display/message` payloads over **24.2 h** (2026-11-27T15:22Z–2026-11-28T15:34Z), records one response (`cl_ble_now.json`) with `medicalDeviceSuspended: true`, `pumpBannerState: [SUSPENDED_BEFORE_LOW]` and `plgmLgsState: SUSPEND_FIRED_PLGM`, and states that only PLGM suspends appear in that corpus; its §4 maps messageIds 803 and 808 to `BC_SID_LOW_SG_INSULIN_DELIVERY_SUSPENDED_SINCE_X_CHECK_BG` and `BC_SID_MAXIMUM_2_HOUR_SUSPEND_TIME_REACHED_CHECK_BG` [source: findings-log/2026-11-28-alarm-semantics/FINDINGS.md §4–§5].
- docs/11's closed BD row says `plgmLgsState` was observed in **4** members (`MONITORING`, `REFRACTORY_PERIOD`, `SUSPEND_FIRED_PLGM`, and a fourth pending confirmation), citing `findings-log/2026-11-28-account-gated-closures/FINDINGS.md`; that cited file contains **0** case-insensitive hits for `plgm` or `therap` [source: docs/11-suggested-research-areas.md]. The observed-member count is therefore unsettled between BD's row and the two logs above.

## Verdict

Without a committed capture spanning a PLGM suspend/resume transition, the fourth member and the fired-vs-fired distinction cannot be established; the only observed member in a traceable log is `SUSPEND_FIRED_PLGM`, and `SUSPEND_FIRED_LGS` is unobserved. Closing UNDETERMINED.

## Successor EA

**Across a captured PLGM suspend and resume on SmartGuard, what sequence of `plgmLgsState` values appears and does `pumpBannerState` distinguish the two fired states?** Blocker: a continuous capture spanning an actual suspend/resume (one polling loop, or bridge devicestatus history around a `SUSPENDED_BEFORE_LOW` banner). Closes when the sequence is recorded; a negative (no other member appears) counts. Non-duplicate: BL asked whether a fourth member exists from static payloads; EA is the longitudinal capture.
