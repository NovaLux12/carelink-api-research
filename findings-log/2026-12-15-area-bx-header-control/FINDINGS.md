# Area BX — the "no separating header" negative survives a seventh committed `400` capture, and the five varying headers are not specific to the `400` family (2026-12-15)

**Claim:** #316 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Area:** BX · **Base:** `b7fecc9` · **Successor:** `CO` (minted at the BX heading).

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor document served without a login · **INFERRED** = reasoned, not seen. Every value below is a 0-request re-read of BA's and BF's committed captures; the live responses were theirs. Each capture is one set of committed artefacts by one author; no strength word is used (`AGENTS.md` §2.1).

## Answer

**Negative at seven captures, with a new host-level observation that does not change it.** The per-head value-tuple partitions of all **15 header names** were recomputed over the seven committed `care-partner/search` `400` subject cells — BA's three (`.com`, `.eu`, `carelink-support`) and BF's four (`.com`, `.eu` × 3) — with BA's seventh cell (`sup-cps-with.h`, head sha256 `75764da5…`, body sha256 `c9481609…`) included. The order partition is two blocks: class A `{BA-eu, BF-com, BF-eu-1}` (body `0a6863f9…`) and class C `{BA-com, BA-sup, BF-eu-2, BF-eu-3}` (body `c9481609…`). **0 of 15 names separates the classes**; no name induces exactly those two blocks.

- The seventh cell is **class C** like BA-com, and its head is a **different header vocabulary** from the other six: **13 header lines / 12 distinct names**, missing `content-security-policy`, `x-content-type-options` and `strict-transport-security`, with `access-control-allow-headers: X-System-ID` where the six carry `X-System-ID, Content-Type, authorization`, and `x-amz-cf-pop: LHR61-P7`. All **8 of 8** support-host heads in BA's capture show that same shape. This is a host/deployment envelope difference, not an order-correlated one: the support cell is class C while the six-cell ACAH block contains both classes.
- The **five inherited varying names** — `date`, `via`, `x-amz-cf-id`, `content-security-policy`, `x-amz-cf-pop` — are **not specific to the `400` family**: all five are present in both of BF's non-`400` control heads, `com-c1-pow.h` (`200`) and `com-c2-absent.h` (`404`). `date`, `via` and `x-amz-cf-id` vary per request in the controls too; the CSP and `x-amz-cf-pop` values in the controls are the `.com` / `LHR86-P3` values already present in `400` heads. The five are shared edge-envelope names, not a `400` discriminator.

## Accounting

**0 of a 0 cap. 0 requests. Methods used: none.** `GET` 0, `OPTIONS` 0, `POST` 0. No network call of any kind — no DNS, no vendor host, no token, no cookie, no patient id. All input is the committed `headers/` files named below, read from disk. **The ≥ 2 s same-host spacing rule is vacuous at 0 requests: 0 gaps, 0 s apart** — no floor to measure, no breach to claim. No `results.jsonl` exists for this pass by design; adding an empty ledger would assert a population the pass does not have.

## 1. Digest assertions first — fail-closed before content was read

Every head and body digest below was computed and asserted **before** any file was parsed, under BU's rule: a mismatch exits and prints no census. All matched. The six BA/BF subject body digests and the four BF subject head digests are BU's asserted values; the seventh subject head digest and the two control-head digests are recorded here for the first time. BA's log records only the support body digest, not its head digest [source: findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md §3].

| cell | head file | head sha256 | body sha256 |
|---|---|---|---|
| BA-com | `2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.h` | `610ccfc4001ecd00805c3b32da66f4b8f06c8243b1b2a6376b25a01e420849ae` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| BA-eu | `2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.h` | `9fe0198f54bf949518330fe13dcddcc61d38f3e3f413f960f6477cf6b3c9b4c7` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BA-sup (seventh) | `2026-12-05-area-ba-patients-host-portability/headers/sup-cps-with.h` | `75764da54b38d655ca5a2b0feb6ce62121bbef60dad7e3c504dcf7247fdf2b08` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| BF-com | `2026-12-06-area-bf-field-order/headers/com-cps-with.h` | `2bc549249cb5d5e7084e3b955f85768a06b42b5aac6534d2c0f7c7b46839ad99` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BF-eu-1 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-1.h` | `23faaeb644f2c09d44b501637b2c18506a20e8e58fb3e5db74fa7496cdb4e875` | `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8` |
| BF-eu-2 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-2.h` | `60c13e0981b8a1269c047e024ac4e2160a5a4b5b165f53ea7f4a63e4aac61919` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| BF-eu-3 | `2026-12-06-area-bf-field-order/headers/eu-cps-with-3.h` | `cdaf513b20d9cd707e3ae418267c097a83ad936c4f98b6104e771a32381f0b46` | `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83` |
| CTRL-200 | `2026-12-06-area-bf-field-order/headers/com-c1-pow.h` | `9198133b70db1d940d7cff19f2fb43825320475a6ec007657c60e9b83d7e75e9` | `370e3bba0d28c540b1c347b5492fa3e8b0d4c176d53aa4fe0f4b11e65ac8cb44` |
| CTRL-404 | `2026-12-06-area-bf-field-order/headers/com-c2-absent.h` | `629ae9c0b11e4ee20d576692344f55751bd333e3126564786208ba30665442b2` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |

**Paired controls.** Positive: the two asserted body digests are the two order classes — `0a6863f9…` → `arg0,arg2` in 3 cells (BA-eu, BF-com, BF-eu-1) and `c9481609…` → `arg2,arg0` in 4 cells (BA-com, BA-sup, BF-eu-2, BF-eu-3), so the parser separates the classes rather than reading one twice. Negative: the fabricated header name `zz-bx-absent-3161` (0 `git grep` hits at `b7fecc9`) is queried through the same lookup and returns **0 heads carrying it and 0 values**; absence reads as absence, not as a constant value or a failed lookup.

## 2. Bodies → the two order classes over seven cells

All seven bodies are `400`, 237 B, `application/json`, 11 lines, two `validationErrors` entries, `"message": "must not be null"` and `"params": null` on both; only the entry order moves. "arg0/arg2" name the parameter position within `searchCarePartners.`. The seventh body is BA's support capture, line 3 `arg2`, line 7 `arg0` [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-cps-with.b] lines 3, 7; [source: findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl] line 19.

| cell | asserted body digest (16) | line 3 | line 7 | class |
|---|---|---|---|---|
| BA-com | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |
| BA-eu | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BA-sup | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |
| BF-com | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BF-eu-1 | `0a6863f954e81eca…` | `searchCarePartners.arg0` | `searchCarePartners.arg2` | A |
| BF-eu-2 | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |
| BF-eu-3 | `c9481609f74aa447…` | `searchCarePartners.arg2` | `searchCarePartners.arg0` | C |

Class A = `{BA-eu, BF-com, BF-eu-1}`; class C = `{BA-com, BA-sup, BF-eu-2, BF-eu-3}`. This is BU's partition plus the seventh cell in class C; the host-to-class mapping is still not stable (BF's finding).

## 3. Header enumeration over the seven subject heads

The six non-support heads each carry **16 header lines resolving to 15 distinct names**; the seventh (BA-sup) carries **13 header lines resolving to 12 distinct names** — it lacks `content-security-policy`, `x-content-type-options` and `strict-transport-security`. The seven heads together still contain only **15 distinct names** (the support head introduces none), so **8 names vary across the seven**: the five inherited from BF plus `access-control-allow-headers`, `x-content-type-options` and `strict-transport-security`, the last three varying only because BA-sup lacks them. `cache-control` still occurs twice in every head including BA-sup, as one name with a fixed two-line tuple.

| name | blocks over 7 | classification |
|---|---:|---|
| `content-type` | 1 | non-separating |
| `content-length` | 1 | non-separating |
| `date` | 7 | non-separating (one value per cell) |
| `access-control-allow-headers` | 2 | non-separating (blocks mix classes) |
| `server` | 1 | non-separating |
| `cache-control` | 1 | non-separating |
| `x-cache` | 1 | non-separating |
| `via` | 7 | non-separating (one value per cell) |
| `x-amz-cf-pop` | 3 | non-separating |
| `alt-svc` | 1 | non-separating |
| `x-amz-cf-id` | 7 | non-separating (one value per cell) |
| `x-frame-options` | 1 | non-separating |
| `content-security-policy` | 3 | non-separating |
| `x-content-type-options` | 2 | non-separating |
| `strict-transport-security` | 2 | non-separating |

Per-head values of the names whose blocks are not a singleton cell:

| name | value | cells carrying it | classes present |
|---|---|---|---|
| `x-amz-cf-pop` | `LHR86-P3` | BA-com, BF-com | C and A |
| `x-amz-cf-pop` | `LHR3-P4` | BA-eu, BF-eu-1, BF-eu-2, BF-eu-3 | A and C |
| `x-amz-cf-pop` | `LHR61-P7` | BA-sup | C only |
| `content-security-policy` | `.com` variant (`clcloud.medtronic.com`, `commoncore.medtronic.com`, no `api-eu.mixpanel.com`) | BA-com, BF-com | C and A |
| `content-security-policy` | `.eu` variant (`clcloud.medtronic.eu`, `commoncore.medtronic.eu`, `api-eu.mixpanel.com`) | BA-eu, BF-eu-1, BF-eu-2, BF-eu-3 | A and C |
| `content-security-policy` | absent | BA-sup | C only |
| `access-control-allow-headers` | `X-System-ID, Content-Type, authorization` | BA-com, BA-eu, BF-com, BF-eu-1, BF-eu-2, BF-eu-3 | C and A |
| `access-control-allow-headers` | `X-System-ID` | BA-sup | C only |
| `x-content-type-options` | `nosniff` / absent | six / BA-sup | C and A / C only |
| `strict-transport-security` | `max-age=31536000; includeSubDomains` / absent | six / BA-sup | C and A / C only |

The seven constant names are `content-type` (`application/json`), `content-length` (`237`), `server` (`Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5`), `cache-control` (the fixed two-line pair), `x-cache` (`Error from cloudfront`), `alt-svc` (`h3=":443"; ma=86400`) and `x-frame-options` (`SAMEORIGIN`).

The seventh capture's support-host shape is not a one-cell accident: all **8 of 8** support heads BA committed (`sup-*.h`) carry `access-control-allow-headers: X-System-ID`, omit `content-security-policy`, `x-content-type-options` and `strict-transport-security`, and carry `x-amz-cf-pop: LHR61-P7` (OBSERVED in [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-cps-with.h], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-c1-pow.h], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-c2-absent.h]). Across all **30 committed heads** in the two logs (BA's 24 plus BF's 6), the shape is split cleanly by host: every `.com` head has the long ACAH value, CSP `.com` variant, XCTO and HSTS, with `x-amz-cf-pop: LHR86-P3`; every `.eu` head has the long ACAH value, CSP `.eu` variant, XCTO and HSTS, with `LHR3-P4`; every support head has the short ACAH value, no CSP/XCTO/HSTS, with `LHR61-P7` (OBSERVED, all 30 head files under BA's and BF's `headers/`). So `x-amz-cf-pop` and `content-security-policy` are host-level constants in this corpus, not order-correlated values.

## 4. Partition test — seven cells, absence counted as a value

**Rule (counting rule for this pass):** a header name separates iff the partition of the seven cells by its per-head value tuple equals the partition by order class — exactly two blocks, `{BA-eu, BF-com, BF-eu-1}` and `{BA-com, BA-sup, BF-eu-2, BF-eu-3}`. A name absent from a head is counted as a distinct value (empty tuple), so every cell lies in exactly one block; without that, the seventh cell would be unassigned rather than non-matching. A one-block name cannot distinguish; a seven-block name over-splits; a two-block or three-block name whose blocks mix classes does not match.

**Result: 0 of 15 separating.** The two-block names are `access-control-allow-headers` (`{six non-support}` vs `{BA-sup}`), `x-content-type-options` and `strict-transport-security` (same split); in each, the six-cell block contains both class A and class C. The three-block names are `x-amz-cf-pop` and `content-security-policy`; in each, the support block is class C only and the other blocks mix classes. `date`, `via` and `x-amz-cf-id` give seven blocks, one cell each. None equals the two order blocks.

The result is unchanged from BU's six-cell census: adding the seventh cell changes three names from constant to varying (through support-host absence/shortening) and changes `x-amz-cf-pop` from two blocks to three, but no name approaches the order partition.

## 5. The two non-`400` control heads — are the five varying names `400`-specific?

The five inherited varying names all occur in both control heads (BF's committed `200` and `404`) [source: findings-log/2026-12-06-area-bf-field-order/headers/com-c1-pow.h], [source: findings-log/2026-12-06-area-bf-field-order/headers/com-c2-absent.h]:

| name | CTRL-200 (`com-c1-pow.h`) | CTRL-404 (`com-c2-absent.h`) |
|---|---|---|
| `date` | `Sun, 06 Dec 2026 00:20:03 GMT` | `Sun, 06 Dec 2026 00:20:06 GMT` |
| `via` | `1.1 b7a88f97…cloudfront.net (CloudFront)` | `1.1 fd50884b…cloudfront.net (CloudFront)` |
| `x-amz-cf-id` | `jz7pzCW1…` | `-ngCS4l73…` |
| `content-security-policy` | `.com` variant | `.com` variant |
| `x-amz-cf-pop` | `LHR86-P3` | `LHR86-P3` |

So **none of the five is specific to the `400` response family** (OBSERVED, two control heads): the three per-request names vary in the controls exactly as they do across the `400` heads, and the two two-valued names carry values already seen in `400` heads. What differs by status is not among the five: the `200` head has `content-type: application/octet-stream`, `content-length: 97`, `x-cache: Miss from cloudfront` and two `cache-control` lines; the `404` has no `content-type`, `content-length: 0`, `x-cache: Error from cloudfront` and one `cache-control` line; the `400` heads have `application/json`, `237`, `x-cache: Error from cloudfront` and two `cache-control` lines (OBSERVED in the named files).

**Bound:** both controls are on `carelink.medtronic.com` only. The family-specificity test is therefore established for `.com`; no non-`400` `.eu` or support control head is committed in these logs, and none is claimed.

## Limits and assumptions (INFERRED unless marked OBSERVED)

- **Bound of the negative.** "No header separates the classes" is a statement about these seven committed heads (and, for the control comparison, these two committed control heads). An uncommitted response property, a header not retained in the captures, or an eighth capture could separate them; nothing here excludes that. The close condition is met as a negative at n = 7.
- **Comparability.** BA's and BF's cells are treated as one population (BA's support capture was sent in the same run as BA's `.com`/`.eu`; BF's four came the next day). That the two runs are comparable is assumed, not observed; BF recorded a 1 h 52 m 46 s interval from BA's `.eu` cell to its first `.eu` re-issue.
- **Association is not mechanism.** Even a separating header would show association, not cause; no handler, configuration or deployment state was read. Non-deterministic serialisation remains INFERRED and is neither established nor removed.
- **Host-vocabulary reading.** That the support-host header shape is a deployment-envelope property follows from it appearing on all 8 support heads and no other host's head; the mechanism (edge/proxy configuration) is not read. Because the shape is constant across support cells and the single support subject is class C, it cannot be the order flip in these cells; it is not claimed to be.
- **Header presence is not meaning.** `access-control-allow-headers` being shorter on the support host is a value difference; what the header governs is not established here. `Allow` is not a method register (area AG), and this pass makes no method claim.
- **Seventh-cell provenance.** BA's log names the support `400` cell and its body digest (§3 row 19) but does not publish its head digest; `75764da5…` is computed here and is the value to cite for this head at `b7fecc9`.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| Seven subject bodies, two order classes (3 A / 4 C), BA-sup is class C | OBSERVED (0-request re-read of asserted files) | `findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-cps-with.b:3,7`; `findings-log/2026-12-06-area-bf-field-order/results.jsonl:3-6`; `findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl:3,11,19` |
| The seventh capture is BA's support `400`, 237 B, body `c9481609…` | OBSERVED | `findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md §3`; `findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl:19` |
| 15 header names across seven heads; six heads 16 lines/15 names, BA-sup 13 lines/12 names; eight names vary over the seven | OBSERVED (0-request re-read) | the nine head files in §1; `findings-log/2026-12-06-area-bu-header-census/census.txt` §3 for the six-cell baseline |
| All 8 support heads lack CSP/XCTO/HSTS, carry `access-control-allow-headers: X-System-ID` and `x-amz-cf-pop: LHR61-P7` | OBSERVED | `findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-*.h` |
| Across all 30 committed BA/BF heads the ACAH/CSP/XCTO/HSTS/`x-amz-cf-pop` shape is host-constant (`.com` / `.eu` / support) | OBSERVED | all 30 `.h` files under `findings-log/2026-12-05-area-ba-patients-host-portability/headers/` and `findings-log/2026-12-06-area-bf-field-order/headers/` |
| All fifteen names non-separating over seven cells under the partition rule | INFERRED from asserted bytes | §4 above; counts recomputed from the named heads |
| The five varying names occur in both non-`400` control heads; none is `400`-specific on `.com` | OBSERVED | `findings-log/2026-12-06-area-bf-field-order/headers/com-c1-pow.h`; `findings-log/2026-12-06-area-bf-field-order/headers/com-c2-absent.h` |
| Negative bounded to seven captures; mechanism unestablished | INFERRED | §"Limits and assumptions" |

**Priorities:** this closes `BX` into the dated Closed table of `docs/11`, with successor `CO` minted at the BX heading. No `regression/hurl/` pin: the census reads committed artefacts, and a pin would not observe a header-order association.
