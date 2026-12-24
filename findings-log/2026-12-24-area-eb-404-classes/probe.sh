#!/usr/bin/env bash
# Area EB — does an unmounted-literal 404 differ in any header or body from a
# certainly-absent path's 404 on the same host?
# Claim #406. Empty-body OPTIONS only (GET spare unused unless needed).
#
# CAP ITEMISATION — written before the first request. Cap is 6.
#   3 AQ literals (DG 404/0B class) on carelink.medtronic.com   = 3 subject
#   2 certainly-absent fabricated paths, same host/method       = 2 control
#   total 5 of a 6 cap. One spare cell remains for a GET only if
#   the OPTIONS comparison leaves a live ambiguity.
# sleep 2.5 s INSIDE the per-host flock (/tmp/carelink-hostlocks, shared with
# parallel lanes), so the >= 2.5 s same-host rule holds by construction.
# Full header sets are compared (minus per-request edge ids x-amz-cf-id/via
# and the date line). Bodies are transient: digested, then deleted.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODY="${TMPDIR:-/tmp}/eb-bodies"
mkdir -p "$HDIR" "$BODY" /tmp/carelink-hostlocks
chmod 700 "$BODY" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=6
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# req <host> <path> <role> <tag> <method>
req() {
  local host="$1" path="$2" role="$3" tag="$4" method="$5"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag\"" "$LEDGER" 2>/dev/null; then log "SKIP $tag already in ledger"; return 0; fi
  SEQ=$((SEQ+1))
  local out="$BODY/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="/tmp/carelink-hostlocks/$host.lock"
  exec 9>"$lock"
  flock -w 180 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" --request "$method" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" "$method" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td, method) = sys.argv[1:16]
DROP = ('set-cookie', 'set-cookie2')          # never store a cookie value
REDACT = ('x-amz-cf-id', 'via')                # edge ids: redacted in kept .h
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
        if k in REDACT:
            f.write(f'{k}: <redacted>\n')
        else:
            f.write(f'{k}: {v}\n')
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp, 'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type', '(none)'),
       "allow": hdrs.get('allow', '(none)'),
       "content_length": hdrs.get('content-length', '(none)'),
       "content_encoding": hdrs.get('content-encoding', '(none)'),
       "server": hdrs.get('server', '(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} {method} {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} sha256={d[:16]}")
PY2
  log "seq=$SEQ $method https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

H=carelink.medtronic.com
log "BEGIN host=$H"
req $H /hcp/patients/getInviteToPersonalSubjectPlaceholder "SUBJECT AQ literal (DG 404 class)" eb-lit1-01 OPTIONS || exit 0
req $H /hcp/patients/getInviteToPersonalTemplate           "SUBJECT AQ literal (DG 404 class)" eb-lit2-02 OPTIONS || exit 0
req $H /hcp/patients/sendInviteToPersonal                  "SUBJECT AQ literal (DG 404 class)" eb-lit3-03 OPTIONS || exit 0
req $H /hcp/patients/zz-eb-absent-1                        "CONTROL certainly-absent" eb-abs1-04 OPTIONS || exit 0
req $H /hcp/patients/zz-eb-absent-2                        "CONTROL certainly-absent" eb-abs2-05 OPTIONS || exit 0
log "END host=$H"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
