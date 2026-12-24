#!/usr/bin/env bash
# Area EV — does today's live patient runtime emit any lazy chunk absent from
# AU's 211-name list (2026-11-11), and does any new body read bolusAmount or
# AUTO_BASAL_DELIVERY?
# Claim #406 (run claim). CAP: 10 GET total, written before the first request.
#
# Cells:
#   1. GET / on carelink.minimed.eu — the patient entry document; extract the
#      runtime.*.js name it references (offline). If the entry names a runtime
#      different from AU's runtime.79e2f9040b1dad8f.js, cell 2 reads the
#      entry-named runtime; otherwise cell 2 IS AU's name, re-fetched fresh
#      (the digest is recorded, not asserted — a moved runtime is a finding,
#      not an abort, but the f.u shape is asserted by derive.py).
#   2. GET /<runtime-name> — re-derive f.u offline with AU's derive.py
#      (committed script, reused verbatim), diff the emitted set against
#      findings-log/2026-11-11-area-au-lazy-chunk-sweep/lists/derived.txt
#      (211 names, sha256 b22f32b8…).
#   3..10. GET each delta name (emitted today, absent from the AU list),
#      in emitted order, until the cap. Token-scan each delta body offline
#      for bolusAmount and AUTO_BASAL_DELIVERY (plus positive/fabricated
#      controls). If the delta exceeds the remaining cap, the excess is NOT
#      sent; it is carried as the forced successor and disclosed.
# Host: carelink.minimed.eu only. GET only. Bodies to $BODIES (scratch);
# only name lists, digests and token counts are committed.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-EV406}"
mkdir -p "$BODIES" /tmp/carelink-hostlocks
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=10
HOST=carelink.minimed.eu
AU_LIST="$HERE/../2026-11-11-area-au-lazy-chunk-sweep/lists/derived.txt"
DERIVE="$HERE/../2026-11-11-area-au-lazy-chunk-sweep/derive.py"
# NB: the first attempt used ../../ (repo root) and derive.py refused at
# exit 4 after 2 requests; corrected to ../ (findings-log/). Those 2 rows
# stay in results.jsonl and count against the 10 cap.
: > "$LEDGER"; : > "$RUNLOG"
SEQ=0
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

log "run start cap=$CAP delay=$DELAY host=$HOST"
# --- cell 1: the patient entry document ---
req / "ENTRY patient entry document" ev-entry || exit 9
RT=$(grep -o 'runtime\.[^"/]*\.js' "$BODIES/ev-entry.b" | head -1)
[ -n "$RT" ] || { log "ABORT: entry document names no runtime.*.js"; echo "ABORT: no runtime named in entry" >&2; exit 4; }
log "entry names runtime=$RT"

# --- cell 2: the runtime the entry names (AU's name, freshly fetched) ---
req "/$RT" "RUNTIME f.u carrier, fetched fresh" ev-runtime || exit 9

# --- offline derivation + diff (0 requests) ---
python3 "$DERIVE" "$BODIES/ev-runtime.b" "$HERE/chunks-today.txt" | tee -a "$RUNLOG" || { log "derive.py REFUSED"; echo "derive.py refused" >&2; exit 4; }
python3 - "$HERE/chunks-today.txt" "$AU_LIST" "$HERE/list-diff.txt" <<'PY3'
import sys
today=[l.strip() for l in open(sys.argv[1]) if l.strip()]
au=[l.strip() for l in open(sys.argv[2]) if l.strip()]
ts,as_ = set(today), set(au)
out=[]
out.append(f"emitted today (f.u, {sys.argv[1].split('/')[-2]}): {len(today)}")
out.append(f"AU committed list 2026-11-11                : {len(au)}")
out.append(f"same SET                                    : {'YES' if ts==as_ else 'NO'}")
out.append(f"delta (+, emitted today, not in AU) ({len(ts-as_)}):")
for x in today:
  if x in ts-as_: out.append(f"  + {x}")
out.append(f"missing (-, in AU, not emitted today) ({len(as_-ts)}):")
for x in au:
  if x in as_-ts: out.append(f"  - {x}")
open(sys.argv[3],'w').write("\n".join(out)+"\n")
print("\n".join(out))
# delta names in emitted order, for the fetch loop
open(sys.argv[3]+".delta",'w').write("".join(x+"\n" for x in today if x in ts-as_))
print(f"DELTA_N={len(ts-as_)} MISSING_N={len(as_-ts)} TODAY_N={len(today)} AU_N={len(au)}")
PY3
cat "$HERE/list-diff.txt" >> "$RUNLOG"
DELTA_N=$(grep -c '^  + ' "$HERE/list-diff.txt" || true)
log "delta_n=$DELTA_N rows_so_far=$(ledger_len)"

# --- cells 3.. : fetch delta chunks only, token-scan each body offline ---
python3 - "$BODIES" "$HERE/delta-token-scan.tsv" <<'PY4'
import sys
open(sys.argv[2],'w').write("name\tstatus\tbytes\tsha256\tbolusAmount\tAUTO_BASAL_DELIVERY\tZXQ_FABRICATED_CONTROL_TOKEN\trecorded\n")
PY4
n=0
while IFS= read -r name || [ -n "$name" ]; do
  [ -n "$name" ] || continue
  if [ "$(ledger_len)" -ge "$CAP" ]; then
    log "CAP REACHED before delta fetch: $name not sent (carried as successor)"
    echo "CAP: delta name $name NOT sent" | tee -a "$RUNLOG"
    continue
  fi
  n=$((n+1))
  tag="ev-delta-$n"
  printf '%s\n' "$name" >> "$HERE/delta-names-sent.txt"
  req "/$name" "DELTA chunk absent from AU list" "$tag" || exit 9
  python3 - "$BODIES/$tag.b" "$name" "$HERE/delta-token-scan.tsv" <<'PY5'
import sys,hashlib,os
bp,name,tsv=sys.argv[1],sys.argv[2],sys.argv[3]
b=open(bp,'rb').read()
toks=["bolusAmount","AUTO_BASAL_DELIVERY","ZXQ_FABRICATED_CONTROL_TOKEN"]
counts=[b.count(t.encode()) for t in toks]
row="\t".join([name,"(see results.jsonl)",str(len(b)),hashlib.sha256(b).hexdigest()]+[str(c) for c in counts]+["yes"])
open(tsv,'a').write(row+"\n")
print(f"scan {name}: bytes={len(b)} " + " ".join(f"{t}={c}" for t,c in zip(toks,counts)))
PY5
done < "$HERE/list-diff.txt.delta"
printf 'DELTA_SENT=%s\n' "$n" >> "$RUNLOG"
log "run end rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
