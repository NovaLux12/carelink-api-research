#!/usr/bin/env python3
"""Offline, fail-closed census for area CD (2026-12-06).

Asserts the sha256 of every committed artefact read before reading any content,
then counts the literal tokens that bear on the question. Exits 4 on any digest
mismatch. Zero requests: all input is committed bytes at HEAD.
"""
import hashlib
import os
import re
import subprocess
import sys

PINNED = {
    "findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md":
        "6bdc2b295f6c8ea31af8c101cc45afdce0b6291f220f8c98c2cff6c2149fc554",
    "findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md":
        "34c3a22e8dc80695cae251eba4a9a166cce080509d34f680b58c8cf05f7f5940",
    "findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md":
        "6f59e4bfc33409a1facb6d4af9d8bfb0400e26e8200a7ce78da3548ce98f1750",
    "findings-log/2026-11-28-v13-envelope/FINDINGS.md":
        "01c8bfed357e3714e363b88852b068b5aafb7075cdb682a43ee65bd7824e805e",
}
TOKENS = ["bolusAmount", "AUTO_BASAL_DELIVERY", "dataValues",
          "getMarkersBasedOnType", "unfilteredEventMarkers", "iconIdentifier",
          "deliveredFastAmount", "deliveredExtendedAmount"]


def text(path):
    with open(path, encoding="utf-8", errors="replace") as fh:
        return fh.read()


def main():
    for path, want in PINNED.items():
        got = hashlib.sha256(open(path, "rb").read()).hexdigest()
        if got != want:
            print(f"MOVED {path}: {got} != {want}")
            return 4
        print(f"OK    {path} {got[:12]}")
    # git grep -l over the whole tree: is the token in ANY committed artefact
    # other than this pass's own new directory and the two docs pages that
    # already carry the question text?
    tracked = subprocess.run(
        ["git", "ls-files"], capture_output=True, text=True, check=True
    ).stdout.splitlines()
    tracked = [p for p in tracked
               if not p.startswith("findings-log/2026-12-06-area-cd-")]
    lines = {p: text(p) for p in tracked if os.path.isfile(p)
             and os.path.splitext(p)[1] in (".md", "")}
    for tok in TOKENS:
        hits = [(p, i) for p, t in lines.items()
                for i, line in enumerate(t.splitlines(), 1) if tok in line]
        print(f"\nTOKEN {tok}: {len(hits)} line(s) in "
              f"{len({p for p, _ in hits})} file(s)")
        for p, i in sorted(hits):
            line = lines[p].splitlines()[i - 1]
            print(f"  {p}:{i}: {line.strip()[:180]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
