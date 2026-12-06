#!/usr/bin/env python3
"""Area BF — zero-request re-derivation of the ledger and the field-order classes.

Reads only files already committed in this pass and in area BA's log. Never
contacts a vendor. Exit 0 when the accounting and the classification agree.
"""
import hashlib
import json
import os
from datetime import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
BA = os.path.join(HERE, '..', '2026-12-05-area-ba-patients-host-portability')
LEDGER = os.path.join(HERE, 'results.jsonl')
HDRS = os.path.join(HERE, 'headers')
CAP = 6
EU_ORDER = '0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8'
COM_ORDER = 'c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83'
SUBJECTS = ('com-cps-with', 'eu-cps-with-1', 'eu-cps-with-2', 'eu-cps-with-3')

rows = [json.loads(l) for l in open(LEDGER) if l.strip()]
assert len(rows) == CAP, f'ledger has {len(rows)} rows, cap {CAP}'
assert all(r['method'] == 'GET' for r in rows), 'a non-GET row is in the ledger'
assert all(r['curl_exit'] == 0 for r in rows), 'a curl failure is in the ledger'
assert sorted({r['host'] for r in rows}) == ['carelink.medtronic.com', 'carelink.medtronic.eu']
assert [r['tag'] for r in rows[:3]] == ['com-c1-pow', 'com-c2-absent', 'com-cps-with']
assert [r['tag'] for r in rows[3:]] == ['eu-cps-with-1', 'eu-cps-with-2', 'eu-cps-with-3']
assert rows[0]['http_status'] == '200' and rows[0]['body_bytes'] == 97
assert rows[1]['http_status'] == '404' and rows[1]['body_bytes'] == 0
assert rows[1]['content_type'] == '(none)'
print(f'accounting: {len(rows)} of {CAP} cap, GET only, 2 hosts, 2 live controls first on .com')

# BA's committed bodies: the 0-request reference, with full field names.
for tag, want in (('eu-cps-with', EU_ORDER), ('com-cps-with', COM_ORDER)):
    p = os.path.join(BA, 'headers', tag + '.b')
    raw = open(p, 'rb').read()
    assert hashlib.sha256(raw).hexdigest() == want, f'BA {tag} digest moved'
    fields = [l.strip() for l in raw.decode().splitlines() if '"field"' in l]
    expect = ('"field" : "searchCarePartners.arg0",', '"field" : "searchCarePartners.arg2",')
    if tag == 'com-cps-with':
        expect = tuple(reversed(expect))
    assert tuple(fields) == expect, f'BA {tag} field order: {fields}'
print('BA 0-request re-read: .eu arg0/arg2, .com arg2/arg0; two entries, four full field names')

# Classify each subject from its committed body: digest AND line 3/7 field order.
classes = {}
for r in rows[2:]:
    tag = r['tag']
    raw = open(os.path.join(HDRS, tag + '.b'), 'rb').read()
    d = hashlib.sha256(raw).hexdigest()
    assert d == r['body_sha256'], f'{tag}: ledger digest disagrees with committed body'
    assert len(raw) == 237 and r['http_status'] == '400'
    fields = [l.strip() for l in raw.decode().splitlines() if '"field"' in l]
    assert len(fields) == 2
    if d == EU_ORDER and fields[0].endswith('arg0",'):
        cls = '.eu order (arg0 then arg2)'
    elif d == COM_ORDER and fields[0].endswith('arg2",'):
        cls = '.com order (arg2 then arg0)'
    else:
        cls = 'NEITHER — investigate'
    classes[tag] = cls
    print(f"seq {r['seq']} {r['host']:24s} {tag:14s} {d[:16]} {cls}")
assert classes['com-cps-with'].startswith('.eu order'), '.com subject did not flip'
assert classes['eu-cps-with-1'].startswith('.eu order')
assert classes['eu-cps-with-2'].startswith('.com order')
assert classes['eu-cps-with-3'].startswith('.com order')
assert len(set(classes.values())) == 2, 'both orders must be present in this run'
print('verdict: both orders occur on .eu inside one run, and .com carries the .eu order — not deployment-stable')

# Two clocks, same-host consecutive pairs only, in request order.
def gaps(host, key):
    vals = [r[key] for r in rows if r['host'] == host]
    if key == 'body_mtime_ns':
        nums = [int(v) / 1e9 for v in vals]
    else:
        nums = [datetime.fromisoformat(v.replace('Z', '+00:00')).timestamp() for v in vals]
    return [round(b - a, 3) for a, b in zip(nums, nums[1:])]

for host in ('carelink.medtronic.com', 'carelink.medtronic.eu'):
    sent = gaps(host, 't_sent')
    mt = gaps(host, 'body_mtime_ns')
    neg = sum(1 for r in rows if r['host'] == host and
              datetime.fromisoformat(r['t_done'].replace('Z', '+00:00')) <
              datetime.fromisoformat(r['t_sent'].replace('Z', '+00:00')))
    print(f'{host}: t_sent gaps {sent}, floor {min(sent):.3f} s, '
          f'under 2.5 s {sum(g < 2.5 for g in sent)}, negative durations {neg}; '
          f'mtime gaps {mt}, floor {min(mt):.3f} s, under 2.5 s {sum(g < 2.5 for g in mt)}')
    assert all(g >= 2.5 for g in sent), f'sub-2.5 s t_sent gap on {host}'
    assert all(g >= 2.5 for g in mt), f'sub-2.5 s mtime gap on {host}'
print('OK')
