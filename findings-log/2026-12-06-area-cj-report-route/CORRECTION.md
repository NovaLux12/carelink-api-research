## Correction (2026-12-06) — verifier-found errors in the format and interceptor claims

A fresh-context verifier on PR #308 refuted two claims in the original text
below. Both are corrected here; the original wording is retained above as the
record. No request was sent for this correction (0 of a 0 cap, methods none,
delay vacuous).

1. **`clientTime` was wrong.** The original said the no-argument `.format()`
   resolves to `""` for local time. Re-derivation of the two bundled overrides:
   the UTC plugin overrides `g.format` at byte **2402607** as
   `var f=g.format;g.format=function(S){return f.call(this,S||(this.$u?"YYYY-MM-DDTHH:mm:ss[Z]":""))}`,
   where `f` is that module's own saved formatter, assigned by `var f=g.format`
   at the same byte 2402607. Its no-argument default is `YYYY-MM-DDTHH:mm:ssZ`,
   which the core Dayjs formatter defines at byte **1108798**. So `S||...` yields
   `""` and the core formatter turns that back into **`YYYY-MM-DDTHH:mm:ssZ`**,
   not `""`. The plugin is active on the `z` used by the report builder (extension
   at byte **647744**). The corrected candidate body below uses this value.
   **INFERRED** that this is what runs in a live client: the bundle is static.
2. **"One visible interceptor" was wrong.** There are **three** registrations
   of the HTTP interceptor token at bytes **2204386**, **2204423** and
   **2204460** (`jd`, `wm`, `t_`). Byte **2182679** is inside `wm`, not the start
   of its `intercept` method; that method begins at byte **2182619**. None of
   the three transforms the body; the `Content-Type` claim survives.
3. **Two type claims were under-labelled.** `patientId` is unwrapped here and
   stringified in the sibling CC DTO — consistent with numeric, but the bundle
   does not declare the type (**INFERRED**). `aggregatedCsvEnabled` is a
   parameter whose type is not fixed at the call site (**INFERRED** boolean).

The root-cause status is unchanged: **NOT established**. The corrected
candidate body for a future authorised probe is:

```json
{
  "clientTime": "YYYY-MM-DDTHH:mm:ssZ",
  "dailyDetailReportDays": [],
  "patientId": <the caller's unwrapped user.id>,
  "reportFileFormat": "<catalogue value, e.g. PDF>",
  "reportShowAdherence": false,
  "reportShowAssessmentAndProgress": false,
  "reportShowBolusWizardFoodBolus": false,
  "reportShowDashBoard": false,
  "reportShowDataTable": false,
  "reportShowDeviceSettings": false,
  "reportShowEpisodeSummary": false,
  "reportShowLogbook": false,
  "reportShowOverview": false,
  "reportShowWeeklyReview": false,
  "reportShowSettingsHistory": false,
  "reportShowInsulinAssessment": false,
  "startDate": "YYYY-MM-DD",
  "endDate": "YYYY-MM-DD",
  "aggregatedCsvEnabled": false
}
```

`verify.py` was updated to assert the corrected anchors (core format at byte
1108798, plugin override at 2402607, all three interceptor registrations and
the `intercept` method start at 2182619) and passes offline at 0 requests.
