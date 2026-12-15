# Area CH — Which client surface actually carries the v13 `AUTO_BASAL_DELIVERY` marker `data` values?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED FROM REPOSITORY EVIDENCE — no reachable client body in two local bundles produces the v13 `data` values; the only record of that surface is an uncommitted live capture.
**Requests: 0 of a 0 cap.** Offline review of committed findings.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction; no call required.

## What is established (SOURCE-OBSERVED / OBSERVED)

- Two digest-asserted local client bodies — `patient-main.js` (`0fb4fbd4…`, 3,417,255 B) and `6746.c6795ff7e9ff468d.js` (`eee8093c…`, 101,594 B) — were swept offline; all six amount tokens (`bolusAmount`, `dataValues`, `maxAutoBasalRate`, `insulinUnits`, `programmedFastAmount`, `deliveredFastAmount`) and `iconIdentifier` have **0 hits in both bodies**; `AUTO_BASAL_DELIVERY` occurs twice as an enum member only [source: findings-log/2026-12-06-v13-marker-data-surface/FINDINGS.md].
- The 7 `unfilteredEventMarkers` hits resolve to two consumers reading only `index`, `type`, `value`, `deliverySuspended`.
- REA coverage of those bodies was **partial** (`semantic.status = partial`, `truncated = true`, 16,259 semantic unknowns), so the negative is bounded to the literal sweep and the reachable views.
- The v13 `data` + `views` / 104 `iconIdentifier` presentation model exists in a live `POST display/message` capture whose body is not in this repo.

## Verdict

A client-side producer on a local bundle cannot be named. The token census is a negative on two digest-asserted bodies, not proof that no shipped bundle renders the marker. Closing **UNDETERMINED FROM REPOSITORY EVIDENCE**; the reproducible artefact (a digest-asserted client body from the v13 surface) is not in the corpus.

## Successor DW

**Which shipped bundle (digest-asserted, committed only as a hash/offset ledger) contains a producer or reader of the v13 `AUTO_BASAL_DELIVERY` `data` members, and what are the offsets?** Blocker: fetch the v13-era client segment by its own public asset route and record digest + offsets only (no raw body committed). Closes when a digest-asserted body shows a hit, or a bounded sweep of its chunks records none. Non-duplicate: CH checked the two locally held bundles; DW targets the v13-era bundle set.
