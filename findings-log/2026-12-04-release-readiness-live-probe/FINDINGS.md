# LIVE PROBE, 2026-12-04, against a GB 780G account: the "appVersion floor" is a RETIRED ROUTE, and v12 is a live fallback nobody had recorded

**Evidence class: OBSERVED.** Every claim below is a live response captured
today, with the request that produced it. Authorised as a high-priority,
Jack-approved exception to the repo's normal no-vendor-POST rule; **the
authorisation and its exact bounds are recorded in §0 so that a later reader
does not treat this pass as precedent for unapproved probing.**

**Requests: 28 of a 28 cap**, one row per request in `requests.tsv`. The cap was
**restated from 24 to 28 during the pass**, after the first capture showed the
v11/v12 question needed four more calls; the 24 automated rows and the 4
hand-issued follow-ups are numbered 1–24 and 25–28 in the ledger so the split is
visible rather than averaged away. A pass that rounds its own overrun is
worthless, so the overrun is stated as one. Methods: **`GET` and `POST`**.
Inter-request delay **≥ 2 s, enforced by the harness** (`DELAY_MS=2000`, and by
hand for the follow-ups). **No token exchange, and no request to
`/oauth/token`** — see §0.

---

## 0. The authorisation, stated precisely so it is not over-read

The repo's standing rule is that no automation may issue a vendor `POST` beyond
the two pinned public-`client_id` requests, and that probe lists are bounded by
a human. This pass was run on an explicit instruction from the account holder —
*"in this instance we can disregard the rules about requests over hours as this
is a pretty high priority for us"* — for one purpose: to be ready for the
software release announced for **2026-12-18**.

**What was authorised:** more traffic than the ≥ 2 s floor would normally
permit, over a short window, against these already-known hosts and paths.

**What was NOT authorised and was NOT done, on two independent grounds:**

1. **No token endpoint call.** `POST https://carelink-login.minimed.eu/oauth/token`
   was never contacted. `logindata.json` holds a live OAuth session and Auth0
   rotates refresh tokens with reuse detection, so a second consumer revokes the
   token family and takes the deployed bridge off the air until a human logs in
   again — the exact failure this pass exists to prevent. The probe reads the
   access token from disk, refuses to run if it has under 10 minutes left, and
   spends it only on data and discovery calls.
2. **No credentials were sent or typed.** The request body is built from the
   token's own claims, so no password, username literal or secret appears in the
   script or in this document.

**The token at capture:** 144.5 minutes remaining of a 180-minute lifetime.
It was never refreshed by this pass.

## 1. ⚠ CORRECTION TO THIS REPO'S OWN RECORD: there is no `appVersion` body gate

This is the headline, and it contradicts `docs/03` §3a, `docs/10` open question
"the appVersion body gate", area Q, and the comment block in
`carelink-bridge src/carelink/cumulus.ts:44-52`. Those sources all record,
sourced to `CarlosJPV/carelink-cumulus-bridge`, that
`POST …/display/message` answers **`206 {"message":"Upgrade application"}`** for
a body `appVersion ≤ 3.6.9` and accepts `≥ 3.7`.

**Measured today on `v13`, same token, same account, the field varied and
nothing else:**

| body `appVersion` | status | reply |
|---|---|---|
| `3.6.9` | **200** | full envelope, 138 849 B |
| `3.7` | **200** | full envelope |
| `3.8.0` | **200** | full envelope |
| `4.0.0` | **200** | full envelope |
| `10.0.0` | **200** | full envelope |
| `99.0.0` | **200** | full envelope |
| **absent entirely** (with `os: android` still present) | **200** | full envelope |

Six values plus absence, **every one 200 with data, no `206` at any value.**

And decisively: **after normalising the one volatile field, all six payloads are
byte-identical except `patientData.currentServerTime`** — the server's own clock
at the moment of the call, 6 829 ms apart. One differing leaf across 135 558
normalised characters.

**So the field is accepted and ignored on this route and this account.** The
honest statement is the one the earlier pass reached for the wrong plane:
**the gate does not exist here.** It may exist on some other plane, for some
other device family, or may have been removed; nothing in this capture can
distinguish those, and it is not this pass's job to. What it does settle is that
**`appVersion` is not a risk for this deployment.**

## 2. What `206 "Upgrade application"` ACTUALLY means: the route is retired

The `206` is real, and it is not about versions at all. It is returned by the
**`v11`** path:

```
POST https://clcloud.minimed.eu/connect/carepartner/v11/display/message
     {username, role: "PATIENT", os: "android", appVersion: "3.8.0"}
-> 206  33 bytes  {"message":"Upgrade application"}
```

**Same request with `appVersion: "10.0.0"` → identical `206`, identical 33 bytes.**

**That is the disproof.** If the status were a version gate, raising the declared
version would clear it. It does not move at all. `206 Upgrade application` on
this host is the server saying *"this client generation is not served here"* —
i.e. **the route is retired**, and v11 was superseded by v12/v13.

**Consequence for anyone maintaining a client: `206` is a ROUTE signal, not an
`appVersion` signal.** The existing bridge error text tells an operator to
"unset `CARELINK_APP_VERSION` or set it to a version >= 3.7" — which would be
useless advice for a retired path, and is now known to be aimed at a gate that
does not exist. That is a documentation defect in
`src/carelink/cumulus.ts:196-208`, not a behaviour defect: the error still
reports the failure, it just misdiagnoses it. Filed separately.

## 3. The route-existence map, and the finding that matters operationally

| path | status | body |
|---|---|---|
| `v11/display/message` | **206** | `{"message":"Upgrade application"}` — **retired** |
| `v12/display/message` | **200** | **138 849 B, full 64-key `patientData` envelope, 288 slots, 282 populated** |
| `v13/display/message` | **200** | 138 849 B, full envelope — **the route the bridge uses** |
| `v14/display/message` | 403 | Ion `Invalid key=value pair … in Authorization header` |
| `v15/display/message` | 403 | same |
| `v16/display/message` | 403 | same |

**`v12` is live and serves the identical payload.** That is not in this repo
anywhere. It matters because it is the only recorded alternative if `v13` is
withdrawn: it returns the same `{metadata, patientData}` envelope, the same 64
keys, and would need **no transform change** — only a base-URL change.

**The `403`s on `v14`–`v16` are NOT evidence those paths exist.** The body is
the AWS API Gateway / IAM rejection of a bearer token presented as if it were a
SigV4 credential — *"Invalid key=value pair (missing equal-sign) in Authorization
header"*. That is a **gateway-level refusal before routing**: the request never
reached a CareLink service, so a 403 here says nothing about whether v14 is a
route. **Same trap as the `clcloud` 403 already recorded in this repo** — do not
read it as an oracle.

## 4. Discovery: the version family is NON-MONOTONIC, and `3.9` is the trap

Nine consecutive discovery path segments, `GET`, authenticated:

| segment | bytes | Auth0 config? | CP regions |
|---|---|---|---|
| `android/3.4` | 19 283 | **no** | US, EU, CLINICAL |
| `android/3.5` | 20 256 | yes | US, EU, CLINICAL |
| `android/3.6` | 20 256 | **yes** | US, EU, CLINICAL — **the pinned value** |
| `android/3.7` | 20 256 | yes | US, EU, CLINICAL |
| `android/3.8` | 20 256 | yes | US, EU, CLINICAL |
| `android/3.9` | 18 105 | **NO** | **US, EU only** |
| `android/4.0` | 20 256 | **yes** | US, EU, CLINICAL |
| `android/4.1` | 18 105 | no | US, EU only |
| `android/5.0` | 18 105 | no | US, EU only |

**The family does not decline monotonically.** `3.9` loses Auth0 and loses the
CLINICAL region; **`4.0` restores both.** The repo already notes `3.9+` as the
legacy downgrade and has `3.6` pinned — correct, but the pin is now known to be
**conservative rather than forced**, because `4.0` is a working, Auth0-carrying
segment two major versions above it.

**And the honest reading of that table is that the segment does not select the
API version at all.** `3.6`, `3.7`, `3.8` and `4.0` return **byte-identical
documents apart from one `.config` field** which echoes the segment back:

```
3.6 -> .config = "android,3.6"
3.8 -> .config = "android,3.8"
4.0 -> .config = "android,4.0"
```

**483 keys, and the only difference between the four documents is the version
string we asked with.** So the segment is a *client-declaration* the vendor
records, not an API selector. Two consequences:

- **It cannot "rotate" into a broken state for us.** A release that adds a new
  segment does not change what `3.6` returns.
- **But it can be withdrawn**, and if `3.6` ever 404s or loses Auth0, **`4.0` is
  the documented replacement** — measured today, not inferred.

### 4.1 What the discovery document pins, and where the real risk sits

The document advertises the data leg explicitly:

```
CP[US].baseUrlCumulus = https://clcloud.minimed.com/connect/carepartner/v13
CP[EU].baseUrlCumulus = https://clcloud.minimed.eu/connect/carepartner/v13
CP[CLINICAL]          = https://clcloud-trials.minimed.com/connect/carepartner/v13
```

**No `v14` appears anywhere in the 483-key document.** The count of
`connect/carepartner/v1x` occurrences is exactly 3, all `v13`.

**And this is the load-bearing structural finding: the bridge reads that value
only at LOGIN.** `resolveAuth0Config()` is called from `src/login.ts:473` and
from nowhere else. `src/carelink/cumulus.ts` caches the base URL from the
discovery document it fetched when the token was obtained. **So if Medtronic
moves `baseUrlCumulus` to `v14` on 18 December, a running bridge will not
notice — it will keep calling the cached `v13` URL until somebody logs in again.**
Whether that is benign (v13 keeps serving) or fatal (v13 410s) is exactly what
the diff capture will answer.

### 4.2 What the app versions in the vendor's own documentation say

From Medtronic's OUS mobile-app compatibility guide, **"Updated October 1st
2026"** (PUBLISHED, vendor document, no login):

| app | current version |
|---|---|
| MiniMed Mobile | **v3.3** |
| CareLink Connect | **v3.8.1** |
| Guardian | v1.6.0 |

**CareLink Connect is a `3.8.x` client.** That is the most plausible referent of
the discovery path segment: it is a *client* version being declared, which fits
§4's finding that the segment changes only an echo field. MiniMed Mobile at
`3.3` uses a different path, or none.

**This also retires a speculation from the earlier pass in this directory.** That
pass reasoned that `CARELINK_APP_VERSION=3.8.0` sat one minor release above a
reported `3.7` floor and was therefore exposed. **Both halves of that are now
wrong**: the floor does not exist (§1), and the `3.8` in the discovery path is a
different axis from `3.8.0` in the body. The exposure was real-sounding and
non-existent.

## 5. What a MiniMed Mobile update would and would not do to this bridge

Worth separating, because "the app is updating" is the phrase most likely to
cause the wrong action on the 18th.

**The payload carries no phone-app version.** A full enumeration of the 150
leaves in the envelope found `appModelType: "BLE_20_COMM"` and
`appModelNumber: "NA"`, plus `medicalDeviceInformation.modelNumber: "MMT-1885"`
and the conduit's own GUID. **Nothing identifies the Android app's version.**
So:

- **A MiniMed Mobile update is invisible to the bridge and to any probe.** It
  cannot be detected from the data surface, only inferred from behaviour.
- **It still matters clinically, and the notice's instruction applies to it
  literally.** MiniMed Mobile is what uploads, and on an Instinct sensor it is
  what **starts a sensor session**. A dropped session is not a bridge fault and
  the bridge cannot fix it.
- **The one thing that would break the bridge is the phone stopping its
  uploads**, not the app version changing. That presents as
  `newSgvCount: 0` with every fetch returning 200 — upstream stall, not a
  client fault, and already characterised in this repo.

## 6. What is now established, and what still is not

**Established today, OBSERVED:**
- No `appVersion` body gate exists on `v13` for this account (§1).
- `206 "Upgrade application"` = retired route, proven by raising the declared
  version and watching the response not move (§2).
- `v12` is live and serves the identical envelope — an undocumented fallback (§3).
- `v14`–`v16` 403 at the gateway before routing; not evidence of anything (§3).
- Discovery is non-monotonic; `3.9` is the Auth0-less trap; `4.0` restores
  Auth0 and is a valid replacement for the pinned `3.6` (§4).
- Discovery documents differ only by their own echo field across `3.6`–`4.0` (§4).
- `baseUrlCumulus` is read at login only, so a vendor move is invisible to a
  running bridge (§4.1).
- The payload carries no phone-app version (§5).

**Still NOT established:**
- **What the 18 December release actually changes.** Nothing in this capture can
  predict it. That is what the re-run is for.
- **Whether `v13` will keep serving.** No signal either way.
- **Whether a refresh token survives a maintenance window.** Unchanged by this
  pass; no token call was made.
- **Whether the `appVersion` gate exists on any other plane.** Refuted on `v13`
  for this account; the third-party report named a plane this pass did not test.
- **Why `v13` is advertised as the data base while `v12` also serves.** No
  explanation offered; recorded as an observation.
