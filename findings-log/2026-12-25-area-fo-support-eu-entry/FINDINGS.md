# Area FO — `carelink-support.medtronic.eu` serves the support build: its entry document is byte-identical to support `.com`'s and its listed `main.*` serves the support JS, while the clinic name falls back to the entry HTML

**Question (area FO).** Does `carelink-support.medtronic.eu` serve the current
support entry document and its listed `main.*`, or the clinic build's?
([docs/11-suggested-research-areas.md §FO](../../../docs/11-suggested-research-areas.md);
claim #418; FK's FO-reframing in
[findings-log/2026-12-24-area-fk-eu-listed-asset/FINDINGS.md](../2026-12-24-area-fk-eu-listed-asset/FINDINGS.md))

**Verdict: NEGATIVE for a build-vs-TLD split — support `.eu` serves the support
build (a clean negative, which the claim counts as closing).** The host's entry
document is `200 text/html; charset=UTF-8`, 2,828 B,
`5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` — **byte-identical**
to `carelink-support.medtronic.com`'s entry document (EE seq 3) and distinct from
the clinic entry (`ec708861…`). The `main.*` name that entry lists,
`main.c04f8488602bfc7a.js` (extracted locally from the seq 1 body, 0 requests),
serves `200 application/javascript`, 3,985,231 B, `5baa5ee9…` — byte-identical to
EE seq 5's support `.com` cell. The clinic build's listed name
(`/main.10afe8c8478e59b6.js`) on this host answers the entry HTML
(`text/html; charset=UTF-8`, 2,828 B, `5909c4e2…`), exactly like the
certainly-absent control. **Evidence class: OBSERVED** (fresh unauthenticated
`GET`, one source — this pass) except where marked INFERRED.

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie, no
patient id, no request header beyond the user agent. **Delay:** `sleep 2.5`
INSIDE the shared per-host `flock -w 180 9` at
`/tmp/carelink-hostlocks/<host>.lock`, giving ≥2.5 s between sends to the same
host by construction. Kernel body-mtime floor **2.616 s** over 3 same-host gaps
(0 under 2.5 s, 4 distinct ascending mtimes); `t_sent` floor **2.613 s**, also
0 under 2.5 s; every row's duration is positive (§3).

**Authorisation basis:** claim #418 (opened before any probe; owner-directed
pool run, 2026-12-25). No token exchange, no login, no authenticated session was
used or attempted.

## 0. Accounting, stated before the finding

**Requests: 4 of a 4 cap.** 2 subject cells + 1 clinic-build comparator + 1
certainly-absent control, all on `carelink-support.medtronic.eu`, exactly as
#418 itemised. `results.jsonl` holds 4 rows (`wc -l results.jsonl` = 4), one per
request, each with `t_queued`, `t_sent`, `t_done` in UTC ISO-8601, status,
discriminating headers and the body digest. Row bodies went to scratch
`$BODIES`; only digests, sizes, sanitised `headers/*.h` and the ledger are
committed here.

**Send order, disclosed.** Claim #418 numbers the two comparator cells first;
they were sent as cells 3–4 instead, after the two subject cells, for one
mechanical reason: cell 2's path is priced by extracting the `main.*` name from
cell 1's body (local, 0 requests), so the entry document had to be fetched
first. Both comparator cells were still sent and recorded **in-run before any
interpretation**, and the entry-digest verdict rests on EE's committed full
digest, not on in-run ordering. The offline preflight (`probe.sh`) asserts
before the first request that the clinic comparator appears in EE's committed
clinic asset list and that the certainly-absent control appears in none of the
three EE lists; `run.log` records `PREFLIGHT OK`.

## 1. The cells — OBSERVED

| seq | path | role | status | Content-Type | bytes | sha256 |
|---:|---|---|---:|---|---:|---|
| 1 | `/` | SUBJECT entry document | 200 | `text/html; charset=UTF-8` | 2,828 | `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` |
| 2 | `/main.c04f8488602bfc7a.js` | SUBJECT listed `main.*` (extracted from seq 1 body) | 200 | `application/javascript` | 3,985,231 | `5baa5ee9e51939b33bc9abeab9e5f7125a40200a9bdd4b0e95cd5bd07d4ef03a` |
| 3 | `/main.10afe8c8478e59b6.js` | COMPARATOR clinic listed `main.*` (EE seq 4 / FK) | 200 | `text/html; charset=UTF-8` | 2,828 | `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` |
| 4 | `/main.0000000000000000.js` | CONTROL certainly-absent (EE seq 6–8) | 200 | `text/html; charset=UTF-8` | 2,828 | `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` |

Every cell answered `curl_exit=0`, `server: Apache/2.4.62 (Red Hat Enterprise
Linux) OpenSSL/3.5.5`, no `content-security-policy`, no
`x-content-type-options`, no `strict-transport-security`, and
`x-frame-options: SAMEORIGIN`. All four cells carry the **short**
`access-control-allow-headers: X-System-ID` (the support-build envelope EE/FL
recorded; the clinic build's is the long
`X-System-ID, Content-Type, authorization`) and the same POP `LHR95-P2` in this
run. Full sanitised heads are in `headers/*.h` (edge `via` and `x-amz-cf-id`
redacted).

**Offline extraction from the seq 1 body (0 requests, `run.log`):** the entry
document lists exactly four asset names — `./assets/scripts/browser-warning.js`,
`runtime.43612d7b8b03a492.js`, `main.c04f8488602bfc7a.js`,
`styles.b00d67adf81dff65.css` — the support build's list from EE §1, verbatim.

## 2. Reading — the oracle is content-type plus digest, not status

All four cells are `200`, so status carries no verdict here (OBSERVED). Applying
`content-type` and the digest relations:

- **No build-vs-TLD split on support `.eu` (OBSERVED).** Seq 1's entry digest is
  byte-identical to support `.com`'s EE entry (`5909c4e2…`, EE seq 3) and
  distinct from the clinic entry (`ec708861…`, EE seq 1–2). Seq 2's listed
  `main.*` serves real JS byte-identical to EE seq 5's support cell
  (`5baa5ee9…`, 3,985,231 B, `application/javascript`). The extracted asset list
  matches the support list name-for-name. So the one host FK left unbought for
  the support pair follows support `.com`, not clinic `.eu` — the claim's clean
  negative.
- **The clinic name is unlisted here, and falls back (OBSERVED).** Seq 3
  answers the entry HTML itself (`5909c4e2…`, 2,828 B, `text/html`), identical
  to the certainly-absent control (seq 4). The clinic build's asset is **not**
  served on this host under its own name; listed-ness, not the filename pattern,
  decides serving — the same rule EE/FL established on three hosts, now with a
  fourth data point where the two builds' names are cross-sent.
- **The absent control validates the fallback class on this host (OBSERVED).**
  Seq 4 reproduces the EE unlisted shape at this host's own entry digest, so
  seq 3's fallback reading is made against an in-run control, not only against
  EE's anchors.
- **Envelope (OBSERVED, no verdict carried).** The short ACAH on all four cells
  matches the support build's recorded envelope and differs from the clinic
  `.eu` long ACAH FK measured; the POP is one edge's value in this run and is
  not read as a build signal. Neither is needed for the verdict above, which
  rests on content-type and digest.

**Pinned-suite agreement (OBSERVED about this repo).** The regression suite
already pins this host's expected build name:
`regression/hurl/05-public-config.check.sh:346` asserts
`carelink-support.medtronic.eu`'s entry names `main.c04f8488602bfc7a.js`. Seq 1
agrees, so no pinned value moved and the suite is untouched by this PR.

## 3. Timing — no corrupt-t0 row in this run

Timestamps are UTC ISO-8601 with millisecond resolution in every
`results.jsonl` row. Two clocks were checked (counting rule: consecutive
same-host pairs in request order, from `run.log`; 3 gaps, one host):

| Clock | Floor | gaps < 2.5 s |
|---|---:|---:|
| `t_sent` (`date` before curl) | 2.613 s | 0 of 3 |
| kernel body `mtime` (`body_mtime_ns`) | 2.616 s | 0 of 3 |

(`t_sent` gaps: 2.828 / 2.805 / 2.613 s; `body_mtime_ns` gaps: 2.811 / 2.618 /
2.616 s. All four durations `t_done − t_sent` are positive — 0.283 / 0.267 /
0.079 / 0.082 s — so the corrupt-`t0` class of [docs/09 §4](../../../docs/09-methodology-and-oracles.md)
does not occur in this run and nothing needs disclosing beyond the two floors.)

## 4. Limits and assumptions (INFERRED where marked)

- The host's listed `runtime.*` and `styles.*` were **not fetched here**; only
  their names are known, from the offline extraction. Whether they serve the
  support assets FL measured on `.com` is INFERRED from the byte-identical entry
  documents (EE §1, this pass §1) — successor FS prices exactly that.
- `./assets/scripts/browser-warning.js` on this host is likewise unmeasured
  (FP's cell, on two other hosts).
- One date, one run: a later build move on this host would not be seen here.
  The pinned suite's name assertion (above) is the standing tripwire.
- One source (this pass, one ledger, one author); no strength word is used for
  any cross-host agreement (AGENTS.md §2.1). Byte-identity is stated as digest
  equality against EE's committed digests, not as corroboration.
- Comparator/control send order differs from claim #418's numbering (§0); the
  verdict does not depend on it.

## 5. Successor

**FS** — reserved by claim #418 and minted on `docs/11`: now that support
`.eu`'s entry is byte-identical to support `.com`'s, do its listed
`runtime.43612d7b8b03a492.js` and `styles.b00d67adf81dff65.css` also serve the
support assets FL measured, and does a later-date entry fetch reproduce
`5909c4e2…`? Blocker: ≤4 anonymous `GET`s on
`carelink-support.medtronic.eu`. Closes when the runtime/styles digests are
compared with FL's `73e5241b…` / `8ddf12e2…` and the entry digest is re-read
(a negative counts). Assumptions (INFERRED): that the support `.eu` runtime and
stylesheet follow support `.com`, given the byte-identical entry documents.

## Reproduction

`findings-log/2026-12-25-area-fo-support-eu-entry/probe.sh` — `GET` only, cap 4
enforced in the harness, `sleep 2.5` inside the shared per-host
`flock -w 180 9`, offline preflight against EE's committed asset lists, listed
`main.*` extracted locally from the seq 1 body, ledger `results.jsonl`,
sanitised `headers/*.h`. Bodies stay in scratch; `--purge` deletes them.
