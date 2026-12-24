#!/usr/bin/env bash
# Area FK — the un-bought .eu listed-asset cell (claim #410).
# Closes the third-host gap in EE: EE's 8 cap bought the listed main.* on
# .com and support, plus unlisted fallback on all three hosts, but not the
# listed main.* on carelink.medtronic.eu
# [findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md §0, §2, §4].
#
# CAP ITEMISATION — written before the first request. Cap is 3 GET, all
# anonymous, controls first:
#   1. CONTROL plausible/listed: GET /main.10afe8c8478e59b6.js on
#      carelink.medtronic.com (EE seq 4: 200 application/javascript,
#      3,973,789 B, 2616cdd9…). Proves the listed-name oracle in-run on the
#      byte-identical clinic sibling build.
#   2. CONTROL certainly-absent: GET /main.0000000000000000.js on
#      carelink.medtronic.eu (EE seq 7: 200 text/html, 2,828 B,
#      ec708861…; absent from all three EE entry bodies offline). Proves the
#      fallback digest on the subject host in-run.
#   3. SUBJECT: GET /main.10afe8c8478e59b6.js on carelink.medtronic.eu —
#      the main.* name listed in EE's committed
#      assets-carelink.medtronic.eu.txt, never fetched there.
# Candidate names come only from EE's committed entry-asset lists and EE's
# certainly-absent literal. No wordlist, no DNS brute force, no guessing.
# The discriminator is content-type and body digest against cells 1 and 2,
# not status (both classes return 200).
#
# GET only. No OPTIONS, no POST, no token, no cookie, no patient id, no
# request header beyond the user agent. sleep 2.5 s INSIDE per-host
# flock -w 180 9 on /tmp/carelink-hostlocks/<host>.lock (plus the parallel
# lanes' host-<host>.lock on fd 8 so both lock conventions serialize).
# Bodies are transient scratch only: digested, then deleted (--purge).
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODY="${BODIES:-${TMPDIR:-/tmp}/bodies-FK410}"
LOCKDIR="/tmp/carelink-hostlocks"
mkdir -p "$HDIR" "$BODY" "$LOCKDIR"
chmod 700 "$BODY" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=3
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() {
  local n; n=$(ledger_len)
  if [ "$n" -ge "$CAP" ]; then
    log "CAP STOP at $n of $CAP"
    echo "CAP STOP: $n of $CAP" >&2
    return 1
  fi
  return 0
}

# offline check: the subject name must be listed in the .eu entry asset list,
# and the absent literal must not appear in any EE entry asset list.
EE="$HERE/../2026-12-24-area-ee-entry-assets"
SUBJECT_MAIN=$(grep -o '[^"/]*main\.[^"/]*\.js' "$EE/assets-carelink.medtronic.eu.txt" | head -1)
COM_MAIN=$(grep -o '[^"/]*main\.[^"/]*\.js' "$EE/assets-carelink.medtronic.com.txt" | head -1)
ABSENT=/main.0000000000000000.js
if [ -z "$SUBJECT_MAIN" ] || [ "$SUBJECT_MAIN" != "$COM_MAIN" ]; then
  log "ABORT: .eu/.com listed main.* mismatch or missing"
  echo "ABORT: listed main.* extraction failed" >&2
  exit 4
fi
if grep -q 'main\.0000000000000000\.js' "$EE"/assets-*.txt; then
  log "ABORT: absent candidate appears in an EE entry body"
  echo "ABORT: absent candidate listed" >&2
  exit 4
fi
log "offline check: listed main=/$SUBJECT_MAIN in .eu and .com entry lists; $ABSENT absent from all three"

# req <host> <path> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag\"" "$LEDGER" 2>/dev/null; then
    log "SKIP $tag already in ledger"
    return 0
  fi
  SEQ=$((SEQ+1))
  local out="$BODY/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  exec 9>"$LOCKDIR/$host.lock"
  flock -w 180 9
  exec 8>"$LOCKDIR/host-$host.lock"
  flock -w 180 8
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" \
    -D "$out.h.raw" -o "$out.b" -w '%{http_code}' \
    --request GET "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 8; exec 8>&-
  flock -u 9; exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" \
    "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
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
            kl = k.strip().lower()
            if kl not in DROP:
                hdrs[kl] = '<redacted>' if kl in REDACT else v.strip()
with open(kept, 'w', encoding='utf-8') as f:
    f.write(status + '\n')
    for k, v in sorted(hdrs.items()):
        f.write(f'{k}: {v}\n')
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp, 'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "status_line": status, "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type', '(none)'),
       "content_length": hdrs.get('content-length', '(none)'),
       "content_encoding": hdrs.get('content-encoding', '(none)'),
       "allow": hdrs.get('allow', '(none)'),
       "server": hdrs.get('server', '(none)'),
       "shape": {"acah_present": ('access-control-allow-headers' in hdrs),
                 "acah_value": hdrs.get('access-control-allow-headers', '(none)'),
                 "pop": hdrs.get('x-amz-cf-pop', '(none)'),
                 "csp": ('content-security-policy' in hdrs),
                 "xcto": ('x-content-type-options' in hdrs),
                 "hsts": ('strict-transport-security' in hdrs),
                 "xfo": ('x-frame-options' in hdrs)},
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} ct={hdrs.get('content-type','-')} bytes={n} sha={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc ct=$(python3 -c 'import json,sys;print(json.loads(open(sys.argv[1]).readlines()[-1])["content_type"])' "$LEDGER") tag=$tag"
}

log "run start cap=$CAP delay=$DELAY"
req carelink.medtronic.com "/$SUBJECT_MAIN" "CONTROL plausible listed main on clinic sibling" fk-com-listed-01 || exit 9
req carelink.medtronic.eu "$ABSENT" "CONTROL certainly-absent unlisted literal on subject host" fk-eu-absent-02 || exit 9
req carelink.medtronic.eu "/$SUBJECT_MAIN" "SUBJECT listed main on .eu" fk-eu-listed-03 || exit 9
log "run end rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
