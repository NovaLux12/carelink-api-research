# Area EV — today's live patient runtime emits a moved population (221 names, none matching AU's 211); the 8 new-id delta bodies fetched contain neither `bolusAmount` nor `AUTO_BASAL_DELIVERY`, and 213 delta names were not fetched

**Question (area EV).** Does today's live patient runtime emit any lazy
chunk absent from AU's 211-name list (2026-11-11), and does any new body
read `bolusAmount` or `AUTO_BASAL_DELIVERY`?
([docs/11-suggested-research-areas.md §EV](../../../docs/11-suggested-research-areas.md);
successor minted by
[area EL](../../2026-12-15-area-el-lazy-chunk-basal-token/FINDINGS.md))

**Verdict: the population HAS moved — comprehensively — and the token
answer is NEGATIVE on the 8 delta bodies the cap allowed, UNDETERMINED
on the other 213.** Today's runtime emits **221** chunk names against
AU's **211**, and the name sets share **zero** members: 202 chunk ids
survive with a new content hash, 19 ids are new, 9 AU ids are dropped.
Of the 221-name delta, this pass fetched the **8 new-id chunks first in
emitted order** (`18`, `466`, `575`, `576`, `1451`, `2391`, `2867`,
`3401`): all 8 answered `200 application/javascript`, and all 8 contain
**0 occurrences of `bolusAmount` and 0 of `AUTO_BASAL_DELIVERY`** (the
fabricated-token control also 0). The remaining **213 delta names**
(11 new-id + 202 rehashed) were **not fetched** — the 10-request cap
does not reach them — and are carried as the forced successor, not
implied negative. **Evidence class: OBSERVED** (fresh unauthenticated
`GET` + offline re-derivation, one source — this pass).

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no
cookie, no patient id, no request header beyond the user agent.
**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.5` inside a
per-host `flock` in `/tmp/carelink-hostlocks`; kernel body-mtime floor
**2.612 s** over 9 same-host gaps (`carelink.minimed.eu`), **0 gaps under
2.5 s**, 10 of 10 distinct body mtimes. The one long gap (47.222 s,
seq 2→3) is the offline derivation interval between the runtime fetch
and the first delta fetch; it is in the series as measured, not edited
out.

**Authorisation basis:** claim #406's unauthenticated GET research
probes (owner-directed run, 2026-12-24). No token exchange, no login,
no authenticated session was used or attempted.

## 0. Accounting, stated before the finding

**Requests: 10 of a 10 cap.** 1 entry document + 1 runtime + 8 delta
chunks = 10. `results.jsonl` holds 10 rows, one per request, each with
real newlines. Row bodies went to the scratch `$TMPDIR`; only name
lists (`chunks-today.txt`, `list-diff.txt`, `delta-names-sent.txt`),
digests and token counts are committed — **no chunk body is committed**.
The delta is 221 names against 8 remaining requests after the entry and
runtime cells, so 213 delta names are necessarily un-bought (§4).

**Harness defects, disclosed rather than smoothed over.** This pass
took three attempts to reach the delta fetches, and none cost an extra
request beyond the 10 accounted:

1. `probe.sh` resolved AU's `derive.py` via `../../` (repo root) instead
   of `../` (`findings-log/`); it refused (exit 4) after 2 requests. The
   path was corrected; the 2 rows (entry, runtime) stayed in the ledger
   and count against the cap.
2. AU's committed `derive.py` then refused (exit 2): it asserts the
   literal receiver `f.u`, and today's runtime minifies that receiver
   to `a.u` (`runtime.173d37798d0aa3b5.js`, 8,493 B, versus AU's
   `runtime.79e2f9040b1dad8f.js`, 8,268 B). The function shape is
   otherwise identical — same `2076 → common` special case, same
   id→hash map, `a.p=""`. `derive-today.py` in this directory
   generalises **only the receiver** and asserts both shapes plus the
   empty public path before anything is derived; it is the committed
   re-derivation for this pass.
3. That script's first version had a regex defect (`?` for the literal
   `?` of the ternary; exit 2, 0 requests). Corrected and re-run
   offline against the already-fetched runtime body.

Because the runtime body was already in scratch when defects 1–2 hit,
the re-derivation cost **0 additional requests**; phases 2–3
(`probe-phase2.sh` is superseded by `probe-phase3.sh` + offline
`derive-today.py`; all three scripts are committed for the record) spent
only the 8 delta fetches.

## 1. The re-derivation (OBSERVED)

`GET /` on `carelink.minimed.eu` answered 200, 1,833 B, `text/html`,
sha256 `5b90a6be…`, and names `runtime.173d37798d0aa3b5.js`,
`main.15e3b17cd595a2f0.js`, `polyfills.96b0c40f760ebbae.js`,
`styles.2757ca2c7a2ea77e.css` (seq 1). The runtime it names answered
200, 8,493 B, `application/javascript`, sha256 `7f464606…` (seq 2) —
**a different runtime name and digest from AU's** (`runtime.79e2f9040b1dad8f.js`,
8,268 B, `0dfea208…`), so the build itself has moved since 2026-11-11.

Re-deriving `a.u` from those bytes (`derive-today.py`, 0 requests;
`derive-info.txt`): `receiver=a.u special=2076->common public_path=''
entries=221 renamed=1`. The emitted list is committed as
`chunks-today.txt` (221 names, sha256 `f8d5a353…`). Against AU's
committed `lists/derived.txt` (211 names, sha256 `b22f32b8…`,
[findings-log/2026-11-11-area-au-lazy-chunk-sweep/lists/derived.txt](../../2026-11-11-area-au-lazy-chunk-sweep/lists/derived.txt)):

| | count |
|---|---:|
| Emitted today (re-derived `a.u`) | **221** |
| AU committed list (2026-11-11) | **211** |
| Name-set delta (emitted today, not in AU) | **221** |
| Name-set missing (in AU, not emitted today) | **211** |
| Ids in both, hash changed | **202** |
| Ids only today (new-id names) | **19** |
| Ids only in AU (dropped) | **9** |

**Set-equality claim, both counts stated: 221 ≠ 211, and the intersection
of the two name sets is empty** (0 names in common). Every one of the
202 surviving ids carries a new hash — e.g. id `6746`, the marker
renderer EL censused, is `6746.c6795ff7e9ff468d.js` in AU and
`6746.ac984651d465c7b3.js` today; id `8141` (AU's word-list chunk) is
`8141.650c358996e4c19a.js` → `8141.2f102819c492768f.js`. The 19 new ids
and 9 dropped ids are named in `list-diff.txt` (dropped: `47`, `270`,
`985`, `4761`, `7187`, `7281`, `8699`, `9381`, `9799`).

## 2. The delta token scan (OBSERVED, 8 bodies)

Selection rule, fixed before the fetches: **new-id chunks first, in
emitted (`a.u`) order**, because a wholly new chunk id is where a new
reader would live if one appeared; rehashed ids are second priority and
did not fit. The 8 fetched (`delta-names-sent.txt`,
`delta-token-scan.tsv`):

| seq | name | bytes | sha256 | `bolusAmount` | `AUTO_BASAL_DELIVERY` | fabricated control |
|---:|---|---:|---|---:|---:|---:|
| 3 | `18.2fd26634518554c1.js` | 100,215 | `d8cd67e8…` | 0 | 0 | 0 |
| 4 | `466.6cb45001777c7691.js` | 37,566 | `641010a4…` | 0 | 0 | 0 |
| 5 | `575.5cbdb26eb304ff28.js` | 1,490 | `a544f4f6…` | 0 | 0 | 0 |
| 6 | `576.a6bdcef2dfafe77c.js` | 6,873 | `6fa1b127…` | 0 | 0 | 0 |
| 7 | `1451.32cf7156b6c49b06.js` | 18,375 | `831eb917…` | 0 | 0 | 0 |
| 8 | `2391.39eebf8fe0fe284a.js` | 1,887 | `2d7e87f7…` | 0 | 0 | 0 |
| 9 | `2867.e9ced61eb314f4aa.js` | 203,222 | `da4a7455…` | 0 | 0 | 0 |
| 10 | `3401.a57eb39cd1945ba6.js` | 34,130 | `2f3bea0e…` | 0 | 0 | 0 |

All 8 answered `200 application/javascript` — real JS, not the patient
host's 1,833 B HTML shell — so each zero is a zero over a JS body, not
over a fallback page. Matcher controls (same run): the fabricated token
`ZXQ_FABRICATED_CONTROL_TOKEN` is 0 in all 8 bodies (the search does not
invent hits), and the runtime body itself carries `bolusAmount` and
`AUTO_BASAL_DELIVERY` both 0 — the matcher reads these bodies.

**Not established, stated plainly:** the other **213 delta names** —
the 11 remaining new-id chunks (`3657`, `4208`, `4526`, `4926`, `5418`,
`5529`, `5697`, `5875`, `7497`, `8271`, `9313`) and all **202 rehashed**
chunks, including today's `6746.ac984651d465c7b3.js` (AU's `6746` was
EL's marker renderer; whether today's `6746` body still omits both
tokens is **unmeasured**). EL's negative stands for AU's 211 bodies as
recorded then; it does not transfer to today's population by id
identity, because every hash — hence every body — has moved.

## 3. Limits (INFERRED where marked)

- Byte census over literal tokens, as in EL: a property built by string
  concatenation or a computed key would evade it. "No reader in 8
  bodies" means no literal in those 8 bodies.
- The emitted list is one runtime fetch on one host
  (`carelink.minimed.eu`) at one moment; a build rotating mid-pass
  would show as inconsistency between the entry-named runtime and the
  delta fetches. The 8 delta fetches all answered `application/javascript`
  on their emitted names, which is consistent with a stable build
  across the pass but does not prove one.
- **INFERRED:** that a `bolusAmount` reader, if the vendor added one,
  would appear in a new-id chunk rather than a rehashed one. That is
  the area's own stated assumption (§EV), it chose the fetch order, and
  the rehashed 202 remain the larger unmeasured set.
- One source (this pass, one ledger, one author); no strength word is
  used. EL's census is the *prior population's* measurement, cited as
  ancestry, not as corroboration of today's bodies.

## 4. Successor (forced by the cap)

**Token-census today's remaining 213 delta names** — the 11 un-fetched
new-id chunks first, then the 202 rehashed chunks (today's `6746`
among them) — for `bolusAmount` and `AUTO_BASAL_DELIVERY`, on their
emitted names from `chunks-today.txt`. Blocker: 213 requests at
≥2.5 s same-host — a multi-pass sweep on AU/EL's model, not a single
10-cap lane. Closes when every emitted name has a recorded token count,
or a hit is found and characterised. A negative over all 221 closes
EV's token half; until then the honest statement is the one above:
**population moved (221 vs. 211, empty intersection); 8 of 221 delta
bodies censused, both tokens 0 in all 8.**

## Reproduction

`probe.sh` (entry + runtime), then offline `derive-today.py` against
the fetched runtime body, then `probe-phase3.sh` (delta selection +
8 fetches + scans) — `GET` only, `sleep 2.5` inside a per-host `flock`
in `/tmp/carelink-hostlocks`, cap 10 enforced across all phases,
ledger `results.jsonl`. Bodies stay in scratch; the committed artefacts
are the name lists, digests and token counts above.
