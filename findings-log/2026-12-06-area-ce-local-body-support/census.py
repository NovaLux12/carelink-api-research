#!/usr/bin/env python3
"""Fail-closed byte census for CE support (2026-12-06).

Usage: census.py <directory-containing-the-two-bodies>

Asserts the sha256 and byte count of both LOCAL (uncommitted) client bodies
before reading any content, then counts literal byte tokens and reports the
first byte offsets of each. Exits 4 on any digest/size mismatch; exits 2 on
bad usage. No network, no vendor request, no token, no raw capture written.
The artifact directory is an argument so this script carries no local path.
"""
import hashlib
import os
import sys

PINNED = {
    "patient-main.js": (
        "0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa",
        3417255,
    ),
    "6746.c6795ff7e9ff468d.js": (
        "eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9",
        101594,
    ),
}
TOKENS = (
    "bolusAmount",
    "dataValues",
    "maxAutoBasalRate",
    "AUTO_BASAL_DELIVERY",
    "unfilteredEventMarkers",
    "deliveredFastAmount",
    "deliverySuspended",
    "bolusAmountXNotAField",  # fabricated negative control
)


def main():
    if len(sys.argv) != 2:
        print("usage: census.py <artifact-dir>", file=sys.stderr)
        return 2
    base = sys.argv[1]
    blobs = {}
    for name, (want_sha, want_size) in PINNED.items():
        path = os.path.join(base, name)
        raw = open(path, "rb").read()
        got_sha = hashlib.sha256(raw).hexdigest()
        if got_sha != want_sha or len(raw) != want_size:
            print(f"MOVED {name}: sha={got_sha} size={len(raw)}")
            return 4
        print(f"OK    {name} sha256={got_sha} bytes={len(raw)}")
        blobs[name] = raw
    for token in TOKENS:
        encoded = token.encode("utf-8")
        for name, raw in blobs.items():
            offsets = []
            start = 0
            while True:
                at = raw.find(encoded, start)
                if at < 0:
                    break
                offsets.append(at)
                start = at + 1
            print(f"TOKEN {token} FILE {name} COUNT {len(offsets)} "
                  f"FIRST_OFFSETS {','.join(str(x) for x in offsets[:8])}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
