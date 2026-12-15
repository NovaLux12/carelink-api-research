# Area DV — pump-settings fields in the GET patient payload (2026-12-15)

**Verdict: UNDETERMINED (negative result).** Two GETs, the whole 2-request cap, produced
no patient payload at all on this account. No pump-settings field was observed, so the
max-basal question the claim asks cannot be answered from a GET.

**Claim:** #377 · **Requests: 2 of a 2 cap.**

**Methods used: GET /patient/monitor/data, GET /patient/connect/data?cpSerialNumber=NONE&msgType=last24hours&requestTime=<ts>** **Delay:** 3 s between the two requests to the same host, ≥ 2.5 s as required (this lane was multi-request, so the rule applies and was met).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — his own account, read-only

## What was actually returned (OBSERVED)

| # | Route | Status | Content-Type | Bytes |
|---|---|---|---|---|
| 1 | `GET /patient/monitor/data` | 200 | application/json | 24 |
| 2 | `GET /patient/connect/data?cpSerialNumber=NONE&msgType=last24hours&requestTime=<ts>` | 204 | application/json | 0 |

Request 1's body, in full, is one key:

```json
{"deviceFamily":"BLE_X"}
```

`BLE_X` is the bridge's own family token for a BLE-capable pump (780G class). Request 2
returned 204 with an empty body — not JSON, not an envelope, nothing.

## Scan result (OBSERVED)

A recursive walk of the only body that existed found:

- top-level keys: `["deviceFamily"]` — one key, a string.
- keys matching `/basal|limit/i` anywhere in the payload: **none**.
- numeric values under any `basal`-containing key: **none**.
- `dataValues.maxAutoBasalRate` or a `maxAutoBasalRate` field: **absent**.
- any key containing `max` **and** `basal` (`maxBasalRate`, `maxBasal`, `basalLimit`): **absent**.

So there is no number in this payload that equals ~2.4, and nothing to compare against
CM's 2.4489 / 2.4635. Neither value can be confirmed or contradicted here. That is the
negative this lane was told to record if no settings field exists.

## Why the payload is empty on a GET (INFERRED, reasoning shown)

Read from the bridge's own source at this commit:

- `src/carelink/client.ts` `fetchAsPatient()` treats `/patient/monitor/data` as an
  identity probe: it reads `deviceIdentity()` from the response, and when the family is
  BLE it calls `fetchBleDeviceData()`. The 24-byte body above is that identity probe.
- `fetchBleDeviceData()` issues `this.axiosInstance.post(...)` — a **POST**.
- `src/carelink/cumulus.ts` likewise issues `deps.http.post(...)` for the data payload.
- `fetchConnectData()` is the GET fallback, and on this account it answered 204 empty.

Assumption stated plainly: the 204 is the account's answer to that route, not a
transient failure — one observation, no repeat (the cap forbade a retry).

Conclusion: on a `BLE_X` account the settings-bearing payload sits behind POST routes.
A GET cannot reach it. A pump-settings read-back is therefore not possible under this
run's GET-only rule (§8 of AGENTS.md), and this lane stops at UNDETERMINED rather than
inferring the account-holder's max basal from anything else.

## Deviation from the lane's named template (stated, not smoothed over)

The lane named `scratch-patient-fields2.ts`, which calls `CareLinkClient.fetch()`. That
method was **not** used. `fetch()` first issues `GET /patient/users/me`, then
`GET /patient/monitor/data`, and on a BLE account calls `fetchBleDeviceData()`, which
POSTs — at least two requests and a possible POST, which breaks both the 1-request
reading of the cap and the GET-only rule. The bridge's own URL builder
(`buildUrls()`/`resolveServerName()` from `src/carelink/urls.ts`) was used instead, so
the route strings are the bridge's, not hand-typed, and exactly two GETs were issued.

## Proposed successor (no area letter assigned)

A pump-settings read-back on the same account, using the one route that actually carries
settings — the BLE/cumulus POST — under an explicit POST authorisation this run does not
have. Scope: read max basal (and any `maxAutoBasalRate`) once, compare with CM's
2.4489 / 2.4635, and record which of the two, if either, the pump reports. Cap 1 POST,
no retry. Until that exists, claim #377 stays UNDETERMINED: the GET surface is provably
empty, so the next probe must change the method, not repeat the request.
