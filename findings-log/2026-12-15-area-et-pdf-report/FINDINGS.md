# Area ET — the PDF report is served after ~60 s; settings and daily totals are in it

**Claim:** #391 (ET) · **Date:** 2026-12-15 · **Requests to a CareLink host in this lane: 17 of a 20 cap** (phase A spent 6 of 8; phase B spent 3 of 4; phase C spent 8 of 8; 3 unspent) · **Revisions:** 3

**Evidence class.** **OBSERVED** for every request, status, byte count, PDF page,
section and printed value below: the 17-request ledger is `results.jsonl`, and the
PDF text was extracted with `pdftotext -layout`. **INFERRED** only for the
readiness window, the causal reading of the report flags, and any client rule
marked below. No vendor documentation is quoted.

**Source discipline.** The raw 1,208,193-byte PDF and its extracted text contain
the patient name in the page header; they stay in scratch (mode 0600) and are not
committed. This page quotes only aggregates, settings, section names and the
printed daily totals; no patient name, identifier, serial, report uuid or token
appears in this finding or its ledger. One source — the owner's own read path.

## 1. Question

Area EQ showed the CSV report flags do not expose basal detail and minted ET:
does the same endpoint with a PDF-format catalogue value carry the
DataTable / InsulinAssessment / SettingsHistory sections the CSV renderer never
emits? Phase A bounded the first answer at 4 s; phase B tested the wait-first
protocol phase A recommended.

## 2. Methods and request accounting

Cumulative lane: **17 of a 20 cap** — phase A 6 of 8 (cap 8), phase B 3 of 4
(cap 4), phase C 8 of 8 (cap 8); 3 requests deliberately unspent. ≥ 2 s
between phase-A polls; phase B made no poll and waited 60 s before its single
file fetch; phase C's four narrowing generates (requests 12–15) were 28–31 ms
apart, so they are one weak signal rather than four independent tests, while the
19-day request (request 11) was its first generate and is unconfounded. Every
request is in `results.jsonl` with method, path without query values, status,
bytes, duration and content type; no token, uuid, patient id or serial is
logged.

| # | Phase | Method | Path (query values elided) | Status | Bytes | Content-Type |
|---|---|---|---|---|---|---|
| 1 | A | GET | `/patient/users/me` | 200 | 283 | `application/json` |
| 2 | A | POST | `/patient/reports/generateReport` (PDF, baseline flags) | 200 | 47 | `application/json` |
| 3 | A | GET | `/patient/reports/reportStatus?uuid=<opaque>` | 200 | 22 | `application/json` |
| 4 | A | GET | `/patient/reports/reportStatus?uuid=<opaque>` | 200 | 22 | `application/json` |
| 5 | A | GET | `/patient/reports/reportStatus?uuid=<opaque>` | 200 | 22 | `application/json` |
| 6 | A | GET | `/patient/reports/reportPdf?uuid=<opaque>&dMInFileName=false` | 200 | 28 | `application/json` |
| 7 | B | GET | `/patient/users/me` | 200 | 283 | `application/json` |
| 8 | B | POST | `/patient/reports/generateReport` (PDF, baseline flags) | 200 | 47 | `application/json` |
| 9 | B | GET | `/patient/reports/reportPdf?uuid=<opaque>&dMInFileName=false` (60.2 s after generate) | **200** | **1,208,193** | **`application/pdf`** |
| 10 | C | GET | `/patient/users/me` | 200 | 283 | `application/json` |
| 11 | C | POST | `/patient/reports/generateReport` (PDF, 19 daily dates 27 Nov–15 Dec) | **400** | 100 | `application/json` |
| 12 | C | POST | `/patient/reports/generateReport` (PDF, 8 dates, 1–8 Dec) | 400 | 100 | `application/json` |
| 13 | C | POST | `/patient/reports/generateReport` (PDF, 7 dates, 9–15 Dec) | 400 | 100 | `application/json` |
| 14 | C | POST | `/patient/reports/generateReport` (PDF, 6 dates, 27 Nov–2 Dec) | 400 | 100 | `application/json` |
| 15 | C | POST | `/patient/reports/generateReport` (PDF, 7 dates, 3–9 Dec) | 400 | 100 | `application/json` |
| 16 | C | GET | `/patient/users/me` | 200 | 283 | `application/json` |
| 17 | C | POST | `/patient/reports/generateReport` (PDF, 2 dates, period B changed) | 200 | 53 | `application/json` |

Body shape: the accepted baseline body from EQ/CSV — 12 `reportShow*` flags with
`reportShowDataTable`, `reportShowInsulinAssessment` and
`reportShowSettingsHistory` = `false`, `aggregatedCsvEnabled: true`,
`dailyDetailReportDays: ["2026-12-14","2026-12-13"]`, `startDate`/`endDate`
`2026-12-13`/`2026-12-14`, period B `2026-12-11`/`2026-12-12`, `clientTime` UTC
without fractional seconds — with one field changed: `reportFileFormat: "PDF"`.

## 3. OBSERVED

### 3.1 Readiness: 200 is not the oracle; the body is

- **At ≈ 4.1 s the file route answers 200 + JSON.** Phase A request 6 returned
  **200 / 28 B / `application/json`**, a three-line JSON body whose only field is
  `status: NOT_READY` (28 B; not quoted byte-for-byte here), no `content-disposition`.
  The three phase-A poll bodies were 22 B each (consistent with compact
  `{"status":"NOT_READY"}`; token INFERRED from length and the fetch body). No PDF
  was obtained in phase A. The 4.1 s follows from the lane ledger: start
  13:58:24.717Z to ranAt 13:58:29.081Z = 4.364 s; subtracting only the two
  requests before the fetch (0.074 s users/me + 0.162 s generate) and leaving the
  two 2 s poll sleeps inside the interval gives **4.128 s ≈ 4.1 s** (residual
  0.004 s is the three other near-zero gaps). The phase-A fetch was therefore
  **≈ 4.1 s after generate**; the ledger records no exact wall-clock instant for it.
- **At 60.2 s the same route answers 200 + a real PDF.** Phase B request 9
  returned **200 / 1,208,193 B / `application/pdf` / `content-disposition:
  inline` / `%PDF-1.4` magic**, `file(1)`: PDF 1.4, **9 pages**; sha256
  `2fedb63c130f6a8f059cfebbbcdc8a23a1845450dd71f4e7b992d93bad4dccb1`;
  measured `afterGenerateMs` **60,181**. The readiness window therefore lies in
  **(≈ 4.1 s, 60.2 s]**; the lower bound was not probed.
- **A 200 response with `application/json` is retryable, not an error and not
  success (INFERRED client rule from the two observations).** The discriminator is status 200 **and** `content-type:
  application/pdf` **and** first five bytes `%PDF-`.

### 3.2 What the 9-page PDF contains (baseline flags)

Page set: 1 Assessment and Progress; 2 Weekly Review; 3 Meal Summary;
4 Adherence; 5 Sensor & Meter Overview; 6 Logbook; 7–8 Device Settings (1 of 2)
and (2 of 2); 9 Daily Review. `Insulin Assessment`, `Settings History` and
`Data Table` are absent (0 text hits each), matching the three flags sent
`false`.

**Device settings (page 7–8, verbatim text):** `Maximum Basal Rate 2.40 U/Hr`;
`Maximum Bolus 20.0 U`; `Active Insulin Time 2:00`; `Bolus Increment 0.1 U`;
`Bolus Wizard On`; `Easy Bolus Off`; `Bolus Speed Standard`;
`Dual/Square On/On`; units `g, mmol/L`. `Basal 1 (active)` has **one** time
entry — `00:00 1.20 U/Hr`, **24-Hour Total 28.800 U**; `Basal 2`–`Basal 5` and
the `Workday` / `Day Off` / `Sick Day` patterns are `--` (not programmed).
`Carbohydrate Ratio`: `0:00 7.0`, `12:00 5.0` (g/U). `Insulin Sensitivity`:
`0:00 2` (mmol/L per U). `Blood Glucose Target`: `0:00` Low `6.1` (mmol/L).
`SmartGuard On`; `Auto Correction On`; `Target 6.1 mmol/L`.

**Daily Review (page 9, printed values):**

| Day | TDD | Total Basal | Total Bolus | Bolus sub-split |
|---|---:|---|---|---|
| Sunday 13/12 | **76.0 U** | 35 % / **26.7 U** | 65 % / **49.3 U** | Bolus 56 % / 27.5 U + Auto Correction 44 % / 21.8 U |
| Monday 14/12 | `--` | `--` | **33.0 U** | Bolus `--` / 21.3 U + Auto Correction `--` / 11.7 U |

The `--` entries are literal in the PDF, not extraction loss. The two basal
figures in the document measure different things: 28.800 U is the **programmed**
24-hour total of the active pattern; 26.7 U is the **printed delivered Total
Basal** for 13/12. How the PDF's daily `Total Basal` / `Auto Correction` split
relates to the marker stream's basal and correction sums is **not reconciled
here**; it is carried to EX and must not be quietly substituted into EW.

### 3.3 Range probe (phase C)

A 19-day PDF daily-detail request (27 Nov–15 Dec) returned **400 / 100 B**, so
no report was created for that window. Four narrower attempts (8, 7, 6 and 7 days)
also returned 400 / 100 B, but those four were issued 28–31 ms apart — below the
≥ 2 s floor — so they are one weak signal rather than four independent tests;
the 19-day request was phase C's first generate and stands unconfounded. A
2-day control identical to phase B except for period-B dates returned **200 /
53 B** (uuid key), ruling out period B as the rejection cause. With 2 days
accepted and 19 days refused, and the 6–8-day attempts spacing-confounded, the
accepted window lies somewhere in **[2, 19) days**; the 6–8 range is untested
under compliant spacing. The 400 response bodies from phase C's first five generates were not saved, so the
server's own message is unknown; that is a recorded lane defect, not a result.

## 4. INFERRED (assumptions stated)

- **Readiness is time-based, not gated on a poll.** Assumes `reportStatus` is a
  convenience and not a state machine the server requires to be driven. This
  lane never polled it and still received a PDF. One success.
- **60 s is a safe wait, not a latency guarantee.** The bounds are one
  observation at 4 s (not ready) and one at 60.2 s (ready); a client should
  retry with backoff, treat JSON `NOT_READY` as retryable, and give up only after
  a bounded number of attempts.
- **Flag fidelity is causal.** The three absent sections match the three `false`
  flags and the seven present pages match the flags left `true`
  (`Sensor & Meter Overview` standing in for `DashBoard`). Co-occurrence only;
  a PDF with those flags `true` would prove it.
- **The PDF route is constructed by the client as `reportPdf`** from the format
  string (`report${format[0]}${format.slice(1).toLowerCase()}`); the observed 200
  on that path matches the bundle string.

## 5. What this does not show, and the successor

- The lower readiness bound between 4 s and 60 s, whether a second fetch for
  the same report is cached, and whether the uuid expires are untested.
- The PDF was generated with `InsulinAssessment`, `SettingsHistory` and
  `DataTable` **false**; whether those sections exist and expose per-bolus or
  basal detail when `true` is untested.
- **Successor EY — with `reportShowInsulinAssessment`, `reportShowSettingsHistory`
  and `reportShowDataTable` true, does the PDF render those sections, and does
  its daily Total Basal / Auto Correction split reconcile with the marker
  stream?** Blocker: one wait-first PDF generation with those flags true (3
  requests, 60 s wait). Closes when the sections are read or refused.
