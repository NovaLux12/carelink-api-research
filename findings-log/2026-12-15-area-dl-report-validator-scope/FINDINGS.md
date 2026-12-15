# Area DL — report-route validator scope (2026-12-15)

**Claim:** #373 · **Requests: 5 of a 6 cap.**
**Methods used: GET, POST.** **Delay:** ≥ 2.5 s (3 s sleeps; single-run sequential)
**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — his own account, read-only report generation only, no CSV fetched

## Verdict

`startDate` is a **date-only** field: a date-time string in it is rejected by the
server, and the fraction is irrelevant to that rejection. An **empty `clientTime`
is also rejected** (400). The gateway returns one generic message —
`Malformed JSON in request body` — for every one of these semantic rejections, so
the status/body cannot tell you *which* field failed; only the single-field delta
per test does.

## Method

Base `https://carelink.minimed.eu`, bearer from `logindata.json` (never printed,
never saved). One `GET /patient/users/me` for identity, then four
`POST /patient/reports/generateReport` bodies identical to the ablate template's
`baseline`, each differing in exactly one field. `endDate` stayed `2026-12-14`
throughout. The probe was a one-off `npx tsx` run and is not committed; the request shape is in the table below and `results.jsonl` is the ledger.

| seq | mode | change vs baseline | status | cl | x-cache | message |
|---|---|---|---|---|---|---|
| 1 | identity | — | 200 | 349 | Miss from cloudfront | — |
| 2 | baseline | offset `clientTime`, `startDate=2026-12-14` | 200 | 53 | Miss from cloudfront | — |
| 3 | ct_empty | `clientTime = ""` | 400 | 30 | Error from cloudfront | Malformed JSON in request body |
| 4 | sd_ms | `startDate = "2026-12-14T00:00:00.000Z"` | 400 | 30 | Error from cloudfront | Malformed JSON in request body |
| 5 | sd_z | `startDate = "2026-12-14T00:00:00Z"` | 400 | 30 | Error from cloudfront | Malformed JSON in request body |

(OBSERVED — the table is the whole response surface of this lane, per POST. The
`cl=30` bodies are the bare 30-byte plain-text string, not a JSON envelope; the
baseline 200 body is 53 bytes.)

## Interpretation

- **`sd_z` 400** → per the pre-registered decision rule, `startDate` rejects
  date-time forms: it is a **date-only** field. (OBSERVED status; the reading
  "date-only" is INFERRED from the field accepting `2026-12-14` at seq 2 and
  rejecting both date-time forms.)
- **`sd_ms` 400 alongside `sd_z` 400** → the pre-registered "fractional-second
  rejection applies field-wide" branch does **not** apply, and neither does the
  "rejection specific to `clientTime`" branch. Both date-time spellings fail the
  same way, so **no claim about fractional-second handling can be made here**:
  the date-time-ness itself is sufficient to fail, and this lane cannot see past
  it. Anything said about `.000` vs no fraction in a date field would be
  unsupported by these requests.
- **`ct_empty` 400** → an empty `clientTime` is **rejected**, not silently
  defaulted. (OBSERVED.) This matters for the pinned bundle, whose non-UTC output
  can produce an empty `clientTime`: it will fail at the server rather than be
  coerced to server-now.
- **Generic error text.** The identical 400 body for three different malformed
  value types, and `ct_empty` being syntactically valid JSON, together mean
  `Malformed JSON in request body` is **not** a syntax verdict — it is the
  deserialiser's catch-all for "a body field would not bind to its declared type".
  (INFERRED: valid JSON + 400 + that message admits no other reading. The exact
  binder and its field types are unobserved.)

## Assumptions (INFERRED, stated so they can be attacked)

1. Attribution is by single-field delta against a 200 baseline in the same run;
   no other field varied, so the 400 is caused by the changed field. An
   interaction between fields is not excluded, but nothing in the lane suggests
   one.
2. The 400s are the application's validation, not an edge/WAF block: the same
   request shape succeeded at seq 2, and the response body is a
   vendor-style message, not a CloudFront error page. `x-cache: Error from
   cloudfront` is the edge reporting the origin's 400, not the edge generating it.
3. The bearer was valid for the whole run (seq 1 returned 200), so no 401/403 in
   the table is masked by an expired token.
4. `has_report_id` is reported `false` everywhere, including the 200 baseline,
   because the 53-byte baseline body carries no top-level `reportId`/`id`. The
   baseline body's actual field names were not captured and the id was not saved,
   so **this lane says nothing about what a 200 returns** — only that the two
   names the template probes were absent.

## Proposed successor

Report-route validator scope — what `clientTime` accepts, without a letter:
characterise the accepted `clientTime` grammar (offset required or optional;
seconds required; negative/zero offset; `+00:00` vs `Z`) using the same
one-field-delta method, and separately establish what a 200 `generateReport`
returns (field names only, never the id) so the `has_report_id` column stops being
uninformative.
