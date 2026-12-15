#!/usr/bin/env bash
# Area DD — probe lane
# Claim: NovaLux12/carelink-api-research#349
# CAP: 15 cells, written before the first request.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"; LEDGER="$HERE/results.jsonl"; HDIR="$HERE/headers"; SCRATCH="$REPO/.loop/dd-scratch"
mkdir -p "$SCRATCH" "$HDIR"
UA="carelink-bridge-research/1.0"; DELAY=2.7; CAP=15
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }
req() {
  local host="$1" method="$2" path="$3" role="$4" tag="$5" hdr="${6:-}"
  cap_guard || return 1; SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' --request "$method")
  if [ -n "$hdr" ]; then cargs+=(-H "$hdr"); fi
  local lock="$REPO/.loop/host-$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$method" "$hdr" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,kept,seq,host,tag,path,role,code,exitc,tq,ts,td,method,hdr)=sys.argv[1:17]
KEEP=('content-type','content-length','content-encoding','allow','server','vary','cache-control','access-control-allow-origin','access-control-allow-methods','access-control-allow-headers','access-control-expose-headers','last-modified','etag','date','location','content-security-policy','x-content-type-options','strict-transport-security','x-amz-cf-pop','x-amz-cf-id')
hdrs={}; status=''
if os.path.exists(hp):
  for line in open(hp,'rb').read().decode('latin-1').splitlines():
    if line.startswith('HTTP/'): status=line.strip()
    elif ':' in line:
      k,v=line.split(':',1)
      if k.strip().lower() in KEEP: hdrs[k.strip().lower()]=v.strip()
open(kept,'w',encoding='utf-8').write(status+'\n'+''.join(f'{k}: {v}\n' for k,v in sorted(hdrs.items())))
n=os.path.getsize(bp) if os.path.exists(bp) else 0
d=hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt=int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row={"seq":int(seq),"host":host,"tag":tag,"method":method,"path":path,"role":role,"sent_headers":hdr if hdr else "(none)","http_status":code,"curl_exit":int(exitc),"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,"content_type":hdrs.get('content-type','(none)'),"allow":hdrs.get('allow','(none)'),"content_length":hdrs.get('content-length','(none)'),"content_encoding":hdrs.get('content-encoding','(none)'),"server":hdrs.get('server','(none)'),"headers":hdrs,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} {method} {path} -> {code} bytes={n} allow={hdrs.get('allow','-')} sha={d[:16]}")
PY2
  log "seq=$SEQ $method https://$host$path status=$code exit=$exitc tag=$tag"
}
all() {
  req carelink.medtronic.com GET /hcp/configuration/public/pow.crm.settings "CONTROL 200 page" dd-com-01 
  req carelink.medtronic.com GET /hcp/patients/zz-dd-absent-3141 "CONTROL absent 404" dd-com-02 
  req carelink.medtronic.com GET /hcp/patients/otc-linking/allowed "SUBJECT 412 gated" dd-com-03 
  req carelink.medtronic.com GET /hcp/patients/addPatient "SUBJECT GET 405" dd-com-04 
  req carelink.medtronic.com GET /main.fb5f8cb7eb60c4d5.js "SUBJECT static asset 200" dd-com-05 
  req carelink.medtronic.eu GET /hcp/configuration/public/pow.crm.settings "CONTROL 200 page" dd-eu-01 
  req carelink.medtronic.eu GET /hcp/patients/zz-dd-absent-3141 "CONTROL absent 404" dd-eu-02 
  req carelink.medtronic.eu GET /hcp/patients/otc-linking/allowed "SUBJECT 412 gated" dd-eu-03 
  req carelink.medtronic.eu GET /hcp/patients/addPatient "SUBJECT GET 405" dd-eu-04 
  req carelink.medtronic.eu GET /main.fb5f8cb7eb60c4d5.js "SUBJECT static asset 200" dd-eu-05 
  req carelink-support.medtronic.com GET /hcp/configuration/public/pow.crm.settings "CONTROL 200 page" dd-support-01 
  req carelink-support.medtronic.com GET /hcp/patients/zz-dd-absent-3141 "CONTROL absent 404" dd-support-02 
  req carelink-support.medtronic.com GET /hcp/patients/otc-linking/allowed "SUBJECT 412 gated" dd-support-03 
  req carelink-support.medtronic.com GET /hcp/patients/addPatient "SUBJECT GET 405" dd-support-04 
  req carelink-support.medtronic.com GET /main.fb5f8cb7eb60c4d5.js "SUBJECT static asset 200" dd-support-05 
}
case "${1:-}" in all) all ;; *) echo "usage: probe.sh all" >&2; exit 64 ;; esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
