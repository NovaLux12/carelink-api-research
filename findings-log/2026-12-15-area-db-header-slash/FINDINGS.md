# Area DB — header-present deeper pages are slash-insensitive on both hosts (2026-12-15)

**Claim:** #348 · **Date:** 2026-12-15 · **Requests: 8 of a 8 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated `GET` with a documented
public header, one source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** Two header-gated deeper keys × bare/slashed forms ×
two hosts = 8 cells, sent with `X-System-ID: ProWeb` (no token, no cookie, no
patient id). Controls are cited, not re-sent: CU's anonymous 412 on both forms
and both hosts, and its bare/slashed `pow.crm.settings` 200 pair
[source: findings-log/2026-12-15-area-cu-live-slash/FINDINGS.md]. **Methods used:
`GET` only.** **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7`
inside each per-host `flock`; `results.jsonl` holds 8 rows.

## 1. The cells

| host | path | status | bytes | body sha256 |
|---|---|---:|---:|---|
| `carelink.medtronic.eu` | `/hcp/configuration/public/cua.crm.settings` | 200 | 104 | `3e412c661cd95010…` |
| `carelink.medtronic.eu` | `/hcp/configuration/public/cua.crm.settings/` | 200 | 104 | `3e412c661cd95010…` |
| `carelink.medtronic.eu` | `/hcp/configuration/public/logbook.supported.entry.types` | 200 | 226 | `44eabb0f401db765…` |
| `carelink.medtronic.eu` | `/hcp/configuration/public/logbook.supported.entry.types/` | 200 | 226 | `44eabb0f401db765…` |
| `carelink-support.medtronic.com` | `/hcp/configuration/public/cua.crm.settings` | 200 | 105 | `f197d88e13ff2dc6…` |
| `carelink-support.medtronic.com` | `/hcp/configuration/public/cua.crm.settings/` | 200 | 105 | `f197d88e13ff2dc6…` |
| `carelink-support.medtronic.com` | `/hcp/configuration/public/logbook.supported.entry.types` | 200 | 226 | `44eabb0f401db765…` |
| `carelink-support.medtronic.com` | `/hcp/configuration/public/logbook.supported.entry.types/` | 200 | 226 | `44eabb0f401db765…` |

## 2. Result

**POSITIVE on both questions.** With the documented header, every one of the
eight cells answers **200**, and each bare/slashed pair is byte-identical on its
host (`cua.crm.settings`: 104 B on `.eu`, 105 B on support — the known one-byte
host split; `logbook.supported.entry.types`: 226 B and the **same digest on all
four cells**, including across hosts). So the slash-insensitivity CU found on
the anonymous `pow.crm.settings` page also holds for the two header-gated deeper
pages, and the `/hcp`-root 200-vs-404 asymmetry does not recur at this depth
with the header present. `cua.crm.settings` keeps a host-specific byte count
(104 vs 105) while `logbook.supported.entry.types` does not.

**INFERRED:** the byte split is a per-host document difference (the same shape
as the 96/97 `pow.crm.settings` split), not a serialisation artefact; and the
header is what changes the 412 to 200, as CU recorded the same pairs as 412
without it. Neither is proven by this pass.

## 3. Limits and assumptions (INFERRED)

- `GET` with one documented header only; no token, cookie or patient id; no
  `POST`.
- One source (this pass); no strength word used.
- Only two deeper keys and two hosts; `.com` and `carelinkhp` are untested.
- Header presence is association, not a mechanism.

## 4. Successor

**DI — Do the same two header-present deeper pairs stay slash-insensitive on
`carelink.medtronic.com` and `carelinkhp.minimed.eu`, and does the
`logbook.supported.entry.types` digest remain identical on all four hosts?**
What is comparable: DB measured `.eu` and support only. Blocker: a bounded
`GET` budget with the header (2 host × 2 keys × 2 forms = 8). Closes when each
cell's status / bytes / digest is recorded, or a split is stated. A negative
counts. **Assumptions (INFERRED):** that the header gate is the same on the two
untested hosts. **Non-duplicate:** CU measured the anonymous pair; DB measured
two gated keys on two hosts.
