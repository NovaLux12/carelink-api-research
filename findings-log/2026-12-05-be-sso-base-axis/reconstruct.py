#!/usr/bin/env python3
"""Rebuild results.jsonl from artefacts that survive on disk. NO REQUEST IS SENT.

Two harness defects destroyed data; neither is smoothed over here.

1. The first invocation's projection step raised AttributeError before it wrote
   its rows, and cleanup then deleted the transient bodies and the t_sent/t_done
   stamp files. The two response headers and the two `queued` lines in run.log
   survived and are the whole record of those two requests.
2. Re-running the preflight recovery script overwrote the ledger that held rows
   3-14. Those 12 requests were sent exactly once; their response headers and
   their `queued` lines survive, and their body projections were printed by the
   original projection code at send time (it had the real bodies in hand).  The
   values transcribed below are those printed values. Only 12-character digest
   prefixes were printed, so no full digest is claimed here.

Conventions in the rebuilt ledger:
  * t_queued  — from run.log, millisecond resolution, measured before the lock.
  * t_done    — kernel mtime of that request's response-header file (the header
                is written by curl as the response arrives). Independent of the
                harness clock; docs/09 §4 prefers this oracle.
  * t_sent    — null. The harness stamps were deleted and cannot be recovered.
                No send time is guessed. Same-host spacing is measured from the
                kernel clock series, not from t_sent.
  * full sha256 — null where only a prefix survives; the prefix is recorded.
"""

import datetime
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, 'results.jsonl')

# Printed by the original projection code at send time from the transient body.
# (seq -> body_bytes, raw sha prefix, tail-erased sha prefix, n_cp,
#  has_Auth0, has_Use, baseUrlCumulus[0], n_supported_countries)
PROJ = {
    3:  (20256, 'f84886265667', '7850cce693d1', 3, [True]*3, [True]*3,
         'https://clcloud.minimed.com/connect/carepartner/v13', 109),
    4:  (18105, '015a25288ba8', '1b196aff22cd', 2, [False]*2, [False]*2,
         'https://clcloud.minimed.com/connect/carepartner/v2', 99),
    5:  (18105, '2103b7e850c4', '1b196aff22cd', 2, [False]*2, [False]*2,
         'https://clcloud.minimed.com/connect/carepartner/v2', 99),
    6:  (18105, '015a25288ba8', '1b196aff22cd', 2, [False]*2, [False]*2,
         'https://clcloud.minimed.com/connect/carepartner/v2', 99),
    7:  (42, 'f249b63cb2fc', None, 0, [], [], None, 0),
    8:  (42, 'f249b63cb2fc', None, 0, [], [], None, 0),
    9:  (20256, 'f84886265667', '7850cce693d1', 3, [True]*3, [True]*3,
         'https://clcloud.minimed.com/connect/carepartner/v13', 109),
    10: (18105, '015a25288ba8', '1b196aff22cd', 2, [False]*2, [False]*2,
         'https://clcloud.minimed.com/connect/carepartner/v2', 99),
    11: (20345, '94b739dda478', 'a8acd4223ab8', 3, [True]*3, [True]*3,
         'https://clcloud-trials.minimed.com/connect/carepartner/v13', 109),
    12: (18105, '015a25288ba8', '1b196aff22cd', 2, [False]*2, [False]*2,
         'https://clcloud.minimed.com/connect/carepartner/v2', 99),
    13: (42, 'f249b63cb2fc', None, 0, [], [], None, 0),
    14: (42, 'f249b63cb2fc', None, 0, [], [], None, 0),
}

queued = {}
for line in open(os.path.join(HERE, 'run.log')):
    m = re.search(r'seq (\d+) queued (\S+) GET (\S+) \[(.*)\]', line)
    if m:
        queued[int(m.group(1))] = (m.group(2), m.group(3), m.group(4))

rows = []
for h in sorted(os.path.join(HERE, 'headers', f) for f in os.listdir(os.path.join(HERE, 'headers'))):
    seq = int(os.path.basename(h)[:3])
    if seq not in queued:
        continue
    hdr = {}
    lines = open(h, errors='replace').read().splitlines()
    status = lines[0].split()[1] if lines and lines[0].startswith('HTTP/') else '000'
    for line in lines[1:]:
        if ':' in line:
            k, v = line.split(':', 1)
            hdr[k.strip().lower()] = v.strip()
    q, url, role = queued[seq]
    parts = url.replace('https://', '').split('/')
    host, base, tail = parts[0], parts[3], parts[6]
    st = os.stat(h).st_mtime
    done = datetime.datetime.fromtimestamp(st, datetime.timezone.utc).isoformat().replace('+00:00', 'Z')
    row = {
        'seq': seq, 'host': host, 'base': base, 'tail': tail, 'role': role,
        'method': 'GET',
        'path': f'/connect/carepartner/{base}/discover/android/{tail}',
        'url': url, 'http_status': status,
        'content_type': hdr.get('content-type', '(none)'),
        'content_encoding': hdr.get('content-encoding', '(none)'),
        'x_amzn_errortype': hdr.get('x-amzn-errortype', '(none)'),
        'x_cache': hdr.get('x-cache', '(none)'),
        't_queued': q, 't_sent': None, 't_done': done,
        'body_mtime': done, 'body_mtime_epoch': repr(st),
        't_sent_basis': ('harness t_sent/t_done stamp files deleted by cleanup; '
                         't_sent unrecoverable and not guessed'),
        't_done_basis': 'kernel mtime of the retained response-header file',
    }
    if seq in PROJ:
        nb, shp, esp, ncp, has_a, has_u, cum, ctry = PROJ[seq]
        row.update({
            'body_bytes': nb,
            'body_sha256': None, 'body_sha256_prefix': shp,
            'tail_erased_sha256': None, 'tail_erased_sha256_prefix': esp,
            'projection_source': 'printed by the original send-time projection from the real body; transcribed here',
            'document': ({
                'n_cp': ncp,
                'has_Auth0SSOConfiguration_key': has_a,
                'has_UseSSOConfiguration_key': has_u,
                'baseUrlCumulus': [cum] if cum else [],
                'n_supported_countries': ctry,
            } if ncp else None),
        })
    else:
        row.update({
            'body_bytes': None, 'body_sha256': None,
            'tail_erased_sha256': None, 'document': None,
            'harness_error': ('projection raised AttributeError before its ledger write; '
                              'body and stamps then deleted; only headers and t_queued survive. '
                              'The identical v13/android/3.6 URL is re-sent as seq 3, which '
                              'carries the positive control there.'),
        })
    rows.append(row)

rows.sort(key=lambda r: r['seq'])
with open(LEDGER, 'w') as f:
    for r in rows:
        f.write(json.dumps(r, sort_keys=True) + '\n')
print(f'rebuilt {len(rows)} rows from {len(queued)} surviving queued lines and headers (no requests sent)')
