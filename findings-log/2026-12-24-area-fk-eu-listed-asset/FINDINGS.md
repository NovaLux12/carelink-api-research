# Area FK — the `.eu` listed `main.*` serves real JS, byte-identical to `.com`; EE's INFERRED is promoted to OBSERVED

**Question (area FK, claim #410).** Buy the one listed-asset cell EE's 8
cap could not afford: `GET /main.10afe8c8478e59b6.js` on
`carelink.medtronic.eu`, the `main.*` name that host's own entry document
lists ([docs/11-suggested-research-areas.md §FK](../../docs/11-suggested-research-areas.md);
[findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md §0, §2, §4](../2026-12-24-area-ee-entry-assets/FINDINGS.md)).

**Verdict: POSITIVE — no `.eu` split.** The listed name serves
**`200 application/javascript`, 3,973,789 B, sha256
`2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd`** on
`carelink.medtronic.eu`, **byte-identical** to the same name on
`carelink.medtronic.com` in this run and to EE seq 4. The certainly-absent
control on `.eu` serves `200 text/html; charset=UTF-8`, 2,828 B,
`ec708861…`, the `.eu` entry-document fallback (EE seq 7). So EE's
INFERRED `.eu` listed-serving is **promoted to OBSERVED**, and the claim's
negative outcome ("if `.eu` falls back to HTML for its own listed name")
did not occur. **Evidence class: OBSERVED** (fresh unauthenticated `GET`,
one source — this pass) except where marked INFERRED.

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie,
no patient id, no request header beyond the user agent. **Delay:** `sleep
2.5` s INSIDE `flock -w 180` on the shared per-host lock
`/tmp/carelink-hostlocks/<host>.lock` (fd 9) and on the sibling lanes'
`host-<host>.lock` (fd 8), so the `≥ 2.5 s` same-host floor holds by
construction. **Requests: 3 of a 3 cap**, controls first;
`wc -l results.jsonl` = 3. No wordlist, no DNS brute force, no raw body
captures in the diff (bodies went to scratch and were digested).

**Authorisation basis:** claim #410's unauthenticated GET research probes
(owner-directed pool run, 2026-12-24). No token exchange, no login, no
authenticated session was used or attempted.

## 0. Accounting, stated before the finding

| seq | host | path | role |
|---:|---|---|---|
| 1 | `carelink.medtronic.com` | `/main.10afe8c8478e59b6.js` | CONTROL plausible/listed — EE seq 4's listed name on the byte-identical clinic sibling |
| 2 | `carelink.medtronic.eu` | `/main.0000000000000000.js` | CONTROL certainly-absent — EE seq 7's unlisted literal, absent from all three EE entry asset lists (offline check in `run.log`) |
| 3 | `carelink.medtronic.eu` | `/main.10afe8c8478e59b6.js` | SUBJECT — the `main.*` listed in `2026-12-24-area-ee-entry-assets/assets-carelink.medtronic.eu.txt` |

Candidate names come solely from EE's committed entry-asset lists; the
offline check at the head of `probe.sh` asserts that the `.eu` and `.com`
listed `main.*` agree and that the absent literal appears in none of the
three lists before any request is sent. The discriminator is
**`content-type` and body digest**, not status — all three cells are
`200`.

## 1. The cells (OBSERVED, this run)

| seq | host | path | status | Content-Type | bytes | sha256 | POP | ACAH | CSP / XCTO / HSTS |
|---:|---|---|---:|---|---:|---|---|---|---|
| 1 | `.com` | `/main.10afe8c8478e59b6.js` | 200 | `application/javascript` | 3,973,789 | `2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd` | `LHR86-P3` | long | no / no / no |
| 2 | `.eu` | `/main.0000000000000000.js` | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521632b1907033bd1e8be9ac936052c4771c601364a6224e9bc` | `LHR3-P4` | long | no / no / no |
| 3 | `.eu` | `/main.10afe8c8478e59b6.js` | 200 | `application/javascript` | 3,973,789 | `2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd` | `LHR3-P4` | long | no / no / no |

`ACAH` = `access-control-allow-headers`, long =
`X-System-ID, Content-Type, authorization`. Full headers are in
`headers/fk-com-listed-01.h`, `headers/fk-eu-absent-02.h` and
`headers/fk-eu-listed-03.h` (edge `via` and `x-amz-cf-id` redacted);
timestamps, status, content-type, byte count and body digest are in
`results.jsonl`, one row per request, each with `t_queued`, `t_sent`,
`t_done` in UTC ISO-8601.

**Controls and subject, read together:**

- **Cell 1 reproduces EE seq 4** on every load-bearing field — status,
  `content-type`, 3,973,789 B, full digest `2616cdd9…`, `etag`
  `W/"3ca29d-660468f92be40"`, `last-modified: Sun, 15 Nov 2026 01:27:13
  GMT`, `content-encoding: br`, long ACAH and POP `LHR86-P3`. The listed
  name has not moved between EE and FK.
- **Cell 2 reproduces EE seq 7** — `text/html`, 2,828 B, digest
  `ec708861…`, `etag` `W/"b0c-660468f837c00"`, `last-modified: Sun, 15 Nov
  2026 01:27:12 GMT`, long ACAH, POP `LHR3-P4`. It is the `.eu` entry
  document, serving as the certainly-absent fallback on the subject host.
- **Cell 3 is real JavaScript, not the fallback.** Its `content-type`,
  byte count, full digest, `etag` and `last-modified` match cell 1 exactly
  and differ from cell 2 — while carrying the same `.eu` POP `LHR3-P4` as
  cell 2. So the `.eu` listed name behaves like `.com`'s listed name, and
  the `.eu` fallback remains confined to the unlisted name.

**Header-envelope consequence (correcting claim #410's FO premise).** On
`carelink.medtronic.eu`, the `text/html` fallback (cell 2) and the
`application/javascript` listed asset (cell 3) carry the **same** long
ACAH, the same POP `LHR3-P4`, and the same absence of CSP/XCTO/HSTS. The
envelope therefore does **not** discriminate listed from fallback on this
host; `content-type` and digest do. Claim #410's proposed successor FO
asked what envelope a `text/html` fallback on a *listed* `.eu` name would
carry — that cell does not exist, so FO is reframed in §3 around what FK
actually measured.

## 2. Timing and clock validation

`sleep 2.5` inside two shared per-host flocks gives 0 same-host gaps
below 2.5 s by construction. Two clocks were recorded; they disagree on
exactly the row the ledger itself convicts:

| clock | comparison | result |
|---|---|---|
| `t_sent` (`date` before curl) | 1 `.eu` same-host gap (seq 2→3) | **2.144 s** — nominal sub-declared |
| kernel body-file `body_mtime_ns` | same 1 `.eu` gap | **2.850 s**, 0 of 1 under 2.5 s |
| `t_done − t_sent` per row | seq 1 +0.957 s; seq 2 **−0.416 s**; seq 3 +0.291 s | seq 2 is impossible |

`body_mtime_ns − t_sent` is +0.950 s (seq 1), **−0.422 s** (seq 2) and
+0.284 s (seq 3): the body file for seq 2 was stamped *before* its own
`t_sent`, exactly the known corrupt-`t0` signature in
[docs/09 §4](../../docs/09-methodology-and-oracles.md). Per that page's
rule the kernel mtime series is the counter, the `t_sent` gap is a timing
artefact and **not** a delay-rule breach; no cause is asserted for the
corrupt reading. The `t_sent` and `t_done` values are kept verbatim in
`results.jsonl`, not edited. `.com` has one request, so no same-host gap
is measurable there.

## 3. Limits and successors

- One listed name (the entry's `main.*`) on three host/name pairs; the
  other listed names (`runtime.*`, `styles.*.css`, `browser-warning.js`)
  were extracted by EE but not fetched here. **FL remains open.**
- One date, one source (this pass, one ledger, one author); no strength
  word is used for any cross-host digest equality
  ([AGENTS.md §2.1](../../AGENTS.md)). EE's earlier `.eu` INFERRED is
  the ancestor of this pass, not independent corroboration.
- No enumeration of unlisted names; no `carelink-support.medtronic.eu`,
  `carelinkhp` or `clcloud.*` cell; no client behaviour or cache mechanism
  observed (INFERRED and unclaimed). Not a disclosure — every cell is an
  anonymous `GET` of a public static asset or entry document.

### Successor FO (reserved by claim #410, reframed from FK's result)

**FO. Does `carelink-support.medtronic.eu` serve the current support entry document and its listed `main.*`, or the clinic build's?**

**What is known, labelled and cited.** FK measured the clinic `.com` and
`.eu` entry documents as byte-identical (EE §1) and their listed `main.*`
as byte-identical real JS (`2616cdd9…`, 3,973,789 B, FK seq 1 and 3);
EE measured `carelink-support.medtronic.com` serving a *different* 2,828 B
entry (`5909c4e2…`) and a different listed `main.*`
(`main.c04f8488602bfc7a.js`, `5baa5ee9…`, EE §1–§2). On `.eu`, both the
`text/html` fallback and the listed JS carry the same long ACAH, POP
`LHR3-P4` and no CSP/XCTO/HSTS (OBSERVED, FK seq 2–3). CO's historical
census found `carelink-support.medtronic.eu` carrying the *short* support
shape on 31/31 heads ([findings-log/2026-12-15-area-co-support-envelope/FINDINGS.md](../2026-12-15-area-co-support-envelope/FINDINGS.md)),
a different population predating the 2,828 B build move.

**What is missing, and why it matters.** No pass has fetched
`carelink-support.medtronic.eu`'s entry document or its listed `main.*` at
the current build. FK closed the `.eu` gap for the clinic pair only; the
fourth clinic/support host is where a build-vs-TLD split could still
hide, and it is the one host whose header envelope is known to differ
from `.com`/`.eu`.

**Blocker:** 3–4 anonymous `GET`s on `carelink-support.medtronic.eu`,
≥2.5 s same-host inside the shared lock: `/`, its extracted listed
`main.*`, and the clinic listed `/main.10afe8c8478e59b6.js` (plus an
unlisted fallback control). No token.

**Closes when:** the entry digest, extracted `main.*` name and each
fetched cell's `content-type` / bytes / digest / ACAH / POP / CSP set are
recorded, settling whether support `.eu` follows support `.com` or clinic
`.eu`. **A negative counts** — support `.eu` serving the same build as
support `.com` closes it as a clean negative.

**Assumptions (INFERRED):** that `carelink-support.medtronic.eu` still
carries the short-ACAH support envelope at the current build (CO's 31/31
is from an older corpus); and that its entry document lists its own
`main.*` as EE's three hosts did.

**Non-duplicate:** FL asks about `runtime.*`/`styles.*` on the three EE
hosts; FK bought the clinic `.eu` `main.*`; neither sweeps
`carelink-support.medtronic.eu` or compares its build against support
`.com`.

## Reproduction

`findings-log/2026-12-24-area-fk-eu-listed-asset/probe.sh` — `GET` only,
cap 3 enforced in the harness, `sleep 2.5` inside shared per-host
`flock -w 180`, ledger `results.jsonl`, redacted response heads in
`headers/`, transcript in `run.log`. Bodies stay in scratch; only
digests, sizes, content types and headers are committed.
