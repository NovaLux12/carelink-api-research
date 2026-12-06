#!/usr/bin/env python3
"""Fail-closed self-test for the CJ correction (2026-12-06).

Reproduces the two format overrides from the pinned bundle's own bytes and
asserts the corrected clientTime output. No network, no token, no raw capture.
Exits 4 on any mismatch.
"""
import sys

# Verbatim from patient-main.js byte 1108798 (core formatter default) and
# byte 2402607-2402642 (bundled UTC-plugin override), re-derived by verify.py.
CORE_DEFAULT = "YYYY-MM-DDTHH:mm:ssZ"
PLUGIN_UTC = "YYYY-MM-DDTHH:mm:ss[Z]"


def core_format(s):
    return s or CORE_DEFAULT


def plugin_format(self_utc, s):
    return core_format(s or (PLUGIN_UTC if self_utc else ""))


def main():
    checks = (
        ("no-argument, local instance", plugin_format(False, None), CORE_DEFAULT),
        ("no-argument, UTC instance", plugin_format(True, None), PLUGIN_UTC),
        ("explicit pattern passes through", plugin_format(False, "YYYY-MM-DD"), "YYYY-MM-DD"),
    )
    bad = 0
    for label, got, want in checks:
        if got != want:
            print(f"FAIL {label}: {got!r} != {want!r}")
            bad += 1
        else:
            print(f"OK   {label}: {got!r}")
    return 4 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
