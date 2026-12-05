#!/usr/bin/env python3
"""Area BB — re-derive every figure in FINDINGS.md from results.jsonl. ZERO requests.

AGENTS.md §6 item 5: prose is derived from the ledger, never from another prose
summary. Every table in FINDINGS.md is printed here, so a number that drifts
from the ledger shows up as a diff in this output rather than as a plausible
sentence there.

Usage: verify.py [<scratch-dir>]   # scratch dir only enables clock B (mtimes)
"""
import datetime
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(HERE, "results.jsonl")
ROWS = [json.loads(l) for l in open(LEDGER) if l.strip()]
CAP = 30

HOSTS = ("carelink.medtronic.eu", "carelink-support.medtronic.com",
         "carelinkhp.minimed.eu")
# Recorded expectations from area AN's four-host matrix, asserted not assumed.
EXPECT = {
    "carelink.medtronic.eu": ("96", "a977733a53ee0d5f",
                              "0f2c5f6257a6fc6af22e4b31309264df4c148e08016c196e1048bdc19a87e32d"),
    "carelink-support.medtronic.com": ("97", "370e3bba0d28c540",
                              "f637c8d0cd4ec6bc70944f7c9083ace6c205c5ecd22ce5da6ed533ece6d9a1bc"),
    "carelinkhp.minimed.eu": ("96", "a977733a53ee0d5f",
                              "0f2c5f6257a6fc6af22e4b31309264df4c148e08016c196e1048bdc19a87e32d"),
}
PAIRS = (("APEX", "apex-slash", "apex-double"),
         ("A /app", "app-bare", "app-slash"),
         ("B /hcp/configuration", "cfg-bare", "cfg-slash"),
         ("H /hcp", "hcp-bare", "hcp-slash"))

by = {r["seq"]: r for r in ROWS}
print(f"== rows {len(ROWS)}  cap {CAP}  over cap {len(ROWS) > CAP} ==")
print(f"== hosts {sorted({r['host'] for r in ROWS})} ==")
print(f"== methods {sorted({r['method'] for r in ROWS})} ==")
print(f"== curl_exit != 0 (FAILURES, never absences): "
      f"{[r['seq'] for r in ROWS if r['curl_exit'] != 0]} ==")
print(f"== statuses {sorted({r['http_status'] for r in ROWS})} ==")

print("\n== CONTROLS FIRST, PER HOST ==")
for host in HOSTS:
    rs = [r for r in ROWS if r["host"] == host]
    c1, c2 = rs[0], rs[1]
    eb, esha, _ = EXPECT[host]
    c1_ok = (c1["tag"] == "c1-pow-crm" and c1["http_status"] == "200"
             and c1["body_bytes"] == int(eb) and c1["body_sha256"].startswith(esha)
             and c1["sent_headers"] == "X-System-ID: ProWeb")
    c2_ok = (c2["tag"] == "c2-absent" and c2["http_status"] == "404"
             and c2["body_bytes"] == 0 and c2["content_type"] == "(none)")
    print(f"  {host:34s} C1 {c1['http_status']}/{c1['body_bytes']}B/"
          f"{c1['body_sha256'][:16]} {'PASS' if c1_ok else 'FAIL'}  "
          f"C2 {c2['http_status']}/{c2['body_bytes']}B/ct={c2['content_type']} "
          f"{'PASS' if c2_ok else 'FAIL'}")

print("\n== THE FOUR PRE-REGISTERED PAIRS, PER HOST ==")
for host in HOSTS:
    rows = {r["tag"]: r for r in ROWS if r["host"] == host}
    _, _, entry = EXPECT[host]
    print(f"  {host}")
    for name, a, b in PAIRS:
        ra, rb = rows[a], rows[b]
        same = (ra["http_status"] == rb["http_status"]
                and ra["body_bytes"] == rb["body_bytes"]
                and ra["body_sha256"] == rb["body_sha256"]
                and ra["content_type"] == rb["content_type"])
        print(f"    {name:22s} {ra['path']:22s} {ra['http_status']:3s}/"
              f"{ra['body_bytes']:4d}B/{(ra['body_sha256'][:12] or '-')}"
              f"   vs   {rb['path']:22s} {rb['http_status']:3s}/"
              f"{rb['body_bytes']:4d}B/{(rb['body_sha256'][:12] or '-')}"
              f"   -> {'IDENTICAL' if same else 'DIFFER'}")
    eb = rows["apex-slash"]
    print(f"    entry digest expected {entry[:16]}  ->  "
          f"{'MATCH' if eb['body_sha256'] == entry else 'MISMATCH'}")

print("\n== SPACING: CLOCK A = t_sent (the ledger clock) ==")
def ts(s):
    return datetime.datetime.strptime(s, "%Y-%m-%dT%H:%M:%S.%fZ")
for host in HOSTS:
    rs = sorted((r for r in ROWS if r["host"] == host), key=lambda r: r["seq"])
    gaps = [(ts(rs[i + 1]["t_sent"]) - ts(rs[i]["t_sent"])).total_seconds()
            for i in range(len(rs) - 1)]
    neg = [(r["seq"], (ts(r["t_done"]) - ts(r["t_sent"])).total_seconds())
           for r in rs if ts(r["t_done"]) < ts(r["t_sent"])]
    short = [f"{rs[i]['seq']}->{rs[i+1]['seq']} {g:.3f}s"
             for i, g in enumerate(gaps) if g < 2.5]
    print(f"  {host:34s} rows {len(rs)} gaps {len(gaps)} floor {min(gaps):.3f}s "
          f"max {max(gaps):.3f}s under 2.5s: {len(short)} {short}")
    print(f"    impossible durations (t_done < t_sent): {len(neg)} {neg}")

print("\n== SPACING: CLOCK B = kernel body mtimes (NOT re-derivable from a clone) ==")
if len(sys.argv) > 1:
    sc = sys.argv[1]
    for host in HOSTS:
        rs = sorted((r for r in ROWS if r["host"] == host), key=lambda r: r["seq"])
        mt = [(r["seq"], os.path.getmtime(os.path.join(sc, f"{host}__{r['tag']}.b")))
              for r in rs if os.path.exists(os.path.join(sc, f"{host}__{r['tag']}.b"))]
        if len(mt) < 2:
            print(f"  {host}: only {len(mt)} bodies stat-able")
            continue
        g2 = [mt[i + 1][1] - mt[i][1] for i in range(len(mt) - 1)]
        distinct = len({round(m, 3) for _, m in mt})
        print(f"  {host:34s} bodies {len(mt)} gaps {len(g2)} floor {min(g2):.3f}s "
              f"under 2.5s: {sum(g < 2.5 for g in g2)}  "
              f"distinct mtimes {distinct}/{len(mt)} "
              f"({'LIVE' if distinct == len(mt) else 'NOT LIVE'})")
else:
    print("  not run (pass the scratch dir to enable)")
