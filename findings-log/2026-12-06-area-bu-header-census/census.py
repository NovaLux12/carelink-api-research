#!/usr/bin/env python3
"""Area BU — offline head/body census of the six committed subject captures.

0 requests. Phase 1 asserts every digest BEFORE any file content is read;
a mismatch exits 4 and no census is printed. Phase 2 derives the two order
classes from the asserted bodies. Phase 3 enumerates every header name and
value in the six asserted heads. Phase 4 classifies each name as separating
or non-separating for the two order classes by comparing partitions.

Run from the repository root: python3 findings-log/2026-12-06-area-bu-header-census/census.py
"""

import hashlib
import sys
from collections import defaultdict

BA = "findings-log/2026-12-05-area-ba-patients-host-portability/headers/"
BF = "findings-log/2026-12-06-area-bf-field-order/headers/"

# label, head, body, expected head sha256, expected body sha256
SUBJECTS = [
    ("BA-com", BA + "com-cps-with.h", BA + "com-cps-with.b",
     "610ccfc4001ecd00805c3b32da66f4b8f06c8243b1b2a6376b25a01e420849ae",
     "c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83"),
    ("BA-eu", BA + "eu-cps-with.h", BA + "eu-cps-with.b",
     "9fe0198f54bf949518330fe13dcddcc61d38f3e3f413f960f6477cf6b3c9b4c7",
     "0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8"),
    ("BF-com", BF + "com-cps-with.h", BF + "com-cps-with.b",
     "2bc549249cb5d5e7084e3b955f85768a06b42b5aac6534d2c0f7c7b46839ad99",
     "0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8"),
    ("BF-eu-1", BF + "eu-cps-with-1.h", BF + "eu-cps-with-1.b",
     "23faaeb644f2c09d44b501637b2c18506a20e8e58fb3e5db74fa7496cdb4e875",
     "0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8"),
    ("BF-eu-2", BF + "eu-cps-with-2.h", BF + "eu-cps-with-2.b",
     "60c13e0981b8a1269c047e024ac4e2160a5a4b5b165f53ea7f4a63e4aac61919",
     "c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83"),
    ("BF-eu-3", BF + "eu-cps-with-3.h", BF + "eu-cps-with-3.b",
     "cdaf513b20d9cd707e3ae418267c097a83ad936c4f98b6104e771a32381f0b46",
     "c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83"),
]

ORDER_A = "0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8"
ORDER_C = "c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83"


def digest(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def check(kind, path, expected):
    actual = digest(path)
    if not isinstance(actual, str) or len(actual) != 64:
        print(f"ASSERT FAIL: {path}: resolved digest is not a 64-char string", file=sys.stderr)
        sys.exit(4)
    if actual != expected:
        print(f"ASSERT FAIL: {path} {kind} moved: expected {expected}, got {actual}", file=sys.stderr)
        sys.exit(4)
    return actual


# --- Phase 1: assert all twelve digests before reading any content ---------
for _label, head, body, head_sha, body_sha in SUBJECTS:
    check("head", head, head_sha)
    check("body", body, body_sha)
print("PHASE 1: 6 head digests + 6 body digests asserted; 0 mismatches; no content read yet.")
print("GET 0, OPTIONS 0, POST 0 — 0 of a 0 cap. Inter-request delay: >=2 s rule not applicable (0 requests, 0 s apart).")

# --- Phase 2: order classes from the asserted BODIES ------------------------
print("\nPHASE 2 — bodies and order classes (asserted body digest → field order):")
classes = {}
for label, _head, body, _head_sha, body_sha in SUBJECTS:
    lines = open(body, encoding="utf-8").read().splitlines()
    if len(lines) != 11 or len(open(body, "rb").read()) != 237:
        print(f"ASSERT FAIL: {body}: expected 11 lines / 237 B (final line has no newline)", file=sys.stderr)
        sys.exit(4)
    fields = [line.split('"field" : ', 1)[1].strip().rstrip(",").strip('"')
              for line in lines if '"field" : ' in line]
    if len(fields) != 2:
        print(f"ASSERT FAIL: {body}: expected 2 field entries, got {len(fields)}", file=sys.stderr)
        sys.exit(4)
    order = "arg0,arg2" if fields[0].endswith(".arg0") else \
            "arg2,arg0" if fields[0].endswith(".arg2") else "UNKNOWN"
    expect = "arg0,arg2" if body_sha == ORDER_A else "arg2,arg0"
    if order != expect:
        print(f"ASSERT FAIL: {body}: digest/order disagreement ({body_sha[:16]}: {order})",
              file=sys.stderr)
        sys.exit(4)
    classes[label] = order
    print(f"  {label:8s} {body_sha[:16]}… {order}  {fields[0]} | {fields[1]}")
assert set(classes.values()) == {"arg0,arg2", "arg2,arg0"}, "two order classes not reproduced"
print(f"  Positive controls: {ORDER_A[:16]}… → arg0,arg2 ({sum(v=='arg0,arg2' for v in classes.values())} cells); "
      f"{ORDER_C[:16]}… → arg2,arg0 ({sum(v=='arg2,arg0' for v in classes.values())} cells)")

# --- Phase 3: enumerate every header name and value in the asserted HEADS ---
print("\nPHASE 3 — header census (six asserted heads):")
parsed = {}
names = []
for label, head, _body, _head_sha, _body_sha in SUBJECTS:
    lines = open(head, encoding="utf-8").read().splitlines()
    status = lines[0].strip()
    kv = []
    for line in lines[1:]:
        if not line.strip():
            continue
        if ": " not in line:
            print(f"ASSERT FAIL: {head}: unparseable line {line!r}", file=sys.stderr)
            sys.exit(4)
        k, v = line.split(": ", 1)
        kv.append((k.strip(), v.strip()))
        if k.strip() not in names:
            names.append(k.strip())
    parsed[label] = (status, kv)
    print(f"  {label:8s} {status} — {len(kv)} header lines")

# A repeated name (`cache-control` occurs twice in every head) is handled as
# one name carrying a fixed tuple of values, so a header name varies across
# cells only when that tuple differs between cells. That is the counting rule
# behind BF's corrected five-header census.
values = defaultdict(list)          # name → (label, tuple of values in that head)
flat = defaultdict(list)            # name → (label, each individual value)
for label, (_status, kv) in parsed.items():
    per_name = defaultdict(list)
    for k, v in kv:
        per_name[k].append(v)
        flat[k].append((label, v))
    for k, vs in per_name.items():
        values[k].append((label, tuple(vs)))

varying = [k for k in names if len({v for _, v in values[k]}) > 1]
lines_per_head = len(parsed["BA-com"][1])
assert all(len(kv) == lines_per_head for _, kv in parsed.values()), "unequal header-line counts"
print(f"\n  {len(names)} distinct header names ({lines_per_head} header lines per head); "
      f"{len(varying)} vary across the six heads: {', '.join(varying)}.")
for k in names:
    distinct = sorted({v for _, v in values[k]})
    flag = "VARIES" if k in varying else "constant"
    print(f"  {k:30s} {len({v for _, v in flat[k]})} distinct value(s), "
          f"{len(distinct)} per-head value-tuple(s) [{flag}]")
    if len({v for _, v in flat[k]}) <= 2:
        for v in sorted({v for _, v in flat[k]}):
            holders = [lab for lab, vv in flat[k] if vv == v]
            print(f"      {v[:110]}{'…' if len(v) > 110 else ''}  ← {', '.join(holders)}")
    else:
        for lab, vv in flat[k]:
            print(f"      {lab:8s} {vv}")

print("\n  Full per-cell values for the two two-valued varying names:")
for k in ("x-amz-cf-pop", "content-security-policy"):
    for lab, vv in flat[k]:
        mark = ""
        if k == "content-security-policy":
            mark = " [.com CSP variant]" if "clcloud.medtronic.com" in vv else " [.eu CSP variant]"
        print(f"      {k} {lab:8s} {vv}{mark}")

# --- Phase 4: partition test against the two order classes -----------------
print("\nPHASE 4 — separating / non-separating by partition equality:")
order_partition = {}
for lab, o in classes.items():
    order_partition.setdefault(o, set()).add(lab)


def partition(rows):
    blocks = defaultdict(set)
    for lab, val in rows:
        blocks[val].add(lab)
    return set(frozenset(b) for b in blocks.values())


truth = set(frozenset(b) for b in order_partition.values())
for k in names:
    p = partition(values[k])
    verdict = "SEPARATING" if p == truth else "non-separating"
    print(f"  {k:30s} {len(p)} block(s) → {verdict}")

# Negative control: a fabricated header name must read as absence, not as a
# constant value or a lookup failure.
absent = "zz-bu-absent-3141"
if absent in names or absent in values:
    print(f"ASSERT FAIL: negative-control name {absent} unexpectedly present", file=sys.stderr)
    sys.exit(4)
print(f"  Negative control: {absent} → 0 heads carry it, 0 values (absence, not lookup failure).")

sep = [k for k in names if partition(values[k]) == truth]
print(f"\nRESULT: {len(sep)} separating header name(s) in the six committed subject heads: {sep if sep else 'none'}.")
