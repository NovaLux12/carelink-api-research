# Area BS — does `Allow: POST, OPTIONS` on AQ's other POST-only `hcp/patients/` literals reproduce on the three clinic hosts?

Claim: [issue #278](https://github.com/NovaLux12/carelink-api-research/issues/278).
Branch `research/bs-allow-portability`, base `02cfbc7`. Date 2026-12-06.
Intended hosts: `carelink.medtronic.com`, `carelink.medtronic.eu`,
`carelink-support.medtronic.com`. `carelinkhp.minimed.eu` is **not** re-probed —
areas AT/AQ own it. Raw pass, append-only; nothing here rewrites an older log.

## Accounting

**12 of a 12 cap.** Every request was an empty-body `OPTIONS` (`curl --request
OPTIONS`, no `-d`, no data flag); **no `GET`, no `POST`, no token, no cookie, no
auth header, no `X-System-ID`, no wordlist, no patient id.** The method set of
this pass is `OPTIONS` only. The `GET` verdicts it interprets are inherited from
area AQ, not re-sent; AT's and AZ's controls are inherited, not re-sent. Delay
**≥2.5 s** same-host, enforced as `sleep 2.7` **inside** each per-host
`flock -w 120`, using the pool-wide host locks so this pass serialises with
other lanes on the same host. One ledger row per request: `results.jsonl` has
**12 lines**, equal to the 12 accounted here; every row carries `t_queued`,
`t_sent` and `t_done`. No re-issue, no reserve, no ad-hoc curl, no extra host.
Controls precede the subject cells **on every host that was reached**
(seq 1→2→3–6, 7→8→9–12).

**Negatives recorded by this pass:** the fabricated absent child answered
`404`, 0 B, no `Content-Type`, no `Allow` on both hosts reached (seq 2 and 8),
while every named literal on those hosts answered `200` + `Allow: POST,
OPTIONS`, 13 B, one digest. No `405`, `401` or `403` was seen on any subject;
no `Allow` value was seen on any absent child; no `POST` was sent, so no
accepted-method claim is made. **The third clinic host was not reached at all**
— see the design defect below.

## Probe design, derived not guessed

The four subject literals are taken verbatim from area AQ's committed
`results.jsonl`, where each answered `GET` → **`405` + `Allow: POST, OPTIONS`**
on `carelinkhp.minimed.eu`: `addPatient` (seq 14), `linkPatient` (seq 26),
`updatePatient` (seq 34), `unlinkPatient` (seq 33). All four are named by that
host's own bundle, so this is a bounded list with its derivation on disk, not a
wordlist. The controls are the claim's own: `getPatient` (AZ measured
`OPTIONS` → `200` + `Allow: POST, OPTIONS`, 13 B, one digest on all three
hosts) and the fabricated `zz-bs-absent-3141` at the same depth. AZ established
that `Allow` value on `getPatient` across the family; BA measured a **different**
`Allow` (`HEAD, GET, OPTIONS`) on two GET-capable leaves across the same hosts,
so the value is route-dependent on this subtree and cannot be assumed portable
to POST-only leaves ([source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/results.jsonl]
lines 1–40; [source: findings-log/2026-12-06-az-options-family/FINDINGS.md]
§"Raw cells"; [source: findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md] §5).

### Design defect, disclosed rather than smoothed over

The claim itemised the matrix as `3 × (2 + 4) = 12`. That arithmetic is wrong:
`3 × (2 + 4) = 18`. The repository's own area text in `docs/11` prices the same
pass as **12 empty-body `OPTIONS`** — `getPatient`, the AZ absent child and
**two** named AQ literals (`addPatient`, `linkPatient`) per host, controls
first — which is `3 × (2 + 2) = 12`. This pass followed the claim's *literal*
itemisation (four subject literals per host, six cells per host) rather than
its *cap*, so the 12-request cap was consumed after two hosts and
`carelink-support.medtronic.com` was never sent a request. **No cap revision,
no extra requests and no re-issue were made to cover it.** The pass is closed
by limit: positive on the two hosts reached, with the third host carried as
successor **BW**. This is a pass-design defect, not a vendor result.

## Raw cells, verbatim (command shape and response head)

All twelve were issued as
`curl -s --compressed --max-time 120 -A carelink-bridge-research/1.0 --request OPTIONS https://<host><path>`,
with `-D`/`-o` to a gitignored scratch dir and only the whitelisted headers
committed under `headers/`. `date` in each capture is the server's `date`
header. Full digests and mtimes are in `results.jsonl`; the 13-byte positive
body is transient and its content is not claimed.

| seq | host | role | path | status | bytes | `content-type` | `allow` | sha256 (full) | capture |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `.com` | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:1`, `headers/bs-com-c1-getpatient-options.h` |
| 2 | `.com` | CONTROL-2 absent | `/hcp/patients/zz-bs-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:2`, `headers/bs-com-c2-absent-options.h` |
| 3 | `.com` | SUBJECT-1 | `/hcp/patients/addPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:3`, `headers/bs-com-s1-addpatient-options.h` |
| 4 | `.com` | SUBJECT-2 | `/hcp/patients/linkPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:4`, `headers/bs-com-s2-linkpatient-options.h` |
| 5 | `.com` | SUBJECT-3 | `/hcp/patients/updatePatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:5`, `headers/bs-com-s3-updatepatient-options.h` |
| 6 | `.com` | SUBJECT-4 | `/hcp/patients/unlinkPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:6`, `headers/bs-com-s4-unlinkpatient-options.h` |
| 7 | `.eu` | CONTROL-1 positive | `/hcp/patients/getPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:7`, `headers/bs-eu-c1-getpatient-options.h` |
| 8 | `.eu` | CONTROL-2 absent | `/hcp/patients/zz-bs-absent-3141` | **404** | 0 | *(none)* | *(none)* | *(empty body)* | `results.jsonl:8`, `headers/bs-eu-c2-absent-options.h` |
| 9 | `.eu` | SUBJECT-1 | `/hcp/patients/addPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:9`, `headers/bs-eu-s1-addpatient-options.h` |
| 10 | `.eu` | SUBJECT-2 | `/hcp/patients/linkPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:10`, `headers/bs-eu-s2-linkpatient-options.h` |
| 11 | `.eu` | SUBJECT-3 | `/hcp/patients/updatePatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:11`, `headers/bs-eu-s3-updatepatient-options.h` |
| 12 | `.eu` | SUBJECT-4 | `/hcp/patients/unlinkPatient` | **200** | 13 | `text/plain;charset=UTF-8` | `POST, OPTIONS` | `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12` | `results.jsonl:12`, `headers/bs-eu-s4-unlinkpatient-options.h` |

Every named literal answered with the **same 13-byte body and the same digest
as the positive control** on both hosts reached; the absent child was a real
`404` with no `Content-Type` on both, so the two controls gate the reading.

## Spacing — two clocks, reported separately

| Host | Rows | Same-host gaps | `t_sent` floor | kernel body-mtime floor | gaps under 2.5 s (`t_sent` / mtime) | distinct ascending mtimes |
|---|---|---|---|---|---|---|
| `carelink.medtronic.com` | 6 | 5 | **2.930 s** | **2.892 s** | 0 / 0 | 6 of 6 |
| `carelink.medtronic.eu` | 6 | 5 | **2.062 s** | **2.814 s** | 1 / 0 | 6 of 6 |

The one sub-declared `t_sent` gap is seq 10→11, and seq 11 is exactly the row
whose harness duration is impossible (`t_done` − `t_sent` = **−0.681 s**). That
is the known corrupt-`t0` class already recorded in `docs/09` §4: **no cause is
asserted**, and it is not smoothed away. The kernel clock, which `docs/09`
prescribes as the authority when the `date` series convicts itself, reads
**2.814 s** on that same pair and shows **0 of 10** same-host gaps under 2.5 s
across both hosts. So the `≥2.5 s` rule is established on the trusted clock,
with the `≥2 s` floor clearing everywhere. Per-gap disagreement between the two
clocks is max **0.645 s**, located on seq 5, whose body write lagged its
`t_done` by 0.645 s; every other row agrees within 0.35 s. Zero requests were
spent re-deriving these numbers — they come from the ledger's `t_*` and
`body_mtime_ns` fields.

## Verdict

**Positive on the two hosts reached; closed by limit, not family-wide.**
OBSERVED: on `carelink.medtronic.com` and `carelink.medtronic.eu`, all four AQ
POST-only literals answered empty-body `OPTIONS` **200 + `Allow: POST, OPTIONS`,
13 B**, the same digest as AZ's `getPatient` positive control, while the
fabricated child answered a real `404`. AZ already measured `getPatient` at the
same value on `carelink-support.medtronic.com`, but **no subject literal was
sent to that host** — the 12-request cap was exhausted in two hosts by the
claim's mis-itemisation. So the value is **portable for the sampled literals on
the two hosts measured**, and nothing here establishes the third. The area's
own close condition ("both named literals on all three hosts") is **not met**;
successor **BW** carries the remainder.

**Evidence classes.** The twelve live cells are **OBSERVED** (response heads
above and in `headers/`). AQ's `GET` `405 + Allow` cells and AZ's `getPatient`
result are **SOURCE-OBSERVED** — inherited from this repository's own committed
ledger, not re-sent. The expectation that an empty-body `OPTIONS` reaches the
same handler layer as a `GET` on these literals is **INFERRED** for
`addPatient`/`linkPatient`/`updatePatient`/`unlinkPatient` on these hosts: it is
established for `getPatient` here and for two GET-capable leaves by BA, **not**
for these four literals on these two hosts. **One source** — one lane, one
ledger, one author; no strength word is used for cross-host agreement
(`AGENTS.md` §2.1).

**Not established:** the third clinic host; `carelinkhp` (a re-probe);
`carelink-support.medtronic.eu`; `clcloud.*`; the `{patientId}` subtree; any
accepted method — no `POST` was sent and `Allow` is **not** read as a method
register; any mechanism behind the `Allow` value (area AW untouched); temporal
stability; or an authenticated caller's view (no token). **Not a disclosure** —
every cell is an unauthenticated empty-body `OPTIONS` on a public host, and
every quoted byte is a public 13-byte preflight envelope.

**No pin added.** Twelve cells per PR gate and per weekly sweep would buy a
guard for a value already pinned on `getPatient` by the sibling lane's
assertions; declining keeps the gate cheap, per `docs/09` §4.

## Successor area BW — does `Allow: POST, OPTIONS` reproduce on the third clinic host?

**What is known, labelled and cited.** On `carelink.medtronic.com` and
`carelink.medtronic.eu`, four AQ POST-only literals answer empty-body `OPTIONS`
**200 + `Allow: POST, OPTIONS`**, 13 B, one digest, with a real `404` absent-child
control and AZ's `getPatient` positive control passing first on each
(OBSERVED, this log §"Raw cells"). AZ measured that same `getPatient` cell on
`carelink-support.medtronic.com` (SOURCE-OBSERVED,
[source: findings-log/2026-12-06-az-options-family/FINDINGS.md] §"Raw cells"),
but no subject literal was sent there.

**What is missing, and why it matters.** Whether the preflight value is truly
family-wide across all three deployments, or the support deployment serves a
different `Allow` set for these POST-only leaves. BA's `HEAD, GET, OPTIONS` on
two GET-capable leaves shows a route-dependent value exists on this subtree, so
"family-wide" cannot be inferred from two of three hosts.

**Blocker:** a request budget, not a token. **4 empty-body `OPTIONS`** on
`carelink-support.medtronic.com`: `getPatient` positive control, the fabricated
`zz-bw-absent-3141` absent child, then `addPatient` and `linkPatient` (the two
literals the `docs/11` area text names). Controls first, `sleep 2.5` inside the
per-host `flock`, no `GET`/`POST`/token/patient id. The prior pass's 12-request
cap was spent in two hosts; this successor needs its own cap.

**Closes when:** both literals answer `200` + `Allow: POST, OPTIONS` on that
host with both controls passing, which makes the value family-wide for the
sampled literals — **or** the host differs on status, bytes, digest or `Allow`,
which is a per-deployment split stated per cell. **A negative counts.**

**Assumptions (INFERRED):** that an empty-body `OPTIONS` reaches the same
handler layer for `addPatient` and `linkPatient` on the support host —
established for `getPatient` there by AZ, and for the two literals on the other
two hosts by this pass, **not** on support. No reading of AZ's `getPatient`
cell is taken as evidence about a different literal.

**Non-duplicate:** AZ closes only `getPatient` and the bare collection; BA sent
no `OPTIONS` to a POST-only literal; AT owns `carelinkhp`; AW is the mechanism
question. Neither `docs/10` §1 nor the Closed table names this third-host cell.

## Correction (2026-12-06) — the pair named in the spacing prose

A fresh-context `carelink-verifier` CONFIRMED the 12 cells, the two-host limit and
the successor, but found that the explanatory sentence above names the wrong
gap. The original stays visible; the corrected values are re-derived from
`results.jsonl`:

- `t_sent` gap **10→11 = 3.614 s** (the largest `.eu` gap, **not** sub-declared).
- `t_sent` gap **11→12 = 2.062 s** — the **one** sub-2.5 s gap.
- kernel mtime gaps on those pairs: **10→11 = 2.842 s**, **11→12 = 2.828 s**.
  The figure **2.814 s** quoted in the original sentence is the `.eu` **floor**
  at seq 8→9, not the value on the pair it names.

The spacing table (:95-96) was already correct, as was the conclusion: the
kernel clock shows 0 of 10 same-host gaps under 2.5 s and the ≥2 s rule is
established on that clock. The corrupt row remains seq 11 with an impossible
`−0.681 s` duration and no asserted cause. No status, digest, byte count, cap
figure or verdict changed; no request was sent.

