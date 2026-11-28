# The v12/v13 envelope: `{metadata, patientData}` is a different payload shape, not a version bump

**Evidence class: OBSERVED.** 2026-11-28, live GB account, Medtronic 780G
(`MMT-1885`) + Abbott Instinct. Two `display/message` captures at v13 and v12
(66,857 B and 66,125 B, HTTP 200), one v6 capture (55,899 B, the flat shape),
plus four further v6 captures spanning 24 h.

**Requests: 3 of a 20 cap** for the captures analysed here. The v6 baseline and the
v13/v12 pair were fetched minutes apart on the same valid token. ≥2 s between
requests to the same host; the harness slept to satisfy it. Methods: `POST` only —
`display/message` is the data leg and is POST-only. **No token exchange.**

**Captures are NOT in this repo.** They contain glucose readings, serial numbers
and the account holder's name. The facts below are key names, types, counts and
structural deltas; every value cited is either a sentinel constant or a count.

---

## 1. The headline: 70 top-level keys become 2

| | v6 | v12 / v13 |
|---|---|---|
| **top-level keys** | 70 (flat) | **2**: `metadata` (5 keys) + `patientData` (64 keys) |
| `sgs` location | top level | inside `patientData` |
| `lastAlarm` location | top level | inside `patientData` |

**55 names survive unchanged, 15 vanish, 9 are new.** Critically, **of the 15
vanished only 5 carry information, and all five are either always-zero or exact
duplicates** — so the apparent 24-field name loss is **zero information loss at
top level**. The real losses are inside the nested structures (§5).

⚠ **A client written against v6 does not merely fail — it reads `undefined` for
everything.** `body.sgs` is `undefined` in an envelope, and a client that
defaults missing to empty will report "no data" while a full 288-slot payload is
sitting in `patientData`.

## 2. `metadata` — and the trap that makes it useless for detection

```json
"metadata": {
  "clientDateTime":  <str>,
  "iconResourceBundle": { "iconBundleTimestamp": <str>, "iconBundleUrl": <str> },
  "kind":  <str>,
  "typeCast": <bool>,
  "version": <int>
}
```

**`metadata.version` is `4` in the v6 payload, the v12 payload and the v13
payload alike.** It does not identify the shape, the API version, or anything a
client could branch on. **Do not use it to detect the envelope.**

The only version-bearing value that *does* differ is the version path inside
`iconBundleUrl` — and `iconBundleTimestamp` is byte-identical across all three.
(INFERRED: the icon bundle is versioned independently of the API shape.)

**Shape detection must be structural:** test for `patientData` being present.

## 3. What genuinely changed inside `sgs` — the dangerous part

Both are `list[288]`. The element shape is **replaced**, not extended:

| v6 (7 keys) | v13 (6 keys) |
|---|---|
| `sg` int | `sg` int |
| **`datetime`** `…T10:26:34.000Z` | **`timestamp`** `…T18:50:01` |
| `timeChange` bool | **absent** |
| `sensorState` | `sensorState` |
| `kind` | `kind` |
| `version` int | `version` int |
| `relativeOffset` int | **absent** |
| — | **`isBackfill`** bool |

**⚠ The timestamp loses its zone designator.** v6 emits 24 characters ending
`.000Z`; v13 emits 19 with **no `Z` at all**. *OBSERVED:* v6's `Z` is genuine UTC
(it agrees with `currentServerTime` to within a poll interval). *INFERRED:* a
zone-less ISO string parsed by an ECMAScript client is treated as **local time**,
so on a Europe/London client the two generations agree in GMT and dissent by one
hour in BST. **It parses without error and returns a plausible number.** This is
the single most dangerous difference in the whole envelope.

**`isBackfill` is genuinely new and genuinely useful.** 273 of 288 slots carry it;
**14 are `true`** and all 14 carry a reading. The 15 slots missing the key
entirely are all `sensorState: NO_DATA_FROM_PUMP` — so the field is **omitted, not
`false`**, on empty slots. This is the **first server-side signal distinguishing
"served late" from "served on time"**, and it is directly relevant to the repo's
finding that the buffer is non-monotonic.

`relativeOffset` and `timeChange` are **absent throughout** v13. Losing
`relativeOffset` removes a trap rather than information — the repo already records
that it resets per payload and must never date a reading.

## 4. v12 is a strict subset of v13 — the envelope is a v12 feature

**Zero key differences and zero type differences** between the two. Exactly
**three** of 64 values differ, and all three are accounted for:

| difference | explanation |
|---|---|
| `currentServerTime` | 3 s apart — capture-time artifact |
| 7 `LOW_GLUCOSE_SUSPENDED` markers gain `deliverySuspended` | v12 leaves these **null**; v13 populates them |
| 10 notifications gain `cleared{by, time}` | 732 B of the size delta |

**Consequence: v12 silently drops LGS direction.** A client on v12 cannot tell
whether a low-glucose suspend actually stopped delivery. **v13 restores it.**

## 5. The real information loss is inside `markers` — and it is significant

v6's marker is a **flat record** with a union of 22 keys across types, including:

`amount`, `autoModeOn`, `bolusType`, `activationType`, `id`, `completed`,
`programmedFastAmount`, `deliveredFastAmount`, `programmedExtendedAmount`,
`deliveredExtendedAmount`, `programmedDuration`, `effectiveDuration`,
`calibrationSuccess`, `deliverySuspended`, `previousDateTime`, `index`,
`relativeOffset`.

v13 replaces this with a **presentation model** — `data` + `views` carrying 104
`iconIdentifier` references — which costs roughly **18% payload growth** to carry
**less** information.

**Lost outright:** extended/combo-bolus programmed vs delivered amounts, the
marker `id`, `index`, `autoModeOn`, `previousDateTime`. `lastAlarm` likewise drops
from **14 keys to 6**.

*INFERRED:* this is a client-rendering model bolted onto the data model — the
vendor is sending what its own UI needs to draw, not the full clinical record.
**For a bridge, that is a downgrade.**

## 6. Sentinels change across versions, inconsistently within one object

`65535` (v6's uint16 "not applicable") becomes **`255` in some fields and `-1` in
others inside the same `patientData` object.** A client with one sentinel constant
will treat one of those as a real value. Both must be checked.

`limits[].kind` also changes case: `"Limits"` (v6) → `"LIMITS"` (v13).

## 7. Client verdict — what switching would cost

| | effect |
|---|---|
| **Breaks** | every top-level read (`sgs`, `lastAlarm`, `markers`, `reservoir*`, `cgmInfo`, …) — all move under `patientData` |
| **Silently wrong** | `sgs[].timestamp` parses as **local** time, off by the BST offset |
| **Silently wrong** | sentinel comparisons (`65535` vs `255`/`-1`) |
| **Silently wrong** | `limits[].kind` case comparison |
| **Lost** | extended-bolus delivered/programmed amounts, marker ids, `index`, `autoModeOn` |
| **Gained** | `isBackfill` (acquisition provenance), `approvedForTreatment` (bool, no v6 analogue), `sgs[].deliverySuspended` populated on v13 but null on v12 |

**Recommendation for a client already on v6: do not switch.** The config
advertises v6, v6 works, and the envelope trades clinical detail for rendering
hints plus two silent timestamp/sentinel traps. `isBackfill` is the one genuine
gain and does not justify the rest.

## 8. Not established

- Whether the envelope is device- or account-dependent (one account, one device).
- Whether `approvedForTreatment` has an operational meaning or is a constant.
- Whether v13 ever emits a zone on `timestamp` in a different client locale.
- Whether `isBackfill` is populated for non-Instinct sensors.

[source: findings-log/2026-11-28-v13-envelope/FINDINGS.md]
