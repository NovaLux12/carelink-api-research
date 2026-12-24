# Family-map convergence: all three deployments now serve one map (2026-12-24)

Verdict: **POSITIVE, vendor-side drift — convergence.** Three read-only GETs to
`https://<host>/patient/v2/configuration/public`, ≥2 s apart, public config
only, no auth, no patient data. Bodies saved outside the repo
(`gate-drift-2026-12-24/` scratch); never committed.

Accounting: **3 of a 3 cap** (one row per request in `results.jsonl`).
Inter-request delay: **≥ 2 s apart**. Methods: **GET**. No token endpoint
contacted.

## What changed

| Host | Top-level keys | Family-map hash (`jq -S -c` then sha256, first 12) |
|---|---|---|
| carelink.minimed.eu | **75** (was 69) | **`764fba10488b`** (was `8ce419a22fd3`) |
| carelink.minimed.com | **75** (was 69) | **`764fba10488b`** (was `8ce419a22fd3`) |
| carelink-trials.minimed.com | 75 (unchanged) | **`764fba10488b`** (**was `fd3a41ffb7b8`**) |

The whole estate converged on one map. Trials did **not** move alone — EU and
`.com` moved to trials' shape between the last green gate on `main`
(2026-12-20) and this measurement (2026-12-24). The suite flagged only trials
because EU is the reference hash in `05-public-config.check.sh`; measured
directly, EU and `.com` serve the same `764fba10488b` as trials today.

All 16 family names are present on all three hosts (BLE700, BLE720, BLE740,
BLE770, BLE780, CC840, CC880, EAGLE, GM, GST, INSTINCT, NMX7, NMX8, SIMPLERA,
SIMPLERACC, SIMPLERACCOLID). `CC880` is present, so the #95 mapping remains a
single authoritative answer — now on all three hosts identically, which was
**not** true between 2026-12-10 and this convergence
[findings-log/2026-12-10-trials-config-drift/FINDINGS.md].

Which families' model lists changed between `8ce419a22fd3` and `764fba10488b`
is **not** determined here: the old EU body was not retained in a committed
artefact, so a per-family diff against it cannot be reproduced from this repo.
The new map's three SIMPLERA-shaped families carry the padded-whitespace
entries `docs/04` already records (`"MMT-5100       "` etc.); no claim is made
about which entries are new.

## Consequence for the claim

Two pinned claims are stale as of this measurement:

1. “EU and `.com` identical, trials distinct” (`docs/04`, `05` suite comment)
   — false now in the other direction: **all three identical again**, at the
   new hash. This restores the pre-2026-12-10 shape of the claim at a new
   value; it does not silently widen it.
2. “EU/.com: 69 top-level keys” — false; 75 on all three. The `05` suite's
   shape check already expects 75 (it was updated for trials on 2026-12-10
   and EU has now caught up), so no shape pin moves.

## Action

In the PR carrying this log: the trials family-map pin in
`regression/hurl/05-public-config.check.sh` moves `fd3a41ffb7b8` →
`764fba10488b`, and the `docs/04` digest table's family-map row moves
`8ce419a22fd3` → `764fba10488b` with a dated correction. The suite stays
fail-loud if any host diverges again.

**Downstream notification:** the family vocabulary pin moved on EU/.com (the
deployments the bridge consumes). Per `AGENTS.md` §3 this needs the
`downstream-bridge` label and a linked consumer issue in carelink-bridge
naming the moved constant; filed alongside this log's PR.

**Reproduce:** `curl -s --compressed https://<host>/patient/v2/configuration/public | jq -S -c '.["personal.device.family.to.model.mapping"]' | sha256sum` — one GET per host.
