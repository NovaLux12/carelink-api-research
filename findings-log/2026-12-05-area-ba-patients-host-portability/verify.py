#!/usr/bin/env python3
"""Zero-request re-derivation of area BA's ledger accounting and spacing."""
import collections
import json
import os
from datetime import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, 'results.jsonl')
CAP = 24
DELAY = 2.5
HOSTS = ('carelink.medtronic.com', 'carelink.medtronic.eu',
         'carelink-support.medtronic.com')


def ts(s):
    return datetime.fromisoformat(s.replace('Z', '+00:00'))


def main():
    rows = [json.loads(l) for l in open(LEDGER) if l.strip()]
    print(f'rows={len(rows)} cap={CAP}')
    assert len(rows) == CAP, 'ledger length != cap'
    by = collections.defaultdict(list)
    for r in rows:
        by[r['host']].append(r)
    assert set(by) == set(HOSTS), 'unexpected host set'
    assert all(len(v) == 8 for v in by.values()), 'not 8 cells per host'
    assert collections.Counter(r['method'] for r in rows) == {'GET': 18, 'OPTIONS': 6}
    assert collections.Counter(r['sent_headers'] for r in rows) == {
        '(none)': 15, 'X-System-ID: ProWeb': 9}
    assert [r['seq'] for r in rows] == list(range(1, CAP + 1))

    # Controls first, per host: rows 1-2, 9-10, 17-18.
    for base in (1, 9, 17):
        a, b = rows[base - 1:base + 1]
        assert a['path'] == '/hcp/configuration/public/pow.crm.settings'
        assert a['sent_headers'] == 'X-System-ID: ProWeb'
        assert a['http_status'] == '200'
        assert a['content_type'] == 'application/octet-stream'
        assert b['path'] == '/hcp/patients/zz-ba-absent-3141'
        assert b['sent_headers'] == '(none)'
        assert (b['http_status'], b['body_bytes'], b['content_type']) == (
            '404', 0, '(none)')
    print('controls: 6 of 6 first on their host and matching')

    bad_clock = []
    for host in HOSTS:
        rs = by[host]
        sg = [(ts(b['t_sent']) - ts(a['t_sent'])).total_seconds()
              for a, b in zip(rs, rs[1:])]
        mg = [(b['body_mtime_ns'] - a['body_mtime_ns']) / 1e9
              for a, b in zip(rs, rs[1:])]
        assert len(sg) == len(mg) == 7, 'gap count != rows_per_host - 1'
        dur = [(ts(r['t_done']) - ts(r['t_sent'])).total_seconds() for r in rs]
        neg = [(r['seq'], round(d, 3)) for r, d in zip(rs, dur) if d < 0]
        short = [(a['seq'], b['seq'], round(g, 3))
                 for a, b, g in zip(rs, rs[1:], sg) if g < DELAY]
        distinct = len({r['body_mtime_ns'] for r in rs})
        print(f'{host}: t_sent floor {min(sg):.3f}s ({len(sg)} gaps), '
              f'sub-{DELAY} {short}, negative durations {neg}; '
              f'mtime floor {min(mg):.3f}s, sub-{DELAY} '
              f'{sum(g < DELAY for g in mg)}, {distinct}/8 distinct bodies')
        assert distinct == 8, 'mtime clock is dead on this host'
        assert min(mg) >= DELAY, 'kernel-body clock breached the rule'
        # The only t_sent sub-floor gaps must be the rows whose own t_sent
        # is later than t_done (the documented corrupt-t0 class).
        expected = {a['seq'] for s, _, _ in short for a in rs if a['seq'] == s}
        assert expected == {n for n, _ in neg}, (
            'a sub-floor gap has no corrupt-t0 row on this host')
        bad_clock += [(host, n, d) for n, d in neg]

    print(f'corrupt-t0 rows (no cause asserted): {bad_clock}')
    print('allowed values:', sorted({r['allow'] for r in rows}))
    print('400 digests:', {r['host']: r['body_sha256'][:16]
                           for r in rows if r['http_status'] == '400'})
    print('VERIFY OK — zero requests sent')


if __name__ == '__main__':
    main()
