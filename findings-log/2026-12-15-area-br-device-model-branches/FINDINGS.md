# Area BR — how many committed device-model rows take the chunk's `shortName` branch instead of `features.dataCalendar`, and does any row have both set? (2026-12-15)

**Claim:** #315 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Evidence class.** **OBSERVED** for every number below that is a direct re-measure of the
committed `instinct-model-mapping.tsv` (a committed derived artefact, not a live response;
this pass sent nothing). **SOURCE-OBSERVED** for the two function bodies and their branch
order, quoted from areas AU and BJ's committed logs. **INFERRED** for the reading that a
blank TSV cell means an absent JSON field, and for the one live-segment assumption. No
PUBLISHED vendor claim and no new wire observation are added.

## 0. Accounting, stated before the finding

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no
fetch, no token exchange, no browser session and no network of any kind. This is
reading of files that existed before the pass began. **Methods used: none.** The
`≥ 2 s` inter-request floor is satisfied vacuously — there were no requests to
space. No `results.jsonl` by design: a zero-request pass has no ledger row. The
gate's pinned 05 suite re-runs separately under the serial lock and is not part
of this pass's cap.

## 1. Artefact asserted before content was read

The census script hashes and counts the TSV first and exits `4` on either mismatch;
no branch count below was computed until both assertions passed.

| artefact | asserted here | class | source |
|---|---|---|---|
| `instinct-model-mapping.tsv` | `sha256 aee3ec63a53815234ccad132a839bb8d804ab7f9b9743b2d83eddc3c922df552`, **14 526 B**, **124 data rows** + 1 header row, 12 columns | OBSERVED (re-measured on the committed file) | `findings-log/2026-11-11-area-am-instinct-name-hunt/instinct-model-mapping.tsv` |

The table is AM's extract, not a raw vendor document: its `extract.py` emits a row only
when `family == "INSTINCT"` or `"nstinct"` is in `name`, and it writes
`features.dataCalendar` and `v.shortName` into the `dataCalendar` / `shortName` columns
(`feat.get("dataCalendar", "")`, `v.get("shortName", "")`)
[source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §Reproducing].
That filter defines the population below — **124 INSTINCT rows**, nothing else.

## 2. The branch order, quoted from committed logs

Both implementations are quoted in area AU §5; area BJ §6 ties the chunk's copy to the
reachable `reports` route. The order is load-bearing and is the same in both: **the
`features.dataCalendar` link is tested first**.

| implementation | return expression (quoted) | branch order | source |
|---|---|---|---|
| chunk `7187`, offset 80 246 | `(null==(n=null==l?void 0:l.features)?void 0:n.dataCalendar)\|\|(null==l?void 0:l.shortName)\|\|t` | `features.dataCalendar` → `shortName` → raw code `t` | [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md §5] |
| eager bundle, byte 581 725 | `(null==(Ht=null==gt?void 0:gt.features)?void 0:Ht.dataCalendar)\|\|null` | `features.dataCalendar` → `null` | [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md §5] |

The eager caller at byte 581 419 keeps `an.deviceModelAlias` when the result is falsy
(`return wt&&(lt=wt)`) [source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §6].
Chunk body bytes were **not** read in this pass; the expression above is carried from
AU's committed quote at the asserted chunk digest `a0017511…` (the body is not committed).

## 3. Controls — positive and negative, run on the same asserted file

| # | control | result | what it proves |
|---|---|---|---|
| POS-A | known `MMT-5420` rows | 4 rows, all classified `shortName`, `shortName` = `Instinct™ Sensor` in all 4 | the classifier resolves the known second-link row and its label |
| POS-B | known `78963-01` row (`.com`/US) | classified `dataCalendar`; `dataCalendar` = `MiniMed Go`, `shortName` = `Instinct Sensor`, the two differ | the classifier resolves a known first-link row and a both-set row |
| NEG-A | fabricated code `ZZZ-0000` | 0 rows | a zero means absence from the table, not a failed read |
| NEG-B | fabricated column `dataCalendarX` | 0 non-empty cells | an empty result is a lookup of nothing, not a parser artefact |
| NEG-C | the `raw-code` class | 0 rows — stated negative | no committed INSTINCT row reaches the chunk's third link |

The partition assertion **120 + 4 + 0 = 124** holds exactly, and `shortName` is empty on
**0** rows, so the three classes are exhaustive over the 124 rows.

## 4. The census

**124 rows = 4 deployment/country groups × 31 rows** (two distinct country documents
served across four group labels; see §7).

| branch taken (chunk chain) | rows | distinct codes | codes | chunk returns | eager returns |
|---|---:|---:|---|---|---|
| `features.dataCalendar` (first link) | **120** | 30 | `78893-01`, `78953-01`, `78954-01`, `78955-01`, `78956-01`, `78957-01`, `78958-01`, `78959-01`, `78960-01`, `78963-01`, `78964-01`, `78965-01`, `78968-01`, `N/A`, `NA`, `SKU-`, `SKU-78893-01`, `SKU-78953-01`, `SKU-78954-01`, `SKU-78955-01`, `SKU-78956-01`, `SKU-78957-01`, `SKU-78958-01`, `SKU-78959-01`, `SKU-78960-01`, `SKU-78963-01`, `SKU-78964-01`, `SKU-78965-01`, `SKU-78968-01`, `SKU-N/A` | `MiniMed Go` (all 120) | `MiniMed Go` (all 120) |
| `shortName` (second link) | **4** | 1 | `MMT-5420` | `Instinct™ Sensor` (all 4) | `null` (caller keeps raw `deviceModelAlias`) |
| raw code `t` (third link) | **0** | 0 | none | — | — |

**Per deployment/country group — identical shape in all four:**

| deployment | country | rows | `dataCalendar` | `shortName` | raw code |
|---|---|---:|---:|---:|---:|
| `carelink.minimed.com` | US | 31 | 30 | 1 (`MMT-5420`) | 0 |
| `carelink.minimed.eu` | US | 31 | 30 | 1 (`MMT-5420`) | 0 |
| `carelink.minimed.eu` | GB | 31 | 30 | 1 (`MMT-5420`) | 0 |
| `carelink.minimed.eu` | DE | 31 | 30 | 1 (`MMT-5420`) | 0 |

Distinct codes in the whole table: **31** (30 first-link codes + `MMT-5420`).

**Values in the table (OBSERVED):** `dataCalendar` is `MiniMed Go` on all 120 populated
rows and empty on the 4 `MMT-5420` rows; `shortName` is `Instinct Sensor` on 120 rows and
`Instinct™ Sensor` on the 4 `MMT-5420` rows.

## 5. Both fields set — and why it does not split the implementations

| reading | count | class |
|---|---:|---|
| rows with **both** `dataCalendar` and `shortName` populated | **120** (all 120 first-link rows) | OBSERVED (TSV re-measure) |
| of those, `dataCalendar` ≠ `shortName` in value | **120 of 120** (`MiniMed Go` vs `Instinct Sensor`) | OBSERVED (TSV re-measure) |
| of those, the two values equal | **0** | OBSERVED (TSV re-measure) |
| of those, the two implementations return different labels | **0** | SOURCE-OBSERVED (branch order, §2) |

**A both-set row does not split the two implementations.** Because `features.dataCalendar`
is the first link in **both** chains, a row with both fields populated returns
`dataCalendar` in the chunk and in the eager copy alike; the differing `shortName` is never
reached. The only rows on which the implementations differ are the **4** with `dataCalendar`
empty, all `MMT-5420`. This **corrects the parenthetical in the question** (`docs/11` BR),
which supposed that a both-set-and-different row "would also split the two
implementations": it does not, under the branch order area AU measured and area BJ carried
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md §5; source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §6].

**A negative counts and is reported as one:** no row has both set with equal values, no row
falls through to the raw code, `MMT-5420` is the only code in the `shortName` class, and no
both-set row splits the implementations.

## 6. Reproducing the counts (zero requests)

```python
import csv, collections
p = 'findings-log/2026-11-11-area-am-instinct-name-hunt/instinct-model-mapping.tsv'
rows = list(csv.DictReader(open(p, newline='', encoding='utf-8'), delimiter='\t'))
def branch(r):
    return 'dataCalendar' if r['dataCalendar'] else ('shortName' if r['shortName'] else 'raw-code')
print(len(rows), dict(collections.Counter(branch(r) for r in rows)))
both = [r for r in rows if r['dataCalendar'] and r['shortName']]
print(len(both), sum(r['dataCalendar'] != r['shortName'] for r in both))
```

Expected output: `124 {'dataCalendar': 120, 'shortName': 4}` then `120 120`. Assert the
sha256 (`aee3ec63…`, 14 526 B) before trusting the output.

## 7. Limits

- **Scope is the committed TSV only — the INSTINCT-filtered 124 rows.** AM's bodies carry
  **194 entries each** across five categories (`StandaloneCGM` 19, `InsulinDelivery` 14,
  `METER` 29, `SENSOR` 59, `PUMP` 73), so **31 of 194 entries per body** are in this table
  and **163 per body were never extracted**
  [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §The four documents].
  "0 rows fall through to the raw code" is a statement about these 124 rows, not about the
  full documents.
- **Unit is deployment/country rows, not independent documents.** The 4 `MMT-5420` rows are
  **two distinct documents served four ways**: the `US` document is byte-identical on
  `.com` and `.eu` (`f0efac1d…`) and `GB`/`DE` are byte-identical (`7f73c467…`)
  [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §The four documents].
  So the `shortName` class is one code in two documents, not four independent observations
  (`AGENTS.md` §2.1).
- **Blank cell is not proof of an absent key.** AM's `extract.py` maps an absent field to
  the empty string (`feat.get("dataCalendar", "")`, `v.get("shortName", "")`), so an
  absent key and an explicit `""` are indistinguishable in the table.
- **Static code reading, not execution.** Neither `mapDeviceModelName` was executed on a
  row; the labels are what the quoted expressions return given the quoted field values.
- **One snapshot.** A re-derived TSV at different bytes ends every count here.
- **No strength word used.** One source family for the branch order (the shipped client)
  and one for the table (AM's fetch of the vendor document, re-read from its committed TSV).

## 8. Assumptions (INFERRED)

- **Blank TSV cell = absent/empty JSON field** — inferred from AM's `extract.py` default as
  above; the JSON key itself is not re-read here.
- **A report segment's `deviceModel` is drawn from this mapping document**, and can be
  `MMT-5420` — area BJ's own INFERRED line; no live segment was observed by BJ or this pass
  [source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §6].
- **The chunk's `deviceModelConfig` is the whole mapping document** — AU §5 binds it to
  `this.userService.deviceModelMapping`; if it were a subset the population could differ.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| TSV is `sha256 aee3ec63…`, 14 526 B, 124 data rows, 12 columns | OBSERVED (re-measured) | `findings-log/2026-11-11-area-am-instinct-name-hunt/instinct-model-mapping.tsv` |
| The TSV is an INSTINCT-filtered extract (`family == INSTINCT` or `nstinct` in name); blank cells come from `.get(..., "")` | SOURCE-OBSERVED | `findings-log/2026-11-11-area-am-instinct-name-hunt/extract.py`; [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §Reproducing] |
| Chunk chain is `features.dataCalendar → shortName → t`; eager chain is `features.dataCalendar → null`; eager caller keeps `deviceModelAlias` when falsy | SOURCE-OBSERVED | [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md §5]; [source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §6] |
| 120 rows take `dataCalendar` (30 codes, label `MiniMed Go`) | OBSERVED (TSV re-measure) | `instinct-model-mapping.tsv` |
| 4 rows take `shortName`, all `MMT-5420`, label `Instinct™ Sensor` | OBSERVED (TSV re-measure) | `instinct-model-mapping.tsv` |
| 0 rows fall through to the raw code | OBSERVED (TSV re-measure; negative) | `instinct-model-mapping.tsv` |
| 120 rows have both fields set; all 120 differ in value; 0 equal; 0 split the implementations | OBSERVED (counts) + SOURCE-OBSERVED (no split, from branch order) | `instinct-model-mapping.tsv`; AU §5 |
| 4 `MMT-5420` rows are 2 distinct documents served across 4 deployment/country groups | SOURCE-OBSERVED | [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §The four documents] |
| Full committed documents hold 194 entries each (19/14/29/59/73); 163 per body outside this table | SOURCE-OBSERVED | [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §The four documents] |
| Chunk body digest `a0017511…` asserted from K/AU, not recomputed here | SOURCE-OBSERVED | [source: findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md §2] |
| A report segment's `deviceModel` is ever `MMT-5420` | INFERRED | BJ §6 assumption, not a live observation |
