#!/usr/bin/env bash
# Area DI — probe lane (header-present slash pairs on the two untested hosts)
# Claim: NovaLux12/carelink-api-research#370
# CAP: 8 cells, written before the first request.
#
# 2 hosts x 2 keys x 2 forms = 8.
# Header sent on every cell: X-System-ID: ProWeb (documented public header, no
# token, no cookie, no patient id).
# Bodies are written to $BODIES (scratch, TMPDIR), NOT into this area directory.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-DI}"
mkdir -p "$BODIES"
UA="carelink-bridge-research/1.0"; DELAY=2.7; CAP=8
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }
req() {
  local host="$1" method="$2" path="$3" role="$4" tag="$5" hdr="${6:-}"
  cap_guard || return 1; SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' --request "$method")
  if [ -n "$hdr" ]; then cargs+=(-H "$hdr"); fi
  local lock="${TMPDIR:-/tmp}/host-$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$method" "$hdr" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,seq,host,tag,path,role,code,exitc,tq,ts,td,method,hdr)=sys.argv[1:16]
KEEP=('content-type','content-length','content-encoding','allow','server','vary','cache-control','access-control-allow-origin','access-control-allow-methods','access-control-allow-headers','access-control-expose-headers','last-modified','etag','date','location','content-security-policy','x-content-type-options','strict-transport-security','x-amz-cf-pop','x-amz-cf-id')
hdrs={}; status=''
if os.path.exists(hp):
  for line in open(hp,'rb').read().decode('latin-1').splitlines():
    if line.startswith('HTTP/'): status=line.strip()
    elif ':' in line:
      k,v=line.split(':',1)
      if k.strip().lower() in KEEP: hdrs[k.strip().lower()]=v.strip()
n=os.path.getsize(bp) if os.path.exists(bp) else 0
d=hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt=int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row={"seq":int(seq),"host":host,"tag":tag,"method":method,"path":path,"role":role,
     "sent_headers":hdr if hdr else "(none)","http_status":code,"curl_exit":int(exitc),
     "status_line":status,"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "content_length":hdrs.get('content-length','(none)'),
     "content_encoding":hdrs.get('content-encoding','(none)'),
     "allow":hdrs.get('allow','(none)'),"server":hdrs.get('server','(none)'),
     "headers":hdrs,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} {method} {path} -> {code} bytes={n} ct={hdrs.get('content-type','-')} sha={d[:16]}")
PY2
  log "seq=$SEQ $method https://$host$path status=$code exit=$exitc tag=$tag"
}
all() {
  H1=carelink.medtronic.com
  H2=carelinkhp.minimed.eu
  HDR="X-System-ID: ProWeb"
  # interleaved by host, so each host's floor is met twice over by the 2.7 s sleep
  req $H1 GET /hcp/configuration/public/cua.crm.settings                    "SUBJECT header-present deeper page" di-com-cua-bare   "$HDR"
  req $H2 GET /hcp/configuration/public/cua.crm.settings                    "SUBJECT header-present deeper page" di-hp-cua-bare    "$HDR"
  req $H1 GET /hcp/configuration/public/cua.crm.settings/                   "SUBJECT header-present deeper page" di-com-cua-slash   "$HDR"
  req $H2 GET /hcp/configuration/public/cua.crm.settings/                   "SUBJECT header-present deeper page" di-hp-cua-slash    "$HDR"
  req $H1 GET /hcp/configuration/public/logbook.supported.entry.types       "SUBJECT header-present deeper page" di-com-logbook-bare  "$HDR"
  req $H2 GET /hcp/configuration/public/logbook.supported.entry.types       "SUBJECT header-present deeper page" di-hp-logbook-bare   "$HDR"
  req $H1 GET /hcp/configuration/public/logbook.supported.entry.types/      "SUBJECT header-present deeper page" di-com-logbook-slash "$HDR"
  req $H2 GET /hcp/configuration/public/logbook.supported.entry.types/      "SUBJECT header-present deeper page" di-hp-logbook-slash  "$HDR"
}
case "${1:-}" in all) all ;; *) echo "usage: probe.sh all" >&2; exit 64 ;; esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
