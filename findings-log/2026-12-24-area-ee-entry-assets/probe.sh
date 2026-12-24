#!/usr/bin/env bash
# Area EE — which asset names does each portal host entry document reference,
# and do listed names serve real JS while unlisted names fall back?
# Claim #406 (run claim). CAP: 8 GET, written before the first request.
#
# Cells (8 of 8):
#   1-3. entry document GET / on carelink.medtronic.com (clinic),
#        carelink.medtronic.eu (clinic), carelink-support.medtronic.com
#        (support) — the three hosts DJ/DD measured
#        [findings-log/2026-12-15-area-dj-asset-fallback-generic].
#   4-5. one LISTED script name per the entry document just fetched:
#        the extracted main.*.js on .com and on support.
#   6-8. one UNLISTED name per host: /main.0000000000000000.js, verified
#        absent from every entry body offline before it is sent.
# The 9th cell (a listed fetch on .eu) does not fit the 8 cap and is NOT
# sent; the FINDINGS log discloses it and carries .eu listed-serving as
# INFERRED from the byte-identical clinic entry documents plus DD's
# 2026-12-15 .eu cell, not as OBSERVED in this run.
#
# GET only. No token, no cookie, no patient id, no header beyond the UA.
# Bodies are written to $BODIES (scratch), NOT into this area directory;
# only digests, sizes, content types and extracted asset NAME lists are
# committed. Delay: sleep 2.5 inside a per-host flock in
# /tmp/carelink-hostlocks.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"; RUNLOG="$HERE/run.log"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-EE406}"
mkdir -p "$BODIES" /tmp/carelink-hostlocks
UA="carelink-bridge-research/1.0"; DELAY=2.5; CAP=8
[ -f "$LEDGER" ] || : > "$LEDGER"; [ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}
log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1; SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="/tmp/carelink-hostlocks/host-$host.lock"
  exec 9>"$lock"; flock -w 120 9; sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' --request GET "https://$host$path" 2>>"$RUNLOG"); exitc=$?
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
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
acah=hdrs.get('access-control-allow-headers','')
shape={"acah_present":bool(acah),
       "acah_class":("long" if 'Content-Type' in acah else ("short" if acah else "none")),
       "acah_value":acah or "(none)",
       "pop":hdrs.get('x-amz-cf-pop','(none)'),
       "csp":('content-security-policy' in hdrs),
       "xcto":('x-content-type-options' in hdrs),
       "hsts":('strict-transport-security' in hdrs),
       "xfo":('x-frame-options' in hdrs)}
row={"seq":int(seq),"host":host,"tag":tag,"method":"GET","path":path,"role":role,
     "sent_headers":"(none)","http_status":code,"curl_exit":int(exitc),
     "status_line":status,"body_bytes":n,"body_sha256":d,"body_mtime_ns":mt,
     "content_type":hdrs.get('content-type','(none)'),
     "content_length":hdrs.get('content-length','(none)'),
     "content_encoding":hdrs.get('content-encoding','(none)'),
     "allow":hdrs.get('allow','(none)'),"server":hdrs.get('server','(none)'),
     "shape":shape,"headers":hdrs,"t_queued":tq,"t_sent":ts,"t_done":td}
open(L,'a').write(json.dumps(row)+"\n")
print(f"seq={seq} {host} GET {path} -> {code} bytes={n} ct={hdrs.get('content-type','-')} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

extract() { # extract <body> <out-list>: script .js srcs (in order), then stylesheet .css hrefs
  python3 - "$1" "$2" <<'PY3'
import re,sys
body=open(sys.argv[1],'rb').read().decode('utf-8',errors='replace')
scripts=re.findall(r'src="([^"]+\.js)"', body)
styles=re.findall(r'href="([^"]+\.css)"', body)
with open(sys.argv[2],'w') as fh:
  fh.write("# script srcs (.js), in document order\n")
  for s in scripts: fh.write(s+"\n")
  fh.write("# stylesheet hrefs (.css), in document order\n")
  for s in styles: fh.write(s+"\n")
main=[s for s in scripts if s.rsplit('/',1)[-1].startswith('main.')]
print(f"scripts={len(scripts)} styles={len(styles)} main={main[0] if main else '(none)'}")
PY3
}

HCOM=carelink.medtronic.com
HEU=carelink.medtronic.eu
HSUP=carelink-support.medtronic.com
UNLISTED=/main.0000000000000000.js

log "run start cap=$CAP delay=$DELAY"
# --- phase 1: the three entry documents ---
req $HCOM / "ENTRY clinic .com" ee-com-entry || exit 9
req $HEU  / "ENTRY clinic .eu" ee-eu-entry || exit 9
req $HSUP / "ENTRY support .com" ee-sup-entry || exit 9

# --- offline extraction (0 requests) ---
extract "$BODIES/ee-com-entry.b" "$HERE/assets-carelink.medtronic.com.txt" | tee -a "$RUNLOG"
extract "$BODIES/ee-eu-entry.b"  "$HERE/assets-carelink.medtronic.eu.txt" | tee -a "$RUNLOG"
extract "$BODIES/ee-sup-entry.b" "$HERE/assets-carelink-support.medtronic.com.txt" | tee -a "$RUNLOG"
COM_MAIN=$(grep -o '[^"/]*main\.[^"/]*\.js' "$HERE/assets-carelink.medtronic.com.txt" | head -1)
SUP_MAIN=$(grep -o '[^"/]*main\.[^"/]*\.js' "$HERE/assets-carelink-support.medtronic.com.txt" | head -1)
[ -n "$COM_MAIN" ] && [ -n "$SUP_MAIN" ] || { log "ABORT: no main.*.js extracted from an entry document"; echo "ABORT: extraction failed" >&2; exit 4; }
log "listed main .com=/$COM_MAIN support=/$SUP_MAIN"
# the unlisted name must be absent from every entry body before it is sent
if grep -q 'main\.0000000000000000\.js' "$BODIES"/ee-*-entry.b; then
  log "ABORT: unlisted candidate appears in an entry document"; echo "ABORT: unlisted candidate listed" >&2; exit 4
fi
log "unlisted candidate $UNLISTED absent from all three entry bodies (offline check)"

# --- phase 2: one listed name on .com and support ---
req $HCOM "/$COM_MAIN" "LISTED main from .com entry" ee-com-listed || exit 9
req $HSUP "/$SUP_MAIN" "LISTED main from support entry" ee-sup-listed || exit 9

# --- phase 3: one unlisted name on each host ---
req $HCOM "$UNLISTED" "UNLISTED main.0000000000000000.js" ee-com-unlisted || exit 9
req $HEU  "$UNLISTED" "UNLISTED main.0000000000000000.js" ee-eu-unlisted || exit 9
req $HSUP "$UNLISTED" "UNLISTED main.0000000000000000.js" ee-sup-unlisted || exit 9

log "run end rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
