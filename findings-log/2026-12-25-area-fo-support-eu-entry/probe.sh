#!/usr/bin/env bash
# Area FO — does carelink-support.medtronic.eu serve the current support entry
# document and its listed main.*, or the clinic build's?
# Claim #418. CAP: 4 anonymous GET requests, written before the first request.
#
# Cells (4 of 4), send order; the oracle comparator cells and the subject cells:
#   1 carelink-support.medtronic.eu /   SUBJECT entry document (fetched first so
#       its listed main.* name can be extracted locally before cell 2 is sent)
#   2 carelink-support.medtronic.eu /<main.* extracted from cell 1 body>
#       SUBJECT: this host's own listed main.*
#   3 carelink-support.medtronic.eu /main.10afe8c8478e59b6.js
#       CLINIC-BUILD comparator: FK/EE measured application/javascript,
#       3,973,789 B, 2616cdd9… on carelink.medtronic.{com,eu}
#   4 carelink-support.medtronic.eu /main.0000000000000000.js
#       CERTAINLY-ABSENT control: verified absent from all three EE entry
#       bodies before sending; EE/FL class text/html, 2,828 B, ec708861…
#       (clinic entry fallback) / 5909c4e2… (support entry fallback)
#
# Anchors are committed prose, not re-fetched here (cap 4, one host):
#   support .com entry main.c04f8488602bfc7a.js -> 200 application/javascript,
#     3,985,231 B, 5baa5ee9… (EE seq 5)
#   clinic entry 2,828 B ec708861…; support entry 2,828 B 5909c4e2… (EE §1)
#
# Oracle: content-type + body sha256 + byte length against the absent control's
# fallback body, the clinic comparator and the EE anchors, NOT status — both
# classes are 200. Delay: sleep 2.5 INSIDE the shared per-host flock -w 180 9 at
# /tmp/carelink-hostlocks/<host>.lock, so >= 2.5 s same-host spacing holds by
# construction across parallel lanes.
# Bodies stay in scratch ($BODIES); only digests, sizes, headers and the ledger
# are committed here. No wordlist, no DNS brute force, no token, no POST, no OPTIONS.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HDIR="$HERE/headers"
BODIES="${BODIES:-${TMPDIR:-/tmp}/bodies-FO418}"
mkdir -p "$HDIR" "$BODIES" /tmp/carelink-hostlocks
chmod 700 "$BODIES" 2>/dev/null || true

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=4
HOST=carelink-support.medtronic.eu
[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
cap_guard() { local n; n=$(ledger_len); if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi; return 0; }

# Offline preflight: the certainly-absent control must appear in none of EE's
# three committed entry-asset lists, and the clinic comparator must appear in
# the clinic lists. Runs before the first request; 0 requests.
preflight() {
  local lists="$HERE/../2026-12-24-area-ee-entry-assets/assets-"*.txt
  if ! grep -qF 'main.10afe8c8478e59b6.js' "$HERE/../2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.com.txt"; then
    log "ABORT: clinic comparator main.10afe8c8478e59b6.js is not in EE's .com list"; return 4
  fi
  if grep -qF 'main.0000000000000000.js' $lists; then
    log "ABORT: certainly-absent control is listed"; return 4
  fi
  log "PREFLIGHT OK: clinic comparator in EE clinic list; absent control in none"
  return 0
}

# req <path> <role> <tag>
req() {
  local path="$1" role="$2" tag="$3"
  cap_guard || return 1
  if grep -q "\"tag\": \"$tag\"" "$LEDGER" 2>/dev/null; then log "SKIP $tag already in ledger"; return 0; fi
  SEQ=$((SEQ+1))
  local out="$BODIES/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local lock="/tmp/carelink-hostlocks/$HOST.lock"
  exec 9>"$lock"
  flock -w 180 9
  sleep "$DELAY"
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl -s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' "https://$HOST$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$HOST" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY2'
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
  log "seq=$SEQ GET https://$HOST$path status=$code exit=$exitc tag=$tag"
}

if [ "${1:-}" = "--purge" ]; then
  rm -f "$BODIES"/*.b "$BODIES"/*.h.raw
  echo "PURGED bodies; ledger rows=$(ledger_len) of CAP=$CAP"; exit 0
fi

log "BEGIN cap=$CAP delay=$DELAY host=$HOST"
preflight || exit 4

# Cell 1 (subject): the entry document, sent first so its listed main.* can be
# extracted locally (offline, 0 requests) before cell 2 is priced.
req / "SUBJECT entry document" fo-eu-entry || exit 9

# Offline extraction: the main.* name this host's own entry document lists.
MAIN_NAME=$(grep -oE 'main\.[a-f0-9]+\.js' "$BODIES/fo-eu-entry.b" | head -1)
log "EXTRACTED listed main name from cell 1 body: ${MAIN_NAME:-<none found>}"
if [ -z "${MAIN_NAME:-}" ]; then
  log "ABORT: no main.* name extracted from the entry body; cell 2 not priced, cap not spent further"
  echo "ABORT: no main.* extracted (rows=$(ledger_len) of CAP=$CAP)"
  exit 5
fi
log "LISTED assets in cell 1 body: $(grep -oE '(runtime|main)\.[a-f0-9]+\.js|styles\.[a-f0-9]+\.css|browser-warning\.js' "$BODIES/fo-eu-entry.b" | sort -u | tr '\n' ' ')"

# Cell 2 (subject): the host's own listed main.*.
req "/$MAIN_NAME" "SUBJECT listed main.* (extracted from cell 1)" fo-eu-listed-main || exit 9

# Cell 3 (clinic-build comparator): the clinic listed main.* on this host.
req /main.10afe8c8478e59b6.js "COMPARATOR clinic listed main.* (EE seq 4 / FK)" fo-eu-clinic-main || exit 9

# Cell 4 (certainly-absent control): the fallback shape on this host.
req /main.0000000000000000.js "CONTROL certainly-absent (EE seq 6-8)" fo-eu-absent-control || exit 9

log "END rows=$(ledger_len) cap=$CAP"
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
