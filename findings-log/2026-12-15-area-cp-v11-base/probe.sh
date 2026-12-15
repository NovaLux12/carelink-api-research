#!/usr/bin/env bash
# Area CP — At base `v11` on `clcloud.minimed.com`, does any tail return the 109-country three-entry document, or is the whole `v11` base pinned to the 99-country legacy class?
# Claim: NovaLux12/carelink-api-research#329. Branch research/cp-cn.
#
# CAP ITEMISATION — written before the first request. Cap is 4.
#   1  CONTROL    GET /connect/carepartner/v11/discover/android/3.9   (recorded 99 / 18105 B)
#   3  SUBJECTS   GET /connect/carepartner/v11/discover/android/{3.5,3.7,3.8}
#   1 host (clcloud.minimed.com) x 4 cells = 4 issued of a 4 cap.
# GET only, anonymous, no token, no cookie, no wordlist.
# sleep 2.7 s INSIDE the per-host flock, so the >=2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/cp-scratch"
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.7
CAP=4
HOST="clcloud.minimed.com"
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

req() {
  local path="$1" role="$2" tag="$3"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="$REPO/.loop/host-$HOST.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$HOST$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$HOST" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$out.b" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td, bodyp) = sys.argv[1:16]
KEEP = ('content-type','content-length','content-encoding','allow','server','vary',
        'cache-control','access-control-allow-origin','access-control-allow-methods',
        'access-control-allow-headers','access-control-expose-headers','etag','date','location')
hdrs = {}
status = ''
if os.path.exists(hp):
    for line in open(hp, 'rb').read().decode('latin-1').splitlines():
        if line.startswith('HTTP/'):
            status = line.strip()
        elif ':' in line:
            k, v = line.split(':', 1)
            if k.strip().lower() in KEEP:
                hdrs[k.strip().lower()] = v.strip()
with open(kept, 'w', encoding='utf-8') as f:
    f.write(status + '\n')
    for k, v in sorted(hdrs.items()):
        f.write(f'{k}: {v}\n')
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
extra = {}
try:
    j = json.loads(open(bodyp, encoding='utf-8', errors='replace').read())
    if isinstance(j, dict):
        sc = j.get('supportedCountries')
        if isinstance(sc, list):
            extra['n_supported_countries'] = len(sc)
        for k in ('baseUrlCumulus', 'baseUrlPde'):
            if k in j: extra[k] = j[k]
        for k in ('CP', 'clin'):
            if isinstance(j.get(k), list): extra['n_cp'] = len(j[k])
except Exception:
    pass
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "content_length": hdrs.get('content-length','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
row.update(extra)
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} bytes={n} sha={d[:16]} {extra}")
PY2
  log "seq=$SEQ GET https://$HOST$path status=$code exit=$exitc tag=$tag"
}

all() {
  log "BEGIN host=$HOST"
  req /connect/carepartner/v11/discover/android/3.9 "CONTROL recorded v11 3.9: expected 200, 99 countries, 18105 B" "cp-c1-v11-3.9" || return 0
  req /connect/carepartner/v11/discover/android/3.5 "SUBJECT absent tail at .com v11" "cp-s1-v11-3.5" || return 0
  req /connect/carepartner/v11/discover/android/3.7 "SUBJECT absent tail at .com v11" "cp-s2-v11-3.7" || return 0
  req /connect/carepartner/v11/discover/android/3.8 "SUBJECT absent tail at .com v11" "cp-s3-v11-3.8" || return 0
  log "END host=$HOST"
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
