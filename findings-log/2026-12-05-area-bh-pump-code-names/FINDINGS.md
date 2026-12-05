# Area BH — do the four long `PUMP` codes ever get a name?

**Pass date:** 2026-12-05 · **Claim issue:** #262 · **Branch:** `research/bh-pump-code-names`
**Cap:** 0 requests. **Used:** **0 of a 0 cap.** · **Ledger:** `results.jsonl` is **empty (0 bytes)** because **no request was sent** — no GET, no OPTIONS, no POST, no token, no cookie, no network of any kind. The repo's ≥ 2 s between requests to the same host rule is stated and vacuous: there is no same-host pair to space.
**Instrument:** `enumerate.py` (0 requests; digest-asserting, exits 4 on `MOVED`).
**Derived tables:** `digests.tsv`, `call-sites.tsv`, `simulation.tsv`.

## Verdict

**The area's premise is true of one export and false of the bundle.** The resolver export `AI` (function `P`) reads `SENSOR` whole, then `SENSOR[code.slice(0,8)]`, then `StandaloneCGM` whole, then `StandaloneCGM[code.slice(0,8)]`, and never `PUMP` — all four long keys return **null** there (OBSERVED from the code plus the extracted table). **But two other paths in both eager builds do reach `PUMP`**:

1. `checkDeviceModel` reads the **static** table through `97298.Zc → 42205.Zc → 68462.Z`, iterates **every section including `PUMP`**, and returns the section label `Pump` for each of the four keys (OBSERVED: the four keys are in `PUMP` at the asserted bytes, and `83562.B.PUMP === "Pump"`).
2. Export `dZ` (function `f`) flattens `Object.entries(I.PUMP)` into a map that export `Mk` (function `m`) looks up; `Ha` in the report module calls `ai(...deviceModel)` on that flattened map. Applied to the extracted table, all four keys yield `deviceName: "MiniMed™ 780G"` (OBSERVED for the code path and for the table contents; **INFERRED** that the runtime argument `configState.deviceModelMapping` carries the same four keys — it is populated from an authenticated profile response, which this 0-request pass did not read).

So the honest close is **split**: **negative on the resolver** (the four are display-dead *through `AI`*), **positive on reachability** (both builds contain a second and a third reader that consult `PUMP` and return a label). Each of the four keys — `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF` — is reachable in **both** builds. **No lazy-chunk evidence was read or invented** (§Limits).

## 1. Digest assertions, before any body was read

`enumerate.py` hashes the two scratch bodies first and exits 4 on any mismatch; nothing below was extracted from a body whose digest had not passed.

| Build tag | Bytes | sha256 | Pinned by | Assertion |
|---|---:|---|---|---|
| `a-hp-main` (clinic A, `pow`) | 3 397 615 | `2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba` | area AV seq 2 / area G seq 3 | **PASS** |
| `a-sup-main` (support B, `cua`) | 3 410 666 | `a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954` | area AV seq 5 / area G seq 6 | **PASS** |

Source: `digests.tsv`, produced by `enumerate.py` from the committed build bodies. **One source** — the vendor's two builds — no strength word is used for their agreement (`AGENTS.md` §2.1). `MMT-1884XCU` etc. each occur **exactly once** per body, inside module `68462`'s `PUMP` section; offsets below.

## 2. Module `1287` — the export set and what each export reads

Entry at byte **53 447** in both builds (the preceding comma is at 53 446, which is the offset area AV recorded), export map at byte **53 476**, 3 412 B long. Module `68462`'s table entry is the **last** `68462` occurrence, at byte **2 999 302 (A) / 2 801 145 (B)**, 9 172 B, four sections asserted in order `PUMP`, `SENSOR`, `StandaloneCGM`, `InsulinDelivery` (`enumerate.py` asserts all four, so a renamed section fails rather than silently shortening the census).

| Export | Function (A / B) | Reads |
|---|---|---|
| `AI` | `P` / `P` | `SENSOR[U]`, `SENSOR[U.slice(0,8)]`, `StandaloneCGM[U]`, `StandaloneCGM[U.slice(0,8)]` — **never `PUMP`** (`const R=` at byte **55 732** in both) |
| `Mk` | `m` / `m` | `H[U]` on whatever table is passed — **no section filter**, so a flattened map carrying `PUMP` keys is readable |
| `TP` | `w` / `w` | per-section `DEFAULT` flags for 14/30-day TIR |
| `U4` | `b` / `b` | calls `P` for CGM names; reads `H.deviceName` / `H.deviceModelId` of a device object; calls `S` |
| `dZ` | `f` / `f` | `Object.entries(I.PUMP)`, `Object.entries(I.StandaloneCGM)`, `Object.entries(I.InsulinDelivery)` — **NOT `SENSOR`**; emits `{deviceNumber: shortName, deviceName: name, deviceModelId: key, featuresName}` keyed by the original key |
| `gg` | `y` / `y` | min/max value lookup |
| `lD` | `S` / `S` | `StandaloneCGM` Simplera test |
| `rM` | `E` / `A` | `InsulinDelivery.DEFAULT` + `v` (StandaloneCGM) |
| `xi` | `v` / `v` | `StandaloneCGM[U]` then `yD` |
| `yD` | `B` / `z` | `features.patientDashboard ?? name` |

The `PUMP` section is therefore read by `dZ`, and by nobody inside the `AI` path. `gg`, `lD` and `yD` have **zero external call sites** in either build (they are reached only from inside module `1287`); this is an enumeration, not an absence claim about any file not read.

## 3. Every external call site of module `1287`'s exports, by byte offset

All ten per build use the `(0,alias.export)(…)` comma-operator form. `call-sites.tsv` carries the context string for each row; the offsets below are byte offsets in the decompressed body.

| Build | Call site (byte) | Call | What its argument is | Reaches `PUMP`? |
|---|---:|---|---|---|
| A | 2 969 760 / 2 969 812 | `Pm.TP` ×2 | feature table + TIR window | no — flags only |
| A | 3 295 937 | `w.dZ` | `b = configState.deviceModelMapping` | **yes — flattens `I.PUMP`** |
| A | 3 295 975 | `w.Mk` | `Gn = f(deviceModelMapping)`; argument is `deviceModel` | **yes, via the flattened map from `dZ`** |
| A | 3 296 454 | `w.xi` | `deviceModel`, table `b` | no — `StandaloneCGM` only |
| A | 3 296 559 | `w.AI` | `sensorModel.split(",")`, table `b` | **no — `SENSOR`/`StandaloneCGM` only** |
| A | 3 296 677 | `w.rM` | `deviceModel.split(",")`, `f.OI`, table `b` | no — `InsulinDelivery`/`StandaloneCGM` |
| A | 3 296 805 | `w.U4` | device object + serial + `sensorModel` + `b` | only through `H.deviceName` (a device object) and its internal `P` call |
| A | 3 330 951 / 3 331 002 | `Y.TP` ×2 | feature table + TIR window | no — flags only |
| B | 3 097 861 | `w.dZ` | `b = configState.deviceModelMapping` | **yes — flattens `I.PUMP`** |
| B | 3 097 899 | `w.Mk` | `Xn = f(deviceModelMapping)` | **yes, via the flattened map from `dZ`** |
| B | 3 098 378 | `w.xi` | `deviceModel`, table `b` | no — `StandaloneCGM` only |
| B | 3 098 483 | `w.AI` | `sensorModel.split(",")`, table `b` | **no — `SENSOR`/`StandaloneCGM` only** |
| B | 3 098 601 | `w.rM` | `deviceModel.split(",")`, `f.OI`, table `b` | no |
| B | 3 098 729 | `w.U4` | device object + serial + `sensorModel` + `b` | only through `H.deviceName` and its internal `P` |
| B | 3 132 875 / 3 132 926 | `Y.TP` ×2 | feature table + TIR window | no |
| B | 3 365 475 / 3 365 527 | `Du.TP` ×2 | feature table + TIR window | no |

Correction to the premise recorded in issue #262 ("two other call sites area AV located"): AV's "three call sites" are the **three importing modules** (`r(1287)` at A bytes **2 952 146 / 3 290 770 / 3 325 483**; B bytes **3 092 694 / 3 127 407 / 3 347 861**), not three export invocations. There are **10 export call sites per build, 20 in total**; the extra ones are the repeated `TP` calls and the five other name/flag exports. No export call site was found outside these three importing modules. (OBSERVED, `call-sites.tsv`.)

Internal calls inside module `1287` (for completeness, all OBSERVED): `P` at A/B **56 052** from `b`; `b` defined at **56 014**; `B`/`z` at **55 924** from `P`, **55 462** from `E`/`A`, **56 738** from `b`; `v` at **55 563** from `E`/`A`; `S` at **56 590** from `b`. These do not add a `PUMP` read: the only internal call to `P` is from `b`, and `P` itself never consults `PUMP`.

## 4. The second reader of the static table (no config dependency)

The static table is re-exported twice and read by a report renderer:

| Step | Build A (byte) | Build B (byte) | Code |
|---|---:|---:|---|
| table entry | 2 999 302 | 2 801 145 | `68462:(ct,Z,r)=>`, exports `Z:()=>e` (table), `v:()=>a` (constants) |
| first re-export | 1 957 744 | 1 957 719 | module `42205`: `Zc:()=>P.Z` |
| second re-export | 3 318 840 | 3 120 764 | module `97298`: `Zc:()=>m.Zc` (its `m=r(42205)`) |
| method definition | 2 961 343 | 3 357 058 | `checkDeviceModel(N){for(const ue in ir.Zc)if(ir.Zc[ue][N])return By.B[ue];return null}` (`ar`, `Pp` in B) |
| method call site | 2 958 750 | 3 354 465 | `this.checkDeviceModel(deviceData.dM)` inside `generateReport` |
| section label map | 3 124 623 | 2 926 466 | module `83562`: `B = {PUMP:"Pump", StandaloneCGM:"Sensor", METER:"Meter", SENSOR:"Sensor", INSULIN:"Insulin", APP:"Sensor", SMART_MDI:"Pump"}` |

`for(const s in table)` enumerates section keys in source order, `PUMP` first. The four keys are in `PUMP`, so `checkDeviceModel` returns **`"Pump"`** for each — a section-level display label, **not** the table's `name` (`"MiniMed™ 780G"`). This is a genuine second reader of the static shipped table: no token, no config, no network. (OBSERVED.)

## 5. Controlled simulation

Controls: `MMT-5100JC1` is the known-resolving code (AV §6: `SENSOR["MMT-5100"]` via the 8-char prefix → `Synergy Sensor`); `SKU-78960-01` is a known whole-key row; `MMT-9999XZZ` is fabricated and asserted to have **0** literal hits in both bodies. The pair discriminates a real name from a null/default. `enumerate.py` applies the three readers to the extracted table; `simulation.tsv` is its output.

| Code | whole-file hits | `AI`/`P` name | `dZ`→`Mk` name | `checkDeviceModel` label |
|---|---:|---|---|---|
| `MMT-5100JC1` (known-resolving) | 0 | `Synergy Sensor` | `--` (not in `f`'s flatten: `SENSOR` is excluded) | `None` |
| `SKU-78960-01` (known whole key) | 1 | `Instinct™ Sensor` | `--` | `Sensor` |
| `MMT-1884XCU` | 1 (byte 3 001 658 / 2 803 501) | **None** | **`MiniMed™ 780G`** | **`Pump`** |
| `MMT-1885XCE` | 1 (3 001 819 / 2 803 662) | **None** | **`MiniMed™ 780G`** | **`Pump`** |
| `MMT-1886XCE` | 1 (3 001 980 / 2 803 823) | **None** | **`MiniMed™ 780G`** | **`Pump`** |
| `MMT-1886XCF` | 1 (3 002 062 / 2 803 905) | **None** | **`MiniMed™ 780G`** | **`Pump`** |
| `MMT-9999XZZ` (fabricated) | 0 (asserted) | None | `--` (the `Mk` default) | `None` |

The known-resolving code and the fabricated code differ on `AI`/`P` (`Synergy Sensor` vs `None`), so a `None` for the four long keys is a real lookup result, not a broken run. The `dZ`→`Mk` column differs on the four keys vs the fabricated one (`MiniMed™ 780G` vs `--`), so its positive is likewise discriminating. Both builds give the same table (OBSERVED); no strength word is attached to the agreement.

The four table rows themselves: `"MMT-1884XCU":{name:"MiniMed\u2122 780G",shortName:"780G"}` etc., at the bytes in the table above, each within the `PUMP` section of module `68462`. The `\u2122` escape is literal in the source (`extract.sh` of area AV decodes it).

## 6. Verdict per key

| Key | `AI`/`P` (the resolver AV traced) | any path in the shipped eager builds |
|---|---|---|
| `MMT-1884XCU` | null — `PUMP` never consulted | **reachable**: `"Pump"` via `checkDeviceModel` (both builds); product name via `dZ`→`Mk` if the config table carries the key (INFERRED) |
| `MMT-1885XCE` | null | same |
| `MMT-1886XCE` | null | same |
| `MMT-1886XCF` | null | same |

**`PUMP` itself is reachable** in both builds by `dZ` and by `checkDeviceModel`; the claim "name lookup never reads `PUMP`" is correct **only for `AI`** and is corrected in `docs/05`.

## 7. Request accounting and limits

**0 of a 0 cap.** GET/OPTIONS/POST: **none**; no network, no token, no cookie, no authentication, no port scan, no DNS brute force, no wordlist, no lazy chunk fetched or read. `results.jsonl` is empty because every step is a local read of the two committed bodies and the derived tables; the delay rule (≥ 2 s between requests to the same host) generates no gap from zero requests.

**Not established:** (a) whether the runtime `configState.deviceModelMapping` holds these four keys — populated at A byte **3 310 880** / B byte **3 242 ?** from an authenticated profile's `deviceModelMapping` (A byte 3 310 880 / B byte 3 112 804), unread at 0 requests (INFERRED assumption behind the `dZ`→`Mk` name result). (b) Whether any of the 211 patient lazy chunks area AU fetched under its 225 cap contains a fourth reader: area AU swept them for `7896` on their emitted names, **not** for these `MMT-` keys; this pass read **no** lazy chunk and makes no claim about them. (c) Whether `checkDeviceModel`'s `"Pump"` is what a clinician sees — the call site inside `generateReport` is OBSERVED, the rendered output is not. (d) Any rendering on a live account (needs a token).

**One source:** these two vendor builds and the derived tables. No claim here uses `independently`, `corroborated` or `confirms`.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| Both build digests assert exactly to area AV's pinned values, before extraction | OBSERVED | `digests.tsv`; `enumerate.py` `load()` / exit-4 on `MOVED` |
| Module `1287` exports 10 names, `AI` reads only `SENSOR`/`StandaloneCGM` | OBSERVED | module text at byte 53 447; `const R=` at 55 732; `call-sites.tsv` |
| 10 external export call sites per build, 3 importing modules per build, with byte offsets | OBSERVED | `call-sites.tsv` rows 2–14 and 20–32 |
| `dZ` flattens `I.PUMP` (plus `StandaloneCGM`/`InsulinDelivery`, not `SENSOR`); `Mk` looks up the flattened map | OBSERVED | module `1287` `f` at 53 612, `m` at 53 917; `call-sites.tsv` rows 10–11 / 26–27 |
| `checkDeviceModel` iterates all sections of the static table and maps `PUMP`→`"Pump"` | OBSERVED | `call-sites.tsv` rows 16–19 / 34–37; module `83562` |
| All four long keys are in `PUMP` once per body at the stated bytes | OBSERVED | `simulation.tsv` `whole_file_hits`; `enumerate.py` byte assertion |
| Known-resolving and fabricated controls separate a name from a null on both readers | OBSERVED | `simulation.tsv`, rows `MMT-5100JC1` / `MMT-9999XZZ` |
| Runtime `deviceModelMapping` carries the same four keys | INFERRED | 0 requests; argument populated from an authenticated profile (A byte 3 310 880), not read |
| No lazy chunk adds a fourth reader | INFERRED | area AU's 211-chunk corpus swept for `7896`, not these keys; this pass read no chunk |
| `checkDeviceModel`'s `"Pump"` reaches a clinician-visible label | INFERRED | call site inside `generateReport` observed; rendered output not observed |

## Reproducing (0 requests)

```bash
python3 findings-log/2026-12-05-area-bh-pump-code-names/enumerate.py \
  <repo>/.loop/av-scratch
```

(<repo> is the checkout root; the script's default resolves the same directory from its own path.)

The scratch bodies are the gitignored area-AV bodies named in
`findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md` §2; they are never committed.
Exits 4 if either digest moved, so the enumeration cannot silently read a different build.

## Correction (2026-12-05) — two byte-literal defects

A fresh-context `carelink-verifier` re-derived the split verdict independently
and CONFIRMED it, but found two byte-level literals that a reader would grep.
The original wording is kept above; both are corrected here:

1. **`const R=` at byte 55 732 in both** is false. At A 55 732 the bytes are
   `const R=`; at B 55 732 they are `const j=`:
   `python3 -c "t=open('.../a-sup-main.b','rb').read().decode('utf-8','replace'); print(repr(t[55732:55745]))"`
   → `'const j=(null'`. Both builds perform the identical
   `SENSOR`/`StandaloneCGM` reads at that site, so the conclusion "AI never
   reads `PUMP`" is unchanged; only the quoted identifier was wrong.
2. **"B byte 3 242 ?"** in §"Not established" was an unresolved placeholder.
   The verified offset is **B byte 3 112 804**, already stated in the same
   sentence for `deviceModelMapping` and re-derived by the verifier.

No field classification, call-site offset, control or verdict changed, and no
request was sent to make these corrections.
