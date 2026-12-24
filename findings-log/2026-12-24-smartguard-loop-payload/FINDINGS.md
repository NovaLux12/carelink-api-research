# SmartGuard v13 `display/message` payload — marker schema and loop mechanism (2026-12-24)

**Evidence class: OBSERVED** for every field name and value below (24 archived v13
captures of the patient `display/message` payload, 30 Nov–23 Dec 2026); **INFERRED**
where the meaning is reasoned. **No patient identifier, name, serial, or clinical
value is published here** — schema keys and counts only. The captures themselves
stay outside this repo (personal health data; `AGENTS.md` §7).

**Requests: 7 of a 7 cap** — seven offline observations, one row per row of
`results.jsonl`; this pass issued **no `GET`, no `OPTIONS`, no `POST`**
to any vendor host. Methods: none (offline analysis of an already-captured
archive). **Delay:** n/a — 0 vendor requests, so the ≥2 s floor is not exercised.
Source corpus: `/srv/projects/smartguard-re/raw/*.json` (24 captures) +
`archive/devicestatus.jsonl`.

This closes the payload-schema gap behind several open areas in
`docs/11` (CM, DV, EK, EU, EZ — `maxAutoBasalRate` and the
`AUTO_BASAL_DELIVERY` marker schema) with what an authenticated v13
response actually carries. Every count below is re-derived from the raw
captures in this pass, not quoted from the analysis scripts.

---

## 1. `markers[].type` — the vocabulary the patient payload emits

Seven types across 24 captures:

| type | count (24 captures) |
|---|---:|
| `AUTO_BASAL_DELIVERY` | 3,554 |
| `INSULIN` | 840 |
| `MEAL` | 77 |
| `AUTO_MODE_STATUS` | 28 |
| `LOW_GLUCOSE_SUSPENDED` | 26 |
| `CALIBRATION` | 6 |
| `BG_READING` | 2 |

Each marker carries `data.dataValues` (the typed fields below) and
`data.resourceValues` (display strings); a per-marker `displayTime`.
The `views[]` block is `TBD`-template on every marker observed — no
rendered values in it (consistent with `docs/05`'s chunk research: the
client renders these, the wire does not pre-render them).

## 2. `AUTO_BASAL_DELIVERY.dataValues` is exactly two fields

`{bolusAmount, maxAutoBasalRate}` on all 3,554 ticks. This confirms EK's
single-payload observation at series scale (EK saw
`{bolusAmount, maxAutoBasalRate}` on 159/159 markers): there is **no
basal-rate setting, TDD, or profile field** on the marker — `maxAutoBasalRate`
is the only ceiling value and it is a per-marker stamp.

`bolusAmount` takes **10 distinct values**, 0.025–0.250 U, every one a
multiple of 0.025 U (the reading is a float with the usual 0.02500000037
artefacts; rounded to 3 dp all ten sit on the 0.025 grid).

## 3. `INSULIN.dataValues` — the auto-correction and meal-bolus schema

Keys: `insulinType`, `programmedFastAmount`, `deliveredFastAmount`,
`activationType`, `completed`, `bolusType`. `activationType` has exactly
two values across 840 markers: **`AUTOCORRECTION`** and **`RECOMMENDED`**
(the meal boluses).

**Auto-correction dose quantum.** Across **763** `AUTOCORRECTION`
markers: **76 distinct delivered amounts, min 0.325 U, max 6.625 U, every
value a multiple of 0.025 U** (76/76). The 0.325 U floor is the smallest
delivered, not an observed threshold.

## 4. `therapyAlgorithmState` — wire values seen in the series

| field | values observed |
|---|---|
| `autoModeShieldState` | `AUTO_BASAL`, `FEATURE_OFF` |
| `autoModeReadinessState` | `NO_ACTION_REQUIRED` |
| `plgmLgsState` | `FEATURE_OFF`, `REFRACTORY_PERIOD` |

(Client chunk vocabulary is wider — `SAFE_BASAL`,
`SUSPEND_FIRED_PLGM`/`SUSPEND_FIRED_LGS`, per `docs/05` — but only the
above appear in this 24-day series.)

## 5. What this does not settle

- **`maxAutoBasalRate`'s setter** (areas CM/DV/EK/EU/EZ) stays open on this
  repo's evidence: the marker carries the ceiling's *value* per tick, never
  the setting it derives from. The offline series in the companion corpus
  finds it tracks a trailing median TDD (7–8 d, r 0.952) — that is an
  INFERRED relation on one account's data, not a vendor-published rule, and
  belongs with the open area rather than closing it.
- No authenticated *route* claim: the URL, request shape and auth are
  unchanged from `docs/06`; this log records only what the body carries.
- No clinical interpretation; values are mechanism inputs, not advice.

## Reproduce (offline)

```
cd /srv/projects/smartguard-re
python3 - <<'PY'
import json, glob
corr=[]
for f in sorted(glob.glob('raw/*.json')):
    pd=json.load(open(f))['patientData']
    for m in pd.get('markers') or []:
        dv=(m.get('data') or {}).get('dataValues') or {}
        if m['type']=='INSULIN' and dv.get('activationType')=='AUTOCORRECTION':
            a=dv.get('deliveredFastAmount')
            if a: corr.append(float(a))
print(len(corr), len(set(corr)), min(corr), max(corr),
      all(abs(c/0.025-round(c/0.025))<1e-9 for c in corr))
PY
```
→ `763 76 0.325 6.625 True`
