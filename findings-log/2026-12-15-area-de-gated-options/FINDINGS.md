# Area DE — the two header-gated literals answer a *different* `OPTIONS` preflight: `HEAD, GET, OPTIONS`, 18 B, one digest (2026-12-15)

**Claim:** #342 · **Date:** 2026-12-15 · **Requests: 8 of a 8 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated empty-body `OPTIONS`, one
source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** 2 header-gated AQ literals × 4 hosts = **8 subject
cells**, nothing else. Controls are cited, not re-sent, to hold the cap: area
BW's same-day positive `getPatient` (`200` / 13 B / digest `16f1efa415bfdd7a…`)
and negative absent child on the three `carelink.medtronic.*`/`carelink-support`
hosts, and AQ §5 for `carelinkhp`
[source: findings-log/2026-12-15-area-bw-options-third-host/FINDINGS.md;
source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5].
**Methods used: `OPTIONS` only** — no `GET`, no `POST`, no token, no cookie, no
patient id, no wordlist, no `X-System-ID`. **Delay:** the `≥ 2.5 s` same-host
floor is met by `sleep 2.7` inside each per-host `flock`; kernel body-mtime
floors **2.809 s** (`carelink.medtronic.eu`), **3.031 s**
(`carelink.medtronic.com`), **2.948 s** (`carelink-support.medtronic.com`),
**2.859 s** (`carelinkhp.minimed.eu`), **0 gaps under 2.5 s**.
`results.jsonl` holds 8 rows.

## 1. The cells — 2 literals × 4 hosts

| literal | host | status | bytes | `Allow` | body sha256 |
|---|---|---:|---:|---|---|
| `otc-linking/allowed` | `carelink.medtronic.com` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `care-partner/search` | `carelink.medtronic.com` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `otc-linking/allowed` | `carelink.medtronic.eu` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `care-partner/search` | `carelink.medtronic.eu` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `otc-linking/allowed` | `carelink-support.medtronic.com` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `care-partner/search` | `carelink-support.medtronic.com` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `otc-linking/allowed` | `carelinkhp.minimed.eu` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |
| `care-partner/search` | `carelinkhp.minimed.eu` | 200 | 18 | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4…` |

`Content-Type: text/plain;charset=UTF-8`, `Server: Apache/2.4.62 (Red Hat
Enterprise Linux) OpenSSL/3.5.5` on all 8 cells; full body sha256
`0f06a4c8d34690d4…` identical across all eight. **0 split cells.**

## 2. Result

**POSITIVE, and not the shape CV found on the POST-only family.** Both gated
literals answer an `OPTIONS` preflight (`200`, **18 B**, `HEAD, GET, OPTIONS`,
one digest) on all four hosts, while an anonymous `GET` to the same paths is
`412` (AQ §5). So the route is **GET-shaped but header-gated**: the preflight is
not itself gated, and it advertises `HEAD`/`GET` (not `POST`) for a path that
still refuses anonymous `GET`. The preflight body is therefore **per route
family**, not a single host-wide constant: CV's 17 POST-only literals return
13 B / `POST, OPTIONS` / `16f1efa4…`, and these two return 18 B /
`HEAD, GET, OPTIONS` / `0f06a4c8…`, on the same four hosts.
[source: findings-log/2026-12-15-area-cv-options-remaining/FINDINGS.md;
source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5]

**INFERRED:** the 18 B body is Apache's mod_autoindex-style preflight rendering
of an `Allow` list (`HEAD, GET, OPTIONS` is 18 chars including separators), i.e.
the body is the `Allow` value itself, as has been the shape throughout this
family; and the gate that turns anonymous `GET` into `412` sits in front of the
same handler layer rather than changing its advertised methods. Neither reading
is proven here.

## 3. Limits and assumptions (INFERRED)

- **Empty-body `OPTIONS` only.** It shows what the route advertises, not that a
  header-present `GET` succeeds (that is DA's lane, and is untested here).
- **Controls are cited, not re-sent**, to keep the lane inside its 8-request cap;
  BW's controls are same-day, and AQ's `carelinkhp` observation is the same
  literal set.
- **Single source (this pass).** No strength word is used for cross-host
  agreement; the digest equality is a computed fact about this run.
- A digest match is byte equality of the preflight body, not proof of a shared
  implementation.

## 4. Successor

**DF — What does `OPTIONS /hcp/patients` (the bare collection, `404` on `GET`)
answer on the four hosts — `404`, one of the two known preflight bodies, or a
third shape — and is it constant?** What is comparable: AQ recorded the bare
collection `404` on `carelinkhp`; CV and DE measured child literals only.
Blocker: a bounded empty-body `OPTIONS` budget (4 hosts = 4; 8 with the absent
child as an in-run control). Closes when the bare collection's status / `Allow`
/ digest is recorded per host, or a split is stated per cell. A negative counts.
**Assumptions (INFERRED):** that a bare collection reaching a handler would
advertise one of the two known families. **Non-duplicate:** AQ measured anonymous
`GET` `404` on the bare collection; CV/DE measured child literals.
