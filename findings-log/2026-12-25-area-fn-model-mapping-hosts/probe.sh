#!/usr/bin/env bash
# Area FN — does model-mapping/<segment> on carelink.minimed.com and
# carelink-support.medtronic.com fall back to GB for an unrecognised literal?
# Claim #417. GET only, unauthenticated, two hosts.
#
# CAP ITEMISATION — written before the first request. Cap is 4.
#   1. GET model-mapping/GB on carelink.minimed.com            = 1 control (anchor)
#   2. GET model-mapping/ZZ on carelink.minimed.com            = 1 subject
#   3. GET model-mapping/GB on carelink-support.medtronic.com  = 1 control (anchor)
#   4. GET model-mapping/ZZ on carelink-support.medtronic.com  = 1 subject
# Controls first per host (GB anchor before ZZ subject on each host).
# Paths derived from the observed route patient/configuration/system/model-mapping/<segment>
# (EJ/FC/FH); ZZ is the certainly-absent literal FC used. No wordlist.
# On carelink.minimed.eu status is uniform 200 across segments (FC/FH), so the
# oracle is the body digest relative to the in-run GB anchor on the same host,
# plus content-type and byte length.
# sleep 2.5 s INSIDE the per-host flock (/tmp/carelink-hostlocks/<host>.lock,
# shared with parallel lanes), so the >= 2.5 s same-host rule holds by
# construction. curl -s --compressed throughout.
# Bodies are scratch only (/tmp/bodies-FN): digested, then deleted (--purge).
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODY="${BODY:-/tmp/bodies-FN}"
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
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc, tq, ts, td) = sys.argv[1:15]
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
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "status_line": status,
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type', '(none)'),
       "allow": hdrs.get('allow', '(none)'),
       "content_length": hdrs.get('content-length', '(none)'),
       "content_encoding": hdrs.get('content-encoding', '(none)'),
       "server": hdrs.get('server', '(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} sha256={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODY"/*.b "$BODY"/*.h.raw
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

log "BEGIN cap=$CAP delay=$DELAY"
# carelink.minimed.com: GB anchor first, then ZZ subject
req carelink.minimed.com /patient/configuration/system/model-mapping/GB "CONTROL in-run GB anchor (FC 8f779f42 on .eu)" fn-com-gb-01 || exit 9
req carelink.minimed.com /patient/configuration/system/model-mapping/ZZ "SUBJECT certainly-absent literal (FC == GB on .eu)" fn-com-zz-02 || exit 9
# carelink-support.medtronic.com: GB anchor first, then ZZ subject
req carelink-support.medtronic.com /patient/configuration/system/model-mapping/GB "CONTROL in-run GB anchor (FC 8f779f42 on .eu)" fn-sup-gb-03 || exit 9
req carelink-support.medtronic.com /patient/configuration/system/model-mapping/ZZ "SUBJECT certainly-absent literal (FC == GB on .eu)" fn-sup-zz-04 || exit 9
log "END rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
