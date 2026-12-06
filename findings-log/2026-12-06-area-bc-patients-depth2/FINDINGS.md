# Area BC — `hcp/patients/` answers an absent child at depth 2 with the plain `/hcp/` `404` on both remaining hosts; the `configuration` mechanism stays unseparated

**Claim:** [NovaLux12/carelink-api-research#271](https://github.com/NovaLux12/carelink-api-research/issues/271) ·
**Date:** 2026-12-06 · **Area:** BC · **Branch:** `research/bc-depth2-control`
**Hosts:** `carelink.medtronic.eu`, `carelink-support.medtronic.com` — and no others
**Cap:** **4 of a 4 cap**, itemised before the first request, **0 recorded revisions**

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor
document served without a login · **INFERRED** = reasoned, not seen.

---

## The answer in one paragraph

**(b), positive:** four header-less `GET`s — the fabricated child `hcp/patients/zz-bc3-absent-3141`
at depth 1 and the same name with `/zz` at depth 2, on each of the two hosts — all answered
**`404`, 0 bytes, no `Content-Type` header**, `curl_exit` 0 on every row (OBSERVED, 4 of 4).
The `404` is a true absence on this namespace: the same two hosts produced the bare `/hcp/`
`404` and the `/hcp/configuration/` `405 + Allow: POST, OPTIONS` in area AR's in-run controls,
which are adopted here rather than re-sent under this four-cell cap [source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §3].
So area AQ's depth-1 result extends to depth 2 on these hosts: `patients` is an ordinary routed
namespace at both depths, and AR's shape now covers a fourth subtree on the two hosts this lane
owns (OBSERVED for the four cells; **INFERRED** that this is a namespace property rather than a
property of the particular fabricated name — this pass sent one name at two depths on two hosts).

**(a), negative by honest limit:** nothing in an unauthenticated `GET` and nothing in the shipped
client bundles separates *a handler mounted on `/hcp/configuration/` whose method filter answers
before route resolution* from *a rewrite rule that special-cases that one prefix*. Area AN reached
the same limit for the `/hcp/` boundary from six path-shape cells and said so rather than naming a
mechanism [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §6]; area AR
reached it again for `configuration` specifically [source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §5].
No deployment artefact was found that names the selector, and none was probed for: the Apache
`Location`/`RewriteRule`/`ErrorDocument` block is not served publicly and is not in the bundles,
so a request for it would be wordlist fuzzing. **The mechanism is not determinable from outside;
no mechanism is claimed. A negative counts on this half.**

---

## 1. Request accounting — 4 of a 4 cap, no revision

| | n |
|---|---:|
| **Cap, declared before the first request** | **4** |
| Requests sent | **4** |
| `curl_exit` ≠ 0 | **0** |
| Rows in `results.jsonl` | **4** |
| Hosts contacted | **2** — the two this lane owns, no others |
| Cap revisions | **0** |

`probe.sh` holds a single `CAP=4` assignment and its `cap_guard` exits 2 unless the sent count
equals it. The itemisation was written into that file before request 1:

```
depth 1 on carelink.medtronic.eu              = 1
depth 2 on carelink.medtronic.eu              = 1
depth 1 on carelink-support.medtronic.com     = 1
depth 2 on carelink-support.medtronic.com     = 1
                                               ---
                                                 4  == CAP
```

**Method:** `GET` only. No `POST`, no `OPTIONS`, no token, no cookie, no auth, no patient id,
no wordlist, no `X-System-ID` header on any cell — every cell is a plain anonymous request.
`--compressed` on every request, `--max-time 60`. Sleep **2.5 s** inside the per-host `flock`,
one lock file per host; the two hosts' locks are independent.

**Why the controls were not re-sent.** The claim's four-cell arithmetic buys exactly the four
`patients` cells; adding the `/hcp/` `404` and `/hcp/configuration/` `405` controls on both hosts
would have made eight. Under the lane's instruction the controls are **adopted from area AR's
in-run ledger on these same two hosts** — AR seq 1/2/3 (`.eu`) and seq 10/11/12 (support) — and
are read before any verdict here is formed. They are named with their seq numbers in §2, so a
reader can resolve them without re-requesting anything. The depth-1 `patients` cell is sent
**before** the depth-2 cell on each host and is the near control for it: it establishes that the
same fabricated name already 404s one segment up under the same subtree.

## 2. Controls first — adopted, then the near control, then the probe

| control | what it proves | `carelink.medtronic.eu` (AR seq) | `carelink-support.medtronic.com` (AR seq) |
|---|---|---|---|
| `/hcp/configuration/public/pow.crm.settings` + `X-System-ID: ProWeb` | host answers and published header is accepted; the plausible path | **200**, 96 B, `application/octet-stream` (1) | **200**, 97 B, `application/octet-stream` (10) |
| `/hcp/configuration/zz-ar-absent-6293` | `configuration`'s subtree constant — the reference shape | **405**, 0 B, `Allow: POST, OPTIONS` (2) | **405**, 0 B, `Allow: POST, OPTIONS` (11) |
| `/hcp/zz-ar-absent-6293` | a `404`, 0 B, no `Content-Type` below `/hcp/` is a true absence, not the 5518 B SPA fallback | **404**, 0 B, no CT (3) | **404**, 0 B, no CT (12) |
| this pass, depth 1: `/hcp/patients/zz-bc3-absent-3141` | near control for depth 2, same name and subtree one segment up | **404**, 0 B, no CT (BC seq 1) | **404**, 0 B, no CT (BC seq 3) |

All six adopted control cells reproduce area AR's table verbatim
[source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §3]. The three AR rows are
quoted from that ledger, **not** from this pass's four rows; no row in `results.jsonl` claims them.

**Oracle verdict rule, fixed before the data was read.** Below `/hcp/` the status line is an
oracle: `404` + 0 B + no `Content-Type` means *absent*; `405` + `Allow: POST, OPTIONS` under
`/hcp/configuration/` is a subtree constant and carries no existence information; a 200 with
`text/html` and 5518 B at the apex or under `/app/` is the SPA fallback and says nothing. The
adopted controls establish the first two on both hosts in one run, and a `404` here is not the
fallback because the fallback carries a `Content-Type` and a body.

**The fabricated name** is `zz-bc3-absent-3141`. `git -C <repo> grep -c zz-bc3-absent-3141 HEAD -- .`
returned **0 hits** before the first request; `probe.sh` repeats that check as a guard. Its
choice is bounded and structural: the claim pre-registered this literal, so no candidate list
was generated and no fuzzing occurred.

## 3. The four cells — read from `results.jsonl`, not from this table

| seq | host | path | status | bytes | `Content-Type` | `Allow` | `body_sha256` |
|---:|---|---|---|---:|---|---|---|
| 1 | `carelink.medtronic.eu` | `/hcp/patients/zz-bc3-absent-3141` | **404** | 0 | `(none)` | `(none)` | `(empty body)` |
| 2 | `carelink.medtronic.eu` | `/hcp/patients/zz-bc3-absent-3141/zz` | **404** | 0 | `(none)` | `(none)` | `(empty body)` |
| 3 | `carelink-support.medtronic.com` | `/hcp/patients/zz-bc3-absent-3141` | **404** | 0 | `(none)` | `(none)` | `(empty body)` |
| 4 | `carelink-support.medtronic.com` | `/hcp/patients/zz-bc3-absent-3141/zz` | **404** | 0 | `(none)` | `(none)` | `(empty body)` |

4 of 4 = `404`, 0 B, no `Content-Type`, no `Allow`, no `Access-Control-Allow-Methods`,
`curl_exit` 0. The response head of each cell is in `headers/<seq>-*.h`; the raw bodies are
zero-byte files. Four header values match AR's `/hcp/` `404` capture on each host — `server:
Apache/2.4.62 (Red Hat Enterprise Linux) OpenSSL/3.5.5`, `content-length: 0`,
`cache-control: no-cache, must-revalidate`, and `access-control-allow-headers`, whose value is
per-host (`X-System-ID, Content-Type, authorization` on `.eu`, `X-System-ID` on support),
reproducing AR's per-host ledger value at seq 3 and 12 of that pass
[source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §3].
This harness also retains the edge headers AR's ledger did not store (OBSERVED for the four
matching values; **INFERRED** that the match means the same answering layer rather than a
coincidental header set, since nothing here inspects the origin). Both depths agree on both
hosts; there is no host split and no depth split to report.

**What the pair rules out.** A handler mounted *on* the subtree that answers every child path
regardless of depth, and a handler that answers only its own depth-1 children, would both have
answered depth 2 with something other than the plain `/hcp/` `404`. Neither shape is present on
`patients` here (OBSERVED for these four cells). This does **not** say that the subtree contains
no routes: area AQ measured 17 `405` routes inside it at depth 1, and area AS measured two
GET-capable routes behind a header gate [source: findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md §5;
source: findings-log/2026-11-11-area-as-header-gate/FINDINGS.md §5]. An absent child is still
absent in a routed namespace.

## 4. Half (a) — the static limit, stated rather than filled with a mechanism

Two readings remain open and produce identical observable responses to every anonymous `GET`:

1. a handler mounted on `/hcp/configuration/` whose own method filter answers before route
   resolution;
2. a rewrite rule that special-cases that one prefix.

Area AN established that even the stronger `/hcp/` boundary question — with six path-shape cells
including bare-prefix, doubled-slash, trailing-slash and substring probes — separates neither a
rewrite mounted above `/hcp/` from a handler at `/hcp/`, nor the possibility that neither
mechanism is a rewrite at all [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §6].
Area AR's `404`-versus-`405` header comparison differs by exactly one header (`Allow`) and is
consistent with either reading [source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §5].
**Coherence is not proof** and no strength word is used here: these are two readings of one
observer's responses, independent count 1 (`AGENTS.md` §2.1).

Neither shipped build carries the deployment configuration: the `hcp/` literals extracted from
the clinic bundle name routes, not Apache directives, and AR's derivation lists 20 depth-1
segments without any `Location`/`RewriteRule` artefact [source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §2].
**No request was sent to look for a config that is not served, and no mechanism is asserted.**
This half is closed as *not determinable from outside*, which the claim's own close condition
accepts as a result.

## 5. What this closes, and its limits

**Closed (b):** on both hosts, `hcp/patients/<absent>` and `hcp/patients/<absent>/zz` answer a
real `404` with no body and no `Content-Type`. Area BC's question is answered on the positive
side: the depth-2 control AQ lacked now exists, and `patients` behaves like an ordinary routed
namespace at both depths on these two hosts.

**Closed (a):** the mechanism is not separable by an unauthenticated `GET` and is not present in
the shipped files read here. This is a negative close, recorded as a limit rather than a guess.

**Not established:** any name other than `zz-bc3-absent-3141`; depth 3 or the depth-4 nested
routes; any host other than these two (AR measured three sibling subtrees on these two hosts, AS
measured one depth-2 cell on `carelinkhp.minimed.eu`); any `POST` or token-gated behaviour;
whether the mechanism is a mount, a rewrite, or a configured absence handler. No claim is made
about temporal stability — this is one run on 2026-12-06.

## 6. Delay accounting — two clocks, both clean

`probe.sh` places `sleep 2.5` **inside** the per-host `flock`, so a queued lane cannot turn
"sequential" into "simultaneous". `python3 spacing.py` re-derives both series; its output is
committed as `spacing.txt`.

```
clock A — t_sent (re-derivable from results.jsonl)
  same-host gaps 2 (expected sum(rows-per-host - 1) = 1 + 1)
  floor 2.693 s   median 2.813 s   max 2.933 s
  under 2.5 s: none     under 2.0 s: none
  impossible negative DURATIONS (t_done < t_sent): none

clock B — kernel body-write mtimes (captured inside the lock into stamps/)
  4 of 4 bodies stat-able, 4 DISTINCT mtimes -> LIVE
  same-host gaps 2   floor 2.678 s   median 2.774 s   max 2.870 s
  under 2.5 s: none     under 2.0 s: none
```

Both clocks clear the declared **≥2.5 s** floor and the repo's real `>=2 s` rule, and neither
is in the corrupt-`t0` class that `docs/09` §4 records: every `t_done` follows its own `t_sent`
by 0.084–0.338 s, and each body mtime sits 4–6 ms before its own `t_done`. Git does not preserve
mtimes, so a fresh clone cannot re-derive clock B from the body files; `spacing.txt` and
`stamps/` carry the measured values for that reason.

## 7. Successor — **BT**

Minted at the BC heading's former position in `docs/11`, using the id reserved for this lane.
The candidate written in claim #271 ("does any other subtree under `/hcp/` carry a nested `405`",
bounded to AR's three subtrees at depth 2) is **not reused**: AR already measured all six of
those cells as `404`, 0 B, no `Content-Type`, so it fails the Non-duplicate bar. The successor
below is derived instead from the gap AR itself left open — AQ's two nested `405`s are controlled
one level up, and this pass only reached depth 2 [source: findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md §6].

**Blocker:** none on the request side — four anonymous `GET`s, two hosts, no token, no wordlist;
the candidate paths are literals AQ committed, not guessed.

**Closes when:** on both hosts, an absent sibling at depth 4 under `/hcp/patients/otc-linking/code/`
answers `404`, 0 B, no `Content-Type` **and** the recorded leaf `otc-linking/code/email/send`
still answers `405 + Allow: POST, OPTIONS` in the same run; then a `405` there discriminates a
registered route at that depth and AQ's nested verdict is controlled at its own depth. If the
absent sibling also answers `405`, that is a correction: that prefix becomes a subtree constant
at depth 4 and every `405` read there must be re-read as uninformative. **A negative counts.**

**Assumptions (INFERRED):** that the depth-2 shape measured here says anything about depth 4 —
that is the question, not a premise; and that AQ's leaf is still routed in December 2026, which
the pass's positive cell tests rather than assumes.

## Request accounting, restated

**4 of a 4 cap**, `GET` only, **0** failures, **0** retries, **0** cap revisions, **2** hosts,
adopted AR controls read first (6 cells, AR seq 1–3 and 10–12), near control sent before each
probe cell (BC seq 1 and 3), fabricated name `zz-bc3-absent-3141` at **0** `git grep` hits at HEAD.
