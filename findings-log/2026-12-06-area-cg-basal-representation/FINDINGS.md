# Area CG — truthful representation of SmartGuard basal: existing and new users (2026-12-06)

**Verdict: NOT VIABLE YET — closed without a Nightscout write path.** A truthful
partial representation exists for users who already have marker data, and a
capture-forward representation can be specified for new users, but neither can
be turned into a delivered-basal series or a Nightscout event type while the
semantics of an absent marker (CA, UNDETERMINED) and of `bolusAmount` (CD and CE,
unsettled) are open. **No Nightscout write path ships before CD and CE settle.**
This is a design conclusion from committed evidence, not a new observation.

**Evidence class:** SOURCE-OBSERVED for client facts quoted in dated logs;
OBSERVED for the three committed capture aggregates; INFERRED for every
representation decision and for all statements about what a value on the wire
means. No PUBLISHED vendor claim: Medtronic publishes no API documentation for
this surface (SOURCE-OBSERVED: `findings-log/2026-12-06-area-cb-marker-backfill/FINDINGS.md:51`).

**Requests: 0 of a 0 cap in this repository.** No `GET`, no `OPTIONS`, no `POST`,
no network, no token exchange, no live-account access. No `results.jsonl` by
design — no request was sent, so there is no row to write. **Methods used: none.**
**Delay:** the ≥2 s between requests rule is vacuous at zero requests (0 gaps).
The gate's pinned 05 suite is a separate CI-mandated process, not this pass's
traffic.

---

## 1. What the committed evidence permits (controls, then claims)

The upstream findings were read as committed artefacts; no client body was
re-fetched and no capture was issued. The three aggregates contain minute
buckets and per-type marker counts only — no amounts, identifiers or tokens.

| Fact | Class | Source |
|---|---|---|
| A **present** marker with an unhandled type reaches `default → 0` in the patient client; an **absent** marker is never iterated by `for (const ue in i.unfilteredEventMarkers)` — the `0` is a contributed value, not a fallback for absence | SOURCE-OBSERVED / INFERRED (absence half) | `findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md:55-79` |
| The five-minute bucket re-derives from `anchor − (287 − index) × 300000 ms` (288 slots) but v13 drops marker `index`, so the bucket is **not** established for v13 markers | SOURCE-OBSERVED / INFERRED (v13 half) | same, `:81-95`; `findings-log/2026-11-28-v13-envelope/FINDINGS.md:122` |
| `AUTO_BASAL_DELIVERY` appears in 8 lines / 5 files, none describing a live response; **0** committed marker-gap/back-fill aggregates at that time | OBSERVED (census) | same, `:97-126` |
| Marker type counts from two owner-supplied captures: 170 → 172 markers, of which `AUTO_BASAL_DELIVERY` 148 → 150; minute buckets only | OBSERVED | `findings-log/2026-12-06-area-cb-marker-backfill/FINDINGS.md:19-39` |
| CB's positive was **WITHDRAWN**: the two "added" buckets lie beyond capture 1's window end, not inside it | OBSERVED (correction) | `findings-log/2026-12-06-area-cc-marker-window-advance/FINDINGS.md:9-35` |
| Across three captures the marker set **advances** with the ~24 h window: 0 markers added inside a previously covered window; within-window gaps persist until they roll out | OBSERVED | same, `:21-44` |
| Meaning of a within-window gap: **UNDETERMINED** — zero delivery, unlogged delivery, omitted data and "something else" remain unseparated | INFERRED (negative) | `findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md:168-197` |
| `bolusAmount` is a field in the recovered `Marker` schema, **not** established as delivered basal; CD/CE unsettled | SOURCE-OBSERVED (schema) | `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:395-405`; `findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md:174,207` |
| v13 drops the marker `id` along with `index`, `autoModeOn` and `previousDateTime`; `isBackfill` is reported on `sgs[]` only | SOURCE-OBSERVED | `findings-log/2026-11-28-v13-envelope/FINDINGS.md:122,145`; `findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md:148-152` |

**Negative control:** no committed artefact pairs a marker with a delivered
amount; the only back-fill accounting is glucose (`sgs`), and the only observed
marker types in a response are `LOW_GLUCOSE_SUSPENDED` facts. A grep hit for
`bolusAmount` proves the token exists in a schema, not that it means delivered
basal (AGENTS.md §6 item 2).

## 2. (a) Existing users who already have data

**INFERRED design, all claims conditional on the evidence above:**

1. Expose the **discrete observed markers**, one event per present
   `AUTO_BASAL_DELIVERY` marker, timestamped from the marker's own timestamp
   where available. For v12-era records the five-minute bucket is derivable
   from `index` (§1); for v13 the bucket is **not** established, so the record
   must carry an explicit `timestamp_basis: reported | index-derived |
   unknown` and never a bare timestamp passed off as exact.
2. Render a **within-window absence as `not reported`**, not as zero, not as a
   gap to be filled. CC OBSERVED that within-window gaps persist across
   captures, so an absent slot is a durable absence in the measured window —
   but CA's UNDETERMINED verdict forbids calling it zero or unlogged delivery.
   `default → 0` is a client-contributed value for a *present* unhandled type;
   copying it into an absent slot is a category error (§1).
3. **No interpolation.** Do not draw a line between markers, do not synthesise
   a rate for an absent slot, and do not extend a marker backwards to fill a
   gap. This is the only representation compatible with all four CA readings.
4. Attach a **source marker** to each event: the marker `type`, the route and
   envelope version (`display/message`, v12/v13), the capture provenance, and
   the marker's own `id` where the version carries one. v13 is reported to drop
   `id` (§1), so `source_id: not reported` is a first-class value, not a
   fabricated surrogate. No pump serial, patient id or token is ever included.
5. Record an explicit **correction path**: because marker semantics may change
   (CD/CE), a later re-interpretation must invalidate and re-derive affected
   events from the retained source reference rather than editing them in place;
   the finding's evidence class travels with the event. Any `isBackfill`-style
   provenance flag stays on `sgs[]` until shown to attach to markers.

## 3. (b) New users with no history

**INFERRED:** capture moving forward as discrete per-marker events with the
same five fields as §2 (timestamp + basis, amount-or-`not reported`, explicit
absence, no interpolation, source marker with `id` or `not reported`,
correction path). Start from an empty series; never pre-seed history from
`bolusAmount` or from a derived five-minute grid. Persist the raw observation
reference so a future semantics decision can be applied retrospectively. The
~24 h window advance (CC) means a series built forward accumulates only what
was actually present in each capture; absences stay explicit rather than being
smoothed into a rate.

## 4. Nightscout — if it is ever written

**INFERRED, gated, and NOT authorised by this pass.** A distinct event type
(e.g. a dedicated `carelink-basal-reported` / `not-reported` pair) is required
if any Nightscout write is ever contemplated, because a basal event carrying a
number would assert delivery that the evidence does not establish. Proposed
evidence gates, all **not yet met**:

- **G1** — CD settles what `bolusAmount` means in the vendor's client rendering.
- **G2** — CE settles whether that value is delivered basal, or something else.
- **G3** — CA's UNDETERMINED on absent markers is resolved, or the representation
  keeps `not reported` permanently and never maps absence to `0`.
- **G4** — a source marker id (or an explicit, disclosed `not reported`) and a
  version-specific timestamp basis are carried on every event.
- **G5** — a documented correction path exists for re-interpretation.

Until G1–G5 all hold: **no Nightscout write, no bridge change, no new event
type, no interpolated or zero-filled basal series.** No Nightscout or bridge
repository was touched, read-only or otherwise, by this pass.

## 5. Limits and non-claims

- No amount, identifier, token, raw payload or patient data is committed here;
  no capture was taken under this pass — the three aggregates were supplied by
  the owner under separate authority.
- All representation rules in §§2–4 are **INFERRED design**, not vendor facts
  and not measured behaviour. They rest on the assumptions that a marker event
  is the correct unit, that the committed aggregates are representative of a
  capture, and that a future semantics change can be applied retrospectively.
- No strength word is used: the three captures are one account, one observer
  (AGENTS.md §2.1, independent count 1).
- No claim that `bolusAmount` is delivered basal; no claim that an absent
  marker means zero; no claim that the 5-minute bucket applies to v13; no
  claim that CB's withdrawn positive still stands.

[source: findings-log/2026-12-06-area-cg-basal-representation/FINDINGS.md]
