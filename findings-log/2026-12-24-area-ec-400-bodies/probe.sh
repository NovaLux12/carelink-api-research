#!/usr/bin/env bash
# Area EC — what do the four 237 B 400 body texts say, and what is the 401 error string?
# Claim #406. CAP 6, itemised before the first request:
#   per host, control first: 1 certainly-absent child (with header)
#   .com: 400 search bare, 400 search?arg0=test, 401 otc-linking/allowed  (3 subjects)
#   .eu:  400 search bare                                                (1 subject)
#   2 controls + 4 subjects = 6 of a 6 cap.
# GET only. Header X-System-ID: ProWeb on every request (published public
# client header, not a credential). No token, no cookie, no patient id.
# Bodies are written to scratch ($BODIES under TMPDIR), never into this
# directory; only digests, sizes, mtimes and the extracted vendor error
# strings (the lane subject) are kept in results.jsonl.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"; HDIR="$HERE/headers"
BODY="${BODIES:-${TMPDIR:-/tmp}/bodies-EC-406}"
LOCKDIR="/tmp/carelink-hostlocks"
mkdir -p "$HDIR" "$BODY" "$LOCKDIR"
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=6
HDR="X-System-ID: ProWeb"
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag\"" "$LEDGER" 2>/dev/null; then log "SKIP $tag already in ledger"; return 0; fi
  SEQ=$((SEQ+1))
  local out="$BODY/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="$LOCKDIR/$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -H "$HDR" -D "$out.h.raw" -o "$out.b" \
         -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$HDR" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,kept,seq,host,tag,path,role,code,exitc,tq,ts,td,shdr)=sys.argv[1:16]
KEEP=('content-type','content-length','date','server','cache-control','access-control-allow-headers','www-authenticate','x-cache','x-amz-cf-pop')
hdrs={}; status=''
if os.path.exists(hp):
  for line in open(hp,'rb').read().decode('latin-1').splitlines():
    if line.startswith('HTTP/'): status=line.strip()
    elif ':' in line:
      k,v=line.split(':',1)
      if k.strip().lower() in KEEP: hdrs[k.strip().lower()]=v.strip()
open(kept,'w',encoding='utf-8').write(status+'\n'+''.join(f'{k}: {v}\n' for k,v in sorted(hdrs.items())))
raw=open(bp,'rb').read() if os.path.exists(bp) else b''
n=len(raw); d=hashlib.sha256(raw).hexdigest() if n else ''
mt=int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
ext={}
try:
  j=json.loads(raw.decode('utf-8'))
  if isinstance(j,dict) and 'validationErrors' in j:
    ve=j['validationErrors']
    ext['validation_errors']=[{'field':e.get('field'),'message':e.get('message'),'params':e.get('params')} if isinstance(e,dict) else e for e in ve]
    ext['field_order']=[e.get('field') for e in ve if isinstance(e,dict)]
  elif isinstance(j,dict) and 'error' in j:
    ext['error']=j['error']
  ext['top_level_keys']=sorted(j.keys()) if isinstance(j,dict) else 'not-a-dict'
except Exception as e:
  ext={'parse_error':type(e).__name__}
row={"seq":int(seq),"host":host,"tag":tag,"method":"GET","path":path,"role":role,
     "sent_headers":shdr,"http_status":code,"curl_exit":int(exitc),
     "body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "www_authenticate":hdrs.get('www-authenticate','(none)'),
     "extraction":ext,"headers":hdrs,
     "t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} {path} -> {code} bytes={n} sha={d[:16]} fields={ext.get('field_order')} error={ext.get('error')}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw; rmdir "$BODY" 2>/dev/null
  echo "PURGED scratch bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

log "BEGIN"
# controls first per host, then subjects
req carelink.medtronic.com "/hcp/patients/zz-ec-absent-4066"          "CONTROL certainly-absent child" "ec-com-ctrl-absent"
req carelink.medtronic.com "/hcp/patients/care-partner/search"       "SUBJECT 400 search bare"        "ec-com-search-bare"
req carelink.medtronic.com "/hcp/patients/care-partner/search?arg0=test" "SUBJECT 400 search arg0=test" "ec-com-search-arg0"
req carelink.medtronic.com "/hcp/patients/otc-linking/allowed"        "SUBJECT 401 otc-linking allowed" "ec-com-otc-allowed"
req carelink.medtronic.eu "/hcp/patients/zz-ec-absent-4066"          "CONTROL certainly-absent child" "ec-eu-ctrl-absent"
req carelink.medtronic.eu "/hcp/patients/care-partner/search"       "SUBJECT 400 search bare"        "ec-eu-search-bare"
log "END"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
