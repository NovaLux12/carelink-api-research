# Correction to area CB — markers do NOT back-fill into an earlier gap

**Date:** 2026-12-06. **Corrects:** `findings-log/2026-12-06-area-cb-marker-backfill/FINDINGS.md` and the CB closed-table row added in PR #290.

**Requests: 0 of a 0 cap in this repository.** The three captures were supplied by the account owner through his own bridge under explicit authorisation; this pass sent no `GET`, `OPTIONS` or `POST`, exchanged no token, and made no live-account access of its own. No `results.jsonl` by design — this repository issued no request, so there is no row to write. **Methods used: none.** **Delay:** the `≥ 2 s` between requests rule is satisfied vacuously at zero requests (0 gaps). The supplied captures were 9.5 min and 57 min from the first. The gate's pinned 05 suite is a separate CI process, not this pass's traffic.

## What CB claimed, and why it was wrong

CB compared the *set of minute buckets* between two captures and found two buckets present in capture 2 but not capture 1: `2026-12-06T09:04` and `09:09`. It called these "added into an earlier window" because both were earlier than capture 2's **instant** (09:17), and `09:04` was earlier than capture 1's instant (09:07).

That comparison used the wrong boundary. The relevant boundary is the **end of the marker window carried by each capture**, not the wall-clock instant at which the capture ran:

| capture | captured at UTC | earliest bucket | latest bucket | count |
|---|---|---|---|---|
| 1 | 09:07:40.937 | 2026-12-05T09:29 | 2026-12-06T08:59 | 148 |
| 2 | 09:17:09.855 | 2026-12-05T09:29 | 2026-12-06T09:09 | 150 |
| 3 | 10:05:03.359 | 2026-12-05T09:59 | 2026-12-06T09:54 | 153 |

Capture 1's window ended at **08:59**. Both "added" buckets are **after** that. They are new slots appearing at the leading edge, not markers arriving late inside a window already seen.

## What a third capture shows (OBSERVED)

A third capture 57 minutes after the first, using the identical counting rule and reduced aggregate, gives:

- capture 1 → 3 added: 9 buckets, all at or after `09:04` — all beyond capture 1's window end.
- capture 1 → 3 removed: 4 buckets — `2026-12-05T09:29`, `09:34`, `09:39`, `09:54` — all at the trailing edge of the ~24-hour window.
- capture 2 → 3 added *inside capture 2's window* (≤ `09:09`): **0**.
- capture 1 → 2 added *inside capture 1's window* (≤ `08:59`): **0**.

**Across three captures, no marker was ever added into a window an earlier capture already covered.** The marker set moves forward: new slots enter at the leading edge, old slots leave at the trailing edge.

## Corrected verdict

- **CB's positive ("markers back-fill into an earlier gap") is withdrawn.** It was an artefact of comparing against the capture instant instead of the window boundary.
- **CC closes NEGATIVE:** growth does not converge in the sense posed, because there is no back-fill to converge. The set advances with the ~24-hour retention window.
- The original question — what a *within-window* gap means — remains where CA left it: **UNDETERMINED**. The holes seen in the first capture (148 markers over a ~24-hour window) are not filled by later captures; they persist until they roll out of the window. That is still distinct from "zero delivery" and from "unlogged delivery". No amount evidence was committed in any of the three captures.

## Method note

The aggregate records only minute buckets, which was sufficient: window boundaries are readable to the minute and the added/removed buckets differ by many minutes. No values, identifiers or tokens were committed in any capture. All three captures were taken by the account owner through his own bridge under explicit authorisation; this repository sent zero requests and performed no token exchange.

## Why this correction matters

A consumer that treated CB's verdict as "a gap will fill later" would be wrong. The defensible reading is the opposite: **a gap present in a capture is stable for as long as that slot remains inside the window**. That is useful for any future basal-series work — it means an absent slot is a durable absence, not a pending arrival — but it still does not license calling it zero.
