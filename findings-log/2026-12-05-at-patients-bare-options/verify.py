#!/usr/bin/env python3
"""Zero-request re-derivation of area AT's accounting and verdict.

Reads only results.jsonl and the committed header captures. Prints the same-host
spacing floor on two clocks (the ledger t_sent series and the kernel body-mtime
series), checks that the two controls match their pre-registered expectations,
and checks that the subject cell is byte-identical to the absent control on the
load-bearing fields. Exits 1 on any disagreement; no network access.
"""
import datetime as dt
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
rows = [json.loads(l) for l in open(os.path.join(HERE, 'results.jsonl'), encoding='utf-8') if l.strip()]
fail = []


def parse(s):
    return dt.datetime.strptime(s, '%Y-%m-%dT%H:%M:%S.%fZ').timestamp()


def gaps(vals):
    return [vals[i+1] - vals[i] for i in range(len(vals) - 1)]


print('rows:', len(rows), 'cap: 3')
for r in rows:
    print(f"seq={r['seq']} {r['method']} {r['path']} -> {r['http_status']} "
          f"{r['body_bytes']}B ct={r['content_type']} allow={r['allow']} "
          f"sha256={r['body_sha256'][:16] or '(none)'}")

hosts = {r['host'] for r in rows}
if hosts != {'carelinkhp.minimed.eu'}:
    fail.append(f'unexpected hosts: {hosts}')
if [r['method'] for r in rows] != ['OPTIONS'] * 3:
    fail.append('a request other than empty-body OPTIONS is in the ledger')
if any(r['sent_headers'] != '(none)' for r in rows):
    fail.append('a request carried a header')

send = [parse(r['t_sent']) for r in rows]
done = [parse(r['t_done']) for r in rows]
mtime = [r['body_mtime_ns'] / 1e9 for r in rows]
for name, series in (('t_sent', send), ('body_mtime', mtime)):
    g = gaps(series)
    print(f'{name}: {len(g)} same-host gaps, floor {min(g):.3f} s, '
          f'{sum(x < 2.5 for x in g)} under 2.5 s, '
          f'{sum(x < 2.0 for x in g)} under 2.0 s')
    if any(x < 2.5 for x in g):
        fail.append(f'{name} floor below 2.5 s')
durs = [done[i] - send[i] for i in range(len(rows))]
print('durations:', ' '.join(f'{d:.3f}' for d in durs))
if any(d < 0 for d in durs):
    fail.append('impossible negative request duration')
print('distinct body mtimes:', len(set(mtime)), 'ascending:', mtime == sorted(mtime))
if len(set(mtime)) != len(rows) or mtime != sorted(mtime):
    fail.append('body-mtime oracle is dead or unordered')

# The two clocks are both live; publish their disagreement per gap, never only
# their extents (docs/09 §4).
diffs = [abs(a-b) for a, b in zip(gaps(send), gaps(mtime))]
print('per-gap |t_sent - mtime|:', ' '.join(f'{d:.3f}' for d in diffs),
      'max', f'{max(diffs):.3f}')

c1, c2, s1 = rows
if not (c1['http_status'] == '200' and c1['allow'] == 'POST, OPTIONS'
        and c1['body_bytes'] == 13
        and c1['body_sha256'] == '16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12'):
    fail.append('CONTROL-1 did not reproduce the pre-registered positive shape')
if not (c2['http_status'] == '404' and c2['body_bytes'] == 0 and c2['content_type'] == '(none)'
        and c2['allow'] == '(none)'):
    fail.append('CONTROL-2 did not reproduce the pre-registered absent shape')
keys = ('http_status', 'body_bytes', 'body_sha256', 'content_type', 'allow', 'acam', 'acao')
if any(s1[k] != c2[k] for k in keys):
    fail.append('SUBJECT differs from the absent control on a load-bearing field')
if not (s1['http_status'] == '404' and s1['allow'] == '(none)'):
    fail.append('SUBJECT is not the negative the finding records')

hs = sorted(glob.glob(os.path.join(HERE, 'headers', '*.h')))
print('header captures:', len(hs))
if len(hs) != 3:
    fail.append('expected one sanitized header capture per request')
for h in hs:
    t = open(h, encoding='utf-8').read()
    for banned in ('set-cookie', 'authorization:', 'jsessionid_', 'sessiondata', '/home/'):
        if banned in t.lower():
            fail.append(f'{os.path.basename(h)} contains {banned}')

if fail:
    print('VERIFY FAIL:', '; '.join(fail))
    sys.exit(1)
print('VERIFY OK — negative verdict, both controls pass, two live clocks, 0 sub-2.5 s gaps')
