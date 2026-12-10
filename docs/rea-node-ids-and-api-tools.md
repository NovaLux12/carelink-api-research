# REA node-ID seeding and API-mapping tool survey (2026-12-10)

Read-only, offline where possible. No patient data, credentials or clinical values in this file.

## REA positive control — literal seeds fail, node-ID seeds work

Source: `.loop/av-assets/6746.c6795ff7e9ff468d.js` (101,594 bytes). Verified literals:
`AUTO_BASAL_DELIVERY` ×2, `lastConduitUpdateServerTime` ×5.

`analyze-javascript-application` on the file: 7 s, 1/1 parsed, coverage
`complete-within-view` 93/93, exhausted. Both literals are present in the
retained `evidence.json` (8 and 23 occurrences).

Both of these returned **zero seed matches** despite the literal being present. The second call's input and output are retained in `~/.hermes/profiles/islet/cache/scratch/rea-positive-control/literal-input.json` / `literal-out.json` (re-run 2026-12-10 to substantiate this page).

- `trace-application-feature` with `seed: {"kind":"string","value":"AUTO_BASAL_DELIVERY","match":"contains"}`
- `trace-javascript-semantics` with `seed: {"kind":"literal","value":"AUTO_BASAL_DELIVERY"}`

The working path is a two-step workflow:

1. Locate the node in the retained evidence. For this file the semantic graph
   contains `{"kind":"expression","label":"write:/AUTO_BASAL_DELIVERY",
   "node_id":"jsrg_node_5a3e949f9fce51c654b830a6cf1dae3c62b0577904d187f6409ecc16101feee7"}`.
2. Seed `trace-javascript-semantics` with
   `{"kind":"semantic-node","node_id":"jsrg_node_…"}` and a `direction` from
   `backward-provenance|forward-influence|callers|ownership`.

Result with `direction: callers`: 1 seed match, 1 node, 1 function, 1 module
traversed, 0 relevant unknowns, coverage `partial`. `partial` means the
feature is not closed — correct behaviour.

### Invocation traps found (four, each cost a failed call)

1. Command is `trace-application-feature` / `trace-javascript-semantics`, not `trace_application_feature`.
2. The seed goes in a workflow JSON file; there is no `--query` flag.
3. `application.kind` must be `retained-evidence` with an `evidence_id`; an `evidence-file` path is invalid.
4. The `evidence_id` printed in `--detail summary` output is **not** the ID in the written bundle. Read `records[0].evidence_id` from `evidence.json` and pass `--evidence-bundle <path>` in the same or a later process.

## API-mapping tool survey

Evidence: READMEs and GitHub API metadata, read 2026-12-10. No installs performed.

| Tool | URL | Maps | Offline | Fit |
|---|---|---|---|---|
| jshound | https://github.com/AmbitSecurity/jshound | method, URL, body, headers, GraphQL; webpack/vite chunks and wrapper chains; emits `endpoints.txt`, `requests.jsonl`, `openapi.json` | yes on local dirs | **Best next tool.** Closest to the REA wish-list. MIT, 14★, Oct 2026. |
| js-recon (upstream) | https://github.com/js-recon/js-recon | reconstructs HTTP requests into OpenAPI | yes for analysis | Evaluate as upgrade; distinct from the `3MrGad/jsrecon` 0.2.0 used earlier. MIT, 30★, 9 Dec 2026. |
| Anastasis | https://github.com/0xazanul/Anastasis | dynamic URL resolution, parameter types, sourcemaps | yes | Promising fallback for dynamic URLs. MIT, 5★, Jul 2026. |
| Vespasian | https://github.com/praetorian-inc/vespasian | HAR/Burp/mitmproxy → OpenAPI 3.0 | yes for import | Best HAR→schema option. Apache-2.0, 146★, 7 Dec 2026. |
| Traffic2OpenAPI | https://github.com/grokify/traffic2openapi | HAR/Postman → OpenAPI, params, auth, pagination | yes | Strong schema inference. MIT, 4★, 9 Dec 2026. |
| mitmproxy2swagger | https://github.com/alufers/mitmproxy2swagger | mitmproxy/HAR → OpenAPI, two-pass path templating | yes | Battle-tested (9,756★); no detected license file — check before vendoring. |
| noir / alibi | https://github.com/owasp-noir/noir, https://github.com/owasp-noir/alibi | endpoint inventory and cross-view corroboration | yes | Best corroboration of bundle-derived vs HAR-derived endpoints. OWASP, MIT. |
| LinkFinder | https://github.com/GerbenJavado/LinkFinder | paths only | yes | Stable recall cross-check; no methods or bodies. 4,486★, 2024. |

Active crawlers and fuzzers (Katana, GAU, ffuf, RESTler, Kiterunner) need a live
target and are out of scope for a patient portal. Burp-bound plugins and
LLM-based reconstruction are poor fits (licensing, egress, or both).

## CareLink landscape — why `bolusAmount` stays INFERRED

No third-party repository establishes `AUTO_BASAL_DELIVERY.data.dataValues.bolusAmount`
as absolute delivered units against an independent artefact. Three consumers treat
it as delivered and divide by a 5-minute slot:

- `nightscout/nocturne` `CareLinkTreatmentMapper.cs` → v4 TempBasal, origin Algorithm.
- `JohanDegraeve/xdripswift` `CareLinkTherapyParser.swift`, adapted from Nocturne.
- `paul1956/CareLink` `AutoBasalDelivery.vb`, which renders the value without claiming semantics.

`NightscoutFoundation/xDrip` declares the DTO but has no treatment path reading it.
Our own bridge has zero code hits. All of it is assumption, not corroboration —
the INFERRED label stands.

The wider GitHub survey returned no CareLink client using `logbookEntry` and no published report-to-marker reconciliation. Those are search results, not independently re-derived facts; they are recorded as context for the lead below, not as findings. Report generation repeatedly fails: 10× HTTP 400 in our
notes and EU 400 in `lumose-health/lumose` issue #811.

### New lead, NOT acted on

`lumose-health/lumose` PR #1074 (created 16 Nov 2026, merged 2026-11-16T13:47:58Z; read 2026-12-10) fixed EU `generateReport`
400s. Differences from our US-shaped body:

- EU patient-ID precedence is `patientId → id → loginId → accountId`, so `data.id` wins when `patientId` is null; `accountId` remains a fallback. US order is unchanged;
- `clientTime` uses local offset and second precision (`2026-11-02T23:02:07+01:00`);
- `dailyDetailReportDays` lists all days in range, newest first;
- adds `startDatePeriodB` / `endDatePeriodB` for the preceding week;
- `reportFileFormat: CSV`, all 12 `reportShow*` flags, no `aggregatedCsvEnabled`.

**Not attempted.** Report generation is a new authenticated POST outside the
repo's pinned two-POST exception. A broad "full autonomy" grant does not cover
it, and a second consumer can revoke the CareLink token family and take down
the live glucose feed. It needs a specific new-POST authorisation.
