#!/usr/bin/env python3
"""Zero-request repair of this pass's ledger, 2026-12-06.

The send-time projection wrote the *paths* of the two scratch stamp files into
`t_sent` and `t_done` instead of reading their contents. Cleanup then deleted
those scratch files, so the harness-clock send and finish instants are not
recoverable and are not guessed here. The path strings are also machine paths,
which AGENTS.md §7 forbids in the diff; they are removed, not quoted.

What survives and is used, with its basis named in every row:

* `t_queued`       — harness clock, stamped before the per-host lock is taken
                     (unchanged from the run).
* `t_header_mtime` — kernel mtime of the retained response-header file, written
                     by curl as the response arrives (docs/09 §4 second clock).
* `t_done`         — kernel mtime of the transient body file, written by curl at
                     body completion; labelled with `t_done_basis`. This is the
                     same oracle area BE used for its null-`t_sent` rows.
* `t_sent`         — null, with `t_sent_basis` saying why. No value inferred.

This script sends no request and changes no verdict, digest, byte count, status
or key-membership field. Run once on the three-row ledger; the dated Correction
section in FINDINGS.md records the defect and this repair.
"""
import datetime
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, 'results.jsonl')
HEADERS = os.path.join(HERE, 'headers')

SENT_BASIS = (
    'harness send stamp never read: projection stored the scratch path; '
    'scratch deleted at cleanup; unrecoverable and not guessed'
)
DONE_BASIS = (
    'kernel mtime of the transient body file (curl write completion); '
    'harness finish stamp unrecoverable for the same reason as t_sent'
)


def iso(epoch):
    return datetime.datetime.fromtimestamp(
        epoch, datetime.timezone.utc
    ).isoformat().replace('+00:00', 'Z')


def main():
    with open(LEDGER) as f:
        rows = [json.loads(line) for line in f if line.strip()]
    assert len(rows) == 3, f'expected 3 rows, found {len(rows)}'
    for row in rows:
        tag = f"{row['seq']:03d}_" + row['host'].replace('.', '_') + '_' + \
              row['base'] + '_' + row['tail'].replace('/', '_') + '.h'
        hdr = os.path.join(HEADERS, tag)
        assert os.path.isfile(hdr), f'missing retained header: {tag}'
        assert isinstance(row['t_sent'], str) and row['t_sent'].startswith('/'), \
            'unexpected t_sent value — refusing to overwrite real data'
        assert isinstance(row['t_done'], str) and row['t_done'].startswith('/'), \
            'unexpected t_done value — refusing to overwrite real data'
        row['t_header_mtime'] = iso(os.stat(hdr).st_mtime)
        row['t_header_mtime_basis'] = 'kernel mtime of the retained response-header file'
        row['t_sent'] = None
        row['t_sent_basis'] = SENT_BASIS
        row['t_done'] = row['body_mtime']
        row['t_done_basis'] = DONE_BASIS
        # An explicit guard: no machine path may survive anywhere in the row.
        assert '/home/' not in json.dumps(row), 'machine path still present'
    with open(LEDGER, 'w') as f:
        for row in rows:
            f.write(json.dumps(row, sort_keys=True) + '\n')
    print(f'repaired {len(rows)} rows; 0 requests sent')


if __name__ == '__main__':
    main()
