#!/usr/bin/env bash
# Area BA — do the two GET-capable hcp/patients/ routes answer the same way on
# the other three clinic hosts?
# Claim: NovaLux12/carelink-api-research#254. Branch research/ba-patients-host-portability.
#
# CAP ITEMISATION — fixed before request 1. Cap = 24, i.e. 8 cells per host:
#
#   1  CONTROL-1  GET /hcp/configuration/public/pow.crm.settings + X-System-ID: ProWeb
#                 expected 200, 97 B / 370e3bba... on .com and support;
#                 96 B / a977733a... on .eu (AB seq 5/18/31). Proves the header
#                 is accepted and this host is the live portal, not a fallback.
#   1  CONTROL-2  GET /hcp/patients/zz-ba-absent-3141, NO header
#                 expected 404, 0 B, no Content-Type (AQ: 4 of 4 hosts). Proves
#                 that a header-less child of this subtree can answer absence.
#   2  GET /hcp/patients/care-partner/search      {WITH ProWeb, WITHOUT}
#   2  GET /hcp/patients/otc-linking/allowed      {WITH ProWeb, WITHOUT}
#   2  OPTIONS (empty body, NO header) on the same two literals
#  --
#  8 per host x 3 hosts = 24 issued of a 24 cap. No revision.
#
# The claim issue's step 5 also mentions OPTIONS on the absent child; that is
# a ninth cell per host and does not fit the arithmetic the claim fixes
# (24 = 3 x (2 routes x 3 cells + 2 controls)). The cap is authoritative:
# the absent child is controlled with GET, exactly as area AQ controlled it.
#
# GET only + empty-body OPTIONS (AGENTS.md §8; area AB precedent). No POST,
# no token, no cookie, no Authorization, no wordlist, no new host, no patient
# id — not even a fabricated one. The only header sent is X-System-ID: ProWeb,
# a PUBLISHED non-secret value already used by areas AB/AG/AK/AQ/AS; printed
# in full, never redacted.
#
# DELAY=2.6 s on EVERY request, with `sleep` INSIDE the per-host flock.
# The host lock is the SHARED pool lock in the parent repo's .loop/, so the
# sibling lane working these same hosts (BB) cannot interleave on a host.
#
# Usage: probe.sh all | probe.sh <host> ...
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
# The shared pool locks live in the parent checkout's .loop/, not in this
# worktree; derive it from this file's location so no machine path is committed.
LOCKDIR="$(cd "$HERE/../../../.." && pwd)"
LEDGER="$HERE/results.jsonl"
RUNLOG="$HERE/run.log"
HEADERS="$HERE/headers"
SCRATCH="$LOCKDIR/ba-scratch"
mkdir -p "$HEADERS" "$SCRATCH"

UA="carelink-bridge-research/1.0"
DELAY=2.6
CAP=24
PROWEB="X-System-ID: ProWeb"
ABSENT="zz-ba-absent-3141"
HOSTS=(carelink.medtronic.com carelink.medtronic.eu carelink-support.medtronic.com)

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
    carelink-support.medtronic.com) echo sup ;;
    *) echo unknown ;;
  esac
}

# req <host> <method> <path> <role> <tag> [header]
req() {
  local host="$1" method="$2" path="$3" role="$4" tag="$5" hdr="${6:-}"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc lock
  lock="$LOCKDIR/host-$host.lock"
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA"
                  -D "$HEADERS/$tag.h" -o "$out.b" -w '%{http_code}')
  [ "$method" = OPTIONS ] && cargs+=(--request OPTIONS)
  [ -n "$hdr" ] && cargs+=(-H "$hdr")
  touch "$lock" 2>/dev/null || true
  exec 9>"$lock"
  if ! flock -w 120 9; then
    log "seq $seq LOCK TIMEOUT on $host"; exec 9>&-; return 1
  fi
  sleep "$DELAY"                       # the sleep is INSIDE the per-host lock
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$host$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  python3 - "$LEDGER" "$HEADERS/$tag.h" "$out.b" "$SEQ" "$method" "$host" "$tag" \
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
print(f"seq={seq} {method} {host} {path} hdr={'Y' if sent!='(none)' else 'N'} "
      f"-> {code} ctype={hdrs.get('content-type','-')} bytes={n} "
      f"allow={hdrs.get('allow','-')} sha={d[:12]}", flush=True)
PY
  log "seq $SEQ $method $host $path hdr=$([[ -n "$hdr" ]] && echo Y || echo N) status=$code"
}

# Controls are checked from the committed ledger, before any question cell.
control_gate() {
  local host="$1" s="$2" n1 n2 digest1 digest2 ct2 b2
  n1=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-2])["http_status"])' "$LEDGER")
  n2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["http_status"])' "$LEDGER")
  digest1=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-2])["body_sha256"][:12])' "$LEDGER")
  digest2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["body_sha256"][:12])' "$LEDGER")
  ct2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["content_type"])' "$LEDGER")
  b2=$(python3 -c 'import json,sys; print(json.loads(open(sys.argv[1]).readlines()[-1])["body_bytes"])' "$LEDGER")
  if [ "$n1" != 200 ] || [ "$n2" != 404 ] || [ "$ct2" != '(none)' ] || [ "$b2" != 0 ]; then
    log "CONTROL MISMATCH on $host: pow=$n1/$digest1 absent=$n2/$b2/$ct2 — aborting before question cells"
    echo "CONTROL MISMATCH on $host" >&2
    return 1
  fi
  log "CONTROL OK on $host: pow=200/$digest1 absent=404/0 B/no Content-Type"
  return 0
}

sweep_host() {
  local host="$1" s; s=$(short "$host")
  log "--- host $host: controls first ---"
  req "$host" GET "/hcp/configuration/public/pow.crm.settings" \
      "CONTROL-1 positive: known-live config key WITH the published X-System-ID: ProWeb header (AB seq 5/18/31). Proves the gate is accepted on this host" \
      "$s-c1-pow" "$PROWEB" || return 1
  req "$host" GET "/hcp/patients/$ABSENT" \
      "CONTROL-2 certainly-absent child under /hcp/patients/, NO header (AQ: 404/0 B on 4 of 4 hosts). Makes a named child's answer discriminating" \
      "$s-c2-absent" || return 1
  control_gate "$host" "$s" || return 1
  log "--- host $host: question cells ---"
  req "$host" GET "/hcp/patients/care-partner/search" \
      "QUESTION A with X-System-ID: ProWeb — AS measured 400/237 B on carelinkhp; is that portable?" \
      "$s-cps-with" "$PROWEB" || return 1
  req "$host" GET "/hcp/patients/otc-linking/allowed" \
      "QUESTION B with X-System-ID: ProWeb — AS measured 401/48 B at 247825a4... on carelinkhp; is that portable?" \
      "$s-otc-with" "$PROWEB" || return 1
  req "$host" GET "/hcp/patients/care-partner/search" \
      "QUESTION A header-less — does the 412 column reproduce on this host?" \
      "$s-cps-no" || return 1
  req "$host" GET "/hcp/patients/otc-linking/allowed" \
      "QUESTION B header-less — does the 412 column reproduce on this host?" \
      "$s-otc-no" || return 1
  req "$host" OPTIONS "/hcp/patients/care-partner/search" \
      "QUESTION A empty-body OPTIONS, header-less — is the 200 + Allow: HEAD, GET, OPTIONS portable or per-deployment?" \
      "$s-cps-options" || return 1
  req "$host" OPTIONS "/hcp/patients/otc-linking/allowed" \
      "QUESTION B empty-body OPTIONS, header-less — is the 200 + Allow: HEAD, GET, OPTIONS portable or per-deployment?" \
      "$s-otc-options" || return 1
}

if [ "${1:-all}" = all ]; then
  set -- "${HOSTS[@]}"
fi
for h in "$@"; do
  sweep_host "$h" || exit 1
done
echo "rows=$(ledger_len) cap=$CAP"
