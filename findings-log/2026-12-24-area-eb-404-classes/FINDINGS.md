# Area EB — an unmounted-literal `404` and a certainly-absent-path `404` are the same object on this host (2026-12-24)

**Date:** 2026-12-24 · **Claim:** #406 · **Requests: 5 of a 6 cap.**

**Verdict: SAME — no split.** On `carelink.medtronic.com`, to empty-body
`OPTIONS`, the three DG unmounted literals and two certainly-absent
fabricated paths return the identical response object: status, body bytes,
and every header value (per-request edge identifiers and the date line
excepted). The edge cannot distinguish an unmounted literal from a fabricated
path on this host by anything observable in the response.

**Authorisation basis:** unauthenticated `OPTIONS` research probes under the
standing claim-#406 authorisation (read-only probe of public hosts; no token,
no cookie sent).

**Evidence class:** **OBSERVED** (five live unauthenticated empty-body
`OPTIONS`, one host, this pass). **INFERRED** only where marked.

---

## 1. The cells — 3 DG literals + 2 certainly-absent, one host, one method

| seq | request | class | status | bytes | body sha256 |
|---:|---|---|---:|---:|---|
| 1 | `OPTIONS /hcp/patients/getInviteToPersonalSubjectPlaceholder` | SUBJECT (DG literal) | **404** | 0 | *(empty)* |
| 2 | `OPTIONS /hcp/patients/getInviteToPersonalTemplate` | SUBJECT (DG literal) | **404** | 0 | *(empty)* |
| 3 | `OPTIONS /hcp/patients/sendInviteToPersonal` | SUBJECT (DG literal) | **404** | 0 | *(empty)* |
| 4 | `OPTIONS /hcp/patients/zz-eb-absent-1` | CONTROL certainly-absent | **404** | 0 | *(empty)* |
| 5 | `OPTIONS /hcp/patients/zz-eb-absent-2` | CONTROL certainly-absent | **404** | 0 | *(empty)* |

Every cell: `404`, **0 B**, no `Allow`, no `Content-Type`,
`Content-Length: 0`, `x-cache: Error from cloudfront`,
`Server: Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5` — the exact
shape DG recorded for these three literals on this host on 2026-12-15
[source: findings-log/2026-12-15-area-dg-options-404-literals/FINDINGS.md §1].

## 2. Header-for-header comparison

All five responses carry the same 14 header names:
`access-control-allow-headers`, `alt-svc`, `cache-control`,
`content-length`, `content-security-policy`, `date`, `server`,
`strict-transport-security`, `via`, `x-amz-cf-id`, `x-amz-cf-pop`,
`x-cache`, `x-content-type-options`, `x-frame-options`.

Values compared cell-by-cell against seq 1, excluding the three
per-request fields that vary by construction (`date`, `x-amz-cf-id`,
`via` — edge identifiers, redacted in the kept `headers/`):

- **11 of 14 header names carry identical values in all five cells**, and
  the 3 excluded names are present in all five with the same shape.
- **0 distinguishing headers**: no name differs in presence, no value
  differs, no `Allow`, no `Content-Type` appears on any cell.
- **Body: 0 bytes on all five** — there is no body to differ. Digest is the
  empty string by construction; the equality is of length, not of content
  that could be inspected.
- **Status: 404 on all five.**

So the two classes DG left un-compared — "the three literals answer 404 with
no `Allow`/`Content-Type`, matching the absent-control shape" — are now
measured against each other in one run, on one host, and they are the same
object. The `404` on `hcp/patients` carries no information that separates
"known name, not mounted" from "name invented this morning".

**What this does not establish (INFERRED, kept apart):** *which layer*
generated the `404`. Both classes carry `x-cache: Error from cloudfront`,
the edge-cached-error marker DG recorded while noting its in-run control
(`200` / `x-cache: Miss from cloudfront` on a mounted literal) proved the
edge passes `OPTIONS` through when a handler exists. Whether the identical
`404` object is minted by the edge or by the origin for both classes is not
separated by identical headers — that is the point of the sameness, stated
as a limit, not smoothed into a layer claim.

## 3. Accounting

**Requests: 5 of a 6 cap.** Three subject cells (the DG literals) plus two
certainly-absent controls, one host (`carelink.medtronic.com`), empty-body
`OPTIONS` only. The sixth cell — a `GET` spare — was not spent: the OPTIONS
comparison closed the question asked, and a method change would have
compared across methods, not within the class. No `POST`, no token, no
cookie, no patient id, no wordlist, no second host. `results.jsonl` holds
**5 rows**, one real newline per row; bodies (all empty) were transient
scratch and are deleted.

**Methods used: `OPTIONS` only.**

**Delay:** `sleep 2.5` inside the per-host `flock`
(`/tmp/carelink-hostlocks`, shared with parallel lanes), so the
`≥ 2.5 s` same-host rule holds by construction. Measured kernel body-mtime
gaps: **2.826 s, 2.654 s, 2.659 s, 2.656 s** — floor **2.654 s**, 4 gaps,
**0 under 2.5 s**.

## 4. Evidence table

| Claim | Class | Source |
|---|---|---|
| 5 of a 6 cap, `OPTIONS` only, anonymous, one host, no header sent | OBSERVED | `results.jsonl` seq 1–5 (`sent_headers: (none)`) |
| All 3 DG literals → 404, 0 B, no `Allow`, no `Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 1–3; DG §1 (2026-12-15, same host) |
| Both certainly-absent paths → 404, 0 B, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 4–5; `headers/eb-abs1-04.h`, `eb-abs2-05.h` |
| Identical 14-name header set in all five cells; 0 presence/value differences once `date`/`x-amz-cf-id`/`via` excluded | OBSERVED (computed comparison) | `results.jsonl` `headers` field, seq 1–5 |
| Bodies: 0 bytes on all five cells — nothing to differ | OBSERVED | `results.jsonl` `body_bytes` |
| The two `404` classes are the same response object on this host/method | OBSERVED | §2 comparison |
| Which layer (edge vs origin) minted the `404` | **NOT ESTABLISHED** | identical headers do not separate layers; DG §3 raised the same limit |
| `GET` behaves the same way | **NOT ESTABLISHED** | `GET` spare cell unspent by design (§3) |

## 5. Limits, stated

- **One host, one method.** `carelink.medtronic.com`, empty-body `OPTIONS`.
  DG measured the same three literals `404/0 B` on three further hosts; the
  absent-path comparison was made on this host only. Sameness on the other
  three hosts is **INFERRED** from DG's uniform shape there, not measured.
- **Fabricated controls are `hcp/patients/` children**, so both classes sit
  under the same parent route. A certainly-absent path *outside* that parent
  (a different top-level segment) was not sent; if the parent itself shapes
  the `404`, that comparison remains open.
- **Per-request headers excluded by construction.** `date`, `x-amz-cf-id`
  and `via` differ on every request to any host and were excluded from the
  value comparison; their *presence* is identical in all five cells.
- **One source (this pass).** No strength word is used; DG's 2026-12-15
  cells on this host agree in shape and are cited, not counted as a second
  measurement of the comparison itself.

## 6. Successor

**Does a certainly-absent path *outside* `/hcp/patients/` (e.g.
`/hcp/zz-eb-absent/`) return the same `404` object, or does the parent route
shape it?** EB held the parent constant; the next doubt is whether the parent
matters. Blocker: 1–2 `OPTIONS` on this host (one outside-parent absent path,
optionally one repeat of an in-parent absent for same-run anchoring).
**Assumptions (INFERRED):** that an outside-parent path reaches the same edge
handler. **Non-duplicate:** DG measured the literals on four hosts; EB
compared literal-vs-absent inside one parent on one host; this successor
varies the parent itself.

