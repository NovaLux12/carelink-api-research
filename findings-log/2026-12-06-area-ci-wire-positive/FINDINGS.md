# CI — the wire-positive `bolusAmount` result, and CE's missing artefact (2026-12-06)

**Claim:** #303 · **Date:** 2026-12-06 · **Requests in this repo: 0 of a 0 cap.** · **Revisions: 0**

**Evidence class:** **OBSERVED (live)** for the payload shape, value type, stability,
grid and glucose coupling reported here — the owner's own authenticated
`CareLinkClient.fetch()` returned them under explicit same-day authorisation.
**INFERRED** for the reading that the field *is* delivered auto-basal, for what a
gap means, and for every generality beyond the measured ~24 h window. No
PUBLISHED vendor claim. The observed facts are recorded in full in the owner's
out-of-repo notes; this pass **does not re-fetch, re-probe or re-derive them**. It
formalises them as a research finding and closes area CE on that basis.

## 0. Accounting, stated before the finding

**Requests: 0 of a 0 cap.** No vendor `GET`, `OPTIONS` or `POST`, no token
exchange, no browser session, no Nightscout read or write, no service restart.
**Methods used: none.** **Delay:** the `≥ 2 s` inter-request floor is satisfied
vacuously — this pass made no requests to space. `results.jsonl` is absent by
design: a zero-request pass has no ledger row. The gate's pinned 05 suite runs
separately as CI's own process and is not part of this pass's traffic or cap.

## 1. The live observation (one source, one account, one window)

All observations came from a read-only fetch through the bridge's own
authenticated `CareLinkClient.fetch()` on the `display/message` (`cumulus`) path.
The owner's notes record the calls and their reductions; no token was read,
printed or stored, and no per-marker value, timestamp, serial, identifier or
glucose reading is committed here.

| Fact | Class | Observed shape / aggregate |
|---|---|---|
| Marker carrying the amount | OBSERVED | v13 `AUTO_BASAL_DELIVERY` markers, each with `data.dataValues` holding both `bolusAmount` and `maxAutoBasalRate`; `resourceValues` empty, `views` has `GRAPH` and `HISTORY` items but carries no amount |
| Value **type** | OBSERVED | Both fields are JSON **strings**, not numbers — a float32-noise decimal string in the observed samples (e.g. a 0.025-like value with trailing binary-rounding digits). A consumer filtering `typeof v === 'number'` drops every amount (the trap that produced an earlier zero aggregate); coerce with `Number(...)` then filter `Number.isFinite` |
| Population | OBSERVED | About **160** markers in the rolling ~24 h window (159 on the first single fetch, 160 on the three stability fetches, ~162 on the final series); the set advances with the window, so the count moves by new leading-edge slots |
| Delivery grid | OBSERVED | Every observed amount is an **exact multiple of 0.025 U** (max deviation 0); 8 distinct values on one fetch, all on that grid |
| Stability | OBSERVED | Three fetches 3 s apart returned identical count, sum and ceiling — 160 markers, the same total, ceiling **2.3859 U/h** — so the series is not a cache or transient artefact |
| Rate behaviour | OBSERVED, with INFERRED slot mapping | Per-slot amount ÷ time-to-next marker: median **1.824 U/h**, p10 0.466, p90 2.416 (144 usable slots). On the 5-minute grid the median amount × 12 = **1.8 U/h** and the maximum × 12 = 2.40 U/h, matching the observed ceiling within float rounding. Five apparent over-ceiling cases were sub-5-minute marker gaps, not real slots, and were excluded |
| Glucose coupling | OBSERVED | 161/161 slots paired to the nearest CGM reading within 5 min; correlation SG vs basal rate **+0.317**. Median rate rises from the lowest band through 6.1–8.9 mmol/L then eases above 8.9. The hypo band has n=2, so that row is directional only |
| No independent total | OBSERVED (negative) | A walk of all 143 payload paths found **no** delivered-insulin total; only device state, clock, reservoir, limits and alarm fields. The markers are the only delivery records in the payload |

Provenance: the owner's dated notes `live-basal-probe.md`, `live-basal-verification.md`,
`basal-is-it-basal.md` and `basal-final-push.md` in the islet workspace. Those
files are **outside this repository** and are cited in prose only — no
`[source: …]` path points at them, because the gate requires cites to resolve
inside this repo. No raw capture or live series is committed.

## 2. What is NEW, and what is not

**NEW — a different evidence class from CE's original question.** CE asked
whether any *committed client body* names `bolusAmount` in a read or render
context. That answer stays **negative**: the corpus census in area CD and the
local-body census in the CE support note found no read/render line, and the v13
presentation drops the amount before display. This pass does **not** overturn
that negative and does **not** claim any client body names the field.

What is new is the **wire-positive**: the field is present on the authenticated
response itself, in every `AUTO_BASAL_DELIVERY` marker, as a numeric string on a
plausible delivery grid, stable across fetches and coupled to glucose in the
SmartGuard shape. A corpus negative and a wire positive are not in conflict —
they answer different questions about different artefacts.

**Not established (INFERRED, explicitly):** that `bolusAmount` equals delivered
basal in absolute units. No independent total exists in the payload to reconcile
against; the reservoir cross-check is supportive but coarse; correlation is not
causation and one 24 h window is one account. Report generation
(`generateReport`) would be a new authenticated POST outside the pinned
two-POST exception and was **not** attempted. **No Nightscout write is
authorised by this finding**, and gaps remain **not reported**, never `0` and
never interpolated (CA/CC, area CG).

## 3. CE's stated close condition is unmet; its underlying question is answered by a different evidence class

CE's stated close condition asked for a digest-asserted census over **every
committed client body** with a `file:line` classification of every `bolusAmount`
line and positive/fabricated-token controls. **That condition is not met** — the
condition's own premise (committable client bodies) cannot be satisfied under
AGENTS.md §7, and this pass does not claim a census it did not run.

What changed is that CE's underlying question — "does anything name
`bolusAmount` in a read/render context, or is it schema-only?" — can now be
answered from a **different, stronger evidence class**. The client-body half
stays **negative**: no committed or local body names the field, with the
controls recorded in area CD and the #298 support note. The wire half is
**positive**: the authenticated payload names and populates the field in every
`AUTO_BASAL_DELIVERY` marker. CE therefore closes on **wire presence plus the
retained client-body negative**, explicitly *not* by asserting its original
census condition was satisfied and *not* by settling delivered-basal semantics
— that remains INFERRED and is carried by successor CI (and by CG's G2, which
now points at CI). This reframing is a judgement about which evidence answers
the question, not a claim about what the original condition demanded.

No area-count figure is restated here; docs/11 and `config.yml` carry the
authoritative counts.

[source: findings-log/2026-12-06-area-cd-bolus-rendering/FINDINGS.md]
[source: findings-log/2026-12-06-area-ce-local-body-support/FINDINGS.md]
[source: findings-log/2026-12-06-area-cg-basal-representation/FINDINGS.md]
