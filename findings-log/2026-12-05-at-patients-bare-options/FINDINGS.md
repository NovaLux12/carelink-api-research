# Area AT — does bare `/hcp/patients` have a handler a `GET` cannot see?

Claim: [issue #253](https://github.com/NovaLux12/carelink-api-research/issues/253).
Branch `research/at-patients-bare-options`, base `dafceb5`. One host:
`carelinkhp.minimed.eu`. Date 2026-12-05. Raw pass, append-only; nothing here
rewrites an older log.

## Accounting

**3 of a 3 cap.** Every request was an empty-body `OPTIONS` (`curl --request
OPTIONS`, no `-d`, no data flag); **no `GET`, no `POST`, no token, no cookie, no
auth header, no wordlist, no patient id — not even a fabricated one.** The
method set of this pass is `OPTIONS` only; the `GET` verdict it interprets is
inherited from area AQ, not re-sent. Delay **≥2.5 s** enforced as `sleep 2.6`
**inside** the per-host `flock -w 120` (`≥2.6 s` of spacing declared, so call
overhead cannot eat the rule); measured floor **2.728 s** on the ledger's
`t_sent` series and **2.708 s** on the kernel body-mtime series, **0 of 2**
same-host gaps under 2.5 s on either clock, 0 impossible negative durations.
One ledger row per request: `results.jsonl` has **3 lines**, equal to the 3
accounted here. No re-issue, no reserve, no ad-hoc curl.

**Negatives recorded by this pass:** the subject `OPTIONS /hcp/patients`
answered `404`, 0 bytes, no `Content-Type`, no `Allow` — and the certainly-absent
child answered the byte-identical shape; no `Allow` value other than the positive
control's `POST, OPTIONS` was observed; no `200` was seen on the subject; no
`401`/`405`/`403` was seen on the subject; no other host was probed; no `POST`
was sent, so no accept-method claim is made.

## Probe design, derived not guessed

The area's premise comes from
[findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5]:
`GET /hcp/patients` answered `404`, 0 B, no `Content-Type`, the same shape as
the certainly-absent control, and the bare collection was the one name in the
claim's twelve that no shipped bundle named. A `404` on `GET` excludes a `GET`
handler but not a handler reachable by another method: under
`/hcp/configuration/`, `GET` → `405` and `OPTIONS` → `200` on the same literal,
and area AB established the method filter is real on this host family.

The three cells are the claim's itemisation, and both candidate literals have a
prior committed verdict:

1. **CONTROL-1, positive** — `OPTIONS /hcp/patients/getPatient`. Area AQ measured
   `GET` → `405` + `Allow: POST, OPTIONS` on this literal on this host
   ([findings-log/2026-11-11-area-aq-hcp-patients-subtree/results.jsonl:24]);
   area AS measured empty-body `OPTIONS` → `200` with an `Allow` on two other
   `hcp/patients/` leaves on this host
   ([findings-log/2026-11-11-area-as-header-gate/FINDINGS.md]).
   Expected: a preflight `200` is reachable on this subtree, so a `200` on the
   subject would not be a fallback artefact.
2. **CONTROL-2, absent** — `OPTIONS /hcp/patients/zz-at-absent-3141`, a
   certainly-absent child at the same depth as CONTROL-1. Area AS measured
   `OPTIONS` → `404`, 0 B, no `Allow` on its fabricated sibling on this host.
   Expected: this subtree does not answer `200` to everything.
3. **SUBJECT** — `OPTIONS /hcp/patients`, which no pass had ever sent.

Both controls were sent **before** the subject; the subject cell was not bought
on a host where either control had failed. Fabricated name `zz-at-absent-3141`
is the claim's own literal; no wordlist and no new host were used.

## Raw cells, verbatim (command shape and response head)

All three were issued as
`curl -s --compressed --max-time 120 -A carelink-bridge-research/1.0 --request OPTIONS https://carelinkhp.minimed.eu<path>`,
with `-D`/`-o` to a gitignored scratch dir and only the whitelisted headers
committed under `headers/`. `date` in each capture is the server's `date` header.

| seq | role | path | status | bytes | `content-type` | `allow` | sha256 (full) | capture |
|---|---|---|---|---|---|---|---|---|
| 1 | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:1`, `headers/at-c1-getpatient-options.h:1-9` |
| 2 | CONTROL-2 absent | `/hcp/patients/zz-at-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:2`, `headers/at-c2-absent-options.h:1-6` |
| 3 | SUBJECT | `/hcp/patients` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:3`, `headers/at-s1-bare-options.h:1-6` |

`curl_exit` is 0 on all three; `server` is `Apache/2.4.62 (Red Hat Enterprise
Linux) OpenSSL/3.5.5` on all three; every cell carries
`access-control-allow-headers: X-System-ID, Content-Type, authorization` and
`cache-control: no-cache, must-revalidate`. No cell carries
`access-control-allow-origin`, `access-control-allow-methods` or `content-encoding`.

The 13-byte positive-control body was transient by design (`AGENTS.md` §7); its
size and full digest are committed in `results.jsonl:1` and its `Allow` value is
committed in the header capture. Its **content is not claimed** here. The two
`404` bodies are empty and their digests are the empty-string digest, recorded as
`(empty body)` rather than as a hash of `None`.

## Controls as gates

- CONTROL-1 **passed** its pre-registered shape: `200`, `Allow: POST, OPTIONS`,
  13 B — a preflight `200` with an `Allow` is reachable one segment below the
  collection on this host. (OBSERVED, `results.jsonl:1`.)
- CONTROL-2 **passed** its pre-registered shape: `404`, 0 B, no `Content-Type`,
  no `Allow` — this subtree does not answer `200` to a fabricated sibling at the
  question literal's depth. (OBSERVED, `results.jsonl:2`.)
- The subject is **identical to the absent control on the load-bearing fields**:
  same status, body size, empty digest, `content-type`, `allow`, `acam` and
  `acao` (OBSERVED, `results.jsonl:2-3`; re-derived by `verify.py`, 0 requests).
  The `404` therefore discriminates exactly as the control says it does.

## Spacing, re-derived from the ledger (0 requests)

`verify.py` reads only `results.jsonl` and the committed header captures.

- `t_sent` series: 2 gaps, floor **2.728 s**, 0 under 2.5 s, 0 under 2.0 s.
- Kernel body-mtime series: 3 distinct ascending mtimes, 2 gaps, floor **2.708 s**,
  0 under 2.5 s, 0 under 2.0 s — **the oracle is live**, not a checkout-time artefact.
- Per-gap `|t_sent_gap − mtime_gap|` is `0.037 s` and `0.020 s` (max **0.037 s**).
  The clocks are compared where they differ, not at their endpoints
  ([docs/09-methodology-and-oracles.md](../../docs/09-methodology-and-oracles.md) §4).
- Request durations (`t_done − t_sent`) are `0.123`, `0.087`, `0.066 s`: no
  impossible negative duration, so this ledger is **not** in the corrupt-`t0`
  class that pass records.

## Verdict — NEGATIVE

The bare collection has **no handler that an unauthenticated `OPTIONS` can see**
on `carelinkhp.minimed.eu`. `OPTIONS /hcp/patients` answered the same `404`, 0 B,
no `Content-Type`, no `Allow` as the certainly-absent child, while the sibling
`getPatient` answered `200` with `Allow: POST, OPTIONS` in the same run, between
the same two locks. So the method axis adds nothing the `GET` did not already
say: area AQ's `GET 404` **was** the whole answer, and `docs/09`'s "`GET 404` ⇒
absent" reading does **not** need a scope note for a path that is also a prefix.
A handler mounted on the collection would have had to answer `200` with an
`Allow` (or `405`/`403`), and none did. **A negative counts and closes the area.**

## Evidence table

| Claim | Class | Source (`file:line`) |
|---|---|---|
| `OPTIONS /hcp/patients` → `404`, 0 B, no `Content-Type`, no `Allow` | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/results.jsonl:3`; `headers/at-s1-bare-options.h:1` |
| Positive sibling `OPTIONS /hcp/patients/getPatient` → `200`, `Allow: POST, OPTIONS`, 13 B | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/results.jsonl:1`; `headers/at-c1-getpatient-options.h:1-3` |
| Absent child `OPTIONS /hcp/patients/zz-at-absent-3141` → `404`, 0 B, no `Allow` | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/results.jsonl:2`; `headers/at-c2-absent-options.h:1` |
| Subject is indistinguishable from the absent control on all load-bearing fields | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/verify.py` (assertion over `results.jsonl:2-3`), 0 requests |
| `GET /hcp/patients` → `404`, 0 B, no `Content-Type` (inherited, not re-sent) | OBSERVED | `findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md` §5 |
| Prior `GET /hcp/patients/getPatient` → `405` + `Allow: POST, OPTIONS` (inherited) | OBSERVED | `findings-log/2026-11-11-area-aq-hcp-patients-subtree/results.jsonl:24` |
| Spacing floor 2.728 s (`t_sent`) / 2.708 s (body mtime), 0 of 2 under 2.5 s | OBSERVED | `findings-log/2026-12-05-at-patients-bare-options/verify.py`; raw stamps at `results.jsonl:1-3` |
| "No handler mounted on the collection" (the *meaning* of a `404` on both methods) | INFERRED | reasoning: the two controls establish that `200`+`Allow` is reachable and that `404` is emitted for an absent child in the same subtree, same host and run; assumption below |
| The result would reproduce on the other three clinic hosts | INFERRED — **not claimed** | one host only; this pass does not speak to them |

**Assumptions (INFERRED).** That an empty-body `OPTIONS` reaches the same handler
layer a `GET` does at the collection: established for `/hcp/configuration/` (area
AB) and for two `hcp/patients/` leaves (area AS), and **not** established for the
bare collection before this pass — the subject cell is what tests it, and a
`404` there is read against the absent control rather than against an assumed
layer. That the edge's `404` at the collection is the same absence path as at the
child: the two are byte-identical on the fields recorded, which is OBSERVED; that
they are produced by one code path is INFERRED and no response field separates
the possibilities. That the deployment did not move between the three requests:
the controls bracket the subject in one run, two locks apart, and the server
`date` header advances 01→04→07 GMT as the ledger says.

**One source.** One lane, one ledger, one author; no strength word is used for
any cross-cell agreement above (`AGENTS.md` §2.1). Where this log agrees with
areas AQ/AS it is agreement between passes of this repository, not independent
corroboration.

## Scope and non-claims

One host, one run, three cells. Nothing here establishes: the other three clinic
hosts; the `{patientId}` subtree; what method the sibling routes *accept* (no
`POST` was sent and `Allow` is not read as a method register here); any mechanism
behind the `404` (area AW's open question is untouched); or whether an
authenticated caller sees a different collection handler (no token was sent).

**Not a disclosure.** Every cell is an unauthenticated `OPTIONS` with an empty
body to a public host, and every byte quoted here is served to any anonymous
caller. No credential, session value, patient identifier, internal hostname or
machine path appears in this pass or its artefacts; the only header ever sent
was none, and the only header captured is the server's public response set.

## Refill

Area AT is moved into the dated `## Closed areas` table of
`docs/11-suggested-research-areas.md` in the PR that carries this log, with
verdict, this evidence path and issue #253. Successor **AZ** is minted there from
the result: whether the bare-collection `404` and its two controls reproduce on
the other three clinic hosts (bounded: 3 hosts × 3 cells, `OPTIONS` only,
controls first per host). Counts are re-derived with `python3
scripts/research-checks.py` and the `about:` line in
`.github/ISSUE_TEMPLATE/config.yml` is updated in that same PR.
