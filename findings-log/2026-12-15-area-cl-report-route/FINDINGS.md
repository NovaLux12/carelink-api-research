# Area CL — the direct `generateReport` route accepts a complete EU-shaped JSON body with the bridge's own token; the earlier `400 "Malformed JSON"` was a body-format rejection, not a route-level guard (2026-12-15)

**Claim:** #314 · **Date:** 2026-12-15 · **Requests: 14 of a 20 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live authenticated requests, one account, one
source — the owner's own authenticated pass under the 2026-12-14 live-call
authorisation). **INFERRED** only where marked.

## 0. Accounting

**Requests: 14 of a 20 cap.** The live pass spent **10** on the report route —
two generations, each `GET /patient/users/me` + `POST /patient/reports/generateReport`
+ 2 × `GET /patient/reports/reportStatus` + `GET /patient/reports/reportCsv` —
and **4** on `GET /patient/reports/snapshotTimelinesRange` (including a repeat at
00:43:40Z). No token exchange; no Nightscout read/write; no other vendor route.
**Methods used: `GET` and `POST` (report generation) only.** **Delay:** the
`≥ 2 s` floor applies; the probe polls at 2 s and the two generations are 57 s
apart. No per-request timing ledger is committed for this pass (the probe writes
`report-attempt-*.json` to the owner's scratch only, not to this repo).

## 1. What the route returned

| Step | Response |
|---|---|
| `GET /patient/users/me` | 200; used for the identity key `id` (string) as `patientId` — not the numeric account id |
| `POST /patient/reports/generateReport` | **200**; JSON body carrying a report id; `x-cache: Miss from cloudfront` |
| `GET /patient/reports/reportStatus?uuid=…` | 200 on poll 1, 200 + ready on poll 2 |
| `GET /patient/reports/reportCsv?uuid=…&dMInFileName=false` | **200**; `application/csv`; **30,089 B** (1-day 2026-12-14) and **61,012 B** (2-day 2026-12-13..2026-12-14) |

The CSV carries three sections under one 54-column header: pump events
(alerts, boluses, suspend pairs), **Aggregated Auto Insulin Data** (one daily
row, `Bolus Source CLOSED_LOOP_AUTO_INSULIN`), and sensor data.

## 2. The accepted body, and what that settles

The body that returned 200 was the **EU browser-shaped DTO** (the shape public
EU CareLink parsers describe), with `Content-Type: application/json;
charset=UTF-8`, a local second-precision offset `clientTime`, all report days in
`dailyDetailReportDays` newest-first, `startDatePeriodB`/`endDatePeriodB` set to
the equal-length preceding window, all twelve `reportShow*` flags, and
`aggregatedCsvEnabled: true`; `patientId` was the `id` string from
`/patient/users/me`. The token was the **bridge's own CareLink Connect token**
(`carepartner.patient.ous`, role `PATIENT_OUS`) — no website sign-in was needed.

**Root cause of the earlier 400.** The same route with a well-formed body
answers `200` and serves a CSV, so the earlier `400 "Malformed JSON in request
body"` was **not a route-level guard**; it was a body-format rejection. The
specific field(s) whose absence or difference caused it were **not isolated** —
no single-field ablation was run, and the bundle-literal `clientTime` shape was
not sent. That residual is carried to successor **CW**.

**Not claimed:** that the pinned bundle's literal serializer output is accepted;
that `x-api-key` is or is not required on this direct route (it was not sent);
that the report contents imply anything about the marker semantics (area CI
owns that).

## 3. Limits and assumptions (INFERRED)

- One account, one token type (patient role), two consecutive dates, one host
  (`carelink.minimed.eu`). Other hosts, roles and date ranges are unmeasured.
- The DTO field set is inferred from a public parser and the browser shape, not
  from a vendor document.
- One source (this pass); no strength word is used.

## 4. Successor

**CW — Which field(s) separate the accepted EU body from the earlier `400
"Malformed JSON"` body, and is the pinned bundle's literal `clientTime` shape
accepted?** What is comparable: CL proved the route accepts a complete EU-shaped
DTO; it did not ablate fields. Blocker: a bounded report-generation budget (each
ablation is an authenticated `generateReport` POST) and owner authorisation for
that body set. Closes when at least one accepted-body ablation isolates the
load-bearing member(s), or the bundle-derived body is tried and its result
recorded. **Assumptions (INFERRED):** that the earlier attempts differed only in
the fields the accepted body carries. **Non-duplicate:** area O owns the
unauthenticated method oracle; `findings-log/2026-12-06-area-cj-report-route/FINDINGS.md`
recovered the route strings offline; none tested acceptance or ablated a body.
