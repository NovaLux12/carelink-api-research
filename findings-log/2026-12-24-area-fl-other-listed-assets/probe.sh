#!/usr/bin/env bash
# Area FL — do the other listed names serve real JS, or fall back?
# Claim #411. CAP: 6 anonymous GET requests, written before the first request.
#
# Candidate list (bounded, derived from EE's committed entry-document lists):
#   findings-log/2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.com.txt
#   findings-log/2026-12-24-area-ee-entry-assets/assets-carelink-support.medtronic.com.txt
# No wordlist, no DNS brute force, no token, no POST, no OPTIONS.
#
# Cells (6 of 6), controls FIRST:
#   1 carelink.medtronic.com            /main.10afe8c8478e59b6.js
#       PLAUSIBLE/LISTED control: listed clinic main.*; EE seq 4 measured
#       application/javascript, 3,973,789 B, 2616cdd9…
#   2 carelink.medtronic.com            /main.0000000000000000.js
#       CERTAINLY-ABSENT control: verified absent from all three EE entry bodies
#       before sending; EE seq 6 measured text/html, 2,828 B, ec708861…
#   3 carelink.medtronic.com            /runtime.3c7e52f67cdf58ca.js
#       SUBJECT: clinic runtime.* listed by the .com/.eu entry documents
#   4 carelink.medtronic.com            /styles.b00d67adf81dff65.css
#       SUBJECT: stylesheet listed by both builds
#   5 carelink-support.medtronic.com    /runtime.43612d7b8b03a492.js
#       SUBJECT: support runtime.* listed by the support entry document
#   6 carelink-support.medtronic.com    /styles.b00d67adf81dff65.css
#       SUBJECT: stylesheet listed by both builds
#
# Oracle: content-type + body sha256 relative to the two in-run controls and
# each host's entry-document digest (EE §2), NOT status — both classes are 200.
# Delay: sleep 2.5 INSIDE the shared per-host flock -w 180 9 at
# /tmp/carelink-hostlocks/<host>.lock, so >= 2.5 s same-host spacing holds by
# construction across parallel lanes.
# Bodies stay in scratch ($BODIES); only digests, sizes, headers and the ledger
# are committed here.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-FL411}"
mkdir -p "$HDIR" "$BODIES" /tmp/carelink-hostlocks
chmod 700 "$BODIES" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=6
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# Offline preflight: every candidate must appear in EE's committed asset lists,
# except the certainly-absent control, which must appear in none of them.
preflight() {
  local lists="$HERE/../2026-12-24-area-ee-entry-assets/assets-"*.txt
  local p
  for p in main.10afe8c8478e59b6.js runtime.3c7e52f67cdf58ca.js \
           styles.b00d67adf81dff65.css runtime.43612d7b8b03a492.js; do
    if ! grep -qF "$p" $lists; then
      log "ABORT: candidate $p is not in EE's committed asset lists"; return 4
    fi
  done
  if grep -qF 'main.0000000000000000.js' $lists; then
    log "ABORT: certainly-absent control is listed"; return 4
  fi
  log "PREFLIGHT OK: 4 subjects from EE lists; absent control in none"
  return 0
}

# req <host> <path> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag\"" "$LEDGER" 2>/dev/null; then log "SKIP $tag already in ledger"; return 0; fi
  SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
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
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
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
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} GET {path} -> {code} ctype={hdrs.get('content-type','-')} bytes={n} sha256={d[:16]}")
PY2
  log "seq=$SEQ GET https://$host$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODIES"/*.b "$BODIES"/*.h.raw
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

HCOM=carelink.medtronic.com
HSUP=carelink-support.medtronic.com

log "BEGIN cap=$CAP delay=$DELAY"
preflight || exit 4

# Controls first, on the clinic host
req "$HCOM" /main.10afe8c8478e59b6.js "CONTROL listed clinic main.* (EE seq 4)" fl-com-main-control || exit 9
req "$HCOM" /main.0000000000000000.js "CONTROL certainly-absent (EE seq 6)" fl-com-absent-control || exit 9

# Four subject cells
req "$HCOM" /runtime.3c7e52f67cdf58ca.js "SUBJECT clinic runtime.* (EE list)" fl-com-runtime || exit 9
req "$HCOM" /styles.b00d67adf81dff65.css "SUBJECT shared stylesheet (EE list)" fl-com-styles || exit 9
req "$HSUP" /runtime.43612d7b8b03a492.js "SUBJECT support runtime.* (EE list)" fl-sup-runtime || exit 9
req "$HSUP" /styles.b00d67adf81dff65.css "SUBJECT shared stylesheet (EE list)" fl-sup-styles || exit 9

log "END rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
