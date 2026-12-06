#!/usr/bin/env bash
# Area BS — does `Allow: POST, OPTIONS` on AQ's other POST-only hcp/patients/
# literals reproduce on the three clinic hosts?
# Claim: NovaLux12/carelink-api-research#278. Branch research/bs-allow-portability.
#
# THREE HOSTS ONLY: carelink.medtronic.com, carelink.medtronic.eu,
# carelink-support.medtronic.com. carelinkhp is NOT re-probed (areas AT/AQ own it).
# No token, no auth, no cookie, no GET, no POST, no patient id, no wordlist.
#
# ---------------------------------------------------------------------------
# CAP ITEMISATION — written before the first request. Cap is 12.
#
#   Per host (3 hosts), in this order:
#   1  CONTROL-1  OPTIONS /hcp/patients/getPatient
#                 AZ's positive sibling: 200 + Allow: POST, OPTIONS, 13 B on
#                 each of these three hosts. Establishes a preflight 200 with
#                 that Allow value is reachable on this deployment's subtree.
#   2  CONTROL-2  OPTIONS /hcp/patients/zz-bs-absent-3141
#                 A certainly-absent fabricated child at CONTROL-1's depth.
#                 Establishes the host does not answer 200 to every same-depth
#                 path under the collection.
#   3  SUBJECT-1  OPTIONS /hcp/patients/addPatient
#   4  SUBJECT-2  OPTIONS /hcp/patients/linkPatient
#   5  SUBJECT-3  OPTIONS /hcp/patients/updatePatient
#   6  SUBJECT-4  OPTIONS /hcp/patients/unlinkPatient
#                 Four literals taken verbatim from area AQ's committed
#                 results.jsonl, where each answered GET 405 + Allow: POST,
#                 OPTIONS on carelinkhp (seq 14, 26, 34, 33 respectively).
#                 Bounded, justified list: no candidate invented here.
#   --
#   3 hosts x 6 cells = 12 issued of a 12 cap. No reserve, no re-issue, no
#   ad-hoc curl. Every request is one row of results.jsonl.
#
# Empty-body OPTIONS only (curl --request OPTIONS, no -d, no data flag).
# sleep 2.7 s INSIDE each per-host flock -w 120, so the >=2.5 s same-host rule
# holds with margin against date/curl overhead. Pool-wide host locks live at
# $REPO/.loop/ (the main checkout), so this pass serialises with other lanes
# on the same host. Structure copied from
# findings-log/2026-12-06-az-options-family/probe.sh.
# ---------------------------------------------------------------------------
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/bs2-scratch"     # gitignored: raw curl header/body scratch
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.7
CAP=12
HOSTS=(carelink.medtronic.com carelink.medtronic.eu carelink-support.medtronic.com)

[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }

cap_guard() {
  local n; n=$(ledger_len)
  if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi
  return 0
}

# req <host> <path> <role> <tag>
req() {
  local host="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}' --request OPTIONS)

  local lock="$REPO/.loop/host-$host.lock"
  exec 9>"$lock"
  flock -w 120 9
  sleep "$DELAY"                       # the sleep is INSIDE the per-host lock
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)

  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$host" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, host, tag, path, role, code, exitc,
 tq, ts, td) = sys.argv[1:15]
# Keep only non-sensitive, load-bearing headers in the committed capture.
# Raw curl dumps can carry Set-Cookie/JWS material; never commit those.
KEEP = ('content-type','content-length','content-encoding','allow','server','vary',
        'cache-control','access-control-allow-origin','access-control-allow-methods',
        'access-control-allow-headers','access-control-expose-headers',
        'last-modified','etag','date','location')
hdrs = {}
status = ''
if os.path.exists(hp):
    for line in open(hp, 'rb').read().decode('latin-1').splitlines():
        if line.startswith('HTTP/'):
            status = line.strip()
        elif ':' in line:
            k, v = line.split(':', 1)
            if k.strip().lower() in KEEP:
                hdrs[k.strip().lower()] = v.strip()
with open(kept, 'w', encoding='utf-8') as f:
    f.write(status + '\n')
    for k, v in sorted(hdrs.items()):
        f.write(f'{k}: {v}\n')
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": "OPTIONS", "path": path,
       "role": role, "sent_headers": "(none)", "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "acam": hdrs.get('access-control-allow-methods','(none)'),
       "acao": hdrs.get('access-control-allow-origin','(none)'),
       "acah": hdrs.get('access-control-allow-headers','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} {host} OPTIONS {path} -> {code} "
      f"ctype={hdrs.get('content-type','-')} bytes={n} allow={hdrs.get('allow','-')} "
      f"sha256={d[:16]}")
PY
  log "seq=$SEQ OPTIONS https://$host$path status=$code exit=$exitc tag=$tag"
}

all() {
  local host short
  for host in "${HOSTS[@]}"; do
    case "$host" in
      carelink.medtronic.com) short=com ;;
      carelink.medtronic.eu) short=eu ;;
      carelink-support.medtronic.com) short=support ;;
      *) echo "unexpected host: $host" >&2; return 2 ;;
    esac
    log "BEGIN host=$host"
    # ---- CONTROLS FIRST (2), before this host's subject cells.
    req "$host" /hcp/patients/getPatient \
      "CONTROL-1 positive sibling: AZ's preflight 200 + Allow: POST, OPTIONS literal on all three hosts; establishes a preflight 200 with that Allow is reachable on this deployment's subtree" \
      "bs-$short-c1-getpatient-options" || return 0
    req "$host" /hcp/patients/zz-bs-absent-3141 \
      "CONTROL-2 certainly-absent fabricated child at the same depth as CONTROL-1; establishes this deployment does not answer 200 to every same-depth path" \
      "bs-$short-c2-absent-options" || return 0
    # ---- SUBJECTS (4): AQ's committed GET 405 + Allow: POST, OPTIONS literals.
    req "$host" /hcp/patients/addPatient \
      "SUBJECT-1: AQ results.jsonl seq 14 GET 405 + Allow: POST, OPTIONS on carelinkhp; the literal here is AQ's, not invented" \
      "bs-$short-s1-addpatient-options" || return 0
    req "$host" /hcp/patients/linkPatient \
      "SUBJECT-2: AQ results.jsonl seq 26 GET 405 + Allow: POST, OPTIONS on carelinkhp; the literal here is AQ's, not invented" \
      "bs-$short-s2-linkpatient-options" || return 0
    req "$host" /hcp/patients/updatePatient \
      "SUBJECT-3: AQ results.jsonl seq 34 GET 405 + Allow: POST, OPTIONS on carelinkhp; the literal here is AQ's, not invented" \
      "bs-$short-s3-updatepatient-options" || return 0
    req "$host" /hcp/patients/unlinkPatient \
      "SUBJECT-4: AQ results.jsonl seq 33 GET 405 + Allow: POST, OPTIONS on carelinkhp; the literal here is AQ's, not invented" \
      "bs-$short-s4-unlinkpatient-options" || return 0
    log "END host=$host"
  done
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
