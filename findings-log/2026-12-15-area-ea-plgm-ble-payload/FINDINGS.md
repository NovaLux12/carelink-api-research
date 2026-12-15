# Area EA — therapy algorithm / PLGM / banner state in the payload (2026-12-15)

**Verdict: UNDETERMINED.** No suspend/resume transition was captured, because no state
field of any kind exists in the payload this account's GET answers with.

**Claim:** #382 · **Requests: 0 of a 0 cap (0 new — shared Area DV's payload).**

**Methods used: recomputed over the Area DV payload body (24 bytes)** **Delay:** n/a — no request was issued by this lane (the ≥ 2.5 s rule is vacuous: zero requests).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — his own account, read-only

## Scan result (OBSERVED)

The shared payload from Area DV is one key: `{"deviceFamily":"BLE_X"}`. A recursive
walk for the four named fields found, for each, **zero** occurrences:

| Field asked for | Occurrences in payload |
|---|---|
| `therapyAlgorithmState` | 0 |
| `plgmLgsState` | 0 |
| `pumpBannerState` | 0 |
| `medicalDeviceSuspended` | 0 |

With no value present, the lane's branch "if the payload shows a suspend state, record
it" cannot fire; nor can the fallback "record the current state" be answered from the
payload, because the payload carries no algorithm state at all — current or suspended.

A 24-byte body `{"deviceFamily":"BLE_X"}` carries no algorithm-state field of
its own, so nothing in this data path exposes one on the GET plane.

## Consequence

Capturing a suspend/resume transition needs a surface that emits state — the BLE/cumulus
POST payload or a pump-settings read-back — neither of which this run may reach under
GET-only. The area closes UNDETERMINED with the negative recorded, not with a guess.

## Proposed successor (no area letter assigned)

Capture `therapyAlgorithmState`, `plgmLgsState`, `pumpBannerState` and
`medicalDeviceSuspended` from the BLE/cumulus POST payload at the moment of a suspend or
resume — a transition, not a snapshot. Same constraint as the DV successor: it needs an
explicit POST authorisation, and it should record the state pair either side of the
transition rather than one value. With 0 requests available on the GET surface, no
amount of re-reading the current payload will produce it.
