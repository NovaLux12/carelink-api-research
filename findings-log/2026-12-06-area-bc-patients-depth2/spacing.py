#!/usr/bin/env python3
"""Re-derive same-host spacing from the committed ledger and body-write stamps.

Zero vendor requests. Clock A is t_sent in results.jsonl (the request-send
rule's own clock). Clock B is the kernel mtime at which curl wrote each body,
captured inside the host lock into stamps/<seq>-mtime. git does not preserve
mtimes, so clock B is re-derivable here only while stamps/ is present; the
committed spacing.txt records the measured values for a clean clone.
"""

import datetime
import json
import pathlib
import statistics

HERE = pathlib.Path(__file__).resolve().parent
rows = [json.loads(line) for line in (HERE / "results.jsonl").read_text().splitlines() if line.strip()]
stamps = {}
for p in (HERE / "stamps").glob("*-mtime"):
    stamps[int(p.name.split("-")[0])] = datetime.datetime.fromisoformat(p.read_text().strip())


def t(s):
    return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))


print(f"rows: {len(rows)}, body-mtime stamps: {len(stamps)}")
durs = [(t(r["t_done"]) - t(r["t_sent"])).total_seconds() for r in rows]
print("impossible negative durations (t_done < t_sent):",
      [(r["seq"], round(d, 3)) for r, d in zip(rows, durs) if d < 0] or "none")

for label, get in (("clock A (t_sent)", lambda r: t(r["t_sent"])),
                   ("clock B (kernel body mtime)", lambda r: stamps[r["seq"]])):
    by_host = {}
    for r in rows:
        by_host.setdefault(r["host"], []).append((r["seq"], get(r)))
    gaps = []
    for host, cells in by_host.items():
        cells.sort()
        for (a, ta), (b, tb) in zip(cells, cells[1:]):
            gaps.append(((tb - ta).total_seconds(), f"{a}->{b}", host))
    print(f"\n{label}")
    print(f"  same-host gaps: {len(gaps)}  "
          f"(expected sum(host rows - 1) = {sum(len(v) - 1 for v in by_host.values())})")
    print(f"  floor: {min(g[0] for g in gaps):.3f} s   "
          f"median: {statistics.median(g[0] for g in gaps):.3f} s   "
          f"max: {max(g[0] for g in gaps):.3f} s")
    print(f"  under 2.5 s: {[(round(g, 3), p, h) for g, p, h in gaps if g < 2.5] or 'none'}")
    print(f"  under 2.0 s: {[(round(g, 3), p, h) for g, p, h in gaps if g < 2.0] or 'none'}")
    if label.startswith("clock B"):
        distinct = len({stamps[r["seq"]] for r in rows if r["seq"] in stamps})
        print(f"  distinct body mtimes: {distinct} of {len(rows)} -> "
              f"{'LIVE' if distinct == len(rows) else 'NOT LIVE'}")
