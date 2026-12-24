# Area FL — the other listed names serve their real assets: both `runtime.*` scripts answer `application/javascript` and the shared stylesheet answers `text/css`, while the certainly-absent control falls back to the entry HTML

**Question (area FL).** Do the other listed names serve real JS, or fall back?
([docs/11-suggested-research-areas.md §FL](../../../docs/11-suggested-research-areas.md); claim #411)

**Verdict: POSITIVE on all four subject cells — no listed-name exception.** Every
listed name taken from EE's committed entry-document asset lists served its own
asset type and a body distinct from the host's entry document: the two `runtime.*`
scripts answered `200 application/javascript` at **8,703 B** with **different
digests** per build, and the shared `styles.b00d67adf81dff65.css` answered
`200 text/css` at **125,305 B** with **one byte-identical digest** on both hosts.
The two in-run controls reproduced EE's listed-JS and certainly-absent-HTML
classes exactly (`2616cdd9…`, `application/javascript`, 3,973,789 B;
`ec708861…`, `text/html; charset=UTF-8`, 2,828 B = `.com`'s entry document).
**Evidence class: OBSERVED** (fresh unauthenticated `GET`, one source — this
pass) except where marked INFERRED.

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie, no
patient id, no request header beyond the user agent. **Delay:** `sleep 2.5`
INSIDE a shared per-host `flock -w 180 9` at
`/tmp/carelink-hostlocks/<host>.lock`, giving ≥2.5 s between sends to the same
host by construction. Kernel body-mtime floor **2.808 s** over 5 same-host gaps
(0 under 2.5 s, 6 distinct ascending mtimes); `t_sent` floor **2.811 s**, also
0 under 2.5 s, with one impossible negative duration disclosed in §3.

**Authorisation basis:** claim #411 (opened before any probe; owner-directed
run, 2026-12-24). No token exchange, no login, no authenticated session was used
or attempted.

## 0. Accounting, stated before the finding

**Requests: 6 of a 6 cap.** 2 controls + 4 subject cells, on
`carelink.medtronic.com` (4) and `carelink-support.medtronic.com` (2), exactly
as #411 itemised. `results.jsonl` holds 6 rows, one per request, each with
`t_queued`, `t_sent`, `t_done` in UTC ISO-8601, status, discriminating headers
and the body digest. Row bodies went to scratch `$BODIES`; only digests, sizes,
sanitised `headers/*.h` and the ledger are committed here.

**Candidate derivation (bounded, 0 requests).** All four subject names come
verbatim from EE's committed lists
`findings-log/2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.com.txt`
and `assets-carelink-support.medtronic.com.txt` (EE §1). `probe.sh preflight`
asserts offline that each subject appears in those lists and that the
certainly-absent control appears in none before the first request is sent;
`run.log` records `PREFLIGHT OK`. No wordlist, no DNS brute force.

## 1. The cells — OBSERVED

| seq | host | path | role | status | Content-Type | bytes | sha256 |
|---:|---|---|---|---:|---|---:|---|
| 1 | `carelink.medtronic.com` | `/main.10afe8c8478e59b6.js` | CONTROL listed clinic `main.*` (EE seq 4) | 200 | `application/javascript` | 3,973,789 | `2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd` |
| 2 | `carelink.medtronic.com` | `/main.0000000000000000.js` | CONTROL certainly-absent (EE seq 6) | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521632b1907033bd1e8be9ac936052c4771c601364a6224e9bc` |
| 3 | `carelink.medtronic.com` | `/runtime.3c7e52f67cdf58ca.js` | SUBJECT clinic `runtime.*` | 200 | `application/javascript` | 8,703 | `227a4817e3866657f1606ad6bb6ff9a0f22739d21424dd2a83ef2794ee5563ce` |
| 4 | `carelink.medtronic.com` | `/styles.b00d67adf81dff65.css` | SUBJECT shared stylesheet | 200 | `text/css` | 125,305 | `8ddf12e251cf1bac619449722666f5623731df518aae51cd70fa6a6ec381ca04` |
| 5 | `carelink-support.medtronic.com` | `/runtime.43612d7b8b03a492.js` | SUBJECT support `runtime.*` | 200 | `application/javascript` | 8,703 | `73e5241b88e76dae48a1389cfc2938123b2e0aed96f737716d263b4c2ca78910` |
| 6 | `carelink-support.medtronic.com` | `/styles.b00d67adf81dff65.css` | SUBJECT shared stylesheet | 200 | `text/css` | 125,305 | `8ddf12e251cf1bac619449722666f5623731df518aae51cd70fa6a6ec381ca04` |

Every cell answered `curl_exit=0`, `content-encoding: br`, no
`content-security-policy`, no `x-content-type-options`, no
`strict-transport-security` — the asset-root header shape DJ recorded. `ACAOH`
stays host-constant and separates the two builds (`X-System-ID, Content-Type,
authorization` on `.com`; `X-System-ID` on support), as does `x-amz-cf-pop`
(`LHR86-P3` / `LHR61-P7`). Full sanitised heads are in `headers/*.h`.

## 2. Reading — the oracle is content-type plus digest, not status

Both control classes are `200`, so status carries no verdict here (OBSERVED,
seq 1 vs seq 2). Applying `content-type` and the digest relation:

- **Listed names serve real assets (OBSERVED).** All four subject cells have
  the real asset type of the listed file (`application/javascript` for the two
  `runtime.*`, `text/css` for the stylesheet) and none matches its host's entry
  document digest (`ec708861…` clinic, `5909c4e2…` support, EE §2). The clinic
  and support `runtime.*` bodies are the same length but **not** the same file
  (`227a4817…` vs `73e5241b…`), matching the two-build split EE found in the
  entry documents' `runtime.*` names; the shared stylesheet is **byte-identical**
  on both hosts (`8ddf12e2…`), matching the shared name in both lists.
- **Certainly-absent still falls back (OBSERVED).** Seq 2 reproduces EE seq 6
  at `text/html; charset=UTF-8`, 2,828 B, `ec708861…` — `.com`'s entry document
  digest — while seq 1 reproduces EE seq 4's real-JS class. The in-run controls
  therefore validate the oracle before any subject cell was sent.
- **EE's listed-ness rule survives on the newly tested names, on both present
  builds (OBSERVED for these four names).** It supports the specific statement
  that the `runtime.*` and `styles.*` names listed on each build serve their
  declared asset; the universal form — *every* listed name serves and *every*
  unlisted name falls back — remains INFERRED, since this pass did not fetch
  `./assets/scripts/browser-warning.js` (the third listed script) or enumerate
  unlisted names.

## 3. Timing and the corrupt-t0 class

Timestamps are UTC ISO-8601 with millisecond resolution in every `results.jsonl`
row. Two clocks were checked (counting rule: consecutive same-host pairs in
request order, from `run.log`; 5 gaps):

| Clock | Floor | gaps < 2.5 s |
|---|---:|---:|
| `t_sent` (`date` before curl) | 2.811 s | 0 of 5 |
| kernel body `mtime` (`body_mtime_ns`) | 2.808 s | 0 of 5 |

⚠ **One impossible duration, disclosed rather than smoothed over (OBSERVED).**
Seq 4 records `t_sent` `22:30:39.977Z` and `t_done` `22:30:39.367Z` —
**−0.610 s**, and its body mtime precedes its own `t_sent` by **−0.617 s**.
This is the known corrupt-`t0` class in [docs/09 §4](../../../docs/09-methodology-and-oracles.md):
the `date` read before `curl` came back after the body was written. It is also
the only pair where the two clocks disagree by >0.5 s (seq 3→4: `t_sent`
3.703 s vs mtime 2.808 s, 0.895 s apart). **No delay rule was breached** — the
`sleep 2.5` ran inside the per-host `flock` and the trusted kernel clock reads
2.808 s minimum — and **no cause is asserted** for the corrupt `t0`.

## 4. Limits and assumptions (INFERRED where marked)

- `./assets/scripts/browser-warning.js`, the third listed script on both builds,
  was extracted by EE but is **not fetched here**; its served form is unmeasured.
- `carelink.medtronic.eu` was **not sent** (claim #411's host allocation is
  `.com` 4 + support 2). Whether its listed `runtime.*` and `styles.*` match
  `.com` is INFERRED from the byte-identical clinic entry documents (EE §1).
- One unlisted name tested in-run; the fallback's genericity rests on EE §2 and
  DJ §2 as ancestors, not on an enumeration here.
- One source (this pass, one ledger, one author); no strength word is used for
  any cross-host agreement (AGENTS.md §2.1). The stylesheet byte-identity is
  stated as a digest equality within this run, not as corroboration.
- Both portal builds moved since DJ/DD (EE §1, §3); older asset names were not
  re-fetched and no claim is made about them.

## 5. Successor

**FP** — reserved by claim #411 and minted on `docs/11`: does
`./assets/scripts/browser-warning.js`, the third listed script on both builds,
serve real JS, and do the `.eu` listed runtime and stylesheet names
(`runtime.3c7e52f67cdf58ca.js`, `styles.b00d67adf81dff65.css`) match `.com`?
Blocker: ≤4 anonymous `GET`s across `carelink.medtronic.com` and
`carelink.medtronic.eu`. Closes when each cell's content-type and digest are
recorded (a negative counts). Assumptions (INFERRED): that `.eu`'s clinic build
behaves like `.com`'s, given their byte-identical entry documents (EE §1).

## Reproduction

`findings-log/2026-12-24-area-fl-other-listed-assets/probe.sh` — `GET` only,
cap 6 enforced in the harness, `sleep 2.5` inside the shared per-host
`flock -w 180 9`, offline preflight against EE's committed asset lists, ledger
`results.jsonl`, sanitised `headers/*.h`. Bodies stay in scratch; `--purge`
deletes them.

## Correction (2026-12-24, verifier round 1) — the gap count is 4 same-host gaps, not 5

The three statements above that count **5 same-host gaps** (the summary's
`2.808 s over 5 same-host gaps`, §3's `consecutive same-host pairs … 5 gaps`,
and the table's `0 of 5`) are wrong. `results.jsonl` holds 6 rows across two
hosts, so the same-host consecutive pairs in request order are 4:
seq 1→2, 2→3, 3→4 on `carelink.medtronic.com` and 5→6 on
`carelink-support.medtronic.com`. The 5th consecutive pair, seq 4→5, is
cross-host and its `t_sent` gap is 1.928 s — under the 2.5 s delay, so it was
never a measured same-host gate; counting it among the same-host gaps would
misstate which requests the rule governed.

Re-derived from `results.jsonl`, same-host pairs only:

| Clock | Floor | gaps < 2.5 s |
|---|---:|---:|
| `t_sent` | **2.811 s** | 0 of 4 |
| kernel body `mtime` (`body_mtime_ns`) | **2.808 s** | 0 of 4 |

(`t_sent` gaps: 3.083 / 2.811 / 3.703 / 2.915 s; `body_mtime_ns` gaps:
2.814 / 2.824 / 2.808 / 2.808 s. The values are unchanged; only the
denominator was wrong.) The corrupt-`t0` disclosure in §3 (seq 4,
−0.610 s) and the 6 distinct body mtimes both stand.
