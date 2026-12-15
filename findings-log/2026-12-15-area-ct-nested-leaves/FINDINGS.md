# Area CT — `otc-linking/code/sms/send` matches the 405 + `Allow: POST, OPTIONS` class on both hosts; `otc-linking/allowed` and `care-partner/search` answer 412 (header-gated), not 405 (2026-12-15)

**Claim:** #335 · **Date:** 2026-12-15 · **Requests: 12 of a 14 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live anonymous GETs, one source — this pass).

## 0. Accounting

**Requests: 12 of a 14 cap.** Two hosts (`carelink.medtronic.eu`,
`carelink-support.medtronic.com`) × 6 cells: positive control, two absence
controls, three committed literals. GET only; no token, no cookie, no wordlist.
**Methods used: `GET` only.** **Delay:** the `≥ 2.5 s` same-host floor is met by
`sleep 2.7` inside the per-host `flock`; kernel body-mtime floors **2.79 s**
(`.eu`, 5 gaps) and **2.86 s** (support, 5 gaps), **0 gaps under 2.5 s**.
`results.jsonl` holds 12 rows.

## 1. The cells

Per host, in order — the same rows on both hosts:

| cell | path | status | bytes | `Allow` | `Content-Type` |
|---|---|---:|---:|---|---|
| positive control | `/hcp/patients/otc-linking/code/email/send` | 405 | 0 | `POST, OPTIONS` | none |
| absence, depth 4 | `/hcp/patients/otc-linking/code/zz-ct-absent-4173` | 404 | 0 | none | none |
| absence, depth 2 | `/hcp/patients/otc-linking/zz-ct-absent-d2` | 404 | 0 | none | none |
| literal (depth 4) | `/hcp/patients/otc-linking/code/sms/send` | **405** | 0 | **`POST, OPTIONS`** | none |
| literal (depth 2) | `/hcp/patients/otc-linking/allowed` | **412** | 0 | none | none |
| literal (depth 2) | `/hcp/patients/care-partner/search` | **412** | 0 | none | none |

Both absence controls are real 404s (0 B, no `Content-Type`) and both positive
controls reproduce the recorded `405 + Allow: POST, OPTIONS`.

## 2. Result

**The 404/405 split does not extend uniformly to the other nested literals.**
The depth-4 leaf `otc-linking/code/sms/send` matches the recorded email leaf
exactly — `405`, `Allow: POST, OPTIONS`, 0 B, no `Content-Type` — so the two
`.../code/.../send` leaves are the same route class on both hosts. The two
depth-2 literals `otc-linking/allowed` and `care-partner/search` answer
**`412`, 0 B** on both hosts: the same status area AQ recorded for them on
`carelinkhp.minimed.eu`, i.e. they are routed but behind the `X-System-ID`
header gate, not GET-405 leaves. (In this pass the 405 responses carry a
0-byte body, not 13 bytes.) A per-literal split therefore exists, but it is
405-vs-412 across route families, not a uniform 405 class for every nested
literal.

## 3. Limits and assumptions (INFERRED)

- One run, two hosts, GET only; `carelinkhp.minimed.eu` was not re-measured
  (AQ's committed 405/412 rows are the comparator). No header was sent, so the
  412 rows are untested for success. No POST was attempted on the POST-only
  leaves.
- That the committed literals are still mounted is shown by the 405/412 statuses
  (both prove routing); the absence controls carry the 404 contrast.
- One source; no strength word is used.

## 4. Successor

**DA — Does `X-System-ID: ProWeb` alone lift the 412 on `otc-linking/allowed`
and `care-partner/search` on `carelink.medtronic.eu` and
`carelink-support.medtronic.com` — and what status and body does a
header-present GET return?** What is comparable: CT measured the anonymous GET
as 412 on both hosts; the earlier deployments pass recorded 200s on other
`/hcp/configuration/public/` keys with `X-System-ID: ProWeb`, while AS/BA's
200/18 B rows on these two literals were empty-body **OPTIONS** preflights
(Allow: HEAD, GET, OPTIONS), not GETs. Blocker: a bounded GET budget (4 cells
with the header; no POST). Closes when the header-present status, bytes and
digest are recorded per host, or the gate is shown to need more than that
header. **Assumptions (INFERRED):** that the header gate on these two routes is
the same `X-System-ID` gate as on the config keys, and that the gate is
unchanged. **Non-duplicate:** AQ measured the leaf set on `carelinkhp` only;
BT controlled `email/send` at depth 4 on two hosts; CT scored the three literals
anonymously on two hosts; DA is the header-present GET follow-up.
