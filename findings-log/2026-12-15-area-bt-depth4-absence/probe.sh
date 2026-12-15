#!/usr/bin/env bash
# Area BT — Does an absent sibling at depth 4 under hcp/patients/otc-linking/code/ answer 404, while the recorded email/send leaf still answers 405?
# Claim: NovaLux12/carelink-api-research#324. Branch research/request-lanes-bt-bg-bw.
#
# CAP ITEMISATION — written before the first request. Cap is 4.
#   Per host (2 hosts), in this order:
#   1  SUBJECT    GET /hcp/patients/otc-linking/code/zz-bt-absent-3141
#   1  POSITIVE   GET /hcp/patients/otc-linking/code/email/send
#   2 hosts x 2 cells = 4 issued of a 4 cap.

# Empty-body GET only, anonymous, no token, no cookie, no wordlist.
# sleep 2.7 s INSIDE each per-host flock, so the >=2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/bt-scratch"
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.7
CAP=4
METHOD=GET
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# req <host> <path> <role> <tag> [header]
req() {
  local host="$1" path="$2" role="$3" tag="$4" hdr="${5:-}"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}')
  if [ "$METHOD" = "OPTIONS" ]; then cargs+=(--request OPTIONS); fi
  if [ -n "$hdr" ]; then cargs+=(-H "$hdr"); fi
  local lock="$REPO/.loop/host-$host.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$METHOD" "$hdr" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td, method, hdr) = sys.argv[1:17]
KEEP = ('content-type','content-length','content-encoding','allow','server','vary',
        'cache-control','access-control-allow-origin','access-control-allow-methods',
        'access-control-allow-headers','access-control-expose-headers',
        'last-modified','etag','date','location')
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
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
       "role": role, "sent_headers": hdr if hdr else "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "content_length": hdrs.get('content-length','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} {method} {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} allow={hdrs.get('allow','-')} sha256={d[:16]}")
PY2
  log "seq=$SEQ $METHOD https://$host$path status=$code exit=$exitc tag=$tag"
}

all() {
  local host short
  for host in carelink.medtronic.eu carelink-support.medtronic.com; do
    case "$host" in carelink.medtronic.eu) short=eu ;; carelink-support.medtronic.com) short=support ;; esac
    log "BEGIN host=$host"
    req "$host" /hcp/patients/otc-linking/code/zz-bt-absent-3141 "SUBJECT absent depth-4 sibling: fabricated child at the same depth as the recorded leaf" "bt-$short-absent" || return 0
    req "$host" /hcp/patients/otc-linking/code/email/send "POSITIVE leaf: AQ-recorded POST-only leaf; expect 405 + Allow: POST, OPTIONS" "bt-$short-leaf" || return 0
    log "END host=$host"
  done

}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
