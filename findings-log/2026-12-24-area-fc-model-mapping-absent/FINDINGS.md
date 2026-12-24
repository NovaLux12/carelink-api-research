# Area FC — a certainly-absent `model-mapping/ZZ` returns the `GB` document; the `.eu` host's market default is `GB` (2026-12-24)

**Date:** 2026-12-24 · **Claim:** #406 · **Requests: 3 of a 4 cap.**

**Verdict: POSITIVE — on the two unrecognised literals tested (`ZZ` here, the EJ pump
code in December), the fallback pattern holds: a certainly-absent literal returns
the host's default-country document byte-for-byte, and on `carelink.minimed.eu`
that default is `GB`.** `ZZ`, the `GB` control and EJ's pump-code cell all land
on the same document; `US` lands on a different one. On this route the status
line is never the oracle — the body's digest is.

**Authorisation basis:** unauthenticated `GET` research probes under the
standing claim-#406 authorisation (read-only probe of public hosts; no token,
no cookie sent).

**Evidence class:** **OBSERVED** (three live anonymous `GET`s, one host, bodies
digested locally and deleted, never committed). **INFERRED** only where marked.

---

## 1. The cells

| seq | request | role | status | bytes | body sha256 | content-type |
|---:|---|---|---:|---:|---|---|
| 1 | `GET /patient/configuration/system/model-mapping/ZZ` | SUBJECT certainly-absent | **200** | 50,476 | `8f779f425f15ca91…` | `application/json` |
| 2 | `GET /patient/configuration/system/model-mapping/US` | CONTROL (named country) | **200** | 49,528 | `035e9bd1c36e727b…` | `application/json` |
| 3 | `GET /patient/configuration/system/model-mapping/GB` | CONTROL (anchor) | **200** | 50,476 | `8f779f425f15ca91…` | `application/json` |

All three responses carry the same 13-name header set
(`alt-svc`, `cache-control`, `content-security-policy`, `content-type`,
`date`, `server`, `strict-transport-security`, `via`, `x-amz-cf-id`,
`x-amz-cf-pop`, `x-cache`, `x-content-type-options`, `x-frame-options`);
per-request edge identifiers are redacted in the kept `headers/`. Real
`results.jsonl` carries the full digests; only the 16-hex prefix is quoted
here, as in recent passes.

**The ZZ body and the GB body are byte-identical** (equal length, equal
sha256). The US body differs from both.

## 2. The fallback rule, and the market default

From the digests alone:

- `ZZ` → `GB` document, byte-for-byte. `ZZ` is certainly not a country code
  in this namespace, and it returned the same bytes as `GB`.
- `MMT-1885` → `GB` document, byte-for-byte (EJ, 2026-12-15
  [source: findings-log/2026-12-15-area-ej-model-mapping-shortname/FINDINGS.md]).
- `US` → a different document, on this host, in this run. So the segment is
  consulted for known keys and ignored-with-default for unknown ones.

**Rule (OBSERVED as a response pattern; the mechanism wording below is
INFERRED):** *an unrecognised segment in the country slot returns the host's
default-country document; a recognised country code returns that country's
document.* The default on `carelink.minimed.eu` is `GB`: both unrecognised
literals tested on this host (`MMT-1885`, `ZZ`) returned exactly the bytes
`GB` returns.

EJ left two readings standing — (a) unrecognised key falls back to the
default-country document, (b) the segment is honoured only for valid country
codes and otherwise ignored with the country resolved from request context.
This pass does not separate those mechanisms either, and does not need to:
what is now OBSERVED is that the fallback is **generic across unrecognised
literals** (a pump code and a certainly-absent code behave identically), not
specific to `MMT-1885`. The words "default-country fallback" describe that
pattern, not a proven server-side branch.

**Consequence, restated from EJ because it now has a second witness:** on this
route status and byte count are not an oracle. A `200` carrying a full
document proves nothing about the segment; only comparing the digest against
the known-country digests discriminates. `AGENTS.md` §8's discipline —
establish whether the status code is an oracle before trusting it — applies
here in its strongest form: there is no error line at all.

## 3. The documents moved since EJ/CN — both controls are new digests

Neither this run's `GB` nor its `US` digest matches the pinned 2026-12-15
values (`GB 7f73c467…` / 40,105 B; `US f0efac1d…` / 39,157 B):

| key | 2026-12-15 (EJ/CN) | 2026-12-24 (this pass) |
|---|---|---|
| `GB` | 40,105 B, `7f73c467…` | 50,476 B, `8f779f42…` |
| `US` | 39,157 B, `f0efac1d…` | 49,528 B, `035e9bd1…` |

Both documents grew by roughly ten kilobytes (GB +10,371 B; US +10,371 B —
**computed, OBSERVED arithmetically on the recorded sizes**). The in-run
`GB` control is therefore the only valid anchor for the `ZZ` comparison, and
it is the one used: `ZZ` equals *today's* `GB`, in the same run, minutes
apart. The cross-day digest change is recorded as a fact here; **why** the
documents changed (a vendor content update between 2026-12-15 and 2026-12-24)
is **INFERRED** — no changelog was fetched and none is claimed. One source
(this pass) for the new digests; EJ/CN supply the old ones. No strength word
is used across the two days.

Practical note for the bridge: any pinned `GB`/`US` digest from 2026-12-15 is
stale. The equality `ZZ ≡ GB` survives the move because it was measured
in-run, not against the pin.

## 4. Accounting

**Requests: 3 of a 4 cap.** Two subject/control cells (`ZZ`, `US`) plus the
in-run `GB` anchor; the fourth cell of the cap was not spent. One host
(`carelink.minimed.eu`), `GET` only, no token, no cookie, no POST, no OPTIONS,
no wordlist, no DNS. `results.jsonl` holds **3 rows**, one real newline per
row; bodies were transient scratch, digested, then deleted (`--purge`).

**Methods used: `GET` only.**

**Delay:** `sleep 2.5` inside the per-host `flock`
(`/tmp/carelink-hostlock` shared via `/tmp/carelink-hostlocks`, so parallel
lanes on the same host serialise), so the `≥ 2.5 s` same-host rule holds by
construction. Measured kernel body-mtime gaps: **2.591 s, 2.596 s** — floor
**2.591 s**, 2 gaps, **0 under 2.5 s**.

## 5. Evidence table

| Claim | Class | Source |
|---|---|---|
| 3 of a 4 cap, `GET` only, anonymous, one host, no header sent | OBSERVED | `results.jsonl` seq 1–3 (`sent_headers: (none)`) |
| `…/model-mapping/ZZ` → 200, 50,476 B, `8f779f42…`, `application/json` | OBSERVED | `results.jsonl` seq 1; `headers/fc-zz-01.h` |
| `…/model-mapping/US` → 200, 49,528 B, `035e9bd1…` — a different document from `GB`/`ZZ` | OBSERVED | `results.jsonl` seq 2; `headers/fc-us-02.h` |
| `…/model-mapping/GB` → 200, 50,476 B, `8f779f42…` — byte-identical to `ZZ` | OBSERVED | `results.jsonl` seq 3; `headers/fc-gb-03.h` |
| The `ZZ` and `GB` bodies are byte-identical (equal bytes, equal sha256) | OBSERVED | `results.jsonl` seq 1 vs 3 |
| `GB`/`US` digests differ from the EJ/CN pins (`7f73c467…`/`f0efac1d…`); both grew +10,371 B | OBSERVED (sizes/digests); growth computed | `results.jsonl` seq 2–3 vs EJ §1, CN via EJ |
| Unrecognised key → default-country document (generic across `MMT-1885` and `ZZ`), rather than the segment being ignored | OBSERVED (pattern across two literals + EJ); mechanism **INFERRED** | seq 1–3 here; EJ seq 1–2; CN's same-day US≠GB pair |
| The `.eu` host's market default is `GB` | OBSERVED | both unrecognised literals on this host return exactly `GB`'s bytes |
| The documents changed because of a vendor content update between the two days | **INFERRED** | no changelog fetched; recorded only as a digest/size change |
| Authenticated requests behave the same way | **NOT ESTABLISHED** | no credential was sent; anonymous only (§4) |

## 6. Limits, stated

- **One host.** The default is established for `carelink.minimed.eu` only,
  for anonymous requests. Nothing here says what `.com` does with an
  unrecognised key.
- **Anonymous only.** Whether an authenticated request to the same path
  differs is unobserved.
- **The mechanism is not separated.** "(a) fallback to a configured default"
  and "(b) segment validated against known codes, else ignored in favour of
  request-context country" produce identical digests for every cell sent.
  The successor below names the cell that would separate them.
- **Bodies not committed.** Transient scratch only, per `AGENTS.md` §7
  ("facts only, captures never"): digests, sizes and header names are the
  record.
- **`ZZ`'s absence is an assumption (INFERRED)** in the FC brief's sense —
  `ZZ` is not an ISO country code and no observed namespace lists it; if a
  future pass found `ZZ` honoured as a real key, this verdict would need
  re-reading. It returned `GB`'s bytes, which is the behaviour of an
  unrecognised key under either reading.

## 7. Successor

**What does `model-mapping` with no segment at all (`…/model-mapping/` or
`…/model-mapping`) return?** A bare-path cell separates "(a) configured
default" from "(b) validate-then-ignore": under (b) a missing segment has
nothing to validate and the request-context country should still yield the
default document, while a route that *requires* the segment would 404/400.
Blocker: 1–2 `GET`s on this host (bare and trailing-slash), same accounting
discipline. **Assumptions (INFERRED):** that the bare path reaches the same
route. **Non-duplicate:** EJ tested a non-country literal, FC a
certainly-absent one; neither tested the absent segment itself.

