# Area CP — at base `v11` on `clcloud.minimed.com`, tail `3.5` returns the 109-country 20,256 B document (byte-identical to the recorded `v13 3.5` digest); `3.7` and `3.8` return the 99-country legacy class (2026-12-15)

**Claim:** #329 · **Date:** 2026-12-15 · **Requests: 4 of a 4 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated GETs, one source — this pass).

## 0. Accounting

**Requests: 4 of a 4 cap.** One host (`clcloud.minimed.com`), one control first
(`v11 3.9`, recorded 99/18,105), then the three unrecorded tails `3.5`, `3.7`,
`3.8`. GET only; no token, no cookie, no wordlist. **Methods used: `GET` only.**
**Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside the
per-host `flock`; kernel body-mtime floor **3.24 s** over 3 gaps, **0 gaps under
2.5 s**. `results.jsonl` holds 4 rows.

## 1. The cells

| seq | request | status | bytes | `n_supported_countries` | `n_cp` | body sha256 |
|---:|---|---:|---:|---:|---:|---|
| 1 | `GET` `/connect/carepartner/v11/discover/android/3.9` (CONTROL) | 200 | 18,105 | **99** | 2 | `015a25288ba89bb3…` |
| 2 | `GET` `/connect/carepartner/v11/discover/android/3.5` (SUBJECT) | 200 | **20,256** | **109** | **3** | `192c47c062d71c15e8519af6e5a57ed1da52634928552b3a7de28afdc912b706` |
| 3 | `GET` `/connect/carepartner/v11/discover/android/3.7` (SUBJECT) | 200 | 18,105 | **99** | 2 | `b618c15332ddb58f…` |
| 4 | `GET` `/connect/carepartner/v11/discover/android/3.8` (SUBJECT) | 200 | 18,105 | **99** | 2 | `df526694fdd72cd5…` |

The `3.5` digest `192c47c062d71c15…` is the digest area AO recorded for
`clcloud.minimed.com v13 3.5` (20256 B; also `.eu` seq 8) — the response is
byte-identical to the recorded `v13 3.5` document
[source: findings-log/2026-11-11-area-ao-adr-pin-guard/results.jsonl].

## 2. Result

**The `.com v11` base is NOT pinned to the 99-country legacy class.** Tail
`3.5` returns the 109-country, three-entry, 20,256 B document — byte-identical
to the recorded `v13 3.5` response — while `3.6` (recorded), `3.7`, `3.8` and
`3.9` at the same base return the 99-country two-entry 18,105 B class. The
`v11` tail table on this host is **non-monotone**: `3.5` → 109-class, then
`3.6` through `3.9` → 99-class. The control reproduced the recorded 99/18,105
class; the two new legacy cells match it in bytes and count.

## 3. Limits and assumptions (INFERRED)

- One host (`clcloud.minimed.com`), four tails; `.eu`, `-trials` and other tails
  (`3.4`, `3.55`, `3.10`) are unmeasured.
- The interpretation that `3.5` selects the same "current" document as `v13` is
  the digest/bytes/count match; no field-by-field diff is committed.
- The 109-class document at `v11 3.5` is a response to a guessed-tail probe like
  the earlier tables; no vendor document describes the rule.
- One source; no strength word is used.

## 4. Successor

**CY — What is the boundary and rule behind the `.com v11` tail table — does
`3.5` only match `v13 3.5`, and do `3.4`, `3.51`, `3.55` or the `.eu`/`-trials`
`v11` bases share the same non-monotone table?** What is comparable: CP measured
four tails on one host. Blocker: a bounded GET budget (a few tails × hosts).
Closes when the neighbouring tails and the other two hosts are scored and the
selection rule (or the anomaly's scope) is stated. A negative counts.
**Assumptions (INFERRED):** that the digest match identifies the same document
class and that the table is host-scoped. **Non-duplicate:** BV/BE/BN measured
counts and the `UseSSOConfiguration` value on `v11`; CP is the first tail sweep
on `.com v11`; no other heading asks the tail-table boundary.
