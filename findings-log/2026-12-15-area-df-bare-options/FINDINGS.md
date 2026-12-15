# Area DF — the bare `hcp/patients` collection answers `404` to `OPTIONS` on all four hosts (2026-12-15)

**Claim:** #347 · **Date:** 2026-12-15 · **Requests: 4 of a 4 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated empty-body `OPTIONS`, one
source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 4 of a 4 cap.** One cell per host: `OPTIONS /hcp/patients` on
`carelink.medtronic.com`, `carelink.medtronic.eu`,
`carelink-support.medtronic.com` and `carelinkhp.minimed.eu`. No control
request is re-sent; the controls are on the record — AZ's bare collection
`GET 404` on the three clinic hosts, and AQ §5's bare collection `404` on
`carelinkhp`
[source: findings-log/2026-12-06-az-options-family/FINDINGS.md;
source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5].
**Methods used: `OPTIONS` only** — no `GET`, no `POST`, no token, no cookie, no
wordlist. **Delay:** one cell per host, so no same-host inter-request gap exists;
the `≥ 2.5 s` rule is vacuous for this pass (`sleep 2.7` is applied but no two
cells share a host). `results.jsonl` holds 4 rows.

## 1. The cells

| host | method | path | status | bytes | `Allow` | `Content-Type` |
|---|---|---|---:|---:|---|---|
| `carelink.medtronic.com` | OPTIONS | `/hcp/patients` | 404 | 0 | (none) | (none) |
| `carelink.medtronic.eu` | OPTIONS | `/hcp/patients` | 404 | 0 | (none) | (none) |
| `carelink-support.medtronic.com` | OPTIONS | `/hcp/patients` | 404 | 0 | (none) | (none) |
| `carelinkhp.minimed.eu` | OPTIONS | `/hcp/patients` | 404 | 0 | (none) | (none) |

## 2. Result

**NEGATIVE for a bare-collection handler.** All four hosts answer `OPTIONS
/hcp/patients` with **404, 0 B, no `Allow`, no `Content-Type`** — the same shape
as each host's certainly-absent child and as AZ/AQ's bare-collection `GET 404`.
So the bare collection has **no handler for `OPTIONS` either**; it is not a
route with an empty method set, and a `404` on this path carries the same
"no handler" meaning for both methods. The child literals' preflights (`200` +
`Allow`) remain the discriminator of a mounted handler, not the collection root.

## 3. Limits and assumptions (INFERRED)

- Empty-body `OPTIONS` only; whether any method is accepted on the bare
  collection is untested (it has no GET-visible handler).
- One source (this pass); no strength word used across hosts.
- The 404 is a status/bytes/header observation, not a mechanism.

## 4. Successor

**DG — Do the three AQ `404` literals (`getInviteToPersonalTemplate`,
`getInviteToPersonalSubjectPlaceholder`, `sendInviteToPersonal`) also answer
`404` to empty-body `OPTIONS` on all four hosts, or does any carry a mounted
handler the `GET` 404 hid?** What is comparable: AQ recorded `GET 404` on them
on `carelinkhp`; DF measured only the bare collection. Blocker: a bounded
empty-body `OPTIONS` budget (3 × 4 hosts = 12; 16 with an in-run control).
Closes when each cell's status / `Allow` / digest is recorded per host, or a
split is stated. A negative counts. **Assumptions (INFERRED):** that AQ's
literal list is the full 404 class. **Non-duplicate:** AQ measured `GET` on
them; DF measured the bare collection only.
