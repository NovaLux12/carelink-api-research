# Area BU — offline head census: no response header partitions the two `400` field orders in six committed captures

**Claim:** [NovaLux12/carelink-api-research#279](https://github.com/NovaLux12/carelink-api-research/issues/279) ·
**Date:** 2026-12-06 · **Area:** BU · **Branch:** `research/bu-header-census` ·
**Base:** `02cfbc7`. **Successor minted here:** `BX`.

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor document served without a login · **INFERRED** = reasoned, not seen. The live responses are BA's and BF's; this pass only re-reads their committed artefacts, so every census value below is a 0-request re-read of OBSERVED captures, and every association drawn from them is INFERRED.

## Answer

**Negative, bounded to six captures.** Every one of the **15 distinct response-header names** in the six committed subject heads is **non-separating** for BF's two order classes: none induces the same two-block partition as the body digest. The five names that vary across cells — `date`, `via`, `x-amz-cf-id`, `content-security-policy`, `x-amz-cf-pop` — are the corrected five-header census inherited from BF; both `x-amz-cf-pop` values and both CSP variants occur **inside both order classes**, so the inherited "no separating header is established" reading survives and the census says plainly that **no client-visible header in these six captures predicts the flip**. No mechanism is claimed; non-deterministic serialisation remains INFERRED and unestablished.

## Accounting

**0 of a 0 cap. 0 requests. Methods: GET 0, OPTIONS 0, POST 0.** No network call of any kind — no DNS, no vendor host, no token, no cookie, no patient id, no `POST`, no `OPTIONS`, no `GET`. All input is two passes' committed `headers/` files, read from disk. The **≥2 s** same-host spacing rule is not applicable at 0 requests: **0 gaps, 0 s apart**, no floor to measure and no breach to claim. No `results.jsonl` exists for this pass by design; adding an empty ledger would assert a population the census does not have.

The repository's PR gate re-runs its pinned 05-public-config suite as a separate CI-mandated process under the pool's serial gate lock; that is not a request made by this census and is not billed to this cap.

## 1. Digest assertions first — fail-closed before any content was read

`census.py` phase 1 hashed all twelve files and compared each against the hard-coded digest below **before** phase 2 read a single line. A mismatch, a non-string or a non-64-character digest exits 4 with no census output. All twelve matched; the assertion line is the first line of `census.txt`.

| cell | head file | head sha256 | body sha256 |
|---|---|---|---|
| BA-com | `2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.h` | `610ccfc4001ecd00805c3b32da66f4b8f06c8243b1b2a6376b25a01e420849ae` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| BA-eu | `2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.h` | `9fe0198f54bf949518330fe13dcddcc61d38f3e3f413f960f6477cf6b3c9b4c7` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BF-com | `2026-12-06-area-bf-field-order/headers/com-cps-with.h` | `2bc549249cb5d5e7084e3b955f85768a06b42b5aac6534d2c0f7c7b46839ad99` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BF-eu-1 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-1.h` | `23faaeb644f2c09d44b501637b2c18506a20e8e58fb3e5db74fa7496cdb4e875` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BF-eu-2 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-2.h` | `60c13e0981b8a1269c047e024ac4e2160a5a4b5b165f53ea7f4a63e4aac61919` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| BF-eu-3 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-3.h` | `cdaf513b20d9cd707e3ae418267c097a83ad936c4f98b6104e771a32381f0b46` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |

**Harness defect, disclosed rather than smoothed over.** The first run exited 4 **before** the census was accepted, on a wrong line-count expectation in the body check (10 expected; the files have 11 `splitlines()` because the final `}` has no trailing newline). That is a defect in this pass's checker, not a digest mismatch and not a capture change; the expectation was corrected to 11 and the run reproduced from scratch. No digest, field order or verdict changed. The fail-closed behaviour is the same behaviour that would have stopped a moved capture.

**Controls.** Positive: the two asserted body digests are the two order classes — `0a6863f9…` → `arg0,arg2` in 3 cells, `c9481609…` → `arg2,arg0` in 3 cells — so the parser demonstrably separates the classes rather than reading one class twice. Negative: the fabricated header name `zz-bu-absent-3141` is queried through the same lookup and returns **0 heads carrying it and 0 values**; absence reads as absence, not as a constant value or a failed lookup.

## 2. Bodies → two order classes (0-request re-read)

All six bodies are `400`, 237 B, 11 lines, two `validationErrors` entries, `"message": "must not be null"` and `"params": null` on both. The full field names carry the prefix; "arg0/arg2" below is the parameter position within `searchCarePartners.`.

| cell | asserted body digest (16) | line 3 | line 7 | class |
|---|---|---|---|---|
| BA-com | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |
| BA-eu | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BF-com | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BF-eu-1 | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BF-eu-2 | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |
| BF-eu-3 | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |

Class A = {BA-eu, BF-com, BF-eu-1}; class C = {BA-com, BF-eu-2, BF-eu-3}. The host-to-class mapping is not stable, which is BF's finding, not this pass's claim [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §1, §3].

## 3. Full header enumeration of the six heads

Each head has **16 header lines** under one `HTTP/2 400` status line, resolving to **15 distinct names**. `cache-control` occurs twice in every head (`no-cache, must-revalidate` and `no-cache`); it is one name with a fixed per-head value tuple, not a varying name across cells. Under that counting rule **5 names vary**: exactly the five in BF's corrected census — `date` (6 values), `via` (6), `x-amz-cf-id` (6), `content-security-policy` (2), `x-amz-cf-pop` (2). The other **10 names are constant**: `content-type` (`application/json`), `content-length` (`237`), `access-control-allow-headers` (`X-System-ID, Content-Type, authorization`), `server` (`Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5`), `cache-control` (the fixed two-line pair), `x-cache` (`Error from cloudfront`), `alt-svc` (`h3=":443"; ma=86400`), `x-frame-options` (`SAMEORIGIN`), `x-content-type-options` (`nosniff`), `strict-transport-security` (`max-age=31536000; includeSubDomains`).

The two two-valued names:

| name | value | cells carrying it | order classes present |
|---|---|---|---|
| `x-amz-cf-pop` | `LHR86-P3` | BA-com, BF-com | C (BA-com) and A (BF-com) |
| `x-amz-cf-pop` | `LHR3-P4` | BA-eu, BF-eu-1, BF-eu-2, BF-eu-3 | A (BA-eu, BF-eu-1) and C (BF-eu-2, BF-eu-3) |
| `content-security-policy` | `.com` variant (`clcloud.medtronic.com`, `commoncore.medtronic.com`, no `api-eu.mixpanel.com`) | BA-com, BF-com | C and A |
| `content-security-policy` | `.eu` variant (`clcloud.medtronic.eu`, `commoncore.medtronic.eu`, `api-eu.mixpanel.com`) | BA-eu, BF-eu-1, BF-eu-2, BF-eu-3 | A and C |

The six `date`, six `via` and six `x-amz-cf-id` values are enumerated per cell in `census.txt` §"Full per-cell values"; each is unique to one cell, so none forms the two-block class partition. The `date` values do split BA (2026-12-05) from BF (2026-12-06), but that split crosses both order classes, so it is a pass-date axis, not an order axis.

## 4. Partition test — every name, classified

**Rule (counting rule for this census):** a header name separates iff the partition of the six cells by its per-head value tuple equals the partition by order class — exactly two blocks, `{BA-eu, BF-com, BF-eu-1}` and `{BA-com, BF-eu-2, BF-eu-3}`. A one-block (constant) name cannot distinguish; a six-block name over-splits; a two-block name whose blocks mix classes does not match. This rule is implemented in `census.py` and its output is `census.txt`.

| header name | blocks | classification |
|---|---:|---|
| `content-type` | 1 | non-separating |
| `content-length` | 1 | non-separating |
| `date` | 6 | non-separating |
| `access-control-allow-headers` | 1 | non-separating |
| `server` | 1 | non-separating |
| `cache-control` | 1 | non-separating |
| `x-cache` | 1 | non-separating |
| `via` | 6 | non-separating |
| `x-amz-cf-pop` | 2 | non-separating (blocks mix classes) |
| `alt-svc` | 1 | non-separating |
| `x-amz-cf-id` | 6 | non-separating |
| `x-frame-options` | 1 | non-separating |
| `content-security-policy` | 2 | non-separating (blocks mix classes) |
| `x-content-type-options` | 1 | non-separating |
| `strict-transport-security` | 1 | non-separating |

**Result: 0 of 15 separating.** `census.txt` ends with that count and the fabricated-name negative control.

## Inherited premise, kept rather than replaced

BF's dated Correction established that the earlier "differ by `date`, `via` and `x-amz-cf-id` only" premise was false: **five** header names vary, both `x-amz-cf-pop` values and both CSP variants occur inside the same order class, and the "no separating header established" conclusion survives with a bounded scope [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §Correction (2026-12-06)]. This pass takes that five-header census as inherited and does not supersede it: it enumerates the ten constant names as well, names the fixed two-line `cache-control` shape, and applies an explicit partition rule. No strength word is used: one lane, one set of committed artefacts, one author.

## INFERRED — stated, not promoted

- **Bound of the negative.** "No header separates the classes" is a statement about these six committed heads. An uncommitted response property, a header not retained in these captures, or a seventh capture could separate them; nothing measured here excludes that. The area's close condition is met as a negative at n = 6, not universally.
- **Mechanism.** Non-deterministic serialisation remains a candidate from BF; this census neither establishes nor removes it. A flip between two deployed instances inside the 2.731 s BF interval is not excluded by six heads.
- **Comparability.** BA's and BF's cells are treated as one population; the interval from BA's `.eu` cell to BF's first `.eu` re-issue is **1 h 52 m 46 s** [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §5], and that they are comparable is assumed rather than observed.
- **Header-to-order causation.** Even a separating header would show association, not cause; no handler, configuration or deployment state was read.

## Not established

No live request; no support-host, `carelinkhp` or `clcloud.*` cell; no BF control head (`200`/`404`) in the census; no `POST`, no `OPTIONS`, no token, no cookie, no patient id; no client behaviour. Not a disclosure — every quoted value is a public error-response header already committed by BA and BF.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| Six body digests and the two field orders (3 cells each) | OBSERVED (0-request re-read of asserted files) | `findings-log/2026-12-06-area-bu-header-census/census.py`, `census.txt` §1–§2; bodies under BA/BF `headers/` |
| Fifteen header names, 16 lines per head, five varying, ten constant | OBSERVED (0-request re-read) | `findings-log/2026-12-06-area-bu-header-census/census.txt` §3 |
| Both `x-amz-cf-pop` values and both CSP variants in both classes | OBSERVED (inherited premise, not re-derived live) | `findings-log/2026-12-06-area-bf-field-order/FINDINGS.md` §Correction (2026-12-06); `census.txt` §3 |
| All fifteen names non-separating under the partition rule | INFERRED from asserted bytes | `findings-log/2026-12-06-area-bu-header-census/census.py` phase 4; `census.txt` §4 |
| Negative bounded to six captures; serialisation mechanism unestablished | INFERRED | this file §"INFERRED"; `findings-log/2026-12-06-area-bf-field-order/FINDINGS.md` §5 |

**Priorities:** this closes `BU` into the dated Closed table of `docs/11`, with successor `BX` minted at the BU heading. No `regression/hurl/` pin: the census reads committed artefacts, and a pin would not observe a header-order association.
