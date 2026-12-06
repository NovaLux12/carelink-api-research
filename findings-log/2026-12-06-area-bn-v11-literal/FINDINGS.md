# Area BN — does the literal `UseSSOConfiguration` value stay `Auth0SSOConfiguration` at base `v11`, and does the `v11` document differ from the `v13` one on any other axis?

**Pass of 2026-12-06.** Branch `research/bn-v11-literal` (base `47b0554`). Claim issue **#273**.
Host: **`clcloud.minimed.eu`** only — no other host was touched, in particular no `-trials` host
was probed. Every cell is an unauthenticated `GET` of a path shape this repo already publishes.

**3 of a 3 cap.** GET only, `sleep 2.5` inside `flock -w 120 .loop/host-clcloud.minimed.eu.lock`
before each send, controls first, **0 retries, 0 failures, 0 unspent cells**.
`wc -l results.jsonl` = 3.

**One-line answer.** **Closed on the negative, with one positive detail:** at base `v11`,
on this host, all **3** `CP[]` entries carry `UseSSOConfiguration: "Auth0SSOConfiguration"` —
the literal does **not** change with the base. The `v11` document is nevertheless a **different
document** from the `v13` control: 20 345 B against 20 256 B, raw digest prefix `94b739dda478`
against `f84886265667`, tail-erased `a8acd4223ab8` against `7850cce693d1`, and its entries
advertise one `-trials…/v13` base on all three regions where the `v13` control advertises three
region-specific bases. Country count is **109 on both** — the 99 recorded for `.com` `v11` is
not reproduced here and is not claimed as a base effect. (OBSERVED, results.jsonl:1
and results.jsonl:3; the `.com` comparison is a re-read of
[findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md](../2026-12-05-be-sso-base-axis/FINDINGS.md) §3,
one source.) **The guard's runtime inertness is a different claim and is not established** — no
client was run.

---

## 1. Accounting

| item | value |
|---|---|
| Requests | **3 of a 3 cap** (3 ledger rows, 3 sent), results.jsonl |
| Method | `GET` only. No POST, no OPTIONS, no token, no cookie, no auth header, no wordlist, no new host |
| Delay | declared `DELAY=2.5` at probe.sh:61 and enforced as `sleep 2.5` **inside** `flock -w 120 … -c 'sleep 2.5; …'` before each send at probe.sh:112 — ≥ 2.5 s between requests to the host |
| Cap source | one assignment, `CAP=3` at probe.sh:62; `cap_guard` at probe.sh:75 stops the run at 3; 2 controls + 1 subject |
| Spacing, harness clock | `t_queued` gaps **2.695 s / 2.739 s**, **0 of 2 under 2.5 s** |
| Spacing, kernel clocks | header-mtime gaps **2.703 s / 2.779 s**; body-mtime gaps **2.714 s / 2.777 s**; **0 of 2 under 2.5 s on either** |
| Spacing, send clock | `t_sent` is **null on all 3 rows** — unrecoverable after the defect in §6; **not reconstructed or guessed** |
| Responses | 3 × `200`, 0 × `403`, 0 × `000`, 0 × 5xx, 0 timeouts; `curl_exit` 0 on every row |
| Retries | 0 |
| Bodies | transient scratch artefacts outside the repo, reduced at send time to per-entry key membership, per-entry `UseSSOConfiguration` **values**, bytes and raw + tail-erased digests; **no raw body committed** |

The single `CAP=3` assignment is the only cap source. `correct.py`, the repair script described
in §6, sends **zero requests**; `probe.sh` is the only script that touched the network.

---

## 2. Controls — both sent first, before the subject cell

| # | cell | role | status | bytes | `CP[]` | key membership | `UseSSOConfiguration` values |
|---|---|---|---|---|---|---|---|
| 1 | `v13/android/3.6` | positive, recorded key + literal | `200` | 20 256 | 3 | `Auth0SSOConfiguration` **present 3/3**, `UseSSOConfiguration` **present 3/3** | `"Auth0SSOConfiguration"` on **3/3** |
| 2 | `v13/android/zz-bn3-absent-3141` | certainly-absent, 200 echo trap | `200` | 18 120 | 2 | both keys **absent 0/2** | `null` on both entries (key absent) |

[source: results.jsonl:1](../results.jsonl), results.jsonl:2.
The fabricated tail has **0 `git grep` hits** at this head; its name is not derived from any
observation, and AA/AO/BE established that this class still answers `200`, so it is a
**key-membership control, not a refusal control**. `check_controls` at
probe.sh:201 asserted both states from the committed projection and gated the
subject cell: the run log records the gate passing at 00:20:19.655 before seq 3 was queued
(run.log).

**Why the controls are load-bearing here.** Both answered `200`. Row 2 is a `200` that carries
**no key**; row 1 is a `200` that carries the recorded key and literal. The subject's verdict is
therefore read from **per-entry key membership and the literal value**, never from the status
line. On `clcloud.*` the `403` line is uniform and useless and Oracle A's `x-amzn-errortype` is
the signal for no-route cells ([docs/09 §2](../../docs/09-methodology-and-oracles.md)); none of
these three cells emitted an errortype, so status carries no verdict in either direction.

---

## 3. The subject cell (OBSERVED)

`GET https://clcloud.minimed.eu/connect/carepartner/v11/discover/android/3.6`
— results.jsonl:3.

| field | value |
|---|---|
| status / body | `200`, **20 345 B**, `application/json;charset=utf-8`, `content-encoding: br`, `x-amzn-errortype: (none)` |
| digests | raw sha256 `94b739dda4784c7b49564cc059b6760b24d60822e87d34a0d3dfa676a6420615`; tail-erased (`android,3.6` → `android,<TAIL>`) `a8acd4223ab8c786907e6c9773017a3bd04bc574935a59acc005ab5cf3bcac7d` |
| `CP[]` | 3 entries, regions `US`, `EU`, `CLINICAL` |
| key membership | `Auth0SSOConfiguration` **3/3**, `UseSSOConfiguration` **3/3** (a `has()` test on each entry, never a body substring) |
| **`UseSSOConfiguration` literal** | **`"Auth0SSOConfiguration"` on all 3 entries** — the load-bearing value |
| advertised base | `baseUrlCumulus` = `https://clcloud-trials.minimed.com/connect/carepartner/v13` on **all three** entries |
| country count | `supportedCountries` = **109** |
| top-level keys | `CP`, `certificates`, `config`, `supportedCountries` |

The one-line projection carries no `certificates[]` contents and no `Auth0SSOConfiguration`
literal value (only its string type), so nothing is claimed about either.

### Cross-checks against committed digests — one source throughout

- Control 1 raw prefix `f84886265667` and tail-erased `7850cce693d1` reproduce AO seq 1 and
  BE seq 9/3 on `.eu`; they are the same document re-read, **not** an independent source.
- Subject raw prefix `94b739dda478` and tail-erased `a8acd4223ab8` reproduce BE seq 11 and the
  3-host matrix's `.eu`/`-trials` `v11` document; byte count 20 345 is identical. One source.
- Control 2's tail-erased prefix `1b196aff22cd` reproduces BE's `3.9`/fabricated-tail class,
  while its byte count is 18 120 against BE's 18 105 — exactly **15 bytes**, the length
  difference between `zz-bn3-absent-3141` (18) and `3.9` (3). After tail erasure the two bodies
  are the same document; the raw prefixes differ (`9d8bcd6f3547` here) because the echo differs.
  The class is one source re-read; no strength word is used for the agreement.

---

## 4. The finding, with its two halves kept apart

**(a) The literal — ANSWERED, and it is a negative on "the literal changes with the base".**
Every present `UseSSOConfiguration` in the one `v11` document bought by this pass holds the
literal `Auth0SSOConfiguration` (OBSERVED, results.jsonl:3), matching the
`v13` control bought in the same run (results.jsonl:1) and AO's recorded
`v13` value. **A negative counts** and is the answer: no different literal was found at `v11`.
Bounded to one host, one tail, one observation; **INFERRED and not claimed as observed** that
the same holds at other tails, hosts or times.

**(b) The "any other axis" half — ANSWERED for the axes projected, with one negative kept.**
The `v11` document is byte-distinct from the `v13` one on every digest measured, 89 bytes
larger, and its advertised base collapses from three region-specific values at `v13`
(`.com`/`.eu`/`-trials`) to one `-trials…/v13` value on all three `v11` entries (OBSERVED for
both cells, results.jsonl:1, results.jsonl:3).
Region set, top-level key set and country count (**109**) are **the same** on both — those are
negatives, stated rather than omitted. The 99-country `v11` document BE saw was on `.com` with
advertised base `…/v2` and no keys; this pass did not re-request it, so the 109/99 split is
**recorded as a host difference from a re-read of BE's ledger**, not closed as a base effect.

**Not established:** any client behaviour — whether the bridge resolves `Auth0SSOConfiguration`
at `v11`, or whether the advertised `-trials` base changes a later lookup. That needs a
`carelink-bridge` run and no `GET` observes it. Key membership and the literal are necessary,
not sufficient.

**No `downstream-bridge` label.** The literal the bridge would read did not move; no pinned
constant changed.

---

## 5. Limits, sources and pin

**One source.** One lane, one ledger, one author. Every cross-ledger digest match in §3 is a
re-read of this repository's own artefacts; the independent-source count is **1**, and
`independently`, `corroborated`, `confirms` and `double-sourced` are not used for any claim here
(`AGENTS.md` §2.1). Coherence wording (`reproduces`, `matches`) is used for the digests.

**Not established:** any base other than `v13`/`v11`; any tail other than `3.6` and the
fabricated one; any host other than `clcloud.minimed.eu`; the literal's value at `v11` on a
second host or at a second tail; the `Auth0SSOConfiguration` literal's value at `v11` (not
projected); `certificates[]` contents; any mechanism behind the advertised-base difference;
temporal stability beyond the exact digest match against the 2026-12-05 pass (one source).

**No pin added.** A 3-cell pin would cost 3 requests on every PR gate and every weekly sweep to
guard a literal on a document no suite asserts; `docs/09` §4 makes widening a gate a maintainer
decision. No regression-suite value changed by this pass.

**Not a disclosure.** Every cell is an unauthenticated `GET` of a document this repo already
publishes path shapes for, and every quoted value is a key name, a public base URL, a count or
a digest — not credential material. The retained response headers are the public response
headers of those same unauthenticated `GET`s.

**Successor: BV.** The literal did not change, so the honest successor from what this pass now
knows is the host/base split it could not close: whether the 109/99 country-count difference
tracks the host or the base. Derived from this session's 109 at `.eu` `v11` against BE's 99 at
`.com` `v11`; bounded at **0 requests** (offline re-read of committed ledgers); blocker is the
need for a reader that resolves each recorded cell's host from its own harness rather than its
filename, not "more research". Marked INFERRED in `docs/11`.

---

## 6. Correction (2026-12-06) — harness timestamp fields and the zero-request repair

**Defect, stated rather than smoothed over.** The send-time projection wrote the **paths** of
the two scratch stamp files into `t_sent` and `t_done` instead of reading the files' contents.
`probe.sh` then deleted those scratch files at cleanup, so the harness-clock send and finish
instants are **unrecoverable and are not guessed**. The path strings were also machine paths,
which `AGENTS.md` §7 forbids in the diff. The original projection statement is kept visible in
`probe.sh`'s git history and is described here; the committed `results.jsonl` carries the
repaired fields, and the repaired values are labelled with their basis in every row.

**Repair, 0 requests.** `correct.py` (committed alongside this log) read the three as-run rows,
removed the two path strings, and set, per row:

- `t_sent` = `null`, `t_sent_basis` = *harness send stamp never read: projection stored the
  scratch path; scratch deleted at cleanup; unrecoverable and not guessed*;
- `t_done` = the kernel mtime of the transient body file, `t_done_basis` = *kernel mtime of the
  transient body file (curl write completion); harness finish stamp unrecoverable* — the same
  oracle area BE used for its own null-`t_sent` rows;
- `t_header_mtime` = the kernel mtime of the retained response-header file, with its basis.

**The three timestamps carried by every row are therefore:** `t_queued` (harness clock, stamped
before the lock), `t_header_mtime` (kernel, response arrival) and `t_done` (kernel, response
completion). `correct.py` asserts no machine path survives in any row and printed
`repaired 3 rows; 0 requests sent`. `probe.sh` was corrected **after** the run so a future
invocation reads the stamp contents and records the header mtime; the committed ledger reflects
the as-run projection plus this repair, not a re-run. **No status, digest, byte count, key
membership, key literal, verdict or spacing figure moved** — those fields were written by the
original projection from the real bodies at send time and were not touched.

**Spacing recomputed after the repair**, per consecutive pair in request order (2 gaps, one
host): `t_queued` **2.695 / 2.739 s**, `t_header_mtime` **2.703 / 2.779 s**, `t_done`
**2.714 / 2.777 s** — **0 of 2 under 2.5 s on any of the three clocks**. A same-host
send-to-send gap cannot be measured here because `t_sent` is null; the `sleep 2.5` is inside
the lock by construction (probe.sh:112), and three independent clocks clear the
declared delay.

---

## 7. Bibliography of this pass's evidence

- `results.jsonl` — 3 rows, one per request; every field's provenance is named in the row.
- `probe.sh` — the harness: one `CAP=3`, both control gates, the per-host flock with the sleep
  inside, and the body projection (corrected after the run — §6).
- `correct.py` — zero-request repair of the two malformed timestamp fields, with guards.
- `run.log` — timestamped request lines, the `queued` series, the control-gate result and both
  run completions.
- `headers/` — 3 retained response-header files, the authority for status, errortype and the
  kernel clock.
- External cites:
  [findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md](../2026-11-11-area-ao-adr-pin-guard/FINDINGS.md)
  §2, §4 (the `v13` literal and the positive control);
  [findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md](../2026-12-05-be-sso-base-axis/FINDINGS.md)
  §1a, §3, §4 (the lost `v11` projection, the class digests and the `.com` 99-country cell);
  `docs/09-methodology-and-oracles.md` §2 (Oracle A) and §4 (the kernel-mtime clock).

## Correction (2026-12-06) — the defective projection was never committed

The fresh-context verifier confirmed the central literal claim, but found that
one sentence in §6 was false:

> The original projection statement is kept visible in `probe.sh`'s git history
> and is described here.

The defect itself is disclosed honestly in §6 and repaired in `correct.py`;
only the provenance clause was wrong. Verified:
`git log --all --oneline -- findings-log/2026-12-06-area-bn-v11-literal/probe.sh`
returns exactly one commit (`95250aa`), `git cat-file -e
47b0554:findings-log/2026-12-06-area-bn-v11-literal/probe.sh` exits 128, and the
reflog holds no earlier version. **The original projection statement was never
committed; it is described here only, and there is no git history preserving
it.** Corrected value: the defect is described from the as-run artefact and its
repair guards, not from a non-existent earlier commit. No measurement, digest,
spacing figure or verdict changed; no request was sent.

