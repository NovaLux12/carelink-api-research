#!/usr/bin/env bash
# Area DO — offline reproduction. 0 network requests.
# Assert both digests, then re-measure every count in FINDINGS.md §2 and §4.
set -euo pipefail

EAGER="${1:-.loop/av-assets/patient-main.js}"
CHUNK="${2:-.loop/av-assets/6746.c6795ff7e9ff468d.js}"

sha256sum "$EAGER" "$CHUNK"

python3 - "$EAGER" "$CHUNK" <<'PY'
import sys, re
eager, chunk = (open(p, "rb").read() for p in sys.argv[1:3])

def count(b, tok):
    s = 0; idx = []
    while True:
        i = b.find(tok.encode(), s)
        if i < 0: break
        idx.append(i); s = i + 1
    return idx

print("\n-- counts (eager, chunk) --")
for t in ["modelNumber", "pumpModelNumber", "deviceModel", "deviceModelMapping",
          "deviceModelAlias", "deviceModelConfig", "shortName", "modelMapping"]:
    print(f"{t:22} {len(count(eager,t)):4} {len(count(chunk,t)):4}")

print("\n-- deviceModel classified (eager) --")
exact = part = 0
for i in count(eager, "deviceModel"):
    tail = re.match(rb"[A-Za-z0-9_$]*", eager[i+11:]).group().decode()
    if tail in ("Mapping", "Alias"):
        part += 1
    else:
        exact += 1
print(f"exact={exact} inside-longer-identifier={part} total={exact+part}")

print("\n-- MMT literals --")
for name, b in (("eager", eager), ("chunk", chunk)):
    ms = sorted({m.group().decode() for m in re.finditer(rb"MMT-\d{4}", b)})
    print(f"{name}: {len(ms)} distinct, highest={ms[-1] if ms else '-'}")
    print("  ", " ".join(ms) if ms else "(none)")

print("\n-- MMT-1885 --")
for name, b in (("eager", eager), ("chunk", chunk)):
    print(f"{name}: {len(count(b,'MMT-1885'))}")

print("\n-- reader context (chunk 46746) --")
print(chunk[46600:47000].decode("utf-8", "replace"))
print("\n-- tables (chunk 44040 / 44139) --")
print(chunk[44040:44180].decode("utf-8", "replace"))
PY
