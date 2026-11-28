#!/usr/bin/env python3
"""Read-only probe of token-gated CareLink endpoints to close open questions.

Purpose: several questions in docs/10 are explicitly "blocked on a token". A live,
valid access token exists on disk right now, so this pass closes them rather than
guessing.

DISCIPLINE (carelink-api-research AGENTS.md §8):
  - GET only, except the two data legs the bridge itself calls as POST.
  - >= 2 s between requests to the same host, enforced here.
  - Hard cap of 16 requests, one row appended to the ledger per request.
  - NO token exchange. The token is read from disk, never minted or refreshed —
    refreshing would re-use the refresh token and could revoke the operator's
    bridge family.
  - Key NAMES and status codes are recorded. Bodies only where they are the point.

Outputs:
  - requests.tsv  (ledger, one row per request)
  - facts.json    (structured results, key names only, no PII)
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
OUT.mkdir(parents=True, exist_ok=True)

TOKEN_PATH = os.environ["CARELINK_TOKEN_FILE"]
TOKEN = json.load(open(TOKEN_PATH))["access_token"]
UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/131.0 Safari/537.36"
HDRS = {
    "Authorization": f"Bearer {TOKEN}",
    "Content-Type": "application/json",
    "User-Agent": UA,
    "Accept": "application/json, text/plain, */*",
}

CAP = 16
used = 0
last_by_host: dict[str, float] = {}
ledger: list[str] = []
facts: dict = {}
ledger.append("n\tmethod\thost\tpath\tstatus\tnote")


def call(host: str, path: str, method: str = "GET", body: dict | None = None, note: str = ""):
    """One request. Enforces the >=2 s floor per host and the global cap."""
    global used
    if used >= CAP:
        raise RuntimeError(f"cap {CAP} reached")
    wait = 2.0 - (time.time() - last_by_host.get(host, 0))
    if wait > 0:
        time.sleep(wait)
    used += 1
    url = f"https://{host}{path}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, headers=HDRS, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            status, raw = r.status, r.read()
    except urllib.error.HTTPError as e:
        status, raw = e.code, e.read()
    except Exception as e:  # network — record, do not retry
        status, raw = "ERR", str(e).encode()
    last_by_host[host] = time.time()
    ledger.append(f"{used}\t{method}\t{host}\t{path}\t{status}\t{note}")
    try:
        parsed = json.loads(raw or b"null")
    except Exception:
        parsed = None
    print(f"  [{used:2}/{CAP}] {method:4} {host:26} {path[:56]:56} -> {status}")
    return status, parsed, raw


def keys_of(obj):
    """Top-level key names only — never values, so no PII in the artefact."""
    if isinstance(obj, dict):
        return sorted(obj.keys())
    if isinstance(obj, list):
        return f"list[{len(obj)}]"
    return type(obj).__name__


print("=== 1. Which host serves connect/data (#74) ===")
for host in ("carelink.minimed.eu", "clcloud.minimed.eu"):
    st, body, _ = call(host, "/connect/data", note="#74 connect/data host")
    facts[f"connect_data_{host}"] = {"status": st, "keys": keys_of(body)}

print("\n=== 2. monitor/data — device-family casing (#81) ===")
st, body, _ = call(
    "carelink.minimed.eu", "/patient/monitor/data", note="#81 deviceFamily value"
)
facts["monitor_data"] = {
    "status": st,
    "keys": keys_of(body),
    "deviceFamily": body.get("deviceFamily") if isinstance(body, dict) else None,
    "medicalDeviceFamily": body.get("medicalDeviceFamily") if isinstance(body, dict) else None,
}

print("\n=== 3. m2m/links/patients — lastDeviceFamily (#140 open item) ===")
st, body, _ = call(
    "carelink.minimed.eu", "/patient/m2m/links/patients", note="#140 lastDeviceFamily"
)
facts["linked_patients"] = {"status": st, "keys": keys_of(body)}
if isinstance(body, list) and body:
    facts["linked_patients"]["entry_keys"] = sorted(body[0].keys())
    facts["linked_patients"]["lastDeviceFamily"] = body[0].get("lastDeviceFamily")

print("\n=== 4. display/message version axis — which versions serve data ===")
for v in (11, 12, 13):
    st, body, _ = call(
        "clcloud.minimed.eu",
        f"/connect/carepartner/v{v}/display/message",
        method="POST",
        body={"username": "", "role": "patient", "patientId": ""},
        note=f"v{v} version axis (deliberately minimal body)",
    )
    facts[f"display_message_v{v}"] = {
        "status": st,
        "keys": keys_of(body),
        # A version that serves data returns the pump blocks; an empty one does not.
        "has_pump_blocks": bool(
            isinstance(body, dict) and any(k in body for k in ("sgs", "lastAlarm", "markers"))
        ),
    }

print("\n=== 5. reports namespace — is a body reachable (#76) ===")
for path in ("/patient/reports/report", "/patient/reports"):
    st, body, _ = call("carelink.minimed.eu", path, note="#76 reports body")
    facts[f"reports{path.replace('/', '_')}"] = {"status": st, "keys": keys_of(body)}

print("\n=== 6. legacy connect/data with a user agent the bridge sends ===")
st, body, _ = call(
    "clcloud.minimed.eu", "/connect/data", note="#74 clcloud connect/data"
)
facts["connect_data_clcloud"] = {"status": st, "keys": keys_of(body)}

(OUT / "requests.tsv").write_text("\n".join(ledger) + "\n")
(OUT / "facts.json").write_text(json.dumps(facts, indent=2) + "\n")
print(f"\n=== {used} of a {CAP} cap used ===")
print(f"ledger: {OUT/'requests.tsv'}")
print(f"facts : {OUT/'facts.json'}")
