# Area EY — the PDF report flags: `DataTable` renders 25 pages of per-bolus detail and a 3-decimal daily split, `InsulinAssessment` renders no new page, `SettingsHistory` is refused (2026-12-15)

**Claim:** #394 · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 10 of a 16 cap** (phase 1 spent 2 of 4, phase 2 spent 3 of 6, phase 3 spent 5 of 6; 6 unspent) · **Revisions:** 1 · **Extends ET; carries EX's open composition question, does not close it.**

**Verdict.** The three flags do not behave as one axis, and two of the three answers are not the ones the question expected.

- **`reportShowDataTable: true` renders.** Generate `200` / 47 B; the 60 s fetch returns **200 / 1,346,480 B / `application/pdf`**, **34 pages**. The nine pages the ET baseline already had are present and unchanged; **25 `Data Table` pages (pages 9–33)** are inserted between `Device Settings (2 of 2)` and `Daily Review`, and `Daily Review` moves to page 34. The section is per-event: **559** glucose rows (303 on 13 Dec, 256 on 14 Dec), 72 bolus-delivery lines, 66 `Auto Correction Bolus set for delivery` annotations and six `SmartGuard Glucose Correction and Food Bolus set for delivery` blocks over the two days. It closes with a **`Daily Totals` block printed to three decimals**: `Total Insulin Delivered: 76.025 Units`, `Total Bolus Insulin Delivered: 49.253 Units, 65% of Total`, `Total Basal Insulin Delivered: 26.772 Units, 35% of Total`, `Total Auto Bolus (count, insulin): 39, 21.75 Units`, `Total Auto Basal Delivery Count: 126`, `Total Time in Safe Basal: 43 Minutes`.
- **`reportShowInsulinAssessment: true` renders nothing new.** Generate `200` / 47 B; the fetch returns **200 / 1,208,204 B / `application/pdf`**, **9 pages**, and its extracted text is **identical to the ET baseline's apart from the generation clock**. There is no `Insulin Assessment` page. The flag was accepted and had no observable effect on this body.
- **`reportShowSettingsHistory: true` is refused.** Alone: **`403` / 0 B**. With all three flags true: **`403` / 0 B**. The all-three cell cannot be attributed to `SettingsHistory` alone — a `DataTable`+`InsulinAssessment` pair was not sent, so "the combination is refused" and "`SettingsHistory` is refused" are not separated here.
- **Does the PDF expose the daily basal/bolus split?** It prints a *more precise* split than `Daily Review`, plus an auto-bolus **count** and an auto-basal **delivery count** — but **no per-cycle basal rows**, so the Data Table does not expose the basal event stream EX's question turns on. What it does settle is the internal composition of the printed `Auto Correction`: that number is the sum of the report's **own 39 per-event annotations** (21.746 U → printed 21.75 U), not a subset of a larger set of events.

**Evidence class.** **OBSERVED** for every request, status, byte count, digest, page count, page title, column header, printed figure and arithmetic sum below: the ten-request ledger is `results.jsonl` beside this file, and PDF text was extracted with `pdftotext -layout`. **INFERRED** for three things only, each marked where it appears: (i) that the flags *cause* the page-set difference rather than co-occur with it, (ii) that the Data Table's `Auto Basal Delivery Count` counts the same population as the marker stream EP/ER reasoned over, (iii) that `Daily Review`'s basal figure is derived from its two rounded operands. **No PUBLISHED vendor claim is made**, and no vendor semantic is asserted for any label.

**Source discipline.** Both raw PDFs and both extracted-text files contain the patient name, the pump serial and the phone-client identifiers in their page headers; they stay in scratch and are not committed. This page quotes only aggregates, section names, column headers, settings and printed totals. No patient name, serial, report uuid, token or local path appears here or in the ledger. **One source throughout** — the owner's own read path — and the ET baseline PDF is the *same* vendor artefact rendered with the same flags `false`, so agreement between it and the EY renders is coherence, not a second independent source; no strength word is used for it.

---

## 1. Question and what was already pinned

`docs/11` §EY asks, with `reportShowInsulinAssessment`, `reportShowSettingsHistory` and `reportShowDataTable` true, what sections the PDF renders and whether they expose the daily basal/bolus split.

Two earlier results set the terms:

| Prior result | Status after this lane |
|---|---|
| ET: with those three flags `false` the PDF is **9 pages** — Assessment and Progress, Weekly Review, Meal Summary, Adherence, Sensor & Meter Overview, Logbook, Device Settings (1 of 2), (2 of 2), Daily Review — with `Insulin Assessment`, `Settings History` and `Data Table` absent at 0 text hits [source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md] | **Reproduced** from the saved baseline text, and used as the page-for-page reference for both new renders. |
| EQ: the CSV route refuses an all-flags body `403` / 0 B and accepts a CSV byte-identical to the default render [source: findings-log/2026-12-15-area-eq-report-flags-expanded/FINDINGS.md] | **Not contradicted, not confirmed.** A PDF all-flags body refuses `403` too, but EQ's refusal and this one share the `SettingsHistory` member, so the two are one signal, not two. |

## 2. Methods and request accounting

**Requests to a CareLink host in this lane: 10 of a 16 cap.** All requests were `GET` and `POST` on the `/patient/users/me` and `/patient/reports/*` routes; no token exchange, no `OPTIONS`, no browser session. Per-request floors: **the ≥ 2.5 s rule was applied between successive requests and is met on 8 of 9 gaps; the one exception is a 2.20 s gap (row 1 → row 2)**, which still satisfies `AGENTS.md` §8's ≥ 2 s floor. The 60 s and 120 s waits are report-readiness waits, not spacing.

| # | Phase | Method | Path (as logged; query values not recorded) | Status | Bytes | Content-Type | sha256 | t_sent | t_done | Duration |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | GET | `/patient/users/me` | 200 | 283 | `application/json` | — | 14:37:46.447Z | 14:37:46.514Z | 67 ms |
| 2 | 1 | POST | `/patient/reports/generateReport` (PDF, all three flags true) | **403** | 0 | — (`x-cache: Error from cloudfront`) | — | 14:37:48.716Z | 14:37:48.797Z | 81 ms |
| 3 | 2 | GET | `/patient/users/me` | 200 | 283 | `application/json` | `97315bb9…68f4` | 14:38:08.872Z | 14:38:08.956Z | 84 ms |
| 4 | 2 | POST | `/patient/reports/generateReport` (PDF, `DataTable` only) | 200 | 47 | `application/json` | `74b697ca…b15b1` | 14:38:11.458Z | 14:38:11.623Z | 165 ms |
| 5 | 2 | GET | `/patient/reports/reportPdf` (60.05 s after generate) | **200** | **1,346,480** | **`application/pdf`** | `921d50e0…b4000b` | 14:39:11.676Z | 14:39:11.857Z | 181 ms |
| 6 | 3 | GET | `/patient/users/me` | 200 | 283 | `application/json` | `97315bb9…68f4` | 14:40:49.604Z | 14:40:49.673Z | 69 ms |
| 7 | 3 | POST | `/patient/reports/generateReport` (PDF, `InsulinAssessment` only) | 200 | 47 | `application/json` | `74032f4c…1de290` | 14:40:52.176Z | 14:40:52.338Z | 162 ms |
| 8 | 3 | GET | `/patient/reports/reportPdf` (60.05 s after generate) | **200** | **1,208,204** | **`application/pdf`** | `3bd561e4…68b1903` | 14:41:52.391Z | 14:41:52.537Z | 146 ms |
| 9 | 3 | GET | `/patient/reports/reportPdf` (repeat, 120.26 s after generate) | **200** | **1,208,204** | **`application/pdf`** | `3bd561e4…68b1903` | 14:42:52.593Z | 14:42:52.721Z | 128 ms |
| 10 | 3 | POST | `/patient/reports/generateReport` (PDF, `SettingsHistory` only) | **403** | 0 | — (`x-cache` empty) | `e3b0c442…b855` (empty body) | 14:42:55.224Z | 14:42:55.295Z | 71 ms |

**Observed gaps, recomputed from the timestamps above** (previous `t_done` → next `t_sent`): 2.20 s, 20.07 s, 2.50 s, 60.05 s, 97.75 s, 2.50 s, 60.05 s, 60.06 s, 2.50 s. Minimum **2.20 s**; eight of nine gaps **≥ 2.50 s**. The 60.05 s figures are the readiness wait and reconcile with the ledger's own `afterGenerateMs` 60,053 (14:38:11.623 → 14:39:11.676 = 60.053 s; 14:40:52.338 → 14:41:52.391 = 60.053 s) and 60.056 s for the second phase-3 wait (14:41:52.537 → 14:42:52.593), whose `afterGenerateMs` is 120,255.

**Phase 1 spent only 2 of its 4 cap** because its first generate was refused `403`; with no report to fetch, the phase halted rather than spending its remaining cells on a file that could not exist. That halt is why the three-flag question is answered by three single-flag cells instead of one all-flags cell.

**Body.** The generate body is the ET baseline body (twelve `reportShow*` flags, `reportFileFormat: "PDF"`, the 2-day window 13–14 Dec as `dailyDetailReportDays`, period B 11–12 Dec) with the flags named in the row labels changed. The request bodies were not stored, so the exact flag spelling is asserted from the lane's script, not re-read from an artefact.

## 3. OBSERVED

### 3.1 The four flag cells

| Flags true | Generate | File fetch | Pages | New section |
|---|---|---|---|---|
| `DataTable` | 200 / 47 B | **200 / 1,346,480 B / `application/pdf`** | **34** | `Data Table`, 25 pages |
| `InsulinAssessment` | 200 / 47 B | **200 / 1,208,204 B / `application/pdf`** | **9** | none observed |
| `SettingsHistory` | **403 / 0 B** | not attempted | — | — |
| all three | **403 / 0 B** | not attempted | — | — |

Both 403 cells returned a 0-byte body, so the server's own message is unavailable for both; the phase-1 row records `x-cache: Error from cloudfront` and the phase-3 row records an empty `x-cache`, so even that header does not match across the two refusals. **Lane defect, recorded rather than smoothed over:** the 403 bodies were not saved.

Both 200 fetches carried `%PDF-1.4` as their first bytes and `content-type: application/pdf`; neither returned the `NOT_READY` JSON that ET saw at ≈ 4.1 s, because both waited 60 s first.

### 3.2 Page inventory, and what did not change

The `DataTable` render's page set, read from its page headers (34 page stamps, 1 of 34 through 34 of 34):

`1` Assessment and Progress · `2` Weekly Review · `3` Meal Summary · `4` Adherence · `5` Sensor & Meter Overview · `6` Logbook · `7` Device Settings (1 of 2) · `8` Device Settings (2 of 2) · `9`–`33` **Data Table (1 of 25) … (25 of 25)** · `34` Daily Review.

The `InsulinAssessment` render's page set is the ET baseline's, in the same order, with no insertion.

**Pages 1–8 of the `DataTable` render are token-for-token identical to the ET baseline's pages 1–8** after normalising the generation clock and the `Page N of M` field; page 34 is identical to the baseline's `Daily Review` page on the same normalisation. The `InsulinAssessment` render's whole text file is identical to the baseline's except the `Generated:` clock on each page. So neither flag alters the seven pre-existing report sections: these flags are **additive section toggles over a fixed base set**, not selectors of it. (That reading is the INFERRED part; the textual identity is the observed part.)

**A formatting inconsistency inside the same file:** pages 1–8 and 34 stamp `Generated: 15/12/2026, 2:38 PM` (D/M/Y), while the Data Table pages stamp `Generated: 12-15-2026, 2:38 PM` (M-D/Y). The two page families disagree on date order in one document.

### 3.3 What the Data Table contains

Columns, on every Data Table page: `Date and Time`, `Glucose (mmol/L)`, `Insulin`, `Carb (g)`, `Exercise`, `Events, Other Info, Comments`. The `Exercise` column carried **0** entries on both days.

Counts, with the unit and scope stated (all parsed from the Data Table section only, i.e. pages 9–33 of the 34-page render):

| Item | 13 Dec | 14 Dec | Counting basis |
|---|---:|---:|---|
| Glucose rows | **303** | **256** | all lines with a `MM-DD-YYYY HH:MM:SS` stamp followed by one decimal in the Data Table section, including the 9 on 13 Dec that share their line with a backfill/alert annotation |
| Bolus delivery lines (`N: x U`) | **42** | **30** | lines of the form `N: <decimal> U` |
| `Auto Correction Bolus set for delivery` annotations | **39** | **27** | exact phrase count |
| `SmartGuard Glucose Correction and Food Bolus set for delivery` blocks | **3** | **3** | exact phrase count |
| `Unabsorbed Insulin at start of delivery` lines | **42** | **30** | exact phrase count |
| `SmartGuard Bolus Estimate` blocks | **3** | **3** | blocks (6 phrase hits: header + value line per block) |
| `Suspend ON` / `Suspend OFF` | 3 / 3 | 2 / 2 | exact phrase count |

Over both days: 66 auto-correction annotations, 17 `Alert Before Low (805)`, 8 `Alert On Low (802)`, 4 `Urgent Low Sensor Glucose (827)` (each of those three counts includes its own `User Cleared` lines), 2 `Lost Sensor Signal (780)`, 2 `Temp Target` lines, 8 `Sensor Glucose Data Flags: Backfill flag`, 2 `Sensor Data Exception`, 1 `Bolus Cancelled`. `Time change`, `Pump rewind` and `Skipped meal` have **0 event rows** in the Data Table; their phrase hits lie in legends/headers on pages 2, 4, 6 and 34. **No `Square`, `Dual` or temp-basal row appears anywhere in the section** (0 hits each), so the section's per-bolus typing is normal-bolus only on this account.

**The per-bolus detail the question hoped for is present in this form:** each meal bolus is preceded by a `SmartGuard Bolus Estimate` block printing `SG`, `Carbs` in grams, `Carb Ratio`, `Glucose Correction Bolus Estimate`, `Food Bolus Estimate` and `SmartGuard Bolus Estimate`, and each auto correction is preceded by a `set for delivery` line and an `Unabsorbed Insulin at start of delivery` line. Per-event quantities are printed to 3 decimals.

### 3.4 The Data Table's own daily totals

The 13 Dec block, verbatim field labels and values, at the end of that day's rows:

```
Daily Totals for All Insulin Delivered:
 Total Insulin Delivered: 76.025 Units
 Total Bolus Insulin Delivered: 49.253 Units, 65% of Total
 Total Basal Insulin Delivered: 26.772 Units, 35% of Total
Daily Totals for BG (Manual or Meter) Measurements:
 Number of BG: 0
 Average BG: 0.0 mmol/L
 Low BG: 0.0 mmol/L
 High BG: 0.0 mmol/L
 BG Standard Deviation: 0.0 mmol/L
Daily Bolus Totals:
 Total Manual Bolus (count): 0
 Total Bolus Wizard Count: 0
 Total Carbs: 137 grams
 Total Food Portion Estimated by Bolus Wizard (count, insulin): 0, 0.0 Units
 Total Correction Portion Estimated by Bolus Wizard (count, insulin): 0, 0.0 Units
 Total Food + Correction Bolus Estimated by Bolus Wizard (count, insulin): 0, 0.0 Units
 Total Food Portion Estimated by SmartGuard Bolus (count, insulin): 0, 0.0 Units
 Total Correction Portion Estimated by SmartGuard Bolus (count, insulin): 0, 0.0 Units
 Total Food + Correction Bolus Estimated by SmartGuard Bolus (count, insulin): 3, 27.5 Units
 Total Auto Bolus (count, insulin): 39, 21.75 Units
Daily Sensor Totals:
 Total Time spent in SmartGuard: 1,440 Minutes
 Total Time in Therapy Target Range: 1,310 Minutes
 Total Time above Therapy Target Range: 85 Minutes
 Total Time below Therapy Target Range: 40 Minutes
 Total Auto Basal Insulin Delivered: 26.772 Units
 Total Auto Basal Delivery Count: 126
 Total Time in Safe Basal: 43 Minutes
```

The day's own header row prints the same headline figure to three decimals: `76.025 U Total Insulin`.

**14 Dec has no totals block.** Its header row prints `-- U Total Insulin`, and its rows stop at `12-14-2026 21:36:09` with no `Daily Totals for` block anywhere after it (0 hits). That is the partial-window shape ET recorded for `Daily Review`'s `--` entries, now visible at row level.

### 3.5 Two cross-checks that are internal to the artefact

Both are arithmetic on printed values, not comparisons against any pump export.

**The printed bolus total is the sum of the printed per-event amounts.** On 13 Dec the 39 auto-correction annotations sum to **21.746 U** (printed total **21.75 U**) and the 3 `SmartGuard` meal-bolus blocks sum to **27.500 U** (printed **27.5 U**), totalling **49.246 U** against the printed `Total Bolus Insulin Delivered: 49.253 Units` — a **0.007 U** difference. The 42 `N:` delivery lines are exactly 39 + 3. On 14 Dec the same sums are 27 annotations → **11.690 U**, 3 meal boluses → **21.300 U**, total **32.990 U**, against `Daily Review`'s `Total Bolus -- | 33.0U`. So the report's `Auto Correction` figure is the sum of **its own event rows**; a reader who finds the report's column smaller than a pump-side correction total is looking at per-event amounts that differ from delivered amounts, not at missing events. Which amounts are restated, and why, is not resolvable from this artefact.

**The 3-decimal and 1-decimal pages agree except on one field.** `76.025 → 76.0` and `49.253 → 49.3` are plain 1-dp roundings; `26.772 → 26.7` is **not** (26.772 rounds to 26.8), but `76.0 − 49.3 = 26.7` exactly. The basal figure on `Daily Review` is therefore consistent with being computed from its two already-rounded operands rather than rounded from `26.772` — **INFERRED** from that arithmetic.

Two smaller printed inconsistencies, recorded and not resolved: `Total Carbs: 137 grams` equals the Data Table's three carb entries `32 + 35 + 70 = 137` on 13 Dec (and `34 + 35 + 43 = 112` on 14 Dec, matching `Logbook`'s `Carbs: 112g`), while the sensor-total minutes `1,310 + 85 + 40 = 1,435` fall **5 minutes short** of the `1,440 Minutes` printed for time in SmartGuard in the same block.

### 3.6 Contrasts with the ET baseline PDF

| Dimension | ET baseline (three flags false) | `DataTable` true | `InsulinAssessment` true |
|---|---|---|---|
| Pages | 9 | **34** | 9 |
| Bytes | 1,208,193 | **1,346,480** | 1,208,204 |
| sha256 | `2fedb63c…bad4dccb1` | `921d50e0…b9e453b4000b` | `3bd561e4…fb125b9c68b1903` |
| Per-event detail | none | **559 glucose rows, 72 bolus lines, 66 auto-correction annotations** | none |
| Daily total precision | 1 dp (`76.0 / 49.3 / 26.7`) | **3 dp (`76.025 / 49.253 / 26.772`)** | 1 dp |
| Counts of events | none | **auto bolus 39; auto basal deliveries 126; safe-basal 43 min** | none |
| Day header | — | `76.025 U Total Insulin` / `-- U Total Insulin` | — |
| Page-date format | `15/12/2026` | `12-15-2026` on the Data Table pages only | `15/12/2026` |

The 11-byte growth of the `InsulinAssessment` render against the baseline (`1,208,204` vs `1,208,193`) is consistent with the differing generation clock alone; no page, section, column or value differs in the extracted text.

### 3.7 A second fetch of the same report is byte-identical

Row 9 repeated the `InsulinAssessment` fetch 60.06 s after row 8 and returned the same **1,208,204 B** and the same sha256 `3bd561e4…68b1903`. Both fetches were 60 s or more past the generate, so this says the finished render is stable across a minute; it does **not** test whether the lower readiness bound, caching, or uuid expiry behave as ET's INFERRED client rule assumes.

## 4. INFERRED (assumptions stated)

- **The flags are causal for the page-set difference.** The `DataTable` cell differs from the baseline in exactly one flag and gains exactly one section, and the `InsulinAssessment` cell differs in one flag and gains none; the base pages are textually identical across all three renders. That is a three-arm comparison, not a re-run of one arm — but causation still rests on the flags being the only difference between the bodies, which is asserted from the lane's script rather than from stored bodies.
- **`Total Auto Basal Delivery Count: 126` is a count of delivery events, not of 5-minute slots.** 126 deliveries against 288 slots in a day, and `26.772 / 126 = 0.2125 U` per counted delivery, are consistent with a per-cycle count. Whether that count is the marker population EP/ER reasoned over is **untested**; no marker stream was read in this lane.
- **`Daily Review`'s basal figure is derived from rounded operands** (`76.0 − 49.3 = 26.7`), not rounded from `26.772`.
- **Readiness is time-based.** Two lanes have now waited 60 s and fetched a finished file without driving `reportStatus`; two successes, same conclusion, same vendor artefact, so this is coherence with ET, not a second source.

## 5. What this does not show

- **Whether the combination alone is refused.** `DataTable`+`InsulinAssessment` was not sent, so the two 403s cannot be separated from `SettingsHistory` being the refusing member.
- **What `SettingsHistory` would render.** No render exists; the 0-byte body hides the server's reason.
- **Any per-cycle basal event stream.** The Data Table has no basal row type (0 `Temp Basal`/`Square`/`Dual` hits); basal appears only as two printed aggregates (`26.772 Units`, `126` deliveries). EX's question about which corrections the printed column counts is **narrowed, not closed**: the column reconciles to the report's own annotations (21.746 → 21.75), and the report exposes no second, larger correction set against which that sum could be tested.
- **Anything about a second account, pump model or date window.** One account, one 780G, the 13–14 Dec window, and one 2-day report per cell.
- **Why `1,310 + 85 + 40 = 1,435` against a printed `1,440 Minutes` in SmartGuard**, and why the Data Table pages use a different date order from the rest of the document.

## 6. Successor

**No successor is minted.** The flag behaviour is answered: DataTable renders and gives the daily split; InsulinAssessment is accepted but emits no new section; SettingsHistory alone is refused 403. A future paired-flag cell (`DataTable`+`InsulinAssessment` true, `SettingsHistory` false) would only confirm that the refusal is specific to SettingsHistory; it was not sent and is a low-value single cell, not a new area. The full-day comparison against the marker count is folded into **FA/FD** where a complete day exists.

## 7. Lane defects and citation status

- **Not saved:** both 403 response bodies (0 B each, so nothing was recoverable), and the generate request bodies — the flag spelling in this draft comes from the lane's script, not from a stored request. The merged ledger row 2 label was normalised from the phase-1 script label `expanded-flags` to `DataTable+InsulinAssessment+SettingsHistory all true`; no body was stored, so that cell rests on the lane script.
- **One spacing exception:** a 2.20 s gap between rows 1 and 2, below the lane's 2.5 s target and above `AGENTS.md` §8's ≥ 2 s floor.
- **Host not recorded:** the source rows carry no host field, so this finding does not assert one; the routes are the `/patient/reports` family ET documents on the account host.
- **Citations:** every `[source: findings-log/…]` path above exists at this commit (ET, EQ). The EX closure is at [source: findings-log/2026-12-15-area-ex-report-totals/FINDINGS.md]; the §3.5 arithmetic here is performed only on this artefact and is independent of that closure.
