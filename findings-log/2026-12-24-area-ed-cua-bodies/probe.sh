#!/usr/bin/env bash
# Area ED — do the 104 B and 105 B cua.crm.settings bodies differ in content,
# and does the host pairing reproduce on a second pass?
# Claim #406. CAP 8, itemised before the first request:
#   per host, control first: 1 certainly-absent child (with header)   = 4 controls
#   subjects, pass 1: GET /hcp/configuration/public/cua.crm.settings with
#     X-System-ID: ProWeb on all four hosts                           = 4 subjects
#   4 + 4 = 8 of an 8 cap. Reproducibility is tested against the DB/DI
#   committed digests (3e412c66... / f197d88e...) at zero extra requests;
#   no second-pass re-fetch is bought — the 2026-12-24 run IS the second pass.
# GET only. Header X-System-ID: ProWeb on every request (published public
# client header, not a credential). No token, no cookie, no patient id.
# BODIES are written to scratch ($BODIES under TMPDIR) and kept only until
# the byte diff is done; only digests, sizes, mtimes and the extracted
# top-level key/value shape are kept in results.jsonl.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"; HDIR="$HERE/headers"
BODY="${BODIES:-${TMPDIR:-/tmp}/bodies-ED-406}"
LOCKDIR="/tmp/carelink-hostlocks"
mkdir -p "$HDIR" "$BODY" "$LOCKDIR"
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=8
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
KEEP=('content-type','content-length','content-encoding','cache-control','access-control-allow-headers','date','x-cache','x-amz-cf-pop')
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
  # shape only: key names + value TYPExand lengths, never values (see FINDINGS)
  def shape(v):
    if isinstance(v,dict): return {k:shape(x) for k,x in v.items()}
    if isinstance(v,list): return ['list',len(v)]
    if isinstance(v,str): return ['str',len(v)]
    if isinstance(v,bool): return ['bool',v]
    if v is None: return ['null']
    return [type(v).__name__]
  ext['shape']={k:shape(v) for k,v in j.items()} if isinstance(j,dict) else shape(j)
  ext['top_level_keys']=sorted(j.keys()) if isinstance(j,dict) else 'not-a-dict'
except Exception as e:
  ext={'parse_error':type(e).__name__,'first_120_chars':raw[:120].decode('latin-1')}
row={"seq":int(seq),"host":host,"tag":tag,"method":"GET","path":path,"role":role,
     "sent_headers":shdr,"http_status":code,"curl_exit":int(exitc),
     "body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "extraction":ext,"headers":hdrs,
     "t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} {path} -> {code} bytes={n} sha={d[:16]} keys={ext.get('top_level_keys')}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw; rmdir "$BODY" 2>/dev/null
  echo "PURGED scratch bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

log "BEGIN"
# controls first per host, then subjects — interleaved by host
req carelink.medtronic.eu        "/hcp/configuration/public/zz-ed-absent-4066" "CONTROL certainly-absent child" "ed-eu-ctrl-absent"
req carelink.medtronic.eu        "/hcp/configuration/public/cua.crm.settings"  "SUBJECT cua.crm.settings pass1"  "ed-eu-cua"
req carelink.medtronic.com       "/hcp/configuration/public/zz-ed-absent-4066" "CONTROL certainly-absent child" "ed-com-ctrl-absent"
req carelink.medtronic.com       "/hcp/configuration/public/cua.crm.settings"  "SUBJECT cua.crm.settings pass1"  "ed-com-cua"
req carelink-support.medtronic.com "/hcp/configuration/public/zz-ed-absent-4066" "CONTROL certainly-absent child" "ed-support-ctrl-absent"
req carelink-support.medtronic.com "/hcp/configuration/public/cua.crm.settings"  "SUBJECT cua.crm.settings pass1"  "ed-support-cua"
req carelinkhp.minimed.eu        "/hcp/configuration/public/zz-ed-absent-4066" "CONTROL certainly-absent child" "ed-hp-ctrl-absent"
req carelinkhp.minimed.eu        "/hcp/configuration/public/cua.crm.settings"  "SUBJECT cua.crm.settings pass1"  "ed-hp-cua"
log "END"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
