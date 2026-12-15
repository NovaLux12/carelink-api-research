# Area EM — `snapshotTimelinesRange` is still pinned at `2026-12-14T21:37:47Z`; no full-day report is available (2026-12-15)

**Claim:** #398 · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 1 of a 1 cap**
(one ledgered `GET`; an earlier exploratory `GET` from the same shell session, not timestamped,
returned the same pinned end) · **Revisions:** 0.

**Verdict: BLOCKED.** The snapshot window has not advanced. `GET /patient/reports/snapshotTimelinesRange`
returned **200**, `application/json`, 69 B, `start: 2016-01-01T00:00:00.000Z`,
`end: 2026-12-14T21:37:47.000Z` at **2026-12-15T14:38:03.881Z–14:38:03.942Z** (ledger:
`results.jsonl`). That is the same end recorded by CX/DX earlier on 2026-12-15 (10:21Z) and by CI
on 2026-12-14T23:53Z. The end has not crossed midnight on 14/12; the last full local day available
to the report remains 13/12, and 14/12 is still a partial day.

**Evidence class.** **OBSERVED** for the route, status, 69-byte length and the two timestamps above
(the ledger row is beside this file). **INFERRED** that the rolled-over full-day Auto Insulin total
still requires this end to advance; no report was generated this pass because emitting a
`generateReport` POST for the already-pinned partial window would repeat CI/EP, not test EM.

**Methods and delay.** `GET` only, one ledgered request (`results.jsonl`, one row). The ≥ 2 s
spacing floor is vacuous for a single ledgered request; the earlier exploratory `GET` is noted
rather than laundered into the ledger because its exact clock was not captured.

## What is already known

- `snapshotTimelinesRange` returned the same pinned end at 2026-12-14T23:53Z, 2026-12-15T00:43:40Z
  and 2026-12-15T10:21:10Z [source: findings-log/2026-12-15-area-cx-snapshot-blocked/FINDINGS.md]
  [source: findings-log/2026-12-15-area-dx-snapshot-still-pinned/FINDINGS.md].
- The 14/12 report therefore stops at `21:36:09Z` in its event rows and prints `--` for TDD and
  Total Basal [source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]
  [source: findings-log/2026-12-15-area-ex-report-totals/FINDINGS.md].
- The Auto Insulin CSV row for 14/12 is 33.682 U over the pinned window; the pump DataTable's
  reported split for 13/12 is total 76.025 = bolus 49.253 + basal 26.772 (39 auto corrections
  21.75 U; 126 auto-basal deliveries), and 14/12's rows stop at 21:36:09Z
  [source: findings-log/2026-12-15-area-ey-pdf-flags-expanded/FINDINGS.md].

## Successor

**FA — Once `snapshotTimelinesRange` advances past a full local day, does the Auto Insulin daily
total equal delivered basal + auto corrections over that day, and does a complete DataTable
day close against the reservoir?** One daily single-`GET` re-read of the range; only if the end
has advanced past a full day, generate one 2-day PDF and compare its printed totals with the same
window's pump rows, marker sum and reservoir drop. Blocker: the snapshot rollover. Assumptions
(INFERRED): the report computes daily aggregates only to the snapshot end; a complete day will
produce the same Daily Totals block seen for 13/12. Non-duplicate: CX/DX recorded the pinned end;
this records a later re-read and leaves the full-day comparison to FA.
