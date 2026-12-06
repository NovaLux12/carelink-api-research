# Which client surface carries the v13 `AUTO_BASAL_DELIVERY` marker `data` values? (2026-12-06)

**Claim:** issue #299. **Verdict: UNRESOLVED — no client surface found; the area stays OPEN.** The question asks which *client bundle* carries the v13 `display/message` marker `data` values. Two digest-asserted local bodies were fully swept: **neither carries any amount field or any presentation-model token**. The v13 `data` + `views` / `iconIdentifier` structure is recorded only in a **live `POST display/message` capture** recorded in `findings-log/2026-11-28-v13-envelope/FINDINGS.md`, which is OBSERVED (live response recorded through that dated log; body not committed); no client-side producer of that structure is reachable from the available bodies. The detail therefore lives **on the wire, in an uncommitted live capture**, and which shipped client build renders it remains unknown. No delivered-basal semantics are claimed (CE/other lanes own that).

**Evidence classes:** OBSERVED for byte counts and REA facts about the two named local bodies — *on the local artefact, not a live response* (the repo's §2 class `OBSERVED` with that scope stated explicitly, not a fourth class); the repo's SOURCE-OBSERVED descriptor for client-source facts quoted through dated logs — a corroboration descriptor for client-source material, not a §2 class (`docs/03` §3a; area S open); OBSERVED for the live envelope's *structure* as recorded in the dated log (scope stated, not a fourth class); INFERRED for every runtime or fleet-wide reading. No claim is OBSERVED-of-vendor-app.

**Requests: 0 of a 0 cap.** This pass issued **no vendor request of any method**: no `GET`, no `OPTIONS`, no `POST`, no token exchange, no DNS lookup, no browser session, no network. It analyses two local files and dated committed logs that predate it. **Methods used: none.** **Delay:** the `≥ 2 s` inter-request floor is satisfied vacuously at zero requests — there were no requests to space. No `results.jsonl` by design: no request was sent, so there is no row to write. The gate's pinned 05 suite is a separate CI-mandated process, not this pass's traffic.

---

## 1. Artefacts asserted before any content was read

| Artefact | sha256 (full) | bytes |
|---|---|---:|
| `patient-main.js` (uncommitted, `.loop/av-assets/`) | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | 3,417,255 |
| `6746.c6795ff7e9ff468d.js` (uncommitted, `.loop/av-assets/`) | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | 101,594 |

Digests were recomputed at pass start. The patient-main digest is recorded at [source: findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md] :64, [source: findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md] :31 and [source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md] :40; the chunk digest at the same s4 :67 and bm :39. area-k :190 carries only the truncated prefix `0fb4fbd483b5f5d2…`, so it is cited here for that prefix only. These are logs by the same observer of the same client artefacts — one source, not independent. Both bodies are one physical line, so offsets below are **byte offsets**, not line numbers. No body, capture or Evidence file is committed.

## 2. Literal census (the load-bearing observation)

Literal byte-token counts (`bytes.find`, overlapping-safe), not semantic graph queries. A hit proves presence, not meaning — AGENTS.md §6 item 2.

| Token | `patient-main.js` | `6746.c6795ff7e9ff468d.js` |
|---|---:|---:|
| `bolusAmount` | 0 | 0 |
| `dataValues` | 0 | 0 |
| `maxAutoBasalRate` | 0 | 0 |
| `insulinUnits` | 0 | 0 |
| `programmedFastAmount` | 0 | 0 |
| `deliveredFastAmount` | 0 | 0 |
| `iconIdentifier` | 0 | 0 |
| `AUTO_BASAL_DELIVERY` | 0 | **2** (enum definition, bytes 65,511 / 65,532) |
| `unfilteredEventMarkers` | 0 | **7** (positive control) |
| `bolusAmountXNotAField` | 0 | 0 (fabricated negative control) |

**Positive control:** `unfilteredEventMarkers` = 7 hits in the chunk, at bytes 70,907 / 70,942 / 77,961 / 80,540 / 80,574 / 81,051 / 81,085; quoted read site `for(const ue in i.unfilteredEventMarkers){const ie=i.unfilteredEventMarkers[ue]…` at 70,907 and assignment `n.unfilteredEventMarkers=i.markers` at 77,961. **Negative control:** fabricated token returns 0, so the matcher can report absence. The two `AUTO_BASAL_DELIVERY` hits are the enum member `d.AUTO_BASAL_DELIVERY="AUTO_BASAL_DELIVERY"`, a name, not a presentation or amount read. The distinct prefix string `AUTO_BASAL` occurs three more times in the chunk (bytes 48,063 / 48,121 / 48,685) in `autoModeShieldState` comparisons and is unrelated to the marker enum. **No amount-bearing token and no `iconIdentifier` occurs in either body.**

## 3. Reachable consumers in the chunk (OBSERVED on the local body)

`unfilteredEventMarkers` is assigned from `i.markers` at byte 77,961 and read in two loops: the low-glucose-suspend loop at byte 70,907 reads `index`, `type`, `value`, `deliverySuspended` (`ie.value=ie.deliverySuspended?400:0`); `getMarkersBasedOnType` at byte 80,427 reads `index`, `type`, `value` and dispatches by `C.type`. The switch names **nine case labels across its two branches** (`OTHER`, `MEAL`, `LOW_GLUCOSE_SUSPENDED`, `EXERCISE`, `INSULIN`, `TIME_CHANGE`, `BG_READING`, `BG`, `CALIBRATION`); **none is `AUTO_BASAL_DELIVERY`**; in the BLE branch it reaches `default:W=0` (byte 80,951), while the conduit branch has no `default:` and leaves `W` undefined. The enum whose first member token sits at byte 65,511 has **11** members, not nine. Neither loop reads a `data`, `views`, `dataValues`, `bolusAmount` or any amount member. **The only client-side marker consumer reachable from these bodies reads four flat fields and no nested amount data.** The byte census and the reachable reads agree: the enum token exists, its *data* does not appear anywhere in either body.

## 4. Where the v13 `data` values do exist — and why that does not close the question

`findings-log/2026-11-28-v13-envelope/FINDINGS.md` records an **OBSERVED live `POST display/message` capture** at `v13`: v13 replaces v6's flat marker with a presentation model — `data` + `views` carrying **104 `iconIdentifier` references**, ~18% payload growth, and loses the extended/combo-bolus programmed-vs-delivered amounts, marker `id`, `index`, `autoModeOn`, `previousDateTime`. **The capture itself is NOT in this repo** (it contains glucose readings, serial numbers and the account holder's name), and its ledger is `3 of a 20 cap`, `POST` only, ≥2 s between requests. It is one source, and no strength word is used for it.

So the three surfaces are:

| Surface | What it carries | Reachability |
|---|---|---|
| flat `markers[]` in the chunk | four read fields (`index`, `type`, `value`, `deliverySuspended`); `AUTO_BASAL_DELIVERY` enum only | **reachable**, OBSERVED on the local body |
| v13 `data` + `views` / `iconIdentifier` on the wire | the presentation model with 104 icon references; reduced amount detail | **exists in a live capture only**, not committed, producer not found in the two bodies |
| xDrip reference `Marker` schema (committed log) | `dataValues` members incl. `maxAutoBasalRate`, `insulinUnits`, `bolusAmount` (sibling of `data`, *not* in `dataValues`) | schema only; not a vendor client reader |

**No client-side producer of the v13 `data` structure is reachable from either bundle.** The detail lives on the wire, in an uncommitted live capture; whether a shipped build renders it is unknown. That is a limit, not a positive result about a third surface.

## 5. REA pass — provenance and coverage, quoted exactly

Run from scratch outside the repo (`…/scratch/rea-v13-surface`), `REA_SPEC=rea-agents@7.0.0`, `scripts/rea-analyze.sh <app-dir> <out> [summary|javascript-facts|page-modules]` on an `app/` dir holding copies of the two bodies. Only `manifest.json` + `view.json` from each pass are committed; `evidence.json`, `analysis.json`, `view-request.json`, stderr and version files stay local. The `page-modules` view request was built in scratch as `{"kind":"page","collection":"modules","offset":0,"limit":32}` (32/94 items, `next_offset=32`, not exhausted). The earlier `modules` view kind was a helper-script bug and is **not** a finding.

- `rea_version`: `7.0.0`; `node_version`: `v24.22.3`; `npm_version`: `12.0.2`; `dist-tags.latest`: `7.0.0`.
- `evidence_id`: `ev_f4637fc7768fa9e5be9ed5fa35f0230760a58c18d51bafb1b984e61c8ce46368`
- `subject_sha256`: `58528ee52ec028e1523563f17d8edce676d57c7678f06f52dbf4164cfa3293dc`
- `summary` view sha256: `c5371225402f…` (full value in its committed manifest) · evidence sha256: `d7cbc474aa085b4cfc92a77946497fd6021e7ec16f78e7a9e6a072dc568f9e8c`
- `javascript-facts` view sha256: `cf17b01507cb…` (full value in its committed manifest; 32/167 rows, `next_offset=32`, not exhausted)
- `page-modules` view sha256: `89e74086b082…` (full value in its committed manifest; 32/94 items, `next_offset=32`, not exhausted).
- Statistics: `findings: 178`, `modules: 14`, `parsed_javascript_files: 2`, `parse_failures: 0`, `text_bytes_read: 3518849`.
- The committed views are **redacted copies**: the scratch absolute artifact path was replaced with `app` at commit time so no machine-specific path enters the repo. Their view sha256 values therefore differ from the unredacted scratch originals; each manifest records the digest of the committed file it sits beside, and the retained `evidence.json` digest is unchanged. The REA-observed fields, coverage values and limitations are byte-identical apart from that path substitution. The three committed views carry their own top-level `evidence_id` (`ev_f463…`, `ev_42bf…`, `ev_6390…`), each naming parent `ev_798b6cc4…`; the manifests record the analysis pass id and, for the two derived passes, the view id as well.

Verbatim from `view.json` — the coverage and limitations that govern this negative (every block except the second is an exact byte string from view.json; the second is a **value table**, with nesting abbreviated, because the real JSON embeds these values inside `"application":{"limits":[…],"omitted_count":null,…}` and `"semantic":{"families":[…12 families…],"limits":[…],…}`):

> `{"status":"complete-within-view","examined":94,"total":94,"next_offset":null,"exhausted":true}` — coverage *of the returned view*, not of the semantics.

> `application.status` = `partial`, `application.truncated` = `false`; `semantic.status` = `partial`, `semantic.truncated` = `true`; `semantic_unknowns` = `16259`; `application_unknowns` = `1`.

> `{"sources":2,"unmeasured_sources":0,"syntax":{"complete":2,"recovered":0,"failed":0,"not-examined":0},"semantics":{"unknown_sources":1,"unexamined_sources":1},"examination":{"complete":1,"limited":0,"not-examined":1},"electron_applicability":{"observed":0,"unknown":2}}`

> `"Graph coverage is incomplete; unavailable facts remain explicit and must not be read as absence."`

> `"Local data flow does not claim control-flow-sensitive reaching definitions or arbitrary dynamic property resolution."`

> `"JavaScript and HTML were parsed as inert text; bundle bootstrap code was never executed."`

> `"patient-main.js: Resource constraint during analyze_javascript_application: JavaScript member-mutation analysis scheduled more than 524288 alias states for one source"`

> `"The semantic graph contains static syntax observations and conservative relationship candidates; it does not claim runtime execution."`

**REA was PARTIAL**, `truncated=true`, **1 of 2 sources not semantically examined**, **16259 semantic unknowns**. Syntax parsing covered both files, but the semantic graph did not; `patient-main.js` hit the 524288-alias-state resource constraint. A negative from REA is **not** absence outside coverage. The byte census in §2 is the load-bearing observation; REA is the coverage disclosure and cross-check, not a completeness verdict.

REA's own `trace-javascript-semantics` feature workflow was exercised on the retained application Evidence: literal seeds `AUTO_BASAL_DELIVERY` and `unfilteredEventMarkers` returned **0 seed matches** (`status: partial`), while property seeds `unfilteredEventMarkers` / `markers` returned **3 / 1 matches**, all `property-slot` nodes in `6746.c6795ff7e9ff468d.js` with `presence: unknown-coverage`, `value_status: unknown`, `relations: []`, status `ambiguous`; property `views` returned 0 matches. That is a static-coverage limit, not proof that no consumer exists — it is consistent with §3's direct byte reads.

## 6. Support note for open area CH and open questions

**UNRESOLVED.** No shipped client surface in the available artefacts carries the v13 `AUTO_BASAL_DELIVERY` marker `data` values; the only place they are recorded is an **uncommitted live capture**, and no client-side producer is reachable. **Area CH stays OPEN** with this support note: the question is not resolved, so no Closed-table row is minted. Area CH was minted as the named successor of open area CE for the v13-surface question; its full area statement lives in `docs/11-suggested-research-areas.md` in the same PR, where it is listed as open. No area count changes in the Closed table; the open-area count rises by one and `config.yml` agrees.

- **Not claimed:** that no vendor client anywhere renders these values; that they never reach the wire (the live capture shows they do); that a gap means zero delivery; any delivered-basal semantics (CE/other lanes); any amount, identifier, token or glucose value.
- The negative is scoped to **two local bodies** plus the dated logs already in the corpus. No generalisation to other builds (INFERRED).
- One source for the live v13 structure (the 2026-11-28 capture); no strength word used for cross-file agreement.
- What would close it: a committed, redacted shape description of a `data` producer in a client build, or a reproducible REA pass over that build's body with complete semantic coverage. Both are blocked on an uncommittable raw body.

[source: docs/rea-static-analysis.md]
