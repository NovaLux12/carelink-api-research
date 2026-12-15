#!/usr/bin/env bash
# Area CV — Do the remaining 14 AQ POST-only hcp/patients literals carry the same
# empty-body OPTIONS preflight on four hosts?
# Claim: NovaLux12/carelink-api-research#340. Branch research/cv-options.
#
# CAP ITEMISATION — written before the first request. Cap is 56.
#   14 remaining AQ POST-only literals x 4 hosts = 56 subject cells.
#   Controls are NOT re-sent; they are already on the record and cited:
#     - BW (2026-12-15): per-host positive OPTIONS getPatient = 200 / 13 B /
#       digest 16f1efa415bfdd7a..., and negative zz-bw3-absent-3141 = 404 / 0 B /
#       no Content-Type, on .com, .eu and carelink-support.
#     - AQ §5 (2026-11-11): carelinkhp.minimed.eu GET 405 + Allow: POST, OPTIONS
#       on the same literals; bare /hcp/patients = 404.
#   Empty-body OPTIONS only, anonymous, no token, no cookie, no wordlist.
#   sleep 2.7 s INSIDE each per-host flock, so the >= 2.5 s same-host rule holds.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/cv-scratch"
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.7
CAP=56
METHOD=OPTIONS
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
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}')
  cargs+=(--request OPTIONS)
  local lock="$REPO/.loop/host-$host.lock"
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
  log "seq=$SEQ $METHOD https://$host$path status=$code exit=$exitc tag=$tag"
}

LITERALS=(
  archivePatient
  checkPhoneNumber
  clearPatientsFlags
  flagPatient
  getAllClinicArchivedPatients
  getAllClinicUnarchivedPatients
  getPatientsMealProfilesAndDailyHabits
  otc-linking/code/email/send
  otc-linking/code/sms/send
  unFlagPatient
  unarchivePatient
  unlinkPatient
  updatePatient
  updatePatientsMealProfilesAndDailyHabits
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
      local tag="cv-$short-s$(printf '%02d' "$n")-$(printf '%s' "$lit" | tr '/' '-')"
      req "$host" "/hcp/patients/$lit" "SUBJECT AQ POST-only literal" "$tag" || return 0
    done
    log "END host=$host"
  done
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
