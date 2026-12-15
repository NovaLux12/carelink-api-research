# Area EI — `deviceDetails.sensorModel` has one named producer: the authenticated `personalWebView` dashboard response, stored verbatim by a single dispatch (2026-12-15)

**Claim:** #396 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap.** · **Revisions:** 0

**Verdict.** **POSITIVE on the producer.** `deviceDetails` is not synthesised by any
client component: it is a member of the **authenticated dashboard response body**,
stored whole by `dispatch(Rk({dashboardData: j}))` in the `dashboard` route's
resolver, and read back out of the store slice
`Dashboard.dashboardData.ResponsePayload`. In two bodies and **3 518 849 B** of
minified JavaScript there are **0 assignments** to `deviceDetails` and **0 writes**
of `sensorModel` — three reads, no producer, in the client. The chain is named
end-to-end below by byte offset.

**What is NOT established, and is the only gap:** the reducer case that stores
`action.dashboardData` (feature `"Dashboard"`) is **not in either body**; it lives
in the lazily-loaded `DashboardModule` chunk `8699`, whose **body is not on this
disk** (a captured *header* for that chunk exists). And **no local artefact
contains a response body**, so whether the wire response actually carries a
`deviceDetails` member is **INFERRED**, not observed. The question "is the
portal's sensor-model path live or dead" therefore closes on the **producer**
(positive) and stays open on the **wire presence** (bounded successor, 1 request).

## 0. Accounting, stated before the finding

**Requests: 0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS, no token
exchange, no network of any kind. Every number below comes from reading two files
on disk plus two repo documents. **Delay:** vacuous — no request was made, so the
`≥ 2.5 s` same-host rule is not in play. **Authorisation basis:** none needed; the
pass is offline by construction. **Bodies read, digests re-asserted before any
token was searched** (`AGENTS.md` §6.3 — a hit or a miss only means something over
a body you have identified):

| Body | Bytes | SHA-256 | `deviceDetails` | `sensorModel` |
|---|---:|---|---:|---:|
| `.loop/av-assets/patient-main.js` | 3 417 255 | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | **3** | **5** |
| `.loop/av-assets/6746.c6795ff7e9ff468d.js` | 101 594 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | **0** | **0** |

Both digests match the two committed in
[source: findings-log/2026-12-15-area-dn-sensorproductmodel-reader/FINDINGS.md] §2
and in [source: findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md]
§3 (patient bundle = patient; the 3 397 615 B clinic bundle is `aq-assets/main.js`,
a different artefact, used only as a control in §6).

## 1. The producer chain, by offset

Read bottom-up: the response is fetched, dispatched, stored, selected, read.

| # | Offset | Token as it appears | What it does |
|---:|---:|---|---|
| 1 | **2157528** | `um=(()=>{var D;class y{…}` (`providedIn:"root"` at 2158240) | the dashboard data service |
| 2 | **2157650** | `fetchPatientDashboard(){return this.store.select(Ri.RW).pipe(…` `…const j=(m?.target_url)+(m?.dashboard?.base_uri); … this.http.get(j…)` | **the fetch** — URL = `target_url` + `dashboard.base_uri`, both server-supplied config |
| 3 | **2159533** | `resolve:{dashboardData:()=>{…y.fetchPatientDashboard()…` | route resolver on `path: DASHBOARD`, `loadChildren:()=>i.e(8699)…DashboardModule` |
| 4 | **2159813** | `const pe=null==j?void 0:j.ResponsePayload;` | the resolver names the envelope key on the **raw response `j`** |
| 5 | **2160961** (`dashboardData` token at 2160969) | `m.dispatch((0,za.Rk)({dashboardData:j}))` | **the one producer**: the whole response object is dispatched |
| 6 | **3329520** (module `94912`, id at 3329410) | `const a=(0,e.VP)("[Load Dashboard Success] OCL load patient dashbaord success",…` · `Rk:()=>a` | the action's identity — `Rk` **is** `[Load Dashboard Success]` |
| 7 | **2086521 / 2086628 / 2086711** | `Hc=(0,Ti.UX)("Dashboard")` · `rl=(0,Ti.Mz)(Hc,D=>D?.dashboardData?.ResponsePayload)` | the feature selector and the slice selector |
| 8 | **2132356 → 2143665** | `class y{` … `ɵcmp=…selectors:[["app-dashboard"]]` | the **only** consumer class: the `app-dashboard` component |
| 9 | **2135811 · 2136510 · 2138274** | see §2 | the three `deviceDetails` reads, all inside `app-dashboard` |

**So the producer is one object identity, not a mapping.** `deviceDetails` is read
off `rl`'s output in all three places, and `rl`'s output is
`dashboardData.ResponsePayload`. `dashboardData` is — independently of the store —
also read straight from the route's resolved data in the same class:
`this.route.snapshot.data?.dashboardData?.bgDisplayUnits` (`dashboardData` token at
2133297, member at **2133322**), `…?.timeDisplayFormat` (2133422 / **2133447**),
`…?.carbUnitValue` (2133626 / **2133651**). Those are
**top-level members of the response body**, which is why `dashboardData` can be
identified as *the response object itself* and not a reshaped view model:
**OBSERVED** for the resolver-to-store hand-off (`{dashboardData:j}`) and for the
route-data reads; **INFERRED** only at step 5→6, that the reducer stores
`action.dashboardData` unchanged (§4.1).

**The route, named from the config the code reads.** `target_url` +
`dashboard.base_uri` is `/connect/retina/v1/personalWebView` on the retina
(`clcloud.*`) family, per [source: docs/04-configuration.md:54] and
[source: findings-log/2026-10-12-published-pointers/FINDINGS.md:225], agreeing
with [source: findings-log/probe-2026-10-08/CHUNK-CORPUS-FINDINGS.md:101]. So the
producer of `deviceDetails` is: **`GET {target_url}/connect/retina/v1/personalWebView`,
authenticated, response member `ResponsePayload.deviceDetails`.** The route itself
answers `401` JSON anonymously ([source: docs/07-admin-portal-and-reporting.md:373]).

## 2. The three reads — what the field is actually used for

All three are property reads on the same slice output; **none is a write**.

**Read A — byte 2135811 (inside `this.deviceInfo$=this.store.select(createSelector(rl,…))`):**

```js
const b=null==y?void 0:y.deviceDetails,
      m="NO_SENSOR"!==(null==(Ae=null==b?void 0:b.sensorModel)?void 0:Ae.toUpperCase())?null==b?void 0:b.sensorModel:null;
…if(m){const ft=!(null==(Ve=null==D?void 0:D.StandaloneCGM)||!Ve[m]);pe=ft,j=!ft}
return{pumpWithSensor:j,standaloneSensor:pe}
```

The value is **a lookup key into `deviceModelMapping.StandaloneCGM`**, and the
component's output is two **booleans** (`pumpWithSensor`, `standaloneSensor`).

**Read B — byte 2136510 (a `store.select(rl)` subscription, `Xt` = the slice):**

```js
const kn=(null==(na=null==Xt?void 0:Xt.deviceDetails)?void 0:na.deviceModel)??"";
this.isMinimedGoDevice=null==(gs=null==Dn?void 0:Dn.SIMPLERACC)?void 0:gs.includes(kn.split(",")[0]),
this.isInpen=null==kn?void 0:kn.toLowerCase().includes("inpen");
```

`deviceDetails.deviceModel` (not `sensorModel`) here — a `SIMPLERACC` membership
test on the pre-comma first element.

**Read C — byte 2138274 (same subscription):**

```js
const rr=null==Xt?void 0:Xt.deviceDetails,
      vr=null!=rr&&rr.sensorModel&&"NO_SENSOR"!==(…)?rr.sensorModel:null==rr?void 0:rr.deviceModel;
this.deviceRange=function xf(D,y,b){…j[y[D]]…j[D]…j.DEFAULT…}(vr,this.userService.deviceModelMapping,…)
```

The value again becomes **a key into the server-supplied `deviceModelMapping`**
(from which `minValue`/`maxValue` are taken), with `deviceDetails.deviceModel` as
its fallback.

**Consequence worth stating plainly (OBSERVED for the code):** this component never
renders the sensor model as text. `deviceDetails.sensorModel` is consumed twice as
a **map key** and never displayed; the `"NO_SENSOR"` sentinel exists to stop the
literal string being used as one. `deviceDetails.deviceModel` is used as a
substring test and as the range-mapping fallback.

## 3. Writes census — nothing in either body produces the field

| Probe (same scanner, same bodies) | `patient-main.js` | `6746` |
|---|---:|---:|
| `deviceDetails` occurrences | **3** (all reads) | **0** |
| `deviceDetails:` (object-literal key / TS annotation) | **0** | 0 |
| `deviceDetails=` / `.deviceDetails=` (assignment) | **0** | 0 |
| `sensorModel` occurrences | **5** (2 expressions) | 0 |
| `sensorModel=` | **0** | 0 |
| `sensorModel:` | **2 — both ternary colons, not literals** (see §3.1) | 0 |
| `deviceModel` occurrences | 27 (reads + mapping use) | 0 |
| `sensorProductModel` | **0** | 0 |
| `dashboardData` writes | **2 dispatches**: `{dashboardData:j}` (call at 2160961) and `{dashboardData:null}` in `ngOnDestroy` (call at 2141344) | 0 |

**There is no producer of `deviceDetails` in the client, and no writer of
`sensorModel` at all.** The one component that reads the field also dispatches
`null` over the state on destroy (2141352) — a *clear*, not a fill. `createReducer`
has **0 occurrences** in the body, and `forFeature(` appears 4× but never for
`"Dashboard"`: the feature's reducer registration is not in this bundle, which is
consistent with `loadChildren:()=>i.e(8699)…DashboardModule` at 2159533 and with
the `"Dashboard"` string having exactly **1** occurrence in the whole body
(2086521, the feature selector).

### 3.1 The trap this pass walked into and back out of

A regex for `sensorModel:` returns **2 hits** in `patient-main.js` — at 2135924 and
2138402 — and both are the **colon of a ternary**, not an object key:

```
…?b.sensorModel:null…            (2135924)
…?rr.sensorModel:null==rr?…      (2138402)
```

Read as an assignment this would have "proved" a producer two bytes from a reader
(`AGENTS.md` §6.2: a hit proves the token exists, not what it means). The
write-probe that discriminates is the **following character**: `=` never follows
the token in either body (0 hits), and every one of the 5 `sensorModel` occurrences
is preceded by `?.` or `.` — i.e. a member access on an object that came from
somewhere else. **Conclusion: 0 writes, on inspection, not on a count.**

A second, smaller trap: the 2 `NO_SENSOR` hits in `6746` are **substrings of
`NO_SENSOR_SIGNAL`** (offsets 91584, 91602 — an enum member assignment
`d.NO_SENSOR_SIGNAL="NO_SENSOR_SIGNAL"`), not the sentinel. The quoted literal
`"NO_SENSOR"` has **0** occurrences in `6746` and **2** in `patient-main.js`
(2135828, 2138318), both being the real guard. A cross-body "sentinel present"
claim made from the substring count would have been false.

## 4. What is OBSERVED, what is INFERRED, and the one gap

### 4.1 The gap, stated before it is used

**The storing reducer's body is not on this disk.** `loadChildren:()=>i.e(8699)`
names the chunk; `.loop/av-assets/` holds exactly two files and neither is it; a
captured **header** for `k-8699-…js` exists (`HTTP/2 200`, `application/javascript`,
`etag: W/"400-659f36cf22f00"`, 2026-10-13) but **no body**. So "the reducer stores
`action.dashboardData` unchanged" is **INFERRED**, from three things that are not
inferences: (i) the dispatch payload is the raw response object `j`; (ii) the same
class reads top-level response members off `route.snapshot.data.dashboardData`,
i.e. the resolver output is the response object; (iii) `rl` composes
`dashboardData.ResponsePayload`, and the resolver itself reads `j.ResponsePayload`
— so the envelope key survives the round trip. **A reducer that stuffed a
`deviceDetails` object into an HTTP response would be the surprising case, and it
would have to invent exactly the member this pass is looking for; nothing observed
supports it, and nothing observed excludes it.**

### 4.2 The second, larger gap: no response body exists locally

**No file under `/srv/projects/carelink-api-research` or the scratch tree contains
a captured patient response body** — `grep -rl '"mgdl"'` over `*.json`/`*.jsonl`
returns nothing, and CQ committed a value table, not a body. So the sentence
"`ResponsePayload` carries a `deviceDetails` member" is **INFERRED from the client
that reads it**, not observed. What *is* observed about the wire (`OBSERVED`, one
source) is that the live payload has **no `sensorModel` key and no `deviceModel`
key anywhere** by recursive scan, and carries `sensorProductModel = "SKU-"` instead
[source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md] §2,
[source: findings-log/2026-12-15-area-cz-devicemodel-live/FINDINGS.md] §2,
re-sampled identically 30.5 s later
[source: findings-log/2026-12-15-area-dn-sensorproductmodel-reader/FINDINGS.md] §1.

**Composing the two, with the composition labelled:** if that payload shape holds,
then at read A `m` is `null` (`pumpWithSensor=false, standaloneSensor=false`) and
at read C `vr` is `undefined` (→ `deviceRange` defaults 40–400), *because a
recursive scan found neither `sensorModel` nor `deviceModel` anywhere in the body —
including under any `deviceDetails` parent.* **INFERRED**, and it rests on a single
source: one account, one payload shape, one day, two samples 30.5 s apart. It is
not asserted as a live-portal observation. It is the reason §7's successor is one
request and not zero.

### 4.3 Classes

| Claim | Class | Evidence |
|---|---|---|
| `deviceDetails` has 3 occurrences in `patient-main.js`, 0 in `6746`; all 3 are reads from `rl` | **OBSERVED** | §0 digests, §1 row 9, §2 |
| `sensorModel` has 5 occurrences, 2 expressions, **0 writes**; 0 in `6746` | **OBSERVED** | §2, §3, §3.1 |
| The producer is `dispatch(Rk({dashboardData:j}))` in the `dashboard` route resolver, `Rk` = `[Load Dashboard Success]` | **OBSERVED** | 2160969, 3329520/3329410 |
| The slice read is `Dashboard.dashboardData.ResponsePayload` | **OBSERVED** | 2086521, 2086628, 2086711 |
| The response is fetched from `target_url` + `dashboard.base_uri` = `/connect/retina/v1/personalWebView`, authenticated | **OBSERVED** (code) / **PUBLISHED** (the pointer's value) | 2157650; docs/04:54; published-pointers:225 |
| The storing reducer keeps `action.dashboardData` unchanged | **INFERRED** (chunk 8699 body absent; header only) | §4.1 |
| `ResponsePayload` carries a `deviceDetails` member on the wire | **INFERRED** from the reader; **no local body** | §4.2 |
| On the observed payload the field is absent, so both readers fall to their null/default branches | **INFERRED** from CQ/CZ's recursive negative; one source | §4.2 |
| Nothing in either body writes `sensorModel` | **OBSERVED** | §3 |
| The field is used as a **map key**, never displayed as text | **OBSERVED** for the code | §2 |

**No strength word is used anywhere in this file.** Every quantitative claim rests
on one author's artefacts (`patient-main.js`, the CQ/DN/CZ payload samples); §2.1's
independence count is **1**, so `independently`, `corroborated` and `confirms` are
all barred here — including for the JSMAP-HUNT line that quotes the same
expression (`y.deviceDetails.sensorModel`, [source:
findings-log/probe-2026-10-08/recon/JSMAP-HUNT.md:265]), which is the **same
author** and the **same body**.

## 5. Controls

| Control | Result | What it rules out |
|---|---|---|
| Reader-positive in the same body | `sensorModel` 5, two expressions, both provably reading `…deviceDetails.sensorModel` | the 0-write census is not a scanner failure |
| Twin-token discrimination | `sensorProductModel` **0** in both bodies while `sensorModel` = 5 | a substring artefact — the two tokens are disjoint (`AGENTS.md` §6.2) |
| Quoted-sentinel check | `"NO_SENSOR"` **2** in `patient-main.js`, both real guards; **0** in `6746` once the substring `NO_SENSOR_SIGNAL` is excluded | the readers are not a minification coincidence, and a cross-body sentinel claim made from substring counts would be false (§3.1) |
| Assignment-shaped probe | `sensorModel=` 0; `deviceDetails:` 0; `deviceDetails=` 0; `sensorModel:` 2 (both ternary colons) | a producer would have to be a write, and the write probe finds none |
| Wider vocabulary | `deviceModel` 27 in `patient-main.js`, `deviceFamily` etc. present | the bundle does carry the device vocabulary; `sensorProductModel`'s absence is a word choice, not a missing app |
| Independent-but-same-shape control body | the **clinic** bundle `aq-assets/main.js` (3 397 615 B, `2a7fa8e7…`): `deviceDetails` **0**, `sensorModel` **3**, and those 3 read a device object passed **as a parameter** (`function e(a){a.sensorModel…a.deviceModel}` at 2642371; selector factory `Ha=Qe=>…Qe.sensorModel…Qe.deviceModel` at 3296604) — no `deviceDetails` parent at all | the `deviceDetails` parent is **patient-bundle-specific wiring**, not a shared convention; and the same two fields are read there too, so the patient bundle's 0-write census is a property of that artefact, not of the vocabulary |
| Route-identity control | `dashboardData` = 11 occurrences, 2 of them dispatches (fill at 2160969, clear at 2141352), and 3 reads off `route.snapshot.data.dashboardData` | the state field is the response object; there is exactly **one** fill path |
| Lazy-chunk honesty | chunk `8699` body **absent**; header-only capture cited | no claim is made about a body that was not read |

## 6. Close position

**Closes POSITIVE, with the wire-presence half bounded rather than closed.**

The question EI inherited from DN — *"which component produces
`deviceDetails.sensorModel`"* — has a single answer with offsets: the component is
the **`app-dashboard` component's store selectors**, and the producer is not a
client at all. `deviceDetails` arrives as a member of the authenticated
`personalWebView` response, is dispatched whole as `dashboardData` by the route
resolver's `[Load Dashboard Success]` action, and is selected back out as
`dashboardData.ResponsePayload`. **No component writes `sensorModel`; no component
constructs `deviceDetails`.** The portal's sensor-model path is therefore **live
code fed by a wire field**, not a dead UI path with a hard-coded value — and the
`"NO_SENSOR"` sentinel is a guard against a *sentinel the server may send*, not a
client-side placeholder.

The one thing this pass cannot close offline is whether the server actually sends
a `deviceDetails` object on this account, because **no response body exists in the
repo**. Given the observed absence of `sensorModel`/`deviceModel` keys (one
source), the likeliest reading is that the branch never fires on this payload —
which converts EI's open half into a **one-request** question, not a research area.

## 7. Successor **FB**

**One request, recursive key scan for `deviceDetails` on the authenticated
`personalWebView` response — 1 of a 1 cap.** The pass is: fetch once, recurse the
body for the key `deviceDetails`, and record (a) present/absent, (b) if present,
its **member key set** (names only — no values, no identifier), and (c) whether
`sensorModel` appears as one of those names. That single boolean decides the
remaining half: **present with `sensorModel`** → the path is live and the CQ
recursive negative is contradicted (a correction, not a confirmation); **present
without it** → the field is dead on this account but the reader is correct;
**absent** → `deviceDetails` is a *different route's* envelope member and the
successor mints as a hunt for the response that carries it. Do **not** re-mint
"grep the client for `sensorProductModel`" (closed at 2 of 2 available bodies) and
do **not** re-mint "trace the `deviceDetails` producer" — it is answered above for
every byte on this disk.

**Second, cheap and offline-only, if the chunk corpus is ever committed:** read
chunk `8699`'s body and confirm the `[Load Dashboard Success]` reducer case stores
`action.dashboardData` unchanged. That replaces §4.1's INFERRED with OBSERVED and
requires **0** requests. Until then the reducer step stays labelled.

## 8. Limits

1. **Two bodies, one component.** 3 518 849 B across `patient-main.js` and one
   101 594 B chunk. The patient corpus is described as 211 bodies; **that corpus is
   not on this disk**. A third body could carry a `deviceDetails` *writer* — nothing
   in these two does.
2. **No response body anywhere on disk.** The wire presence of `deviceDetails` is
   INFERRED from the reader, and the only wire facts used (recursive absence of
   `sensorModel`/`deviceModel`) are one source, one account, one day, 2 samples
   30.5 s apart.
3. **The storing reducer is unread** (chunk `8699`, header only). §4.1 labels what
   that costs.
4. **`deviceModelMapping`'s runtime table is unread** — the field this component
   keys the sensor model into is a server-supplied config object whose populated
   form is unobserved ([source:
   findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md] §1). So even a
   live `sensorModel` value could miss the map.
5. **Values only.** No identifier, serial, patient id, device id or token was
   extracted or written; the only payload strings quoted in this file are the field
   names and the `"NO_SENSOR"` sentinel, all of which are already published in the
   repo's findings log.
6. **Two route strings are cited, not re-fetched.** `/connect/retina/v1/personalWebView`
   comes from the published config pointer and the existing docs; this pass made no
   request to confirm it still resolves.

## Citations

[source: findings-log/2026-12-15-area-dn-sensorproductmodel-reader/FINDINGS.md]
[source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md]
[source: findings-log/2026-12-15-area-cz-devicemodel-live/FINDINGS.md]
[source: findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md]
[source: findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md]
[source: findings-log/2026-10-12-published-pointers/FINDINGS.md]
[source: findings-log/probe-2026-10-08/CHUNK-CORPUS-FINDINGS.md]
[source: findings-log/probe-2026-10-08/recon/JSMAP-HUNT.md]
[source: docs/04-configuration.md]
[source: docs/07-admin-portal-and-reporting.md]
[source: docs/11-suggested-research-areas.md]
