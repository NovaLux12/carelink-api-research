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
| Rate shape (5-min grid) | `bolusAmount × 12`: median **2.4 U/h**, p90 **2.7 U/h**. The 2026-12-06 log states this definition as median **1.8 U/h** and max **2.40 U/h** (its p90 under this definition was not recorded) |
| Rate shape (actual time) | `bolusAmount ÷ time-to-next-marker`, the definition behind the 2026-12-06 headline: median **1.776 U/h**, p10 0.241, p90 **2.431 U/h**, 152 usable slots (2026-12-06: median 1.824, p10 0.466, p90 2.416, 144 usable slots) — **no rise**, effectively unchanged |
| Gaps | 110 exact-5-min, 18 5–10 min, 14 10–20 min, 8 20–60 min, 2 >60 min; max gap 81.3 min; 153 markers against ~284 expected 5-min slots (~54 % of slots present) |
| CGM pairing | 153/153 paired to the nearest reading within 5 min; Pearson correlation SG vs the **5-minute-grid rate** (`× 12`) **+0.272** (2026-12-06: +0.317; that log does not state which rate defined its correlation) |
| Glucose bands (median grid rate U/h, 2026-12-14) | <4.4: n=1, 0.6 · 4.4–6.1: n=45, 1.2 · 6.1–8.9: n=82, 2.4 · ≥8.9: n=25, 2.4. The 2026-12-06 log records only the direction (rises through 6.1–8.9 then eases above; hypo band n=2), not per-band counts or medians, so no band-point comparison is made |

The window is non-overlapping with the 2026-12-06 one (that pass reports a
rolling ~24 h window on the same account
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md]; both
fetches above cover only 2026-12-14). The two fetches 41 s apart returned
identical count, sum and ceiling, the same stability property recorded on
2026-12-06.

## 2. What reproduced and what did not

**Reproduced — the grid.** All 153 amounts sit on the exact 0.025 U grid with a
float32-level maximum deviation (5.96e-9 U), across 9 distinct values. On
2026-12-06 the grid was exact with 8 distinct values
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md]. This is a
second non-overlapping window, so the grid is not a one-day coincidence.

**Reproduced — the sign of glucose coupling.** The correlation — computed on the
**5-minute-grid rate** (`amount × 12`) — is again positive (**+0.272** vs +0.317),
and the band ordering is again monotonic up to the 6.1–8.9 band and flat above
it. The 2026-12-06 log records the direction only — median rate rises through
6.1–8.9 and eases above, with a hypo band of n=2 — not per-band counts or
medians, so the shape is compared qualitatively: our bands rise and then stay
flat at the top rather than easing; the hypo band has n=1 again. The 2026-12-06
log does not state which rate defined its +0.317, so the correlation comparison
is directional only. Both windows are one account, so this is one source, not
independent corroboration.

**Did NOT reproduce — the ceiling.** `maxAutoBasalRate` is **2.4635 U/h** here
against **2.3859 U/h** on 2026-12-06. The per-marker **amount** distribution
shifted up at the median (0.15 → 0.2 U; the 2026-12-06 value is that log's
recorded grid median 1.8 U/h ÷ 12; our Dec 14 p90 is 0.225 U), but the
**actual-time** per-slot rate distribution did not: on the 2026-12-06 headline
definition it is median 1.776 vs 1.824 U/h and p90 2.431 vs 2.416 U/h. A view
that treats the ceiling as a constant would be wrong; the ceiling is a
per-window value whatever sets it. This finding does not claim what sets it. The
ceiling does **not** bound the per-slot amount on a ×12 basis either: **17 of
153** markers carry 0.225 U — **2.70 U/h** on the 5-minute grid, and
2.736–2.74 U/h at the 4.93–5.0 min gaps of 11 of them — i.e. **9.6 % above
2.4635 U/h**. On 2026-12-06 the maximum × 12 was 2.40 against 2.3859 (+0.6 %),
so neither window shows the field acting as a strict per-slot bound. What
`maxAutoBasalRate` bounds is therefore not settled here. The first day's
amount/rate figures and ceiling are quoted from
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md] §1.

**Not claimed.** This pass does not re-establish absolute delivered units, does
not reconcile units against an independent total, and does not assign meaning to
any gap: gaps remain **absent, not zero** (CA/CC discipline), and any read-only
view must surface them explicitly without interpolation.

## 3. Limits and assumptions (INFERRED)

- One account, one pump, two windows. The 2026-12-14 capture covers 23.67 h
  (from 00:00:52Z, the first marker, to the 23:40:52Z last marker) — the window
  rolls, so edge slots outside it are not asserted.
- Rate figures are reported under both definitions because they disagree: the
  2026-12-06 headline used `amount ÷ time-to-next marker`, while the capture
  script's `rateMedianUhr`/`rateP90Uhr` fields are `amount × 12`. Neither
  definition is vendor-documented.
- Glucose readings were the payload's own SGV values (mg/dL ÷ 18.0, the repo's
  standard conversion). The per-reading series was not retained; the coupling
  aggregate and correlation are the capture script's computation at capture
  time over 153 paired markers, not independently re-derivable from committed
  data.
- One source throughout (the owner's own authenticated fetch series). No
  strength word is used for any agreement across days.

## 4. Successor

**CM — What sets `maxAutoBasalRate`, and does it change between days?** The
ceiling moved from 2.3859 to 2.4635 U/h between the two windows, with the
per-marker amount distribution shifted up over the same period while the
actual-time per-slot rate median stayed flat (see §2). What is missing: whether
the value is re-derived from a rolling total daily dose (not observed here),
how often it changes, whether it is exposed anywhere other than the per-marker
`dataValues`, and **what it bounds** — 17 of 153 markers in the 2026-12-14 window
exceed it on the 5-minute grid (0.225 U = 2.70 U/h against 2.4635 U/h). Blocker:
a multi-day capture series on the same account (no new route needed; the current
capture script records it per marker). Closes when the variation is characterised
over several days — whether it is fixed per pump state, tracks a rolling
statistic, or moves only on a settings change — or the question is explicitly
retired. **Assumptions (INFERRED):** the value is the pump's own auto-basal limit
and not a display cap. **Non-duplicate:** CJ asks whether the grid, ceiling and
coupling reproduce on a second day — this asks what the ceiling is a function of.

## Correction (2026-12-15) — after merge of PR #321: `maxAutoBasalRate` is fetch-time metadata, not a per-marker historical value

A third capture at **2026-12-15T00:20:47Z** (window 2026-12-14T00:40:44Z →
2026-12-15T00:15:49Z) supplies the missing control. Over **149 common 5-minute
slots** that appear in both the 2026-12-14T23:53:20Z capture and the 00:20:47Z
capture:

- **Amounts are identical in 149 of 149 slots** — 0 amount differences. The
  delivery series is stable across captures, extending the 41-second pair to a
  27-minute separation.
- **`dataValues.maxAutoBasalRate` differs in 149 of 149 slots**: every marker
  carried `2.4635 U/h` at 23:53:20Z and the same slots carried `2.4489 U/h` at
  00:20:47Z. The ceiling value is therefore **re-stamped onto the whole returned
  window at fetch time**; it is not a historical per-slot property and it is not
  a per-window constant.

The change happened between 23:53:20Z and 00:20:47Z. Its exact moment was not
captured, and the coincidence with local midnight is consistent with a scheduled
recalculation but is **INFERRED, not observed**.

What this corrects:

1. The §1 row "`maxAutoBasalRate` constant on every marker" is true **within one
   fetch** only. The correct statement is: constant across all markers in a
   fetch, and mutable between fetches for the same historical slots.
2. The §2 title "the ceiling did not reproduce" remains true of the **values read
   at each capture** (2.3859 on 2026-12-06, 2.4635 at 2026-12-14 23:53:20Z, 2.4489 at
   2026-12-15 00:20), but the interpretation changes: this is not a day-to-day
   property of the therapy. A read-only view must store `maxAutoBasalRate` as a
   **fetch-time observation** and never as a per-marker historical fact.
3. The CM successor's "constant within the window and different between windows"
   is superseded: the field is current-at-fetch, and the same slot can carry
   different values in two fetches minutes apart.

No request was sent by this repository. The 00:20:47Z capture was one read-only
owner-authorised fetch through the same `CareLinkClient.fetch()` path (the
third and last planned capture in this phase). Aggregates only; no per-marker
amount, timestamp, identifier or glucose value is committed here beyond the two
acceptance-window endpoints already disclosed in the parent finding.


## Correction (2026-12-15) — gap bucket labels, the accounting sentence, and the ceiling quantisation

Three statements in the parent finding needed qualifying. None changes the area's
verdict (grid reproduced, coupling positive in sign, ceiling value not stable).

1. **The §1 "Gaps" cell names the capture script's buckets, not exact gaps.** The
   script counts `exact_5` as `|d − 5 min| ≤ 0.2 min` and the next bins as
   `(5.2, 10.2]`, `(10.2, 20.2]`, `(20.2, 60.2]` minutes. Re-derived from the same
   local capture the parent reports (the raw file is not committed; 152 raw gaps
   between 153 markers): **38 are exactly 5.000 min
   (±1 ms)**, **110 lie in 4.9–5.1 min**, **10 in (5.1, 10]**, **21 in (10, 20]**,
   **9 in (20, 60]**, **2 above 60** (max 81.267 min). So "110 exact-5-min" should
   read "110 within the script's 4.8–5.2 min bucket, 38 of them exactly 5.000".
   The absence-not-zero rule and the ~54 % slot coverage are unchanged.
2. **The "only the two endpoints" wording in §0 and in the first correction's
   closing paragraph is ambiguous.** It should read: no per-marker series
   (timestamp, amount, identifier, glucose) is committed; the only per-marker
   times disclosed are the two acceptance-window endpoints named in §1, because
   the window needs dating. It does not mean those two are excluded from the
   disclosure, nor that a fuller per-marker series exists in the repository.
3. **The 9.6 % exceedance of the ×12 grid bound is consistent with grid
   quantisation, not proof of delivery above the bound.** `maxAutoBasalRate` of
   2.4635 U/h is 0.20529 U per 5-minute slot; rounded up to the pump's 0.025 U
   amount grid that is 0.225 U (2.70 U/h). The 17 of 153 markers at 0.225 U are
   therefore what a 0.20529 U cap looks like once written on the 0.025 U grid.
   This is INFERRED, not established: the ceiling field is a fetch-time value
   (see the first correction above), so neither reading — bound respected under
   quantisation, or delivery genuinely above it — is proven from this capture.
   What remains open for CM is what sets the field and whether it bounds anything
   at all.

Evidence class: **OBSERVED** for the raw-gap recount — computed from the same
local capture series the parent finding summarises. That capture file is not
committed, so this recount is **not independently re-derivable from the
repository** (the §3 limit already says so). **INFERRED** for the quantisation
reading. One source throughout: the owner's own authenticated fetch series.
