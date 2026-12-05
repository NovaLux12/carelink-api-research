# Area BJ — is the chunk-local `mapDeviceModelName` reachable from a router entry, and does its `shortName` fallback render a label the eager path drops?

**Pass date:** 2026-12-05 · **Claim issue:** [#264](https://github.com/NovaLux12/carelink-api-research/issues/264)
**Branch:** `research/bj-router-reachability` · **Base:** `7f6f1af9f0db7ece6b357e13b239992c179a85c3`
**Cap:** **0 of a 0 cap — no request was made.** No network, no vendor host, no `GET`, no `OPTIONS`, no POST, no token, no cookie, no authentication, no wordlist, no DNS.
**Delay:** the standing rule is **≥ 2 s** between requests to the same host; no request was issued, so no same-host spacing applies and none is claimed.
**Method:** offline static pass over the on-disk eager patient bundle and over committed digests/artefacts from areas K, AU and AM.
**Result:** **Positive** — chunk `7187`'s component is reached by a named eager router edge. **Negative** — that edge is *not* gated on `csrEnabled`, and the `Gd` resolver is *not* attached to it (it is on the parent route in both tables). The `shortName` fallback can render on committed config data where the eager copy returns `null`.

## 1. Request accounting

**0 of a 0 cap.** No request of any method was issued — no `GET`, no `OPTIONS`, no `POST`, no `HEAD`, no token exchange. The pass reads bytes already on disk and committed records; it generates zero vendor traffic. There is no request ledger and no spacing question, so **no `results.jsonl` was produced by this pass — the file does not exist in this log directory, i.e. the ledger is empty because there were zero requests to record.** No failure, no retry, no reserve.

The two earlier zero-request closures are the model for this accounting: [findings-log/2026-11-11-area-al-405-all-hosts/FINDINGS.md] §"Request accounting" and [findings-log/2026-10-16-k-chunk-corpus/FINDINGS.md] §verdict.

## 2. Digest assertions, BEFORE any extraction

The two bodies were asserted before a single byte of evidence was read from them.

| body | asserted digest | measured here | source |
|---|---|---|---|
| chunk `7187.87daa49216a1a9ef.js` | `sha256:a0017511156d4b2fce6056ba24058865b1c220582962f14c71444b8c32544251`, 117 821 B | **asserted from committed ledger, not recomputed** — the body is *not* committed (AU §6), so no local recomputation is possible | [findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §"The list is re-derived"; [findings-log/2026-10-13-area-k-patient-chunks/results.jsonl] seq 159 |
| eager patient bundle `main.6595daf83bd6d4b1.js` | `sha256:0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa`, 3 417 255 B | **recomputed on disk from `.loop/av-assets/patient-main.js`: exact match, 3 417 255 B** | [findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] control 3; AU `census-eager.json` |

**The limit is stated rather than smoothed over.** The chunk's digest is an assertion against the committed area-K/area-AU measurement (two passes, same bytes, 213 of 213 digests identical), **not** a local recomputation: this repo deliberately does not commit vendor bodies. The eager bundle *is* cached on disk and its digest was recomputed here before any offset was quoted.

## 3. Controls — positive and negative, run before the finding

**Positive control — the eager call site at byte 581 419.** `mapDeviceModelName(an.deviceModel,Nt)` occurs **exactly once, at byte 581 419** in the on-disk eager bundle; the definition `mapDeviceModelName(Ye,Nt)` occurs **exactly once, at byte 581 725**. The byte-offset method therefore resolves the known call site before it is used on the router edge. This reproduces AU's recorded offsets exactly [findings-log/2026-11-11-area-au-lazy-chunk-sweep/model-name-paths.txt:28–29].

**Negative control — a fabricated module id reads as absence, not lookup failure.** The same byte-search method on `i.e(99999)`, `i.bind(i,99999)`, `i.e(71871)` and `loadChildren:()=>i.e(99999)` returns **0 hits in all four cases**, while `i.e(7187)` returns exactly 1 and `i.bind(i,47187)` returns exactly 1. So a zero here means *no such edge exists in this bundle* — it is not a failed lookup, an unreadable file or a broken matcher. The positive and the negative are both asserted on the same file at the same digest.

## 4. The edge — selector → module id → `loadChildren`

All three strings below are byte-exact reads of the on-disk eager bundle at the recomputed digest, located by literal byte search with 1 hit each.

| # | claim | verbatim | byte offset | class |
|---|---|---|---|---|
| 1 | route path selector resolves to `reports` | `a.REPORTS="reports"` | **1 532 305** | SOURCE-OBSERVED |
| 2 | the `loadChildren` edge | `{path:bi.S.REPORTS,loadChildren:()=>Promise.all([i.e(2076),i.e(7187)]).then(i.bind(i,47187)).then(D=>D.ReportsModule),canActivate:[zi,...` | **2 161 615** (edge starts) | SOURCE-OBSERVED |
| 3 | chunk id named by the edge | `i.e(7187)` | **2 161 674** | SOURCE-OBSERVED |
| 4 | module id bound by the edge | `i.bind(i,47187)` | **2 161 691** | SOURCE-OBSERVED |
| 5 | module the edge exports | `D.ReportsModule` | **2 161 716** | SOURCE-OBSERVED |

**Quoted edge, in full at byte 2 161 615:**

```js
{path:bi.S.REPORTS,loadChildren:()=>Promise.all([i.e(2076),i.e(7187)]).then(i.bind(i,47187)).then(D=>D.ReportsModule),canActivate:[zi,()=>{const D=(0,o.WQX)(Ti.il),y=(0,o.WQX)(Wn.J);return D.select(Ri.Mx).pipe((0,Ii.T)(b=>!y.isWebView()||!b||(y.navigateToMobile(),!1)))}],data:{filterRoles:{disallow:[lr.g.CARE_PARTNER,lr.g.CARE_PARTNER_OUS,qi.CC_LOGS_USER],checkAdminRole:!0}}}
```

So the chain is: selector **`reports`** (byte 1 532 305) → webpack module id **`47187`** with chunk id **`7187`** (bytes 2 161 691 / 2 161 674) → **`loadChildren`** on the `reports` route (byte 2 161 615) → **`ReportsModule`** (byte 2 161 716). The other chunk loaded beside it is `2076`, the build's `common` chunk (AU §"The list is re-derived").

**Tying the edge to the chunk's function.** AU's committed census places `mapDeviceModelName` and the `deviceModelConfig` binding inside `7187.87daa49216a1a9ef.js` at chunk offsets 80 246 and 83 184, at the asserted `a0017511…` digest [findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §5, `model-name-paths.txt`. No byte of the chunk body was read in this pass; the association between chunk id `7187` and that function is AU's measured one, carried forward by digest.

## 5. `csrEnabled` vs the `Gd` resolver

| claim | verbatim | byte offset | class |
|---|---|---|---|
| the `Gd` resolver definition — calls `getDeviceModelMapping` | `const Gd=()=>{const D=(0,o.WQX)(ke.D),y=(0,o.WQX)(Xr.o);return(0,o.WQX)(cs.D).showSpinner(),D.getDeviceModelMapping(y.code)};` | **2 165 734** | SOURCE-OBSERVED |
| `Gd` is attached to the CSR `${csr}/${users}/:id` route | `deviceModelMapping:Gd` | **2 166 205** | SOURCE-OBSERVED |
| `csrEnabled` selects one of two route tables | `Jc=pn.c.csrEnabled?wg:[{path:"",component:St,resolve:{deviceModelMapping:Gd},...` | **2 174 095** | SOURCE-OBSERVED |
| `Gd` is attached to the non-CSR root route | `deviceModelMapping:Gd` | **2 174 149** | SOURCE-OBSERVED |
| `th` (which contains the reports route) is a child of the CSR table | `children:[...th,{path:ba.d.notificationHistory,...` | **2 166 740** | SOURCE-OBSERVED |
| `th` is a child of the non-CSR table too | `children:th}],Hg={path:"**",...` | **2 175 376** | SOURCE-OBSERVED |
| the eager component copies the resolver data into the service | `this.userService.deviceModelMapping=this.route.snapshot.data.deviceModelMapping` | **1 949 351** | SOURCE-OBSERVED |

**Verdict.** The `reports` route is in the shared `th` child array, and `th` is mounted under a parent in **both** branches of `Jc=pn.c.csrEnabled?wg:…`. So the path is **not gated on `csrEnabled`** — it is reachable with the flag either way. The `reports` route itself carries **no `resolve:`**, so it is **not gated on `Gd` either**: `Gd` sits on the *parent* route — byte 2 166 205 in the CSR table, byte 2 174 149 in the non-CSR table — and it is the producer of the `deviceModelMapping` value that the eager component copies at byte 1 949 351 and that chunk `7187` reads at chunk offset 83 184. In short: **the edge is ungated by `csrEnabled`; the data it consumes is supplied by `Gd` on the parent in both branches.**

## 6. Can `shortName` render where the eager copy returns `null`?

**Yes, on committed config data — one code in the committed table, four deployment/country rows.** The two implementations (quoted in full at [findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §5):

- chunk `7187`, offset 80 246: `…||(null==l?void 0:l.features)?void 0:n.dataCalendar)||(null==l?void 0:l.shortName)||t`
- eager, byte 581 725: `…||null` — no `shortName` fallback; its caller at byte 581 419 keeps `an.deviceModelAlias` when the result is falsy (`return wt&&(lt=wt)`).

Area AM's committed `instinct-model-mapping.tsv` (124 rows, derived from the live `model-mapping/{US,GB,DE}` documents) has `shortName` populated on all 124 rows and `dataCalendar` populated on 120. The **4 rows with `shortName` set and `dataCalendar` absent are all the same code, `MMT-5420`**, in US/DE/GB/US deployment-country rows, with `shortName` = `Instinct™ Sensor` in every one [source: findings-log/2026-11-11-area-am-instinct-name-hunt/instinct-model-mapping.tsv; findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §"What that does and does not restore"].

So for `MMT-5420` the chunk's `mapDeviceModelName` takes the `shortName` branch and returns `Instinct™ Sensor`, while the eager `mapDeviceModelName` returns `null` and the eager caller leaves the raw `deviceModelAlias` in place. **OBSERVED** for the two code paths and for the four committed rows; **INFERRED** that a report segment's `deviceModel` is ever `MMT-5420` — the chunk calls its function at offsets 74 109 / 77 084 / 80 015 with `this.latestSegment.deviceModel`, `n` and `x`, and this pass did not observe a live segment value. The remaining 120 rows have `dataCalendar` set and take the same first branch in both implementations, so the two do not differ there.

## 7. Limits

- **The chunk body was not read.** Its digest is asserted from two committed passes; every chunk offset quoted here is carried from AU, not re-measured. The eager bundle was read locally at a recomputed digest.
- **Reachability is code reachability, not a live route observation.** The router edge is in the shipped bundle; this pass sent no request and does not claim the route answered. `canActivate:[zi, …]` and `filterRoles` are present on the edge and were not evaluated.
- **One build.** The eager bundle is the 3 417 255 B `0fb4fbd4…` build; a digest change ends every offset claim here.
- **Evidence class.** These are SOURCE-OBSERVED (byte-level reads of the client and of committed derived artefacts), **not** OBSERVED-of-response: nothing here was seen on the wire in this pass. `AGENTS.md` §2's non-promotion rule applies — a client printing a field is not proof of vendor behaviour.
- **No strength word used.** One source family (the shipped client) for the router claims; the config-table rows are area AM's one fetch of the vendor document, re-read from its committed TSV, not a second independent source.

## Correction (2026-12-05) — section anchor on the AM cite in §6

An independent verifier confirmed every load-bearing claim and byte offset in this log, and found one non-load-bearing citation defect: §6's bracket cites area AM's `FINDINGS.md` with the section anchor *"What that does and does not restore"*, but that phrase is a heading in `docs/05-devices-and-vocabulary.md`, **not** a heading in the AM `FINDINGS.md`. The path itself resolves, and the same bracket cites `instinct-model-mapping.tsv`, which is the artefact that actually carries the 124/120/4 counts — so the counts are unaffected. **Corrected reading:** cite `findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md` without a section anchor for the document fetch, and `findings-log/2026-11-11-area-am-instinct-name-hunt/instinct-model-mapping.tsv` for the row counts; the phrase quoted in §6 lives at `docs/05-devices-and-vocabulary.md` §"The published vocabulary — 16 families". No claim in §4–§7 is revised. This correction is appended rather than edited in place, per `AGENTS.md` §3.
