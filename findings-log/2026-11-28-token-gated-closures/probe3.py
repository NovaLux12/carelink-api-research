#!/usr/bin/env python3
"""Probe 3: capture a full v13 display/message response VERBATIM.

v12 and v13 return a two-level envelope {metadata, patientData}, which no prior
pass in this repository has described — every recorded capture is the v6 flat
shape (70 top-level keys). This captures the envelope so the delta can be
diffed against v6 offline.

The capture holds real clinical data, so it is written to /tmp ONLY and never
into the repo. What goes into the repo is a key-name diff, not the capture.

DISCIPLINE: 2 requests, >=2 s apart, no token exchange.
"""
from __future__ import annotations

import json
import os
import time
import urllib.request

TOKEN = json.load(open(os.environ["CARELINK_TOKEN_FILE"]))["access_token"]
UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/131.0 Safari/537.36"
HDRS = {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json",
        "User-Agent": UA, "Accept": "application/json, text/plain, */*"}
BODY = {"username": os.environ["CARELINK_USERNAME"], "role": "patient", "patientId": os.environ["CARELINK_PATIENT_ID"]}
CL = "clcloud.minimed.eu"

ledger = []

for version in (13, 12):
    time.sleep(2.5)
    req = urllib.request.Request(
        f"https://{CL}/connect/carepartner/v{version}/display/message",
        data=json.dumps(BODY).encode(), headers=HDRS, method="POST")
    with urllib.request.urlopen(req, timeout=30) as r:
        st, raw = r.status, r.read()
    path = f"/tmp/carelink-capture-v{version}_envelope.json"
    open(path, "wb").write(raw)
    ledger.append(f"POST\t{CL}\t/v{version}/display/message\t{st}\t{len(raw)}B\t{path}")
    print(f"v{version} -> {st}  {len(raw)} B  -> {path}")

open(""
     "2026-11-28-token-gated-closures/capture-ledger.tsv", "w").write(
    "method\thost\tpath\tstatus\tbytes\tlocal_path\n" + "\n".join(ledger) + "\n")
print("ledger written; captures kept in /tmp only (they hold clinical data)")
