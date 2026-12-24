#!/usr/bin/env bash
# Area EV phase 3 — delta fetches within the shared 10-request cap.
#
# State: 2 requests spent (entry + runtime), 8 remain. The name-set delta
# against AU's 211 is 221 names (every emitted name is new: 202 ids kept
# their id with a new hash, 19 ids are new). Fetching all 221 is impossible
# under the cap, so the 8 fetches are spent deterministically on the
# highest-information subset: the NEW-Let id chunks (ids absent from AU),
# first 8 in emitted (f.u) order. The other 11 new-id chunks and all 202
# rehashed-id chunks are NOT sent; they are the forced successor.
# Each fetched body is token-scanned offline for bolusAmount and
# AUTO_BASAL_DELIVERY (plus the fabricated-token control), before the
# next request is queued.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-EV406}"
mkdir -p "$BODIES" /tmp/carelink-hostlocks
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=10
HOST=carelink.minimed.eu
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }
req() {
  local path="$1" role="$2" tag="$3"
  cap_guard || return 1; SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="/tmp/carelink-hostlocks/host-$HOST.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' --request GET "https://$HOST$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$SEQ" "$HOST" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,seq,host,tag,path,role,code,exitc,tq,ts,td)=sys.argv[1:14]
KEEP=('content-type','content-length','content-encoding','allow','server','vary','cache-control','access-control-allow-origin','access-control-allow-methods','access-control-allow-headers','access-control-expose-headers','last-modified','etag','date','location','content-security-policy','x-content-type-options','strict-transport-security','x-amz-cf-pop','x-frame-options')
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
row={"seq":int(seq),"host":host,"tag":tag,"method":"GET","path":path,"role":role,
     "sent_headers":"(none)","http_status":code,"curl_exit":int(exitc),
     "status_line":status,"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "content_length":hdrs.get('content-length','(none)'),
     "content_encoding":hdrs.get('content-encoding','(none)'),
     "allow":hdrs.get('allow','(none)'),"server":hdrs.get('server','(none)'),
     "headers":hdrs,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} GET {path} -> {code} bytes={n} ct={hdrs.get('content-type','-')} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$HOST$path status=$code exit=$exitc tag=$tag"
}

log "phase3 start: rows_so_far=$(ledger_len) cap=$CAP"
# --- offline selection (0 requests): the set diff, both counts stated ---
python3 - "$HERE/chunks-today.txt" "$HERE/../2026-11-11-area-au-lazy-chunk-sweep/lists/derived.txt" \
        "$HERE/list-diff.txt" "$HERE/delta-newid.txt" "$HERE/delta-names-sent.txt" <<'PY3'
import sys
today=[l.strip() for l in open(sys.argv[1]) if l.strip()]
au=[l.strip() for l in open(sys.argv[2]) if l.strip()]
ts,as_ = set(today), set(au)
def pid(n): return n.rsplit(".",2)[0]
tids={pid(n):n for n in today}; aids={pid(n):n for n in au}
new_ids=[pid(n) for n in today if pid(n) not in aids]
gone_ids=[pid(n) for n in au if pid(n) not in tids]
rehashed=[i for i in tids if i in aids and tids[i]!=aids[i]]
out=[]
out.append(f"emitted today (f.u re-derived 2026-12-24)   : {len(today)}")
out.append(f"AU committed list (2026-11-11)              : {len(au)}")
out.append(f"name-set delta (emitted today, not in AU)   : {len(ts-as_)}")
out.append(f"name-set missing (in AU, not emitted today) : {len(as_-ts)}")
out.append(f"ids in both, hash changed                   : {len(rehashed)}")
out.append(f"ids only today (new-id names)               : {len(new_ids)}")
for n in today:
  if pid(n) in set(new_ids): out.append(f"  +newid {n}")
out.append(f"ids only in AU (dropped)                    : {len(gone_ids)}")
for n in au:
  if pid(n) in set(gone_ids): out.append(f"  -dropped {n}")
open(sys.argv[3],'w').write("\n".join(out)+"\n")
print("\n".join(out))
# selection: new-id names in emitted order, first 8 (the remaining cap)
sel=[n for n in today if pid(n) in set(new_ids)][:8]
open(sys.argv[4],'w').write("".join(n+"\n" for n in sel))
open(sys.argv[5],'w').write("".join(n+"\n" for n in sel))
print(f"SELECTED_N={len(sel)} NEWID_TOTAL={len(new_ids)} REHASHED={len(rehashed)} DROPPED={len(gone_ids)}")
PY3
cat "$HERE/list-diff.txt" >> "$RUNLOG"

python3 - "$HERE/delta-token-scan.tsv" <<'PY4'
import sys
open(sys.argv[1],'w').write("name\tid_class\tbytes\tsha256\tbolusAmount\tAUTO_BASAL_DELIVERY\tZXQ_FABRICATED_CONTROL_TOKEN\n")
PY4
n=0
while IFS= read -r name || [ -n "$name" ]; do
  [ -n "$name" ] || continue
  n=$((n+1)); tag="ev-delta-$n"
  req "/$name" "DELTA new-id chunk absent from AU list" "$tag" || exit 9
  python3 - "$BODIES/$tag.b" "$name" "newid" "$HERE/delta-token-scan.tsv" <<'PY5'
import sys,hashlib
bp,name,cls,tsv=sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4]
b=open(bp,'rb').read()
toks=["bolusAmount","AUTO_BASAL_DELIVERY","ZXQ_FABRICATED_CONTROL_TOKEN"]
counts=[b.count(t.encode()) for t in toks]
open(tsv,'a').write("\t".join([name,cls,str(len(b)),hashlib.sha256(b).hexdigest()]+[str(c) for c in counts])+"\n")
print(f"scan {name}: bytes={len(b)} " + " ".join(f"{t}={c}" for t,c in zip(toks,counts)))
PY5
done < "$HERE/delta-newid.txt"
log "phase3 end: delta sent=$n rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP DELTA_SENT=$n"
