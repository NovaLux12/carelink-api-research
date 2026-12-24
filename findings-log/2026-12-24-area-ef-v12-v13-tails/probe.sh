#!/usr/bin/env bash
# Area EF — remaining v12/v13 discover tails: v12 3.4/3.5/3.6 on .com + v13 3.4 digest on .eu. Claim #406. CAP 6.
# Controls first (absent v99 -> 403 f249...; served v11 3.6 -> 200) eat 2 of 6; subjects shrink to 4.
# GAP derivation (offline, 2026-12-24): DK table leaves v12 3.4/3.5 unmeasured on every host and
# v13 3.4 on .eu digestless (2026-12-04 release-readiness recorded status 200 only, no digest).
# v12 3.6 anonymous is already on record (401/36B d5512472... on all three hosts, 2026-10-17 matrix;
# DZ 2026-12-15 .eu) and authenticated .eu returns 200+S3 NoSuchKey (2026-11-28 correction) — this pass
# re-reads v12 3.6 on .com anonymously so the v12 row is one pass, same host, same method.
# GET only. No token, no cookie, no POST. Bounded candidate list (tails recorded by CP/CY/AH/DZ).
# Raw bodies are written to a transient dir and removed by --purge; only digests/counts are kept.
# Per-host lock dir is /tmp/carelink-hostlocks so parallel lanes serialize per host.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"; HDIR="$HERE/headers"; BODY="$HERE/.bodies-tmp"
LOCKDIR="/tmp/carelink-hostlocks"; mkdir -p "$HDIR" "$BODY" "$LOCKDIR"
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=6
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
  local lock="$LOCKDIR/host-$host.lock"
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
erased=raw.replace(("android,"+tail).encode(), b'android,<TAIL>')
erased_sha=hashlib.sha256(erased).hexdigest() if erased!=raw else None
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
    doc['baseUrlCumulus']=[e.get('baseUrlCumulus') for e in cp if isinstance(e,dict)]
  doc['config_echo']=(j.get('config') or {}).get('configVersion') if isinstance(j.get('config'),dict) else None
except Exception as e:
  doc={'parse_error':type(e).__name__,'first_200_chars':raw[:200].decode('latin-1')}
row={"seq":int(seq),"host":host,"base":base,"tail":tail,"role":role,"tag":os.path.basename(kept),
     "path":path,"method":"GET","sent_headers":"(none)","http_status":code,"curl_exit":int(exitc),
     "body_bytes":n,"body_sha256":d,"tail_erased_sha256":erased_sha,"body_mtime_ns":mt,"content_type":hdrs.get('content-type','(none)'),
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
# controls first on .com: absent v99 (must be 403 at the 42 B no-route digest) then served v11 3.6 (must be 200)
req clcloud.minimed.com v99 3.6 ef-v99-com-01        control-absent
req clcloud.minimed.com v11 3.6 ef-v11-com-02        control-served
# subjects: v12 row on .com (3.4/3.5 never measured anywhere; 3.6 re-read anonymously for one-pass comparability)
req clcloud.minimed.com v12 3.4 ef-v12-com-03        subject
req clcloud.minimed.com v12 3.5 ef-v12-com-04        subject
req clcloud.minimed.com v12 3.6 ef-v12-com-05        subject
# subject: the one digestless 3.4 cell is v13 on .eu (status-only record 2026-12-04); take its digest
req clcloud.minimed.eu  v13 3.4 ef-v13-eu-06         subject
log "END"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
