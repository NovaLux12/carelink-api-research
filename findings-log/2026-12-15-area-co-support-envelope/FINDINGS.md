# Area CO — the full committed-head census: the support-host `access-control-allow-headers` split holds on 129 full clinic heads, but CSP/XCTO/HSTS are not a clean host marker and `carelinkhp` does have committed heads (2026-12-15)

**Claim:** #333 · **Date:** 2026-12-15 · **Area:** CO · **Base:** `765a7d6` · **Requests: 0 of a 0 cap**

**Evidence class:** **OBSERVED-of-committed-artifact** throughout — every value below is read from a committed file under `findings-log/` at base `765a7d6`. The live responses were OBSERVED by the authors of the passes that captured them; this pass made **no live request** and claims no new live observation. One source per capture (`AGENTS.md` §2.1); no strength word is used.

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor document served without a login · **INFERRED** = reasoned, not seen.

## Answer

**The corpus is 2,403 committed `.h` files, not the 30 heads BA/BF named — and the larger census both confirms one host split and breaks one earlier generalisation.**

- **Parsed population:** all `findings-log/**/*.h` tracked at `765a7d6` = **2,403**. Of these **2,346** parse as one HTTP response head each; **57** are not response heads (37 zero-byte files and 20 non-empty request `.sent.h` captures; §2). Every one of the 2,346 parsed heads maps to a ledger row and its HTTP status line matches the ledger status (**2,346 / 2,346**, 0 mismatches).
- **Filtered captures matter:** **58** of the 2,346 parsed heads come from eight passes whose harness writes a header **whitelist** (`KEEP`) to `headers/`, dropping `content-security-policy`, `x-content-type-options`, `strict-transport-security` and `x-amz-cf-pop` by construction. Their absence in those 58 files is a capture artefact, not a response property. The shape census below uses the **2,288 full raw heads**; the 58 filtered heads are reported separately and excluded from absence claims.
- **Host-level split that survives:** on the **129 full-capture heads** of the three BA/BF hosts (`carelink.medtronic.com` 35, `carelink.medtronic.eu` 48, `carelink-support.medtronic.com` 46), `access-control-allow-headers` is **host-constant and status/path-independent**: every support head (**46 / 46**) carries `X-System-ID`; every `.com` head (**35 / 35**) and every `.eu` head (**48 / 48**) carries `X-System-ID, Content-Type, authorization`. **0 cells break this rule.** Under the BX two-block partition rule over these 129 heads and **21** distinct header names, `access-control-allow-headers` is the **only** name whose value partition equals `{support}` vs `{.com, .eu}`; `x-amz-cf-pop` is the only name matching the three-block host partition (`LHR86-P3` 35 / `LHR3-P4` 48 / `LHR61-P7` 46). No single-status-vs-rest partition is matched by either name (§5).
- **Host-level rule that breaks:** the earlier statement that every `.com`/`.eu` head carries CSP, XCTO and HSTS is **false over the full path set**. **8 full heads — 3 on `.com`, 5 on `.eu` — omit all three** while still carrying the long ACAH and the host `x-amz-cf-pop`. All eight are `200` static `/main*.js` asset-path responses. **0 support heads break** their half (46 / 46 omit CSP/XCTO/HSTS, short ACAH, `LHR61-P7`).
- **`carelinkhp.minimed.eu` does have committed heads — 491 of them** (488 full, 3 filtered), contradicting the CO assumption "no committed head". Its full heads carry the **long** ACAH, **omit** CSP/XCTO/HSTS, and carry `x-amz-cf-pop: LHR5-P7`. That is a fourth vocabulary shape, so "no CSP/XCTO/HSTS" is **not** unique to support. `carelink-support.medtronic.eu` also carries the short support shape (31 / 31 full heads, `LHR95-P2`).
- **Not confounded by the sampled paths/statuses:** **23 paths** appear on all three BA/BF hosts (including `/hcp/patients/care-partner/search`, `/hcp/configuration/public/pow.crm.settings`, `/`, `/hcp/configuration/public/cms-config.json`), and on every matched path the ACAH split follows the host, not status or path. Still an **association**, not a mechanism; and the committed sample is uneven across host × status × path (§6).

**Short answer to the CO question:** yes, the support host differs from `.com`/`.eu` at the header-vocabulary level in the committed sample — via `access-control-allow-headers` (short vs long) and `x-amz-cf-pop` (three host values) across the statuses present (`200`, `400`, `401`, `404`, `412`), with **0** ACAH breakers on 129 full heads. But CSP/XCTO/HSTS presence is **not** a clean host fingerprint because static asset paths on `.com`/`.eu` omit them, `carelinkhp` omits them too, and 58 filtered captures cannot test them.

## 1. Accounting, census rule and digest/length assertions

**0 of a 0 cap. 0 requests. Methods used: none.** `GET` 0, `OPTIONS` 0, `POST` 0. No network call, no DNS, no token, no cookie, no patient id. No `results.jsonl` exists for this pass by design; the ≥ 2 s spacing rule is vacuous at 0 requests (0 gaps, 0 s apart).

**Counting rule.** Population = every git-tracked path matching `findings-log/**/*.h` at `765a7d6`, enumerated with `git ls-files` (2,403 files). A file is a **head** iff it contains an HTTP response status line matching `^HTTP/\S+ ([0-9]{3})`; exactly one such block per file (2,346 files; 0 files with >1 block). Header names are lower-cased; duplicate lines are retained as a value tuple.

**Digest and length assertions (fail-closed before content was read).**
- Head SHA-256 computed for all **2,346** parsed heads: **2,346 distinct** digests (0 duplicates). Ledgers do not record head digests; the head digest is computed here.
- All **2,346** parsed heads map to exactly one `results.jsonl` row (by `tag` / `host_tag` / `capture` / numeric `seq`, with the mapping checked against the ledger's recorded status and path). **2,346 / 2,346** head status lines equal the ledger status (0 mismatches after the mapping rules).
- Ledger records a 64-hex **body SHA-256** for **2,239** rows and a **body byte length** for **2,344** rows.
- A committed body file exists for **408** mapped heads (`*.b` / `*.body` / `bodies/*`). **404** match both the ledger digest and length. **4** differ, all in `2026-10-17-hcp-config-deployments` (`k028`, `k029`, `k052`, `k053`); the difference is the documented mechanical redaction of the non-placeholder `x-api-key`, whose as-received bytes/digest remain in `results.jsonl` and whose redacted files are listed in [source: findings-log/2026-10-17-hcp-config-deployments/REDACTIONS.md]. **1,860** digest-bearing rows have **no committed body file**, so their ledger digests are carried but not re-assertable against an artefact; **379** digest-bearing rows do have a committed body (375 matching + 4 redaction cases).

## 2. The census: 2,403 `.h` files, 2,346 response heads, 57 non-heads, 58 filtered captures

| Population | n |
|---|---:|
| Tracked `findings-log/**/*.h` at `765a7d6` | **2,403** |
| Parse as one HTTP response head | **2,346** |
| — full raw head captures | **2,288** |
| — filtered `KEEP`-whitelist captures (8 areas; names dropped by harness) | **58** |
| Not a response head | **57** |
| — zero-byte files | **37** |
| — non-empty request `.sent.h` captures | **20** |

**The 57 non-heads:** `2026-10-13-cors-method` 40 (16 zero-byte failed-attempt response files + 16 zero-byte `.sent.h` + 8 non-empty `.sent.h`); `2026-10-13-s3-commoncore-origin-cors` 12 non-empty `.sent.h`; `2026-10-17-sl2-outwindow-census/headers/voided` 4 zero-byte; `2026-10-14-lane-s6-public-index` 1 zero-byte (`retry-inv2-CC-MAIN-2018-39-minimed-eu.h`). None was counted as a response head.

**The 58 filtered captures:** areas `2026-12-05-at-patients-bare-options` (3), `2026-12-06-area-bs-allow-portability` (12), `2026-12-06-az-options-family` (9), `2026-12-15-area-bg-deeper-trailing-slash` (12), `2026-12-15-area-bt-depth4-absence` (4), `2026-12-15-area-bw-options-third-host` (12), `2026-12-15-area-cn-model-mapping-full` (2), `2026-12-15-area-cp-v11-base` (4). Each pass's harness writes a `KEEP` whitelist to `headers/*.h` (`with open(kept)`), explicitly retaining `content-type`, `content-length`, `content-encoding`, `allow`, `server`, `vary`, `cache-control`, `access-control-allow-*`, `location`, `date`, `etag`, `last-modified` — and **dropping** `content-security-policy`, `x-content-type-options`, `strict-transport-security`, `x-amz-cf-pop`, `via`, `x-cache`, `alt-svc`, `x-frame-options`. For example [source: findings-log/2026-12-15-area-bg-deeper-trailing-slash/probe.sh] lines 59–74 and [source: findings-log/2026-12-06-area-bs-allow-portability/probe.sh] lines 95–110. Their absence of those names is not evidence of absence in the live response.

## 3. Per-host shape table (full raw captures only; filtered captures in last column)

All values are OBSERVED-of-committed-artifact from the files under each pass's `headers/`, classified via the sibling `results.jsonl` (`host`, `path`, `http_status`). `CSP/XCTO/HSTS present` counts heads in which the name is present (any value); `ACAH` abbreviates `access-control-allow-headers`; `x-amz-cf-pop` lists the value(s) with counts.

| host | full n | statuses (n) | ACAH values (n) | CSP present | XCTO present | HSTS present | `x-amz-cf-pop` values (n) | filtered n |
|---|---:|---|---|---:|---:|---:|---|---:|
| `index.commoncrawl.org` | 701 | 200:344, 400:51, 404:64, 502:93, 504:149 | `Range` 701 | 0 | 0 | 0 | (absent) 701 | 0 |
| `carelinkhp.minimed.eu` | 488 | 200:481, 404:4, 412:3 | long 488 | 0 | 0 | 0 | `LHR5-P7` 488 | 3 |
| `carelink.minimed.eu` | 460 | 200:423, 400:3, 401:2, 404:29, 405:3 | absent 460 | 237 | 237 | 237 | `LHR50-P8` 460 | 2 |
| `carelink.minimed.com` | 118 | 200:88, 400:1, 401:2, 404:24, 405:3 | absent 118 | 114 | 114 | 114 | `LHR3-P3` 117, `DUB56-P4` 1 | 0 |
| `carelink-trials.minimed.com` | 114 | 200:84, 400:1, 401:2, 404:24, 405:3 | absent 114 | 112 | 112 | 112 | `LHR61-P6` 110, `LHR95-P1` 4 | 0 |
| `carelink.medtronic.eu` | 48 | 200:29, 400:4, 401:1, 404:11, 412:3 | long 48 | 43 | 43 | 43 | `LHR3-P4` 48 | 21 |
| `carelink-support.medtronic.com` | 46 | 200:30, 400:1, 401:1, 404:11, 412:3 | short 46 | 0 | 0 | 0 | `LHR61-P7` 46 | 15 |
| `data.commoncrawl.org` | 40 | 206:36, 404:2, 503:2 | absent 40 | 0 | 0 | 0 | `LHR82-P3` 13, `LHR3-P1` 12, `LHR86-P2` 10, `LHR82-P1` 4, `LHR5-P1` 1 | 0 |
| `clcloud.minimed.com` | 38 | 200:14, 204:1, 401:1, 403:22 | absent 38 | 15 | 0 | 15 | `LHR82-P1` 38 | 4 |
| `carelink.medtronic.com` | 35 | 200:23, 400:2, 401:1, 404:6, 412:3 | long 35 | 32 | 32 | 32 | `LHR86-P3` 35 | 13 |
| `carelink-support.medtronic.eu` | 31 | 200:31 | short 31 | 0 | 0 | 0 | `LHR95-P2` 31 | 0 |
| `clcloud-trials.minimed.com` | 30 | 200:22, 401:1, 403:7 | absent 30 | 22 | 0 | 22 | `LHR95-P2` 30 | 0 |
| `clcloud.minimed.eu` | 29 | 200:10, 204:1, 401:1, 403:17 | absent 29 | 11 | 0 | 11 | `LHR50-P3` 29 | 0 |
| `api.github.com` | 19 | 200:15, 404:4 | absent 19 | 19 | 19 | 19 | (absent) 19 | 0 |
| `commoncore.medtronic.com` | 14 | 403:14 | `*` 14 | 0 | 0 | 0 | two-value tuples (8+4+2) | 0 |
| `carelink-login.medtronic.eu` | 11 | 200:2, 204:1, 404:8 | absent 10, long auth0 1 | 0 | 11 | 11 | `LHR3-P2` 7, `LHR61-P2` 4 | 0 |
| `carelink-login-trials.minimed.com` | 10 | 200:2, 204:2, 404:6 | absent 8, two auth0 values 1+1 | 0 | 10 | 10 | `LHR3-P4` 10 | 0 |
| `carelink-login.medtronic.com` | 10 | 200:2, 204:1, 404:7 | absent 9, long auth0 1 | 0 | 10 | 10 | `LHR61-P6` 10 | 0 |
| `carelink-login.minimed.com` | 9 | 200:2, 204:2, 404:5 | absent 7, two auth0 values 1+1 | 0 | 9 | 9 | `LHR86-P1` 9 | 0 |
| `carelink-login.minimed.eu` | 9 | 200:2, 204:2, 404:5 | absent 7, two auth0 values 1+1 | 0 | 9 | 9 | `LHR82-P3` 9 | 0 |
| `commoncore-trials.medtronic.com` | 6 | 403:6 | `*` 6 | 0 | 0 | 0 | two-value tuple 6 | 0 |
| `commoncore-trials.minimed.com` | 5 | 403:5 | `*` 5 | 0 | 0 | 0 | two-value tuple 5 | 0 |
| `d4mwt26mmi.execute-api.eu-central-1.amazonaws.com` | 5 | 403:5 | absent 5 | 0 | 0 | 0 | (absent) 5 | 0 |
| `7r9xxd72kk.execute-api.us-east-1.amazonaws.com` | 3 | 403:3 | absent 3 | 0 | 0 | 0 | (absent) 3 | 0 |
| `oflhmnvbe6.execute-api.us-east-1.amazonaws.com` | 3 | 403:3 | absent 3 | 0 | 0 | 0 | (absent) 3 | 0 |
| `0ptoikank6.execute-api.eu-central-1.amazonaws.com` | 2 | 500:2 | absent 2 | 0 | 0 | 0 | (absent) 2 | 0 |
| `r5djbmetbb.execute-api.us-east-1.amazonaws.com` | 2 | 500:2 | absent 2 | 0 | 0 | 0 | (absent) 2 | 0 |
| `commoncore.medtronic.eu` | 1 | 403:1 | `*` 1 | 0 | 0 | 0 | two-value tuple 1 | 0 |
| `raw.githubusercontent.com` | 1 | 404:1 | absent 1 | 1 | 1 | 1 | (absent) 1 | 0 |

**Three BA/BF hosts, full captures only — the CO host-rule table:**

| host | full n | statuses | ACAH | CSP present | XCTO present | HSTS present | `x-amz-cf-pop` |
|---|---:|---|---|---:|---:|---:|---|
| `carelink.medtronic.com` | **35** | 200:23, 400:2, 401:1, 404:6, 412:3 | long **35/35** | 32/35 | 32/35 | 32/35 | `LHR86-P3` **35/35** |
| `carelink.medtronic.eu` | **48** | 200:29, 400:4, 401:1, 404:11, 412:3 | long **48/48** | 43/48 | 43/48 | 43/48 | `LHR3-P4` **48/48** |
| `carelink-support.medtronic.com` | **46** | 200:30, 400:1, 401:1, 404:11, 412:3 | short **46/46** | **0/46** | **0/46** | **0/46** | `LHR61-P7` **46/46** |

Sources for these 129 heads: all full head files under `findings-log/2026-10-12-area-a-clinic-portal-region/headers/`, `findings-log/2026-10-14-pool-f-timeline-caller/headers/`, `findings-log/2026-10-17-hcp-config-deployments/headers/`, `findings-log/2026-11-11-area-av-portal-device-table/headers/`, `findings-log/2026-12-05-area-ba-patients-host-portability/headers/`, `findings-log/2026-12-05-bb-trailing-slash-hosts/headers/`, `findings-log/2026-12-06-area-bc-patients-depth2/headers/`, `findings-log/2026-12-06-area-bf-field-order/headers/` (the filtered areas of §2 excluded). Representative heads: [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.h], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.h], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/sup-cps-with.h].

## 4. Cells that break the stated host rule

**A. `.com`/`.eu` CSP/XCTO/HSTS presence breaks on static asset paths (8 full heads).** All are `200`, path `/main.fb5f8cb7eb60c4d5.js` (or `main.fb5f8cb7eb60c4d5.js` without leading slash; two `.eu` heads are `/main.759cddab23085086.js`), carry the long ACAH and the host pop, and omit `content-security-policy`, `x-content-type-options` and `strict-transport-security`:

| host | head file | path | head sha256 (16) |
|---|---|---|---|
| `.com` | [source: findings-log/2026-10-12-area-a-clinic-portal-region/headers/carelink-medtronic-com-asset.h] | `/main.fb5f8cb7eb60c4d5.js` | `e8142c8872c09ab2…` |
| `.com` | [source: findings-log/2026-10-17-hcp-config-deployments/headers/b02-carelink-medtronic-com-clinic-asset.h] | `/main.fb5f8cb7eb60c4d5.js` | `e49f895ad66c616c…` |
| `.com` | [source: findings-log/2026-11-11-area-av-portal-device-table/headers/a-cmc-main.h] | `/main.fb5f8cb7eb60c4d5.js` | `0da8def953ea3d85…` |
| `.eu` | [source: findings-log/2026-10-12-area-a-clinic-portal-region/headers/carelink-medtronic-eu-asset-fb5f8cb7.h] | `/main.fb5f8cb7eb60c4d5.js` | `9f77a64766b91fcb…` |
| `.eu` | [source: findings-log/2026-10-12-area-a-clinic-portal-region/headers/carelink-medtronic-eu-asset.h] | `/main.759cddab23085086.js` | `20e8ecf85f0a9536…` |
| `.eu` | [source: findings-log/2026-10-14-pool-f-timeline-caller/headers/001-bundle-clinic.h] | `main.fb5f8cb7eb60c4d5.js` | `b494c08f8c4c767b…` |
| `.eu` | [source: findings-log/2026-10-17-hcp-config-deployments/headers/b03-carelink-medtronic-eu-clinic-asset.h] | `/main.fb5f8cb7eb60c4d5.js` | `e0d0b5d9dd45000d…` |
| `.eu` | [source: findings-log/2026-11-11-area-av-portal-device-table/headers/a-cme-main.h] | `/main.fb5f8cb7eb60c4d5.js` | `d27e817f5572b05c…` |

These are full raw curl `-D` captures (area-a and hcp-config copy raw headers; pool-f and av write raw curl headers), not filtered captures. So the earlier generalisation "every `.com`/`.eu` head carries CSP/XCTO/HSTS" is **refuted over the full committed path set**; it holds only for non-asset paths and for the BA/BF 30-head subset.

**B. `carelinkhp.minimed.eu` has committed heads (491; 488 full) and a fourth shape.** All 488 full heads carry the **long** ACAH, omit CSP/XCTO/HSTS, and carry `LHR5-P7` (statuses 200:481, 404:4, 412:3). It is the largest clinic-host population in the corpus (470 distinct paths across 9 areas) and directly contradicts the CO assumption that `carelinkhp.minimed.eu` has no committed head. Examples: [source: findings-log/2026-10-14-area-k-clinic-controlflow/headers/1.h], [source: findings-log/2026-10-15-area-f1-portal-chunks/headers/001-eu-absent.h], [source: findings-log/2026-12-05-bb-trailing-slash-hosts/headers/carelinkhp.minimed.eu__c1-pow-crm.h].

**C. No support-host breaker on the 46 full support heads.** All 46 carry short ACAH, omit CSP/XCTO/HSTS, and carry `LHR61-P7` (0 failures). The same short/no-CSP shape also appears on `carelink-support.medtronic.eu` (31/31 full heads, `LHR95-P2`), so the short shape identifies the **support deployment family** in this corpus (both support hosts), not only the `.com` support host. Conversely no-CSP alone does not: `carelinkhp` and the 8 `.com`/`.eu` asset heads omit it too.

**D. Filtered captures are not cells in the rule.** 58 heads across the eight `KEEP`-filtered areas cannot confirm or break the host rule for CSP/XCTO/HSTS/`x-amz-cf-pop`; their committed files simply never stored those names. Their ACAH value (which the whitelist retains) still matches host.

## 5. Two-block partition test (BX rule applied to host vs status)

**Rule (BX/BU style):** take the 129 full-capture heads on the three BA/BF hosts and all **21** distinct header names appearing in them. A name absent from a head counts as a distinct value `(absent)`. A name **separates a target partition** iff the partition of the 129 cells induced by its per-head value tuple is exactly the target partition: one block per target class, no block mixing classes, no class split.

**Target 1 — binary host partition `{carelink-support.medtronic.com}` vs `{carelink.medtronic.com, carelink.medtronic.eu}` (46 vs 83 cells):**
- **Matches: `access-control-allow-headers` only** (2 blocks: short 46 / long 83). **0 of the other 20 names** matches.
- `content-security-policy` gives 3 blocks (`com` variant 32, `eu` variant 43, absent 54) — the absent block mixes 8 `.com`/`.eu` asset heads with 46 support heads, so it does not equal the host partition. `x-content-type-options` and `strict-transport-security` give 2 blocks (present 75 / absent 54), not the host split. `x-amz-cf-pop` gives 3 blocks (below), not binary.

**Target 2 — three-block host partition `{.com}` / `{.eu}` / `{support}`:**
- **Matches: `x-amz-cf-pop` only** (3 blocks: `LHR86-P3` ×35, `LHR3-P4` ×48, `LHR61-P7` ×46).

**Status partitions tested on the same 129 cells** — statuses present: `200` (82), `400` (7), `401` (3), `404` (28), `412` (9). For each status value s, target = `{status == s}` vs rest:
- `200` vs rest: only `x-cache` matches.
- `401` vs rest: only `set-cookie` matches.
- `400`, `404`, `412` vs rest: **no** header name matches.
- **`access-control-allow-headers` and `x-amz-cf-pop` match no single-status-vs-rest partition.**

**Outcome:** under the BX two-block rule, **`access-control-allow-headers` identifies the support host rather than any observed status** (0 of 20 other names match the host split; ACAH matches no status split). `x-amz-cf-pop` identifies the three-host deployment split. Neither result is a claim about mechanism: `x-amz-cf-pop` is a CloudFront edge POP code and could vary with client/edge location outside this corpus; ACAH is an application/edge configuration value.

## 6. Confounding, limits and assumptions

- **Path and status are not the explanation in the committed sample.** **23 paths** occur on all three BA/BF hosts, and **34 paths** occur on support and at least one other host. On every shared path the ACAH value follows the host (support short, `.com`/`.eu` long) at the same status — e.g. `/hcp/patients/care-partner/search` `200`/`400`/`412`, `/hcp/configuration/public/pow.crm.settings` `200`, `/hcp/configuration/public/logbook.supported.entry.types` `200`/`412`. The support host's full 46 heads span 35 paths, 7 areas, and `200`/`400`/`401`/`404`/`412`; no full-capture support breaker exists.
- **Still not a balanced experiment.** The 129 heads are opportunistic captures from many passes (2026-10-12 to 2026-12-06), not a designed matrix: `.com` has 24 paths, `.eu` 35, support 35; support has **no** full `405` cell (the two `405` cells in BT are filtered captures); `.com` has no full `405`; and each head is one capture by one author (one source). The result is an association over these captures, not a mechanism or a universal deployment guarantee.
- **Filtered captures cap the negative.** 58 heads cannot test absence of four/five names; the "host rule" statement is bounded to full raw captures. The filtered areas include fresh 2026-12-15 passes (BG/BT/BW), so future raw captures could widen the population.
- **Header presence is not enforcement.** That support omits CSP/XCTO/HSTS and has a short ACAH value says nothing about browser behaviour, CORS acceptance, or edge config; no configuration or handler was read. `Allow` is not a method register (area AG).
- **`carelinkhp` correction.** CO's assumptions said no committed head exists for `carelinkhp.minimed.eu`; the corpus contains **491** (488 full). Its envelope (long ACAH, no CSP/XCTO/HSTS, `LHR5-P7`) is neither the `.com`/`.eu` shape nor the support shape. Whether it shares the clinic build's application envelope is not settled by headers alone.
- **Source rule.** Every capture is one author's artefact (`AGENTS.md` §2.1); no "independently corroborated" wording is used. The BA/BF 30-head subset is a subset of these 2,346 parsed heads; this pass neither re-runs nor contradicts BA/BF/BX beyond the two corrections named above (CSP/XCTO/HSTS presence not universal on `.com`/`.eu`; `carelinkhp` heads exist).

## 7. Evidence table

| Claim | Class | Source |
|---|---|---|
| 2,403 tracked `.h`; 2,346 parse as one HTTP response head; 57 non-heads (37 zero-byte + 20 non-empty `.sent.h`); 0 multi-block | OBSERVED-of-committed-artifact | `git ls-files findings-log '*.h'` at `765a7d6`; representative non-head dirs cited in §2 |
| 58 filtered captures in 8 areas drop the four/five names via `KEEP` whitelist | OBSERVED-of-committed-artifact | `findings-log/2026-12-15-area-bg-deeper-trailing-slash/probe.sh` lines 59–74; `findings-log/2026-12-06-area-bs-allow-portability/probe.sh` lines 95–110; other six areas in §2 |
| 2,346 heads map to ledger rows with 0 status mismatches; 2,346 distinct head sha256 | OBSERVED-of-committed-artifact | sibling `results.jsonl` per `headers/` dir; head files |
| 2,239 rows record a 64-hex body digest; 2,344 record body bytes; 408 body files present, 404 match, 4 redaction diffs, 1,860 digest rows lack a committed body | OBSERVED-of-committed-artifact | all `results.jsonl`; body files; `findings-log/2026-10-17-hcp-config-deployments/REDACTIONS.md` |
| On 129 full clinic heads: support 46/46 short ACAH, `.com` 35/35 long, `.eu` 48/48 long; 0 breakers | OBSERVED-of-committed-artifact | 129 full head files named in §3 |
| 8 full `.com`/`.eu` asset heads omit CSP/XCTO/HSTS (3 `.com`, 5 `.eu`) | OBSERVED-of-committed-artifact | 8 head files in §4 table |
| `carelinkhp.minimed.eu` has 491 heads (488 full, 3 filtered), long ACAH, no CSP/XCTO/HSTS, `LHR5-P7` | OBSERVED-of-committed-artifact | all `headers/*.h` under the 9 areas listed in §4B; e.g. [source: findings-log/2026-10-14-area-k-clinic-controlflow/headers/1.h] |
| Binary host partition matched only by `access-control-allow-headers`; 3-block host partition matched only by `x-amz-cf-pop`; no status split matched by either | OBSERVED-of-committed-artifact / partition inference | §5 computation over the 129 heads |
| Mechanism and browser behaviour unmeasured | INFERRED / not observed | no live probe, no configuration read; §6 |

## Appendix A — every area's committed `.h` census (60 dirs; counts from `git ls-files` at `765a7d6`)

| area directory | .h files | parsed heads | filtered |
|---|---:|---:|---:|
| `2026-10-12-area-a-clinic-portal-region` | 20 | 20 | 0 |
| `2026-10-12-area-d-country-sweep` | 119 | 119 | 0 |
| `2026-10-12-area-i-auth0-tenant-behaviour` | 29 | 29 | 0 |
| `2026-10-12-area-o-reports-namespace` | 24 | 24 | 0 |
| `2026-10-13-area-e-perkey-deployments` | 152 | 152 | 0 |
| `2026-10-13-area-f-dedicated-routes` | 10 | 10 | 0 |
| `2026-10-13-area-f-timeline-config` | 24 | 24 | 0 |
| `2026-10-13-area-g-device-tables` | 6 | 6 | 0 |
| `2026-10-13-area-h-report-naming` | 6 | 6 | 0 |
| `2026-10-13-area-j-advertised-endpoints` | 20 | 20 | 0 |
| `2026-10-13-area-k-patient-chunks` | 215 | 215 | 0 |
| `2026-10-13-area-l-7crawl-reissue` | 40 | 40 | 0 |
| `2026-10-13-area-l-early-crawl-reissue` | 17 | 17 | 0 |
| `2026-10-13-area-l-ipro-hcp` | 40 | 40 | 0 |
| `2026-10-13-area-m-commoncrawl-cdx` | 55 | 55 | 0 |
| `2026-10-13-area-q-appversion-axis` | 20 | 20 | 0 |
| `2026-10-13-area-v-pde-clients` | 13 | 13 | 0 |
| `2026-10-13-area-w-per-key` | 77 | 77 | 0 |
| `2026-10-13-commoncore-trials` | 6 | 6 | 0 |
| `2026-10-13-cors-method` | 48 | 8 | 0 |
| `2026-10-13-pool-f-config-host` | 6 | 6 | 0 |
| `2026-10-13-s3-commoncore-origin-cors` | 24 | 12 | 0 |
| `2026-10-14-area-f-dedicated-routes-succession` | 14 | 14 | 0 |
| `2026-10-14-area-k-clinic-controlflow` | 231 | 231 | 0 |
| `2026-10-14-area-l-ipro-early-crawl-supplement` | 12 | 12 | 0 |
| `2026-10-14-area-s2-messages-en` | 6 | 6 | 0 |
| `2026-10-14-lane-s6-public-index` | 152 | 151 | 0 |
| `2026-10-14-pool-f-timeline-caller` | 17 | 17 | 0 |
| `2026-10-14-pool-l-crawlcontrol` | 20 | 20 | 0 |
| `2026-10-14-pool-l-ipro-hcp-census` | 40 | 40 | 0 |
| `2026-10-14-pool-s7-l7crawl` | 19 | 19 | 0 |
| `2026-10-14-pool-s8-v6split` | 9 | 9 | 0 |
| `2026-10-14-s1-config-host-pointer` | 3 | 3 | 0 |
| `2026-10-15-area-f1-portal-chunks` | 252 | 252 | 0 |
| `2026-10-15-area-r2-x-suffix` | 2 | 2 | 0 |
| `2026-10-15-pool-l-ipro-census-cont` | 188 | 188 | 0 |
| `2026-10-17-area-aa-appversion-axis` | 20 | 20 | 0 |
| `2026-10-17-discover-3host-matrix` | 51 | 51 | 0 |
| `2026-10-17-hcp-config-deployments` | 58 | 58 | 0 |
| `2026-10-17-sl2-outwindow-census` | 118 | 114 | 0 |
| `2026-10-18-sl1-cluster-servedness` | 13 | 13 | 0 |
| `2026-11-10-area-ac-catchall-probe` | 14 | 14 | 0 |
| `2026-11-10-area-ad-cluster-idx-locate` | 32 | 32 | 0 |
| `2026-11-11-area-am-instinct-name-hunt` | 16 | 16 | 0 |
| `2026-11-11-area-av-portal-device-table` | 6 | 6 | 0 |
| `2026-12-05-area-ba-patients-host-portability` | 24 | 24 | 0 |
| `2026-12-05-at-patients-bare-options` | 3 | 3 | 3 |
| `2026-12-05-bb-trailing-slash-hosts` | 30 | 30 | 0 |
| `2026-12-05-be-sso-base-axis` | 14 | 14 | 0 |
| `2026-12-06-area-bc-patients-depth2` | 4 | 4 | 0 |
| `2026-12-06-area-bf-field-order` | 6 | 6 | 0 |
| `2026-12-06-area-bn-v11-literal` | 3 | 3 | 0 |
| `2026-12-06-area-bs-allow-portability` | 12 | 12 | 12 |
| `2026-12-06-az-options-family` | 9 | 9 | 9 |
| `2026-12-15-area-bg-deeper-trailing-slash` | 12 | 12 | 12 |
| `2026-12-15-area-bt-depth4-absence` | 4 | 4 | 4 |
| `2026-12-15-area-bw-options-third-host` | 12 | 12 | 12 |
| `2026-12-15-area-cn-model-mapping-full` | 2 | 2 | 2 |
| `2026-12-15-area-cp-v11-base` | 4 | 4 | 4 |
