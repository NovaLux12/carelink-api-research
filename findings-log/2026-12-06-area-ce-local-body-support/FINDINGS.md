# CE support — digest-asserted census over the two LOCAL client bodies (2026-12-06)

**Claim:** #298 · **Date:** 2026-12-06 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Evidence class: OBSERVED-of-local-artifact.** Both artefacts are uncommitted local
client bundle bodies. The census is an OBSERVED fact about those bytes, not an
OBSERVED fact about vendor behaviour, a live response, or a committed artefact.
Client-code facts are SOURCE-OBSERVED in the sense used in area CD's log; every
runtime reading is INFERRED. **This pass does not close area CE** — CE's close
condition requires a census over *committed* bodies, and repo rules forbid
committing raw captures.

## 0. Accounting, stated before the finding

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no
fetch, no token exchange, no browser session and no network of any kind. This is
analysis of two local files that existed before the pass began. **Methods used:
none.** **Delay:** the `≥ 2 s` inter-request floor is satisfied vacuously —
there were no requests to space. No `results.jsonl` by design: a zero-request
pass has no ledger row. The gate's pinned 05 suite re-runs separately under the
serial lock and is not part of this pass's cap.

## 1. Artefacts asserted before any content was read

`census.py` computes sha256 and byte count first and exits 4 on mismatch; the
recorded output is in `census.txt`. Both assertions reproduced exactly.

| Body (uncommitted, `.loop/av-assets/`) | sha256 (full) | bytes |
|---|---|---:|
| `patient-main.js` | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | 3,417,255 |
| `6746.c6795ff7e9ff468d.js` | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | 101,594 |

If either digest moves, the classification is void and the tokens must be
re-derived. Both bodies are one physical line, so offsets below are byte
offsets, not line numbers. No body, capture or Evidence file is committed.

## 2. Counting rule and controls

Literal byte-token counts (`bytes.find`, overlapping-safe), not semantic graph
queries. A token hit proves presence, not meaning — the failure mode recorded
in AGENTS.md §6 item 2. Classification of a hit as enum-only or as a read is
by quoting the surrounding bytes, not by inference from the count.

**Positive control:** `unfilteredEventMarkers` = **7** raw hits in the chunk
(first offsets 70,907 / 70,942 / 77,961 / 80,540 / 80,574 / 81,051 / 81,085),
matching the prior measured census; one quoted read site is
`for(const ue in i.unfilteredEventMarkers){const ie=i.unfilteredEventMarkers[ue]…`
at byte 70,907 and an assignment `n.unfilteredEventMarkers=i.markers` at byte
77,961. A second control, `AUTO_BASAL_DELIVERY` = **2** hits in the chunk
(bytes 65,511 and 65,532), quoted as
`d.AUTO_BASAL_DELIVERY="AUTO_BASAL_DELIVERY"` in an enum definition — hits that
are names, not presentation. **Negative control:** fabricated token
`bolusAmountXNotAField` = **0** hits in both bodies, proving the matcher can
return absence.

## 3. Result

| Token | `patient-main.js` | `6746.c6795ff7e9ff468d.js` |
|---|---:|---:|
| `bolusAmount` | **0** | **0** |
| `dataValues` | **0** | **0** |
| `maxAutoBasalRate` | **0** | **0** |
| `AUTO_BASAL_DELIVERY` | 0 | 2 (enum definition, both) |
| `unfilteredEventMarkers` | 0 | 7 (positive control) |
| `deliveredFastAmount` | 0 | 0 |
| `deliverySuspended` | 0 | 1 (read: `ie.deliverySuspended?400:0`, byte 71,062) |
| `bolusAmountXNotAField` | 0 | 0 (fabricated negative control) |

**Answer to CE's question, on these two local bodies only:** neither body names
`bolusAmount` anywhere, in a read context, a render context, or a schema
context. There is no `bolusAmount` line to classify. What survives from area CD
is the committed schema's `bolusAmount` as a **sibling of `data`**, not a
`dataValues` member [source: findings-log/2026-12-06-area-cd-bolus-rendering/FINDINGS.md];
these local bodies carry neither token at all. That is INFERRED to be
consistent with the schema-only reading of the committed corpus, not a proof
about any other client build.

## 4. REA pass, coverage and limitations (quoted exactly)

`scripts/rea-analyze.sh` was run from a scratch directory **outside the repo**
at a scratch directory outside the repo (path withheld from the committed
log), with `REA_SPEC=rea-agents@7.0.0`, `view-kind=summary`, on an `app/` dir
holding copies of the two bodies. Only `manifest.json` and `view.json` are
committed; `evidence.json` is retained locally and never committed. Both
committed projection files are redacted copies: every machine-specific local
path in `view.json` was replaced with `<redacted-local-path>` after the pass,
so its recorded sha256 below is of the redacted copy, not of the raw REA
output. `census.py` takes the artefact directory as an argument and carries
no local path.

- `rea_version`: `7.0.0`; `node_version`: `v24.22.3`; `npm_version`: `12.0.2`.
- `evidence_id`: `ev_51616a7d149900e4d1022407670fe13ad7f35a79bfbe62414c6181700a5a78d7`.
- `subject_sha256`: `58528ee52ec028e1523563f17d8edce676d57c7678f06f52dbf4164cfa3293dc`.
- `view.json` sha256 (redacted copy): `9843a769beabac374d49b0ee17d1f20d710b1127fd4612a398148078ee6d5c2c`.
- Statistics: `findings: 178`, `parsed_javascript_files: 2`, `parse_failures: 0`,
  `text_bytes_read: 3518849`.
- REA's view coverage: `{"status":"complete-within-view","examined":94,"total":94,"next_offset":null,"exhausted":true}`.
  That is coverage *of the returned view*, not proof of complete semantics.

Verbatim from `view.json`, the coverage and limitation text that governs this
negative (quoted exactly, including its own terminology):

> `{"sources":2,"unmeasured_sources":0,"syntax":{"complete":2,"recovered":0,"failed":0,"not-examined":0},"semantics":{"unknown_sources":1,"unexamined_sources":1},"examination":{"complete":1,"limited":0,"not-examined":1},"electron_applicability":{"observed":0,"unknown":2}}`

> `"status":"partial","truncated":true` (semantic coverage); `"status":"partial","truncated":false` (application coverage).

> `"16259 semantic graph unknowns remain in the parent Evidence."`

> `"graph.coverage.status is partial"`

> `"semantic_graph.coverage.status is partial"`

> `"Graph coverage is incomplete; unavailable facts remain explicit and must not be read as absence."`

> `"JavaScript and HTML were parsed as inert text; bundle bootstrap code was never executed."`

> `"patient-main.js: Resource constraint during analyze_javascript_application: JavaScript member-mutation analysis scheduled more than 524288 alias states for one source"`

> `"The semantic graph contains static syntax observations and conservative relationship candidates; it does not claim runtime execution."`

So REA was **PARTIAL**: **1/2 sources not semantically examined**, **16259
semantic unknowns**, **`truncated=true`**. Its syntax pass covered both source
files (`syntax.complete: 2`, `parse_failures: 0`) but its semantic graph did
not. The REA result is therefore a static finding with an explicit coverage
ceiling; a negative from it is *not* absence outside coverage. The byte census
in §3 is the load-bearing observation; REA is the coverage disclosure and a
cross-check, not a completeness verdict.

## 5. What this changes and what it does not

**Changes:** a support note for open CE can now report an OBSERVED-of-local-
artifact negative over two digest-asserted local bodies, with a working positive
control and a working negative control. It narrows the unread-body gap that
area CD disclosed.

**Does not change:** CE stays **open**. Its close condition is a census over
*committed* client bodies; these bodies are uncommitted and AGENTS.md §7
forbids committing raw captures. No closed-table row, no area count, no new
area. No claim about vendor runtime behaviour, no live response, no committed
corpus claim, no extension to any other build. No amounts, identifiers, tokens,
session values or glucose values were committed.

[source: docs/rea-static-analysis.md]
