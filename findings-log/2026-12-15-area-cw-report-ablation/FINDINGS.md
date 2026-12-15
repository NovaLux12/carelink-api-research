# Area CW — `clientTime` fractional seconds cause the 400 "Malformed JSON"; period-B dates are not required (2026-12-15)

**Claim:** #354 · **Date:** 2026-12-15 · **Requests: 5 of a 5 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live authenticated requests with the owner's
own bridge token, one source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 5 of a 5 cap.** 1 `GET /patient/users/me` (to obtain the own-account
id) + 4 `POST /patient/reports/generateReport`, one per mode: `baseline`
(the accepted EU-shaped body), `no_periodb` (both `startDatePeriodB` /
`endDatePeriodB` removed), `ct_ms` (`clientTime` with `.000` fractional seconds),
`ct_z` (`clientTime` with a UTC `Z` suffix instead of the offset). No CSV poll
was needed — acceptance is the status. **Methods used: `GET` + `POST`.** No body,
token, patient id or report id is printed or committed; the scratch log records
status, length, `x-cache` and the error message only. **Delay:** no per-request
timestamps were recorded (the scratch log stores status, length, `x-cache` and
message only); the five calls were awaited sequentially, so at most one request
was in flight and none shared a host concurrently — the `≥ 2.5 s` spacing rule
was **not measured** and is not asserted here. **Authorisation basis:** run
interactively under the owner's standing instruction to complete the remaining
areas with live calls, on his own account, using the bridge's own token as in
CL; no CSV was generated or fetched.

## 1. The cells — one variable at a time against the accepted body

| mode | change from baseline | status | len | `x-cache` | message |
|---|---|---:|---:|---|---|
| `baseline` | none | **200** | 53 | Miss from cloudfront | — |
| `no_periodb` | remove both period-B dates | **200** | 53 | Miss from cloudfront | — |
| `ct_ms` | `clientTime` = `…T09:22:12.000+00:00` | **400** | 30 | Error from cloudfront | `Malformed JSON in request body` |
| `ct_z` | `clientTime` = `…T09:22:12Z` | **200** | 53 | Miss from cloudfront | — |

## 2. Result

**POSITIVE — the load-bearing member is the `clientTime` format, not the
period-B dates.** Removing both period-B date fields leaves the route at 200, so
they were not what the earlier eight attempts failed on. Adding fractional
seconds to `clientTime` (`…T09:22:12.000+00:00`) reproduces the exact earlier
failure: **400, 30 B, `Malformed JSON in request body`**, `Error from cloudfront`.
A UTC `Z` suffix (`…T09:22:12Z`) is accepted, so the offset is not required; a
**second-precision** date-time is. The pinned bundle's `z()().format()` is
**overridden** in the build — in the clinic eager body (`main.fb5f8cb7eb60c4d5.js`, 3 397 615 B, `2a7fa8e7…`, byte 2 652 259 region); the patient bundle's copy (byte 2 402 607) is quoted in area CJ's report-route log at :120–121
[source: findings-log/2026-12-06-area-cj-report-route/FINDINGS.md]:
`m.format=function(C){return S.call(this,C||(this.$u?"YYYY-MM-DDTHH:mm:ss[Z]":""))}`.
For a UTC instance it emits the literal `Z` — CW's accepted `ct_z` cell; for a
non-UTC instance it emits the **empty string**, not sent here and carried to DL.
The accepted baseline was offset-shaped, so the bundle shape is not simply "the
baseline". **INFERRED:** the validator parses `clientTime` as a strict
ISO-8601 second-precision date-time and rejects fractional seconds; the other
fields' tolerance was not probed beyond period-B.

## 3. Limits and assumptions (INFERRED)

- The baseline is the EU-shaped body CL proved; only these three single changes
  were tested. A different single field could still cause a 400 in another body.
- One account, one token; no CSV was generated or fetched in this pass.
- One source; no strength word. The 30 B error body is an envelope, not a
  patient record.

## 4. Successor

**DL — Is the fractional-second rejection specific to `clientTime`, or does the
same validator reject fractional seconds in every date-time string in the DTO
— and what does the bundle's non-UTC empty-string `clientTime` return?** What is comparable: CW measured `clientTime`
with `.000` and with `Z`; no other date field carried a time. Blocker: a bounded
`generateReport` budget (3–4 POSTs; 6 with a baseline control). Closes when the
status for those variants is recorded, or the validator's scope is stated. A
negative counts. **Assumptions (INFERRED):** that the same JSON parser handles
all date-time members. **Non-duplicate:** CL proved acceptance; CW isolated
`clientTime`; DL asks whether the rule is field-wide.
