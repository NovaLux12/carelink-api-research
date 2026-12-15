# Area DX — snapshot timeline range (2026-12-15)

**Verdict: BLOCKED.** The report range is still pinned to yesterday evening; it has not
advanced past midnight, so no report was generated and the claim stays open.

**Claim:** #379 · **Requests: 1 of a 1 cap.**

**Methods used: GET /patient/reports/snapshotTimelinesRange** **Delay:** n/a — single request (the ≥ 2.5 s rule is vacuous if only one).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — his own account, read-only

## Observation (OBSERVED)

`GET /patient/reports/snapshotTimelinesRange` → 200, `application/json`, 69 bytes, keys
exactly `["start","end"]`:

| Field | Value |
|---|---|
| `start` | `2016-01-01T00:00:00.000Z` |
| `end` | `2026-12-14T21:37:47.000Z` |

`end` does **not** pass `2026-12-15T00:00:00Z` — it is 2 h 22 m short of it. The range
has therefore not rolled over, which is the same pinned state the earlier pass recorded.
No report was requested, per the lane's stop rule.

## Staleness arithmetic (OBSERVED, computed)

- `end` = 2026-12-14T21:37:47Z
- read at 2026-12-15T10:21:10Z
- gap = **12.72 h**

That is consistent with the previous pass's "dev 10+ h, same as before". The number moved
only because the clock did; the `end` value is unchanged in kind (still the previous
evening).

## What this does not say (INFERRED limit)

A 204 or an unchanged `end` says the reporting window has not advanced. It does not, on
its own, say whether the vendor will ever advance it for this account — one sample, and
this lane was not authorised to ask the same question twice (`cap 1`).

## Proposed successor (no area letter assigned)

A daily single-GET re-read of `/patient/reports/snapshotTimelinesRange` that does nothing
but compare `end` with `2026-12-15T00:00:00Z`. On the first read where `end` has passed
it, hand back to the integrator with the value and stop — do not generate a report. This
is a one-request-per-day watch, not a probe; it needs no new authorisation beyond the
existing read-only standing instruction.
