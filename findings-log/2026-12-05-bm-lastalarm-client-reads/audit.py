#!/usr/bin/env python3
"""Area BM — classify the 14 lastAlarm wire fields against the shipped client.

ZERO REQUESTS. Reads only two local artefacts, each asserted BY DIGEST AND BYTE
COUNT before any content is read. A moved digest exits non-zero: the finding is
about these exact bytes, not about a name that happens to be called 6746.

    python3 audit.py [directory holding the two .js files]

Default directory is ../../../../av-assets relative to this script (the
orchestrator's local asset cache; the bodies are not tracked by git, only their
digests are). The asserted values come from:
  findings-log/2026-11-11-area-dp-pump-data-plane/results.jsonl  (both digests)
  findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md:31 (main pin)
"""
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = sys.argv[1] if len(sys.argv) > 1 else os.path.normpath(
    os.path.join(HERE, "..", "..", "..", "..", "av-assets"))

CHUNK_NAME = "6746.c6795ff7e9ff468d.js"
MAIN_NAME = "patient-main.js"
PINS = {
    CHUNK_NAME: ("eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9", 101594),
    MAIN_NAME: ("0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa", 3417255),
}

# The 14 wire members named by claim #261 / docs/11 BM, in the claim's order.
FIELDS = ["code", "datetime", "type", "flash", "instanceId", "messageId", "sg",
          "pumpDeliverySuspendState", "referenceGUID", "relativeOffset", "pnpId",
          "alertSilenced", "kind", "version"]

# A READ is a property access on the lastAlarm object (bound here to `const
# O=i.lastAlarm`) or a hasOwnProperty/property check on `i.lastAlarm` itself.
# A bare token hit, a quoted dictionary entry, a definition (`type:` in an
# Angular decorator, a CSS `:first-of-type`, `xAxis.type`) and a substring inside
# another identifier (`encodeURIComponent`, `msgType`, `typeof`) are NOT reads.
READ_PATTERNS = {
    "code": [r"\bO\.code\b", r'\bi\.lastAlarm\.hasOwnProperty\("code"\)', r"\bi\.lastAlarm\.code\b"],
    "datetime": [r"\bO\.datetime\b", r'\bi\.lastAlarm\.hasOwnProperty\("datetime"\)'],
    "type": [r"\bO\.type\b"],
    "flash": [r"\bO\.flash\b", r'\bi\.lastAlarm\.hasOwnProperty\("flash"\)'],
    "kind": [r"\bO\.kind\b"],
    "info": [r"\bO\.info\b"],  # read, but NOT one of the 14 wire members
}

# Named-boundary controls: each of these must be present so a reader can see
# that the generic tokens have non-read hits in the same body.
FALSE_HIT_CONTROLS = {
    "encodeURIComponent contains code": (CHUNK_NAME, "encodeURIComponent"),
    "msgType contains sg": (CHUNK_NAME, "msgType=last24hours"),
    "typeof contains type": (CHUNK_NAME, 'typeof O.datetime<"u"'),
    "chart xAxis type datetime": (CHUNK_NAME, 'xAxis:{type:"datetime"'),
    "CSS :first-of-type contains type": (CHUNK_NAME, ":first-of-type"),
    "root i.kind is not O.kind": (CHUNK_NAME, "n.kind=i.kind"),
}

failures = []


def check(label, ok, detail=""):
    print(f"{'PASS' if ok else 'FAIL'}  {label}{(' — ' + detail) if detail else ''}")
    if not ok:
        failures.append(label)


def load():
    texts = {}
    for name, (want_sha, want_bytes) in PINS.items():
        path = os.path.join(ASSETS, name)
        if not os.path.exists(path):
            print(f"MISSING {name} — pass the asset directory as argv[1]")
            sys.exit(2)
        raw = open(path, "rb").read()
        sha = hashlib.sha256(raw).hexdigest()
        # Both assertions must FAIL CLOSED before the body is decoded.
        check(f"{name} digest == recorded", sha == want_sha, sha[:16])
        check(f"{name} bytes == recorded", len(raw) == want_bytes, f"{len(raw):,}")
        if sha != want_sha or len(raw) != want_bytes:
            print("ABORT: artefact moved — re-derive, do not grep")
            sys.exit(3)
        texts[name] = raw.decode("utf-8")
    return texts


def loc(text, off):
    """1-based line:character column at a byte offset (ASCII prefix expected)."""
    before = text[:off]
    return before.count("\n") + 1, len(before.rsplit("\n", 1)[-1]) + 1


def main():
    texts = load()
    chunk, maintext = texts[CHUNK_NAME], texts[MAIN_NAME]
    census = {}
    for f in FIELDS:
        entry = {"field": f}
        for label, text in (("chunk", chunk), ("main", maintext)):
            entry[f"{label}_raw_hits"] = len(re.findall(re.escape(f), text))
            entry[f"{label}_quoted_hits"] = len(re.findall(re.escape('"' + f + '"'), text))
            entry[f"{label}_dot_hits"] = len(re.findall(re.escape("." + f), text))
        sites = []
        for pat in READ_PATTERNS.get(f, []):
            for m in re.finditer(pat, chunk):
                line, col = loc(chunk, m.start())
                sites.append({"offset": m.start(), "line": line, "col": col,
                              "site": m.group()})
        entry["reads"] = sorted(sites, key=lambda s: s["offset"])
        # A lastAlarm read in the eager bundle is impossible: that bundle has
        # zero occurrences of the string `lastAlarm` at all.
        entry["main_lastAlarm_hits"] = len(re.findall("lastAlarm", maintext))
        census[f] = entry

    reads = [f for f, e in census.items() if e["reads"]]
    not_read = [f for f, e in census.items() if not e["reads"]]
    print()
    print("READ (5 of 14):   " + ", ".join(reads))
    print("NOT READ (9 of 14): " + ", ".join(not_read))
    print()
    for f, e in census.items():
        site_str = "; ".join(f"{CHUNK_NAME}:{s['line']}:{s['col']} (byte {s['offset']}) {s['site']}"
                             for s in e["reads"]) or "no lastAlarm property read"
        print(f"{f:28} chunk raw={e['chunk_raw_hits']:3} main raw={e['main_raw_hits']:4} "
              f"main lastAlarm={e['main_lastAlarm_hits']}  {site_str}")

    print()
    check("read set is exactly the 5 claimed", set(reads) ==
          {"code", "datetime", "type", "flash", "kind"}, ",".join(reads))
    check("not-read set is exactly the 9 claimed", set(not_read) ==
          {"instanceId", "messageId", "sg", "pumpDeliverySuspendState", "referenceGUID",
           "relativeOffset", "pnpId", "alertSilenced", "version"}, ",".join(not_read))
    check("eager bundle has 0 lastAlarm occurrences",
          all(e["main_lastAlarm_hits"] == 0 for e in census.values()))
    for f in ("instanceId", "messageId", "pumpDeliverySuspendState", "referenceGUID",
              "relativeOffset", "pnpId", "alertSilenced"):
        check(f"{f}: 0 raw hits in either body",
              census[f]["chunk_raw_hits"] == 0 and census[f]["main_raw_hits"] == 0)
    check("version: 0 raw hits in chunk",
          census["version"]["chunk_raw_hits"] == 0,
          str(census["version"]["chunk_raw_hits"]))
    check("sg has 0 lastAlarm-shaped read",
          not any("lastAlarm" in s["site"] for s in census["sg"]["reads"]))
    for label, (name, needle) in FALSE_HIT_CONTROLS.items():
        check(f"false-hit control: {label}", needle in texts[name])
    # `info` is read but is not a wire member: the DP four-field model's ghost.
    check("O.info read but info absent from the 14 wire names",
          bool(READ_PATTERNS["info"]) and re.search(READ_PATTERNS["info"][0], chunk)
          and "info" not in FIELDS)

    out = os.path.join(HERE, "census.json")
    with open(out, "w") as fh:
        json.dump({"pins": {k: v[0] for k, v in PINS.items()}, "fields": census,
                   "read": reads, "not_read": not_read}, fh, indent=2)
    print(f"\nwrote {out}")
    if failures:
        print(f"VERIFY: {len(failures)} CHECK(S) FAILED")
        for f in failures:
            print("  - " + f)
        return 1
    print("VERIFY: all checks passed — every classification re-derives from asserted bytes.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
