# Area DC — where does the clinic's `deviceModelConfig` come from, and does anything unauthenticated carry the four long `PUMP` keys? (2026-12-15)

**Claim:** #355 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

**Cap:** 0 requests. **Used:** **0 of a 0 cap.** **Ledger:** none — no `results.jsonl` exists or is needed: no GET, no OPTIONS, no POST, no token, no cookie, no DNS, no network of any kind. The ≥ 2 s same-host rule is stated and vacuous: there is no request, so no same-host pair to space. Every byte read below is a local file already on disk. The untracked cache path holding the 225 bodies is deliberately not written into this file; only digests and byte lengths are recorded.

## Verdict

**The population source is determined, and it is authenticated.** `deviceModelConfig` is never assigned in either chunk body — it is a component **`@Input` in both consumers**, fed from `deviceModelConfig$ = this.store.select(<selector>.ylj)`. That selector resolves, through three eager-build barrels, to **`configState.deviceModelMapping`**, which is initialised `null` and is written by exactly **one** reducer case, `[Config] load device model mapping config success`, whose **one and only** dispatch sits inside a wrapper service method that fires after `GET hcp/configuration/appContext` resolves and passes `response.deviceModelMapping`. The action's trigger half, `[Config] load device model mapping config`, is exported and **dispatched nowhere** (0 references).

**The unauthenticated half splits, and the halves must not be merged:**

- **Static build asset — YES.** The clinic eager build body `main.fb5f8cb7eb60c4d5.js` (3 397 615 B, `2a7fa8e7…`) is served **200 with `sent_headers: (none)`** on three hosts, and that body carries all four long keys **once each**, in the static `PUMP` table of webpack module `68462` (`MMT-1884XCU` byte 3 001 658, `MMT-1885XCE` 3 001 819, `MMT-1886XCE` 3 001 980, `MMT-1886XCF` 3 002 062), each mapped to `{name:"MiniMed\u2122 780G",shortName:"780G",webDashboardEnabled:!1}`.
- **Runtime response — NO, at 0 requests.** The route that actually populates `deviceModelConfig` refuses an anonymous request: `/hcp/configuration/appContext` is **401, 48 B, `247825a4…`** on `carelink.medtronic.com`, `carelink.medtronic.eu` and `carelink-support.medtronic.com` with `X-System-ID: ProWeb` and no credential. **No captured response body anywhere in this repo contains `deviceModelMapping`** — 0 of 0 — so what the authenticated payload's `PUMP` section holds is unobserved.

**The static key rows and the runtime table are not the same object.** The eager literal has four families — `PUMP` (58 `MMT-` codes + `DEFAULT`), `SENSOR` (23 keys incl. `DEFAULT`: 11 `MMT-` codes, 2 hyphen-less `MMT` codes, 9 `SKU-` codes), `StandaloneCGM` (13 keys incl. `DEFAULT`: 6 `MMT-` codes, 4 `CSS` key strings for 2 codes, 2 `*_snapshot`) and `InsulinDelivery` (1 `MMT-` code + `DEFAULT`); it carries **no** `OLID_SENSOR`, `OLID_APP` or `configState` reference and is **never dispatched into the store**. The chunk reader reads `this.deviceModelConfig?.OLID_SENSOR`, `.InsulinDelivery`, `.OLID_APP` and iterates `Object.values(this.deviceModelConfig)` — a runtime object the literal does not shape. That the shipped `PUMP` rows and the served `deviceModelMapping` agree is **not established**: it is the one missing artefact.

**Not claimed:** that the authenticated `appContext` response carries `PUMP` rows for the four keys; that a clinician's rendered view shows `MiniMed™ 780G` for them; that `hcp/configuration/appContext` is the only server-side source of that object beyond the clinic build; or anything about a build other than the two bodies named here.

## 1. Bodies, digests, and one correction to the brief

Three bodies were read, each admitted only after its own digest and byte length were recomputed on disk **before** any byte was searched.

| Body | Path (requested) | Bytes | SHA-256 | Re-assertion |
|---|---|---:|---|---|
| `body-17.js` | `/391.6eb37181e753a853.js` | 218 752 | `442272ed1dff2a280eb5782ddccfd21f8c8e3b0f08eae45c1ef8d57b723deac0` | row `seq 17`, `id 391` of the clinic denominator |
| `body-215.js` | `/9448.1ea5c77dff62bced.js` | 168 374 | `16a4fcca584aa1dc9d097e51d6901120ee911854ffdc543b4646a857fdeb0ae6` | row `seq 215`, `id 9448` of the clinic denominator |
| eager build | `/main.fb5f8cb7eb60c4d5.js` | 3 397 615 | `2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba` | recomputed; matches area AV's pin and area DD's `seq 5` / `seq 10` rows |

**Corpus assertion.** All **225** clinic lazy-chunk bodies matched, **225 of 225**, 0 mismatches, **4 374 660 B**, **225 distinct digests**, admitted in full.

**Correction to the brief, not to the record.** The task named `findings-log/2026-10-13-area-k-patient-chunks/results.jsonl` as the clinic denominator. That file exists but holds **215** rows (213 of them `200`) and is not the 225-row clinic denominator; the 225-row file whose rows these bodies match is [source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl]. Both files were read; only the latter reproduces 225/225. Recorded here so the citation is not carried forward by the wrong path — §6 failure mode 6.

## 2. Every `deviceModelConfig` site in the two chunks — 30 occurrences, 2 bodies

Snippets are exact, centred on the token, ≤ 80 characters; `…` marks the window edge, not omitted code. In a snippet, `\|` stands for a literal `|` — markdown table cells cannot carry an unescaped pipe, so that one character is shown escaped and is the only alteration to any quoted byte.

### 2.1 `body-17.js` (`/391.6eb37181e753a853.js`, `442272ed…`) — 20 occurrences

| # | byte offset | snippet |
|---:|---:|---|
| 1 | 165325 | `…SensorOverlayIsAvailable()),e.deviceModelConfig&&!e.deviceMo…` |
| 2 | 165347 | `…le()),e.deviceModelConfig&&!e.deviceModelConfig.isFirstChang…` |
| 3 | 165384 | `…odelConfig.isFirstChange()&&e.deviceModelConfig.previousValu…` |
| 4 | 165420 | `…ModelConfig.previousValue!==e.deviceModelConfig.currentValue…` |
| 5 | 169267 | `….deviceMapping=(0,lt.dZ)(this.deviceModelConfig),this.device…` |
| 6 | 169526 | `….deviceRange=(0,lt.gg)(a,this.deviceModelConfig,this.deviceM…` |
| 7 | 169621 | `…t.lD)(this.deviceModelId,this.deviceModelConfig),this.standa…` |
| 8 | 169696 | `…t.xi)(this.deviceModelId,this.deviceModelConfig),this.isStan…` |
| 9 | 169913 | `…onfigEnabled=(0,lt.TP)(e,this.deviceModelConfig,this.dashboa…` |
| 10 | 170287 | `…t.AI)(this.currentSensor,this.deviceModelConfig),this.device…` |
| 11 | 170643 | `…otaDeviceModelPreParsing,this.deviceModelConfig)??"",(0,lt.M…` |
| 12 | 170767 | `…t.AI)(this.currentSensor,this.deviceModelConfig)??"",(0,lt.r…` |
| 13 | 170839 | `…otaDeviceModelPreParsing,this.deviceModelConfig,this.deviceT…` |
| 14 | 171004 | `…void 0:e.split(","))??[],this.deviceModelConfig,(null==(a=th…` |
| 15 | 182442 | `…oading:"isDynamicDataLoading",deviceModelConfig:"deviceModel…` |
| 16 | 182461 | `…taLoading",deviceModelConfig:"deviceModelConfig",currentDevi…` |
| 17 | 210573 | `…=this.store.select(k.B_),this.deviceModelConfig$=this.store.…` |
| 18 | 214833 | `…ding","isDynamicDataLoading","deviceModelConfig","showBanner…` |
| 19 | 216584 | `…42,a.isDynamicDataLoading$))("deviceModelConfig",t.bMT(10,44…` |
| 20 | 216617 | `…iceModelConfig",t.bMT(10,44,a.deviceModelConfig$))("showBann…` |

**What each group is.** Sites 1–4 are inside `ngOnChanges`: `e.deviceModelConfig` is a `SimpleChange`, tested `isFirstChange()` / `previousValue!==currentValue`, and on a change it calls `this.parseDeviceModelRelatedInfo()` and `this.setDeviceFotaDetails()`. Sites 5–14 are inside the method `parseDeviceModelRelatedInfo(){` (defined at byte 168 722) and derive component state from `this.deviceModelConfig` through the helper namespace `lt` (`dZ`, `gg`, `lD`, `xi`, `TP`, `AI`, `rM`). Sites 15–16 are the component's `inputs:{…deviceModelConfig:"deviceModelConfig"…}` declaration; 18 is a state-key list; 17 is the store selector; 19–20 bind `a.deviceModelConfig$` into the template under the name `deviceModelConfig` (`t.bMT(…,44,…)` is a pure-pipe memo slot). **There is no `deviceModelConfig=` assignment in this body (0).**

### 2.2 `body-215.js` (`/9448.1ea5c77dff62bced.js`, `16a4fcca…`) — 10 occurrences

| # | byte offset | snippet |
|---:|---:|---|
| 1 | 113252 | `…!(!Object.keys((null==(r=this.deviceModelConfig)?void 0:r.OL…` |
| 2 | 113417 | `…)\|\|Object.keys((null==(g=this.deviceModelConfig)?void 0:g.In…` |
| 3 | 113570 | `… n=Object.keys((null==(a=this.deviceModelConfig)?void 0:a.OL…` |
| 4 | 117640 | `…const a of Object.values(this.deviceModelConfig))if(a.hasOwn…` |
| 5 | 118831 | `…latestSegment:"latestSegment",deviceModelConfig:"deviceModel…` |
| 6 | 118850 | `…stSegment",deviceModelConfig:"deviceModelConfig"},outputs:{i…` |
| 7 | 121444 | `…this.store.select(R.cq0),this.deviceModelConfig$=this.store.…` |
| 8 | 125275 | `…iod-picker-no-data-text"],[3,"deviceModelConfig","latestSegm…` |
| 9 | 127028 | `…s$))?11:13,a),e.R7$(3),e.Y8G("deviceModelConfig",e.bMT(15,44…` |
| 10 | 127061 | `…iceModelConfig",e.bMT(15,44,n.deviceModelConfig$))("latestSe…` |

**What each group is.** 1–3 read the three optional families `this.deviceModelConfig?.OLID_SENSOR` / `.InsulinDelivery` / `.OLID_APP` behind `??{}`, each folded through `Object.keys`. 4 is the reader `mapDeviceModelName(t)` at byte 117 578 iterating `Object.values(this.deviceModelConfig)` and testing `a.hasOwnProperty(t)`. 5–6 are the `inputs:` map; 8 the template key list; 7 the store selector; 9–10 the template binding of `n.deviceModelConfig$`. **No `deviceModelConfig=` assignment in this body (0)** — the property is an `@Input` here too.

**Chunk-side negatives, on the same bodies:** `deviceModelMapping` **0/2 bodies**, `configState` **0**, `appContext` **0**, `hcp/configuration` **0**. The chunks contain no population code at all; they only consume.

## 3. Every `deviceModelMapping` / `mapDeviceModelName` / key site in the eager build

`deviceModelConfig` is **0** in this body; the store field it reads is `deviceModelMapping` (**5** occurrences) and the reader is `mapDeviceModelName` (**2**).

| # | byte | snippet (≤80) | role |
|---:|---:|---|---|
| 1 | 1242430 | `…Mz)(zt,ht=>null==ht?void 0:ht.deviceModelMapping),(0,e.Mz)(z…` | second, **discarded** selector on the `appContext` slice state (the assignment `ca=(<expr1>,<expr2>)` keeps only the second) |
| 2 | 2862613 | `…oductInfo:null,crmConfig:null,deviceModelMapping:null,countr…` | initial state of the config reducer `Ph`, field literally `null` |
| 3 | 2864823 | `…(Wa.xT,(W,{config:A})=>({...W,deviceModelMapping:A})),(0,Vi.…` | **the only reducer case that writes the field** |
| 4 | 3290933 | `…ppConfig),b=(0,a.Mz)(v,Qe=>Qe.deviceModelMapping),I=((0,a.Mz…` | **the selector**: `b = createSelector(createFeatureSelector("configState"), s=>s.deviceModelMapping)` |
| 5 | 3310880 | `….dispatch((0,b.xT)({config:ee.deviceModelMapping}))}))}getUs…` | **the only dispatch of the success action**, inside a wrapper `loadAppContext()` |

`mapDeviceModelName` — definition at byte 3 127 967, call site 3 127 718:

| byte | snippet | note |
|---:|---|---|
| 3127718 | `…deviceModelAlias;const j=this.mapDeviceModelName($.deviceModel,B);…` | caller passes the mapping in as argument `B` |
| 3127967 | `…(...V)}return{dataProvider:I}}mapDeviceModelName(b,B){var I;…` | arity 2, `Object.values(B)`, returns `features.dataCalendar\|\|null` — **no `shortName` branch**, unlike the chunk copy |

**The static table.** Module `68462` (head at byte 2 999 302) opens `r.d(Z,{Z:()=>e,v:()=>a});const e={PUMP:{DEFAULT:{name:"",…},` and closes `…}};var a=function(n){return n.SIMPLERA_SYSTEM="Simplera\u2122 system",n}(a||{})`. Families: `PUMP` (**58** `MMT-` codes + `DEFAULT`), `SENSOR` (23 keys incl. `DEFAULT`: 11 `MMT-`, 2 hyphen-less `MMT`, 9 `SKU-`), `StandaloneCGM` (13 keys incl. `DEFAULT`: 6 `MMT-`, 4 `CSS` key strings for 2 codes, 2 `*_snapshot`) and `InsulinDelivery` (1 `MMT-` + `DEFAULT`). No `OLID_SENSOR`, no `OLID_APP`, no `configState`.

| key | byte | snippet |
|---|---:|---|
| `MMT-1884XCU` | 3001658 | `MMT-1884XCU":{name:"MiniMed\u2122 780G",shortName:"780G",webDashboardEnabled:!1}` |
| `MMT-1885XCE` | 3001819 | `MMT-1885XCE":{name:"MiniMed\u2122 780G",shortName:"780G",webDashboardEnabled:!1}` |
| `MMT-1886XCE` | 3001980 | `MMT-1886XCE":{name:"MiniMed\u2122 780G",shortName:"780G",webDashboardEnabled:!1}` |
| `MMT-1886XCF` | 3002062 | `MMT-1886XCF":{name:"MiniMed\u2122 780G",shortName:"780G",webDashboardEnabled:!1}` |

These four byte positions are the ones area BH recorded for build A; the re-read agrees with them (same body, one source — agreement, not a second measurement).

## 4. The trace, end to end

```mermaid
flowchart TD
    A["[UserAppContext] load appContext<br/>module 58990, byte 2 642 480"] -->|"filter Cr.Rr"| B["effect loadAppContext$<br/>byte 2 893 321, dispatch:false"]
    B --> C["userService.loadAppContext()<br/>wrapper byte 3 310 713"]
    C --> D["userHttpService.loadAppContext()<br/>module 59848, byte 2 646 785"]
    D -->|"http.get(route literal ySn)"| E["GET hcp/configuration/appContext<br/>literal in module 66703"]
    E -->|"200 + body"| F{"anonymous?"}
    F -->|"observed 401 / 48 B on 3 hosts"| G["no payload, nothing dispatched"]
    F -->|"authenticated (unobserved)"| H["dispatch [Config] load device model mapping config success<br/>{config: response.deviceModelMapping}<br/>byte 3 310 880"]
    H --> I["configState reducer Ph<br/>on(Wa.xT, ...deviceModelMapping:A) byte 2 864 823"]
    I --> J["selector b = configState.deviceModelMapping<br/>module 92582 byte 3 290 933; exported yl"]
    J --> K["barrel 35527 yl:()=>e.yl (e=r(92582))"]
    K --> K2["barrel 2728 ylj:()=>e.yl (e=r(35527))"]
    K2 --> L["barrel 97298 ylj:()=>n.ylj (n=r(2728))"]
    L --> M["body-17 deviceModelConfig$ = store.select(F.ylj)<br/>F=g(97298) at byte 12 978"]
    L --> N["body-215 deviceModelConfig$ = store.select(R.ylj)<br/>R=s(97298) at byte 1 279"]
    M --> O["template binds deviceModelConfig$ to @Input deviceModelConfig"]
    N --> O
    O --> P["body-215 mapDeviceModelName(t), byte 117 578<br/>hasOwnProperty over Object.values(...)"]
    Q["static literal module 68462<br/>PUMP incl. the four long keys"] -.->|"never dispatched; 0 references from the store"| I
```

Numbered, with the exact anchors:

1. **Actions module `14268`** (head byte 193 433) exports `AN:()=>U` and `xT:()=>R`, where `U=(0,e.VP)("[Config] load device model mapping config")` (byte 195 010) and `R=(0,e.VP)("[Config] load device model mapping config success",(0,e.xk)())` (byte 195 066).
2. **The trigger half is dead in this build.** The identifier `AN` occurs once — its own export at byte 193 470 — and `U` once, at its definition (byte 195 010). The other `\bAN\b` hits are not identifiers: **24** are the `"AN"` Unicode bidi class literal, one is the words `IN AN ACTION OF CONTRACT` in a licence comment (byte 2 260 071), one is the object key `AN:3` in the same bidi table (byte 2 360 443). Total `\bAN\b` 27, identifier 1. Reference count for the success action on the same scan: **2** — `Wa.xT` (reducer, byte 2 864 794) and `b.xT` (dispatch, byte 3 310 863).
3. **Reducer, byte 2 864 823**, in reducer `Ph` opened at byte 2 862 613 with `deviceModelMapping:null`: `(0,Vi.on)(Wa.xT,(W,{config:A})=>({...W,deviceModelMapping:A}))`. `Wa=r(14268)` at byte 2 857 322 and `Vi=r(86332)` at 2 856 404.
4. **Slice registration, byte 2 870 116:** `$f={configState:function Ru(W,A){return Ph(W,A)},userState:Nu,router:Ve.C_,systemRequirements:Lu.kf,clinicUsers:_f.j}` — the field lives under the feature key `configState`.
5. **Selector, module `92582` (head byte 3 289 830), bytes 3 290 794–3 290 933:** `v=(0,a.UX)("configState")` at 3 290 794 (the `configState` token at 3 290 806), then `b=(0,a.Mz)(v,Qe=>Qe.deviceModelMapping)` at 3 290 913; the module's export table at byte 3 290 100 states `yl:()=>b`. `docs/05` cites byte 3 290 926 for this expression — that is the start of the arrow function `Qe=>Qe.deviceModelMapping`; the token `deviceModelMapping` itself begins at 3 290 933. Same expression, different anchor, recorded so the two coordinates do not read as a contradiction.
6. **Three barrels, each re-exporting the next hop by module id:** module `35527` (head byte 1 736 622) closes `…});var e=r(92582)` and exports `yl:()=>e.yl` at byte 1 737 485; module `2728` (head byte 107 500) opens `var e=r(35527),a=r(24002),n=r(75338),…` and exports `ylj:()=>e.yl` at byte 108 235; module `97298` (head byte 3 316 852) opens `var e=r(26889),a=r(15113),n=r(2728),f=r(82086),m=r(42205)` and exports `ylj:()=>n.ylj` at byte 3 320 962. Each hop is an id, so the chain is checkable hop by hop and no hop is a name match.
7. **Chunk consumers import that barrel by id**, not by name: body-17 `F=g(97298)` at byte 12 978, body-215 `R=s(97298)` at byte 1 279; both then read `.ylj` (body-17 byte 210 573, body-215 byte 121 444). Chunk selection and eager definition therefore name the same module.
8. **The dispatch, byte 3 310 880**, in a wrapper class method: `loadAppContext(){return this.userHttpService.loadAppContext().pipe((0,o.M)(ee=>{this.store.dispatch((0,B.QC)({appContext:ee})),this.store.dispatch((0,b.xT)({config:ee.deviceModelMapping}))}))}`. `b=r(14268)` at byte 3 308 383.
9. **The HTTP call, module `59848`, byte 2 646 785:** `loadAppContext(){return this.http.get(m.ySn).pipe((0,n.W)(()=>a.w))}`; `m=r(66703)` and module `66703` (head byte 2 759 689) resolves `ySn:()=>a` where `a="hcp/configuration/appContext"`. The sibling literals in the same const block are the other clinic routes (`hcp/configuration/productContext`, `…/user`, `…/application`, `…/access/config`, `hcp/sso/*`, and the `hcp/configuration/public/*` set) — **no** `model`, `device` or `deviceModelMapping` route exists among them.
10. **What triggers the call:** the effect `loadAppContext$` at byte 2 893 321 is `(0,ge.EH)(()=>this.actions$.pipe((0,ge.gp)(Cr.Rr),(0,de.B)(500),(0,Ko.E)(…productContext frequency…),(0,$a.n)(()=>this.userService.loadAppContext())),{dispatch:!1})`, with `Cr.Rr` = `"[UserAppContext] load appContext"` (module 58990, head byte 2 642 480). The same response is also spread wholesale into the `appContext` slice at byte 2 870 116: `(0,Vi.on)(Cr.QC,(W,{appContext:A})=>({...W,...A,appContextLastFetched:Date.now()}))` — so if the payload carried `deviceModelMapping` it would land in two places, but only `configState` is what the chunks select.

**One path, one writer.** The field has 5 occurrences in 3 397 615 bytes: a discarded selector read on the `appContext` slice (byte 1 242 430), the initial value (2 862 613), the reducer case (2 864 823), the selector definition (3 290 933), and the single dispatch (3 310 880). Nothing else in the clinic eager build assigns it, and the static literal never reaches the store.

## 5. The unauthenticated question, answered in two halves

**(a) The build asset is served with no credential and carries the four keys.** Committed rows for the exact body that holds them:

| Area | seq | Host | Path | Status | Bytes | SHA-256 | sent_headers |
|---|---:|---|---|---:|---:|---|---|
| DD | 5 | `carelink.medtronic.com` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3 397 615 | `2a7fa8e7…` | `(none)` |
| DD | 10 | `carelink.medtronic.eu` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3 397 615 | `2a7fa8e7…` | `(none)` |
| AB | 1 | `carelinkhp.minimed.eu` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3 397 615 | `2a7fa8e7…` | `(none)` |
| AB | 2 | `carelink.medtronic.com` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3 397 615 | `2a7fa8e7…` | `(none)` |
| AB | 3 | `carelink.medtronic.eu` | `/main.fb5f8cb7eb60c4d5.js` | 200 | 3 397 615 | `2a7fa8e7…` | `(none)` |

`DD seq 15` on `carelink-support.medtronic.com` for the same path is the **5 518 B `text/html` fallback** (`f637c8d0…`), not the bundle — the support-host build is a different name, and that row is not used here.

So for the four keys the answer is **yes at 0 requests: a stranger can read the four keys and their `MiniMed™ 780G` names out of a credential-less static GET.** That asset is a *literal*, not the state the UI renders from.

**(b) The response that assigns `deviceModelConfig` is not anonymous.**

| Host | Path | Status | Bytes | Body SHA-256 | sent_headers |
|---|---|---:|---:|---|---|
| `carelink.medtronic.com` | `/hcp/configuration/appContext` | **401** | 48 | `247825a4…` | `X-System-ID: ProWeb` |
| `carelink.medtronic.eu` | `/hcp/configuration/appContext` | **401** | 48 | `247825a4…` | `X-System-ID: ProWeb` |
| `carelink-support.medtronic.com` | `/hcp/configuration/appContext` | **401** | 48 | `247825a4…` | `X-System-ID: ProWeb` |

A 48 B `application/json` 401 with an identical digest on all three hosts is a gate, not a payload. **0 captured response bodies in this repo contain `deviceModelMapping`**; a repository-wide grep returns the name only in build bodies and in committed findings-log text that discusses it (26 artefacts), not in any response capture.

## 6. What is missing, exactly

One artefact and one check:

1. **A single authenticated `GET hcp/configuration/appContext` response body.** That body's `deviceModelMapping.PUMP` (or whatever the top-level family keys are named) is the only thing that can say whether the served table repeats `MMT-1884XCU`/`MMT-1885XCE`/`MMT-1886XCE`/`MMT-1886XCF`. Offline this cannot be reached: the route returns 401/48 B without a token; no captured body exists; the repo holds no fixture of the response shape. **Do not infer the rows from the literal** — the literal is a different object (§Verdict, §3), and an inference here would be exactly the failure §6.5 describes.
2. **Whether the deployed `deviceModelMapping` has the `OLID_SENSOR` / `OLID_APP` families** the chunk reader probes. Both reads are `??{}`-guarded, so a response without them still renders — absence at runtime would be silent, which is why the payload, not the code, is the deciding artefact.

Everything else the question asked is answered from bytes on disk: the slice (`configState`), the selector chain (`ylj` → `yl`), the action (`[Config] load device model mapping config success`), the service (`userHttpService.loadAppContext`), the endpoint (`hcp/configuration/appContext`), and the fact that the only unauthenticated carrier is the static bundle.

## 7. Controls

| Control | Result | What it rules out |
|---|---|---|
| Positive, same reader, eager body: `deviceModelMapping` | **5** hits, all enumerated | the scan returns non-zero on the body where the four keys are 1 each |
| Positive, chunk bodies: `ylj` | body-17 **1**, body-215 **2** | the selector token is findable in the chunks |
| Positive, eager: `loadAppContext` / `hcp/configuration` / `appContext` / `configState` | **5 / 21 / 9 / 2** | the endpoint and slice names exist in the body |
| Positive, action wiring: `xT` references | **2** (`Wa.xT` reducer, `b.xT` dispatch) | the "one writer" claim is a counted claim |
| Negative, fabricated: `MMT-1884XCX`, `MMT-9999XZZ` | **0** in all three bodies | a near-miss string does not register as a key |
| Negative, chunk-side: `deviceModelMapping`, `configState`, `appContext`, `hcp/configuration` | **0, 0, 0, 0** in both chunks | the chunks really carry no population code |
| Negative, eager: `deviceModelConfig` | **0** in 3 397 615 B | the field name differs between the two layers (`deviceModelMapping` in the store, `deviceModelConfig` in the component) — the asymmetry is real, not a search artefact |
| Trap, `\bAN\b` | 27 hits, **1** is a JS identifier | minified-name searches pick up Unicode bidi strings; counted, not filtered silently |
| Trap, support host `main.*.js` | DD `seq 15` = 5 518 B `text/html` | the `carelinkhp` HTML-fallback trap (§7) applies to the support host too; that row is excluded |

## 8. Evidence classes

| Claim | Class | Source |
|---|---|---|
| 225/225 clinic bodies match their committed rows; 4 374 660 B; 225 distinct digests | **SOURCE-OBSERVED** (local artefact, digest re-asserted this pass) | K `results.jsonl`; this pass |
| Eager body `main.fb5f8cb7eb60c4d5.js` = 3 397 615 B, `2a7fa8e7…` | **SOURCE-OBSERVED** | recomputed on disk; DD `seq 5`, AV pin |
| `deviceModelConfig` 30 hits in 2 bodies, 0 assignments; `deviceModelMapping` 0 in the chunks | **SOURCE-OBSERVED** | §2, offsets given |
| The four keys, once each, in module `68462` `PUMP`, each → `MiniMed™ 780G` | **SOURCE-OBSERVED** | §3 offsets |
| The key rows round-trip to that name | **INFERRED** — the row's own `name` field is read literally, not produced by a resolver run; area BH did the resolver run (`dZ`→`Mk`) | §3; BH §3–§6 |
| `deviceModelConfig` = `configState.deviceModelMapping` via `ylj`→`yl` | **SOURCE-OBSERVED** for every hop (module ids and byte offsets in §4); the chunk-side identity rests on both chunk bodies naming the same imported module id `97298` | §4 |
| `configState.deviceModelMapping` is assigned only by `[Config] load device model mapping config success`, dispatched only from `loadAppContext()` after `GET hcp/configuration/appContext` | **SOURCE-OBSERVED** | §3 rows 3 and 5; §4.8–4.9 |
| The trigger action `[Config] load device model mapping config` is dispatched nowhere | **SOURCE-OBSERVED**, one minified-name scan of one body, with the `xT` positive control | §4.2 |
| The route refuses anonymous requests (401/48 B/one digest on 3 hosts) | **OBSERVED** (live responses, areas DD and AB, committed rows) | §5 table |
| The build asset is served with no credential | **OBSERVED** — `sent_headers: (none)`, 200, digest matches the analysed body | §5 table |
| The authenticated payload carries `PUMP` rows for the four keys | **NOT ESTABLISHED** — missing artefact, §6 | — |
| The static literal and the served `deviceModelMapping` are the same table | **NOT ESTABLISHED**; the bodies give two different objects (literal: `PUMP`/`SENSOR`/`StandaloneCGM`/`InsulinDelivery`; runtime reads `OLID_SENSOR`/`OLID_APP`) | §Verdict, §3, §6 |

**One source.** Every claim above rests on the vendor's own build bytes and the vendor's own responses; no second author is involved, so none of them carries a strength word.

## 9. Request accounting and limits

**0 of a 0 cap.** GET/OPTIONS/POST: none; no network, no token, no cookie, no authentication, no DNS, no wordlist, no chunk fetched. `results.jsonl` is absent because every step is a local read of three bodies whose digests were already pinned; the ≥ 2 s same-host rule generates no gap from zero requests.

**Limits.** (1) Scoped to the clinic build A (`2a7fa8e7…`) and two of its 225 lazy chunks — not the support-host build B (`a054555a0f22176e…`), not the `.eu` build body `dd-eu-05.b`, not a later deployment. (2) The identity of the chunk selector `ylj` rests on module id `97298` appearing in both chunk bodies and in the eager build; a build that renumbered that module would move the chain, and the two barrels are cited by byte so the hop is re-checkable. (3) Minified-name claims (`AN`, `xT`, `ylj`) are searches of one body at one digest; they are counted claims with controls, not proofs of absence in other builds. (4) The four-key presence in the literal is a *literal* census; it does not show the UI ever renders those names, and the render is authenticated and unobserved. (5) The negative on the chunks (no assignment) is corpus-scoped to the 225 bodies area K pinned. (6) The bodies are not committed; the census is re-derivable only from the local untracked copies plus the committed digests. (7) No pin was added: nothing here is a route-level assertion a sweep could re-check at zero cost, and the one route involved (`appContext`) already has a pinned 401 assertion in the AB family of checks.

## Successor suggestion

**DG — take the payload, not the code.** With an authenticated session, capture one `GET hcp/configuration/appContext` response (GET only, one request, well inside a 1-request cap) and answer two questions from its bytes: (a) do `MMT-1884XCU`/`MMT-1885XCE`/`MMT-1886XCE`/`MMT-1886XCF` appear under `deviceModelMapping.PUMP`, with what `name`/`shortName`; (b) which top-level family keys the served object actually has, against the chunk reader's three probes (`OLID_SENSOR`, `OLID_APP`, `InsulinDelivery`). That closes §6's missing artefact and decides whether the literal's `MiniMed™ 780G` rows are served or merely shipped. A second, cheaper successor if no session is available: **re-run this trace over the support build B** (`a054555a…`) to see whether build B's `configState` writer and its dispatch sites match A's — static, 0 requests.

## Citations

[source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl]
[source: findings-log/2026-10-13-area-k-clinic-denominator/FINDINGS.md]
[source: findings-log/2026-11-10-area-ab-hcp-direct/results.jsonl]
[source: findings-log/2026-11-10-area-ab-hcp-direct/FINDINGS.md]
[source: findings-log/2026-12-15-area-dd-fresh-envelope/results.jsonl]
[source: findings-log/2026-11-11-area-av-portal-device-table/results.jsonl]
[source: findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md]
[source: findings-log/2026-12-15-area-cr-clinic-pump-keys/FINDINGS.md]
[source: findings-log/probe-2026-10-08/recon/HCP-CONFIG-SCHEMA.md]
[source: docs/05-devices-and-vocabulary.md]
[source: docs/11-suggested-research-areas.md]
