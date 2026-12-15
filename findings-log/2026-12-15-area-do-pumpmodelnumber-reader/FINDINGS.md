# Area DO — `modelNumber` / `deviceModel` readers in the two local patient bundles (2026-12-15)

**Verdict: CORRECTED — the bare token is absent, but a qualified reader exists and it excludes MMT-1885.**

**Claim:** #376 · **Requests: 0 of a 0 cap.**

**Methods used:** offline byte search (`bytes.find` over the two digest-asserted local patient artefacts, no network), with a maximal-identifier classification pass so that a hit inside a longer identifier is not counted as a read of the short name. **Delay:** the ≥ 2.5 s rule is vacuous — no live GET/POST/OPTIONS request was made.

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15.

## 1. Artefacts

Both digests asserted **before** any body was read.

| Artefact | Bytes | sha256 |
|---|---|---|
| eager patient bundle, local copy | 3,417,255 | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` |
| lazy chunk `6746.c6795ff7e9ff468d.js` | 101,594 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` |

**OBSERVED (static).**

## 2. Token counts

| token | eager bundle | lazy chunk 6746 |
|---|---|---|
| `modelNumber` (bare) | **0** | **0** |
| `pumpModelNumber` | 0 | **5** — 46746, 47360, 78697, 78715, 87598 |
| `deviceModel` | **27** textual = **16 exact** + 7 inside `deviceModelMapping` + 4 inside `deviceModelAlias` | 0 |
| `deviceModelMapping` | 7 | 0 |
| `deviceModelAlias` | 4 | 0 |
| `deviceModelConfig` | **0** | **0** |
| `shortName` | **0** | **0** |
| `modelMapping` (bare) | 0 | 0 |

**This is the trap in the claim as written.** A search for the bare string `modelNumber` returns zero and would support "no reader". The field is actually read under its qualified name `pumpModelNumber`, and only in the lazy chunk. Both readings are true; only the second is informative.

## 3. The reader, with offsets

`setInsulinValue(a)` at chunk offset **46746** reads `a.pumpModelNumber` into `m`, then:

```js
const m = a.pumpModelNumber,
      f = He.includes(m) && a.sActiveInsulinAmount < .025 && 0 !== a.sActiveInsulinAmount || a.sActiveInsulinAmount > 75,
      M = Ne.includes(m) && a.sActiveInsulinAmount < .025 && 0 !== a.sActiveInsulinAmount || a.sActiveInsulinAmount > 25,
```

with the two tables declared at offsets **44040** and **44139**:

- `He = ["MMT-1800","MMT-1801","MMT-1805","MMT-1809","MMT-1810","MMT-1811","MMT-1812","MMT-1817"]`
- `Ne = ["MMT-1818","MMT-1880","MMT-1881","MMT-1882"]`

The other two read sites are **78697 / 78715** (copying `n.pumpModelNumber = i.pumpModelNumber` through a view-model transform — a producer, not a test) and **87598** (`const pe = K.pumpModelNumber`, then an alarm-code branch gated on `["MMT-1809","MMT-1810","MMT-1818"].includes(...)`), with a third table at **47581**–**47748**: `["MMT-1818A","MMT-1818B","MMT-1809","MMT-1810","MMT-1801","MMT-1800","MMT-1805"]`, `["MMT-1880","MMT-1881","MMT-1882","MMT-1883"]`, `["MMT-1811","MMT-1812"]`.

## 4. MMT literal inventory — the decisive negative

| corpus | distinct `MMT-\d{4}` literals | highest |
|---|---|---|
| lazy chunk 6746 | 13 (28 occurrences) | **MMT-1883** |
| eager bundle | **0** | — |

`MMT-1885` occurs **0 times in both artefacts**. The client's model vocabulary stops at MMT-1883. (`MMT` matches once in the eager bundle at 2701575, inside a base64 font payload — not a model string. `INSTINCT` matches once at 3322809 and it is a **log event type**, `{type:"INSTINCT",label:"Instinct Event"}`, not a device or a `shortName` — a useful control: the word exists in this corpus and is not a model identifier.)

## 5. Is a non-INSTINCT `shortName`-only code reachable from MMT-1885?

**Not through the observed code.** Three reasons, in order of strength:

1. **OBSERVED** — `shortName` is **0 occurrences in both artefacts**. There is no `shortName`-keyed branch to reach.
2. **OBSERVED** — every model-dependent branch in the chunk is a negative membership test against hardcoded `MMT-` literals. For `m = "MMT-1885"` both `He.includes(m)` and `Ne.includes(m)` are `false`, so the 75 U / 25 U clamps do not apply and control falls to the default branch.
3. **OBSERVED** — the eager bundle's `mapDeviceModelName(Ye,Nt)` (offset 581734) resolves `mapping[code][deviceModel].features.dataCalendar || null`. It has **no `shortName` fallback**; when `dataCalendar` is absent it returns `null` and the caller keeps the raw alias.

**INFERRED (and this is the limit of the lane):** the mapping itself is server-side — `getDeviceModelMapping(V)` at **3374346** performs `GET patient/configuration/system/model-mapping/{V}` — so whether the *server* attaches a non-INSTINCT `shortName`-only code to MMT-1885 is not visible in either local artefact. Two static bodies cannot settle a server-side question.

**Note for `docs/05:190`:** area BJ located a `shortName` fallback in lazy chunk `7187`, which is **not** in this local corpus. The two artefacts swept here contain no `shortName` at all, so this pass neither confirms nor refutes BJ — it is scoped, and the eager copy demonstrably behaves as BJ says it does (returns `null`, keeps the alias).

## 6. Proposed successor

Read the live `patient/configuration/system/model-mapping/{code}` response shape for the code that names MMT-1885 and record whether a `shortName` is attached and whether `features.dataCalendar` is present. Token-gated. Closes the reachability question that two static artefacts structurally cannot.
