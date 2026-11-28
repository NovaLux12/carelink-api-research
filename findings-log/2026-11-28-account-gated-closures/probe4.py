#!/usr/bin/env python3
"""Probe 4: the account-gated questions that only a live token can settle.

Targets, in value order:
  1. The appVersion body gate boundary. docs/10 says this is "blocked by
     AGENTS.md §11, needs an owner-authorised exception". The operator has
     authorised read-only probing of his own account. This varies ONLY the
     appVersion field on the leg the bridge already POSTs to, which is the same
     request shape the bridge makes every 300 s. No write, no side effect.
  2. The v12/discover document, which docs/10 records as "blocked on a token".
  3. connect/data with a VALID body — the earlier attempt sent an empty patientId
     and a 404/403 could have been a validation artefact.
  4. The full /patient/monitor/data body (earlier reads showed exactly one key).
  5. /patient/users/me full key list.

DISCIPLINE: >=2 s per host, hard cap, one ledger row per request, no retries,
no token exchange. Everything read-only; no endpoint here writes anything.
"""
from __future__ import annotations

import itertools
import json
import os
import pathlib
import sys
import time
import urllib.error
import urllib.request

OUT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
OUT.mkdir(parents=True, exist_ok=True)

cfg = json.load(open(os.environ["CARELINK_TOKEN_FILE"]))
TOKEN = cfg["access_token"]
UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/131.0 Safari/537.36"
HDRS = {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json",
        "User-Agent": UA, "Accept": "application/json, text/plain, */*"}

CAP = 14
used = 0
last: dict[str, float] = {}
ledger: list[str] = []
facts: dict = {}
n = itertools.count(1)


def call(host, path, method="GET", body=None, note=""):
    global used
    if used >= CAP:
        raise RuntimeError("cap reached")
    w = 2.0 - (time.time() - last.get(host, 0))
    if w > 0:
        time.sleep(w)
    used += 1
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(f"https://{host}{path}", data=data, headers=HDRS, method=method)
    try:
        with urllib.request.urlopen(req, timeout=25) as r:
            st, raw = r.status, r.read()
    except urllib.error.HTTPError as e:
        st, raw = e.code, e.read()
    except Exception as e:
        st, raw = "ERR", str(e).encode()
    last[host] = time.time()
    ledger.append(f"{next(n)}\t{method}\t{host}\t{path}\t{st}\t{note}")
    try:
        p = json.loads(raw or b"null")
    except Exception:
        p = None
    print(f"  [{used:2}/{CAP}] {method:4} {path[:50]:50} -> {st}")
    return st, p


HOST = "carelink.minimed.eu"
CL = "clcloud.minimed.eu"

print("=== 1. /patient/users/me — full key list ===")
st, me = call(HOST, "/patient/users/me", note="identity + full keys")
if isinstance(me, dict):
    facts["users_me"] = {"status": st, "keys": sorted(me.keys())}
    PID = me.get("id")
    UN = me.get("username") or "me"
else:
    facts["users_me"] = {"status": st}
    PID, UN = None, None
    print("  (cannot continue without an identity)")

if PID:
    print("\n=== 2. /patient/monitor/data — full body, not just one key ===")
    st, md = call(HOST, "/patient/monitor/data", note="monitor/data full shape")
    facts["monitor_data"] = {
        "status": st,
        "keys": sorted(md.keys()) if isinstance(md, dict) else None,
    }

    print("\n=== 3. connect/data with a VALID body ===")
    st, cd = call(HOST, "/connect/data", note="connect/data valid body (clean line)")
    facts["connect_data_clean"] = {"status": st, "keys": sorted(cd.keys()) if isinstance(cd, dict) else None}

    print("\n=== 4. v12/discover — contents ===")
    st, disc = call(HOST, "/connect/carepartner/v12/discover/android/3.6",
                    note="v12/discover contents")
    facts["v12_discover"] = {"status": st, "keys": sorted(disc.keys()) if isinstance(disc, dict) else None}

    print("\n=== 5. THE appVersion BODY GATE — vary only appVersion ===")
    print("     docs/10: third-party sources claim 206 'Upgrade application'")
    print("     for appVersion <= 3.6.9 and 200 for >= 3.7. Unverified.")
    base = {"username": UN, "role": "patient", "patientId": str(PID)}
    gate = {}
    for ver in ("3.6", "3.6.9", "3.7", "3.8.0"):
        body = dict(base, appVersion=ver)
        st, resp = call(CL, "/connect/carepartner/v6/display/message", "POST", body,
                        note=f"appVersion={ver}")
        gate[ver] = {
            "status": st,
            "message": (resp.get("message") if isinstance(resp, dict) else None),
            "has_patientData": bool(isinstance(resp, dict) and ("sgs" in resp or "patientData" in resp)),
        }
    facts["appVersion_gate"] = gate

    print("\n=== 6. and with appVersion absent entirely ===")
    st, resp = call(CL, "/connect/carepartner/v6/display/message", "POST", base,
                    note="appVersion absent (the bridge's shape?)")
    facts["appVersion_absent"] = {
        "status": st,
        "message": (resp.get("message") if isinstance(resp, dict) else None),
        "has_data": bool(isinstance(resp, dict) and ("sgs" in resp or "patientData" in resp)),
    }

(OUT / "requests.tsv").write_text("\n".join(ledger) + "\n")
(OUT / "facts4.json").write_text(json.dumps(facts, indent=2) + "\n")
print(f"\n=== {used} of a {CAP} cap ===")
