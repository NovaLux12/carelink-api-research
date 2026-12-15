# Area RECON — the DataTable reconciles the pump, not the treatment feed: every auto-correction carries a co-delivered quantum that ER and EW subtracted as bolus (2026-12-15)

**Claim:** correction pass over ER (#389) and EW (#390); no separate claim issue · **Date:** 2026-12-15 ·
**Requests to a CareLink host in this lane: 0 of a 0 cap** · **Revisions:** 1

**Evidence class.** **OBSERVED** for every DataTable figure, per-event difference, treatment
total, marker count, marker sum and reservoir drop below: each is re-derived in §3 from the
inputs named in §2, and the DataTable values are read from a document already on disk.
**INFERRED** for exactly four things, marked where they appear: (i) that the fixed per-correction
difference is a *basal* quantum the pump co-delivers with the correction rather than an artefact
of the wire encoding; (ii) that the same per-correction quantum applies on the nine days for which
no DataTable exists; (iii) that `pump.reservoir` is the pump's own reading (inherited from ER §5,
not re-argued here); (iv) that the DataTable's `N:` rows are complete for 14 Dec up to its own cut
at 21:36Z. No PUBLISHED vendor claim is made and no vendor semantics are asserted: the
document is read for its numbers, not its definitions.

**Source discipline.** The inputs are the owner's own read-only exports, held outside this
repository. Only aggregates are reproduced — counts, sums, per-day and per-event *constants*.
No per-event time/amount series, no pump serial, no patient identifier, no glucose value and no
report header text is quoted. The DataTable PDF itself is not committed; its SHA-256 is, so the
exact document can be named without publishing it. **One source** throughout (the owner's pump,
read through three of its own records: the report, the wire markers, the reservoir). No strength
word is used for any agreement between them.

---

## 1. Question

EW built an 11-day auto-basal series from `pump.reservoir` and the treatment feed, and closed it
against the marker stream to 0.05 U on 14 Dec [source:
findings-log/2026-12-15-area-ew-daily-auto-basal/FINDINGS.md]. ER used the same identity to rule
out a marker-less fill [source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md].
Both subtract every treatment row with `insulin > 0` as bolus.

ET printed the report's own daily split — 13 Dec: total 76.0 U, basal 26.7 U, bolus 49.3 U — and
recorded explicitly that it was *not* reconciled with the marker stream and "must not be quietly
substituted into EW" [source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]. EY2 then
obtained the **Data Table** section itself: 25 pages of per-event rows plus printed daily totals,
13–14 Dec (PDF, 1 346 480 B, SHA-256 `921d50e0…b4000b`, generated 2026-12-15T14:39:11Z).

RECON asks the question ET deferred: **does the pump's own daily split agree with the treatment
feed, and if not, which one does the reservoir agree with?** It does not, and the reservoir agrees
with the pump.

## 2. Methods and request accounting

**Requests to a CareLink host from this lane: 0 of a 0 cap.** No `GET`, `POST`, `OPTIONS`, token
exchange or browser session was issued against any `clmedtronic`/`minimed`/`clcloud` host; the
≥ 2 s floor is satisfied vacuously. The PDF read here was fetched by lane EY2 (3 of a 6 cap) and
lane EY3 (5 of a 6 cap), whose ledgers live in those lanes' own scratch directories and are not
committed.

| Input | Rows | Span / content |
|---|---|---|
| DataTable PDF text, 13–14 Dec | 2 337 lines, 34 pp | 25 Data Table pages + printed daily totals; per-event bolus rows with time, `N: x U`, and each auto-correction's "set for delivery" amount |
| `ds_all.json` — `[created_at, pump.reservoir]` | 8 071 (8 058 non-null) | 2026-11-27T20:44:03Z → 2026-12-15T13:45:34Z |
| `tr_all.json` — `[created_at, eventType, insulin, notes]` | 685 (578 correction + 57 meal, 635 with insulin > 0) | same period |
| marker captures × 3 | 194 / 194 / 203 | 13 Dec 23:50Z → 15 Dec 12:54Z |

**Bolus dedupe.** As ER: one adjacent same-amount pair (0.600 U, 1 s apart on 14 Dec) is one
event; the DataTable holds it once (§3.2), which confirms the rule from a record built
independently of Nightscout. Five such pairs exist in the 18-day feed; only this one falls in a
DataTable-covered window.

**Day attribution and resolution.** UTC. `pump.reservoir` is one decimal, so a two-read drop
carries ±0.1 U (worst case ±0.2 U). DataTable amounts are 3-decimal and print on the pump's own
0.05 U bolus increment; the sum of the printed rows differs from the printed total by 0.007 U on
13 Dec, which is per-row display rounding and is carried as such below.

## 3. What the DataTable says

### 3.1 13 Dec 2026, a complete day (OBSERVED)

| Printed value (Data Table, p. 15) | Units |
|---|---:|
| Total insulin delivered | **76.025** |
| Total bolus insulin delivered | **49.253** (65 %) |
| Total basal insulin delivered | **26.772** (35 %) |
| Total auto basal delivery count | 126 |
| Total auto bolus (corrections) | 39 → 21.75 |
| Total food + correction by SmartGuard bolus | 3 → 27.5 |
| Σ of the 42 per-event `N:` rows | 49.246 |

Three internal checks close: 49.253 + 26.772 = **76.025** exactly; 21.75 + 27.5 = 49.25 (the
bolus total to 0.003); and the 42 event rows sum to the bolus total to 0.007.

**The reservoir agrees with the report, not with the treatment feed.** Reservoir 201.2 U at
00:01:52Z → 125.1 U at 2026-12-14T00:00:39Z = **76.1 U** drained, against a printed total of
**76.025 U** (Δ 0.075, inside one quantum). The treatment feed for the same day totals
**57.475 U** of bolus. The feed cannot be describing the same day's bolus, because 57.475 of bolus
plus *any* non-negative basal exceeds the 76.1 U that left the pump.

### 3.2 14 Dec 2026, a partial day — and why it says `--` (OBSERVED)

The Monday block prints `-- U Total Insulin`, `Total Basal -- | --`, and `Total Bolus -- | 33.0U`
(split `Bolus -- | 21.3U + Auto Correction -- | 11.7U`). The `--` is not a loss: **the Data Table
stops at 21:36:09Z on 14 Dec**, which is the same ~21:37Z cut ER inherited from
`snapshotTimelinesRange` and treated as an assumption. It is now observed as a property of the
document: the last row is a bolus delivery at 21:36:09Z and no row after it exists on any of the
25 pages. Basal delivery is not itemised per cycle anywhere in the Data Table — only the daily
total — so a partial day has no basal total to print.

The partial totals do close internally: 30 event rows sum to **32.99** against the printed
**33.0**, and the split matches exactly (meals 5.9 + 7.0 + 8.4 = 21.3; corrections 11.69).

### 3.3 Event-level reconciliation: a constant, per correction, and zero for meals (OBSERVED)

Every DataTable bolus event was matched to the nearest deduped treatment row (largest lag 65 s for
corrections, 282 s for meal boluses — the meal rows carry the *start* of a bolus that the pump
completes later).

| Day | Corrections matched | Treatment − DataTable, per event | Meal boluses matched | Treatment − DataTable, per event |
|---|---:|---|---:|---|
| 13 Dec | **39 / 39** | **+0.211 U** (min = max) | 3 / 3 | **0.000 U** |
| 14 Dec | **27 / 27** | **+0.205 U** (min = max) | 3 / 3 | **0.000 U** |

The difference is **constant within each day and independent of the bolus size** (corrections from
0.245 U to 1.414 U all carry the same +0.211 or +0.205), and it is **absent on every meal bolus**
(6 of 6, both days). A proportional or a rounding effect would scale with the amount; this does
not. It is one addition per *auto-correction event*, and only for auto-corrections.

The two day totals then close exactly:

- 13 Dec: 49.246 (DataTable rows) + 39 × 0.211 = **57.475** = the treatment feed's 13 Dec total,
  to the third decimal.
- 14 Dec, inside the DataTable's own window: 32.99 + 27 × 0.205 = **38.535** against ER's measured
  treatment total for that window, 38.525 (Δ 0.010).

### 3.4 The constant is a five-minute quantum at the day's max auto-basal rate (OBSERVED as arithmetic, INFERRED as mechanism)

The 14 Dec marker capture stamps `maxAutoBasalRate` **2.4635 U/h** on all 153 of that day's
`AUTO_BASAL_DELIVERY` markers. Then

```
2.4635 U/h × 5/60 h = 0.20529 U  →  0.205  (the observed 14 Dec constant, to 3 dp)
```

and 0.205 × 12 = 2.46 U/h, i.e. the constant is one five-minute cycle at that rate. The 13 Dec
constant implies a different rate — 0.211 × 12 = **2.532 U/h** — which no capture covers (the
earliest capture opens at 23:50Z on 13 Dec and holds no basal marker before midnight). So the
constant is **per-day and rate-derived**, not a fixed 0.2 U: the two days differ by 2.9 %, which is
larger than the re-stamping instability of `maxAutoBasalRate` itself (2.4635 → 2.4489, 0.6 %,
recorded in EP). A later capture's 2.4489 U/h would give 0.204, not 0.205 — the observed value
tracks the *contemporaneous* field.

**INFERRED, and the load-bearing inference of this page:** that this quantum is basal insulin the
pump delivers together with the correction and reports in the basal column, rather than, say, a
wire-encoding offset that the report also inherits. The arithmetic that supports it is §3.1: the
pump's own bolus column excludes the quantum (49.253 = Σ `N:` rows), and its own basal column must
therefore contain it, because bolus + basal = total = the reservoir's drain. Two records of one
pump disagreeing about which column a unit belongs in is a bookkeeping difference; that the
reservoir sides with the report's split is the evidence that the *report's* split is the pump's.
Nothing here shows the pump's internal reason for the split, and no vendor document is cited.

### 3.5 Two further checks on the split (OBSERVED)

- **11–12 Dec, a second complete window.** The report's column B (11–12 Dec, 2 days, per-day
  averages) prints total **85.5 U**, bolus **59.8 U**, auto basal **25.7 U**. The reservoir drains
  on those two days were 85.60 and 85.20 U — mean **85.40** against a printed 85.5. Bolus 59.8 × 2
  = 119.6, and 170.80 (reservoir) − 119.6 = **51.2** against a printed basal of 51.4. The
  treatment feed's deduped bolus for those two days is 164.65 U — 45.05 U above the report.
  This window is *not* usable as a daily figure (§5), but it independently reproduces the pattern:
  the reservoir matches the report's split and rejects the feed's.
- **The feed's bolus equals the wire's, exactly.** ER §3.5 already showed treatments =
  `INSULIN` marker `deliveredFastAmount` to 0.001 U. That identity is real and it is the problem:
  both are inflated by the same quantum, which is why ER's and EW's closure tests agreed.

## 4. What this does to ER and EW: every basal total rises by the corrections' quanta

Arithmetic: `delivered basal = reservoir drop − (treatment bolus − n_corrections × quantum)`.
Equivalently `= AUTO_BASAL marker sum + n_corrections × quantum`.

| Window | ER/EW basal (as published) | n corr. | Quantum | **Revised basal** | Independent check |
|---|---:|---:|---:|---:|---|
| 14 Dec full day | 23.850 | 34 | 0.205 | **30.820** | markers 23.800 + 6.970 = 30.770 (Δ 0.050) |
| 14 Dec 00:00 → 21:37 (report window) | 21.975 | 27 | 0.205 | **27.510** | markers 22.000 + 5.535 = 27.535 (Δ 0.025) |
| 15 Dec → 12:05:37 | 16.625 | 8 | 0.205 | **18.265** | markers 16.600 + 1.640 = 18.240 (Δ 0.025) |
| **13 Dec full day** | 18.525 | 39 | **0.211** | **26.754** | **DataTable printed basal 26.772 (Δ 0.018)** |

The 13 Dec row is the decisive one: the revised figure is not compared against another model of the
reservoir, it is compared against the pump's own printed `Total Basal Insulin Delivered`, and it
lands 0.018 U away — a third of one reservoir quantum. (The table's first column is ER's published
figure, so the change is the correction alone; closing the same window on the actual reading instants
00:01:52Z → 2026-12-14T00:00:39Z, a 76.1 U drop, gives 26.854 U in `numbers.json`. The 0.10 U
between the two is which pair of readings the window is closed on.)

**The 14 Dec block table, re-derived** (blocks 1–5 are wholly inside the DataTable's coverage; the
20:00→24:00 block crosses its 21:36Z cut and is not shown):

| Block (UTC) | Drop | DataTable bolus | n corr. | Basal = drop − bolus | Markers + n × 0.205 | Δ |
|---|---:|---:|---:|---:|---:|---:|
| 00:00:39 → 03:55:38 | 3.1 | 0.770 | 1 | 2.330 | 2.430 | +0.100 |
| 03:55:38 → 08:00:42 | 7.9 | 0.245 | 1 | 7.655 | 7.505 | −0.150 |
| 08:00:42 → 12:00:36 | 8.5 | 1.920 | 6 | 6.580 | 6.705 | +0.125 |
| 12:00:36 → 16:00:36 | 19.7 | 15.490 | 9 | 4.210 | 4.645 | +0.435 |
| 16:00:36 → 20:00:37 | 13.0 | 9.960 | 4 | 3.040 | 3.270 | +0.230 |
| **Sum of 1–5** | **52.2** | **28.385** | **21** | **23.815** | **24.555** | **+0.740** |

Every block lands within 0.44 U, i.e. four reservoir quanta; the sum lands at 0.74 U. This is
looser than ER's 0.15 U per block, and honestly so: ER's version compared two quantities that
carried the same error and could agree to the rounding, whereas this version compares the
reservoir against the marker stream plus a rate-derived quantum, which is a real test and shows
real scatter. The per-block direction is not systematic, so nothing is being fitted.

## 5. The 11-day series, revised

`basal_revised = basal_EW + n_corr × quantum`, with the quantum **measured** (0.211 on 13 Dec,
0.205 on 14 Dec) and **assumed** at 0.205 on the other nine days (§6).

| Day (UTC) | n corr. | EW basal | Quantum sum | **Revised basal** | Revised U/h |
|---|---:|---:|---:|---:|---:|
| 2026-12-01 | 49 | 23.025 | 10.045 | **33.070** | 1.378 |
| 2026-12-02 | 33 | 25.925 | 6.765 | **32.690** | 1.362 |
| 2026-12-03 | 54 | 18.700 | 11.070 | **29.770** | 1.240 |
| 2026-12-04 | 43 | 18.375 | 8.815 | **27.190** | 1.133 |
| 2026-12-05 | 31 | 19.825 | 6.355 | **26.180** | 1.091 |
| 2026-12-06 | 35 | 22.525 | 7.175 | **29.700** | 1.238 |
| 2026-12-08 | 27 | 19.100 | 5.535 | **24.635** | 1.026 |
| 2026-12-09 | 26 | 24.400 | 5.330 | **29.730** | 1.239 |
| 2026-12-12 | 31 | 17.000 | 6.355 | **23.355** | 0.973 |
| 2026-12-13 | 39 | 18.525 | 8.229 | **26.754** | 1.115 |
| 2026-12-14 | 34 | 23.850 | 6.970 | **30.820** | 1.284 |
| **11 days** | **402** | **231.25** | **82.644** | **313.894** | **1.189** |

| Statistic | EW as published | **Revised** |
|---|---:|---:|
| Mean | 21.02 U/day | **28.54 U/day** (28.536 series mean; 28.515 at a flat 0.205) |
| Median | 19.83 | **29.70** |
| SD | 2.99 | **3.16** |
| Range | 17.00 – 25.93 | **23.36 – 33.07** |
| Mean effective rate | 0.878 U/h | **1.19 U/h** |
| Auto-basal share of reservoir output | ≈ 26 % (231.25 / 884.50) | **35.5 % (313.894 / 884.50)** |

**The share is the check that matters.** The pump prints, for 13 Dec, `Total Basal 35 % of Total`
(26.772 / 76.025 = 35.21 %). EW's published series implied 26 % — a 9-point discrepancy that no
one had reconciled. The revised series, built from the reservoir and the corrections' count alone,
lands at **35.5 %**. The correction is not a free parameter fitted to the report; the report's own
percentage falls out of it.

**Bounds, stated exactly.** Only 13 and 14 Dec have a DataTable, so only those two days have a
*measured* quantum; the other nine carry an assumed one, which is the single INFERRED step in this
table. Its size is bounded by the two measured values: at a flat **0.205** the mean is 28.515; at a
flat **0.211**, 28.734; the two days that are measured use their own values. If the true quantum on
an unmeasured day sat anywhere in 0.19–0.22 — a range five times wider than the two measured values
differ by, and wide enough to cover a rate change from 2.28 to 2.64 U/h — the mean moves over
**27.97 – 29.06 U/day** when all eleven days take a flat quantum in 0.19–0.22; fixing only the nine unmeasured days at one value gives the narrower **28.09 – 28.98 U/day**. The *direction and rough size* are certain: EW's figures are lower bounds,
and every one of the eleven days moves up by **5.3–11.1 U**. Nothing in this revision depends on
the 33.682 U report row.

## 6. What survives of ER's missing-slot conclusion — and what does not

ER closed EP's question by measuring marker-less delivery against the reservoir and finding none.
That conclusion **survives in a narrower form, and one of its three supports does not survive at
all.**

**Survives — the refutation of a marker-less fill.** EP's fill models needed 11.7 U of extra basal
in the report window. With corrected bolus the delivered basal in that window is **27.510 U**, so
the deepest of them (model b, 34.156 U) is 6.65 U high, model g (1.2 U/h flat, 25.956 U) is now
1.55 U *low*, and the row itself is 6.172 U above delivered basal instead of 11.707 U. The
refutation stands on its margin (6.2 U ≫ the ±0.2 U a two-read mass balance can carry) but the
margin is **half** what ER published, and model g's status changes from "refuted by 4.0 U above" to
"1.55 U below, still outside the ±0.23 U bound". EP's `## Correction` section needs this number
changed; its ranking is otherwise unaffected.

**Survives — nothing is delivered that no marker records.** `reservoir drop = Σ AUTO_BASAL_DELIVERY
+ Σ INSULIN + Σ MEAL` still holds to the quantum. Total accounting is intact; it is the *split*
between the two marker types that ER got wrong.

**Does not survive — "the markers account for all delivered basal" (ER §4.5, §6).** They account
for all delivered basal *minus* the corrections' quanta. Measured against the mass balance the
`AUTO_BASAL_DELIVERY` sum is short by 30.820 − 23.800 = **7.02 U on 14 Dec (22.8 %)**, of which
6.97 U is the quantum total and the rest is reservoir rounding; the same shortfall is 5.535 U in the
report window (22.000 of 27.535) and 1.640 U on 15 Dec (16.600 of 18.240). The missing basal is
inside the `INSULIN` markers, not absent.

**Does not survive as evidence — the identity itself (ER §3.1, §3.3, §3.5).** `drop − treatment
bolus = marker basal sum` is *algebraically forced* by the quantum: subtracting an inflated bolus
removes exactly the term the model says is basal. ER's edge-sweep (worst |Δ| 0.225 U) and block
table (|Δ| ≤ 0.15 U) therefore bound the *placement* of a window, not the completeness of the
marker stream, and cannot be cited for completeness. That two records agree because they share one
error is precisely the failure mode AGENTS.md §6 lists as a hash comparison over a null.

**Survives, numerically unchanged, and now interpretable — the ≥ 8 min gap residual (ER §3.4).**
42 gaps, 14.51 h, drop − treatment boluses − endpoint markers = **−0.475 U**. Re-run with the
corrected bolus the same gaps give **+6.495 U**, against **+6.970 U** predicted by 34 corrections ×
0.205 that fall inside those gaps. So the gap test was measuring the quanta and cancelling them, and
what it actually bounds is *delivery that no marker records at all*: **±0.5 U over 14.5 h**. That
bound survives, and it is the part of ER worth keeping. The mechanism question ER deliberately left
open (why a basal marker is absent on a cycle) is untouched by any of this.

**A claim ER made that now reads backwards.** ER §4.2 said the residual "shows no measurable
delivery in the unmarked cycles". True as stated, but the negativity of the residual — the pump's
drop came out *slightly less* than the endpoint markers — is weak positive evidence that a handful
of corrections sit inside those gaps, which is the opposite of the reading ER gave the sign.

## 7. What is not determined

- **Whether the quantum is basal in the pump's own ontology,** as opposed to a wire-encoding offset
  that the report also inherits. §3.4 shows it is basal *as the report classifies it*; whether the
  pump thinks of it as co-delivered basal, as a merged delivery record, or as an accounting quirk is
  not in any document read here. **No vendor semantics claim is made.**
- **The per-day quantum on the nine days without a DataTable.** Assumed 0.205; bounded at
  0.19–0.22 in §5. The 13 Dec value (0.211) proves it varies day to day, so a single value for all
  days cannot be exactly right.
- **Why a report which prints per-event bolus rows does not print per-cycle basal rows.** The Data
  Table itemises 42 and 30 bolus deliveries and gives basal only as a daily total and a count (126
  on 13 Dec). Whether that is a page limit, a design choice, or a data-source boundary is not
  determined.
- **The composition of the 33.682 U row** — undetermined in ER §5 and still undetermined. What has
  changed is only the size of its excess over delivered basal (6.172 U in its window).
- **Whether EW's excluded days re-enter.** With the quantum applied the residuals shrink but none
  closes: 12-07 −31.225 → −17.90; 12-10 +4.750 → +0.650 (0.027 U/h — nearly closing, which would
  make EW's duplicate claim for that day unnecessary); 12-11 −10.850 → +1.86; 11-30 47.850 →
  44.570. The three exclusions stand, but 12-10's *reason* should be restated as "still below the
  0.5 U/h screen after the quantum", not "duplicated rows".
- **11 Dec.** The feed's bolus for that day (96.450 U) exceeds the day's entire reservoir drain
  (85.60 U), so that day carries a feed defect larger than the quantum (after removing 62 × 0.205 =
  12.71 U, ~26 U remains unaccounted). The 11–12 Dec printed window (§3.5) confirms the report's
  bolus is far below the feed's, but no daily split is available to apportion it.

## 8. Closure

RECON closes the question ET deferred and answers it against the pump's own document: **the daily
basal/bolus split does reconcile — with `pump.reservoir`, and only after the treatment feed's
per-correction quantum is removed.** ET's warning ("must not be quietly substituted into EW") was
right, and the substitution now goes the other way: EW's series is the one that must move.

The consequence for the headline figure audited here: **the 11-day mean auto-basal is
28.54 U/day, not 21.02 U/day** (28.536 series mean; band 27.97–29.06 at a flat per-day quantum 0.19–0.22), the median 29.70, the range 23.36–33.07, the
mean effective rate 1.19 U/h, and the auto-basal share of reservoir output 35.5 % — which is the
percentage the pump itself prints for the one day it can print it.

The ER, EW and EP corrections were applied as append-only `## Correction` sections in this PR
(AGENTS.md §3); their retraction history stays on the page.

**What this hands forward** is no longer a delivery question but two document questions: what the
`Aggregated Auto Insulin Data` row is (33.682 U, still unexplained), and why the Data Table
itemises boluses and not basal cycles.

**Reproduce.** `numbers.json` carries the aggregate daily sums, per-day/type difference
distributions, window mass balances, revised daily table, summary statistics, gap re-run and block
table. The per-event scratch script and `events-scratch-only.json` (a personal insulin series) were
kept in scratch and are not committed (§7); re-running therefore needs the owner's scratch inputs
and no network request.

The per-event scratch script was not committed; no command in this directory re-creates it.
