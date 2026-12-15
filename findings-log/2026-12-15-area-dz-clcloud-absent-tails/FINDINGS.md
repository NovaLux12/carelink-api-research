# Area DZ — does `200` + S3 error body generalise to other absent `clcloud` objects? (2026-12-15)

**Verdict: NEGATIVE.** On the anonymous-reachable leg, absent `discover` tails do
**not** produce `200` + an S3 error body. All four absent tails returned `200` with
a genuine `discover`-shaped JSON document (14.5–19.3 KB, `application/json`). **Zero**
S3 error bodies in five reads. The `200` + `NoSuchKey` cell recorded on 2026-11-28 is
specific to the **v12 base path**, not a property of absent objects on `clcloud.*`.

**Claim:** #381 · **Requests: 6 of a 6 cap.**
**Methods used: GET** (six, all anonymous, no token exchange, no POST).
**Delay:** ≥2.5 s, measured floor — 5 enforced gaps, 14.08 s wall for 6 requests.
`body_mtime_ns` floor for the run: `1797329987911633444` (every body older than that
would have been stale; bodies were written to a temp dir and deleted after parsing —
no raw body is retained in this lane).
**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15 —
read-only probe of public endpoint.

---

## 1. The method was replicated, but not the authentication state

The source observation
([source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md])
is explicit that the `200` + `NoSuchKey` read was made **with a valid bearer token**.
This run is anonymous, and the difference is load-bearing, not incidental:

| path | status | bytes | meaning |
|---|---|---|---|
| `v12/discover/android/3.6` (this run, anonymous) | **401** | 36 | token-gated; the 200 cell is unreachable without a token |
| `v12/discover/android/3.6` (source, authenticated) | 200 | 282 | S3 `NoSuchKey` XML |

The pinned suite already asserts the anonymous `401`
(`regression/hurl/04-deep-surface.hurl:39-40`), so this is a **confirmation of a
pinned value, not a contradiction of the source**. The source read stands; it simply
cannot be re-observed from an unauthenticated position. What *is* anonymously
reachable is the **v13** leg, and that is where the generalisation test had to run.

## 2. Results

Bounded list: same host, same route family, same `{platform}/{version}` tail shape as
the observed cell. Control first so a harness fault would be visible before any absent
cell was read.

| # | path | status | bytes | sha256 (first 12) | content-type | body kind |
|---|---|---|---|---|---|---|
| 1 | `v13/discover/android/3.5` | 200 | 20,256 | `192c47c062d7` | `application/json;charset=utf-8` | discover JSON |
| 2 | `v13/discover/android/3.4` | 200 | 19,283 | `7469d22a2982` | `application/json;charset=utf-8` | discover JSON |
| 3 | `v13/discover/android/3.10` | 200 | 18,106 | `2a1d6f95c1ae` | `application/json;charset=utf-8` | discover JSON |
| 4 | `v13/discover/android/2.0` | 200 | 14,560 | `ad2d8efb75d4` | `application/json;charset=utf-8` | discover JSON |
| 5 | `v13/discover/android/99.9` | 200 | 18,106 | `d5a4ccd5f0f5` | `application/json;charset=utf-8` | discover JSON |
| 6 | `v12/discover/android/3.6` | 401 | 36 | `d551247201fc` | `application/json` | auth error |

**Control fidelity.** Row 1 matches the known-good control byte-for-byte in length
(20,256 B) and in sha256 (`192c47c0…`), so the harness read real documents and the
comparison is sound.

**No row carried an S3 error body.** The XML `Code` field was empty for all five
200s; no body began `<?xml`; all five began `{"config"`.

## 3. The finding that matters more than the generalisation question

Row 5 requested a version that **cannot exist** — `android/99.9` — and received
`200`, 18,106 bytes, `application/json`, a `discover`-shaped document.

> **OBSERVED.** Two absent tails (`3.10`, `99.9`) returned byte-identical lengths
> (18,106) with different sha256 digests; `3.4` returned a distinct 19,283 B document
> and `2.0` a distinct 14,560 B one.

So on the v13 leg the `{version}` tail is **not** an object key that can miss. The
route answers regardless of the tail requested. This is the *inverse* of the 2026-11-28
trap and it is the more dangerous one for this repo:

> **A `200` with a real-looking `discover` document does not prove the requested
> version exists.** Status is not the only untrustworthy signal on `clcloud.*`; the
> payload is not a per-version oracle either.

`docs/10`'s version axis and any claim of the form "v13 serves `android/X`" cannot be
supported by a `200` from this route. It needs a field **inside** the document that
varies with the tail, and this run did not establish that such a field exists.

**INFERRED (assumptions stated).** The source's error body named the key
`android/3.6` — i.e. on v12 the tail *was* resolved as a bucket key, and missed.
That is coherent with v12 being a direct object-store prefix and v13 being answered by
something that does not look up the tail at all. *Assumption:* the two base paths share
a host but not a serving mechanism. Not established by this run, and one anonymous read
cannot separate "v13 generates the document" from "v13's bucket happens to hold a
wildcard/fallback object".

**Not established:** whether `3.10`/`99.9` share a length because the document echoes
the requested tail at fixed width (`"3.10"` and `"99.9"` are both 4 characters) — `2.0`
is 3 characters and materially **smaller** (14,560), which cuts against a pure echo
explanation. Left open rather than guessed.

## 4. What this closes

**Closes** the open question in the source file §6 ("whether the same 200-with-error-body
pattern affects other `clcloud` paths"): for **absent tails** on the anonymously
reachable `discover` leg, it does not. The pattern is confined to the unbacked **v12
base path**, which is token-gated.

**Does not close** whether an *unbacked base path* other than v12 returns `200` + S3 XML
when authenticated — that is the only remaining shape in which the pattern could
generalise, and this run could not reach it. See §5.

**Does not change** the standing rule that `clcloud.*` status codes are not trustworthy.
It sharpens it: **the body is not trustworthy alone either** — a well-formed `discover`
document can be returned for a version that does not exist.

## 5. Proposed successor — unbacked base paths, authenticated

The untested axis is the **base path**, not the tail. A bounded successor, needing an
owner-supplied token (no token exchange by the run):

1. `GET /connect/carepartner/v12/discover/android/3.6` **authenticated** — re-observe the
   source cell, confirm the 282 B / `NoSuchKey` reading still holds on 2026-12-15.
2. `GET /connect/carepartner/v14/discover/android/3.6` **authenticated** — v14 is `403`
   anonymously (pinned, `04-deep-surface.hurl:42-43`); if it returns `200` + S3 XML with a
   token, the pattern generalises to unbacked base paths and the verdict flips.
3. `GET /connect/carepartner/v13/discover/ios/3.6` anonymous — the platform axis, to test
   whether the tail-indifference in §3 is platform-wide.
4. If (1) or (2) yields `200` + XML, add one certainly-absent base path
   (`v99/discover/android/3.6`) to separate "unbacked base path" from "any unknown path".

Cap 4, GET only, ≥2.5 s between same-host requests. Success condition for a **positive**
generalisation: an authenticated `200` whose body begins `<?xml` and carries
`<Code>NoSuchKey</Code>` on a base path other than v12.

## 6. Files

- `results.jsonl` — one record per request: status, bytes, sha256, content-type, body
  kind, XML `Code`, `body_mtime_ns`. No raw body, no header, no request id.
- `probe.sh` — the six-request harness; deletes each body after parsing.
- `runmeta.txt` — request count, cap, delay, `body_mtime_ns` floor.

[source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md]
