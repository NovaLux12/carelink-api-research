# Area DH — the header-present `401` on `otc-linking/allowed` carries no `WWW-Authenticate` challenge, and `?arg0=test` does not clear the `400` (2026-12-15)

**Date:** 2026-12-15 · **Verdict:** NEGATIVE on the challenge (2 of 2 hosts: `401` with **no `WWW-Authenticate`, no `Location`**); the parameter check is **not** query-string-satisfiable — `?arg0=test` still answers `400` naming `searchCarePartners.arg0`, and on `.com` it changes the body digest to the `.eu` byte value.

**Claim:** #369 · **Requests: 6 of a 6 cap.**

**Methods used: `GET` only**, one request header `X-System-ID: ProWeb`, no token, no cookie, no patient id, no wordlist: 2 hosts × 3 cells = 6. **Delay:** target spacing `≥ 2.5 s` — `sleep 3.0` inside each per-host `flock`; measured kernel body-mtime floor **3.138 s** across **4 same-host gaps**, **0 gaps under 2.5 s** (`.com` 3.333 s, `.eu` 3.138 s over 2 gaps each).

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 — read-only probe of public hosts.

**Evidence class:** **OBSERVED** (live unauthenticated `GET` with a public header, one source — this pass), except the two cross-pass digest equalities with BA, which are computed facts stated as such. **INFERRED** where marked.

## 0. Accounting, stated before the finding

**Requests: 6 of a 6 cap.** Two hosts × three cells
((a) `otc-linking/allowed`, (b) `care-partner/search`, (c) `care-partner/search?arg0=test`),
nothing else. The cap itemisation was written into `probe.sh` before the first
request. `results.jsonl` holds **6 newline-delimited JSON rows**; full response
headers (every header except `set-cookie`, of which none was sent) are kept in
`headers/` with the per-request edge identifiers (`x-amz-cf-id`, `via`) redacted;
bodies were written to `/tmp`, sha256'd, their parameter names
extracted, and then deleted — **no raw body is in this directory**, so the body
*tests* below cannot be quoted from this pass.

## 1. The cells

| host | cell | query | status | bytes | `Content-Type` | `WWW-Authenticate` | sha256[0:16] | JSON top-level keys |
|---|---|---|---|---:|---|---|---|---|
| `carelink.medtronic.com` | (a) `otc-linking/allowed` | — | **401** | 48 | `application/json` | **(none)** | `247825a426460798` | `error` |
| `carelink.medtronic.com` | (b) `care-partner/search` | — | **400** | 237 | `application/json` | (none) | `c9481609f74aa447` | `validationErrors` |
| `carelink.medtronic.com` | (c) `care-partner/search` | `?arg0=test` | **400** | 237 | `application/json` | (none) | `0a6863f954e81eca` | `validationErrors` |
| `carelink.medtronic.eu` | (a) `otc-linking/allowed` | — | **401** | 48 | `application/json` | **(none)** | `247825a426460798` | `error` |
| `carelink.medtronic.eu` | (b) `care-partner/search` | — | **400** | 237 | `application/json` | (none) | `0a6863f954e81eca` | `validationErrors` |
| `carelink.medtronic.eu` | (c) `care-partner/search` | `?arg0=test` | **400** | 237 | `application/json` | (none) | `0a6863f954e81eca` | `validationErrors` |

Full digests: `247825a42646079838401214de5456d83c4d5bf93ab482c06371e04dd4ea73ad`
(401, both hosts), `c9481609f74aa447b7c6e2534f8ec56615014dc337df060e75cb46547fc9bd83`
(`.com` 400, no query), `0a6863f954e81eca0cb1c2d49110db943c965375e773aa4d49654f1ea41789d8`
(`.eu` 400, no query; and both hosts' 400 with `?arg0=test`).

The two no-query digests are **byte-identical to BA's recorded values**
(`c9481609f74aa447…` on `.com`, `0a6863f954e81eca…` on `.eu`), ten days later
[source: findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md].
So BA's description of those bodies — a two-entry `validationErrors` list naming
`searchCarePartners.arg2` and `searchCarePartners.arg0`, each `"must not be
null"`, in opposite order per deployment — applies verbatim to the cells
measured here; this pass extracted the same two parameter names from its own
copies before deleting them.

## 2. Result

**(a) NEGATIVE for a challenge.** The header-present `401` on
`otc-linking/allowed` is a **48 B `application/json` body with an `error` key
and no `WWW-Authenticate` and no `Location`** — on both hosts, with the same
body digest. Nothing in the response advertises a scheme or a realm, so **a
client cannot derive the required authentication scheme from this 401**
(INFERRED consequence of the observed absence). The only scheme vocabulary on
the response is the CORS declaration
`access-control-allow-headers: X-System-ID, Content-Type, authorization`, which
names `authorization` as an allowed *request* header — a browser-side
declaration, **not** a challenge, and not evidence of a particular scheme
[source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/headers/dh-com-a-otc-allowed.h].

**(b) and (c) — the `400` is stable, and the parameter is not query-satisfiable.**
The no-query `400` reproduces BA byte-for-byte on both hosts. Supplying
`?arg0=test` **does not** clear `arg0` from the validation list: the body still
names `searchCarePartners.arg0` **and** `searchCarePartners.arg2`, still
`237 B`, still `400`, still `application/json`. So the two named parameters are
not bound from the query string by this route, and the parameter check is not a
query-parameter check.

**One split, stated rather than smoothed:** on `.com` the `?arg0=test` body's
digest is `0a6863f954e81eca…` — **the same bytes the `.eu` deployment returns
without a query** — while on `.eu` the query changes nothing. So the `.com`
deployment produced two byte-variants of a 237 B body whose field set is
identical, and the parameter-bearing request got the variant `.eu` always
returns. **What differs between the two 237 B variants is not established by
this pass**: only digests and the extracted parameter names were retained, the
bodies were deleted, and the 6-request cap is spent. Entry ordering (BA's
INFERRED note) is *a* candidate; a value echoed into the body is another; the
two are indistinguishable from a digest alone.

## 3. Limits and assumptions (INFERRED)

- **No `Authorization` header was sent**, valid or invalid, so whether the 401
  is triggered by *absence* of a token rather than by its *invalidity* is
  untested; `X-System-ID: ProWeb` alone lifts the anonymous `412` and lands on
  this 401, which is what DA inferred and what this pass re-observed.
- **`WWW-Authenticate` absence is a header observation**, not proof that no
  challenge can ever be sent (a differently shaped request might carry one).
- **All six cells carry `x-cache: Error from cloudfront`**, so these are
  error-path responses through the edge; that does not affect the header set
  recorded, which came from the same response.
- **One source (this pass).** "Reproduces BA" is stated as byte equality of a
  digest against a cited committed value; under `AGENTS.md` §2.1 that is one
  measurement today plus one ten days ago by a different pass in the same
  repo — no `independently corroborated` wording is used, and none is claimed.
- The 400/401 are status-and-body observations; no handler, validator or
  authoriser was read.

## 4. Successor

**What do the four JSON bodies actually say — the 48 B `error` object's text,
and what distinguishes the two 237 B `validationErrors` variants (.com vs .eu,
and .com with vs without `?arg0=test`)?** What is comparable: this pass pinned
their statuses, byte counts and digests, and the two `searchCarePartners` field
names, but deleted every body after digesting and spent its cap, so the
ordering-vs-echo question in §2 is open and BA's ordering note remains
INFERRED. Blocker: a bounded `GET` budget with `X-System-ID` on one host —
3 cells (401 `allowed`, 400 `search` bare, 400 `search?arg0=test`) with bodies
kept long enough to diff, ~600 B total, 3 requests; 6 to repeat on `.eu`.
Closes when the four bodies' text is recorded (parameter order and any echoed
value) and the `.com` variant flip is either explained or explicitly left open.
**Assumptions (INFERRED):** that the two 237 B variants differ only in entry
order or an echoed value, not in field set — this pass showed the field set is
identical. **Non-duplicate:** BA measured status/bytes/digest; this pass added
the challenge headers and the parameter-bearing cell; no pass has read the body
text.
