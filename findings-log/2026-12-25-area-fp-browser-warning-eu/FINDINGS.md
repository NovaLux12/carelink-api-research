# Area FP — the remaining listed names serve their real assets: `browser-warning.js` answers byte-identical `application/javascript` on both builds, and the `.eu` listed `runtime.*` and `styles.*` reproduce FL's `.com` digests exactly

**Question (area FP).** Does `./assets/scripts/browser-warning.js` serve real JS
on both builds, and do the `.eu` listed runtime and stylesheet names match
`.com`?
([docs/11-suggested-research-areas.md §FP (pre-closure text)](../../../docs/11-suggested-research-areas.md); claim #419)

**Verdict: POSITIVE on all four subject cells — no listed-name exception, and no
`.eu` split.** The non-content-hashed listed script
`/assets/scripts/browser-warning.js` answered `200 application/javascript`,
**9,507 B**, with **one byte-identical digest** on `carelink.medtronic.com` and
`carelink-support.medtronic.com`, distinct from both hosts' entry documents.
The `.eu` listed `runtime.3c7e52f67cdf58ca.js` answered
`200 application/javascript`, **8,703 B**, at FL's clinic `.com` digest
`227a4817…`, and the `.eu` listed `styles.b00d67adf81dff65.css` answered
`200 text/css`, **125,305 B**, at FL's shared digest `8ddf12e2…`.
**Evidence class: OBSERVED** (fresh unauthenticated `GET`, one source — this
pass) for every cell in §1, except where marked INFERRED.

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie, no
patient id, no request header beyond the user agent. **Delay:** `sleep 2.5`
INSIDE a shared per-host `flock -w 180 9` at
`/tmp/carelink-hostlocks/<host>.lock`, giving ≥2.5 s between sends to the same
host by construction. One same-host gap exists (seq 3→4 on
`carelink.medtronic.eu`): kernel body-mtime floor **2.649 s** and `t_sent`
**2.721 s**, 0 under 2.5 s on either clock, 0 impossible durations
(`t_done − t_sent` = 0.279 / 0.269 / 0.187 / 0.115 s for seq 1–4).

**Authorisation basis:** claim #419 (opened before any probe; owner-directed
run, 2026-12-25). No token exchange, no login, no authenticated session was used
or attempted.

## 0. Accounting, stated before the finding

**Requests: 4 of a 4 cap.** Four subject cells, on
`carelink.medtronic.com` (1), `carelink-support.medtronic.com` (1) and
`carelink.medtronic.eu` (2), exactly as #419 itemised. `results.jsonl` holds
4 rows, one per request, each with `t_queued`, `t_sent`, `t_done` in UTC
ISO-8601 with milliseconds, status, discriminating headers and the body
digest. Row bodies went to scratch `$BODIES` (`/tmp/bodies-FP`); only digests,
sizes, sanitised `headers/*.h` and the ledger are committed here.

**Controls (0 requests, by the claim's design).** Issue #419 states the anchors
explicitly: "EE's entry-document digests and FL's cell digests are the anchors;
the oracle is `content-type` + digest + bytes, not status (both classes
`200`)." No live control was re-fetched, so the fallback class is anchored on
EE's committed cells, re-derived from disk at 0 requests:
`carelink.medtronic.com` and `carelink.medtronic.eu` entry documents and their
certainly-absent fallbacks are `ec708861…`, 2,828 B, `text/html; charset=UTF-8`
(EE seq 1, 2, 6, 7), and the support entry document and its fallback are
`5909c4e2…`, 2,828 B, `text/html; charset=UTF-8` (EE seq 3, 8)
[source: findings-log/2026-12-24-area-ee-entry-assets/results.jsonl].
The cost of that design is stated in §4: the oracle's negative arm was not
re-run in this pass.

**Candidate derivation (bounded, 0 requests).** All four subject paths come
verbatim from EE's committed lists
`findings-log/2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.com.txt`,
`assets-carelink-support.medtronic.com.txt` and
`assets-carelink.medtronic.eu.txt` (EE §1), which list
`./assets/scripts/browser-warning.js` first on all three hosts. `probe.sh`
`preflight` asserts offline that each subject appears in the relevant host's
list before the first request is sent; `run.log` records `PREFLIGHT OK`. No
wordlist, no DNS brute force.

## 1. The cells — OBSERVED

| seq | host | path | role | status | Content-Type | bytes | sha256 |
|---:|---|---|---|---:|---|---:|---:|
| 1 | `carelink.medtronic.com` | `/assets/scripts/browser-warning.js` | SUBJECT clinic `browser-warning.js` (EE list) | 200 | `application/javascript` | 9,507 | `d0cfdf40869f29966c6f8c8308ddc2716d87c01102581e12fcc6f0474fd45ed8` |
| 2 | `carelink-support.medtronic.com` | `/assets/scripts/browser-warning.js` | SUBJECT support `browser-warning.js` (EE list) | 200 | `application/javascript` | 9,507 | `d0cfdf40869f29966c6f8c8308ddc2716d87c01102581e12fcc6f0474fd45ed8` |
| 3 | `carelink.medtronic.eu` | `/runtime.3c7e52f67cdf58ca.js` | SUBJECT `.eu` listed clinic `runtime.*` (EE list) | 200 | `application/javascript` | 8,703 | `227a4817e3866657f1606ad6bb6ff9a0f22739d21424dd2a83ef2794ee5563ce` |
| 4 | `carelink.medtronic.eu` | `/styles.b00d67adf81dff65.css` | SUBJECT `.eu` listed stylesheet (EE list) | 200 | `text/css` | 125,305 | `8ddf12e251cf1bac619449722666f5623731df518aae51cd70fa6a6ec381ca04` |

Every cell answered `curl_exit=0`, `content-encoding: br`, no
`content-security-policy`, no `x-content-type-options`, no
`strict-transport-security`. Seq 1, 3 and 4 carry the long
`access-control-allow-headers` (`X-System-ID, Content-Type, authorization`)
and no `x-frame-options`; seq 2 (support) carries the short form
(`X-System-ID`) and `x-frame-options: SAMEORIGIN` — the same host-constant
envelope split FL recorded (FL §1). `x-amz-cf-pop` reads `LHR86-P3` (seq 1),
`LHR61-P7` (seq 2) and `LHR3-P4` (seq 3, 4). Full sanitised heads are in
`headers/*.h`.

## 2. Reading — the oracle is content-type plus digest, not status

All four cells are `200`, the same status as the entry-document fallback, so
status carries no verdict here (OBSERVED, §1 against EE seq 1–3). Applying
`content-type`, byte length and the digest relations:

- **The non-hashed listed name serves real JS on both builds (OBSERVED).**
  Seq 1 and seq 2 both answer `application/javascript` at 9,507 B with one
  byte-identical digest `d0cfdf40…`, which matches neither host's entry
  document (`ec708861…` clinic, `5909c4e2…` support, EE §2). Listed-ness
  therefore decides serving even without a content hash in the name — the
  filename-pattern alternative is not needed for this cell (OBSERVED for this
  name; the universal form in §4).
- **`browser-warning.js` is one file across the two builds (OBSERVED as a
  digest equality within this run).** The clinic and support bodies are
  byte-identical (`d0cfdf40…` on both), unlike the two `runtime.*` bodies,
  which differ per build (FL §2). The shared stylesheet behaves the same way
  (FL seq 4 and 6, `8ddf12e2…` on both hosts). No strength word is used for
  this agreement: one pass, one ledger, one author (AGENTS.md §2.1).
- **The `.eu` listed runtime and stylesheet match `.com` exactly (OBSERVED).**
  Seq 3 reproduces FL's clinic `.com` runtime digest
  `227a4817e3866657f1606ad6bb6ff9a0f22739d21424dd2a83ef2794ee5563ce` at the
  same 8,703 B and `application/javascript` (FL seq 3), and seq 4 reproduces
  FL's shared stylesheet digest
  `8ddf12e251cf1bac619449722666f5623731df518aae51cd70fa6a6ec381ca04` at the
  same 125,305 B and `text/css` (FL seq 4 and 6). There is no `.eu` split on
  either name, so the two clinic deployments serve the same listed assets as
  each other, while the two builds still differ in their `runtime.*` name and
  body (FL §2).
- **EE's listed-ness rule now covers every listed name in EE's lists on the
  hosts measured (OBSERVED for the tested names).** EE fetched the listed
  `main.*`, FL fetched the listed `runtime.*` and `styles.*` on `.com` and
  support, FK fetched the `.eu` listed `main.*`, and this pass fetched the
  listed `browser-warning.js` on both builds and the `.eu` listed
  `runtime.*`/`styles.*`. Every listed name sent returned its declared asset
  type and a digest distinct from its host's entry document. The universal
  form — *every* listed name serves and *every* unlisted name falls back —
  remains INFERRED, since this pass sent no unlisted name and fetched no
  listed name on `carelink-support.medtronic.eu` (see §4).

## 3. Timing — two clocks, reported separately

Timestamps are UTC ISO-8601 with millisecond resolution in every
`results.jsonl` row. Only one same-host consecutive pair exists in request
order (counting rule: consecutive same-host pairs, from `run.log`):

| Clock | Pair | Gap | gaps < 2.5 s |
|---|---|---:|---:|
| `t_sent` (`date` before curl) | seq 3→4, `carelink.medtronic.eu` | 2.721 s | 0 of 1 |
| kernel body `mtime` (`body_mtime_ns`) | seq 3→4, `carelink.medtronic.eu` | 2.649 s | 0 of 1 |

No impossible durations occur: `t_done − t_sent` is 0.279 / 0.269 / 0.187 /
0.115 s for seq 1–4, and every body mtime follows its own `t_sent`. The
`sleep 2.5` ran inside the per-host `flock`, so the ≥2.5 s same-host rule
holds by construction on both clocks.

## 4. Limits and assumptions (INFERRED where marked)

- **No live control was re-fetched in this pass (by claim #419's design).**
  The fallback arm of the oracle is EE's committed certainly-absent cells
  (EE seq 6–8, all `200 text/html`, 2,828 B, the host's entry digest), not an
  in-run control. If the fallback had changed since EE (2026-12-24) this
  pass would still classify correctly on `content-type` + digest, but the
  negative arm is one day older than the subject cells and is labelled as
  such rather than as in-run.
- `carelink-support.medtronic.eu` was **not sent**. Whether its listed
  `browser-warning.js`, `runtime.*` or `styles.*` match the support `.com`
  build is unmeasured; successor **FO** already owns that host's entry
  document and listed `main.*`.
- One listed name per build was fetched for `browser-warning.js`; the
  universal listed-ness rule stays INFERRED for untested names and for
  unlisted names generally.
- The bodies were not read for content beyond digest, size and
  `content-type`; no claim is made about what `browser-warning.js` does in a
  browser.
- One source (this pass, one ledger, one author); no strength word is used
  for any cross-host agreement (AGENTS.md §2.1). The `browser-warning.js`
  and `.eu`-vs-`.com` equalities are stated as digest equalities within and
  against this run, not as corroboration.

## 5. Successor

**FT** — minted on `docs/11` in this PR: do the listed asset digests
reproduce on a second dated fetch, and does `carelink-support.medtronic.eu`'s
listed `runtime.*` match FL's support runtime `73e5241b…`? Derived from this
pass: every listed name now has a digest on `.com`, support and (for the
clinic pair) `.eu`, but each digest rests on a single dated fetch (EE/FL/FK
2026-12-24, this pass 2026-12-25), and the support `.eu` host has been sent
no listed-asset cell at the current build. Blocker: ≤4 anonymous `GET`s
across the three hosts. Closes when the pairs match or move on a later date
(a negative counts). Assumptions (INFERRED): that listed asset names are
immutable per build until a deployment change, so a digest move means a new
build rather than a new file under the same name.

## Reproduction

`findings-log/2026-12-25-area-fp-browser-warning-eu/probe.sh` — `GET` only,
cap 4 enforced in the harness, `sleep 2.5` inside the shared per-host
`flock -w 180 9`, offline preflight against EE's committed asset lists, ledger
`results.jsonl`, sanitised `headers/*.h`. Bodies stay in scratch
(`/tmp/bodies-FP`, digests only committed); `--purge` deletes them.
