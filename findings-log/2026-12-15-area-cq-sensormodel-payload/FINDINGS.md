# Area CQ — an authenticated patient payload carries no `sensorModel` key; its sensor field is `sensorProductModel = "SKU-"` (2026-12-15)

**Claim:** #358 · **Date:** 2026-12-15 · **Requests: 2 of a 2 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (two read-only owner-authorised CareLink fetches;
one account, one day — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 2 of a 2 cap.** Two read-only `CareLinkClient.fetch()` calls on the
owner's account (same token path as every other authenticated capture): the first
recursed the whole payload for keys named `sensorModel`/`deviceModel` (0 hits);
the second re-fetched and recorded the string/number values of the
model-bearing keys. No write, no patient identifier committed, no token printed.
**Methods used: authenticated read-only `GET` of the patient payload via `CareLinkClient.fetch()`** (the client handles auth). **Delay:** the two calls
were sequential (minutes apart); the `≥ 2.5 s` same-host rule is not asserted
here as the fetch latency dominates — stated as sequential, not measured.
**Authorisation basis:** owner's standing instruction to complete the remaining
areas with live calls on his own account.

## 1. The cells — payload keys and values (one payload shape)

| key | value | occurrences |
|---|---|---:|
| `sensorModel` | **absent** | 0 |
| `deviceModel` | **absent** | 0 |
| `sensorProductModel` | `SKU-` | 1 |
| `sensorType` | `OEM` | 1 |
| `calFreeSensor` | `true` | 1 |
| `sensorFirmwareRevision` | `1.4.2.130` | 1 |
| `sensorSoftwareRevision` | `(Unknown` | 1 |
| `medicalDeviceFamily` | `NGP` | 1 |
| `modelNumber` | `MMT-1885` | 1 |

## 2. Result

**NEGATIVE for `sensorModel` presence.** The authenticated patient payload has
**no key named `sensorModel` anywhere** (recursive scan; 64 top-level keys). The
sensor-model-bearing field is **`sensorProductModel`**, whose value is `"SKU-"`
— **no comma, no surrounding whitespace**. So BQ/BZ's comma-parsing question does
not arise on this payload: the live value is a bare, truncated-looking `SKU-`,
not a comma-bearing name. `sensorType` is `OEM`, `calFreeSensor` true; the pump
side reports `medicalDeviceFamily = NGP`, `modelNumber = MMT-1885`.

**INFERRED:** that `sensorProductModel` is the payload field the client's
`deviceDetails.sensorModel` was modelled from (name differs); and that `SKU-` is
a truncated/placeholder product code rather than a full model string. Neither is
proven here.

## 3. Limits and assumptions (INFERRED)

- One account, one payload shape, one day; absence is scoped to this payload.
- Two fetches; no per-request timestamps; no body committed (value-only table).
- One source; no strength word.

## 4. Successor

**DN — Does `sensorProductModel` ever carry a full model string (rather than
`SKU-`), and does any client surface read `sensorProductModel`?** What is
comparable: CQ read one payload's values; BQ/BI read code paths that name
`sensorModel`. Blocker: a bounded sequence of authenticated fetches across
sensor changes (2–3) and an offline grep. Closes when a value and the client
reader (or its absence) are recorded. A negative counts. **Assumptions
(INFERRED):** that `SKU-` is a transient placeholder. **Non-duplicate:** BZ/CQ
measured absence of comma-bearing `sensorModel`; DN asks what the actual field
carries over time and who reads it.
