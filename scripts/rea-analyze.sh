#!/usr/bin/env bash
# Run REA static JavaScript analysis offline and retain Evidence outside findings-log/.
# Usage: scripts/rea-analyze.sh <artifact-dir> <output-dir> [view-kind]
# Outputs: manifest.json (version/digests), analysis.json (summary), evidence.json (full,
# never committed), view-request.json, view.json (small projection for chat/commit).
# No vendor traffic. No agent-config changes. Does not write findings-log/.
set -euo pipefail

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "usage: $0 <artifact-dir> <output-dir> [view-kind]" >&2
  exit 2
fi

ART="$1"; OUT="$2"; VIEW_KIND="${3:-summary}"
case "$VIEW_KIND" in summary|javascript-facts|page-modules) ;; *) echo "unsupported view: summary|javascript-facts|page-modules" >&2; exit 2 ;; esac
[ -e "$ART" ] || { echo "artifact missing: $ART" >&2; exit 2; }
mkdir -p "$OUT"
[ -e "$OUT/analysis.json" ] && { echo "refusing to overwrite $OUT/analysis.json" >&2; exit 2; }
[ -e "$OUT/evidence.json" ] && { echo "refusing to overwrite $OUT/evidence.json" >&2; exit 2; }

REA_SPEC="${REA_SPEC:-rea-agents@latest}"
node --version > "$OUT/node-version.txt"
npm --version > "$OUT/npm-version.txt"
npm view rea-agents dist-tags.latest --json > "$OUT/dist-tags.json"
npx -y "$REA_SPEC" --version > "$OUT/rea-version.txt" 2>/dev/null || { echo "REA version check failed" >&2; exit 1; }

npx -y "$REA_SPEC" analyze-javascript-application "$ART" \
  --detail summary --evidence_output "$OUT/evidence.json" --json \
  > "$OUT/analysis.json" 2> "$OUT/analysis.stderr.log"

# Validate the summary and build a view request from the SAVED bundle.
python3 - "$OUT" "$VIEW_KIND" <<'PY'
import json,sys,os
out,kind=sys.argv[1],sys.argv[2]
a=json.load(open(os.path.join(out,'analysis.json')))
if 'summary' not in a or 'evidence_id' not in a['summary']:
    sys.exit('analysis.json has no summary/evidence_id: '+json.dumps(a)[:400])
eid=a['summary']['evidence_id']
view={'source':{'kind':'evidence-file','path':os.path.abspath(os.path.join(out,'evidence.json'))},
      'view':{'kind':kind}}
if kind=='javascript-facts':
    view['view'].update(property_keys=[],offset=0,limit=32)
elif kind=='page-modules':
    view['view']={'kind':'page','collection':'modules','offset':0,'limit':32}
json.dump(view,open(os.path.join(out,'view-request.json'),'w'),indent=2)
PY

npx -y "$REA_SPEC" inspect-analysis-view "$OUT/view-request.json" --json \
  > "$OUT/view.json" 2> "$OUT/view.stderr.log"

python3 - "$OUT" <<'PY'
import json,hashlib,os,sys
out=sys.argv[1]
def sha(p):
    h=hashlib.sha256()
    with open(p,'rb') as f:
        for b in iter(lambda:f.read(1<<20),b''): h.update(b)
    return h.hexdigest()
a=json.load(open(os.path.join(out,'analysis.json')))
m={
 'rea_spec':os.environ.get('REA_SPEC','rea-agents@latest'),
 'rea_version':open(os.path.join(out,'rea-version.txt')).read().strip(),
 'node_version':open(os.path.join(out,'node-version.txt')).read().strip(),
 'npm_version':open(os.path.join(out,'npm-version.txt')).read().strip(),
 'dist_tags':json.load(open(os.path.join(out,'dist-tags.json'))),
 'evidence_id':a['summary']['evidence_id'],
 'subject_sha256':a['summary'].get('subject',{}).get('identity',{}).get('sha256'),
 'digests':{n:sha(os.path.join(out,n)) for n in ('evidence.json','analysis.json','view.json')},
 'sizes_bytes':{n:os.path.getsize(os.path.join(out,n)) for n in ('evidence.json','analysis.json','view.json')},
 'view_kind':json.load(open(os.path.join(out,'view-request.json')))['view']['kind'],
 'note':'evidence.json is full REA Evidence. Never commit it or paste it into chat. Commit only manifest.json + view.json.'
}
json.dump(m,open(os.path.join(out,'manifest.json'),'w'),indent=2)
PY

echo "REA pass complete: $OUT"
echo "version=$(cat "$OUT/rea-version.txt") evidence_id=$(python3 -c "import json;print(json.load(open('$OUT/manifest.json'))['evidence_id'])")"
echo "commit only manifest.json + view.json; evidence.json stays local"
