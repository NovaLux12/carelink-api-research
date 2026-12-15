# Area DI — do the two header-present deeper slash pairs hold on `carelink.medtronic.com` and `carelinkhp.minimed.eu`? (2026-12-15)

**Date:** 2026-12-15 · **Verdict:** **POSITIVE** — all eight cells answer `200` with
`X-System-ID: ProWeb`, every bare/slashed pair is byte-identical on its host, and
`logbook.supported.entry.types` now carries the **same digest on all four hosts**.
The `cua.crm.settings` one-byte split is **not** `.com`-vs-`.eu`: it is 104 B on
`.eu` + `carelinkhp`, 105 B on `.com` + support.

**Claim:** #370 · **Requests: 8 of a 8 cap.**

**Methods used: `GET` only**, one documented public header (`X-System-ID: ProWeb`),
no token, no cookie, no patient id, no `POST`/`OPTIONS`. **Delay:** the `≥ 2.5 s`
same-host floor is met by `sleep 2.7` inside a per-host `flock`; kernel body-mtime
floors **5.742 s** (`.com`) and **5.719 s** (`carelinkhp`), every same-host gap
`≥ 5.719 s`, 0 gaps under 2.5 s on that clock. `results.jsonl` holds 8 rows.

**Authorisation basis:** owner's standing instruction for autonomous run 2,
2026-12-15.

**Evidence class: OBSERVED** (live unauthenticated `GET`, one source — this pass).
**INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** 2 hosts × 2 keys × 2 forms = 8 cells. No control
request was re-sent: DB's committed `.eu`/support rows and CU's anonymous `412`
pair are cited as the offline baseline, not re-fetched
[source: findings-log/2026-12-15-area-db-header-slash/FINDINGS.md;
findings-log/2026-12-15-area-cu-live-slash/FINDINGS.md]. Row bodies were written
to the scratch `$TMPDIR`, not into this directory; only status / bytes / digest /
kept headers are recorded here.

## 1. The cells

| seq | host | path | status | bytes | body sha256 | content-type |
|---:|---|---|---:|---:|---|---|
| 1 | `carelink.medtronic.com` | `/hcp/configuration/public/cua.crm.settings` | 200 | 105 | `f197d88e13ff2dc6…` | `application/octet-stream` |
| 3 | `carelink.medtronic.com` | `/hcp/configuration/public/cua.crm.settings/` | 200 | 105 | `f197d88e13ff2dc6…` | `application/octet-stream` |
| 2 | `carelinkhp.minimed.eu` | `/hcp/configuration/public/cua.crm.settings` | 200 | 104 | `3e412c661cd95010…` | `application/octet-stream` |
| 4 | `carelinkhp.minimed.eu` | `/hcp/configuration/public/cua.crm.settings/` | 200 | 104 | `3e412c661cd95010…` | `application/octet-stream` |
| 5 | `carelink.medtronic.com` | `/hcp/configuration/public/logbook.supported.entry.types` | 200 | 226 | `44eabb0f401db765…` | `application/octet-stream` |
| 7 | `carelink.medtronic.com` | `/hcp/configuration/public/logbook.supported.entry.types/` | 200 | 226 | `44eabb0f401db765…` | `application/octet-stream` |
| 6 | `carelinkhp.minimed.eu` | `/hcp/configuration/public/logbook.supported.entry.types` | 200 | 226 | `44eabb0f401db765…` | `application/octet-stream` |
| 8 | `carelinkhp.minimed.eu` | `/hcp/configuration/public/logbook.supported.entry.types/` | 200 | 226 | `44eabb0f401db765…` | `application/octet-stream` |

Every cell additionally sends `cache-control: no-cache`, no `content-encoding`
(the body is stored uncompressed even though `--compressed` was sent), and no
`etag`.

## 2. Result

**POSITIVE on the question asked, and the digest grouping is a cross-cut of the
header grouping.** All eight cells are `200`; each bare/slashed pair is
byte-identical on its host, so the slash-insensitivity DB measured on `.eu` and
support also holds on `.com` and `carelinkhp` at this depth with the header
present.

**The `cua.crm.settings` split does not follow the ACAH/CSP groups.** The four
hosts pair as **{`.eu`, `carelinkhp`} = 104 B / `3e412c66…`** and
**{`.com`, support} = 105 B / `f197d88e…`**. That is neither the CSP/XCTO/HSTS
group (`.com` + `.eu`, per DD §1: presence on `.eu`, and here absent on
`carelinkhp`) nor the ACAH-length group (§3 below: long on `.com`, `.eu` **and**
`carelinkhp`, short on support). So the one-byte `pow.crm.settings`-style split
reproduces on `cua.crm.settings` as a **content pairing that cuts across both
header axes** — a host can share another host's `cua` body while sharing the
other host's header shape.

**`logbook.supported.entry.types` is now digest-identical on four hosts** —
226 B, `44eabb0f401db765…` on `.com`, `.eu`, support and `carelinkhp` — extending
DB's four-cell, two-host observation to eight cells on four hosts
[source: findings-log/2026-12-15-area-db-header-slash/FINDINGS.md §1].

## 3. `carelinkhp` sends the long ACAH and no CSP — the two are separable

| host | `access-control-allow-headers` | CSP / XCTO / HSTS | `x-amz-cf-pop` |
|---|---|---|---|
| `carelink.medtronic.com` | long — `X-System-ID, Content-Type, authorization` | yes / yes / yes | `LHR86-P3` |
| `carelinkhp.minimed.eu` | long — `X-System-ID, Content-Type, authorization` | **no / no / no** | `LHR5-P7` |
| `carelink.medtronic.eu` (DB) | long | yes / yes / yes | `LHR3-P4` |
| support (DB) | **short** — `X-System-ID` | no / no / no | `LHR61-P7` |

`carelinkhp` therefore carries the **long** ACAH **and** omits CSP/XCTO/HSTS, so
DD's two-shape table (long ACAH with the security headers on `.com`/`.eu`; short
ACAH without them on support) is **incomplete, not wrong**: the long-ACAH set is
three hosts, the CSP set is two. Anyone reading "long ACAH" as a proxy for "the
CSP-bearing host group" would be wrong on `carelinkhp`. The `carelinkhp` side is
also already the corpus's position on the omissions (docs/08 F3 records the
portal as header-less), so only the **ACAH length on that host** is new here.

**INFERRED:** that the header (`X-System-ID`) is what turns the `412` into `200`
on these two hosts, as CU recorded the same pairs as `412` without it. This pass
did not re-send the unheadered form, so it is an inference from another pass's
observation, not a control in this one.

## 4. Limits and assumptions (INFERRED)

- `GET` with one documented header only; no token, cookie or patient id; no
  `POST`.
- One source (this pass); no strength word used. The DB rows cited as baseline are
  a different pass, not an independent measurement of the same question — they
  measured other hosts.
- Two keys, two hosts. `carelink.medtronic.eu` and support were not re-sent.
- Header presence is association, not a mechanism; the `cua` byte split's cause is
  unread.
- POP is a deployment/edge association and could differ for a requester outside
  this corpus.

## 5. Successor

**Does the `cua.crm.settings` digest pairing {`.eu`, `carelinkhp`} vs {`.com`,
support} hold on the other 412-gated deeper keys, or is it specific to `cua`?**
What is comparable: DB and DI measured two keys on four hosts and found one
paired and one universal. Blocker: a bounded `GET` budget with the header
(2–3 further gated keys × 4 hosts = 8–12). Closes when each key's per-host byte
count and digest are recorded, or a key is stated to be universal. A negative
counts. **Assumptions (INFERRED):** that a paired key's body is a per-family
document, not a per-host artefact. **Non-duplicate:** CU measured the anonymous
pair; DB measured two hosts; DI adds the other two hosts and the cross-cut.

## Correction (2026-12-15)

`results.jsonl` was rewritten in place to replace each row's `x-amz-cf-id` value with `(redacted-edge-request-id)` so the ledger matches the other prose runs' redaction; status, byte count, sha256, content type and timing values are unchanged.
