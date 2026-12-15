# Area EQ — expanded report flags do/do not expose auto-basal detail

**Verdict: they do not — with a caveat that changes what "do not" means.** The CSV
report route refuses the all-sections body outright (HTTP 403, empty body) and
returns a CSV byte-identical to the default-flag CSV from every body it will
accept. No basal total, no per-cycle `AUTO_BASAL_DELIVERY` value, and no settings
"max basal" appears anywhere in it.

Evidence classes per §2 of `AGENTS.md`. Every number below is from the pinned
request ledger for this lane; nothing here is estimated.

---

## 1. Methods

Two attempts, one authorised lane, **9 of a 10 cap** spent. All requests
GET except the `generateReport` POSTs; ≥2 s between `reportStatus` polls; every
request recorded (method, path without query values, status, bytes, duration) in
the lane ledger.

| # | Method | Path (query values elided) | Status | Bytes |
|---|---|---|---|---|
| 1 | GET | `/patient/users/me` | 200 | 283 |
| 2 | POST | `/patient/reports/generateReport` — 13 `reportShow*` flags, all `true` | 403 | 0 |
| 3 | POST | same body as #2 (a retry that re-sent an identical object — see §5) | 403 | 0 |
| 4 | GET | `/patient/users/me` | 200 | 283 |
| 5 | POST | `/patient/reports/generateReport` — 12 known `reportShow*` flags, all `true` | 403 | 0 |
| 6 | POST | `/patient/reports/generateReport` — control: `reportShowDataTable`, `reportShowInsulinAssessment`, `reportShowSettingsHistory` = `false`, other nine `true` | 200 | 47 |
| 7 | GET | `/patient/reports/reportStatus?uuid=<opaque>` | 200 | 22 |
| 8 | GET | `/patient/reports/reportStatus?uuid=<opaque>` | 200 | 18 |
| 9 | GET | `/patient/reports/reportCsv?uuid=<opaque>` | 200 | 61012 |

Body shape (every attempt): `clientTime`, `dailyDetailReportDays`
(`["2026-12-14","2026-12-13"]`), `patientId`, `reportFileFormat: "CSV"`,
`aggregatedCsvEnabled: true`, the twelve `reportShow*` booleans, `startDate` /
`endDate` `2026-12-13` / `2026-12-14`, `startDatePeriodB` / `endDatePeriodB`
`2026-12-11` / `2026-12-12`. The thirteenth flag name
(`reportShowPatientDashboard`) exists in the client bundle census but not in the
body the shipped client is documented to send; it was included in attempt 1 only.

The CSV was written to a mode-600 file inside the lane's private scratch
directory and analysed there. No token, patient id, report uuid or pump serial is
printed here or in the ledger; the per-section device labels in the CSV were
discarded unread and only the trailing role token (`Pump`, `Sensor`) was kept.

---

## 2. OBSERVED

1. **The all-sections body is refused.** — OBSERVED. Two requests sent the
   thirteen-flag body (requests 2 and 3) and one sent the twelve-flag body with
   all twelve `reportShow*` flags `true` (request 5); each returned **403 with a
   0-byte body**, `content-type` absent and `x-cache: Error from cloudfront`. No
   message field, no JSON.
2. **The reduced body is accepted and produces a report.** — OBSERVED. The
   control body of request 6 returned 200 with a 47-byte JSON object whose only
   key is `uuid`.
3. **A 403 is not this route's syntax error.** — OBSERVED (prior lane artefact,
   same day, same client). A malformed `clientTime` returned **400 with a 30-byte
   body reading "Malformed JSON in request body"** and `x-cache: Error from
   cloudfront`. Refusal by body content therefore has two distinguishable
   shapes, and the all-flags refusal is the *empty 403* one.
4. **The accepted report is ready within two polls.** — OBSERVED. `reportStatus`
   returned 200 twice (22 B, then 18 B) and the CSV downloaded immediately after.
5. **The CSV is byte-identical to the default-flag CSV.** — OBSERVED. 61 012
   bytes, 659 newline-terminated lines (660 records counting the empty record
   after the final CRLF), SHA-256 `1084a7b5…87f`, **equal** to the digest of the
   default-flags CSV already held for the same two-day range. Not merely the same
   section structure: the same bytes.
6. **Three sections, unchanged.** — OBSERVED. Separator lines at CSV lines 6, 83
   and 88 give: `Pump` (74 data rows), `Aggregated Auto Insulin Data` (2 data
   rows), `Sensor` (569 data rows). The default CSV has the same three, with the
   same row counts.
7. **One 54-column schema, repeated verbatim in all three sections.** — OBSERVED.
   The column header line is character-identical in each section.
8. **What that schema contains about basal.** — OBSERVED. Present:
   `Basal Rate (U/h)`, `Temp Basal Amount`, `Temp Basal Type`,
   `Temp Basal Duration (h:mm:ss)`, `Preset Temp Basal Name`, `Suspend`.
   Absent: any column whose name contains `Auto Basal`, `AUTO_BASAL`, `TDD`,
   `Total Daily`, or `Max Basal`; also absent is any bolus-wizard column beyond
   the existing `BWZ *` set, despite `reportShowBolusWizardFoodBolus` having been
   `true` in every accepted body.
9. **Keyword census over the whole accepted CSV.** — OBSERVED. `Auto` 1 (the
   second section's title), `CLOSED_LOOP_AUTO_INSULIN` 2 (the two aggregate
   rows), `Basal` 15 (column names), `Insulin` 13 (column names plus those two
   rows), `AUTO_BASAL` 0, `TDD` 0, `Total Daily` 0, `Max Basal` 0,
   `Total Basal` 0, `Daily Total` 0.
10. **The two aggregate rows are the only auto-insulin totals in the file.**
    — OBSERVED. Each row is date + `00:00:00` + a type field reading
    `CLOSED_LOOP_AUTO_INSULIN` + two unit values (selected, delivered); the pair
    for 2026-12-14 is identical to both, the pair for 2026-12-13 differs by
    0.05 U. There is no hourly split, no per-cycle row, and no basal/bolus split
    of those totals.

---

## 3. What this rules in and out

**Ruled out (for `reportFileFormat: "CSV"`).**

- That turning on `DataTable`, `InsulinAssessment`, `SettingsHistory`,
  `BolusWizardFoodBolus`, `DeviceSettings` or `Logbook` adds *any* section, row,
  column or byte to the CSV. The accepted output is byte-identical to the
  default output, so this is a byte-level null result, not a structural one.
- That the CSV carries a daily or hourly basal total, a TDD, a per-cycle
  `AUTO_BASAL_DELIVERY` value, or a settings maximum basal rate. None of those
  strings and none of those columns exist in 61 012 bytes.
- That the two `CLOSED_LOOP_AUTO_INSULIN` rows can be decomposed from this file.
  They are one number per day, selected and delivered.

**Ruled in.**

- The all-sections body is rejected by policy, not by syntax, at the gateway
  (empty 403 vs the 30-byte 400 the route returns for malformed JSON).
- The CSV renderer ignores the section flags for this pump: it emits the pump
  event log, the closed-loop aggregate and the sensor log, and nothing else.
  — the "ignores" part is INFERRED; see §4.

---

## 4. INFERRED (with assumptions)

1. **At least one of `reportShowDataTable`, `reportShowInsulinAssessment`,
   `reportShowSettingsHistory` is refused when `true`, and that refusal — not the
   flag's effect — is what stops the all-sections report.** Assumption: the only
   difference between the refused 12-flag body (#5) and the accepted control (#6)
   is those three booleans, so the 403 is attributable to that set and not to
   timing, rate-limiting or a per-account entitlement. Not attributable to a
   single flag: the three were never toggled individually. Cheap discriminator
   for a successor lane: three one-flag-on bodies, 3 requests.
2. **The refusal is an entitlement gate, not a validation failure.** The gateway
   answered with an empty 403 rather than the route's own 400-with-message, which
   is what a body the service validates would produce. It is consistent with
   `reportShowDataTable` being gated behind the client's `isCsrEnabled` branch
   (the same bundle appends `DATA_TABLE` only when CSR is enabled), but the live
   response alone does not prove that.
3. **No accepted flag combination will add rows to the CSV for this pump.** Not
   proven by exhaustion — only the two ends of the range were tested (everything
   on: refused; the shipped default: byte-identical to plain default). A
   combination that returns 200 and differs is not excluded by these 9 requests.

Label discipline: statements 1–3 are guesses, and statement 3 in particular must
not be read as "all combinations were tried". Two bodies were accepted-or-refused
in a way that bounds the answer; that is all.

---

## 5. Corrections and honesty notes

- **Request 3 duplicated request 2.** The retry was meant to drop the thirteenth
  flag; the code re-sent the same object. The four `generateReport` calls in the
  ledger are therefore **two refusals of the thirteen-flag body (requests 2 and
  3), one refusal of the twelve-flag body (request 5), and one accepted control
  (request 6)** — four calls, not five distinct experimental points. Requests 2
  and 3 are counted as two requests because two were sent.
- Request 5 was therefore the actual test of the twelve-flag set, and it also
  returned 403; the thirteenth flag is not necessary for the refusal.
- No request was re-sent after the CSV matched byte-for-byte; the remaining one
  request of the cap was left unspent deliberately.

---

## 6. Successor (not probed)

**ET — does the same report endpoint with a PDF-format catalogue value carry the
DataTable / InsulinAssessment / SettingsHistory sections the CSV renderer never
emits?** One route remains that this lane did not touch: the same endpoint with
`reportFileFormat` set to a non-CSV catalogue value (the client bundle enumerates
a PDF-type format). A PDF rendering is a different generator and could carry the
DataTable/InsulinAssessment pages that the CSV renderer omits. It is a distinct
question from this one and needs its own bounded lane; nothing here predicts its
outcome. **Blocker:** a bounded report generation in PDF format. **Closes when:**
the PDF's section list is read, or the format refusal is recorded.
**Non-duplicate:** EQ tested CSV flags only; ET tests the format axis.
