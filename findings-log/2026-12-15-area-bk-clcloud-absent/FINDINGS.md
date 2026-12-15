# Area BK — Does the `clcloud.*` data leg answer **200 with an error body** for OTHER absent objects, or is `v12/discover` a one-off?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED — cannot be probed without an authenticated `clcloud.*` token; the one known case stands.
**Requests: 0 of a 0 cap.** Offline review.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction; this lane's blocker is an authenticated token for a different login path, not authorised for this pass.

## What is established (OBSERVED)

- `GET https://clcloud.minimed.eu/connect/carepartner/v12/discover/android/3.6` returns **HTTP 200** carrying a 282-byte S3 `<Error><Code>NoSuchKey</Code>` document; v11 (20,345 B) and v13 (20,256 B) serve real JSON at the same path shape; the same path on `carelink.minimed.eu` is a flat 404, 0 B [source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md].

## Verdict

Testing other absent keys on `clcloud.*` requires a token the bridge does not hold for that leg, so the generalisation question cannot be answered in this pass. Closing UNDETERMINED; the existing caution (status-only scores on `clcloud.*` are unsound where the body is unread) remains the rule.

## Successor DT

**With an authenticated `clcloud.*` token and a bounded absent-key list (≤6 keys, ≥2.5 s spacing), do other absent objects also return 200 with an S3 error body?** Blocker: a `clcloud.*` credential. Closes when at least one other absent key is read with its body, or a bounded attempt records that the token still cannot be obtained. Non-duplicate: BK recorded the one known 200-error case; DT tests generalisation.
