# Area EE — each entry document lists its own build's scripts; listed `main.*` names serve real JS on `.com`/support (`.eu` listed cell INFERRED, un-bought), the tested unlisted name falls back to that host's entry document

**Question (area EE).** Which asset names does each portal host's entry
document reference, and do listed names serve real JS while unlisted
names fall back? ([docs/11-suggested-research-areas.md §EE](../../../docs/11-suggested-research-areas.md))

**Verdict: POSITIVE on the tested pairs, one cell un-bought.** Each host's
entry document lists exactly **3 script names and 1 stylesheet**, and the
two builds differ on the two content-hashed scripts. A listed `main.*`
name fetched on `.com` and on support answered **real JavaScript**
(3,973,789 B / `application/javascript` on `.com`; 3,985,231 B /
`application/javascript` on support). The one unlisted name tested
(`/main.0000000000000000.js`, verified absent from all three entry bodies
offline before it was sent) answered **`200 text/html` with the host's
own entry-document bytes** on all three hosts. The listed fetch on
`carelink.medtronic.eu` does not fit the 8-request cap alongside the
other seven cells and was **not sent**; `.eu` listed-serving is carried
below as INFERRED, never as OBSERVED in this run. **Evidence class:
OBSERVED** (fresh unauthenticated `GET`, one source — this pass) except
where marked INFERRED.

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no
cookie, no patient id, no request header beyond the user agent.
**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.5` inside a
per-host `flock` in `/tmp/carelink-hostlocks`; kernel body-mtime floors
**6.280 s** (`carelink.medtronic.com`, 2 gaps), **15.318 s**
(`carelink.medtronic.eu`, 1 gap), **7.010 s**
(`carelink-support.medtronic.com`, 2 gaps) — **0 of 5 same-host gaps
under 2.5 s**, 8 of 8 distinct body mtimes.

**Authorisation basis:** claim #406's unauthenticated GET research
probes (owner-directed run, 2026-12-24). No token exchange, no login,
no authenticated session was used or attempted.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** 3 entry documents (`GET /`) + 2 listed fetches
(`.com`, support) + 3 unlisted fetches (all hosts) = 8. `results.jsonl`
holds 8 rows, one per request, each with real newlines. Row bodies went
to the scratch `$TMPDIR`; nothing raw is stored in this directory. The
**9th cell the question implies** — a listed fetch on `.eu` — was priced
out before the first request and disclosed here rather than bought by
exceeding the cap: 3 hosts × (entry + listed + unlisted) = 9 > 8. The
`.eu` listed cell is the one left un-bought.

## 1. What each entry document references (OBSERVED, this run)

Extracted offline from the three fetched entry bodies; the committed
lists are `assets-carelink.medtronic.com.txt`,
`assets-carelink.medtronic.eu.txt` and
`assets-carelink-support.medtronic.com.txt` in this directory.

| Host | Entry body | Script srcs (in order) | Stylesheet href |
|---|---|---|---|
| `carelink.medtronic.com` (clinic) | 200, 2,828 B, `text/html; charset=UTF-8`, `ec708861…` | `./assets/scripts/browser-warning.js`, `runtime.3c7e52f67cdf58ca.js`, `main.10afe8c8478e59b6.js` | `styles.b00d67adf81dff65.css` |
| `carelink.medtronic.eu` (clinic) | 200, 2,828 B, `text/html; charset=UTF-8`, `ec708861…` — **byte-identical to `.com`** | `./assets/scripts/browser-warning.js`, `runtime.3c7e52f67cdf58ca.js`, `main.10afe8c8478e59b6.js` | `styles.b00d67adf81dff65.css` |
| `carelink-support.medtronic.com` (support) | 200, 2,828 B, `text/html; charset=UTF-8`, `5909c4e2…` | `./assets/scripts/browser-warning.js`, `runtime.43612d7b8b03a492.js`, `main.c04f8488602bfc7a.js` | `styles.b00d67adf81dff65.css` |

So each entry document lists **3 scripts + 1 stylesheet**, and the two
builds differ in the two content-hashed script names (`runtime.*`,
`main.*`) while sharing `browser-warning.js` and the stylesheet name.
The main names this run extracted (`main.10afe8c8478e59b6.js` clinic,
`main.c04f8488602bfc7a.js` support) are **not** the names DJ/DD
measured (`main.fb5f8cb7eb60c4d5.js` / `main.759cddab23085086.js`):
both portal builds have moved since 2026-12-15, and the entry document
is 2,828 B now against the 5,518 B both DJ hosts served then. That
movement is itself OBSERVED this run (full digests in §2); the *cause*
(new deployment vs. build rotation) is INFERRED and not claimed.

## 2. Listed vs. unlisted (OBSERVED)

Cells, in ledger order (`results.jsonl` seq):

| seq | host | path | role | status | Content-Type | bytes | sha256 |
|---:|---|---|---|---:|---|---:|---|
| 1 | `.com` | `/` | ENTRY | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521…` |
| 2 | `.eu` | `/` | ENTRY | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521…` |
| 3 | support | `/` | ENTRY | 200 | `text/html; charset=UTF-8` | 2,828 | `5909c4e2a9abadd9…` |
| 4 | `.com` | `/main.10afe8c8478e59b6.js` | LISTED (`.com` entry's `main.*`) | 200 | `application/javascript` | 3,973,789 | `2616cdd9b16c7686…` |
| 5 | support | `/main.c04f8488602bfc7a.js` | LISTED (support entry's `main.*`) | 200 | `application/javascript` | 3,985,231 | `5baa5ee9e51939b3…` |
| 6 | `.com` | `/main.0000000000000000.js` | UNLISTED | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521…` |
| 7 | `.eu` | `/main.0000000000000000.js` | UNLISTED | 200 | `text/html; charset=UTF-8` | 2,828 | `ec708861a1033521…` |
| 8 | support | `/main.0000000000000000.js` | UNLISTED | 200 | `text/html; charset=UTF-8` | 2,828 | `5909c4e2a9abadd9…` |

Full digests: `.com`/`.eu` entry and both unlisted fallbacks
`ec708861a1033521632b1907033bd1e8be9ac936052c4771c601364a6224e9bc`;
support entry and fallback
`5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800`;
`.com` listed `2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd`;
support listed `5baa5ee9e51939b33bc9abeab9e5f7125a40200a9bdd4b0e95cd5bd07d4ef03a`.

**Reading the pairs:**

- **`.com` — listed serves real JS, unlisted falls back (OBSERVED).**
  Seq 4 (the `main.*` its own entry lists) is `application/javascript`,
  3,973,789 B; seq 6 (the unlisted name) is `text/html`, 2,828 B, digest
  **equal to its own entry document** (seq 1). The fallback body *is*
  the entry document, digest for digest — the same relation DJ recorded
  for the 5,518 B document on support
  ([findings-log/2026-12-15-area-dj-asset-fallback-generic/FINDINGS.md §1]).
- **Support — listed serves real JS, unlisted falls back (OBSERVED).**
  Seq 5 is `application/javascript`, 3,985,231 B; seq 8 is `text/html`,
  2,828 B, digest equal to support's entry (seq 3). One source, this
  pass; the DJ ancestor cell is the same measurement's lineage, not a
  second independent source (§2.1).
- **`.eu` — unlisted falls back (OBSERVED); listed not bought.** Seq 7
  is `text/html`, 2,828 B, digest equal to `.eu`'s entry (seq 2). The
  listed fetch on `.eu` was not sent (cap arithmetic, §0). **INFERRED:**
  that `.eu` serves its listed `main.10afe8c8478e59b6.js` as real JS.
  Basis: `.eu`'s entry document is byte-identical to `.com`'s in this
  run (same digest, same extracted list), and DD measured `.eu` serving
  the then-current clinic `main.*` as `application/javascript`
  3,397,615 B on 2026-12-15
  ([findings-log/2026-12-15-area-dd-fresh-envelope/FINDINGS.md §1]).
  That is an inference across a build move, labelled INFERRED, and the
  successor below buys the cell.

**Rule tested:** "the fallback serves the complement of the listed
names." On the tested pairs it holds in the direction measured: listed
→ real JS on two hosts, unlisted → the host's own entry HTML on three.
Stated precisely, the evidence supports: *for the one unlisted name
tested, each host served its own entry document; for the listed `main.*`
tested on `.com` and support, each served real JavaScript.* The strong
form — *every* unlisted name falls back and *every* listed name serves
— is **INFERRED** from DJ's two-name genericity result plus this pass's
three-host unlisted cell; this pass tested one listed name per two
hosts and one unlisted name per three, and does not enumerate.

## 3. Limits (INFERRED where marked)

- One listed name (the `main.*`) per two hosts; `runtime.*`, the
  stylesheet and `browser-warning.js` were extracted but **not fetched**.
  Whether *those* listed names serve real JS/CSS is unmeasured this run.
- `.eu` listed-serving is INFERRED (§2), not OBSERVED.
- One unlisted name. DJ tested two other names on other builds; the
  complement rule is therefore supported at three names total across
  two builds, not enumerated over the name space.
- One source (this pass, one ledger, one author); no strength word is
  used for any cross-host agreement (§2.1). The byte-identity of the
  `.com` and `.eu` entries is stated as a digest equality within this
  run, not as corroboration.
- Both builds moved since DJ/DD (new `main.*`/`runtime.*` names, 2,828 B
  entry vs. 5,518 B). DJ/DD digests are cited as ancestors; no claim is
  made that the older names still behave as recorded then, and this
  pass did not re-fetch them.

## 4. Successors (forced by the cap)

1. **The un-bought `.eu` listed cell** — `GET
   /main.10afe8c8478e59b6.js` on `carelink.medtronic.eu` (1 request) to
   promote the INFERRED above to OBSERVED, or refute it. Blocker: none
   beyond a 1-request budget; it simply did not fit alongside the other
   seven cells.
2. **The other listed names** — `runtime.*` and `styles.*.css` per host
   (the entry lists them; this pass extracted but did not fetch them).
   DJ's own successor asked whether the fallback applies to a host's
   *own* runtime/polyfills names; that question survives, now with the
   current names (`runtime.3c7e52f67cdf58ca.js` clinic,
   `runtime.43612d7b8b03a492.js` support; the builds carry no
   `polyfills.*` script in this run's entry documents).

## Reproduction

`findings-log/2026-12-24-area-ee-entry-assets/probe.sh all` — `GET` only,
`sleep 2.5` inside a per-host `flock` in `/tmp/carelink-hostlocks`,
cap 8 enforced in the harness, ledger `results.jsonl`, extraction
offline. Bodies stay in scratch; the committed artefacts are the name
lists, digests, sizes and content types above.
