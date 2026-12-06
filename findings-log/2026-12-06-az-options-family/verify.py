#!/usr/bin/env python3
"""Re-derive area AZ's accounting, spacing and cell classification from committed artefacts.

Reads only results.jsonl and headers/*.h in this directory. Zero requests.
Follows docs/09 §4: report the harness clock and the kernel body-mtime clock
side by side; validate mtimes against t_done (not t_sent); compare the two
clocks per gap, not at their endpoints; never assert a cause for a corrupt row.
"""
import json
import os
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, "results.jsonl")
CAP = 9
HOSTS = ["carelink.medtronic.com", "carelink.medtronic.eu",
         "carelink-support.medtronic.com"]
ROLES = ["CONTROL-1", "CONTROL-2", "SUBJECT"]
POS_DIGEST = "16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12"


def ts(s):
    return datetime.strptime(s, "%Y-%m-%dT%H:%M:%S.%fZ").replace(tzinfo=timezone.utc)


def gaps(xs):
    return [round((b - a).total_seconds(), 3) for a, b in zip(xs, xs[1:])]


def main():
    rows = [json.loads(l) for l in open(LEDGER, encoding="utf-8") if l.strip()]
    assert len(rows) == CAP, f"ledger has {len(rows)} rows, cap is {CAP}"
    assert all(r["method"] == "OPTIONS" for r in rows), "non-OPTIONS row"
    assert all(r["curl_exit"] == 0 for r in rows), "curl failure recorded"
    assert all(r["sent_headers"] == "(none)" for r in rows), "header sent"
    assert all(r["path"].startswith("/hcp/patients") for r in rows), "path outside subtree"

    print(f"ROWS {len(rows)} of CAP {CAP}; method=OPTIONS on every row; "
          f"curl_exit=0 on every row; headers sent=(none) on every row")

    # Structure: controls first per host, then subject; three cells each.
    by_host = {h: [] for h in HOSTS}
    for r in rows:
        by_host[r["host"]].append(r)
    for h in HOSTS:
        cells = by_host[h]
        assert len(cells) == 3, f"{h}: {len(cells)} cells"
        for r, role in zip(cells, ROLES):
            assert r["role"].startswith(role), f"{h} seq {r['seq']}: expected {role}"
        print(f"ORDER {h}: " + " -> ".join(
            f"{r['seq']}:{r['role'].split()[1]}" if len(r["role"].split()) > 1
            else f"{r['seq']}:{r['role']}" for r in cells))

    # Cell classification.
    load = ("http_status", "body_bytes", "body_sha256", "content_type", "allow",
            "acam", "acao")
    digests = []
    for h in HOSTS:
        c1, c2, sub = by_host[h]
        pos_ok = (str(c1["http_status"]) == "200" and c1["allow"] == "POST, OPTIONS"
                  and c1["body_bytes"] == 13 and c1["body_sha256"] == POS_DIGEST)
        absent_ok = (str(c2["http_status"]) == "404" and c2["body_bytes"] == 0
                     and c2["content_type"] == "(none)" and c2["allow"] == "(none)")
        same = all(a[k] == b[k] for k in load for a, b in [(c2, sub)])
        print(f"CELLS {h}: pos={'PASS' if pos_ok else 'FAIL'} "
              f"absent={'PASS' if absent_ok else 'FAIL'} "
              f"subject_is_absent_shape={'PASS' if same else 'FAIL'} "
              f"subject={sub['http_status']}/{sub['body_bytes']}B/"
              f"CT={sub['content_type']}/Allow={sub['allow']}")
        assert pos_ok and absent_ok and same, f"{h}: control/subject gate failed"
        digests.append(c1["body_sha256"])
    assert len(set(digests)) == 1, "positive sibling digests differ across hosts"
    print(f"DIGEST positive sibling byte-identical on 3 of 3 hosts: {digests[0]}")

    # Spacing: two clocks, same-host consecutive pairs only.
    for label, key, conv in (("t_sent", "t_sent", ts),
                             ("body_mtime_ns", "body_mtime_ns",
                              lambda x: datetime.fromtimestamp(x / 1e9, tz=timezone.utc))):
        all_g = []
        for h in HOSTS:
            g = gaps([conv(r[key]) for r in by_host[h]])
            all_g.extend(g)
            print(f"GAPS {label} {h}: {g}")
        print(f"FLOOR {label}: {min(all_g):.3f} s over {len(all_g)} same-host gaps; "
              f"{sum(1 for g in all_g if g < 2.5)} under 2.5 s; "
              f"{sum(1 for g in all_g if g < 2.0)} under 2.0 s")

    # Per-gap disagreement between the two clocks (docs/09: compare where they differ).
    disagree = []
    for h in HOSTS:
        sg = gaps([ts(r["t_sent"]) for r in by_host[h]])
        mg = gaps([datetime.fromtimestamp(r["body_mtime_ns"] / 1e9, tz=timezone.utc)
                   for r in by_host[h]])
        disagree.extend(abs(a - b) for a, b in zip(sg, mg))
    print(f"CLOCKS max per-gap |t_sent - mtime| = {max(disagree):.3f} s "
          f"over {len(disagree)} pairs")

    # Validate the mtime series against t_done, not t_sent.
    bad_dur, bad_mtime = [], []
    offsets = []
    for r in rows:
        dur = (ts(r["t_done"]) - ts(r["t_sent"])).total_seconds()
        if dur < 0:
            bad_dur.append((r["seq"], round(dur, 3)))
        off = (ts(r["t_done"]) - datetime.fromtimestamp(
            r["body_mtime_ns"] / 1e9, tz=timezone.utc)).total_seconds()
        offsets.append(round(off, 3))
        if off < 0:
            bad_mtime.append((r["seq"], round(off, 3)))
    print(f"CORRUPT t_sent durations (t_done < t_sent): {bad_dur}")
    print(f"mtime after t_done (impossible): {bad_mtime}")
    print(f"t_done - body_mtime range: {min(offsets):.3f} .. {max(offsets):.3f} s")
    print("VERDICT: family-wide negative" if all(
        str(by_host[h][2]["http_status"]) == "404" for h in HOSTS)
        else "VERDICT: split")


if __name__ == "__main__":
    main()
