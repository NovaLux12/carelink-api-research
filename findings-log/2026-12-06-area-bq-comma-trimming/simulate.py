#!/usr/bin/env python3
"""Area BQ — zero-request simulation of module 1287's resolver.

ZERO REQUESTS. This script never opens a socket. It reads only the two
gitignored decompressed bodies fetched unauthenticated by area AV
(findings-log/2026-11-11-area-av-portal-device-table/probe.sh) and asserted
again by area BI. Each body's sha256 and byte length are asserted against the
committed AV/BI pins BEFORE any byte of it is parsed; the run aborts on any
mismatch.

Order of operations (fail closed):
  1. digest/size assertions for both bodies, before parsing either
  2. static assertions on module 1287 and the sensorModel -> AI call site
  3. BI's seven resolver controls, reproduced first and asserted to BI's §5
  4. comma-bearing simulations, with and without counterfactual per-item trim

Emits simulation.tsv in this directory: build, phase, case, item index,
raw item, code used, trimmed flag, lookup branch, resolved name, P result,
dropped flag. Byte offsets are 0-based from the start of the decompressed body.

Usage: python3 simulate.py [av_scratch_dir]
"""
import csv
import hashlib
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
BODIES = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, ".loop", "av-scratch")

# AV §2 / BI §1 pins. (tag, asset name, digest, byte length, designation)
BUILD = [
    ("a-hp-main", "main.fb5f8cb7eb60c4d5.js",
     "2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba",
     3397615, "A (pow, clinic)"),
    ("a-sup-main", "main.759cddab23085086.js",
     "a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954",
     3410666, "B (cua, support)"),
]

# BI §5 controls, with the values that log records. (code, name, via)
BI_CONTROLS = [
    ("SKU-78960-01", "Instinct™ Sensor", "SENSOR[whole]"),
    ("SKU-78954-01", "Instinct™ Go", "SENSOR[whole]"),
    ("SKU-7895", None, "none"),
    ("MMT-5100", "Synergy Sensor", "SENSOR[whole]"),
    ("MMT-5100JC1", "Synergy Sensor", "SENSOR[slice(0,8)]->MMT-5100"),
    ("SKU-78963-01", None, "none"),
    ("SKU-7896", None, "none"),
]

# Comma cases. These are SIMULATED INPUTS, not observed wire values.
# (case id, raw value, rationale)
COMMA_CASES = [
    ("clean-comma", "SKU-78954-01,SKU-78960-01",
     "two table keys, no spaces; both names differ so a drop is visible in P's joined string"),
    ("comma-space", "SKU-78954-01, SKU-78960-01",
     "claim's comma-plus-space form; second item carries a leading space"),
    ("trailing-space", "SKU-78954-01 ,SKU-78960-01",
     "space on the first item instead of the second"),
    ("claim-pair", "SKU-78954-01,SKU-78956-01",
     "claim issue's suggested pair; both keys name Instinct Go, so Set dedupe hides a drop"),
]

rows = []
seen = set()


def emit(build, phase, case, idx, raw, code, trimmed, via, name, result, dropped):
    rows.append([build, phase, case, idx, raw, code, trimmed, via,
                 name if name is not None else "NULL",
                 result if result is not None else "NULL", dropped])


def one(text, pattern, build, label, flags=0):
    """Assert exactly one hit and return its offset."""
    hits = [m.start() for m in re.finditer(pattern, text, flags)]
    assert len(hits) == 1, f"{build}: expected one {label}, got {len(hits)} at {hits}"
    return hits[0]


def parse_table(text, build):
    """Re-derive module 68462's four-section table, as AV's extract.sh does."""
    ids = [m.start() for m in re.finditer("68462", text)]
    assert ids, f"{build}: no module 68462"
    start = ids[-1]
    assert text[start:start + 14] == "68462:(ct,Z,r)", f"{build}: last 68462 is not the table entry"
    m = re.search(r"\}\},\d+:\(ct,Z,r\)=>", text[start:])
    assert m, f"{build}: no module end"
    mod = text[start:start + m.start()]
    sect = [(x.group(1), x.start())
            for x in re.finditer(r"[,{](PUMP|SENSOR|StandaloneCGM|InsulinDelivery):\{DEFAULT", mod)]
    assert [s for s, _ in sect] == ["PUMP", "SENSOR", "StandaloneCGM", "InsulinDelivery"], \
        f"{build}: section list moved"
    table = {}
    for i, (sec, pos) in enumerate(sect):
        end = sect[i + 1][1] if i + 1 < len(sect) else len(mod)
        for x in re.finditer(r'(?:"([^"]+)"|([A-Za-z0-9_-]+)):\{name:"(.*?)",shortName:"(.*?)"',
                             mod[pos:end]):
            key = x.group(1) or x.group(2)
            table.setdefault(sec, {})[key] = {
                "name": x.group(3).replace("\\u2122", "™"),
                "shortName": x.group(4).replace("\\u2122", "™"),
            }
    return table


def resolve_item(code, table):
    """Module 1287's P() lookup chain for one item; returns (row, via)."""
    for sec in ("SENSOR", "StandaloneCGM"):
        d = table.get(sec, {})
        if code in d:
            return d[code], f"{sec}[whole]"
        short = code[:8]
        if short in d:
            return d[short], f"{sec}[slice(0,8)]->{short}"
    return None, "none"


def display(row, dollar):
    """P maps a resolved row to B(R) when $ is true, else R.name."""
    if row is None:
        return None
    if dollar:
        features = row.get("features") or {}
        return features.get("patientDashboard") or row.get("name")
    return row.get("name")


def simulate_p(items, table, v_items=(), trim=False):
    """Re-implement P(I,H,V=[]) item-wise, including filter/dedupe/join.

    trim=True is a COUNTERFACTUAL — the shipped call site has no per-item
    trim. It is run only to classify what the missing trim costs.
    """
    if not table or items is None or len(items) == 0:
        return None, []
    dollar = any(u in table.get("StandaloneCGM", {}) for u in v_items)
    names = []
    per_item = []
    for raw in items:
        if not raw:
            continue  # P's I.filter(Boolean)
        code = raw.strip() if trim else raw
        row, via = resolve_item(code, table)
        name = display(row, dollar) if via != "none" else None
        per_item.append((raw, code, via, name))
        if name:  # .filter(Boolean) after the map
            names.append(name)
    deduped = list(dict.fromkeys(names))  # Array.from(new Set(...))
    return (", ".join(deduped) if deduped else None), per_item


# ---------------------------------------------------------------- 1. digests
raws = {}
for tag, asset, digest, size, designation in BUILD:
    path = os.path.join(BODIES, tag + ".b")
    assert os.path.exists(path), f"MISSING body {path} — no claim made"
    raw = open(path, "rb").read()
    got = hashlib.sha256(raw).hexdigest()
    assert got == digest and len(raw) == size, \
        f"{tag}: DIGEST/SIZE MOVED got {got} {len(raw)}B expected {digest} {size}B"
    print(f"PASS digest {tag}: {got} / {len(raw)} B ({asset}, {designation})")
    raws[tag] = raw
print("PASS both build digests asserted before any body byte was parsed")

for tag, asset, digest, size, designation in BUILD:
    text = raws[tag].decode("utf-8", errors="replace")

    # ------------------------------------------------------------ 2. static path
    m1287 = one(text, r"1287:\(ct,Z,r\)", tag, "module_1287_table_entry")
    assert m1287 == 53447, f"{tag}: module 1287 moved to {m1287}"
    ai_export = one(text, r"AI:\(\)=>P", tag, "resolver_export_AI")
    assert ai_export == 53483, f"{tag}: AI export moved to {ai_export}"
    # A uses (I,H,V), B uses (L,W,H) — the minified parameter names differ.
    p_at = one(text, r"function P\([A-Za-z],[A-Za-z],[A-Za-z]=\[\]\)",
               tag, "resolver_P_definition")
    assert p_at == 55574, f"{tag}: resolver P moved to {p_at}"
    slices = [m.start() for m in re.finditer(r"slice\(0,8\)", text)]
    assert slices == [55805, 55902], f"{tag}: slice offsets moved: {slices}"
    modwindow = text[m1287:m1287 + 3411]
    assert modwindow.count("slice(0,8)") == 2 and re.search(r"\w\.SENSOR", modwindow) \
        and re.search(r"\w\.StandaloneCGM", modwindow), \
        f"{tag}: resolver window lost its SENSOR/StandaloneCGM fallback chain"
    assert "PUMP" not in modwindow[2127:2550], f"{tag}: PUMP entered the P() window"

    reads = [m.start() for m in re.finditer("sensorModel", text)]
    expect_reads = {"a-hp-main": [2642371, 3296604, 3296885],
                    "a-sup-main": [2642411, 3098528, 3098809]}[tag]
    assert reads == expect_reads, f"{tag}: sensorModel reads moved: {reads}"
    ai = one(text, r"\(0,w\.AI\)", tag, "call_of_resolver_AI")
    expect_ai = {"a-hp-main": 3296556, "a-sup-main": 3098480}[tag]
    assert ai == expect_ai, f"{tag}: AI call moved to {ai}"
    arg = text[ai:ai + 150]
    assert "sensorModel" in arg and 'split(",")' in arg, \
        f"{tag}: AI call no longer takes sensorModel.split(',')"
    assert "trim(" not in arg, f"{tag}: a trim appeared on the AI argument path"
    print(f"PASS static {tag}: module 1287 @ {m1287}, P @ {p_at}, "
          f"AI call @ {ai}, sensorModel reads {reads}")

    cfg = one(text, r"Qe=>Qe\.deviceModelMapping", tag, "config_source_deviceModelMapping")
    m92582 = one(text, r"92582:\(ct,Z,r\)", tag, "module_92582_table_entry")
    assert m92582 < cfg < ai, f"{tag}: config selector not inside module 92582"

    table = parse_table(text, tag)
    assert len(table["SENSOR"]) >= 5, f"{tag}: table too small"
    assert table["SENSOR"]["SKU-78954-01"]["name"] == "Instinct™ Go"
    assert table["SENSOR"]["SKU-78960-01"]["name"] == "Instinct™ Sensor"
    print(f"PASS table {tag}: SENSOR={len(table['SENSOR'])} rows re-derived")

    # ------------------------------------------------- 3. BI controls, FIRST
    for code, want_name, want_via in BI_CONTROLS:
        row, via = resolve_item(code, table)
        got_name = display(row, False) if via != "none" else None
        assert got_name == want_name and via == want_via, \
            f"{tag}: BI control {code} moved: {(got_name, via)} != {(want_name, want_via)}"
        emit(tag, "BI-control", "bi:" + code, 0, code, code, "n/a", via,
             got_name, got_name, 0 if got_name else 1)
    print(f"PASS {tag}: 7/7 BI controls reproduced before the comma cases")

    # --------------------------------------------------------- 4. comma cases
    for case, raw, why in COMMA_CASES:
        items = raw.split(",")  # exactly the shipped AI argument expression
        for trim in (False, True):
            result, per_item = simulate_p(items, table, v_items=[], trim=trim)
            label = "shipped-no-item-trim" if not trim else "counterfactual-item-trim"
            emitted = []
            dropped = 0
            for idx, (bitem, code, via, name) in enumerate(per_item):
                d = 1 if name is None else 0
                dropped += d
                emit(tag, label, case, idx, bitem, code, trim, via, name, result, d)
                emitted.append(f"{bitem!r}->{via}:{name if name is not None else 'NULL'}")
            emit(tag, label, case, "SUMMARY", raw, "n/a", trim, "P", result,
                 result, dropped)
            print(f"  {tag} {case:15s} {label:24s} P={result!r} dropped={dropped}"
                  f"  [{' | '.join(emitted)}]")
        print(f"    rationale: {why}")

    # Assertions: the comma-plus-space hazard is real as shipped, and the
    # counterfactual trim retires it. Fail closed if either moves.
    r_ns, _ = simulate_p("SKU-78954-01, SKU-78960-01".split(","), table)
    r_s, _ = simulate_p("SKU-78954-01,SKU-78960-01".split(","), table)
    r_t, _ = simulate_p("SKU-78954-01, SKU-78960-01".split(","), table, trim=True)
    assert r_ns == "Instinct™ Go" and r_s == "Instinct™ Go, Instinct™ Sensor" \
        and r_t == "Instinct™ Go, Instinct™ Sensor", \
        f"{tag}: comma verdict moved: {r_ns!r} / {r_s!r} / {r_t!r}"
    seen.add(tag)

assert seen == {t for t, _, _, _, _ in BUILD}

with open(os.path.join(HERE, "simulation.tsv"), "w", newline="") as f:
    w = csv.writer(f, delimiter="\t")
    w.writerow(["build", "phase", "case", "item_index", "raw_item", "code_used",
                "item_trimmed", "lookup_branch", "resolved_name", "P_result",
                "code_dropped"])
    w.writerows(rows)
print(f"PASS {len(rows)} simulation rows -> simulation.tsv")
