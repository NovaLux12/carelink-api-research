# Area DK — the `vNN` segment is inert at tails `3.4`/`3.5` and decisive at `3.6`; `v11 3.4` is a shared document, not `.com`-only (2026-12-15)

**Date:** 2026-12-15 · **Verdict:** POSITIVE on both questions, and the pass overturns the reading that the base segment is decorative — `3.4` and `3.5` return the same bytes at `v11` and `v13` on every measured host, but at `3.6` `v13` returns one 20,256 B document on all three hosts while `v11` returns two different ones.

**Claim:** #372 · **Requests: 6 of a 6 cap.** · **Revisions:** 0

> **What is new here, and what is not.** **New (first measurements):** `v11 3.4` on
> `clcloud.minimed.eu` and `clcloud-trials.minimed.com` (seq 4, 5). **Confirmatory:**
> `v13 3.5` on all three hosts (seq 1–3) was already recorded — `.com` and `-trials` by area
> AA (2026-10-17), `.com` and `.eu` by area AO (2026-11-11), all 20,256 B with the same
> digest [source: findings-log/2026-10-17-area-aa-appversion-axis/results.jsonl;
> source: findings-log/2026-11-11-area-ao-adr-pin-guard/results.jsonl]. Those three requests
> bought the **first single-pass sweep of all three hosts at `v13`** — no prior pass had all
> three together, so the cross-host identity previously rested on splicing two passes.
> `v13 3.4` was **also already measured** (area AH, 2026-11-10, `.com` and `-trials`,
> 19,283 B) and `v13 3.6` was already recorded in 13 ledger rows across five areas (three host cells) — this pass therefore
> spends its spare request on `v13 3.6` at `.com` (§0) to put the base comparison in one pass
> rather than across areas.

**Evidence class:** **OBSERVED** (live unauthenticated `GET`, one source — this pass).
**INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 6 of a 6 cap.** (a) `v13` tail `3.5` on `clcloud.minimed.com`, `clcloud.minimed.eu`,
`clcloud-trials.minimed.com` (3); (b) `v11` tail `3.4` on `.eu` and `-trials` (2); (c) the
spare — `v13` tail `3.6` on `.com` (1). Path
`/connect/carepartner/<base>/discover/android/<tail>`.

**Why the spare went where it did.** The lane allocated 5 requests and held 1 back for a
control or retry. No cell missed its expected class, so no retry was needed, and a fabricated-tail
control already exists at `v13` on `.com`
[source: findings-log/2026-11-11-area-ao-adr-pin-guard/results.jsonl]. Instead the spare was
spent on `v13 3.6` at `.com`, because a cross-check of the findings log during write-up showed that
`v13 3.6` is `f8488626…`/20,256 B on every host while `v11 3.6` is `2103b7e8…`/18,105 B on
`.com` — i.e. the base **does** select a different document at `3.6`. One request turns that
from a cross-area splice into a same-pass comparison against CY's same-day `v11 3.6` cell.

**Methods used: `GET` only** — no `POST`, no token, no cookie, no wordlist. Candidate tails
(`3.4`, `3.5`, `3.6`) are tails already recorded by earlier areas, not a fuzz list.

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 —
read-only probe of public hosts.

**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside each per-host `flock`.
Measured body-mtime floor **14.673 s** over 3 same-host gaps (`.com` seq 1→6: 73.410 s;
`.eu` seq 2→4: 15.077 s; `-trials` seq 3→5: 14.673 s), **0 gaps under 2.5 s**.
`results.jsonl` holds 6 rows on real newlines; `probe.sh` is idempotent (a tag already in the
ledger is skipped).

**Bodies:** written to a transient `.bodies-tmp/` inside this area, hashed and parsed, then
purged via `./probe.sh --purge`. **No raw body is committed** and none remains on disk; only
status, byte count, digest and structural counts are kept. `headers/` holds the response line plus the headers the response carried — `content-type`, `date`, `vary`, `x-cache` — no request id, no cookie, no token.

## 1. The cells measured in this pass

| seq | base | host | tail | status | bytes | countries | CP entries | body sha256 |
|---:|---|---|---|---:|---:|---:|---:|---|
| 1 | `v13` | `.com` | **3.5** | 200 | **20,256** | **109** | **3** | `192c47c062d71c15e8519af6e5a57ed1da52634928552b3a7de28afdc912b706` |
| 2 | `v13` | `.eu` | **3.5** | 200 | **20,256** | **109** | **3** | `192c47c062d71c15e8519af6e5a57ed1da52634928552b3a7de28afdc912b706` |
| 3 | `v13` | `-trials` | **3.5** | 200 | **20,256** | **109** | **3** | `192c47c062d71c15e8519af6e5a57ed1da52634928552b3a7de28afdc912b706` |
| 4 | `v11` | `.eu` | **3.4** | 200 | **19,283** | **109** | **3** | `7469d22a2982190564aeb3d384f8f6d9731557821a435d235300abe42558dac9` |
| 5 | `v11` | `-trials` | **3.4** | 200 | **19,283** | **109** | **3** | `7469d22a2982190564aeb3d384f8f6d9731557821a435d235300abe42558dac9` |
| 6 | `v13` | `.com` | **3.6** (spare) | 200 | **20,256** | **109** | **3** | `f84886265667b1b685ad0d362793c0478354f2ec30d7c81e30a52ca86a3b1609` |

Every row: `content-type: application/json;charset=utf-8`, `x-cache: Miss from cloudfront`,
top-level keys `["CP","certificates","config","supportedCountries"]`, CP regions
`["US","EU","CLINICAL"]`. No row deviated from the class expected of it, so no
first-200-char structure dump was needed.

## 2. The three tails, assembled from this pass plus the cited records

Only the cells a source is named for are listed; a cell appearing twice means two passes
agree.

| tail | base | `.com` | `.eu` | `-trials` |
|---|---|---|---|---|
| **3.4** | `v13` | 19,283 · `7469d22a…` (AH) | — | 19,283 · `7469d22a…` (AH) |
| **3.4** | `v11` | 19,283 · `7469d22a…` (CY) | 19,283 · `7469d22a…` (**DK 4**) | 19,283 · `7469d22a…` (**DK 5**) |
| **3.5** | `v13` | 20,256 · `192c47c0…` (AA, AO, **DK 1**) | 20,256 · `192c47c0…` (AO, **DK 2**) | 20,256 · `192c47c0…` (AA, **DK 3**) |
| **3.5** | `v11` | 20,256 · `192c47c0…` (CP, CY) | 20,256 · `192c47c0…` (CY) | 20,256 · `192c47c0…` (CY) |
| **3.6** | `v13` | 20,256 · `f8488626…` (**DK 6**, X, AO, AA, AH) | 20,256 · `f8488626…` (X, BN, BE) | 20,256 · `f8488626…` (X, AA, AH) |
| **3.6** | `v11` | **18,105** · `2103b7e8…` (CY) | **20,345** · `94b739dd…` (CY, X) | **20,345** · `94b739dd…` (CY) |

## 3. Result

**(a) POSITIVE — `v13 3.5` equals `v11 3.5`, on all three hosts.** All three `v13` cells
returned 20,256 B / `192c47c062d71c15…`, the same digest CP recorded at `v11 3.5` on `.com`
and CY recorded at `v11 3.5` on all three hosts. AO's `v13 3.5` digest is reproduced in a
fresh pass, and the three hosts now agree **within one pass** rather than across two. The
`3.5` entry is one document at two bases and three hosts; CP's open question — whether `3.5`
"only matches `v13 3.5`" — is answered no, it matches at both bases.

**(b) POSITIVE — `v11 3.4` is shared, not `.com`-only.** `.eu` and `-trials` both returned
19,283 B / `7469d22a29821905…`, byte-identical to CY's `.com` cell. CY's `3.4` cell was not a
per-host artefact. Since AH recorded the same 19,283 B / `7469d22a…` at **`v13`** on `.com`
and `-trials`, the `3.4` document is additionally base-independent across the five cells
measured so far.

**(c) The correction — the base segment is inert at `3.4`/`3.5`, and decisive at `3.6`.**
`v13 3.6` at `.com` (seq 6) returned 20,256 B / `f8488626…`, while CY measured `v11 3.6` at
`.com` at **18,105 B / `2103b7e8…`** on the same day. Two further differences follow from the
cited v13 records: at `3.6` the `v13` document is `f8488626…` on **all three** hosts, whereas
`v11 3.6` splits by host (`.com` 18,105 B, `.eu`/`-trials` 20,345 B / `94b739dd…`). So the
base change at `3.6` both selects a different document **and** removes the host split.

**A byte count is not an identity, twice over.** `v13 3.6` (`f8488626…`) is 20,256 B — the
same size as the `3.5` document (`192c47c0…`) and a different document. And `3.4`/`3.5` are
both 109-country, 3-entry documents that differ by 973 B and a digest. This is the third
independent occasion in this lane family where country count alone failed to characterise a
cell; byte count fails the same way at `3.6`.

**INFERRED:** that the discovery document is selected by the pair (host, resolved version)
where the *effective* version at `3.4`/`3.5` coincides across the `vNN` path segments, and
diverges at `3.6`; that the `v11` `3.6` host split reflects a staged rollout across the
hosts rather than a per-host table. Neither is established by bytes alone — no field-level
diff and no configuration read.

**INFERRED, downstream — and this reverses the draft's earlier reading.** The base segment is
**not** safe to treat as decorative: a consumer pinning `v11` will receive a different
`3.6` document than one pinning `v13`, and on `.com` a different *class* of document
(99-country/18,105 B vs 109-country/20,256 B). Any pinned constant must therefore name the
base **and** the tail. Nothing here says which pair a client should pin.

## 4. Limits and assumptions

- Six cells this pass, three tails, three hosts, two bases. **Not measured here:** `v13 3.4`
  on `.eu` (AH covered `.com` and `-trials` only) and `v11 3.4` on `.com` (CY only, not
  re-tested). The `3.4` base-independence claim rests on AH's `v13` cells plus this pass's
  `v11` cells, i.e. it is a cross-area splice, unlike `3.5` and `3.6` which are same-pass.
- Structural counts come from parsing the JSON (`len(supportedCountries)`, `len(CP)`); no
  field values are quoted and no body is committed.
- Tails not measured: `3.51`, `3.55`, `3.7`–`3.9`. CY's `3.51`/`3.55` cells were not retested.
- One source (this pass). Claims resting on AA/AH/AO/BN/BE/CP/CY/X are cited to those logs;
  those are the same repository's passes and largely the same author, so **no strength word
  is used anywhere in this document**.

## 5. Successor

**What is the effective-version rule that makes the base segment matter at `3.6` but not at
`3.4`/`3.5`, and does it hold on the tails nobody has swept?** What is comparable: `3.4` and
`3.5` are base-independent across every measured host; `3.6` is base-dependent (`v13`
`f8488626…`/20,256 B everywhere vs `v11` 18,105 B on `.com`, 20,345 B on `.eu`/`-trials`).
Untested: `v13` on CY's tails `3.51` and `3.55` (does the base change the 99-class documents
too?), `v13 3.4` on `.eu` (the one `3.4` cell missing to make that claim same-pass), and
whether the `v11 3.6` host split persists at `v13 3.6` over time. Blocker: a bounded `GET`
budget (4–6). Closes when the base-sensitivity of each measured tail is stated as a rule, or
the set of tails at which it changes is named. A negative counts.
**Assumptions (INFERRED):** that the cited digests are reproducible — this pass reproduced
AA's and AO's `3.5` value and AH's `3.4` value, which is partial support, not proof, for the
`3.6` records it did not re-run. **Non-duplicate:** CP swept `.com v11` tails; CY swept three
hosts' `v11` around `3.5`; AH swept `v13` at `3.4`/`3.6`; DK supplies the missing `v11 3.4`
hosts and reads the base axis across `3.4`/`3.5`/`3.6`, which no single area has done.
