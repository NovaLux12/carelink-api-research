#!/usr/bin/env bash
# Area CY — v11 tail table boundary across three discovery hosts. Claim #352. CAP 9 cells.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"; LEDGER="$HERE/results.jsonl"; HDIR="$HERE/headers"; SCRATCH="$REPO/.loop/cy-scratch"
mkdir -p "$SCRATCH" "$HDIR"; UA="carelink-bridge-research/1.0"; DELAY=2.7; CAP=9
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }
req() {
  local host="$1" tail="$2" path="/connect/carepartner/v11/discover/android/$2" tag="$3"
  cap_guard || return 1; SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="$REPO/.loop/host-$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tail" "$path" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,kept,seq,host,tail,path,code,exitc,tq,ts,td)=sys.argv[1:14]
hdrs={}; status=''
if os.path.exists(hp):
  for line in open(hp,'rb').read().decode('latin-1').splitlines():
    if line.startswith('HTTP/'): status=line.strip()
    elif ':' in line:
      k,v=line.split(':',1)
      if k.strip().lower() in ('content-type','content-length','date'): hdrs[k.strip().lower()]=v.strip()
open(kept,'w',encoding='utf-8').write(status+'\n'+''.join(f'{k}: {v}\n' for k,v in sorted(hdrs.items())))
n=os.path.getsize(bp) if os.path.exists(bp) else 0
d=hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt=int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row={"seq":int(seq),"host":host,"tail":tail,"tag":kept.split('/')[-1],"path":path,"method":"GET","sent_headers":"(none)","http_status":code,"curl_exit":int(exitc),"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,"content_type":hdrs.get('content-type','(none)'),"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} tail={tail} -> {code} bytes={n} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}
log "BEGIN"; 
req clcloud.minimed.com 3.4 cy-com-01 || true
req clcloud.minimed.com 3.5 cy-com-02 || true
req clcloud.minimed.com 3.51 cy-com-03 || true
req clcloud.minimed.com 3.55 cy-com-04 || true
req clcloud.minimed.com 3.6 cy-com-05 || true
req clcloud.minimed.eu 3.5 cy-eu-06 || true
req clcloud.minimed.eu 3.6 cy-eu-07 || true
req clcloud-trials.minimed.com 3.5 cy-trials-08 || true
req clcloud-trials.minimed.com 3.6 cy-trials-09 || true
log "END"; echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
