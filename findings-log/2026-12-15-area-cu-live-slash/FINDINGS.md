# Area CU — the anonymously live deeper `/hcp/` page `pow.crm.settings` is slash-insensitive: bare and slashed are both 200 with the same bytes and digest on both hosts (2026-12-15)

**Claim:** #336 · **Date:** 2026-12-15 · **Requests: 12 of a 14 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live anonymous GETs, one source — this pass).

## 0. Accounting

**Requests: 12 of a 14 cap.** Two hosts (`carelink.medtronic.eu`,
`carelink-support.medtronic.com`) × 3 bare/slashed pairs. GET only; no token,
no cookie, no wordlist; no `X-System-ID` header sent. **Methods used: `GET`
only.** **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside the
per-host `flock`; kernel body-mtime floors **2.79 s** (`.eu`, 5 gaps) and
**2.91 s** (support, 5 gaps), **0 gaps under 2.5 s**. `results.jsonl` holds 12
rows.

## 1. The cells

| host | path | status | bytes | body sha256 | `Content-Type` |
|---|---|---:|---:|---|---|
| eu | `/hcp/configuration/public/pow.crm.settings` | **200** | 96 | `a977733a53ee0d5f…` | `application/octet-stream` |
| eu | `/hcp/configuration/public/pow.crm.settings/` | **200** | 96 | `a977733a53ee0d5f…` (same) | `application/octet-stream` |
| eu | `/hcp/configuration/public/cua.crm.settings` | 412 | 0 | — | none |
| eu | `/hcp/configuration/public/cua.crm.settings/` | 412 | 0 | — | none |
| eu | `/hcp/configuration/public/logbook.supported.entry.types` | 412 | 0 | — | none |
| eu | `/hcp/configuration/public/logbook.supported.entry.types/` | 412 | 0 | — | none |
| support | `/hcp/configuration/public/pow.crm.settings` | **200** | 97 | `370e3bba0d28c540…` | `application/octet-stream` |
| support | `/hcp/configuration/public/pow.crm.settings/` | **200** | 97 | `370e3bba0d28c540…` (same) | `application/octet-stream` |
| support | `/hcp/configuration/public/cua.crm.settings` | 412 | 0 | — | none |
| support | `/hcp/configuration/public/cua.crm.settings/` | 412 | 0 | — | none |
| support | `/hcp/configuration/public/logbook.supported.entry.types` | 412 | 0 | — | none |
| support | `/hcp/configuration/public/logbook.supported.entry.types/` | 412 | 0 | — | none |

**Note on the probe's own role text.** The script labelled the bare
`cua.crm.settings` and `logbook.supported.entry.types` cells as controls
expected 200. That expectation was wrong for an anonymous request: their
recorded 200s (104/105 B and 226 B) were recorded with `X-System-ID: ProWeb`);
anonymous, both answer 412. The live anonymous page pair in this pass is
`pow.crm.settings` only.

## 2. Result

**On the live deeper page, the bare and slashed forms agree: both 200, identical
bytes and identical digest on each host.** The `/hcp` root asymmetry (`/hcp` 200
vs `/hcp/` 404) does **not** recur on `pow.crm.settings`; it remains a property
of the `/hcp` selector itself, not of deeper existing paths. The two
header-gated pairs add two more slash-insensitive observations — `cua.crm.settings`
and `logbook.supported.entry.types` answer 412 on both forms, on both hosts —
but they are not anonymous live pages, so the live-page result rests on
`pow.crm.settings` (a 96/97 B config key, one per host).

## 3. Limits and assumptions (INFERRED)

- One anonymously live deeper page pair per host; both are config keys
  (`application/octet-stream`), not an HTML page. No header was sent, so the
  header-present forms of the two 412 pairs remain untested.
- The 412 readings show both forms are treated alike, but a header-present run
  is what would show a live page's slash behaviour under the gate.
- One source; no strength word is used.

## 4. Successor

**DB — With the documented `X-System-ID: ProWeb` header (no token, no cookie),
are the header-gated deeper pages (`cua.crm.settings`,
`logbook.supported.entry.types`, or any deeper HTML page) slash-insensitive
too — and does any deeper existing HTML page show the `/hcp` root asymmetry?**
What is comparable: CU scored the one anonymous live page (`pow.crm.settings`)
and found bare = slashed; the other two pairs answered 412 anonymously. Blocker:
a bounded GET budget with the header (no POST). Closes when a header-present
live deeper page pair is scored per host and compared with the root pair.
**Assumptions (INFERRED):** that `X-System-ID: ProWeb` unlocks the recorded
200 bodies and that the gate is unchanged. **Non-duplicate:** BB measured
prefix roots; BG measured two absent deeper pairs; CU measured the anonymous
live deeper page and the anonymous 412 pairs; DB is the header-present
follow-up.
