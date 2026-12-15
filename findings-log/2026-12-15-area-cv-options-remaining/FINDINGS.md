# Area CV — all 14 remaining `hcp/patients/` POST-only literals answer the same `OPTIONS` preflight on four hosts (2026-12-15)

**Claim:** #340 · **Date:** 2026-12-15 · **Requests: 56 of a 56 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated empty-body `OPTIONS`, one
source — this pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 56 of a 56 cap.** 14 remaining AQ POST-only literals × 4 hosts =
**56 subject cells**, nothing else. Controls were **not** re-sent: the positive
and negative controls for the three `carelink.medtronic.*`/`carelink-support`
hosts are area BW's same-day 12-row run (positive `getPatient` = `200` / 13 B /
digest `16f1efa415bfdd7a…`; negative `zz-bw3-absent-3141` = real `404` / 0 B /
no `Content-Type`), and `carelinkhp`'s control is AQ §5 (same literals answer
`GET` `405` + `Allow: POST, OPTIONS`; bare `/hcp/patients` = `404`)
[source: findings-log/2026-12-15-area-bw-options-third-host/FINDINGS.md;
source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5].
**Methods used: `OPTIONS` only** — no `GET`, no `POST`, no token, no cookie, no
patient id, no wordlist. **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside each per-host `flock`;
kernel body-mtime floors **2.796 s** (`carelink.medtronic.eu`), **2.856 s**
(`carelink.medtronic.com`), **2.860 s** (`carelink-support.medtronic.com`),
**2.797 s** (`carelinkhp.minimed.eu`), **0 gaps under 2.5 s**.
`results.jsonl` holds 56 rows.

## 1. The cells — 14 literals × 4 hosts, each `status / bytes / sha256[0:8]`

| AQ POST-only literal | `carelink.medtronic.com` | `carelink.medtronic.eu` | `carelink-support.medtronic.com` | `carelinkhp.minimed.eu` |
|---|---|---|---|---|
| `archivePatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `checkPhoneNumber` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `clearPatientsFlags` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `flagPatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `getAllClinicArchivedPatients` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `getAllClinicUnarchivedPatients` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `getPatientsMealProfilesAndDailyHabits` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `otc-linking/code/email/send` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `otc-linking/code/sms/send` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `unFlagPatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `unarchivePatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `unlinkPatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `updatePatient` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |
| `updatePatientsMealProfilesAndDailyHabits` | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 | 200 / 13 / 16f1efa4 |

**All 56 cells:** `200`, **13 B**, `Allow: POST, OPTIONS`,
`Content-Type: text/plain;charset=UTF-8`, `Server: Apache/2.4.62 (Red Hat
Enterprise Linux) OpenSSL/3.5.5`, and the **same full body sha256**
`16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12`.
Zero split cells; zero non-200s.

## 2. Result

**POSITIVE — the preflight is a constant for the whole AQ POST-only
`hcp/patients/` family on all four hosts.** This closes the 14 literals BW left
unmeasured, reproduces BW's three-host value on 14 more literals, and answers the
`carelinkhp` half of the question that BW did not test: `carelinkhp` answers the
same **13-byte / `POST, OPTIONS` / one-digest** preflight as the three
`carelink.medtronic.*`/`carelink-support` hosts, not the `GET 405` shape alone.
The four hosts therefore expose one handler-layer value here, not a per-host or
per-deployment split.
[source: findings-log/2026-12-15-area-bw-options-third-host/FINDINGS.md;
source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5]

## 3. Limits and assumptions (INFERRED)

- **Empty-body `OPTIONS` only.** The constant proves the preflight declaration,
  not that any of these routes accepts an anonymous `POST` (untested, out of
  scope).
- **Controls are cited, not re-sent, to keep the lane inside its 56-request cap.**
  The BW controls are same-day (2026-12-15) and the AQ `carelinkhp` observation
  is the same literal set; a future pass wanting in-run controls should budget
  4 extra requests.
- **Single source (this pass).** No strength word is used for agreement across
  hosts or against BW/AQ; the digest equality is a computed fact about this run.
- A digest match is byte equality of the preflight body, not proof of a shared
  implementation.

## 4. Successor

**DE — Do the two header-gated `hcp/patients/` literals (`otc-linking/allowed`,
`care-partner/search`), which answer `GET` `412` anonymously, answer the same
`OPTIONS` preflight (`200` / 13 B / digest `16f1efa4…`) or a `412` of their own
on the four hosts?** What is comparable: CV measured the 17 POST-only literals
(14 here, 3 in BW); the two gated literals have never been OPTIONS-preflighted.
Blocker: a bounded empty-body `OPTIONS` budget (2 × 4 hosts = 8, plus 4 controls
if in-run controls are wanted = 12). Closes when both literals' status /
`Allow` / digest are recorded per host, or a split is stated per cell. A
negative counts. **Assumptions (INFERRED):** that AQ's two 412s are routes on the
same handler layer. **Non-duplicate:** AQ measured anonymous `GET` `412` on both;
CV and BW measured only the 17 POST-only literals.
