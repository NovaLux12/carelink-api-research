#!/usr/bin/env bash
# Area DH — Does the header-present 401 on otc-linking/allowed carry a
# WWW-Authenticate challenge, and does the 400 validation list change when a
# searchCarePartners parameter is supplied?
# Claim: NovaLux12/carelink-api-research#369. Read-only autonomous run 2.
#
# CAP ITEMISATION — written before the first request. Cap is 6.
#   2 hosts x 3 GETs = 6 cells, nothing else:
#     (a) /hcp/patients/otc-linking/allowed            header X-System-ID: ProWeb
#     (b) /hcp/patients/care-partner/search            header X-System-ID: ProWeb
#     (c) /hcp/patients/care-partner/search?arg0=test  header X-System-ID: ProWeb
#   GET only, anonymous, no token, no cookie, no patient id, no wordlist.
#   sleep 3.0 s INSIDE each per-host flock, so the >= 2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODIES="$(mktemp -d /tmp/dh-bodies.XXXXXX)"   # bodies live in /tmp only
mkdir -p "$HDIR"
chmod 700 "$BODIES"

UA="carelink-bridge-research/1.0"
DELAY=3.0
CAP=6
METHOD=GET
HDR="X-System-ID: ProWeb"
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=0

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# req <host> <path-with-query> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -H "$HDR" -D "$out.h.raw" -o "$out.b" -w '%{http_code}')
  local lock="${TMPDIR:-/tmp}/dh-host-$host.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$METHOD" "$HDR" <<'PY2'
import json, sys, os, hashlib, re
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td, method, shdr) = sys.argv[1:17]
DROP = ('set-cookie','set-cookie2')          # never store a cookie value
hdrs = {}
status = ''
if os.path.exists(hp):
    for line in open(hp, 'rb').read().decode('latin-1').splitlines():
        if line.startswith('HTTP/'):
            status = line.strip()
        elif ':' in line:
            k, v = line.split(':', 1)
            if k.strip().lower() not in DROP:
                hdrs[k.strip().lower()] = v.strip()
with open(kept, 'w', encoding='utf-8') as f:
    f.write(status + '\n')
    for k, v in sorted(hdrs.items()):
        f.write(f'{k}: {v}\n')
raw = open(bp,'rb').read() if os.path.exists(bp) else b''
n = len(raw)
d = hashlib.sha256(raw).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
# Field list only: the parameter names the validator names, never the raw body.
fields = sorted(set(re.findall(rb'[A-Za-z][A-Za-z0-9_]*\.arg\d+', raw)))
fields = [f.decode() for f in fields]
messages = sorted(set(re.findall(rb'"[^"]{4,80}must not be null[^"]{0,10}"', raw)))
messages = [m.decode() for m in messages]
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
       "role": role, "sent_headers": shdr, "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "www_authenticate": hdrs.get('www-authenticate','(none)'),
       "body_fields": fields, "body_messages": messages,
       "body_json_keys": sorted(json.loads(raw).keys()) if (n and raw[:1] in (b'{', b'[')) else [],
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} bytes={n} ctype={hdrs.get('content-type','-')} wwwauth={hdrs.get('www-authenticate','-')} sha256={d[:16]} fields={fields}")
PY2
  rm -f "$out.b" "$out.h.raw"                 # body digested, then deleted
  log "seq=$SEQ $METHOD https://$host$path status=$code exit=$exitc tag=$tag"
}

all() {
  local host short
  for host in carelink.medtronic.com carelink.medtronic.eu; do
    case "$host" in
      carelink.medtronic.com) short=com ;;
      carelink.medtronic.eu) short=eu ;;
    esac
    log "BEGIN host=$host"
    req "$host" "/hcp/patients/otc-linking/allowed"           "SUBJECT (a) 401 challenge"      "dh-$short-a-otc-allowed"   || return 0
    req "$host" "/hcp/patients/care-partner/search"           "SUBJECT (b) 400 no-param"       "dh-$short-b-search"        || return 0
    req "$host" "/hcp/patients/care-partner/search?arg0=test" "CONTROL (c) parameter-bearing"  "dh-$short-c-search-arg0"   || return 0
    log "END host=$host"
  done
  rmdir "$BODIES" 2>/dev/null || true
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
