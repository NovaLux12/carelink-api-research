# Area CI — the CareLink Daily Report's Auto Insulin total does NOT equal the `bolusAmount` marker sum for the same window: 33.682 U vs 22.0 U (2026-12-15)

**Claim:** #313 · **Date:** 2026-12-15 · **Requests: 14 of a 20 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live requests, one account, one source — the
owner's own authenticated pass under the 2026-12-14 live-call authorisation)
for both the report total and the marker series. **INFERRED** for the
missing-slot arithmetic and every composition reading; marked below.

## 0. Accounting

**Requests: 14 of a 20 cap.** The live pass spent 10 on the report route (two
generations, each 1 `users/me` GET + 1 `generateReport` POST + 2 `reportStatus`
GETs + 1 `reportCsv` GET) and 4 on `snapshotTimelinesRange` GETs. No token
exchange; no Nightscout write. **Methods used: `GET` / `POST` (report
generation).** **Delay:** the `≥ 2 s` floor applies; the probe poll sleeps 2 s
and the two generations are 57 s apart. No committed timing ledger for this pass
(the probe logs to local scratch only).

## 1. The independent total

The CareLink Daily Report CSV (2026-12-14, generated at 23:52:59Z and downloaded
at 23:52:59–23:53:00Z) carries a section **"Aggregated Auto Insulin Data"**: one
row per day, `Date 2026/12/14`, `Time 00:00:00`, `Bolus Type Normal`, `Bolus
Source CLOSED_LOOP_AUTO_INSULIN`, **Bolus Volume Delivered 33.682 U** (Selected
33.682 U). The same report for the previous day records **40.303 U** delivered
(40.353 selected).

`GET /patient/reports/snapshotTimelinesRange` returned
`{"start":"2016-01-01T00:00:00.000Z","end":"2026-12-14T21:37:47.000Z"}` at
23:53Z and again at 00:43:40Z — the report's data snapshot for this day ends at
**21:37:47Z**. The report's sensor section ends 21:18:43Z (256 readings); the
pump-events section carries two `USER_SUSPEND` intervals on 2026-12-14
(00:27:05–00:37:08 and 13:53:03–13:57:40).

## 2. The marker series over the same window

From the 23:53:20Z `AUTO_BASAL_DELIVERY` capture, restricted to the report's
window (2026-12-14T00:00:00Z → 21:37:47Z):

| Quantity | Value |
|---|---:|
| `AUTO_BASAL_DELIVERY` markers in window | **138** |
| Sum of `bolusAmount` | **22.0 U** |
| Expected 5-minute slots in window | **259.6** |
| Slot coverage | **53.2 %** |
| Slots with no marker | **121.6** |
| `INSULIN` `activationType=AUTOCORRECTION` markers, full day to 23:45Z | 33 markers, 22.375 U (≤ 21:37:47Z: **17.825 U**) |
| Marker basal + autocorrection in window | **39.825 U** |

## 3. The comparison

**Neither mapping agrees with 33.682 U.**

- vs **marker basal alone (22.0 U)**: the report total is **+11.682 U
  (+53.1 %)**.
- vs **marker basal + autocorrections (39.825 U)**: the report total is
  **−6.143 U (−15.4 %)**.

**Residual arithmetic (INFERRED).** 11.682 U spread over the 121.6 slots with no
marker is **0.0961 U/slot = 1.153 U/h**. Removing the two report `USER_SUSPEND`
intervals (14.7 min ≈ 2.9 slots) gives 0.0984 U/slot = **1.18 U/h** — within
2 % of the **1.2 U/h** `Basal Rate (U/h)` the report prints at the day's start
and resume events. A second candidate model (each marker's amount held as the
rate until the next marker) gives 35.53 U, also near but not equal. Neither
model is a claim: they are candidate reconciliation sketches, both pointing the
same way.

**What this says about the wire-positive series.** The pump's own daily total is
**53 % larger than the sum of the observed `bolusAmount` markers** over the same
window. A read-only view that sums the observed markers will under-report
auto-basal; the missing slots evidently carried delivery at about the baseline
rate. That is consistent with the marker set being **partial** (markers appear in
about half the 5-minute slots), not with a missing marker meaning zero delivery
— the old CA question, now with an arithmetic pointer rather than a verdict
(CA remains closed UNDETERMINED). It also means the report aggregate **cannot**
be used as a witness that `bolusAmount` is a complete delivered-units series.
What the aggregate's exact composition is — auto-basal alone over all slots, or
an all-auto-insulin total under another cutoff — is not settled here.

## 4. Limits and assumptions (INFERRED)

- One account, one day, one snapshot cutoff; the 2026-12-14 report covers
  00:00→21:37:47Z, not a full 24 h (the snapshot stayed at 21:37:47Z for 50+ min
  after first read). A full-day comparison is carried to the successor.
- The 2026-12-13 total (40.303 U) has no marker capture to compare against.
- The report's aggregate row does not state its composition or cutoff; the
  snapshot range is the only window evidence available.
- One source (the owner's authenticated pass); no strength word is used.

## 5. Successor

**CX — What is the composition and cutoff of the `Aggregated Auto Insulin Data`
daily total, and what delivery occurs in the ~47 % of 5-minute slots with no
`AUTO_BASAL_DELIVERY` marker?** What is comparable: CI measured one partial
window (33.682 U vs 22.0 U); a full day and a second day are missing, and the
aggregate's label does not name its components. Blocker: a new report after the
snapshot rolls past 2026-12-14 24:00 (or a clinic/pump logbook that records
delivery without markers). Closes when a full-day total is compared with the
full-day marker totals under both candidate compositions and the missing-slot
delivery is estimated against the pump baseline — or the question is explicitly
retired. **Assumptions (INFERRED):** that the snapshot end bounds the aggregate
and that the baseline printed in the report is the rate on the marker-less
slots. **Non-duplicate:** CI asks for an independent total for the same window;
the old CK support note listed the Daily Report CSV as a candidate witness; this
pass delivered the comparison and found disagreement.
