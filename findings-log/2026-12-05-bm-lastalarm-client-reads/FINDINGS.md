# Area BM — which of the 14 `lastAlarm` wire fields the patient client reads

**Claim:** #261 · **Date:** 2026-12-05 · **Requests: 0 of a 0 cap** · **Revisions:** 0

## 0. Accounting, stated before the finding

**0 of a 0 cap.** No `GET`, no `OPTIONS`, no `POST`, no DNS lookup, no fetch of any
kind, no token, no browser session. The only I/O was reading two local files and
writing `audit.py` / `census.json` / this log. There is **no `results.jsonl` in
this directory on purpose** — a zero-request pass has no request ledger, and an
empty ledger would be a ledger claiming to have sent nothing (which is true but
adds no evidence). The machine artefact is `census.json`, produced offline by
`audit.py`; no capture is committed.

**Delay:** none applies — with **0 requests** there is no same-host pair, so the
repo's `≥2 s` spacing rule is vacuous here and no delay was measured or claimed.

The repository's mandatory PR gate separately re-runs the pinned 05 suite;
those harness requests are **not** part of this research pass's cap and support
no claim here.

**A zero-request pass has no live oracle.** The control is the digest assertion
below, done *before* any content was read, plus named-boundary checks that a
generic token hit is not a property read (the `7896` dictionary false-hit class
recorded in [source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md]).

## 1. The two artefacts, asserted before reading

Both files are in the orchestrator's local asset cache (`.loop/av-assets/`,
**not tracked by git** — only their digests are recorded in the repository).
`audit.py` computes sha256 and byte count first and exits 3 on any mismatch;
the byte counts and digests below were read from area DP's own pass
[source: findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md §1], which
records the eager pin at `:31` and defers the chunk digest to its `results.jsonl`
seq 2 (`eee8093c…`).

| artefact | sha256 (full) | bytes | asserted against |
|---|---|---:|---|
| `6746.c6795ff7e9ff468d.js` | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | 101,594 | DP `results.jsonl` seq 2 |
| `patient-main.js` (`main.6595daf83bd6d4b1.js`) | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | 3,417,255 | DP `FINDINGS.md:31` (area K's pin) |

Both assertions reproduced exactly; `audit.py` then decoded the bytes. **If
either digest moves, this classification is void and the field names must be
re-derived** — that is the INFERRED premise in claim #261, honoured rather than
assumed. Both bodies are one physical line, so `file:1:<col>` below is the
character column on line 1; the byte offset is given alongside it so a verifier
can seek directly.

## 2. Counting rule, fixed before the count

A field is **READ** only if the client accesses it as a property of the
`lastAlarm` object (bound here by `const O=i.lastAlarm`, statement at chunk byte
75,828; the `lastAlarm` token itself begins at 75,838) or
checks it on `i.lastAlarm` itself. Specifically: `O.<field>`,
`i.lastAlarm.<field>`, or `i.lastAlarm.hasOwnProperty("<field>")`.

Everything else is *not* a read, and the distinction is load-bearing for the
generic names:

| shape | example with `file:1:col` | why it is not a `lastAlarm` read |
|---|---|---|
| definition / decorator | `VBU({type:r})` — `6746…:1:387` | Angular component metadata, not a wire access |
| CSS pseudo-class | `:first-of-type` — `6746…:1:29,512` | substring of a selector |
| chart option | `xAxis:{type:"datetime"}` — `6746…:1:96,067` | chart config, `type` is the axis kind |
| `typeof` operator | `typeof O.datetime<"u"` — `6746…:1:75,950` | `type` is part of the keyword |
| substring of another identifier | `encodeURIComponent` (`code`) — `6746…:1:69,608`; `msgType=last24hours` (`sg`) — `6746…:1:69,677` | token is inside a different name |
| another object's property | `c.sg` where `c=i.lastSG` — `6746…:1:75,275`; `n.kind=i.kind` — `6746…:1:74,982` | root/other-object reads, not `O.<field>` |
| derived client field | `sLastAlarmCode`, `bLastAlarmFlash`, `lastAlarmNameKey` | computed names holding the parsed result |

`audit.py` asserts each of these control strings is present, so the classifier
is proven able to see both an answer and its false hits in the same body.

## 3. The 14 fields, classified (SOURCE-OBSERVED client source, not a live response)

**Read — 5 of 14.** Each site is a property read at the digest-asserted chunk.

| wire field | verdict | read site(s) in `6746.c6795ff7e9ff468d.js` |
|---|---|---|
| `code` | **READ** | `:1:76337` (`O.code`, byte 76,336), `:1:76415` (`O.code`), `:1:83465` (`hasOwnProperty("code")`), `:1:83545` (`i.lastAlarm.code`) |
| `datetime` | **READ** | `:1:75892`, `:1:75908`, `:1:75957`, `:1:75997`, `:1:76134` (`O.datetime`), `:1:83567` (`hasOwnProperty("datetime")`) |
| `type` | **READ** | `:1:76441` (`O.type` → `n.sLastAlarmType`; byte 76,440) |
| `flash` | **READ** | `:1:76490` (`O.flash` → `n.bLastAlarmFlash`), `:1:83608` (`hasOwnProperty("flash")`) |
| `kind` | **READ** | `:1:76265` (`n.sLastAlarmCode=O.kind` in the `isGuardian` branch; byte 76,264) |

**Not read — 9 of 14.** No `O.<field>`, no `i.lastAlarm.<field>`, no
`hasOwnProperty("<field>")` on the alarm object, and no computed-key access
(`lastAlarm[` and `O[` are **0** hits in the chunk). The eager bundle has **0**
occurrences of the string `lastAlarm` at all, so it cannot read any member.

| wire field | verdict | raw hits (chunk / eager) | what those hits are |
|---|---|---|---|
| `instanceId` | **NOT READ** | 0 / 0 | none |
| `messageId` | **NOT READ** | 0 / 0 | none |
| `sg` | **NOT READ** (as a `lastAlarm` member) | 19 / 51 | `lastSG.sg`, `sgs[].sg`, `sgBelowLimit`, `msgType` substring; no `O.sg` |
| `pumpDeliverySuspendState` | **NOT READ** | 0 / 0 | none |
| `referenceGUID` | **NOT READ** | 0 / 0 | none |
| `relativeOffset` | **NOT READ** | 0 / 0 | none |
| `pnpId` | **NOT READ** | 0 / 0 | none |
| `alertSilenced` | **NOT READ** | 0 / 0 | none |
| `version` | **NOT READ** | 0 / 171 | chunk 0; eager hits are app/chart config, and `lastAlarm` is 0 there |

The transform itself is one contiguous statement at chunk bytes 75,838–76,500:
`const O=i.lastAlarm; … O.datetime … n.sLastAlarmCode=O.kind … const y=O.code …
n.sLastAlarmType=O.type,n.sLastAlarmInfo=O.info,n.bLastAlarmFlash=O.flash`.
`audit.py` re-derives every row above; `census.json` carries the machine copy.

## 4. The verdict on DP's 4-field model: **wrong for the wire, not a subset**

DP's shape is `code`, `type`, `info`, `flash` as summarized by claim #261 and
[source: docs/11-suggested-research-areas.md §BM]. Two of its four names do not
exist on the observed wire: `type` was never seen and `kind` carries that role,
and `info` never appeared
([source: docs/11-suggested-research-areas.md §Closed areas, BD row]). A subset
model would require every member of the model to occur on the wire; here **2 of
4 do not**, so "subset" is not available. Corrected reading:

- **All four DP names are read by the client** (`O.code`, `O.type`, `O.info`,
  `O.flash` at `:1:76337`, `:1:76441`, `:1:76465`, `:1:76490`), but the client
  also reads `O.datetime` and `O.kind` — so DP's four are not even the client's
  complete read set.
- `info` is a **client-only field with no wire counterpart** in the observed
  payloads; `type` is a client read of a wire name that was never observed.
- `flash` is read and validated (`hasOwnProperty("flash")` gated on
  `code>0`) yet absent from the 5 payloads in area BD — "the client reads it"
  and "the pump sends it" are different axes; neither claim is retracted here.
- Of the 14 wire members, the client reads **5** and ignores **9** in these two
  artefacts. The 9 ignored members are carried by the vendor for another
  consumer or another purpose — **why** is not claimed.

## 5. `version: 1` and `pnpId: "1.3"` — explicitly uninterpreted

Neither string occurs in the digest-asserted chunk (`version` **0**, `pnpId`
**0**). `version` has 171 hits in the eager bundle, none in a `lastAlarm`
context — that bundle contains `lastAlarm` **0** times. **No client-side meaning
is observable in these artefacts, so none is asserted.** "Schema version" and
"pump firmware/protocol version" are guesses and are not recorded. `pnpId` is
equally uninterpreted. What *is* recorded about the two values is their wire
presence from area BD's account, not a semantics claim
([source: docs/11-suggested-research-areas.md §Closed areas, BD row]).

## 6. What this pass does not establish

- **Two bodies, not the whole client.** The 211/225 lazy-chunk corpora and both
  portal builds were not swept; the `0` figures are scoped to these two files.
  "No client reads field X" is INFERRED from them, not OBSERVED of all clients.
  Successor **BO** is the bounded sweep.
- **Bodies are not tracked by git.** Digest match establishes bytes, not
  provenance; a verifier needs the same local cache. The cache path is not
  written into any committed file.
- **Static grep cannot see a computed property access.** `O[` and
  `lastAlarm[` are 0 here, but that bounds this code shape only.
- **No live response was read.** All evidence classes are SOURCE-OBSERVED
  (client source at a named byte) or INFERRED. No claim in this log is
  OBSERVED of a network response.
- **A citation discrepancy is recorded, not smoothed over.** The BD close row
  cites `findings-log/2026-11-28-account-gated-closures/FINDINGS.md` for the
  14-field statement; at this base that file contains **0** occurrences of
  `lastAlarm`. The live field-level evidence used here is
  [source: findings-log/2026-11-28-alarm-semantics/FINDINGS.md §1, §3–§5],
  which names `lastAlarm.datetime`, `referenceGUID`, `relativeOffset`,
  `pumpDeliverySuspendState`, `lastAlarm.code` and `messageId` on a real body.
  The 14-name enumeration itself comes from claim #261's explicit list and
  docs/11 BM. No older log was edited.

## Correction (2026-12-05) — three illustrative false-hit coordinates

A fresh-context `carelink-verifier` confirmed the central 5-of-14 / 9-of-14
verdict, but found that three *illustrative* false-hit examples in §2 carried
mis-transcribed columns. They are not load-bearing — each false-hit class was
also counted independently — but `AGENTS.md` §1 requires every `file:line:col`
to resolve, so the original lines are kept above and corrected here:

| Example | Published (wrong) | Corrected (re-derived by seek) |
|---|---|---|
| Angular metadata | `VBU({type:r})` at `:1:387` | that column holds `e.$C({type:r})`; `VBU({type:r})` has **0** occurrences (`{type:r}` at cols 386, 6 455, 32 011) |
| CSS pseudo-class | `:first-of-type` at `:1:29,512` | the only occurrence is at col **29,320**; col 29,512 holds `:last-of-type` |
| chart option | `xAxis:{type:"datetime"}` at `:1:96,067` | the token starts at col **96,054**; 96,067 is 13 characters into it |

The 14 field classifications, counts, digests, classes and the verdict are
unchanged. No request was sent to correct these examples.
