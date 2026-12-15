# Area EJ — what the server-side `model-mapping` route returns for `MMT-1885` (2026-12-15)

**Verdict: POSITIVE on the document, NEGATIVE on the route's keying — the route answered 200 for a pump
code and returned the `GB` country document byte-for-byte, while that document does contain
`MMT-1885` as a `shortName`-only `PUMP` row.**

**Claim:** #397. · **Requests: 2 of a 2 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (two live anonymous GETs, one host, bodies parsed locally;
only derived facts and aggregate counts are recorded here, never the raw body).

---

## 0. Accounting, and the one deviation from the brief

**Requests: 2 of a 2 cap.** One host (`carelink.minimed.eu`), two cells. **Methods used: `GET`
only** — no `-X`, no `-d`, no POST, no OPTIONS, no wordlist, no DNS.

**Delay:** `sleep 2.7` inside the per-host `flock`, so the `≥ 2.5 s` same-host rule holds.
Kernel body-mtime gap **2.804 s**; `t_sent` gap 2.818 s; **1 gap, 0 under 2.5 s**.
`results.jsonl` holds 2 rows.

⚠ **Deviation, stated rather than smoothed: the brief authorised "2 authenticated GETs"; no
credential was sent.** Both ledger rows carry `"sent_headers": "(none)"`. The reason is evidence,
not preference: area AM records this exact route answering **200 with "no token, no cookie, no
authentication"** on `.com` and `.eu`
[source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md], and CN re-fetched two
cells anonymously on 2026-12-15
[source: findings-log/2026-12-15-area-cn-model-mapping-full/FINDINGS.md]. `AGENTS.md` §8 and §11
forbid sending a token or exchanging one; a cap is a ceiling, not a duty. The credential file named
in the brief was opened read-only only to establish what it holds (an OAuth bearer/refresh pair,
inspected by key name alone) — no value was read into the transcript, logged, or sent.
**Consequence for
interpretation:** every row here is an anonymous-request row. Whether an authenticated request to
the same path differs is **not** established by this pass.

## 1. The cells

| seq | request | status | bytes | body sha256 | class |
|---:|---|---:|---:|---|---|
| 1 | `GET` `/patient/configuration/system/model-mapping/MMT-1885` | **200** | 40,105 | `7f73c467c70ec571657c6d5b0b71d70a92330ddc5eba817ad2940345f1edf22c` | `application/json` |
| 2 | `GET` `/patient/configuration/system/model-mapping/GB` (**control**) | **200** | 40,105 | `7f73c467c70ec571657c6d5b0b71d70a92330ddc5eba817ad2940345f1edf22c` | `application/json` |

Both responses: `HTTP/2 200`, `application/json`, `cache-control: no-cache`, no `content-length`,
no `content-encoding`, `server: Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5` — the same
server string CN and AM recorded. `--compressed` was used throughout (`AGENTS.md` §7: this host
gzips unconditionally).

**The two bodies are byte-identical.** `sha256sum` and `cmp -s` both agree; the digest is the one
AM recorded for `…/GB` on `.eu` (seq 15) and CN re-recorded on 2026-12-15 (seq 2). So the control
reproduces its **pinned** value exactly, ~14 h after CN's cell — the `GB` document did not move
across the day.

## 2. What the route did with `MMT-1885` — the finding

**It returned the `GB` document, not a 404 and not a model-specific document.** The path segment
was a pump code in a slot the client fills with a **country** code: `getDeviceModelMapping(V)` is
called at byte 2165828 as `D.getDeviceModelMapping(y.code)` where `y` is the country store
[source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md]. **The EJ premise "the
version placeholder is the pump version" is therefore refuted** — the placeholder is a country
code, and a model code is not honoured as one.

**Two explanations survive this pass, and they are not separated by it (both INFERRED):**

- **(a) Unrecognised key → default country document.** The server does not validate the segment and
  falls back to the host's default market, which on `.eu` returns `GB`'s document.
- **(b) The segment is honoured only for valid country codes and otherwise ignored**, with the
  country resolved from request context (anonymous `.eu` request → `GB` default).

**What rules out "the segment is wholly ignored":** CN fetched `…/US` and `…/GB` on this same host
on the same UTC day and got **two different documents** — 39,157 B `f0efac1d…` vs 40,105 B
`7f73c467…`
[source: findings-log/2026-12-15-area-cn-model-mapping-full/FINDINGS.md]. A segment that were
ignored could not produce that pair. So (a) is the better-supported reading, and it is still
**INFERRED**: nothing in this pass distinguishes "default-country fallback" from "the host's market
default is `GB` and the segment was consulted and rejected".

**The methodological point, which outlives the cell:** **on this route, status and byte count are
not an oracle.** A pass that tested "does the mapping know code *X*" by sending `…/model-mapping/X`
and reading `200` + a 194-entry document would have concluded *yes* for a key the route never
resolved as a key. What discriminates is the **body's key set**, not the status line. This is
`AGENTS.md` §7's class ("establish whether the status code is an oracle before trusting it") on a
route where the 403 line is not uniform because there is no 403 at all.

## 3. Yes — the document contains `MMT-1885`, and it is a `shortName`-only row

The served document is a top-level object keyed by five categories (`StandaloneCGM`,
`InsulinDelivery`, `METER`, `SENSOR`, `PUMP`), **194 entries**, each a code → object map. The
subject row, verbatim:

```json
"MMT-1885": {
  "name": "MiniMed™ 780G",
  "shortName": "780G",
  "withSensor": [
    {"family": "INSTINCT", "maxValue": 400, "minValue": 50},
    {"family": "SIMPLERA", "maxValue": 400, "minValue": 50}
  ]
}
```

Under `PUMP`. **It carries no `features` key at all** — therefore **no
`features.dataCalendar`** — and it does carry `shortName`. By the branch order the client uses
(`features.dataCalendar` → `shortName` → raw), `MMT-1885` is a **`shortName`-only** row.

**Why that is the answer DO could not reach.** The eager `mapDeviceModelName` resolves
`mapping[code][deviceModel].features.dataCalendar || null` with **no `shortName` fallback**
[source: findings-log/2026-12-15-area-do-pumpmodelnumber-reader/FINDINGS.md]. For `MMT-1885` it
returns `null` and the caller keeps the raw alias; the chunk-`7187` re-implementation with the
`shortName` fallback renders **`780G`**. DO could only call that **INFERRED** because the mapping
is server-side; it is now **OBSERVED** for the `GB` document.

**The neighbourhood, and the client/server vocabulary gap:**

| key | `name` | `shortName` | `withSensor` |
|---|---|---|---|
| `MMT-1880`, `MMT-1881`, `MMT-1882` | `MiniMed™ 770G` | `770G` | — |
| `MMT-1883` | `MiniMed™ 670G` | `670G` | — |
| `MMT-1884`, `MMT-1884XCU`, `MMT-1885`, `MMT-1885XCE`, `MMT-1886`, `MMT-1886XCE`, `MMT-1886XCF` | `MiniMed™ 780G` | `780G` | `INSTINCT` + `SIMPLERA`, 50–400 both |

DO measured the client's static vocabulary stopping at **`MMT-1883`**, with `MMT-1885` at **0
occurrences in either patient artefact**
[source: findings-log/2026-12-15-area-do-pumpmodelnumber-reader/FINDINGS.md]. The served document
goes **three model numbers further** (`1884`, `1885`, `1886`) plus three suffixed forms
(`XCU`/`XCE`/`XCF`). So the client's clamp tables at offsets 44040/44139 (`He`, `Ne`) and the
served vocabulary are **not the same list**, and `MMT-1885` falls outside every static branch —
consistent with DO §5 item 2. The highest `MMT-` key in the whole document is `MMT-9117`.

## 4. The census reproduces CN on an independently fetched body

Re-derived offline from seq 1/2 (identical bodies), by the chunk's fallback order:

| Category | entries | `dataCalendar` | `shortName` | raw | carries `features` | carries `withSensor` |
|---|---:|---:|---:|---:|---:|---:|
| `StandaloneCGM` | 19 | 3 | 15 | 1 | 7 | 3 |
| `InsulinDelivery` | 14 | 14 | 0 | 0 | 14 | 0 |
| `METER` | 29 | 0 | 28 | 1 | 0 | 0 |
| `SENSOR` | 59 | 44 | 14 | 1 | 44 | 0 |
| `PUMP` | 73 | 4 | 68 | 1 | 4 | 13 |
| **Total** | **194** | **65** | **125** | **4** | **69** | **16** |

Class counts **65 / 125 / 4** and per-category entry counts **19 / 14 / 29 / 59 / 73** match CN's
`GB` census cell-for-cell, and AM's recorded class counts
[source: findings-log/2026-12-15-area-cn-model-mapping-full/FINDINGS.md]. The four `raw` entries are
the four `DEFAULT` placeholders, each carrying only `minValue`/`maxValue`/`webDashboardEnabled`/
`enable14DaysTir`/`enable30DaysTir` and no name field — as CN recorded.

**Note on independence (`AGENTS.md` §2.1):** this is the **same document** AM and CN already read,
re-fetched. It corroborates their digests and census; it is **not** an independent second source and
no strength word is used.

## 5. Limits, stated

- **`GB` only.** The `US` document was not fetched in this pass. AM recorded **53 of 194** entries
  differing between `US` and `GB`, **6 of them `PUMP`** — so `MMT-1885`'s presence, name or row
  shape in `US` is **not established here**, and this pass makes no claim about it.
- **One key value was tested** (`MMT-1885`). Whether the fallback behaviour of §2 is generic for any
  unrecognised segment, or specific to something about this literal, is **not** established. The
  discriminating third cell would be a **certainly-absent country literal** (e.g. `…/model-mapping/ZZ`)
  — a new candidate literal, so it needs a human to add it to the plan under §8, not this pass.
- **The route's validation shape is unknown.** This pass cannot say whether the server checks a
  2-character country shape, a known-code list, or nothing. §2 offers both readings.
- **Anonymous only**, per §0. Whether an authenticated request differs is unobserved.
- **Not claimed:** that a live patient segment ever carries `deviceModel: "MMT-1885"`; that the
  rendered client displays `780G` for it (the fallback order is read from recovered chunk source,
  not executed here); or that `US` carries the row.
- **The bodies are not committed.** They are byte-identical copies of a vendor name table; kept
  `0600` in scratch only, per `AGENTS.md` §7 ("facts only, captures never"). What is committed here
  is derived: two rows of `numbers.tsv`, the census, and one quoted row.

## 6. Evidence table

| Claim | Class | Source |
|---|---|---|
| 2 of a 2 cap, `GET` only, anonymous, one host, no header sent | OBSERVED | `results.jsonl` seq 1–2 (`sent_headers: (none)`); `run.log` |
| Same-host spacing: body-mtime gap 2.804 s, `t_sent` gap 2.818 s, 0 gaps under 2.5 s | OBSERVED | `results.jsonl` `body_mtime_ns`, `t_sent` |
| `…/model-mapping/MMT-1885` → 200, 40,105 B, `7f73c467…`, `application/json` | OBSERVED | `results.jsonl` seq 1; `headers/ej-mmt1885.h` |
| `…/model-mapping/GB` → 200, 40,105 B, `7f73c467…` — control reproduces AM seq 15 and CN seq 2 | OBSERVED | `results.jsonl` seq 2; AM and CN logs |
| The two bodies are byte-identical (`cmp -s`, equal sha256) | OBSERVED | `analyze.py` §1, exit 0 |
| Document shape: 5 categories, 194 entries, counts 19/14/29/59/73 | OBSERVED | `numbers.tsv` |
| Census 65 `dataCalendar` / 125 `shortName` / 4 raw, reproducing CN cell-for-cell | OBSERVED | `numbers.tsv`; assertion in `analyze.py` |
| `PUMP/MMT-1885` exists: `name` `MiniMed™ 780G`, `shortName` `780G`, `withSensor` two families 50–400 | OBSERVED | `numbers.tsv`; quoted row §3 |
| `MMT-1885` carries **no** `features` key, so no `features.dataCalendar` | OBSERVED | `analyze.py` (`has features.dataCalendar? False`, key list `name`/`shortName`/`withSensor`) |
| `MMT-1885XCE` also present; `1884`/`1885`/`1886` plus `XCU`/`XCE`/`XCF` all → `MiniMed™ 780G` | OBSERVED | `analyze.py` neighbourhood dump |
| Highest `MMT-` key in the document is `MMT-9117` | OBSERVED | `analyze.py` |
| The route is country-keyed, not model-keyed; a model code yields the `GB` document | OBSERVED (the response) | seq 1 vs seq 2, identical digest |
| Unrecognised key falls back to the default-country document, rather than the segment being ignored | **INFERRED** | Rules out "segment ignored" via CN's same-day `US` 39,157 B vs `GB` 40,105 B on the same host; assumes the fallback is country-default and not something specific to this literal |
| The EJ premise "the version placeholder is the pump version" | **REFUTED** | Call site at byte 2165828 passes `y.code` (country store), AM; plus seq 1 returning `GB`'s bytes |
| Eager `mapDeviceModelName` yields `null` for `MMT-1885`, chunk `7187` fallback renders `780G` | SOURCE-OBSERVED (branch order) + INFERRED (no execution) | DO; CN §4 |
| `US` carries `MMT-1885` the same way | **NOT ESTABLISHED** | Not fetched; AM recorded 53 US/GB diffs incl. 6 `PUMP` |

## 7. What this closes, and the successor it mints

**EJ closes on the document half and the route half, with the route half negative.** The mapping is
server-side and it **does** carry `MMT-1885`, as a `shortName`-only `PUMP` row with no
`dataCalendar`; and the route that serves it is **country**-keyed, so `…/model-mapping/MMT-1885` is
not a query about that model — it is a 200 carrying the default market's document.

**Successor FC — the fallback's shape.** Does `…/model-mapping/<certainly-absent-literal>` return the
same default document, and is that document the host's market default? Testable with **2 cells**
(`ZZ` and `US` on `.eu`) if a human adds `ZZ` as a bounded candidate. **Assumptions (INFERRED):**
that `ZZ` is not a country code in this namespace. **Non-duplicate:** CN counted branch classes
across two country documents; EJ tested a *non-country* literal and found the route does not reject
it; the successor is about the rejection path itself.

**Zero-request follow-on worth naming:** `MMT-1884`/`1885`/`1886` (`+XCE`/`XCF`/`XCU`) are in the
served document but absent from every client clamp table DO measured. Whether the client's
insulin-clamp branches at offsets 44040/44139 should have covered `1885` is a client-behaviour
question that belongs to the bridge, not to this repo (`AGENTS.md` §3).
