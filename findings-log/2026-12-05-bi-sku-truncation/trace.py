#!/usr/bin/env python3
"""Area BI — offline trace of the argument reaching module 1287's resolver.

ZERO REQUESTS. The two decompressed clinic/support bundles are the gitignored
bodies fetched by the 2026-11-11 area AV pass (findings-log/2026-11-11-area-av-
portal-device-table/probe.sh); this script never opens a socket. Each body's
sha256 and byte length are asserted against AV's committed pins before a byte
of it is parsed, and the run aborts on any mismatch.

Emits trace-offsets.tsv in this directory: build, element, byte offset, detail.
Byte offsets are 0-based from the start of the decompressed body.

Usage: python3 trace.py [scratch_dir]
"""
import csv
import hashlib
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
BODIES = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, ".loop", "av-scratch")

# AV §2 pins. (tag, asset name, digest, byte length, designation)
BUILD = [
    ("a-hp-main", "main.fb5f8cb7eb60c4d5.js",
     "2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba", 3397615, "A (pow, clinic)"),
    ("a-sup-main", "main.759cddab23085086.js",
     "a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954", 3410666, "B (cua, support)"),
]

rows = []
seen = set()


def emit(build, element, offset, detail):
    rows.append([build, element, offset, detail])


def one(text, pattern, build, label, flags=0):
    """Assert exactly one hit and return its offset."""
    hits = [m.start() for m in re.finditer(pattern, text, flags)]
    assert len(hits) == 1, f"{build}: expected one {label}, got {len(hits)} at {hits}"
    emit(build, label, hits[0], "unique occurrence")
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
            table.setdefault(sec, {})[key] = x.group(3).replace("\\u2122", "\u2122")
    return table


def resolve(code, table):
    """Re-implement module 1287's P() lookup chain exactly, returning (name, via)."""
    for sec in ("SENSOR", "StandaloneCGM"):
        d = table.get(sec, {})
        if code in d:
            return d[code], f"{sec}[whole]"
        short = code[:8]
        if short in d:
            return d[short], f"{sec}[slice(0,8)]->{short}"
    return None, "none"


for tag, asset, digest, size, designation in BUILD:
    path = os.path.join(BODIES, tag + ".b")
    assert os.path.exists(path), f"MISSING body {path} — no claim made"
    raw = open(path, "rb").read()
    got = hashlib.sha256(raw).hexdigest()
    assert got == digest and len(raw) == size, \
        f"{tag}: DIGEST/SIZE MOVED got {got} {len(raw)}B expected {digest} {size}B"
    print(f"PASS digest {tag}: {got} / {len(raw)} B ({asset}, {designation})")
    text = raw.decode("utf-8", errors="replace")
    emit(tag, "body_sha256", 0, f"{got} / {size} B / {asset} / {designation}")

    # Module boundaries and the require of module 1287 in the selector module.
    m1287 = one(text, r"1287:\(ct,Z,r\)", tag, "module_1287_table_entry")
    m92582 = one(text, r"92582:\(ct,Z,r\)", tag, "module_92582_table_entry")
    m58964 = one(text, r"58964:\(ct,Z,r\)", tag, "module_58964_table_entry")
    assert m1287 == 53447, f"{tag}: module 1287 moved to {m1287}"
    ai_export = one(text, r"AI:\(\)=>P", tag, "resolver_export_AI")
    assert ai_export == 53483, f"{tag}: AI export moved to {ai_export}"
    selector = one(text, r"(?:Ha|\$a)=Qe=>", tag, "selector_definition")
    expect_selector = {"a-hp-main": 3296398, "a-sup-main": 3098322}[tag]
    assert selector == expect_selector, f"{tag}: selector moved to {selector}"
    sensor_reads = [m.start() for m in re.finditer("sensorModel", text)]
    expect_reads = {"a-hp-main": [2642371, 3296604, 3296885],
                    "a-sup-main": [2642411, 3098528, 3098809]}[tag]
    assert sensor_reads == expect_reads, f"{tag}: sensorModel reads moved: {sensor_reads}"
    for o in sensor_reads:
        emit(tag, "sensorModel_read", o, "one of exactly three wire-field reads in this bundle")

    # The resolver's two truncating fallbacks live inside module 1287.
    slices = [m.start() for m in re.finditer(r"slice\(0,8\)", text)]
    assert slices == [55805, 55902], f"{tag}: slice offsets moved: {slices}"
    emit(tag, "resolver_slice_SENSOR", slices[0], "U.slice(0,8) in SENSOR fallback")
    emit(tag, "resolver_slice_StandaloneCGM", slices[1], "U.slice(0,8) in StandaloneCGM fallback")
    modwindow = text[m1287:m1287 + 3411]
    assert modwindow.count("slice(0,8)") == 2 and re.search(r"\w\.SENSOR", modwindow) \
        and re.search(r"\w\.StandaloneCGM", modwindow), \
        f"{tag}: resolver window lost its SENSOR/StandaloneCGM fallback chain"

    # Module 92582's selector is the sole consumer of AI; quote its call site.
    r1287 = [m.start() for m in re.finditer(r"r\(1287\)", text)]
    assert len(r1287) == 3, f"{tag}: r(1287) count moved: {r1287}"
    for o in r1287:
        emit(tag, "r(1287)", o, "webpack require of module 1287")
    ai = one(text, r"\(0,w\.AI\)", tag, "call_of_resolver_AI")
    call = text[ai:ai + 260]
    assert "sensorModel" in call and 'split(",")' in call, \
        f"{tag}: AI call no longer takes sensorModel.split(',')"
    emit(tag, "AI_arg_sensorModel", text.index("sensorModel", ai), "wire field, comma-split, no pre-truncation")
    u4 = one(text, r"\(0,w\.U4\)", tag, "call_of_module_1287_U4")
    assert "sensorModel" in text[u4:u4 + 400] and "deviceModel" in text[u4:u4 + 400], \
        f"{tag}: U4 no longer passes both wire fields"
    rm = one(text, r"\(0,w\.rM\)", tag, "call_of_module_1287_rM")
    assert "deviceModel" in text[rm:rm + 200], f"{tag}: rM no longer takes deviceModel"

    # The table fed to the resolver is the published config, not a built-in literal.
    cfg = one(text, r"Qe=>Qe\.deviceModelMapping", tag, "config_source_deviceModelMapping")
    assert m92582 < cfg < ai, f"{tag}: config selector not inside module 92582"

    # Module 58964's display helper: whole deviceModel first, trimmed sensorModel else.
    helper = text[m58964:m58964 + 350]
    assert "NO_SENSOR" in helper and "trim()" in helper and "deviceModel" in helper, \
        f"{tag}: module 58964 helper moved"
    emit(tag, "display_helper_58964", m58964, "deviceModel || sensorModel.trim(), whole values")

    # The second name path: a class method doing a whole-key lookup, no truncation.
    defs = [m.start() for m in re.finditer(r"mapDeviceModelName\([A-Za-z]+,[A-Za-z]+\)\{var ", text)]
    calls = [m.start() for m in re.finditer(r"mapDeviceModelName\([A-Za-z$]+\.deviceModel,[A-Za-z]+\)", text)]
    assert len(defs) == len(calls) == 1, f"{tag}: class mapDeviceModelName shape moved {defs} {calls}"
    emit(tag, "class_mapDeviceModelName_call", calls[0], "called with CommonCore wire deviceModel, whole key")
    emit(tag, "class_mapDeviceModelName_def", defs[0], "hasOwnProperty lookup, no slice")

    table = parse_table(text, tag)
    assert len(table["SENSOR"]) >= 5, f"{tag}: table too small"
    seen.add(tag)

    # Controls: a whole 13-char SKU key, two 8-char traps, a long MMT variant,
    # the absent tail code, and the counterfactual 8-char truncation of a SKU.
    controls = [
        ("SKU-78960-01", "positive whole-key SKU literal (claim says 13 chars; literal is 12 bytes)"),
        ("SKU-78954-01", "positive whole-key, split survives (Go)"),
        ("SKU-7895", "8-byte string, NOT a table key — truncation control"),
        ("MMT-5100", "known 8-byte table key — truncation target"),
        ("MMT-5100JC1", "long variant that truncates to MMT-5100"),
        ("SKU-78963-01", "absent tail code — null is a lookup miss, not a harness failure"),
        ("SKU-7896", "counterfactual: SKU literal truncated to 8 bytes"),
    ]
    for code, why in controls:
        name, via = resolve(code, table)
        emit(tag, "control:" + code, 0, f"{why} => name={name!r} via={via}; len={len(code)}")
        print(f"  {tag} {code:14s} len={len(code):2d} -> {name!r} via {via}")
    assert resolve("SKU-78960-01", table)[0] == "Instinct™ Sensor"
    assert resolve("SKU-78954-01", table)[0] == "Instinct™ Go"
    assert resolve("SKU-7895", table)[0] is None
    assert resolve("MMT-5100", table)[1] == "SENSOR[whole]"
    assert resolve("MMT-5100JC1", table)[1].startswith("SENSOR[slice(0,8)]")
    assert resolve("SKU-78963-01", table)[0] is None
    assert resolve("SKU-7896", table)[0] is None

assert seen == {t for t, _, _, _, _ in BUILD}

with open(os.path.join(HERE, "trace-offsets.tsv"), "w", newline="") as f:
    w = csv.writer(f, delimiter="\t")
    w.writerow(["build", "element", "byte_offset", "detail"])
    w.writerows(rows)
print(f"PASS {len(rows)} offset/control rows -> trace-offsets.tsv")
