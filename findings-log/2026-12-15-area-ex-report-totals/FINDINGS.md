# Area EX (revision 2) — the report's bolus figures are **delivered** bolus; a per-correction offset of 0.211 / 0.205 U is the insulin the pump's aggregate puts on the **basal** side (2026-12-15)

**Claim:** #393 · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 0 of a 0 cap**
· **Revisions:** 2 · **Supersedes revision 1 of this area; bounds the composition left open by CI, EP, ER and ET.**

**Verdict.** Revision 1 concluded that the CSV `Aggregated Auto Insulin Data` row is
`delivered basal + the report's printed Auto Correction`, and that only *which corrections the
report counts* was unresolved. **The first half was wrong and the second half is now answered.**
The PDF's new `Data Table` section exposes the pump's own per-bolus rows and its own Daily Totals
block, and they settle all three quantities:

1. **The report's `Auto Correction` is the pump's own correction set** — the boluses the pump logs as
   `Auto Correction Bolus set for delivery` — 39 events / 21.746 U on 13 Dec and 27 / 11.690 U on
   14 Dec. Revision 1's thirteen eliminated candidate rules were eliminated because the classifying
   dimension (the pump's per-bolus type flag) was absent from the CSV. It is present in the PDF.
2. **The report's `Total Bolus` is the sum of delivered bolus rows**, to 0.007 U on 49.253 U on
   13 Dec and to 0.01 U on 33.0 U on 14 Dec — not a marker or treatment sum.
3. **The CSV row is not `delivered basal + Auto Correction`.** That reading is refuted by **8.297 U
   on 13 Dec** and **5.518 U on 14 Dec**. The row reproduces instead as *the basal the pump's
   basal-record stream adds up to* + *the auto-correction the pump records as delivered*, to 0.008 U
   on the one day both terms are directly observable.

The single unresolved number is narrow and now has a shape: for **every** correction on a given day,
the amount in the Nightscout/treatment stream exceeds the amount the pump records as delivered by a
**constant that does not vary event to event** — 0.211 U on 13 Dec (39 of 39) and 0.205 U on 14 Dec
(27 of 27). The same insulin, counted on the other side of the basal/bolus line — the two streams'
*totals* agree (76.032 vs 76.025, §3.4) while their split differs by exactly that offset. `0.211` and
`0.205` are **not** basal-pulse sizes and **not** a rounding of the pump's 0.025 U command grid; what
produces the day-to-day difference of 0.006 U is **not identified** (§6).

**Evidence class.** **OBSERVED** for every figure below: each is read out of, or recomputed from, an
artefact that already existed on disk before this lane started, and each is reproduced by
`ex3_analysis.py` → `ex3c_markers.py` → `ex3_build.py` into `numbers.json`. **INFERRED** in exactly
three places, marked where they appear: (i) that the report window for both days ends at ≈`21:37Z`
rather than at midnight, (ii) that the 0.007 U gap between the printed `Total Bolus` and the summed
delivery rows is per-row display rounding, and (iii) the 13 Dec value of the *basal-record* term,
which no marker capture covers. **No PUBLISHED vendor claim and no vendor semantics are asserted
anywhere**: every statement about the report is about the arithmetic of numbers the report prints,
never about what the vendor means by a label.

**Source discipline.** Inputs are the owner's own read-only exports and the owner's own report
renders, all held outside this repository. Only aggregates are reproduced — counts, sums, per-window
differences, and one constant. `numbers.json` carries no per-event amount list, no sensor glucose
value, no carb total, no pump serial and no patient identifier; the two PDF text extractions it is
built from **do** contain a pump serial and the patient name in the page header, and are not for
commit. One source throughout (the owner's read path, one vendor chain), so **no strength word is
used for any agreement** in this document.

---

## 1. Question, and what changed

`docs/11` §EX asks what the CSV row (33.682 U on 14 Dec) and the PDF Daily Review split
(26.7 / 49.3 U on 13 Dec; 33.0 U Total Bolus on 14 Dec) are composed of
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md].

Revision 1 had no per-bolus type anywhere, so it could only push the question down to "which
corrections does the report count" and report a bounded negative over thirteen candidate rules. The
`reportShowDataTable` render removes that floor. What each prior result becomes is stated rather
than glossed:

| Prior result | Status after revision 2 |
|---|---|
| CI: the row is 33.682 U against a 22.0 U marker sum, "**+11.682 U** unexplained" [source: findings-log/2026-12-15-area-ci-report-total/FINDINGS.md] | **The 22.0 U is the pump's auto-basal record sum for the window** (reproduced here: 138 events, 22.000 U). CI's arithmetic was right; the quantity it lacked was the correction term, 11.690 U. 22.000 + 11.690 = 33.690 against 33.682. |
| EP: 40.303 / 33.682 vs "marker 22.0 U (138)"; basal+autocorr 39.225 U [source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md] | **Reproduced digit for digit.** EP's 39.225 U is the *marker-stream* total, which is a different quantity from the CSV row and from delivered insulin (§3.4). |
| ER/EW: delivered basal 23.85 U, fast insulin 44.85 U on 14 Dec; markers agree with the drop to ≤ 0.23 U [source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md] | **The 44.85 U is the treatment stream, not delivered bolus.** Over the window where the pump's rows exist, delivered bolus is **32.990 U** and delivered basal **27.51 U** — 5.535 U of ER's bolus figure is insulin the pump classifies as basal. The drop and the marker agreement reproduce; the partition does not. |
| ET: the PDF prints the Daily Review split, and 14 Dec prints `TDD`/`Total Basal` as `--` [source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md] | **Reproduced**, and the `--` is now explained: the pump's own row stream for 14 Dec stops at `21:36:09Z`, so the day has no totals block. |
| Revision 1: "row = delivered basal + printed Auto Correction, residual ≤ 0.13 U" | **Refuted as a composition** and explained as an accident of two compensating errors (§4.2). The arithmetic relation still holds numerically *because* the two errors are the same number. |
| Revision 1 §5: thirteen candidate rules eliminated; "which corrections the report counts is not resolved" | **Resolved.** The report counts the pump's `Auto Correction Bolus set for delivery` events. The eliminated rules were eliminated because they keyed on time/amount/meal-proximity; the real key is the pump's per-bolus type. |

## 2. Methods and request accounting

**Requests to a CareLink host from this lane: 0 of a 0 cap.** No `GET`, `POST`, `OPTIONS`, token
exchange or browser session was issued against any `clmedtronic` / `minimed` / `clcloud` host; the
≥ 2 s spacing floor of `AGENTS.md` §8 is satisfied vacuously. The two PDFs were produced by sibling
lanes minutes before this one ran (3 requests in the `DataTable` lane, 5 in the `InsulinAssessment`
lane), and this lane only read their text extractions.

| Input | Content used | Note |
|---|---|---|
| `report.txt` — `pdftotext -layout` of the 34-page `DataTable` PDF | 72 delivery rows, 66 `Auto Correction Bolus set for delivery` lines, 6 `SmartGuard Glucose Correction and Food Bolus set for delivery` lines, one Daily Totals block | 13–14 Dec; `%PDF-1.4`; 1 346 480 B |
| `ia.txt` — `pdftotext -layout` of the 9-page `InsulinAssessment` PDF | the same 1-dp Daily Review figures | used only as a render-stability check |
| Nightscout devicestatus export | `[created_at, pump.reservoir]`, 8 071 rows (13 null dropped) | 2026-11-27T20:44Z → 2026-12-15T13:45Z |
| Nightscout treatments export | `[created_at, eventType, insulin]`, 685 rows → 680 after the ER/EW dedupe | same period |
| Four pump marker captures | 591 raw markers → 260 auto-basal + 43 autocorrection + 5 meal | coverage starts 2026-12-13T23:55:45Z |
| Two CareLink daily-report CSVs | the `Aggregated Auto Insulin Data` rows | generated 2026-12-14T23:52:59Z / 23:53:56Z |

**Parsing rule, stated so it can be re-run.** A `… set for delivery` line and its timestamp are on
different physical lines: the set line comes first, its own timestamp line within the next few lines,
and the delivery row (`N: X U`) one line later. The parser attaches a set event to the first
timestamped line after it, stopping if another set line intervenes. Result: **72 set lines, 72
delivery rows, 0 unresolved, 1:1** — and the two sums are equal to the digit (§3.2), which is the
parse-validity control. A parser that mis-attributed a set line would break that equality.

**Dedupe rules.** Marker repeats inside a capture are collapsed when the amount is identical and the
timestamps are ≤ 5 s apart (591 → 308: 464→260 auto-basal, 111→48 insulin, of which 43
`AUTOCORRECTION` and 5 `RECOMMENDED`). Treatments are collapsed when the amount is identical and rows
are ≤ 120 s apart, any `eventType` (the ER/EW rule): 685 → 680.

**Windows.** `W13` = the 13 Dec UTC day, complete. `W14r` = 14 Dec `00:00:00 → 21:37:47Z`, the
report-window end EP inherited from `snapshotTimelinesRange`
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md]. The pump's own rows
support it from the other side: the last 14 Dec delivery row in the `DataTable` is `21:36:09Z` and
the last 14 Dec sensor row in the CSV is `21:18:43Z`, so `21:36`–`21:37` is where the uploaded record
stops, not where the day stops. A reservoir read exists within 113 s of every boundary used.

**The identity measured** is ER's, unchanged:

```
delivered basal = (reservoir@t₀ − reservoir@t₁) − Σ bolus the pump records as delivered in (t₀, t₁]
```

with the bolus sum now taken from the pump's own rows rather than from the treatment stream. Because
`pump.reservoir` is one decimal, every window basal carries ±0.1 U per read and both edge conventions
are reported.

## 3. OBSERVED

### 3.1 The `DataTable` block for 13 Dec, verbatim

The report prints one Daily Totals block, on the 13 Dec page, as an event at `23:59:59`. The 14 Dec
page header reads `-- U Total Insulin` and has no block.

| Field | Printed |
|---|---|
| Total Insulin Delivered | **76.025 U** |
| Total Bolus Insulin Delivered | **49.253 U**, 65 % of Total |
| Total Basal Insulin Delivered | **26.772 U**, 35 % of Total |
| Total Auto Bolus (count, insulin) | **39, 21.75 U** |
| Total Food + Correction Bolus Estimated by SmartGuard Bolus (count, insulin) | **3, 27.5 U** |
| Total Auto Basal Insulin Delivered | **26.772 U** |
| Total Auto Basal Delivery Count | **126** |

Two facts about this block: `Total Basal` and `Total Auto Basal` are the **same number** (the report
prints 26.772 twice), and the block is internally exact — 49.253 + 26.772 = 76.025 to the digit.

### 3.2 The bolus side decomposes exactly, on both days

Every row in the `Insulin` column is a bolus row — the section carries **no basal row at all**
(`N:` is the only type present), so basal appears in this section only as the two total fields.

| Day | Delivery rows | Sum | = meal set events | + auto-correction set events | Residual |
|---|---:|---:|---|---|---:|
| 13 Dec (complete) | 42 | **49.246** | 3 × 27.500 | 39 × **21.746** | **0.000** |
| 14 Dec (to `21:36:09Z`) | 30 | **32.990** | 3 × 21.300 | 27 × **11.690** | **0.000** |

So on both days the pump's bolus deliveries split into exactly two named classes, and the group
sizes are 39 + 3 = 42 and 27 + 3 = 30. The three meal events are 6.2 + 14.3 + 7.0 = 27.5 U and
5.9 + 7.0 + 8.4 = 21.3 U. **This is what revision 1 could not see and is the answer to its §5:** the
report's `Auto Correction` is not a subset selected by any rule over time or amount — it is the pump's
`activationType` `AUTOCORRECTION` class, 39 events on 13 Dec and 27 in `W14r`.

### 3.3 `Total Bolus` is the delivered sum, and the 1-dp figures are remainders of 1-dp inputs

- `Total Bolus` 49.253 against the summed rows 49.246 — **+0.007**. The correction rows agree in
  count (39) and the 3 meal rows sum to exactly 27.5 on both sides, so the 0.007 sits entirely on the
  correction side. **INFERRED (bounded):** per-row 3-dp display rounding; 42 rows ×
  ±0.0005 = ±0.021, so 0.007 is inside the band. No alternative is tested.
- 14 Dec: the Daily Review prints `Total Bolus 33.0 U` and the rows sum to 32.990 — consistent at
  1 dp.
- The Daily Review's `Total Basal` is **a remainder of already-rounded figures**, not the 3-dp value:
  `76.0 − 27.5 − 21.8 = 26.7`, against the `DataTable`'s `76.025 − 27.5 − 21.753 = 26.772`. The two
  sections therefore print `26.7` and `26.772` for the same quantity, and neither is a rounding of
  the other — one is 1-dp remainder arithmetic. Revision 1 read the 0.072 U gap as a residual; it is
  a display artefact of the report subtracting rounded numbers.
- The **percentages nest, and do not partition the day**: 49.253/76.025 = 64.8 % → 65 % and
  26.772/76.025 = 35.2 % → 35 % share `TDD`, but 21.753/49.253 = 44.2 % → 44 % and
  27.5/49.253 = 55.8 % → 56 % share **`Total Bolus`, not `TDD`**. Reading `65 %` and `44 %` as two
  fractions of the day over-counts. (21.753/76.025 is 28.6 %, so the 44 % cannot be a share of `TDD`.)

### 3.4 The treatment and marker stream carries the same total, split differently

| Stream | Basal | Bolus | Total |
|---|---:|---:|---:|
| Pump aggregate (PDF, 13 Dec) | 26.772 | 49.253 | **76.025** |
| Pump row stream (13 Dec) | — | 49.246 | — |
| Treatments / markers (13 Dec) | 18.557 = `row − delivered corrections` (`76.025 − 57.475` = 18.550, inside the 0.007 display gap) | 57.475 = 27.5 + 29.975 | 76.032 |
| Pump aggregate over `W14r` | 27.51 *(reservoir − rows)* | 32.990 | **60.500** = the drop |
| Treatments over `W14r` | 21.975 = 60.5 − 38.525 | 38.525 = 21.3 + 17.225 | 60.500 |
| Auto-basal record stream over `W14r` | **22.000** (138 events) | — | — |

The totals agree (76.032 vs 76.025, Δ 0.007; 60.500 vs 60.500) while the **split differs by 8.229 U
on 13 Dec and 5.535 U on `W14r`**, always in the same direction: the treatment stream calls it bolus,
the pump's aggregate calls it basal.

### 3.5 The difference is a day-constant, per correction

Pairing each treatment correction to the pump's own correction event by timestamp (1:1, zero
unmatched either side, worst |gap| 65 s on 13 Dec and 50 s on `W14r`):

| Day / window | Corrections | Treatments sum | Pump's delivered sum | Difference | Distinct per-event differences |
|---|---:|---:|---:|---:|---|
| 13 Dec | 39 / 39 paired | 29.975 | 21.746 | **8.229** | **{0.211}** |
| 14 Dec `W14r` | 27 / 27 paired | 17.225 | 11.690 | **5.535** | **{0.205}** |

**Every correction on a given day carries the same difference to the last digit.** That fixes the
character of the residual: it is not noise, not a per-event rounding and not a per-event quantity at
all. Two structural facts sharpen it:

- **The treatment amounts lie exactly on the pump's 0.025 U command grid** (39/39 and 27/27); the
  pump's *delivered* amounts lie on a **shifted** grid — residue `0.014` mod 0.025 on 13 Dec and
  `0.020` on 14 Dec, a difference of 0.006 that is exactly `0.211 − 0.205`.
- So the pump commands on a 0.025 grid and records a delivery **reduced by a day-specific constant**.
  The constant is not the same on the two days.

### 3.6 The CSV aggregated row

Both rows sit in the bolus columns (`Bolus Type Normal`, empty `Basal Rate (U/h)`), are stamped
`00:00:00`, and carry `Bolus Source CLOSED_LOOP_AUTO_INSULIN`:

| Day | Selected | Delivered |
|---|---:|---:|
| 2026-12-13 | 40.353 | **40.303** |
| 2026-12-14 | **33.682** | **33.682** |

The 14 Dec row is identical in both CSV renders. Tested against the pump's own quantities:

| Candidate | 13 Dec | 14 Dec `W14r` | Verdict |
|---|---:|---:|---|
| delivered basal + `Auto Correction` | 26.854 + 21.746 = **48.600** | 27.51 + 11.690 = **39.200** | **refuted**, by 8.297 / 5.518 U |
| total insulin − meals | 76.025 − 27.5 = **48.525** | 60.500 − 21.3 = **39.200** | **refuted** |
| total insulin − treatments bolus | 76.025 − 57.475 = **18.550** (76.1 → 18.625) | 60.5 − 38.525 = **21.975** | that is the *basal-record* term, not the row |
| basal-record stream + delivered `Auto Correction` | 18.557 + 21.746 = **40.303** *(basal term is the remainder: fitted, not tested)* | 22.000 + 11.690 = **33.690** | **fits, +0.008 U on the one day both terms are measured** |
| marker-stream total (basal records + treatment corrections) | 18.557 + 29.975 = **48.532** | 22.000 + 17.225 = **39.225** | refuted |
| a cumulative prefix of the delivered rows | — | — | **refuted**: no prefix on either day is within 0.02 U |

**The row mixes two streams.** Its correction term is the pump's *delivered* correction total
(21.746 / 11.690), not the treatment total (29.975 / 17.225); its basal term is the pump's
*auto-basal record* total (22.000 U measured directly on `W14r`; 18.557 U implied on 13 Dec, where no
capture covers the day). Neither term on its own is "basal" or "bolus" in the Daily Totals sense.

## 4. What now holds, and the one thing that does not

### 4.1 Identity A (revised) — the report's bolus side

`Total Bolus` (PDF) = `Σ delivered bolus rows` (DataTable) = meals + `Auto Correction`, on both days,
to 0.007 U. `Auto Correction` = the pump's `activationType AUTOCORRECTION` set. There is no subset
rule left to find.

### 4.2 Why revision 1's identity *looked* exact

Revision 1 wrote `row = delivered basal + printed Auto Correction` using a delivered basal computed
as `drop − treatment bolus`. That basal is **not** delivered basal: it is the basal-record stream,
which is short by exactly the per-correction excess. So revision 1's basal was 8.229 U too low on
13 Dec and the *correction* term it compared against was 8.229 U too high — and the row sits between
them. **Two errors of the same size, in opposite directions, produce a fit with no explanatory
content.** That is the specific failure this revision exists to record: a residual under 0.13 U was
treated as agreement when the two quantities being compared were each off by 8.2 U.

### 4.3 The composition in one line, with its evidence class

```
CSV aggregated row  =  (basal as the pump's basal records sum it)  +  (auto-correction as delivered)
                    =  (delivered basal − X·n)  +  Σ delivered auto corrections
   X = 0.211 U (13 Dec, n=39), 0.205 U (14 Dec, n=27)
```

- **OBSERVED** for `W14r`: 22.000 + 11.690 = 33.690 against 33.682, residual **+0.008 U** — both terms
  measured without reference to the row's own value.
The reservoir-closure narrative and the INFERRED co-delivered-basal reading are developed in
[source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md].

- **INFERRED (assumption stated)** for 13 Dec: the basal-record term is taken as `row − delivered
  auto corrections` = 18.557 U, because the marker captures start at `23:55:45Z` on 13 Dec and cover
  none of that day. The implied term is consistent with the model — 18.557 is 8.215 U below the
  printed delivered basal of 26.772, against `X·n` = 8.229 — but on this day the model is fitted, not
  tested.

### 4.4 The reconciliation of 40.303 and 33.682, stated as the residual it is

| | 13 Dec | 14 Dec `W14r` |
|---|---:|---:|
| reservoir drop | 76.0 – 76.1 | 60.5 – 60.6 |
| − delivered bolus (pump rows) | 49.246 | 32.990 |
| = delivered basal | **26.854** | **27.510** |
| printed `Total Basal` | 26.772 | `--` |
| delivered basal − printed | 0.082 (within the 0.1 U read step) | — |
| auto-basal record stream | 18.557 *(implied)* | **22.000** (measured) |
| delivered basal − auto-basal records | 8.297 | 5.510 |
| `X·n` from §3.5 | 8.229 | 5.535 |
| `X·n` vs (delivered basal − auto-basal records) | **0.068 U** | **−0.025 U** |

Every gap above is inside one 0.1 U reservoir read step and none of them is zero. The honest
statement is therefore two-part: the **fit** of the row to "basal records + delivered corrections" is
+0.008 U on the day it can be tested, and the **explanatory gap** between `X·n` and the difference
between delivered basal and the basal records is 0.068 / 0.025 U — the size of the measurement floors,
not of a resolved quantity.

```mermaid
flowchart TD
    A["PDF DataTable<br/>per-bolus rows + totals"] --> B{"are the 72 bolus rows<br/>meals + auto-corrections?"}
    B -- "yes, residual 0.000 both days" --> C["Auto Correction = the pump's<br/>activationType AUTOCORRECTION set<br/>(39 / 27 events)"]
    B -- "no" --> X["not observed"]
    C --> D{"is Total Bolus the summed rows?"}
    D -- "yes, 49.246 vs 49.253; 32.990 vs 33.0" --> E["Total Bolus = delivered bolus,<br/>not a treatment sum"]
    D -- "no" --> X
    E --> F{"is the CSV row<br/>delivered basal + auto correction?"}
    F -- "no: 48.600 vs 40.303;<br/>39.200 vs 33.682" --> G["revision 1's composition<br/>is refuted"]
    F -- "yes" --> X
    G --> H{"is the row<br/>auto-basal records + delivered corrections?"}
    H -- "yes: 33.690 vs 33.682 (W14r)" --> I["row mixes a basal-record term<br/>with a delivered-correction term"]
    H -- "13 Dec not directly testable" --> J["inferred: 18.557 + 21.746"]
    I --> K["Unresolved: why X = 0.211 / 0.205,<br/>constant per day, differing by 0.006"]
    J --> K
```

## 5. Bounded negative — what the residual is **not**

The target is `X` = 0.211 U on 13 Dec (39 events, invariant) and 0.205 U on 14 Dec (27 events,
invariant). Each rule below was tested against both days where the artefacts allow it, and is marked
eliminated only where it fails at least one:

| Candidate | Result |
|---|---|
| An extra basal pulse drawn from the observed `AUTO_BASAL` record distribution | **Not supported by that distribution; not excluded as a separate ceiling-rate pulse.** The reconstructible auto-basal records are quantised to 0.025 U and take nine distinct values (0.025 … 0.225, mean 0.159 U on `W14r`); neither 0.211 nor 0.205 is an observed `AUTO_BASAL` amount, and a pulse drawn from that distribution would vary across events. But the pump's daily Total Basal exceeds the `AUTO_BASAL` sum by exactly n×X on both days (22.000 + 5.535 = 27.535 vs 27.510; 18.557 + 8.229 = 26.786 vs 26.772), so a co-delivered basal quantum remains the leading INFERRED reading [source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md]; no per-cycle basal rows exist to prove it. |
| The mean auto-basal delivery size | **Eliminated.** 26.772 / 126 = **0.2125 U** on 13 Dec, ≠ 0.211; 22.000 / 138 = 0.1594 U on `W14r`, ≠ 0.205. |
| A display rounding of the delivered amount | **Eliminated.** The pump's delivered amounts carry residue `0.014` / `0.020` mod 0.025 — a real per-day shift, not a rounding of a grid-aligned command; a rounding would vary per event. |
| A per-event rounding of the command to the 0.025 grid | **Eliminated.** The commands are already on that grid exactly (39/39, 27/27), and the subtraction is not a multiple of 0.025. |
| The insulin already delivered as basal in a fixed look-back window | **Not tested** — the artefacts carry no per-event basal rate, only per-event basal amounts. **Not excluded.** |
| A day-level quantity (basal rate, DIA, target, carb ratio) | **Not excluded.** The 24 h programmed manual basal is 28.800 U on both days, so it does not explain a 0.006 U difference; nothing else day-level is available to test. |

**What survives.** `X` is a **day-constant, per-correction offset applied by the pump's delivered
figure to a command that lies on a 0.025 U grid**, and the evidence fixes its value on both days,
tests four arithmetic candidates without proving a cause. This is a **bounded negative**,
not a refutation: a rule keyed on a dimension absent from these artefacts — the pump's own correction
arithmetic, or a quantity that changes daily and is not exported — is not excluded by any test above.

## 6. What this does not show

- **It does not establish what the vendor means by `Auto Correction`, `Total Basal` or
  `CLOSED_LOOP_AUTO_INSULIN`**, nor that either artefact classifies anything "wrongly". It shows the
  pump's aggregate and the pump's marker stream disagree by a fixed per-correction amount and that
  the physical total is preserved either way. The word "classifies" describes arithmetic, not intent.
- **It does not identify `X`'s cause**, and it does not explain why it differs by 0.006 U between two
  consecutive days.
- **It rests on two days, one of them partial.** 13 Dec is complete; 14 Dec's pump rows stop at
  `21:36:09Z`, so its `Total Basal` is unmeasurable from the report and no Daily Totals block exists
  for it. A third and fourth complete day would either harden §3.2 (which is a 1:1 count match and
  should survive) or break §4.3.
- **The 13 Dec half of §4.3 is fitted, not tested** — no marker capture covers it.
- **It does not extend ER's full-day partition.** The pump's rows cover `W14r` only, so a full-day
  delivered bolus for 14 Dec is not measurable here; revision 1's and ER's full-day 44.85 U bolus is
  the treatment stream and must not be quoted as delivered insulin.
- **It says nothing about `Selected` vs `Delivered`.** The 0.050 U gap on 13 Dec and the exact equality
  on 14 Dec are recorded, not explained.
- **The other 1-dp figures were not re-derived.** Whether `Total Basal` is truncated or remaindered on
  a day where it is *not* `--` is tested on one day only (§3.3).
- **One adjacent inconsistency is recorded and not pursued:** the 13 Dec Daily Totals block prints
  `Total Correction Portion Estimated by SmartGuard Bolus (count, insulin): 0, 0.0 Units` while the
  Daily Review chart for the same day prints a nonzero correction portion inside each of the three
  meal boluses. Both cannot be the same quantity. It bears on the meal bucket, not on the composition
  established here, and is left open rather than guessed at.

## 7. Bearing on the client, and one downstream note

- **A consumer must not read the CSV aggregated row as basal, as bolus, or as a total**, and now also
  must not read it as "delivered basal + auto correction". On these two days the true partition is
  26.854 / 49.246 (13 Dec) and 27.510 / 32.990 (`W14r`). The row is **53 %** of the delivered total on
  13 Dec and **56 %** on 14 Dec; it sits **+50 %** above delivered basal and **−18 %** below delivered
  bolus on 13 Dec, and **+22 %** above basal and **+2 %** above bolus on 14 Dec. It matches no column of
  the pump's own aggregate on either day.
- **A consumer must not read the treatment/marker correction sum as delivered insulin.** It is high by
  `X` per correction — 8.229 U on a 39-correction day.
- **`TDD --` is partial, not zero**, and the cause is now known: the pump's uploaded rows for that day
  stop before the day does. A client that blanks the day on `--` discards a day whose bolus side is
  fully populated (49.253 U worth of structure on 13 Dec, 32.990 U on 14 Dec).
- **The percentage pairs do not share a denominator** (§3.3). Any UI that renders `65 %` and `44 %`
  adjacently as fractions of the day is wrong by 15.4 points on the second.
- **No pinned constant moves.** This finding changes no discovery pin, no `BLE_API_VERSIONS` entry, no
  family vocabulary and no error-taxonomy string, so it is **not** a `downstream-bridge` issue under
  `AGENTS.md` §3. It does change how a consumer should interpret a report row it may already surface —
  worth a line in the bridge's own docs, not a pin bump here.

## 8. Successors

1. **FD (minted in this PR):** one `reportShowDataTable` PDF for a **fully
   comparable pair** — 11–12 Dec — where both days are complete, to move §3.2 from one complete day
   to three and to test whether `X` is stable per day or drifts. Bounded: 3 requests (generate, wait
   ≈ 60 s, fetch), ≥ 2 s spacing, plus one CSV render already covered by an existing capture.
2. **A zero-request follow-up (not minted as an area):** the four marker captures already on disk cover 13 Dec `23:55` → 15 Dec
   `12:10`. A capture that reaches back over a whole day would make §4.3's basal-record term observable
   on both days at 0 requests, and would let `X` be checked against per-event basal amounts
   (the "fixed look-back window" rule in §5 that is currently untested).
3. **Not a successor, deliberately:** any attempt to divine `X` from the report labels. Three
   renderings print the same numbers; none of them prints a definition.

## 9. Files and reproducibility

| File | What it is |
|---|---|
| `FINDINGS.md` | this draft |
| `ex3_analysis.py` | `DataTable`/Daily Review parse, per-day decomposition, reservoir windows, treatment sums, treatment↔pump pairing, CSV parse, candidate formulas; writes `numbers2.json`; no network call |
| `ex3c_markers.py` | marker streams, auto-basal sums, the basal-pulse test, the row decomposition; writes `numbers3.json`; no network call |
| `ex3_build.py` | merges the two into the published `numbers.json`, dropping per-event amounts, glucose and carb totals |
| `numbers.json` | every number quoted above, keyed by window and by edge convention, with the negatives in full |
| `run3.log` | `ex3_analysis.py` console output, unchanged |
| `ex_analyse2.py`, `run.log` | **superseded**: revision 1's computation. Its `measured basal` is `drop − treatment bolus`, which §4.2 shows is the basal-record stream. Revision 1's `numbers.json` was overwritten by this one; reproduce it with `python3 ex_analyse2.py`. Kept because the retraction history is evidence. |

Re-run with `python3 ex3_analysis.py && python3 ex3c_markers.py && python3 ex3_build.py` from this
directory: each reads its inputs by absolute path from the owner's export directory and contacts
nothing. The scratch inputs are **not** for commit: the PDF text extractions contain a pump serial and
the patient name in a page header.
