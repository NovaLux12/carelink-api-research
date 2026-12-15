# Area DG — the three AQ `GET`-404 `hcp/patients` literals answer `404` to empty-body `OPTIONS` on all four hosts (2026-12-15)

**Date:** 2026-12-15 · **Verdict:** NEGATIVE — no handler is mounted for any of the three literals under either method; the `GET` 404 was not hiding a preflight-capable route.

**Claim:** #368 · **Requests: 16 of a 16 cap.**

**Methods used: `OPTIONS` only** — 12 subject cells (3 literals × 4 hosts) and 4 in-run controls (`OPTIONS /hcp/patients/getPatient`, one per host); no `GET`, no `POST`, no token, no cookie, no patient id, no wordlist, no host outside the four. **Delay:** `sleep 3.0` inside each per-host `flock`, so the same-host gap is ≥ 3 s by construction; measured kernel body-mtime floor **3.103 s** across **12 same-host gaps**, **0 gaps under 2.5 s**, 0 under 2.0 s (per-host floors: `.com` 3.161 s, `.eu` 3.122 s, `carelink-support` 3.174 s, `carelinkhp` 3.103 s).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — read-only probe of public hosts.

**Evidence class:** **OBSERVED** (live unauthenticated empty-body `OPTIONS`, one source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 16 of a 16 cap.** Twelve subject cells plus four controls, nothing
else. The cap itemisation was written into `probe.sh` before the first request.
`results.jsonl` holds **16 newline-delimited JSON rows**; per-cell response
headers are kept in `headers/`, with the per-request edge identifiers
(`x-amz-cf-id`, `via`) redacted before saving; the response bodies were written
to `/tmp`, sha256'd, and deleted — none is in this directory.

## 1. The cells — 3 literals × 4 hosts, each `status / bytes / sha256[0:8]`

| AQ `404` literal | `carelink.medtronic.com` | `carelink.medtronic.eu` | `carelink-support.medtronic.com` | `carelinkhp.minimed.eu` |
|---|---|---|---|---|
| `getInviteToPersonalSubjectPlaceholder` | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — |
| `getInviteToPersonalTemplate` | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — |
| `sendInviteToPersonal` | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — | 404 / 0 / — |
| **control** `getPatient` | **200 / 13 / 16f1efa4** | **200 / 13 / 16f1efa4** | **200 / 13 / 16f1efa4** | **200 / 13 / 16f1efa4** |

**All 12 subject cells:** `404`, **0 B**, **no `Allow`**, **no `Content-Type`**,
`Content-Length: 0`, `Server: Apache/2.4.62 (Red Hat Enterprise Linux)
OpenSSL/3.5.5`, `x-cache: Error from cloudfront`. Zero split cells; zero
non-404s.

**All 4 control cells:** `200`, **13 B**, `Allow: POST, OPTIONS`,
`Content-Type: text/plain;charset=UTF-8`, full body sha256
`16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` — the same
value CV measured on 14 other literals on these hosts in this same run
[source: findings-log/2026-12-15-area-cv-options-remaining/FINDINGS.md].

## 2. Result

**NEGATIVE — the three literals are not routed on any of the four hosts, and
the in-run control shows the probe would have detected a mounted handler.**
Each subject cell answers exactly the shape DF measured for the bare collection
(`404`, 0 B, no `Allow`, no `Content-Type`), while the control on the *same
host, same method, same run, three seconds apart* answers `200` + 13 B +
`Allow: POST, OPTIONS`. So the null result is a property of the three paths,
not of the request shape or of any host being unwilling to answer `OPTIONS`.

Consequence for the `GET`-404 class: a `GET` 404 on this subtree is not a
preflight-suppressed handler either. These three names behave like AQ's
certainly-absent child, so AQ's "not routed" verdict stands under both methods
[source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5;
source: findings-log/2026-12-15-area-df-bare-options/FINDINGS.md].

## 3. Limits and assumptions (INFERRED)

- **Empty-body `OPTIONS` only.** A `404` here means the path has no handler
  answering `OPTIONS`; it is not a statement that no method could reach a
  handler behind a different path.
- **The 404 is an edge-cached error.** Every subject cell carries
  `x-cache: Error from cloudfront` while the control carries
  `x-cache: Miss from cloudfront`; the control proves the edge passes
  `OPTIONS` through to the origin, and no absent-path control was sent in this
  run, so **which layer generated the 404 is not established by this pass**
  (INFERRED: origin handler table, by analogy with DF/AQ; not measured).
- **One source (this pass).** No strength word is used across hosts or against
  AQ/DF; the control's digest equality with CV is a computed fact, not
  corroboration of a second author.
- **No bodies to compare.** The three 404s have zero-length bodies, so nothing
  was available to inspect even before deletion.

## 4. Successor

**Is the `404` on an unmounted `hcp/patients/<literal>` the same edge-level
object as the `404` on a certainly-absent path, or do the two differ in
`Content-Length`/`x-cache`/date skew?** What is comparable: this pass recorded
`404 / 0 B / x-cache: Error from cloudfront` on three unmounted literals and
`200 / x-cache: Miss from cloudfront` on a mounted one, but sent **no
certainly-absent control**, so the origin-vs-edge question above is INFERRED
from DF/AQ rather than measured here. Blocker: a bounded `OPTIONS` budget on one
host — 3 unmounted literals + 1 certainly-absent path (`zz-<run>-absent-<n>`)
= 4, or 8 if repeated on a second host. Closes when the absent-path cell's
`status`/`bytes`/`x-cache` is compared to the three unmounted literals' and
either the equality or a split is recorded. A negative counts.
**Assumptions (INFERRED):** that an absent path reaches the same handler-layer
404 the three literals did. **Non-duplicate:** DF measured the bare collection
only; AQ measured `GET` on these literals; this pass measured `OPTIONS` on them
but no absent-path control.
