# Area BB — does the `/hcp`-ONLY trailing-slash result hold on the other three clinic hosts?

**Claim:** NovaLux12/carelink-api-research#255
**Date:** 2026-12-05
**Hosts:** `carelink.medtronic.eu`, `carelink-support.medtronic.com`,
`carelinkhp.minimed.eu` — the three clinic hosts area AX did **not** own
([source: findings-log/2026-11-11-area-ax-trailing-slash/FINDINGS.md] §0, §8).
**Cap:** 30 requests. **Sent: 30.** **Rows in `results.jsonl`: 30.**
**Delay:** ≥ 2.5 s between requests to the same host, `sleep 2.5` **inside** the
per-host `flock -w 120 … .loop/host-<host>.lock`; both clocks reported in §6.
**Methods:** GET only. No POST, no OPTIONS, no token, no cookie, no auth, no
wordlist. Digest is sha256 of the decompressed body; `Content-Type` is recorded
for both forms of every pair, not just the status.

**The question, and it is one question:** AX measured on `carelink.medtronic.com`
that bare `/app` and `/app/` are byte-identical, bare and slashed
`/hcp/configuration` are both `404`, `/` and `//` are byte-identical, and `/hcp`
is the **only** prefix whose two forms disagree — a `/hcp`-specific asymmetry
([source: findings-log/2026-11-11-area-ax-trailing-slash/FINDINGS.md] §4, §5).
That was **one host**. Does it hold on each of the other three clinic hosts, or
does a second host show an asymmetric prefix elsewhere?

---

## 0. Verdict, in one paragraph, with the labels it needs

**The result HOLDS on all three hosts, and the negative is the finding: the
`/hcp`-only trailing-slash asymmetry is a property of the deployment family, not
of `carelink.medtronic.com` alone.** On every host, OBSERVED in one run:

- `/app` and `/app/` are byte-identical `200` / `text/html; charset=UTF-8` /
  5518 B / the host's own entry digest (§4 rows 5/6, 15/16, 25/26);
- `/hcp/configuration` and `/hcp/configuration/` are both `404` / 0 B / no
  `Content-Type` (rows 7/8, 17/18, 27/28), reproducing AX's B6 at the prefix
  root on a second, third and fourth host;
- `/` and `//` are byte-identical `200` / 5518 B / the same entry digest, with
  `--path-as-is` so the wire really saw `//` (rows 3/4, 13/14, 23/24);
- `/hcp` is the **only** prefix on each host whose two forms disagree — bare
  `/hcp` returns the entry document, slashed `/hcp/` returns a real `404`, 0 B,
  no `Content-Type` (rows 9/10, 19/20, 29/30), reproducing area AN in-run
  ([source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md]
  §4 cells 2/3, 6/7, 10/11, 14/15).

**The digests are host-family-specific, as AN recorded, and that is OBSERVED:**
`0f2c5f62…` on `.eu` and `carelinkhp`, `f637c8d0…` on `carelink-support` — the
support build is a **different 5518 B body**, so a `5518 B` size alone would not
have discriminated the two builds here (§5, §7).
**INFERRED, and labelled:** that the selector keys on the literal string
`/hcp/` with the slash included, and that the `/app` identity is one
slash-insensitive handler — byte identity cannot exclude two configurations
emitting identical bytes, and AN §6 established that the pipeline behind a
bare-prefix `200` is not observable by GET. No mechanism is claimed.

**A negative is a first-class answer.** AX's stated assumption — that one host
establishes a general property — is now satisfied for the deployment family it
named: four clinic hosts, four prefixes each, one asymmetric prefix in every
cell set. **What this pass does NOT claim:** that no other prefix anywhere on
these hosts is asymmetric (four prefixes were measured, not a census); anything
about the `clcloud`/`minimed` hosts; or any cause of the asymmetry.

---

## 1. Request accounting — 30 of a 30 cap, no failures, no retries

| | n |
|---|---|
| **Cap, declared before the first request** | **30** |
| Requests sent in total | **30** |
| Rows in `results.jsonl` | **30** |
| Failures (`curl_exit != 0` / 5xx / timeout) | **0** |
| Retries | **0** |
| Hosts contacted | **3** — the whole declared host set, no others |
| Requests to `clcloud.*`, `carelink.minimed.*`, Common Crawl, GitHub | **0** |
| POST / OPTIONS / token / auth / wordlist | **0** |

The cap was itemised **before the first request**, in `probe.sh`'s header, as
**3 hosts × (2 controls + 2 (pair A) + 2 (pair B) + 2 (apex) + 2 (pair H)) = 30**.
`docs/11`'s older "≤ 18" figure did not cover four two-form pairs plus two
controls on three hosts; claim #255 fixes the arithmetically complete number
before any request. **No revision was made and no unspent cell was filled.**
`wc -l results.jsonl` = **30** = the figure in this paragraph.

Every request has exactly one row with `t_queued`, `t_sent` and `t_done`.
Controls were sent **first on every host**: seq 1–2 (`.eu`), 11–12
(`carelink-support`), 21–22 (`carelinkhp`); the first pair cell on a host is
seq 3, 13 and 23 respectively. The fabricated name is `zz-bb-absent-3141`;
`git grep -c 'zz-bb-absent-3141'` returned **0 hits** at base `dafceb5`, before
this pass's own artefacts were added. At the PR head the name necessarily
appears in this pass's `FINDINGS.md`, `probe.sh`, `results.jsonl`, `run.log`
and console capture, so the check is stated at the base it was actually run at
rather than as an unanchored "0 hits at this head".

### 1a. Two spacing clocks — a t_sent defect disclosed, not smoothed over

The harness slept 2.5 s **inside** the lock before every request. The two clocks
disagree, and both are reported rather than one being chosen.

| Host | clock A `t_sent` floor | gaps < 2.5 s | clock B body-mtime floor | gaps < 2.5 s | distinct mtimes |
|---|---|---|---|---|---|
| `carelink.medtronic.eu` | 2.485 s | 1 (seq 7→8, 15 ms short) | 2.596 s | 0 | 10 / 10 |
| `carelink-support.medtronic.com` | 1.927 s | 2 (seq 13→14, 16→17) | 2.665 s | 0 | 10 / 10 |
| `carelinkhp.minimed.eu` | 2.136 s | 1 (seq 24→25) | 2.603 s | 0 | 10 / 10 |

Clock A also shows **3 impossible negative durations** — seq 13 (−0.614 s),
16 (−0.469 s), 24 (−0.406 s) — i.e. `t_done` stamped before `t_sent`. Each of
those three rows is exactly the row preceding a short clock-A gap, so the
short gaps are the **same corrupt-`t0` class** recorded in earlier passes;
**no cause is asserted**. The raw `t_sent` values are the live values written
inside the lock at send time (checked against the retained `.ts` files); they
were **not** edited after the run. Clock B's 10/10 distinct request-time
body mtimes per host prove that clock is **LIVE**, and it shows **0** sub-2.5 s
gaps on all three hosts — so **no delay rule was breached**. Clock B is a
point-in-time measurement: git does not preserve mtimes and the raw bodies are
not committed, so it is not re-derivable from a clean clone; clock A is.
`python3 verify.py <scratch>` re-derives both and every table below at
**0 requests**.

---

## 2. Controls first — 6 of 6 pass, and the oracle discriminates before any pair

| # | Host | Control | Expected (area AN) | Measured | Verdict |
|---|---|---|---|---|---|
| 1 | `.eu` | `/hcp/configuration/public/pow.crm.settings` + `X-System-ID: ProWeb` | 200 / 96 B / `a977733a…` | 200 / 96 B / `a977733a53ee0d5f…` / `application/octet-stream` | **PASS** |
| 2 | `.eu` | `/hcp/zz-bb-absent-3141` | 404 / 0 B / no CT | 404 / 0 B / `(none)` | **PASS** |
| 11 | `carelink-support` | same C1 | 200 / 97 B / `370e3bba…` | 200 / 97 B / `370e3bba0d28c540…` / `application/octet-stream` | **PASS** |
| 12 | `carelink-support` | same C2 | 404 / 0 B / no CT | 404 / 0 B / `(none)` | **PASS** |
| 21 | `carelinkhp` | same C1 | 200 / 96 B / `a977733a…` | 200 / 96 B / `a977733a53ee0d5f…` / `application/octet-stream` | **PASS** |
| 22 | `carelinkhp` | same C2 | 404 / 0 B / no CT | 404 / 0 B / `(none)` | **PASS** |

**OBSERVED:** on each host the two controls differ in status, size and
`Content-Type`, so a `200` is distinguishable from a `404` before any pair is
read. Under `/hcp/` the status is an oracle (AGENTS.md §8; area AK), which is
what makes row 10/20/30's `404` a real absence and not the SPA fallback.

---

## 3. The pre-registered outcome table — written before the first cell

The full table is in `probe.sh`'s header. Its discriminating entries and scores:

| Cell | Outcome that would have been read | Scored |
|---|---|---|
| `/app` vs `/app/` | A1 same digest → AX holds here / A2 slashed 200 + bare 404 → AN generalises / A3 bare 200 + slashed 404 → strongest refutation / A4 301/308 → DirectorySlash | **A1 on all 3** |
| `/hcp/configuration` vs `/hcp/configuration/` | B1 both 404 → AX's B6 holds / B2 bare 404 + slashed 405 → 405 reaches the root / B3 bare 200 + slashed 405 → AN at a deeper prefix | **B1 on all 3** |
| `/` vs `//` | X1 same digest → slash-count-insensitive / X2 `//` 404 → new boundary / X3 400/414 → request-line rejection | **X1 on all 3** |
| `/hcp` vs `/hcp/` | H1 200 entry + 404 → AN reproduces in-run / H2 both 200 or both 404 → drift | **H1 on all 3** |

No outcome was post-hoc and no cell was sent outside the itemised 30.

---

## 4. The matrix — 30 of 30 cells, every one a verdict

Digest is the sha256 of the decompressed body; `(none)` means no such header.

| # | Host | Path | Status | `Content-Type` | Bytes | sha256 (first 16) | Verdict |
|---|---|---|---|---|---|---|---|
| 1 | `.eu` | `/hcp/configuration/public/pow.crm.settings` | 200 | `application/octet-stream` | 96 | `a977733a53ee0d5f…` | control 1 — PASS |
| 2 | `.eu` | `/hcp/zz-bb-absent-3141` | **404** | `(none)` | 0 | — | control 2 — PASS |
| 3 | `.eu` | `/` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | apex bare — X1 reference |
| 4 | `.eu` | `//` (`--path-as-is`) | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **X1 — identical** |
| 5 | `.eu` | `/app` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **A1 — same as `/app/`** |
| 6 | `.eu` | `/app/` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | A1 |
| 7 | `.eu` | `/hcp/configuration` | **404** | `(none)` | 0 | — | **B1 — bare root** |
| 8 | `.eu` | `/hcp/configuration/` | **404** | `(none)` | 0 | — | **B1 — slashed root** |
| 9 | `.eu` | `/hcp` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **H1 — AN reproduces** |
| 10 | `.eu` | `/hcp/` | **404** | `(none)` | 0 | — | **H1 — the asymmetry** |
| 11 | `support` | `/hcp/configuration/public/pow.crm.settings` | 200 | `application/octet-stream` | 97 | `370e3bba0d28c540…` | control 1 — PASS |
| 12 | `support` | `/hcp/zz-bb-absent-3141` | **404** | `(none)` | 0 | — | control 2 — PASS |
| 13 | `support` | `/` | 200 | `text/html; charset=UTF-8` | 5518 | `f637c8d0cd4ec6bc…` | apex bare — X1 reference |
| 14 | `support` | `//` (`--path-as-is`) | 200 | `text/html; charset=UTF-8` | 5518 | `f637c8d0cd4ec6bc…` | **X1 — identical** |
| 15 | `support` | `/app` | 200 | `text/html; charset=UTF-8` | 5518 | `f637c8d0cd4ec6bc…` | **A1** |
| 16 | `support` | `/app/` | 200 | `text/html; charset=UTF-8` | 5518 | `f637c8d0cd4ec6bc…` | A1 |
| 17 | `support` | `/hcp/configuration` | **404** | `(none)` | 0 | — | **B1** |
| 18 | `support` | `/hcp/configuration/` | **404** | `(none)` | 0 | — | **B1** |
| 19 | `support` | `/hcp` | 200 | `text/html; charset=UTF-8` | 5518 | `f637c8d0cd4ec6bc…` | **H1 — AN reproduces** |
| 20 | `support` | `/hcp/` | **404** | `(none)` | 0 | — | **H1 — the asymmetry** |
| 21 | `carelinkhp` | `/hcp/configuration/public/pow.crm.settings` | 200 | `application/octet-stream` | 96 | `a977733a53ee0d5f…` | control 1 — PASS |
| 22 | `carelinkhp` | `/hcp/zz-bb-absent-3141` | **404** | `(none)` | 0 | — | control 2 — PASS |
| 23 | `carelinkhp` | `/` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | apex bare — X1 reference |
| 24 | `carelinkhp` | `//` (`--path-as-is`) | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **X1 — identical** |
| 25 | `carelinkhp` | `/app` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **A1** |
| 26 | `carelinkhp` | `/app/` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | A1 |
| 27 | `carelinkhp` | `/hcp/configuration` | **404** | `(none)` | 0 | — | **B1** |
| 28 | `carelinkhp` | `/hcp/configuration/` | **404** | `(none)` | 0 | — | **B1** |
| 29 | `carelinkhp` | `/hcp` | 200 | `text/html; charset=UTF-8` | 5518 | `0f2c5f6257a6fc6a…` | **H1 — AN reproduces** |
| 30 | `carelinkhp` | `/hcp/` | **404** | `(none)` | 0 | — | **H1 — the asymmetry** |

**Byte identity, not eyeballed:** within each host, the five `200` bodies at
rows 3/4/5/6/9 (and 13/14/15/16/19, and 23/24/25/26/29) are byte-for-byte equal
by direct comparison of the retained decompressed bodies, and all carry the
same sha256. The local `cmp` wrapper rejected `--silent` in this environment, so
the comparison was done as a direct Python byte compare; the digest equality in
`results.jsonl` is the check that re-derives from the committed ledger.

**Full digests:**

```
a977733a53ee0d5fb922925ffee7e62d9e7752af0f17f37b2fbc28210abf0e94  .eu/carelinkhp control 1, 96 B
370e3bba0d28c540b1c347b5492fa3e8b0d4c176d53aa4fe0f4b11e65ac8cb44  support control 1, 97 B
0f2c5f6257a6fc6af22e4b31309264df4c148e08016c196e1048bdc19a87e32d  .eu/carelinkhp rows 3/4/5/6/9 and 23/24/25/26/29, 5518 B
f637c8d0cd4ec6bc70944f7c9083ace6c205c5ecd22ce5da6ed533ece6d9a1bc  support rows 13/14/15/16/19, 5518 B
```

---

## 5. What the pairs mean, and what they do not

**PAIR A — `/app` vs `/app/`: slash-INSENSITIVE on all three hosts (OBSERVED,
A1).** Same status, `Content-Type`, 5518 bytes and digest; byte-compared equal.
AX's A1 reproduces four times over. **INFERRED, labelled:** "one handler" is
what the bytes support; byte identity cannot exclude two configurations
emitting identical bytes.

**PAIR B — `/hcp/configuration` vs `/hcp/configuration/`: both `404` on all
three hosts (OBSERVED, B1).** Both forms are excluded from the fallback, so bare-
ness is not the selector here — the same reading AX made on `.com`. The `405 +
Allow: POST, OPTIONS` anchor AX measured **one segment below** this root
([source: findings-log/2026-11-11-area-ax-trailing-slash/FINDINGS.md] §1a, §5)
was not re-bought here: this pass's 30 cells are complete as itemised, and no
`405` cell was added. That anchor is therefore **carried, not re-derived in
this run**. **INFERRED, labelled:** a `404` at this subtree root is
discriminating, as AX's §5 reading says, and not the subtree being gone.

**APEX — `/` vs `//`: slash-count-INSENSITIVE on all three hosts (OBSERVED,
X1).** `--path-as-is` sent the doubled slash to the wire; both forms returned
the same entry document. Consistent with AX's X1 and AN's normalised-path
reading; **INFERRED as to `merge_slashes`**, which no GET observes.

**PAIR H — `/hcp` vs `/hcp/`: the asymmetry reproduces on all three hosts
(OBSERVED, H1).** Bare `/hcp` returns the host's own `200` entry document;
slashed `/hcp/` returns a real `404`, 0 B, no `Content-Type`. This re-derives
area AN's four-host matrix cells 2/3, 6/7, 10/11 and 14/15 **in-run** for the
three hosts AN shared with this pass, and it is the in-run anchor the other
three pair readings rest on.

**The build distinction is OBSERVED, not inferred.** `carelink-support` serves
`f637c8d0…` at all five `200` cells while `.eu` and `carelinkhp` serve
`0f2c5f62…`; a reader who discriminates only on the `5518 B` length would merge
two different builds. The `X-System-ID: ProWeb` control likewise splits 96 B /
`a977733a…` (`.eu`, `carelinkhp`) from 97 B / `370e3bba…` (support).

---

## 6. Verdict

**OBSERVED, 30 of 30 cells of a 30 cap, 6 of 6 controls first, 0 failures, 0
retries, GET only, three hosts:**

- **AX's `/hcp`-specific trailing-slash result holds on all three remaining
  clinic hosts.** `/app` and `/app/` are identical, bare and slashed
  `/hcp/configuration` are both `404`, `/` and `//` are identical, and `/hcp`
  alone has disagreeing forms — on `.eu`, `carelink-support` and `carelinkhp`.
  The result is a **deployment-family property across four clinic hosts**, not
  one host's behaviour: this is a **negative** relative to the refutation the
  area was looking for, and it closes the area.
- **No second asymmetric prefix appeared** in the four prefixes measured on
  any of the three hosts. That is a bounded statement, not a census.
- **The digests reproduce AN's per-build split** (`0f2c5f62…` ×2 hosts,
  `f637c8d0…` on support), and the host's own entry document is what bare
  `/hcp` serves — so a client omitting the slash reads a `200` that says
  nothing about existence at every prefix measured, and at `/hcp` specifically
  reads a false positive.
- **Mechanism is not claimed.** Every causal reading above is INFERRED and
  says so in its sentence; AN §6 established that the pipeline behind a
  bare-prefix `200` is not observable by GET.

**Not a disclosure.** An SPA serving its own entry document at unmatched
paths, and an API subtree answering `404` at its root, are ordinary
configuration. This is a **documentation** fact about where a status code is
and is not an existence oracle.

## 7. Successor

Minted in `docs/11` as **BG**: the successor reserved by claim #255. Its exact
shape depends on this negative — since no second asymmetric prefix appeared,
the ask is whether the trailing-slash pair survives on a **deeper** `/hcp/<subtree>`
path, bounded to two pairs on two hosts with per-host controls. The blocker,
closes-when and INFERRED assumptions are written on the page.

## 8. Cites

- [source: findings-log/2026-11-11-area-ax-trailing-slash/FINDINGS.md] §0, §3a, §4, §5, §8 — the one-host result this pass extends and the B6/405 scoping it carries.
- [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md] §1, §2, §4, §6 — the four-host matrix, the per-build digests, the control values and the mechanism limit.

## Correction (2026-12-05) — two verifier findings on `4834a6d2ba20204f2445745aa4eaf11e5a006c1b`

A fresh-context `carelink-verifier` round reviewed the first PR head and
returned **CLEAN on all six claims** (0 vendor requests; it re-derived from the
ledger, the committed headers and the retained scratch bodies) but listed two
blockers about the pass's own artefacts. Both are fixed here, with the original
wording kept visible above so the corrections stay auditable.

1. **Machine-path leak in the console capture.** `probe-console.log:46` printed
   the absolute ledger path, a `scripts/scrub-patterns.txt` "machine-specific
   paths" hit. The gate did **not** catch it: its leak scan selects subjects by
   extension (`.md/.yml/.yaml/.sh/.hurl`), so a `.log` file is never read and its
   `ok machine-specific paths` line was a false green for this file. Fixed by
   redacting that line to a repo-relative path and changing `probe.sh` to print
   `${LEDGER#$WORKTREE/}`, so a re-capture cannot reintroduce it. **No request
   was repeated and no ledger row was changed.**
2. **An unanchored "0 grep hits at this head".** §1's fabricated-name sentence
   was false at the first PR head, because this pass's own files now contain
   the name; it was true at base `dafceb5`, where the check was run. Fixed by
   naming the base and stating why the head cannot satisfy the same sentence —
   the unanchored-count class `docs/09` warns goes false one commit later.
   `probe.sh`'s header carries the same anchoring.

The verifier's non-blocking caveat is kept rather than answered by manufacturing
an artefact: clock B's kernel mtimes are a point-in-time measurement outside the
committed tree, and §1a says so. Its seven-failure-mode audit was empty apart
from the two artefact findings above; no claim, digest, status or spacing figure
was contradicted.
