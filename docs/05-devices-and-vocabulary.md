# Devices and vocabulary

> **Navigation** — the map: [`00-summary-the-map.md`](00-summary-the-map.md) · ← prev: [`04-configuration.md`](04-configuration.md) · → next: [`06-patient-api-surface.md`](06-patient-api-surface.md)

Dated 2026-10-10. Sources: `findings-log/probe-2026-10-08/recov/PATIENT-APP-VOCABULARY.md`,
`PUBLIC-CONFIG-FINDINGS.md`, `AUTH-TENANT-FINDINGS.md`, `recon/HCP-CONFIG-SCHEMA.md`,
`recon/JS-API-SURFACE.md`, `CHUNK-CORPUS-FINDINGS.md`.

Legend — **OBSERVED** = seen in a live response · **PUBLISHED** = vendor document served
without a login · **INFERRED** = reasoned, not seen.

> **Consumer note.** How much of this page is *load-bearing* for a client depends
> entirely on its matcher, so read the matcher's shape before assuming.
> [NovaLux12/carelink-bridge](https://github.com/NovaLux12/carelink-bridge) matches
> on `isBleDevice()` in `src/carelink/client.ts`, and it is deliberately
> narrow: a `BLE`/`SIMPLERA` family **prefix**, plus exactly **one** published
> family token (`CC880`, the family the vendor's own config maps to "MiniMed™
> Flex"), plus a loose `FLEX` substring fallback, plus model prefix. The other
> published families — CC840, EAGLE, GST, NMX7, NMX8, GM, INSTINCT — are
> **deliberately not matched**, because routing a non-BLE device down the BLE
> endpoint is its own silent failure.
>
> So most of the 16-family vocabulary on this page carries no routing consequence
> for that client, and a wrong token here is *not* automatically a bridge bug.
> The consequential inputs are `CC880`, the `BLE`/`SIMPLERA` prefixes, and the
> model-prefix list.
>
> **Note on that consumer's own docs.** Its `docs/vendor-api/README.md`
> described matching on model prefix "rather than family token" — stale, since
> the `CC880` family-token match in `src/carelink/client.ts` postdates it. Read
> the code, not prose: `BLE_FAMILY_TOKENS` is the authority on what is matched.

> **Provenance rule.** `recov/PATIENT-APP-VOCABULARY.md` is the **only patient-app-side**
> artefact in this project. `JS-API-SURFACE.md` and `CHUNK-CORPUS-FINDINGS.md` are
> clinic-side. Do not cite them for patient-path questions; cite them for the clinic
> portal's model tables only [source:
> findings-log/probe-2026-10-08/recov/PATIENT-APP-VOCABULARY.md].

## The published vocabulary — 16 families

`personal.device.family.to.model.mapping` in `/patient/v2/configuration/public` —
**PUBLISHED** in vendor config, the endpoint itself **OBSERVED** live:

```
GM  BLE700  BLE720  BLE740  BLE770  BLE780  GST  SIMPLERA
SIMPLERACC  SIMPLERACCOLID  NMX7  CC840  CC880  NMX8  INSTINCT  EAGLE
```

| family | models (verbatim rows) |
|---|---|
| `BLE780` | MMT-1884/1885/1886 + XCU/XCE/XCF/XCY clinical variants |
| `CC880` | MMT-8062, 8063, 8082, 8083, 8084, 8085, 8162XCF, 8172XCF, 8163XCF, 8173XCF, 8173XCC |
| `CC840` | MMT-8021, 8022, 8023 |
| `NMX7` / `NMX8` | MMT-1906-1909 / MMT-8162, 8163 |
| `EAGLE` | MMT-9015, 9017, 9115, 9117 |
| `SIMPLERACC` | MMT-8600, 8601, MMT5100, MMT-5100JC1/2/4, MMT-5101W1/2/4, MMT-5100JD4, MMT-5101P/M |
| `SIMPLERACCOLID` | MMT-8602 |
| `INSTINCT` | SKU-78893/78953/78954/78955/78956/78957/78958/78959/78960/78963/78964/78965/78968-01 (plus unprefixed duplicates) |

> **⚠ Corrected 2026-11-10 (area AI) — the `INSTINCT` row is an enumeration, not a span; the range
> notation above overstated it.** The row holds **13** `SKU-NNNNN-01` codes, listed verbatim above
> (30 values in total: the 13 SKU-prefixed + the same 13 bare + 4 placeholders). Of the **76**
> integers between `78893` and `78968`, **13** are codes and **63** are skipped — `78894`–`78952`,
> `78961`, `78962`, `78966`, `78967`. So `SKU-78893-01 … SKU-78968-01`, which this page carried,
> reads as contiguous and is not. Measured on all three patient deployments
> (`.com`, `.eu`, `-trials`), 12 of a 16 cap, GET only: the family map is one digest
> (`ae70bde0…`, 3470 B) on all three, reproduces area E's recorded value in full, and its row is
> **byte-identical** to the row area H first committed
> [source: findings-log/2026-11-10-area-ai-instinct-sku-tail/FINDINGS.md;
> `family-map-verbatim.txt`].
>
> **What the four tail codes `78963`/`78964`/`78965`/`78968` map to: the family `INSTINCT` and no
> product name.** Neither patient document carries a display name for *any* `SKU-` string — the
> family map maps family → code list, the report-naming list is a bare string list — so the
> `Instinct™ Sensor` / `Instinct™ Go` split the portal device table draws **stops at `78960`** and
> **no source held here extends it**. `78961`, `78962`, `78966` and `78967` appear in **neither**
> patient document. **A name for the four present tail codes would be a guess** and none is offered.
>
> **This reverses the direction area G's row implied.** Area G read the portal builds against this
> page and recorded the 9 portal SKUs against a *wider* recorded range, which suggests the patient
> side is larger-or-equal — and it is **larger**: the patient row has 13, the portal table 9, and the
> four in the difference are exactly the tail codes. The portal table is the incomplete side again,
> the same shape as `MMT-8600`/`MMT-8601` below. Separately, `MMT-5420` — the portal's
> `"Instinct™ Sensor"` — is in **no** family row and **is** in the report list (index 102), so the
> naming table is not derived from the family map in either direction
> [source: findings-log/2026-11-10-area-ai-instinct-sku-tail/FINDINGS.md].
>
> **⚠ Corrected 2026-11-11 (area AM) — the sentence above that says "no source held here extends
> it" was true of the corpora area AI had, and is false against the vendor's live surface. All four
> tail codes carry a name, and it is `Instinct Sensor`.**
>
> The name lives behind a key-addressable route this repository had only ever *inventoried as a call
> site*, never sent. The patient bundle carries it at byte **3374392**:
>
> ```js
> getDeviceModelMapping(V){return this.http.get(`patient/configuration/system/model-mapping/${V}`)}
> ```
>
> — called at byte 2165828 with the country store's code. **OBSERVED, 16 of a 16 cap, GET only**:
> `…/model-mapping/US` → 200, 39 157 B `f0efac1d…` on `.com` **and** `.eu`; `…/GB` and `…/DE` →
> 200, 40 105 B `7f73c467…`. In every one, `SKU-78963-01`, `SKU-78964-01`, `SKU-78965-01` and
> `SKU-78968-01` — **and** their bare `7896x-01` forms — carry `"name": "Instinct Sensor"`,
> `"family": "INSTINCT"`
> [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md; `tail-names.tsv`;
> `coverage-13.tsv`].
>
> **✓ Segment required (OBSERVED 2026-12-24, area FH, anonymous
> `carelink.minimed.eu`):** both `…/model-mapping` and `…/model-mapping/` return
> **404, 0 B, no `content-type`, `content-length: 0`**, while `…/model-mapping/GB`
> and `…/model-mapping/ZZ` return the byte-identical **50,476 B** `8f779f42…`
> document. The `.eu` `GB` fallback observed by EJ and FC is therefore
> segment-conditional rather than a prefix-level default; on segment-bearing
> cells status is not an oracle, and only the body digest against the in-run
> `GB` anchor discriminates [source:
> findings-log/2026-12-24-area-fh-model-mapping-bare/FINDINGS.md].
>
> **What that does and does not restore.** It gives the four a **display name**, not the
> `Instinct™ Sensor` / `Instinct™ Go` split: in this document **`name` is constant
> (`Instinct Sensor`) for all 13 family-map codes in both markets**, and the two products are
> separated only in `features.patientListPremium` / `patientDashboard` — `Instinct` in the US copy,
> `Instinct Go` in the EU copy, `Instinct Go` being **0 occurrences in the US body**. `MMT-5420`
> keeps `Instinct™ Sensor` (with the trademark) in both. So the portal table's split is **not
> reproduced** here, and **which physical SKU is `Instinct™ Go` remains unrecovered** — this page
> states a name, and does not claim a product identity. `78961`, `78962`, `78966` and `78967` are
> absent from this document too, which is now a **third** vendor source skipping them.
> [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md].
>
> **✓ Re-observed 2026-11-11 (area AV) — the statement above now carries a date, not a correction.**
> All five portal builds were re-fetched on their content-hashed names from their own hosts and
> **every digest reproduced its pinned value exactly** (clinic `2a7fa8e7…` / 3 397 615 B on
> `carelinkhp` and `carelink.medtronic.{com,eu}`; support `a054555a…` / 3 410 666 B on
> `carelink-support.medtronic.{eu,com}`), so the table read here is **still the 2026-10-13 artefact**
> and **still stops at `78960`**: the four tail codes have 0 hits in all five bodies in all three
> code forms. The `Instinct™ Sensor` / `Instinct™ Go` split is unchanged (6 Sensor, 3 Go — `78954`,
> `78956`, `78958`). **The 2026-11-03 config drift did not carry the JS bundle with it.** A
> zero-request reading of the consumer adds the mechanism: module `1287` looks a code up whole,
> then by its **first 8 characters**, in `SENSOR` then `StandaloneCGM` and **never `PUMP`** — which
> is why so many suffixed `MMT-` variants are nameable at all, and why the four absent `SKU-` rows
> are the only thing standing between the tail codes and a name
> [source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md §2, §4, §6].
>
> **✓ Traced 2026-12-05 (area BI, claim #263) — the value reaching that resolver is WHOLE, not
> truncated.** The digests above were asserted again before any byte was read (clinic
> `2a7fa8e7…` / 3 397 615 B; support `a054555a…` / 3 410 666 B). In both builds module `1287`
> sits at byte 53 447 and its two `slice(0,8)` fallbacks at bytes 55 805 and 55 902; its only
> caller is module `92582`'s selector, where `(0,w.AI)` is passed
> `(Qe?.sensorModel ?? "").split(",")` — byte 3 296 604 → 3 296 556 (clinic) and 3 098 528 →
> 3 098 480 (support). No truncation is applied before the call: `sensorModel.split(",")` feeds
> `P`'s `I`, `deviceModel.split(",")` its `V` membership list, and the table itself is
> `configState.deviceModelMapping` (byte 3 290 926 / 3 092 850). The 8-character cut is therefore
> a *fallback inside* the resolver, reached only after a whole-key miss; simulating `P` against
> the re-derived table gives `SKU-78954-01` → `Instinct™ Go` (whole) but `SKU-7896` → *null*
> (truncated), so a truncated SKU would lose the split to a null rather than rename it. A second
> whole-key path exists in the same builds: the class `mapDeviceModelName` at byte 3 127 967 /
> 2 929 810 does a `hasOwnProperty` lookup on the wire `deviceModel` with no `slice` at all.
> **The hazard is retired as a negative, but no rendered string is claimed** — no authenticated
> render exists here and no committed capture shows `sensorModel`'s value. ⚠ The claim's
> "13-character `SKU-`" premise is off by one: the committed literal `SKU-7895x-01` is **12
> bytes** (`SKU-` + 5 digits + `-01`); 12 > 8 either way, so the verdict is unchanged
> [source: findings-log/2026-12-05-bi-sku-truncation/FINDINGS.md §1–§6].
> **⚠ Correction / extension (2026-12-05, area BH; 0 requests).** The "never `PUMP`" sentence
> above is true of the **export `AI` only**, not of the bundle. Both digest-asserted builds
> also export `dZ`, which flattens `Object.entries(I.PUMP)` (plus `StandaloneCGM` and
> `InsulinDelivery`, **not** `SENSOR`), and `Mk`, a plain `H[U]` lookup on that flattened map;
> they are called at bytes **3 295 937 → 3 295 975** (clinic A) and **3 097 861 → 3 097 899**
> (support B). A second reader of the **static** table needs no config at all:
> `checkDeviceModel` iterates every section (`for(const s in table) if(table[s][code]) return
> 83562.B[s]`), and `83562.B.PUMP === "Pump"`; its definition is at byte **2 961 343 / 3 357 058**
> and its call inside `generateReport` at **2 958 750 / 3 354 465**. All four long keys are in
> `PUMP` once per body (A bytes 3 001 658 / 3 001 819 / 3 001 980 / 3 002 062; B bytes
> 2 803 501 / 2 803 662 / 2 803 823 / 2 803 905), so each is **reachable in both builds**:
> `AI` returns **null** (OBSERVED), `checkDeviceModel` returns the label **`Pump`** (OBSERVED),
> and `dZ`→`Mk` yields **`MiniMed™ 780G`** if the runtime `deviceModelMapping` carries those
> rows (INFERRED — it is populated from an authenticated profile, which was not read).
> Controls: `MMT-5100JC1` resolves through `AI` to `Synergy Sensor` via the 8-char prefix,
> while the fabricated `MMT-9999XZZ` returns null/`--` on both readers — so the verdicts are
> lookups, not a broken instrument. **No lazy chunk was read and none is claimed.**
> [source: findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md §1–§7]

A second key of the same document corroborates the marketing name:

```json
"system.settings.transfer.feature.config": { "device.mapping": { "BLE780": "780G", "CC880": "MiniMed™ Flex" } }
```

**So `CC880` *is* the Minimed Flex family** — six model prefixes, MMT-8062/8063/8082-8085,
all appearing under `CC880`. Note it contains **no** `BLE` and **no** `FLEX` token, which
is exactly why a matcher that greps for those two strings misses the device entirely
[source: findings-log/probe-2026-10-08/PUBLIC-CONFIG-FINDINGS.md].

> **⚠ Correction — preserved.** An earlier note read `MMT-8600`/`MMT-8601` as *missing
> from Medtronic's tables*. They are not: the JS-bundle agent found them absent from the
> **portal bundle's** device table, and they are present here under `SIMPLERACC`. Two
> different tables, both partial. Nobody should conclude the portal table is
> authoritative [source: findings-log/probe-2026-10-08/PUBLIC-CONFIG-FINDINGS.md].

### The patient reports route reaches the second `mapDeviceModelName` (area BJ, 2026-12-05)

**SOURCE-OBSERVED (static, 0 of a 0 cap — no `GET`, no `OPTIONS`).** The richer naming function area AU found in lazy chunk `7187` is not orphaned. The eager patient bundle at the recomputed `0fb4fbd4…` digest carries
`{path:bi.S.REPORTS,loadChildren:()=>Promise.all([i.e(2076),i.e(7187)]).then(i.bind(i,47187)).then(D=>D.ReportsModule),…}` at byte **2 161 615**: selector `reports` (byte 1 532 305) → chunk id `7187` (byte 2 161 674) / module id `47187` (byte 2 161 691) → `loadChildren` → `ReportsModule` (byte 2 161 716). The route lives in a shared child array that is mounted under a parent in **both** branches of `Jc=pn.c.csrEnabled?wg:…` (byte 2 174 095), so the edge is **not gated on `csrEnabled`**; the `Gd` resolver (byte 2 165 734) supplies `deviceModelMapping` on the *parent* in both tables (bytes 2 166 205 / 2 174 149), not on this route. The `shortName` fallback can render where the eager copy returns `null`: the committed mapping table has four deployment/country rows for `MMT-5420` whose `shortName` is `Instinct™ Sensor` with `dataCalendar` absent, so the chunk's chain returns that label while the eager caller keeps the raw alias. **INFERRED:** that a report segment's `deviceModel` is ever `MMT-5420` — this pass observed no live segment. [source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §4–7]

## Why family matching is unreliable

The patient portal's main bundle is served at the **domain root** of
`carelink.minimed.eu` (3.4 MB) and is a *different* bundle from the clinician portal's
`main.fb5f8cb7eb60c4d5.js`. Its matcher module `45559` is:

```js
{ BLE: "BLE", BLE_X: "BLE_X", SIMPLERA: "SIMPLERA", SIMPLERA_X: "SIMPLERA_X", GUARDIAN: "GUARDIAN" }
```

declared as **five** members and consumed as `deviceFamily.startsWith(…)` — but **only three
are passed to it** (`BLE`, `SIMPLERA`, `GUARDIAN`). `BLE_X` and `SIMPLERA_X` are
**declared and never read**: the prefix test already covers them, so deleting both
members would change no branch for any input [source:
findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3, §4]. `CC880` is not among
the matched prefixes, and nor is anything containing `FLEX` [source:
findings-log/probe-2026-10-08/recov/PATIENT-APP-VOCABULARY.md].

> **⚠ Corrected 2026-10-15 (issue #132), scoped.** This sentence previously read
> *"consumed as `deviceFamily.startsWith(…)` — five tokens"*, which counted declared
> members as consumed tokens. The **five declared / three consumed** split is now
> stated. Measured in the digest-pinned eager main bundle only; "0 reads" is **not**
> claimed for the patient lazy corpus. The 2026-10-08 source line it rests on is
> unchanged.

Two readings, and no source can currently separate them:

| reading | claim |
|---|---|
| (a) | CC880 is the Flex family, and **Medtronic's own patient app is out of date** — it would also fail to detect a Flex. Possible; odd for a device already shipping |
| (b) | There is **a further family value nobody has found**, one that *does* start with one of those three prefixes, and the Flex reports that. The published `CC880 → "MiniMed™ Flex"` would then be a *display* name, not a wire family |

Reading (b) is the one that keeps the wire-shape question open: the published config tells
us Medtronic's internal label for the Flex, not what the patient API emits. The
three-prefix `startsWith` matcher is direct evidence that whatever the Flex sends must be
matched by code that looks nothing like a `CC880` comparison.

**Consequence for third-party clients:** matching `CC880` exactly *and* keeping a
model-prefix fallback is not belt-and-braces, it is necessary. A family-only matcher —
even one containing all sixteen published families — is a guess about which of the two
readings is right. **The model-prefix path is the one that works under either reading**,
because the six Flex model numbers are consistent across every source held.

## Three model tables, all partial

| table | where | coverage | what it misses |
|---|---|---|---|
| patient config | `personal.device.family.to.model.mapping` | 16 families | `MMT-8200`, `MMT-8201`, `MMT-8400`, `MMT-8401` — present in the HCP report config **and in both portal builds**, **absent here** |
| clinic bundle device table (both builds — see per-build note below) | `hp-main.js` module `68462`, byte range 2999400–3007200; PUMP / SENSOR / StandaloneCGM / InsulinDelivery | **80 distinct `MMT-*`, 9 distinct `SKU-*`** | `MMT-8600`, `MMT-8601` — absent from the table *in the same file* |
| HCP report config | `/hcp/configuration/public/pow.common.core.report.generation` → `reportFileNamingSupportedPumpModels` (**236** entries as of 2026-11-03; was 214 at the 2026-10-13 classification) | includes MMT-8600/8601 and MMT-8200/8201/8400/8401 | **a third, partial table** — no single table is authoritative |

> **Per-build note — 2026-10-13 (area G).** "The clinic bundle's device table"
> above is now confirmed to be **one table in two builds, not two tables**: the
> clinic `pow` asset (`main.fb5f8cb7eb60c4d5.js`, 3,397,615 B) and the support
> `cua` asset (`main.759cddab23085086.js`, 3,410,666 B) were fetched separately
> (6 of a 12 cap, GET only, controls first per host) and extracted separately,
> offline. Result: identical code sets (78 table codes + 9 `SKU-*`), identical
> display-name pairs (76 quoted + 2 unquoted `MMT5100`/`MMT5101` aliases + 9
> `SKU-*`), identical whole-file census (80 `MMT-*`, same set), identical
> module-`90991` `["MMT-8600","MMT-8601"]` array, identical answers on 23
> patient-map spot checks — in both builds [source:
> findings-log/2026-10-13-area-g-device-tables/FINDINGS.md]. The segments differ
> at the byte level (minified renaming, shifted offsets), so byte-identity was
> never claimed; code-set and name-pair identity is, and both hold. **A negative
> closes the area**: G's premise is unchanged and the reconciliation stays
> three-way.
>
> One positive side-finding: `MMT-8200`/`8201` ("Guardian™ 4 system") and
> `MMT-8400`/`8401` ("Simplera™ system") are **present in both builds' tables
> with display names** [source:
> findings-log/2026-10-13-area-g-device-tables/FINDINGS.md]. The patient map is
> now the *only* compared source that lacks them. Against the patient map's
> recorded rows, both builds agree: present are the six base `CC880` Flex codes,
> `NMX8` `8162`/`8163`, `BLE780` base + XCU/XCE/XCF, base `MMT-5100`/`5101`;
> absent (whole-file, case-exact) are `CC840` `8021`–`8023`, `MMT-1909`,
> `MMT-8602`, all four `EAGLE` codes, all five `CC880` XCF/XCC variants,
> `MMT-1886XCY`, and the `SIMPLERACC` JC/JD/P/M suffixes [source:
> findings-log/2026-10-13-area-g-device-tables/FINDINGS.md]. Limits: the HCP
> 214-entry list is compared only through its recorded count and named deltas
> (the full list is not on disk), and the patient map only through its 8
> recorded family rows.

`MMT-8600`/`MMT-8601` appear elsewhere in the clinic bundle, module `90991`:

```js
const S = ["MMT-8600","MMT-8601"];
…  S.includes(Ce.dM) ? Ce.sM : Ce.dM
```

For these two codes the portal **ignores `deviceModel` and displays `sensorModel`
instead** — neither is a key in the device table, so the lookup can only succeed via the
sensor branch. Anyone mapping `deviceModel` → hardware from that table gets these two
wrong. Interpretation flagged, **not asserted**: the signature of a pump whose own model
code carries no clinician-facing meaning, i.e. hardware that pairs with a
separately-branded sensor. What it actually is **cannot be determined from the bundle**
and must not be guessed at [source:
findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md].

The HCP report config resolves that tension: MMT-8600/8601 are present in **both**
published configs — under `SIMPLERACC` in the patient map. **The bundle's table was the
incomplete one** [source:
findings-log/probe-2026-10-08/recon/HCP-CONFIG-SCHEMA.md].

> ### ⚠ Correction — 2026-10-13 — the 214-entry list is not HCP-only
>
> The row above (and `docs/11` area H) located `reportFileNamingSupportedPumpModels`
> in the HCP namespace only. The **patient** public config carries the same list:
> `personal.common.core.report.generation.reportFileNamingSupportedPumpModels`,
> **214 strings**, re-derived live 2026-10-13 (`GET
> /patient/v2/configuration/public` → 200, 69 keys, body digest
> `d68b6b5…f1cb2d`) — the count above is now measured, not repeated
> [source: findings-log/2026-10-13-area-h-report-naming/FINDINGS.md §3;
> `list-verbatim.txt`].
>
> Every entry classified in code: **wire code 129 · display name 71 · bare
> number 10 · placeholder 4**. Against the 16-family value set
> (`family-map-verbatim.txt` — the first commit of all sixteen rows, prose
> previously quoted 8): **82 wire codes matched by family, 47 unmatched**;
> placeholders 4/4 matched (all are INSTINCT values); bare numbers 0/10;
> display names 0/71. Normalization (uppercase + strip non-alphanumerics)
> changes nothing — exact and normalized unmatched sets are identical, so no
> residue entry is a mere spelling variant. Full partition in
> [FINDINGS.md §5](findings-log/2026-10-13-area-h-report-naming/FINDINGS.md).
>
> Anomalies: `MMT-9015` ×2 and `Precision Xtra® / Xceed™` ×2; one trailing-space
> entry (`MMT-5100J      `) that matches the map's own padded `SIMPLERA` entry
> exactly, so the padding is vendor-side; ten `MMT-`+bare pairs (`MMT-515` +
> `515`, …); display names in three sub-shapes (lowercase vendor slugs,
> `®`/`™` meter names, `CSS-7200`/`CSS7200` hyphenated/bare pairs — the alias
> split §Spelling traps already records). The 47 unmatched wire codes group by
> prefix (`105*`, `151*`, `171*`, `178*`, legacy `5xx`/`7xx`, `5101`, `5420`,
> `6500/6501`, `77xx/78xx/79xx`, `8200/8201/8400/8401`) — structural grouping
> only, **INFERRED** as older generations on the stated assumption that the
> family map covers the current lineup; no response demonstrates what any of
> these codes is.
>
> Consequence for the table above: `MMT-8200/8201/8400/8401` are in **both**
> report lists (patient and HCP) and in **neither** family table — the
> "present in the HCP report config, absent here" cell stays true of the
> *map* and is now wrong if read of the *config*. Guidance item 4 below is
> read the same way: the patient **map** is missing those four codes; the
> patient **config** is not.

> ### ⚠ Correction — 2026-11-03 — the list is 236, not 214, and one code was removed
>
> Re-derived live (`GET /patient/v2/configuration/public` → 200, 69 top-level
> keys, unchanged). The patient list now holds **236 entries**: **23 added**
> and **1 removed** (`MMT-5101`), net +22. Every addition is an
> `MMT-5100`/`MMT-5120` family variant (`CLX`, `CLX2`, `CLXP`, `JLX`, `AL1`,
> `AL14`, `AL14M` and their padded-space forms), so the growth is one device
> line gaining report-naming coverage rather than a broad expansion
> [source: findings-log/2026-11-03-report-list-drift/FINDINGS.md; `diff.txt`].
>
> **The removal is the part a count cannot carry.** `MMT-5101` — which the
> spelling-traps table below records as a bare alias and which appeared in the
> 47-unmatched prefix group as `5101` — is no longer in the list. Why is
> **NOT KNOWN** and no inference is offered.
>
> Padding convention is unchanged: five of the 23 additions carry trailing
> spaces, in the same form as `MMT-5100J      `. The recorded list was 214
> entries / 212 distinct; the live list is 236 / 234.
>
> **Scope limit, stated.** Only the **patient** copy of this list was
> re-derived. `carelinkhp.minimed.eu` returned **412, 0 B** — the documented
> precondition-failure state for that host, not a 404 fallback — and was not
> retried. Whether the HCP copy moved with it is **OPEN**.
>
> The 2026-10-13 classification above remains a true record of that capture and
> is left as written; the [regression pin](../regression/hurl/05-public-config.check.sh)
> now carries 236.

## Added 2026-11-12 — the transport axis and a **fourth** device table

This section is an **addition, not a correction**: nothing above is wrong. Two
things on this page were previously silent — which transport a family reaches
the uploader over, and that the uploader ships its own series table — and both
are now measured from the installed 3.15.0 payload
[source: findings-log/2026-11-12-uploader-native-libraries/FINDINGS.md;
findings-log/2026-11-12-uploader-installed-payload/FINDINGS.md §7].

**1. The uploader's own partition is a fourth table, and it does not agree with
the 16-family vocabulary.** `DSS/localweb/configuration.json` carries two
`Serie`-keyed mappings — **OBSERVED**, and they are *uploader-side grouping*, which
is not claimed to be the same partition as the web client's `deviceFamily`:

| key | series → model codes (verbatim) |
|---|---|
| `bleModelSerieMappings` | `700`: MMT-1800/1801/1805 · `720G`: MMT-1809/1810/1817/1818 · `740G`: MMT-1811/1812 · `770G`: MMT-1880/1881/1882/1883 · `780G`: MMT-1884/1885/1886 · `PCL F3`: MMT-1900/1902/1904 |
| `ngpModelSerieMappings` | `670G`: MMT-1581/1582/1780/1580/1781/1782/1780E · `620G`: MMT-1710_K/1710/1510/1510K · `640G`: MMT-1712/1512/1711/1511 · `630G`: MMT-1714/1715 |

**36 distinct model codes, 10 series names, no code in both keys.** Three
observations a reader of the tables above needs:

- **No series name here is one of the 16 published family tokens** (`BLE780` vs
  `780G`, `SIMPLERA` vs nothing, …). This is a *different vocabulary for the same
  hardware*, so it cannot be matched against `deviceFamily` and must not be.
- **`PCL F3` (MMT-1900/1902/1904) has no entry in any of the three tables above**
  and no published family. It is the only series here that is also absent from
  the patient family map, both portal builds and the report-naming list. What
  `F3` abbreviates is **still unidentified** and no guess is offered.
- **The split is by upload transport, not by generation** — see below — which is
  why `700` (MMT-1800/1801/1805) sits under BLE while the numerically *higher*
  `670G` codes (MMT-158x/178x) sit under NGP.

**2. Transport, from the library that implements both paths.** The recovered
`libuploader.dylib` is **one** dylib carrying a GAP/HCI scan state machine over
Apple's CoreBluetooth delegate API **and** a POSIX serial-port backend
(`interface/CBFactory.cpp`, `driverBle/**`, `windows_usart/SerialPortPOSIX.cpp`).
INFERRED from that co-location plus the series split above, with the assumption
stated: the `bleModelSerieMappings` families reach the pump over host BLE and the
`ngpModelSerieMappings` families over a USB link device, both driven from the same
library. **The library was not executed**, so this is a reading of the code
layout, not an observation of a connection.

> ⚠ **A negative that must be carried forward:** the recovered transport library
> contains **no Medtronic BLE UUID, no model code and no alarm code** — 0 `MMT-`
> hits, 0 UUID-shaped strings other than the Bluetooth SIG base UUID
> (`00000000-0000-1000-8000-00805F9B34FB`), 0 pump vocabulary. The service and
> characteristic UUIDs it looks for arrive as data, not as constants in the
> binary. **The "no Medtronic BLE UUID could be decoded" negative therefore
> survives the recovery unchanged**, and no UUID is offered here
> [source: findings-log/2026-11-12-uploader-native-libraries/FINDINGS.md §5].

## Spelling traps

Medtronic is not internally consistent, so **family matching must be case-insensitive and
must handle the display-name spelling**:

| trap | detail |
|---|---|
| enum vs value | `SIMPLERA_SYSTEM` is the enum but `"Simplera™ system"` is the value; `COSMOS` is the enum but the wire `deviceType` value is `"Cosmos"` |
| mixed-case pairing | the bundle's pairing Map uses `deviceType:"CC"` against `deviceType:"Cosmos"` in the same structure |
| trailing whitespace | the `SIMPLERA` model list is **padded** — `"MMT-5100       "`, `"MMT-5100J      "`, `"MMT-5100CLXP   "`. An exact-match parser silently misses them; uppercase + strip non-alphanumerics handles it, a naive `===` does not |
| unhyphenated aliases | `MMT5100`/`MMT5101` in SENSOR, `CSS7200`/`CSS7201` in StandaloneCGM are bare aliases of the hyphenated codes |
| clinical suffixes | `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF` are distinct keys, not string variants |

Sources: [findings-log/probe-2026-10-08/PUBLIC-CONFIG-FINDINGS.md],
[findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md],
[findings-log/probe-2026-10-08/AUTH-TENANT-FINDINGS.md].

## What the clinic portal actually knows

Device **types**, not families: `CC`, `COSMOS`, `COSMOS_WHITELISTED`, `DEVICE`. The
pairing map encodes **nine ordered dual-system pairings** (pump-side and sensor-side
types for the same period, `lastPeriod` marking which was active at the end);
`COSMOS_CC`, `CC_COSMOS`, `CC_DEVICE`, `DEVICE_CC` are all distinct rows, so the pairing
is **ordered, not commutative**. The report rules are CGM-only
(`deviceType` ∈ {`CC`, `Cosmos`}) — the portal's report layer knows nothing about pump
alarms [source: findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md].

Decisive negatives in that bundle for the patient-side `deviceFamily` question:

| token | case-sensitive hits | verdict |
|---|---:|---|
| `medicalDeviceFamily` | **0** | absent |
| `GUARDIAN` | **0** as a token | the rest are display names (`Guardian™ Sensor 3`, …) and zxcvbn dictionary words |
| `BLE` | **0** as a token | case-insensitive hits are `TABLE`, `ENABLED`, … |
| `SIMPLERA` | 2 | only the enum key `SIMPLERA_SYSTEM` |
| ~~`deviceFamily`~~ | ~~2~~ | ⚠ **that verdict was wrong — correction below** |

> ### ⚠ Correction — 2026-10-11 — `deviceFamily` **is** an API field
>
> The row above originally read: *"`deviceFamily` — 2 hits — only a localStorage
> patient-filter object — **not an API field**"*.
>
> **That inference is refuted.** Three independent client implementations, each
> written against the live API and each read at a named commit — `nightscout/
> nightscout-connect` @ `4dde1ec`, `NightscoutFoundation/xDrip` @ `366c97a8`
> (tag `2026.10.10`), `CarlosJPV/carelink-cumulus-bridge` @ `0180b89`; three
> distinct authors, three distinct repositories, none quoting another, so the
> independent count is **3** under `AGENTS.md` §2.1 — declare two field names,
> and agree on which name each of them reads from which payload:
>
> | Payload (as the client reads it) | Field | Cite |
> |---|---|---|
> | `/patient/monitor/data` | **`deviceFamily`** — the routing discriminator | `nightscout-connect` `index.js:587`; xDrip `message/MonitorData.java:5`; `CarlosJPV` `src/types/carelink.ts:29-34` |
> | Cumulus / ble data payload | **`medicalDeviceFamily`** — the reported family | `nightscout-connect` `index.js:179,194`; xDrip `message/RecentData.java:102`; `CarlosJPV` `src/types/carelink.ts:33` |
>
> ⚠ **Corrected 2026-10-14 (area R).** This cell originally read *"a two-field
> split **that the vendor's bundles do not contain**"*. Two things about that
> sentence no longer stand.
>
> 1. **The bundles clause is false.** The *clinic* bundle does not contain
>    `medicalDeviceFamily` — that half is what `docs/05`'s own negative measured,
>    and it stands. But the **patient** bundle's lazy chunk
>    `k-6746-c6795ff7e9ff468d-js.b` contains it at byte **83,893**, among four
>    sites, in a hash-pinned chunk
>    ([findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md §6.3]).
>    "The vendor's bundles" was too broad to be true.
> 2. **"Two fields" was an inference, not a finding.** The vendor's own client
>    assigns one from the other — the same correction, below — so what the three
>    clients corroborate is that **each declares two names in its own types**, not
>    that the wire carries two fields. Third-party source stays corroboration
>    (`AGENTS.md` §2.1): **no live response in this repository shows either name.**
>
> **Why the original claim was wrong.** The corpus scan was correct *about the
> bundles* — `deviceFamily` really does appear twice in the patient portal's own
> JavaScript, and really does not appear as a wire field there. What it could not
> see is a field the vendor's own client **does not send**, because the field lives
> in a response the portal never renders. A corpus scan of a frontend is evidence
> about the frontend, not about the API.
>
> **Still open:** no client reports a `deviceFamily` *value* — every value observed
> by any of the three is a `medicalDeviceFamily` value. The casing of the routing
> field on the wire remains unobserved, so `docs/10` #81 stays open with a much
> narrower question than it started with.
>
> [source: findings-log/2026-10-11-third-party-client-sources/FINDINGS.md §1, §5.1]

So the clinic bundle's vocabulary is model codes and `deviceType`; it **cannot** answer
what `deviceFamily` looks like on the wire. The one overlap is the token `CC`, which the
bundle confirms as a first-class device type. The mobile payload's family vocabulary is
recorded elsewhere as `GUARDIAN`/`NGP`/`CGM`/`CC` — **INFERRED**, carried forward from an
earlier round and not re-derived here [source:
findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md].

**Correction (2026-10-14, area R).** That vocabulary has now been re-derived to a
committed line — `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:384-385`,
which sits inside a section headed at **`:349`** — *"Round 3 — the full `RecentData`
payload schema (from xDrip's message classes)"* — and it names **no `file:line` and
no named commit** for the xDrip revision it was read from, so it
is **not usable as SOURCE-OBSERVED** (`AGENTS.md` §2.1) and its two strings this
repository cannot otherwise account for, `CGM` and `CC`, are **not admitted** into
the candidate set below. The repair is one cite: the 2026-10-11 pass read xDrip at
`366c97a8` (tag `2026.10.10`), and a `file:line` at that commit admits the set. The
same artefact notes that **none of its four tokens contains `BLE` or `SIMPLERA`**
(`:386`), which is the disagreement the candidate set exists to record.

## NGP alarm codes — absent from every artefact held

Not in the patient bundle (its three apparent matches are Samsung user-agent strings), not
in the clinic bundle, not in the clinic's 224 lazy chunks, not in the public config, not
in any `hcp/configuration/public/*` key. The accumulating negative is complete
[source: findings-log/probe-2026-10-08/recov/PATIENT-APP-VOCABULARY.md].

**Correction (2026-10-14, lane S5).** The *server/config* negative above still holds:
no vendor surface names an alarm code. But one reproducible *client* artefact does carry
an NGP-specific mapping — the connect monitor component in lazy chunk
`k-6746-c6795ff7e9ff468d-js.b` (101,594 B) canonicalises 137 raw `lastAlarm.code`
strings to 62 canonical codes, with two excluded (`"00-1"`, `"121"`) and a pump-model
gate (`MMT-1809/1810/1818`). That is an alias table, not a definition table: the
human-readable names come from i18n keys `connect.ble.<code>` and no such key exists
in the 215-chunk corpus. See
[findings-log/2026-10-14-area-s5-ngp-alarm-vocabulary-static/FINDINGS.md].

> ⚠ **Corrected 2026-11-13 (i18n display-strings pass) — the last sentence is right about
> the corpus and wrong about the world.** "No such key exists in the 215-chunk corpus" is
> true and remains true; it was read as "the key exists nowhere", and that is false. The
> key family is defined in a static i18n bundle on the same hosts, with no credential:
> `{personal.crm.settings.base.uri}/ocl/{…version}/i18n/ui/app/{locale}.json` — **200,
> 137,123 B**, sha256 `a6b8180b87c022d65ae48700d240f5a2a80db3ad9db6b3c8fff3a5c707cd7f9f`,
> byte-identical on `carelink.minimed.eu`, `carelink.minimed.com` and
> `carelink-support.minimed.eu`. It defines **63 `connect.ble.<code>` keys** with display
> text, **117 `cp-notifications.alarm.<NAME>`** symbolic names, **11 alarm groups** and
> **140 bare status tokens** (`SENSOR_OFF`, `SG_BELOW_40_MGDL`, …). The 62-canonical-code
> count above and the two exclusions (`00-1`, `121`) **stand** — the bundle has no key for
> either, which confirms them from the display side. Two additions: **`connect.ble.811`
> does not exist** (810 and 812 do), and **only 10 of the 63 carry "Delivery Stopped"** —
> `024` reads *"Critical Pump Error. Stop Pump Use. Use Other Treatment"* and is not one.
> Full tables in `alarm-display-strings.tsv`, `symbolic-alarm-names.tsv`,
> `alarm-groups.tsv` [source:
> findings-log/2026-11-13-i18n-display-strings-bundle/FINDINGS.md §3–§5].

### ✅ OBSERVED live 2026-11-28 — the mapping a real 780G actually sends

A live GB account with a 780G + Instinct settled the question the sections above
left open. The payload's `notificationHistory[].faultId` **is** the numeric alarm
code, and `referenceGUID` can be decoded to confirm it — bytes `[4:6]`
little-endian give `faultId` directly. Because `faultId` and `lastAlarm.code` are
the same integer for the same event, every `messageId` string maps to a numeric
code **directly, with no inference**:

| code | messageId |
|---|---|
| 100 | `BC_SID_BOLUS_ENTRY_TIMED_OUT` |
| 117 | (timed-out-class event) |
| 802 | `BC_SID_LOW_SD_CHECK_BG` |
| 803 | `BC_SID_LOW_SG_INSULIN_DELIVERY_SUSPENDED_SINCE_X_CHECK_BG` |
| 808 | `BC_SID_MAXIMUM_2_HOUR_SUSPEND_TIME_REACHED_CHECK_BG` |
| 810 | `BC_MESSAGE_DELIVERY_STOPPED_SG_APPROACHILG_LOW_LIMIT_CHECK_BG` |
| 827 | `BC_MESSAGE_SG_UNDER_50_MG_DL` |

Two corrections to the alias-table picture above fall out of this:

- **The vendor alias map is wrong about 808.** It canonicalises `808 → 807`,
  *"Basal Delivery Resumed. Check BG"*. The live payload says 808 is *maximum
  2-hour suspend time reached*. Adopting the vendor text would render a two-hour
  insulin suspension as a reassuring "delivery resumed" — worse than no text.
- **`triggeredDateTime` is the alarm moment; `dateTime` is the clear moment.**
  Clients keying off `lastAlarm.datetime` are publishing the clear time, which
  lags the trigger by 3 s to 36 minutes on this account (median 133 s, n=10).
  `lastAlarm` does not carry `triggeredDateTime` at all — only
  `notificationHistory` does, and that list keeps roughly 24 hours.

Full field-level detail, including the decode of `referenceGUID` and the retention
bracket: [source: findings-log/2026-11-28-alarm-semantics/FINDINGS.md].

### Which of the 14 wire fields the patient client reads (2026-12-05, area BM)

SOURCE-OBSERVED, from two digest-asserted local artefacts — lazy chunk
`6746.c6795ff7e9ff468d.js` (`eee8093c…`, 101,594 B) and eager patient
`main.6595daf83bd6d4b1.js` (`0fb4fbd4…`, 3,417,255 B) — **0 requests of a 0
cap**. Both digests were asserted *before* the bodies were read
[source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md §1].

The client's transform binds `const O=i.lastAlarm` and reads **5 of the 14**
wire members: `code` (`:1:76337`, `:1:76415`, plus two integrity checks at
`:1:83465`/`:1:83545`), `datetime` (five reads at `:1:75892`–`:1:76134`, plus
`:1:83567`), `type` (`:1:76441`), `flash` (`:1:76490`, plus `:1:83608`) and
`kind` (`:1:76265`, on the `isGuardian` branch). All sites are in
`6746.c6795ff7e9ff468d.js`; the eager bundle contains `lastAlarm` **0** times.

**Not read by the client in these two artefacts — 9 of 14:** `instanceId`,
`messageId`, `sg` (19 chunk hits, all `lastSG.sg`/`sgs[].sg`/`sgBelowLimit` or
the `msgType` substring), `pumpDeliverySuspendState`, `referenceGUID`,
`relativeOffset`, `pnpId`, `alertSilenced`, `version` (0 chunk hits; 171 eager
hits, none in a `lastAlarm` context). There are **0** computed-key reads
(`O[`/`lastAlarm[`) in the chunk, so the negatives are not an artefact of a
different access shape. Generic-token hits such as `VBU({type:r})`,
`:first-of-type`, `xAxis:{type:"datetime"}`, `typeof` and
`encodeURIComponent` are definitions or substring false hits, not wire reads
[source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md §2–§3].

**DP's four-field model is WRONG for the wire, not a subset.** All four of its
names are client reads, but `type` was never observed on a live payload (the
role is spelled `kind`) and `info` never appeared at all, while the client also
reads `datetime` and `kind`. `flash` is read and integrity-checked yet absent
from the 5 observed payloads — "client reads it" and "pump sends it" are
different axes [source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md
§4]. `version: 1` and `pnpId: "1.3"` remain **uninterpreted**: neither token
appears in the chunk in a `lastAlarm` context, so this artefact supplies no
meaning for either [source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md
§5]. The negatives are scoped to two bodies; the whole-corpus sweep is
successor **BO** (INFERRED).

## The field name: reported by three clients, observed on no response

> ⚠ **Heading corrected 2026-10-14 (area R).** It read "The field name is
> settled; the value is not". **"Settled" over-stated what this page can carry**:
> three third-party clients declare the name and the vendor's own client assigns it
> internally, but **no live response in this repository shows it**
> (`AGENTS.md` §2.1 — third-party source stays corroboration). The value, by
> contrast, is not merely unsettled: it is **unobserved**, which is a stronger and
> more useful statement than "not known".
>
> ⚠ **Deleted 2026-10-14 (area R) — the sentence this heading carried.** It read:
> *"`deviceFamily` appears as an HTTP **call-site field name** in the lazy-chunk
> corpus — independent corroboration of the field *name*, not its *value*"*
> [source: `findings-log/probe-2026-10-08/CHUNK-CORPUS-FINDINGS.md`].
>
> **Its only source disagrees with itself.** That file's measure table records
> `deviceFamily`-style tokens across "all 224 chunks" as **0** (`:29`), while two
> paragraphs later it places `deviceFamily` among those chunks' 89 call-site field
> names (`:68-69`, `:89-94`). The only `deviceFamily` evidence it attributes at all
> is to a **different artefact** — the patient portal's 3.4 MB main bundle at the
> domain root (`:122-126`) — with **no `file:line` and no digest** for it. The
> 224 chunk bodies are **not committed** (`git ls-files
> findings-log/probe-2026-10-08/` returns 24 files, all markdown), so the
> disagreement cannot be resolved offline. Both words go: the claim
> (`AGENTS.md` §1) and the strength word with it (`AGENTS.md` §2.1 — an
> independent count of **0**).
>
> **What replaces it** is the section below: the matcher enum and the four `NGP`
> comparison sites, both OBSERVED in digest-pinned vendor artefacts at named byte
> offsets. That is a stronger footing than the deleted sentence had, and it is
> about the **field the vendor's own client reads**, which is the question.

## Correction — 2026-10-14 — `deviceFamily` and `medicalDeviceFamily` are one axis

The two field names have been tracked here as separate discriminators with partly
overlapping vocabularies. **They are not separate on the wire.** The patient client
assigns one from the other, in `parseJsonData` (lazy chunk
`k-6746-c6795ff7e9ff468d-js.b`, definition at byte 74,236):

```js
parseJsonData(i, v) { const n = {};
  n.deviceFamily = i.medicalDeviceFamily,
  n.isGuardian = "GUARDIAN" === n.deviceFamily,
  …
```

So `deviceFamily` is the **reported family under a second name**, not an independent
discriminator (OBSERVED, client source; the same chunk is hash-pinned in
[source: findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md] §6).

Two consequences:

1. Any argument that "two independent sources agree on the casing" is over-counting: the
   client enum and the third-party clients are reading one value under two names, not
   corroborating two independent fields.
2. The token **`NGP`** is a `deviceFamily` value the vocabulary table above does not list
   — the client compares it directly at **four** sites in the same chunk: bytes 76,304
   (gates alarm-code formatting), 78,359 (gates last-bolus fields), 83,893 (compares
   `medicalDeviceFamily` directly — point 1's one-axis reading again, at a
   second call site in the same chunk) and 87,564
   (`this.isNGP="NGP"===K.deviceFamily`). **OBSERVED.** This is a *client-side* comparison
   value; the server's own NGP vocabulary remains token-gated (`docs/10` #38, #39).

> **⚠ Corrected 2026-10-14 (area S independence audit).** The parenthetical above
> read *"independently corroborating point 1"*. Both halves of that corroboration
> are **one author**: byte 83,893 and point 1 are two read sites in the **same
> client chunk**. `AGENTS.md` §2.1 counts the producer, not the artefact, so the
> independent count is **1** and the strength word is withdrawn. The corrected
> wording states the same fact — a second call site in the same chunk, which is
> repetition rather than corroboration, and is why point 1 says the two-field
> reading over-counts its own evidence.
> [source: findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §3
> row 13].

The five-token enum above is still the client matcher set. `NGP` is compared by equality
rather than through `startsWith`, so it sits outside that matcher — which is consistent
with a Guardian-era device reaching that code by a different route.

> ⚠ **Corrected 2026-10-15 (issue #132) — the sentence above uses *declared* where it
> means *matched*.** ⚠ It asserts no count, so it is not an over-count; the defect is
> the word "matcher", which claims the declared set is the matched set. Measured in
> the digest-pinned eager main bundle (`0fb4fbd4…`, 3 417 255 B), the enum **declares**
> **five** members but only **three** are ever passed to `startsWith` — `BLE`,
> `SIMPLERA`, `GUARDIAN`. `BLE_X` and `SIMPLERA_X` are declared and never read:
> `"BLE_X".startsWith("BLE")` already holds, so both are **inert** — removing them
> would change no branch for any input. The `NGP` clause of the sentence is
> unaffected and still stands. **The declared count of five is correct and is not
> disputed anywhere on this page** — see the correction on the quoted audit table
> below, which keeps `| the client matcher enum | 5 |` for the same reason.
> **Scope:** the eager main only. The patient lazy corpus was not swept for `_X`
> reads, so this is **not** a claim that the two members are read nowhere in the
> client's code. The earlier reading is preserved above rather than edited out
> (`AGENTS.md` §3). ⚠ **No downstream notification is owed, and the reason is worth
> recording.** The declared-vs-matched distinction bears on the **family vocabulary**,
> one of the constants `AGENTS.md` §3 names as bridge-pinned — but §3 fires *"when a
> finding changes a value the bridge pins"*, and **no value changes here.** The six
> family values are exactly as they were; what moved is a **consumption** fact about
> the *vendor's own client* (five declared, three matched). A bridge matcher built on
> the declared five is no worse off, and arguably safer, since
> `"BLE_X".startsWith("BLE")` already holds. **§3's trigger therefore does not fire,
> and no `downstream-bridge` issue is owed.** One would be owed only if a later pass
> finds a pinned value actually moving [source:
> findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3, §4, §11, §12].

**Also resolved:** the casing correction `timecapUnscrewed` → `timeCapUnscrewed` is real
but was mis-stated. Both forms exist, with different jobs: **`timecapUnscrewed`** (42
corpus occurrences) is a *form-control* name — `form.addControl("timecapUnscrewed", …)`,
`isShowControlError("timecapUnscrewed","required")` — and **`timeCapUnscrewed`** (5) is the
*wire* field, assigned `this.capUnscrewDateConversion()`. The lowercase form is not an
error; it was being read as a wire field when it is a control name. Same for
`sensorInsertionLocation` and `adhesivetapeLocation`, whose wire keys are
`sensorInsertionInfo.sensorLocation` and `adhesiveAndTapeInfo.sensorLocation` (OBSERVED,
lazy chunk `k-9799-ae484032a07c9d4f-js.b`: the serialiser is the `if(this.form.valid)`
statement at bytes 80,919–84,159, but the 42 control-name occurrences live at
30,424–98,733, so no single window holds both halves of the distinction).

## Close — 2026-10-14 (area R): the value's casing stays **unobserved**, and here is why

**This is the second of area R's two close conditions, and it is a negative.**
The first — one authenticated `monitor/data` response recording the key-name and
its value's casing verbatim — is permanently blocked. The second is this note.

**The verdict: the casing of a `deviceFamily` value is UNOBSERVED.** No artefact
in this repository shows one on the wire. **Reason: every candidate source is
either client-side or config-side**, and the only surface that would settle it —
one authenticated `GET /patient/monitor/data` — is token-gated
(`VALIDATION-RUNBOOK` Tier 1). Area R made **0 requests of a 0 cap**; it did not
manufacture an oracle, because a zero-request pass cannot have one
([source: findings-log/2026-10-14-pool-r-devicefamily-casing/FINDINGS.md]).

**What would change it.** Exactly one thing: one authenticated `GET
/patient/monitor/data` response, logged **key-names-only**, with the value pasted
**verbatim** and not paraphrased. No amount of further client archaeology closes
it, and this section is the demonstration: area R mined every committed artefact
this repository holds and moved the answer by zero.

### The candidate set, and the counting rule that produced it

**Counting rule, stated before the number** (`AGENTS.md` §6 item 7 — the failure
this rule exists to prevent is 44 published as 93). It lives in
`findings-log/2026-10-14-pool-r-devicefamily-casing/count-candidates.py`, and
every member is extracted from a committed artefact at a named `file:line`, so the
denominator is re-derivable from a clean clone:

- **R-1 unit** — one candidate *value string*, exact and case-sensitive. Not a
  model, not a device, not a display name.
- **R-2 membership** — admitted only if a committed artefact records the string as
  (a) a key of `personal.device.family.to.model.mapping`; (b) a member of the
  patient bundle's `deviceFamily` matcher enum; (c) a string the patient client
  compares that field against; or (d) a value a named third-party client declares,
  **where that artefact carries a `file:line` at a named commit**.
- **R-3 exclusions** — model codes and display names are the **match table**, not
  members (counted separately); `deviceType` values are excluded *as* `deviceType`;
  a string whose only citation is not `file:line`-at-named-commit is **not
  counted**, and its withdrawal is printed rather than swallowed.
- **R-4 duplicates** — a string in two sets is counted **once**; the sum is printed
  beside the union so the difference stays visible.
- **R-5 scoping** — the union counts client/config-side strings. **No member is
  OBSERVED on the wire**, and this rule promotes nothing.

> **Union = 21 candidate value strings.** The three admitted sources hold 27
> strings between them. The difference of **6** is duplicate **occurrences** —
> appearances beyond first mention, across **5** distinct shared tokens (`BLE`,
> `BLE_X`, `GUARDIAN`, `SIMPLERA`, `SIMPLERA_X`; `SIMPLERA` is in all three
> sources, so it contributes 2 occurrences and 1 string). **27 is not the
> answer.**
>
> ⚠ **What is and is not pinned here, stated rather than left to be discovered.**
> The regression suite guards **only the map axis** —
> `regression/hurl/05-public-config.check.sh` pins `family count is 16`, and this
> pass re-derived that 16 independently and agrees. **Nothing pins the union 21,
> the sum 27, or the `S-CLIENT-DTO` exclusion.** Those rest on the re-derivation
> script and on this note. A pin was weighed and declined: a new `check` site
> moves the static count and every site that states it, and `docs/09` §4 records
> that changing a gate's own pattern in the same PR the gate passed is a
> maintainer decision rather than a research pass's side effect. **The stated
> limit: the suite's `16` guards a *count* on the map axis, not the *set* of 21 —
> and a count is not a set.**
>
> | Source | n | Cite |
> |---|---:|---|
> | the 16 published family tokens | 16 | `findings-log/2026-10-13-area-h-report-naming/family-map-verbatim.txt:1-16` |
> | the client matcher enum | 5 | `findings-log/probe-2026-10-08/recov/PATIENT-APP-VOCABULARY.md:18-19` (byte-anchored: area P, module `45559`, byte 1,723,245) |
> | the client's comparison set, incl. `NGP` | 6 | [findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md] §6.3 |
>
> **One declared vocabulary is NOT admitted, and that is a finding.** The
> third-party set `GUARDIAN`/`NGP`/`CGM`/`CC` sits at
> `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:384-385`, inside a
> section headed at **`:349`** — *"Round 3 — the full `RecentData` payload schema
> (from xDrip's message classes)"* — which names **no `file:line` and no named
> commit**. So it fails **R-2(d)**. Admitting it would make the union **23, not
> 21** — the two extra strings being `CGM` and `CC`. The repair is one cite: the
> 2026-10-11 pass read xDrip at **`366c97a8`** (tag `2026.10.10`).
>
> **Named withdrawals:** `MINIMED` and `PARADIGM` — **three** files carry each
> token as a claimed `medicalDeviceFamily` value, not the two originally stated:
> `findings-log/2026-10-11-third-party-client-sources/FINDINGS.md:69` ("values
> seen by these clients", no `file:line`, no per-client attribution),
> `findings-log/2026-10-13-area-p-static-schema/FINDINGS.md:149`, and
> `docs/10-open-questions.md:37`. A **fourth** file carries `PARADIGM` as an era
> label rather than a value —
> `findings-log/medtronic-carelink-2026-07-21/03-data-model-and-gaps.md:96`
> ("the mddub sample is PARADIGM-era"). Method: `git grep -w -n <token>
> 7d915b8 -- .`, the base commit of this pass's branch. **All three value-carriers
> are uncited** — none supplies a `file:line` at a named commit — so all are
> withdrawn, and `:149` is the *worst* of them rather than a rescue: it
> **self-labels `Class: OBSERVED`** on the strength of the same three strings with
> no file:line and no commit, which is the non-promotion failure `AGENTS.md` §2
> names. See the correction on `docs/10` row 37. Then: `BLE_MINIMED` (cited to a
> PR number, not a commit); `Ut.Ey.all` (a *filter* key, not a family value); and
> the `deviceType` set `CC`/`COSMOS`/`COSMOS_WHITELISTED`/`DEVICE`.

> ⚠ **Correction 2026-10-15 (issue #132) to two rows of the quoted table above.
> The table itself is left verbatim.** **Why it is not edited:** the row's `5` is a
> **true declared count** — the enum at byte 1,723,245 carries five members, with
> `key == value` for all five — so there is nothing false in it to overwrite. The
> defect is the *label* calling a declared set a "matcher", and that defect lives
> in the reading, not in the number; so the correction goes where a reader of the
> table meets it, without rewriting quoted history (`AGENTS.md` §3).
> ⚠ **"Quoted history inside a blockquote is evidence" is not a rule this page holds
> to**, and this correction round's first attempt cited three line numbers to prove
> it — all three of which this PR's own edits had moved off. Replaced by a grep the
> reader can re-run: what this correction publishes is the **command**, and the number
> of ⚠-bearing blockquotes on this page is whatever that command prints on the
> reader's own tree — not a set of pointers into a file this PR edits:
>
> ```
> grep -n '^> .*\(⚠\|Correction\|Corrected\|Deleted\|RETRACTED\)' \
>      docs/05-devices-and-vocabulary.md | grep -v '#132' | wc -l
> ```
>
> The clearest instance is **inside this very blockquote**: area R wrote a correction
> into its own audit, *"⚠ **What is and is not pinned here, stated rather than left to
> be discovered.**"* So the reason for leaving this table verbatim is **the number
> being true**, not a house style. The rows concerned are **"the client matcher enum |
> 5"** and **"the client's comparison set, incl. `NGP` | 6"**:
>
> - **`5` is a correct *declared* count and an incorrect *matched* count.** The enum
>   at byte 1,723,245 — the very declaration this row cites — declares five members,
>   and this pass measures **5** there. But only **three** are compared by
>   `startsWith` in the digest-pinned eager main: `BLE`, `SIMPLERA`, `GUARDIAN`.
>   `BLE_X` and `SIMPLERA_X` are read **nowhere in that artefact**.
> - **`6` is not refuted, only scoped.** The set is the *declared* vocabulary plus
>   `NGP`, and `NGP` is compared by equality. Whether a lazy chunk reads
>   `BLE_X`/`SIMPLERA_X` is **unmeasured** — the 211 patient lazy chunks were swept
>   for pointer tokens, not for `_X` reads. So this is not a correction of the
>   number; it is a warning that the row labels a declared set as a matcher.
>
> **What did not move:** the 16 published family tokens, the union 21, the sum 27,
> the `S-CLIENT-DTO` exclusion, and every named withdrawal above. **The pin is
> unaffected** — `regression/hurl/05-public-config.check.sh` guards the map-axis `16`
> and nothing in this row or in that file was touched by issue #132.
> [source: findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3, §6, §10a]

### Are these three vocabularies even the same kind of thing? — **INFERRED**

**They are two kinds of thing, not one vocabulary with disagreements**
(INFERRED; the reasoning and its assumptions are set out in full at
[findings-log/2026-10-14-pool-r-devicefamily-casing/FINDINGS.md] §2):

1. the **16 map tokens** are a *published identifier axis* — keys of a vendor
   config mapping;
2. the **client's 5 enum + `NGP`** are a *routing classification* the vendor's own
   app compares against, **three** of the five by `startsWith`, which constrains only a
   value's leading characters; ⚠ **corrected 2026-10-15 (issue #132)** — this clause
   previously read *"five of them by `startsWith`"*, counting declared members as
   matched ones. Five are **declared**; **three** are matched (`BLE`, `SIMPLERA`,
   `GUARDIAN`), and `BLE_X`/`SIMPLERA_X` are read nowhere in the eager main bundle.
   Measured in the digest-pinned eager main only, so the lazy corpus is not covered
   [source: findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3];
3. the **third-party 4** are that client's *own* product-role DTO enum.

Measured overlaps: map ∩ client = `{SIMPLERA}`; map ∩ third-party = **none**;
client ∩ third-party = `{GUARDIAN}`. Two consequences a matcher must be built
for: under the client's `startsWith` tests, **`CGM` and `CC` match nothing**,
and under the third-party four, **`BLE` and `SIMPLERA` match nothing**. The
disagreement is structural, not a spelling drift.

### What a future wire value must be matched against — four ways, strongest first

Area G's addendum named three (model code, display name, the patient map's 16
family tokens). The fourth is first because it is the only one the vendor's own
code compares:

1. **the client's own comparison set** — `BLE`, `BLE_X`, `SIMPLERA`,
   `SIMPLERA_X`, `GUARDIAN`, `NGP`. A value matching none of these would fail the
   vendor's own routing; ⚠ **corrected 2026-10-15 (issue #132) — keep the set, scope
   the claim.** The six-member list still stands as the **declared** vocabulary, and
   matching against all six is the safe choice. But only **three** of the five enum
   members are actually compared by `startsWith` in the digest-pinned eager main, so
   `BLE_X` and `SIMPLERA_X` are read nowhere **in that artefact** — a value reaching
   this code as `BLE_X` already satisfies `startsWith("BLE")`, which is why declaring
   them changes nothing. The lazy corpus was not swept for `_X` reads, so this is a
   statement about the eager main and **not** a proof the six-member set is wrong
   [source: findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3, §6].
2. **the model code** — 87 codes (78 `MMT-*` + 9 `SKU-*`), whole-file census 80
   `MMT-*`. The path that works under *either* reading of the Flex problem;
3. **the display name** — 87 pairs, because Medtronic spells the marketing name
   in a third shape (`SIMPLERA_SYSTEM` the enum, `"Simplera™ system"` the value);
4. **the patient map's 16 family tokens** — the published axis, and the only set a
   vendor document names.

**Match on more than one axis and record which matched**: whichever matches names
the casing convention, and *a value matching none of the four is itself the
finding* — it would be a fifth vocabulary, and the one the Flex problem has been
waiting for since 2026-10-08.

## Guidance

1. **Match on model prefixes** (`MMT-…`, `SKU-…`), not on family. This is the only path
   that works under both readings of the Flex problem.
2. If you must match family: case-insensitive, handle the display-name spelling, and treat
   the sixteen published families as **open** — reading (b) above implies an unrecorded
   value exists.
3. Normalise before comparing: uppercase and strip non-alphanumerics. This absorbs the
   trailing-whitespace padding and the hyphenated/unhyphenated alias split.
4. Do not map `deviceModel` → hardware from the clinic bundle's table alone; it is missing
   MMT-8600/8601, and the patient config map is missing MMT-8200/8201/8400/8401.

## 2026-12-06 — area BF: the `care-partner/search` `400` field order is per-response, not per-deployment

Area BA recorded a byte-order split in the `400` body of `GET /hcp/patients/care-partner/search`
with `X-System-ID: ProWeb`: `carelink.medtronic.eu` carried digest `0a6863f954e81eca…` and
`carelink.medtronic.com` carried `c9481609f74aa447…`. A six-request re-issue (claim #272, 6 of a 6
cap, `GET` only, `sleep 2.6` inside the per-host `flock`) shows that **the host-to-order mapping is
not stable**: `.com` answered `0a6863f954e81eca…`, and the three `.eu` re-issues answered
`0a6863f954e81eca…`, `c9481609f74aa447…`, `c9481609f74aa447…` in that order — both orders occur
on one host inside one run, 2.731 s apart (OBSERVED,
[source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §3]). All four bodies are `400`,
237 B, `application/json`; only the order of the two `validationErrors` entries moves.

The counting rule, fixed by a 0-request re-read of BA's committed bodies: **two entries**, both
`"message": "must not be null"`, both `"params": null`; the two field names are
`searchCarePartners.arg0` and `searchCarePartners.arg2`, each with the full `searchCarePartners.`
prefix (OBSERVED, [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §"0-request
re-read first"]). A client that pins the raw body digest or reads the first entry sees a value
that changes between consecutive requests to the same host, not merely between deployments.

**INFERRED, and labelled:** non-deterministic serialisation is a candidate mechanism; no handler
or configuration was read, a flip between two deployed instances inside 2.731 s is not excluded
by four cells, and no response header separates the two classes in the six committed subject
heads. The interval from BA's `.eu` cell to this pass's first `.eu` re-issue was **1 h 52 m 46 s**,
not the ≥24 h the original area text asked for, so this is a short-interval result; no live
control was sent to `.eu` in this pass (BA's committed control cells were re-read at 0 requests
instead). [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §5]

## 2026-12-06 — area BU: no response header predicts the `care-partner/search` `400` field order in six committed captures

The flip recorded above is visible only in the body bytes. An offline census re-read the six committed subject heads (BA's two and BF's four) with their paired bodies, asserting all twelve digests **before** reading any content: body `0a6863f954e81eca…` carries `searchCarePartners.arg0` before `.arg2` (BA-eu, BF-com, BF-eu-1) and body `c9481609f74aa447…` carries `.arg2` before `.arg0` (BA-com, BF-eu-2, BF-eu-3) (OBSERVED, 0-request re-read; [source: findings-log/2026-12-06-area-bu-header-census/FINDINGS.md §2]).

Each head has **16 header lines** under one `HTTP/2 400` status line, resolving to **15 distinct names**. Five names vary across the six cells — `date` (6 values), `via` (6), `x-amz-cf-id` (6), `content-security-policy` (2) and `x-amz-cf-pop` (`LHR86-P3`, `LHR3-P4`) — which is the corrected five-header census inherited from BF; the other ten are constant, including a fixed two-line `cache-control` pair. Both `x-amz-cf-pop` values and both CSP variants occur inside **both** order classes: `LHR86-P3` sits on BA-com (arg2-first) and BF-com (arg0-first); `LHR3-P4` sits on the four `.eu` cells (BA-eu, BF-eu-1, BF-eu-2, BF-eu-3), two of each order — corrected from "three" after verification (OBSERVED, [source: findings-log/2026-12-06-area-bu-header-census/FINDINGS.md §3]; inherited premise at [source: findings-log/2026-12-06-area-bf-field-order/FINDINGS.md §Correction (2026-12-06)]).

Applying the partition rule — a header separates only if equal values split the six cells into exactly the two body-digest blocks — gives **0 of 15 separating**: every name is non-separating, including the six-block `date`/`via`/`x-amz-cf-id` and the two-block edge and CSP values whose blocks mix classes (INFERRED from the asserted bytes; the counting rule and per-cell values are in [source: findings-log/2026-12-06-area-bu-header-census/census.txt]). So a client cannot read the next response's field order from any header retained in these captures; it must parse both entries as a set rather than pin the raw digest or the first entry's position.

**INFERRED, and bounded:** the negative covers six captures only. An uncommitted property, a header not retained here, or a seventh capture could still separate the classes; non-deterministic serialisation remains a candidate mechanism from BF and is neither established nor removed here. The closing row and successor live in [source: findings-log/2026-12-06-area-bu-header-census/FINDINGS.md §Priorities]. **0 of a 0 cap**, no network, no `GET`/`OPTIONS`/`POST` by this pass.
