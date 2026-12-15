# Area DW — patient portal re-fetch and v13 token sweep (2026-12-15)

**Verdict: NEGATIVE for the eager bundle — and the deployment has not rotated. All six v13 tokens are 0; two near-miss siblings live only in the lazy chunk.**

**Claim:** #378 · **Requests: 2 of a 3 cap.**

**Methods used:** `GET` only, `curl --compressed` (the host gzips unconditionally — see `AGENTS.md` §7), browser User-Agent, no auth, no cookies, `--max-time 30/120`. Bodies written to a scratch path, hashed, grepped, then destroyed; **no body is delivered and none was committed**. **Delay:** 3 s between the two requests to the same host (rule is ≥ 2.5 s).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15.

## 1. Request 1 — patient portal entry

```
GET https://carelink.minimed.eu/
→ 200, text/html; charset=UTF-8, 998 B
sha256 8dfb96a70999bdb4069375b732ec6a963f6192122232a152ba1db4224728daec
```

Referenced assets, verbatim from the document:

| asset | note |
|---|---|
| `main.6595daf83bd6d4b1.js` | the eager bundle — same filename this repo already holds |
| `runtime.79e2f9040b1dad8f.js` | |
| `polyfills.e906788c6e59ee8e.js` | |
| `styles.7ca1a90f7838dc33.css` | |
| `./assets/scripts/browser-warning.js` | |

**OBSERVED.**

## 2. Request 2 — the eager bundle

```
GET https://carelink.minimed.eu/main.6595daf83bd6d4b1.js
→ 200, application/javascript
  wire bytes 1,072,157 (gzip — the host compresses unconditionally)
  decompressed 3,417,255 B
sha256 0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa
```

Record both sizes, because `curl -w %{size_download}` reports the **wire** length and someone comparing it against the corpus byte count would read a 2.3 MB discrepancy where there is none: the decompressed length is 3,417,255 B, matching the known bundle to the byte.

**The digest equals the already-known patient bundle `0fb4fbd4…` exactly, and the decompressed byte count matches to the byte. There is no new bundle.** The EU patient deployment has not been rebuilt since the copy this repo has carried since the 2026-11-13 pass. This is the lane's second result and it is worth stating plainly: re-fetching the patient entry cannot move a patient-side claim until the filename changes.

**OBSERVED.**

## 3. Token sweep — all eight are 0

Swept on the live body, with the digest above.

| token | hits |
|---|---|
| `bolusAmount` | **0** |
| `dataValues` | **0** |
| `maxAutoBasalRate` | **0** |
| `insulinUnits` | **0** |
| `programmedFastAmount` | **0** |
| `deliveredFastAmount` | **0** |
| `iconIdentifier` | **0** |
| `AUTO_BASAL_DELIVERY` | **0** |

**Positive controls on the same body, so the zeros are absences and not a broken search:** `deviceModel` 27, `ngModel` 39, `insulin` 58, `getDeviceModelMapping` 2, `bolus` 10, `BOLUS` 5. (A hit proves the token exists; a zero only counts behind a control that proves the matcher ran — `AGENTS.md` §6.2.)

## 4. Case/qualified variants — where the sweep would have been wrong

A case-insensitive re-run against the **lazy chunk** `6746.c6795ff7e9ff468d.js` (`eee8093c…`, 101,594 B, local and digest-asserted) finds tokens the eager bundle does not have:

| token | eager | chunk 6746 | what the chunk actually does |
|---|---|---|---|
| `AUTO_BASAL_DELIVERY` | 0 | **1 enum member**, 2 offsets (65511, 65532) | member of the 11-value time-channel enum in module `56358`: `CALIBRATION, AUTO_BASAL_DELIVERY, AUTO_MODE_STATUS, TIME_CHANGE, BG_READING, BG, INSULIN, MEAL, LOW_GLUCOSE_SUSPENDED, EXERCISE, OTHER` |
| `BolusAmount` | 0 | 1 (78518) | **producer**, not a reader: `n.sLastBolusAmount = y.amount` |
| `basalRate` | 0 | 16 | reader of `a.basalRate` off the therapy/device object (e.g. 41434, 49402, 49675) |

So: the **six v13 pump-data tokens are absent verbatim from both artefacts**, and `AUTO_BASAL_DELIVERY` — which the sweep listed as one of the eight — **is present, in the lazy chunk only**, as a declared enum member rather than a wire read. Recording that distinction is the difference between "the patient client never names auto-basal delivery" (false) and "the eager patient client never renders it" (true).

## 5. What this does not establish

A zero in the eager bundle is a statement about **that one build**, not about the patient corpus: 211 lazy chunks were catalogued in the 2026-10-13 pass and only one of them was re-checked here. The six v13 tokens are consistent with a clinic/HCP-side (v13 data-plane) surface, but this lane did not sweep the clinic bundle and does not claim they are absent there.

## 6. Proposed successor

Sweep the six v13 tokens plus `AUTO_BASAL_DELIVERY` across the **whole** digest-asserted lazy corpus (211 chunks, ~211 requests at the §8 delay) rather than one chunk, and record per-chunk offsets. That converts "absent from the one chunk I re-read" into a corpus-wide negative with a stated counting rule.
