#!/usr/bin/env bash
# Area FP — does browser-warning.js serve real JS on both builds, and do the
# .eu listed runtime and stylesheet match .com?
# Claim #419. CAP: 4 anonymous GET requests, written before the first request.
#
# Candidate list (bounded, verbatim from EE's committed entry-document asset
# lists and FL's cells; no wordlist, no DNS brute force, no POST/OPTIONS):
#   findings-log/2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.com.txt
#   findings-log/2026-12-24-area-ee-entry-assets/assets-carelink-support.medtronic.com.txt
#   findings-log/2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.eu.txt
#   findings-log/2026-12-24-area-fl-other-listed-assets/FINDINGS.md
#
# Cells (4 of 4), in claim #419 order. No live controls are re-fetched: the
# claim states EE/FL committed digests are the anchors (issue #419 "Controls").
#   1 carelink.medtronic.com         /assets/scripts/browser-warning.js
#       SUBJECT: third listed script on the clinic build, non-content-hashed
#   2 carelink-support.medtronic.com /assets/scripts/browser-warning.js
#       SUBJECT: third listed script on the support build
#   3 carelink.medtronic.eu          /runtime.3c7e52f67cdf58ca.js
#       SUBJECT: .eu listed clinic runtime; compare FL .com 227a4817..., 8,703 B
#   4 carelink.medtronic.eu          /styles.b00d67adf81dff65.css
#       SUBJECT: .eu listed stylesheet; compare FL 8ddf12e2..., 125,305 B
#
# Oracle: content-type + body sha256 + byte length relative to each host's
# entry-document digest (EE §2) and FL's digests, NOT status — fallbacks are 200.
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
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-FP}"
mkdir -p "$HDIR" "$BODIES" /tmp/carelink-hostlocks
chmod 700 "$BODIES" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=4
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# Offline preflight: every subject path must appear in EE's committed asset
# lists for the relevant host before the first request is sent.
preflight() {
  local ee="$HERE/../2026-12-24-area-ee-entry-assets"
  grep -qF './assets/scripts/browser-warning.js' "$ee/assets-carelink.medtronic.com.txt" || { log "ABORT: browser-warning.js not in .com list"; return 4; }
  grep -qF './assets/scripts/browser-warning.js' "$ee/assets-carelink-support.medtronic.com.txt" || { log "ABORT: browser-warning.js not in support list"; return 4; }
  grep -qF 'runtime.3c7e52f67cdf58ca.js' "$ee/assets-carelink.medtronic.eu.txt" || { log "ABORT: runtime name not in .eu list"; return 4; }
  grep -qF 'styles.b00d67adf81dff65.css' "$ee/assets-carelink.medtronic.eu.txt" || { log "ABORT: styles name not in .eu list"; return 4; }
  log "PREFLIGHT OK: 4 subjects from EE lists"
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
       "x_amz_cf_pop_raw": hdrs.get('x-amz-cf-pop', '(none)'),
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
HEU=carelink.medtronic.eu

log "BEGIN cap=$CAP delay=$DELAY"
preflight || exit 4

# Four subject cells (issue #419 order; anchors are EE/FL committed digests).
req "$HCOM" /assets/scripts/browser-warning.js "SUBJECT clinic browser-warning.js (EE list)" fp-com-browser-warning || exit 9
req "$HSUP" /assets/scripts/browser-warning.js "SUBJECT support browser-warning.js (EE list)" fp-sup-browser-warning || exit 9
req "$HEU" /runtime.3c7e52f67cdf58ca.js "SUBJECT .eu listed clinic runtime.* (EE list)" fp-eu-runtime || exit 9
req "$HEU" /styles.b00d67adf81dff65.css "SUBJECT .eu listed stylesheet (EE list)" fp-eu-styles || exit 9

log "END rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
