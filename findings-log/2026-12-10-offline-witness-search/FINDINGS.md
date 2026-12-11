# Tool trials and offline witness search — 2026-12-10

Verdict: **no independent delivery total was found offline.**

Accounting: 0 of a 8 cap <!-- cap-counts: ledger-rows --> (3 HAR files, 1 jshound directory run, 1 jshound chunked run, 1 full REA pass, 2 local JS assets). All eight checks were read-only; no authenticated POST and no Nightscout write. Three tool/data paths tried; all negative on the marker question. This does not close CK — it removes three proposed avenues.

Inter-request delay: ≥ 20 s apart — no live requests were made, so this restates the bridge's own 20 s polling spacing as the applicable floor; all work here was on files already on disk and no request was issued.

## 1. Existing captures contain no report traffic

Three HAR files exist locally (correcting the plan's "no HAR" claim, already recorded):

- `sep3-chrome-har1-102req.har` — 102 entries, all host `<internal-tailnet>` (Nocturne/tailnet).
- `sep3-chrome-har2-177req.har` — 177 entries, same host.
- `carelink-login.minimed.eu.har` — 10 entries: `gstatic.com` ×4, `recaptcha.net` ×3, `carelink-login.minimed.eu` ×2, `1password.com` ×1.

Zero entries on any route containing `report`, `logbook`, `marker`, `basal` or `display`. No report CSV or daily-detail artefact exists on disk. HAR bodies were never read; only URLs and status codes were inspected.

## 2. jshound on the two portal JS assets

`jshound` cloned from `AmbitSecurity/jshound` at `f34f9c5` and installed into a scratch venv (not on PyPI). Run on `.loop/av-assets/` (local directory, `--no-chunks` and chunk-following, 24 s and 23 s): 123 requests, 107 unique URLs, `openapi.json` 105 KB.

New routes jsrecon did not report: `/patient/reports/sensor-history`, `/patient/logbookEntry/last`, `/patient/v1/inpen/generateReportPdf`, `/patient/logbookEntry/{param_w}`.

**No request bodies were recovered** — `requests.jsonl` carries only `method`, `url`, `declared_in`. Both scripts have no recorded origin, so endpoint-to-host attribution is unavailable. jshound maps routes better than jsrecon here but does not supply the body shape needed for `generateReport`.

## 3. Full 211-body REA pass

Assembled all 211 census bodies, asserting SHA-256 on read against
`findings-log/2026-11-11-area-au-lazy-chunk-sweep/census-all.jsonl`. One census path no longer exists on disk; the digest match was resolved from another copy, so 211/211 were assembled.

`analyze-javascript-application`: 53 s, 211/211 parsed, 3,555 findings, 337 modules, coverage `complete-within-view` 3,494/3,494, exhausted. Bundle 214,617,042 bytes.

**Zero occurrences** in the retained evidence of `AUTO_BASAL_DELIVERY`, `bolusAmount`, `maxAutoBasalRate`, `lastConduitUpdateServerTime`, `logbookEntry` or `generateReport`. These 211 bodies are plumbing chunks, not the portal bundle that carries the marker surface. The 3,555 findings are real but irrelevant to the basal question.

This corrects the plan's implied expectation that the 211-body pass would rescue CH. It will not: the relevant literals live in `patient-main.js` and the 101 KB chunk, which were analysed separately.

## Consequence

The independent witness still requires one authenticated `generateReport` POST with the corrected EU body (documented in `docs/rea-node-ids-and-api-tools.md`). It is **not attempted**: `carelink-bridge-ops/SKILL.md:238-245` explicitly says a blanket "full autonomy" grant does not cover a new POST route, because a second consumer can revoke the CareLink token family and take down the live glucose feed. No Nightscout write, no third-party contact, no patient values in this log.
