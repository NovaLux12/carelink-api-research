#!/usr/bin/env bash
# Area FF — does a certainly-absent path outside /hcp/patients/ return the same
# 404 object as EB's in-parent 404 on carelink.medtronic.com?
# Claim #408. Empty-body OPTIONS only. Cap is 3; controls first, then subject.
#
# CAP ITEMISATION — written before the first request. Cap is 3.
#   1 plausible live control: OPTIONS /hcp/patients/getPatient
#     -> expected 200, 13 B, Allow: POST, OPTIONS, 16f1efa4... (CV/CV-CW class)
#   2 in-parent certainly-absent control: OPTIONS /hcp/patients/zz-ff-absent-1
#     -> expected 404, 0 B, no Allow/Content-Type (EB class)
#   3 subject: OPTIONS /hcp/probe-absent-ff-20261224
#     -> outside /hcp/patients/, still under /hcp/; compared to cells 1 and 2
#   total 3 of a 3 cap. No spare.
# sleep 2.5 s INSIDE the per-host flock (/tmp/carelink-hostlocks, shared with
# parallel lanes), so the >= 2.5 s same-host rule holds by construction.
# Bodies are transient: digested, then deleted; none is committed.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODY="${TMPDIR:-/tmp}/ff-bodies"
mkdir -p "$HDIR" "$BODY" /tmp/carelink-hostlocks
chmod 700 "$BODY" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=3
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
req $H /hcp/patients/getPatient                "CONTROL plausible live path (CV/CW class)" ff-live-1 OPTIONS || exit 0
req $H /hcp/patients/zz-ff-absent-1            "CONTROL certainly-absent in-parent (EB class)" ff-inpar-2 OPTIONS || exit 0
req $H /hcp/probe-absent-ff-20261224           "SUBJECT certainly-absent outside /hcp/patients/" ff-outpar-3 OPTIONS || exit 0
log "END host=$H"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
