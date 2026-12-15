# Area DD — a fresh controlled capture reproduces the ACAH/POP host split across five cells, and the support asset path returns HTML (2026-12-15)

**Claim:** #349 · **Date:** 2026-12-15 · **Requests: 15 of a 15 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (a fresh unauthenticated `GET` capture, one
source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 15 of a 15 cap.** Five cells × three clinic hosts, in this order per
host: `pow.crm.settings` (200 page), `zz-dd-absent-3141` (real absent child,
404), `otc-linking/allowed` (412 gated), `addPatient` (GET → 405), and
`/main.fb5f8cb7eb60c4d5.js` (static asset path, 200). No control request is
re-sent beyond that absent child; CO's committed heads are the offline baseline
this pass tests [source: findings-log/2026-12-15-area-co-support-envelope/FINDINGS.md].
**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie, no
patient id. **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7`
inside each per-host `flock`; kernel body-mtime floors **2.855 s** (`.com`),
**2.788 s** (`.eu`), **2.892 s** (support), 0 gaps under 2.5 s on that clock.
The `t_sent` clock on support shows two sub-2.5 s gaps (2.408 s, 2.126 s) on
rows whose `t_done` precedes `t_sent` (−0.336 s, −0.610 s; the known corrupt-`t0`
class, no cause asserted); the rule is checked on the body-mtime clock. `results.jsonl`
holds 15 rows.

## 1. The cells — status / bytes / ACAH / POP / CSP·XCTO·HSTS

| host | cell | status | bytes | ACAH | POP | CSP / XCTO / HSTS |
|---|---|---:|---:|---|---|---|
| `.com` | `pow.crm.settings` | 200 | 97 | long | `LHR86-P3` | yes / yes / yes |
| `.com` | absent child | 404 | 0 | long | `LHR86-P3` | yes / yes / yes |
| `.com` | `otc-linking/allowed` | 412 | 0 | long | `LHR86-P3` | yes / yes / yes |
| `.com` | `addPatient` GET | 405 | 0 | long | `LHR86-P3` | yes / yes / yes |
| `.com` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3,397,615 | long | `LHR86-P3` | **no / no / no** |
| `.eu` | `pow.crm.settings` | 200 | 96 | long | `LHR3-P4` | yes / yes / yes |
| `.eu` | absent child | 404 | 0 | long | `LHR3-P4` | yes / yes / yes |
| `.eu` | `otc-linking/allowed` | 412 | 0 | long | `LHR3-P4` | yes / yes / yes |
| `.eu` | `addPatient` GET | 405 | 0 | long | `LHR3-P4` | yes / yes / yes |
| `.eu` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3,397,615 | long | `LHR3-P4` | **no / no / no** |
| support | `pow.crm.settings` | 200 | 97 | **short** | `LHR61-P7` | no / no / no |
| support | absent child | 404 | 0 | **short** | `LHR61-P7` | no / no / no |
| support | `otc-linking/allowed` | 412 | 0 | **short** | `LHR61-P7` | no / no / no |
| support | `addPatient` GET | 405 | 0 | **short** | `LHR61-P7` | no / no / no |
| support | `/main.fb5f8cb7eb60c4d5.js` | 200 | **5,518** | **short** | `LHR61-P7` | no / no / no |

“long” = `X-System-ID, Content-Type, authorization`; “short” = `X-System-ID`.

## 2. Result

**POSITIVE — the committed-head host split reproduces on a fresh capture, and
across statuses that the corpus lacked.** On all fifteen cells,
`access-control-allow-headers` is host-constant: **long** on `.com` and `.eu`,
**short** on support; `x-amz-cf-pop` is host-constant (`LHR86-P3` / `LHR3-P4` /
`LHR61-P7`) and independent of status and path. This includes **support's first
full `405` cell**, the `412`, the `404` and the `200` page — the exact gaps CO
named. **CSP/XCTO/HSTS:** present on `.com`/`.eu` for the 200 page, 404, 412 and
405, **absent on the `.com`/`.eu` static asset** (reproducing CO's 8-head asset
exception live), and absent on every support cell including its HTML fallback.
So the omissions are **not support-only** and **not asset-only**: they follow
`(host, asset path)` jointly.

**New cell, not in the committed corpus:** the `.com`/`.eu` asset path serves
the 3,397,615 B JavaScript body (`2a7fa8e7…`), but the **same path on support
returns 5,518 B of `text/html`** (`f637c8d0…`, the SPA entry), not JavaScript.
Support therefore has no equivalent asset response at this path — the 200 is an
HTML fallback, which is also why its ACAH/CSP shape is the page shape.

**Browser effect: presence only, enforcement unobserved (negative).** No CSP
violation, XCTO sniffing or HSTS upgrade was exercised; the pass records header
presence, not browser behaviour. The `.com`/`.eu` asset omission means those
responses carry **no CSP** at all, but whether that is exploitable or
operationally inert is not measured here.

## 3. Limits and assumptions (INFERRED)

- One asset path, one absent child, one gated literal, one 405 literal; the split
  is reproducible for these cells, not a census of every path.
- `GET` only; no `OPTIONS`/`POST`, no token or patient data.
- One source (this pass); no strength word. POP is a deployment/edge association;
  it could vary for a requester outside this corpus.
- The asset-path HTML fallback is a response-shape observation; the mechanism is
  unread.

## 4. Successor

**DJ — Is the support asset-path HTML fallback generic (does it serve 5,518 B
`text/html` at other `.com`/`.eu` JS asset paths too), and do those support
responses keep the short ACAH / no-CSP shape while `.com`/`.eu` keep the long
ACAH / no-CSP asset shape?** What is comparable: DD measured one asset path on
three hosts. Blocker: a bounded `GET` budget (2 more asset paths × 3 hosts = 6;
8 with an in-run 200-page control). Closes when each path's status / bytes /
digest / ACAH / CSP shape is recorded per host, or a split is stated. A negative
counts. **Assumptions (INFERRED):** that the fallback is a path-prefix rule, not
this one file. **Non-duplicate:** CO's asset exception was committed-head only;
DD measured one path live.
