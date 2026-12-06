# Area AZ — does the bare `/hcp/patients` `OPTIONS` `404` reproduce on the other three clinic hosts?

Claim: [issue #270](https://github.com/NovaLux12/carelink-api-research/issues/270).
Branch `research/az-options-family`, base `47b0554`. Date 2026-12-06. Three
hosts: `carelink.medtronic.com`, `carelink.medtronic.eu`,
`carelink-support.medtronic.com`. `carelinkhp.minimed.eu` is **not** re-probed —
area AT owns that cell. Raw pass, append-only; nothing here rewrites an older
log.

## Accounting

**9 of a 9 cap.** Every request was an empty-body `OPTIONS` (`curl --request
OPTIONS`, no `-d`, no data flag); **no `GET`, no `POST`, no token, no cookie, no
auth header, no `X-System-ID`, no wordlist, no patient id — not even a
fabricated one.** The method set of this pass is `OPTIONS` only. The `GET`
verdict it interprets is inherited from area AQ, not re-sent; AT's `carelinkhp`
cells are inherited, not re-sent. Delay **≥2.5 s** same-host enforced as
`sleep 2.7` **inside** each per-host `flock -w 120`, using the pool-wide host
locks so this pass serialises with other lanes on the same host. One ledger row
per request: `results.jsonl` has **9 lines**, equal to the 9 accounted here;
every row carries `t_queued`, `t_sent` and `t_done`. No re-issue, no reserve, no
ad-hoc curl, no extra host. Controls precede the subject **on every host**
(seq 1→2→3, 4→5→6, 7→8→9).

**Negatives recorded by this pass:** the subject `OPTIONS /hcp/patients`
answered `404`, 0 B, no `Content-Type`, no `Allow` on all three hosts —
byte-identical on every load-bearing field to that host's certainly-absent
child. No `200`, `405`, `401` or `403` was seen on any subject; no `Allow`
value was seen on any subject or absent child; no `POST` was sent, so no
accepted-method claim is made.

## Probe design, derived not guessed

The three hosts and the three cells per host are the claim's own itemisation,
which inherits AT's controls. The collection literal is the one name in area
AQ's twelve that no shipped bundle names; AT proved on one host that an
empty-body `OPTIONS` there returns the same `404` as an absent child while its
sibling `getPatient` returns a preflight `200` with an `Allow`
([source: findings-log/2026-12-05-at-patients-bare-options/FINDINGS.md]
§"Probe design, derived not guessed", §"Raw cells"). Area AB established the
`Allow` signal on `/hcp/configuration/` across this host family, and area BA
measured two `hcp/patients/` leaves across these same three hosts — neither
sent `OPTIONS` to the bare collection or to `getPatient`.

1. **CONTROL-1, positive** — `OPTIONS /hcp/patients/getPatient`, AT's positive
   sibling. Expected: a preflight `200` with an `Allow` is reachable one
   segment below the collection on each deployment, so a `200` on the subject
   would not be a fallback artefact.
2. **CONTROL-2, absent** — `OPTIONS /hcp/patients/zz-az3-absent-3141`, the
   claim's fabricated child at CONTROL-1's depth. Expected: the subtree does
   not answer `200` to a certainly-absent sibling, so the subject's answer is
   route-discriminating.
3. **SUBJECT** — `OPTIONS /hcp/patients`, never sent on these three hosts.
   `404`/no `Allow` on all three classifies AT's negative as family-wide;
   any `200`+`Allow` (or `405`/`403`) classifies it as a per-deployment split.

No host was added to the claim's three; `zz-az3-absent-3141` is the claim's own
literal, not a wordlist entry.

## Raw cells, verbatim (command shape and response head)

All nine were issued as
`curl -s --compressed --max-time 120 -A carelink-bridge-research/1.0 --request OPTIONS https://<host><path>`,
with `-D`/`-o` to a gitignored scratch dir and only the whitelisted headers
committed under `headers/`. `date` in each capture is the server's `date`
header. Full digests are in `results.jsonl`; the 13-byte positive body is
transient and its content is not claimed.

| seq | host | role | path | status | bytes | `content-type` | `allow` | sha256 (full) | capture |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `.com` | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:1`, `headers/az3-com-c1-getpatient-options.h:1-9` |
| 2 | `.com` | CONTROL-2 absent | `/hcp/patients/zz-az3-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:2`, `headers/az3-com-c2-absent-options.h:1-6` |
| 3 | `.com` | SUBJECT | `/hcp/patients` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:3`, `headers/az3-com-s1-bare-options.h:1-6` |
| 4 | `.eu` | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:4`, `headers/az3-eu-c1-getpatient-options.h:1-9` |
| 5 | `.eu` | CONTROL-2 absent | `/hcp/patients/zz-az3-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:5`, `headers/az3-eu-c2-absent-options.h:1-6` |
| 6 | `.eu` | SUBJECT | `/hcp/patients` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:6`, `headers/az3-eu-s1-bare-options.h:1-6` |
| 7 | support | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:7`, `headers/az3-support-c1-getpatient-options.h:1-9` |
| 8 | support | CONTROL-2 absent | `/hcp/patients/zz-az3-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:8`, `headers/az3-support-c2-absent-options.h:1-6` |
| 9 | support | SUBJECT | `/hcp/patients` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:9`, `headers/az3-support-s1-bare-options.h:1-6` |

Here `.com` = `carelink.medtronic.com`, `.eu` = `carelink.medtronic.eu`, support
= `carelink-support.medtronic.com`. `curl_exit` is 0 on all nine; `server` is
`Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5` on all nine; every
cell carries `cache-control: no-cache, must-revalidate`. No cell carries
`access-control-allow-origin`, `access-control-allow-methods` or
`content-encoding`, so `Allow` — not `ACAM` — is the method signal here, as in
areas AB and BA. `access-control-allow-headers` reads
`X-System-ID, Content-Type, authorization` on the six `.com`/`.eu` cells and
`X-System-ID` on the three support cells; that split is already recorded by
areas BA and BB and is **not** claimed as new here
([source: findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl]).

The three positive-control bodies have one digest, the same digest AT recorded
on `carelinkhp` — one repository, one measurement producer, so this agreement
is **not** independent corroboration and no strength word is used for it
(`AGENTS.md` §2.1).

## Controls as gates

- On each host CONTROL-1 **passed** its pre-registered shape: `200`,
  `Allow: POST, OPTIONS`, 13 B, one digest — a preflight `200` with an `Allow`
  is reachable one segment below the collection on that deployment. (OBSERVED,
  `results.jsonl:1,4,7`.)
- On each host CONTROL-2 **passed** its pre-registered shape: `404`, 0 B, no
  `Content-Type`, no `Allow` — that deployment does not answer `200` to a
  fabricated sibling at the subject's depth. (OBSERVED, `results.jsonl:2,5,8`.)
- Each subject is **identical to its host's absent control** on the
  load-bearing fields: status, body size, empty digest, `content-type`,
  `allow`, `acam`, `acao`. (OBSERVED, `results.jsonl:2-3,5-6,8-9`; re-derived by
  `verify.py`, 0 requests.) The `404` discriminates exactly as that host's
  control says it does.

## Spacing, re-derived from the ledger (0 requests)

`verify.py` reads only `results.jsonl` and the committed header captures.
Counts are same-host consecutive pairs in request order; cross-host pairs are
not part of the floor ([docs/09](../docs/09-methodology-and-oracles.md) §4).

- `t_sent` series: 6 gaps over 3 hosts, floor **2.092 s**, **1 under 2.5 s**,
  0 under 2.0 s. The sub-declared gap is seq 5→6 on `.eu`, and seq 5 is the row
  with an impossible `t_done − t_sent` of **−0.649 s** — the known corrupt-`t0`
  class. Under the page's rule, that nominal gap is an artefact of the corrupt
  row and is **not** counted as underspacing; no cause is asserted.
- Kernel body-mtime series: 3 distinct ascending mtimes on each host, 6 gaps,
  floor **2.799 s**, **0 of 6 under 2.5 s**, 0 under 2.0 s — the oracle is
  live, not a checkout-time artefact.
- The mtime series is validated against `t_done`, not `t_sent`:
  `t_done − body_mtime` is positive on all 9 rows, range **0.005 … 0.871 s**.
- Per-gap `|t_sent_gap − mtime_gap|` max **0.755 s**, over all 6 pairs — the
  clocks are compared where they differ, not at their endpoints.
- `sleep 2.7` was inside each per-host `flock -w 120`; the declared spacing is
  therefore **≥2.7 s**, and the kernel clock shows no breach of the ≥2.5 s
  rule on either clock that can be trusted.

## Verdict — NEGATIVE, family-wide

AT's negative is **not a `carelinkhp` property**. On all three untested clinic
hosts the bare collection answered `404`, 0 B, no `Content-Type`, no `Allow`,
byte-identical on the load-bearing fields to that host's certainly-absent
child, while the same host's `getPatient` sibling answered `200` with
`Allow: POST, OPTIONS` in the same run, between the same two locks. No
deployment split occurred, so no per-host exception is owed and
`docs/09`'s "`GET 404` ⇒ absent" reading needs **no** scope note for a path
that is also a prefix on these hosts. **A negative counts and closes the
area.**

## Evidence table

| Claim | Class | Source (`file:line`) |
|---|---|---|
| `OPTIONS /hcp/patients` → `404`, 0 B, no `Content-Type`, no `Allow` on `.com` | OBSERVED | `findings-log/2026-12-06-az-options-family/results.jsonl:3`; `headers/az3-com-s1-bare-options.h:1` |
| Same on `.eu` | OBSERVED | `findings-log/2026-12-06-az-options-family/results.jsonl:6`; `headers/az3-eu-s1-bare-options.h:1` |
| Same on `carelink-support.medtronic.com` | OBSERVED | `findings-log/2026-12-06-az-options-family/results.jsonl:9`; `headers/az3-support-s1-bare-options.h:1` |
| Positive sibling `OPTIONS /hcp/patients/getPatient` → `200`, `Allow: POST, OPTIONS`, 13 B, one digest on all three hosts | OBSERVED | `findings-log/2026-12-06-az-options-family/results.jsonl:1,4,7`; `headers/az3-*-c1-getpatient-options.h:1-3` |
| Absent child `OPTIONS /hcp/patients/zz-az3-absent-3141` → `404`, 0 B, no `Allow` on all three hosts | OBSERVED | `findings-log/2026-12-06-az-options-family/results.jsonl:2,5,8`; `headers/az3-*-c2-absent-options.h:1` |
| Each subject indistinguishable from its host's absent control on load-bearing fields | OBSERVED | `findings-log/2026-12-06-az-options-family/verify.py` (assertion over `results.jsonl:2-3,5-6,8-9`), 0 requests |
| Spacing: `t_sent` floor 2.092 s (1 sub-declared gap on a corrupt row), kernel mtime floor 2.799 s (0 of 6 under 2.5 s), per-gap max disagreement 0.755 s | OBSERVED | `findings-log/2026-12-06-az-options-family/verify.py`; raw stamps at `results.jsonl:1-9` |
| `GET /hcp/patients` → `404`, 0 B, no `Content-Type` (inherited, not re-sent) | OBSERVED | `findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md` §5 |
| AT's `carelinkhp` subject `404`, positive sibling digest `16f1efa4…` (inherited, not re-sent) | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/FINDINGS.md` §"Raw cells" |
| "No handler mounted on the collection on any of the three hosts" (the *meaning* of a `404` on both methods) | INFERRED | reasoning: on each host the two controls establish that `200`+`Allow` is reachable and that `404` is emitted for an absent child in the same subtree, same host and run; assumption below |
| The result would hold on `carelink-support.medtronic.eu`, `clcloud.*`, the `{patientId}` subtree, or an authenticated caller | INFERRED — **not claimed** | none of those was sent a request |

**Assumptions (INFERRED).** That an empty-body `OPTIONS` reaches the same
handler layer a `GET` does at the collection on each host: established here by
the positive sibling and absent child on each host, and by AT on `carelinkhp`;
not established for any other literal on these three hosts. That the edge's
`404` at the collection is the same absence path as at the child: the two are
byte-identical on the fields recorded, which is OBSERVED; that they are emitted
by one code path is INFERRED and no response field separates the possibilities.
That the deployment did not move between the three cells on a host: the
controls bracket the subject in one run, and each host's server `date` header
reads 00:19:24/27/30, 00:19:33/36/38 and 00:19:42/45/48 GMT respectively.

**One source.** One lane, one ledger, one measurement producer. No strength
word is used for the cross-host or cross-pass agreement above: these are
passes of this repository reading the same public surface
(`AGENTS.md` §2.1).

## Scope and non-claims

Three hosts, one run, nine cells. Nothing here establishes: a `carelinkhp`
re-probe (AT's cells stand as recorded); `carelink-support.medtronic.eu` or
`clcloud.*`; the `{patientId}` subtree; what method any route *accepts* (no
`POST` was sent and `Allow` is not read as a method register); any mechanism
behind the `404` (area AW is untouched); temporal stability; or an
authenticated caller's view (no token was sent). The `access-control-allow-headers`
difference on support is reported above because it is in the committed
captures, not as a new finding — areas BA and BB already recorded it.

**Not a disclosure.** Every cell is an unauthenticated `OPTIONS` with an empty
body to a public host, and every byte quoted here is served to any anonymous
caller. No credential, session value, patient identifier, internal hostname or
machine path appears in this pass or its artefacts; no header was sent and the
only headers committed are the server's public response set, whitelisted before
write.

## Refill

Area AZ is moved into the dated `## Closed areas` table of
`docs/11-suggested-research-areas.md` in the PR carrying this log, with the
verdict, this evidence path and issue #270, and the `### AZ.` open heading is
replaced by successor **BS**. BS is minted from this pass's new fact: the
`getPatient` preflight (`200`, 13 B, `Allow: POST, OPTIONS`, one digest) is now
measured on all three hosts, but AQ's other 16 POST-only `hcp/patients/`
literals were measured on one host only, so the next bounded question is
whether their `Allow` value is family-wide. Counts stay at **12 open** because
one open heading is swapped for one successor; the shared count sentences and
`.github/ISSUE_TEMPLATE/config.yml` are left to the orchestrator.
