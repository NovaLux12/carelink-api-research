#!/usr/bin/env bash
# Area BC — four GET cells, two hosts, no token.
#
# Itemisation (fixed before request 1, no revision):
#   depth 1 on carelink.medtronic.eu             = 1
#   depth 2 on carelink.medtronic.eu             = 1
#   depth 1 on carelink-support.medtronic.com    = 1
#   depth 2 on carelink-support.medtronic.com    = 1
#                                                  ---
#                                                   4  == CAP
#
# The /hcp/ 404 control, the /hcp/configuration/ 405 reference and the live
# pow.crm.settings positive control are adopted from area AR's in-run ledger
# (findings-log/2026-11-11-area-ar-third-subtree/results.jsonl seq 1-3 and
# seq 10-12) on these same two hosts. Re-sending them would exceed this cap.
# The depth-1 patients cell is sent before the depth-2 cell on each host and
# acts as the near control for it.
#
# GET only. No POST, no OPTIONS, no token, no cookie, no auth, no wordlist.
# The sleep is INSIDE the per-host flock, so same-host spacing is real even
# when several lanes queue on the same host.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd -P)"
REPO_ROOT="$(cd "$HERE/../.." && pwd -P)"
COMMON_DIR="$(cd "$(git -C "$REPO_ROOT" rev-parse --git-common-dir)" && pwd -P)"
LOOP_DIR="$(dirname "$COMMON_DIR")/.loop"
CAP=4
DELAY=2.5
NAME="zz-bc3-absent-3141"
HOSTS=(carelink.medtronic.eu carelink-support.medtronic.com)
HEADERS="$HERE/headers"
STAMPS="$HERE/stamps"
mkdir -p "$HEADERS" "$STAMPS"

hits=$(git -C "$REPO_ROOT" grep -c "$NAME" HEAD -- . || true)
hits=${hits:-0}
if [ "$hits" -ne 0 ]; then
  echo "fabricated name is not fabricated: $NAME appears at HEAD" >&2
  exit 2
fi

: > "$HERE/results.jsonl"
: > "$HERE/run.log"

seq=0
for host in "${HOSTS[@]}"; do
  for spec in "depth1|/hcp/patients/${NAME}|CONTROL-4 depth-1 absent child under hcp/patients: near control for the depth-2 cell" \
              "depth2|/hcp/patients/${NAME}/zz|PROBE absent child at depth 2 under hcp/patients, the question BC left open"; do
    tag="${spec%%|*}"
    rest="${spec#*|}"
    path="${rest%%|*}"
    role="${rest#*|}"
    seq=$((seq + 1))

    q=$(date -u +%FT%T.%3NZ)
    sf="$STAMPS/$seq-sent"
    df="$STAMPS/$seq-done"
    mf="$STAMPS/$seq-meta"
    ef="$STAMPS/$seq-exit"
    mt="$STAMPS/$seq-mtime"
    stem="$(printf '%02d' "$seq")-${tag}-${host}"
    hf="$HEADERS/$stem.h"
    bf="$HEADERS/$stem.body"

    flock -w 180 "${LOOP_DIR}/host-${host}.lock" env \
      DELAY="$DELAY" SFILE="$sf" DFILE="$df" MFILE="$mf" EFILE="$ef" \
      MTIME="$mt" HFILE="$hf" BFILE="$bf" HOST="$host" PATHQ="$path" \
      bash -c '
        sleep "$DELAY"
        date -u +%FT%T.%3NZ > "$SFILE"
        curl --compressed --max-time 60 -sS -D "$HFILE" -o "$BFILE" \
          -w "%{http_code} %{size_download}" "https://$HOST$PATHQ" > "$MFILE"
        printf "%s\n" "$?" > "$EFILE"
        date -u +%FT%T.%3NZ > "$DFILE"
        python3 -c "import datetime,os,sys; print(datetime.datetime.fromtimestamp(os.stat(sys.argv[1]).st_mtime, datetime.timezone.utc).isoformat())" "$BFILE" > "$MTIME"
      '

    sent=$(cat "$sf")
    done_=$(cat "$df")
    meta=$(cat "$mf")
    status=$(printf '%s\n' "$meta" | awk '{print $1}')
    bytes=$(printf '%s\n' "$meta" | awk '{print $2}')
    cexit=$(cat "$ef")
    digest=$(sha256sum "$bf" | awk '{print $1}')
    if [ "$bytes" -eq 0 ]; then digest=""; fi
    ct=$(grep -i '^content-type:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$ct" ] || ct="(none)"
    allow=$(grep -i '^allow:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$allow" ] || allow="(none)"
    acam=$(grep -i '^access-control-allow-methods:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$acam" ] || acam="(none)"
    acao=$(grep -i '^access-control-allow-origin:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$acao" ] || acao="(none)"
    ce=$(grep -i '^content-encoding:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$ce" ] || ce="(none)"
    server=$(grep -i '^server:' "$hf" | tail -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//')
    [ -n "$server" ] || server="(none)"
    hdr=$(python3 - "$hf" <<'PY'
import json, sys
out = {}
for line in open(sys.argv[1], encoding="utf-8", errors="replace"):
    line = line.rstrip("\r\n")
    if not line or ":" not in line:
        continue
    k, v = line.split(":", 1)
    k, v = k.strip().lower(), v.strip()
    out[k] = out[k] + ", " + v if k in out else v
print(json.dumps(out, separators=(",", ":")))
PY
)

    jq -nc \
      --argjson seq "$seq" --arg host "$host" --arg tag "$tag" \
      --arg path "$path" --arg role "$role" --arg status "$status" \
      --argjson cexit "$cexit" --argjson bytes "$bytes" --arg digest "$digest" \
      --arg ct "$ct" --arg allow "$allow" --arg acam "$acam" --arg acao "$acao" \
      --arg ce "$ce" --arg server "$server" --argjson hdr "$hdr" \
      --arg q "$q" --arg sent "$sent" --arg done_ "$done_" \
      '{seq:$seq,host:$host,tag:$tag,method:"GET",path:$path,role:$role,
        sent_headers:"(none)",http_status:$status,curl_exit:$cexit,
        body_bytes:$bytes,body_sha256:$digest,content_type:$ct,allow:$allow,
        acam:$acam,acao:$acao,content_encoding:$ce,server:$server,headers:$hdr,
        t_queued:$q,t_sent:$sent,t_done:$done_}' >> "$HERE/results.jsonl"

    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$seq" "$host" "$path" "$status" "$q" "$sent" "$done_" >> "$HERE/run.log"
  done
done

if [ "$seq" -ne "$CAP" ]; then
  echo "cap_guard: sent $seq, declared cap $CAP" >&2
  exit 2
fi
echo "cap_guard ok: $seq of $CAP GET cells"
