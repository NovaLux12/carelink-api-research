#!/usr/bin/env python3
"""Recover ledger rows for the two requests sent by the first (defective)
invocation of probe.sh. No request is sent by this script.

The first run's projection step raised `AttributeError: '_io.TextIOWrapper'
object has no attribute 'st_mtime'` before it wrote its ledger rows, and the
harness then removed the transient body and stamp files. What survives on disk
is the two response-header files and the two `queued` lines in run.log. Those
are recorded here verbatim; every field that cannot be recovered from them is
null and is named in `harness_error` rather than guessed.
"""

import datetime
import glob
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, 'results.jsonl')
RUNLOG = os.path.join(HERE, 'run.log')

queued = {}
for line in open(os.path.join(HERE, 'run.log')):
    m = re.search(r'seq (\d+) queued (\S+) GET (\S+) \[(.*)\]', line)
    if m:
        queued[int(m.group(1))] = (m.group(2), m.group(3), m.group(4))

rows = []
for h in sorted(glob.glob(os.path.join(HERE, 'headers', '00[12]_*.h'))):
    seq = int(os.path.basename(h)[:3])
    hdr = {}
    lines = open(h, errors='replace').read().splitlines()
    status = lines[0].split()[1] if lines and lines[0].startswith('HTTP/') else '000'
    for line in lines[1:]:
        if ':' in line:
            k, v = line.split(':', 1)
            hdr[k.strip().lower()] = v.strip()
    url = queued[seq][1]
    parts = urlsplit = url.replace('https://', '').split('/')
    host = parts[0]
    base, tail = parts[3], parts[6]
    mtime = os.stat(h).st_mtime
    done = datetime.datetime.fromtimestamp(mtime, datetime.timezone.utc).isoformat().replace('+00:00', 'Z')
    rows.append({
        'seq': seq,
        'host': host,
        'base': base,
        'tail': tail,
        'role': 'CONTROL-' + ('positive' if seq == 1 else 'absent') +
                ' — VOIDED PREFLIGHT: sent first, projection failed; see harness_error',
        'method': 'GET',
        'path': f'/connect/carepartner/{base}/discover/android/{tail}',
        'url': url,
        'http_status': status,
        'curl_exit': None,
        'body_bytes': None,
        'body_sha256': None,
        'tail_erased_sha256': None,
        'content_type': hdr.get('content-type', '(none)'),
        'content_encoding': hdr.get('content-encoding', '(none)'),
        'x_amzn_errortype': hdr.get('x-amzn-errortype', '(none)'),
        'x_cache': hdr.get('x-cache', '(none)'),
        'document': None,
        't_queued': queued[seq][0],
        't_sent': None,
        't_done': done,
        't_done_basis': 'kernel mtime of the retained response-header file, not the harness stamp',
        'body_mtime': None,
        'body_mtime_epoch': None,
        'harness_error': ('projection raised AttributeError on this request before any ledger '
                          'row was written; the transient body and the t_sent/t_done stamp '
                          'files were then removed by harness cleanup. Only the response headers '
                          'and t_queued survive. No body bytes, digest or key membership is '
                          'claimed for this row. The identical v13/android/3.6 URL is re-sent '
                          'as question cell 3 and carries the positive control there.'),
    })

with open(LEDGER, 'w') as f:
    for r in rows:
        f.write(json.dumps(r, sort_keys=True) + '\n')
print(f'recovered {len(rows)} preflight rows (no requests sent)')
