#!/usr/bin/env bash
# Area EA probe — 0 vendor requests. Scans the Area DV payload already on disk.
# If /tmp/dv-payload.json is missing, run ../DV/probe.sh first (that costs 2 GETs).
set -euo pipefail
[ -f /tmp/dv-payload.json ] || { echo "no shared payload at /tmp/dv-payload.json — run ../DV/probe.sh first"; exit 2; }
python3 - <<'PY'
import json
d=json.load(open('/tmp/dv-payload.json'))
WANT=['therapyAlgorithmState','plgmLgsState','pumpBannerState','medicalDeviceSuspended','maxAutoBasalRate']
found={k:[] for k in WANT}
def walk(o,p=''):
    if isinstance(o,list):
        for i,x in enumerate(o): walk(x,f'{p}[{i}]')
    elif isinstance(o,dict):
        for k,v in o.items():
            q=f'{p}.{k}' if p else k
            if k in found and not isinstance(v,(dict,list)): found[k].append((q,v))
            walk(v,q)
walk(d)
for k,v in found.items(): print(f'{k}: {len(v)} occurrence(s)', v)
print('top_level_keys', list(d))
PY
