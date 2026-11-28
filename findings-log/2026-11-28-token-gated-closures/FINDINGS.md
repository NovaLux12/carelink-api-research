# Token-gated closures: `deviceFamily` is `BLE_X`, all three `display/message` versions serve data, and `connect/data` is unreachable by a patient token

**Evidence class: OBSERVED.** 2026-11-28, against a live GB account with a paired
Medtronic 780G (`MMT-1885`) and an Abbott Instinct sensor. This pass used the
operator's own access token to make the authenticated calls that several rows of
`docs/10-open-questions.md` were explicitly blocked on.

**Requests: 17 of a 30 cap** (three scripts: 16 + 12 + 2, of which 17 were actually
issued). One row per request in `requests.tsv` beside this file. **No request was
retried on failure** — every 4xx in the ledger is recorded as it came back.

### Delay between requests

**Enforced by the harness at `≥ 2 s` per host, not measured independently.** The
probe scripts sleep to satisfy the floor before each call; no kernel timestamp
series was captured to corroborate it, so the delay is a property of the script,
not an observation. The operator's own bridge was polling the same account every
300 s throughout, so some vendor traffic in this window was not this pass's.

**Methods used: `GET` and `POST`.** The `POST`s are not a probing choice —
`display/message` is the live data leg and the bridge already calls it as `POST`;
reproducing its request shape is the only way to see what the bridge sees. The
`GET`s read metadata. **No token exchange was performed:** the access token was
read from disk, never minted or refreshed. Refreshing would re-use the refresh
token and can revoke the operator's bridge family.

---

## 1. ⚠ CORRECTION FIRST: the version axis produced a false finding, and here is how

**What the first probe appeared to show:**

| version | status |
|---|---|
| v11 | 400 |
| **v12** | **200** |
| v13 | 400 |

Read naively that says *"v12 is the only live data version"*. **That reading is
wrong and is withdrawn.**

**What was actually wrong with it:** the probe sent a body of

```json
{"username": "", "role": "patient", "patientId": ""}
```

— an **empty username and an empty patient id**. The `400`s were body-shape
validation, not version discrimination. The one version that happened to answer
200 did so for its own reasons; it was never a controlled comparison.

**What a valid body shows** — same three versions, one variable changed:

| version | status | shape |
|---|---|---|
| v11 | 200 | flat (v6-style) |
| v12 | 200 | `{metadata, patientData}` |
| v13 | 200 | `{metadata, patientData}` |

**All three versions serve data.** The version axis is not a gate; the body is.

**Two instrument defects compounded this, both worth recording because both
would recur:**

1. **An empty string is a malformed probe, not a control.** `""` is not "absent" —
   it is a value that fails validation. A probe that varies a field and leaves
   another empty cannot attribute the result to either.
2. **The success test looked at the wrong level.** The probe checked for
   `sgs`/`lastAlarm`/`markers` at the **top level**, which is where v6 puts them.
   v12 and v13 nest everything under `patientData`, so a version returning a full
   288-slot payload would have been scored "no data". It happened to be scored
   200 anyway, which is why the defect did not change the verdict — but it would
   have on a different day.

## 2. `deviceFamily` — question #81, CLOSED for this account

```
GET https://carelink.minimed.eu/patient/monitor/data
-> 200
-> {"deviceFamily": "BLE_X"}
```

**The response body has exactly one key.** Not a subset — one key, and no
`medicalDeviceFamily`, no pump blocks, nothing else. A second read confirmed it.

`BLE_X` is a member of the client comparison set the validation runbook names
(`BLE`, `BLE_X`, `SIMPLERA`, `SIMPLERA_X`, `GUARDIAN`, `NGP`), so **the value is
recognised and requires no widening of any comparison set**.

**What stays open:** this is **one** account on **one** device generation. Whether
`deviceFamily` differs for a Paradigm, a Guardian or an InPen cannot be answered
from here, and the value's casing is now observed only in this one instance.

**Consequence for the bridge, which is the part worth acting on:** the data leg
reports `medicalDeviceFamily: "NGP"` while `/patient/monitor/data` reports
`deviceFamily: "BLE_X"`. `isBleDevice()` was verified to **reject `NGP`**, so
anything routing on the data leg's family sends this account down the non-BLE
path even though the config advertises a BLE endpoint. The two fields are not
interchangeable.

## 3. `connect/data` — question #74, ADVANCED (not closed)

| host | status | body |
|---|---|---|
| `carelink.minimed.eu` | **404** | none |
| `clcloud.minimed.eu` | **403** | `{"message": …}` |

A patient-role token reaches neither. Two hosts, two **different** refusals — a
404 and a 403 are not the same signal, so this is not one auth gate behaving
consistently.

⚠ **The `403` is not an oracle on `clcloud`.** The repo already records that the
403 line there is uniform and that `x-amzn-errortype` is the real signal; a 403
from that host therefore does not establish that the route exists and is gated.

**Not closed because:** the path probed is not the path the bridge uses. The
bridge's BLE flow reads `blePereodicDataEndpoint` from country settings and posts
there, never touching `connect/data`. So "which host serves `connect/data`" may
be a question about a route nothing actually calls. **That reframing is the
useful result**, not a host verdict.

## 4. `/patient/m2m/links/patients` — question #140, ADVANCED then blocked

**403.** The `m2m` namespace is **carepartner-scoped** and is not reachable with a
patient token. `lastDeviceFamily` therefore cannot be captured from this account
without a linked-patient (carepartner) grant, which the operator does not have.

This is an **identity limit, not a discovery gap** — no amount of probing closes
it. It is recorded so nobody spends a cap on it again.

## 5. `/patient/reports` — question #76, ADVANCED

Both probed paths are **404** (`/patient/reports/report` and `/patient/reports`).
There is no collection `GET`. Combined with what the corpus already records —
the seven report paths answer `400`/`405` on `POST` — the reports surface is
**write-shaped (POST to create a report) rather than read-shaped**, which is why
no body is retrievable by a reader. Still open: what a POST would return, which
is a side-effecting call and deliberately not made.

## 6. Country settings still advertise v6

```
GET /patient/countries/settings?countryCode=GB&language=en
-> blePereodicDataEndpoint:
   https://clcloud.minimed.eu/connect/carepartner/v6/display/message
```

**Unchanged.** So although v12 and v13 both serve data to a valid body, the
config tells a client to use v6 — and `fetchBleDeviceData()` posts that URL
verbatim. The version list in the bridge does not govern this account's path at
all.

## 7. What this pass did NOT close

| Question | Why not |
|---|---|
| Whether `deviceFamily` varies by device generation | one account only |
| `lastDeviceFamily` (#140) | carepartner-scoped; patient token cannot reach it |
| A reports response body (#76) | body-bearing operation is POST and side-effecting |
| Which host serves `connect/data`, definitively | the route may not be on any path a client uses |

## 8. What a client should do about it

1. **Do not widen the version list on account of this pass.** v12 is live, and
   the bridge already lists it (`BLE_API_VERSIONS` is `[13, 12, 11, 6]` at HEAD).
   No change needed.
2. **Do not route on the data leg's `medicalDeviceFamily`.** It is `NGP` here and
   `isBleDevice()` rejects it, while `/patient/monitor/data` says `BLE_X`.
3. **Use the advertised endpoint.** It is v6, it works, and it is what the config
   instructs. Switching to v13's envelope is possible but is a much larger change
   than a version bump — see the envelope diff.

[source: findings-log/2026-11-28-token-gated-closures/FINDINGS.md]
