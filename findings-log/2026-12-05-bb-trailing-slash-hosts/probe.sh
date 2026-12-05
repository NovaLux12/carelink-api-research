#!/usr/bin/env bash
# Area BB — does the `/hcp`-ONLY trailing-slash result hold on the other three clinic hosts?
# Claim: NovaLux12/carelink-api-research#255. Cap 30, >= 2.5 s between requests
# to the same host, slept INSIDE the per-host flock (`flock -w 120 … -c` shape:
# the lock wraps a bash -c that sleeps, stamps t_sent, then execs curl).
#
# THE SINGLE SOURCE OF THE CAP. One assignment here; `cap_guard` reads it, and
# FINDINGS.md's "30 of a 30 cap" line must equal `wc -l results.jsonl`.
#
#   CAP=30  ==  3 hosts × (2 controls
#                         + 2 cells  PAIR A  (/app        vs /app/)
#                         + 2 cells  PAIR B  (/hcp/configuration vs /hcp/configuration/)
#                         + 2 cells  APEX    (/            vs //)
#                         + 2 cells  PAIR H  (/hcp        vs /hcp/))
#                                                  -- per host: 10
#            = 30
#
# Hosts (the three AX did NOT own): carelink.medtronic.eu,
# carelink-support.medtronic.com, carelinkhp.minimed.eu.
# On each host the 2 controls are sent BEFORE any pair cell.
#
# ---------------------------------------------------------------------------
# PRE-REGISTERED OUTCOME TABLE — written BEFORE the first request, so the
# interpretation cannot be fitted to the result afterwards.
# ---------------------------------------------------------------------------
#
# CONTROLS (per host, first)
#   C1  GET /hcp/configuration/public/pow.crm.settings + X-System-ID: ProWeb
#         .eu and carelinkhp: 200 / 96 B / a977733a… (area AN rows 5/11);
#         support: 200 / 97 B / 370e3bba… (area AN row 9).
#   C2  GET /hcp/zz-bb-absent-3141
#         404 / 0 B / no Content-Type (area AK/AN absence envelope).
#   A disagreement is recorded, never smoothed over; a second control still
#   gives a status oracle under /hcp/ (AGENTS.md §8; area AK).
#
# PAIR A — `/app` (bare) vs `/app/` (slashed)
#   A1  both 200, SAME digest  -> slash-INSENSITIVE, AX result holds here.
#                                 (expected: 5518 B; 0f2c5f62… on .eu and
#                                 carelinkhp, f637c8d0… on support.)
#   A2  slashed 200 + bare 404 -> AN's asymmetry GENERALISES to /app.
#   A3  bare 200 + slashed 404 -> AN's asymmetry at a second prefix, strongest
#                                 refutation of AX's /hcp-specific reading.
#   A4  either 301/308         -> DirectorySlash is live here (AN saw none).
#   A5  both 404 / different digests / 000 / 5xx -> third behaviour or FAILURE;
#                                 a 000/5xx is never an absence.
#
# PAIR B — `/hcp/configuration` (bare) vs `/hcp/configuration/` (slashed)
#   B1  both 404, 0 B, no CT   -> AX's B6 root reading holds here.
#   B2  bare 404 + slashed 405 -> the 405 reaches the root on this host
#                                 (narrows AX's scoping claim).
#   B3  bare 200 + slashed 405 -> AN's asymmetry at a deeper prefix.
#   B4  both 405 / both 200 / 000 / 5xx -> recorded as observed, failure not
#                                 an absence.
#
# APEX — `/` vs `//` (the latter with --path-as-is so the wire sees `//`)
#   X1  both 200, SAME digest -> slash-count-INSENSITIVE (AX's X1).
#   X2  `//` 404              -> a NEW boundary at the doubled leading slash.
#   X3  `//` 400/414, 000/5xx -> request-line rejection or failure, says
#                                 nothing about prefix selection.
#
# PAIR H — `/hcp` (bare) vs `/hcp/` (slashed), the in-run anchor
#   H1  bare 200/5518 B/entry digest, slashed 404/0 B/no CT
#                            -> AN reproduces in-run on this host.
#   H2  both 200 or both 404  -> AN's anchor does not reproduce; report drift.
#   H3  any 000 / 5xx          -> FAILURE, never an absence.
#
# A NEGATIVE IS A FIRST-CLASS ANSWER. If A1/B1/X1/H1 hold on all three hosts,
# AX's result is a property of the deployment FAMILY, not one host. If any host
# shows an asymmetry at a second prefix, that refutes AX and is the bigger
# finding. No outcome is forced.
#
# LABELLING. Every claim in FINDINGS.md is labelled OBSERVED / PUBLISHED /
# INFERRED. The mechanism behind the `/hcp` asymmetry is NOT observable by GET
# (AN §6); any causal reading is INFERRED and says so.
#
# GET only. No POST, no OPTIONS, no token, no cookie, no auth, no wordlist.
# The one header sent is `X-System-ID: ProWeb` on C1 of each host, because
# without it that key answers 412 (area AB). Fabricated name:
# `zz-bb-absent-3141`, checked for 0 git grep hits at base dafceb5 BEFORE this
# pass's files existed (the name necessarily appears in them afterwards).
#
# Usage: probe.sh all
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORKTREE="$(cd "$HERE/../.." && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HEADERS="$HERE/headers"
SCRATCH="$REPO/.loop/bb-scratch"
mkdir -p "$SCRATCH" "$HEADERS"

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=30
PROWEB="X-System-ID: ProWeb"
ABS=zz-bb-absent-3141

[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"

log() { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)" "$*" >> "$RUNLOG"; }
ledger_len() { awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '; }
SEQ=$(ledger_len)

cap_guard() {
  local n; n=$(ledger_len)
  if [ "$n" -ge "$CAP" ]; then log "CAP STOP at $n of $CAP"; echo "CAP STOP: $n of $CAP" >&2; return 1; fi
  return 0
}

# req <host> <path> <role> <tag> <lockname> [header] [asis]
# The flock wraps a bash -c whose FIRST action is sleep DELAY, whose SECOND is
# stamping t_sent, and whose THIRD is exec curl — so the delay is provably
# inside the lock and t_sent is taken after the sleep, before the wire.
req() {
  local host="$1" path="$2" role="$3" tag="$4" lockname="$5" hdr="${6:-}" pas="${7:-}"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/${host}__${tag}" code exitc tsfile="$SCRATCH/${host}__${tag}.ts"
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h" -o "$out.b" -w '%{http_code}')
  [ -n "$hdr" ] && cargs+=(-H "$hdr")
  [ "$pas" = asis ] && cargs+=(--path-as-is)
  local tq; tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  touch "$REPO/.loop/$lockname" 2>/dev/null || true
  code=$(flock -w 120 "$REPO/.loop/$lockname" \
    bash -c 'sleep "$1"; date -u +%Y-%m-%dT%H:%M:%S.%3NZ > "$2"; shift 2; exec curl "$@"' \
    _ "$DELAY" "$tsfile" "${cargs[@]}" "https://$host$path")
  exitc=$?
  local ts; ts=$(cat "$tsfile" 2>/dev/null || date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local td; td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  [ -f "$out.h" ] && cp "$out.h" "$HEADERS/${host}__${tag}.h"
  python3 - "$LEDGER" "$out.h" "$out.b" "$SEQ" "$host" "$tag" "$path" "$role" \
    "${hdr:-(none)}" "${pas:-no}" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY'
import json, sys, os, hashlib
(L, hp, bp, seq, host, tag, path, role, sent, pas, code, exitc,
 tq, ts, td) = sys.argv[1:16]
KEEP = ('content-type','content-length','content-encoding','allow','server','vary',
        'cache-control','etag','last-modified',
        'access-control-allow-headers','access-control-allow-methods')
hdrs = {}
if os.path.exists(hp):
    for line in open(hp, 'rb').read().decode('latin-1').splitlines():
        if ':' in line:
            k, v = line.split(':', 1)
            if k.strip().lower() in KEEP:
                hdrs[k.strip().lower()] = v.strip()
n = os.path.getsize(bp) if os.path.exists(bp) else 0
d = hashlib.sha256(open(bp, 'rb').read()).hexdigest() if n else ''
row = {"seq": int(seq), "host": host, "tag": tag, "method": "GET", "path": path,
       "role": role, "sent_headers": sent, "path_as_is": pas == 'asis',
       "http_status": code, "curl_exit": int(exitc),
       "body_bytes": n, "body_sha256": d,
       "content_type": hdrs.get('content-type', '(none)'),
       "allow": hdrs.get('allow', '(none)'),
       "content_encoding": hdrs.get('content-encoding', '(none)'),
       "server": hdrs.get('server', '(none)'),
       "headers": hdrs, "t_queued": tq, "t_sent": ts, "t_done": td}
open(L, 'a').write(json.dumps(row) + "\n")
print(f"seq={seq} GET {host}{path} -> {code} ct={hdrs.get('content-type','-')} "
      f"bytes={n} allow={hdrs.get('allow','-')} sha={d[:16] or '-'}")
PY
  log "seq=$SEQ host=$host GET https://$host$path status=$code exit=$exitc tag=$tag path_as_is=${pas:-no}"
}

field() { python3 -c "import json,sys
for l in open('$LEDGER'):
    r=json.loads(l)
    if r['seq']==$1: print(r['$2']); break" ; }

# One host, 10 rows: 2 controls first, then 8 pair cells.
run_host() {
  local host="$1" lock="$2" h c1s c1b c1d c2s c2b c2t
  echo "== $host: controls first =="
  req "$host" "/hcp/configuration/public/pow.crm.settings" \
      "CONTROL-1 positive: known-live key WITH X-System-ID: ProWeb; 200 / 96-97 B" \
      c1-pow-crm "$lock" "$PROWEB" || return 1
  req "$host" "/hcp/$ABS" \
      "CONTROL-2 certainly-absent: MUST be 404 / 0 B / no Content-Type" \
      c2-absent "$lock" || return 1
  h=$((SEQ-1))
  c1s=$(field "$h" http_status); c1b=$(field "$h" body_bytes); c1d=$(field "$h" body_sha256)
  c2s=$(field "$SEQ" http_status); c2b=$(field "$SEQ" body_bytes); c2t=$(field "$SEQ" content_type)
  echo "  C1: $c1s / ${c1b} B / ${c1d:0:12}"
  echo "  C2: $c2s / ${c2b} B / ct=$c2t"
  if [ "$c1s" != 200 ] || [ "$c2s" != 404 ] || [ "$c2b" != 0 ] || [ "$c2t" != '(none)' ]; then
    log "CONTROL MISMATCH on $host (C1=$c1s/$c1b, C2=$c2s/$c2b/$c2t) — recorded, pairs still sent"
    echo "  CONTROL MISMATCH on $host — recorded in run.log; pairs still sent (oracle rests on C2 + recorded digests)" >&2
  else
    echo "  controls PASS on $host"
  fi

  echo "== $host: pair cells =="
  req "$host" "/"      "APEX bare: PAIR with // — entry document expected"               apex-slash "$lock" || return 1
  req "$host" "//"     "APEX doubled: PAIR with / — --path-as-is, X1 expected"             apex-double "$lock" "" asis || return 1
  req "$host" "/app"   "PAIR A bare: PAIR with /app/ — A1 expected"                        app-bare "$lock" || return 1
  req "$host" "/app/"  "PAIR A slashed: PAIR with /app — A1 expected"                      app-slash "$lock" || return 1
  req "$host" "/hcp/configuration"  "PAIR B bare: PAIR with /hcp/configuration/ — B1 expected"   cfg-bare "$lock" || return 1
  req "$host" "/hcp/configuration/" "PAIR B slashed: PAIR with /hcp/configuration — B1 expected" cfg-slash "$lock" || return 1
  req "$host" "/hcp"   "PAIR H bare: in-run AN anchor — H1 expected"                       hcp-bare "$lock" || return 1
  req "$host" "/hcp/"  "PAIR H slashed: in-run AN anchor — H1 expected"                    hcp-slash "$lock" || return 1
}

run() {
  run_host carelink.medtronic.eu      host-carelink.medtronic.eu.lock || return 1
  run_host carelink-support.medtronic.com host-carelink-support.medtronic.com.lock || return 1
  run_host carelinkhp.minimed.eu      host-carelinkhp.minimed.eu.lock || return 1
  local n; n=$(ledger_len)
  echo "DONE: $n of $CAP rows in ./${LEDGER#$WORKTREE/}"
  log "DONE: $n of $CAP"
  [ "$n" -eq "$CAP" ] || { echo "ROW COUNT $n != CAP $CAP" >&2; return 1; }
}

case "${1:-}" in
  all) run ;;
  *) echo "usage: $0 all" >&2; exit 2 ;;
esac
