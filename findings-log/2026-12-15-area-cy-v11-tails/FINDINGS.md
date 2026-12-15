# Area CY — `v11` tail `3.5` is one shared 109-country document on all three discovery hosts; `.com` is non-monotone around it (2026-12-15)

**Claim:** #352 · **Date:** 2026-12-15 · **Requests: 9 of a 9 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated `GET`, one source — this
pass). **INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 9 of a 9 cap.** `.com` `v11` tails `3.4`, `3.5`, `3.51`, `3.55`,
`3.6` (5 cells); `.eu` `v11` tails `3.5`, `3.6` (2); `clcloud-trials.minimed.com`
`v11` tails `3.5`, `3.6` (2). Path
`/connect/carepartner/v11/discover/android/<tail>`. **Methods used: `GET` only**
— no `POST`, no token, no cookie. **Delay:** the `≥ 2.5 s` same-host floor is met
by `sleep 2.7` inside each per-host `flock`; `results.jsonl` holds 9 rows.

## 1. The cells — status / bytes / countries / CP entries / body sha256

| host | tail | status | bytes | countries | CP entries | body sha256 |
|---|---|---:|---:|---:|---:|---|
| `.com` | 3.4 | 200 | 19,283 | **109** | 3 | `7469d22a29821905…` |
| `.com` | **3.5** | 200 | 20,256 | **109** | 3 | **`192c47c062d71c15…`** |
| `.com` | 3.51 | 200 | 18,106 | 99 | 2 | `b07bf3b93eb8c28d…` |
| `.com` | 3.55 | 200 | 18,106 | 99 | 2 | `8f1650e21daf9526…` |
| `.com` | 3.6 | 200 | 18,105 | 99 | 2 | `2103b7e850c4ad9c…` |
| `.eu` | **3.5** | 200 | 20,256 | **109** | 3 | **`192c47c062d71c15…`** |
| `.eu` | 3.6 | 200 | 20,345 | 109 | 3 | `94b739dda4784c7b…` |
| `-trials` | **3.5** | 200 | 20,256 | **109** | 3 | **`192c47c062d71c15…`** |
| `-trials` | 3.6 | 200 | 20,345 | 109 | 3 | `94b739dda4784c7b…` |

## 2. Result

**POSITIVE on both questions.** (1) Tail `3.5` returns the **same 109-country,
3-entry, 20,256 B document** (`192c47c062d71c15…`, the digest CP recorded on
`.com`) on **all three** `v11` hosts — `.com`, `.eu` and `clcloud-trials` — so
`3.5` is one shared table entry, not a `.com` oddity. (2) On `.com` the
non-monotone boundary is **exactly at `3.5`**: `3.4` is also 109-country but a
different, smaller 19,283 B document (`7469d22a…`), while `3.51` and `3.55` are
back to the 99-country, 2-entry class at 18,106 B with their own digests, and
`3.6` is the recorded 18,105 B class. So the 99/109 country count alone does not
characterise the table — the documents differ in bytes at every tail.
(3) `.eu` and `-trials` are **identical to each other** at `3.6` (109 countries,
20,345 B, `94b739dd…`) and at `3.5`; neither shows the `.com` 99-country class
at these tails. The country-count split BV found at `(v11, 3.6)` is therefore
host-scoped (`.com` 99 vs `.eu`/`-trials` 109), and the shared `3.5` document
crosses hosts.

**INFERRED:** that the tail table is a per-host list whose `3.5` entry is shared
and whose `3.6` entry differs per host; and that `3.51`/`3.55` are separate
99-class documents rather than truncations of `3.5`. No configuration was read.

## 3. Limits and assumptions (INFERRED)

- One path family, three hosts, these tails only; `v13` and other bases untested
  here; the `3.4`/`3.51`/`3.55` documents are not in any committed corpus.
- Body bytes are recorded as digests only; no body is committed.
- One source (this pass); no strength word.

## 4. Successor

**DK — Does the shared `3.5` document stay byte-identical at `v13` and at the
`-trials` host's neighbouring tails, and is the `.com` `3.4` 19,283 B document a
separate shared entry or `.com`-only?** What is comparable: CP and CY measured
`v11` tails on `.com`/`.eu`/`-trials`; `3.4` on `.eu`/`-trials` and `v13` `3.4`
are untested. Blocker: a bounded `GET` budget (4–6). Closes when the digests for
those cells are recorded and the entry scope is stated. A negative counts.
**Assumptions (INFERRED):** that the same path family applies at `v13`.
**Non-duplicate:** CP swept `.com v11`; CY swept three hosts' `v11` around
`3.5`; DK asks the `3.4` scope and `v13` `3.5`.
