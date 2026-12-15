# Area CZ — the live patient payload has no `deviceModel`; the only model string is `modelNumber = MMT-1885` (2026-12-15)

**Claim:** #359 · **Date:** 2026-12-15 · **Requests: 1 of a 1 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (one read-only owner-authorised CareLink fetch;
one account, one day — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 1 of a 1 cap.** One read-only `CareLinkClient.fetch()` on the
owner's account (the third fetch of the coupled CQ pass; each claim's own cap
counts once). No write, no identifier committed, no token printed. **Methods
used: authenticated read-only `GET` of the patient payload via `CareLinkClient.fetch()`** (client handles auth). **Delay:** single request — the
`≥ 2.5 s` rule is vacuous. **Authorisation basis:** owner's standing instruction
to complete the remaining areas with live calls on his own account.

## 1. The cells

| key | value | occurrences |
|---|---|---:|
| `deviceModel` | **absent** | 0 |
| `modelNumber` | `MMT-1885` | 1 |
| `medicalDeviceFamily` | `NGP` | 1 |
| `sensorProductModel` | `SKU-` | 1 |
| `sensorType` | `OEM` | 1 |

## 2. Result

**NEGATIVE — the live payload does not carry the `deviceModel` field the
mapping documents are keyed by.** A recursive key scan of the authenticated
patient payload finds no `deviceModel` key; the model strings it does carry are
`modelNumber = MMT-1885` (an 8-character pump model, not one of the 194 mapping
codes) and `sensorProductModel = SKU-` (no comma). So no live patient payload in
this pass hits the non-INSTINCT `shortName`-only class; the eager-vs-chunk
`null`/`shortName` split CN described is not exercisable from this payload's
fields.

**INFERRED:** that the client's `deviceModel` lookup is fed from a different
field/path (possibly `modelNumber` or another response) rather than a literal
`deviceModel` member; not proven here.

## 3. Limits and assumptions (INFERRED)

- One account, one payload shape, one day; the absence is corpus-scoped to this
  payload, not to every CareLink response.
- One request; no body committed.
- One source; no strength word.

## 4. Successor

**DO — Which client component turns this payload into the `deviceModel` value
the mapping tables are keyed by — and is a non-INSTINCT `shortName`-only code
reachable from `modelNumber = MMT-1885`?** What is comparable: CN counted the
mapping classes; CZ found no `deviceModel` in the payload. Blocker: an offline
grep of the patient build (the eager bundle is in .loop/av-assets) for readers
of `modelNumber`/`deviceModel`. Closes when a reader is named with offset or its
absence is recorded. A negative counts. **Assumptions (INFERRED):** that the
client derives the lookup key from this payload. **Non-duplicate:** CN was a
static document census; CZ measured the live payload keys.
