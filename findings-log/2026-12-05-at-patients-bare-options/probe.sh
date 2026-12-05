#!/usr/bin/env bash
# Area AT — does bare /hcp/patients have a handler a GET cannot see?
# Claim: NovaLux12/carelink-api-research#253. Branch research/at-patients-bare-options.
#
# ONE HOST ONLY: carelinkhp.minimed.eu. No other host, no token, no auth.
#
# ---------------------------------------------------------------------------
# CAP ITEMISATION — written before the first request. Cap is 3.
#
#   1  CONTROL-1  OPTIONS /hcp/patients/getPatient
#                 positive sibling. Area AQ measured GET -> 405 + Allow: POST,
#                 OPTIONS on this literal (results.jsonl seq 24) on this host;
#                 area AS measured empty-body OPTIONS -> 200 + Allow on two
#                 GET-capable siblings in the same subtree. Expected: a
#                 preflight 200 is reachable here, so a 200 on the subject
#                 would not be a fallback artefact.
#   1  CONTROL-2  OPTIONS /hcp/patients/zz-at-absent-3141
#                 certainly-absent child at the same depth as the positive
#                 sibling. Area AS measured OPTIONS -> 404, 0 B, no Allow on
#                 its fabricated child zz-as-absent-5531 on this host.
#                 Expected: the subtree does not answer 200 to everything.
#   1  SUBJECT     OPTIONS /hcp/patients
#                 the bare collection. GET -> 404, 0 B, no Content-Type is
#                 recorded by area AQ (FINDINGS §5); no OPTIONS has ever been
#                 sent to this path on any host.
#  --
#   3 issued of a 3 cap. No reserve, no re-issue, no ad-hoc curl. Every
#   request in this pass is one row of results.jsonl.
#
# Empty-body OPTIONS only (curl --request OPTIONS, no -d, no data flag).
# No GET, no POST, no token, no cookie, no auth header, no wordlist, no
# patient id — not even a fabricated one. No X-System-ID: this question is
# about method registration at the collection, and AS established that the
# header gate does not fire on OPTIONS for the two GET-capable leaves.
#
# sleep 2.6 s INSIDE the per-host flock -w 120, so the 2.5 s rule holds with
# margin against date/curl call overhead. Structure copied from
# findings-log/2026-11-11-area-as-header-gate/probe.sh.
# ---------------------------------------------------------------------------
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HDIR="$HERE/headers"
SCRATCH="$REPO/.loop/at-scratch"     # gitignored: raw curl header/body scratch
mkdir -p "$SCRATCH" "$HDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.6
CAP=3
HOST=carelinkhp.minimed.eu
LOCK="$REPO/.loop/host-$HOST.lock"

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

# req <method> <path> <role> <tag>
req() {
  local method="$1" path="$2" role="$3" tag="$4"
  cap_guard || return 1
  SEQ=$((SEQ+1))
  local out="$SCRATCH/$tag" tq ts td code exitc
  tq=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  local -a cargs=(-s --compressed --max-time 120 -A "$UA" -D "$out.h.raw" -o "$out.b" -w '%{http_code}')
  [ "$method" = OPTIONS ] && cargs+=(--request OPTIONS)

  exec 9>"$LOCK"
  flock -w 120 9
  sleep "$DELAY"                       # the sleep is INSIDE the per-host lock
  ts=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
  code=$(curl "${cargs[@]}" "https://$HOST$path" 2>>"$RUNLOG")
  exitc=$?
  flock -u 9
  exec 9>&-
  td=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)

  python3 - "$LEDGER" "$out.h.raw" "$out.b" "$HDIR/$tag.h" "$SEQ" "$method" "$HOST" "$tag" "$path" "$role" "$code" "$exitc" "$tq" "$ts" "$td" <<'PY'
import json, sys, os, hashlib
(L, hp, bp, kept, seq, method, host, tag, path, role, code, exitc,
 tq, ts, td) = sys.argv[1:16]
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
row = {"seq": int(seq), "host": host, "tag": tag, "method": method, "path": path,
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
print(f"seq={seq} {method} {path} -> {code} "
      f"ctype={hdrs.get('content-type','-')} bytes={n} allow={hdrs.get('allow','-')} "
      f"sha256={d[:16]}")
PY
  log "seq=$SEQ $method https://$HOST$path status=$code exit=$exitc tag=$tag"
}

all() {
  # ---- CONTROLS FIRST (2), before the subject cell.
  req OPTIONS /hcp/patients/getPatient \
    "CONTROL-1 positive sibling: empty-body OPTIONS on a literal area AQ measured GET 405 + Allow: POST, OPTIONS on this host (results.jsonl seq 24). Establishes that a preflight 200 with an Allow is reachable on this subtree, so a 200 on the subject is not a fallback artefact" \
    at-c1-getpatient-options || return 0
  req OPTIONS /hcp/patients/zz-at-absent-3141 \
    "CONTROL-2 certainly-absent child at the same depth as CONTROL-1. Area AS measured OPTIONS -> 404, 0 B, no Allow on its fabricated sibling on this host. Establishes that this subtree does not answer 200 to everything, so the subject's answer can be read as route-discriminating" \
    at-c2-absent-options || return 0
  # ---- SUBJECT (1).
  req OPTIONS /hcp/patients \
    "SUBJECT: empty-body OPTIONS on the bare collection. area AQ recorded GET 404, 0 B, no Content-Type here; no OPTIONS has ever been sent to this path. OPTIONS 405/403 or an Allow other than POST, OPTIONS => unrouted (negative); OPTIONS 200 with Allow => a handler is mounted on the collection (positive)" \
    at-s1-bare-options || return 0
}

case "${1:-}" in
  all) all ;;
  *) echo "usage: probe.sh all" >&2; exit 64 ;;
esac
echo "LEDGER_ROWS=$(ledger_len) CAP=$CAP"
