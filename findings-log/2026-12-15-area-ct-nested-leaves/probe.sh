#!/usr/bin/env bash
# Area CT — Do the other deeply nested `hcp/patients/` leaves match the 404/405 split at their own depth — and is the `405 + Allow: POST, OPTIONS` value identical across them?
# Claim: NovaLux12/carelink-api-research#335. Branch research/ct-cu.
#
# CAP ITEMISATION — written before the first request. Cap is 14.
#   2 hosts x (1 positive control + 2 absence controls + 3 literals) = 12 issued of a 14 cap.
#     positive control  GET /hcp/patients/otc-linking/code/email/send      (recorded 405 POST, OPTIONS)
#     absence depth 4   GET /hcp/patients/otc-linking/code/zz-ct-absent-4173
#     absence depth 2   GET /hcp/patients/otc-linking/zz-ct-absent-d2
#     subjects          GET /hcp/patients/otc-linking/code/sms/send
#                       GET /hcp/patients/otc-linking/allowed
#                       GET /hcp/patients/care-partner/search
# GET only, anonymous, no token, no cookie, no wordlist.
# sleep 2.7 s INSIDE the per-host flock, so the >=2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/ct-scratch"
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.7
CAP=14
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="$REPO/.loop/host-$host.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td) = sys.argv[1:15]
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
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "content_length": hdrs.get('content-length','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} bytes={n} allow={hdrs.get('allow','-')} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

host_sweep() {
  local host="$1" hs="$2"
  log "BEGIN host=$host"
  req "$host" /hcp/patients/otc-linking/code/email/send "CONTROL positive: recorded 405 + Allow: POST, OPTIONS" "$hs-01-email-send" || return 0
  req "$host" /hcp/patients/otc-linking/code/zz-ct-absent-4173 "CONTROL absence depth 4: expect 404 0 B no Content-Type" "$hs-02-absent-d4" || return 0
  req "$host" /hcp/patients/otc-linking/zz-ct-absent-d2 "CONTROL absence depth 2: expect 404 0 B no Content-Type" "$hs-03-absent-d2" || return 0
  req "$host" /hcp/patients/otc-linking/code/sms/send "SUBJECT nested leaf sms/send (AQ: 405 POST-only on carelinkhp)" "$hs-04-sms-send" || return 0
  req "$host" /hcp/patients/otc-linking/allowed "SUBJECT nested leaf otc-linking/allowed (AQ: 412 header-gated on carelinkhp)" "$hs-05-allowed" || return 0
  req "$host" /hcp/patients/care-partner/search "SUBJECT nested leaf care-partner/search (AQ: 412 header-gated on carelinkhp)" "$hs-06-search" || return 0
  log "END host=$host"
}

all() {
  host_sweep carelink.medtronic.eu eu
  host_sweep carelink-support.medtronic.com sup
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
