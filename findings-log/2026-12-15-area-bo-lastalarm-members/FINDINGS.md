# Area BO — nine unread `lastAlarm` members across the named client corpora, and offline `version` / `pnpId` definitions

**Claim:** #319 · **Date:** 2026-12-15 · **Requests: 0 of a 0 cap** · **Revisions:** 0

## 0. Accounting, stated before the finding

**0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no fetch of any
kind, no token, no browser session. The only I/O was reading local files and writing
this log. There is **no `results.jsonl` in this directory on purpose** — a
zero-request pass has no request ledger, and an empty ledger would be a ledger
claiming to have sent nothing (which is true but adds no evidence). No capture or
binary body is committed with this log; the census is the tables below.

**Delay:** none applies — with **0 requests** there is no same-host pair, so the
repo's `≥2 s` spacing rule is vacuous here and no delay was measured or claimed.

The repository's mandatory PR gate separately re-runs the pinned 05 suite; those
harness requests are **not** part of this research pass's cap and support no claim
here.

**A zero-request pass has no live oracle.** The control is the digest assertion
below, done *before* any content was read, plus a positive control (a field known to
be read in the same classifier) and a fabricated-token negative control.

## 1. The corpora, asserted before reading

All bodies are local, untracked copies; only their digests and counts are recorded in
the repository. The untracked cache paths are deliberately not written into this
file. Every digest assertion below was computed on the bytes actually swept and
compared with the named committed record **before** any grep was run.

| corpus | bodies | bytes | digest assertion against committed record | result |
|---|---:|---:|---|---|
| patient lazy chunks (AU 211) | 211 | 2,874,939 | each sha256 equals its row of `findings-log/2026-11-11-area-au-lazy-chunk-sweep/census-all.jsonl` | **211 / 211 match; 0 mismatches; 211 distinct digests** |
| clinic lazy chunks (K denominator 225) | 225 | 4,374,660 | each sha256 equals its row of `findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl` | **225 / 225 match; 0 mismatches; 225 distinct digests** |
| portal build A (clinic main) | 1 | 3,397,615 | `2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba`, AV pin | **match** |
| portal build B (support main) | 1 | 3,410,666 | `a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954`, AV pin | **match** |
| BM's lazy chunk `6746.c6795ff7e9ff468d.js` | 1 | 101,594 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | **match** |
| BM's eager patient `patient-main.js` | 1 | 3,417,255 | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | **match** |

The three named corpora **all exist locally**; none is INCONCLUSIVE. The clinic
corpus was found in an untracked local cache as 225 bodies and every used body's
digest matched the committed 225-row denominator record. The two portal builds were
found locally and matched the AV-pinned digests. The patient corpus's untracked
cache contains one 196 B HTML 404 stub under the `2076` filename and the real body
matching census `/common.206e355a4a593fbd.js` under the `common` filename; mapping
by digest gives **211/211** and the **2,874,939 B** total AU records
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md §Request
accounting].

Digest records: [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/census-all.jsonl],
[source: findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl],
[source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md §Verdict],
[source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md §1].

## 2. Counting rule, fixed before the count

A field is **READ** only if the client accesses it as a property of the `lastAlarm`
object (`O.<field>`, `i.lastAlarm.<field>`, `i.lastAlarm.hasOwnProperty("<field>")`)
or by a computed property (`O[`, `lastAlarm[`). The only body in the named corpora
that contains the token `lastAlarm` is `6746` (29 occurrences); every other body has
**0** occurrences of `lastAlarm`, so it cannot read a member of that object.

Counts below are **case-sensitive raw substring** hits and **exact identifier** hits
(`(?<![A-Za-z0-9_$])<name>(?![A-Za-z0-9_$])`). `sg` is judged as an alarm member only:
`lastSG.sg`, `sgs[].sg`, `sgBelowLimit`, `msgType`, locale tags and minified
identifiers are recorded as false-hit classes, not as alarm reads
[source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md §2–§3].

## 3. Per-corpus census — SOURCE-OBSERVED (static client source)

`raw / exact (bodies)` in each cell. `O.<field>` and `i.lastAlarm.<field>` are **0**
for every one of the nine names in `6746` except where noted; `O[` and `lastAlarm[`
are **0** in `6746`, so no computed-key read is present there.

| field | patient 211 | clinic 225 | portal A | portal B | alarm read? |
|---|---|---|---|---|---|
| `instanceId` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `messageId` | 40 / 40 (1) | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** — all 40 are Worker RPC `messageId` in chunk `6280`, none on `lastAlarm` |
| `sg` (alarm member) | 102 / 7 (6 / 2) | 70 / 15 (9 / 5) | 129 / 8 (1) | 132 / 11 (1) | **NOT READ** — no `O.sg`, no `lastAlarm.hasOwnProperty("sg")`; all hits are `lastSG`/`sgs`/`sgBelowLimit`/`msgType`, locale `en-sg`, report/translation keys, minified identifiers |
| `pumpDeliverySuspendState` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `referenceGUID` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `relativeOffset` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `pnpId` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `alertSilenced` | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | **NOT READ** |
| `version` | 54 / 18 (11) | 27 / 15 (10) | 158 / 123 (1) | 158 / 123 (1) | **NOT READ** — no alarm context; classes in §3.2 |
| `lastAlarm` token | **29 (1)** | **0** | **0** | **0** | only body in the named corpora is `6746` |

**Raw-hit difference from BM's two bodies.** BM's two bodies reproduce: in `6746`
plus `patient-main.js`, `instanceId`, `messageId`, `pumpDeliverySuspendState`,
`referenceGUID`, `relativeOffset`, `pnpId`, `alertSilenced` are 0 raw; `version` is
171 raw in the eager bundle and 0 in `6746`; `sg` is 19 raw in `6746` and 51 in the
eager bundle [source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md
§3]. The wider sweep adds `messageId` 40 in patient chunk `6280`, which BM did not
read.

### 3.1 Exact identifier witness sites (byte offsets on the named body's line 1)

| field | witness | byte | body sha256, asserted |
|---|---|---:|---|
| `messageId` | `k-6280…js.b`: `postMessage({messageId:r,type:e.type,data:e.data},i)` (duckdb-wasm Worker) | 182,782 | `62c95579fc9c982816f5102f3bc4854eab9f5227ae804ba7e32c62ad94d40681` |
| `sg` | `k-6746…js.b`: `n.lastSG;if(n.lastValue=this.getBGValue(c.sg,i.bgUnits)` | 75,276 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` |
| `sg` | `k-6746…js.b`: `(!h("lastSG")||!i.lastSG.hasOwnProperty("sg")||isNaN(i.lastSG.sg))` | 83,328 | `eee8093c…` |
| `sg` | `k-4062…js.b`: `t={name:"en-sg",weekdays:…}` (locale) | 212 | `2a385b633c291e51eafcc96873721a82e08241c06c1c92127e67cdd5dcccc529` |
| `version` | `k-1738…js.b`: `id="div-windows-version-"` (browser-support UI) | 353 | `da3b57bbb2be7d725b0861ee3c8e5b44708aed495c151d7757c8bbc0267863c9` |
| `version` | `k-6280…js.b`: `{name:"@duckdb/duckdb-wasm",version:"1.32.0",…}` | 198,411 | `62c95579…` |
| `version` | clinic `298.5d9a9220016d5fa4.js.b`: `saveAiFilterToLocalStorage`: `{version:1,data:t}` (sessionStorage state written by `saveAiFilterToLocalStorage`, not an alarm schema) | 36,977 | `abeb4d1e42ecbfd1430ff7721918ba3495ebcd76af66ce86efe1d08c0e5514c1` |
| `version` | clinic `4283.91f03738096dce37.js.b`: `et.version="11.4.8"` (Highcharts) | 507 | `fc301e646dd248d6e0bf121d9c18f6c01f5e7117c20f9784e34287bc134352e8` |
| `version` | portal A / B byte 139,608: `this.versionComparePrecision=4` (browser-version comparison) | 139,608 | `2a7fa8e7…` / `a054555a…` |

`6746` itself has **0** `version` hits and **0** `O.<nine fields>` reads. `pnpId` has
**0** hits in all 438 named-corpus bodies and in BM's eager bundle.

### 3.2 False-hit classes, each measured rather than assumed

- **`messageId`** — 40 raw hits, all in one patient chunk (`6280`), every one a
  duckdb-wasm Worker protocol field (`messageId:r`, `_nextMessageId++`,
  `requestId:n.messageId`) in code that instantiates the WebAssembly database. It is
  not a `lastAlarm` property and not a vendor alarm field read.
- **`sg`** — the 102 patient raw hits split across: `sgs[].sg` / `lastSG.sg` /
  `sgBelowLimit` in `6746`; `msgType=last24hours`; the `en-sg` locale tag in `4062`;
  and dictionary strings in `8141` (`asgas`, `isgasn`). Clinic hits are a report
  field list (`"sg"` in a column list, `sg:"SG"`), translation keys
  (`dashboard…sg…`), report-section identifiers, and minified imports (`sg:()=>u`).
  Portal hits are the `en-sg` locale table entry, minified identifiers (`sg(...)`,
  `sg=hs`), and the ISO language code `sg:"Sango"`. None is `O.sg` or
  `lastAlarm.hasOwnProperty("sg")`.
- **`version`** — raw substring counts exceed exact identifier counts because
  `conversion` / `Conversion` (`cancelConversion`, `dateConversion`,
  `carb-conversion`) and `versions` contain the token. Remaining exact hits are
  browser-support UI labels (`system-card__version`), duckdb-wasm `version()`
  accessors and its `1.32.0` package string, Highcharts `11.4.8`, core-js `3.41.0`,
  dompurify `3.4.1`, libphonenumber `version:4`, SVG `version="1.1"`, dictionary
  entries in `8141`, clinic `{version:1,data:t}` sessionStorage state, and the portal
  browser-version comparator. None is attached to `lastAlarm`.

## 4. Controls

**Positive control.** The five fields BM classified READ reproduce in `6746` under
the same classifier: `O.code` 2 and `i.lastAlarm.code` 1 with
`hasOwnProperty("code")` 1; `O.datetime` 5 with `hasOwnProperty("datetime")` 1;
`O.type` 1; `O.flash` 1 with `hasOwnProperty("flash")` 1; `O.kind` 1. Across the
corpora the classifier also sees the generic names (`code` raw 385 in patient / 281
in clinic; `datetime` 18 / 7; `type` 1,738 / 2,883; `flash` 25 / 0; `kind` 32 / 49),
so it is not returning empty on names that do occur. The `lastAlarm` token is found
29 times in `6746` and 0 times in the other 437 named-corpus bodies.

**Negative control.** A fabricated identifier, `zzFabricated9f3c`, returns **0** raw
and **0** exact hits across all 438 named-corpus bodies and both BM bodies. The same
classifier that finds `O.code`, `O.datetime`, `O.type`, `O.flash` and `O.kind` in
`6746` therefore also returns zero for an absent name.

## 5. Verdict — CLOSED NEGATIVE

**No named client corpus outside chunk `6746` names `lastAlarm` at all, and no named
corpus reads any of the nine unread members as an alarm property.**

- Across **438 digest-asserted bodies** (211 patient lazy chunks, 225 clinic chunks,
  two portal main builds), `lastAlarm` occurs **29 times, all in one patient chunk
  (`6746`)**. The other **437** bodies contain the token **0** times.
- Six of the nine names are **0 raw hits in all 438 bodies**: `instanceId`,
  `pumpDeliverySuspendState`, `referenceGUID`, `relativeOffset`, `pnpId`,
  `alertSilenced`.
- The remaining three have hits, every one classified as a false-hit class:
  `messageId` 40 (Worker RPC), `sg` 102 / 70 / 129 / 132 raw across the four
  corpora (no alarm member), `version` 54 / 27 / 158 / 158 raw (no alarm context).
- **No vendor definition of `version` or `pnpId` exists in any named corpus**:
  `pnpId` is 0 in all 438 bodies; `version` is 0 in `6746`; neither appears with
  `lastAlarm`. Both remain **uninterpreted**, as BM left them. A `version:1` literal
  does exist offline in clinic chunk `298` (`{version:1,data:t}` sessionStorage state),
  but it is not an alarm schema and does not define `lastAlarm.version`.
- **BM's two-body negative is extended to the named corpora, not corrected.** Its
  five READ fields and nine NOT READ fields stand; no claim in
  [source: findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md] is retracted.
  DP's four-field model remains wrong for the wire (BM §4).
- **Class:** SOURCE-OBSERVED, static client source at a digested byte; no live
  response was read and no claim here is OBSERVED of the wire.

## 6. `version` / `pnpId` — what exists offline, and why it is still not a definition

No named corpus supplies a meaning. Outside the named corpora, two consumer-side
working trees (untracked, not vendor artefacts) declare fields with these names, and
they supply a type but no value and no semantics:

| local consumer-side artefact (untracked) | line | declaration |
|---|---|---|
| carelink-bridge `src/types/carelink.ts` | 54–113 | `CareLinkAlarm` declares `version: number` at `:56`, plus `messageId?: string` `:86`, `referenceGUID?: string` `:88`, `instanceId?: number` `:90`, `sg?: number` `:99`, `pumpDeliverySuspendState?: boolean` `:112`, `alertSilenced?: boolean` `:113` |
| carelink-bridge `src/types/carelink.ts` | 430–438 | `CareLinkMedicalDeviceInformation` declares `pnpId?: string` at `:437` — on the pump identity object, not on `lastAlarm` |
| xDrip `Notification.java` | 11–18 | `int instanceId` `:14`, `String messageId` `:15`, `String pumpDeliverySuspendState` `:16`, `String pnpId` `:17`, `int relativeOffset` `:18` |

The bridge also *reads* two of the nine on its own object (`referenceGUID` then
`instanceId` to match `notificationHistory` in `src/last-alarm.ts:428–434`); that is
a consumer read, outside the named vendor corpora. Neither tree assigns
`pnpId: "1.3"`, neither defines a `lastAlarm.version` value, and neither is the
vendor client. `pnpId`'s only offline occurrences are therefore **consumer type
declarations**, not a vendor definition of the value. Both `version` and `pnpId`
remain uninterpreted.

## 7. Limits and what this does not establish

- **Static grep cannot see a computed property access.** `O[` and `lastAlarm[` are 0
  in `6746`; the same measurement was not possible for the other corpora because they
  do not contain `lastAlarm` at all. A dynamic access through a different root name
  is not excluded (INFERRED).
- **Digest match proves bytes, not provenance.** The bodies are untracked local
  copies; a verifier needs the same cache. The cache paths are not written here.
- **Corpus generation is not version-checked.** The sweep covers the bodies at the
  digests recorded above; it does not establish that the patient 211, clinic 225 and
  portal builds are the same client generation as any captured `lastAlarm` payload.
- **No wire claim.** Nothing here observes a live response, a value, or a default;
  "not read by these client bodies" does not say why the vendor carries the fields.
- **Offline consumer declarations in §6 are local working-tree facts**, not committed
  vendor evidence, and do not change the corpus verdict.
- **No corpus was INCONCLUSIVE.** The clinic chunk corpus exists locally and
  digest-matched 225/225; the two portal builds exist and digest-matched their AV
  pins; the patient corpus matched 211/211 against AU's census.

## 8. Revisions

**Revisions: 0.** No request was sent; no earlier log or claim was edited.
