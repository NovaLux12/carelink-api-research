# Area BF — the `400` field order is NOT a deployment property: both orders occur on one host inside one run

**Claim:** [NovaLux12/carelink-api-research#272](https://github.com/NovaLux12/carelink-api-research/issues/272) ·
**Date:** 2026-12-06 · **Area:** BF · **Branch:** `research/bf-field-order` ·
**Hosts:** `carelink.medtronic.com`, `carelink.medtronic.eu` (the two the claim named).
`carelink-support.medtronic.com`, `carelinkhp.minimed.eu` and `clcloud.*` were not touched.

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor document served without a login · **INFERRED** = reasoned, not seen.

---

## The answer in one paragraph

**The split is per-response, not deployment-stable.** Four re-issues of `GET /hcp/patients/care-partner/search` with `X-System-ID: ProWeb` produced **both** orders, and neither host kept BA's host-to-order pairing. `.com` (seq 3) answered digest `0a6863f954e81eca…` — BA's **`.eu`** order, `searchCarePartners.arg0` then `.arg2` — while `.eu` re-issue 1 (seq 4) answered the same `0a6863f954e81eca…` and `.eu` re-issues 2 and 3 (seq 5, 6) answered `c9481609f74aa447…` — BA's **`.com`** order, `.arg2` then `.arg0` (OBSERVED in [source: findings-log/2026-12-06-area-bf-field-order/results.jsonl] lines 3–6 and the committed bodies at [source: findings-log/2026-12-06-area-bf-field-order/headers/com-cps-with.b] lines 3/7, [source: findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-1.b] lines 3/7, [source: findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-2.b] lines 3/7, [source: findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-3.b] lines 3/7). All four are `400`, 237 B, `application/json`; **only the order of the two entries moves**, exactly as in BA. So a client that pins the raw body digest, or reads the first `validationErrors` entry, sees a value that changes **between consecutive requests to the same host**, not merely between deployments. **INFERRED, and labelled:** that this is non-deterministic serialisation of a two-entry validation list; a deployment flip faster than the 2.731 s between the two `.eu` cells is not excluded by four cells, no cause is asserted, and no response header was found that separates the two classes in the six committed subject headers (BA's two plus this pass's four).

---

## 0-request re-read first — the counting rule and the field names

Before any request, BA's two committed bodies were re-read and hashed at **0 requests**:

| committed body | `sha256` | line 3 | line 7 |
|---|---|---|---|
| `headers/eu-cps-with.b` | `0a6863f954e81eca…` | `"field" : "searchCarePartners.arg0"` | `"field" : "searchCarePartners.arg2"` |
| `headers/com-cps-with.b` | `c9481609f74aa447…` | `"field" : "searchCarePartners.arg2"` | `"field" : "searchCarePartners.arg0"` |

[source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.b] lines 3, 7; [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.b] lines 3, 7. The counting rule fixed by this re-read: **two `validationErrors` entries, both `must not be null`, both `params: null` — the two field names are `searchCarePartners.arg0` and `searchCarePartners.arg2`, each carrying the full `searchCarePartners.` prefix.** "Two field names, four full names across two bodies" is not "four distinct fields"; the `docs/11` BF text's shorthand "`arg2` and `arg0`" names the parameter positions, not the wire literals. `verify.py` re-asserts both digests and both line-3/line-7 orders from those files at zero requests.

---

## 1. Request accounting — 6 of a 6 cap

| | n |
|---|---:|
| **Cap, declared in claim #272 before the first request** | **6** |
| Requests sent | **6** |
| Rows in `results.jsonl` | **6** |
| Methods | **6 `GET`** — no `OPTIONS`, no `POST` |
| `curl_exit` ≠ 0 | **0** |
| Hosts contacted | **2** — 3 cells each |
| `X-System-ID: ProWeb` sent | **5** (both controls: 1; subjects: 4) |

The cap is itemised in `probe.sh` before request 1: two live controls and one subject cell on `.com`, then three subject re-issues on `.eu` = **6 issued of a 6 cap**. No revision. `verify.py` re-derives every figure above from the ledger at zero requests ([source: findings-log/2026-12-06-area-bf-field-order/verify.txt]).

**Method:** `GET` only. No `POST`, no token, no cookie, no `Authorization`, no wordlist, no new host, **no patient id — not even a fabricated one**. The only request header ever sent is `X-System-ID: ProWeb`, a **PUBLISHED, non-secret** value used by areas AB/AG/AK/AQ/AS/BA; it is printed in full, never redacted. Every request carries `--compressed` and `--max-time 120`.

**Controls and the claim's own arithmetic.** The claim issue says "controls first **per host**", but its plan prices at eight cells (three `.eu` re-issues + one `.com` cell + two controls on each host) against a stated cap of six. The lane brief resolves the arithmetic: the **two live controls are on `.com` and precede every subject cell**; the `.eu` controls are BA's committed control cells re-read at **0 requests** — [source: findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl] line 9 (`pow.crm.settings` + ProWeb → `200`, 96 B, `a977733a53ee…`) and line 10 (`/hcp/patients/zz-ba-absent-3141`, no header → `404`, 0 B, no `Content-Type`). That trade is disclosed here rather than hidden: **no live control was sent to `.eu` in this pass**, and no cap revision was taken to buy one. The fabricated name `zz-bf3-absent-3141` had **0** `git grep` hits at `origin/main` before the sweep.

**Locks and delay:** `DELAY=2.6` s, `sleep` **inside** the per-host `flock -w 120` on the shared pool lock file for that host; sibling lanes cannot interleave on one host. Every row in the ledger carries `t_queued`, `t_sent` and `t_done` at millisecond resolution. No request was issued outside this harness.

---

## 2. Controls first, then subjects — every row's three timestamps

| seq | host | tag | `t_queued` (UTC) | `t_sent` (UTC) | `t_done` (UTC) |
|---:|---|---|---|---|---|
| 1 | `.com` | `com-c1-pow` | 2026-12-06T00:20:00.703Z | 2026-12-06T00:20:03.312Z | 2026-12-06T00:20:03.633Z |
| 2 | `.com` | `com-c2-absent` | 2026-12-06T00:20:03.664Z | 2026-12-06T00:20:06.273Z | 2026-12-06T00:20:06.432Z |
| 3 | `.com` | `com-cps-with` | 2026-12-06T00:20:06.595Z | 2026-12-06T00:20:09.204Z | 2026-12-06T00:20:09.486Z |
| 4 | `.eu` | `eu-cps-with-1` | 2026-12-06T00:20:09.520Z | 2026-12-06T00:20:12.129Z | 2026-12-06T00:20:12.220Z |
| 5 | `.eu` | `eu-cps-with-2` | 2026-12-06T00:20:12.252Z | 2026-12-06T00:20:14.860Z | 2026-12-06T00:20:14.968Z |
| 6 | `.eu` | `eu-cps-with-3` | 2026-12-06T00:20:15.932Z | 2026-12-06T00:20:17.609Z | 2026-12-06T00:20:17.702Z |

All six rows are [source: findings-log/2026-12-06-area-bf-field-order/results.jsonl] lines 1–6.

| seq | control / question | OBSERVED | what it proves |
|---:|---|---|---|
| 1 | `pow.crm.settings` + ProWeb on `.com` | `200`, 97 B, `370e3bba0d28…` | the published header is accepted here (reproduces BA seq 1) |
| 2 | `zz-bf3-absent-3141`, no header, on `.com` | `404`, 0 B, no `Content-Type` | a named child of this subtree can be absent |
| 3 | `care-partner/search` + ProWeb on `.com` | `400`, 237 B, `0a6863f954e81eca…` | `.com` now carries BA's **`.eu`** order |
| 4 | `.eu` re-issue 1 | `400`, 237 B, `0a6863f954e81eca…` | `.eu` reproduces its **own** BA order once |
| 5 | `.eu` re-issue 2 | `400`, 237 B, `c9481609f74aa447…` | the **`.com`** order appears on `.eu`, 2.731 s after seq 4 |
| 6 | `.eu` re-issue 3 | `400`, 237 B, `c9481609f74aa447…` | the new order persists for at least one more cell |

The two `.com` controls passed their oracle gate (`200` with ProWeb, real `404` with 0 B and no `Content-Type`) **before** seq 3 was sent; `probe.sh` aborts the host before its subject cell on a mismatch. No mismatch occurred.

---

## 3. What moved, and what did not

Both orders are the same envelope: `400`, 237 B, `application/json`, two `validationErrors` entries, each `"message": "must not be null"` and `"params": null`. The **only** difference is which of `searchCarePartners.arg0` / `searchCarePartners.arg2` appears at line 3 versus line 7. That is the same shape BA recorded; what changed is the **host-to-order mapping**, which does not survive into this run.

**Header check, done at 0 requests.** The six committed subject response heads (BA's two plus this pass's four) differ by `date`, `via` and `x-amz-cf-id` only; `x-amz-cf-pop: LHR3-P4`, status, `content-type`, `content-length`, `server`, `cache-control` and the CSP are identical across the two order classes ([source: findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-1.h], [source: findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-2.h], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.b], [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.b]). **No separating header is established**; `via`/`x-amz-cf-id` change on every request and carry no observed association with the order. This is the bounded successor **BU**.

---

## 4. Delay accounting — two clocks, no rule breach

`DELAY=2.6` s, `sleep` inside the per-host lock. `verify.py` re-derives both clocks from `results.jsonl` at zero requests.

| host | `t_sent` gaps (s) | floor | sub-2.5 s | negative durations | kernel-body-mtime gaps (s) | floor | sub-2.5 s |
|---|---|---:|---|---|---|---:|---|
| `.com` | 2.961, 2.931 | **2.931** | 0 | 0 | 2.799, 3.054 | **2.799** | 0 |
| `.eu` | 2.731, 2.749 | **2.731** | 0 | 0 | 2.748, 2.733 | **2.733** | 0 |

Gap count checked against the ledger rather than carried: 3 rows per host → `sum(rows_per_host − 1) = 2` per host, 4 total. The cross-host pair seq 3→4 (2.925 s) is reported separately and is not part of either floor. Both clocks are clean: **0 sub-2.5 s gaps and 0 impossible negative durations on either series** — this pass is not in the corrupt-`t0` class (`docs/09` §4), and no cause for anything is asserted.

---

## 5. What this does not establish

- **Not a 24-hour stability result.** BA's `.eu` subject was sent at `2026-12-05T22:27:25.687Z`; this pass's first `.eu` re-issue at `2026-12-06T00:20:12.129Z` — **1 h 52 m 46 s**, not the ≥24 h the `docs/11` BF area text asked for. The claim issue (#272) and the lane brief fixed a six-request cap without that interval; the shorter interval is what was measured and is stated rather than smoothed over. A slower deployment cadence is not excluded.
- **Not a mechanism.** Non-deterministic serialisation is **INFERRED**; no handler, configuration or code was read, and a flip between two deployed instances inside 2.731 s cannot be excluded with four cells. No cause is asserted.
- **No live `.eu` control in this pass** — BA's committed control cells were re-read at 0 requests instead, under the six-request allocation (§1). No cap revision was taken.
- **Not the support host, not `carelinkhp`, not `clcloud.*`.** Only the two claim hosts were addressed. No `POST`, no token, no cookie, no patient id.
- **Not a disclosure.** Every cell is an unauthenticated `GET` on a public host, and every quoted byte is an error envelope or a published config value served to any anonymous caller who sends the one published header.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| Both orders occur on `.eu` in one run; `.com` carries BA's `.eu` order | OBSERVED | `findings-log/2026-12-06-area-bf-field-order/results.jsonl:3-6`; `headers/{com-cps-with,eu-cps-with-1,eu-cps-with-2,eu-cps-with-3}.b:3,7` |
| The two full field names and the two-entry counting rule | OBSERVED (0-request re-read) | `findings-log/2026-12-05-area-ba-patients-host-portability/headers/{eu,com}-cps-with.b:3,7`; `verify.py` |
| Controls: header accepted, absent child a real `404` | OBSERVED | `results.jsonl:1-2`; `headers/com-c1-pow.b`, `headers/com-c2-absent.b` |
| No header separates the two order classes in six committed heads | OBSERVED (negative, n = 6) | `findings-log/2026-12-06-area-bf-field-order/headers/eu-cps-with-{1,2}.h`; BA `headers/{eu,com}-cps-with.b` + their `.h` |
| Non-deterministic serialisation is the mechanism | INFERRED | digests and field orders above; no handler read |
| Spacing floors, two clocks, 0 sub-floor gaps | OBSERVED | `results.jsonl` (`t_sent`, `t_done`, `body_mtime_ns`); `verify.txt` |

## Correction (2026-12-06) — header census and re-issue count

A fresh-context `carelink-verifier` re-derived the central per-response finding
and CONFIRMED it, but contradicted two supporting statements. The original
wording stays visible above; both are corrected here.

1. **Header census (§3 and the evidence table).** The claim that the six
   committed subject heads differ by `date`, `via` and `x-amz-cf-id` **only**,
   and that `x-amz-cf-pop: LHR3-P4` and the CSP are identical across the two
   order classes, is false. Parsing all six committed heads directly gives
   **five** varying header names: `date` (6 values), `via` (6),
   `x-amz-cf-id` (6), `content-security-policy` (2, a `.com` and a `.eu`
   variant) and `x-amz-cf-pop` (**2**: `LHR86-P3`, `LHR3-P4`). Both `x-amz-cf-pop`
   values and both CSP variants occur **inside the same order class**
   (`0a6863f9` holds BF-com `LHR86-P3` + `.com` CSP and BF-eu1 `LHR3-P4` +
   `.eu` CSP; `c9481609` holds BA-com `LHR86-P3` + `.com` CSP and BF-eu2/eu3
   `LHR3-P4` + `.eu` CSP), so the conclusion **"No separating header is
   established" survives** — but the OBSERVED premise does not. The cited
   BA sources above were `.b` body files for a header claim; the six `.h`
   response heads are the authority: BF `headers/eu-cps-with-{1,2,3}.h`,
   `headers/com-cps-with.h`, BA `headers/{eu,com}-cps-with.h`, plus BF's two
   control heads. The header census in BU is downgraded to a negative bounded
   by these six captures, not a universal negative.
2. **Re-issue count in successor BU.** "Re-issued … six times" counts all six
   requests in the ledger; only **four** were `care-partner/search`
   re-issues (`results.jsonl:3-6`). Rows 1-2 are the header-gate and
   absent-child controls. The correct figure is **four re-issues**, matching
   `FINDINGS.md` §1 and the BF closed row.

No digest, field order, status, spacing figure or the central per-response
verdict changed. No request was sent to make these corrections.

