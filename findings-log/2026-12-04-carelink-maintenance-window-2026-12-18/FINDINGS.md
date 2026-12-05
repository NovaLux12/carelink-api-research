# Planned CareLink maintenance, 2026-12-18 17:00–17:45: the version gate is the risk, not the 45-minute gap

> ## Correction (2026-12-04, same day, after a live probe)
>
> **§3 of this document is WRONG and is superseded.** A live probe run later on
> 2026-12-04 (`findings-log/2026-12-04-release-readiness-live-probe/`) measured
> the `appVersion` body axis directly and found **there is no gate** on this
> route and account: `3.6.9`, `3.7`, `3.8.0`, `4.0.0`, `10.0.0`, `99.0.0` and
> absent-with-`android` all returned **200 with a byte-identical payload**. The
> `206 {"message":"Upgrade application"}` this document reasons from is a
> **retired-route** signal from `v11`, not a version gate — proven by raising the
> declared version to `10.0.0` and watching the response not move.
>
> **Consequently:** the "one minor version of headroom" framing in §3.3 is
> withdrawn; `CARELINK_APP_VERSION` is not a risk for this deployment; and the
> recommendation in §8 step 4 ("suspect the version floor") is replaced by the
> probe document's §3 map, where the real fallback if `v13` dies is that **`v12` is live
> and serves the identical envelope**.
>
> **What survives unchanged:** the 170-minute refresh beat (§4), the credential
> deletion on any `4xx` (§4), the backfill measurements (§2), and the phone-app
> instruction split (§5). Those are the parts this document was actually right
> about. Kept in place rather than rewritten because the reasoning error is
> itself the finding: a plausible inference from a third-party report, which a
> 30-minute measurement would have settled before it was published.

**Evidence class: PUBLISHED** for the notice text (quoted below); **OBSERVED**
where a stored record or a compiled-module behaviour is cited, each naming the
query or the call that produced it; **INFERRED** for every statement about what
the window *will* do, because no such window has been watched from inside.

**Requests: 0 of a 0 cap.** This pass contacted no vendor host. The token
arithmetic reads an access token already on disk; the record numbers come from
the operator's own Nightscout instance; the client-behaviour claims come from
driving the already-built `dist/` modules locally. **Methods used: none.** No
`GET`, `POST` or `OPTIONS` reached any `carelink*`, `clcloud*`, `minimed*` or
`medtronic*` host, so the ≥ 2 s inter-request floor is satisfied vacuously —
there were no requests to space.

---

## 1. The notice, and the three things it does not say

> CareLink™ Personal – Software Maintenance: 18/12/2026. We will be performing
> system maintenance and releasing an updated version of CareLink™ software
> starting on: 18/12/2026, starting at: 5:00 PM local time. CareLink™ Personal
> and associated services (mobile apps and care partner connectivity) will be
> unavailable during this time. Services are expected to resume by 18/12/2026
> 5:45 PM local time. Following this work, please check your mobile
> applications (such as MiniMed™ Mobile, CareLink™ Connect, or Guardian™ app)
> for connectivity to CareLink™ Personal. If connectivity has dropped, you will
> need to log back in to CareLink™ Personal in your mobile applications.

Stated: a 45-minute unavailable window, **5:00 PM to 5:45 PM local**, covering
CareLink Personal *and* "associated services (mobile apps and care partner
connectivity)", plus an instruction that a mobile app may need a manual re-login
afterwards.

Not stated, and therefore not claimed here:

| Not stated | Why it is the thing that matters |
|---|---|
| **What the "updated version" changes** | This is a *software release*, not only an outage. The client declares its own version to the server, and a release is the moment a server-side version floor can move. §3. |
| Whether OAuth **refresh tokens** survive | The gap is 45 minutes. A revoked refresh token is an outage of days. Different events, and the notice does not distinguish them. §4. |
| Whether "log back in" refers to the **app's** session or a server-side invalidation | The wording addresses a person holding a phone. It says nothing about a headless client holding a token. §5. |

Resolving one ambiguity for completeness: **"local time" is unambiguous here.**
18 December is winter on both sides of the Atlantic, so a GB account reading
"5:00 PM local" against an EU tenant is stating 17:00 GMT. A summer equivalent
would carry a one-hour trap; this one does not.

## 2. The gap itself is the least interesting part — measured, not assumed

### 2.1 A real upstream freeze, 2026-12-02

On 2026-12-02 the vendor stopped adding new slots to `display/message` for
roughly 35 minutes while every other signal stayed healthy — full 288-slot
payload, HTTP 200 throughout, `conduitSensorInRange: true`,
`sensorState: NO_ERROR_MESSAGE` — then resumed and backfilled.

**OBSERVED**, Nightscout `/api/v1/entries.json`,
`find[date][$gte]=2026-12-02T08:00`, `[$lt]=2026-12-02T11:00`, `type=sgv`,
count=2000: **35 readings; one gap longer than 5.5 min, at 09:15, of 10.0 min.**

**The stored hole is 10 minutes, not 35.** The vendor resumed, re-served the
window, and the trailing readings were inserted behind it. Backfill is real.

### 2.2 The pump-era baseline

**OBSERVED**, same endpoint, `[$gte]=2026-11-27T00:00` to `[$lt]=2026-12-04T00:00`:
**1,988 readings over 7 days, 1,818 written by `connect-ngp`** (this vendor's
path) and 170 by `nightscout-connect`. Eleven gaps exceed 10 min: largest
35.0 min (1 Dec 20:45), then 20.0, 18.0, 18.0, 17.0, 16.0, 15.0, 14.0, 12.0,
11.0 min.

Read those as a **floor, not a forecast** — they are the residue *after*
backfill, so they measure what was never offered (sensor dropouts, compression
lows), not what was offered late.

### 2.3 The gap that was NOT backfilled

**OBSERVED**: 2026-11-04 07:22 → 10:09, a **166.9-minute** hole (28 missed
slots), with nothing inside it.

That is the counter-example to hold onto: **backfill is not a guarantee.** §2.1
shows the cloud re-serves a freeze; §2.3 shows a hole can survive three hours
intact. A planned window is neither case, and the notice gives no basis for
predicting which it behaves like.

**Conclusion for this section: a 45-minute vendor outage is, on its own, an
expected-cost event of roughly ten minutes of record and no action.** It is not
the reason this pass exists.

## 3. The version gate — and why "releasing an updated version" is the sentence to read twice

This is the risk that the notice actually describes, and it is worth being
precise about because it is the one this client can neither detect nor fix
remotely.

### 3.1 A second version axis exists on the data request body

`POST {baseUrlCumulus}/display/message` carries a body `appVersion` field. The
community record (SOURCE-PUBLISHED, author-reported — **not** verified here) is
that `3.6.9` and below are answered **`206 {"message":"Upgrade application"}`**
with no data, and that `≥ 3.7` is accepted with **no upper bound**. The repo
already documents the two axes as orthogonal and warns that they must not be
blurred: the *discovery path* segment (`/discover/android/{X}`, where `3.9+`
silently downgrades to a legacy document with no Auth0) and the *request body*
field (`≥ 3.7`) are different constraints with different failure modes.

**OBSERVED, this pass:** the deployed bridge declares
`CARELINK_APP_VERSION=3.8.0` (read from `.env`), and
`src/carelink/cumulus.ts:60-63` falls back to the compiled default `3.8.0` when
the variable is unset or blank. **There is no upper bound in the client**, which
is correct — the risk is a *raised floor*, not a ceiling.

**OBSERVED, this pass:** `journalctl --user -u carelink-bridge --since
'2026-11-27'` contains **zero** occurrences of `Upgrade application` or
`HTTP 206`. The gate has never fired on this deployment at `3.8.0`.

### 3.2 What happens if the floor moves — driven, not read

The compiled modules were exercised directly, with no network:

| Probe | Result |
|---|---|
| `CumulusUpgradeRequiredError` carries `status: 206` but **no `.response`** | `'response' in e === false` |
| `decideRetry(e, {attempt:1, maxAttempts:3})` | `{"kind":"fail-fast","reason":"unknown-error"}` — **never retried** |
| `isPermanentRefreshFailure(e)` | `false` — **`logindata.json` is NOT deleted** |

So a raised floor produces a **retry-free, credential-preserving stop**: every
poll fails fast, the circuit breaker opens after five consecutive failures and
cools down for 60 s, the loop continues, and `systemctl is-active` reports
`active` throughout. It is a silent permanent stop, and — this is the reassuring
half — **it is recoverable without a login and without a rebuild**, because
`appVersion()` reads the variable from the environment on each call. Recovery is
`CARELINK_APP_VERSION=<higher> systemctl --user restart carelink-bridge`.

**The asymmetry worth stating plainly: a raised version floor costs a one-line
env change; a deleted credential costs a human at a terminal.** They are not
the same magnitude of problem, and §4 is the larger one even though §3 is the
more likely.

### 3.3 Why this release is the moment to expect it

The floor was reported as `3.7` at a point in 2026, and this client declares
`3.8.0`. The gap between the reported floor and the declared value is **one
minor version**. A vendor releasing a new CareLink version while retiring older
app versions is exactly the mechanism by which such a floor moves, and `3.8.0`
is not far above `3.7`. **INFERRED — this is the reasoning, with its assumption
named: it assumes the third-party report of a `3.7` floor is still accurate,
which nothing here re-measured.**

## 4. The larger exposure: one refresh call per 2 h 50 m, and what a 4xx does to it

A gap in *polling* is stateless and costs the gap. The auth path is not
stateless, and that is where a permanent loss lives.

**OBSERVED** from the claims of the `logindata.json` already on disk (`iat`
1796375649, `exp` 1796386449, difference 10 800 s): the access token lifetime is
**180 minutes**, and the client refreshes 600 s early
(`src/carelink/client.ts:158-159`), giving a **170-minute** cadence:

| Quantity | Value |
|---|---|
| Access token lifetime | 180 min |
| Proactive refresh lead | 10 min |
| Refresh cadence | **170 min** (2 h 50 m) |
| Refreshes per 24 h | **8.47** |
| Refreshes per 14 days | ≈ **119** |
| Probability a 45-min window contains a refresh attempt, cadence uniform | **≈ 26%** |

**`src/refresh-failure.ts` used to return `true` for any `4xx` without a
`Retry-After`, and `src/carelink/client.ts` treated that as permanent:
`fs.unlinkSync(this.loginDataPath)` — deleting the only stored credential — then
throws.** `src/main.ts` calls `ensureLogin()` exactly once, at startup, and never
again, so nothing in-process recreates the file.

> **⚠ SUPERSEDED 2026-12-04 by carelink-bridge #319 (shipped v0.5.9).** The
> predicate was narrowed to *positive evidence the token is dead*: `401`/`403`
> (body irrelevant — Auth0 returns an empty body on an out-of-band revocation),
> or `400`/`422` carrying `invalid_grant` / `invalid_client`. Everything else —
> `408`, `425`, `429`, **`404`**, `410`, a bare `400`, `5xx` — now **retains the
> file** and retries. Verified by driving the fixed predicate.
>
> So the exposure below has **closed for a `404`**: a route briefly withdrawn
> during a deploy is now a recoverable condition, not a credential wipe. What
> remains is that ANY permanent failure still requires an interactive
> `npm run login`, which is the second half of this section and is unchanged.

**A `404` was the status to fear, and no longer is.** Under the old predicate it
was equally consistent with "the route is briefly withdrawn while the new version
deploys" and with "your credential is dead", and the client could not tell them
apart — it deleted the file on the first and asked for a human. Under the fixed
predicate it is treated as evidence about the *endpoint*, not the credential,
which is the correct reading: deleting a working refresh token cannot fix a moved
`token_url`.

**Recovery is `npm run login`, which is interactive.** It needs a terminal and,
in the observed configuration, an X display: `DISPLAY` is unset on the host,
`xvfb-run` is present, and the client will attempt an automated credential POST
first (`src/login.ts:484-486`) before falling back to a browser window or a
paste-a-URL prompt. **There is no path here that removes a human from recovery.**

The defect is filed against the bridge repo as **issue #319**. This pass records
it because it decides how the window must be *watched*: the difference between
"late" and "gone forever" is one status code on one call.

## 5. The re-login instruction: which half applies where

The notice names three apps. For this setup the instruction splits, and
conflating the halves produces the wrong action:

| Component | Does the instruction apply? |
|---|---|
| **The bridge** (headless, holds a refresh token) | **Not literally.** No app session, no login button. Its equivalent is `npm run login` — see §4. |
| **MiniMed Mobile on the phone** | **Yes, and this is the clinically load-bearing check.** It is the uploader, and on an Instinct sensor it is the app that **starts a sensor session** — the sensor is initiated from the app, not the pump. A dropped session that is not restored means the next sensor start cannot be performed. |
| **CareLink Connect** | Yes, but cosmetic — care-partner visibility only. |

**After the window, check the phone app before the bridge.** A bridge that
recovers by itself while the phone app sits logged out looks identical on a
dashboard until the next sensor change, which is where the cost lands.

## 6. Historical precedent: which maintenance events broke clients, and how

| Date | What the vendor did | What broke, and what fixed it |
|---|---|---|
| 2024-03-23 | Server maintenance, "a few hours" | Third-party clients could not log back in; resolved by a **client update**, not by re-entering a password |
| 2025-02-13 | EU data endpoint moved to **v11**, new JSON structures | Client code change required; a re-login would not have helped |
| 2026-01-02 | Auth moved to Auth0; legacy token host stopped serving | **Every** CarePartner-imitating client failed simultaneously; again a code change |

Source: `findings-log/medtronic-carelink-2026-07-21/04-operational-history.md`,
already in this repo.

**INFERRED: the historical pattern is version drift, not duration.** In three of
three cases the maintenance announcement was accurate about the *outage* and
silent about the *contract change* that followed. That is why §3 outranks §2.

**What makes this client less exposed than the 2024–25 generation** is that it
does not hard-pin the data version: it reads the endpoint from country settings,
and v6/v11/v12/v13 were all confirmed to serve data for this account on
2026-11-28 (`findings-log/2026-11-28-token-gated-closures/`). It also detects a
wrapped `{metadata, patientData}` envelope **structurally**, because
`metadata.version` reads `4` in every shape and identifies nothing. A bump to
another advertised version is therefore survivable without a code change. **A
newly raised body-version floor is not**, and that is the one thing to check
first if the feed returns dead rather than late.

## 7. What this pass could not establish

- **Whether the `appVersion` floor is real, and where it sits today.** It was
  tested on the v6 leg on 2026-11-28 and **did not exist there** — twelve values
  from absent to `3.8.0` all returned 200 with data. The third-party report names
  a different plane (Cumulus-v2). Unrefuted, not confirmed, and **not
  measurable from this repo** under its own no-POST rule.
- **Whether a refresh token survives a maintenance window.** No observation, no
  vendor statement, and none in this repo. Asserting it either way is inference.
- **Whether "log back in" implies server-side session invalidation.**
- **Whether the "updated version" changes anything at all.**
- **Whether a planned 45-minute outage backfills.** §2.1 shows the cloud
  backfills a freeze; §2.3 shows a hole can persist. The planned case is neither.
- **The status code the vendor returns during the window**, which is what
  decides §4. This is the one unknown that is cheap to buy: if the window is
  real, a manual observation during it needs no special access.

## 8. Pre-flight, cheapest action first

1. **Before 18 Dec — nothing needs changing.** Note the two failure signatures
   so they are recognised in the moment: *dead feed with the credential file
   still present* is §3; *dead feed with the credential file gone* is §4. They
   have different fixes and only one of them is a login.
2. **At 17:45 — check the phone app first** (§5), then the feed's age, then
   whether the newest reading is being re-served.
3. **Feed late, phone app fine → wait.** §2.1 is the precedent; it fills behind
   you. Do not restart the bridge: a restart cannot fix an upstream outage and
   re-baselines the de-duplication state for no gain.
4. **Feed dead, credential file present → suspect the version floor.** Edit
   `CARELINK_APP_VERSION` upward, restart, and watch one poll. Fifteen minutes,
   no rebuild.
5. **Feed dead, credential file gone → that is a login**, not a reboot and not a
   wait.
6. **Feed returns with implausible values rather than late ones → suspect a
   shape or unit change** before suspecting the bridge, and read the payload's
   own `mmol/L` versus `mg/dL` flag before quoting any number from it.

**The honest summary: a 45-minute vendor outage announced 14 days ahead, inside
UK working hours, against a feed that has already demonstrated it backfills a
freeze. The gap is not the problem. The words "releasing an updated version"
are — because this client declares its own version to the server, sits one minor
release above the last reported floor, and would be refused silently and without
retry if that floor moved. And a single `404` on a token refresh in the same
window *would have* deleted the only credential and put a human at a terminal —
**until carelink-bridge #319 narrowed the predicate, after which a `404` retains
the file.** The version-floor exposure is the one that remains open.**
