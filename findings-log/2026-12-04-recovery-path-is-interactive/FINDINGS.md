# Recovery test, 2026-12-04: a restart does NOT re-login unattended — the automated path fails and the process sits at an interactive prompt, inactive

**Evidence class: OBSERVED.** Every step below was executed against the live
deployment on this host and the log lines are quoted verbatim from `journald`.

**Requests: 4 of a 4 cap**, one row per request in `requests.tsv`. All four were
issued by the bridge's own `ensureLogin()` → `login()` path, not by a hand-built
probe: `GET` discovery, `GET` Auth0 SSO config, `GET` the `/authorize` PKCE
redirect chain, `POST` the credential form. Methods: **`GET` and `POST`**.
Inter-request delay **not applicable and not enforced** — these were the
client's own sequential round-trips inside one startup flow, **0.15 s apart**
(taken from the journal timestamps: .471, .621, .648, .899), which is the
existing behaviour of every restart rather than a probing choice. This pass added **zero** traffic of its own on top of it. **No
`/oauth/token` call in either direction**, because the automated login never got
far enough to exchange a code.

---

## 0. Why this test was run, and what it was expected to show

A source-verification pass concluded, correctly, that
`src/main.ts:436-447` calls `ensureLogin()` **once at startup and never again**,
that a permanent refresh failure **unlinks** `logindata.json`
(`src/carelink/client.ts:206-209`), and that the loop **catches the throw and
keeps running** (`src/main.ts:418-423`) — so `Restart=on-failure` never fires
because the process never exits.

It then reasoned forward:

> "recovery via `ensureLogin()` + `loginAutomated()` **IS** possible without a
> human, but only if the process starts with `logindata.json` absent — i.e. an
> operator/systemd restart."

`CARELINK_USERNAME` and `CARELINK_PASSWORD` are both set in `.env`, and
`src/login.ts:484-486` tries `loginAutomated()` first whenever both are present.
**The reasoning was sound and the conclusion was wrong.** This pass tested it
rather than shipping it, which is the only reason the error did not reach a
reader as fact.

## 1. The test

```
cp logindata.json logindata.json.moved      # credential preserved, not deleted
systemctl --user restart carelink-bridge    # process starts with no credential file
```

Verbatim log, 2026-12-04 09:59:35:

```
[info] No logindata.json found — starting login flow...
[info] Fetching discovery config...
[info] Fetching Auth0 SSO config...
[info] Starting automated login...
[info] Submitting credentials...
[warn] Automated login failed   error: "Could not extract authorization code from redirect chain"
[info] Falling back to browser...
[warn] Browser login failed     error: "No Chrome, Edge, or Chromium browser found on this system"
[info] Falling back to terminal...
https://carelink-login.minimed.eu/authorize?client_id=…&code_challenge=…&state=…
After login the page will error — that's expected.
```

Then it **stopped**, waiting on `readline` for a pasted callback URL
(`src/login.ts:461`).

**And the service reported:**

```
ActiveState=active
SubState=running
NRestarts=0
```

**`active (running)`, doing nothing, forever.** That is the worst possible
supervision state: a unit that looks healthy, holds no credential, issues no
requests, uploads no data, and will never retry — because the retry logic lives
in the poll loop, which is blocked inside a readline prompt that no one will
answer.

## 2. Why each strategy failed, in order

| strategy | outcome | cause |
|---|---|---|
| 1. `loginAutomated()` | **fails** | `Could not extract authorization code from redirect chain` — the credential submission succeeded (no "wrong password", no CAPTCHA) and the redirect chain did not yield a `code=`. Not a credential problem; a flow problem. |
| 2. `loginViaBrowser()` | **fails** | `No Chrome, Edge, or Chromium browser found on this system` |
| 3. `loginViaTerminal()` | **blocks** | needs a human to paste a URL |

**Strategy 2's failure is a PATH bug, and it is fixable.** `findBrowserPath()`
(`src/login.ts:85`) shells out to `which chromium`, and the systemd unit sets:

```
Environment=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:<npm-global-bin>
```

Chromium on this host is `/snap/bin/chromium`, which is **not on that PATH** (the final entry is the npm-global bin directory, redacted here).
So `which` returns nothing, the browser strategy aborts, and the flow falls
through to the interactive one. **Run by hand from a login shell the browser
strategy would have been tried; under systemd it never is.** That is the same
class of defect as the rest of this repo's wiring bugs — a strategy that works
when a human runs it and cannot work when the unit runs it.

## 3. What this means for 2026-12-18, stated plainly

**The recovery plan I would have published was wrong, and the correct one is
smaller:**

- If the release deletes the credential, **nothing recovers automatically.**
  Not a restart, not a retry, not a `Restart=on-failure` because there is no
  failure exit. The feed stays dead until a person runs a command.
- **The 18 Dec cron job checks for exactly this** (it asserts `logindata.json`
  exists) and will say so rather than reporting a healthy service.
- **The one action that helps is to make a restart sufficient**, and that is
  currently blocked by two things: the automated flow not yielding a code, and
  the browser not being on the unit's PATH.

## 4. What would actually make recovery unattended — cheapest first

1. **Add `/snap/bin` to the unit's `PATH`.** One line, no code change, and it
   converts strategy 2 from "never attempted" into "attempted". Whether
   puppeteer then *succeeds* against this Auth0 tenant with a snap Chromium is
   untested — do not claim it fixes anything until it is run.
2. **Run `npm run login` by hand once, now, while nothing is wrong**, and
   confirm the browser strategy works interactively. If it does, step 1 is worth
   doing. If it does not, the browser path is not a recovery route at all and
   the honest answer is "recovery is interactive" — which is survivable but must
   be written down.
3. **Do not "fix" the loop to exit on a deleted credential without checking the
   restart policy first.** `Restart=on-failure` + `StartLimitBurst=5` /
   `StartLimitIntervalSec=300` means five restarts inside five minutes and then
   the unit is **dead for good** — which, given §1, is no worse than sitting at a
   prompt, and is arguably better because it stops claiming to be healthy. But
   it is a decision, not a cleanup.

## 5. What was NOT established

- **Whether `loginAutomated()` ever works for this tenant.** It failed with a
  redirect-chain problem, not a credential rejection. Whether that is a stale
  form-field assumption, a JavaScript-required page, or a tenant policy change
  is not diagnosed here.
- **Whether the browser strategy works when the PATH is fixed.** Untested.
- **Whether `services are expected to resume by 17:45` includes the token
  endpoint.** Unchanged by this pass.
- **The rate-limit cost of repeated automated-login attempts.** Every failed
  recovery attempt POSTs credentials to Auth0. Nothing here measured how many
  attempts trigger a lockout, and a retry loop added without that number could
  turn a data outage into a locked account.

## 6. The operational consequence, in one paragraph

A credential-deleting bug is currently **softer than it looks**, because the file
can be restored from a backup or re-minted by hand, and **harder than it looks**,
because the service will not tell you — `active (running)` with an empty
hand is indistinguishable from `active (running)` with a working feed on every
supervision surface except the data age. The correct read on 2026-12-18 is
therefore: **watch the data age, not the unit state**, and treat
`logindata.json` missing as the signal that a human is required.
