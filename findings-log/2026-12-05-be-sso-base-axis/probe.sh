#!/usr/bin/env bash
# probe.sh — area BE: is the Auth0SSOConfiguration / UseSSOConfiguration
# co-presence a v13 property, or does it hold across the base axis too?
#
# THE QUESTION, and where it comes from.
#   Area AO measured 67 CP[] entries at base v13 on three hosts and found the two
#   keys together on every one, so `cpEntry.UseSSOConfiguration ?? 'Auth0SSOConfiguration'`
#   has no reachable right operand in that population. Every one of those entries is
#   at base v13. A document served at another base could carry the Auth0 key without
#   the selector, which is the one state that would make the fallback live.
#   [source: docs/11-suggested-research-areas.md §BE;
#    findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md §4]
#
# CAP — ONE ASSIGNMENT, here. `cap_guard` reads it; FINDINGS.md's
# "N of a 14 cap" line must equal `wc -l results.jsonl`.
#
#   CAP=14 == 2 hosts x 3 bases x 2 tails                = 12 question cells
#          + 2 controls on the first host                 =  2
#                                                           --
#                                                          14
#
#   The area letter in docs/11 says "<=10" but itemises "at least 3 bases x 2 tails
#   x 2 hosts, plus two controls" = 12 + 2 = 14. The claim issue #256 fixes 14
#   before any request and records the reason here and in FINDINGS.md §1. The
#   request budget is 14 and no cell is held back.
#
#   Controls first on the first host: the recorded v13/android/3.6 cell (AO §2
#   measured the key present 3/3) and a fabricated tail zz-be-absent-3141 (no
#   naming convention produces it; AA established it still answers 200, so this
#   is a key-membership control and NOT a refusal control). A control mismatch
#   aborts before any question cell is spent. Host 2's v13/android/3.6 question
#   cell reproduces the positive state there; AA/AO already established the echo
#   200-without-key state on clcloud.*, and the cap leaves no second control slot.
#
#   Bases {v13, v11, v2} are derived from the repo's own recorded base axis:
#   v13 is the control base; v11 is a recorded served discovery base on these
#   hosts (AA seq 2 = 200); v2 is advertised in the 3.9-class document's
#   baseUrlCumulus and was probed on these two hosts at android/3.6 (3-host
#   matrix seq 4 and 21 = 403). Tails {3.6, 3.9} are AO's recorded present and
#   absent classes. No wordlist, no new host, no other base.
#
# GET only. No POST, no OPTIONS, no token, no cookie, no auth header, no wordlist.
# `sleep 2.5` sits INSIDE the per-host flock, before the send, so consecutive
# requests to a host are >= 2.5 s apart across concurrent invocations.
# Bodies are transient scratch artefacts; only bounded projections are committed.
#
# Usage:  ./probe.sh controls | com | eu | all

set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(git -C "$HERE" rev-parse --show-toplevel)"
RUNLOG="$HERE/run.log"
LEDGER="$HERE/results.jsonl"
HEADER_DIR="$HERE/headers"
LOCKDIR="${BE_LOCKDIR:-$REPO/.loop}"
SCRATCH="${BE_SCRATCH:-$REPO/.loop/be-scratch}"
mkdir -p "$SCRATCH" "$HEADER_DIR" "$LOCKDIR"

UA="carelink-bridge-research/1.0"
DELAY=2.5
CAP=14
HOST_A="clcloud.minimed.com"
HOST_B="clcloud.minimed.eu"
POS_TAIL="3.6"                     # AO §2: key present 3/3 on this cell
ABS_TAIL="zz-be-absent-3141"       # fabricated; 0 git-grep hits at this head
TAILS=("3.6" "3.9")
BASES=("v13" "v11" "v2")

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

# send_one <host> <base> <tail> <role>
# One request, one ledger row. t_queued is taken before the lock is acquired;
# the inner script sleeps inside the lock, stamps t_sent immediately before
# curl and t_done immediately after. The kernel mtime of the body is recorded
# as a second, independent clock (docs/09 §4).
send_one() {
  local host="$1" base="$2" tail="$3" role="$4"
  cap_guard || return 1
  SEQ=$((SEQ + 1))
  local tag hosttag
  hosttag=$(printf '%s' "$host" | tr '.' '_')
  tag=$(printf '%03d_%s_%s_%s' "$SEQ" "$hosttag" "$base" "$tail" | tr '/ ' '__')
  local inner="$SCRATCH/$tag.inner"
  local sent="$SCRATCH/$tag.sent" done="$SCRATCH/$tag.done"
  local codef="$SCRATCH/$tag.code" exitf="$SCRATCH/$tag.exit"
  local body="$SCRATCH/$tag.b" hdr="$HEADER_DIR/$tag.h"
  local url="https://$host/connect/carepartner/$base/discover/android/$tail"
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
  flock -w 120 "$LOCKDIR/host-$host.lock" -c "sleep $DELAY; bash '$inner'"

  python3 - "$SEQ" "$host" "$base" "$tail" "$role" "$url" "$queued" \
      "$sent" "$done" "$codef" "$exitf" "$body" "$hdr" "$LEDGER" <<'PY'
import hashlib, json, os, sys, datetime
(seq_s, host, base, tail, role, url, queued, sent, done,
 codef, exitf, bodyf, hdrf, ledger) = sys.argv[1:]
seq = int(seq_s)
code = open(codef).read().strip() or "000"
exitc = int(open(exitf).read().strip() or "99")
raw = open(bodyf, 'rb').read()
try:
    st = os.stat(bodyf).st_mtime
    mtime = datetime.datetime.fromtimestamp(st, datetime.timezone.utc).isoformat().replace('+00:00','Z')
    mtime_epoch = repr(st)
except OSError:
    mtime, mtime_epoch = None, None
sha = hashlib.sha256(raw).hexdigest()
# Tail-erased digest: replace ONLY the echoed config value, byte-for-byte.
# Convention: the JSON string "android,<tail>" becomes "android,<TAIL>".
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
        doc = {
            'config_echo': d.get('config'),
            'n_cp': len(cp),
            'regions': [e.get('region') for e in cp],
            'cp_key_sets': [sorted(e.keys()) for e in cp],
            'has_Auth0SSOConfiguration_key': ['Auth0SSOConfiguration' in e for e in cp],
            'has_UseSSOConfiguration_key': ['UseSSOConfiguration' in e for e in cp],
            'use_sso_values': [e.get('UseSSOConfiguration') for e in cp],
            'baseUrlCumulus': [e.get('baseUrlCumulus') for e in cp],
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
    'tail_erased_sha256': erased_sha,
    'content_type': headers.get('content-type', '(none)'),
    'x_amzn_errortype': headers.get('x-amzn-errortype', '(none)'),
    'x_cache': headers.get('x-cache', '(none)'),
    'document': doc,
    't_queued': queued, 't_sent': sent, 't_done': done,
    'body_mtime': mtime, 'body_mtime_epoch': mtime_epoch,
}
with open(ledger, 'a') as f:
    f.write(json.dumps(row, sort_keys=True) + '\n')
print(f"seq {seq}: {code} {len(raw)}B {sha[:12]} {role}")
PY
  rm -f "$body" "$inner" "$sent" "$done" "$codef" "$exitf"
}

# Controls must pass before a question cell is spent.
check_controls() {
  python3 - "$LEDGER" <<'PY'
import json, sys
rows = [json.loads(l) for l in open(sys.argv[1]) if l.strip()]
if len(rows) < 2:
    print('CONTROL FAIL: fewer than 2 control rows', file=sys.stderr); raise SystemExit(2)
pos, neg = rows[0], rows[1]
d1, d2 = pos.get('document'), neg.get('document')
ok = True
if pos['http_status'] != '200' or not d1 or not d1.get('has_Auth0SSOConfiguration_key') \
        or not all(d1['has_Auth0SSOConfiguration_key']):
    print('CONTROL FAIL: positive cell did not carry the key on every CP entry', file=sys.stderr); ok = False
if neg['http_status'] != '200' or not d2 or not d2.get('has_Auth0SSOConfiguration_key') \
        or any(d2['has_Auth0SSOConfiguration_key']):
    print('CONTROL FAIL: fabricated tail carried the key or did not answer 200', file=sys.stderr); ok = False
print('CONTROL OK' if ok else 'CONTROL FAIL')
raise SystemExit(0 if ok else 2)
PY
}

mode="${1:-all}"
fabricated_hits=$(git -C "$REPO" grep -c "$ABS_TAIL" -- 2>/dev/null | awk -F: '{s+=$NF} END {print s+0}')
log "run mode=$mode fabricated-tail git-grep hits=$fabricated_hits"

if [ "$mode" = "controls" ] || [ "$mode" = "all" ]; then
  send_one "$HOST_A" "v13" "$POS_TAIL" "CONTROL-positive: AO §2 recorded key present 3/3 at v13/android/3.6"
  send_one "$HOST_A" "v13" "$ABS_TAIL" "CONTROL-absent: fabricated tail, key absent, 200 echo trap (AA)"
  check_controls || { log "control gate failed — no question cell spent"; exit 2; }
  log "control gate passed — spending question cells"
fi

if [ "$mode" = "com" ] || [ "$mode" = "all" ]; then
  send_one "$HOST_A" "v13" "3.6" "Q: v13/android/3.6 re-observation of the control cell — same-cell stability"
  send_one "$HOST_A" "v13" "3.9" "Q: v13/android/3.9, AO's absent class, at the control base"
  send_one "$HOST_A" "v11" "3.6" "Q: v11/android/3.6 — AO's present tail at a recorded served non-v13 base"
  send_one "$HOST_A" "v11" "3.9" "Q: v11/android/3.9 — AO's absent tail at a recorded served non-v13 base"
  send_one "$HOST_A" "v2" "3.6" "Q: v2/android/3.6 — advertised base in the 3.9-class document"
  send_one "$HOST_A" "v2" "3.9" "Q: v2/android/3.9 — same advertised base, absent-class tail"
fi

if [ "$mode" = "eu" ] || [ "$mode" = "all" ]; then
  send_one "$HOST_B" "v13" "3.6" "Q: v13/android/3.6 — reproduces AO's positive state on host 2"
  send_one "$HOST_B" "v13" "3.9" "Q: v13/android/3.9 — AO's absent class on host 2"
  send_one "$HOST_B" "v11" "3.6" "Q: v11/android/3.6 — present-class tail at non-v13 base on host 2"
  send_one "$HOST_B" "v11" "3.9" "Q: v11/android/3.9 — absent-class tail at non-v13 base on host 2"
  send_one "$HOST_B" "v2" "3.6" "Q: v2/android/3.6 — advertised base on host 2"
  send_one "$HOST_B" "v2" "3.9" "Q: v2/android/3.9 — advertised base, absent-class tail, host 2"
fi

rows=$(ledger_len)
log "done: $rows of a $CAP cap"
echo "$rows of a $CAP cap"
[ "$rows" -le "$CAP" ] || { echo "CAP EXCEEDED" >&2; exit 3; }
