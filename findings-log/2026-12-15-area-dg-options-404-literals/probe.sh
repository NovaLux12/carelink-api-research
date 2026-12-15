#!/usr/bin/env bash
# Area DG — Do the three AQ GET-404 hcp/patients literals answer 404 to
# empty-body OPTIONS on all four hosts, or does any carry a mounted handler the
# GET 404 hid?
# Claim: NovaLux12/carelink-api-research#368. Read-only autonomous run 2.
#
# CAP ITEMISATION — written before the first request. Cap is 16.
#   3 AQ GET-404 literals x 4 hosts                       = 12 subject cells
#   1 in-run control per host (OPTIONS getPatient,
#     expected 200 / 13 B / sha256 16f1efa4...)           =  4 control cells
#   total 16. Nothing else is sent: no GET, no POST, no token, no cookie,
#   no patient id, no wordlist, no extra host.
#   Empty-body OPTIONS only. sleep 3.0 s INSIDE each per-host flock, so the
#   >= 2.5 s same-host rule holds by construction.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODIES="$(mktemp -d /tmp/dg-bodies.XXXXXX)"   # bodies live in /tmp only
mkdir -p "$HDIR"
chmod 700 "$BODIES"

UA="carelink-bridge-research/1.0"
DELAY=3.0
CAP=16
METHOD=OPTIONS
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=0

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# req <host> <path> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}')
  cargs+=(--request OPTIONS)
  local lock="${TMPDIR:-/tmp}/dg-host-$host.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$METHOD" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td, method) = sys.argv[1:16]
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
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "content_length": hdrs.get('content-length','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} {method} {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} allow={hdrs.get('allow','-')} sha256={d[:16]}")
PY2
  rm -f "$out.b" "$out.h.raw"                 # body digested, then deleted
  log "seq=$SEQ $METHOD https://$host$path status=$code exit=$exitc tag=$tag"
}

LITERALS=(
  getInviteToPersonalSubjectPlaceholder
  getInviteToPersonalTemplate
  sendInviteToPersonal
)

all() {
  local host short lit n
  for host in carelink.medtronic.com carelink.medtronic.eu carelink-support.medtronic.com carelinkhp.minimed.eu; do
    case "$host" in
      carelink.medtronic.com) short=com ;;
      carelink.medtronic.eu) short=eu ;;
      carelink-support.medtronic.com) short=support ;;
      carelinkhp.minimed.eu) short=hp ;;
    esac
    log "BEGIN host=$host"
    n=0
    for lit in "${LITERALS[@]}"; do
      n=$((n+1))
      local tag="dg-$short-s$(printf '%02d' "$n")-$lit"
      req "$host" "/hcp/patients/$lit" "SUBJECT AQ GET-404 literal" "$tag" || return 0
    done
    req "$host" "/hcp/patients/getPatient" "CONTROL expected 200/13B/16f1efa4" "dg-$short-control-getPatient" || return 0
    log "END host=$host"
  done
  rmdir "$BODIES" 2>/dev/null || true
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
