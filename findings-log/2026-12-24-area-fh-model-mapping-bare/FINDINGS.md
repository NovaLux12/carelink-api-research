# Area FH — `model-mapping` with no segment returns a real `404`; the `GB` fallback requires a segment (2026-12-24)

**Date:** 2026-12-24 · **Claim:** #409 · **Requests: 4 of a 4 cap.**

**Verdict: POSITIVE on the discriminator — the route requires a segment.** Both
segmentless forms (`…/model-mapping` and `…/model-mapping/`) return **404, 0 B,
no `content-type`, `content-length: 0`, `x-cache: Error from cloudfront`**, while
the in-run `GB` and `ZZ` controls return the **byte-identical 50,476 B
`8f779f425f15ca91…` `application/json` document**. The default-country (`GB`)
fallback observed by EJ and FC is therefore **not** a prefix-level default: it
applies only once a segment is present. Claim #409's stated negative condition
("if both bare forms return the `GB` document byte-for-byte, the 'route requires
a segment' reading is refuted") was **not met**; the opposite result closes the
area.

**Authorisation basis:** unauthenticated `GET` research probes under the
standing claim-#409 authorisation (read-only probe of a public host; no token,
no cookie sent).

**Evidence class:** **OBSERVED** (four live anonymous `GET`s, one host, bodies
digested locally and deleted, never committed). **INFERRED** only where marked.

---

## 1. The cells

Controls first, per claim #409.

| seq | request | role | status | bytes | body sha256 | content-type | `content-length` | `x-cache` |
|---:|---|---|---:|---:|---|---|---|---|
| 1 | `GET /patient/configuration/system/model-mapping/GB` | CONTROL in-run default-country anchor (FC `8f779f42…`) | **200** | 50,476 | `8f779f425f15ca91…` | `application/json` | (none) | `Miss from cloudfront` |
| 2 | `GET /patient/configuration/system/model-mapping/ZZ` | CONTROL certainly-absent literal (FC == `GB`) | **200** | 50,476 | `8f779f425f15ca91…` | `application/json` | (none) | `Miss from cloudfront` |
| 3 | `GET /patient/configuration/system/model-mapping` | SUBJECT bare path, no trailing slash | **404** | 0 | (empty body) | (none) | `0` | `Error from cloudfront` |
| 4 | `GET /patient/configuration/system/model-mapping/` | SUBJECT trailing slash, no segment | **404** | 0 | (empty body) | (none) | `0` | `Error from cloudfront` |

Full 64-hex digests are in `results.jsonl`; only the 16-hex prefix is quoted
here, as in recent passes. All four responses carry the same 13-name header set
(`alt-svc`, `cache-control`, `content-security-policy`, `content-length` on the
two `404`s only, `content-type` on the two `200`s only, `date`, `server`,
`strict-transport-security`, `via`, `x-amz-cf-id`, `x-amz-cf-pop`, `x-cache`,
`x-content-type-options`, `x-frame-options`) and
`server: Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5`,
`cache-control: no-cache`, `x-amz-cf-pop: LHR50-P8`. Per-request edge
identifiers are redacted in the kept `headers/`. `--compressed` was used
throughout (`AGENTS.md` §7: this host gzips unconditionally).

**The two `404` bodies are identical empty bodies; their kept header sets are
identical apart from `date` and redacted edge ids.** The two `200` bodies are
byte-identical to each other (equal length, equal sha256) and reproduce FC's
seq 1/3 2026-12-24 digest `8f779f425f15ca91…` [source:
findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md §1], so the
in-run anchor is confirmed before either subject is judged.

## 2. What this separates — and what it does not

- **Segmentless path is unrouted (OBSERVED).** Both `…/model-mapping` and
  `…/model-mapping/` answer a real `404` / 0 B / no `content-type`, not a
  `200` carrying the default-country document and not a `400`. The route
  template recovered from the patient bundle at byte 3374392
  [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §3]:

  ```js
  getDeviceModelMapping(V){return this.http.get(`patient/configuration/system/model-mapping/${V}`)}
  ```

  That template therefore has a **required** final segment on the anonymous
  `.eu` surface.
- **The `GB` fallback is segment-conditional (OBSERVED).** An unrecognised
  segment (`ZZ`, `MMT-1885`) returns `GB`'s document byte-for-byte; *no*
  segment returns `404`. So EJ/FC's default-country fallback is a behaviour of
  the routed segment-bearing path, not of the prefix.
- **Oracle, stated precisely.** On the segmentless forms the status code **is**
  an oracle (`404`, 0 B, no `content-type`, `content-length: 0`,
  `x-cache: Error from cloudfront`). On the segment-bearing forms, status and
  byte count are **not** an oracle for segment validity — `200` + 50,476 B
  covers both a recognised country (`GB`) and a certainly-absent literal (`ZZ`,
  FC); only the body digest against the in-run `GB` anchor discriminates
  (EJ §2, FC §2). This pass establishes the boundary between the two regimes.
- **Not separated (INFERRED, carried from EJ/FC).** Two mechanisms still fit
  every segment-bearing cell: (a) an unrecognised key falls back to the
  default-country document, or (b) the segment is validated against known
  country codes and otherwise ignored in favour of request-context country.
  FH's `404` rules out a *prefix-level* default, but does not distinguish (a)
  from (b) within the routed path.

## 3. Accounting

**Requests: 4 of a 4 cap.** Two controls (`GB`, `ZZ`) then two subjects (bare,
trailing-slash), exactly the itemised cap in claim #409. One host
(`carelink.minimed.eu`), `GET` only, no token, no cookie, no POST, no OPTIONS,
no wordlist, no DNS. `results.jsonl` holds **4 rows**, one real newline per row;
bodies were transient scratch, digested, then deleted (`--purge`).

**Methods used: `GET` only.**

**Delay:** `sleep 2.5` inside the per-host `flock`
(`/tmp/carelink-hostlocks/carelink.minimed.eu.lock`, shared across parallel
lanes), so the declared `≥ 2.5 s` sleep holds by construction. Kernel
body-mtime gaps: **2.599 s, 2.596 s, 2.596 s** — floor **2.596 s**, 3 gaps,
**0 under 2.5 s**. The `t_sent` series shows gaps **2.626 s, 2.862 s, 2.333 s**
(floor **2.333 s**, 1 gap below the declared 2.5 s and above the `≥ 2 s`
repo floor); recorded verbatim and **not rounded away**. The short `t_sent`
gap is a harness-design artefact visible in the ledger: seq 4's `t_queued`
(22:29:36.115Z) precedes seq 3's `t_done` (22:29:36.832Z), and the sleep
begins on lock acquisition rather than on the previous send. No cause is
asserted beyond that ordering; the body-write spacing clears 2.5 s on all 3
gaps.

## 4. Evidence table

| Claim | Class | Source |
|---|---|---|
| 4 of a 4 cap, `GET` only, anonymous, one host, no header sent | OBSERVED | `results.jsonl` seq 1–4 (`sent_headers: (none)`); `run.log` |
| `…/model-mapping/GB` → 200, 50,476 B, `8f779f42…`, `application/json`, `x-cache: Miss from cloudfront` | OBSERVED | `results.jsonl` seq 1; `headers/fh-gb-01.h` |
| `…/model-mapping/ZZ` → 200, 50,476 B, `8f779f42…` — byte-identical to `GB` and to FC's seq 1/3 | OBSERVED | `results.jsonl` seq 2; `headers/fh-zz-02.h`; FC §1 |
| `…/model-mapping` (bare) → 404, 0 B, no `content-type`, `content-length: 0`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 3; `headers/fh-bare-03.h` |
| `…/model-mapping/` (trailing slash) → 404, 0 B, no `content-type`, `content-length: 0`, `x-cache: Error from cloudfront` | OBSERVED | `results.jsonl` seq 4; `headers/fh-slash-04.h` |
| The two bare-form header sets are identical apart from `date` and redacted edge ids | OBSERVED | `headers/fh-bare-03.h` vs `headers/fh-slash-04.h` |
| The route requires a final segment; the `GB` fallback is segment-conditional, not prefix-level | OBSERVED | seq 1–4; EJ/FC for the unrecognised-segment cells |
| Kernel body-mtime floor 2.596 s (3 gaps, 0 under 2.5 s); `t_sent` floor 2.333 s (1 sub-declared gap) | OBSERVED | `results.jsonl` `body_mtime_ns`, `t_sent`, `t_queued`, `t_done` |
| Mechanism (a) default-country fallback vs (b) validate-then-ignore on the routed path | INFERRED | unchanged from EJ §2 / FC §2; FH's `404` does not separate them |
| Authenticated requests behave the same way | **NOT ESTABLISHED** | no credential was sent; anonymous only (§3) |
| OPTIONS on the bare forms returns the same `404` class | **NOT ESTABLISHED** | `GET` only in this pass |

## 5. Limits, stated

- **One host, anonymous, `GET` only.** Nothing here says what `.com` or
  `carelink-support.medtronic.com` does with a bare path, whether an
  authenticated request differs, or whether `OPTIONS` on the bare forms returns
  the same `404` object. The `404` shape matches the repository's known
  empty-body absent-path class on `carelink.medtronic.com` (area EB, via
  `OPTIONS`) in status/bytes/header absence, but that is a different host and
  method and is **not** claimed as an adjudicated match.
- **Bodies not committed.** Transient scratch only, per `AGENTS.md` §7
  ("facts only, captures never"): digests, sizes and header names are the
  record.
- **The two `404`s are one result at two spellings,** not two independent
  sources (`AGENTS.md` §2.1); no strength word is used.

## 6. Successor

**FN — Does `model-mapping/<segment>` on `carelink.minimed.com` and
`carelink-support.medtronic.com` fall back to `GB` for an unrecognised literal,
or to a different per-host market default?** Derived from FC §6 and FH's
single-host bound: every `model-mapping` cell on record is from
`carelink.minimed.eu`, and FH establishes that the fallback is
segment-conditional there. Blocker: 2–4 anonymous `GET`s (`ZZ` + `GB` per
host), same accounting discipline. Closes when the in-run fallback digest is
compared with `GB` on each host (**a negative counts**). Assumptions
(INFERRED): that the fallback pattern generalises beyond `carelink.minimed.eu`.
Non-duplicate: EJ tested a non-country literal, FC a certainly-absent one, FH
the absent segment itself; no pass has probed another host.
