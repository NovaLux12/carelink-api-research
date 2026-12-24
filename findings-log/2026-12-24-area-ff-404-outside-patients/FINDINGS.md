# Area FF — a certainly-absent path outside `/hcp/patients/` returns the same `404` object on `carelink.medtronic.com` (2026-12-24)

**Date:** 2026-12-24 · **Claim:** #408 · **Requests: 3 of a 3 cap.**

**Verdict: SAME — no parent-route split.** Empty-body `OPTIONS` on
`carelink.medtronic.com`: a certainly-absent path under `/hcp/` but outside
`/hcp/patients/` (`/hcp/probe-absent-ff-20261224`) returns the **identical**
`404` / 0 B object as a certainly-absent `/hcp/patients/` child, with **0
distinguishing headers** once the per-request edge identifiers are excluded.
The in-run positive control (`/hcp/patients/getPatient`) answered `200`, 13 B,
`Allow: POST, OPTIONS`, body sha256 `16f1efa4…`, so the probe was able to see a
mounted handler on the same host, method and run. EB's `404` / 0 B object is
therefore **not specific to the `/hcp/patients/` parent** on this host.

**Authorisation basis:** unauthenticated empty-body `OPTIONS` research probes
under claim #408 (read-only probe of a public host; no token, no cookie sent).

**Evidence class:** **OBSERVED** (three live unauthenticated empty-body
`OPTIONS`, one host, this pass). **INFERRED** only where marked. One source:
this lane, one ledger, one author — no strength word is used.

---

## 1. Accounting, stated before the finding

**Requests: 3 of a 3 cap.** Two controls first, then the subject, exactly as
claim #408 itemised; no spare cell. `results.jsonl` holds **3 newline-delimited
JSON rows**, one per request, each with `t_queued`, `t_sent`, `t_done` in UTC
ISO-8601, status, discriminating headers and body digest; `wc -l results.jsonl`
= **3** = `3 of a 3 cap`. Per-cell response heads are kept in `headers/` with
`x-amz-cf-id` and `via` redacted; response bodies were written to scratch,
digested and deleted — no body capture is committed. Before commit, the
scratch-path literal in `probe.sh` was changed to `${TMPDIR:-/tmp}/ff-bodies`
to satisfy the machine-path scrub rule; no request logic changed and the pass
was not re-run (cap 3 spent).

**Methods used: `OPTIONS` only, empty body.** No `GET`, no `POST`, no token,
no cookie, no patient id, no wordlist, no second host.

**Delay:** `sleep 2.5` inside the per-host `flock -w 180 9` on
`/tmp/carelink-hostlocks/carelink.medtronic.com.lock` (shared across all
lanes), so the `≥ 2.5 s` same-host floor holds by construction. Two live clocks:

| Clock | Gaps | Gaps < 2.5 s | Floor | Max |
|---|---:|---:|---:|---:|
| `t_sent` (UTC ISO-8601, ms) | 2 | 0 | **2.810 s** | 2.919 s |
| kernel body-mtime (`body_mtime_ns`) | 2 | 0 | **2.808 s** | 2.809 s |

Per-gap `t_sent` vs body-mtime disagreement: **0.111 s** (seq 1→2) and
**0.001 s** (seq 2→3); no impossible negative durations (all `t_done` >
`t_sent`, by 0.270–0.380 s). Run log: `run.log`.

## 2. The cells — controls first, then subject (one host, one method)

| seq | request | role | status | bytes | body sha256 | `allow` | `content-type` | `x-cache` |
|---:|---|---|---:|---:|---|---|---|---|
| 1 | `OPTIONS /hcp/patients/getPatient` | CONTROL plausible live path (CV/CW class) | **200** | 13 | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `POST, OPTIONS` | `text/plain;charset=UTF-8` | `Miss from cloudfront` |
| 2 | `OPTIONS /hcp/patients/zz-ff-absent-1` | CONTROL certainly-absent, in parent (EB class) | **404** | 0 | *(empty)* | *(none)* | *(none)* | `Error from cloudfront` |
| 3 | `OPTIONS /hcp/probe-absent-ff-20261224` | SUBJECT certainly-absent, outside `/hcp/patients/` | **404** | 0 | *(empty)* | *(none)* | *(none)* | `Error from cloudfront` |

Cell 1 reproduces the published 13 B / `POST, OPTIONS` / `16f1efa4…` preflight
for this host
[source: findings-log/2026-12-15-area-cv-options-remaining/FINDINGS.md §1;
source: findings-log/2026-12-15-area-dg-options-404-literals/FINDINGS.md §1].
Cell 2 reproduces EB's in-parent certainly-absent `404` / 0 B / no `Allow` /
no `Content-Type` / `x-cache: Error from cloudfront` shape
[source: findings-log/2026-12-24-area-eb-404-classes/FINDINGS.md §1].

### Full header comparison

Excluding the three per-request fields that vary by construction (`date`,
`x-amz-cf-id`, `via`), **11 of 14 header names carry identical values in cells 2
and 3, and there are 0 presence or value differences between them**:

`access-control-allow-headers`, `alt-svc`, `cache-control`, `content-length`,
`content-security-policy`, `server`, `strict-transport-security`,
`x-amz-cf-pop`, `x-cache`, `x-content-type-options`, `x-frame-options`.

The three excluded names are present in both absent cells with the same shape.
Neither absent cell carries `Allow` or `Content-Type`; both carry
`Content-Length: 0`, `Server: Apache/2.4.62 (Red Hat Enterprise Linux)
OpenSSL/3.5.5`, `x-cache: Error from cloudfront`. Status is `404` on both, and
the body is 0 bytes on both — the equality of bodies is of length, not of
inspectable content.

Against the positive control (cell 1), exactly four non-per-request headers
differ on both absent cells: `allow` (`POST, OPTIONS` vs absent),
`content-length` (`13` vs `0`), `content-type`
(`text/plain;charset=UTF-8` vs absent) and `x-cache` (`Miss from cloudfront`
vs `Error from cloudfront`). So the probe distinguishes a mounted handler from
either absent path, and does not distinguish the two absent paths from each
other.

## 3. Evidence table

| Claim | Class | Source |
|---|---|---|
| 3 of a 3 cap, empty-body `OPTIONS` only, anonymous, one host, controls first | OBSERVED | `results.jsonl` seq 1–3 (`sent_headers: (none)`); `run.log` |
| Positive control `/hcp/patients/getPatient` → `200`, 13 B, `Allow: POST, OPTIONS`, `16f1efa4…` | OBSERVED | `results.jsonl` seq 1; `headers/ff-live-1.h` |
| In-parent absent → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 2; `headers/ff-inpar-2.h` |
| Outside-parent absent → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 3; `headers/ff-outpar-3.h` |
| The two absent cells are the same response object on load-bearing fields (0 distinguishing headers) | OBSERVED (computed comparison) | `results.jsonl` seq 2–3; `headers/ff-inpar-2.h`, `ff-outpar-3.h` |
| Positive control separates mounted handler from both absent cells on four headers | OBSERVED (computed comparison) | `results.jsonl` seq 1 vs 2–3 |
| `sleep 2.5` inside shared per-host `flock`; measured floors 2.810 s (`t_sent`) / 2.808 s (body mtime), 0 gaps under 2.5 s | OBSERVED | `probe.sh`; `results.jsonl` `t_sent`/`body_mtime_ns`; §1 |
| Which layer (edge vs origin) minted the `404` | **NOT ESTABLISHED** | identical headers do not separate layers; EB §2 raised the same limit |
| `GET` behaves the same way | **NOT ESTABLISHED** | no `GET` sent; claim #408 capped at 3 `OPTIONS` |

## 4. Limits, stated

- **One host, one method.** `carelink.medtronic.com`, empty-body `OPTIONS`.
  DG measured the three unmounted literals `404 / 0 B` on three further hosts,
  but the outside-parent comparison was made on this host only; sameness on the
  other three clinic hosts is **INFERRED** from their uniform `OPTIONS` shape,
  not measured.
- **One outside-parent path, one depth.** `/hcp/probe-absent-ff-20261224` is a
  direct child of `/hcp/`, derived from the observed `/hcp/` prefix and the
  fabricated-literal convention of DG/EB (not a wordlist). The `/hcp/` **apex
  itself** (no child segment) was not sent — successor **FM**.
- **Per-request headers excluded by construction.** `date`, `x-amz-cf-id` and
  `via` differ on every request to any host and were excluded from the value
  comparison; their *presence* is identical in cells 2 and 3.
- **No body to inspect.** Both absent cells carry 0 bytes; the equality is of
  status, length and headers, not of body content.
- **No pin added.** A 3-request gate pin for a null result is not a value the
  regression suite needs to guard; `docs/09` §4 treats widening the gate as a
  maintainer decision. No downstream consumer value moved; not a disclosure.

## 5. Successor — FM

**FM. Does a certainly-absent path at the `/hcp/` apex itself (no child segment) return the same `404` object, or the four-host SPA fallback?**

**What is known, labelled and cited.** On `carelink.medtronic.com`, empty-body
`OPTIONS` to a certainly-absent `/hcp/patients/` child and to a certainly-absent
`/hcp/<child>` outside that parent both return `404`, 0 B, no `Allow`, no
`Content-Type`, identical on all 11 non-per-request header values, while
`/hcp/patients/getPatient` answers `200`, 13 B, `Allow: POST, OPTIONS`
(OBSERVED, 3 of a 3 cap) [source:
findings-log/2026-12-24-area-ff-404-outside-patients/FINDINGS.md §2]. For
`GET`, `CONTRIBUTING-research.md` §2 records the 5,518 B SPA fallback stopping
at `/hcp/`: `/hcp/<absent>` is a real `404` on all four clinic hosts, while the
apex and `/app/` paths fall back
[source: findings-log/2026-11-10-area-ak-portal-spa-fallback/FINDINGS.md §8].

**What is missing, and why it matters.** FF varied the *parent* of a child
segment; it never requested bare `/hcp/`. The `/hcp/` boundary is where the
SPA fallback stops, so the apex is the one cell where the fallback and the
`404` oracle could meet; if bare `/hcp/` falls back on any host, "`status is
an oracle under `/hcp/`" needs a prefix qualifier.

**Blocker:** 1–2 empty-body `OPTIONS` cells on `carelink.medtronic.com` and
`carelinkhp.minimed.eu` (bare `/hcp/` and `/hcp/absent` on each), ≥2.5 s
same-host inside the shared per-host lock.

**Closes when:** both hosts' bare `/hcp/` and `/hcp/absent` cells are compared
on status, bytes, `Allow`, `Content-Type` and header-name set. **A negative
counts** — identical `404` objects at apex and child close it.

**Assumptions (INFERRED):** that the `/hcp/` prefix boundary is the same
discriminator that `CONTRIBUTING-research.md` §2 records for `GET`, and that
an apex `OPTIONS` reaches the same edge handler as a child.

**Non-duplicate:** DG measured unmounted literals on four hosts; EB compared
literal-vs-absent inside one parent; FF compared absent child-vs-absent child
across two parents on one host; FM is the apex itself and adds `carelinkhp`.
