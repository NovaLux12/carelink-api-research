# Area CJ — second non-overlapping day: the 0.025 U grid and glucose coupling reproduce, the `maxAutoBasalRate` ceiling does not (2026-12-15)

**Claim:** #312 · **Date:** 2026-12-15 · **Requests in this repo: 0 of a 0 cap** · **Revisions:** 0

## 0. Accounting and evidence class

**Requests in this repo: 0 of a 0 cap.** This pass issued no vendor request from
this repository: no `GET`, no `OPTIONS`, no `POST`, no token exchange, no browser
session, no Nightscout read or write. **Methods used: none.** **Delay:** the
`≥ 2 s` inter-request floor is satisfied vacuously — the repository made no
requests to space. The two live fetches described below were made by the owner's
own agent on the owner's own account through the bridge's existing authenticated
`CareLinkClient.fetch()` on the `display/message` (cumulus) path, under the
owner's 2026-12-14 authorisation for live calls on this account; they were not
issued by the research repository and form no part of this repo's request cap.
No token was read, printed or stored, and no per-marker amount, timestamp,
serial, identifier or glucose reading is committed here.

**Evidence class:** **OBSERVED (live, one source — the owner's account)** for the
2026-12-14 aggregate shape, values and coupling below, and for the 2026-12-06
comparison figures quoted from
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md]. **INFERRED**
for what any gap means, for the 5-minute slot mapping used in rate figures, and
for any generality beyond the two measured windows. No PUBLISHED vendor claim.

## 1. The second window

| Item | Value (OBSERVED) |
|---|---|
| Capture time | 2026-12-14 23:52–23:53 UTC (two fetches, 41 s apart) |
| Marker window | 2026-12-14T00:00:52Z → 2026-12-14T23:40:52Z (23.67 h) |
| Markers | **153** `AUTO_BASAL_DELIVERY` markers; both fetches identical (153, sum 23.8 U, ceiling 2.4635 U/h) |
| Amount type | JSON **strings** on both fetches (`data.dataValues` with `bolusAmount` and `maxAutoBasalRate`), as on 2026-12-06 |
| Sum | **23.8 U** gross across the observed markers |
| Grid | every one of the 153 amounts is an exact multiple of **0.025 U**; max deviation from the grid **5.96e-9 U** (float32 noise); **9 distinct values**; min 0.025, p10 0.05, median 0.2, p90 0.225, max 0.225 |
| Ceiling | `maxAutoBasalRate` constant on every marker: **2.4635 U/h** (2026-12-06: **2.3859 U/h**) |
| Rate shape | median rate **2.4 U/h**, p90 **2.7 U/h** (2026-12-06: median 1.824, p90 2.416 U/h) |
| Gaps | 110 exact-5-min, 18 5–10 min, 14 10–20 min, 8 20–60 min, 2 >60 min; max gap 81.3 min; 153 markers against ~284 expected 5-min slots (~54 % of slots present) |
| CGM pairing | 153/153 paired to the nearest reading within 5 min; Pearson correlation SG vs basal rate **+0.272** (2026-12-06: +0.317) |
| Glucose bands (median rate U/h) | <4.4: n=1, 0.6 · 4.4–6.1: n=45, 1.2 · 6.1–8.9: n=82, 2.4 · ≥8.9: n=25, 2.4 (2026-12-06: 2 / 0.6, 74 / 1.5, 60 / 2.4, 25 / 2.1) |

The window is non-overlapping with the 2026-12-06 one (which was a rolling
~24 h window ending 2026-12-06 15:12 UTC; both fetches above cover only
2026-12-14). The two fetches 41 s apart returned identical count, sum and
ceiling, the same stability property recorded on 2026-12-06.

## 2. What reproduced and what did not

**Reproduced — the grid.** All 153 amounts sit on the exact 0.025 U grid with a
float32-level maximum deviation (5.96e-9 U), across 9 distinct values. On
2026-12-06 the grid was exact with 8 distinct values
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md]. This is a
second non-overlapping window, so the grid is not a one-day coincidence.

**Reproduced — the sign of glucose coupling.** The correlation is again positive
(**+0.272** vs +0.317) and the band ordering is again monotonic up to the 6.1–8.9
band and flat above it. The band medians are **not** identical (4.4–6.1: 1.2 vs
1.5 U/h; ≥8.9: 2.4 vs 2.1 U/h) and the hypo band has n=1 again, so the shape is
directionally reproduced, not pointwise. Both windows are one account, so this is
one source, not independent corroboration.

**Did NOT reproduce — the ceiling.** `maxAutoBasalRate` is **2.4635 U/h** here
against **2.3859 U/h** on 2026-12-06, and the per-slot rate distribution moved
with it (median 1.824 → 2.4 U/h; p90 2.416 → 2.7 U/h). A view that treats the
ceiling as a constant would be wrong; the ceiling is a per-window value whatever
sets it. This finding does not claim what sets it. The first day's rate-behaviour
figures are quoted from
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md:38] and the
ceiling from line 37.

**Not claimed.** This pass does not re-establish absolute delivered units, does
not reconcile units against an independent total, and does not assign meaning to
any gap: gaps remain **absent, not zero** (CA/CC discipline), and any read-only
view must surface them explicitly without interpolation.

## 3. Limits and assumptions (INFERRED)

- One account, one pump, two windows. The 2026-12-14 capture covers 23.67 h
  (from 00:00:52Z, the first marker, to the 23:40:52Z last marker) — the window
  rolls, so edge slots outside it are not asserted.
- Rate figures use the 5-minute slot mapping established on 2026-12-06; the
  mapping is INFERRED, not vendor-documented.
- Glucose readings are the payload's own SGV values; the repository's usual
  mg/dL ÷ 18.0 conversion applies to the pairing behind the band medians.
- One source throughout (the owner's own authenticated fetch series). No
  strength word is used for any agreement across days.

## 4. Successor

**CM — What sets `maxAutoBasalRate`, and does it change between days?** The
ceiling moved from 2.3859 to 2.4635 U/h between the two windows, with the rate
distribution shifting up alongside it. What is missing: whether the value is
re-derived from a rolling median total daily dose (as SmartGuard's documented
behaviour suggests for auto-correction strength), how often it changes, and
whether it is exposed anywhere other than the per-marker `dataValues`. Blocker:
a multi-day capture series on the same account (no new route needed; the current
capture script records it per marker). Closes when the variation is characterised
over several days — whether it is fixed per pump state, tracks a rolling
statistic, or moves only on a settings change — or the question is explicitly
retired. **Assumptions (INFERRED):** the value is the pump's own auto-basal limit
and not a display cap. **Non-duplicate:** CJ asks whether the grid, ceiling and
coupling reproduce on a second day — this asks what the ceiling is a function of.
