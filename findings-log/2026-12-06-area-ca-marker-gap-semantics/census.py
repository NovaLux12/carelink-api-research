#!/usr/bin/env python3
"""Area CA: offline census of committed artefacts. Zero vendor requests.

Counting rules are fixed here, before any number is printed:

* Corpus: every path in the tree at HEAD (`git grep ... HEAD -- .`), excluding
  this pass's own log directory so the census cannot count itself.
* A hit is one matching LINE in one committed file. `files` is distinct paths.
* Tokens are case-sensitive unless the rule below says `-i`.
* "live marker capture" = a committed artefact that describes a marker value
  actually seen in a response, not a client schema, a schema hypothesis, or a
  question about one. Classified per file with file:line quoted in the output.
* "gap/back-fill aggregate" = a committed artefact that records marker counts
  across repeated fetches or a gap distribution, with a counting rule. Back-fill
  accounting for glucose slots is NOT marker accounting; both are printed but
  only the latter is counted as CA evidence.
* Digests are asserted from the committed bytes (git show HEAD:path) before any
  content is read; a mismatch exits 4 and prints nothing else.

No network, no token, no live-account access. This script does not fetch.
"""
import hashlib
import re
import subprocess
import sys

HEAD = "4e3321bf469b3aa862f37685b6ae9776c713ccab"
SELF = "findings-log/2026-12-06-area-ca-marker-gap-semantics/"

# Committed bytes asserted BEFORE any content is read.
PINNED = {
    "findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md":
        "6f59e4bfc33409a1facb6d4af9d8bfb0400e26e8200a7ce78da3548ce98f1750",
    "findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md":
        "4a7eb0b2589e1fe1430882c5d865dd1ad2218665d20f32bfe88093905505152d",
    "findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md":
        "34c3a22e8dc80695cae251eba4a9a166cce080509d34f680b58c8cf05f7f5940",
    "findings-log/2026-11-28-alarm-semantics/FINDINGS.md":
        "cb6f1e4c598e1bb0e0bf628680c6a7194c6371ffd62cd79d978a213fd33f22d5",
    "findings-log/2026-11-28-v13-envelope/FINDINGS.md":
        "01c8bfed357e3714e363b88852b068b5aafb7075cdb682a43ee65bd7824e805e",
    "findings-log/2026-10-13-area-k-patient-chunks/FINDINGS.md":
        "b924a6efac20486cc602f3fa9105cfe5e0f10a9c9201957d1f2b977246ae7be7",
}
# docs/10 and docs/11 were hashed before reading at base 4e3321b
# (077c45b6… and 5a3125a5… respectively) but this PR edits both, so they are
# deliberately NOT re-pinned here: the census must remain re-runnable after it.

TOKENS = [
    ("AUTO_BASAL_DELIVERY", False),
    ("unfilteredEventMarkers", False),
    ("markers[]", False),
    ("bolusAmount", False),
    ("maxAutoBasalRate", False),
    ("autoModeOn", False),
    ("deliverySuspended", False),
    ("isBackfill", True),
]


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True,
                          check=True).stdout


def grep(token, insensitive=False):
    args = ["grep", "-n"]
    if insensitive:
        args.append("-i")
    args += ["-F", token, HEAD, "--", "."]
    out = subprocess.run(["git", *args], capture_output=True, text=True)
    if out.returncode not in (0, 1):
        raise RuntimeError(out.stderr.strip() or "git grep failed")
    rows = []
    for line in out.stdout.splitlines():
        # HEAD:path:lineno:text
        parts = line.split(":", 3)
        if len(parts) != 4:
            continue
        path, lineno, text = parts[1], parts[2], parts[3]
        if path.startswith(SELF):
            continue
        rows.append((path, int(lineno), text))
    return rows


def main():
    head = git("rev-parse", "HEAD").strip()
    print(f"AUDIT BASE: {HEAD[:7]} (pinned bytes read from HEAD {head[:7]})")
    for path, want in PINNED.items():
        raw = subprocess.run(["git", "show", f"HEAD:{path}"],
                             capture_output=True, check=True).stdout
        got = hashlib.sha256(raw).hexdigest()
        if got != want:
            print(f"DIGEST MOVED: {path} {got} != {want}", file=sys.stderr)
            return 4
    print(f"DIGESTS: {len(PINNED)} of {len(PINNED)} asserted at {head[:7]}")
    print("SCOPE: cached tree at HEAD; this pass's log directory excluded; 0 requests")
    print()
    for token, insensitive in TOKENS:
        rows = grep(token, insensitive)
        files = sorted({p for p, _, _ in rows})
        print(f"TOKEN {token!r} ({'-i' if insensitive else 'case-sensitive'}): "
              f"{len(rows)} line(s) in {len(files)} file(s)")
        for p, n, text in rows:
            shown = text if len(text) <= 150 else text[:147] + "..."
            print(f"  {p}:{n}: {shown}")
        print()

    # Manual, rule-bound classification of the small marker-capture set.
    live = [
        "findings-log/2026-11-28-v13-envelope/FINDINGS.md",
        "findings-log/2026-11-28-alarm-semantics/FINDINGS.md",
    ]
    print("LIVE MARKER CAPTURE ARTEFACTS (rule: marker value seen in a response):")
    for p in live:
        rows = grep("markers", False)
        mine = [(n, t) for q, n, t in rows if q == p]
        print(f"  {p}: {len(mine)} 'markers' line(s)")
        for n, t in mine:
            print(f"    :{n}: {t[:150]}")
    print()

    # Back-fill: print every committed line, then classify by subject with the
    # rule stated above. No claim that sgs back-fill transfers to markers.
    back = grep("backfill", True) + grep("back-fill", True)
    seen = set()
    print("BACK-FILL LINES (classified; sgs/Nightscout is NOT marker evidence):")
    for p, n, t in sorted(set(back)):
        key = (p, n)
        if key in seen:
            continue
        seen.add(key)
        subject = "sgs/Nightscout" if re.search(r"sgs|sgv|sensor|readings|gap", t, re.I) else "other"
        print(f"  [{subject}] {p}:{n}: {t[:150]}")
    print(f"TOTAL back-fill lines: {len(seen)}")
    print()

    # The decisive negative: a marker paired with a gap / absence / back-fill
    # in one line. `jsession_markers` is a different token (an archive-ledger
    # field) and is excluded by rule, not by eyeballing.
    out = subprocess.run(
        ["git", "grep", "-n", "-i", "-E",
         r"marker.{0,100}(gap|missing|absen|back.?fill)|(gap|missing|absen|back.?fill).{0,100}marker",
         HEAD, "--", "."], capture_output=True, text=True)
    hits = []
    for line in out.stdout.splitlines():
        parts = line.split(":", 3)
        if len(parts) != 4 or parts[1].startswith(SELF):
            continue
        if "jsession_markers" in parts[3]:
            continue
        hits.append((parts[1], int(parts[2]), parts[3]))
    print("MARKER x (GAP|MISSING|ABSENT|BACK-FILL) LINES, jsession_markers excluded:")
    for p, n, t in hits:
        print(f"  {p}:{n}: {t[:150]}")
    print(f"TOTAL marker-x-gap lines: {len(hits)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
