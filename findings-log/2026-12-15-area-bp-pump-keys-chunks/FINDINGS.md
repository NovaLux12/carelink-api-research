# Area BP — do any of the 211 patient lazy chunks name the four long `PUMP` keys? (2026-12-15)

**Claim:** #320 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Cap:** 0 requests. **Used:** **0 of a 0 cap.** **Ledger:** none — no `results.jsonl` exists or is needed: no GET, no OPTIONS, no POST, no token, no cookie, no network of any kind. The repo's ≥ 2 s between requests to the same host rule is stated and vacuous: there is no request, so no same-host pair to space. Every read below is a local file already on disk, and each body's SHA-256 and byte length was asserted against the committed census row **before** any byte was counted.

## Verdict

**NEGATIVE — no patient lazy chunk names the four long `PUMP` keys, and no chunk carries a product-name literal for them.** Across all **211** digest-asserted patient chunk bodies (2 874 939 B):

- `MMT-1884XCU` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1885XCE` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1886XCE` — **0** occurrences, 0 bodies, 0 quoted-string hits.
- `MMT-1886XCF` — **0** occurrences, 0 bodies, 0 quoted-string hits.

So there is **no fourth reader** in the patient lazy-chunk corpus: the chunks add no display label beyond what area BH already enumerated in the two eager builds. Within shipped client code the only label reached **without an authenticated configuration value** is the section label `"Pump"` from `checkDeviceModel` (SOURCE-OBSERVED, area BH §4–§6); the product name `MiniMed™ 780G` is produced by `dZ`→`Mk` only if `configState.deviceModelMapping` supplies the rows (INFERRED, area BH §5 — not observed at 0 requests). This pass does not change that split; it closes the one place a display name could have lived without a token.

**A negative counts:** "no lazy chunk names these keys" is the complete answer the area's close condition allows. **Not claimed:** that no runtime map or authenticated configuration supplies a name (unobserved at 0 requests); that no chunk builds an `MMT-…` string by concatenation (a literal census cannot exclude computed strings); or anything about the 225 clinic chunks, which are present locally but were not swept here (§1).

## 1. Corpus and digest assertions

The census population is the **211** patient lazy chunks whose per-body rows are committed in `census-all.jsonl`, fetched by area AU from `carelink.minimed.eu` ([source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §4). Each row states `path`, `bytes`, `sha256`. Bodies were read as raw bytes; a body was admitted only when both `len(bytes)` and `sha256` matched its row exactly.

| Item | Count | Result |
|---|---:|---|
| Census rows in `census-all.jsonl` | 211 | — |
| Bodies found locally | **211 of 211** | **PASS** — 211/211 SHA-256 and byte length match |
| Total bytes over the 211 bodies | 2 874 939 | matches AU §4 total |
| Bodies with distinct digests | 211 | 0 duplicates |

**Mapping and the name trap.** 210 of the 211 rows resolved by the emitted-name → local-file convention (`k-<id>-<hash>-js.b`). The remaining row, `/common.206e355a4a593fbd.js` (21 157 B, `de1f782d13c4a459683a8d770d9c4a19fc33406e5bc7d7b29aacf0edab6715e3`), has no `k-common-…` file; its byte-identical body was present under an alternate local name, and was admitted only after digest and length matched. The local scratch directory held **215** files: the 211 above plus `main` (3 417 255 B, `0fb4fbd4…`), `runtime` (8 268 B, `0dfea208…`), a 196 B HTML page `80c3fe2a…` under the **`2076`** id-form name, and a 196 B copy of that page as a negative twin. The `2076` file is **not** the `common` body — it is the 196 B HTML 404, the id-versus-emitted-name defect area AU recorded (§Method). Only the 211 digest-asserted rows were counted.

**Clinic bodies (presence only).** The 225 clinic chunk bodies exist locally: 225 files matched by SHA-256 **and** byte length against the 225 rows of area K's committed `results.jsonl`, 225 of 225 ([source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl]). They were **not** swept: the BP question names the patient lazy chunks, and the clinic build loads its own runtime (area AU's stated assumption). Presence is recorded so a successor can close that half offline.

## 2. The four keys — exact-byte census

Literal search was `bytes.find` over each asserted body, case-sensitive, every occurrence enumerated with a byte offset. No body returned a hit.

| Key | hits | bodies | quoted-string hits | offsets |
|---|---:|---:|---:|---|
| `MMT-1884XCU` | **0** | 0 | 0 | none |
| `MMT-1885XCE` | **0** | 0 | 0 | none |
| `MMT-1886XCE` | **0** | 0 | 0 | none |
| `MMT-1886XCF` | **0** | 0 | 0 | none |

**Nearest content, recorded so a reader can see the class boundary.** A generic `MMT-[A-Z0-9]+` scan returns **17 distinct short-form pump codes in 3 bodies** (28 occurrences in `/6746.c6795ff7e9ff468d.js`, one `MMT-8602` in `/7187.87daa49216a1a9ef.js`, one `MMT-7333` in `/9601.8e160cf4543bee68.js`). None is a long `PUMP` key. In `/6746` at byte **47 558** the codes sit in two UI-branch arrays — `["MMT-1818A","MMT-1818B","MMT-1809","MMT-1810","MMT-1801","MMT-1800","MMT-1805"]` and `["MMT-1880","MMT-1881","MMT-1882","MMT-1883"]` — `array.includes(f)` branches for pump imagery, not a name table. The four keys' numeric stems `MMT-1884`, `MMT-1885`, `MMT-1886` are **0** each; the product-name literals `MiniMed` and `780G` are **0** each across all 211 bodies. (SOURCE-OBSERVED.)

**Substring near-misses (traps, all checked):** bare `1884` occurs **5** times in 5 bodies and every one is the webpack module id `21884` (`a(21884)`), not a pump code; `XCE` occurs **1** time and it is inside `EXCEPTION` in `/6178`; `Minimed` (mixed case) occurs **6** times and every one is logo alt text (`"Minimed Logo"`) or an asset/identifier (`asset_logo_minimed`, `regulationMinimed`), not a product table.

## 3. The `7896` false-hit class, separated by form

The area's close condition requires the `7896` class kept apart from real codes, so it was recounted under area AU's own two tokens ([source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census.py] `TOKENS`):

| Token (rule) | hits | bodies | classification |
|---|---:|---:|---|
| `7896` (bare) | **15** | 1 (`/8141.650c358996e4c19a.js`) | **all 15** inside one comma-separated zxcvbn password word list |
| `7896[0-9]` anchored `(?<![0-9])7896[0-9]` | **6** | 1 (same body) | **all 6** in pure digit runs; `sku_like` **0** |
| `7896[0-9]` unanchored `7896[0-9]` | 13 | 1 (same body) | not AU's token — recorded only to show the counting rule is why 15/6/13 differ |

The 15 bare offsets in `/8141` (828 225 B, `1a7276c50c54844798ab5438a0aa7efced265449edf1ab95318d939e3188bc0b`) are 11 877, 12 826, 14 572, 18 030, 42 199, 42 832, 47 778, 54 236, 69 781, 70 807, 93 254, 99 989, 180 686, 186 845 and 211 780; every context is a dictionary word list (`1478963`, `789654`, `7896321`, `0147896325`, …). There is **no hyphen and no `SKU-` prefix** in any of them; `SKU-` is 0 across the 211 bodies. This **agrees with** AU §4 on the same digest-asserted corpus — a re-derivation, **one source** (`AGENTS.md` §2.1), no strength word.

## 4. Controls

Controls were run over the same 211 asserted bodies before the four keys were read; the positive control had to be non-zero and the negative controls zero.

| Control | Token | Result | Meaning |
|---|---|---|---|
| Positive (known-present literal) | `AUTO_BASAL_DELIVERY` | **2 hits**, 1 body — `/6746.c6795ff7e9ff468d.js` at bytes **65 511** and **65 532**, in `d.AUTO_BASAL_DELIVERY="AUTO_BASAL_DELIVERY"` | the reader finds a real enum literal in this corpus |
| Positive (second, naming path) | `mapDeviceModelName` / `deviceModelMapping` | 4 hits / 1 hit in `/7187` | chunk `7187`'s naming method and its runtime property are present |
| Negative (one-character mutation) | `MMT-1884XCX` | **0** | a one-byte neighbour of a real key does not match |
| Negative (fabricated) | `MMT-9999XZZ` | **0** | a fabricated key returns zero |
| Substring trap | `1884`, `XCE`, `Minimed` | 5 / 1 / 6, all non-code (§2) | bare fragments do not manufacture a key hit |

The known-present literal and the fabricated key differ on the same reader, so the four zeroes are real lookup results rather than a broken matcher; the `MiniMed`/`780G` zeroes are the naming half, and a product-name literal known to exist elsewhere (the eager-build table, area BH) is not in this corpus.

## 5. Evidence classes

| Claim | Class | Source |
|---|---|---|
| All 211 patient chunk bodies available locally with matching byte length and SHA-256 | **SOURCE-OBSERVED** | this pass, against `census-all.jsonl`; area AU `FINDINGS.md` §4 |
| 0 occurrences of each of the four keys in 211 bodies | **SOURCE-OBSERVED** | this pass, byte-offset census |
| 0 `MiniMed` / 0 `780G` literals in 211 bodies | **SOURCE-OBSERVED** | this pass |
| 17 short-form `MMT-` codes in 3 bodies; `MMT-1880…1883` in one UI array, not a name table | **SOURCE-OBSERVED** | this pass, `/6746` byte 47 558 |
| `7896` class = zxcvbn dictionary words; 0 SKU-like | **SOURCE-OBSERVED** (re-derivation, one source) | this pass; area AU §4; the `zxcvbn` class is `docs/09` §5 / area AV §3 |
| 225 clinic bodies present locally and digest-matching area K's ledger | **SOURCE-OBSERVED** | this pass, against area K `results.jsonl`; not swept |
| The 211 bodies are the complete patient lazy set for this question | **INFERRED** | area AU's assumption, carried unchanged |
| No chunk reads or renders a product name for the four keys | **SOURCE-OBSERVED** for literals in these 211 bodies; **INFERRED** that no computed string or runtime config supplies one | this pass; area BH §5–§6 |
| `"Pump"` is the only label from shipped client code without authenticated config | **SOURCE-OBSERVED** in the eager builds (area BH §4) and consistent with this corpus's zero; **INFERRED** for any runtime render | area BH; this pass |

## 6. Verdict per key

| Key | chunk literal | a label from shipped chunks? | eager-build result (area BH) |
|---|---|---|---|
| `MMT-1884XCU` | 0 in 211 bodies | **no** | `"Pump"` via `checkDeviceModel`; product name via `dZ`→`Mk` only if config carries the row (INFERRED) |
| `MMT-1885XCE` | 0 in 211 bodies | **no** | same |
| `MMT-1886XCE` | 0 in 211 bodies | **no** | same |
| `MMT-1886XCF` | 0 in 211 bodies | **no** | same |

**Closes when:** the area's close condition is met on the negative branch — every chunk body with a committed digest was enumerated for the four keys by byte offset and the report is **0 quoted-pair hits / 0 readers across the whole corpus**. No reader is quoted because none exists.

## 7. Request accounting and limits

**0 of a 0 cap.** GET/OPTIONS/POST: none; no network, no token, no cookie, no authentication, no DNS, no wordlist, no chunk fetched. `results.jsonl` is absent because every step is a local read of the 211 bodies whose digests a prior committed pass already pinned; the ≥ 2 s same-host rule generates no gap from zero requests.

**Limits.** (1) The negative is corpus-scoped: the 211 patient chunks for `carelink.minimed.eu`, not the 225 clinic chunks and not another deployment or later build. (2) A literal census cannot exclude a key assembled at runtime by concatenation or read from `configState.deviceModelMapping`; absence here does not name what an authenticated profile carries. (3) The bodies are not committed (only their digests in `census-all.jsonl`), so the census is re-derivable only from the local scratch copies; no request was needed to re-read them. (4) **One source** — the vendor's patient chunks — no strength word is used. (5) No pin was added: a 0-hit assertion over remote chunks would cost network on every sweep and guards no runtime value.

## Citations

[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census-all.jsonl]
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md]
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census.py]
[source: findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md]
[source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md]
[source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl]
[source: docs/11-suggested-research-areas.md]
