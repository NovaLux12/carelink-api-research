# Area EC — the four 237 B `400` bodies are one two-entry envelope in two deployment orders, the `401` error is `InvalidToken`/`AUTH`, and the DH `.com` query-variant flip did not reproduce (2026-12-24)

**Date:** 2026-12-24 · **Verdict:** **POSITIVE on the texts, NEGATIVE on the flip.** The four `400` cells carry **two distinct 237 B bodies** — `.com` (`c9481609…`, `searchCarePartners.arg2` first) and `.eu` (`0a6863f9…`, `arg0` first) — and the `.com` `?arg0=test` cell is **byte-identical to `.com` bare**, not to `.eu`, so the digest flip DH recorded did **not** reproduce. The `401` error string is **`InvalidToken` / `AUTH`**.

**Claim:** #406 · **Requests: 6 of a 6 cap.**

**Methods used: `GET` only**, one documented public client header (`X-System-ID: ProWeb`), no token, no cookie, no patient id, no `POST`/`OPTIONS`. **Delay:** `≥ 2.5 s` same-host — `sleep 2.5` inside a per-host `flock` under `/tmp/carelink-hostlocks`; kernel body-mtime floors **2.658 s** (`.com`, 3 gaps) and **2.599 s** (`.eu`, 1 gap), **0 gaps under 2.5 s** over 4 same-host gaps. `results.jsonl` holds 6 rows.

**Authorisation basis:** unauthenticated `GET` with the header; `X-System-ID: ProWeb` is a published public client header, not a credential. No authentication was attempted and none is implied.

**Evidence class:** **OBSERVED** (live unauthenticated `GET`, one source — this pass), except the byte-equality against BA's committed bodies, which is a computed fact stated as such. **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 6 of a 6 cap.** Controls first per host (1 certainly-absent child each), then subjects: `.com` bare + `?arg0=test` + `401` (3), `.eu` bare (1) — 2 controls + 4 subjects = 6. The cap itemisation was written into `probe.sh` before the first request. Row bodies were written to scratch under `$TMPDIR` and are pending purge (below); only status / bytes / digest / extracted vendor error strings / kept headers are recorded here. The vendor error strings quoted below are the lane subject (`docs/11` area EC) and are already partially quoted in the DH/BA logs; no credential, internal hostname or patient data appears anywhere in this log.

## 1. The cells

| seq | host | cell | status | bytes | `Content-Type` | sha256[0:16] |
|---:|---|---|---:|---|---|---|
| 1 | `carelink.medtronic.com` | CONTROL `zz-ec-absent-4066` | 404 | 0 | (none) | — |
| 2 | `carelink.medtronic.com` | `care-partner/search` | **400** | 237 | `application/json` | `c9481609f74aa447` |
| 3 | `carelink.medtronic.com` | `care-partner/search?arg0=test` | **400** | 237 | `application/json` | `c9481609f74aa447` |
| 4 | `carelink.medtronic.com` | `otc-linking/allowed` | **401** | 48 | `application/json` | `247825a426460798` |
| 5 | `carelink.medtronic.eu` | CONTROL `zz-ec-absent-4066` | 404 | 0 | (none) | — |
| 6 | `carelink.medtronic.eu` | `care-partner/search` | **400** | 237 | `application/json` | `0a6863f954e81eca` |

Full digests are in `results.jsonl` (`body_sha256`): `c9481609f74aa447…` (`.com` 400, both cells), `0a6863f954e81eca…` (`.eu` 400), `247825a426460798…` (401). Every cell carried `X-System-ID: ProWeb`; no `WWW-Authenticate` was present on the `401` (see DH §1, re-observed here via the kept headers).

## 2. Result

**The four 237 B `400` texts are two bodies, not four.** Both entries in both variants read `\"message\": \"must not be null\"` with `\"params\": null`; only the entry order moves:

- `.com` (seq 2, 3): `searchCarePartners.arg2` first, `searchCarePartners.arg0` second — digest `c9481609…`, 237 B.
- `.eu` (seq 6): `searchCarePartners.arg0` first, `searchCarePartners.arg2` second — digest `0a6863f9…`, 237 B.

`cmp` in scratch: `.com` bare vs `.com?arg0=test` **byte-identical**; `.com` vs `.eu` differ at bytes 67 and 171 only (the `arg2`/`arg0` tails swap) — offsets re-derivable from BA's committed bodies, whose digests equal EC's (`headers/com-cps-with.b` / `headers/eu-cps-with.b`, 2026-12-05). Both variants are **byte-identical to BA's committed 2026-12-05 bodies** `headers/com-cps-with.b` and `headers/eu-cps-with.b` respectively (`cmp` clean, sha256 equal) — a computed equality against a cited committed value, stated as such.

**The 401 error string is `InvalidToken` / `AUTH`.** Seq 4 body (48 B, `application/json`, digest `247825a4…`): `{"error":{"type":"InvalidToken","group":"AUTH"}}`. The string names no scheme, realm or required credential; it is consistent with DH's observation that the `401` carries no `WWW-Authenticate` challenge [source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/FINDINGS.md §1–§2].

**The `.com` digest flip did not reproduce — and so has no stable explanation to give.** DH recorded `.com?arg0=test` at `0a6863f9…` (the `.eu` byte value) while `.com` bare was `c9481609…` [source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/FINDINGS.md §1]. Here `.com?arg0=test` is `c9481609…`, identical to `.com` bare. **What differs between the two 237 B variants is established; what DH's one flip means is not.** The order difference is a per-deployment serialisation (INFERRED, BA's reading, still labelled INFERRED); whether DH's flipped cell was a deployment transient, a cache/edge artefact, or a one-off serialisation choice is **untested** — this pass has exactly one `?arg0=test` cell per host and spends no further budget on it. No strength word is used: DH + EC are one repository, one source stated twice (`AGENTS.md` §2.1).

## 3. Limits and assumptions (INFERRED)

- **One `?arg0=test` cell per host.** The non-reproduction is one observation against DH's one observation; neither is a rate. A negative here counts as "not reproduced on 2026-12-24", nothing stronger.
- **No `Authorization` header was sent**, valid or invalid; whether the `401` is absence- vs invalidity-triggered is untested (DH's limit, unchanged).
- **Scratch bodies pending purge.** The four subject bodies (~600 B total) are in `$TMPDIR/bodies-EC-406/`; the `--purge` step was blocked by the approval channel at write time and is recorded as pending, not done. The ledger's digests and extracted strings are sufficient to re-derive every claim above without them.
- One source (this pass); no strength word used. The BA byte-equality is a digest comparison against a committed file, not a second measurement of vendor behaviour today.

## 4. Successor

**Is the `validationErrors` entry order stable per deployment across time, or does it flip unobserved — and does `?arg0=test` ever move it?** What is comparable: BA (2026-12-05) and EC (2026-12-24) both read `.com` = arg2-first / `.eu` = arg0-first; DH (2026-12-15) read one `.com?arg0=test` cell as arg0-first. Blocker: a bounded `GET` budget with the header (2 hosts × {bare, `?arg0=test`} = 4, repeated on a later date). Closes when each cell's order is recorded on ≥2 dates or a flip is observed and dated. **Assumptions (INFERRED):** that order is a serialisation choice rather than validator output. **Non-duplicate:** BA measured statuses/digests and named the order; DH added the header/challenge cells; EC reads the texts and tests the flip.
