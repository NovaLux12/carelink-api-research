# Area CD — does the vendor's own patient client read `bolusAmount` as delivered basal, and what does it do with a missing slot? (2026-12-06)

**Verdict: NEGATIVE FROM REPOSITORY EVIDENCE — the close is a documented negative, not a proof about the vendor app.** In the committed corpus the answer to *"does the vendor patient client read `AUTO_BASAL_DELIVERY.data.dataValues.bolusAmount` and present it as delivered basal?"* is **no such read is recorded anywhere**. The `dataValues` token occurs in **exactly one** committed line — the recovered `Marker` **schema** — and that schema does not contain `bolusAmount` in `dataValues` at all. The only committed client-code reader of markers is the S4 lazy-chunk log, which reads four fields (`index`, `type`, `value`, `deliverySuspended`) and dispatches `AUTO_BASAL_DELIVERY` to `default → 0`; neither `bolusAmount` nor `dataValues` is among its reads. A missing slot is never iterated by that reader, so no value at all is contributed for it (CA, INFERRED from the iterator). No amount, identifier, serial or glucose value entered this pass.

**Evidence classes.** SOURCE-OBSERVED for client-code facts quoted in dated logs from hash-pinned client bytes whose bodies are not committed; OBSERVED for the census of committed files and for the structural facts reported from the 2026-11-28 live captures; INFERRED for every claim about what the vendor app does at runtime, for the uncommitted-body scope, and for the missing-slot reading. No claim here is tagged OBSERVED-of-vendor-app.

**Requests: 0 of a 0 cap.** This pass issued **no vendor request of any method**: no `GET`, no `OPTIONS`, no `POST`, no token exchange, no live-account access, no network of any kind. It is analysis of bytes already committed before the pass began. **Methods used: none.** **Delay:** the `≥ 2 s` inter-request floor is satisfied vacuously at zero requests — there were no requests to space. No `results.jsonl` by design: no request was sent, so there is no row to write. The gate's pinned 05 suite is a separate CI-mandated process under the serial lock, not this pass's traffic.

---

## 1. What was read, pinned before any content

`census.py` asserts four digests from committed bytes at HEAD before reading any content and exits 4 on mismatch. All four reproduced (`census.txt:1-4`):

| Artefact | What it carries | Digest prefix |
|---|---|---|
| `findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md` | the CA verdict, the two absences, census rules | `6bdc2b29…` |
| `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md` | recovered `Marker` schema (`dataValues`) | `34c3a22e…` |
| `findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md` | the only committed client reader of `markers[]` | `6f59e4bf…` |
| `findings-log/2026-11-28-v13-envelope/FINDINGS.md` | v13 `data` + `views` presentation model | `01c8bfed…` |

**Scope limit, stated rather than smoothed over.** The client chunk body `k-6746-c6795ff7e9ff468d-js.b` is **not committed** — only response-head records survive for that chunk. Every client-code statement below is SOURCE-OBSERVED *through* the dated log that quoted the hash-pinned bytes, exactly as in CA §1. No digest of an uncommitted body is claimed. The negative is about **this corpus**; an unread client path is not excluded (INFERRED).

## 2. The question's premise does not match the committed schema

The task asks about `AUTO_BASAL_DELIVERY.data.dataValues.bolusAmount`. The recovered schema says (verbatim, `…APP-EMULATION-RESEARCH.md:395-405`; digest asserted):

- `type` ∈ {`MEAL`, `CALIBRATION`, `BG_READING`, `BG`, `INSULIN`, `AUTO_BASAL_DELIVERY`, `AUTO_MODE_STATUS`}; plus `index`, `value`, `kind`, `version`, `dateTime`, `timestamp`, `displayTime`, `relativeOffset`, `calibrationSuccess`, `amount`, `programmedExtendedAmount`, `activationType`, `deliveredExtendedAmount`, `programmedFastAmount`, `programmedDuration`, `deliveredFastAmount`, `effectiveDuration`, `completed`, `bolusType`, `autoModeOn`, **`bolusAmount`**, `MarkerData data` (`…:396-402`).
- `MarkerData.dataValues` carries **`maxAutoBasalRate`, `insulinType`, `insulinUnits`, `programmedFastAmount`, `deliveredFastAmount`, `activationType`, `completed`, `bolusType`, `amount`** (`…:403-405`).

So `bolusAmount` is a **sibling** of `data` in that schema, **not a member of `dataValues`**. The exact path in the question is not a path the committed schema describes. OBSERVED-of-schema; INFERRED as to any live payload. The source is the reference client's model classes retrieved from xDrip CareLinkFollow (`…APP-EMULATION-RESEARCH.md:349-352`), not a vendor document and not Medtronic's own patient client — one source, no strength word.

## 3. The only committed client reader does not read it

CA §2.1 (`census.txt` lines for `unfilteredEventMarkers`) quotes the one committed read path from the S4 log: `n.unfilteredEventMarkers = i.markers` at chunk byte 77,985 and the iterator `for (const ue in i.unfilteredEventMarkers) { const ie = i.unfilteredEventMarkers[ue], De = O - 3e5*(287 - ie.index); … }` (`…s4-lazy-chunk-control-flow/FINDINGS.md:207`, `:221-225`; field table `:233-238`). The four fields read are `index`, `type`, `value`, `deliverySuspended`. `getMarkersBasedOnType` at byte 80,428 switches on **nine** of the 11 enum tokens; `AUTO_BASAL_DELIVERY` is declared but never handled and falls to `default`, which contributes `0` (`:245-258`). **That `0` is a client-contributed value, not an amount read from the payload** — CA §2.1, SOURCE-OBSERVED.

The census result is decisive for this corpus: `dataValues` appears in **1 line / 1 file**, the schema line above; `getMarkersBasedOnType` in **6 lines / 2 files**, all code-quoting logs and CA; `bolusAmount` in **10 lines / 5 files**, all schema/prose and this area's own question at the time of the census (`census.txt`). **No line pairs `bolusAmount` with a read, a renderer, or a display string.** Positive control: the reader's `deliverySuspended` read is a non-zero, quotable hit at S4 `:238`; negative control: a fabricated field name `bolusAmountX` returns 0 hits, so the census matcher can distinguish present from absent tokens. The absence is INFERRED to extend to unread client code only in the sense that no committed artefact testifies there — which is the limit of this close.

## 4. The v13 presentation surface carries less, not more

The v13 envelope replaces v6's flat marker record with `data` + `views` carrying 104 `iconIdentifier` references — about 18% payload growth for less clinical information (`…v13-envelope/FINDINGS.md:105-123`; OBSERVED-of-structure). Lost outright: extended/combo-bolus programmed vs delivered amounts, marker `id`, `index`, `autoModeOn`, `previousDateTime` (`:121`). The log calls it a client-rendering model *INFERRED* (`:125`). That supports the same conclusion from the opposite direction: the v13 `display/message` surface is documented here as a rendering model with reduced amount information, and **no committed artefact names any field on it that presents `bolusAmount` as delivered basal**. The three reduced aggregates from CA/CB/CC carry minute buckets and per-type counts only — no amounts, so they cannot testify either way about presentation.

## 5. Missing slot

CA §2.2 (`…ca-marker-gap-semantics/FINDINGS.md:69-79`) is carried forward unchanged: an **absent** marker is never iterated by the only committed iterator, so it contributes no value; `default → 0` is a property of a *present* unhandled marker, not a fallback for absence (the absence half INFERRED). CC adds that within-window holes persist until they roll out and are not back-filled (`…2026-12-06-area-cc-marker-window-advance/FINDINGS.md`, "Corrected verdict"); that makes a missing slot a durable absence in three captures, still not proof of zero delivery. No amount evidence exists in any aggregate, so "rendered as zero basal" is **not** established.

## 6. Verdict, limits, successor

**Closed NEGATIVE on the question as posed, with evidence class recorded:** no committed artefact shows the vendor patient client reading that path or presenting it as delivered basal; and the path itself is not in the committed schema. This is a corpus negative, not a claim about the unreleased build.

- Not claimed: that no vendor client anywhere reads it; that the field never reaches the wire; that a gap means zero delivery; that `bolusAmount` is definitely *not* basal; that the iterator applies to the v13 presentation model (CA flags this as INFERRED).
- One source for the schema (xDrip reference client, via one dated log). No strength word used for cross-file agreement.
- **Successor CE** (below in `docs/11`): the one thing newly known is the schema mismatch — the exact path is not a path in the recovered schema. CE asks whether any committed client body names `bolusAmount` at all in a read/render context. Blocker: the uncommitted chunk bodies; close at 0 requests with a digest-asserted offline census if they become committable, or remain blocked. A negative counts.

[source: findings-log/2026-12-06-area-cd-bolus-rendering/FINDINGS.md]
