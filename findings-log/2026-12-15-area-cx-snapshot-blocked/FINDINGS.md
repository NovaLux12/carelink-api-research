# Area CX — What is the composition and cutoff of the `Aggregated Auto Insulin Data` daily total, and what delivery occurs in the ~47 % of 5-minute slots with no `AUTO_BASAL_DELIVERY` marker?

**Date:** 2026-12-15 · **Verdict:** BLOCKED — the report snapshot has not advanced, so the full-day comparison cannot be made; the CI comparison stands as the partial-window result.
**Requests: 1 of a 2 cap.** One read-only `GET /patient/reports/snapshotTimelinesRange` on 2026-12-15 returned the same pinned end as the earlier reads (ledger: `results.jsonl`).

**Methods used: GET (read-only).** **Delay:** single request — the `≥ 2.5 s` rule is vacuous. **Authorisation basis:** owner's standing instruction and pre-authorised read-only probing of his own account.

## Observation (OBSERVED)

`{"start":"2016-01-01T00:00:00.000Z","end":"2026-12-14T21:37:47.000Z"}` — identical to the range read at 00:45:41Z, ~9 h 20 min earlier, and to the 2026-12-14T23:52Z read. The snapshot end has been pinned at 2026-12-14T21:37:47.000Z for 12+ h; a full-day (00:00–24:00) report row cannot yet be generated for the 15th, and the 14th's report row remains truncated at 21:37:47Z.

## What is known and carries forward

- CI compared the CareLink Daily Report's Auto Insulin total for 2026-12-14 (**33.682 U**, snapshot end 21:37:47Z) with the marker series over the same window: 138 markers, **22.0 U** over 53.2 % of the 259.6 slots; basal + autocorrections 39.825 U. Neither mapping agrees; the 11.682 U residual over 121.6 marker-less slots is 0.0961 U/slot = 1.153 U/h [source: findings-log/2026-12-15-area-ci-report-total/FINDINGS.md].

## Verdict

Blocked on the vendor's snapshot rollover. Closing **BLOCKED**; the question stays live as successor DX with the exact trigger.

## Successor DX

**Once `snapshotTimelinesRange` end advances past a full local day, does the Auto Insulin daily total equal basal + auto-corrections over that day, and what fills the marker-less slots?** Blocker: snapshot rollover (one GET to check; then one `generateReport` POST). Closes when a full-day report total is compared with the same-window series. Non-duplicate: CI/CX could only compare the partial window; DX is the full-day test.
