# Area EU — what pump or cloud quantity sets `maxAutoBasalRate`? Offline analysis (2026-12-15)

**Claim:** #395 · **Date:** 2026-12-15 · **Revisions:** 0
**Requests to any vendor host from this lane: 0 of a 0 cap.** No `GET`, `POST`,
`OPTIONS`, token exchange, browser session or Nightscout read was issued. The
`≥ 2 s` inter-request floor is satisfied vacuously. Every input below was already
on disk before the lane started.

**Evidence class.** **OBSERVED** for each ceiling value, each fetch instant, each
printed settings value and each per-day total reproduced here — they come from
captures and a report render that already exist locally, and each is cited to the
committed finding that first recorded it. **INFERRED** for every statement about
*why* the value moves (nightly recalculation, a derived rather than a fixed
value), each marked where it appears. No PUBLISHED vendor claim is made. One
source throughout — the owner's own account, read through its own two records
(the cloud data payload and the pump's printed report). No strength word is used
for any agreement.

---

## 1. Question

`display/message` carries `maxAutoBasalRate` and **no** pump-setting, TDD or
profile field to pair it with; the field read 2.4635 U/h and then 2.4489 U/h
27 minutes apart, and held the second value for 13 h
[source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md].
Area EU asks what outside the payload drives that number. This pass answers it
**offline**, using quantities that are already committed or already captured:
the pump's own printed settings and daily totals, the delivered-basal series, and
the five ceiling readings on record (four local captures plus one earlier live read).

## 2. Inputs, and what each is

| Input | Instant | What it contributes |
|---|---|---|
| `display/message` captures (4 files, aggregates) | 2026-12-14T23:52:39Z, 23:53:20Z; 2026-12-15T00:20:47Z, 13:20:01Z | the ceiling at each fetch, one distinct value per file |
| 2026-12-06 live read | 2026-12-06, clock **not recorded** | the fifth ceiling reading |
| CareLink PDF report, 9 pages, generated 2026-12-15 13:59 local | settings page header reads **14/12/2026** | Manual Max basal, programmed basal, max bolus, AIT, CR, ISF, target, SmartGuard state, daily TDD/Basal/Bolus for 13/12 and 14/12 |
| Nightscout reservoir export (`pump.reservoir`, 8 071 rows) | 2026-11-27T20:44Z → 2026-12-15T13:45Z | delivered insulin per day, independent of the marker stream |

The PDF's settings page date is read from the rendered text in the local capture
(the raw render is **not** committed; the committed finding records the settings
values and the daily totals but not the page header date)
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]. It is therefore
one record, dated 14/12/2026, and it is the only settings snapshot in existence
here: the report route refused a 19-day range outright, and the accepted window
lies in [2, 19) days with the 6–8-day attempts spacing-confounded and unresolved
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md].

## 3. Every ceiling reading on record

| # | Fetch instant (UTC) | `maxAutoBasalRate` | Window returned | Cite |
|---|---|---:|---|---|
| 1 | 2026-12-06, clock not recorded | **2.3859** U/h | rolling ~24 h | [source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md] |
| 2 | 2026-12-14T23:52:39Z | **2.4635** U/h | 14/12 00:00:52 → 23:40:52 | local capture aggregate |
| 3 | 2026-12-14T23:53:20Z | **2.4635** U/h | same window | [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md] |
| 4 | 2026-12-15T00:20:47Z | **2.4489** U/h | 14/12 00:40:44 → 15/12 00:15:49 | [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md §Correction] |
| 5 | 2026-12-15T13:20:01Z | **2.4489** U/h | 14/12 13:45:47 → 15/12 12:10:46 | [source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md] |

**Three distinct values, 0.0776 U/h apart, a 3.25 % band (2.3859 → 2.4635).**
Reads 2 and 3 are 41 s apart and identical; reads 4 and 5 are 12 h 59 m apart and
identical; the only change bracketed in time lies between reads 3 and 4, i.e.
within **27 min 27 s**. Reads 2–5 are four fetches on two calendar days; read 1
is eight days earlier and its clock is unknown.

## 4. The settings quantities, as the pump prints them

From the 14/12/2026 settings page and the 13–14/12 Daily Review
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]:

| Quantity | Printed value |
|---|---|
| **Maximum Basal Rate** (the manual max-basal setting) | **2.40 U/Hr** |
| Basal 1 (active), single segment 00:00 | **1.20 U/Hr** |
| Basal 1 24-hour programmed total | **28.800 U** |
| Maximum Bolus | 20.0 U |
| Active Insulin Time | 2:00 |
| Carb Ratio / ISF / Target | 7.0 @0:00, 5.0 @12:00 / 2 / 6.1 |
| Daily TDD 13/12 | 76.0 U (Total Basal 26.7 U, Total Bolus 49.3 U) |
| Daily TDD 14/12 | `--` (Total Basal `--`, Total Bolus 33.0 U) |

Delivered auto-basal, measured from the reservoir and independent of the marker
stream: **30.820 U on 14/12**; corrected 11-day mean **28.536 U/day**, range **23.36–33.07 U** (the pre-RECON 21.023 U/day is superseded by the ER/EW correction in this PR)
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md]
[source: findings-log/2026-12-15-area-ew-daily-auto-basal/FINDINGS.md]. The printed
`Total Basal` and the measured delivered basal are **different quantities** and
must not be substituted for one another
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md].

## 5. The one comparison that discriminates: the setting did not move with the field

Reads 2 and 3 were taken at 23:52–23:53 UTC on **14/12**, and the only settings
snapshot in existence is the page dated **14/12/2026**. On that day the pump
printed **Maximum Basal Rate 2.40 U/Hr** while the cloud reported
**2.4635 U/h** — a difference of **+0.0635 U/h (+2.646 %)**. The same field read
**2.3859** on 06/12 (−0.0141 U/h, **−0.588 %** from 2.40) and **2.4489** on
15/12 (+0.0489 U/h, **+2.038 %**).

So, with one source and the caveat that the snapshot is dated by day and not by
minute:

1. **`maxAutoBasalRate` is not the manual Maximum Basal Rate setting.** On the one
   day both are dated, they differ by 0.0635 U/h, and the ceiling is the larger of
   the two.
2. **It is not a fixed scale factor or unit conversion of that setting either.** A
   conversion would put the ratio `ceiling ÷ 2.40` at one value; the three readings
   give **1.0204, 1.0265 and 0.9941** — a 3.25 % spread that changes sign, so the
   field is sometimes above and sometimes below the setting.
3. **The same refutation applies to every other fixed printed quantity**, because
   the spread is a property of the numerator alone (see §6) — provided the
   quantity did not itself change between readings, which for the settings page is
   documented on one day only.

What this does **not** establish is that the pump has no max-basal setting, or
that the setting was unchanged on 15/12. The settings page is dated 14/12; a
15/12 change is not excluded by anything here, and would not have moved the
ceiling anyway (both 15/12 reads are 2.4489, still not 2.40).

## 6. Arithmetic tests against every candidate quantity, and their power

`numbers.json` in this directory carries the full table. Ratios of each distinct
ceiling to each candidate:

| Candidate quantity | Value | `ceiling ÷ candidate`, three readings | Spread |
|---|---:|---|---:|
| Max basal setting | 2.40 | 0.9941 / 1.0204 / 1.0265 | 3.25 % |
| Programmed basal | 1.20 | 1.9883 / 2.0408 / 2.0529 | 3.25 % |
| Programmed 24-h total | 28.800 | 0.0828 / 0.0850 / 0.0855 | 3.25 % |
| Max bolus | 20.0 | 0.1193 / 0.1224 / 0.1232 | 3.25 % |
| Daily TDD 13/12 | 76.0 | 0.0314 / 0.0322 / 0.0324 | 3.25 % |
| Delivered basal 14/12 | 30.82 | 0.0774 / 0.0795 / 0.0799 | 3.25 % |
| 11-day mean basal/day | 28.536 | 0.0836 / 0.0858 / 0.0863 | 3.25 % |

**Read this table for one thing only.** The spread is identical for every row
because it is 2.4635 ÷ 2.3859; the table therefore cannot rank these candidates
against each other, and any claim that one row "fits better" would be an artefact
of the arithmetic, not evidence. What it does establish is a single exclusion:
**no fixed quantity explains all three readings by a constant multiple**, whatever
that quantity is.

Two tests with actual content, both on daily aggregates:

- **A fixed fraction of the day's total insulin is refuted.** Taking
  α = 2.4635 × 24 ÷ 68.7 = 0.8606 from 14/12 (68.7 U left the reservoir that day)
  implies a 06/12 total of **66.54 U** against a measured **86.6 U** — **−23.2 %**.
  Taking α from 06/12 instead implies **89.42 U** on 14/12 against **68.7 U** —
  **+30.2 %**. The ceiling's 3.25 % band is far smaller than either error.
- **A fixed multiple of daily delivered basal fits to 0.50 % on the corrected series.**
  With the RECON-corrected days, 2.3859 × 24 ÷ **29.700** = **1.9280** and
  2.4635 × 24 ÷ **30.820** = **1.9184** — a **0.50 %** difference, inside the
  ceiling's own 3.25 % band, on two days whose basal totals differ by 3.77 %
  (29.700 vs 30.820). That is consistency, not proof: n = 2 cannot separate a
  genuine multiple from the ceiling's own noise.
- **Read as a daily quantity, the ceiling matches no printed total.** Ceiling × 24
  = **57.26 / 58.77 / 59.12 U/day**. The printed TDD is 76.0 U (13/12), the
  printed Total Basal 26.7 U, Total Bolus 49.3 U, delivered basal 30.82 U
  (14/12), and 11-day mean total insulin ≈ 80.4 U/day. None is near 59 U, so the
  field is not a per-day total of any of them restated hourly.

**Grid check, as an arithmetic fact and not a vendor claim.** Every observed
per-marker amount is an exact multiple of the 0.025 U quantum — 153 of 153 on
14/12, and 8 distinct values on 06/12
[source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md] — and every
settings value the report prints is a round multiple (1.20, 2.40, 28.800, 20.0).
The three ceiling values are on **none** of those lattices: ÷0.05 =
47.718 / 48.978 / 49.270; ÷0.025 = 95.436 / 97.956 / 98.540; ÷0.3 (the U/h
implied by one 0.025 U amount per 5-minute cycle) = 7.953 / 8.163 / 8.212.
**INFERRED** from that: the field is a computed number, not a verbatim copy of a
setting — the inference assumes settings are printed on a coarser grid than the
field's four decimals, which the printed values are consistent with but do not
prove.

**The ceiling does not bound observed delivery**, so it is not a clamp on what
was delivered: 17 of 153 markers on 14/12 carried 0.225 U per 5-minute cycle,
which is **2.70 U/h**, above every ceiling reading
[source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md §Correction].
Whether that is grid quantisation of a genuine bound or delivery above it is
unresolved and is not decided here.

## 7. Timestamps: one bracketed change, and it straddles local midnight

The only change with two clocks either side is reads 3 → 4: **23:53:20Z →
00:20:47Z**, 27 min 27 s, which contains **00:00Z**. The account's local zone is
Europe/London, which is UTC in December, so 00:00Z *is* local midnight.

- Over that interval the delivered amounts were identical in **149 of 149** common
  5-minute slots [source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md
  §Correction], so the change is **not** driven by anything the loop delivered in
  the window it re-stamps.
- A recalculation tied to the day boundary is **consistent** with that timing.
  It is **INFERRED**, from one instance, and it is not testable from these inputs:
  read 1 has no recorded clock, and reads 4–5 are on the same side of a midnight
  and both 2.4489, so the sample contains one crossing and no control crossing.
- It is also consistent with a settings change or a cloud-side change at any
  moment inside those 27 minutes; nothing observed separates those.

## 8. What is excluded, and what is not

| Statement | Status | Basis |
|---|---|---|
| The field equals the manual Max basal setting (2.40) | **Excluded** | §5: 2.4635 vs 2.40 on the same dated day |
| The field is a fixed multiple or unit conversion of any printed setting or daily total | **Excluded** | §6: 3.25 % spread, sign-changing |
| The field is a fixed fraction of the day's total insulin | **Excluded** | §6: 23–30 % error on the two days with both numbers |
| The field is a per-marker historical value | **Excluded** | already corrected: constant within a fetch, mutable between fetches |
| The field is the largest delivered rate in the window | **Excluded** | 2.70 U/h observed above every reading, §6 |
| The field is per-fetch jitter | **Excluded** | 41 s pair identical; 12 h 59 m pair identical |
| The field is re-computed on every fetch | **Excluded** | 13 h with no drift after the one change |
| A multiple of daily delivered basal | **Consistent to 0.50%, not proof** | §6: corrected 29.700 vs 30.820 U/day; n = 2 |
| Nightly recalculation | **Consistent, unproven** | §7: one crossing, no control |
| A cloud-side or settings quantity not printed anywhere | **Open** | nothing offline to compare |
| That the pump has no such setting | **Not claimed** | outside what any local artefact shows |

Offline, the learned-TDD readout the successor asked for does not exist: the
`display/message` body has no total
[source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md], the
GET settings routes are empty
[source: findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md],
the report CSV's auto-insulin section carries one number per day and no rate
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md], and
the local Nightscout export holds the reservoir series only — no TDD, no settings,
no `max_basal`.

## 9. Verdict

**UNDETERMINED, and one candidate family eliminated.** No quantity was observed
changing with the ceiling. The only quantity that can be dated against a ceiling
reading — the pump's printed Maximum Basal Rate, **2.40 U/h** on 14/12, the day
the field read **2.4635** U/h — sits **0.0635 U/h (2.646 %)** away from it, and no
reading lands on 2.40 at all (the other two are −0.588 % and +2.038 % off). The
field is therefore not that setting, not a fixed conversion of it, and not a
fixed conversion of any other printed setting or daily total. Its 3.25 % band,
four decimals, and off-grid values point at a computed number (INFERRED); which
computation is not derivable from anything on disk, and the data available cannot
decide it: a daily-basal multiple is consistent to 0.50% on the two corrected days but
n = 2 cannot promote it to proof; nightly recalculation and cloud-side state no
served document prints remain open.

**What would close it is a *second dated settings snapshot*, not another ceiling
read** — the previous successor's "pair the ceiling with the pump's max basal"
question is answered above and should not be asked again.

## 10. Successor (bounded)

**EZ — does the ceiling move while every printed settings value stays fixed?**
Take two dated Settings pages that bracket a ceiling change, from the one route
that serves them: two 2-day PDF reports (the accepted window is [2, 19) days
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]), with one
`display/message` ceiling read at each end of each report's range. Compare the
ceiling against **every** printed quantity on those pages (max basal, programmed
basal and 24-h total, max bolus, AIT, CR, ISF, target, daily TDD/Basal/Bolus) in
the same window, not against max basal alone.

**Cap: 6 vendor requests** — 2 `generateReport` + 2 `reportPdf` (one PDF each) and
one `POST display/message` fetch at each end of the bracket. `≥ 2 s` spacing, no
retry. If the parent run counts the two data fetches in its own cap, the lane cap
is 4 for the report half and the fetches are declared where they are spent.

**Blocker, stated plainly:** a ceiling change has been bracketed exactly once in
five readings, so it cannot be scheduled — the lane has to *catch* one. If
sampling is authorised instead, one `display/message` read per day for N days
brackets changes first (N requests), and the reports follow.

**Closes when** a printed quantity moves with the ceiling, **or** the ceiling
moves while every printed quantity on the two pages is unchanged — the second
outcome is a positive result too: it eliminates the whole settings-page family at
once and moves the question to cloud-side state that no served document prints.
**Assumptions (INFERRED):** that a 2-day report's Settings page is dated to a day
inside its range (observed once, 14/12/2026 in a 13–14/12 report).
**Non-duplicate:** EU asked what quantity sets the field; this asks only whether
the printed settings family moves with it, with the max-basal member already
excluded here.

**Numbers:** `numbers.json` in this directory carries the readings, the distinct
values, the ratio table, and both daily-aggregate tests.
