#!/usr/bin/env bash
# Area CU — On a `/hcp/` subtree that actually answers a page, does the bare-vs-slashed pair disagree — and is the root-only asymmetry a property of the `/hcp` selector itself?
# Claim: NovaLux12/carelink-api-research#336. Branch research/ct-cu.
#
# CAP ITEMISATION — written before the first request. Cap is 14.
#   2 hosts x 3 pairs = 12 issued of a 14 cap.
#     bare/slash pair 1  /hcp/configuration/public/pow.crm.settings  [bare recorded 200, 96/97 B]
#     bare/slash pair 2  /hcp/configuration/public/cua.crm.settings  [bare recorded 200, 104/105 B]
#     bare/slash pair 3  /hcp/configuration/public/logbook.supported.entry.types [bare recorded 200, 226 B]
# GET only, anonymous, no token, no cookie, no wordlist.
# sleep 2.7 s INSIDE the per-host flock, so the >=2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/cu-scratch"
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
print(f"seq={seq} {host} GET {path} -> {code} bytes={n} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

host_sweep() {
  local host="$1" hs="$2"
  log "BEGIN host=$host"
  req "$host" /hcp/configuration/public/pow.crm.settings "CONTROL bare live config page (recorded 200)" "$hs-01-pow-bare" || return 0
  req "$host" /hcp/configuration/public/pow.crm.settings/ "SUBJECT slashed form of pow.crm.settings" "$hs-02-pow-slash" || return 0
  req "$host" /hcp/configuration/public/cua.crm.settings "CONTROL bare live config page (recorded 200)" "$hs-03-cua-bare" || return 0
  req "$host" /hcp/configuration/public/cua.crm.settings/ "SUBJECT slashed form of cua.crm.settings" "$hs-04-cua-slash" || return 0
  req "$host" /hcp/configuration/public/logbook.supported.entry.types "CONTROL bare live config page (recorded 200)" "$hs-05-logbook-bare" || return 0
  req "$host" /hcp/configuration/public/logbook.supported.entry.types/ "SUBJECT slashed form of logbook.supported.entry.types" "$hs-06-logbook-slash" || return 0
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
