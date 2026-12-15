# Area DJ — is the support asset-path HTML fallback generic across asset paths? (2026-12-15)

**Date:** 2026-12-15 · **Verdict:** **POSITIVE on the question, with a correction to
how DD stated it** — the 5,518 B `text/html` fallback is generic across asset
paths, but it is **not a support property**: it appears on **all three hosts**,
whichever host lacks that build's bundle. `.com` and `.eu` returned the same
5,518 B HTML document (`0f2c5f62…`) for **both** candidate paths, while support
served one of them as real JavaScript (3,410,666 B) and fell back only on the
other (`f637c8d0…`).

**Claim:** #371 · **Requests: 8 of a 8 cap.**

**Methods used: `GET` only** — no `OPTIONS`, no `POST`, no token, no cookie, no
patient id, no request header beyond the user agent. **Delay:** the `≥ 2.5 s`
same-host floor is met by `sleep 2.7` inside a per-host `flock`; kernel body-mtime
floors **8.862 s** (`.com`), **9.419 s** (`.eu`), **6.100 s** (support), every
same-host gap `≥ 6.100 s`, 0 gaps under 2.5 s on that clock. `results.jsonl` holds
8 rows.

**Authorisation basis:** owner's standing instruction for autonomous run 2,
2026-12-15.

**Evidence class: OBSERVED** (fresh unauthenticated `GET`, one source — this pass).
**INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** 2 asset paths × 3 hosts = 6 cells, plus 2 in-run
`200`-page controls (`/hcp/configuration/public/pow.crm.settings` on `.com` and
support) = 8. The controls are in-run on purpose: DD's page cells are a different
capture, and a page cell here proves the fallback distinction is *path*-scoped
rather than an artefact of the whole host going HTML. Row bodies went to the
scratch `$TMPDIR`; nothing raw is stored in this directory.

## 1. The cells — status / bytes / content-type / ACAH / POP / CSP·XCTO·HSTS

| seq | host | path | status | bytes | Content-Type | ACAH | POP | CSP / XCTO / HSTS |
|---:|---|---|---:|---:|---|---|---|---|
| 1 | `.com` | `/main.759cddab23085086.js` | 200 | **5,518** | `text/html; charset=UTF-8` | long | `LHR86-P3` | no / no / no |
| 4 | `.com` | `/main.6595daf83bd6d4b1.js` | 200 | **5,518** | `text/html; charset=UTF-8` | long | `LHR86-P3` | no / no / no |
| 2 | `.eu` | `/main.759cddab23085086.js` | 200 | **5,518** | `text/html; charset=UTF-8` | long | `LHR3-P4` | no / no / no |
| 5 | `.eu` | `/main.6595daf83bd6d4b1.js` | 200 | **5,518** | `text/html; charset=UTF-8` | long | `LHR3-P4` | no / no / no |
| 3 | support | `/main.759cddab23085086.js` | 200 | **3,410,666** | `application/javascript` | **short** | `LHR61-P7` | no / no / no |
| 6 | support | `/main.6595daf83bd6d4b1.js` | 200 | **5,518** | `text/html; charset=UTF-8` | **short** | `LHR61-P7` | no / no / no |
| 7 | `.com` | `/hcp/configuration/public/pow.crm.settings` *(control)* | 200 | 97 | `application/octet-stream` | long | `LHR86-P3` | **yes / yes / yes** |
| 8 | support | `/hcp/configuration/public/pow.crm.settings` *(control)* | 200 | 97 | `application/octet-stream` | **short** | `LHR61-P7` | no / no / no |

Bodies:

| cells | bytes | sha256 | reading |
|---|---:|---|---|
| 1, 2, 4, 5 (`.com` + `.eu`, both paths) | 5,518 | `0f2c5f6257a6fc6a…` | the **clinic-build** SPA entry document |
| 6 (support, `6595daf…`) | 5,518 | `f637c8d0cd4ec6bc…` | the **support-build** SPA entry document |
| 3 (support, `759cddab…`) | 3,410,666 | `a054555a0f22176e…` | a real bundle — support's own build |
| 7, 8 (both controls) | 97 | `370e3bba0d28c540…` | `pow.crm.settings`, byte-identical across the two hosts |

## 2. Result

**POSITIVE — the fallback is generic; the support-only framing is not.** Neither
field reports `404` or `application/javascript` for a path the host does not
have: both `.com` and `.eu` answered **both** candidate paths with 5,518 B of
`text/html`, and support answered one path that way. So the HTML fallback is a
**prefix/unknown-path rule at the asset root on all three hosts**, not a
support-only response — the same rule docs/09 already records for apex paths on
four hosts, now measured on two content-hashed asset names.

**The real per-host fact is which build each host ships, not which host falls
back.** From this pass plus the committed corpus, each host has exactly one real
main bundle and falls back on every other name:

- support → `main.759cddab23085086.js` real (`application/javascript`, 3,410,666 B,
  `a054555a…`), which is what support's own entry document names
  [source: findings-log/2026-10-12-area-a-clinic-portal-region/headers/carelink-support-medtronic-com-asset.b].
  That body and digest reproduce area G's committed record exactly
  [source: findings-log/2026-10-13-area-g-device-tables/results.jsonl seq 6].
- `.com` and `.eu` → do **not** have `759cddab…` or `6595daf…`; both fall back.
  DD already measured `.com`/`.eu` serving `main.fb5f8cb7eb60c4d5.js` as real
  JavaScript, so `fb5f8cb…` is the `.com`/`.eu` build
  [source: findings-log/2026-12-15-area-dd-fresh-envelope/FINDINGS.md §1].
- `main.6595daf83bd6d4b1.js` is the **patient** build
  (`carelink.minimed.eu`), which is why **no** clinic host has it
  [source: findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md].

**Two committed heads already showed this and were not read as such.** Area A's
2026-10-12 capture recorded `.eu` `/main.759cddab23085086.js` as `200`
`content-type: text/html` with the long ACAH — the exact cell this pass
re-measures two months later, with the same shape and now with the digest
[source: findings-log/2026-10-12-area-a-clinic-portal-region/headers/carelink-medtronic-eu-asset.h];
and support's fallback body digest equals the digest of its own entry document
(`f637c8d0…`), so the fallout body **is** the SPA document, digest for digest.

**Shape result — the two axes stay independent and are path-joint.** On all six
asset/fallback cells CSP/XCTO/HSTS are **absent** regardless of content type; ACAH
is host-constant (long `.com`/`.eu`, short support) and POP is host-constant and
path/status-independent (`LHR86-P3` / `LHR3-P4` / `LHR61-P7`), reproducing DD's
host split on two new paths and support's first *real JavaScript* cell. The in-run
controls are the discriminator: on `.com` the same host serves CSP/XCTO/HSTS at
`/hcp/…` and omits them at the asset root, so the omission follows the path, not
the host; on support the page control omits them too. Support's control body is
byte-identical to `.com`'s (97 B, `370e3bba…`) while its headers are not — the
same body/header cross-cut DI records for `cua.crm.settings`.

**Correction to DD, stated rather than smoothed over.** DD §2 concluded from
`.com`/`.eu` JS at `fb5f8cb…` and support HTML at the same path that "support
therefore has no equivalent asset response at this path". The observation was
right for that path; the generalisation is not — support **does** serve a real
bundle (its own, `759cddab…`), and `.com`/`.eu` fall back at *other* names. The
mechanism is per-host build identity, not a missing support asset root.

**INFERRED:** that the fallback is served by a catch-all at the document root
(every non-existent asset name yields the entry document). This pass shows three
names on `(host, name)` pairs that the corpus expects to be absent; it does not
enumerate.

## 3. Limits and assumptions (INFERRED)

- `GET` only; no `OPTIONS`/`POST`, no token or patient data.
- One source (this pass); no strength word. The area-A head and area-G row cited
  above are the *same* measurement's ancestors, not independent corroboration.
- Two asset names, three hosts, one control path per two hosts.
- POP is an edge association and could differ for a requester outside this corpus.
- Browser effect unobserved: absence of CSP/XCTO/HSTS is recorded as presence, not
  as an exercised violation (DD's negative stands).

## 4. Successor

**Does the "one real bundle per host, entry document for every other asset name"
rule hold for the *other* content-hashed names those entry documents declare
(`runtime.0c0212e340fbafc0.js`, `polyfills.e98da8d5da636e6e.js`), i.e. is the
fallback also applied to a host's *own* build's runtime/polyfills chunks or only
to main bundles?** What is comparable: DD measured one main path; DJ measured two
main paths on three hosts. Blocker: a bounded `GET` budget (2 names × 3 hosts = 6;
8 with a page control). Closes when each name's status / bytes / digest /
content-type is recorded per host. A negative counts. **Assumptions (INFERRED):**
that the fallback is a root-level catch-all rather than a `main.*` rule.
**Non-duplicate:** DD measured one asset path; DJ measured two more and found the
fallback on `.com`/`.eu` too.

## Correction (2026-12-15)

`results.jsonl` was rewritten in place to replace each row's `x-amz-cf-id` value with `(redacted-edge-request-id)` so the ledger matches the other prose runs' redaction; status, byte count, sha256, content type and timing values are unchanged.
