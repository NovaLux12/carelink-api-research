# Area BZ — does any committed capture or shipped client path supply a comma-bearing `sensorModel` value, with or without whitespace around the comma? (2026-12-15)

**Claim:** #318 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

## Verdict

**NEGATIVE — 0 comma-bearing `sensorModel` values in the committed corpus, and 0 with whitespace around the comma.** Across **4,748 git-tracked files** at commit `b7fecc9548f62532857a32ec446ebee0d7762446`, the token `sensorModel` occurs on **82 lines in 16 files**; every occurrence is a field-name mention, a source-code expression or literal, a schema/prose reference, an offset-ledger label, or a simulation reference — **none is a recorded value of the field**. **Wire values / capture records: 0.** **Comma-bearing values: 0.** **Leading-whitespace-before-comma: 0. Trailing-whitespace-after-comma: 0.** **Values with any whitespace on either side of a comma: 0.**

**A negative counts.** Zero comma-bearing values in the measured committed corpus retires BQ's display hazard *for that corpus*: no committed artefact shows a client being handed a value `split(",")` would drop. It does **not** generalise to uncommitted payloads, live responses, or runtime `configState.deviceModelMapping`, which remain unobserved.

**Not claimed:** that a real wire payload never carries a comma-bearing `sensorModel`; that any client rendered a device name; that the gitignored client bodies were re-read here (their committed static readings are BQ/BI's, not this pass's); or that zero occurrences in committed captures proves absence in the estate.

## 1. Scope, definitions and digest-asserted method

**Scope.** The committed corpus is every path returned by `git ls-files` at `b7fecc9548f62532857a32ec446ebee0d7762446` (4,748 files). Untracked and gitignored paths (`.loop/`, decompressed client bundles) are outside this census. Each file was read as raw bytes; any file with gzip magic (`0x1f 0x8b`) was also scanned decompressed. No network request was made.

**What counts as a committed `sensorModel` value.** A value is a literal string bound to a `sensorModel` field in a committed capture, ledger, record, config body or response body — e.g. a JSON/JSONL field `"sensorModel": "…"`, a body/header capture carrying that key and value, or a tabular record with the field as a named column and a value in its row. This census keeps four categories separate:

| Category | Counted as a value? | Why |
|---|---|---|
| Wire value / capture record | **Yes** | A recorded payload or ledger row states what the client was handed |
| Source-code literal / expression | **No** | `split(",")` and `"NO_SENSOR"` describe code paths and comparisons, not a payload (BQ §Verdict; BI §6) |
| Schema / field name | **No** | A field name proves the key exists, not its value |
| Prose / offset label / simulation input | **No** | Restatement, instrumentation label, or explicitly simulated string |

**Counting rules.** A value is comma-bearing if its string contains `,`. A whitespace-around-comma form is any match to `\s,` or `,\s` inside that value. A line is counted as a comma-expression mention if it contains both `sensorModel` and `split(",")` (including escaped/quoted renderings). All counts are over the exact bytes of the digest-asserted files below.

## 2. Census — every committed artefact that contains `sensorModel`

Digests are SHA-256 of the full file bytes read for this pass. `Lines` is the number of lines containing `sensorModel`; `Value rows` is the number of those lines binding a literal value to the field.

| Artefact (committed) | Bytes | SHA-256 | Lines | Category | Value rows |
|---|---:|---|---:|---|---:|
| `docs/01-hosts-and-estate.md` | 24 874 | `5eb96aac9a6004d3695fede3e37d34353bef6b1bb91261ca1fb2fe0d97faeb78` | 3 | prose / quoted code | 0 |
| `docs/05-devices-and-vocabulary.md` | 67 777 | `99fc8be7dcd4cb4cbd84b9604befb962dc66eece244373e1435cf273e8aeda3d` | 4 | prose / quoted code | 0 |
| `docs/11-suggested-research-areas.md` | 523 029 | `25df6d36fd6101cb1b81aba4fa4e92e8cef93704138a0d3be270f28f59651f05` | 9 | prose / area definition / closed rows | 0 |
| `findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md` | 6 536 | `4341b2dd805acab2f333f1062aaf0fa26e0d3233a50a94693bc084fdc808814a` | 1 | literal-count prose | 0 |
| `findings-log/2026-11-11-authenticated-account-empty/FINDINGS.md` | 7 895 | `f4e3f9f0e6d9a50b042e05987525477522238961d464dc93e505d95f02dd701e` | 1 | prose negative (field absent) | 0 |
| `findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md` | 16 330 | `30558233667b6ced40a4276138cdb16ff57c9ff3d75ececdcd0d1a73f8968996` | 4 | prose / quoted code | 0 |
| `findings-log/2026-12-05-bi-sku-truncation/FINDINGS.md` | 15 388 | `243dd03171277e0e49bf90e01d784232ba8b7f08942ef7b547ac3f842d62518a` | 13 | prose / quoted code | 0 |
| `findings-log/2026-12-05-bi-sku-truncation/trace-offsets.tsv` | 5 138 | `50cd8bd9423e9ad66c9774dfcce8d6f2bb798c603bc939ffdbee41a3aa313559` | 10 | offset-ledger labels | 0 |
| `findings-log/2026-12-05-bi-sku-truncation/trace.py` | 9 746 | `79a62eef5e3145dfbadea263039865601a1cca66ba1c6561ecfd5383de39635c` | 9 | source-code assertions | 0 |
| `findings-log/2026-12-06-area-bq-comma-trimming/FINDINGS.md` | 14 143 | `41567a2af9b04e59e2799739926ddacc0d3971899c75dcb4fed4d59654f1426f` | 13 | prose / quoted code / simulation table | 0 |
| `findings-log/2026-12-06-area-bq-comma-trimming/run.log` | 4 538 | `9fdcd2b5cd66525544a832eb5f976190f2daefe70d7a8e215f607b297a689e1a` | 2 | offset log | 0 |
| `findings-log/2026-12-06-area-bq-comma-trimming/simulate.py` | 12 221 | `e1362db97c9e84e7b0d37ad1a04f77223d0e1eefee898900cb7ec3a5c27a873b` | 6 | source-code assertions | 0 |
| `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md` | 25 017 | `34c3a22e8dc80695cae251eba4a9a166cce080509d34f680b58c8cf05f7f5940` | 4 | source snippet / sentinel prose | 0 |
| `findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md` | 63 708 | `515f5d1080e467548a2803b9c6e3d37236a4eae1c2e79e2fa00afe4ae7c06dfd` | 1 | field-name prose | 0 |
| `findings-log/probe-2026-10-08/recon/JSMAP-HUNT.md` | 20 441 | `b974ba68fb0b5ae3a0aa319fb7a9fd7d6a8f9af221c793069b1a87063023fdd0` | 1 | schema path `y.deviceDetails.sensorModel` | 0 |
| `findings-log/probe-2026-10-08/work/VALIDATION-RUNBOOK.md` | 4 013 | `355478bd356a06335c324218382fc3422ecf756ad97e25bb5f227b1a01845f91` | 1 | field-name checklist | 0 |
| **Total** | | **16 files** | **82** | | **0** |

**Corpus-format result.** `sensorModel` occurs in **0** committed `.json`, `.jsonl`, `.body`, `.b` or `.h` files — i.e. in no committed response capture, config body, header capture or ledger. The 16 files above are Markdown, Python, TSV and log artefacts only.

**Value table.** Every committed `sensorModel` *value* (artefact, `file:line` or ledger row, digest) — there are **none**:

| Value | Artefact | `file:line` / row | Digest | Comma? | Whitespace around comma? |
|---|---|---|---|---|---|
| *(none)* | — | — | — | — | — |

## 3. Classification of the 82 mentions

- **Wire values / capture records — 0.** No committed capture or ledger carries the `sensorModel` field with a value. The committed authenticated-account pass already recorded the field as absent from an empty account ([source: findings-log/2026-11-11-authenticated-account-empty/FINDINGS.md:77]).
- **Source-code literals and expressions — 21 lines mention the double-quoted literal `split(",")` alongside `sensorModel` (23 including two single-quote renderings in error strings)**, in `trace.py`, `simulate.py`, and quoted-code/prose lines. The `ai`/`u4` call expressions `(Qe?.sensorModel ?? "").split(",")` and `sensorModel.split(",")` are code paths, not payloads (BQ §2–§3; BI §3). The only quoted sentinel literal associated with the field is **`"NO_SENSOR"`** in the module-58964 display helper (`findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:236`; repeated at BI `FINDINGS.md:86`), compared with `!==` against the trimmed field; it carries **no comma**. The same line's `: ""` is a ternary fallback, not a captured value. **Literal `sensorModel` values in committed source: 0.**
- **Schema / field-name mentions** include `y.deviceDetails.sensorModel` (`findings-log/probe-2026-10-08/recon/JSMAP-HUNT.md:265`), the emitted-field census (`findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md:31`) and the runbook checklist (`…/VALIDATION-RUNBOOK.md:26`). None carries a value.
- **Simulation inputs, explicitly not wire values.** BQ's `simulate.py` and `simulation.tsv` contain **4 distinct comma-bearing input strings** — `SKU-78954-01,SKU-78960-01` (clean comma), `SKU-78954-01, SKU-78960-01` (space after comma), `SKU-78954-01 ,SKU-78960-01` (space before comma), `SKU-78954-01,SKU-78956-01` (claim pair) — labelled simulated in BQ §4 and not tied to any `sensorModel` field record. They are **not** counted as committed `sensorModel` values.
- **Prose restatements.** `docs/05-devices-and-vocabulary.md:147` and `docs/01-hosts-and-estate.md:297` already state that no committed capture shows the field's value; this census agrees with that negative over the whole tracked corpus.

## 4. Controls

| Control | Input | Result | Interpretation |
|---|---|---|---|
| Positive — token reader | `sensorModel` over 4,748 tracked files | 82 lines / 16 files | Token matching works; the zero value count is not a scanner failure |
| Positive — value extraction on a committed capture | `"deviceType": "Cosmos"` in `findings-log/2026-10-17-hcp-config-deployments/headers/k024-carelink-medtronic-com-pow.common.core.report.generation.b:241` (9 863 B, sha256 `b91b7cbd5aa82235da282f68796871f39f154e0d4a61db84718b23f4867583ce`) | 1 quoted field value extracted | A committed response/config body's key→value binding is detectable by the same reader |
| Negative — fabricated token | `sensorModelCommaProbeZ9Q` over all tracked files | 0 files / 0 lines | A fabricated token returns empty, not a fallback hit |
| Negative — value-binding with comma | regex `sensorModel["']?\s*[:=]\s*["'][^"']*,` | 0 lines | No comma-bearing literal is bound to the field anywhere in the tracked corpus |
| Clean-value note | `SKU-78960-01` (known clean 12-byte table key, no comma) | Present as a table key / simulation input, never as a `sensorModel` field value | There is **no committed clean `sensorModel` value** to use as a clean-value control; the value-bearing capture control above substitutes for it, and the clean key is distinguishable from a field record |

Because the positive controls fire, both negatives are misses (no such value) rather than lookup failures.

## 5. Evidence table

| Claim | Class | Source |
|---|---|---|
| 4,748 git-tracked files at commit `b7fecc9548f62532857a32ec446ebee0d7762446` scanned raw plus gunzip | OBSERVED (static corpus read) | `git ls-files`; file SHA-256 table in §2 |
| `sensorModel` occurs on 82 lines in 16 files; all 16 are `.md`/`.py`/`.tsv`/`.log`, none is a capture/ledger | OBSERVED (static corpus read) | §2 table; digest-asserted file bytes |
| 0 committed `sensorModel` field values; 0 comma-bearing; 0 whitespace-around-comma | OBSERVED (static corpus read) | §2 value table, §3; `sensorModel` token search over tracked files |
| 23 lines mention `split(",")` alongside `sensorModel`; these are code/prose, not values | OBSERVED (static corpus read) | §3; `trace.py`, `simulate.py`, BQ/BI/docs lines |
| `"NO_SENSOR"` is a compared sentinel literal, not a recorded field value | OBSERVED (static corpus read) + INFERRED label from code context | `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:236`; BI `FINDINGS.md:86` |
| BQ's 4 comma-bearing strings are simulated inputs | OBSERVED (committed simulation artefacts) | `findings-log/2026-12-06-area-bq-comma-trimming/simulate.py:57–63`; `simulation.tsv`; BQ §4 |
| A live/uncommitted payload never carries a comma-bearing `sensorModel` | **INFERRED, unobserved** | no committed capture holds the field's value; §Limits |

## 6. Request accounting

- **New requests: 0 of a 0 cap.**
- **`GET`: 0. `OPTIONS`: 0. `POST`: 0.** No token, no cookie, no authentication, no port scan, no DNS. The census opens only local git-tracked files; it does not open a socket.
- **`results.jsonl` is empty** (0 bytes, 0 rows) in the landing pass's directory; no request existed to record. This draft pass made no request and wrote no ledger.
- **Declared delay:** ≥ 2 s between requests to the same host (the repository's standing floor). The cap is 0, so **no request was sent and no gap exists to measure**; the declaration is recorded for parity with the gate's accounting shape, not as a measurement.
- **Spacing measured:** n/a — no requests.
- **The gate is not this pass's probe.** `research-gate.sh` re-runs the repository's pinned 05-public-config suite under the shared gate lock; those are CI's own GETs, not requests sent by area BZ, and the 0-of-0 cap counts only this pass's research activity.

## 7. Limits and assumptions

- **Corpus-scoped negative.** Only committed files at commit `b7fecc9…` were measured. Untracked drafts (`.loop/`), gitignored decompressed client bodies and any uncommitted owner captures are outside the census. The two client builds BQ/BI read are gitignored; this pass therefore relies on their committed quotations for the `split(",")` path and does not re-read those bodies.
- **No capture holds the field at all.** The zero is stronger than "no comma": no committed payload records `sensorModel` with any value, clean or comma-bearing. A clean-value control is consequently unavailable; the committed `deviceType` capture serves as the value-extraction positive control.
- **Assumptions (INFERRED):** that committed captures are representative of values a client receives (they are a sample, not the estate); that a captured field would have been recorded verbatim rather than normalised by an earlier harness (untestable here because no capture holds the field); and that a `split(",")` literal in client source is evidence of a code path, not of a payload.
- **What would change the verdict:** a committed or owner-supplied authenticated payload with a `sensorModel` value containing a comma — then its whitespace form decides whether the BQ resolver drop is a measured display risk.
