#!/usr/bin/env bash
# Area EA probe — 0 vendor requests. Scans a saved DV payload JSON file given as $1.
# No payload file is committed here. Re-run the DV probe to fetch one (2 GETs):
# (see findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md)
# or pass any saved 24-byte {"deviceFamily":"BLE_X"} body.
set -euo pipefail
PAYLOAD="${1:-}"
if [ -z "$PAYLOAD" ] || [ ! -f "$PAYLOAD" ]; then
  echo "usage: $0 <dv-payload.json> — no evidence file committed; fetch one by re-running the two GETs described in findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md" >&2
  exit 2
fi
python3 - "$PAYLOAD" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
WANT = ['therapyAlgorithmState','plgmLgsState','pumpBannerState','medicalDeviceSuspended','maxAutoBasalRate']
found = {k: [] for k in WANT}
def walk(o, p=''):
    if isinstance(o, list):
        for i, x in enumerate(o): walk(x, f'{p}[{i}]')
    elif isinstance(o, dict):
        for k, v in o.items():
            q = f'{p}.{k}' if p else k
            if k in found and not isinstance(v, (dict, list)): found[k].append((q, v))
            walk(v, q)
walk(d)
for k, v in found.items(): print(f'{k}: {len(v)} occurrence(s)', v)
print('top_level_keys', list(d))
PY
