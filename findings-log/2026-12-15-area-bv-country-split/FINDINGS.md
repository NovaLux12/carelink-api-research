# Area BV — does the 109/99 country-count split in the discovery document track the host or the base? (2026-12-15)

**Claim:** #317 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Evidence class: OBSERVED** for the values re-read from committed harness ledgers and per-cell structure tables (those records were written at live-response time; this pass sent no request); **INFERRED** for every reading of what the split tracks.

## 0. Accounting — zero requests

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no fetch, no token exchange, no browser session, no network of any kind. This is a re-read of files committed before the pass began. **Methods used: none.** The `≥ 2 s` inter-request floor is satisfied vacuously — there were no requests to space. No `results.jsonl` is created by a zero-request pass: the population is the ledgers and structure tables already in `findings-log/`.

## 1. Counting rule and population, stated before the count

**Counting rule.** One item is **one committed discovery response `(pass, seq)`** to the path shape `/connect/carepartner/<base>/discover/android/<tail>` whose committed record carries an integer country count. A count is admitted only from a committed harness projection that computed `len(supportedCountries)`; a prose count with no per-cell committed record is not admitted.

- **Source precedence.** (a) the pass's `results.jsonl` row field `document.n_supported_countries` or `structure.n_ctry`; else (b) a committed `structure.txt` per-cell `ctry` column derived by that pass's own `structure.py` from its captured bodies. Only area AA's ledger lacks the count field, so its 14 `200` cells are admitted from its committed `structure.txt`; its 6 `403` cells have no document and are excluded.
- **Excluded, not counted as zero:** `403` cells with no document (AA seq 1/7/8/9/10/11; AE seq 1/10; BE seq 7/8/13/14), BE seq 1–2 whose body projection was lost (the harness records `document: null`), prose-only counts in `FINDINGS.md` that no per-cell ledger/structure record carries, and area `2026-10-17-discover-3host-matrix` whose `results.jsonl` has no country-count field (its one prose `supportedCountries = 76` is not a per-cell record).
- **Host resolution.** Host is taken from the harness's own record, not from a filename prefix: the row's `host` field, cross-checked against the `url` netloc; **0 mismatches across all 55 `results.jsonl` rows**. For area AA's `structure.txt`, the host column was checked against the same pass's `results.jsonl` row `host` and `url` netloc, and against the route segment asserted in its `FINDINGS.md`; 14/14 agree.
- **Resulting population:** **69 committed cell records** from 6 pass logs — **55** from `results.jsonl` rows plus **14** from area AA `structure.txt`. They cover **54 distinct `(host, base, tail)` triples**; the 15 extra records are re-reads of an already recorded cell (kept as separate observations, not deduplicated). Repeated records of the same `(host, base, tail)` agree on the count: **0 disagreements among the 15 re-reads**.

## 2. Projection equivalence check

All admitted counts are the length of the JSON array `supportedCountries`, computed at send time (or from the captured body in AA's structure pass):

| Pass | Where the count is stored | Definition in its harness |
|---|---|---|
| AA `2026-10-17-area-aa-appversion-axis` | `structure.txt` per-cell `ctry` | `structure.py:64` — `len(doc["supportedCountries"])` |
| AE `2026-11-10-area-ae-appversion-tail` | `results.jsonl` `structure.n_ctry` | `probe.sh:164` — `len(doc.get("supportedCountries", []))` |
| AH `2026-11-10-area-ah-discovery-4x` | `results.jsonl` `document.n_supported_countries` | `probe.sh:128` — `len(doc.get('supportedCountries') or [])` |
| AO `2026-11-11-area-ao-adr-pin-guard` | `results.jsonl` `document.n_supported_countries` | `probe.sh:137` — `len(doc.get('supportedCountries') or [])` |
| BE `2026-12-05-be-sso-base-axis` | `results.jsonl` `document.n_supported_countries` | `probe.sh:157` — `len(d.get('supportedCountries') or [])`; `reconstruct.py:112` carries the same value into the rebuilt rows |
| BN `2026-12-06-area-bn-v11-literal` | `results.jsonl` `document.n_supported_countries` | `probe.sh:170` — `len(d.get('supportedCountries') or [])` |

The field name differs (`n_ctry` vs `n_supported_countries`) but the derivation is the same length of the same server array, so the counts are comparable. Each definition is a citation to the committed pass file; see the evidence table for paths.

## 3. Census — every committed discovery cell carrying a country count

Rows 1–14 are from `[source: findings-log/2026-10-17-area-aa-appversion-axis/structure.txt]`; rows 15–69 are from the named pass's `results.jsonl` at the stated `seq`.

| # | pass (log dir) | seq | host | base | tail | bytes | count | projection |
|---:|---|---:|---|---|---|---:|---:|---|
| 1 | `2026-10-17-area-aa-appversion-axis` | 2 | `clcloud.minimed.com` | `v11` | `3.6` | 18105 | **99** | structure.txt |
| 2 | `2026-10-17-area-aa-appversion-axis` | 3 | `clcloud.minimed.com` | `v13` | `3.5` | 20256 | **109** | structure.txt |
| 3 | `2026-10-17-area-aa-appversion-axis` | 4 | `clcloud.minimed.com` | `v13` | `3.6` | 20256 | **109** | structure.txt |
| 4 | `2026-10-17-area-aa-appversion-axis` | 5 | `clcloud.minimed.com` | `v13` | `3.9` | 18105 | **99** | structure.txt |
| 5 | `2026-10-17-area-aa-appversion-axis` | 6 | `clcloud.minimed.com` | `v13` | `absent-probe-871` | 18118 | **99** | structure.txt |
| 6 | `2026-10-17-area-aa-appversion-axis` | 12 | `clcloud-trials.minimed.com` | `v11` | `3.6` | 20345 | **109** | structure.txt |
| 7 | `2026-10-17-area-aa-appversion-axis` | 13 | `clcloud-trials.minimed.com` | `v13` | `3.5` | 20256 | **109** | structure.txt |
| 8 | `2026-10-17-area-aa-appversion-axis` | 14 | `clcloud-trials.minimed.com` | `v13` | `3.6` | 20256 | **109** | structure.txt |
| 9 | `2026-10-17-area-aa-appversion-axis` | 15 | `clcloud-trials.minimed.com` | `v13` | `3.9` | 16369 | **76** | structure.txt |
| 10 | `2026-10-17-area-aa-appversion-axis` | 16 | `clcloud-trials.minimed.com` | `v13` | `absent-probe-871` | 16382 | **76** | structure.txt |
| 11 | `2026-10-17-area-aa-appversion-axis` | 17 | `clcloud-trials.minimed.com` | `v6` | `3.5` | 10053 | **76** | structure.txt |
| 12 | `2026-10-17-area-aa-appversion-axis` | 18 | `clcloud-trials.minimed.com` | `v6` | `3.6` | 10053 | **76** | structure.txt |
| 13 | `2026-10-17-area-aa-appversion-axis` | 19 | `clcloud-trials.minimed.com` | `v6` | `3.9` | 10053 | **76** | structure.txt |
| 14 | `2026-10-17-area-aa-appversion-axis` | 20 | `clcloud-trials.minimed.com` | `v6` | `absent-probe-871` | 10066 | **76** | structure.txt |
| 15 | `2026-11-10-area-ae-appversion-tail` | 2 | `clcloud.minimed.com` | `v11` | `3.6` | 18105 | **99** | results.jsonl |
| 16 | `2026-11-10-area-ae-appversion-tail` | 3 | `clcloud.minimed.com` | `v13` | `3.61` | 18106 | **99** | results.jsonl |
| 17 | `2026-11-10-area-ae-appversion-tail` | 4 | `clcloud.minimed.com` | `v13` | `3.65` | 18106 | **99** | results.jsonl |
| 18 | `2026-11-10-area-ae-appversion-tail` | 5 | `clcloud.minimed.com` | `v13` | `3.7` | 20256 | **109** | results.jsonl |
| 19 | `2026-11-10-area-ae-appversion-tail` | 6 | `clcloud.minimed.com` | `v13` | `3.75` | 18106 | **99** | results.jsonl |
| 20 | `2026-11-10-area-ae-appversion-tail` | 7 | `clcloud.minimed.com` | `v13` | `3.8` | 20256 | **109** | results.jsonl |
| 21 | `2026-11-10-area-ae-appversion-tail` | 8 | `clcloud.minimed.com` | `v13` | `3.85` | 18106 | **99** | results.jsonl |
| 22 | `2026-11-10-area-ae-appversion-tail` | 9 | `clcloud.minimed.com` | `v13` | `3.89` | 18106 | **99** | results.jsonl |
| 23 | `2026-11-10-area-ae-appversion-tail` | 11 | `clcloud-trials.minimed.com` | `v11` | `3.6` | 20345 | **109** | results.jsonl |
| 24 | `2026-11-10-area-ae-appversion-tail` | 12 | `clcloud-trials.minimed.com` | `v13` | `3.61` | 16370 | **76** | results.jsonl |
| 25 | `2026-11-10-area-ae-appversion-tail` | 13 | `clcloud-trials.minimed.com` | `v13` | `3.65` | 16370 | **76** | results.jsonl |
| 26 | `2026-11-10-area-ae-appversion-tail` | 14 | `clcloud-trials.minimed.com` | `v13` | `3.7` | 20256 | **109** | results.jsonl |
| 27 | `2026-11-10-area-ae-appversion-tail` | 15 | `clcloud-trials.minimed.com` | `v13` | `3.75` | 16370 | **76** | results.jsonl |
| 28 | `2026-11-10-area-ae-appversion-tail` | 16 | `clcloud-trials.minimed.com` | `v13` | `3.8` | 20256 | **109** | results.jsonl |
| 29 | `2026-11-10-area-ae-appversion-tail` | 17 | `clcloud-trials.minimed.com` | `v13` | `3.85` | 16370 | **76** | results.jsonl |
| 30 | `2026-11-10-area-ae-appversion-tail` | 18 | `clcloud-trials.minimed.com` | `v13` | `3.89` | 16370 | **76** | results.jsonl |
| 31 | `2026-11-10-area-ah-discovery-4x` | 1 | `clcloud.minimed.com` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 32 | `2026-11-10-area-ah-discovery-4x` | 2 | `clcloud.minimed.com` | `v13` | `zz-absent-8713` | 18116 | **99** | results.jsonl |
| 33 | `2026-11-10-area-ah-discovery-4x` | 3 | `clcloud.minimed.com` | `v13` | `4.0` | 18105 | **99** | results.jsonl |
| 34 | `2026-11-10-area-ah-discovery-4x` | 4 | `clcloud.minimed.com` | `v13` | `4.1` | 18105 | **99** | results.jsonl |
| 35 | `2026-11-10-area-ah-discovery-4x` | 5 | `clcloud.minimed.com` | `v13` | `4.2` | 18105 | **99** | results.jsonl |
| 36 | `2026-11-10-area-ah-discovery-4x` | 6 | `clcloud.minimed.com` | `v13` | `5.0` | 18105 | **99** | results.jsonl |
| 37 | `2026-11-10-area-ah-discovery-4x` | 7 | `clcloud-trials.minimed.com` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 38 | `2026-11-10-area-ah-discovery-4x` | 8 | `clcloud-trials.minimed.com` | `v13` | `zz-absent-8713` | 16380 | **76** | results.jsonl |
| 39 | `2026-11-10-area-ah-discovery-4x` | 9 | `clcloud-trials.minimed.com` | `v13` | `4.0` | 16369 | **76** | results.jsonl |
| 40 | `2026-11-10-area-ah-discovery-4x` | 10 | `clcloud-trials.minimed.com` | `v13` | `4.1` | 16369 | **76** | results.jsonl |
| 41 | `2026-11-10-area-ah-discovery-4x` | 11 | `clcloud-trials.minimed.com` | `v13` | `4.2` | 16369 | **76** | results.jsonl |
| 42 | `2026-11-10-area-ah-discovery-4x` | 12 | `clcloud-trials.minimed.com` | `v13` | `5.0` | 16369 | **76** | results.jsonl |
| 43 | `2026-11-10-area-ah-discovery-4x` | 13 | `clcloud.minimed.com` | `v13` | `3.4` | 19283 | **109** | results.jsonl |
| 44 | `2026-11-10-area-ah-discovery-4x` | 14 | `clcloud-trials.minimed.com` | `v13` | `3.4` | 19283 | **109** | results.jsonl |
| 45 | `2026-11-10-area-ah-discovery-4x` | 15 | `clcloud.minimed.com` | `v13` | `99.99` | 18107 | **99** | results.jsonl |
| 46 | `2026-11-10-area-ah-discovery-4x` | 16 | `clcloud-trials.minimed.com` | `v13` | `99.99` | 16371 | **76** | results.jsonl |
| 47 | `2026-11-11-area-ao-adr-pin-guard` | 1 | `clcloud.minimed.com` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 48 | `2026-11-11-area-ao-adr-pin-guard` | 2 | `clcloud.minimed.com` | `v13` | `zz-ao-absent-3141` | 18119 | **99** | results.jsonl |
| 49 | `2026-11-11-area-ao-adr-pin-guard` | 3 | `clcloud.minimed.com` | `v13` | `3.5` | 20256 | **109** | results.jsonl |
| 50 | `2026-11-11-area-ao-adr-pin-guard` | 4 | `clcloud.minimed.com` | `v13` | `3.7` | 20256 | **109** | results.jsonl |
| 51 | `2026-11-11-area-ao-adr-pin-guard` | 5 | `clcloud.minimed.com` | `v13` | `3.8` | 20256 | **109** | results.jsonl |
| 52 | `2026-11-11-area-ao-adr-pin-guard` | 6 | `clcloud.minimed.com` | `v13` | `3.9` | 18105 | **99** | results.jsonl |
| 53 | `2026-11-11-area-ao-adr-pin-guard` | 7 | `clcloud.minimed.com` | `v13` | `3.10` | 18106 | **99** | results.jsonl |
| 54 | `2026-11-11-area-ao-adr-pin-guard` | 8 | `clcloud.minimed.eu` | `v13` | `3.5` | 20256 | **109** | results.jsonl |
| 55 | `2026-11-11-area-ao-adr-pin-guard` | 9 | `clcloud.minimed.eu` | `v13` | `3.7` | 20256 | **109** | results.jsonl |
| 56 | `2026-11-11-area-ao-adr-pin-guard` | 10 | `clcloud.minimed.eu` | `v13` | `3.8` | 20256 | **109** | results.jsonl |
| 57 | `2026-11-11-area-ao-adr-pin-guard` | 11 | `clcloud.minimed.eu` | `v13` | `3.9` | 18105 | **99** | results.jsonl |
| 58 | `2026-11-11-area-ao-adr-pin-guard` | 12 | `clcloud.minimed.eu` | `v13` | `3.10` | 18106 | **99** | results.jsonl |
| 59 | `2026-12-05-be-sso-base-axis` | 3 | `clcloud.minimed.com` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 60 | `2026-12-05-be-sso-base-axis` | 4 | `clcloud.minimed.com` | `v13` | `3.9` | 18105 | **99** | results.jsonl |
| 61 | `2026-12-05-be-sso-base-axis` | 5 | `clcloud.minimed.com` | `v11` | `3.6` | 18105 | **99** | results.jsonl |
| 62 | `2026-12-05-be-sso-base-axis` | 6 | `clcloud.minimed.com` | `v11` | `3.9` | 18105 | **99** | results.jsonl |
| 63 | `2026-12-05-be-sso-base-axis` | 9 | `clcloud.minimed.eu` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 64 | `2026-12-05-be-sso-base-axis` | 10 | `clcloud.minimed.eu` | `v13` | `3.9` | 18105 | **99** | results.jsonl |
| 65 | `2026-12-05-be-sso-base-axis` | 11 | `clcloud.minimed.eu` | `v11` | `3.6` | 20345 | **109** | results.jsonl |
| 66 | `2026-12-05-be-sso-base-axis` | 12 | `clcloud.minimed.eu` | `v11` | `3.9` | 18105 | **99** | results.jsonl |
| 67 | `2026-12-06-area-bn-v11-literal` | 1 | `clcloud.minimed.eu` | `v13` | `3.6` | 20256 | **109** | results.jsonl |
| 68 | `2026-12-06-area-bn-v11-literal` | 2 | `clcloud.minimed.eu` | `v13` | `zz-bn3-absent-3141` | 18120 | **99** | results.jsonl |
| 69 | `2026-12-06-area-bn-v11-literal` | 3 | `clcloud.minimed.eu` | `v11` | `3.6` | 20345 | **109** | results.jsonl |

## 4. Controls and cross-checks

- **Positive control — a cell whose count is recorded in more than one pass.** `clcloud.minimed.com` `v13` `3.6` (20256 B) is **109** in AA seq 4 (`structure.txt`), AH seq 1, AO seq 1 and BE seq 3 — four records of the same cell, all agreeing. `clcloud.minimed.eu` `v13` `3.6` is **109** in BE seq 9 and BN seq 1; `clcloud.minimed.com` `v11` `3.6` (18105 B) is **99** in AA seq 2, AE seq 2 and BE seq 5. These are re-reads by the same repository/author, so this is one source stated repeatedly, not independent corroboration (`AGENTS.md` §2.1); the agreement is coherence, not multiplicity.
- **Negative control — fabricated tail still returns a count from the fallback class.** The certainly-absent / fabricated tails are not rejected with an error in these passes: AH `zz-absent-8713` returns 200 with **99** (`.com`, seq 2) and **76** (`-trials`, seq 8); AO `zz-ao-absent-3141` returns **99** (seq 2); BN `zz-bn3-absent-3141` returns **99** (seq 2); AA `absent-probe-871` returns **99** (`.com`, seq 6) and **76** (`-trials`, seq 16). Thus a `200` count is a property of the returned document, not of the tail being valid, and a `200` does not imply 109. This also shows why the 109/99 split cannot be read from status.
- **Negative control — no-document cells.** Every `403` discovery cell in the population candidates has no document and carries no count (AA seq 1/7–11; AE seq 1/10; BE seq 7/8/13/14). These are excluded, not imputed as zero; the census totals therefore describe count-bearing answers only.
- **Stability control.** The 15 duplicate `(host, base, tail)` records span dates 2026-10-17 through 2026-12-06 and all agree with their earlier records (0 disagreements), so no cell changed count between passes.

## 5. Host-vs-base test — the actual disagreements

**Same `(base, tail)`, different hosts:**

| base | tail | `clcloud.minimed.com` | `clcloud.minimed.eu` | `clcloud-trials.minimed.com` | result |
|---|---|---|---|---|---|
| `v11` | `3.6` | **99** | **109** | **109** | **host disagreement** |
| `v13` | `3.9` | 99 | 99 | 76 | host disagreement (99 vs 76) |
| `v13` | `3.5` | 109 | 109 | 109 | agree |
| `v13` | `3.7` | 109 | 109 | 109 | agree |
| `v13` | `3.8` | 109 | 109 | 109 | agree |
| `v13` | `3.6` | 109 | 109 | 109 | agree (all three) |
| `v13` | `3.4` | 109 | — | 109 | agree |
| `v13` | `3.61/3.65/3.75/3.85/3.89` | 99 | — | 76 | host disagreement (99 vs 76) |
| `v13` | `4.0/4.1/4.2/5.0` | 99 | — | 76 | host disagreement (99 vs 76) |
| `v13` | `absent-probe-871` / `zz-absent-8713` / `99.99` | 99 | — | 76 | host disagreement (99 vs 76) |

**Same `(host, tail)`, different bases:**

| host | tail | `v11` | `v13` | `v6` | result |
|---|---|---|---|---|---|
| `clcloud.minimed.com` | `3.6` | **99** | **109** | — | **base disagreement** |
| `clcloud.minimed.com` | `3.9` | 99 | 99 | — | agree |
| `clcloud.minimed.eu` | `3.6` | 109 | 109 | — | agree (no base difference at this cell) |
| `clcloud-trials.minimed.com` | `3.6` | 109 | 109 | 76 | base disagreement (v13/v11 109 vs v6 76) |
| `clcloud-trials.minimed.com` | `3.5` | — | 109 | 76 | base disagreement |

**The counts follow the selected document class, not either axis alone.** The 109-count answers are the 3-entry current document (20256 B at `v13`; 20345 B at `v11` on `.eu`/`-trials`; 19283 B at `3.4`). The 99-count answers are the 2-entry legacy document on `.com`/`.eu` (18105–18120 B; 10053 B is the separate `-trials` `v6` family); the 76-count answers are the same 2-entry legacy class on `-trials` (16369–16382 B, and 10053 B at `v6`). So within the legacy class the count is itself host-split — **99 on `.com`/`.eu`, 76 on `-trials`** — while the current class is 109 on all three hosts.

## 6. Verdict

**Neither axis alone — the 109/99 split is a joint `(host, base, tail)` selection of the document class.**

- At `(v11, 3.6)` the split is **host-scoped**: `.com` returns the 2-entry legacy document with **99** (18105 B) while `.eu` and `-trials` return the 3-entry current document with **109** (20345 B). A pure base reading fails here.
- At `(.com, 3.6)` the split is **base-scoped**: `v13` returns the 3-entry document with **109** (20256 B) while `v11` returns the legacy 2-entry document with **99** (18105 B). A pure host reading fails here.
- At `.eu` `3.6` both bases return **109**; at `v13` the tail also selects the class (`3.5`/`3.6`/`3.7`/`3.8` → 109; `3.9` and the fallbacks → 99 on `.com`/`.eu` and 76 on `-trials`).
- Therefore the honest close is: **the count is a property of whichever document class the server selects; the class is a table keyed by `(host, base, tail)`, and the 109/99 difference is host-scoped at one cell and base-scoped at another, with a further 99/76 host split inside the legacy class.** Neither "host" nor "base" answers the area question alone. The 109/99 framing inherited from the area also omits the **76** observed on `-trials` for the legacy class.

No request was sent and no value moved; the area closes on committed records, with the counting rule and population stated above.

## 7. Limits and assumptions

- **INFERRED, not observed here:** that `supportedCountries` count is a stable property of the served document over time. The committed records span 2026-10-17 to 2026-12-06 and agree where they repeat, but a rollout between passes cannot be excluded from records alone.
- **Counts, not membership.** Every number is `len(supportedCountries)`; no committed raw body lets this pass compare the country *lists* (whether 99 is a subset of 109, or how 76 differs from 99). That is not claimed.
- **Population is the committed corpus.** 69 cell records / 54 distinct triples from six committed pass logs. No claim about unprobed hosts, unprobed tails, or the vendor's full estate; `.eu` in particular was only measured at `v13`/`v11` `3.6` and `3.9` by BE/AO/BN.
- **Projection assumption verified, not assumed:** all admitted counts come from `len(supportedCountries)`; no count is taken from prose. Area AA's 14 cells are in the population through its committed `structure.txt`, because its `results.jsonl` does not project a count; a reader who admits only `results.jsonl` rows gets 55 of the 69. The verdict is unchanged by either population: the 55-row subset still contains the `(v11, 3.6)` host split and the `(.com, 3.6)` base split.
- **One source.** All records are from this repository's own passes; cross-pass matches are re-reads, not independent corroboration. No strength word (`independently`, `corroborated`, `confirms`, `double-sourced`) is used.
- **No pin added.** This is a zero-request offline census; no regression-suite value changed and no pin is proposed.

## 8. Evidence table

| # | Claim | Class | Source |
|---|---|---|---|
| 1 | Population is 69 committed count-bearing discovery cell records (55 `results.jsonl` rows + 14 AA `structure.txt` cells), 54 distinct `(host, base, tail)` triples, 0 repeated-triple disagreements | OBSERVED (offline census of committed files) | this document §1, §3; `findings-log/2026-10-17-area-aa-appversion-axis/structure.txt`; the five `results.jsonl` files named in §3 |
| 2 | All admitted counts are `len(supportedCountries)` from the pass harnesses, not prose | OBSERVED (committed harness source) | AA `structure.py:64`; AE `probe.sh:164`; AH `probe.sh:128`; AO `probe.sh:137`; BE `probe.sh:157`; BN `probe.sh:170` |
| 3 | Host resolved from harness row (`host`/`url`), 0 mismatches | OBSERVED (offline check) | §1; the five committed `results.jsonl` files |
| 4 | At `(v11, 3.6)` hosts disagree: `.com` 99 / `.eu` 109 / `-trials` 109 | OBSERVED (committed ledger records) | BE seq 5, 11; BN seq 3; AE seq 2, 11; AA seq 2, 12 |
| 5 | At `(.com, 3.6)` bases disagree: `v13` 109 vs `v11` 99 | OBSERVED (committed ledger records) | AA seq 4, 2; BE seq 3, 5; AE seq 2; AH seq 1; AO seq 1 |
| 6 | At `.eu` `3.6`, `v13` and `v11` both 109 (no base disagreement there) | OBSERVED (committed ledger records) | BE seq 9, 11; BN seq 1, 3 |
| 7 | The legacy class splits 99 (`.com`/`.eu`) vs 76 (`-trials`), while the current class is 109 on all three hosts | OBSERVED (committed ledger records) | AA `structure.txt`; AE/ AH/AO/BE/BN rows in §3 |
| 8 | The split follows the selected document class, selected jointly by `(host, base, tail)`; neither axis alone | INFERRED | §5; the refuting cells are OBSERVED |
| 9 | Count is not status-gated: fabricated/absent tails return 200 with legacy counts (99/76), and `403` cells carry no count | OBSERVED (committed ledger records) | AH seq 2, 8; AO seq 2; BN seq 2; AA seq 6, 16; excluded rows named §1 |
| 10 | One source throughout; no independence claim | INFERRED (audit conclusion about source identity) | `AGENTS.md` §2.1; §7 |
