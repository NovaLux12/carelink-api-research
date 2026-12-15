#!/usr/bin/env bash
# Area DJ — probe lane (is the support asset-path HTML fallback generic?)
# Claim: NovaLux12/carelink-api-research#371
# CAP: 8 cells, written before the first request.
#
# 2 asset paths x 3 hosts = 6, plus 2 in-run 200-page controls
# (/hcp/configuration/public/pow.crm.settings on .com and support) = 8.
# No token, no cookie, no patient id, no header beyond the UA.
# Bodies are written to $BODIES (scratch, TMPDIR), NOT into this area directory.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-DJ}"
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
KEEP=('content-type','content-length','content-encoding','allow','server','vary','cache-control','access-control-allow-origin','access-control-allow-methods','access-control-allow-headers','access-control-expose-headers','last-modified','etag','date','location','content-security-policy','x-content-type-options','strict-transport-security','x-amz-cf-pop','x-amz-cf-id','x-frame-options')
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
acah=hdrs.get('access-control-allow-headers','')
shape={"acah_present":bool(acah),
       "acah_class":("long" if 'Content-Type' in acah else ("short" if acah else "none")),
       "acah_value":acah or "(none)",
       "pop":hdrs.get('x-amz-cf-pop','(none)'),
       "csp":('content-security-policy' in hdrs),
       "xcto":('x-content-type-options' in hdrs),
       "hsts":('strict-transport-security' in hdrs),
       "xfo":('x-frame-options' in hdrs)}
row={"seq":int(seq),"host":host,"tag":tag,"method":method,"path":path,"role":role,
     "sent_headers":hdr if hdr else "(none)","http_status":code,"curl_exit":int(exitc),
     "status_line":status,"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "content_length":hdrs.get('content-length','(none)'),
     "content_encoding":hdrs.get('content-encoding','(none)'),
     "allow":hdrs.get('allow','(none)'),"server":hdrs.get('server','(none)'),
     "shape":shape,"headers":hdrs,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} {method} {path} -> {code} bytes={n} ct={hdrs.get('content-type','-')} "
      f"acah={shape['acah_class']} pop={shape['pop']} csp={int(shape['csp'])} "
      f"xcto={int(shape['xcto'])} hsts={int(shape['hsts'])} sha={d[:16]}")
PY2
  log "seq=$SEQ $method https://$host$path status=$code exit=$exitc tag=$tag"
}
all() {
  H1=carelink.medtronic.com
  H2=carelink.medtronic.eu
  H3=carelink-support.medtronic.com
  A1=/main.759cddab23085086.js
  A2=/main.6595daf83bd6d4b1.js
  # 6 asset cells, interleaved by host
  req $H1 GET $A1 "SUBJECT second asset path" dj-com-a1    ""
  req $H2 GET $A1 "SUBJECT second asset path" dj-eu-a1     ""
  req $H3 GET $A1 "SUBJECT second asset path" dj-sup-a1    ""
  req $H1 GET $A2 "SUBJECT second asset path" dj-com-a2    ""
  req $H2 GET $A2 "SUBJECT second asset path" dj-eu-a2     ""
  req $H3 GET $A2 "SUBJECT second asset path" dj-sup-a2    ""
  # 2 in-run 200-page controls
  req $H1 GET /hcp/configuration/public/pow.crm.settings "CONTROL 200 page" dj-com-ctrl  ""
  req $H3 GET /hcp/configuration/public/pow.crm.settings "CONTROL 200 page" dj-sup-ctrl  ""
}
case "${1:-}" in all) all ;; *) echo "usage: probe.sh all" >&2; exit 64 ;; esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
