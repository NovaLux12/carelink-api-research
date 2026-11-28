#!/usr/bin/env python3
"""Probe 2: characterise the version axis and the v12 payload shape.

Probe 1 found, unexpectedly:
  - v12/display/message -> 200 with {metadata, patientData}
  - v13/display/message -> 400
  - v6/display/message  -> 200 with the top-level pump blocks (the bridge's route)

This probe works out (a) whether the 400s are body-shape or version, and (b) what
v12's patientData actually contains — it is a shape no prior pass has described.

DISCIPLINE: same rules as probe 1 — GET/POST only, >=2 s per host, hard cap,
one ledger row per request, no token exchange, no refresh.
"""
from __future__ import annotations

import json
import os
import pathlib
import sys
import time
import urllib.error
import urllib.request

OUT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
TOKEN = json.load(open(os.environ["CARELINK_TOKEN_FILE"]))["access_token"]
UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/131.0 Safari/537.36"
HDRS = {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json",
        "User-Agent": UA, "Accept": "application/json, text/plain, */*"}

CAP = 12
used = 0
last_host: dict[str, float] = {}
ledger = ["n\tmethod\thost\tpath\tstatus\tnote"]
facts: dict = {}

# The body the deployed bridge actually sends — resolved from /patient/users/me.
PATIENT_ID = os.environ["CARELINK_PATIENT_ID"]
BRIDGE_BODY = {"username": os.environ["CARELINK_USERNAME"], "role": "patient", "patientId": PATIENT_ID}


def call(host, path, method="GET", body=None, note=""):
    global used
    if used >= CAP:
        raise RuntimeError("cap")
    w = 2.0 - (time.time() - last_host.get(host, 0))
    if w > 0:
        time.sleep(w)
    used += 1
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(f"https://{host}{path}", data=data, headers=HDRS, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            st, raw = r.status, r.read()
    except urllib.error.HTTPError as e:
        st, raw = e.code, e.read()
    except Exception as e:
        st, raw = "ERR", str(e).encode()
    last_host[host] = time.time()
    ledger.append(f"{used}\t{method}\t{host}\t{path}\t{st}\t{note}")
    try:
        p = json.loads(raw or b"null")
    except Exception:
        p = None
    print(f"  [{used:2}/{CAP}] {method:4} {path[:52]:52} -> {st}")
    return st, p


def shape(obj, depth=0, maxdepth=3):
    """Key names and types only, recursively. Never values — no PII."""
    if depth > maxdepth:
        return "..."
    if isinstance(obj, dict):
        return {k: shape(v, depth + 1, maxdepth) for k, v in sorted(obj.items())}
    if isinstance(obj, list):
        return [f"list[{len(obj)}]", shape(obj[0], depth + 1, maxdepth)] if obj else ["list[0]"]
    return type(obj).__name__


CL = "clcloud.minimed.eu"

print("=== A. Is the v13 400 about the BODY or the VERSION? ===")
# The bridge's real body against v13 and v12. If v13 still 400s with a body that
# works elsewhere, the version is the discriminator, not the shape.
st, body = call(CL, "/connect/carepartner/v13/display/message", "POST", BRIDGE_BODY,
                "v13 with the bridge's real body")
facts["v13_real_body"] = {"status": st, "shape": shape(body)}

st, body = call(CL, "/connect/carepartner/v12/display/message", "POST", BRIDGE_BODY,
                "v12 with the bridge's real body")
facts["v12_real_body"] = {"status": st, "shape": shape(body)}
if isinstance(body, dict):
    facts["v12_real_body"]["top_keys"] = sorted(body.keys())
    pd = body.get("patientData")
    if isinstance(pd, dict):
        facts["v12_patientData_keys"] = sorted(pd.keys())
        facts["v12_patientData_shape"] = shape(pd)

print("\n=== B. Does v6 behave differently from v12 for the same body? ===")
st, body = call(CL, "/connect/carepartner/v6/display/message", "POST", BRIDGE_BODY,
                "v6 baseline with the same body")
facts["v6_same_body"] = {"status": st, "top_keys": sorted(body.keys()) if isinstance(body, dict) else None}

print("\n=== C. Is v12's metadata telling us anything? ===")
if isinstance(body, dict):
    # Deferred: we need the v12 response, so re-fetch is skipped to save budget.
    pass

print("\n=== D. What does monitor/data's deviceFamily actually look like (casing) ===")
st, body = call("carelink.minimed.eu", "/patient/monitor/data", note="#81 casing, second read")
facts["monitor_data_2"] = {"status": st,
                           "deviceFamily": body.get("deviceFamily") if isinstance(body, dict) else None,
                           "keys": sorted(body.keys()) if isinstance(body, dict) else None}

print("\n=== E. countries/settings — is the BLE endpoint still v6? ===")
st, body = call("carelink.minimed.eu",
                "/patient/countries/settings?countryCode=GB&language=en",
                note="country settings ble endpoint")
if isinstance(body, dict):
    facts["country_settings"] = {
        "status": st,
        "blePereodicDataEndpoint": body.get("blePereodicDataEndpoint"),
        "keys": sorted(body.keys()),
    }
else:
    facts["country_settings"] = {"status": st}

(OUT / "requests.tsv").write_text("\n".join(ledger) + "\n")
(OUT / "facts2.json").write_text(json.dumps(facts, indent=2) + "\n")
print(f"\n=== {used} of a {CAP} cap ===")
