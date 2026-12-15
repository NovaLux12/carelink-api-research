# Area BW — `Allow: POST, OPTIONS` reproduces on all three clinic hosts for `addPatient` and `linkPatient` (2026-12-15)

**Claim:** #326 · **Date:** 2026-12-15 · **Requests: 12 of a 12 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated empty-body `OPTIONS`, one
source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 12 of a 12 cap.** Per host (3 hosts): positive control
`OPTIONS /hcp/patients/getPatient`, negative control
`OPTIONS /hcp/patients/zz-bw3-absent-3141` (both first), then the two subjects
`OPTIONS /hcp/patients/addPatient` and `OPTIONS /hcp/patients/linkPatient`.
Empty-body `OPTIONS` only: no `GET`, no `POST`, no token, no patient id, no
wordlist. **Methods used: `OPTIONS` only.** **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside the per-host `flock`; kernel body-mtime floor **2.815 s** (`carelink.medtronic.eu`),
**2.856 s** (`carelink.medtronic.com`), **2.866 s**
(`carelink-support.medtronic.com`) over 3 gaps each, **0 gaps under 2.5 s**.
`results.jsonl` holds 12 rows.

## 1. The cells

| seq | host | request | role | status | bytes | Content-Type | Allow | body sha256 |
|---:|---|---|---|---:|---:|---|---|---|
| 1 | `carelink.medtronic.com` | `OPTIONS` `/hcp/patients/getPatient` | CONTROL-1 positive | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 2 | `carelink.medtronic.com` | `OPTIONS` `/hcp/patients/zz-bw3-absent-3141` | CONTROL-2 absent | 404 | 0 | (none) | (none) | — |
| 3 | `carelink.medtronic.com` | `OPTIONS` `/hcp/patients/addPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 4 | `carelink.medtronic.com` | `OPTIONS` `/hcp/patients/linkPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 5 | `carelink.medtronic.eu` | `OPTIONS` `/hcp/patients/getPatient` | CONTROL-1 positive | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 6 | `carelink.medtronic.eu` | `OPTIONS` `/hcp/patients/zz-bw3-absent-3141` | CONTROL-2 absent | 404 | 0 | (none) | (none) | — |
| 7 | `carelink.medtronic.eu` | `OPTIONS` `/hcp/patients/addPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 8 | `carelink.medtronic.eu` | `OPTIONS` `/hcp/patients/linkPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 9 | `carelink-support.medtronic.com` | `OPTIONS` `/hcp/patients/getPatient` | CONTROL-1 positive | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 10 | `carelink-support.medtronic.com` | `OPTIONS` `/hcp/patients/zz-bw3-absent-3141` | CONTROL-2 absent | 404 | 0 | (none) | (none) | — |
| 11 | `carelink-support.medtronic.com` | `OPTIONS` `/hcp/patients/addPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |
| 12 | `carelink-support.medtronic.com` | `OPTIONS` `/hcp/patients/linkPatient` | SUBJECT | 200 | 13 | text/plain;charset=UTF-8 | POST, OPTIONS | `16f1efa415bfdd7a…` |

## 2. Result

Both subjects answer **200 + `Allow: POST, OPTIONS`, 13 B, one digest**
(`16f1efa415bfdd7a…`) on all three hosts, identical to `getPatient`; the
fabricated absent child answers a real 404 (0 B, no `Content-Type`) on each
host in the same run with the controls first. The value is therefore
**family-wide for the sampled literals** (`getPatient`, `addPatient`,
`linkPatient`) across `carelink.medtronic.com`, `carelink.medtronic.eu` and
`carelink-support.medtronic.com`. Area AZ's single-literal result generalises
to two of the 16 other AQ POST-only literals, and AQ's `carelinkhp` value
[source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5]
is reproduced on the three other clinic hosts.

## 3. Limits and assumptions (INFERRED)

- Three literals out of 17 AQ POST-only literals; the other 14 are not measured.
- Only empty-body `OPTIONS` was sent; the value's consistency does not prove
  the routes accept anonymous `POST` (not tested, out of scope).
- `carelinkhp.minimed.eu` was not re-probed (AQ owns it).
- One source (this pass); no strength word is used for cross-host agreement.

## 4. Successor

**CV — Do the remaining 14 AQ POST-only `hcp/patients/` literals answer
`200 + Allow: POST, OPTIONS`, 13 B, the same digest on
`carelink.medtronic.com`/`.eu`/`carelink-support`, and does `carelinkhp` carry
the same digest?** What is comparable: BW measured three literals (controls plus
`addPatient`, `linkPatient`). Blocker: a bounded empty-body `OPTIONS` budget
(14 × 4 hosts = 56). Closes when every remaining literal's status/`Allow`/digest
is recorded per host against the same controls, or any split is stated per cell.
A negative counts. **Assumptions (INFERRED):** that AQ's committed literal list
is the full route set and the other hosts use the same handler layer.
**Non-duplicate:** AZ measured `getPatient`; BW measured two further literals on
three hosts; neither covers the remaining 14.
