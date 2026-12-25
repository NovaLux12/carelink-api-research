#!/usr/bin/env bash
# Area FM — does a certainly-absent path at the /hcp/ apex itself (no child
# segment) return the same 404 object, or the four-host SPA fallback?
# Claim #416. Empty-body OPTIONS only. Cap is 4; controls first per host.
#
# CAP ITEMISATION — written before the first request. Cap is 4.
#   1 carelink.medtronic.com  OPTIONS /hcp/probe-absent-fm-20261225
#       CONTROL certainly-absent child (FF class 404/0B); 0 git hits at HEAD
#   2 carelink.medtronic.com  OPTIONS /hcp/
#       SUBJECT bare apex, no child segment
#   3 carelinkhp.minimed.eu   OPTIONS /hcp/probe-absent-fm-20261225
#       CONTROL certainly-absent child, same literal
#   4 carelinkhp.minimed.eu   OPTIONS /hcp/
#       SUBJECT bare apex, no child segment
#   total 4 of a 4 cap. No spare.
# sleep 2.5 s INSIDE the per-host flock (/tmp/carelink-hostlocks, shared with
# parallel lanes), so the >= 2.5 s same-host rule holds by construction.
# Bodies are transient: digested, then deleted; none is committed.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODY="${TMPDIR:-/tmp}/bodies-FM"
mkdir -p "$HDIR" "$BODY" /tmp/carelink-hostlocks
chmod 700 "$BODY" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=4
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# Offline preflight: the certainly-absent child literal must appear nowhere
# in the tracked tree at HEAD (0 hits verified pre-probe); the apex is the
# subject. probe.sh itself is untracked at this point, so a tracked-file
# grep is the correct scope (an untracked-tree grep would match this file).
preflight() {
  local lit="probe-absent-fm-20261225"
  local root; root="$(cd "$HERE/../../.." && pwd)"
  if git -C "$root" grep -qF "$lit" -- docs findings-log 2>/dev/null; then
    log "ABORT: certainly-absent literal $lit already present in tracked tree"; return 4
  fi
  log "PREFLIGHT OK: certainly-absent literal absent from tracked tree (0 hits)"
  return 0
}

# req <host> <path> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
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
  code=$(curl -s --compressed --max-time 120 -A "$UA" --request OPTIONS -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td) = sys.argv[1:15]
DROP = ('set-cookie', 'set-cookie2')
REDACT = ('x-amz-cf-id', 'via')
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
        f.write(f'{k}: <redacted>\n' if k in REDACT else f'{k}: {v}\n')
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp, 'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": "OPTIONS", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code,
       "curl_exit": int(exitc), "status_line": status,
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type', '(none)'),
       "content_length": hdrs.get('content-length', '(none)'),
       "content_encoding": hdrs.get('content-encoding', '(none)'),
       "allow": hdrs.get('allow', '(none)'),
       "server": hdrs.get('server', '(none)'),
       "content_security_policy": hdrs.get('content-security-policy', '(none)'),
       "x_content_type_options": hdrs.get('x-content-type-options', '(none)'),
       "strict_transport_security": hdrs.get('strict-transport-security', '(none)'),
       "x_amz_cf_pop": hdrs.get('x-amz-cf-pop', '(none)'),
       "x_cache": hdrs.get('x-cache', '(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} OPTIONS {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} sha256={d[:16]}")
PY2
  log "seq=$SEQ OPTIONS https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

HCOM=carelink.medtronic.com
HHP=carelinkhp.minimed.eu
CHILD=/hcp/probe-absent-fm-20261225
APEX=/hcp/

log "BEGIN cap=$CAP delay=$DELAY"
preflight || exit 4

# Controls first per host, then the apex subject (lane brief order)
req "$HCOM" "$CHILD" "CONTROL certainly-absent child (FF class)" fm-com-child-1 || exit 9
req "$HCOM" "$APEX"  "SUBJECT bare /hcp/ apex, no child segment" fm-com-apex-2 || exit 9
req "$HHP"  "$CHILD" "CONTROL certainly-absent child (FF class)" fm-hp-child-3 || exit 9
req "$HHP"  "$APEX"  "SUBJECT bare /hcp/ apex, no child segment" fm-hp-apex-4 || exit 9

log "END rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
