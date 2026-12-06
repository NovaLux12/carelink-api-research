# Area CB — repeated capture: are markers back-filled into an earlier gap? (2026-12-06)

**Verdict: YES, OBSERVED — markers are added into earlier gaps between captures, and none are removed.** This separates "a gap at time *t* is final" from "a gap at time *t* may be a slot not yet populated". It does **not** establish what a permanently absent slot means: zero delivery and unlogged delivery remain separated only by the arrival of the marker, not by any delivered-amount evidence. Area CA's UNDETERMINED verdict is narrowed, not overturned.

**Evidence class:** OBSERVED for the two captures and their minute-bucket comparison. No PUBLISHED claim. The interpretation of a late-arriving marker is INFERRED and labelled as such.

**Provenance and permission:** both captures are from a live authenticated response on the account owner's own MiniMed 780G, obtained with the owner's explicit authorisation for this pass through the owner's already-running `carelink-bridge`. The capturing code ran in that bridge's repository using its own module graph (`CareLinkClient.fetch()`, `dataPath: cumulus`) and its existing token file. **This research repo sent no request of any kind and performed no token exchange.** The only artefact committed is a reduced aggregate: marker type counts and minute buckets. No glucose value, insulin amount, pump serial, patient identifier, username or token is present in this finding or its aggregate. The response was the account owner's to see.

**Requests: 0 of a 0 cap, in THIS repository.** The two authenticated fetches were outside this repo, by the owner, under the account's standing authority; they are accounted for here as supplied evidence, not as repo-issued requests. No `GET`, `OPTIONS` or `POST` was sent by this pass. No `results.jsonl` by design. **Delay:** the `≥ 2 s` inter-request floor is satisfied for the repo's own traffic vacuously (0 requests). The two supplied captures were 9.5 minutes apart. **Methods used: none by this repo; the supplied captures used the bridge's normal data-leg GET.**

---

## 1. What was supplied and how it was reduced

`aggregate.json` in this directory holds the entire committed evidence. It records, for each capture: an ISO capture instant; total marker count; per-type marker counts; and for `AUTO_BASAL_DELIVERY` only, the sorted set of timestamp **minute buckets** (the first 16 characters of the ISO timestamp). Insulin amounts and all other values were deliberately never written to disk by the capture script.

Counting rule, stated before the result: a slot is present in a capture if its `AUTO_BASAL_DELIVERY` minute bucket appears in that capture's set. The before/after comparison is a set difference between the two captures' bucket sets.

| | capture 1 | capture 2 |
|---|---|---|
| captured at (UTC) | 2026-12-06T09:07:40.937Z | 2026-12-06T09:17:09.855Z |
| all markers | 170 | 172 |
| `AUTO_BASAL_DELIVERY` | 148 | 150 |
| `INSULIN` | 17 | 17 |
| `MEAL` | 3 | 3 |
| `AUTO_MODE_STATUS` | 1 | 1 |
| `LOW_GLUCOSE_SUSPENDED` | 1 | 1 |

Interval: 9.5 minutes. Same account, same version (`display/message`, `dataPath: cumulus`), same bridge process sequence.

## 2. The before/after result (OBSERVED)

- Buckets present in capture 1: 148.
- Buckets present in capture 2: 150.
- Added in capture 2: `2026-12-06T09:04`, `2026-12-06T09:09`.
- Removed in capture 2: none.
- Net change: +2.

Both added buckets are **earlier** than capture 2 and at least one is earlier than capture 1's instant (`09:04` < `09:07`). So the later fetch added markers into a window the earlier fetch already covered. The marker set grew by append; no existing bucket was revised or dropped.

## 3. What this closes and what it does not

**Closes:** the area's own close condition is met — a later fetch added markers into an earlier gap, with both fetches committed in aggregate form. A gap observed at one instant is not proof of zero delivery, because the slot can populate afterwards.

**Does not close:** the second half of the area's question. Nothing here shows an amount for a back-filled marker, so it cannot distinguish "delivery happened and was later logged" from "a marker was logged later for a slot that had no delivery". `bolusAmount` is still not established as delivered basal — that was CA's limit and it stands. Nor is the five-minute bucket width established for v13 markers: CA showed v13 drops `index`, and this aggregate has minute resolution only. A permanently absent slot remains unexplained.

**INFERRED, and labelled as such:** that the two added buckets represent delivery events that had not yet propagated at capture 1. The alternative — that they represent something first created between the two fetches — is not excluded by two captures.

## 4. Why no raw payload was committed

`AGENTS.md` §4 forbids credentials, real patient identifiers and unredacted internal hostnames; §11 forbids this repo performing token exchange. The owner supplied a reduced aggregate rather than a payload so that the area could close without either. The capture script lives in the owner's bridge repository, not here. Nothing in this finding is a vendor statement; Medtronic publishes no API documentation for this route.

## 5. Successor

A third capture, or a capture at a longer interval, with the same counting rule and still minute-bucket only, would show whether growth continues or converges — and whether any bucket ever disappears. That would turn "late arrival happens" into a bounded statement about how late. Filed as successor **CC**.
