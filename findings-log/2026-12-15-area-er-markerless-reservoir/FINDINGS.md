# Area ER — marker-less slots carry no measurable basal: Nightscout reservoir mass balance against `AUTO_BASAL_DELIVERY` (2026-12-15)

**Claim:** #389 (ER), successor to area EP · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 0 of a 0 cap** · **Revisions:** 1

**Evidence class.** **OBSERVED** for every reservoir value, drop, bolus sum, marker count and
marker sum below: each is recomputed from the local read-only exports named in §2.
**INFERRED** for exactly three things, marked where they appear: (i) that Nightscout's
`pump.reservoir` carries the pump's own reservoir reading rather than a value derived from
the marker stream, (ii) what a missing marker *means* mechanically, and (iii) that a
marker at `t` reports the cycle ending at `t` (the alignment used only in §3.4). No
PUBLISHED vendor claim is made, and no vendor semantics are asserted anywhere.

**Source discipline.** The inputs are the owner's own read-only exports, held outside this
repository. Only aggregates are reproduced (counts, sums, per-window differences); no
per-marker amount series, no pump serial, no patient identifier and no glucose series is
quoted. One source throughout — the owner's own read path — so no strength word is used
for any agreement.

## 1. Question

Area EP asked what the loop delivers in the ~47 % of 5-minute slots with no
`AUTO_BASAL_DELIVERY` marker, and could only *solve* for it: matching the report's
`Aggregated Auto Insulin Data` row (33.682 U for 2026-12-14) against a 22.0 U marker sum
implied a **1.15 U/h** fill on the marker-less slots
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md]. EP named the
missing evidence as "a delivery record that does not depend on markers — a pump logbook or
reservoir delta over a bounded interval".

That record exists and is already on disk: Nightscout's `pump.reservoir` series. ER measures
the marker-less delivery instead of solving for it.

## 2. Methods and request accounting

**Requests to a CareLink host from this lane: 0 of a 0 cap.** No `GET`, `POST`, `OPTIONS`,
token exchange or browser session was issued against any `clmedtronic`/`minimed`/`clcloud`
host; the ≥ 2 s floor is satisfied vacuously. Everything below is computed from files that
already existed:

| Input | Rows | Span / content |
|---|---:|---|
| `ds_all.json` — `[created_at, pump.reservoir]`, Nightscout devicestatus | 8 071 (13 with a null reservoir, dropped → 8 058 used) | 2026-11-27T20:44:03Z → 2026-12-15T13:45:34Z |
| `tr_all.json` — `[created_at, eventType, insulin, notes]`, Nightscout treatments, `enteredBy=carelink-bridge` | 685 (635 with insulin > 0) | same period |
| `basal-capture-2026-12-14T23-53-20-446Z-events.json` — CareLink `display/message` markers | 194 (153 `AUTO_BASAL_DELIVERY`, 36 `INSULIN`) | 2026-12-14T00:00:52Z → 23:45:45Z (last basal marker 23:40:52Z) |
| `basal-capture-2026-12-15T13-20-01-254Z-events.json` — same | 203 (159 basal, 38 `INSULIN`) | 2026-12-14T13:45:47Z → 2026-12-15T12:10:46Z |
| CareLink Daily Report CSV (13–14 Dec), generated 2026-12-14T23:53:56Z | 659 lines | Section B aggregate row read directly |

**The identity measured.** Over any interval `[t₀, t₁]`:

```
delivered basal  =  (reservoir@t₀ − reservoir@t₁)  −  Σ insulin recorded as bolus in (t₀, t₁]
```

Nothing is assumed about which slots were delivered into. `t₀` and `t₁` are always actual
readings — a reading exists within 0.6 s of every boundary quoted below — and the bolus sum
is taken over those same two reading instants, so no bolus is assigned to the wrong side of
a boundary.

**Bolus dedupe.** One duplicate pair exists in the measured windows: 0.600 U
`AUTOCORRECTION` at 2026-12-14T20:50:59Z and again at 20:51:00Z. The second is dropped
(adjacent, same activation, same amount, 1 s apart). The 14–15 Dec CareLink marker capture
holds that correction **once**, at 20:50:59Z — so the drop is confirmed by an artefact
constructed independently of Nightscout, not by preference. Other same-amount corrections
15 minutes apart are kept (they are not adjacent, and they can be real). The full treatment
period contains 5 such adjacent pairs (2026-12-05, 12-10, 12-11, 12-12, 12-14); only the
12-14 pair falls in a window measured here.

**Refills.** A reservoir increase > 1 U is a refill. Five occur in the 18-day series, the last
at 2026-12-12T11:16:52Z. **None falls inside any window measured here**, so no fill/prime
exclusion is applied — and the report CSV carries no Prime or fill row for 13–14 Dec either
(one such column block, zero data rows).

**Resolution.** `pump.reservoir` is one decimal throughout (8 058 of 8 058 values), so a
window whose basal is a difference of two readings carries ±0.1 U (worst case ±0.2 U). Bolus
amounts are exact on the 0.025 U grid. Marker amounts are the exact `float` value of
`bolusAmount` and sum without per-marker quantisation.

## 3. What was measured

### 3.1 Three windows

| Window | Boundaries (reading instants, UTC) | Reservoir | Drop | Bolus (deduped) | **Basal = drop − bolus** | Markers | Marker sum | Δ |
|---|---|---|---:|---:|---:|---:|---:|---:|
| A — 2026-12-14 UTC day | 12-13T23:57:52.400 → 12-14T23:59:46.371 | 125.2 → 56.5 | 68.7 | 44.850 (37) | **23.850** | 153 | 23.800 | **+0.050** |
| B — the report's own window | 12-14T00:00:39.545 → 21:37:46.905 | 125.1 → 64.6 | 60.5 | 38.525 (30) | **21.975** | 138 | 22.000 | **−0.025** |
| C — 2026-12-15 partial | 12-14T23:59:46.371 → 12-15T12:05:37.146 | 56.5 → 31.7 | 24.8 | 8.175 (9) | **16.625** | 105 | 16.600 | **+0.025** |

Window A and window C share the 23:59:46.371 reading, so the two days concatenate without
double counting: basal 23.850 + 16.625 = **40.475 U** against markers 23.800 + 16.600 =
**40.400 U** over 36.1 h (Δ +0.075 U).

**The measured basal and the marker sum are the same number** to 0.05 U (0.21 %) on a full
day and to 0.025 U (0.11 %, 0.15 %) on the two partial windows. Window B matters most: it is
the exact window EP solved a fill over, so the delivered basal there is **21.975 U**, and
EP's target of 33.682 U is **11.707 U above what the pump put into the patient as basal**.

### 3.2 Edge sensitivity — the agreement is not an artefact of where the window is cut

Re-running each window with the start edge displaced by −300 s, −60 s, 0, +60 s and
+300 s and the end edge by −300 s, 0 and +300 s (15 combinations each, marker sum
held fixed at the observed value) keeps every difference small:

| Window | Marker sum | Δ min | Δ max | worst &#124;Δ&#124; |
|---|---:|---:|---:|---:|
| A | 23.800 | −0.225 | +0.050 | **0.225** |
| B | 22.000 | −0.225 | +0.075 | **0.225** |
| C | 16.600 | −0.075 | +0.200 | **0.200** |

So the statement is not "23.85 vs 23.80" — it is **"basal agrees with the marker sum to
≤ 0.23 U on every window placement tried"**, i.e. ≤ 1.2 % (0.225/22.0 = 1.02 %;
0.2/16.6 = 1.20 %). Recomputing with both markers and edges displaced gives a
worst |Δ| of 0.05/0.125/0.125 U for windows A/B/C, tighter than the table above.

### 3.3 Four-hour blocks, 2026-12-14

Block edges are actual readings nearest each 4-hour mark, and the bolus sum uses those same
edges.

| Block (UTC) | Drop | Bolus | Basal | Markers | Marker sum | Δ |
|---|---:|---:|---:|---:|---:|---:|
| 00:00:39 → 03:55:38 | 3.1 | 0.975 | 2.125 | 19 | 2.225 | −0.100 |
| 03:55:38 → 08:00:42 | 7.9 | 0.450 | 7.450 | 43 | 7.300 | +0.150 |
| 08:00:42 → 12:00:36 | 8.5 | 3.150 | 5.350 | 35 | 5.475 | −0.125 |
| 12:00:36 → 16:00:36 | 19.7 | 16.925 | 2.775 | 17 | 2.800 | −0.025 |
| 16:00:36 → 20:00:37 | 13.0 | 10.575 | 2.425 | 14 | 2.450 | −0.025 |
| 20:00:37 → 23:59:46 | 16.4 | 12.775 | 3.625 | 25 | 3.550 | +0.075 |
| **Total** | **68.6** | **44.850** | **23.750** | **153** | **23.800** | **−0.050** |

Every 4-hour block agrees within 0.15 U — at or below one reservoir quantum. The agreement is
**not** a 24-hour total that hides hour-to-hour disagreement: it holds block by block, which
is what a real delivery record has to do.

### 3.4 The marker-less intervals, locally

For every run of ≥ 8 min between consecutive `AUTO_BASAL_DELIVERY` markers, the same
identity was applied to that interval alone. A marker at `t` is taken to report the
cycle ending at `t` (**INFERRED**; the alignment is not established by the captures) —
so the interval `(t_i, t_j]` between two markers contains the cycle ending at `t_j`,
which has its own marker. Subtracting that endpoint marker's `bolusAmount` isolates the
cycles that produced no marker.

| Series | Gaps ≥ 8 min | Gap time | Drop − boluses | Endpoint marker sums | Residual | Rate |
|---|---:|---:|---:|---:|---:|---:|
| Capture A, 14 Dec | **42** | 14.51 h | 5.625 U | 6.100 U | **−0.475 U** | −0.033 U/h |
| Capture C, 14–15 Dec | **37** | 12.33 h | 5.150 U | 5.400 U | **−0.250 U** | −0.020 U/h |

Both residuals sit inside the one-decimal reservoir resolution and the edge uncertainty
of timing a marker to the cycle ending at its timestamp; they show no measurable
delivery in the unmarked cycles. The longest gaps make the same point: an 80.0 min gap
on 14 Dec (00:40:46 → 02:00:48) coincides with a **0.1 U total reservoir drop and no
bolus**; an 81.3 min gap (17:40:46 → 19:02:02) shows an 8.4 U drop entirely accounted
for by one 8.400 U bolus; a 40.0 min gap (11:55:48 → 12:35:48) shows a **0.0 U drop**.

The raw drop−bolus over a gap interval, before the endpoint marker is removed, is
~0.4 U/h (5.625 U / 14.51 h). That is the endpoint marker's own cycle — not
missing-slot delivery — and is retracted here rather than carried into the finding.

### 3.5 Two cross-checks on the bolus side

The mass balance is only as good as its bolus term, so it was checked against the marker
captures' own `INSULIN` markers (delivered fast amount, deduped by the same rule):

| Window | Nightscout treatments, deduped | CareLink `INSULIN` markers | Equal |
|---|---:|---:|---|
| B (00:00 → 21:37:47) | 38.525 U / 30 rows | 38.525 U / 30 | **yes, to 0.001 U** |
| C (00:00 → 12:05:37) | 8.175 U / 9 rows | 8.175 U / 9 | **yes, to 0.001 U** |
| A (00:00 → 23:45:45, the capture's own end) | 43.075 U / 35 rows | 43.075 U / 35 | **yes, to 0.001 U** |

Window A's full-day bolus of 44.850 U exceeds 43.075 U only because capture A stops at
23:45:45 and two corrections follow it (0.850 U at 23:50:41, 0.925 U at 23:55:41 = 1.775 U),
which the 00:20 capture holds and A cannot.

## 4. What this rules out

1. **A fill near 1.15–1.2 U/h on the marker-less slots.** If the 121.5567 marker-less slots in
   the report window had carried 1.15 U/h, basal in that window would have been **≈ 33.7 U**
   (34.156 U on EP's 0.1 U/slot form, model b). The reservoir says **21.975 U** was delivered in
   that same window — a gap of **≈ 11.7–12.2 U**, which is more than 50× the ±0.1–0.2 U error a
   two-read one-decimal mass balance can carry. EP's models b (34.156 U), c (33.862 U),
   c′ (33.807 U) and e (33.682 U by construction) are arithmetically valid and **measurably
   wrong as descriptions of delivery**.
2. **"Absent ≠ 0 U" as a statement about delivery.** EP §6, item 1 read the 22.0 → 33.682 gap as
   proof that the missing slots carried insulin. The reservoir shows the missing slots
   carry no measurable delivery — after subtracting the endpoint marker's own cycle the
   ≥ 8 min gap residual is −0.475 U over 14.51 h (capture A) and −0.250 U over 12.33 h
   (capture C) — and that the marker sum *is* the delivered basal. What is absent is
   measurable delivery, bounded by the reservoir resolution; no marker is needed for it.
   (EP's arithmetic — 22.0 ≠ 33.682 — stands; its inference from that arithmetic does not.)
3. **The present-slot mean (EP model d, 41.379 U), the 2.4 U/h ceiling (model h, 46.311 U) and
   the step-hold (model f, 35.531 U).** All three now fail against a measured 21.975 U of basal
   in the same window (23.850 U for the whole day), not just against the report total.
4. **That the 33.682 U row is delivered auto-basal over its window.** It cannot be: the pump
   delivered 21.975 U of basal in that exact window (§3.1, window B), and total delivered
   insulin of every kind was 60.500 U. The row is above basal and below total insulin, so it
   is some composite whose definition is not in the CSV (§5).
5. **That the marker stream is an incomplete delivery record.** Against a record that does not
   depend on markers, the markers account for **all** delivered basal on 14 Dec (23.8 of
   23.75 ± 0.1), on the report window (22.0 of 21.975), on 15 Dec to 12:05 (16.6 of 16.625),
   and block by block to within one quantum (§3.3).

## 5. What is not determined

- **Why markers are absent.** Near-zero delivery during those intervals is measured; the
  mechanism is not. LOOP suspension, a minimum-delivery state, a low-rate cycle the wire omits,
  or a reporting rule that suppresses sub-threshold cycles are all consistent with the
  measurement and are not distinguished by anything here. **No vendor semantics claim is made
  or implied.**
- **The composition and cutoff of the 33.682 U row.** It is printed in the CSV's *bolus*
  columns (`Bolus Type` `Normal`, empty `Basal Rate (U/h)`, `Bolus Volume Selected` =
  `Bolus Volume Delivered` = 33.682, `Bolus Source` `CLOSED_LOOP_AUTO_INSULIN`), which is
  consistent with a bolus-domain aggregate but does not say which boluses. Basal alone is
  21.975 U; marker basal 22.0 U + autocorrections 17.225 U = 39.225 U (21.975 + 17.225 =
  39.200 U with the reservoir basal); total insulin is 60.500 U; the row is none of
  them. The cutoff inherited from `snapshotTimelinesRange` (21:37:47Z) remains an assumption.
- **Whether `pump.reservoir` is the pump's own reading.** **INFERRED, not observed.** It
  behaves like an independent device reading (one-decimal quantum; exactly 300.0 and 266.0 at
  refills; non-zero residual inside marker gaps; block differences that are not zero) and
  unlike a value computed from the marker stream, but nothing in the captures shows how
  CareLink populates the field. If it were derived from the same markers, §3.4 would be
  circular — which is why the residual structure, not the agreement, carries the argument.
- **Timestamp lag.** CareLink markers are re-stamped ~1–5 s off Nightscout on fetch. That
  moves a marker across a 5-minute boundary but cannot move a 24-hour total; all comparisons
  here are interval totals, and §3.2 bounds the edge effect directly.
- **2026-12-13 (40.303 U delivered).** Still no marker capture covering 13 Dec, so that row
  is still unreconciled.
- **Whether missing cycles deliver exactly zero.** At one-decimal resolution, the
  endpoint-corrected gap residual is −0.475 U over 14.51 h (capture A) and −0.250 U over
  12.33 h (capture C), below the quantisation floor; zero is the simplest reading and no
  nonzero missing-slot rate is measurable.

## 6. Closure

**ER closes.** EP's successor question was "what does the loop deliver in the ~47 % of slots
with no `AUTO_BASAL_DELIVERY` marker?" and its close condition was "when the marker-less
delivery is measured rather than solved for, or the question is retired". It is measured:
**missing-slot delivery is below the reservoir's measurable floor (endpoint-corrected
≥ 8 min gap residual −0.475 U over 14.51 h; zero-fill reproduces delivered basal to
≤ 0.05 U on a day and ≤ 0.23 U under any window placement tried), so the markers are
effectively complete for auto-basal.**

**What this hands forward** is not a delivery question but a report-definition question: the
`Aggregated Auto Insulin Data` row overstates delivered basal in its window by 11.7 U
(53 %) and understates total insulin by 26.8 U. Its composition is a vendor-report semantics
question, which this repo cannot answer from a CSV row and should not guess at.

**Correction owed to EP.** Because EP §4/§6/§7 rest on the reading this pass refutes, a
dated `## Correction` section has been appended to
`findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md`. It retracts the fill
models and the zero-fill exclusion while preserving EP's arithmetic, its §3.4 stability
result and its §3.8 autocorrection correction, which this pass re-derived unchanged
(17.225 U / 27 markers in the report window; 21.775 U / 32 for the full day).

**Reproduction.** The §2 inputs and the identity in §3.1 are sufficient to recompute every
window total, block and edge-envelope figure above; `numbers.json` carries the derived
values. No network request is involved.


## Correction (2026-12-15) — area RECON: the bolus term was inflated; delivered basal is higher,
and the marker stream is *not* a complete basal record

**Append-only.** Nothing above this line is edited. **Revisions: 1 → 2.**

**What changed the answer.** A CareLink **Data Table** report for 13–14 Dec was obtained after
this page closed (PDF, 1 346 480 B, SHA-256 `921d50e0…b4000b`). It prints, per bolus event, the
amount the pump *set for delivery*, alongside its own daily `Total Bolus` / `Total Basal` split.
Reconciled event by event against the treatment feed (39/39 corrections on 13 Dec, 27/27 on
14 Dec), every **auto-correction** in the feed exceeds the pump's bolus amount by a **constant**:
**+0.211 U** on 13 Dec and **+0.205 U** on 14 Dec, min = max in each day and independent of the
bolus size; every **meal bolus** matches exactly (0.000 U, 6 of 6). The constant is one five-minute
cycle at that day's `maxAutoBasalRate` (2.4635 U/h × 5/60 = 0.2053 → 0.205), and the pump's own
13 Dec split — bolus 49.253 U, basal 26.772 U, total 76.025 U against a 76.1 U reservoir drain —
excludes it from bolus and includes it in basal. **INFERRED** that it is basal insulin co-delivered
with the correction; the report's classification of it is what is observed, not the pump's reason.
Full arithmetic: `findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md`.

### Retraction 1 — §3.1, the three window totals

The bolus term in the identity was every treatment row with `insulin > 0`, and in this feed that
includes the co-delivered basal quantum on each auto-correction. Every delivered-basal figure on
this page is therefore **low by n_corrections × quantum**:

| Window | §3.1 basal | n corr. | Quantum | **Delivered basal** | Check |
|---|---:|---:|---:|---:|---|
| A — 14 Dec UTC day | 23.850 | 34 | 0.205 | **30.820** | markers 23.800 + 6.970 = 30.770 |
| B — the report's window | 21.975 | 27 | 0.205 | **27.510** | markers 22.000 + 5.535 = 27.535 |
| C — 15 Dec partial | 16.625 | 8 | 0.205 | **18.265** | markers 16.750 + 1.640 = 18.390 |

The 13 Dec row this page left unreconciled ("still no marker capture covering 13 Dec") is now
reconciled by the report itself: `Total Basal` **26.772 U**, against 18.525 + 39 × 0.211 =
**26.754 U** (Δ 0.018 U).

### Retraction 2 — §4.5 and §6, "the markers account for all delivered basal"

> **Withdrawn:** "the markers account for **all** delivered basal on 14 Dec (23.8 of 23.75 ± 0.1)
> … and block by block to within one quantum (§3.3)."

The `AUTO_BASAL_DELIVERY` sum is short of delivered basal by exactly the corrections' quanta:
30.820 − 23.800 = **7.02 U on 14 Dec (22.8 %)**, of which 6.97 U is the quantum total; 5.535 U in
the report window (22.000 of 27.535); 1.640 U on 15 Dec (16.750 of 18.390). The missing basal is
real, recorded, and inside the `INSULIN` markers — which is why §3.5 found treatments and
`deliveredFastAmount` equal to 0.001 U: both are inflated by the same amount.

**Restated:** *the marker stream as a whole accounts for all delivered insulin (reservoir drop =
Σ `AUTO_BASAL_DELIVERY` + Σ `INSULIN` + Σ `MEAL`, to the quantum). It is the split between the two
marker types that this page got wrong, not the completeness of the record.*

### Retraction 3 — §3.1, §3.3 and §3.5, the agreement as evidence

`drop − treatment bolus = marker basal sum` is **algebraically forced** once the quantum exists:
subtracting an inflated bolus removes precisely the term that is basal. The edge sweep (worst
|Δ| 0.225 U) and the block table (|Δ| ≤ 0.15 U) therefore bound where a window is *cut*, not
whether the basal markers are complete, and must not be cited for completeness. Two records
agreeing because they share one error is the failure mode AGENTS.md §6 describes as a hash
comparison over a null.

### What survives unchanged, or nearly so

- **§3.4, the ≥ 8 min gap residual: same numbers, different meaning.** 42 gaps, 14.51 h,
  **−0.475 U**. Re-run with the corrected bolus the same gaps give **+6.495 U** against **+6.970 U**
  predicted by the 34 corrections that fall inside them. What the test bounds is delivery that no
  marker records at all: **±0.5 U over 14.5 h**. That bound stands and is the part of this page
  worth keeping.
- **§4.1, the marker-less fill stays refuted, with half the margin.** Delivered basal in the
  report window is 27.510 U, not 21.975 U, so EP's deepest fill model (b, 34.156 U) is 6.65 U
  high rather than 12.2 U, and the row is 6.172 U above delivered basal rather than 11.707 U.
  Still ≫ the ±0.2 U a two-read one-decimal mass balance can carry. **Model g** (flat 1.2 U/h,
  25.956 U) moves from "4.0 U above" to **1.55 U below** — still outside the ±0.23 U bound, so
  still not a description of delivery, but no longer refuted by a wide margin.
- **§5, `pump.reservoir` as the pump's own reading.** Unchanged and now better supported: it is
  the reservoir, not the feed, that agrees with the pump's printed split on both complete windows
  available (13 Dec, and 11–12 Dec in aggregate).

**Limitation.** The quantum is measured on two days (0.211, 0.205) and infers a per-day rate; on
any day whose rate differed by more than ±4 % the revised figure is off by that much of
n_corrections × quantum. The direction of this correction is not in doubt; its third decimal is.
