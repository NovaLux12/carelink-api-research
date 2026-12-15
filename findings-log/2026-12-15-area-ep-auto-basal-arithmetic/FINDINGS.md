# Area EP — auto-basal arithmetic: marker stream vs the CareLink Aggregated Auto Insulin total (2026-12-15)

**Claim:** #386 draft · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 0 of a 0 cap** · **Revisions:** 1

**Evidence class.** **OBSERVED** for every marker count, sum, amount and
coverage figure below: each is recomputed here from read-only `display/message`
captures of the owner's own account (14–15 Dec 2026), not copied from the
predecessor finding. **OBSERVED** for the report CSV's `Aggregated Auto Insulin
Data` rows. **INFERRED** for every fill model, rate implication and composition
reading; each is marked where it appears. No PUBLISHED vendor claim is made.

**Source discipline.** All figures derive from scratch captures and a report CSV
that are **not committed** to this repository; the numbers here are aggregates
(counts, sums, slot coverage, rate implications). No per-marker amount/timestamp
series, no pump serial, no patient identifier and no glucose series is
reproduced. One source throughout — the owner's own authenticated read path —
and no strength word is used for any agreement.

## 1. Question

The CareLink Daily Report prints, per day, a single `Aggregated Auto Insulin
Data` row: `Bolus Type Normal`, `Bolus Source CLOSED_LOOP_AUTO_INSULIN`,
**33.682 U selected and delivered** for 2026-12-14. The loop's own marker stream
for the same window does not sum to that. Area CI recorded the discrepancy and
sketched a fill; this pass does the arithmetic exactly, on three captures and a
report generated two different ways, and asks:

1. What are the marker totals and coverage for the full 2026-12-14 day and for
   the 2026-12-15 partial day?
2. Is the marker series stable across captures (so that the discrepancy is not a
   capture artefact)?
3. Which candidate fills reproduce 33.682 U over the report's
   `00:00:00 → 21:37:47Z` window, and by how much does each miss?
4. Does the total fit **auto-basal alone** or **auto-basal + autocorrections**?

## 2. Methods and request accounting

**Requests to a CareLink host from this lane: 0 of a 0 cap.** No `GET`, `POST`, `OPTIONS`,
token exchange or browser session was issued against `clmedtronic`/`minimed`/
`clcloud` hosts; the `≥ 2 s` inter-request floor is satisfied vacuously. The
inputs were already on disk from the owner's read-only captures:

| Input | Capture instant (UTC) | Window it covers |
|---|---|---|
| `events`/`series`/`aggregates`/`buckets` capture A | 2026-12-14T23:53:20Z | 2026-12-14T00:00:52Z → 23:40:52Z |
| capture B (`events`/`aggregates`) | 2026-12-15T00:20:47Z | 2026-12-14T00:40:44Z → 2026-12-15T00:15:49Z |
| capture C (`events`/`series`/`aggregates`/`buckets`) | 2026-12-15T13:20:01Z | 2026-12-14T13:45:47Z → 2026-12-15T12:10:46Z |
| CareLink Daily Report CSV (13–14 Dec) | generated 2026-12-14T23:53:56Z | Sections A (pump events), B (aggregated auto insulin), C (sensor) |

One further **read-only Nightscout** request (`GET /api/v1/entries/sgv.json`,
owner feed, same host as the bridge) supplied 276 CGM values for §5. That is not
a vendor request and forms no part of a CareLink cap.

**Arithmetic.** All sums are the exact `float` value of `bolusAmount` (a numeric
**string** on the wire) accumulated without per-marker quantisation; every amount
lies on the 0.025 U grid. Slot coverage is computed on UTC 5-minute boundaries
(`floor(epoch/300)`), a marker belongs to the slot containing its timestamp, and
a "missing slot" is a slot boundary with no marker. **Absent is not zero**: no
fill is added to a reported marker sum anywhere in §3; fills exist only in §4 and
are labelled INFERRED.

## 3. What is known

### 3.1 2026-12-14, full UTC day (capture A)

| Quantity | Value |
|---|---:|
| `AUTO_BASAL_DELIVERY` markers | **153** |
| Sum of `bolusAmount` | **23.8 U** |
| First / last marker | 00:00:52Z / 23:40:52Z |
| Span first→last | 23.667 h |
| Expected 5-minute slots (`00:00→24:00`) | 288 |
| Slots holding a marker | 153 (**53.12 %** of 288) |
| Slots with no marker | 135 |
| Mean rate over 24 h (`23.8/24`) | **0.9917 U/h** |
| Mean rate over present cycles (`23.8/(153/12)`) | **1.8667 U/h** |
| Median amount / min / max | 0.2 / 0.025 / 0.225 U |
| Distinct amounts | **9** (0.025–0.225 U) |

Amount distribution: 0.025 ×11, 0.05 ×8, 0.075 ×7, 0.1 ×16, 0.125 ×12,
0.15 ×11, 0.175 ×7, **0.2 ×64**, 0.225 ×17 (total 153; sum 23.8 U).

Gap distribution over the 152 consecutive-marker gaps: 4.8–5.2 min **110**,
(5.2, 10.2] **18**, (10.2, 20.2] **14**, (20.2, 60.2] **8**, > 60.2 min **2**;
maximum gap **81.267 min**.

### 3.2 Four-hour buckets, 2026-12-14 (capture A)

| Window (UTC) | Markers | Sum (U) | Implied U/h | Present / expected slots |
|---|---:|---:|---:|---:|
| 00:00–04:00 | 20 | 2.300 | 0.575 | 20/48 (41.7 %) |
| 04:00–08:00 | 42 | 7.225 | 1.806 | 42/48 (87.5 %) |
| 08:00–12:00 | 35 | 5.475 | 1.369 | 35/48 (72.9 %) |
| 12:00–16:00 | 17 | 2.800 | 0.700 | 17/48 (35.4 %) |
| 16:00–20:00 | 14 | 2.450 | 0.613 | 14/48 (29.2 %) |
| 20:00–24:00 | 25 | 3.550 | 0.888 | 25/48 (52.1 %) |
| **Total** | **153** | **23.800** | **0.992** | **153/288 (53.1 %)** |

### 3.3 2026-12-15, partial day 00:00:00 → 12:10:46 (capture C)

| Quantity | Value |
|---|---:|
| Markers | **107** |
| Sum | **16.75 U** |
| First / last marker | 00:05:51Z / 12:10:46Z |
| Expected 5-minute slots in the window | 146.153 (146 complete starts + 46 s) |
| Slots holding a marker | 107 (**73.21 %**) |
| Slots with no marker | 39.153 |
| Mean rate over the window (`16.75/12.179`) | **1.3753 U/h** |
| Mean rate over present cycles (`16.75/(107/12)`) | **1.8785 U/h** |
| Distinct amounts | 9 (0.025 ×6, 0.05 ×6, 0.075 ×10, 0.1 ×8, 0.125 ×8, 0.15 ×4, 0.175 ×4, **0.2 ×51**, 0.225 ×10) |

Gaps (106): 4.8–5.2 min **91**, (5.2, 10.2] **7**, (10.2, 20.2] **5**,
(20.2, 60.2] **3**, > 60.2 min **0**; maximum **44.967 min**.

| Window (UTC) | Markers | Sum (U) | Implied U/h | Present / expected slots |
|---|---:|---:|---:|---:|
| 00:00–04:00 | 25 | 4.025 | 1.006 | 25/48 (52.1 %) |
| 04:00–08:00 | 42 | 6.475 | 1.619 | 42/48 (87.5 %) |
| 08:00–12:00 | 37 | 6.050 | 1.513 | 37/48 (77.1 %) |
| 12:00–12:10:46 | 3 | 0.200 | 1.115 | 3/2.15 |
| **Total** | **107** | **16.750** | — | — |

The two days are not comparable as totals — 14 Dec is a complete day at 53.1 %
slot coverage, 15 Dec is 12.18 h at 73.2 % — so the only cross-day statement made
here is that the per-present-cycle mean rate is close (1.867 vs 1.879 U/h) while
slot coverage is not (−20 points). Whether coverage itself varies by time of day
or by loop state is not established by two days.

### 3.4 Cross-capture stability (same historical slots, later fetch)

Slot-matched, never instant-matched:

| Capture pair | Common 5-min slots | Amount differences | Timestamp shift (all slots) |
|---|---:|---:|---|
| 23:53:20Z vs 00:20:47Z (27.5 min apart) | **149** | **0** | **−2.000 s**, every slot |
| 23:53:20Z vs 13:20:01Z (13.4 h apart), restricted to 13:45–23:40 on 14 Dec | **52** | **0** | **−1.000 s**, every slot |

In the 52-slot pair neither capture holds a slot the other lacks (0 old-only,
0 new-only). The shift is uniform within a pair but **not monotonic between
pairs** (−2 s over 27 min, −1 s over 13.4 h), so it is not clock drift and not a
data change: the amount series agrees exactly on the common slots (0 differences
at full precision) and the timestamp is re-stamped at fetch. This is why the
whole analysis joins on the 5-minute slot. Consistent with the same-slot re-stamping already recorded for
`maxAutoBasalRate` (2.4635 U/h at 23:53:20Z, 2.4489 U/h at 00:20:47Z and at
13:20:01Z) [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md].

### 3.5 The report's own rows

Section B (`Aggregated Auto Insulin Data`), read directly from the CSV:

| Date | Selected (U) | Delivered (U) | Selected − delivered |
|---|---:|---:|---:|
| 2026/12/14 | 33.682 | **33.682** | 0.000 |
| 2026/12/13 | 40.353 | **40.303** | 0.050 |

Section A (pump events): **74** rows — 39 dated 2026/12/13, **35 dated
2026/12/14**; on 14 Dec these include **2 `USER_SUSPEND`** rows and 2 matching
`NORMAL_PUMPING` resumes, and no other suspend mechanism. Section C (sensor):
**569** rows — 309 dated 13 Dec, **260 dated 14 Dec**, of which **256 carry a
sensor-glucose value**, the last at **21:18:43**. Section A/C counts are stated
without reproducing any row content.

### 3.6 The report's window and the marker stream inside it

Primary window: `2026-12-14T00:00:00Z → 21:37:47Z` (the report's
`snapshotTimelinesRange` end, carried from area CI). Because the report's own
Section C last sensor reading is at **21:18:43Z**, the same arithmetic is also
shown at that earlier boundary.

| Quantity | 00:00→21:37:47 | 00:00→21:18:43 |
|---|---:|---:|
| Expected 5-minute slots | **259.5567** (259 complete starts 00:00→21:35, plus a 167 s stub) | **255.7433** |
| Markers in window | **138** | **137** |
| Sum of `bolusAmount` | **22.0 U** | **21.9 U** |
| Slots holding a marker | 138 (**53.17 %**) | 137 (**53.57 %**) |
| Slots with no marker | **121.5567** | **118.7433** |
| Mean amount per present slot | 0.15942 U | 0.15985 U |
| Implied whole-window mean rate (`33.682/21.63 h` / `33.682/21.31 h`) | **1.557 U/h** | **1.580 U/h** |
| Present-cycle mean rate (`22.0/(138/12)` / `21.9/(137/12)`) | **1.913 U/h** | **1.918 U/h** |

Missing slots are not scattered evenly: over the **260 integer slot starts**
(the last is the 21:35 start, inside the 167 s stub) 122 have no marker, in
**36 runs**, of which **16** are single slots, 6 are two, 4 are three, 2 are
four, 2 are five, and 6 runs are ≥ 6 slots (7, 8, 9, 10, 15, 15). **64 of the
122 missing slot starts (52.5 %) sit inside runs of six or more** — so a missing
slot is frequently part of a multi-hour hole, not isolated jitter.

### 3.7 Autocorrections, recomputed per UTC day

`INSULIN` markers with `activationType=AUTOCORRECTION`, `deliveredFastAmount`
summed (equals `programmedFastAmount` in every marker here):

| Window | n | Sum (U) | Source capture |
|---|---:|---:|---|
| 2026-12-14, full day | **32** | **21.775** | 23:53:20Z |
| 2026-12-14, full day | **33** | **22.575** | 00:20:47Z |
| 2026-12-14, union of the two captures | **34** | **23.550** | both |
| 2026-12-14, ≤ 21:37:47Z (report window) | **27** | **17.225** | 23:53:20Z |
| 2026-12-14, ≤ 21:37:47Z (report window) | **26** | **16.250** | 00:20:47Z |
| 2026-12-15, 00:00 → 12:10:46 | **8** | **5.175** | 13:20:01Z |
| 2026-12-13 late (23:55:45Z, in the 23:53 capture) | 1 | 0.600 | 23:53:20Z |

The full-day figures differ between captures because the rolling window moved,
not because the data changed: the 23:53 capture still holds the 00:05:44Z
autocorrection (0.975 U) and still lacks the two markers delivered after it was
taken (23:50:41Z 0.85 U, 23:55:41Z 0.925 U), which the 00:20 capture holds. The
23:53 capture also still carries a 2026-12-13T23:55:45Z marker, which is
therefore **excluded** from every 14 Dec total above. The report-window figures
are the ones used in §4, and the 23:53 capture is the right source for that
window because the 00:20 window starts at 00:40:44Z, after the 00:05:44Z marker.

### 3.8 Correction to area CI's autocorrection total

Area CI reports "≤ 21:37:47Z: 17.825 U" and "marker basal + autocorrection in
window 39.825 U" [source: findings-log/2026-12-15-area-ci-report-total/FINDINGS.md].
Recomputed strictly inside the window, the autocorrection markers sum to
**17.225 U over 27 markers**, and basal + corrections is **39.225 U**. CI's
17.825 U is exactly 17.225 + **0.600**, and the 23:53 capture carries one
preceding-day autocorrection at **2026-12-13T23:55:45Z** of **0.600 U** (the
next marker after the cut is 21:40:45Z, 0.800 U). CI's full-day line ("33
markers, 22.375 U") includes that same 23:55:45Z row: the 2026-12-14-only full
day is **32 markers, 21.775 U**. CI's direction (the report total sits between
basal alone and basal + corrections) is unchanged; its two absolute figures are
corrected here.

## 4. Candidate reconciliations (all INFERRED)

Target: report delivered total **33.682 U** over 259.5567 slots. Marker basal in
the same window: 22.0 U over 138 present slots; 121.5567 slots carry no marker.
Each row below is a **model**, not an observation.

| # | Model for the slots with no marker | Total (U) | Residual vs 33.682 | Residual % |
|---|---|---:|---:|---:|
| a | zero-fill (absent = 0 U) | 22.0000 | **−11.6820** | −34.7 % of 33.682 |
| b | 1.2 U/h profile basal = 0.1 U/slot | 34.1557 | **+0.4737** | +1.41 % |
| c | 0.1 U/slot, less the 880 s pump-suspended interval | 33.8623 | **+0.1803** | +0.54 % |
| c′ | same, counted on 259 integer slot starts | 33.8067 | +0.1247 | +0.37 % |
| d | mean amount of the present slots (0.15942 U/slot) | 41.3786 | +7.6966 | +22.9 % |
| f | each marker's amount held as a rate to the next marker | 35.5308 | +1.8488 | +5.49 % |
| g | 1.2 U/h over **every** slot in the window (no marker term) | 25.9557 | −7.7263 | −22.9 % |
| h | 2.4 U/h ceiling (0.2 U/slot) on the missing slots | 46.3113 | +12.6293 | +37.5 % |
| e | **solve** the implied rate on missing slots | 33.6820 | 0 | — |

**Model e is the arithmetic, not a mechanism:** (33.682 − 22.0) / 121.5567 =
**0.096103 U/slot = 1.1532 U/h**. On 259 integer starts instead of 259.5567 it is
0.09654 U/slot = 1.1585 U/h. The implied missing-slot rate is thus **1.15 U/h**,
within 4 % of the 1.2 U/h `Basal Rate (U/h)` the report prints on its own start,
suspend and resume rows for both days.

**What the 880 s is, and what it is not.** Area CI's earlier figure of an 880 s
exclusion is real and is now derived exactly — but **not from the marker
events**. The only `LOW_GLUCOSE_SUSPENDED` marker in any capture carries
`deliverySuspended: false` and no interval, and no `AUTO_BASAL_DELIVERY` marker
records suspension. The 880 s comes from the report's Section A pump-event rows:
`USER_SUSPEND 00:27:05 → NORMAL_PUMPING 00:37:08` (**603 s**) and
`USER_SUSPEND 13:53:03 → NORMAL_PUMPING 13:57:40` (**277 s**) = **880 s =
2.9333 slots**. It is a manual pump suspension, and applying a zero-basal
exclusion to it is a model choice: in auto mode the loop's own delivery is what
the markers record, so a pump suspend need not zero auto-basal. Models b and c
bracket the target either way (1.41 % and 0.54 % high).

**The earlier cutoff fits model b more closely.** At the report's own last
sensor reading (21:18:43Z), model b (1.2 U/h fill on the 118.7433 missing slots,
no suspend exclusion) equals **33.7743 U**, a residual of **+0.0923 U (+0.27 %)**
against 33.682 U; model c with the 880 s exclusion is 33.4807 U (−0.201 U). At
the 21:37:47Z snapshot end the same two models are +0.4737 U and +0.1803 U. Both
windows put the fill near 1.2 U/h; the report's own last reading does so more
tightly and makes the late snapshot tail the less natural boundary.

**Why model c is not a fit.** 0.1803 U is 7.2 slot-equivalents at 0.025 U, i.e.
the model misses by more than seven quantum steps on a 0.001 U-printed total.
Nothing here shows the missing slots carried *exactly* profile basal; the
statement the arithmetic supports is narrower: **a fill near 1.15–1.2 U/h on the
marker-less slots reproduces the report total to within 0.5–1.4 %, and no fill
near zero, near the present-slot mean, or at the rate ceiling does.**

## 5. Glucose around missing slots (one Nightscout read, INFERRED reading)

If missing markers were the loop's quiet periods (suspension, minimum delivery),
the glucose preceding them should look different from the glucose preceding
markers. It does not, in the direction that would explain absence as zero
delivery: 5-minute slots in the report window, each scored by the mean CGM value
in the 30 minutes before the slot.

| Class | n slots | Mean SG (mg/dL) | Median | p10 | p90 |
|---|---:|---:|---:|---:|---:|
| slot holds a marker | 138 | **119.6** | 109.8 | 95.3 | 163.8 |
| slot has no marker | 121 | **126.2** | 118.5 | 83.5 | 185.0 |

Mean SG inside the slot itself: 123.6 (present) vs 119.8 (missing) mg/dL. CGM
median over the feed was 115 mg/dL (n = 276, range 53–223). The 30-minute windows
of adjacent slots overlap heavily and the series is autocorrelated, so these are
descriptive, not tested; the only reading offered is that **missing slots do not
sit in lower glucose than present ones** — the opposite of what "no marker means
the loop was suspended or at minimum delivery" would predict. Values are the
feed's own mg/dL; no conversion was applied.

## 6. What is ruled out

1. **Absent = 0 U.** 22.0 U against 33.682 U is a deficit of 11.682 U (34.7 % of
   the report total). A zero-fill reading of the marker stream cannot be the
   report's total.
2. **The report total is not basal + autocorrections in this window.** Basal
   (22.0) + autocorrections (17.225) = **39.225 U**, which is **5.543 U**
   above 33.682 (16.5 % of 33.682; 14.1 % of 39.225). Any composition that adds
   the full autocorrection total is ruled
   out, the more so because basal alone with a profile-rate fill already reaches
   34.156 U.
3. **The report total is not a uniform profile-basal total.** 1.2 U/h over all
   259.5567 slots is 25.956 U, 7.726 U *below* the report. The report's implied
   whole-window rate is 1.557 U/h — above profile basal (1.2) and below the
   present-cycle mean (1.913) — so a model needs both terms: the markers' own
   amounts plus a modest fill.
4. **The missing slots did not carry the present-slot mean (41.379 U) and did not
   sit at the 2.4 U/h ceiling (46.311 U).** Both overshoot by more than 7 U.
5. **A step-hold of each marker's amount to the next marker (35.531 U) does not
   reproduce the total** either — it overshoots by 1.849 U (5.5 %), because the
   long gaps (2 gaps > 60 min, 8 in 20–60 min) hold a high amount for hours.
6. **Missing markers are not a low-glucose or low-delivery signature** (§5):
   glucose before a missing slot is marginally *higher*, not lower. This does not
   prove the missing slots carried basal; it removes the simplest reason to read
   them as zero.
7. **The discrepancy is not a capture artefact.** On 149 and 52 common slots the
   amounts agree exactly across captures 27 minutes and 13.4 hours apart
   (§3.4). The 33.682-vs-22.0 gap survives re-fetching.

## 7. What is not determined

- **The aggregate's composition and cutoff.** The row is labelled
  `CLOSED_LOOP_AUTO_INSULIN` and prints one daily figure; nothing in the CSV says
  whether it is auto-basal alone over all slots, auto-basal plus some subset of
  autocorrections, or a total under another cutoff. The window used here is the
  `snapshotTimelinesRange` end (21:37:47Z), which is an assumption inherited from
  area CI, not a statement in the aggregate row.
- **What a missing marker means.** That the absent slots evidently carried
  delivery near 1.15 U/h is INFERRED from the total, not observed in the marker
  stream. It is equally consistent with (i) the wire omitting low-rate cycles,
  (ii) the wire omitting cycles during some pump state, or (iii) the report
  counting delivery the markers do not represent. No capture distinguishes these.
- **Which fill is right.** Models b, c and c′ all land within 1.4 %; the data do
  not select one. The 880 s suspend exclusion is available (report Section A) but
  its applicability to auto-mode delivery is unestablished.
- **2026-12-13 (40.303 U delivered, 40.353 selected).** No marker capture covers
  13 Dec — the 23:53 capture begins at 2026-12-14T00:00:52Z — so that row cannot
  be reconciled. The 0.050 U selected−delivered gap on 13 Dec (against 0.000 on
  14 Dec) is recorded and unexplained.
- **Whether the report total is a delivered-units witness for `bolusAmount`.**
  It is not: it exceeds the marker sum by 53.1 %, so it cannot be used to upgrade
  `bolusAmount` from "identified and behaviourally validated" to an absolute
  delivered record. That question stays open.
- **The timestamp re-stamping rule** (uniform −1 s and −2 s per capture pair,
  non-monotonic) and **what `maxAutoBasalRate` is a function of** remain open and
  belong to area CM.

## 8. Successor

**ER — what does the loop deliver in the ~47 % of 5-minute slots with no
`AUTO_BASAL_DELIVERY` marker?** What is comparable: this pass fixes the
arithmetic (implied 1.15 U/h on marker-less slots at the snapshot end; 1.19 U/h
at the report's last sensor reading on the same no-exclusion basis, or 1.22 U/h
with the 880 s suspend exclusion, where a 1.2 U/h fill lands within 0.1 U of the
total; 33.682 U total; 138/259.56 slots covered) and rules out zero-fill,
present-slot-mean fill, ceiling fill and basal+autocorrection composition, but
cannot observe the missing slots. What is missing: a delivery record that does
not depend on markers — a pump logbook or reservoir delta over a bounded
interval — or a capture whose marker coverage is materially higher on the same
day. Closes when the marker-less delivery is measured rather than solved for, or
the question is retired. **Assumptions (INFERRED):** that the snapshot end (or
the last report sensor reading) bounds the aggregate and that the report's
printed 1.2 U/h is the rate the missing slots would carry. **Non-duplicate:** CI
established the disagreement; this pass does the candidate arithmetic exactly
and corrects CI's autocorrection total by one boundary marker.

## Correction (2026-12-15) — area ER: zero-fill is not ruled out; the fill is refuted, not fitted

**Append-only.** Nothing above this line is edited. This section retracts the
zero-fill exclusion and the fill models; it does not change the arithmetic
tables above. **Revisions: 1 → 2.**

**What changed the answer.** EP solved for marker-less delivery because it had no
delivery record independent of markers. Area ER supplied one: the Nightscout
`pump.reservoir` series (one-decimal, read-only export), differenced across
bounded intervals and net of boluses:

```
delivered basal = (reservoir@t0 − reservoir@t1) − Σ insulin recorded as bolus in (t0, t1]
```

Full arithmetic, request accounting and limitations:
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md].
Recomputed from the local exports:

| Window | Reservoir drop | Bolus (deduped) | **Delivered basal** | `AUTO_BASAL_DELIVERY` markers | Δ |
|---|---:|---:|---:|---:|---:|
| 2026-12-14 UTC day | 68.7 | 44.850 (37) | **23.850** | 153 → 23.800 | **+0.050** |
| 2026-12-14 00:00:39 → 21:37:46 (the report window) | 60.5 | 38.525 (30) | **21.975** | 138 → 22.000 | **−0.025** |
| 2026-12-15 → 12:05:37 | 24.8 | 8.175 (9) | **16.625** | 105 → 16.600 | **+0.025** |

The agreement survives every window placement tried (start edge displaced by
−300 / −60 / 0 / +60 / +300 s and end edge by −300 / 0 / +300 s, 15
combinations with the marker sum held fixed: worst |Δ| 0.225 U, 0.225 U,
0.200 U; with both edges and markers displaced, 0.05 / 0.125 / 0.125 U) and
every 4-hour block of 14 Dec (six blocks, |Δ| ≤ 0.150 U, total −0.050 U).
After subtracting the
endpoint marker's own cycle from each ≥ 8 min marker-less interval, the residual
is −0.475 U over 14.51 h (capture A) and −0.250 U over 12.33 h (capture C) —
below the one-decimal reservoir resolution, so no nonzero missing-slot rate is
measurable.

### Retraction 1 — §6, item 1 ("Absent = 0 U")

> **Withdrawn:** "**Absent = 0 U.** 22.0 U against 33.682 U is a deficit of
> 11.682 U (34.7 % of the report total). A zero-fill reading of the marker
> stream cannot be the report's total."

**The arithmetic stands; the inference does not.** 22.0 U is indeed 11.682 U
below the row — but the row is not a delivered-basal figure, and a zero-fill
reading of the marker stream *does* reproduce delivered basal: 23.8 U against a
measured 23.85 U on the day, and 22.0 U against a measured 21.975 U **inside
the report's own window**.

**Restated:** *absent = 0 U is what the pump delivered. The marker stream is an
effectively complete record of auto-basal; the 33.682 U row is therefore not
delivered auto-basal over its window, and the deficit is a property of the
report's total, not of the marker stream.*

### Retraction 2 — §4, the candidate reconciliations

Every row of the §4 table except model a was scored against 33.682 U as if that
were a delivery witness. It is not one, so the table's *ranking* no longer
answers a question about delivery:

| §4 model | §4 total | Status after ER |
|---|---:|---|
| a — zero-fill | 22.0000 | **Not ruled out. Correct for delivery** (measured 21.975 U in that window, 23.85 U on the day). The −11.682 residual is against the report row, which is not a basal total. |
| b — 1.2 U/h = 0.1 U/slot | 34.1557 | **Refuted as delivery**: 12.2 U more than the reservoir shows was delivered in the same window. |
| c / c′ — 0.1 U/slot less the 880 s suspend | 33.8623 / 33.8067 | **Refuted as delivery**, same reason. The 880 s suspend derivation (§4, from report Section A) remains correct as a fact about the pump-event rows; its application to auto-mode delivery is now moot. |
| d — present-slot mean | 41.3786 | **Refuted as delivery** (+19.4 U against the measured 21.975 U). |
| f — step-hold to next marker | 35.5308 | **Refuted as delivery.** |
| g — 1.2 U/h over every slot | 25.9557 | **Refuted as delivery**: 4.0 U above the measured 21.975 U. |
| h — 2.4 U/h ceiling | 46.3113 | **Refuted as delivery.** |
| e — solve the implied rate | 33.6820 | Retained **only** as arithmetic: the row implies 1.1532 U/h on marker-less slots, and the loop did not deliver it. As a delivery model it is refuted. |

> **Withdrawn** (§4): "a fill near 1.15–1.2 U/h on the marker-less slots
> reproduces the report total to within 0.5–1.4 %, and no fill near zero, near
> the present-slot mean, or at the rate ceiling does."

**Restated:** *no fill reproduces the report total, because the report total is
not a delivered basal total. A fill near zero reproduces the **delivered**
basal. Whether the row is auto-basal alone under another cutoff, auto-basal plus
a subset of autocorrections, or something else, is undetermined and unaddressed
by any fill model.*

### Retraction 3 — §7, "What a missing marker means"

> **Withdrawn:** "**What a missing marker means.** That the absent slots
> evidently carried delivery near 1.15 U/h is INFERRED from the total, not
> observed in the marker stream. It is equally consistent with (i) the wire
> omitting low-rate cycles, (ii) the wire omitting cycles during some pump
> state, or (iii) the report counting delivery the markers do not represent.
> No capture distinguishes these."

**Restated:** *the absent slots carry no measurable delivery — after the
endpoint marker's own cycle is removed the ≥ 8 min gap residual is −0.475 U over
14.51 h (capture A) and −0.250 U over 12.33 h (capture C). Why the marker is
absent is still open — LOOP suspension, a minimum-delivery state, an omitted
low-rate cycle, or a reporting threshold all remain consistent with the
measurement — but the three earlier readings are no longer equally weighted:
(iii) is refuted, and (i)/(ii) must now explain near-zero delivery rather than
near-profile delivery. No vendor semantics are claimed.*

### What this pass did not change

Re-derived and unchanged: §3.1 and §3.3 counts and sums (153 markers / 23.8 U
full day; 107 / 16.75 U for 15 Dec to 12:10:46); §3.2 four-hour buckets; §3.4
cross-capture stability (0 amount differences on 149 and 52 common slots,
uniform −2 s / −1 s re-stamping); §3.5 the report's Section A/B/C row counts and
the 33.682 / 40.303 delivered values; §3.7 and §3.8 the autocorrection totals
(17.225 U over 27 markers inside the window, 21.775 U over 32 for the day, and
CI's 17.825 U being 0.600 U high by one boundary row); §3.6's window and slot
arithmetic; §5's glucose observation as an observation.

§5's *use*, however, lapses: it was offered to remove the simplest reason to
read missing slots as zero. Missing slots are now measured as giving no
measurable delivery, so the glucose comparison no longer carries that argument
either way and should not be cited for it.

**Limitation stated plainly.** The reservoir series is one decimal, so a two-read
interval carries ±0.1 U (worst case ±0.2 U), and each of the 42 gap intervals
inherits the same ±0.1 U. The claim made here is bounded accordingly: the marker
sum accounts for delivered basal to **≤ 0.05 U on a day and ≤ 0.23 U under any
window placement tried**, and the 1.15 U/h fill is short by **≈ 11.7 U**, which
is more than 50× that bound. Nothing here claims missing-slot delivery is
mathematically zero; the measured residual is below the quantisation floor.



**Correction (2026-12-15, area RECON).** The margins in this section are re-based: delivered
basal in the report window is **27.510 U**, not 21.975 U, because the treatment feed's bolus term
carries one quantum per auto-correction (0.205 U on 14 Dec; the co-delivered-basal reading is INFERRED). So the 1.15 U/h
fill is short by **≈ 6.2 U**, not 11.7 U; model b is 6.65 U high; and model g (flat 1.2 U/h,
25.956 U) is now **1.55 U below** the measured basal rather than 4.0 U above it — still outside
the ±0.23 U bound, so the ranking holds, but by a margin that must be quoted as it now is.
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md]
