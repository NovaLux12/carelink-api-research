# Area EF — `v12` is token-gated at all three tails on `.com`; `v13 3.4` on `.eu` carries the shared `3.4` document (2026-12-24)

**Date:** 2026-12-24 · **Verdict:** NEGATIVE for a per-base table on the anonymous leg — `v12` returns no document at `3.4`, `3.5` or `3.6` (one 36 B token-gated class at every tail), while `v13 3.4` on `.eu` returns the same 19,283 B document already recorded at `v13 3.4` on `.com`/`-trials` and at `v11 3.4` on all three hosts.

**Claim:** #406 · **Requests: 6 of a 6 cap.** · **Revisions:** 0

> **What is new here, and what is not.** **New (first measurements):** `v12` tail `3.4` and `3.5` on `clcloud.minimed.com` (seq 3, 4) — no earlier pass records either cell on any host; `v13 3.4` on `clcloud.minimed.eu` with a digest (seq 6) — the 2026-12-04 release-readiness pass recorded that cell's status only (`200`, no digest)
> [source: findings-log/2026-12-04-release-readiness-live-probe/requests.tsv].
> **Re-read for one-pass comparability:** `v12 3.6` on `.com` anonymously (seq 5) was already recorded by the 2026-10-17 three-host matrix and by DZ on `.eu`
> [source: findings-log/2026-10-17-discover-3host-matrix/results.jsonl; source: findings-log/2026-12-15-area-dz-clcloud-absent-tails/results.jsonl]. **Controls (seq 1–2):** `v99` absent and `v11 3.6` served on `.com`, sent first.

**Evidence class:** **OBSERVED** (live unauthenticated `GET`, one source — this pass).
**INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 6 of a 6 cap.** (a) controls on `clcloud.minimed.com` — `v99` tail `3.6` absent, `v11` tail `3.6` served (2); (b) subjects — `v12` tails `3.4`, `3.5`, `3.6` on `.com` (3) and `v13` tail `3.4` on `clcloud.minimed.eu` (1). Path
`/connect/carepartner/<base>/discover/android/<tail>`.

**Why the subjects shrank to four.** The lane asked for the remaining `v12`/`v13` tails `3.4`–`3.6` on `.com` plus `3.4` on `.eu`/`-trials`, with controls first per host. A full matrix (both bases × three tails on `.com`, both bases at `3.4` on `.eu` and `-trials`, plus two controls per host) does not fit a 6-request cap, so the cell list was derived from the DK gaps before anything was sent: DK's table leaves `v12 3.4`/`3.5` unmeasured on every host, and `v13 3.4` on `.eu` exists only as a status.
[source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md]
Controls-first was kept on `.com` only (absent `v99`, served `v11`); the `.eu` subject therefore rides on the `.com` control pair plus its own recorded history. That trade is stated here rather than smoothed over: seq 6 has no same-host control in this pass.

**Methods used: `GET` only** — no `POST`, no token, no cookie, no wordlist. Candidate tails (`3.4`, `3.5`, `3.6`) and bases (`v11`, `v12`, `v13`, `v99` control) are values already recorded by earlier areas, not a fuzz list.

**Authorisation basis:** unauthenticated GET-only research probes on the vendor surface, owner instruction (claim #406 covering this run, 2026-12-24) — read-only probe of public hosts.

**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.5` inside each per-host `flock` (lock dir `/tmp/carelink-hostlocks`, so parallel lanes serialize per host).
Measured body-mtime floor **2.800 s** over 4 same-host gaps on `.com` (seq 1→2: 8.464 s; seq 2→3: 2.804 s; seq 3→4: 2.802 s; seq 4→5: 2.800 s), **0 gaps under 2.5 s**. The `.eu` subject (seq 6) is the only request to that host in this pass, so it has no same-host gap.
`results.jsonl` holds 6 rows on real newlines; `probe.sh` is idempotent (a tag already in the ledger is skipped).

**Bodies:** written to a transient `.bodies-tmp/` inside this area, hashed and parsed, then purged via `./probe.sh --purge`. **No raw body is committed** and none remains on disk; only status, byte count, digest (raw and tail-erased), country count, CP length and `baseUrlCumulus` base are kept. `headers/` holds the response line plus the headers the response carried — `content-type`, `date`, `vary`, `x-cache`, `x-amzn-errortype` — no request id, no cookie, no token.

## 1. The cells measured in this pass

| seq | base | host | tail | status | bytes | countries | CP entries | `baseUrlCumulus` base | body sha256 | tail-erased sha256 |
|---:|---|---|---|---:|---:|---:|---:|---|---|---|
| 1 | `v99` (control-absent) | `.com` | 3.6 | **403** | **42** | — | — | — | `f249b63cb2fcb66b47e86f906c98f8fd912e82dd035b4e53d7e72fc1960cfd16` | — (no echo to erase) |
| 2 | `v11` (control-served) | `.com` | 3.6 | 200 | **18,105** | **99** | **2** | `/connect/carepartner/v2` | `2103b7e850c4ad9c1c1a22c5a80fbf4cdcc0285d63cde8b0e4a0d5f366fa7575` | `1b196aff22cd4afb…` |
| 3 | `v12` | `.com` | **3.4** | **401** | **36** | — (no document) | — | — | `d551247201fc8fc27dee1ae62538455ea04258855f1880443176930399875a7a` | — (no echo to erase) |
| 4 | `v12` | `.com` | **3.5** | **401** | **36** | — (no document) | — | — | `d551247201fc8fc27dee1ae62538455ea04258855f1880443176930399875a7a` | — (no echo to erase) |
| 5 | `v12` | `.com` | **3.6** | **401** | **36** | — (no document) | — | — | `d551247201fc8fc27dee1ae62538455ea04258855f1880443176930399875a7a` | — (no echo to erase) |
| 6 | `v13` | `.eu` | **3.4** | 200 | **19,283** | **109** | **3** | `/connect/carepartner/v11` | `7469d22a2982190564aeb3d384f8f6d9731557821a435d235300abe42558dac9` | `b6293895469429a3…` |

Every `401` row: `content-type: application/json`, `x-amzn-errortype: UnauthorizedException`, `x-cache: Error from cloudfront`. The `403` control row: `x-amzn-errortype: MissingAuthenticationTokenException`. Both 200 rows: `content-type: application/json;charset=utf-8`, `x-cache: Miss from cloudfront`, top-level keys `["CP","certificates","config","supportedCountries"]`; seq 2 CP regions `["US","EU"]`, seq 6 CP regions `["US","EU","CLINICAL"]`. The tail-erased digest replaces only the echoed config value (`android,<tail>` → `android,<TAIL>`, the BN method) and is `null` where there is no document to erase from
[source: findings-log/2026-12-06-area-bn-v11-literal/probe.sh].

## 2. Controls

- **Absent control (OBSERVED).** `v99 3.6` on `.com` returned **403 / 42 B / `f249b63cb2fc…`** — the no-route digest. The oracle has not moved.
- **Served control (OBSERVED).** `v11 3.6` on `.com` returned **200 / 18,105 B / `2103b7e8…`**, 99 countries, 2 CP entries — byte-identical in size and digest to CY's `.com` cell as cited in DK
[source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md].
No row deviated from the class expected of it, so no first-200-char structure dump was needed for the 200s, and the 401/403 bodies were not quoted beyond the digest above.

## 3. Result

**(a) OBSERVED — `v12` serves no discover document anonymously at any measured tail on `.com`.** Tails `3.4`, `3.5` and `3.6` (seq 3–5) each returned **401 / 36 B / `UnauthorizedException` / `d5512472…`** — one class, no per-tail variation. This is the first measurement of `v12 3.4` and `v12 3.5` on any host; `v12 3.6` at the same class was already recorded on all three hosts by the 2026-10-17 matrix and on `.eu` by DZ
[source: findings-log/2026-10-17-discover-3host-matrix/results.jsonl; source: findings-log/2026-12-15-area-dz-clcloud-absent-tails/FINDINGS.md],
and seq 5 reproduces that digest on `.com` in this pass. The pinned suite already asserts the anonymous `401` for `v12 3.6` on `.eu`
[source: regression/hurl/04-deep-surface.hurl]. Because no document was returned, there is no country count, no CP length and no `baseUrlCumulus` to record for `v12` — the cells are token-gated, not empty documents.

**(b) OBSERVED — `v13 3.4` on `.eu` is the shared `3.4` document.** Seq 6 returned **200 / 19,283 B / `7469d22a…`**, 109 countries, 3 CP entries, `baseUrlCumulus` base `/connect/carepartner/v11` — the same size and raw digest AH recorded at `v13 3.4` on `.com` and `-trials`
[source: findings-log/2026-11-10-area-ah-discovery-4x/results.jsonl]
and DK recorded at `v11 3.4` on `.eu` and `-trials`
[source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md]. The 2026-12-04 status-only record for this cell is now backed by a digest
[source: findings-log/2026-12-04-release-readiness-live-probe/requests.tsv]. With seq 6, the `3.4` document is recorded at both bases on all three hosts across the cited passes; in this pass it is measured once, at `v13` on `.eu`.

**(c) INFERRED — there is no per-base table on the anonymous leg; the gate is per-base, the document is per-tail.** The reasoning: at `3.4`, `v11` and `v13` return byte-identical documents (same raw digest `7469d22a…`) on every measured host, and at `3.5` DK measured the same identity across `v11`/`v13` on all three hosts; at `3.6` the two bases still differ (DK: `v13 f8488626…`/20,256 B everywhere vs `v11 2103b7e8…`/18,105 B on `.com`, seq 2 above reproducing the `.com` value). `v12` does not select a third document anonymously — it is refused with the same 401 class at every tail. So the observable rule is: **the base segment gates access (`v12` gated, `v11`/`v13` served) and, at `3.6` only, also selects between two documents; the tail selects the document within the served bases.** Assumptions: that the 401 class is uniform across tails because the gate sits on the base, not the tail (only `.com` was exercised for `v12 3.4`/`3.5`); that the authenticated `v12` behaviour (200 + S3 `NoSuchKey` XML on `.eu`, 2026-11-28 correction) is a different leg this pass did not touch
[source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md]. **No range is stated beyond the cells exercised:** `v12` on `.eu`/`-trials` at `3.4`/`3.5`, and `v12`/`v13` at `3.6` on `.eu`/`-trials` in this pass, were not measured here.

**INFERRED, downstream.** A consumer pinning `v12` anonymously receives no document at any of these tails, so no pinned constant can name a `v12` document from this evidence; a consumer pinning `v11` or `v13` receives the `3.4`/`3.5` documents identically and must still name the base at `3.6`. Nothing here says which pair a client should pin.

## 4. Limits and assumptions

- Six cells this pass: two controls, three `v12` subjects on one host, one `v13` subject on one host. **Not measured here:** `v12` at any tail on `.eu` or `-trials`; `v13` at `3.5`/`3.6` on `.com` in this pass (DK/CY records stand, not re-run); any authenticated `v12` cell. The per-base-table verdict is therefore a statement about the anonymous leg on the exercised cells only.
- The `.eu` subject has no same-host control in this pass (budget trade, §0). Its class is anchored by the `.com` control pair and by the digest matching AH's and DK's cells.
- Structural counts come from parsing the JSON (`len(supportedCountries)`, `len(CP)`); no field values are quoted beyond the `baseUrlCumulus` base and the CP region names already recorded by DK, and no body is committed.
- One source (this pass). Claims resting on AH/DK/DZ/CY/the 2026-10-17 matrix are cited to those logs; those are the same repository's passes and largely the same author, so **no strength word is used anywhere in this document**.

## 5. Successor

**What does `v12` return with a valid token at tails `3.4` and `3.5` — the 200 + S3 error body recorded at `3.6` on `.eu`, or a document?** What is comparable: anonymously `v12` is one 401 class at `3.4`/`3.5`/`3.6` on `.com` (seq 3–5); authenticated at `3.6` on `.eu` it returns 200 carrying a 282 B S3 `NoSuchKey` document
[source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md]. Untested: the authenticated `v12` cells at `3.4`/`3.5`, and whether the S3-error pattern holds on `.com`/`-trials`. Blocker: an authenticated `clcloud.*` token (the BK/DZ blocker). Closes when at least the `3.4`/`3.5` authenticated cells are read with their bodies, or the token remains unobtainable in a bounded attempt. A negative counts.
**Assumptions (INFERRED):** that the anonymous 401 gate and the authenticated S3 miss are two faces of one absent `v12/discover` object — plausible, not established by bytes alone. **Non-duplicate:** the 2026-11-28 correction read only `3.6` on `.eu` with a token; DZ/BK recorded that the case cannot be re-observed anonymously; EF supplies the anonymous `v12` row (`3.4`/`3.5` first measured) and the `v13 3.4` `.eu` digest, which no prior area holds.
