# Area EW — SmartGuard auto-basal per day from reservoir mass balance (2026-12-15)

**Claim:** #390 (EW), new area · **Date:** 2026-12-15 · **Requests to a CareLink host
in this lane: 0 of a 0 cap** · **Revisions:** 1

**Evidence class.** **OBSERVED** for every reservoir sample, drop, treatment
amount, marker count, marker sum and coverage figure below: each is recomputed
here from read-only Nightscout Mongo exports and read-only CareLink
`display/message` marker captures of the owner's own account, and the figures
can be re-derived from the inputs listed in §2. **INFERRED** for every statement
about what a reservoir drop *means* — that a fall in `pump.reservoir` is
delivered insulin, that a rise is a fill, that a treatment row is a delivery —
and for every day-boundary and dedupe rule; each is marked where it appears. No
PUBLISHED vendor claim is made.

**Source discipline.** The inputs are scratch exports and are **not committed**
to this repository. This page reproduces aggregates only: daily totals, counts,
rates, refusal reasons. No per-sample reservoir series, no pump serial, no
patient identifier and no glucose series appears. One source throughout — the
owner's pump, read through two of its own records (reservoir status and marker
events). Those two records are **one source**, not two: same producer, and the
marker record is generated from the same delivery the reservoir measures. No
strength word (`independently`, `corroborated`, `confirms`) is used for their
agreement anywhere below.

---

## 1. Question

How much insulin did the loop deliver as **auto-basal**, per day and as an
effective hourly rate, across 2026-11-27 → 2026-12-15 — from the reservoir
alone, without having to trust the treatment feed?

The treatment feed is not a safe sole source here: it is missing on some days
and duplicated on others (§5). The reservoir is a direct measure of what left
the pump, so it can carry the total; the treatment feed is then used only to
subtract the boluses, and a day where that subtraction does not close is
excluded rather than patched.

## 2. Methods and request accounting

**Requests to a CareLink host from this lane: 0 of a 0 cap.** No `GET`, `POST` or
`OPTIONS` request, token exchange or browser session was issued against any
`clmedtronic`/`minimed`/`clcloud` host; the ≥ 2 s inter-request delay floor is
satisfied vacuously. Everything below is computed from local read-only exports
already on disk.

| Input | Rows | Window |
|---|---:|---|
| `ds_all.json` — `created_at`, `pump.reservoir` (U, 0.1 U quantum) | 8 071 (8 058 non-null) | 2026-11-27T20:44:03Z → 2026-12-15T13:45:34Z |
| `tr_all.json` — `created_at`, `eventType`, `insulin`, `notes` | 685 | same |
| `basal-capture-2026-12-14T23-53-20-446Z-events.json` — marker events | 194 (153 `AUTO_BASAL_DELIVERY`) | 2026-12-14 full day |
| `basal-capture-2026-12-15T13-20-01-254Z-events.json` — marker events | 203 (159 `AUTO_BASAL_DELIVERY`) | 2026-12-14T13:45:47Z → 2026-12-15T12:10:46Z |

Steps, each with its assumption stated:

1. **Drop intervals (OBSERVED).** Consecutive non-null reservoir samples are
   paired; the difference is the insulin that left the pump in that interval.
   Null samples are skipped, not treated as zero — the chain is bridged across
   them, which is what conserves mass. Raw consecutive rows: median gap 162 s,
   14 gaps exceed 600 s, largest 900 s. The bridged non-null chain used for the
   differences has 15 gaps > 600 s, largest 1,376 s (2026-12-10, two nulls
   inside).
2. **Refills (OBSERVED for the rise, INFERRED for the rule).** A rise of more
   than 1.0 U is a fill. Five occur, each a rise to a nominal full reading
   (§4.2). The interval carrying the rise and the following **30 min** are
   excluded. The 30 min is not arbitrary: the nominal reading is not a
   measurement, and the true level appears within **2.0–10.2 min** in all five
   fills (§4.2). Without this exclusion, 12–43 U of fill-settle would be counted
   as delivered insulin.
3. **Duplicate treatment rows (OBSERVED for the pairs, INFERRED for the rule).**
   A treatment row whose delivered amount equals the amount of an adjacent row
   within **120 s** is collapsed to one, *regardless of `eventType`*. Five rows
   are dropped this way (18.625 U), of which the material one is
   2026-12-05T18:22:42Z `Meal Bolus` 16.0 U and 18:22:43Z `Correction Bolus`
   16.0 U — one second apart, one 15.2 U reservoir drop ~11 min after the rows
   (18:33:47Z). A same-amount
   rule that also required a matching `eventType` leaves both rows in and drives
   that day's basal from 19.83 U to 3.82 U, which is why the rule is
   eventType-blind.
   Rows duplicating an earlier row **15–20 min** apart are *not* merged: the
   same-amount, 15-min-apart pattern is a property of whole broken days
   (2026-12-07, -10, -11), and merging it row-by-row is indistinguishable from
   deleting genuine repeat corrections. Those days are excluded instead (§5).
4. **Day attribution (INFERRED).** An interval belongs wholly to the UTC day
   containing its **end** sample. No interpolation: the reservoir is quantised
   to 0.1 U and moves in steps, so interpolating a midnight value would invent
   precision the series does not have. Reservoir spans are 23.89–23.99 h, so a
   day's window is the first-to-last sample, not exact midnight.
5. **Daily auto-basal** = Σ(drops attributed to the day) − (deduped bolus
   amount for the day). "Bolus" is every treatment row with `insulin > 0`:
   `Meal Bolus` and `Correction Bolus`. `Note`, `BG Check` and `Carb
   Correction` carry 0 U and contribute nothing.
6. **Screen (INFERRED).** A day is usable only if all three hold: reservoir span
   ≥ 23.5 h; at least one treatment row with insulin; and the resulting basal
   rate lies in **0.5–1.5 U/h**. The third condition is the one that does the
   work — it is a mass-balance closure test, and the days the preliminary pass
   flagged by inspection are exactly the days that fail it (§5). No day was
   excluded for a reason that is not visible in the data itself.

## 3. Validation: does the arithmetic land on a second delivery record?

The marker capture is a per-cycle record of what the loop says it delivered. It
is a different artefact from the reservoir but **not a different source** — the
same pump produced both — so this is a closure check, not corroboration. If the
method is right, drop − bolus should equal the marker sum.

| Window | Σ reservoir drops | − deduped bolus | = basal (method) | Σ `AUTO_BASAL_DELIVERY` markers | Difference |
|---|---:|---:|---:|---:|---:|
| 2026-12-14, full day | 68.70 U | 44.85 U | **23.85 U** | **23.80 U** (153 markers) | **0.05 U** (0.2 %) |
| 2026-12-15, 00:00 → 12:10:46 | 24.90 U | 8.18 U | **16.72 U** | **16.75 U** (107 markers) | **0.03 U** |

This is a closure check on two windows, not corroboration by a second source.
It matters because it also validates the **dedupe rule** rather than merely the
subtraction: on 2026-12-14, without collapsing the 20:50:59Z / 20:51:00Z 0.6 U
pair the method returns 23.25 U — 0.55 U *below* the markers — and with it,
23.85 U. The 0.1 U reservoir quantum bounds how closely this can ever agree.

## 4. What the reservoir itself shows

### 4.1 Series shape (OBSERVED)

Values run 14.7–300.0 U on a 0.1 U grid; 890 of 8 058 samples sit exactly on an
integer. Adjacent-pair histogram (8,047 raw pairs; the bridged chain has 8,057
intervals with 4,503 / 2,010 / 811 at 0.0 / −0.1 / −0.2): 0.0 U ×4 501 (56 % of
pairs — no delivery in that sample gap), −0.1 U ×2 008, −0.2 U ×810, then a
long tail whose extreme, −43.0 U, is a **fill settle rather than a bolus**
(§4.2); the largest bolus-shaped single interval is −20.0 U. Only 9 rises occur
in those 8,047 pairs: five are fills and four are +0.1 U, reading noise, not
insulin.

### 4.2 Fills write a nominal level, not a measured one (OBSERVED)

| Fill (UTC) | Level before | Reading immediately after | Settled level | Settle Δ | Settled within |
|---|---:|---:|---:|---:|---:|
| 2026-11-30T11:59:43Z | 84.5 | **300** | 263.5 | 36.5 U | 10.0 min |
| 2026-12-03T11:32:40Z | 18.8 | **300** | 263.9 | 36.1 U | 8.3 min |
| 2026-12-06T13:42:37Z | 14.7 | **266** | 265.4 | 0.6 U | 2.0 min |
| 2026-12-09T10:49:26Z | 41.2 | **300** | 287.6 | 12.4 U | 2.5 min |
| 2026-12-12T11:19:28Z | 22.8 | **300** | 256.9 | 43.1 U | 10.2 min |

Four of five fills report a flat **300 U** the instant they happen, then fall to
the real level — 256.9–287.6 U — over the next 2–10 min. The 300 U reading is
therefore **not** a measurement of what is in the reservoir, and a naive
mass-balance that counts every fall as delivery over-counts a fill day by
12–43 U. Any fill before the export's first sample is invisible here: the series opens at
256 U on 2026-11-27T20:44Z, mid-day, so that fill is outside the window.
The `Settled within` column is the first post-rise reading that reaches the settled
level and is held (a plateau rule), not a minimum over 30 min; a min-over-30-min
reading is longer (22.3 and 27.5 min for the 12-03 and 12-09 fills).

### 4.3 Screened days — auto-basal delivery (OBSERVED per day, INFERRED as basal)

| Day (UTC) | Σ drops | − bolus | **Auto-basal** | U/h | Reservoir span | Fill removed (net U) |
|---|---:|---:|---:|---:|---:|---:|
| 2026-12-01 | 95.30 | 72.275 | **23.025** | 0.961 | 23.96 h | — |
| 2026-12-02 | 75.50 | 49.575 | **25.925** | 1.084 | 23.92 h | — |
| 2026-12-03 | 66.60 | 47.900 | **18.700** | 0.781 | 23.94 h | −244.9 |
| 2026-12-04 | 71.10 | 52.725 | **18.375** | 0.768 | 23.93 h | — |
| 2026-12-05 | 87.10 | 67.275 | **19.825** | 0.827 | 23.96 h | — |
| 2026-12-06 | 86.60 | 64.075 | **22.525** | 0.942 | 23.92 h | −250.7 |
| 2026-12-08 | 75.50 | 56.400 | **19.100** | 0.797 | 23.97 h | — |
| 2026-12-09 | 96.90 | 72.500 | **24.400** | 1.018 | 23.96 h | −241.9 |
| 2026-12-12 | 85.20 | 68.200 | **17.000** | 0.712 | 23.89 h | −234.0 |
| 2026-12-13 | 76.00 | 57.475 | **18.525** | 0.774 | 23.93 h | — |
| 2026-12-14 | 68.70 | 44.850 | **23.850** | 0.994 | 23.99 h | — |
| **11 days** | **884.50** | **653.25** | **231.25** | **0.878** | **263.37 h** | |

The "fill removed" column is the net reservoir level change taken out of that
day's interval sum (negative = the level rose): the Σ drops column already
excludes it, so the three left-hand columns still subtract. On a fill day Σ drops
is therefore delivered insulin only, not starting-minus-ending reservoir.

**Headline.** Mean **21.02 U/day**; median **19.83**; standard deviation 2.99;
range **17.00–25.93 U/day**; mean effective rate **0.878 U/h** over 263.37 h of
reservoir time. Total insulin out of the reservoir across these days averages
80.4 U/day, of which 59.4 U is bolus and 21.0 U auto-basal — an auto-basal share
of about **26 %**.

The four refill days are included: the fill itself is removed by rule 2 and the
remaining 24 h close normally (0.71–1.02 U/h). Excluding them instead would
leave 7 days at mean 21.23 U/day — a 0.21 U difference, which is the size of the
choice, not of the finding.

## 5. Excluded days, and what excludes them

| Day (UTC) | Reservoir drop | Deduped bolus | Residual | Residual U/h | Why excluded |
|---|---:|---:|---:|---:|---|
| 2026-11-27 | 7.20 | 9.150 | −1.950 | −0.598 | Partial: series starts 20:44Z (3.26 h), and only 6 treatment rows exist |
| 2026-11-28 | 64.00 | 0.00 | 64.00 | 2.679 | **No treatment rows at all** — boluses are in the reservoir but not in the feed |
| 2026-11-29 | 70.30 | 0.00 | 70.30 | 2.936 | **No treatment rows at all**, as above |
| 2026-11-30 | 82.40 | 34.550 | 47.850 | 1.998 | Fill day **and** an implausible residual: uncaptured deliveries |
| 2026-12-07 | 77.70 | 108.925 | −31.225 | −1.305 | Bolus rows exceed the whole day's reservoir fall; rows duplicated |
| 2026-12-10 | 78.30 | 73.550 | 4.750 | 0.198 | Same: bolus rows nearly exhaust the reservoir fall |
| 2026-12-11 | 85.60 | 96.450 | −10.850 | −0.453 | Same: bolus rows exceed the reservoir fall |
| 2026-12-15 | 31.60 | 14.275 | 17.325 | 1.260 | Partial: 13.75 h of reservoir span (see §6.2) |

The 2026-12-07/-10/-11 failure is not subtle and is worth naming, because it is
the reason the mean is not simply "sum every day and divide": the treatment feed
on those days contains pairs of rows with the **same amount 15–20 min apart**
where the reservoir records **one** delivery. On 2026-12-10 a 19.0 U `Meal Bolus`
appears at 17:43:20Z and again at 17:58:20Z, and the reservoir falls 19.0 U once,
between 17:54:26Z and 17:56:35Z. Removing that one duplicate moves 2026-12-10
from 0.20 U/h to a plausible 23.75 U (0.99 U/h) — but a rule that removes it
also removes genuine repeat corrections on sound days, so the whole day is
excluded instead. **Three of the nineteen days have a treatment feed that over-counts
deliveries, and eight of the nineteen cannot carry a basal figure at all.**

## 6. Daily shape

### 6.1 2026-12-14, from the marker record (OBSERVED)

Same day as the mass-balance row above, viewed from the loop's own per-cycle
record: **153 markers, 23.800 U, 288 five-minute slots, 53.12 % coverage,
0.992 U/h over 24 h, 1.867 U/h on present cycles.** All 153 markers carry
`maxAutoBasalRate` 2.4635 U/h *in this capture*; area EP records 2.4489 U/h for
the same slots in later captures, i.e. that field is re-stamped at fetch and
must not be read as a configured constant
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md].

Amounts lie on a 0.025 U grid (0.025–0.225 U), largest count at 0.2 U (64 of
153). Hourly:

| Hour | Markers | U | U/h on present cycles | Hour | Markers | U | U/h on present cycles |
|---|---:|---:|---:|---|---:|---:|---:|
| 00 | 5 | 0.800 | 1.920 | 12 | 4 | 0.350 | 1.050 |
| 01 | **0** | **0.000** | — | 13 | 2 | 0.175 | 1.050 |
| 02 | 4 | 0.200 | 0.600 | 14 | 8 | 1.650 | 2.475 |
| 03 | 11 | 1.300 | 1.418 | 15 | 3 | 0.625 | 2.500 |
| 04 | 12 | 2.100 | 2.100 | 16 | 7 | 1.400 | 2.400 |
| 05 | 12 | 2.250 | 2.250 | 17 | 1 | 0.025 | 0.300 |
| 06 | 7 | 0.725 | 1.243 | 18 | **0** | **0.000** | — |
| 07 | 11 | 2.150 | 2.345 | 19 | 6 | 1.025 | 2.050 |
| 08 | 8 | 0.925 | 1.388 | 20 | 6 | 1.025 | 2.050 |
| 09 | 10 | 1.950 | 2.340 | 21 | 6 | 1.125 | 2.250 |
| 10 | 8 | 1.575 | 2.363 | 22 | 9 | 0.925 | 1.233 |
| 11 | 9 | 1.025 | 1.367 | 23 | 4 | 0.475 | 1.425 |

Eight-hour blocks: 00–08 **9.525 U**, 08–16 **8.275 U**, 16–24 **6.000 U**.
The 04:00–08:00 band delivers most (7.225 U); the least 4-hour band is
00:00–04:00 (2.300 U), then 16:00–20:00 (2.450 U) and 12:00–16:00 (2.800 U) —
consistent with the 4-hour buckets already recorded for this capture
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md].
Two hours hold **no marker at all** (01:00, 18:00). Whether that is a suspension,
a lost CGM cycle, or a hole in the capture is **not established here**; area EP
records 2 `USER_SUSPEND` rows and a maximum marker gap of 81.3 min on this day,
which would be consistent with it, but one day's coincidence is not evidence.

Coverage, not rate, is the quantity that varies: the per-present-cycle rate stays
in 0.3–2.5 U/h across every hour that has markers, while slot coverage swings
0–100 %. A 53 % coverage day is not a half-rate day.

### 6.2 2026-12-15, partial (OBSERVED)

Marker record, 00:00 → 12:10:46Z: **107 markers, 16.750 U, 73.2 % of 146.15
slots, 1.375 U/h over the elapsed window**. Mass balance over the same window:
16.72 U (§3). Mass balance to the end of the reservoir (13:45:34Z): **17.33 U
over 13.75 h = 1.260 U/h**. The reservoir export extends past the marker capture
(13:20:01Z) and its snapshot window ends at 12:10:46Z, so the 0.60 U fall after
12:10:46Z is later delivery outside the capture window — not a marker-stream
hole or an arithmetic discrepancy. Against the 11-day mean of 0.878 U/h, this
partial day runs **43 % higher**.

## 7. Reconciliation with the preliminary pass

Seven of the eleven screened days reproduce to ≤ 0.01 U (rounding), plus the
partial 15 Dec day:

| Day | Preliminary | This pass | Δ |
|---|---:|---:|---:|
| 12-01 | 23.02 | 23.025 | +0.005 |
| 12-02 | 25.92 | 25.925 | +0.005 |
| 12-03 | 18.70 | 18.70 | 0.00 |
| 12-04 | 18.37 | 18.375 | +0.005 |
| 12-05 | 19.83 | 19.825 | −0.005 |
| 12-08 | 19.10 | 19.10 | 0.00 |
| 12-14 | 23.85 | 23.85 | 0.00 |
| 12-06 | 22.73 | 22.525 | **−0.205** |
| 12-12 | 16.52 | 17.00 | **+0.48** |
| 12-13 | 18.62 | 18.525 | **−0.095** |
| 12-09 | 28.93 | 24.40 | **−4.53** |
| 12-15 (partial, excluded) | 17.325 U / 1.26 U/h | 17.325 / 1.260 | 0.00 |

The 12-06 difference is **not** a null — 12-06 has none: its two +0.1 U
noise rises (07:30:13Z, 15:34:08Z) are included by the net rule (86.6 U drop →
22.525 U basal) and excluded by the falls-only preliminary (86.8 U → 22.725 U).
The 12-12, 12-13 and 2026-12-09 differences are **not** explained by the
null-bridging comparison, and I could not reproduce the preliminary values for
them: on 12-13 first−last is 201.2 − 125.2 = 76.0 U → 18.525 U basal, identical
to this pass; 12-12's four nulls span 1.50 U across three bridging intervals
against a 0.48 U gap; and on 2026-12-09 the day has no nulls and its intervals
reconcile exactly to its endpoints (Σ = −145.0 U = first − last with the 258.8 U
fill removed), with each of the four post-fill correction rows (10:59:30Z 0.975,
11:04:31Z 1.70, 11:09:30Z 0.975, 11:14:30Z 0.775) matched one-for-one by a
reservoir drop of the same size (1.0, 1.7, 1.0, 0.7 U). The preliminary method is
not on the inputs, so no mechanism is claimed for these three; **24.40 U is the
number 2026-12-09 supports** and 28.93 is the figure that needs re-deriving.
Because 12-09 is the maximum, that single day accounts for essentially all of
the 0.40 U gap between the preliminary mean (21.42) and this pass's (21.02), and
it moves the range maximum from 28.93 to 25.93.

The preliminary exclusions also fall out of the data here, by a different route:
Nov-27–30 missing treatment rows (Nov-28 and -29 have literally none),
Dec-07/-10/-11 duplicated rows, Dec-15 partial. The screen in §2 step 6 selects
the same set from a closure test, without a hand-maintained list — which is why
agreement on the exclusions is worth more than agreement on the numbers.

Attribution choice is the remaining free parameter: attributing each interval by
its start, midpoint, or end sample moves an individual day by at most 0.60 U and
the 11-day mean between 20.98 and 21.02 U.

## 8. Caveats

- **The reservoir measures what left the pump, not what reached the tissue.** A
  set change, a kink, or a prime is indistinguishable from delivery in this
  arithmetic. Nothing here says the insulin was absorbed.
- **Fill handling is a rule, not a measurement.** If a fill settled over more
  than 30 min, that day's basal is overstated. Observed settles are 2.0–10.2 min
  (§4.2), so the margin is ~3×, but it is a margin, not a proof.
- **`pump.reservoir` is an inference target, not a calibrated instrument.** It is
  quantised to 0.1 U, which bounds any single day at ±0.05 U from quantisation
  alone; the 0.05 U agreement in §3 sits at that floor and cannot be read as
  more precise than it is.
- **Eleven days is a small sample and they are not independent of each other**
  (one person, one pump, consecutive days, shared meal patterns). The standard
  deviation of 2.99 U/day is a description of these days, not an estimate of a
  population.
- **What would falsify the method:** a day where the marker capture and the
  reservoir disagree by more than ~1 U over a full 24 h while both are complete.
  Two windows were checked and neither does (§3). A third and fourth would
  strengthen it; two is what exists.
- **What would falsify a daily figure:** a treatment row missing from the feed
  that the reservoir absorbed. The 0.5–1.5 U/h screen only catches this when the
  omission is large; a single uncaptured 1 U correction on a screened day would
  go unnoticed and would understate that day's basal by 1 U.

## 9. Reproduce

`ew_final2.py` in the run-4 scratch directory reads the four inputs above and
writes `numbers.json` (daily table, exclusions and reasons, fill settles, dropped
duplicates, marker hourly, summary). No network access; no vendor request.

```
python3 ew_final2.py
```

## Correction (2026-12-15) — area RECON: the daily series is 28.5 U/day, not 21.0; the feed's
bolus term carries a co-delivered basal quantum

**Append-only.** Nothing above this line is edited. **Revisions: 1 → 2.** Every daily figure in
§4.3 is superseded; the method, the exclusions and the fill table stand.

**What changed the answer.** A CareLink **Data Table** report for 13–14 Dec (obtained after this
page closed) prints each bolus event's *set-for-delivery* amount next to its own daily
`Total Bolus` / `Total Basal` split. Every auto-correction row in the treatment feed exceeds the
pump's bolus amount by a constant — **+0.211 U** on 13 Dec (39/39 events), **+0.205 U** on
14 Dec (27/27) — while every meal bolus matches to 0.000 U (6/6). The pump's 13 Dec split
(bolus 49.253 + basal 26.772 = total 76.025) excludes that quantum from bolus; the reservoir
(76.1 U drained) agrees with the split, not with the feed (57.475 U of bolus). **INFERRED** that
it is basal co-delivered with the correction and reported in the basal column.
Full arithmetic: `findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md`.

### Retraction 1 — §2 step 5 and §4.3, the daily table

Step 5 defined the bolus term as "every treatment row with `insulin > 0`". In this feed that
includes one basal quantum per auto-correction, so step 5's subtraction removes basal from the
basal figure: **every day in §4.3 is low by n_corrections × quantum.**

| Day (UTC) | n corr. | §4.3 basal | Revised | Revised U/h |
|---|---:|---:|---:|---:|
| 2026-12-01 | 49 | 23.025 | **33.070** | 1.378 |
| 2026-12-02 | 33 | 25.925 | **32.690** | 1.362 |
| 2026-12-03 | 54 | 18.700 | **29.770** | 1.240 |
| 2026-12-04 | 43 | 18.375 | **27.190** | 1.133 |
| 2026-12-05 | 31 | 19.825 | **26.180** | 1.091 |
| 2026-12-06 | 35 | 22.525 | **29.700** | 1.238 |
| 2026-12-08 | 27 | 19.100 | **24.635** | 1.026 |
| 2026-12-09 | 26 | 24.400 | **29.730** | 1.239 |
| 2026-12-12 | 31 | 17.000 | **23.355** | 0.973 |
| 2026-12-13 | 39 | 18.525 | **26.754** | 1.115 |
| 2026-12-14 | 34 | 23.850 | **30.820** | 1.284 |
| **11 days** | **402** | **231.25** | **313.894** | **1.189** |

13 and 14 Dec use their measured quantum (0.211, 0.205); the other nine use 0.205 — the one
INFERRED step. A flat 0.205 gives a mean of 28.515; a flat 0.211, 28.734; a per-day quantum
anywhere in 0.19–0.22 puts the mean in **27.97–29.06 U/day**. Every day moves up by 5.3–11.1 U,
so §4.3's figures were lower bounds.

### Retraction 2 — §4.1, the headline

| | §4.1 as published | Revised |
|---|---:|---:|
| Mean | 21.02 U/day | **28.54 U/day** (28.536 series mean) |
| Median | 19.83 | **29.70** |
| SD | 2.99 | **3.16** |
| Range | 17.00 – 25.93 | **23.36 – 33.07** |
| Mean effective rate | 0.878 U/h | **1.19 U/h** |
| Auto-basal share of reservoir output | ≈ 26 % | **35.5 %** |

The share is the check: the pump prints `Total Basal 35 %` for the one complete day it can print
it (26.772 / 76.025 = 35.21 %). Published here as 26 %, now 35.5 % — computed from the reservoir
and the corrections' count, not fitted to the report.

### Retraction 3 — §3, the closure check is an identity

`drop − feed bolus = marker basal sum` holds because the feed's bolus and the basal markers are
both short by the same quanta. The 0.05 U and 0.03 U agreements in §3 are therefore not evidence
that the method is right; they are evidence that two quantities share one error. The corrected
closure — reservoir against `AUTO_BASAL` markers **plus** n × quantum — agrees to 0.050 U on
14 Dec and 0.025 U in the report window, and that version is a test.

### What is not changed

- **The exclusions in §5 stand**, on the same days, though one reason must be restated: 12-10's
  residual falls from +4.750 U (0.198 U/h) to **+0.650 U (0.027 U/h)** once the quantum is
  removed, so it is excluded because it is still below the 0.5 U/h screen, not because its rows
  are duplicated. 12-07 (−31.225 → −17.90), 12-11 (−10.850 → +1.86) and 11-30 (47.850 → 44.570)
  are unaffected in substance: each carries a feed defect larger than the quantum.
- **The fill table (§4.2), the quantum findings (§4.1 series shape) and the point that coverage,
  not rate, is what varies (§6.1)** are unchanged: they never used the bolus term.
- **§7's reconciliation with the preliminary pass** is superseded in every cell that reports a
  basal figure; the 12-09 conclusion (24.40 is the number the data supports, against a
  preliminary 28.93) survives as a statement about the uncorrected method, and becomes 29.730
  under the corrected one.
- **§8's falsification test** ("a day where the marker capture and the reservoir disagree by more
  than ~1 U over a full 24 h") is now known to be satisfiable by the quantum alone — 6.97 U on
  14 Dec — so it must be restated as *after* removing n_corrections × quantum.
