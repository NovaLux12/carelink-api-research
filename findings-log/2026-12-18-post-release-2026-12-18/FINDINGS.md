# Post-release baseline capture, 2026-12-18: no structural change in any route the bridge depends on

**Evidence class: OBSERVED** for every status, byte count, Auth0 presence and key count below —
each is a live response captured after the release window, with its request in `requests.tsv`.
**INFERRED** where the meaning of a change is reasoned. **No PUBLISHED claim is made here**:
the maintenance notice itself is recorded in
[source: findings-log/2026-12-04-carelink-maintenance-window-2026-12-18/FINDINGS.md].

**Requests: 19 of a 19 cap** — 13 in the structural capture plus 6 hand-issued
diagnostic requests while classifying the gate's stale pins, one row per request in
`requests.tsv`. The comparison against the pre-release baseline issued **0 further
requests** — it read committed findings and a local capture snapshot. The two
`research-gate.sh` runs executed the repo's own public-config suite; those are gate
runs, not findings probes, and are not in this ledger. Methods used: **GET and POST**.
Inter-request delay **≥ 2 s**, enforced by the capture harness (`DELAY_MS=2000`) and
by hand for the six follow-ups.
**No token endpoint call and no refresh**: the capture read the access token already
on disk, checked its `exp` claim locally (67.4 min remaining at 18:15, 60.9 min at
capture), and refused to start below 10 min. `/oauth/token` was never contacted.

## 0. Capture provenance, stated because the scratch capture was pruned

The task named a pre-existing scratch capture (`probe.mjs` / `diff.mjs` and a `before`
snapshot) under a per-profile scratch cache. At run time that directory did not exist:
the cache pruner removed it at 17:29 on 2026-12-18, 46 minutes before this run. The
canonical capture script survives in the operator's skill tree and is the same self-contained
probe the scratch copies were made from; it was restored and run against the live account.

Two consequences, stated rather than papered over:

- The literal pre-release `before` snapshot is **gone**, so a byte-level diff against a
  stored capture could not be run. The comparison below is against the **committed baseline
  record** — the OBSERVED values published in the 2026-12-04 readiness pass and the 2026-11-28
  / 2026-12-15 envelope passes. Those records carry the status map, the Auth0 map, the gate
  result and the key count. They do **not** carry the literal 64-key name list, so a one-key
  count delta today can be measured but the added key cannot be named from stored evidence.
- This pass does not claim a byte-identical payload. It claims the same *structural* surface:
  statuses, Auth0 presence, gate absence, envelope shape and key count with one stated delta.

## 1. The route the bridge uses still answers 200 with the full envelope — lead finding

`POST .../carepartner/v13/display/message` → **200**, 130,401 bytes, top-level keys exactly
`["metadata","patientData"]`, 288 `sgs` slots, `bgUnits: MMOL_L`, `markers` present. Same
status and envelope shape as the pre-release baseline. **The bridge still sees glucose data.**

## 2. Status map — unchanged at every probed path

| path | before | after |
|---|---|---|
| `v11/display/message` | 206 | 206 |
| `v12/display/message` | 200 | 200 |
| `v13/display/message` | 200 | 200 |
| `v14/display/message` | 403 (gateway) | 403 |
| `v15/display/message` | 403 (gateway) | 403 |
| `discover/android/3.6` | 200 | 200 |
| `discover/android/3.7` | 200 | 200 |
| `discover/android/3.8` | 200 | 200 |
| `discover/android/3.9` | 200 | 200 |
| `discover/android/4.0` | 200 | 200 |
| `appVersion 3.6.9` on v13 | 200 | 200 |
| `appVersion 3.8.0` on v13 | 200 | 200 |
| `appVersion 10.0.0` on v13 | 200 | 200 |

No status changed anywhere. In particular:

- **`disc_v13_3.6`, the pinned discovery segment, is still 200 and still carries Auth0.** The
  next login is not broken by this release. [source: findings-log/2026-12-04-release-readiness-live-probe/FINDINGS.md]
- The `v14`/`v15` 403s are the API-gateway bearer-token rejection recorded in the baseline —
  gateway-level refusals before routing, not evidence those versions were added or withdrawn.

## 3. Discovery Auth0 map — unchanged, including the 3.9 trap

`Auth0SSOConfiguration` present after the release at `3.6`, `3.7`, `3.8` and `4.0`; **absent**
at `3.9` (17,709 bytes vs 19,824 at the others). This reproduces the pre-release map exactly.
The non-monotonic `3.9` downgrade is unchanged; `4.0` remains the measured replacement for the
pinned `3.6` if it is ever withdrawn.

## 4. `appVersion` body gate — still absent

Every declared value `3.6.9`, `3.8.0` and `10.0.0` returned **200 with the full envelope** and
no `Upgrade application` text. The `206 Upgrade application` response appears only on the
**retired v11 route**, which also answered 206 before the release. So the gate the pre-flight
pass identified as the one real risk did **not** appear in this release. This re-measures the
2026-12-04 finding on exactly the plane that finding tested (v13, this account).

## 5. Envelope key set — one key added since the recorded baseline

The pre-release record gives **64** `patientData` keys twice — 2026-11-28 and 2026-12-15
[source: findings-log/2026-11-28-v13-envelope/FINDINGS.md] and
[source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md]. Today's capture
carries **65**. That is **+1 key**.

This is a count delta, not a named one: the literal pre-release key list was in the pruned
scratch capture, and the committed record carries only the count. **INFERRED, with the
assumption named:** a *added* key on an envelope whose readers address fields by name is a
non-breaking change — no field was removed, so no transform reads `undefined`. If the count
difference is instead an artefact of a different capture (a 2026-12-15 pass that reported 64
on a locally cached body rather than a fresh fetch), that is unresolvable from stored evidence
and is stated rather than silently chosen. **No key was removed** — that claim rests only on
the fact that the count rose, which cannot prove the sets are nested; treat "no removal" as
INFERRED, not OBSERVED.

## 6. v12 fallback — still live

`v12/display/message` → **200**, 130,401 bytes, same two-key `{metadata, patientData}` envelope.
The documented fallback remains available with no transform change, only a base-URL change.

## 7. The research gate was red on five stale public-config pins — classified, not from this release

`./scripts/research-gate.sh` first exited 1: the live public-config suite failed 5 of 85
assertions. These are **OBSERVED** today and are recorded in `requests.tsv` rows 14–19:

| pin | recorded | observed 2026-12-18 |
|---|---|---|
| EU bulk config top-level keys | 69 | **75** |
| `.com` bulk config top-level keys | 69 | **75** |
| `carelinkhp.minimed.eu` published build | `main.fb5f8cb7eb60c4d5.js` | **`main.10afe8c8478e59b6.js`** |
| `carelink-support.medtronic.eu` published build | `main.759cddab23085086.js` | **`main.c04f8488602bfc7a.js`** |
| runtime assertion count (badge) | 431 | 426 — a pure cascade of the 5 failures above |

**This drift predates the 2026-12-18 release, INFERRED with the evidence named:** the six keys
EU and `.com` gained are the same six that `carelink-trials.minimed.com` gained on 2026-12-10
[source: findings-log/2026-12-10-trials-config-drift/FINDINGS.md], and both changed build
assets carry `Last-Modified: 15 Nov 2026`. So the release did not move them; the pins were
already stale. The pre-existing stale pins were updated to the OBSERVED values above in this
change, per the repo's own convention that a stale pin is updated in the finding's PR while
the drift is recorded in the log. With those five values updated the gate exits **0**:

```
vendor assertion suite: 85 passed, 0 failed
CHECKS PASS ... GATE PASS
```

This drift does **not** touch the bridge's data leg: the public configuration document is a
different surface from `display/message`, and none of the 5 failures is on a route the bridge
reads at runtime.

## 7. Live feed at capture time (2026-12-18 18:24 UTC)

`GET http://127.0.0.1:8081/healthz` → `status: ok`, `liveness: up`, `consecutiveFailures: 0`,
`circuitOpen: false`, **`dataAgeSeconds: 239`** (3 min 59 s), stale threshold 900 s. The
credential file `logindata.json` **still exists** — this is NOT the deletion fault described in
[source: findings-log/2026-12-04-carelink-maintenance-window-2026-12-18/FINDINGS.md] §4.
The feed was fresh inside the maintenance window's aftermath; no login was needed.

## 9. What this does and does not settle

**Settled OBSERVED:** the release moved none of the routes, statuses, Auth0 declarations,
discovery segments or the `appVersion` behaviour the bridge depends on. The v13 data leg is
live with the full envelope; v12 fallback intact; the pinned discovery path intact; no gate.

**Not settled:** the identity of the one added envelope key; whether the payload's values or
units changed (this pass compared structure, not clinical values, and clinical values are not
committed to this repo); whether the phone app needs a re-login (that instruction is about
MiniMed Mobile, which this data-surface probe cannot observe).
