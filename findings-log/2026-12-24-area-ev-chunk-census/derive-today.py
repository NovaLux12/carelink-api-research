#!/usr/bin/env python3
"""Area EV phase 2b — re-derive the emitted chunk list from today's runtime.

The committed AU derive.py asserts the literal receiver `f.u`. Today's
runtime (runtime.173d37798d0aa3b5.js) minifies that receiver to `a.u`;
the function is otherwise the same shape:

    a.u = e => (2076 === e ? "common" : e) + "." + { <id>: "<hash>", ... } + ".js"

This script generalises ONLY the receiver: any `<name>.u = e => ...`
whose special case and id->hash map parse, with both shapes ASSERTED
(exit 2 otherwise, and the delta fetches must not start). `a.p=""` is
also asserted (asset root, no prefix), matching AU's reading.

    derive-today.py <runtime-body> <out-list> <out-info>

Writes the emitted names (2076 -> common) and a one-line info record.
0 requests.
"""
import re
import sys

body = open(sys.argv[1], "rb").read().decode("utf-8", errors="replace")

m_special = re.search(
    r'([A-Za-z_$][\w$]*)\.u\s*=\s*e\s*=>\s*\(\s*(\d+)\s*===\s*e\s*'
    r'\?\s*"([^"]+)"\s*:\s*e\s*\)', body)
if not m_special:
    print("FATAL: no recognisable <recv>.u special case — refusing.", file=sys.stderr)
    raise SystemExit(2)
recv, special_id, special_name = m_special.group(1), m_special.group(2), m_special.group(3)

m_map = re.search(
    r'[A-Za-z_$][\w$]*\.u\s*=\s*e\s*=>.*?\{\s*(\d+)\s*:\s*"([0-9a-f]+)"\s*'
    r'(?:,\s*\d+\s*:\s*"[0-9a-f]+"\s*)*\}', body)
if not m_map:
    print("FATAL: no id->hash map found in the runtime.", file=sys.stderr)
    raise SystemExit(2)
mapping = re.findall(r'(\d+)\s*:\s*"([0-9a-f]+)"', m_map.group(0))

m_p = re.search(r'\.p\s*=\s*"([^"]*)"', body)
public_path = m_p.group(1) if m_p else "(absent)"
if public_path != "":
    print(f"FATAL: public path is {public_path!r}, expected \"\" (asset root) — refusing.", file=sys.stderr)
    raise SystemExit(2)

derived = []
for cid, h in mapping:
    name = special_name if cid == special_id else cid
    derived.append(f"{name}.{h}.js")

if len(derived) != len(set(derived)):
    print(f"FATAL: derived {len(derived)} names, {len(set(derived))} distinct — not 1:1.", file=sys.stderr)
    raise SystemExit(2)

with open(sys.argv[2], "w") as fh:
    fh.write("\n".join(derived) + "\n")

line = (f"receiver={recv}.u special={special_id}->{special_name} "
        f"public_path={public_path!r} entries={len(derived)} "
        f"renamed={sum(1 for c, _ in mapping if c == special_id)}")
print(line)
with open(sys.argv[3], "w") as fh:
    fh.write(line + "\n")
