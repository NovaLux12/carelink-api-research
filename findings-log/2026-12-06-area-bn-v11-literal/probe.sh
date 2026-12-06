#!/usr/bin/env bash
# probe.sh — area BN: does the literal `UseSSOConfiguration` value stay
# `Auth0SSOConfiguration` at base `v11`, and does the `v11` document differ from
# the `v13` one on any other axis?
#
# THE QUESTION, and where it comes from.
#   Area AO recorded that every present `UseSSOConfiguration` holds the literal
#   `Auth0SSOConfiguration` at base `v13`; area BE measured key co-presence at
#   `v13` and `v11` but lost the body projection for the `.eu` `v11/android/3.6`
#   cell, so the *literal* at `v11` was never recorded. This pass buys exactly
#   one new observation of that cell, on the host BE measured it on.
#   [source: docs/11-suggested-research-areas.md §BN (pre-close);
#    findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md §1a, §4]
#
# CAP — ONE ASSIGNMENT, here. `cap_guard` reads it; FINDINGS.md's
# "3 of a 3 cap" line must equal `wc -l results.jsonl`.
#
#   CAP=3 == 2 controls + 1 subject, one host. No cell is held back.
#
#   Controls first on that host:
#     1. `v13/android/3.6` — AO §2 / BE §3 recorded key present 3/3 on `.eu`
#        and the literal `Auth0SSOConfiguration` at `v13`. Positive control for
#        the key-membership projection and the literal-reading projection.
#     2. `v13/android/zz-bn3-absent-3141` — a fabricated tail. No naming
#        convention derives it (0 git-grep hits at this head); AA/AO/BE
#        established that this class still answers 200 with no key, so it is a
#        key-membership control and NOT a refusal control. A control mismatch
#        aborts before the subject cell is spent.
#
#   Subject: `v11/android/3.6` — the cell BE's overwrite defect lost.
#
#   The tail `3.6` is AO's recorded present class; `v13` is the control base;
#   `v11` is a recorded served discovery base on this host. Every path is inside
#   the already-published `/connect/carepartner/<base>/discover/android/<tail>`
#   shape. No wordlist, no DNS, no new host.
#
# GET only. No POST, no OPTIONS, no token, no cookie, no auth header.
# `sleep 2.5` sits INSIDE the per-host flock, before the send, so consecutive
# requests to the host are >= 2.5 s apart across concurrent invocations.
# Status is not an oracle on clcloud.*: every verdict is read from per-entry
# key membership and the tail-erased digest (docs/09 §2 Oracle A).
# Bodies are transient scratch artefacts outside the repo; only bounded
# projections, digests and response headers are committed. No raw body.
#
# Usage:  ./probe.sh controls | subject | all

set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(git -C "$HERE" rev-parse --show-toplevel)"
COMMON="$(git -C "$HERE" rev-parse --path-format=absolute --git-common-dir)"
MAINROOT="$(dirname "$COMMON")"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HEADER_DIR="$HERE/headers"
LOCKDIR="${BN_LOCKDIR:-$MAINROOT/.loop}"       # shared locks, outside the worktree
SCRATCH="${BN_SCRATCH:-$LOCKDIR/bn3-scratch}"  # transient bodies, never committed
mkdir -p "$SCRATCH" "$HEADER_DIR" "$LOCKDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=3
HOST="clcloud.minimed.eu"
POS_TAIL="3.6"                        # AO §2: key present 3/3 at v13/android/3.6
ABS_TAIL="zz-bn3-absent-3141"         # fabricated; 0 git-grep hits at this head

[ -f "$LEDGER" ] || : > "$LEDGER"
[ -f "$RUNLOG" ] || : > "$RUNLOG"
SEQ=$(awk 'NF' "$LEDGER" 2>/dev/null | wc -l | tr -d ' '); SEQ=${SEQ:-0}

now() { date -u +%Y-%m-%dT%H:%M:%S.%3NZ; }
log() { printf '%s %s\n' "$(now)" "$*" >> "$RUNLOG"; }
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

# send_one <base> <tail> <role>
# t_queued is stamped before the lock is acquired; the inner script sleeps
# inside the lock, stamps t_sent immediately before curl and t_done immediately
# after. The kernel mtime of the body is a second, independent clock (docs/09 §4).
send_one() {
  local base="$1" tail="$2" role="$3"
  cap_guard || return 1
  SEQ=$((SEQ + 1))
  local tag hosttag
  hosttag=$(printf '%s' "$HOST" | tr '.' '_')
  tag=$(printf '%03d_%s_%s_%s' "$SEQ" "$hosttag" "$base" "$tail" | tr '/ ' '__')
  local inner="$SCRATCH/$tag.inner"
  local sent="$SCRATCH/$tag.sent" done="$SCRATCH/$tag.done"
  local codef="$SCRATCH/$tag.code" exitf="$SCRATCH/$tag.exit"
  local body="$SCRATCH/$tag.b" hdr="$HEADER_DIR/$tag.h"
  local url="https://$HOST/connect/carepartner/$base/discover/android/$tail"
  local queued; queued=$(now)
  log "seq $SEQ queued $queued GET $url [$role]"

  cat > "$inner" <<EOF
#!/usr/bin/env bash
date -u +%Y-%m-%dT%H:%M:%S.%3NZ > "$sent"
curl -s --compressed --max-time 60 -A "$UA" -D "$hdr" -o "$body" -w '%{http_code}\n' "$url" > "$codef"
echo \$? > "$exitf"
date -u +%Y-%m-%dT%H:%M:%S.%3NZ > "$done"
EOF
  chmod +x "$inner"
  flock -w 120 "$LOCKDIR/host-$HOST.lock" -c "sleep $DELAY; bash '$inner'"

  python3 - "$SEQ" "$HOST" "$base" "$tail" "$role" "$url" "$queued" \
      "$sent" "$done" "$codef" "$exitf" "$body" "$hdr" "$LEDGER" <<'PY'
import hashlib, json, os, sys, datetime
(seq_s, host, base, tail, role, url, queued, sent, done,
 codef, exitf, bodyf, hdrf, ledger) = sys.argv[1:]
seq = int(seq_s)
code = open(codef).read().strip() or "000"
exitc = int(open(exitf).read().strip() or "99")
# The stamp files hold the timestamps; their PATHS are not timestamps and must
# never be written into the ledger (fixed after the run — see FINDINGS.md
# "Correction (2026-12-06)" and correct.py).
sent_at = open(sent).read().strip() or None
done_at = open(done).read().strip() or None
raw = open(bodyf, 'rb').read()
try:
    st = os.stat(bodyf).st_mtime
    mtime = datetime.datetime.fromtimestamp(st, datetime.timezone.utc).isoformat().replace('+00:00','Z')
    mtime_epoch = repr(st)
except OSError:
    mtime, mtime_epoch = None, None
try:
    st_h = os.stat(hdrf).st_mtime
    header_mtime = datetime.datetime.fromtimestamp(st_h, datetime.timezone.utc).isoformat().replace('+00:00','Z')
except OSError:
    header_mtime = None
sha = hashlib.sha256(raw).hexdigest()
# Tail-erased digest: replace ONLY the echoed config value, byte-for-byte.
# The JSON string "android,<tail>" becomes "android,<TAIL>" (docs/09 / BE §3).
erased = raw.replace(("android," + tail).encode(), b'android,<TAIL>')
erased_sha = hashlib.sha256(erased).hexdigest() if erased != raw else None
headers = {}
for line in open(hdrf, errors='replace'):
    if ':' in line and not line.startswith(('HTTP/', ' ')):
        k, v = line.split(':', 1)
        headers[k.strip().lower()] = v.strip()
doc = None
if code == '200':
    try:
        d = json.loads(raw)
        cp = d.get('CP') or []
        entries = []
        for e in cp:
            entries.append({
                'region': e.get('region'),
                'has_Auth0SSOConfiguration_key': 'Auth0SSOConfiguration' in e,
                'has_UseSSOConfiguration_key': 'UseSSOConfiguration' in e,
                # The literal is the load-bearing value for BN. Membership is a
                # has() test, never a substring of the body (docs/09 §4).
                'UseSSOConfiguration_value': e.get('UseSSOConfiguration', None),
                'Auth0SSOConfiguration_value_type': type(e.get('Auth0SSOConfiguration')).__name__,
                'baseUrlCumulus': e.get('baseUrlCumulus'),
            })
        doc = {
            'config_echo': d.get('config'),
            'n_cp': len(cp),
            'entries': entries,
            'n_supported_countries': len(d.get('supportedCountries') or []),
            'top_level_keys': sorted(d.keys()),
        }
    except Exception as exc:
        doc = {'parse_error': type(exc).__name__}
row = {
    'seq': seq, 'host': host, 'base': base, 'tail': tail, 'role': role,
    'method': 'GET', 'path': f'/connect/carepartner/{base}/discover/android/{tail}',
    'url': url, 'http_status': code, 'curl_exit': exitc,
    'body_bytes': len(raw), 'body_sha256': sha,
    'body_sha256_prefix': sha[:12],
    'tail_erased_sha256': erased_sha,
    'tail_erased_sha256_prefix': erased_sha[:12] if erased_sha else None,
    'content_type': headers.get('content-type', '(none)'),
    'content_encoding': headers.get('content-encoding', '(none)'),
    'x_amzn_errortype': headers.get('x-amzn-errortype', '(none)'),
    'x_cache': headers.get('x-cache', '(none)'),
    'document': doc,
    'projection_source': 'computed from the transient body at send time; raw body discarded',
    't_queued': queued, 't_sent': sent_at, 't_done': done_at,
    't_header_mtime': header_mtime, 't_header_mtime_basis': 'kernel mtime of the retained response-header file',
    'body_mtime': mtime, 'body_mtime_epoch': mtime_epoch,
}
with open(ledger, 'a') as f:
    f.write(json.dumps(row, sort_keys=True) + '\n')
print(f"seq {seq}: {code} {len(raw)}B {sha[:12]} {role}")
PY
  rm -f "$body" "$inner" "$sent" "$done" "$codef" "$exitf"
}

# Controls must pass before the subject cell is spent.
check_controls() {
  python3 - "$LEDGER" <<'PY'
import json, sys
rows = [json.loads(l) for l in open(sys.argv[1]) if l.strip()]
if len(rows) < 2:
    print('CONTROL FAIL: fewer than 2 control rows', file=sys.stderr); raise SystemExit(2)
pos, neg = rows[0], rows[1]
d1, d2 = pos.get('document'), neg.get('document')
ok = True
if pos['http_status'] != '200' or not d1 or not d1.get('entries') \
        or not all(e['has_Auth0SSOConfiguration_key'] and
                   e['has_UseSSOConfiguration_key'] and
                   e['UseSSOConfiguration_value'] == 'Auth0SSOConfiguration'
                   for e in d1['entries']):
    print('CONTROL FAIL: positive cell did not reproduce the recorded key + literal state', file=sys.stderr); ok = False
if neg['http_status'] != '200' or not d2 or not d2.get('entries') \
        or any(e['has_Auth0SSOConfiguration_key'] or e['has_UseSSOConfiguration_key']
               for e in d2['entries']):
    print('CONTROL FAIL: fabricated tail carried a key or did not answer 200', file=sys.stderr); ok = False
print('CONTROL OK' if ok else 'CONTROL FAIL')
raise SystemExit(0 if ok else 2)
PY
}

mode="${1:-all}"
fabricated_hits=$(git -C "$REPO" grep -c "$ABS_TAIL" -- 2>/dev/null | awk -F: '{s+=$NF} END {print s+0}')
log "run mode=$mode fabricated-tail git-grep hits=$fabricated_hits"

if [ "$mode" = "controls" ] || [ "$mode" = "all" ]; then
  send_one "v13" "$POS_TAIL" "CONTROL-positive: AO §2 recorded key present 3/3 and the literal Auth0SSOConfiguration at v13/android/3.6 on this host"
  send_one "v13" "$ABS_TAIL" "CONTROL-absent: fabricated tail, 200 echo trap, no key (AA/AO/BE class)"
  check_controls || { log "control gate failed — subject cell not spent"; exit 2; }
  log "control gate passed — spending subject cell"
fi

if [ "$mode" = "subject" ] || [ "$mode" = "all" ]; then
  send_one "v11" "3.6" "SUBJECT: v11/android/3.6 — the cell BE's ledger-overwrite defect lost"
fi

rows=$(ledger_len)
log "done: $rows of a $CAP cap"
echo "$rows of a $CAP cap"
[ "$rows" -le "$CAP" ] || { echo "CAP EXCEEDED" >&2; exit 3; }
