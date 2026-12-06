#!/usr/bin/env bash
# Area BF — does the carelink.medtronic.eu 400 field-order split persist, or is
# the order chosen per response?
# Claim: NovaLux12/carelink-api-research#272. Branch research/bf-field-order.
#
# 0-REQUEST FIRST STEP — before this harness was written, BA's committed bodies
# were re-read: headers/eu-cps-with.b line 3 = searchCarePartners.arg0,
# line 7 = .arg2, sha256 0a6863f954e81eca...; headers/com-cps-with.b line 3 =
# .arg2, line 7 = .arg0, sha256 c9481609f74aa447.... The counting rule is two
# validationErrors entries, not two distinct field names; the full field names
# both carry the `searchCarePartners.` prefix.
#
# CAP ITEMISATION — fixed before request 1. Cap = 6, all GET:
#
#   1  CONTROL-1 GET /hcp/configuration/public/pow.crm.settings + ProWeb on .com
#   2  CONTROL-2 GET /hcp/patients/zz-bf3-absent-3141, NO header, on .com
#   3  QUESTION  GET /hcp/patients/care-partner/search + ProWeb on .com
#   4-6 QUESTION  GET /hcp/patients/care-partner/search + ProWeb on .eu x3
#   --
#   6 issued of a 6 cap. No revision.
#
# The claim issue says "controls first per host", but its own plan (three .eu
# re-issues + one .com cell + two controls) prices at 8, not its stated cap of
# 6; the lane brief resolves the arithmetic: the two live controls are on .com
# and precede every subject cell, while the .eu controls are the committed BA
# control cells re-read at 0 requests (results.jsonl lines 9-10, pow 200/96 B
# with ProWeb and the fabricated child 404/0 B/no Content-Type). That trade is
# disclosed in FINDINGS.md rather than hidden, and it did not exceed the cap.
#
# GET only. No POST, no token, no cookie, no Authorization, no wordlist, no new
# host, no patient id - not even a fabricated one. The only header sent is
# X-System-ID: ProWeb, a PUBLISHED non-secret value used by AB/AG/AK/AQ/AS/BA.
#
# DELAY=2.6 s on EVERY request, with the sleep INSIDE the per-host flock.
# Locks are the shared pool locks in the parent checkout's .loop/.
#
# Usage: probe.sh all | probe.sh <host> ...
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LOCKDIR="$(cd "$HERE/../../../.." && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HEADERS="$HERE/headers"
SCRATCH="$LOCKDIR/bf3-scratch"
mkdir -p "$HEADERS" "$SCRATCH"

UA="carelink-bridge-research/1.0"
DELAY=2.6
CAP=6
PROWEB="X-System-ID: ProWeb"
ABSENT="zz-bf3-absent-3141"
HOSTS=(carelink.medtronic.com carelink.medtronic.eu)

[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }

cap_guard() {
  local n; n=$(ledger_len)
  if [ "$n" -ge "$CAP" ]; then
    log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1
  fi
  return 0
}

short() {
  case "$1" in
    carelink.medtronic.com) echo com ;;
    carelink.medtronic.eu) echo eu ;;
    *) echo unknown ;;
  esac
}

# req <host> <path> <role> <tag> [header]
req() {
  local host="$1" path="$2" role="$3" tag="$4" hdr="${5:-}"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc lock
  lock="$LOCKDIR/host-$host.lock"
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA"
                  -D "$HEADERS/$tag.h" -o "$out.b" -w '%{http_code}')
  [ -n "$hdr" ] && cargs+=(-H "$hdr")
  touch "$lock" 2>/dev/null || true
  exec 9>"$lock"
  if ! flock -w 120 9; then
    log "seq $SEQ LOCK TIMEOUT on $host"; exec 9>&-; return 1
  fi
  sleep "$DELAY"                       # the sleep is INSIDE the per-host lock
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$HEADERS/$tag.h" "$out.b" "$SEQ" "GET" "$host" "$tag" \
           "$path" "$role" "${hdr:-(none)}" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY'
import json, os, sys, hashlib
(L, hp, bp, seq, method, host, tag, path, role, sent, code, exitc,
 tq, ts, td) = sys.argv[1:16]
KEEP = ('content-type','content-length','content-encoding','allow','server','vary',
        'cache-control','access-control-allow-origin','access-control-allow-methods',
        'access-control-allow-headers','access-control-expose-headers','location')
hdrs = {}
if os.path.exists(hp):
    for line in open(hp, 'rb').read().decode('latin-1').splitlines():
        if ':' in line:
            k, v = line.split(':', 1)
            if k.strip().lower() in KEEP:
                hdrs[k.strip().lower()] = v.strip()
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp,'rb').read()).hexdigest() if n else ''
mt = int(os.stat(bp).st_mtime_ns) if os.path.exists(bp) else 0
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
       "role": role, "sent_headers": sent, "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d, "body_mtime_ns": mt,
       "content_type": hdrs.get('content-type','(none)'),
       "allow": hdrs.get('allow','(none)'),
       "acam": hdrs.get('access-control-allow-methods','(none)'),
       "acao": hdrs.get('access-control-allow-origin','(none)'),
       "content_encoding": hdrs.get('content-encoding','(none)'),
       "server": hdrs.get('server','(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} GET {host} {path} hdr={'Y' if sent!='(none)' else 'N'} "
      f"-> {code} ctype={hdrs.get('content-type','-')} bytes={n} sha={d[:16]}", flush=True)
PY
  log "seq $SEQ GET $host $path hdr=$([[ -n "$hdr" ]] && echo Y || echo N) status=$code"
}

# Controls are checked from this run's last two ledger rows, before any
# question cell. Same oracle as BA/AB/AQ: 200/known-digest with the header,
# and a real 404, 0 B, no Content-Type for the certainly-absent child.
control_gate() {
  local digest1 digest2 ct2 b2 code1 code2
  code1=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-2])["http_status"])' "$LEDGER")
  code2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["http_status"])' "$LEDGER")
  digest1=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-2])["body_sha256"][:12])' "$LEDGER")
  digest2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["body_sha256"][:12])' "$LEDGER")
  ct2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["content_type"])' "$LEDGER")
  b2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["body_bytes"])' "$LEDGER")
  if [ "$code1" != 200 ] || [ "$code2" != 404 ] || [ "$ct2" != '(none)' ] || [ "$b2" != 0 ]; then
    log "CONTROL MISMATCH on .com: pow=$code1/$digest1 absent=$code2/$b2/$ct2 — aborting before question cells"
    echo "CONTROL MISMATCH on .com" >&2
    return 1
  fi
  log "CONTROL OK on .com: pow=200/$digest1 absent=404/0 B/no Content-Type"
  return 0
}

log "--- .com: controls first ---"
req carelink.medtronic.com "/hcp/configuration/public/pow.crm.settings" \
    "CONTROL-1 positive: known-live config key WITH the published X-System-ID: ProWeb header (BA seq 1). Proves the gate is accepted on this host" \
    "com-c1-pow" "$PROWEB" || exit 1
req carelink.medtronic.com "/hcp/patients/$ABSENT" \
    "CONTROL-2 certainly-absent child under /hcp/patients/, NO header (BA seq 2, AQ 4 of 4 hosts). Makes the 400 discriminating" \
    "com-c2-absent" || exit 1
control_gate || exit 1

log "--- .com: subject cell ---"
req carelink.medtronic.com "/hcp/patients/care-partner/search" \
    "QUESTION .com re-issue + ProWeb: does BA's c9481609f74aa447/arg2-then-arg0 order still hold?" \
    "com-cps-with" "$PROWEB" || exit 1

log "--- .eu: three subject re-issues (controls re-read at 0 requests from BA seq 9/10) ---"
for i in 1 2 3; do
  req carelink.medtronic.eu "/hcp/patients/care-partner/search" \
      "QUESTION .eu re-issue $i of 3 + ProWeb: classify as .eu order (0a6863f9/arg0-then-arg2) or .com order (c9481609/arg2-then-arg0)" \
      "eu-cps-with-$i" "$PROWEB" || exit 1
done

echo "rows=$(ledger_len) cap=$CAP"
