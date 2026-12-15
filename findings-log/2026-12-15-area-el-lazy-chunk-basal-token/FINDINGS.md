# Area EL — the 211 patient lazy chunks declare `AUTO_BASAL_DELIVERY` but do not read `bolusAmount`

**Question (area EL).** Across all 211 patient lazy chunk bodies, does any chunk
render `AUTO_BASAL_DELIVERY` data or read `bolusAmount` values?

**Answer.** No. `bolusAmount` occurs **0 times in 211 bodies** — and so does every
case and snake-case near-miss of it. `AUTO_BASAL_DELIVERY` occurs **twice, in one
body, and both occurrences are the same declaration**: a marker-type enum member
that the client's own marker renderer never branches on. The only chunk that
renders event markers at all is `6746.c6795ff7e9ff468d.js`, and both of its marker
`switch` statements enumerate cases that omit `AUTO_BASAL_DELIVERY`.

---

## Methods

| | |
|---|---|
| Host | `carelink.minimed.eu` — the single host, nothing else contacted |
| Method | `GET` only. No POST, no token exchange, no headers beyond `curl --compressed` |
| Population | the 211 names in the committed list `lists/derived.txt` of area AU |
| Requests sent | **212 of a 215 cap** — 1 control + 211 sweep cells |
| Throttle | `sleep 2.05 s` before each request inside one sequential loop; 210 measured inter-body gaps, **minimum 2.096 s**, median 2.112 s, none under 2.0 s |
| Wall clock | 13:25:20Z → 13:32:47Z (447 s) on 2026-12-15; 447/212 = 2.108 s per request |
| Bodies | written to a scratch directory outside the repo and **not committed**; only sizes, digests, offsets and ≤120-char sanitised snippets are recorded here |

Request accounting is exact: 212 rows in the ledger, one per request, each written
as that request completed. `seq=1` is the control; `seq=2..212` are the sweep.

**Corpus provenance, stated rather than assumed.** The list is AU's committed
`derived.txt`, produced by reading `f.u` out of the runtime fetched on 2026-11-11.
**This run did not re-derive `f.u`** — it fetched the listed 211 names as given, so
this census is a census *of that committed population*, not of whatever today's
runtime emits. If a chunk has been emitted or renamed since 2026-11-11, it is not
in this measurement. That is a real limit, not a formality; re-deriving it needs
AU's `derive.py` and one extra runtime request, which this area's budget did not
spend.

### Controls

A zero over 211 bodies is only a measurement if the matcher and the URL form are
both shown live on the same run. Four controls were carried:

1. **Known chunk, pinned digest.** `common.206e355a4a593fbd.js` on its emitted
   name: **200 / 21 157 B / `de1f782d…`** — identical to the digest AU's `probe.sh`
   asserts and aborts on, and to area K's ledger value. The corpus and the path
   form are the same ones the earlier passes measured.
2. **Every request answered `application/javascript`** (211/211, plus the control).
   This is the discriminator the repo's traps file insists on: `carelinkhp.*`
   returns 200 + `text/html` for paths that do not exist, so a 200 alone proves
   nothing. No body in this run was HTML.
3. **Matcher-positive.** Tokens known to be present were found in the same corpus
   by the same code: `unfilteredEventMarkers` 7, `deliverySuspended` 1,
   `markers` 3, `AUTO_BASAL` 5. A matcher that returned zero everywhere would have
   been caught here.
4. **Fabricated token.** `ZXQ_FABRICATED_CONTROL_TOKEN` — 0 occurrences. The
   search does not match text that is not there.

Additional sanity: 211/211 sweep bodies hash-match their own ledger rows; across
the 212 ledger rows there are **211 distinct digests**, because the control
(`common.206e355a4a593fbd.js`, seq 1) is itself population member
`lists/derived.txt:48` and was re-fetched in the sweep at seq 49 — the same URL
and digest twice, no other duplicate. All 211 sweep bodies are distinct. 0
zero-byte bodies, sizes 78 B – 828 225 B, sweep total **2 874 939 B** (all 212
responses including the 21 157 B control: **2 896 096 B**).

*One measurement note, recorded rather than smoothed:* `bodies/` holds 211 files
keyed by name (one per sweep body), so the single file for the control name is
the seq-49 overwrite with mtime 13:27:02.111Z, ~102 s after seq 1 — not a clock
excursion. The spacing claim is measured over the 210 sweep-body mtime gaps
`seq=2..212` only (minimum 2.096 s), which the overwrite does not affect.

---

## OBSERVED — token census over the 211 bodies

Absent tokens are reported as an exact zero over the whole population, not as
"not found in a sample".

| token | occurrences | bodies | where |
|---|---|---|---|
| `AUTO_BASAL_DELIVERY` | **2** | **1** | `6746.c6795ff7e9ff468d.js` @ 65511, 65532 |
| `bolusAmount` | **0** | 0 | — |
| `maxAutoBasalRate` | **0** | 0 | — |
| `dataValues` | **0** | 0 | — |
| `iconIdentifier` | **0** | 0 | — |
| `deliverySuspended` | 1 | 1 | `6746…` @ 71062 |
| `unfilteredEventMarkers` | 7 | 1 | `6746…` |
| `markers` | 3 | 2 | `6746…` @ 77986; `8141…` @ 296519, 455856 |
| `ZXQ_FABRICATED_CONTROL_TOKEN` | 0 | 0 | — (control) |

Two of those numbers need reading carefully, and the correction matters more than
the headline:

- `markers` = 3 is **not** three marker readers. One hit is the substring inside
  `unfilteredEventMarkers` at `6746…` @ 77986 (`n.unfilteredEventMarkers=i.markers`).
  The other two are inside ordinary English words in `8141…`, which is a
  word-list chunk (`…readings,markers,reconciliation…` and `…cycled,biomarkers,…`).
  A bare substring of that length is a noisy token; that is why the census also
  ran the qualified form.
- `deliverySuspended` = 1 is a genuine **reader**, and it is worth naming because
  it is the nearest thing in the corpus to what the area asked about:
  `…"LOW_GLUCOSE_SUSPENDED"!=ie.type||(ie.value=ie.deliverySuspended?400:0,…)`
  @ 71062. It reads `deliverySuspended` off a **low-glucose-suspend** marker. It is
  not an auto-basal-delivery path.

### Case and snake-case variants — the zeros, checked against their near-misses

A zero on `bolusAmount` would be worthless if the client spelled it differently,
so every plausible spelling was measured over the same 211 bodies.

| variant | occurrences | files |
|---|---|---|
| `BolusAmount` | 1 | 1 — and it is `n.sLastBolusAmount=y.amount`, a **view-model string field for the last bolus**, not a `bolusAmount` reader |
| `bolus_amount`, `bolus` | 0 / 2 | 2 `bolus` hits are the translation keys `Npump.banner.state.bolus.dual` / `.square` |
| `maxBasal`, `maxBasalRate`, `max_basal`, `basalRate` | 0 / 0 / 0 / 16 | `basalRate` appears only as `x.basalRate` / `this.basalRate` — never a max-auto-basal rate |
| `dataValues`, `DataValues`, `data_values` | 0 | — |
| `iconIdentifier`, `IconIdentifier` | 0 | — |
| `autoBasal`, `AutoBasal`, `auto_basal`, `autoBasalRate`, `BASAL_RATE` | 0 | — |

To make the negative an enumeration rather than an absence, every `*Amount` and
`*basalRate` identifier in all 211 bodies was extracted. The complete set is:
`reservoirAmount`, `pumpResAmount`, `sActiveInsulinAmount`, `sLastBolusAmount`,
`selectedDaysAmount`, `selectedReportsAmount`, `selectedReportTypesAmount`,
`maxSelectedDaysAmount`, `isMaxAmountReached`, `usualAmount`, and bare
`basalRate`. **No identifier in the population is a bolus amount or a maximum
auto-basal rate.**

---

## OBSERVED — what `AUTO_BASAL_DELIVERY` actually is in `6746.c6795ff7e9ff468d.js`

Body: 200, **101 594 B**, sha256 `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9`
(1-based rank 134 in the name-sorted 211; ledger seq 143). Both occurrences are in one module (id
`56358`) and both are the *same* declaration — the reverse-mapped TypeScript enum
the client uses as its marker vocabulary:

```
d.CALIBRATION="CALIBRATION",d.AUTO_BASAL_DELIVERY="AUTO_BASAL_DELIVERY",
d.AUTO_MODE_STATUS="AUTO_MODE_STATUS",d.TIME_CHANGE="TIME_CHANGE", …
```

Members: `CALIBRATION`, `AUTO_BASAL_DELIVERY`, `AUTO_MODE_STATUS`, `TIME_CHANGE`,
`BG_READING`, `BG`, `INSULIN`, `MEAL`, `LOW_GLUCOSE_SUSPENDED`, `EXERCISE`,
`OTHER`.

Member occurrence counts in the same body separate *declared* from *used*:

| member | occurrences in the body | reading |
|---|---|---|
| `CALIBRATION` | 19 | declared twice, then used |
| `LOW_GLUCOSE_SUSPENDED` | 6 | declared twice, then used |
| `TIME_CHANGE` | 6 | declared twice, then used |
| `EXERCISE` | 5 | declared twice, then used |
| `INSULIN` | 5 | declared twice, then used |
| `MEAL` | 5 | declared twice, then used |
| `OTHER` | 5 | declared twice, then used |
| **`AUTO_BASAL_DELIVERY`** | **2** | **declaration only — key plus value, nothing else** |
| **`AUTO_MODE_STATUS`** | **2** | **declaration only** |

Every other member is referenced again later in the body. `AUTO_BASAL_DELIVERY`
is not: the string is defined and then never read.

### The two marker renderers, and the case that is missing

The body contains exactly two `switch` statements over a marker/event `type` —
`@ 80719` (string comparison, BLE connect type) and `@ 81167` (the enum, via
`j.T.*`). Their case lists, in full:

| switch | cases | `default` | `AUTO_BASAL_DELIVERY` case |
|---|---|---|---|
| `@ 80719` | `OTHER`, `MEAL`, `LOW_GLUCOSE_SUSPENDED`, `EXERCISE`, `INSULIN`, `TIME_CHANGE`, `BG_READING`, `CALIBRATION` | yes — `default:W=0` | **no** |
| `@ 81167` | `OTHER`, `MEAL`, `LOW_GLUCOSE_SUSPENDED`, `EXERCISE`, `INSULIN`, `BG`, `CALIBRATION`, `TIME_CHANGE` | no | **no** |

Neither switch has a branch for `AUTO_BASAL_DELIVERY`. **INFERRED** (and its
basis is the two case lists above, not a summary of them): a marker of that type,
if the server ever sent one, would fall to `W=0` in the first renderer and to an
undefined `W` in the second — it would be plotted at the axis floor or not at all,
and it would never be presented as auto-basal-delivery data. The *reason* is
visible in the code; what a device actually emits is not, since this is the client
reading, not an API response.

Also note what the third `AUTO_BASAL` string is, because it is easy to mistake for
this finding: the bare token `AUTO_BASAL` occurs 5 times in this body — 2 of those
are the substrings inside the `AUTO_BASAL_DELIVERY` declaration above, and the
other **3** are at `@ 48063`, `@ 48121`, `@ 48685`, compared against
`autoModeShieldState`
(`"AUTO_BASAL"!==U`, `ve="AUTO_BASAL"===U`). That is the **pump shield state**, a
different field from the `AUTO_BASAL_DELIVERY` marker type, and it carries no
amount and no delivery data. Both are reported; they are not the same thing.

The marker-rendering vocabulary is confined to this one body: `LOW_GLUCOSE_SUSPENDED`
(6) and `unfilteredEventMarkers` (7) occur in `6746…` and nowhere else in the 211.

---

## Ruled in / ruled out

**Ruled out (OBSERVED, whole population):**

- Any lazy chunk reading `bolusAmount`. 0 occurrences, and no spelling variant of
  it exists; the complete `*Amount` identifier list for all 211 bodies contains
  nothing of the kind.
- Any lazy chunk reading `maxAutoBasalRate` or `dataValues`. 0 occurrences each,
  plus 0 for every variant.
- Any lazy chunk rendering `AUTO_BASAL_DELIVERY` data. The only body that names the
  token never reads it, and neither of its marker renderers has a case for it.
- `iconIdentifier` anywhere in the population (0), which is consistent with the
  lazy chunks carrying no device-icon table.

**Ruled in (OBSERVED):**

- The client's marker-type vocabulary **declares** `AUTO_BASAL_DELIVERY` — and
  `AUTO_MODE_STATUS` — while the renderer handles neither. That is the finding
  area CE/DW recorded for this chunk (2 hits, enum literal), re-measured in this
  pass at the same offsets (same single corpus and source; no independent-source claim).
- `deliverySuspended` is read once, for `LOW_GLUCOSE_SUSPENDED` markers only.

**Not in scope, and not implied:** this says nothing about what the network API
returns. It measures what 211 shipped client chunks do with what they receive. A
field absent from every lazy chunk is still a field the server could emit; it would
be discarded by the client.

---

## Limits of this measurement

- **Minified source.** A property built by string concatenation or read through a
  computed key would evade a byte search. No such construction for these names was
  observed, but "no reader" here means "no chunk contains the literal", which is
  the strongest claim a byte census supports.
- **Population provenance.** The 211 names are AU's committed `derived.txt`; `f.u`
  was not re-derived on this date (see Methods). A chunk emitted after 2026-11-11
  would be missed.
- **Single fetch.** One observation of each body. Digests are consistent with the
  pinned control, but bodies can change between sweeps; nothing here is a
  time-series.
- **`markers` is a noisy token** and is reported with its decomposition rather
  than as a count — two of its three hits are inside English words.

---

## Reproduction

Same host, same path form, same controls as
[source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/probe.sh]:
`GET https://carelink.minimed.eu/<emitted-name>` with `curl --compressed`, one
request every ≥2.0 s, control first at `common.206e355a4a593fbd.js` asserting
200 / 21 157 B / `de1f782d…` before any sweep request is sent. Bodies stay in
scratch; the ledger records seq, name, status, bytes, sha256 and duration per
request.

## Successor (proposed)

**EV — does today's live runtime emit any lazy chunk absent from AU's
211-name list, and does any new body read `bolusAmount` or
`AUTO_BASAL_DELIVERY`?** This census used the 211-name list committed on
2026-11-11 and did not re-derive `f.u` from a current runtime fetch. Blocker:
one runtime GET plus an offline diff and token scan. Closes when the emitted
list is re-derived and any delta chunk is censused, or the lists agree.
**Non-duplicate:** EL censused the committed 211 bodies; EV checks whether the
population itself has moved since.
