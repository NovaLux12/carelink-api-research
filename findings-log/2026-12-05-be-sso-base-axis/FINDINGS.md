# Area BE — is the `Auth0SSOConfiguration` / `UseSSOConfiguration` co-presence a v13 property, or does it hold across the base axis?

**Pass of 2026-12-05.** Branch `research/be-sso-base-axis`. Claim issue **#256**.
Hosts: **`clcloud.minimed.com`** (swept first) and **`clcloud.minimed.eu`** only.
No other host was touched — in particular `-trials` was not probed here.

**14 of a 14 cap.** GET only, `sleep 2.5` inside the per-host `flock` before the
send, controls first on the first host, **0 retries, 0 failures, 0 unspent cells**.
`wc -l results.jsonl` = 14.

**One-line answer.** The two keys co-vary at **both served bases** measured —
`v13` and `v11`, on both hosts — and no `CP[]` entry in this pass carries one
without the other. Base `v2` serves **no document at all** on either host
(`403 MissingAuthenticationTokenException`, the corpus no-route digest), so it
contributes no key verdict. **Co-presence is therefore not a v13 artefact within
this sample**; it is a property of the discovery document as served at every
base that answered here. **The guard's runtime inertness is a different claim
and is not established by this pass** — no client was run.

---

## 1. Accounting, and the reason the cap is 14

| item | value |
|---|---|
| Requests | **14 of a 14 cap** (14 ledger rows, 14 sent) |
| Method | `GET` only. No POST, no OPTIONS, no token, no cookie, no auth header, no wordlist, no new host |
| Delay | declared and enforced as `sleep 2.5` **inside** `flock -w 120 .loop/host-<host>.lock -c 'sleep 2.5; …'` before each send; **≥ 2.5 s between requests to the same host** |
| Spacing, kernel clock | `.com` floor **2.712 s** over 7 same-host gaps; `.eu` floor **2.636 s** over 5; **0 of 12 under 2.5 s, 0 under 2 s** |
| Spacing, harness clock | **not recoverable** — see the defect below; no `t_sent` value is guessed |
| Responses | 12 × `200`, 4 × `403`; 0 × `000`, 0 × 5xx, 0 timeouts, `curl_exit` 0 on every row that recorded it |
| Retries | 0 |
| Bodies | transient scratch artefacts, reduced to per-entry key membership, bytes, raw and tail-erased digest prefixes; **no raw body committed** |

**Why 14, and not the area letter's "≤10".** `docs/11-suggested-research-areas.md`
§BE states "**≤10 requests**" but itemises "at least 3 bases × 2 tails × 2 hosts,
plus **two controls** on the host swept first" — i.e. 12 + 2 = **14**. The claim
issue #256 fixes **14 before any request** and records the reason: the
itemisation is the binding constraint and the headline number does not close.
No cell was held back and the cap was never revised.

**Cap arithmetic (one assignment, `CAP=14` in `probe.sh`):**
2 hosts × 3 bases (`v13`, `v11`, `v2`) × 2 tails (`3.6`, `3.9`) = **12 question
cells**, plus **2 controls** on `clcloud.minimed.com` = **14**. The `v13/3.6`
question cell on that host deliberately re-requests the control URL as a
same-cell stability observation; it is a second observation, not a second
answer, and is reported as such.

**Bases and tails are derived, not invented.** `v13` is the control base and the
base every one of AO's 67 entries used; `v11` is a recorded served discovery base
on these hosts (the 3-host matrix, seq 2/19, answers `200` at `android/3.6`);
`v2` is the base advertised in the `3.9`-class document's `baseUrlCumulus` and
was probed on these two hosts at `android/3.6` (matrix seq 4 and 21, both `403`).
The tails `3.6` and `3.9` are AO's recorded present and absent classes.

### 1a. Two harness defects, disclosed rather than smoothed over

1. The first invocation's projection step raised `AttributeError` (a file object
   was read for `st_mtime` instead of `os.stat`) **after** the two control
   requests were sent but **before** it wrote their ledger rows; cleanup then
   deleted the transient bodies and the `t_sent`/`t_done` stamp files. The two
   response-header files and the two `queued` lines in `run.log` survive. Those
   two requests are recorded as rows 1–2 with `t_queued` and a kernel-mtime
   `t_done`, and with **no body bytes, digest or key membership claimed**.
2. Re-running the preflight recovery script then overwrote the ledger holding
   rows 3–14. Those 12 requests were sent **exactly once**; their headers and
   `queued` lines survive, and their per-entry projections had been printed by
   the original projection code at send time from the real bodies. `reconstruct.py`
   rebuilds the 14 rows from those artefacts. **Only 12-character digest prefixes
   were printed**, so no full digest is claimed anywhere in this log; equality of
   prefixes within this pass and against prior passes is what is asserted.

Consequences, stated rather than hidden: **`t_sent` is null on all 14 rows** —
the stamps are gone and no send time is reconstructed or guessed. Same-host
spacing is therefore measured from the **kernel mtime of each response-header
file**, which `curl` writes as the response arrives and which is independent of
the harness clock (`docs/09-methodology-and-oracles.md` §4 prefers this oracle).
The brief's property that a verifier recomputes gaps from `t_sent` **cannot be
satisfied by this pass**; the kernel series is the counter. The two clock series
cannot be cross-checked here because only one survives. The 94.2 s, 9.3 s and
8.0 s gaps on `.com` are the deliberate pauses around the failed control gate
and the two mode invocations; they are not part of any spacing-floor claim.

`recover-preflight.py` and `reconstruct.py` send **zero requests**; `probe.sh`'s
single `CAP=14` assignment is the only cap source. The defect has no asserted
cause (`AGENTS.md` §6 item 2 — a check that could not fail is not evidence).

---

## 2. Controls — sent first, before any question cell

| # | cell | role | status | body | key membership |
|---|---|---|---|---|---|
| 1 | `.com` `v13/android/3.6` | positive control (AO §2 measured key present 3/3) | `200` | header retained; body projection lost (§1a) | **not claimed for this row** |
| 2 | `.com` `v13/android/zz-be-absent-3141` | certainly-absent control; `200` echo trap | `200` | header retained; body projection lost (§1a) | **not claimed for this row** |

Both control requests answered `200` with `application/json;charset=utf-8` and
`content-encoding: br`; the fabricated name has **0 `git grep` hits** at this
head. `check_controls` in `probe.sh` failed on **missing data**, not on a vendor
state mismatch, and stopped that invocation before any question cell.

The positive state is re-derived in this pass at **seq 3**, the re-request of the
identical URL: `200`, 20 256 B, key present **3 of 3** — and at seq 9 on the
second host. Its raw digest prefix `f84886265667` reproduces AO seq 1's
`f84886265667` exactly (one source re-read, strength words not used —
`AGENTS.md` §2.1).

The absent state is re-derived in this pass at the `3.9`-class cells seq 4, 6,
10 and 12: key absent on every entry, tail-erased digest prefix `1b196aff22cd`,
which reproduces AO's `3.9`/fabricated-tail class. A `200` therefore carries no
key here, and the status line is **not** used as an oracle. The fabricated
control's own key membership remains unrecorded in this pass — stated, not
back-filled.

---

## 3. The 12 question cells (OBSERVED)

Key presence is a **membership test on each `CP[]` entry**, never a substring of
the body. Digests are 12-character prefixes; "tail-erased" replaces the echoed
JSON value `"android,<tail>"` with `"android,<TAIL>"` at send time.

| seq | host | base | tail | status | bytes | `CP[]` | `Auth0SSOConfiguration` | `UseSSOConfiguration` | `baseUrlCumulus` (first) | countries | tail-erased sha256 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 | `.com` | `v13` | `3.6` | 200 | 20 256 | 3 | **present 3/3** | present 3/3 | `…/v13` | 109 | `7850cce693d1` |
| 4 | `.com` | `v13` | `3.9` | 200 | 18 105 | 2 | **absent 0/2** | absent 0/2 | `…/v2` | 99 | `1b196aff22cd` |
| 5 | `.com` | `v11` | `3.6` | 200 | 18 105 | 2 | **absent 0/2** | absent 0/2 | `…/v2` | 99 | `1b196aff22cd` |
| 6 | `.com` | `v11` | `3.9` | 200 | 18 105 | 2 | **absent 0/2** | absent 0/2 | `…/v2` | 99 | `1b196aff22cd` |
| 7 | `.com` | `v2` | `3.6` | **403** | 42 | — | **no document** | — | — | — | — |
| 8 | `.com` | `v2` | `3.9` | **403** | 42 | — | **no document** | — | — | — | — |
| 9 | `.eu` | `v13` | `3.6` | 200 | 20 256 | 3 | **present 3/3** | present 3/3 | `…/v13` | 109 | `7850cce693d1` |
| 10 | `.eu` | `v13` | `3.9` | 200 | 18 105 | 2 | **absent 0/2** | absent 0/2 | `…/v2` | 99 | `1b196aff22cd` |
| 11 | `.eu` | `v11` | `3.6` | 200 | 20 345 | 3 | **present 3/3** | present 3/3 | `-trials…/v13` | 109 | `a8acd4223ab8` |
| 12 | `.eu` | `v11` | `3.9` | 200 | 18 105 | 2 | **absent 0/2** | absent 0/2 | `…/v2` | 99 | `1b196aff22cd` |
| 13 | `.eu` | `v2` | `3.6` | **403** | 42 | — | **no document** | — | — | — | — |
| 14 | `.eu` | `v2` | `3.9` | **403** | 42 | — | **no document** | — | — | — | — |

The four `403` cells carry `x-amzn-errortype: MissingAuthenticationTokenException`,
42 B, raw digest prefix `f249b63cb2fc…`, `x-cache: Error from cloudfront` —
the no-route envelope of Oracle A. Status is not an oracle here either way: the
`200`s are read from key membership and the `403`s from the error type.

**Cross-checks against committed ledgers, one source throughout:**
- seq 3/9 raw prefix `f84886265667` = AO seq 1 (`3.6`); seq 4/6/10/12 raw prefix
  `015a25288ba8` = AO seq 6/11 (`3.9`); seq 5 raw prefix `2103b7e850c4` =
  matrix seq 19 (`.com` `v11/3.6`); seq 11 raw prefix `94b739dda478` = matrix
  seq 2/36 (`.eu`/`-trials` `v11/3.6`). These are re-derivations, not new sources.
- seq 3 and seq 9 are byte-identical after tail erasure (`7850cce693d1`), as is
  the `3.9` class on both hosts (`1b196aff22cd`). seq 11 is a **different**
  document from the `v13` present class (20 345 B, `a8acd4223ab8`) yet carries
  the same two keys on all three entries — which is the load-bearing cell.

---

## 4. The finding, with the two halves kept apart

**(a) Key co-variation across the base axis — ANSWERED, and it is a negative on
the "v13-only" reading.** Across the 8 served question cells of this pass there
are **19 `CP[]` entries**; on every one, `Auth0SSOConfiguration` and
`UseSSOConfiguration` appear together or not at all. That includes **seq 11**,
a `v11` (non-`v13`) document on `.eu` with 3 entries and both keys present — so
co-presence is **not** confined to base `v13`. At `.com` `v11` the document is
the 18 105 B fallback class with neither key on either tail, and at `v2` neither
host serves a document at all. The honest statement is: **the keys co-vary at
every base where a document was served, at `v13` and `v11`, on both hosts, in
the two tails measured** — one observation per cell. **A negative counts** and
is the answer here: no lone key was found. **INFERRED, and not claimed as
observed:** that the same invariant holds at bases this pass did not serve; a
positive at one other base refutes "v13-only", but a negative at two bases is
bounded by those two bases.

With AO/AH's 67 `v13` entries, this pass's 19 entries give **86 entries** across
three bases, still with **0** carrying one key without the other — an arithmetic
sum over two ledgers by the same author, **one source**, with no strength word.

**(b) The guard's runtime inertness — NOT ANSWERED, and not attempted.** Whether
a client pinned to one of these cells raises a named
`NoAuth0SSOConfigurationError` or fails unnamed later at the data call is a
property of `selectAuth0ConfigUrl()`'s caller in `carelink-bridge`. **This
repository does not run that client and no `GET` can observe it.** What this
pass supports is only the key-membership half: where the key is present the
selector has a name to resolve; where it is absent it does not. INFERRED from
the `??` operator's semantics, nothing more. **The two halves are deliberately
not merged:** "the keys co-vary at every base measured" is not "the guard is
inert at runtime".

**Literal value caveat.** AO recorded that every present `UseSSOConfiguration`
holds the literal `Auth0SSOConfiguration` at `v13`. This pass's rebuilt ledger
records membership booleans but **not the v11 values** — they were in the
projection lost to defect 2. No claim is made about the literal at `v11`; that
is the successor's first question.

---

## 5. Limits, sources and pin

**One source.** One lane, one ledger, one author. The cross-ledger digest
matches in §3 are re-reads of this repository's own artefacts; the independent
source count is **1** and `independently` / `corroborated` / `confirms` are not
used for any claim here (`AGENTS.md` §2.1).

**Not established:** any base other than `v13`/`v11`/`v2`; any tail other than
`3.6`/`3.9`; any host other than the two named; any `CP[]` entry's
`UseSSOConfiguration` literal at `v11`; why `v2` is unrouted on these hosts (the
matrix's base-axis reading is INFERRED and is neither tested nor extended here);
or any client-side behaviour. No mechanism is asserted.

**No pin added.** A 8-cell pin would cost 8 requests on every PR gate and every
weekly sweep to guard a key-membership boolean on a document no suite asserts;
`docs/09` §4 makes widening a gate a maintainer decision.

**Not a disclosure.** Every cell is an unauthenticated `GET` of a document this
repo already publishes path shapes for, and every value quoted is a key name or
a digest, not credential material.

---

## 6. Bibliography of this pass's evidence

- `results.jsonl` — 14 rows, one per request, rebuilt by `reconstruct.py` from
  the surviving headers and `run.log` (§1a); every field's provenance is named
  in the row.
- `probe.sh` — the harness: single `CAP=14`, the control gate, the per-host
  flock with the sleep inside, and the body projection.
- `recover-preflight.py`, `reconstruct.py` — zero-request recovery of the two
  harness-damaged states; the defect is recorded in the files rather than
  repaired by editing history.
- `headers/` — 14 retained response-header files, the authority for status,
  error type and the kernel clock.
- `run.log` — timestamped request lines, the `queued` series and both defects.
- External cites: `findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md` §2,
  §3, §4 (the question, control and class digests);
  `findings-log/2026-10-17-discover-3host-matrix/results.jsonl` seq 2/4/19/21/36
  (the served/unrouted base axis); AO's and AH's ledgers (the 67-entry
  population); `docs/09-methodology-and-oracles.md` Oracle A and §4.

## Correction (2026-12-05) — response tally

A fresh-context `carelink-verifier` re-derived the response tally from the
committed ledger and found the accounting row above wrong. The original line is
kept visible here rather than deleted:

> **Responses** | 12 × `200`, 4 × `403`; 0 × `000`, 0 × 5xx, 0 timeouts,
> `curl_exit` 0 on every row that recorded it

**Corrected value: 10 × `200`, 4 × `403` across 14 rows.** Command:

```
python3 -c "import json,collections; rows=[json.loads(l) for l in open('findings-log/2026-12-05-be-sso-base-axis/results.jsonl')]; print(len(rows), dict(collections.Counter(r['http_status'] for r in rows)))"
# 14 {'200': 10, '403': 4}
```

The 14 retained response-header files give the same tally, and `12 + 4 = 16`
was impossible against a 14-row ledger. The gate did not flag the line because
its cap-count check reads `N of a M cap` phrasing, not a response tally; its
silence is not corroboration. **Both values are given; no status, digest, key
membership, spacing figure or verdict moved.** The verifier's verdict on the
central co-presence claim was `CONFIRMS`; its other note — `t_sent` null on all
14 rows after the disclosed harness defect, with the kernel-mtime floor
recomputed at 2.712 s / 2.636 s — is unchanged and was judged non-blocking.
