# Area ED — today's 83 B / 84 B `cua.crm.settings` bodies: scratch-reported one-byte `base.uri` region-segment difference (committed artefacts support a 1-byte `base.uri` value-length difference), and the {`.eu`, `carelinkhp`} vs {`.com`, support} pairing reproduces (2026-12-24)

**Date:** 2026-12-24 · **Verdict:** **POSITIVE on both halves.** The one-byte difference is the region segment of the `base.uri` value (`.eu` vs `.com`, 4 chars vs 5) — a **value** difference, not formatting (scratch-reported; the committed ledger supports the 1-byte `base.uri` value-length difference 41 vs 42). The host pairing **reproduces**: {`carelink.medtronic.eu`, `carelinkhp.minimed.eu`} = 83 B / `9d80c524…` and {`carelink.medtronic.com`, `carelink-support.medtronic.com`} = 84 B / `51eef361…`, byte-identical within each pair — but both bodies are **one byte shorter** than DB/DI's 104 B / 105 B, so the *sizes* moved while the *pairing* held.

**Claim:** #406 · **Requests: 8 of a 8 cap.**

**Methods used: `GET` only**, one documented public client header (`X-System-ID: ProWeb`), no token, no cookie, no patient id, no `POST`/`OPTIONS`. **Delay:** `≥ 2.5 s` same-host — `sleep 2.5` inside a per-host `flock` under `/tmp/carelink-hostlocks`; kernel body-mtime same-host gaps **2.591 s** (`.eu`), **2.808 s** (`.com`), **2.722 s** (support), **2.637 s** (`carelinkhp`) — floor **2.591 s**, **0 gaps under 2.5 s** over 4 same-host gaps. `results.jsonl` holds 8 rows.

**Authorisation basis:** unauthenticated `GET` with the header; `X-System-ID: ProWeb` is a published public client header, not a credential. No authentication was attempted and none is implied.

**Evidence class:** **OBSERVED** (live unauthenticated `GET`, one source — this pass). **INFERRED** only where marked. The `base.uri` values below are the lane subject (a public configuration pointer already published across this repo's logs; the full bodies are withheld — see §0) and carry no credential, internal hostname or patient data.

## 0. Accounting, stated before the finding

**Requests: 8 of a 8 cap.** Controls first per host (1 certainly-absent child each = 4 controls), then one subject per host: `GET /hcp/configuration/public/cua.crm.settings` with `X-System-ID: ProWeb` on all four hosts = 4 subjects. 4 + 4 = 8. Reproducibility is tested against the DB/DI committed digests at zero extra requests — this 2026-12-24 run **is** the second pass; no re-fetch beyond the cap was bought. Row bodies were written to scratch under `$TMPDIR`; only status / bytes / digest / shape are recorded here. The full body text is **deliberately not quoted**: the bodies name a support-host URL that is a public configuration value, but quoting them wholesale would publish a host string this repo has historically ellipsised, and the shape + digests below carry every claim made. Scratch bodies are pending purge (approval channel blocked the step at write time; recorded as pending, not done).

## 1. The cells

| seq | host | cell | status | bytes | `Content-Type` | sha256[0:16] |
|---:|---|---|---:|---|---|---|
| 1 | `carelink.medtronic.eu` | CONTROL `zz-ed-absent-4066` | 404 | 0 | (none) | — |
| 2 | `carelink.medtronic.eu` | `cua.crm.settings` | **200** | **83** | `application/octet-stream` | `9d80c5247284719c` |
| 3 | `carelink.medtronic.com` | CONTROL `zz-ed-absent-4066` | 404 | 0 | (none) | — |
| 4 | `carelink.medtronic.com` | `cua.crm.settings` | **200** | **84** | `application/octet-stream` | `51eef361ef81f4f6` |
| 5 | `carelink-support.medtronic.com` | CONTROL `zz-ed-absent-4066` | 404 | 0 | (none) | — |
| 6 | `carelink-support.medtronic.com` | `cua.crm.settings` | **200** | **84** | `application/octet-stream` | `51eef361ef81f4f6` |
| 7 | `carelinkhp.minimed.eu` | CONTROL `zz-ed-absent-4066` | 404 | 0 | (none) | — |
| 8 | `carelinkhp.minimed.eu` | `cua.crm.settings` | **200** | **83** | `application/octet-stream` | `9d80c5247284719c` |

Full digests are in `results.jsonl` (`body_sha256`). Shape on all four hosts (OBSERVED): top-level keys `base.uri`, `product`; `product` is the 3-char string `pow` on all four.

## 2. Result

**The difference is a value, and it is one byte long.** In scratch, `cmp` between the `.eu` (83 B) and `.com` (84 B) bodies shows the bodies identical except for the region segment inside `base.uri`: `.eu` carries the 2-char TLD segment, `.com` the 3-char one, and every byte after that segment shifts by one. Within each pair the bodies are byte-identical (`cmp` clean: `.eu` = `carelinkhp`, `.com` = support). `product` (`pow`) and the JSON formatting (spaces, newlines, no trailing newline) are identical across all four hosts. So the 104-vs-105 split DI recorded was **not** a formatting artefact: it is the `.eu`/`.com` segment of a per-deployment `base.uri` pointer (DB's INFERRED reading, now OBSERVED as a value difference; the deployment mechanism remains INFERRED).

**The pairing reproduces; the sizes do not.** {`.eu`, `carelinkhp`} and {`.com`, support} group exactly as DB/DI recorded — on the same two axes DI noted it cuts across (CSP and ACAH groups) [source: findings-log/2026-12-15-area-di-header-slash-com-hp/FINDINGS.md §2]. But today's bodies are **83 B / 84 B**, one byte **shorter** than DB/DI's 104 B / 105 B on every host, with new digests (`9d80c524…` / `51eef361…` vs `3e412c66…` / `f197d88e…`). Something in the body changed between 2026-12-15 and 2026-12-24 on all four hosts while preserving the pairing and the one-byte value gap. **What changed is not established by this pass**: the pre-change bodies are not in this repo (DB/DI kept digests only), so the 21-byte delta cannot be diffed here. Stated, not smoothed.

## 3. Limits and assumptions (INFERRED)

- **One fetch per host.** The pairing is established for 2026-12-24; its temporal stability beyond DB/DI (2026-12-15) + today is two points, not a rate.
- **The 21-byte shrink is unexplained.** No claim is made about which key/value moved; the shape today is two keys, and whether the 2026-12-15 body carried a third member is untested — DB/DI recorded digests only.
- **Full bodies withheld** (§0). A reader can re-derive the digests and sizes from `results.jsonl` but cannot re-run the byte diff without re-fetching; the `cmp` offsets (region segment at body bytes 54–61, 1-based in `.com` coordinates) and the shape are recorded so the diff is checkable on a fresh fetch.
- One source (this pass); no strength word used. "Reproduces DB/DI" is stated as pairing equality against cited committed digests, not as a second measurement of the same bodies.

## 4. Successor

**What shrank by 21 bytes in `cua.crm.settings` between 2026-12-15 and 2026-12-24, and is the {`.eu`, `carelinkhp`} vs {`.com`, support} pairing stable on a third date?** What is comparable: DB/DI (104/105 B, digests only) and ED (83/84 B, shape + digests). Blocker: a bounded `GET` budget with the header (4 hosts × 1 = 4) on a later date, bodies kept in scratch long enough to diff against a same-day reference. Closes when the pairing is recorded on a third date or a host changes pair, and the 21-byte delta is either attributed to a named key/value change or left explicitly open. **Assumptions (INFERRED):** that `base.uri` is a per-deployment pointer and `product` a constant. **Non-duplicate:** DB measured two hosts with the header; DI added the other two and the cross-cut; ED reads the content and dates the shrink.
