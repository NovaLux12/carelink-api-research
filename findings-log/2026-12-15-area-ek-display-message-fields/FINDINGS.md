# Area EK — basal / limit / algorithm fields in the live `display/message` payload, vs `maxAutoBasalRate`

**Date:** 2026-12-15 · **Verdict:** **NEGATIVE on the pairing question, POSITIVE on the schema.**
The live `BLE_X` payload carries `maxAutoBasalRate` **and no pump-setting field of any kind** —
no max-basal setting, no TDD, no profile, no basal schedule. There is nothing in this body to
pair the ceiling with.

**Claim:** area EK (`docs/11` §EK) · **Requests: 3 of a 5 cap** (all three are the
parent run's fetches today; the lane's own 2-request budget was not used — see §6 for why,
stated rather than glossed). <!-- cap-counts: ledger-rows — the 3 are parent-run capture fetches recorded in the run state, no per-request ledger in this dir -->

**Methods used:** none by this lane. Offline inspection of (a) bridge source at this commit and
(b) the local capture artefacts the parent's 13:20:01Z fetch already wrote. The parent's three
fetches today were all `POST display/message` through the bridge client (one capture and two
field scans); this lane issued no request of any method.
**Delay:** vacuous — no live request was issued, so the ≥ 2 s floor does not apply. **Authorisation basis:** owner's standing
instruction for autonomous run 3, 2026-12-15; his own account, read-only.

---

## 1. Which route the payload actually came from (SOURCE-OBSERVED)

Read from the bridge source at this commit, not from memory:

| Fact | Cite |
|---|---|
| The live data route is `POST {baseUrlCumulus}/display/message` | `src/carelink/cumulus.ts:531` builds `` `${deps.baseUrlCumulus}/display/message` ``; `:534` issues `deps.http.post<CumulusResponse>(url, body, …)` |
| `dataPath: 'cumulus'` selects it and nothing else | `src/carelink/client.ts:441–445` — `tryDisplayMessage()` returns `undefined` immediately when mode is `legacy`; `:453` calls `fetchDisplayMessage` otherwise |
| `getConnectData()` tries Cumulus **before** the legacy chain | `src/carelink/client.ts:398–399` |
| `connect/data` is a **GET** in this client | `src/carelink/client.ts:782` — `const resp = await this.axiosInstance.get<CareLinkData>(url)` inside `fetchConnectData()` |
| `connect/data` is reached only as the last fallback of `fetchAsPatient()` | `src/carelink/client.ts:741` — `return this.fetchConnectData();`, after the `monitor/data` identity probe at `:721` |
| The legacy route tries **two hosts** | `src/carelink/client.ts:773` `this.urls.connectDataCandidates(Date.now())`; the host split is documented in `src/carelink/urls.ts` |

So the parent's 13:20:01Z payload — 64 top-level keys, `markers` of length 203 — came from the
**v13 `POST display/message`** leg, unwrapped from `patientData` by
`unwrapDisplayMessage()` (`src/carelink/cumulus.ts:344–423`).

### The premise in area EK's own title is wrong on the method

EK asks about "the **POST** `connect/data` payload". Two independent facts say that combination
does not exist in this client: `connect/data` is issued with `.get` (`client.ts:782`), and the
POST that carries the payload is `display/message` (`cumulus.ts:534`). The repository's own
open-questions log records the method question as closed —
"the **method** question is closed (bridge's GET/POST usage is correct)"
[source: docs/10-open-questions.md §open-questions row for #74]. The route that would need to be
probed to answer EK by POST is `display/message`, which is the parent's fetch, not
`connect/data`.

---

## 2. Field inventory of the live payload (OBSERVED)

From the parent's 13:20:01Z fetch. Values are reproduced exactly; no identifiers, serials,
glucose readings or per-marker series are carried here.

| Field | Value | Class | Pairs with `maxAutoBasalRate`? |
|---|---|---|---|
| `maxAutoBasalRate` | **2.4489** U/h (raw `2.4488999843597412`) | OBSERVED | — it *is* the field |
| `maxBolusAmount` | **20** | OBSERVED | No. A bolus ceiling, not a basal rate |
| `basal` (top-level) | **`null`** | OBSERVED | No. Absent, not zero — no schedule is served |
| `limits` | CHM glucose thresholds: `[{"timestamp":"2026-12-14T13:18:01","highLimit":0,"lowLimit":68,"kind":"LIMITS","version":1}, {"timestamp":"2026-12-14T23:58:01",…}]` | OBSERVED | No. SG alert limits, unit mg/dL — not delivery limits |
| `therapyAlgorithmState` | `{autoModeShieldState:"AUTO_BASAL", autoModeReadinessState:"NO_ACTION_REQUIRED", plgmLgsState:"FEATURE_OFF", waitToCalibrateDuration:0, safeBasalDuration:0}` | OBSERVED | No. State enums and two durations in minutes; no rate, no setting |
| `markers` | 203 entries | OBSERVED | No |
| `notificationHistory` | object present | OBSERVED | No |

**No pump-settings / TDD keys exist in this payload.** A recursive walk over the whole body for
`/basal|tdd|total|limit|max|setting|profile|algorithm|autoMode/i` returned **only** the fields
tabulated above and the per-marker keys in §3. There is no `maxBasalRate`, `maxBasal`,
`basalLimit`, `totalDailyDose`, `tdd`, `activeProfile`, `profileName`, `pumpSettings` or
`settings` key.

`limits` is worth one sentence of disambiguation because the word invites the wrong reading:
`highLimit: 0` / `lowLimit: 68` with `kind: "LIMITS"` and a `version` are **glucose alert
thresholds**, and 68 is mg/dL. Nothing in that array bounds insulin delivery. (OBSERVED values;
the "glucose thresholds, not delivery limits" reading is INFERRED from the units and the
`LOW_GLUCOSE` marker vocabulary — the fields are named `highLimit`/`lowLimit` with no unit
suffix on the wire.)

### Cross-check from the retained capture artefact (same fetch, one source)

The parent's capture wrote an aggregates file (local, not committed) that records the same
fetch's values — same run, same author, one source, not an independent measurement — which lets
the schema claims be checked without a new request:

- `topLevelKeys: 64`, `markerCount: 203` — matches §2.
- `basal.ceilings: [2.448899984359741]` — the ceiling at this fetch, one distinct value.
- `basal.dataValuesKeySets: ["[\"bolusAmount\",\"maxAutoBasalRate\"]"]` — **exactly one distinct
  key-set across all 159 `AUTO_BASAL_DELIVERY` markers.**
- `therapyAlgorithmState` — the same five values as §2.
- `otherSuspendFields: {medicalDeviceSuspended: null, systemStatusMessage: "NO_ERROR_MESSAGE", pumpBannerStateLen: 0}`.

`maxBolusAmount: 20`, `basal: null` and the `limits` array are from the parent's scan stdout,
which was not retained as a file; they are recorded here as the parent run reported them and are
**not** present in the aggregates artefact above — same single parent run throughout, so they
rest on one record and are not a second source. Stated so a reader can tell which three values
rest on the scan output alone.

⚠ Do **not** conflate the top-level `basal: null` with the capture's `basal` object. The latter
is the aggregator's summary of the 159 `AUTO_BASAL_DELIVERY` amounts (`sumU 25.2`, `max
0.225`, `distinctValues 9`), a derived statistic — not a payload field. This is the
derived-prose-contradicts-its-own-table failure mode in `AGENTS.md` §6.5, so it is called out
rather than left to be misread.

---

## 3. What each marker's `dataValues` carries (OBSERVED)

Recounted from the retained per-marker capture for the same fetch:

| Marker `type` | `dataValues` keys | n |
|---|---|---|
| `AUTO_BASAL_DELIVERY` | `bolusAmount`, `maxAutoBasalRate` | 159 |
| `INSULIN` | `activationType`, `bolusType`, `completed`, `deliveredFastAmount`, `insulinType`, `programmedFastAmount` | 38 |
| `MEAL` | `amount` | 4 |
| `LOW_GLUCOSE_SUSPENDED` | `deliverySuspended` (`false`) | 1 |
| `AUTO_MODE_STATUS` | *(empty object `{}`)* | 1 |

Every amount in the payload is one of: `bolusAmount`, `maxAutoBasalRate`, `amount`,
`deliveredFastAmount`, `programmedFastAmount`. **Not one marker carries a rate limit, a setting,
a profile reference or a total.** The `INSULIN` vocabulary is the interesting near-miss: it has
programmed and delivered amounts, so a marker *can* carry an insulin amount, and even there the
only limit-shaped string in the whole body is `maxAutoBasalRate` on the auto-basal rows.

The single `LOW_GLUCOSE_SUSPENDED` marker reported `deliverySuspended: false` with
`nextBasalMinutesAfter: 27.767` and `nextBasalAmount: 0.1` — a suspended-state marker whose own
delivery flag is false. No interpretation is offered here; it is a marker-shape observation, and
`pumpDeliverySuspendState` being `false` on markers whose text says suspended is a known
false-discriminator [source: docs/11-suggested-research-areas.md; findings-log/2026-11-28-account-gated-closures/FINDINGS.md].

---

## 4. `therapyAlgorithmState` — the concrete value set, and a second live `plgmLgsState` member (OBSERVED)

**What is not new:** `therapyAlgorithmState` is recorded as populated with exactly five keys on a
live 780G body, 5 of 5 payloads
[source: docs/11-suggested-research-areas.md §BD row]. The `FEATURE_OFF` token is also not new —
area DP recovered both vocabularies from a client chunk, `autoModeShieldState` ∈
{`AUTO_BASAL`,`SAFE_BASAL`,`FEATURE_OFF`} and `plgmLgsState` ∈ {`FEATURE_OFF`,
`REFRACTORY_PERIOD`,`MONITORING`,`SUSPEND_FIRED_PLGM`,`SUSPEND_FIRED_LGS`}
[source: findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md §vocabulary table]. DP's
class is OBSERVED-of-source, not OBSERVED-of-response.

**What this fetch adds** is the concrete value set in one live response:

- `autoModeShieldState: "AUTO_BASAL"` — the loop is shielding in auto-basal.
- `autoModeReadinessState: "NO_ACTION_REQUIRED"`.
- `plgmLgsState: "FEATURE_OFF"` — **a second live member of that enum.** The repository's only
  previously recorded *live* member is `SUSPEND_FIRED_PLGM`
  [source: findings-log/2026-11-28-alarm-semantics/FINDINGS.md §4–§5]; area BL closed
  UNDETERMINED on the member count precisely because BD's claim of 4 members cites a file with
  0 `plgm` hits [source: findings-log/2026-12-15-area-bl-plgm-states/FINDINGS.md]. This
  observation is evidence for BL's successor **EA**: `FEATURE_OFF` is reachable on the wire, so
  the enum is not limited to the suspend states BD's row enumerated.
- `waitToCalibrateDuration: 0`, `safeBasalDuration: 0` — both zero, i.e. no wait and no active
  safe-basal window at fetch time.

The consequence for anyone reading `plgmLgsState` as a suspend signal: on this account the
"PLGM suspended" branch is unreachable at this fetch, because the feature reports off. That is
INFERRED from the enum value plus DP's reading of the `SUSPEND_FIRED_*` members; no surface this
repository has fetched publishes what `FEATURE_OFF` means operationally, and "feature off" is a
reading of the token's name, not an observed behaviour.

---

## 5. The ceiling moved again inside the day (OBSERVED, cited)

`maxAutoBasalRate` read **2.4489 U/h** at this 13:20:01Z fetch. The prior readings are
2.3859 U/h (2026-12-06) and 2.4635 U/h (2026-12-14 23:53:20Z). The 2.4635 → 2.4489 change
happened inside 27 minutes, across 149 common 5-minute slots, while `bolusAmount` was identical
in 149 of 149 — i.e. the field is re-stamped onto the whole returned window at fetch time
[source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md §Correction (2026-12-15)];
the same two values and the same 27-minute separation are carried in
[source: findings-log/2026-12-15-area-cm-maxautobasal-source/FINDINGS.md §What is established].

This fetch adds a control the earlier pair did not have: **the same value, 13 hours later.**
`maxAutoBasalRate` read 2.4489 at 00:20:47Z and 2.4489 again at 13:20:01Z — two fetches inside
one calendar day carrying the identical ceiling. So the field is not per-fetch jitter and not
monotonically drifting: across the 2026-12-14 → 2026-12-15 midnight boundary it took two values
(2.4635 at 23:53:20Z, 2.4489 by 00:20:47Z) and then held for 13 hours. That is consistent with a
settings-driven value that changed once and stayed, and inconsistent with any per-fetch
recomputation. Which of those it is remains CM's open question — this lane does not answer it,
and one stable pair is not enough to.

---

## 6. Request accounting, and why this lane spent nothing

- **Spent today: 3** — the parent's 1 capture + 2 earlier scans, 13:20–13:25Z.
- **Lane budget: up to 2.** **Used: 0.** **Total against the 5 cap: 3.**
- **Attempted: nothing live.**

The one probe this lane was offered — a single bounded legacy `GET connect/data` via
`new CareLinkClient({…, dataPath:'legacy'}).fetch()` — was **not run**, for two reasons that are
each independently sufficient:

1. **It would duplicate a measurement made today.** Area DV already issued that exact GET on
   this account and got **`204 No Content`, `application/json`, 0 bytes**
   [source: findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md §What was
   actually returned]. A 204 carries no payload by definition, so a repeat could only re-observe
   the same emptiness at the cost of a request.
2. **`fetch()` on `dataPath:'legacy'` is not a one-request, GET-only operation.** Read from
   source: it issues `GET /patient/users/me` (`client.ts:368`), then `GET /patient/monitor/data`
   (`client.ts:721`), and on a `BLE_X` family — which this account returns — calls
   `fetchBleDeviceData()` (`client.ts:727–729`), which `GET`s `countries/settings` and then
   **POSTs** (`client.ts:703`). That is 4 HTTP requests including a POST: over the budget, and
   outside the GET-only rule in `AGENTS.md` §8. DV reached the same conclusion and used the URL
   builder directly instead of `fetch()`
   [source: findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md §Deviation
   from the lane's named template].

Because the settings-bearing route is a POST and this lane has no POST authorisation, the honest
outcome is to record the negative and hand the POST question forward (§7) rather than spend a
request to re-confirm a 204.

---

## 7. Answer to EK, and what stays open

**EK, answered on the payload that exists:** no field in the live `display/message` body pairs
with `maxAutoBasalRate`, because no setting field is served at all. The body's complete
limit-shaped vocabulary is `maxAutoBasalRate` (2.4489 U/h), `maxBolusAmount` (20) and a
`basal: null`; its complete limit-shaped arrays are glucose thresholds. There is no TDD, no
profile, no schedule, and no pump-setting value. So the question "does the payload carry a
max-basal/pump-setting field that pairs with `maxAutoBasalRate`" resolves **negative on the
served surface**, and `maxAutoBasalRate` remains a lone fetch-time number with no in-band
sibling to validate it against.

**What is NOT established, stated plainly:** that the pump has no such setting. The payload
shows the *cloud* does not serve one on this route. Whether a settings read-back exists on any
authenticated route — the `m2m/connect/data/gc/patients/{username}` guardian surface, or a
non-data settings route — is untouched by this finding.

**Successor (proposed):** **EU — what pump or cloud quantity sets `maxAutoBasalRate`, given the live payload carries no setting field?** Take a paired read: the `display/message` fetch's `maxAutoBasalRate` alongside the pump's own learned-TDD / auto-basal readout (not the manual Max basal rate, which Medtronic documents as manual-mode-only) across a ceiling change (2.4635 → 2.4489 U/h happened inside 27 min). Cap 1 paired read, no retry. Until that exists, the pairing stays unproven from the data plane alone
[source: findings-log/2026-12-15-area-cm-maxautobasal-source/FINDINGS.md §Successor DV].

---

## 8. Evidence class summary

| Claim | Class | Basis |
|---|---|---|
| Data route is `POST display/message`; `connect/data` is GET; `legacy` skips Cumulus | **SOURCE-OBSERVED** | `src/carelink/cumulus.ts:531,534`; `src/carelink/client.ts:441–445,782` |
| Payload has 64 top-level keys, 203 markers, ceiling 2.4489 | **OBSERVED** | parent 13:20:01Z fetch + retained aggregates artefact |
| `maxAutoBasalRate` is the only limit-shaped field; `maxBolusAmount` is a bolus cap; `basal` is null; `limits` are SG thresholds | **OBSERVED** (the SG-threshold *reading* is INFERRED) | §2 |
| `AUTO_BASAL_DELIVERY` `dataValues` is exactly `{bolusAmount, maxAutoBasalRate}` on 159/159 | **OBSERVED** | retained per-marker capture, recounted |
| `therapyAlgorithmState` carries the five keys with these concrete values, `plgmLgsState: FEATURE_OFF` under `AUTO_BASAL` | **OBSERVED** (the "PLGM cannot fire" consequence is INFERRED) | §4 |
| No pump-setting field pairs with `maxAutoBasalRate` | **NEGATIVE observation** on this payload | §2, §3 |
| The pump has no max-basal setting | **NOT CLAIMED** | outside the data plane |
