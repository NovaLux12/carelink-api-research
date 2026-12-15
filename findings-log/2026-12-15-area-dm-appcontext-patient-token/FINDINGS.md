# Area DM — an authenticated patient token is refused by the clinic config route: `401`, 75 B, `access.not.allowed` (2026-12-15)

**Claim:** #374 · **Date:** 2026-12-15 · **Requests: 1 of a 1 cap.** · **Revisions:** 0

**Verdict.** `GET https://carelink.medtronic.eu/hcp/configuration/appContext` **with a valid patient `Bearer` token** answers **`401`, 75 B, `ea6e5d45…`, `application/json`**, body `{"field":null,"message":"access.not.allowed","params":null}`. That is **not** the anonymous answer to the same path: area AB recorded `401`, **48 B**, `247825a4…` on this and two sibling hosts (rows sent `X-System-ID: ProWeb`; credential-free, not header-free). **The body changed, so the header was transmitted and evaluated** — and the verdict is an authorisation refusal, not an expired session (`access.not.allowed`, not an `expired`/`invalid_token` message) and not the anonymous gate.

**Consequence for area DC §6: the missing artefact did not open, and its description narrows.** DC left one artefact missing — "a single authenticated `GET hcp/configuration/appContext` response body" — and asked whether the served `deviceModelMapping.PUMP` carries `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF`. **It still does not exist here: 0 of 4 keys observed, 0 `deviceModelMapping` observed, 0 family keys observed.** What this pass adds is *why*: on this host the route does not accept the **patient** plane at all. A patient token is not a weaker clinic session; it is refused outright. `carelink.medtronic.eu` is the clinic (`ProWeb`) surface, and the credential the owner holds is a patient one.

## 1. The one request, as recorded

Ledger: `results.jsonl`, 1 line, real newlines (`seq 1`).

| seq | Host | Method | Path | Status | Bytes | Body SHA-256 | Content-Type |
|---:|---|---|---|---:|---:|---|---|
| 1 | `carelink.medtronic.eu` | GET | `/hcp/configuration/appContext` | **401** | **75** | `ea6e5d45293114c18fc76ea65c1f9ea64bcaec956187ecae26c41e173e43c61d` | `application/json` |

Response headers recorded: `Content-Type: application/json`, `Content-Length: 75`, `Cache-Control: no-cache, must-revalidate, no-cache`. **Absent:** `WWW-Authenticate`, `x-ca-err`, `Set-Cookie`, `X-Request-Id`. The absence of `WWW-Authenticate` is a fact about this response, not a claim about the route's scheme.

Request headers sent (Authorization excluded from the recorded list by design, token never written): `Accept: application/json`, `User-Agent` (Chrome-on-Linux browser string), `X-System-ID: ProWeb`, `Origin: https://carelink.medtronic.eu`, `Referer: https://carelink.medtronic.eu/`.

**Body (75 B, complete, quoted in full — it contains no identifier):**

```json
{
  "field" : null,
  "message" : "access.not.allowed",
  "params" : null
}
```

The pretty-printing and newlines are the server's; 75 B is the transfer length observed.

## 2. The two 401s are different objects, and that is the finding

| Request | Credential | Status | Bytes | Body SHA-256 | Message | Source |
|---|---|---:|---:|---|---|---|
| anonymous | **none** | 401 | 48 | `247825a4…` | *(body not quoted; digest only)* | AB §5 (3 hosts; rows sent `X-System-ID: ProWeb`, no credential) |
| authenticated | patient `Bearer` | 401 | **75** | **`ea6e5d45…`** | `access.not.allowed` | this pass, 1 request |

A 48 B and a 75 B response with different digests to the same host and path are two different rejection paths. **OBSERVED:** sending the token changed the answer. **INFERRED (stated, assumptions named):** the route resolves the caller's authority after authenticating the token, finds no clinic role for it, and rejects with `access.not.allowed`; the anonymous path is rejected earlier, before any principal exists. The inference rests on the message text and on the AB-measured 48 B 401 being credential-free — it was not proven by inspecting vendor code, because this route's server side is not in any local body.

**The token is not expired.** A 401 whose message is `access.not.allowed` is an authorisation verdict. I record this because the lane brief asked for it to be recorded honestly if the token *seemed* expired: it does not. Expiry as a hypothesis is **not** supported by this response — though this response cannot prove the token is unexpired elsewhere, only that this route reported an authority problem rather than a validity one. Supporting, not proving: the same token and the same bridge credential produced the DN fetches in the same session (this run, §DN) which returned `200`-shaped payload data.

## 3. What was asked and is **not** answered

The lane asked, on a `200`, to parse `deviceModelMapping` rows for the four keys. There was no `200`, so:

| Asked | Result |
|---|---|
| `deviceModelMapping` present in a live response | **NOT OBSERVED** — no body was returned |
| Rows for `MMT-1884XCU` | **0 observed** (no payload; not "absent from a payload") |
| Rows for `MMT-1885XCE` | **0 observed** |
| Rows for `MMT-1886XCE` | **0 observed** |
| Rows for `MMT-1886XCF` | **0 observed** |
| Served family keys (`PUMP`/`OLID_SENSOR`/`OLID_APP`/`InsulinDelivery`) | **NOT OBSERVED** |

**Zero here is "not measured", never "measured absent".** The static literal's four `MiniMed™ 780G` rows (DC §3) therefore remain an **unconfirmed** predictor of the served table, exactly as DC left them.

## 4. Controls

| Control | Result | What it rules out |
|---|---|---|
| Same path, credential-free, same host (AB, committed rows) | 401 / **48 B** / `247825a4…` | a claim that "the route always answers 75 B" — it does not; the 75 B body is credential-conditioned |
| Same token, same session, patient-plane fetches (DN, this run) | payload fields returned | a claim that the token was dead, malformed, or never sent |
| `Content-Type` check | `application/json`, body parses as JSON | the `carelinkhp` 5 518 B `text/html` fallback trap (`AGENTS.md` §7) — this is not that host and not that artefact |
| Token-scrub scan of the whole scratch tree after the run | **no hit** for the token or any JWT-shaped string | a token reaching a file |

## 5. Limits

1. **One host.** `carelink.medtronic.eu` only, per the lane. `carelink.medtronic.com` and `carelink-support.medtronic.com` were not re-sent; AB showed the credential-free 401 identical on all three, but whether an authenticated 401 differs on those hosts is **unmeasured**.
2. **One credential, one plane.** A patient token. Nothing here says what a clinic (`ProWeb`) session receives — that is the untested case, and it is the only case that can produce the missing artefact.
3. **One route.** `hcp/configuration/appContext`. The sibling clinic literals DC enumerated (`productContext`, `user`, `application`, `access/config`) were not touched.
4. **Redirects were not followed** (`allow_redirects=False`); the 401 is the first-hop answer.
5. **No body beyond 400 B was read into any file.** The recorded `body_head` is the full body at 75 B, and it carries no identifier, token, cookie or internal hostname.

## 6. Evidence classes

| Claim | Class | Source |
|---|---|---|
| `GET /hcp/configuration/appContext` on `carelink.medtronic.eu` with a patient `Bearer` token → 401 / 75 B / `ea6e5d45…` / `access.not.allowed` | **OBSERVED** | `results.jsonl` `seq 1`; body quoted in full §1 |
| The anonymous answer to the same path is 401 / 48 B / `247825a4…` | **OBSERVED** (prior pass, committed rows; not re-sent here) | AB §5 (rows sent `X-System-ID: ProWeb`, no credential) |
| The two 401s are different objects, so the credential was evaluated | **OBSERVED** for the difference; **INFERRED** for the mechanism (§2) | §1, §2 |
| The token was not reported expired | **OBSERVED** for this response (message text) | §1 |
| A patient token cannot reach the served `deviceModelMapping` on this host | **OBSERVED** for this route and host; **INFERRED** as a general statement about the patient plane | §1; 1 request |
| The four `PUMP` keys appear under the served `deviceModelMapping` | **NOT ESTABLISHED** — no payload returned | §3 |

**One source** (the vendor's own response) and **one account**. No strength word is used anywhere above; `AGENTS.md` §2.1's independence count is 1 for every claim in this file.

## 7. Request accounting

**1 of a 1 cap.** One `GET`. No `OPTIONS`, no `POST`, no token exchange, no login replay, no DNS probe, no wordlist. **Delay:** single request — the `≥ 2.5 s` same-host rule is **vacuous** (no same-host pair exists). `results.jsonl` holds 1 line with real newlines. No probe script is committed; §1 records the request (host, path, headers, no body) so it can be reconstructed.

## 8. Proposed successor (no letter)

**Take the payload with a credential that the route accepts, or close DC §6 as unattainable.** Two facts now bound the question: the route is the only server-side writer of `configState.deviceModelMapping` (DC §3–§4), and it refuses the patient plane with `access.not.allowed` (this pass). So a further patient-token GET of the same route is a **known-negative** — it should not be minted again. What would close the artefact is one of:

- **(preferred, if a clinic credential ever exists)** capture one authenticated `GET hcp/configuration/appContext` from a **clinic `ProWeb`** session and read `deviceModelMapping` — the four `PUMP` keys, their `name`/`shortName`, and the top-level family keys against the chunk reader's three probes (`OLID_SENSOR`, `OLID_APP`, `InsulinDelivery`).
- **(zero-request alternative)** decide the question the other way: state in `docs/05` that the served table is **not reachable by this project's credentials**, cite DC §6 and this file, and stop treating the static literal's agreement with the runtime table as an open question. That is a documentation action, not a research area.

The dependency is a **credential class**, not a request budget: no number of patient-plane requests substitutes for one clinic-plane request. Recorded so the next run does not spend a cap re-deriving `access.not.allowed`.

## Citations

[source: findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md]
[source: findings-log/2026-11-10-area-ab-hcp-direct/results.jsonl]
[source: docs/05-devices-and-vocabulary.md]
