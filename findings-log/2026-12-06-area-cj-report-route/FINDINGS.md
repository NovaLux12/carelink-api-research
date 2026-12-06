# CL — report-route recovery: what the local client body settles, and what it does not

**Claim:** #304 · **Date:** 2026-12-06 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Evidence class: OBSERVED for the named local artefact (not a live response and not a committed artefact); INFERRED for any reading beyond those bytes.**
The bundle is an uncommitted local body, not a live response and not a committed
artefact. Client-code facts are SOURCE-OBSERVED; every statement about what a
server would accept or why the earlier live POSTs failed is **INFERRED**. This
pass sends nothing and does not close the question of what the vendor accepts.

## 0. Accounting, stated before the finding

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no
fetch, no token exchange, no browser session and no network of any kind. This is
reading of files that existed before the pass began. **Methods used: none.** The
`≥ 2 s` inter-request floor is satisfied vacuously — there were no requests to
space. No `results.jsonl` by design: a zero-request pass has no ledger row. The
gate's pinned 05 suite re-runs separately under the serial lock and is not part
of this pass's cap.

## 1. Artefacts asserted before content was read

`verify.py` computes sha256 and byte count first and exits 4 on mismatch; it then
re-derives every byte offset and exact quoted string used below. Recorded output
from this pass: **verify.py exits 0 with 33 OK lines** (26 anchor + 6 count checks + 1 digest/size line); re-measured at correction time.

| Body (uncommitted, `.loop/av-assets/`) | sha256 (full) | bytes |
|---|---|---:|
| `patient-main.js` | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | 3,417,255 |

That digest and size were already asserted in area CE's log on the same date
[source: findings-log/2026-12-06-area-ce-local-body-support/FINDINGS.md §1]. If
either moves, every classification below is void. The body is one physical line,
so offsets are byte offsets, not line numbers. No body or capture is committed.

## 2. The two POST paths are different code paths

**OBSERVED on the local body, all offsets re-derived by `verify.py`:**

- `generateCosmosReports(M){return this.http.post("/patient/reports/generateReport",M)}`
  at byte **2208886**. The body is passed straight through; no header argument,
  no serializer, no wrapper.
- `generateCCReports(M,x,$)` at byte **2209097** builds `{ContentType:"application/"+$.toLowerCase(),Encoding:"BASE64",Compression:"NONE"}`,
  calls `getBrokerServiceRequest(M,H.GENERATE_REPORT,W)` and then
  `this.http.post(V,x,R)` at byte **2209216** — to a broker `url` from config,
  not to the direct route.
- `getBrokerServiceRequest(M,x,$)` at byte **2211364** sets
  `"x-api-key":W.security_headers?W.security_headers[B.X_API_KEY]:null` at byte
  **2211461**, adds `"x-patient-id":encodeURIComponent(M)` when
  `p.c.csrEnabled` at byte **2211555**, and appends `W.generate_report` to
  `W.host`. The same key/header pair appears again in `getMetaDataServiceRequest`
  (byte **2212885** / **2212979**). Keys are declared at byte **2208355** /
  **2208382** as `x-api-key` / `x-patient-id`.

**INFERRED (assumption: the bundle is the caller the earlier probe emulated).**
The earlier probe's field-name corrections take the Cosmos branch's DTO but
target the direct route, which is the one branch that carries **no** broker
header and **no** broker host. Whether the direct route also needs an
`x-api-key` is not stated anywhere in the body; the header is constructed only
inside the broker/metadata request builders. Adding one to the direct route is
an untested guess, not a recovery from source.

## 3. The Cosmos DTO, exactly as built

`generateReportFromCosmos(...)` at byte **587756** builds the object quoted
verbatim below (line breaks added only for display; field order is source order):

```js
{
  clientTime: z()().format(),
  dailyDetailReportDays: Ye.DAILY_DETAILS ? this.dailyReportsString : [],
  patientId: this.user.id,
  reportFileFormat: Nt,
  reportShowAdherence: false, reportShowAssessmentAndProgress: false,
  reportShowBolusWizardFoodBolus: false, reportShowDashBoard: false,
  reportShowDataTable: false, reportShowDeviceSettings: false,
  reportShowEpisodeSummary: false, reportShowLogbook: false,
  reportShowOverview: false, reportShowWeeklyReview: false,
  reportShowSettingsHistory: false, reportShowInsulinAssessment: false,
  startDate: wt, endDate: $t, aggregatedCsvEnabled: Ht
}
```

Byte offsets: `clientTime` **587987**, `dailyDetailReportDays` **588013**,
`reportFileFormat` **588102**, `reportShowAdherence` **588122**, `patientId`
**588079**, `startDate` **588445**. `reportShowWeeklyReview`,
`reportShowSettingsHistory` and `reportShowInsulinAssessment` also appear in the
`R` show-flag map at byte **558380**, so they are real members of this DTO, not
probe inventions. Conditional extras: `startDatePeriodB` / `endDatePeriodB`
(assessment-and-progress only), and each `reportShow*` flag is overwritten from
`Ye` in the `R` loop.

Field types and formats, re-derived:

| field | source expression | type / format |
|---|---|---|
| `clientTime` | `z()().format()` | **string**, local Moment/Dayjs default format — see §4 |
| `startDate`, `endDate` | `this.getCalendarDate(periodStart/End)` | **string**, `z()(x).format(ee.o.main)`; `main:"YYYY-MM-DD"` at byte **2397428**; getter at **559887** |
| `dailyDetailReportDays` | `this.dailyReportsString` or `[]` | **array of `YYYY-MM-DD` strings**; getter maps each date through the same `ee.o.main` at byte **586930** |
| `patientId` | `this.user.id` | **INFERRED number** (the call site passes `this.user.id` unwrapped; type comes from its declaration, not fixed at this call site — compare `buildReportParams` at byte **584116**, which wraps it as `String(this.user.id)`); `patientId` is also a body member, not a header, on this branch |
| `reportFileFormat` | `Nt` | **string enum** selected from the report catalogue; the same variable is used as the Mixpanel `reportFileFormat` label at byte **585171** |
| `reportShow*` | `!1` / `!!Ye[yn]` | **booleans** |
| `aggregatedCsvEnabled` | `Ht` | **INFERRED boolean** (type not fixed at the call site) |

The separate CC DTO at `buildReportParams` (byte **584116**) is **not** this
shape: it uses `patientId:String(this.user.id)`, `reportingPeriod:{from,to}`,
`dailyReportDays:new Set(...)` and `selectedDeviceType`. A probe mixing the two
DTOs would fail validation for structural reasons, not JSON syntax.

## 4. Serializer / interceptor — the load-bearing negative

The body declares `HttpClientModule` (byte **509616**); it contains **no**
`provideHttpClient`, `withInterceptors` or `withInterceptorsFromDi` token. One
interceptor is visible at byte **2182679**:
`m.url.includes("crm.clper.me") ? m.clone({}) : m.clone({headers:m.headers.set("Content-Type","application/json; charset=utf-8")})`.
It sets a header; it does not transform the body. Angular's `HttpClient.post`
with a plain object performs `JSON.stringify` itself.

`clientTime` uses Moment/Dayjs's **no-argument** `.format()`. The bundled
override at byte **2402607** is
`g.format=function(S){return f.call(this,S||(this.$u?"YYYY-MM-DDTHH:mm:ss[Z]":""))}`.
For the non-UTC `z()()` call this returns the **empty string `""`**, not an ISO
timestamp — a live-client detail that an ISO-derived substitute does not
reproduce. [INFERRED: a Java-side binder that expects a timestamp may reject
`""`, but the observed error is a parse-level 400 and no server artefact in
this pass identifies which member caused it.]

## 5. What is NOT established — support note, area stays OPEN

1. The earlier honest attempt log records corrected field names still returning
   `400 "Malformed JSON in request body"` in eight POSTs, after field-level
   validation errors in the first two. No body, response head or header capture
   from those attempts is committed here, so this pass cannot tell whether the
   wire body was valid JSON, whether a non-serialisable value was present, or
   whether the direct route has a separate guard. No mechanism is claimed.
2. `docs/07` records the broker host/sub-paths as vendor config values and that
   a `403` there is the gateway's no-route error, **not** evidence of a served
   endpoint [source: findings-log/2026-10-13-commoncore-trials/FINDINGS.md §2b];
   the route working through the broker is **INFERRED**, not observed.
3. Area O measured `/patient/reports/generateReport` as `405` with
   `Allow: POST, OPTIONS` on three hosts, and states explicitly that **no POST
   was sent** [source: findings-log/2026-10-12-area-o-reports-namespace/FINDINGS.md
   §3, §6a, §8]. That is method authority, not body acceptance.

**Root cause status: NOT established from committed/local artefacts.** What is
established is a precise candidate correction for a future *authorised* probe,
not a verdict:

```json
{
  "clientTime": "",
  "dailyDetailReportDays": [],
  "patientId": <the caller's numeric user.id>,
  "reportFileFormat": "<catalogue value, e.g. PDF>",
  "reportShowAdherence": false,
  "reportShowAssessmentAndProgress": false,
  "reportShowBolusWizardFoodBolus": false,
  "reportShowDashBoard": false,
  "reportShowDataTable": false,
  "reportShowDeviceSettings": false,
  "reportShowEpisodeSummary": false,
  "reportShowLogbook": false,
  "reportShowOverview": false,
  "reportShowWeeklyReview": false,
  "reportShowSettingsHistory": false,
  "reportShowInsulinAssessment": false,
  "startDate": "YYYY-MM-DD",
  "endDate": "YYYY-MM-DD",
  "aggregatedCsvEnabled": false
}
```

Send as a single `JSON.stringify` object body with `Content-Type: application/json`
via Angular `HttpClient`, **not** as a form string, not as a pre-stringified
double-encoded body. The route is the direct
`/patient/reports/generateReport`; the `x-api-key` / `x-patient-id` headers and
broker URL belong to the **other** (CC) branch. **No such probe is sent here** —
it needs a new, specific authenticated-POST authorisation; the standing read-only
approval does not extend to it.

**Non-claims.** No report body, no status, no value of a real `patientId`, no
token and no live response is recorded here. No amount, identifier, token or
glucose value is committed.
