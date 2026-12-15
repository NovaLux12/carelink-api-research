# Area CR — does the 225-chunk clinic lazy corpus name the four long `PUMP` keys, or carry a fourth reader? (2026-12-15)

**Claim:** #332 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Cap:** 0 requests. **Used:** **0 of a 0 cap.** **Ledger:** none — no `results.jsonl` exists or is needed: no GET, no OPTIONS, no POST, no token, no cookie, no network of any kind. The repo's ≥ 2 s between requests to the same host rule is stated and vacuous: there is no request, so no same-host pair to space. Every read below is a local file already on disk. The untracked cache path holding the bodies is deliberately not written into this file; only digests and byte lengths are recorded.

## Verdict

**NEGATIVE on the literal keys — no clinic lazy chunk names any of the four long `PUMP` keys.** Across all **225** digest-asserted clinic chunk bodies (4 374 660 B):

- `MMT-1884XCU` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1885XCE` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1886XCE` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1886XCF` — **0** occurrences, 0 bodies, 0 quoted-string hits.

**But the clinic lazy corpus is not a copy of the patient corpus.** It contains **4 `MiniMed` and 6 `780G` occurrences** (2 bodies each; UI copy and a device display-name table — §4), **3 `MMT-` tokens** (only one pump code, the short form `MMT-1886` in a static fixture object — §4), and a **clinic-side reader `mapDeviceModelName`** in `/9448.1ea5c77dff62bced.js` that looks a model code up in a runtime `deviceModelConfig` object and returns its `shortName` (§7). The patient property `deviceModelMapping` is **0** in all 225 clinic bodies; the clinic uses `deviceModelConfig` instead (30 occurrences, 2 bodies). So the clinic chunks carry a fourth reader of *device-model labels*, but **no literal table** for the four keys — its rows are runtime state, not shipped bytes.

**Not claimed:** that no clinic runtime configuration supplies a `shortName` for the four keys (unobserved at 0 requests); that no chunk builds an `MMT-…` string by concatenation; or anything about the clinic eager build (area BH enumerated that; its `checkDeviceModel` returns `"Pump"` for the four keys).

## 1. Corpus and digest assertions

The population is the **225** clinic lazy chunks whose per-body rows are committed in [source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl] (area K, `carelinkhp.minimed.eu`, 225 of a 225 cap). Each row states `seq`, `emitted`, `size`, `sha256`. Bodies were read as raw bytes in the locally cached copies named `body-<seq>.js`; a body was admitted only when **both** `len(bytes)` and `sha256` matched its row exactly, **before** any byte was searched.

| Item | Count | Result |
|---|---:|---|
| Rows in K's `results.jsonl` | 225 | — |
| Bodies found locally | **225 of 225** | **PASS** — 225/225 SHA-256 and byte length match; **0 mismatches** |
| Total bytes over the 225 bodies | 4 374 660 | matches area K's size range (78 B–492 635 B) and BO §1 |
| Bodies with distinct digests | 225 | 0 duplicates |
| Bodies admitted to the census | **225** | all of them |

Every count below is over these 225 admitted bodies only. No body was excluded, and none was read that failed its digest.

## 2. The four keys — exact-byte census

Literal search was `bytes.find` / `re.finditer` over each asserted body, case-sensitive, every occurrence enumerated with a byte offset; a quoted pair is `"<token>"` or `'<token>'` immediately around the hit.

| Key | hits | bodies | quoted-string hits | case-insensitive | offsets |
|---|---:|---:|---:|---:|---|
| `MMT-1884XCU` | **0** | 0 | 0 | 0 | none |
| `MMT-1885XCE` | **0** | 0 | 0 | 0 | none |
| `MMT-1886XCE` | **0** | 0 | 0 | 0 | none |
| `MMT-1886XCF` | **0** | 0 | 0 | 0 | none |

There is **no reader quoting any of the four keys** in the clinic corpus: no literal appears at all, so no code can be quoted around a hit.

**Stem scan (near-misses, recorded so the class boundary is visible).**

| Token | hits | bodies | what it is |
|---|---:|---:|---|
| `MMT-1884` | 0 | 0 | — |
| `MMT-1885` | 0 | 0 | — |
| `MMT-1886` | **1** | 1 | short form `MMT-1886`, quoted, inside a static fixture (§4) |
| `1884` (bare) | **9** | 8 | all 9 are webpack module id `21884` (`g(21884)`, `{21884:(p,m,e)=>…}`), not a pump code |
| `XCE` | **1** | 1 | inside `EXCEPTION` in `/9642.99172310236cc3ad.js` byte 37 819 |
| `XCF` | 0 | 0 | — |
| `XCU` | 0 | 0 | — |

`Minimed` (mixed case) is **44** hits in 4 bodies: 41 in `isMinimedGo*` identifiers, 2 in the logo alt text `"Minimed Logo"`, 1 in `regulationMinimed` — none is a pump code table.

## 3. The `7896` false-hit class, separated

The area requires the `7896` class kept apart from real codes (area AU's `TOKENS` rule, [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census.py]):

| Token (rule) | hits | bodies | classification |
|---|---:|---:|---|
| `7896` (bare) | **0** | 0 | — |
| `7896[0-9]` anchored `(?<![0-9])7896[0-9]` | **0** | 0 | — |
| `7896[0-9]` unanchored `7896[0-9]` | **0** | 0 | — |
| `SKU-` | **0** | 0 | — |

The clinic corpus carries **no `7896` string at all**, so the `7896` false-hit class is absent from the clinic plane (the patient corpus's 15 bare hits were zxcvbn words in `/8141`, area BP §3). No SKU-like token exists here to separate.

## 4. `MiniMed` / `780G` and the `MMT-` tokens — what the clinic corpus does contain

Unlike the patient corpus (BP: 0 `MiniMed`, 0 `780G`), the clinic lazy chunks carry both:

| Token | hits | bodies | offsets and context |
|---|---:|---:|---|
| `MiniMed` | **4** | 2 | `/186.fb93c12aabd48467.js` (75 212 B, `b1c937f9…`) bytes **51 474, 51 488, 51 507** — the U.S. UI string `"Time in tight range is only available for MiniMed Flex, MiniMed Flex 2 and MiniMed 780G. Time in tight range is "…"; `/298.5d9a9220016d5fa4.js` (492 635 B, `abeb4d1e…`) byte **22 393** — the display-name table entry `{normalized:"minimed go",display:"MiniMed\u2122 Go"}` |
| `780G` | **6** | 2 | `/186` byte **51 515** — same `"MiniMed Flex 2 and MiniMed 780G"` UI string (the only product-name literal); `/2503.9475bb0f80c14743.js` (92 650 B, `1c8c4469…`) bytes **77 330, 77 911, 78 246, 79 543, 80 248** — all five are the identifier `is780GSelected` (`this.is780GSelected=a.deviceFamily===d.Ey.device_780`) |
| `MMT-XXXX` | 1 | 1 | `/259.465abef10506aa4a.js` byte **32 116** — placeholder default `o=>o||"MMT-XXXX"` |
| `MMT-1886` | **1** | 1 | `/7883.20995b8eb50a701d.js` (20 451 B, `adc58b2b…`) byte **13 247** — quoted, inside a static payload `{sN:["NG1734497H"],dM:"MMT-1886",dTS:"2019-06-15T17:33:45.000Z",uTS:"2019-06-22T19:00:00.123Z",agg14:{…},aggs30:{…}}` (short form, no suffix; a reference/report fixture, not a name table) |
| `MMT-8602` | 1 | 1 | `/9448.1ea5c77dff62bced.js` byte **113 696** — fallback in `isOlidAppTargetDevice(t){…return n.length>0?n.some(r=>this.isSameDeviceModel(t,r)):this.isSameDeviceModel(t,"MMT-8602")}` |

The `MiniMed`/`780G` hits are **not keyed by any `MMT-` code**: the display-name table in `/298` is keyed by normalised *name* strings (`"simplera system"`, `"guardian 4 sensor"`, `"instinct sensor"`, `"minimed go"`), and the `/186` string is UI copy. The `/298` table maps names to names, not model codes to product names.

## 5. Clinic device-model reader — `deviceModelConfig`, not `deviceModelMapping`

The area's second question: does the clinic corpus carry a reader the patient corpus lacks, and does it differ on `deviceModelMapping`?

| Token | hits | bodies | where |
|---|---:|---:|---|
| `deviceModelMapping` (case-sensitive and `-i`) | **0** | 0 | **absent** from all 225 clinic bodies (patient `/7187` had 1 hit, BP §4) |
| `deviceModelConfig` | **30** | 2 | `/391.6eb37181e753a853.js` (4 hits), `/9448.1ea5c77dff62bced.js` (26 hits) |
| `mapDeviceModelName` | **4** | 1 | `/9448` bytes 111 444, 114 408, 117 345, 117 578 (patient equivalent was 4 hits in `/7187`) |
| `deviceModelAlias` | 10 | 1 | `/9448` |
| `deviceFamily` | 32 | 1 | `/2503` |
| `device_780` / `device_880` | 6 / 1 | 1 / 1 | `/2503` (`d.Ey.device_780`, `d.Ey.device_880`) |
| `shortName` | 1 | 1 | `/9448` byte 117 781 |
| `checkDeviceModel` | 0 | 0 | absent from the lazy chunks (it is in the eager build, area BH) |

**The clinic reader, quoted (OBSERVED-of-local-artifact).** `/9448.1ea5c77dff62bced.js` at byte **117 578**:

```js
mapDeviceModelName(t){var n;for(const a of Object.values(this.deviceModelConfig))if(a.hasOwnProperty(t)){const r=a[t];return(null==(n=null==r?void 0:r.features)?void 0:n.dataCalendar)||(null==r?void 0:r.shortName)||t}return t}
```

It iterates the values of `this.deviceModelConfig`, checks `a.hasOwnProperty(t)` for the model code `t`, and returns `features.dataCalendar || shortName || t`. `deviceModelConfig` is **not a literal table in the chunks**: in `/391` at byte 165 325 it is an `ngOnChanges`/store stream (`e.deviceModelConfig.previousValue!==…currentValue`), and in `/9448` it is an input property (`deviceModelConfig:"deviceModelConfig"` at byte 118 831). Its category keys are read dynamically (`OLID_SENSOR`, `InsulinDelivery`, `OLID_APP`), and `isOlidAppTargetDevice` falls back to the literal `"MMT-8602"`. So the clinic lazy corpus contains a **lookup function** keyed by model code whose **table is runtime configuration**, and **no literal map from a long `MMT-…` key to a product name**. Whether that runtime object carries the four keys is an authenticated-configuration question, unobserved at 0 requests.

This is a **difference from the patient corpus** on the property name (`deviceModelConfig` in clinic vs `deviceModelMapping` in patient) and on the name literals present (`MiniMed`/`780G` present in clinic, absent in patient), but **not** on the four keys: both planes are 0 for all four.

## 6. Controls

Controls were run over the same 225 asserted bodies before the four keys were read; the positive control had to be non-zero and the negative controls zero.

| Control | Token | Result | Meaning |
|---|---|---|---|
| Positive (structural literal, known present) | `webpackChunkpow` | **450 hits**, **225/225 bodies** | the matcher sees the webpack wrapper in every admitted body |
| Positive (real enum literal, clinic-specific) | `device_780` | **6 hits**, 1 body (`/2503`) | a real clinic device-family enum literal is found |
| Positive (matches BO's clinic count) | `sg` | **70 hits**, 9 bodies | agrees with BO §3's clinic `sg` count 70 |
| Positive (reader name) | `mapDeviceModelName` | **4 hits**, 1 body (`/9448`) | the clinic naming method is present |
| Negative (one-character mutation) | `MMT-1884XCX` | **0** | a one-byte neighbour of a real key does not match |
| Negative (fabricated) | `MMT-9999XZZ` | **0** | a fabricated key returns zero |
| Substring traps | `1884`, `XCE`, `Minimed` | 9 / 1 / 44, all non-code (§2, §4) | bare fragments do not manufacture a key hit |

**Controls that did not qualify and why.** `AUTO_BASAL_DELIVERY` (BP's patient positive, 2 hits) is **0** in the clinic corpus, so it is not a clinic positive. `lastSG` and `sgs` are **0** case-sensitive in the clinic corpus (the `sg` 70 hits are the substring that BO counted); case-insensitive `sgs` returns 6 hits, all substring artefacts (`isGstTraceAvailable`, `sGs`). `checkDeviceModel` and `deviceModelMapping` are 0 in the lazy chunks. The controls that were used (`webpackChunkpow`, `device_780`, `sg`, `mapDeviceModelName`) are non-zero on the same reader that returned four zeroes, and the two negative controls are zero.

## 7. Evidence classes

| Claim | Class | Source |
|---|---|---|
| All 225 clinic chunk bodies available locally with matching byte length and SHA-256; 0 mismatches; 4 374 660 B; 225 distinct digests | **OBSERVED-of-local-artifact** | this pass, against area K `results.jsonl`; BO §1 |
| 0 occurrences of each of the four long `PUMP` keys across 225 bodies | **OBSERVED-of-local-artifact** | this pass, byte-offset census |
| `MiniMed` 4 hits in 2 bodies; `780G` 6 hits in 2 bodies (one product-name literal, five `is780GSelected`) | **OBSERVED-of-local-artifact** | this pass, offsets in §4 |
| `MMT-1886` short form in a static fixture `/7883` byte 13 247; `MMT-XXXX` placeholder; `MMT-8602` fallback | **OBSERVED-of-local-artifact** | this pass |
| `7896` 0 bare / 0 anchored / 0 unanchored; `SKU-` 0 | **OBSERVED-of-local-artifact** | this pass, AU `TOKENS` rule |
| Clinic has `deviceModelConfig` (30 hits, 2 bodies) and `mapDeviceModelName` (4 hits, 1 body); `deviceModelMapping` 0 | **OBSERVED-of-local-artifact** | this pass; `/9448` byte 117 578 |
| `mapDeviceModelName` returns `features.dataCalendar \|\| shortName \|\| t` from a runtime object, not a literal table | **OBSERVED-of-local-artifact** for the function; **INFERRED** that the table is populated only at runtime | this pass; `/391` byte 165 325, `/9448` byte 118 831 |
| No clinic lazy chunk carries a literal name table for the four keys | **OBSERVED-of-local-artifact** for literals; **INFERRED** that no computed string or config supplies one | this pass; area BH §5–§6 |
| The 225 bodies are the complete clinic lazy set | **INFERRED** | area K's assumption, carried unchanged |

## 8. Verdict per key

| Key | clinic chunk literal | clinic lazy reader of the key | eager-build result (area BH) |
|---|---|---|---|
| `MMT-1884XCU` | 0 in 225 bodies | none (no literal) | `"Pump"` via `checkDeviceModel`; product name only through runtime config (INFERRED) |
| `MMT-1885XCE` | 0 in 225 bodies | none | same |
| `MMT-1886XCE` | 0 in 225 bodies | none | same |
| `MMT-1886XCF` | 0 in 225 bodies | none | same |

**Closes when:** the area's close condition is met on the negative branch — all 225 clinic chunk bodies asserted against their committed digests and enumerated for the four keys by byte offset, with controls, and the report is **0 quoted-pair hits / 0 readers across the clinic corpus**. No reader is quoted for the four keys because no literal exists; the clinic's only model-code→name reader is quoted in §5 and is fed by runtime `deviceModelConfig`.

## 9. Request accounting and limits

**0 of a 0 cap.** GET/OPTIONS/POST: none; no network, no token, no cookie, no authentication, no DNS, no wordlist, no chunk fetched. `results.jsonl` is absent because every step is a local read of the 225 bodies whose digests area K already pinned; the ≥ 2 s same-host rule generates no gap from zero requests.

**Limits.** (1) The negative is corpus-scoped: the 225 clinic lazy chunks as emitted by `f.u` on `carelinkhp.minimed.eu` at area K's 2026-10-13 capture, not another deployment or later build. (2) A literal census cannot exclude a key assembled at runtime or read from `deviceModelConfig`/`deviceModelMapping`; absence here does not name what an authenticated profile carries. (3) The bodies are not committed (only their digests in area K's `results.jsonl`), so the census is re-derivable only from the local untracked copies; no request was needed to re-read them. (4) **One source** — the vendor's clinic chunks — no strength word is used. (5) No pin was added: a 0-hit assertion over remote chunks would cost network on every sweep and guards no runtime value.

## Citations

[source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl]
[source: findings-log/2026-10-13-area-k-clinic-denominator/FINDINGS.md]
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census.py]
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md]
[source: findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md]
[source: findings-log/2026-12-15-area-bp-pump-keys-chunks/FINDINGS.md]
[source: findings-log/2026-12-15-area-bo-lastalarm-members/FINDINGS.md]
[source: docs/11-suggested-research-areas.md]
