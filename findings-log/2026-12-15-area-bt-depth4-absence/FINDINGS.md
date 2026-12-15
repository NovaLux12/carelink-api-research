# Area BT — an absent depth-4 sibling under `hcp/patients/otc-linking/code/` answers `404`, and the recorded `email/send` leaf answers `405 + Allow: POST, OPTIONS` on both hosts (2026-12-15)

**Claim:** #324 · **Date:** 2026-12-15 · **Requests: 4 of a 4 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated GETs, one source — this pass).
No PUBLISHED vendor claim. **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 4 of a 4 cap.** Four anonymous `GET`s: two hosts × (one fabricated
absent depth-4 sibling + one recorded leaf). No token, no cookie, no
`OPTIONS`, no `POST`, no DNS lookup, no wordlist. **Methods used: `GET` only.**
**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside the per-host `flock`; kernel body-mtime floor
**2.813 s** (`carelink.medtronic.eu`) and **3.031 s**
(`carelink-support.medtronic.com`) over 1 gap each, **0 gaps under 2.5 s**.
`results.jsonl` holds 4 rows.

## 1. The cells

| seq | host | request | role | status | bytes | Content-Type | Allow | body sha256 |
|---:|---|---|---|---:|---:|---|---|---|
| 1 | `carelink.medtronic.eu` | `GET` `/hcp/patients/otc-linking/code/zz-bt-absent-3141` | SUBJECT absent depth-4 sibling | 404 | 0 | (none) | (none) | — |
| 2 | `carelink.medtronic.eu` | `GET` `/hcp/patients/otc-linking/code/email/send` | POSITIVE recorded leaf | 405 | 0 | (none) | POST, OPTIONS | — |
| 3 | `carelink-support.medtronic.com` | `GET` `/hcp/patients/otc-linking/code/zz-bt-absent-3141` | SUBJECT absent depth-4 sibling | 404 | 0 | (none) | (none) | — |
| 4 | `carelink-support.medtronic.com` | `GET` `/hcp/patients/otc-linking/code/email/send` | POSITIVE recorded leaf | 405 | 0 | (none) | POST, OPTIONS | — |

The fabricated sibling `zz-bt-absent-3141` is 0 hits in the committed tree
before this pass; the leaf's path is the exact literal AQ committed
[source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/results.jsonl].

## 2. Result

On both hosts the absent depth-4 sibling answers **404, 0 B, no
`Content-Type`**, and the recorded leaf in the same run answers **405 +
`Allow: POST, OPTIONS`**. `Allow: POST, OPTIONS` therefore discriminates a
registered route at depth 4 on this deployment, and AQ's per-route reading of
the nested leaf is controlled **at its own depth** — the correction shape area
AL applied under `/hcp/configuration/` does not apply here. The depth-2 absence
result of area BC is extended to depth 4
[source: findings-log/2026-12-06-area-bc-patients-depth2/FINDINGS.md].

## 3. Limits and assumptions (INFERRED)

- Two hosts, one leaf, one fabricated sibling. The other nested leaf
  (`otc-linking/code/sms/send`), the other hosts and other depths are not
  measured.
- The 404 was checked against the same-run 405 leaf, not against a separate
  known-absent depth-4 control (none is recorded). The fabricated name is
  hyphenated and numeric-suffixed like the repo's other absent controls.
- One source (this pass); no strength word is used.

## 4. Successor

**CT — Do the other deeply nested `hcp/patients/` leaves (`otc-linking/code/sms/send`,
`otc-linking/allowed`, `care-partner/search`) match the 404/405 split at their own
depth on both hosts — and is the `405 + Allow: POST, OPTIONS` value identical
across them?** What is comparable: BT controlled `email/send` only. Blocker: a
request budget — a bounded GET sweep of the committed route literals, ≥2.5 s
inside the per-host lock. Closes when each literal's status and `Allow` are
recorded per host against the same-run absence control. A negative counts.
**Assumptions (INFERRED):** that the committed literals are still mounted.
**Non-duplicate:** AQ measured the literals on `carelinkhp` only at unowned
depth; BT controls one leaf at depth 4 on two hosts; this asks whether the
other nested literals behave the same at their own depth.
