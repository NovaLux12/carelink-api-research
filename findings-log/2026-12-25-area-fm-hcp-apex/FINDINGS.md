# Area FM — bare `/hcp/` apex returns the same `404` object as a certainly-absent child on both hosts (2026-12-25)

**Date:** 2026-12-25 · **Claim:** #416 · **Requests: 4 of a 4 cap.**

**Verdict: SAME — no apex effect.** Empty-body `OPTIONS` to bare `/hcp/`
(no child segment) returns the **identical** `404` / 0 B object as a
certainly-absent `/hcp/<child>` control (`/hcp/probe-absent-fm-20261225`),
on **both** `carelink.medtronic.com` and `carelinkhp.minimed.eu`, with
**0 distinguishing headers** once the per-request edge identifiers are
excluded (11 of 14 header names carrying identical values on `.com`; 7 of
10 on `carelinkhp`). Neither cell on either host returns the four-host SPA
fallback (`200` + `text/html`, 5518 B). Claim #416's stated negative
condition ("identical `404` objects at apex and child close it") is met.

**Authorisation basis:** unauthenticated empty-body `OPTIONS` research
probes under claim #416 (read-only probe of public hosts; no token, no
cookie sent).

**Evidence class:** **OBSERVED** (four live unauthenticated empty-body
`OPTIONS`, two hosts, this pass). **INFERRED** only where marked. One
source: this lane, one ledger, one author — no strength word is used.

---

## 1. Accounting, stated before the finding

**Requests: 4 of a 4 cap.** Controls first per host, then the apex subject,
exactly as the lane brief itemised; no spare cell. `results.jsonl` holds
**4 newline-delimited JSON rows**, one per request, each with `t_queued`,
`t_sent`, `t_done` in UTC ISO-8601, status, discriminating headers and body
digest; `wc -l results.jsonl` = **4** = `4 of a 4 cap`. Per-cell response
heads are kept in `headers/` with `x-amz-cf-id` and `via` redacted;
response bodies were written to scratch (`/tmp/bodies-FM`), digested and
deleted — no body capture is committed.

**Methods used: `OPTIONS` only, empty body.** No `GET`, no `POST`, no
token, no cookie, no patient id, no wordlist, no DNS brute force.

**Delay:** `sleep 2.5` inside the per-host `flock -w 180 9` on
`/tmp/carelink-hostlocks/<host>.lock` (shared across all lanes), so the
`≥ 2.5 s` same-host floor holds by construction. Two live clocks:

| Host | Clock | Gaps | Gaps < 2.5 s | Floor |
|---|---|---:|---:|---:|
| `carelink.medtronic.com` | `t_sent` (UTC ISO-8601, ms) | 1 | 0 | **2.910 s** |
| `carelink.medtronic.com` | kernel body-mtime (`body_mtime_ns`) | 1 | 0 | **2.688 s** |
| `carelinkhp.minimed.eu` | `t_sent` | 1 | 0 | **2.778 s** |
| `carelinkhp.minimed.eu` | kernel body-mtime | 1 | 0 | **2.607 s** |

All four durations (`t_done` − `t_sent`) are positive (0.074–0.920 s); no
impossible negative durations. Run log: `run.log`.

## 2. The cells — controls first per host, then the apex subject

| seq | host | request | role | status | bytes | `allow` | `content-type` | `x-cache` |
|---:|---|---|---|---:|---:|---|---|---|
| 1 | `carelink.medtronic.com` | `OPTIONS /hcp/probe-absent-fm-20261225` | CONTROL certainly-absent child (FF class) | **404** | 0 | *(none)* | *(none)* | `Error from cloudfront` |
| 2 | `carelink.medtronic.com` | `OPTIONS /hcp/` | SUBJECT bare apex, no child segment | **404** | 0 | *(none)* | *(none)* | `Error from cloudfront` |
| 3 | `carelinkhp.minimed.eu` | `OPTIONS /hcp/probe-absent-fm-20261225` | CONTROL certainly-absent child (FF class) | **404** | 0 | *(none)* | *(none)* | `Error from cloudfront` |
| 4 | `carelinkhp.minimed.eu` | `OPTIONS /hcp/` | SUBJECT bare apex, no child segment | **404** | 0 | *(none)* | *(none)* | `Error from cloudfront` |

Cell 1 reproduces FF's outside-parent certainly-absent class
(`404` / 0 B / no `Allow` / no `Content-Type` / `x-cache: Error from
cloudfront`) on this host
[source: findings-log/2026-12-24-area-ff-404-outside-patients/FINDINGS.md §2].
Cells 3–4 carry the same status/bytes/absences on `carelinkhp`, whose
`200` fallback for unknown paths is documented and is **not** what either
cell returned (OBSERVED; the child control reading `404` proves the
fallback does not leak under `/hcp/` on this host either — status **is**
an oracle under `/hcp/` on both hosts
[source: findings-log/2026-11-10-area-ak-portal-spa-fallback/FINDINGS.md §8]).

### Full header comparison

Excluding the three per-request fields that vary by construction (`date`,
`x-amz-cf-id`, `via`), there are **0 presence or value differences** between
apex and child on either host:

- `.com` (seq 1 vs 2): **11 of 14** header names identical —
  `access-control-allow-headers`, `alt-svc`, `cache-control`,
  `content-length`, `content-security-policy`, `server`,
  `strict-transport-security`, `x-amz-cf-pop` (`LHR86-P3`), `x-cache`,
  `x-content-type-options`, `x-frame-options`.
- `carelinkhp` (seq 3 vs 4): **7 of 10** header names identical —
  `access-control-allow-headers`, `alt-svc`, `cache-control`,
  `content-length`, `server`, `x-amz-cf-pop` (`LHR5-P7`), `x-cache`.
  The four names `.com` carries that `carelinkhp` does not
  (`content-security-policy`, `strict-transport-security`,
  `x-content-type-options`, `x-frame-options`) are absent from **both**
  `carelinkhp` cells, so the split is per-host, not apex-vs-child.

Neither cell on either host carries `Allow` or `Content-Type`; all four
carry `Content-Length: 0`, `Server: Apache/2.4.62 (Red Hat Enterprise
Linux) OpenSSL/3.5.5`, `x-cache: Error from cloudfront`. Status is `404`
on all four, and the body is 0 bytes on all four — the equality of bodies
is of length, not of inspectable content. No cell returns the SPA
fallback (`200` + `text/html`, 5518 B), so bare `/hcp/` does **not** fall
back on either host measured here.

## 3. Evidence table

| Claim | Class | Source |
|---|---|---|
| 4 of a 4 cap, empty-body `OPTIONS` only, anonymous, two hosts, controls first | OBSERVED | `results.jsonl` seq 1–4 (`sent_headers: (none)`); `run.log` |
| `.com` child control `/hcp/probe-absent-fm-20261225` → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 1; `headers/fm-com-child-1.h` |
| `.com` apex `/hcp/` → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 2; `headers/fm-com-apex-2.h` |
| `carelinkhp` child control → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 3; `headers/fm-hp-child-3.h` |
| `carelinkhp` apex `/hcp/` → `404`, 0 B, no `Allow`/`Content-Type`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 4; `headers/fm-hp-apex-4.h` |
| Apex ≡ child on load-bearing fields on both hosts (0 distinguishing headers, per-request fields excluded) | OBSERVED (computed comparison) | `results.jsonl` seq 1–2, 3–4; `headers/*.h` |
| `sleep 2.5` inside shared per-host `flock`; measured floors 2.910/2.688 s (`.com`), 2.778/2.607 s (`carelinkhp`), 0 gaps under 2.5 s on either clock | OBSERVED | `probe.sh`; `results.jsonl` `t_sent`/`body_mtime_ns`; §1 |
| Which layer (edge vs origin) minted the `404` | **NOT ESTABLISHED** | identical headers do not separate layers; FF §3 raised the same limit |
| `GET` behaves the same way at the apex | **NOT ESTABLISHED** | no `GET` sent; claim #416 capped at 4 `OPTIONS`. AN measured `GET /hcp/` → `404` on all four hosts [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §4] |
| The other two clinic hosts (`.eu`, support) behave the same | **NOT ESTABLISHED** | not sent; carried as successor **FQ** |

## 4. Limits, stated

- **Two hosts, one method.** `carelink.medtronic.com` and
  `carelinkhp.minimed.eu`, empty-body `OPTIONS`. AN measured
  `GET /hcp/` → real `404` on all four clinic hosts and `/hcp` (no slash)
  → fallback `200` [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §4];
  that four-host `GET` result is not re-probed here and is not claimed as
  an `OPTIONS` result on `.eu`/support.
- **One child literal, one apex form.** The child control is a single
  fabricated name (0 hits in the tracked tree at HEAD), and the apex is
  the exact string `/hcp/`. No other depths, names or spellings were sent.
- **Per-request headers excluded by construction.** `date`, `x-amz-cf-id`
  and `via` differ on every request to any host and were excluded from the
  value comparison; their *presence* is identical in apex and child cells
  on each host.
- **No body to inspect.** All four cells carry 0 bytes; equality is of
  status, length and headers, not of body content.
- **No pin added.** A 4-request gate pin for a null `404` result is not a
  value the regression suite needs to guard; `docs/09` §4 treats widening
  the gate as a maintainer decision. No downstream consumer value moved;
  not a disclosure.

## 5. Successor — FQ

**FQ. Does bare `/hcp/` `OPTIONS` return the same `404` object on
`carelink.medtronic.eu` and `carelink-support.medtronic.com`, or does
either fall back?**

**What is known, labelled and cited.** Empty-body `OPTIONS` to bare
`/hcp/` and to a certainly-absent `/hcp/<child>` both return `404`, 0 B,
no `Allow`, no `Content-Type`, identical on all non-per-request header
values, on `carelink.medtronic.com` and `carelinkhp.minimed.eu`
(OBSERVED, 4 of a 4 cap)
[source: findings-log/2026-12-25-area-fm-hcp-apex/FINDINGS.md §2]. For
`GET`, AN measured `/hcp/` → real `404` on all four clinic hosts while
`/hcp` (no slash) → fallback `200`
[source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §4].

**What is missing, and why it matters.** FM bought the apex on two of the
four clinic hosts. `.eu` and support carry the fallback too (AK §8), and
AN's `GET` apex result is four-host, but no `OPTIONS` apex cell exists on
either. If either host fell back at the apex under `OPTIONS`, "`status is
an oracle under `/hcp/`" would need a per-host qualifier there.

**Blocker:** 2 empty-body `OPTIONS` cells on `carelink.medtronic.eu` and
`carelink-support.medtronic.com` (bare `/hcp/` on each; child controls
already read on `.com`/`carelinkhp` in FM, or re-bought for a 4-cell
budget), ≥2.5 s same-host inside the shared per-host lock.

**Closes when:** both hosts' bare `/hcp/` (and, if bought, child control)
cells are compared on status, bytes, `Allow`, `Content-Type` and
header-name set. **A negative counts** — identical `404` objects at apex
and child on both hosts close it.

**Assumptions (INFERRED):** that the four clinic hosts share the `/hcp/`
edge handler for `OPTIONS` as they do for `GET` (AN), and that support's
distinct entry build (`f637c8d0…`, AK §8) does not change its `/hcp/`
routing.

**Non-duplicate:** AK mapped the fallback's prefix scope for `GET` on
four hosts; AN measured the `/hcp` vs `/hcp/` slash split for `GET` on
four hosts; FF compared absent child-vs-absent child across two parents
on one host under `OPTIONS`; FM bought the `OPTIONS` apex on `.com` and
`carelinkhp`. FQ is the remaining two `OPTIONS` apex cells.
