# Area CA — what does a missing `AUTO_BASAL_DELIVERY` marker mean? (2026-12-06)

**Verdict: UNDETERMINED FROM REPOSITORY EVIDENCE.** The four readings —
zero delivery, unlogged delivery, data omitted from this payload but supplied
elsewhere, or something else — are **not separated** by any committed artefact.
A negative is the close condition for this area, so this closes CA without
asserting a meaning. No interpolation, no zero-from-absence, and no claim that
`bolusAmount` is definitely delivered basal.

**Evidence class:** SOURCE-OBSERVED for the client-code facts (read from dated
logs that quote hash-pinned client bytes); OBSERVED for the census of committed
files and for the structural facts reported from the 2026-11-28 live captures;
INFERRED for every statement about what an absent marker means on the wire.

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no network, no
token, no live-account access. No `results.jsonl` by design — no request was
sent, so there is no row to write. **Delay:** the ≥2 s between requests rule is
vacuous at zero requests (0 gaps). The gate's pinned 05 suite is a separate,
CI-mandated process under the serial lock, not this pass's traffic.

---

## 1. What was read, and how it was pinned

`census.py` asserts six digests from **committed bytes at HEAD** before reading
any content and exits 4 on a mismatch; the six all reproduced (exact values in
`census.txt:1-2`). Two further files were hashed before reading at the audit
base `4e3321b`: `docs/10-open-questions.md` (`077c45b6…`) and
`docs/11-suggested-research-areas.md` (`5a3125a5…`). Those two are edited by
this PR, so they are deliberately **not** re-pinned: the census stays re-runnable
after the merge. HEAD moved only by this PR's own commit; no rebase was run.

| Artefact | What it carries | Digest asserted |
|---|---|---|
| `findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md` | `markers[]` wire read, iterator, 11-token enum, `getMarkersBasedOnType`, index arithmetic | yes (`6f59e4bf…`) |
| `findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md` | pump-data token census, `markers` hit classification | yes (`4a7eb0b2…`) |
| `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md` | recovered `Marker` schema | yes (`34c3a22e…`) |
| `findings-log/2026-11-28-alarm-semantics/FINDINGS.md` | repeated live captures, `markers[]` cross-reference | yes (`cb6f1e4c…`) |
| `findings-log/2026-11-28-v13-envelope/FINDINGS.md` | v6/v12/v13 structural deltas, `isBackfill`, `index` loss | yes (`01c8bfed…`) |
| `findings-log/2026-10-13-area-k-patient-chunks/FINDINGS.md` | the declared enum in the patient chunks | yes (`b924a6ef…`) |

**Scope limit, stated because the claim's control plan asked for body digests:**
the client chunk **bodies** are not committed here — only
`headers/k-6746-c6795ff7e9ff468d-js.h` (a response-head record) is. Every
client-code statement below is therefore SOURCE-OBSERVED *through* the dated
log that quoted the hash-pinned bytes, not a re-read of those bytes. No digest
of an uncommitted body is claimed. The positive control is a handled type
(`INSULIN`) appearing in the logged nine-case dispatch
(`…s4-lazy-chunk-control-flow/FINDINGS.md:251`, `:268`); the negative control is
a fabricated token matching none of those nine case labels, so it would reach
`default` — INFERRED from the enumerated switch, not executed at runtime.

## 2. The two absences are different and must stay separate

### 2.1 A present marker whose type is unhandled → `default` contributes `0`

The patient client declares an 11-token enum
`CALIBRATION, AUTO_BASAL_DELIVERY, AUTO_MODE_STATUS, TIME_CHANGE, BG_READING, BG, INSULIN, MEAL, LOW_GLUCOSE_SUSPENDED, EXERCISE, OTHER`
(`…s4-lazy-chunk-control-flow/FINDINGS.md:250-252`), and
`getMarkersBasedOnType` at byte 80,427 switches on **nine** of them
(`:254`). `AUTO_BASAL_DELIVERY` and `AUTO_MODE_STATUS` occur exactly twice
each in the corpus — the declaration itself — so they are **declared but never
handled** and fall to `default`, which contributes a value of `0` (`:254-258`).
This is a property of a **present** marker entering a switch with no matching
case. It says nothing about a marker that never enters the switch. The `0` is
the client's contributed value; this log does **not** identify it as a basal
rate or as a delivered dose, and neither is claimed here.

### 2.2 An absent marker is never iterated

The only committed iterator reads the response's `markers` array through
`n.unfilteredEventMarkers = i.markers` and then walks the entries that exist:
`for (const ue in i.unfilteredEventMarkers) { const ie = i.unfilteredEventMarkers[ue], … }`
(`…s4-lazy-chunk-control-flow/FINDINGS.md:207`, `:221-224`). No committed
artefact shows a fixed 288-slot marker loop that writes a `0` into an empty
slot. **INFERRED:** a marker absent from the array produces no iteration and
therefore no contributed value; `default → 0` is not a fallback for absence.
The inference is bounded by the quoted iterator and by the absence of any
committed zero-filling marker loop — it is not proof about unread client code.

### 2.3 The five-minute bucket, re-derived from code (not from a reported median)

The client computes `De = O - 3e5 * (287 - ie.index)`
(`…s4-lazy-chunk-control-flow/FINDINGS.md:225`, field table at `:235`).
`3e5` is 300,000 ms = **5 minutes**; `index` spans a 288-slot window whose
last slot is `287`, so each decrement of `index` moves the derived instant
5 minutes before the anchor `O`. That is the whole derivation; no reported
median or observed marker spacing enters it.

**It is not established for v13 markers.** The v13 envelope drops marker
`index` outright along with `autoModeOn` and `previousDateTime`
(`…v13-envelope/FINDINGS.md:121-123`, `:145`), and replaces the flat marker
record with `data` + `views` (`:107-119`). Applying the `index` bucket to a v13
`display/message` marker is therefore INFERRED and is carried forward only as
an assumption of successor CB, not as a finding of this pass.

## 3. Census of committed logs — rules stated before the numbers

Corpus: the tree at HEAD (`git grep … HEAD -- .`), this pass's own log excluded
so it cannot count itself. A hit is one matching line in one committed file;
`files` counts distinct paths. Counting rules for the classified sets are in
`census.py`'s docstring; raw `file:line` output is in `census.txt`. Running it
issued **0 requests**. `census.txt` was produced at the audit base `4e3321b`,
before this PR's `docs/` edits, so its `docs/` lines quote the pre-edit tree;
re-running after the merge changes those self-referential lines, not the
client-schema counts.

| Population (rule) | Measured | Where |
|---|---|---|
| Lines carrying literal `AUTO_BASAL_DELIVERY` | **8 lines / 5 files** | `census.txt:5-13` |
| Of those, lines in client-schema or older log artefacts | **5 lines / 3 files** (`area-k:352`, `S4:250`, `:254`, `APP-EMULATION:397`, `:407`) | `census.txt:9-13` |
| Of those, lines in `docs/` stating this area's own question | **3 lines / 2 files** | `census.txt:6-8` |
| Lines carrying `unfilteredEventMarkers` | **12 / 3 files** | `census.txt:15-27` |
| Lines carrying literal `markers[]` | **29 / 17 files** | `census.txt:29-58` |
| `bolusAmount` | **2 lines / 2 files** — one is this area's own `docs/11` text, one the `Marker` schema | `census.txt:60-62` |
| `maxAutoBasalRate` | **4 / 3 files** — pump-limits and schema lines, no capture | `census.txt:64-68` |
| `deliverySuspended` | **9 / 5 files** | `census.txt:78-87` |
| `isBackfill` (case-insensitive) | **5 lines / 1 file**, all `v13-envelope`; scoped there to `sgs[]` | `census.txt:89-94` |
| Committed artefacts describing a marker value **seen in a response** | **2 files** (the 2026-11-28 alarm-semantics and v13-envelope logs); both describe `LOW_GLUCOSE_SUSPENDED` only | `census.txt:96-103` |
| Committed marker-gap / back-fill aggregates (rule: marker counts across fetches with a counting rule) | **0** | §4 below |
| Lines pairing a marker with back-fill (narrow regex, `marker.{0,120}back.fil|back.fil.{0,120}marker`) | **1**, and it is the `docs/11` question text, not an artefact | §4 below |

**The `AUTO_BASAL_DELIVERY` token appears in zero committed artefacts that
describe a live response.** Its eight lines are client-enum declarations,
schema hypotheses, and this area's own prose. That is a census negative,
not evidence of absence on the wire.

## 4. What the committed captures do and do not settle

- Repeated captures **do** exist: the 2026-11-28 alarm-semantics pass analysed
  eight `display/message` payloads from one account over **24.2 h**
  (`…alarm-semantics/FINDINGS.md:1-10`), and the v13-envelope pass compared a
  v6, a v12 and a v13 capture taken minutes apart
  (`…v13-envelope/FINDINGS.md:3-11`). Neither measured marker gaps or
  back-fill: the first used `notificationHistory` to time alarms
  (`…alarm-semantics/FINDINGS.md:23-59`, `:70-83`), the second used structural
  key/type deltas (`…v13-envelope/FINDINGS.md:19-30`, `:59-105`).
- The only marker facts seen in those captures are about
  `LOW_GLUCOSE_SUSPENDED`: one alarm trigger matches the same payload's marker
  (`…alarm-semantics/FINDINGS.md:52-55`), suspend windows contain markers with
  `deliverySuspended: true` (`:112-120`), and v13 populates that field where
  v12 leaves it null (`…v13-envelope/FINDINGS.md:101-105`). None of these is an
  `AUTO_BASAL_DELIVERY` observation or a gap/back-fill count.
- Back-fill **is** committed for glucose slots: one freeze was re-served and
  its trailing readings inserted behind it, while another hole survived
  (`…/2026-12-04-carelink-maintenance-window-2026-12-18/FINDINGS.md:74-86`,
  `:100-108`). These are Nightscout `sgv`/`sgs` measurements, not markers.
- The one acquisition-provenance flag in the corpus, `isBackfill`, is reported
  on `sgs[]` slots only (273 of 288 carry it; 14 are true and all carry a
  reading; `…v13-envelope/FINDINGS.md:82-87`), and the same log lists it as a
  v13 gain on the glucose leg (`:146`). No committed artefact attaches it to a
  marker. Transferring it to markers is INFERRED and is not done here.
- A repo-wide regex for a marker paired with gap/missing/absent/back-fill
  returns **11 lines** (`census.txt`, final section; `jsession_markers` — an
  archive-ledger field of a different token — excluded by rule): **5** are this
  area's own `docs/11` question text, and the other **6** are the S4 retraction,
  roadmap "available but unused gap" prose, and one config-absence row
  (`…s4-lazy-chunk-control-flow/FINDINGS.md:22`,
  `…2026-11-11-area-dp-pump-data-plane/FINDINGS.md:15`, `:220`,
  `medtronic-carelink-2026-07-21/03-data-model-and-gaps.md:36`, `:43`,
  `findings-log/probe-2026-10-08/recon/HCP-CONFIG-SCHEMA.md:219`). The narrower
  marker-with-back-fill regex returns exactly **one** line — the `docs/11`
  question itself (`:4596`). No dated log supplies such a measurement.
- The owner's out-of-repo capture hypothesis is **not admitted as evidence**.
  No dose, glucose, clock time, patient or pump identifier from it is copied
  into this log; it motivates the question only.

## 5. The four readings, one by one

| Reading | Status from committed artefacts |
|---|---|
| Zero basal delivery during a gap | **Not established.** No committed gap-to-basal accounting; `default → 0` concerns a *present*, unhandled marker (§2.1), not an absent one (§2.2). |
| Delivery happened but was not logged as a marker | **Not established.** No committed capture compares marker entries with another delivery record at the same slots. |
| Data omitted from this payload but supplied elsewhere | **Not established.** The schema records `bolusAmount`, `maxAutoBasalRate`, `activationType` and `autoModeOn` (`…APP-EMULATION-RESEARCH.md:395-405`), but no committed artefact maps those to an observed gap; v13 is reported to drop `autoModeOn` and `index` outright (`…v13-envelope/FINDINGS.md:121-123`). |
| Something else | **Not excluded.** No committed artefact separates this from the three above. |

## 6. Exactly what would settle it

Either of two artefacts, both requiring data this repo does not hold:

1. **A repeated authenticated capture with gap/back-fill accounting.** Two or
   more `display/message` fetches from the same account and same version, with
   a stated capture count, the per-slot marker *type* list for each fetch, a
   counting rule for "gap" (which slot indices lack which type), and a
   before/after comparison that shows whether a later fetch adds markers into
   an earlier gap. An acquisition-provenance field on markers, if one exists,
   must be shown to attach to markers — the committed `isBackfill` is on
   `sgs[]` only. A negative (a gap persists across fetches with no marker
   appearing) counts, but only if the two fetches are both committed in
   aggregate form.
2. **A committed aggregate** of marker gaps plus a second fetch: redacted
   counts only, with the capture count, the gap counting rule, and the
   per-type totals stated. Facts only — no raw payload, no patient id.

Until one of those exists, any basal line interpolated across a marker gap is
untruthful, and a `0` copied from `default` into an absent slot is a
category error.

## 7. Limits, non-claims, successor

- SOURCE-OBSERVED is not OBSERVED: a client printing a field is not a vendor
  response, and the client chunk bodies are not committed here (§1).
- One source in the capture claims: both 2026-11-28 logs are this repository
  reading one account's captures; no strength word is used for cross-file
  agreement.
- No interpolation, no zero-from-absence, no claim that `bolusAmount` is
  delivered basal, no claim that the `index` bucket applies to v13 markers,
  and no mechanism asserted for any of the four readings.
- **Successor CB** replaces this heading at the same spot in `docs/11`: re-run
  the gap/back-fill test only when a reduced aggregate of repeated authenticated
  captures can be committed. Blocker is a real account; 0 requests until then;
  a negative counts. All forward-looking statements are INFERRED.

[source: findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md]
