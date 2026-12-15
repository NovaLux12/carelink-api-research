#!/usr/bin/env bash
# Area DW — live probe reproduction. Cap: 3 GETs. This script issues 2.
# GET only. No auth, no token, no cookies. Compressed (host gzips unconditionally).
# Bodies are hashed and grepped, then destroyed. Nothing is written to the repo.
set -euo pipefail

HOST="https://carelink.minimed.eu"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36"
WORK="${TMPDIR:-/tmp}/dw.$$"
mkdir -p "$WORK"; trap 'rm -rf "$WORK"' EXIT

echo "== request 1/2: portal entry =="
curl -sS --compressed -o "$WORK/page.html" \
     -w 'HTTP:%{http_code} BYTES:%{size_download} CT:%{content_type}\n' \
     --max-time 30 -A "$UA" "$HOST/"
sha256sum "$WORK/page.html"
grep -oE 'src="[^"]*\.js"' "$WORK/page.html" | sort -u

sleep 3   # >= 2.5 s between requests to the same host

echo "== request 2/2: eager bundle =="
ASSET=$(grep -oE '[A-Za-z0-9._-]*main[.-][A-Za-z0-9._-]*\.js' "$WORK/page.html" | head -1)
echo "asset: $ASSET"
curl -sS --compressed -o "$WORK/bundle.js" \
     -w 'HTTP:%{http_code} BYTES:%{size_download} CT:%{content_type}\n' \
     --max-time 120 -A "$UA" "$HOST/$ASSET"
sha256sum "$WORK/bundle.js"
wc -c < "$WORK/bundle.js"

echo "== sweep (with controls) =="
python3 - "$WORK/bundle.js" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
tokens = ["bolusAmount", "dataValues", "maxAutoBasalRate", "insulinUnits",
          "programmedFastAmount", "deliveredFastAmount", "iconIdentifier",
          "AUTO_BASAL_DELIVERY"]
controls = ["deviceModel", "ngModel", "insulin", "getDeviceModelMapping"]
for t in tokens:
    s = 0; idx = []
    while True:
        i = b.find(t.encode(), s)
        if i < 0: break
        idx.append(i); s = i + 1
    print(f"{t:22} {len(idx):4} {idx[:10]}")
print("-- controls --")
for t in controls:
    print(f"{t:22} {b.count(t.encode()):4}")
PY
