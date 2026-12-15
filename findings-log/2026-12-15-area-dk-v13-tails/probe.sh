#!/usr/bin/env bash
# Area DK — clcloud discovery tails: v13 3.5 across three hosts + v11 3.4 on .eu/-trials. Claim #372. CAP 6.
# GET only. No token, no cookie, no POST. Bounded candidate list (tails recorded by CP/CY).
# Raw bodies are written to a transient dir and removed by --purge; only digests/counts are kept.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"; HDIR="$HERE/headers"; BODY="$HERE/.bodies-tmp"
mkdir -p "$HDIR" "$BODY"
UA="carelink-bridge-research/1.0"; DELAY=2.7; CAP=6
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

req() {
  local host="$1" base="$2" tail="$3" tag="$4" role="${5:-subject}"
  local path="/connect/carepartner/$base/discover/android/$tail"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag.h\"" "$LEDGER" 2>/dev/null; then log "SKIP $tag already in ledger"; return 0; fi
  SEQ=$((SEQ+1))
  local out="$BODY/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="$HERE/.lock/host-$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" \
         -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$base" "$tail" "$path" "$code" "$exitc" "$tq" "$ts" "$td" "$role" <<'PY2'
import json,sys,os,hashlib
(L,hp,bp,kept,seq,host,base,tail,path,code,exitc,tq,ts,td,role)=sys.argv[1:16]
hdrs={}; status=''
if os.path.exists(hp):
  for line in open(hp,'rb').read().decode('latin-1').splitlines():
    if line.startswith('HTTP/'): status=line.strip()
    elif ':' in line:
      k,v=line.split(':',1)
      if k.strip().lower() in ('content-type','content-length','date','x-cache','x-amzn-errortype','vary'):
        hdrs[k.strip().lower()]=v.strip()
open(kept,'w',encoding='utf-8').write(status+'\n'+''.join(f'{k}: {v}\n' for k,v in sorted(hdrs.items())))
raw=open(bp,'rb').read() if os.path.exists(bp) else b''
n=len(raw); d=hashlib.sha256(raw).hexdigest() if n else ''
mt=os.stat(bp).st_mtime_ns if os.path.exists(bp) else 0
doc={}
try:
  j=json.loads(raw.decode('utf-8'))
  doc['top_level_keys']=sorted(j.keys()) if isinstance(j,dict) else 'not-a-dict'
  sc=j.get('supportedCountries')
  doc['n_supported_countries']=len(sc) if isinstance(sc,list) else None
  cp=j.get('CP')
  doc['n_cp']=len(cp) if isinstance(cp,list) else None
  if isinstance(cp,list):
    doc['regions']=[e.get('region') for e in cp if isinstance(e,dict)]
    doc['cp_key_sets']=[sorted(e.keys()) for e in cp if isinstance(e,dict)]
  doc['config_echo']=(j.get('config') or {}).get('configVersion') if isinstance(j.get('config'),dict) else None
except Exception as e:
  doc={'parse_error':type(e).__name__,'first_200_chars':raw[:200].decode('latin-1')}
row={"seq":int(seq),"host":host,"base":base,"tail":tail,"role":role,"tag":os.path.basename(kept),
     "path":path,"method":"GET","sent_headers":"(none)","http_status":code,"curl_exit":int(exitc),
     "body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,"content_type":hdrs.get('content-type','(none)'),
     "x_cache":hdrs.get('x-cache','(none)'),"x_amzn_errortype":hdrs.get('x-amzn-errortype','(none)'),
     "document":doc,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {base} {host} tail={tail} -> {code} bytes={n} sha={d[:16]} countries={doc.get('n_supported_countries')} cp={doc.get('n_cp')}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw; rmdir "$BODY" 2>/dev/null
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

log "BEGIN"
# (a) v13 3.5 — is the shared 20256 B document base-independent?
req clcloud.minimed.com        v13 3.5 dk-v13-com-01    subject
req clcloud.minimed.eu         v13 3.5 dk-v13-eu-02     subject
req clcloud-trials.minimed.com v13 3.5 dk-v13-trials-03 subject
# (b) v11 3.4 — is the 19,283 B .com document shared?
req clcloud.minimed.eu         v11 3.4 dk-v11-eu-04     subject
req clcloud-trials.minimed.com v11 3.4 dk-v11-trials-05 subject
# (c) spare: v13 3.6 on .com — does the base select a different document at 3.6?
req clcloud.minimed.com        v13 3.6 dk-v13-com-06-spare subject
log "END"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
