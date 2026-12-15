# Area DN — `sensorProductModel` reads `SKU-` on two samples 30.5 s apart, and **no local client surface reads it** (2026-12-15)

**Claim:** #375 · **Date:** 2026-12-15 · **Requests: 2 of a 3 cap.** · **Revisions:** 0

**Verdict, in two halves — the second half is the one that answers the question.**

1. **The value does not move between adjacent samples.** Two authenticated read-only patient payload fetches **30.517 s apart** (10:20:42.713Z, 10:21:13.230Z) returned **byte-identical vocabulary**: `sensorProductModel = "SKU-"` (bare, no suffix, no comma, no whitespace), `sensorModel` **absent**, `modelNumber = MMT-1885`, `medicalDeviceFamily = NGP`, `sensorType = OEM`, `calFreeSensor = true`, `sensorFirmwareRevision = 1.4.2.130`. So `SKU-` is **not a per-request flake** — the "transient placeholder" reading CQ flagged as INFERRED loses its cheapest explanation. It is **not** tested across a sensor change: same sensor, same session, 30 s. "Ever" stays open.
2. **No local client surface reads `sensorProductModel` — 0 occurrences in both patient bundles.** The only sensor-model reader in the patient portal reads **`deviceDetails.sensorModel`**, guards it against the sentinel **`"NO_SENSOR"`**, and falls back to `deviceDetails.deviceModel`. It never names `sensorProductModel`. **So CQ's INFERRED bridge — "`sensorProductModel` is the field `deviceDetails.sensorModel` was modelled from" — finds no support in the shipped client: the two names are disjoint.** The payload has `sensorProductModel` and no `sensorModel`; the portal reads `sensorModel` and never `sensorProductModel`.

**What is now established that was not:** the reader question CQ left open is **closed NEGATIVE at 2 bodies** (`sensorProductModel` 0 in 3 417 255 B and 0 in 101 594 B), and the live value is **stable across two adjacent samples**. **What is still not established:** that `SKU-` survives a sensor *change* (no sensor change occurred), and where the portal's `deviceDetails` object is populated from — that producer was not traced.

## 0. Accounting, stated before the finding

**Requests: 2 of a 3 cap — one deliberately left spare and unused.** Two `CareLinkClient.fetch()` calls (read-only, GET-plane, the bridge's own client), **30.517 s apart**. The spare was not spent: it was not needed to answer either half, and spending it would have bought a third sample of an unchanged value. **Methods used: authenticated read-only patient payload fetch via `CareLinkClient.fetch()`** (the client performs its own `GET`s), plus an **offline** byte scan of two local bundles with **0 requests**. **Delay:** the two fetches are **30.517 s apart**, which satisfies the `≥ 2.5 s` same-host rule with a wide margin; the rule is not merely asserted, the gap is measured and recorded per fetch. **Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — his own account, read-only.

Ledger: `results.jsonl`, 2 lines, real newlines. No probe script is committed; the request is a read-only `CareLinkClient.fetch()` against the patient plane.

## 1. Half (a) — the two fetches, side by side

| seq | Started (UTC) | Elapsed | Outcome | `sensorProductModel` | `sensorModel` | `modelNumber` | `medicalDeviceFamily` | `sensorType` | `calFreeSensor` | `sensorFirmwareRevision` |
|---:|---|---:|---|---|---|---|---|---|---|---|
| 1 | 10:20:42.713 | 500 ms | ok | `SKU-` | **absent** | `MMT-1885` | `NGP` | `OEM` | `true` | `1.4.2.130` |
| 2 | 10:21:13.230 | 353 ms | ok | `SKU-` | **absent** | `MMT-1885` | `NGP` | `OEM` | `true` | `1.4.2.130` |

**Gap: 30.517 s.** Every recorded field is present in both fetches with **exactly one distinct value each**, and the distinct-value map is identical between the two rows — there is no value set that appears in one and not the other. Occurrence count is 1 per key per fetch; these are scalar device attributes, not arrays.

**Reading, with the labels attached:**

- **OBSERVED:** `sensorProductModel` is literally `SKU-` — a four-character prefix with nothing appended — on two samples 30.5 s apart. This **agrees with** CQ's single sample on the same account, and agreement is not a second independent measurement (`AGENTS.md` §2.1: same author, same artefact class). What the second sample *adds* is the **stability** observation, which one sample could not carry.
- **OBSERVED:** `sensorModel` is **absent** from the payload both times, matching CQ's recursive-scan negative.
- **INFERRED:** `SKU-` looks like a truncated product code — a `SKU-` prefix with the numeric body missing. Assumption: a full product code would carry characters after the hyphen, as the nine `SKU-` keys in the clinic literal's `SENSOR` family do (DC §3). **Not proven**, and I do not assert that the full form exists anywhere.
- **NOT ESTABLISHED:** whether the value changes when the **sensor** changes. Both fetches fall inside one sensor session; the brief's "ever" needs two different sensors, which is a change of physical state, not a change of request count. A third fetch at a third instant would not have bought it either — which is why the spare was left unspent.

## 2. Half (b) — the offline scan, two bodies, exact offsets

Both bundles were read whole into memory, their **byte length and SHA-256 re-asserted on disk before any token was searched** (the §6.3 discipline: a hit or a miss is only meaningful over a body you have identified).

| Body | Bytes | SHA-256 | `sensorProductModel` | `sensorModel` |
|---|---:|---|---:|---:|
| `patient-main.js` | 3 417 255 | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | **0** | **5** |
| `6746.c6795ff7e9ff468d.js` | 101 594 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | **0** | **0** |

**`sensorProductModel`: 0 occurrences, 0 bodies.** Not a single literal, not a single property read, in either bundle.

**`sensorModel`: 5 occurrences in `patient-main.js` only**, at byte offsets **2 135 869 · 2 135 924 · 2 138 304 · 2 138 361 · 2 138 402**. Those five tokens are **two expressions**, not five readers:

**Reader 1 — byte ~2 135 823, `this.deviceInfo$ = this.store.select(createSelector(rl, y => …))`:**

```js
const b=null==y?void 0:y.deviceDetails,m="NO_SENSOR"!==(null==(Ae=null==b?void 0:b.sensorModel)?void 0:Ae.toUpperCase())?null==b?void 0:b.sensorModel:null;
```

**Reader 2 — byte ~2 138 250, same shape with a `deviceModel` fallback:**

```js
const rr=null==Xt?void 0:Xt.deviceDetails,vr=null!=rr&&rr.sensorModel&&"NO_SENSOR"!==(…)?rr.sensorModel:null==rr?void 0:rr.deviceModel;
```

**What the readers are, stated exactly.** Both are **store selectors** composed from a state slice: the input is `y.deviceDetails` (reader 1) / `Xt.deviceDetails` (reader 2), the sensor model is taken as `deviceDetails.sensorModel`, compared case-insensitively against the sentinel string **`"NO_SENSOR"`** and nulled when it matches, and reader 2 falls back to **`deviceDetails.deviceModel`**. Neither touches `sensorProductModel`. The component's `deviceInfo$` observable is what carries the result onward; the template binding that consumes it was not traced.

**The sentence this corrects, quoted:** CQ §2 says *"**INFERRED:** that `sensorProductModel` is the payload field the client's `deviceDetails.sensorModel` was modelled from (name differs)"* [source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md]. On these two bodies that INFERRED line has **no support**: the portal's field name is `sensorModel` under a `deviceDetails` parent, and `sensorProductModel` appears nowhere. Two vocabularies, one on each side, with **no observed producer mapping one to the other**.

**Not claimed by this correction.** (i) That `deviceDetails.sensorModel` is never populated — it may be filled from a route this pass did not read, or synthesised client-side. (ii) That the two names are unrelated in *meaning*; they may denote the same physical thing. (iii) Anything about the other 209 patient bodies — they are not on this disk (§4).

## 3. Controls

| Control | Result | What it rules out |
|---|---|---|
| Positive: `sensorModel` | **5** hits in `patient-main.js` | the scan finds a 12-character token ending in `Model` in the body where the near-twin has 0 |
| Negative: `sensorProductModel` | **0** in the same 3 417 255 B | — |
| Discrimination: the two tokens differ only in the `Product` infix | `sensorModel` 5 vs `sensorProductModel` 0, same body, same scanner | a substring-search artefact: `sensorProductModel` does **not** contain `sensorModel`, so a 0 cannot be produced by the 5 hits and vice versa |
| Sentinel check: `"NO_SENSOR"` | **2** occurrences | the reader's guard is a real literal in the body, so the quoted reader is not a coincidence of minification |
| Wider vocabulary: `deviceModel` | **27** occurrences | the pump-side name **is** in the portal, so the body does carry the device vocabulary — `sensorProductModel`'s absence is a word choice, not a missing app |
| Wider vocabulary: `sensorType`, `medicalDeviceFamily`, `calFreeSensor`, `sensorFirmwareRevision` | **0, 0, 0, 0** in `patient-main.js` | the portal reads **none** of the payload's sensor metadata fields — the negative is not specific to `sensorProductModel`, which is worth stating plainly |
| Fetch sanity: same payload twice | identical distinct-value maps | a one-off truncated payload cannot explain `SKU-` |

## 4. Limits

1. **Two bodies of a larger corpus.** `AGENTS.md` and area BP describe a **211-body** patient chunk corpus; that corpus is **not on this disk** (`.loop/av-assets` holds exactly two files, and no directory under `.loop/*-assets` holds more than 2 `.js`). The reader negative is therefore **2 bodies**, and a third body outside these two could carry a `sensorProductModel` reader. This is the single biggest limit in this file.
2. **Same sensor session.** `SKU-` is shown stable across 30.5 s, not across a sensor change; the field's behaviour over a swap is unmeasured.
3. **One account, one day, one payload shape** — the same account as CQ. One source; no strength word used anywhere in this file.
4. **The `deviceDetails` producer was not traced.** The portal reads a `deviceDetails` object; which route writes it, and whether that object ever carries a sensor model under a different key, is outside this pass.
5. **Values only.** No identifier, serial, patient id, timestamp-of-reading or device id was extracted or written; the probe's key allowlist is the seven field names in §1 plus nothing. The token never entered a file (checked by scanning the whole scratch tree for the token string and for any JWT-shaped prefix — no hit).
6. **Fetch internals.** Each `CareLinkClient.fetch()` performs more than one HTTP `GET` internally (discovery and payload); the cap in this lane is counted in **fetches**, which is how it was written, and internal request counts were not itemised here.

## 5. Evidence classes

| Claim | Class | Source |
|---|---|---|
| `sensorProductModel = "SKU-"` on two fetches 30.517 s apart; `sensorModel` absent both times; other six fields identical | **OBSERVED** | `results.jsonl` `seq` 1–2 |
| `SKU-` is stable across two adjacent samples | **OBSERVED** | §1 |
| `SKU-` survives a sensor change | **NOT ESTABLISHED** | §4.2 |
| `sensorProductModel` = 0 occurrences in both bundles | **OBSERVED** (local artefact, digest re-asserted) | §2 |
| `sensorModel` = 5 in `patient-main.js` at the five offsets; 0 in `6746` | **OBSERVED** | §2 |
| The readers take `deviceDetails.sensorModel`, guard `"NO_SENSOR"`, fall back to `deviceDetails.deviceModel`, and never name `sensorProductModel` | **OBSERVED** for the code as written; **INFERRED** for what state it is fed | §2, §4.4 |
| CQ's INFERRED `sensorProductModel → deviceDetails.sensorModel` link has no support in these bodies | **OBSERVED** (absence); the *meaning-level* relationship remains **not established** either way | §2 |
| `SKU-` is a truncated product code | **INFERRED**, assumption stated | §1 |

## 6. Request accounting

**2 of a 3 cap, 1 spare unused.** Two authenticated read-only fetches; **0** additional requests for half (b) (local file reads). No `POST`, no write, no Nightscout write, no token exchange, no login replay. **Delay measured:** 30.517 s between the two fetches, far beyond the 2.5 s floor; there is no same-host pair anywhere near the floor. `results.jsonl` holds 2 lines with real newlines; the two fetches used the bridge's `CareLinkClient.fetch()` read-only, 30.5 s apart.

## 7. Proposed successor (no letter)

**Trace the `deviceDetails` producer, offline at 0 requests.** This pass leaves a sharp, cheap question: the patient portal renders `deviceDetails.sensorModel` with a `"NO_SENSOR"` sentinel and a `deviceDetails.deviceModel` fallback, the authenticated payload has **no `sensorModel` key at all**, and `sensorProductModel` has **0 readers in either bundle**. So one of two things is true — either `deviceDetails` is an object the portal assembles from another route (and that route is unrecorded), or the portal's sensor-model path renders `null` on this payload and the `"NO_SENSOR"` branch is the only one that ever fires. **Both are decidable from bytes already on disk:** search `patient-main.js` for the `deviceDetails` action/reducer/selector chain (3 occurrences of the token in this body) and name the route that fills it. Zero requests, and it decides whether the portal's sensor-model path is live or dead — which is the question DN was minted to answer, approached from the producer instead of the value.

**Second, if a sensor swap ever occurs on this account:** one fetch before and one after, to see whether `SKU-` acquires a body. Not worth a synthetic cap; worth a note against the next real sensor change. Do **not** re-mint "grep the client for `sensorProductModel`" — it is a closed negative at 2 of 2 available bodies.

## Citations

[source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md]
[source: findings-log/2026-12-15-area-bp-pump-keys-chunks/FINDINGS.md]
[source: findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md]
[source: docs/11-suggested-research-areas.md]
