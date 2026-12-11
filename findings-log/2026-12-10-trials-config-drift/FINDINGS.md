# Pinned public-config values drifted on carelink-trials.minimed.com (2026-12-10)

Verdict: **POSITIVE, vendor-side drift.** Three read-only GETs to
`https://<host>/patient/v2/configuration/public`, 2 s apart, public config only,
no auth, no patient data. Bodies saved under
`~/.hermes/profiles/islet/cache/scratch/gate-drift/`; never committed.

Accounting: 3 of a 6 cap <!-- cap-counts: ledger-rows --> . Inter-request delay: ≥ 2 s apart. Methods: GET.

## What changed

| Host | Top-level keys | Family-map hash (`jq -S -c` then sha256, first 12) |
|---|---|---|
| carelink.minimed.eu | 69 | `8ce419a22fd3` |
| carelink.minimed.com | 69 | `8ce419a22fd3` |
| carelink-trials.minimed.com | **75** | **`fd3a41ffb7b8`** |

Trials gained six top-level keys:

- `csr.cl.operations.feature.settings`
- `csr.recent.activity.settings`
- `personal.daily.achievements.settings`
- `personal.patient.preferences.presents`
- `pow.device.family.to.model.mapping`
- `system.default.report.settings`

Trials lost none. All 16 family names are still present on all three hosts.
The map differs in three families: `SIMPLERA`, `SIMPLERACC`, `SIMPLERACCOLID`.
EU and `.com` remain byte-identical; only the trials host changed.

## Consequence for the claim

The pinned claim "the device vocabulary is identical on all three deployments"
is **false as of this measurement**. It was true when written and is now stale —
this is drift, not a bad original observation. Do not silently widen the claim.
EU and `.com` still agree; trials is now a third, distinct mapping.

## Action

Two pins in `regression/hurl/05-public-config.check.sh` updated in the PR that
carries this log: the trials top-level key count 69 → 75, and the trials family
map is asserted against its own pinned hash rather than EU's. This keeps the
suite fail-loud if either host changes again. The six new keys and the changed
families are recorded here, not dropped. Downstream notification:
research issue #310 (`downstream-bridge`) and carelink-bridge issue #347, which
name the moved pins.
