# Area FN — `model-mapping/ZZ` falls back to `GB` on `carelink.minimed.com`, but `carelink-support.medtronic.com` answers both segments with its entry HTML (2026-12-25)

**Date:** 2026-12-25 · **Claim:** #417 · **Requests: 4 of a 4 cap.**

**Verdict: SPLIT.** On `carelink.minimed.com`, `…/model-mapping/ZZ` returns the
in-run `GB` document byte-for-byte (**50,476 B, `8f779f425f15ca91…`,
`application/json`** — the same digest `carelink.minimed.eu` served in FC/FH),
so the segment-conditional `GB` fallback FC/FH measured on `.eu` reproduces on
`.com` (OBSERVED). On `carelink-support.medtronic.com`, **neither** cell returns
a mapping document: both `GB` and `ZZ` answer `200`, **2,828 B,
`text/html; charset=UTF-8`, `5909c4e2a9abadd9…`** — the support build's entry
document (EE seq 3) — so this host has no observable per-segment fallback at the
route: the `…/patient/…` namespace is unrouted under the SPA fallback there
(OBSERVED). **Evidence class: OBSERVED** (four live anonymous `GET`s, two
hosts, bodies digested locally, never committed) except where marked INFERRED.

**Authorisation basis:** unauthenticated `GET` research probes under the
standing claim-#417 authorisation (read-only probe of public hosts; no token,
no cookie sent).

---

## 1. The cells

Controls first per host, per claim #417: the `GB` anchor precedes `ZZ` on each
host, and each `ZZ` is judged by digest against its own host's in-run `GB`.

| seq | host | request | role | status | bytes | body sha256 | content-type |
|---:|---|---|---|---:|---:|---|---|
| 1 | `carelink.minimed.com` | `GET /patient/configuration/system/model-mapping/GB` | CONTROL in-run `GB` anchor | **200** | 50,476 | `8f779f425f15ca91700f48a33fc870a5f3704159bc9e006b41836abae14d03a7` | `application/json` |
| 2 | `carelink.minimed.com` | `GET /patient/configuration/system/model-mapping/ZZ` | SUBJECT certainly-absent literal | **200** | 50,476 | `8f779f425f15ca91700f48a33fc870a5f3704159bc9e006b41836abae14d03a7` | `application/json` |
| 3 | `carelink-support.medtronic.com` | `GET /patient/configuration/system/model-mapping/GB` | CONTROL in-run `GB` anchor | **200** | 2,828 | `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` | `text/html; charset=UTF-8` |
| 4 | `carelink-support.medtronic.com` | `GET /patient/configuration/system/model-mapping/ZZ` | SUBJECT certainly-absent literal | **200** | 2,828 | `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` | `text/html; charset=UTF-8` |

All four responses carry `curl_exit 0` and `x-cache: Miss from cloudfront`.
The two `.com` responses carry the same 13-name header set FH recorded on
`.eu` (`alt-svc`, `cache-control: no-cache`, `content-security-policy`,
`content-type`, `date`, `server: Apache/2.4.62 (Red Hat Enterprise Linux)
OpenSSL/3.5.5`, `strict-transport-security`, `via`, `x-amz-cf-id`,
`x-amz-cf-pop: LHR3-P3`, `x-cache`, `x-content-type-options`, `x-frame-options`),
with no `content-length` and no `content-encoding` header named in the ledger
(`--compressed` was used throughout, per `AGENTS.md` §7). The two support
responses carry the same 15-name header set to each other (`access-control-allow-headers: X-System-ID`,
`cache-control: no-cache, must-revalidate`, `content-encoding: gzip`,
`etag: W/"b0c-660469475f6c0"`, `last-modified: Sun, 15 Nov 2026 01:28:35 GMT`,
`vary: Accept-Encoding`, `x-amz-cf-pop: LHR61-P7`, and no
`content-security-policy` / `x-content-type-options` /
`strict-transport-security`). Per-request edge identifiers are redacted in the
kept `headers/`; full 64-hex digests are in `results.jsonl`.

Offline, in scratch only (bodies never committed): `cmp` reports the seq 1 and
seq 2 bodies identical and the seq 3 and seq 4 bodies identical (0 requests);
the seq 3/4 head is `<!doctype html>` — an HTML document, where seq 1/2 open
with the mapping JSON (`"StandaloneCGM"`).

## 2. What this separates — and what it does not

- **`.com` reproduces the `.eu` fallback (OBSERVED).** On
  `carelink.minimed.com`, `ZZ` is byte-identical to the in-run `GB` (equal
  length, equal full sha256, `cmp`-equal), and that digest is the full FC/FH
  `.eu` digest `8f779f425f15ca91…` [source:
  findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md §1;
  source: findings-log/2026-12-24-area-fh-model-mapping-bare/FINDINGS.md §1] —
  so the same 50,476 B document is served today on both patient hosts, and the
  `GB` fallback is not a `.eu`-market default. One source (this pass, one
  ledger); no strength word is used for cross-host agreement (AGENTS.md §2.1).
- **Support serves no mapping document at this route (OBSERVED).** Both
  segments return the 2,828 B `5909c4e2…` body EE recorded as
  `carelink-support.medtronic.com`'s entry document and as its unlisted-path
  fallback [source: findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md
  §1, §2]. The `GB` control on this host therefore validates the fallback
  class, not a market anchor: there is no per-host default to compare `ZZ`
  against, because the anchor itself is the SPA shell. This is the
  prefix-scoped 200/`text/html` fallback `CONTRIBUTING-research.md` §2 records
  for this host at the apex, here observed under `/patient/…`.
- **Status is not the oracle on either host (OBSERVED).** All four cells are
  `200`; the discriminators are `content-type` + digest against the in-run
  anchor and, on support, against EE's entry digest.
- **Not separated (INFERRED, carried from EJ/FC/FH).** EJ/FC's two mechanisms
  for the segment-bearing path — (a) an unrecognised key falls back to the
  default-country document, or (b) the segment is validated against known
  country codes and otherwise ignored in favour of request context — still
  both fit the `.com` cells; this pass does not distinguish them.
- **Hosts that answer at this route in the repo's record (OBSERVED, by
  ledger).** `carelink.minimed.eu` (FC: `GB`≡`ZZ`, `US` differs),
  `carelink.minimed.com` (seq 1–2 here), and `carelink-support.medtronic.com`
  (seq 3–4 here, no document). AM's 2026-11-11 `US` cells on `.com` and `.eu`
  (39,157 B, `f0efac1d…`, both hosts) are an older, smaller document generation
  [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §1] —
  recorded here only to bound what this pass did not send: no `US` or `DE` cell
  was bought today.

## 3. Accounting

**Requests: 4 of a 4 cap.** Two hosts × (`GB` anchor + `ZZ` subject), controls
first per host, exactly the itemisation in claim #417. Anonymous `GET` only —
no token, no cookie, no `POST`, no `OPTIONS`, no wordlist, no DNS.
`results.jsonl` holds **4 rows**, one per request, each with `t_queued`,
`t_sent`, `t_done` (UTC ISO-8601 with ms), status, content-type, discriminating
headers, body bytes and sha256; `wc -l results.jsonl` = 4 = the cap number
above. Bodies stayed in scratch `/tmp/bodies-FN` (digests only committed;
`--purge` deletes them).

**Delay:** `sleep 2.5` INSIDE the per-host `flock -w 180 9` at
`/tmp/carelink-hostlocks/<host>.lock` (shared across parallel lanes), so the
declared ≥2.5 s same-host spacing holds by construction. Measured, two clocks
(counting rule: consecutive same-host pairs in request order, from `run.log`;
2 gaps — one per host):

| Clock | `.com` gap (seq 1→2) | support gap (seq 3→4) | floor | gaps < 2.5 s |
|---|---:|---:|---:|---:|
| `t_sent` | 2.909 s | 2.913 s | **2.909 s** | 0 of 2 |
| kernel body `mtime` (`body_mtime_ns`) | 2.950 s | 2.799 s | **2.799 s** | 0 of 2 |

4 distinct ascending body mtimes; 0 impossible negative durations; every cell
`curl_exit 0`. Cross-host gaps are not same-host gaps and are not counted.

## 4. Evidence table

| Claim | Class | Source |
|---|---|---|
| 4 of a 4 cap, `GET` only, anonymous, two hosts, no header sent | OBSERVED | `results.jsonl` seq 1–4 (`sent_headers: (none)`); `run.log` |
| `.com` `…/model-mapping/GB` → 200, 50,476 B, `8f779f42…`, `application/json` | OBSERVED | `results.jsonl` seq 1; `headers/fn-com-gb-01.h` |
| `.com` `…/model-mapping/ZZ` → 200, 50,476 B, `8f779f42…` — byte-identical to in-run `GB` and to FC/FH `.eu` | OBSERVED | `results.jsonl` seq 2; `headers/fn-com-zz-02.h`; FC §1; FH §1 |
| support `…/model-mapping/GB` → 200, 2,828 B, `text/html; charset=UTF-8`, `5909c4e2…` | OBSERVED | `results.jsonl` seq 3; `headers/fn-sup-gb-03.h` |
| support `…/model-mapping/ZZ` → 200, 2,828 B, `text/html; charset=UTF-8`, `5909c4e2…` — identical to in-run `GB` | OBSERVED | `results.jsonl` seq 4; `headers/fn-sup-zz-04.h` |
| `5909c4e2…` (2,828 B) is EE's support entry document and unlisted fallback | OBSERVED | EE §1 (seq 3), §2 (seq 3, seq 8) |
| The `GB` fallback on `.com` is the same document `.eu` serves (full digest) | OBSERVED | seq 1–2; FC `results.jsonl` seq 1/3 full digest |
| Kernel body-mtime floor 2.799 s and `t_sent` floor 2.909 s (2 gaps each, 0 under 2.5 s) | OBSERVED | `results.jsonl` `body_mtime_ns`, `t_sent`, `t_queued`, `t_done` |
| Mechanism (a) default-country fallback vs (b) validate-then-ignore on `.com` | INFERRED | unchanged from EJ §2 / FC §2; FN's cells do not separate them |
| Any recognised segment (`US`, `DE`) today on `.com` returns a non-`GB` document | **NOT ESTABLISHED** | no such cell sent in this pass (§5) |
| Bare / trailing-slash forms on `.com` or support return `404` as on `.eu` | **NOT ESTABLISHED** | `GET` with segment only in this pass; FH is `.eu`-only |
| Authenticated requests behave the same way | **NOT ESTABLISHED** | no credential was sent; anonymous only (§3) |

## 5. Limits, stated

- **Anonymous, `GET` only, two hosts.** Nothing here says what a recognised
  segment (`US`, `DE`) returns today on `.com`, what the bare or trailing-slash
  forms return on either host, whether an authenticated request differs, or
  whether `OPTIONS` returns the same classes. AM's `US`-on-`.com` cell is from
  the 2026-11-11 generation (39,157 B); the current `.com` `US` document is
  unmeasured.
- **One `ZZ` literal, both hosts.** The certainly-absent choice is FC's, reused
  deliberately so the digests are comparable across passes; EJ's non-country
  literal (`MMT-1885`) was measured on `.eu` only.
- **Bodies not committed.** Transient scratch only, per `AGENTS.md` §7
  ("facts only, captures never"): digests, sizes and header names are the
  record. The two `cmp` identities above are offline scratch reads (0 requests).
- **One source.** This pass, one ledger, one author; `AGENTS.md` §2.1 applies —
  no strength word is used for cross-host agreement, and the `.eu` digest match
  is stated as a digest equality against FC's committed ledger, not as
  corroboration by a second observer of today's cells.

## 6. Successor

**FR — Does `carelink-trials.minimed.com/mapping` serve the `GB` document and
the `GB` fallback, or no document at all?** Derived from this pass and AM's
host list: `carelink-trials.minimed.com` is the third patient host AM probed
(2026-11-11), and no committed ledger records a `model-mapping` cell on it —
AM bought assets and controls there but no mapping document [source:
findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §Request
accounting]. FN now shows the patient family splits — `.com`/`.eu` serve the
document with a `GB` fallback, support serves only its entry shell — so the
trials host is the remaining patient deployment whose class is unknown.
Blocker: 2 anonymous `GET`s (`GB`, then `ZZ`) on
`carelink-trials.minimed.com`, ≥2.5 s same-host inside the shared per-host
lock, controls first. Closes when the trials `ZZ` digest is compared with its
in-run `GB` (a negative counts: `ZZ ≡ GB` byte-for-byte, or the entry-shell
class named with its digest). Assumptions (INFERRED): that the trials host
mounts the same `patient/configuration/system/` namespace as `.com`/`.eu`
(AM's three-host set), so the cells route at all. Non-duplicate: FC/FH/FN fix
`.eu` and `.com`; AM's trials cells are assets/controls, not mapping documents.

## Reproduction

`findings-log/2026-12-25-area-fn-model-mapping-hosts/probe.sh` — `GET` only,
cap 4 enforced in the harness, `sleep 2.5` inside the shared per-host
`flock -w 180 9`, ledger `results.jsonl`, sanitised `headers/*.h`. Bodies stay
in scratch `/tmp/bodies-FN`; `--purge` deletes them.
