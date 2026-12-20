# Post-release frozen-payload episodes, 2026-12-18/19: freshness stalls then backfills — freeze is upstream of `display/message`; pump→phone INFERRED-leaning (§4.4)

**Evidence class: OBSERVED** for every journal count, Nightscout aggregate and live-probe
clock reading below, each with its request in `requests.tsv` where a vendor request was made.
**INFERRED** where the meaning is reasoned, with assumptions named. **No PUBLISHED claim is
made here**: no vendor document was fetched that describes this behaviour; the vendor-facing
pages checked are listed in §6 and assert nothing about it.
[source: findings-log/2026-12-18-post-release-2026-12-18/FINDINGS.md]

**Requests: 7 of a 7 cap** — one probe family, all through the bridge's own authenticated
client or the same `display/message` shape it uses (§4). Plus the bridge's own polling
throughout, which is the deployed consumer, not this probe. Methods used: **POST** only
(`display/message` is POST-only). Inter-request delay **≥ 2 s** (5 s between the probe-2
pair, 60+ s between families). **No token endpoint call**: the probe read the access token
already on disk, checked its `exp` claim locally (176 min remaining at the first family,
175 min at the last, never below 10), and never contacted `/oauth/token`. The local journal and Nightscout reads
issued 0 vendor requests.

## 0. Answer in one paragraph

After the 2026-12-18 release the vendor data leg did **not** change structure — the
2026-12-18 capture's statuses, envelope and key count all reproduce — but it became
**intermittently frozen**: from 2026-12-18 15:55 UTC the live account's
`POST .../carepartner/v13/display/message` repeatedly answered HTTP 200 with a complete
288-slot payload whose newest reading stopped advancing for 22–181 minutes, then backfilled
in one burst. The probe below, run *during* a live freeze at 23:39–23:41 UTC on 2026-12-19,
settles that the freeze is **not** at the `display/message` read path or the cloud clocks
(OBSERVED): v12 and v13 returned byte-identical freeze state, the server clock was current,
and the conduit clocks were frozen at the last successful upload. Pump→phone over
phone→cloud is **INFERRED, leaning pump→phone** (§4.4) — the fields here cannot separate
the two uploads. Whether the 2026-12-18 release *caused* the
cadence change is **not** settled (§5).

## 1. Journal re-measurement — the issue's figures reproduce exactly

Source: `journalctl --user -u carelink-bridge`, 2026-12-12 00:00 UTC to 2026-12-19 24:00
UTC, parsed by `Fetch succeeded` / `payload refused` / backfill-burst lines. One source
(the deployed bridge's own log), one measurement each — no second source is claimed.

| day (UTC) | fetch succeeded | refusals | success gaps >10 min |
|---|---|---|---|
| 2026-12-12 | 4,207 | 0 | 0 (max 2.6 min) |
| 2026-12-13 | 4,208 | 0 | 0 (max 1.3 min) |
| 2026-12-14 | 4,228 | 0 | 0 (max 0.6 min) |
| 2026-12-15 | 4,209 | 0 | 0 (max 0.9 min) |
| 2026-12-16 | 4,216 | 0 | 0 (max 1.6 min) |
| 2026-12-17 | 4,225 | 0 | 0 (max 0.6 min) |
| 2026-12-18 | 3,498 | 211 | 3 (27.9 / 44.7 / 22.9 min) |
| 2026-12-19 | 2,519* | 583* | 6 |

\* to 23:39 UTC at parse time; the 21:31 UTC episode was still open (§3).

First refusal **2026-12-18T15:55:34Z** — reproduces the issue's figure to the second.
Dec 18–19 refusal episodes (runs split by any success): **14**, of which the long ones are
2026-12-18 21:25→2026-12-19 00:06 (163 refusals, age 20→181 min), 2026-12-19 01:40→04:21
(163, 20→181 min), 04:40→05:57 (80, 20→97 min), 15:06→16:27 (84, 20→101 min), and
21:31→still open at 23:41 (131, 20→149 min). Recovery bursts (`newSgvCount` ≥5) land
exactly at episode ends: 34 at 00:07:18, 36 at 04:22:25, 19 at 05:58:46, 11 at 09:20:29,
20 at 16:28:40 on Dec 19. The announced maintenance window (17:00–17:45 Dec 18) is a
**different** failure in the same journal: 94 identity-leg failures
(`carelink.minimed.eu/patient/users/me` answering a string, 16:59:53–17:43:16 UTC), and the
44.7-min success gap after 16:59:32 spans it. The 15:55 onset precedes the window by
65 minutes; freezes recur all day Dec 19. The maintenance window explains its own gap and
nothing else.

## 2. Nightscout — record completeness vs publication lag (two different claims)

Raw API (`entries`, `devicestatus`), aggregates only:

- **Reading timestamps near-complete:** Dec 19 holds 253 readings, median gap 5.0 min,
  max gap 9 min; newest stored reading 21:06 UTC — the freeze instant, not a sensor gap.
  Dec 18: 291 readings, max gap 7 min.
- **Insert lag is the incident:** ObjectId-embedded creation time minus reading time gives
  median 602 s and **max 10,885 s** on Dec 19 (median 287 s, max 12,307 s on Dec 18) —
  readings dated 01:21 were inserted at 04:22. Backfill restored every slot; the human saw
  nothing for hours. A small reading gap is **not** evidence the feed was live.
- **Devicestatus stops with the freeze:** newest `devicestatus` row 2026-12-19T21:11:32Z,
  matching the frozen payload's conduit stamp (§4). The staleness guard refuses the payload,
  so both routes stop together — expected, and not a second fault.

## 3. The bridge half — refusals counted as fetch failures (consumer state, not vendor fact)

The bridge (`carelink-bridge`, issue #370 there) refuses each frozen payload at the
20-minute threshold and counts it as a failed fetch (`src/carelink/client.ts` payload-age
gate → `circuitBreaker.recordFailure()`), so the breaker opens and polling drops from
20 s to ~1/min for the episode's duration. At probe time: `consecutiveFailures: 133`,
`circuitOpen: true`, `dataAgeSeconds: 9,378`. This is recorded because it changes what
"refusal count" means — 794 refusals over Dec 18–19 is ~14 episodes sampled at ~1/min
while open, not 794 independent vendor events — and because the fix (an upstream-freeze
state distinct from fetch failure) belongs to the bridge repo, filed there as #370.
No bridge code was changed for this finding.

## 4. Live probe during a freeze — hop attribution (the new measurement)

Run 2026-12-19 23:39–23:41 UTC, while the 21:31 episode was open (payload age 148–149 min).
Seven POSTs total (ledger in `requests.tsv`): two bridge-client fetches, then v13 / v12 / v13
manually, then two v13 field-census polls. Token life 175–177 min throughout;
`/oauth/token` never contacted. Clinical values, serials and names were not emitted;
only clocks, counts, enum/bool flags and battery levels were retained.

| clock / flag | healthy control (Dec 18 18:22 capture) | frozen (Dec 19 23:40 probe) |
|---|---|---|
| `currentServerTime` vs wall clock | current | **current (age 0.00 min)** |
| `lastMedicalDeviceDataUpdateServerTime` age | 1.74 min | **148.3 min, identical across all 7 polls** |
| `lastConduitDateTime` | 18:20:32 (current) | **2026-12-19T21:11:30 — frozen 148 min** |
| newest good reading | 18:16:00; publish offset (update stamp − newest reading) **4.56 min** | 21:06:00, **150.6 min old**; publish offset **2.27 min** (see reading 3 — the frozen snapshot's offset reflects the slot it froze mid-upload, not a healthy cadence) |
| slots | 288, runs of good values | 288; 260 `NO_ERROR_MESSAGE`, 3 `NO_DATA_FROM_PUMP` trailing; last good slot 21:06, then one `sg: 0` / `NO_DATA_FROM_PUMP` slot |
| `conduitInRange` / `conduitMedicalDeviceInRange` / `conduitSensorInRange` | all `true` | all **`false`** |
| `pumpCommunicationState` / `gstCommunicationState` | `true` / `true` | **`false` / `false`** |
| `sensorState` (top) / `lastSGTrend` | `NO_ERROR_MESSAGE` / `UP_DOUBLE` | `UNKNOWN` / `NONE` |
| `conduitBatteryLevel` / status | 69 / `HIGH` | 0 / `MEDIUM` (sentinel-shaped; see below) |
| `medicalDeviceTime` behind `currentServerTime` | 1.51 min | 2.00 min in the Dec 19 09:01 capture — **same in both states** |

Readings:

1. **Not the read path.** v12 and v13 returned the same freeze state to the millisecond
   (`lastConduitUpdateServerDateTime` identical, same 288 slots, same 171 markers, same
   bytes). `x-cache: Miss from cloudfront` with `cache-control: no-cache, no-store` on
   every poll — no CDN copy is being served. A v13 render cache cannot explain v12 freezing
   identically.
2. **Not the cloud clocks.** `currentServerTime` was current to 0.00 min on every poll
   while the data clocks sat 148 min old. The server knows what time it is; the *data*
   stopped being published.
3. **The conduit clock froze with the readings.** `lastConduitDateTime` (21:11:30) and
   `lastMedicalDeviceDataUpdateServerTime` did not advance by one second across seven polls
   spanning two minutes. The frozen payload's publish offset (update stamp − newest
   reading) is 2.27 min against the healthy control's 4.56 min (18:22 capture; 4.51 min in
   the frozen 09:01 capture's own newest slot) — do not read "unchanged" into either: the
   frozen snapshot froze mid-upload at 21:09–21:11, so its offset describes that last
   partial batch, not a healthy cadence. What *is* established: the last upload was a
   normal upload that included the 21:06 reading, then nothing uploaded again.
   `medicalDeviceTime` cannot separate the hops (INFERRED mechanism, in §4.3's terms): it
   sits ~1.5–2 min behind `currentServerTime` in *both* the healthy and frozen captures,
   consistent with a render-time stamp rather than an upload stamp — the lag values are
   OBSERVED, the mechanism is INFERRED.
4. **Pump→phone vs phone→cloud is NOT separated by these fields — stated plainly.**
   `conduitInRange=false`, `pumpCommunicationState=false` and `sensorState=UNKNOWN` are
   all fields *inside the frozen snapshot*; a phone that stopped uploading and a pump that
   stopped reaching the phone produce the same frozen record. The one asymmetry available:
   the trailing slot is `NO_DATA_FROM_PUMP` from 21:09:16, consistent with the phone
   seeing the pump go quiet at 21:09 and the last successful conduit upload being at
   21:11:30 — which leans pump→phone (or pump-side), but a phone that lost its cloud link
   at 21:11 with the pump still talking to it would backfill 21:09–21:11 slots identically
   on recovery. **INFERRED, leaning pump→phone; OBSERVED only that the last upload was
   normal and uploads stopped.** Separating the two needs the phone app's own sync state,
   which no route here exposes.
5. `conduitBatteryLevel: 0` with status `MEDIUM` in frozen payloads (69/`HIGH` healthy)
   reads as a not-populated sentinel pair, not a drained battery — the same 0/`FULL` pair
   appears in the frozen 09:01 capture while status says `FULL`. No battery conclusion is
   drawn from it.

## 5. What is NOT settled

1. **Release causation.** Clean Dec 12–17 (zero refusals, max success gap 2.6 min), frozen
   from Dec 18 15:55 UTC. That is temporal correlation with the release *day*, not with the
   17:00–17:45 window, and no vendor changelog maps "updated version" to conduit behaviour.
   The Dec 2 episode (≈35 min, same signature, pre-release) shows the failure class exists
   independently; Dec 18–19 is a frequency/severity change (14 episodes in ~32 h, worst
   181 min) whose onset coincides with release day. **INFERRED: release-era regression
   suspected, cause unproven.** A phone-side change (app killed by battery optimisation,
   OS update) on the same day cannot be excluded from this host — see §4.4.
2. **Pump→phone vs phone→cloud** (§4.4). Needs the MiniMed Mobile app's sync display or a
   second account's behaviour; neither is observable from the data leg.
3. **The +1 envelope key** (64→65 `patientData` keys since the Dec 15 record). The literal
   pre-release key list was in a pruned scratch capture and exists nowhere in committed
   evidence — checked again for this pass: the Dec 15 finding names 7 of the 64 keys, and
   the bridge's `CareLinkData` type declares 58 fields (17 of the live 65 untyped, 10 typed
   fields absent live). The key **cannot be named from stored evidence**, and this pass
   does not guess. What *is* OBSERVED: the Dec 18 and Dec 19 captures carry identical
   65-key sets on both v12 and v13, so the delta (whenever it arrived) is stable and
   route-independent. Naming it needs one captured payload diffed against a retained
   64-key capture — the retained captures from Dec 18 onward are all 65.
4. **Whether other accounts froze.** §6 found no public Dec 18–19 incident. Two same-day
   user reports describe "not loading / way behind" (JP, NL — one source each, §6), which
   is consistent with a wider upload-cadence problem and consistent with many other
   things. No population claim is made.

## 6. Public-record check (done, negative at incident level)

Checked 2026-12-19 ~23:41 UTC: the MiniMed system status page reads **All Systems
Operational** for MiniMed Mobile, CareLink Connect, CareLink Personal and CareLink Clinic;
third-party outage trackers show no Dec 18–19 incident (last tracked spike Dec 8, 16 min;
Dec 1, 1 h). User-report aggregators show 2 reports in 24 h against this account's
14-episode day — the trackers watch the consumer apps (MyCareLink Connect), not the EU
`clcloud` data leg this bridge reads, so their silence does not bound this episode.
Medtronic's published post-outage guidance (log back into CareLink Personal inside
MiniMed Mobile after "the recent CareLink software and network outage") is a PUBLISHED
statement that an outage occurred at some point; it carries no date this pass could bind
to Dec 18–19, and it is **not** cited as evidence for this episode's dates.
[source: findings-log/2026-12-04-carelink-maintenance-window-2026-12-18/FINDINGS.md]

## 7. Relation to prior findings

- The 2026-12-18 post-release capture concluded "structure unchanged" from a single
  healthy instant (18:24 UTC, `dataAgeSeconds: 239`). This pass is consistent with it and
  extends it: structure unchanged, **freshness** intermittently stalls. A structural
  baseline cannot see a freshness regression — the discriminating signal is payload-age
  monotonicity in the poll log, not the calendar and not the key count.
- The Dec 2 withheld-slots episode and the Dec 18–19 refused-payload episodes are the two
  shapes of one upstream stall; the bridge's staleness guard (20 min) converts the second
  shape into refusals, which is why Dec 18–19 counts episodes the Dec 2 accounting could
  not see.
- Successor question, derived from this pass: does the freeze cadence persist after
  Dec 19, and does it correlate with phone-side state (app version, OS battery policy) —
  i.e. is Dec 18–19 a vendor regression, a client-environment change, or the new normal
  rate of an old failure? The journal counters in §1 are the instrument: zero-refusal days
  vs refusal days, re-measured weekly, answer it without new vendor traffic.

## 8. Evidence class summary

| Claim | Class | Basis |
|---|---|---|
| Dec 12–17 clean; Dec 18 211 / Dec 19 583 refusals; 14 episodes; backfill bursts | OBSERVED | bridge journal parse, §1 (one source) |
| Reading timestamps near-complete; insert lag to 10,885 s | OBSERVED | Nightscout raw API aggregates, §2 (one source) |
| Freeze at 23:39–23:41 UTC: server clock current, conduit clocks frozen, frozen publish offset 2.27 min (healthy control 4.56 min), v12 ≡ v13 | OBSERVED | live probe, §4 + `requests.tsv` (one account) |
| Freeze hop is pump→phone upload, not the read path or cloud clocks | OBSERVED (read path + cloud clocks excluded); INFERRED leaning pump→phone over phone→cloud | §4.1–4.4 |
| `medicalDeviceTime` lag ~1.5–2 min behind server in both states (values OBSERVED; render-stamp mechanism INFERRED) | OBSERVED values / INFERRED mechanism | healthy vs frozen captures, §4 |
| Dec 18 release caused the cadence change | INFERRED, unproven (temporal correlation only) | §5.1 |
| +1 envelope key identity | NOT ESTABLISHED — stated, not guessed | §5.3 |
| No public Dec 18–19 incident; status page operational | OBSERVED (pages as fetched 23:41 UTC) | §6 |

[source: findings-log/2026-12-19-frozen-payload-episodes/FINDINGS.md]

## Correction (2026-12-20) — causation: the 2026-12-18 release is NOT supported; onset is a cliff edge at 15:35 UTC with no measured vendor change

**Evidence class: OBSERVED** for every header, timestamp and journal figure below;
**INFERRED** only where a mechanism is reasoned, with the assumption named.

This addendum answers the question §5.1 left open — did the 2026-12-18 release
cause the freeze cadence? — with the measurements the first pass did not run.
It supersedes §5.1's "temporal correlation only" verdict. **Requests: 5 of a 5 cap**
(three bulk-config HEADs, two web-build HEADs, §9.1) plus public web fetches
(no vendor data-leg request). **Methods used: HEAD and GET** (public pages only).
Inter-request delay **≥ 2 s** between vendor-host requests. **No token endpoint
call**; the local journal and Nightscout reads issued 0 vendor requests.

### 9.1 Nothing measurable changed on 2026-12-18 (OBSERVED)

The Dec 18 baseline delta that prompted "release-era regression suspected" was:
five stale pins (bulk-config key counts 69→75, two build assets) whose drift
**predates** the release — and the re-measurement now dates each piece:

| surface | measured value | dated to | source |
|---|---|---|---|
| `carelinkhp.minimed.eu` build `main.10afe8c8478e59b6.js` | `Last-Modified: Sun, 15 Nov 2026 01:27:12 GMT` | **15 Nov** | HEAD, this pass |
| `carelink-support.medtronic.eu` build `main.c04f8488602bfc7a.js` | `Last-Modified: Sun, 15 Nov 2026 01:28:35 GMT` | **15 Nov** | HEAD, this pass |
| bulk-config 75 keys (EU = `.com` = trials, identical sets) | trials gained its six keys on **2026-12-10** [source: findings-log/2026-12-10-trials-config-drift/FINDINGS.md]; EU/`.com` matched by Dec 18 | **≤ 10 Dec** | Dec 10 finding + this pass's GETs |
| `display/message` structure (statuses, Auth0, envelope, 65 keys, no `appVersion` gate) | unchanged Dec 18 and Dec 19 | — | Dec 18 capture, §4 |

No vendor surface this pass can observe moved on 2026-12-18. The maintenance
notice itself describes a 45-minute **unavailable** window (17:00–17:45) [source:
findings-log/2026-12-04-carelink-maintenance-window-2026-12-18/FINDINGS.md] — and
the freeze signature is the opposite of unavailability: HTTP 200, complete
payloads, current server clock, frozen conduit clocks (§4). A release that
changed forwarding behaviour without moving any observable surface, starting
65 minutes *before* its own window, is possible but leaves no measurable trace;
it is not the supported reading.

### 9.2 The onset is a cliff edge, not a regression ramp (OBSERVED)

Hourly journal cadence, Dec 18: 00:00–14:59 every hour 176–177 successes, zero
refusals; 15:00 hour 163 successes, 8 refusals; minute level: healthy 20 s polls
through **15:55:14Z** (last success, treatments uploaded), first refusal at
**15:55:34Z** aged 20.02 min — i.e. the last good upload was ~15:35Z. Nightscout
`devicestatus` stops at **15:35:33Z** mid-stream with `conduitSensorInRange: true`
in its final row; no sensor/session event precedes it (treatments 13:00–17:00Z:
11 rows, all Correction Bolus, no Sensor Start/Change). Dec 19 then shows the
freeze arriving in **episodes with clean hours between** (06:00 and 07:00 hours:
176 successes, 0 refusals; 10:00, 14:00 likewise) — a binary on/off upload
stall, not a degraded cadence. Two episodes are suspiciously identical
(21:25→00:06 and 01:40→04:21, both 163 refusals, both age 20→181 min) — the
same duration twice in one night. **INFERRED:** whatever stalls stalls
completely and releases completely; a software version change does not
typically produce a same-night on/off pattern with clean hours interleaved.

### 9.3 No phone-side change is visible either (OBSERVED negatives; one gap named)

- MiniMed Mobile **3.4.0 shipped 2026-12-05** (Play Store listing, fetched this
  pass) — 13 days before onset, with a clean Dec 12–17 after it. The last
  sync-relevant app defect on record is the 3.2.0 disconnect safety alert
  (May 2026). Nothing app-side shipped on Dec 18.
- The conduit identity in retained captures is **unchanged** across the onset:
  same `conduitSerialNumber`, pump firmware `28.12.5`, `appModelType BLE_20_COMM`
  on Dec 18 18:22 and Dec 19 09:01 captures (no pairing swap, no firmware step).
- **Named gap:** the phone's own state on Dec 18 (app process killed by battery
  optimisation, OS update, app data cleared) is **not observable from this host**
  — no device is attached (`adb devices` empty) and no route exposes the app's
  sync state (§4.4). A phone-side kill at ~15:35Z on Dec 18 remains possible and
  would produce exactly this signature, including recovery whenever the app next
  runs. It cannot be confirmed or excluded from here; if it recurs, opening
  MiniMed Mobile and tapping **Upload Now** during a freeze is the discriminating
  test (recovery within minutes ⇒ phone-side; no change ⇒ cloud-side ingest).

### 9.4 Verdict (INFERRED, with the OBSERVED base stated)

**The 2026-12-18 release is not supported as the cause.** Every observable
vendor surface either predates Dec 18 by days-to-weeks (builds 15 Nov, config
keys ≤10 Dec, app 5 Dec) or did not move at all (structure, identity, firmware);
the onset is a cliff edge at 15:35Z, 85 minutes before the announced window,
with no preceding sensor/session event; and no other account's freeze wave is
visible in public trackers or forums for Dec 18–19 (status page operational;
trackers show no incident; this remains one account's record — §6 caveat stands).
What the evidence supports: something in the upload path — pump→phone most
likely (§4.4's lean), phone-side process state not excluded (§9.3) — began
stalling completely and intermittently on Dec 18 afternoon. The failure class
itself is old (Dec 2 episode, §2.1 of the maintenance finding); Dec 18–19 is a
frequency change, not a new failure mode. Whether it persists, and the
Upload-Now discriminator (§9.3), are the successor measurements; the journal
counters in §1 remain the instrument.

§5.1 and the §8 row "Dec 18 release caused the cadence change — INFERRED,
unproven" are superseded by this section; the rows above them stand.
