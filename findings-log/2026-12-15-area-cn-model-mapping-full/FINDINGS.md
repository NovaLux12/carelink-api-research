# Area CN — full `model-mapping/{US,GB}` documents: 65 `dataCalendar`, 125 `shortName`-only and 4 raw entries per 194; 124 non-INSTINCT entries take the `shortName` branch (2026-12-15)

**Claim:** #330 · **Date:** 2026-12-15 · **Requests: 2 of a 2 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated GETs, one source — this
pass; the JSON bodies were parsed locally and only aggregate counts are
recorded here).

## 0. Accounting

**Requests: 2 of a 2 cap.** One host (`carelink.minimed.eu`), two cells: `US`
and `GB` (DE is byte-identical to GB per area AM). GET only; no token, no
cookie, no wordlist. **Methods used: `GET` only.** **Delay:** the `≥ 2.5 s`
same-host floor is met by `sleep 2.7` inside the per-host `flock`; kernel
body-mtime gap **2.79 s**, **0 gaps under 2.5 s**. `results.jsonl` holds 2 rows.

## 1. The cells

| seq | request | status | bytes | body sha256 |
|---:|---|---:|---:|---|
| 1 | `GET` `/patient/configuration/system/model-mapping/US` | 200 | 39,157 | `f0efac1d2a97d092…` |
| 2 | `GET` `/patient/configuration/system/model-mapping/GB` | 200 | 40,105 | `7f73c467c70ec571…` |

Both digests and byte counts match area AM's recorded pairs
[source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md].
The two documents are top-level objects keyed by five categories
(`StandaloneCGM`, `InsulinDelivery`, `METER`, `SENSOR`, `PUMP`), 194 entries
each, and have identical class counts.

## 2. The branch census (every entry, both documents)

A row is counted by the chunk's fallback order: `features.dataCalendar`
(`dataCalendar`) → `shortName` (top-level field) → raw code (`raw`).

| Category | entries | `dataCalendar` | `shortName` | `raw` |
|---|---:|---:|---:|---:|
| `StandaloneCGM` | 19 | 3 | 15 | 1 |
| `InsulinDelivery` | 14 | 14 | 0 | 0 |
| `METER` | 29 | 0 | 28 | 1 |
| `SENSOR` | 59 | 44 | 14 | 1 |
| `PUMP` | 73 | 4 | 68 | 1 |
| **Total** | **194** | **65** | **125** | **4** |

By family: **INSTINCT** 31 entries — 30 `dataCalendar` + 1 `shortName`
(`MMT-5420`, the one row BR's INSTINCT slice flagged); **non-INSTINCT** 163
entries — 35 `dataCalendar`, **124 `shortName`**, 4 `raw`. The four `raw`
entries are the `DEFAULT` placeholder keys (one per category), each carrying
only `minValue`/`maxValue`/`webDashboardEnabled`/`enable14DaysTir`/
`enable30DaysTir` and no `name` or `shortName`. The US and GB documents carry
identical key sets in every category (194 entries each; set equality holds in
all five categories), and identical counts in every cell.

## 3. Result

**Yes — non-INSTINCT entries without `features.dataCalendar` are the majority,
and most of them reach the `shortName` branch.** 125 of 194 entries per
document rely on `shortName` because `features.dataCalendar` is absent: 68 of
73 `PUMP` entries, 28 of 29 `METER` entries, 15 of 19 `StandaloneCGM` entries
and 14 of 59 `SENSOR` entries. On the eager path (which reads only
`features.dataCalendar`) these 125 entries would yield `null`; the chunk's
`shortName` fallback is what gives them a label. The remaining four entries
(`DEFAULT`) have neither field and would fall to the raw code in the chunk —
none of the four carries a display name. A reading of the chunk's own lookup
that treats `shortName` as an INSTINCT-only corner would be wrong: it is the
dominant branch outside `InsulinDelivery`.

## 4. Limits and assumptions (INFERRED)

- US and GB are the two distinct documents read here (AM recorded DE identical
  to GB by digest); only these two were requested in this pass.
- The branch order is taken from the recovered chunk source cited in area BR,
  not re-verified by executing the bundle here; no rendered page was observed.
- The census counts JSON values; whether a live segment's `deviceModel` ever
  carries a `DEFAULT` key or one of the 124 codes is unobserved.
- One source; no strength word is used.

## 5. Successor

**CZ — Does any live patient `deviceModel` hit the non-INSTINCT
`shortName`-only class (a pump, meter or CGM code), and does the rendered
client show its `shortName` where the eager path returns `null`?** What is
comparable: CN counted branch classes statically across both documents.
Blocker: an authenticated patient payload or live rendered segment for one
such code. Closes when at least one non-INSTINCT `shortName`-only code is
observed along with the label the chunk renders and the eager `null`, or the
question is retired. **Assumptions (INFERRED):** that the eager and chunk
lookups read the same two fields in the same order. **Non-duplicate:** BR
measured the INSTINCT family's rows only; AM identified the INSTINCT document;
CN is the full 194-entry, non-INSTINCT branch census and asks what those
entries do on a live path.
