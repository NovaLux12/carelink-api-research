# Suggested research areas

> **Navigation** — the map: [`00-summary-the-map.md`](00-summary-the-map.md) · related: [`10-open-questions.md`](10-open-questions.md)

**Pick something up.** Every area below states what is known, what is missing, and
what would close it. Nothing here is a guess dressed up as a task — each one has a
specific blocker.

Priority is roughly: **cheapest-and-highest-value first**. Token-gated items are
grouped at the end because they need something we don't have.

**Ledger:** 16 open plus 151 closed — every open area is a `### XX.` heading
below, every closed one a row in [Closed areas](#closed-areas). This sentence
is the page's own count and is checked against both by
`scripts/research-checks.py` (`check_prose_counts`); keep it current when an
area mints or closes.

---

## Already blocked on a token — don't start here

These need an authenticated response on a real account. If you have one, tell us;
everything else on this page moves.

| Area | Blocker |
|---|---|
| `deviceFamily` wire shape | one logged `monitor/data` response |
| `relativeOffset` clock semantics | any real payload |
| Report bodies from `commoncore` | a clinician-scoped token |
| Does a `200` carry `Access-Control-Allow-Origin`? | one authenticated cross-origin request. Every browser-visible response on `clcloud.*` today is an error (401/403) and **none carry CORS**, so callability from a browser is unproven in both directions (see [`10-open-questions.md`](10-open-questions.md) §1) |

> ⚠ **Removed from this table 2026-11-13 (i18n display-strings pass).** The row read
> **"NGP alarm-code vocabulary | an authenticated `application` config"**. **It is not
> blocked on a token and never was.** The whole vocabulary — 63 `connect.ble.<code>`
> display strings, 117 symbolic `cp-notifications.alarm.<NAME>` names, 11 alarm groups
> and 140 bare status tokens — is one unauthenticated `GET` of
> `{personal.crm.settings.base.uri}/ocl/{…version}/i18n/ui/app/{locale}.json`, a
> **137,123 B** body, sha256 `a6b8180b87c022d65ae48700d240f5a2a80db3ad9db6b3c8fff3a5c707cd7f9f`,
> **byte-identical on `carelink.minimed.eu`, `carelink.minimed.com` and
> `carelink-support.minimed.eu`**. Both path values are published in the 69-key config
> document this repo already fetches. **What remains token-gated is *population*, not
> vocabulary** — whether a real 780G sends these codes on `connect/data` — and that
> survives as **area BD item 1**, which is where this row's honest remnant went.
> The correction to `docs/10` §1 `:38` and §2 `:80` was made the same day
> [source: findings-log/2026-11-13-i18n-display-strings-bundle/FINDINGS.md §2–§5, §7.3].

#### Addendum (2026-10-13, from the `commoncore-trials` pass): the `commoncore` 403s are the gateway's *no-route* error, so "six endpoints on `commoncore.medtronic.{eu,com}`" is unproven

Attached to the `Report bodies from commoncore` row above, which is the claim this
actually refines. The `commoncore-trials` pass closed the `docs/10` §1 row **"is
`commoncore-trials.medtronic.com` a real host?"**; closing it produced this.

**What is known (labels and cites).** `commoncore-trials.medtronic.com` **is** a
real host: CNAME to a CloudFront distribution, a host-specific DigiCert leaf whose
SAN matches the name, a gateway-shaped `403` — three signals a parked name cannot
produce (OBSERVED, [findings-log/2026-10-13-commoncore-trials/FINDINGS.md]
§2a). The trials deployment's **config** points `nutrino.cc.broker.service.config.host`
at the **`.minimed.com`** sibling while its **CSP** allows the **`.medtronic.com`**
one, so two vendor documents name two different trials hosts (OBSERVED, same log
§3b; config value at
[findings-log/2026-10-12-published-pointers/enumeration-scrubbed.txt:217]).

**What was NOT established, and why it matters.** These hosts are AWS API Gateway
behind CloudFront, where `MissingAuthenticationTokenException` **is the
unmatched-route error** and a fabricated path returns the published response
byte-for-byte ([docs/09-methodology-and-oracles.md](09-methodology-and-oracles.md)
Oracle A — whose "**`404` is never emitted**" clause is **INFERRED by analogy from
`clcloud.*`**, that page scoping it to `clcloud.*` plus the five `execute-api`
gateways; `AWS-GATEWAYS.md` names no `commoncore` host, and this pass observed **no
`404` in either direction**).
The `commoncore-trials` pass confirmed the control directly:
`/reports-broker/v1/ocl` and `/reports-broker/v1/ocl-probe-absent` returned the
**same status, error type and body digest** (`f249b63c…`, 42 B) — six GETs,
**one** distinct body (OBSERVED, same log §2b, §5). **So `docs/07`'s "all **403**"
on the six `commoncore.medtronic.{eu,com}` endpoints is a statement about the
gateway, not evidence that six endpoints are served.** The six paths are still the
vendor's own config values; the *status* is what was being over-read. This matters
because the row above assumes a reports surface exists to authenticate against —
and on this host family that assumption is currently **unproven in both directions**.

**Adjudicated on `.com` only.** The absent-path control was run on
`commoncore.medtronic.com` (seq 4 vs 5) and **not** on `commoncore.medtronic.eu`, so
the `.{eu,com}` brace is **not** one adjudicated pair and the EU cell is
corroboration. The EU control **did** fit the budget — what spent the slot was the
pass's own unspent re-issue reserve (same log §5, §9), not the cap.

**Blocker:** a clinician-scoped token, **and** a path whose `403` means something
other than "no route". The second half is the real obstacle: it needs either a
`401`/`400`/`405` cell (the [carelink plane](00-summary-the-map.md) supplies those,
`commoncore` does not) or one authenticated request. **This is a token question, not
a request-budget question** — the `commoncore-trials` pass spent **9 of a 10 cap**
and closed the *host-existence* half plus the no-route control; it did **not** close
the route question or the EU cell, and both remain open.

**Closes when:** one authenticated `GET /reports-broker/v1/ocl` on any `commoncore`
host returns a status that is **not** `MissingAuthenticationTokenException` — which
would establish that the route exists and the family is reachable. **A negative
counts, and on the current evidence it is the likely answer**: if the authenticated
request also answers `403 MissingAuthenticationTokenException`, the six endpoints
should be **retired from `docs/07`'s prose as unserved**, which is a real result.

**Assumptions (INFERRED):** that the CloudFront distribution and its certificate
are Medtronic-operated rather than third-party-hosted — the issuer and SAN are
OBSERVED, the ownership is inferred from the vendor naming the host in its own CSP;
and that the config/CSP split on the trials deployment is deliberate rather than a
stale config entry, which **nothing observed here distinguishes**. The EU cell in
the `commoncore-trials` pass carries **no absent-path control**, so it
is corroboration rather than an adjudicated reading.

**⚠ An open question this pass raised and could not close.** Its six `403`s all
carry **`access-control-allow-origin: *`** on bare `GET`s with **no `Origin` sent**.
That bears directly on the closed area X row above and on the "CORS is emitted only
on `OPTIONS`" reading — these are exactly the discriminating cells, and they cut
against it. It is **not** corrected here: correcting a closed area is a disclosure
decision. Carried by [issue #61](https://github.com/NovaLux12/carelink-api-research/issues/61)
and recorded in the pass log
[§12](https://github.com/NovaLux12/carelink-api-research/blob/main/findings-log/2026-10-13-commoncore-trials/FINDINGS.md).

---

#### Addendum (2026-10-12, from area O): 24 more non-2xx responses, still zero `200`s

Attached to the `Access-Control-Allow-Origin` row above, as area O's claim issue
specified — it is the same question one gate further in, and this pass moved it
without a token.

**What was added.** Area O probed `/patient/reports/*` on all three
`carelink.minimed.*` patient hosts. **All 24 responses carried no
`access-control-allow-origin`** — not the 6 `401`s, not the 3 `400`s, not the
nine `405`s, not the 6 `404`s (OBSERVED,
[findings-log/2026-10-12-area-o-reports-namespace/FINDINGS.md] §6d). That is
**corroboration, not continuation**: area X's "0 non-2xx responses carrying CORS
anywhere" was measured on `clcloud.*`, and this is a different host family with
a different origin stack (`Apache/2.4.62` behind CloudFront, not AWS API
Gateway).

**Why it does not discharge the row.** The row asks about a **`200`**, and this
pass produced **no `200` at all** — every cell in the namespace is a 4xx. So the
token-gated half is now *more* precisely bounded than before: for
`/patient/reports/*` on `carelink.*`, the CORS question cannot be answered from
the outside at all, on any host, by any amount of further unauthenticated
probing.

**Blocker (unchanged, restated from what this pass established):** the remaining
unknown is what a successful response carries, which needs an authenticated
cross-origin request against a route that is known to exist. Area O establishes
*which routes exist* — 6 of the 7 on each of 3 hosts — so the token-gated half
of this row now has a precise target list instead of a vague one.

**Closes when:** one authenticated cross-origin request to any of the six live
`/patient/reports/*` paths on any of the three hosts shows a `200`'s CORS
headers, **or** the row is retired as unanswerable and the unauthenticated
negative is promoted to the standing position. **A negative closes it** — and
this pass is evidence that the negative is the likely answer, so this row should
be expected to close by downgrade rather than by discovery.

**Assumptions (INFERRED):** that `connect-src`/`frame-src` in the CSP the same
responses carry implies the browser client *needs* cross-origin access to the
report hosts. The CSP is host-aware and names the vendor's own data-plane hosts
per region (§6c of the pass log), which is suggestive, but no response observed
here demonstrates an actual cross-origin call.

---

## Tier 1 — no token needed, high value

> **Area AD is CLOSED** (2026-11-10, claim #164) — see the Closed table at the foot of
> this page and [`findings-log/2026-11-10-area-ad-cluster-idx-locate/FINDINGS.md`](../../findings-log/2026-11-10-area-ad-cluster-idx-locate/FINDINGS.md).
> **Closed on the convergence half positive and the absence half negative:** the derived
> seed converged both controls in 5 and 4 pages of a 10-page budget, and the run then
> proved that a straddling pair of block keys **cannot** establish absence — the interval
> lies *inside* the block, and one read of that block returned 9 `eu,minimed,carelink)`
> records where the key-only proof had said "absent". The reasoning below is kept as the
> state of knowledge before the run; §A1 records what the run changed.
>
> ---
>
> **AD. Can the committed `cluster.idx` locate converge — and what does the `minimed.eu`
> family interval actually contain?** *(the section as it stood when claimed)*

**What is known, all OBSERVED, and it is one run.** The S-L1 instrument is
committed at `findings-log/2026-10-18-sl1-cluster-servedness/servedness.py` and
answers **served/unserved** for any named crawl in one ranged read. It has
classified correctly on every crawl it was pointed at: `CC-MAIN-2022-27` and
`CC-MAIN-2024-42` both **SERVED**, the absent id `CC-MAIN-9999-99` **`404
NoSuchKey`**, `CC-MAIN-2014-23` **SERVED** at **153 902 243 B**, and its CDX
`404` now sits behind a **`200`** control on that same crawl
([findings-log/2026-10-18-sl1-cluster-servedness/FINDINGS.md §5–§6]). Its
**locate** half — the banded bisection for the family interval
`[eu,minimed)`, `eu,minimeda)` — has **never once returned a verdict on live
data**: both controls came back **`UNCONVERGED`** at a 3-page budget, and the
control gate correctly withheld every family claim as a result. The only
evidence the locate machinery works at all is `selftest`, on a synthetic
keyspace, at **0 requests**.

**What is missing, and it is specific.** Nothing has ever read a `cluster.idx`
block key for `minimed.eu`. Area M named this as `offsetB` and recorded it as
**prepared and not sent** — the cap arrived first, after a verifier round
corrected the stronger reading that it was mechanically blocked
(`findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md:498-521`). So the
question *"does this crawl's index carry the `minimed.eu` family **at all**"* is
untouched, and it is **not** answerable from the CDX API: a `404` there cannot
separate *the crawler never requested a `minimed.eu` URL* from *it requested one
and the origin answered `404`* — which is exactly the ambiguity AC is chasing on
the other side of the window.

**Closes when** the locate returns a real verdict — `FAMILY_PRESENT` or
`FAMILY_ABSENT` — for **both** controls, at a budget that is declared and
measured rather than guessed, and then for `CC-MAIN-2014-23`. **A negative
counts and is the likely answer**: if `CC-MAIN-2014-23`'s index carries no
`minimed.eu` block key, that is a statement about the crawl's keyspace rather
than about one URL, and it is stronger than any CDX `404`. **`UNCONVERGED`
does not close this area** — it is what it already returned.

**Budget, and the blocker on it, both named.** The **fix is a seed, and the seed
is free**: the `cluster.idx` head read this instrument already performs returns
`Content-Range` (the file's exact total length) **and** 8 KiB of the file's first
keys. The 2026-10-19 run had both and **used neither** to seed the bisection,
which opened at a fixed `f0 = 0.85` of file size and landed deep in
`org,…`/`pl,…`. So the first step is **zero-request**: derive the initial
fraction and the page schedule from the head read already in hand, plus the
observed key distribution, and re-`selftest` it against a synthetic keyspace
large enough that a single page cannot span it. Only then does a live run need
the network: **budget it at ≥ 10 pages per crawl** — the observed window after
3 pages of 4 MiB was still **18.9%** of the file — and bill it with the same
`spacing.py` accounting. **Blocker: none** — a read of a published index, not a
vendor surface. **What does not block it is the cap**: the 2026-10-19 pass spent
6 of 15 rows on two control locates that could not converge at 3 pages each,
which was its own page-schedule choice rather than a constraint
(same log, §9).

**And the cheap half, which can start today — with its cost stated.** Every
crawl this repository already publishes a **classified cell** for — area M's six,
area L's 84 in-window cells, S-L2's 44 out-of-window cells — needs a served or
unserved verdict from `cluster.idx`, and **that is one ranged read per crawl**.
Those populations overlap: area M's six sit inside area L's and S-L2's, so the
union is **128 distinct crawls** (area L 84 + S-L2 44, overlap 0), and the pairing
is a budgeted pass of **≥128 requests** at ≥3.5 s per host — **not a zero-request
exercise**. 128 is the zero-failure floor, not a prediction: E[N] on this API has
run above 1, so budget to the model in `budget.py` rather than to the floor. What *is* zero-request, and is the
right place to start, is `classify`: it derives the whole verdict table from a
committed ledger without touching the network, so the servedness of every crawl
this pass already read is re-derivable at no cost today, and the pairing S-L1's
close condition asked for can be brought to bear on this repository's published
negatives the moment their `cluster.idx` rows exist. **No committed ledger in
this repository carries a `cluster.idx` row for those crawls**, which is why the
2026-10-19 pass could supply the pairing only for the one crawl it named.

**Assumptions (INFERRED):** that `cluster.idx` blocks are keyed by the full
first SURT key rather than by registrable domain (area M's standing assumption,
still labelled INFERRED and never promoted to OBSERVED); that the keyspace's
first keys are informative about where `eu,` sorts (untested — it is the thing
this area would test); and that a served `cluster.idx` implies the crawl's CDX
API is reachable (observed on one crawl, `CC-MAIN-2014-23`, and **not**
established in either direction for the rest).

#### §A1 · Result (2026-11-10, claim #164) — closed, and the first assumption above is now OBSERVED

Full accounting and every label:
[`findings-log/2026-11-10-area-ad-cluster-idx-locate/FINDINGS.md`](../../findings-log/2026-11-10-area-ad-cluster-idx-locate/FINDINGS.md).
**32 of a 50 cap, GET only, 0 requests to any Medtronic host, measured spacing floor
3.534 s over 30 same-host gaps, 0 under 3.5 s.**

- **The seed fix worked, and that half is a positive.** `servedness.py derive` recovers the
  seed from the 2026-10-18 pass's own committed pages at **zero requests**:
  `f0 = 0.52613` for `CC-MAIN-2022-27` and `0.52477` for `CC-MAIN-2024-42`, from brackets
  `(0.43182, 0.62044)` and `(0.43364, 0.61591)`. **OBSERVED:** both controls then reached a
  terminal state in **5 and 4 pages** of the 10-page budget, where `f0 = 0.85` could not
  converge in 3. The area's "≥10 pages per crawl" was right to set as a ceiling and **did
  not bind** — 5, 4 and 5 were used.
- **The absence proof was unsound, and that is the finding.** `cluster.idx` carries one
  line per CDX *block*, keyed by the block's **first** SURT key, with the block's gz file,
  offset and byte length (**OBSERVED**: 20,190 five-column lines). A block key therefore
  bounds a byte **range**, not one URL. Two adjacent block keys straddling the interval
  prove the interval is **inside** that block — which is where a present family lives.
  `CTRL_A` reported `FAMILY_ABSENT` on exactly such a pair; reading the block keyed
  `eu,mini-parfemy)` returned **3000 records, 9 of them `eu,minimed,carelink)`, including
  `/ipro/hcp/index.jsp`**. The key-only control gate failed and correctly withheld every
  family claim. **The presence half is unaffected** — a key inside `[FAM_LO, FAM_HI)` is a
  record's first key, so a hit still proves presence.
- **The repair, and the target's verdict.** An absence is published only after the one
  block that must contain the family has been read and record-bracketed. With that,
  `verify-absence.py` (0 requests) reports for both absent crawls: first record below
  `FAM_LO`, last at or above `FAM_HI`, **0** family records between adjacent neighbours.
  **`CC-MAIN-2014-23` carries no `eu,minimed` record** — a statement about the crawl's
  keyspace, stronger than a CDX `404`, and it **agrees with** area L/M's `404` on the same
  crawl by a different surface (one source: both are Common Crawl's own artefacts).
  `CC-MAIN-2024-42` likewise absent; `CC-MAIN-2022-27` present with ≥9 records.
- **What this area could not have caught on its own:** the synthetic selftest passes
  whether or not the absence proof is sound, because the synthetic keyspace is keyed per
  URL — it satisfies the assumption the proof rests on. A synthetic keyspace cannot
  falsify the premise it was built from.



### AC (closed 2026-11-10) After the window: what does Common Crawl hold for `minimed.eu` from 2022-06 onward, and is `/ipro/hcp/` retired or merely uncrawled?

The out-of-window census is **complete** — **0 of 44 unread**, every cell
classified under the counting rule (a `404` reads as an absence only behind a `200`
on that same crawl; a `502`/`504`/`503`/`400` is a failure and is re-issued, never
an absence) — and it returned **165 records over 27 distinct host-relative paths
and six hosts** in its 40 record cells. **Five of the 44 carry a `/ipro/hcp/`
member**, the last dated **2026-06-10**, archived **`404`**
[source: findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md §F2, §F5, §F10].

**What is known, and what is missing.** Every status in those cells is the
**archived** status of a capture — the answer the origin gave when a crawler
fetched that URL — so a `404` is consistent with retirement, a gate, and path
rewriting, and **nothing observed separates the three**. The census also produced
a pattern nobody has looked at: **`javascript-warning.html` appears in 29 of the
40 record cells**, in **five** distinct shapes, four of them nested under `/app/` at
up to `/app/assets/assets/assets/assets/javascript-warning.html`. Area L saw five
such captures on one crawl in 2026-10 and explicitly declined to interpret them.

**Closes when** the post-2022 `minimed.eu` record set is **enumerated rather than
sampled** — every path and status across the 41 out-of-window crawls from 2022-06,
under a stated completeness rule, with the nested-asset shapes either explained or
recorded as unexplained. **A negative counts**, and a negative is the likely answer:
if the nested shapes turn out to be a crawler artefact rather than a served path
structure, that is the finding. **Budget:** derivable from
`findings-log/2026-10-17-sl2-outwindow-census/budget.py` — **2.59 requests per
crawl measured**, 2.51 derived, so ~106 rows for the 41 post-window crawls — and
the crawl list must again be derived from `GET /collinfo.json`.

**Blocker:** none — a read of a published index, not a vendor surface. The real
blocker on the *interpretation* is `AGENTS.md` §7: the record bodies are outside
the tree, so **"did `carelink.minimed.eu` serve a catch-all on those nested asset
paths" cannot be settled from a Common Crawl ledger at all** — the 404s and 200s
here are indistinguishable from a SPA fallback without one bounded live probe on
the named path. **That live probe is the sharp question this area exists for**, and
it is cheap and GET-only.

**Assumptions (INFERRED):** that the 165 records enumerate what the crawler
requested rather than what exists (the API is queried by URL, so it answers about
requested paths only); that `carelink.minimed.eu` and `carelink.minimed.com` behave
alike on these asset paths (untested — the census never queried `.com`); and that
the archived status is a faithful record of the origin's answer (it is a third
party's record of a third party's fetch, and this repository has not
independently checked one).

> **Area AC is CLOSED** (2026-11-10, claim #168) — see the Closed table at the foot of
> this page and
> [findings-log/2026-11-10-area-ac-catchall-probe/FINDINGS.md].
> **The enumeration half was already complete and was not re-run**: the 2026-10-17 pass
> reached **0 of 44 unread** with every cell classified and the nested shapes recorded as
> unexplained under F10a, which is exactly what the close-condition permits
> ([findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md] §F10a). **Only the one live
> question above was probed — 14 of a 20 GET-only cap, floor 2.579 s, 0 failures** — and the
> answer splits in two: `carelink.minimed.eu` runs **no whole-host catch-all** (a fabricated
> apex path answers a real `404`, byte-identical to `/ipro/hcp/`'s live `404`), but **every
> path under `/app/` returns one identical 1 833-byte SPA shell whether it exists or not** —
> two invented names at two depths produced the same digest a real path gets. So the
> catch-all is **prefix-scoped, not host-wide**, and the strong "unanswerable at all" reading
> above **does not hold as written**: it holds for `/app/…` URLs and **not** for
> `/ipro/hcp/`, which is outside `/app/` and therefore still readable. **The nesting pattern
> F10a recorded is explained in one direction** — the `/app/` shell answers at every depth by
> construction — while which came first, the crawler's URLs or the vendor's rewrite, stays
> unestablished. **A measurement limitation, not a disclosure**: nothing here shows the
> vendor hiding anything. Successor (needs its own claim): which **prefixes** each host in
> the family serves a shell at — `carelinkhp.minimed.eu` catches **everything** per
> `AGENTS.md` §7, a different mechanism under the same word.



> **Area AA is CLOSED** (2026-10-17, claim #151) — see the Closed table at the foot of
> this page and
> [findings-log/2026-10-17-area-aa-appversion-axis/FINDINGS.md]. **The area's framing
> was the wrong pair of terms, and saying so is the finding.** It asked whether the
> app-version axis is a **content gate** or an **echo**. It is **both at once**, and the
> status line alone would have returned "echo": a fabricated tail
> (`android/absent-probe-871`) answers **`200`** on both hosts, so nothing is rejected
> and nothing looks selective. The discriminator is in the bodies — erase the echoed
> `config` value and re-digest.
>
> **Per `(host, base)`, OBSERVED, 20 of 20 requests, GET only, measured same-host
> spacing floor 3.304 s:**
>
> | base | `.com` | `-trials` |
> |---|---|---|
> | `v13` | **gating** — 4 tails → **3** documents | **gating** — 4 tails → **3** documents |
> | `v6` | **no verdict** — base unrouted (`403`, no-route digest) | **not gating** — 4 tails → **1** document (n=4) |
> | `v11` | **no verdict** — one tail sent (a control) | **no verdict** — one tail sent (a control) |
>
> - **No allow-list, on either host.** All 14 `200` bodies echo the requested tail
>   exactly once into `"config"`, and a fabricated tail was served verbatim at three
>   cells. The segment is **never validated**.
> - **At `v13` the tail selects substantively**: `3.6` → `3.9` moves the advertised
>   `baseUrlCumulus` base (`v13`→`v2`), `baseUrlCareLink` (`v2`→`v1`), `CP[]` length
>   (3→2), country count (109→99 on `.com`, 109→76 on `-trials`) and the SSO config
>   file family: `oauth20_sso_carepartner_*_v6.json` on the 3.5/3.6 class, against
>   `sso_cp_us_v6.json` on `-trials` and both `sso_cp_us_v6.json` +
>   `eu_sso_cp_eu_v6.json` on `.com` for the 3.9 class. The `3.5` and
>   `3.6` documents are byte-identical **across** both hosts; the `3.9`-class document
>   is **not** — which corrects `docs/00`'s "every cell from 3.9 upward is
>   byte-identical" to *within a host*.
> - **At `-trials` `v6` the tail gates nothing** — four tails including a fabricated
>   one collapse to one document. Strongest single result in the pass, and it
>   **re-derives** the digest the 2026-10-17 matrix pass recorded there.
> - **The `v6` `403` split reads as a base-axis effect, not an app-version effect
>   (INFERRED; the refutations are OBSERVED)**, and the rows support that much: same
>   host, same tail `3.6`, base `v11` → `200`. Whether
>   `v6` is unrouted on `.com` because of the version segment or the route family is
>   **not** established and **no choice is made** between those readings.
> - **Deviation, disclosed:** claim #151 named `carelink.minimed.com` /
>   `carelink-trials.minimed.com`; the pass sent `clcloud.minimed.com` /
>   `clcloud-trials.minimed.com`, because that is the host family the route is
>   published on (`baseUrlCumulus`). **The claim's host list was wrong.** It answers
>   the area as posed — `.com`/`-trials` are the deployment designations — and does
>   **not** speak to the `carelink.*` hosts, which were not swept.
> - **Premise checked, not assumed:** the prior closed row recording "the bare
>   `connect/carepartner/` prefixes dead on both methods" probed the *prefix parents*
>   (`…/carepartner/`, `…/carepartner/v13`, `…/carepartner/v13/discover`). These cells
>   are a routed leaf four segments below. **Distinct claims, no contradiction.**
> - **No pin added**, as the area directed: a 4-cell pin in `05-public-config` costs 4
>   requests on **every PR gate** *and* 4 per weekly sweep — affordable against the
>   ~80-request sweep budget in `AGENTS.md` §11, and declined for a different reason: it
>   would not catch the change that matters. **Measure**; counting rule in the log §7.
> - **One source.** One lane, one ledger, one author — no strength word is used for
>   any of the above, including the cross-host byte-identity (`AGENTS.md` §2.1).
>
> **Carried forward as area AE**, which is the one question these cells could not
> answer.

### AE (closed 2026-11-10) — is the `android/<app-version>` tail a lookup table, or a threshold?

> **Area AE is CLOSED** (2026-11-10, claim #161) — see the Closed table at the foot
> of this page and
> [findings-log/2026-11-10-area-ae-appversion-tail/FINDINGS.md]. **It is a table
> keyed on the string, not a threshold**, and the discriminator is the **order** of
> the documents along the ladder, not the status line and not the document count.
>
> **OBSERVED, 18 of a 20 cap, GET only, measured same-host spacing floor 3.427 s
> (16 gaps, 0 under 2.5 s), controls first per host** — `v99` absent → `403` at the
> no-route digest `f249b63cb2fc…` and `v11` served → `200` on both hosts. Seven
> tails strictly inside `(3.6, 3.9)` at base `v13` on both hosts produce the class
> sequence **`L L C L C L L`** (`3.61, 3.65, 3.7, 3.75, 3.8, 3.85, 3.89`), where
> **C** is the `v13`/carelink-v2/CP-3/109-country document and **L** the
> `v2`/v1/CP-2 one. **INFERRED and load-bearing:** a threshold is a monotone step
> function, and a step function that leaves the legacy branch at `3.65 → 3.7`
> cannot return to it at `3.75`; this sequence returns twice. So the rule is keyed
> on the string. The current-generation entries among the strings tested are
> **`{3.6, 3.7, 3.8}`** — the row `docs/03` §3 has carried for `.eu` all along.
>
> **A negative that is stated as one:** the ladder found **two** classes, both
> already known, and **no fourth document**. The verdict rests on ordering alone.
> **Neither the table's membership across string forms** (`3.60`, `3.700`,
> `3.6.0` are unobserved on this path) **nor its completeness above `3.9`** is
> measured — carried to the AE successor below. **One source**; no strength word used
> (`AGENTS.md` §2.1). No pin added, for the reason in the log §6.

**What is known, labelled and cited.** At base `v13` on **both** cumulus hosts the
app-version tail **gates content** — four tails select **three** distinct documents,
differing in advertised `baseUrlCumulus` base, `baseUrlCareLink` version, `CP[]`
length, country count and SSO config file family (OBSERVED, 20 of 20 requests,
`[findings-log/2026-10-17-area-aa-appversion-axis/FINDINGS.md §4.2]`). The tail is
**never validated** — a fabricated tail answers `200` and lands on the `3.9`-class
document (OBSERVED, same source `§4.1`). At `-trials` base `v6` the tail gates
**nothing** — four tails, one document (OBSERVED, `§4.3`).

**What is missing, and why it matters.** **Whether the rule is a per-value lookup or
a threshold is not separable from AA's tails.** AA sent `3.5`, `3.6`, `3.9` and one
fabricated value — three of them adjacent. A boundary anywhere in `(3.5, 3.6]` or
`(3.6, 3.9]` fits those cells exactly as well as a table keyed on the string. The
difference is not cosmetic: it decides whether a client can pick a **safe** tail
without enumerating them. It is also the only question AA left open that more of the
same cells could not answer.

**Blocker:** a request budget, not a token. **≤20 requests** — `clcloud.minimed.com`
first, base `v13`, tails strictly **inside** `(3.6, 3.9)`: `3.61`, `3.65`, `3.7`,
`3.75`, `3.8`, `3.85`, `3.89` = 7 cells, plus 2 controls (`v99` absent, `v11`
served) = **9**; the `-trials` host only if the first host brackets a boundary,
**≤9** more. GET only, ≥2.5 s same-host, controls first per host.

**Closes when:** the discriminating boundary is bracketed to a specific interval on
at least one host, **or** the ladder turns up a **fourth** distinct document, which
is positive evidence for a table. **A negative counts** — if no tail in `(3.6, 3.9)`
produces a document distinct from the `3.6`-class, the boundary lies outside the
swept range (or the rule is not a threshold at all), and that is the answer. Also
carry back: whether the `3.9`-class document's **host** difference (99 countries and
an EU SSO entry on `.com` against US-only 76 on `-trials`) is a country-list
consequence or a separate axis — no prior row varies the country axis.

**Non-duplicate:** intermediate tails **do** exist in the record — `docs/03` §3
documents `3.7` and `3.8` as part of the `3.6` class — but they were measured on
`.eu` **at base `v13`** (`3.8` also appears on `-trials`, but at base `v6` — §8).
On `.com` and `-trials` the only tails ever requested at base `v13` are `3.5`,
`3.6`, `3.9` and AA's fabricated value, so no intermediate tail has been swept on
either host at that base. AA's four tails bracket nothing. **Assumptions
(INFERRED):** that the `3.6`-class
and `3.9`-class documents on `v13` remain distinct long enough for a ladder to
separate them — they were distinct on 2026-10-17; and that the response document is a
function of `(host, base, tail)` with no fourth input, which AA's cross-product is
consistent with but did not test.

#### Successor to area AE — the table's membership across string forms, and whether it is closed above `3.9`

> **Minted 2026-11-10 by the PR that closed AE** (claim #161), as a `####` addendum
> rather than a `###` heading: the page's live count sentence must read **4 open plus
> 28 closed** after AE closes, and a new `###` area would make it 5 again. The
> precedence for the placement is the page's own successor-to-F block.

**What is known, labelled and cited.** On both cumulus hosts at base `v13`, the
app-version tail selects between two documents by **string identity**, not by a
numeric boundary: the ladder `3.61, 3.65, 3.7, 3.75, 3.8, 3.85, 3.89` returns the
class sequence `L L C L C L L`, which no monotone step function can produce
(OBSERVED for the sequence; INFERRED for the consequence,
`[findings-log/2026-11-10-area-ae-appversion-tail/FINDINGS.md §3]`). Among the
strings tested the current-generation entries are `{3.6, 3.7, 3.8}`.

**What is missing, and why it matters.** Two gaps, and they matter differently.
**(a) Membership across string forms.** Only `X.Y` and `X.YY` strings were sent.
Whether `3.60`, `3.70`, `3.700`, `3.6.0` or `3.8.0` are table entries is
**unmeasured on this path** — and those are not hypothetical forms: `docs/03` §3a
records `3.6.0`, `3.7.0` and `3.8.0` as values clients actually ship on the body
axis. If the lookup normalises, a client pinning `3.6.0` may be in the legacy
class without anyone noticing; if it does not normalise, the pin `android/3.6` is
one string among several and the safe-pin claim in `docs/03` §3 needs that caveat
stated. **(b) Completeness above `3.9`.** No tail above `3.9` has ever been sent
on this path. If the table simply has no entries there, every tail above `3.9`
falls through to legacy — which is what `3.9` and AA's fabricated tail both do
(the fall-through reading is INFERRED, not observed). Whether a **future**
current-generation entry appears above `3.9` is the drift question the pin cannot
see.

**Blocker:** a request budget, not a token. **≤22 requests**, itemised so the
arithmetic closes: host 1 (`clcloud.minimed.com`) base `v13`, controls first
(`v99` absent, `v11` served) = 2, then the **string-form** cells `3.6.0`, `3.7.0`,
`3.8.0`, `3.60`, `3.70`, `3.80` = 6, so **8 on host 1**; host 2 the same 8 only if
host 1 shows a form behaving differently from its `X.Y` counterpart, **≤8** more
= **16**; part (b) rides the same pass — `3.91`, `3.99`, `4.0`, `10.0` = **4**, so
**20**, plus 2 slack for a re-issue at `E[N]` above 1, giving **22**. ⚠ **An
earlier draft of this Blocker said "≤14" while itemising 8 + 8 + 4 = 20**, which
does not close; corrected before merge from a verifier finding. Part (b) is
cheaper and answers only "is anything above `3.9` current", not "is the table
complete". GET only, ≥2.5 s same-host, controls first per host, bodies transient
and reduced to status/bytes/`sha256`/tail-erased digest as this pass did.

**Closes when:** every probed string form maps to the class its `X.Y` counterpart
maps to (**the table does not normalise** — a clean negative, and the answer is
that the pin's string is load-bearing), **or** at least one form maps to a
different class (**the table normalises**, and the normalisation rule is named to
the extent the cells support it). Part (b) closes when a tail above `3.9` either
produces a document distinct from the legacy class, or the swept range above `3.9`
all lands on legacy. **A negative counts in both halves.**

**Assumptions (INFERRED):** that the response document remains a function of
`(host, base, tail)` with no fourth input — AE's cross-host agreement is
consistent with this and does not test it; that the deployment state is stable
across the pass, which AE's two-host agreement makes likely but a single
mid-ladder change would break; and that a string form reaching a different class
is a statement about **lookup keys**, not about a second gate elsewhere in the
request path — no cell here varies anything but the tail.

**Non-duplicate:** AE varied the tail only within `(3.6, 3.9)` on the `X.Y` /
`X.YY` forms, and area Q's string-form work (`3.6.0`, `3.7.0`, `3.8.0`) is on the
**body** axis, a different field on a different route. No prior row sends an
`X.Y.Z` or `X.Y0` string on `discover/android/<tail>` on either `.com` or
`-trials`.


### AF (closed 2026-11-10) Can the findings-log census be made self-deriving, so no lane restates it by hand?

> **CLOSED 2026-11-10 — the check exists and runs on every gate.**
> [findings-log/2026-11-08-area-af-census-self-deriving/FINDINGS.md]
> `scripts/research-checks.py:455 check_ledger_census()` derives the population
> (`git ls-files 'findings-log/*/results.jsonl'`), matches every live prose claim
> of the form "N committed ledgers" in `README.md` and `docs/*.md`, and requires a
> commit anchor in the same paragraph that **resolves and whose tree really held
> that number** (`git ls-tree`) — so a mis-transcribed reading fails too. `docs/`
> and `README.md` fail; `findings-log/` warns only, because that tree is
> append-only under `AGENTS.md` §3 and a check that failed there would trap a lane
> between two rules. The gate prints its derived population on every run beside the
> verdict line.
>
> **The area's own close condition is met twice over:** no bare population figure
> survives in `docs/` without a commit it is true at, *and* the census is now
> reported as derived command output beside the figures rather than instead of
> them. The `account.py` comment the area named is superseded by the log, which is
> the correction form §3 allows — it is not editable in place.
>
> **This row was written 2026-11-10, two days after the remedy shipped.** The check
> merged in `a37f4df` (#159) and AF was never moved into the Closed table, so the
> page went on advertising an area the repository already held. That is the
> stale-claim failure the page's own step 4 warns about, arriving on the page
> itself: a merged finding with no closure reads exactly like unstarted work.
>
> **Adversarial history, kept because it is the useful half.** The check passed
> every test it was given and was still fooled by two shapes nobody examined — a
> hard-wrapped figure (`docs/11` is wrapped at ~80 cols, so a figure landing at
> end-of-line is the *normal* shape) and a blockquote, which the first version
> skipped as "quoted history" while the house form for a new census figure **is** a
> dated correction blockquote. A third round found that the blockquote fix opened a
> markdown lazy-continuation bypass. All closed. **The shape matrix is recorded in
> the commit message of `a37f4df`, not in the code** — `git log --format=%B a37f4df`
> carries both rounds' verdicts verbatim ("Verified against a 12-shape matrix …" and
> "Verified 12/12 on the shapes that matter …"), and the docstring records the three
> *failure* shapes instead. **A check authored by the mind that wrote the prose it
> polices shares that mind's blind spots** — which is the argument for the
> fresh-context verifier applied to tooling, not just to claims.
>
> **One gap that was open is now closed, and the difference matters.** The commit
> message of `a37f4df` records a residual: a markdown table row inside a blockquote,
> with no connector, still reporting through the joined path. That was true when
> written; the round-3 filter (`body = [l for l in body if not
> l.strip().startswith('|')]`, applied after the `>` marker is stripped) closes it.
> **Verified by planting, not by reading** (2026-11-10): two blockquoted table-row
> shapes appended to `docs/11` leave the check silent at exit 0, while a control
> plant — a bare sentence stating a population figure with no anchor — fails at
> exit 1. So the earlier "known gap" is **retired**, not carried. The plants are
> described rather than quoted: reproducing a census-shaped figure here would make
> this very paragraph a claim, which the check then flags — as it did on the first
> draft of this sentence, which is the check working.
>
> **A related inconsistency is recorded here and deliberately not fixed:** the
> docstring still says quoted history including table rows is *excluded*, which the
> implementation contradicts — blockquote bodies are now **scanned**, with only
> their table rows dropped. That is a stale sentence in `scripts/`, and this PR is a
> bookkeeping change to `docs/`; editing the check here would be the scope creep a
> verifier is right to reject. It is named so the next person need not re-derive it.

**What was known, labelled and cited, at the time the area was open.** The
committed-ledger census is stated by hand in
**at least three** places — the S-L4c block, the ledger-census row, and a comment in
`findings-log/2026-10-14-lane-s6-public-index/account.py` — and its population is
**derived from the tree**, so **every merge that adds a `findings-log/…/results.jsonl`
moves it**. OBSERVED: area AA's ledger moved the population 50 → 51 at `ad376d8` and
would make it 52 when #154 lands, falsifying all five derived figures one merge after
they were written (see the **S-L4c correction of 2026-10-20**, further up this page).

**What is missing, and why it matters.** Nothing catches this. `scripts/research-checks.py`
checks the assertion count, the open-area count, the prose counts and the log-cite
resolvability — it does **not** derive the ledger census, so a then-value survives CI
until a human notices. The failure mode is silent by construction: the sentence reads
correctly at the head it was written on and is wrong at the next.

**Blocker:** nothing external. **0 requests.** A static check in `scripts/research-checks.py`
that derives `git ls-files 'findings-log/*/results.jsonl' | wc -l` and fails on any docs
sentence stating a bare ledger population with no commit anchor beside it — the same
shape as the existing "N open plus M closed" check, which already fails on drift.

**Closes when:** no bare population figure survives without a commit it is true at, **or**
the census is reported only as command output and the hand-stated figures are deleted.
**A negative counts** — if the check cannot distinguish a genuinely anchored figure from
a live one, that is itself the finding and the answer.

**Non-duplicate:** no existing check derives this census. **Assumptions (INFERRED):** that
the three hand-stated sites are all this PR can see, and that no fourth exists in a
findings-log comment the census prose does not name; a `grep` for the counting command
settles it. **Labelled:** the *falsehood* is OBSERVED; the *remedy* is INFERRED until a
check exists.



> **Area V is CLOSED** (2026-10-13, claim #42) — see the Closed table at the foot of
> this page and
[findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md]. **Recorded negative, with a
> sharper reason than the area expected:** no vendor web bundle contains `baseUrlPde` —
> and no `baseUrl*` key, `discover/android`, `clcloud` or `api/carepartner` is present
> either, because **no web bundle in the corpus reads the discovery document at all**.
> ⚠ **corrected 2026-10-13**: this row first published `discover` as 0 in all five
> bodies. It is **12 in each portal build**, every one a zxcvbn password-dictionary
> word — the conclusion is unchanged and the negative is stronger (17 dictionary hits
> per portal build: 12 `discover` + 5 `pde`), but the number was wrong. See
> [findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md §Correction (2026-10-13) §A]. The document's consumer is
> the mobile client its own path names (`discover/android/3.6`), so "does a client follow
> it" remains **unobserved in both directions** and `docs/03` §9a's INFERRED reading
> stands unchanged. The same corpus produced a **positive on the sibling pointer**: the
> patient bundle follows `csr.cumulus.periodic.data.endpoints` and POSTs its
> `display_message`, while naming `system.gc.gz.transition.flags` and never reading it in
> the eager bundle (the lazy chunk `6746` does — see docs/04).
>
> Its reasoning is preserved below rather than deleted, and its follow-ups were filed as
> **dated addenda to areas F and K**, not as new letters — see
> [Why there is no area AA](#why-there-is-no-area-aa).

> **Area Z is CLOSED** — see the Closed table at the foot of this page and
[findings-log/2026-10-12-area-z-origin-reflection/FINDINGS.md]. `ACAO` is a constant `*`, not an
echo: **45 of 45** cells, 3 hosts × 5 route families × 3 `Origin` conditions. It is left here
rather than deleted so the reasoning survives; a closed area never leaves the page silently
([How to claim one](#how-to-claim-one), rule 5).

> **Area E is CLOSED** — see the Closed table at the foot of this page and
> [findings-log/2026-10-13-area-e-perkey-deployments/FINDINGS.md]. Its framing
> addendum from area W is **reproduced verbatim below**, not deleted, so the
> reasoning that produced the area survives; a closed area never leaves the page
> silently ([How to claim one](#how-to-claim-one), rule 5). Its successor is the
> dated addendum under **F** below.

#### Addendum (2026-10-13, from area W) — preserved: one deployment swept, two remained

> **Restored 2026-10-13 by area E.** Area E's first version of this page deleted
> this addendum along with the `### E.` heading while the pointer above promised
> the addendum would survive — a pointer promising non-erasure while erasing, which
> is `AGENTS.md` §6 item 5 in miniature. The wording below is area W's, unchanged.
> **Its close condition was met on 2026-10-13 by area E** (negative — all three
> deployments carry the same 69-name key set), so it is history rather than an open
> task. Its `Assumptions (INFERRED)` line is now **tested, not assumed**: the
> per-key grammar *is* keyed off the same flat-name form on all three deployments.

Area W swept all 69 keys plus `captcha`'s four subkeys on **EU only**
([findings-log/2026-10-13-area-w-per-key/FINDINGS.md]): 61 VALUED-match, 5
NULL-404, `captcha`/`default.country` on dedicated routes, zero names outside
the bulk document — and the complete 69-name list is now committed at
[findings-log/2026-10-13-area-w-per-key/keys.txt](../../findings-log/2026-10-13-area-w-per-key/keys.txt),
so the candidate list for the remaining two deployments is closed and needs no
re-derivation. One caveat travels with it: `personal.common.core.reporting.enabled.countries`
does **not** round-trip on EU — its per-key value carries a stray trailing `]`
(reproduced byte-identical), so a cross-deployment value comparison must parse
defensively, not string-compare. **Closes when:** the per-key form has a verdict
for all 69 keys on `.com` and `-trials`, with absent-vs-null resolved per
deployment. A negative (all three identical) counts. **Assumptions (INFERRED):**
that the per-key grammar is keyed off the same flat-name form on all three
deployments — only one has ever been swept.

### F (closed 2026-10-14) What the timeline and dialog-lite gateways actually are

**Closes on the letter's own condition — "you can name the caller and say whether a
third-party client can reach these services" — as a negative on the naming half and as
a negative on the reachability half, with the cause half explicitly left blocked.** The
addenda below are preserved in place and unedited: they are the history this verdict
rests on, and the closing addendum is at the bottom of this section.

Both are AWS API Gateway stage-wide `ANY /{proxy+}` catch-alls. `dialog-lite` 500s
on every invocation (the Lambda throws); `patient-timeline` 403s uniformly. Neither
is browser-callable — zero of 90 responses carried `Access-Control-*`.

So: how does the portal call them? **It must not be the browser.** Look for a
server-side proxy in the portal bundle, or a `m2m` / `gc` call pattern from the
patient API. The patient config names them, but a service only reachable from
Medtronic's own backend is a different piece of architecture than one a client can
call.

**Closes when:** you can name the caller and say whether a third-party client can
reach these services at all.

#### Addendum (2026-10-13, from area E): the two config-escape routes have only ever been read on one deployment

**Derived from area E's negative, which is what makes this askable.** E swept
all 69 names per-key on `.com` and `-trials` and found the projection is
byte-for-byte identical to each host's own bulk document, **0 mismatches in 123
valued cells** ([findings-log/2026-10-13-area-e-perkey-deployments/FINDINGS.md]
§2). That means a third-party client reading config unauthenticated has exactly
**three** read paths, not 69: the bulk document, plus the two keys whose per-key
form is a 404 because they live at **dedicated routes** —
`/patient/configuration/defaultCountry` and `/patient/configuration/recaptcha/key`
— plus `/patient/configuration/messages/{lang}` beside them.

**All three were recorded on `.eu` only**, by the 2026-10-08 namespace pass
([findings-log/probe-2026-10-08/recon/CONFIG-NAMESPACE-DEEP.md]). No pass has
requested either dedicated route on `.com` or `-trials`, and area E's own log says
so rather than implying it ([source:
findings-log/2026-10-13-area-e-perkey-deployments/FINDINGS.md §7]). A client that
falls back to `defaultCountry` when the per-key form 404s has **never been
observed to succeed anywhere but the EU host** — and that fallback is exactly what
the `default.country` / `captcha` verdict is for.

**What is missing:** whether the two dedicated routes are live, and return the
same envelope, on the other two deployments; and whether `messages/{lang}` is
still `{"messages":[]}` or has gained content. A **third** question fell out of
E and is the cheaper one: the trials host returned **one real-key 404 carrying
`content-type: application/vnd.nervana`** — a value in **no prior reading anywhere
in this namespace** — so the 404 content-type set is **deployment-dependent and
three-valued**, not the two-valued shape area W recorded on EU.

**Blocker:** a bounded candidate list that already exists on disk and needs no
invention — the three routes above, plus `/patient/configuration/version` and the
`/patient/configuration/` root (both already tried and 404'd on EU, so they are
**controls**, not candidates). That is 5 paths × 2 hosts + 2 controls per host =
**14 requests**, GET only, controls first per host.

**Closes when:** all three routes have a recorded verdict on `.com` and `-trials`,
and the per-deployment 404 content-type set is tabulated. **A negative counts**
and is the likely answer — that the two dedicated routes are EU-only, or that the
whole sibling namespace is identical everywhere, would both close this. The one
outcome that does *not* close it is a new key appearing under
`/patient/configuration/` on a non-EU host, which would reopen the projection
question E just retired.

**Assumptions (INFERRED):** that the `/patient/configuration/` sibling namespace
behaves the same on all three deployments — E established this for the
`/system/` subtree only, on the strength of an identical 69-name key set and
identical per-key verdicts, which is evidence about `/system/` and not about the
siblings. `application/vnd.nervana` is recorded once, on one cell, on one
deployment: that it is a deployment-level constant rather than a per-key or
per-route value is **not** established, and one observation cannot separate those
three readings.

#### Addendum (2026-10-13, verifier round 2 of area E): commit the per-cell digests, or the "0 mismatches" claim is unverifiable forever

**Derived from a failure, not from a topic.** Area E's central claim — **0 value
mismatches across 123 valued cells** — is the one number in its log that **no
reviewer can re-derive.** It passed two verifier rounds as sound and
*unverifiable*, which are not the same property: the claim needs, per cell, both
sides of the equality (the response body to unwrap the envelope, and the host's
resolved bulk subtree), the response bodies were transient by design
(`AGENTS.md` §7, no raw captures), and `verdicts.py` cannot be re-run without
them. The verdict was recorded as **inherent, not a defect** — areas W, G and H
share the same property. **But area E also published a row claiming a second code
path had confirmed it, and no such path existed** ([findings-log/2026-10-13-area-e-perkey-deployments/FINDINGS.md]
§Correction (2026-10-13), F1). **That is the honest reason it was a fabrication
rather than an overstatement: there was nothing to confirm it with.**

**What would have made it checkable, forever, at zero extra requests.** One line
in `verdicts.py`, emitting a committed `cell-digests.tsv`:

```
host  key  seq  norm  sha256(canonical(parsed value))  sha256(canonical(resolved bulk subtree))
```

Digests, **never values** — so it satisfies `AGENTS.md` §7 exactly as this repo's
bulk-document digests already do, and a verifier can re-hash both sides from the
committed file and confirm the equality without ever holding a body. **This is
one line of code and zero requests; it is not hard, which is exactly why its
absence is a finding rather than an excuse.**

**Foreclosed for area E, and the reason matters.** It cannot be added now: the
bodies are gone, so the digests cannot be computed retrospectively and inventing
them would be worse than not having them. **Foreclosed by the transient bodies,
not by the request budget** — area E used 152 of a 170 cap, so 18 requests were
unspent. The next pass over this namespace must emit it.

**Blocker:** none, zero requests, for the digest artefact alone — it is written
during a sweep, not after one. It becomes possible only while a body is in hand,
which is why it is a property of *running* a sweep rather than of a follow-up.

**Closes when:** any sweep over `/patient/configuration/` commits a per-cell
digest artefact whose two columns a stranger can re-hash, **or** the area that
produced it records in prose that its "0 mismatches" claim is **log-level and
non-re-derivable**, so no later reader mistakes it for a pinned assertion.
**A negative counts:** if the two digest columns ever disagree on a cell, that is
a positive finding about the vendor, not a harness artefact.

**Assumptions (INFERRED):** that a value digest is a sufficient equality witness
here — it is, because every compared cell's bulk side is derivable from the same
host's bulk document, which **is** re-fetchable unauthenticated in 1 request per
host, whereas the response side is not. The one case a digest cannot settle is a
hash collision, which this repo already treats as an acceptable residual for the
same reason (`docs/09` §5 item 3).

#### Addendum (2026-10-13, from the #61 CORS-method pass): the family claim rests on two
hosts, no `commoncore*` cell was ever matched, and none has ever varied `Origin`

**Why this is filed under F rather than in a letter of its own, recorded because the page has
a documented placement problem and the reason was missing.** Every letter A—Z is in use, so a
new `### ` heading would leave this page's own "N open plus M closed" sentence disagreeing
with its contents — which is the failure `docs/11`'s own addenda have already been written to repair
twice. ⚠ **Superseded 2026-10-16: the namespace continues past Z and two-letter headings now
count** — see the Amendment in "Why there is no area AA". Of the five open areas, **F is the only one whose subject is the CORS behaviour of an
AWS-API-Gateway-behind-CloudFront deployment**: its own text turns on "zero of 90 responses
carried `Access-Control-*`", which is the same question on the `clcloud.*` stage. The host
family differs and this addendum says so in every sentence that could be misread; the
**mechanism** does not, and that is what the successor is about. Filing it under a token-
gated row would have been worse: this needs no token.

**Derived from a cell nobody had run.** Before 2026-10-13 no **OPTIONS** request had ever
been sent to any `commoncore*` host, so two things were unaskable. One has an answer. **OBSERVED,
8 of 8 cells**, 2 hosts × {recorded path, certainly-absent path} × {`GET`, empty-body
`OPTIONS`}: `403` `MissingAuthenticationTokenException`, `ACAO`/`ACAM`/`ACAH` all `*`, no
`ACAC`, no `Allow`, no `Vary`, all 8 byte-identical once the per-request headers are
stripped ([findings-log/2026-10-13-cors-method/FINDINGS.md §3]). On this origin stack the CORS set is **not
method-conditional** — **and the bound is `non-2xx` only: every cell is a no-route `403`, so this says
nothing about a `2xx` on either method.** So **"emitted only on `OPTIONS`" is excluded for
this family**, and the corollary is the useful half: an `OPTIONS` response carrying `ACAO: *`
**here is not proof that a resource exists**, so `docs/09` §2's `GET 403 + OPTIONS 200` rule
needs the status beside the header, not the header alone (**no `clcloud.*` host was probed,
and `clcloud.*` emits no CORS at all on this error — `regression/hurl/04-deep-surface.hurl:182`, `:444` — so
nothing here transfers to that family**; F's own premise, that these gateways are not
browser-callable, is untouched).

**⚠ What this addendum does NOT claim, because its first version did and the log did not
support it.** Not "not path-conditional": **all 8 cells returned the same no-route envelope,
so nothing was ever matched and the path question is untested rather than answered.** The
path axis shows only that `ACAO` does not discriminate between a path a prior pass recorded
and one the gateway has never heard of ([findings-log/2026-10-13-cors-method/FINDINGS.md
§3.2]).

**What is missing, in three halves.** (a) **Breadth:** `commoncore-trials.minimed.com`
carries 1 of the six counter-examples and was **not** probed — three cells per host is 9 requests
against a cap of 8, and the full matrix is 12. That was a **trade**, not a rule: the fourth
cell per host is the only one that adds contrast, so 8 requests on 2 hosts buys a complete
square twice where 6 on 3 buys a pair and no square anywhere.
(b) **A matched cell.** No pass has yet sent a request to a `commoncore*` path that this
stage actually routes, so no claim about how the CORS set behaves on a *routed* response
here can be made at all. (c) **A dimension no pass has varied:** `Origin`. Area Z excluded
"ACAO appears only when an `Origin` header is sent" on `clcloud.*` route cells; on
`commoncore*` **no pass has ever sent one**, and this pass sent none deliberately, to match the
captures it follows. `Vary` is absent on all 8 cells — that is a caching directive and **no
emission mechanism is inferred from it**.

**Blocker:** not an idea and not a token for the two halves that are reachable — **8
requests**. (a) Four: the same square on the third host, `GET` and empty-body `OPTIONS` on
`/reports-broker/v1/ocl` and on `/reports-broker/v1/ocl-probe-absent`. **No "positive
control" is claimed here**: the first version of this addendum justified that phrase and
the verification round disproved it — on this stage the recorded path answers identically to the absent one, so
it is a second data point on the same envelope, not a control over it. (c) Four: one host,
two paths, each bare and each with `Origin: https://example.invalid` — a reserved name, so the value can
only be echoed or dropped, never dialled. `Origin` is a request header, so it adds no traffic
to a third party. (b) **Is not reachable and is not budgeted:** finding a *matched* cell needs
a `commoncore*` path this stage actually routes, and the only routes recorded there are the
token-gated report ones — already the blocked-table row *"Report bodies from `commoncore`"*. Naming that
is more useful than a request count that could not be spent.

**Closes when:** (a) the third host has a verdict on the square **and** (c) one host has a
verdict on the `Origin` axis. A verdict is the **status plus** the header set, never the
header alone, so a partial answer cannot read as a settled one. **A negative counts** on both,
and is the likely answer for (c), given the literal `*` in every cell recorded so far. (b)
closes when it joins the blocked table with a token named, or is retired as unanswerable from
outside — it does not close by another unauthenticated sweep.

**Assumptions (INFERRED):** that these two hosts are representative of the
`commoncore-trials.medtronic.com` / `commoncore.medtronic.com` family — **which is exactly
what half (a) tests, and is not assumed by this addendum's own claim**, since the claim is
stated per host. That the `*` is stage-level gateway configuration rather than a per-route
setting: it appears on a `MissingAuthenticationTokenException`, which is evidence about the
*stage*, but the mechanism remains unestablished, as `docs/09` §2 says. That half (b) is
token-blocked rather than merely unprobed: the reasoning is that the only `commoncore*` paths
on the record are report routes behind a clinician token — **INFERRED from the blocked-table row, not
measured**, and one probe of the namespace root would settle it or refute it. That an `Origin`
on a no-route error would be handled by the same code path as an `Origin` on a routed one —
**untested**, and the two are not interchangeable.

#### Addendum (2026-10-13, from swarm lane S3, issue #92): halves (a) and (c) close; half (b) stands

**What changed.** The #61 addendum above named three halves. Two were reachable
unauthenticated, and both are now closed
([findings-log/2026-10-13-s3-commoncore-origin-cors/FINDINGS.md]).
Half (a) — third host (`commoncore-trials.minimed.com`): the full square matches the
two #61 hosts byte-for-byte, same `MissingAuthenticationTokenException`,
`ACAO`/`ACAM`/`ACAH` all `*`, body digest `f249b63c…`. The no-route envelope is
stage-level on the `commoncore*` family, not host-specific. Half (c) — `Origin`
varied on every cell of one host: status, every `access-control-*` header, `Vary`,
`Allow`, and the body digest are unchanged; the gateway stamps per-request AWS
ids on every response and does not echo `Origin`, and `Vary: Origin` is absent on
all 12 cells. So `OPTIONS` + `ACAO: *` on this stage is still not proof of a
routed resource, and `*` is not an `Origin` echo
([findings-log/2026-10-13-s3-commoncore-origin-cors/FINDINGS.md §3, §4]).
Measured spacing floor 2.731 s (10 same-host gaps, 0 under 2.5 s).
12 of a 12 cap, GET + empty-body OPTIONS only, no POST.

**What is still missing.** Half (b) — a matched cell — is unchanged: it needs a
`commoncore*` path this stage actually routes, which on the record exists only
behind a clinician-scoped token, so it stays in the blocked table row
"Report bodies from `commoncore`". One probe of the namespace root would settle
it; this lane did not spend it.

**F's own count of open successor space is unchanged:** one blocked row remains,
and no new letter is minted (all A-Z are in use).

#### Addendum (2026-10-13, from area V): the shipped patient bundle names a timeline host that is not published

**Derived:** none of this was knowable before 2026-10-13 — area V re-fetched the patient
bundle and grepped it, and these four facts came out of that corpus rather than out of
the network [findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md].

**OBSERVED**, patient bundle `main.6595daf83bd6d4b1.js` (3,417,255 B, sha256
`0fb4fbd4…`, captured 2026-10-13, byte-identical on `carelink.minimed.eu` and
`carelink.minimed.com`):

- **`dialog-lite` is 0 hits in all five captured bodies.** The premise that the portal
  calls it is **not supported by the corpus** — a negative, not a refutation of the
  route.
- **`patient-timeline` is 5 hits and every one is an Angular component selector, not a
  URL** — `["app-patient-timeline"]` (byte 1718181),
  `"app-patient-timeline-filter-toolbar"` (1719243), two template calls (1963408,
  1963661) and one `selectors:` array (3340159). A grep on the bare name reports an
  integration that is not there: the `docs/09` §5 false-hit class, on the one token
  this area is specifically hunting.
- The bundle **does** carry `personal.patient.timeline.config` as a quoted literal and
  reads it (selector `Nt`, exported as `bQ`, 3 property reads), and a template reads
  **`.featureEnabled`** off it to choose between rendering the Patient-Timeline tab and
  not (byte 1966110). The timeline is therefore **config-gated in shipped code**, which
  is one step closer to a caller than "it must not be the browser".
- ⚠ The bundle **also names `personal.patient.timeline.host`** — 1 occurrence, and its
  constant `personalPatientTimelineHostURL` occurs **once**, so nothing reads it. The
  **published** key is `personal.patient.timeline.config.host` (`docs/04`, an AWS API
  Gateway answering 403). `personal.patient.timeline.host` is **not** in the 69-name
  list area W committed, i.e. **the bundle names a config key the public document does
  not publish.** Which of the two is real is **not** settled here.

**Blocker:** the shape of `personal.patient.timeline.config` has never been read. This
area asks "who calls `patient-timeline`", and the caller turns out to be gated on that
object's `featureEnabled` — while the object itself is nowhere in this repo's recorded
values and only its `.host` member is named. **It costs zero requests**: the whole
public config document is already downloaded by `regression/hurl/05-public-config.check.sh`,
so one `jq` on that body enumerates the object's full key set.

**Closes when:** `personal.patient.timeline.config` has its **full key set** recorded
from the live public config on all three deployments, and the bundle's two timeline-host
keys are reconciled against it — either the bundle's key is a stale name nothing reads
(half-evidenced now: its constant has zero readers in the eager bundle) or the vendor
publishes a second, unrecorded key. **A negative counts**: "the bundle names a key the
document does not publish, and nothing reads it" is a complete answer.

**Assumptions (INFERRED):** that the patient bundle fetched from `carelink.minimed.eu`
is what the shipped patient web app loads — its asset name is taken from that host's own
entry document in the same run, but no authenticated session confirms a logged-in user
receives it. And that a lazy chunk cannot read the timeline config: **only the eager main
bundle was swept**, the 211 lazy chunks were not (see the addendum to area K).

#### Addendum (2026-10-13, from area F): the timeline config is read, the stale key is confirmed, and the dedicated routes are not EU-only

**Area F stays open** — this addendum settles four of its addenda and leaves the
letter's own question ("who calls `patient-timeline`, and can a third-party client
reach it") untouched. Claim **#55**, 24 of a 26 cap, GET only
([source: findings-log/2026-10-13-area-f-timeline-config/FINDINGS.md]).

**Three of the four addendum deliverables are answered, two of them positively.**

1. **The blocker above is gone.** `personal.patient.timeline.config` is an object of
   **exactly two members, `featureEnabled` and `host`, the same member set on all three
   deployments** (`OBSERVED`). `featureEnabled` is boolean `true` everywhere; `host` is a
   deployment-specific `https` string carrying **three distinct digests**. Its **value is
   deliberately not published**. Both facts are now **pinned** — six assertions in
   `regression/hurl/05-public-config.check.sh`, **zero extra vendor requests**, since every
   body it reads is already fetched by that suite's area-E block.
2. **The two timeline-host keys are reconciled, and the open reading is closed.**
   `personal.patient.timeline.host` is **not a top-level key in any of the three bulk
   documents** and its per-key route 404s with 0 bytes on all three (`OBSERVED`, 3 of 3).
   So the document publishes **exactly one** timeline host, as `…timeline.config.host`, and
   the bundle's second name is the **stale key**. Area V's alternative — "the vendor
   publishes a second, unrecorded key" — is **refuted**, on a membership test against the
   document rather than a status code. The per-key 404 corroborates but cannot carry the
   claim: on this plane a null-valued key 404s identically to an absent one.
3. **The EU-only hypothesis for the dedicated routes is refuted.** Area E's addendum above
   expected "the two dedicated routes are EU-only" as the likely answer. **All three answer
   `200 application/json` on `.com` and `-trials`** (`OBSERVED`): `defaultCountry` (20 B,
   byte-identical across the two), `recaptcha/key` (58 B, **different** on each — consistent
   with the three region-specific keys `scripts/scrub-patterns.txt` already records), and
   `messages/en` (22 B, byte-identical). **A third read path exists on every deployment, not
   three of one.** `messages/en` returns **22 B where the recorded `.eu` value
   `{"messages": []}` is 16 B**, so its shape has changed; the content is **not claimed**,
   because bodies are transient and no reader should infer "empty" from a 200.
4. **The per-cell digests area E could not produce retrospectively now exist.**
   `cell-digests.tsv` in the log carries `sha256(canonical(parsed value))` and
   `sha256(canonical(resolved bulk subtree))` per cell — **digests, never values**. The
   projection of `…timeline.config` equals its own host's bulk subtree **3 of 3**, which is
   the re-derivable form of area E's otherwise log-only "0 mismatches" claim. Every digest is
   **type-asserted before it is hashed**, and a resolve that returns null writes
   `NULLRESOLVED` rather than the digest of `None` — `docs/09` §5 item 3.

**Also settled, and it is a trap: this key is a literal dotted name.** Splitting
`personal.patient.timeline.config` on `.` resolves to `null` on all three deployments while
the literal key resolves to an object, so a dotted-path walker would have hashed nothing
against nothing and reported agreement (`OBSERVED`, recorded deliberately as a control).

**And a fifth, negative result about the 404 content-type set:** **9 of 9** 404s in this
pass carried **no** `content-type` header at all — and, unlike areas W and E, this pass
probed the **namespace root level**, which no prior pass had, so that shape is observed
for the first time. ⚠ **A hypothesis this addendum briefly carried is withdrawn.** It
proposed that the discriminator is *the plausibility of the requested name* (an absurd
fabricated name returns `text/vnd.a`, a plausible unpublished name returns none).
**Falsified by a cell that sits beside it**: area E's trials **seq 127**,
`personal.linking.request.interval`, is a **real-key 404** against a **published** name
(69-name list, line 48) and carries **`application/vnd.nervana`** — exactly what the
plausibility reading predicts it would not. **Three values exist and no property of the
requested name separates them.** `docs/04`'s standing instruction not to discriminate on
it is confirmed, with a third independent reason [findings-log/2026-10-13-area-f-timeline-config/FINDINGS.md
"Deliverable 3"].

**Two corrections to this page's own premises, recorded rather than smoothed over.** The
claim and the pool brief both named **`/patient/configuration/`** as the bulk document; it is
the **per-key** namespace, and the bulk document is **`/patient/v2/configuration/public`**
(`05-public-config.check.sh` fetches exactly that). Used as written, deliverable 1 would have
returned a 404 and been recorded as "the key is not published" — a false negative produced by
the brief. And this page's line 178 describes `/patient/configuration/version` and the
`/patient/configuration/` root as "already tried and 404'd on EU"; **no committed record
contains either probe** — what the 2026-10-08 pass recorded 404 is the `/patient/v2/`
siblings, a different namespace. Both controls were therefore **measured per host** instead
of inherited, which is what made them usable.

#### Successor to area F — does the published `config.host` pointer name the gateway this repo probed?

**Known, labelled.** The object's full member set is recorded and pinned
(`OBSERVED`, [source: findings-log/2026-10-13-area-f-timeline-config/FINDINGS.md "Deliverable 1"]). The
`host` member is an `https` string of **79 / 76 / 76** characters on `.eu` / `.com` /
`-trials`, with **three distinct** sha256 digests (`OBSERVED`, same source). The value itself
is **not published** here and its content is **not claimed**. Separately, this repo records the
service's host shape as `…eu-central-1…/prod/patient-timeline` (EU) and
`…us-east-1…/prod/patient-timeline` (US and trials) (`OBSERVED`,
[source: findings-log/probe-2026-10-08/CROSS-REGION-CONFIG-FINDINGS.md]), which is how
[`07-admin-portal-and-reporting.md`](../07-admin-portal-and-reporting.md) attributes the
probed `patient-timeline` gateway to this config key.

**Missing, and why it matters.** The measured lengths and the recorded region names
**disagree**: EU is **three** characters longer than the other two deployments, while
`eu-central-1` and `us-east-1` differ by **two**. So either something other than the region
string differs between the EU and US pointers, or one of the two records is wrong.

⚠ **The reason this is not checkable from the log — corrected 2026-10-13.** Area F first
wrote that the value "has never been read". **That was false, and it was false against this
repo's own record**: the 2026-10-08 pass read it and published it **ellipsised**
([source: findings-log/probe-2026-10-08/CROSS-REGION-CONFIG-FINDINGS.md] — *"Every host
below was disclosed only by the config"*). The true obstacle is narrower and worth stating
precisely: **the committed record abbreviates exactly the segment the question turns on.** The
ellipsis sits where the host's region and API-Gateway id live, and the length discrepancy is
about that segment. So the disclosure is evidenced and the *arithmetic* is not re-derivable
from what is committed — which is a different defect from an unevidenced claim, and the one
actually worth someone's request budget.

**Blocker:** the un-abbreviated string is readable only **while a response body is in hand**,
and bodies are transient by design (`AGENTS.md` §7). It cannot be recovered after a sweep, and
it is one unauthenticated GET away — so the blocker is a harness, not a token or a budget:
**3 requests, 1 per patient deployment**, plus the recorded shapes already on disk.

**Closes when:** the string is read on all three deployments and either (a) its length
accounts for the discrepancy against the recorded shape, or (b) the discrepancy is explained
and the wrong record is corrected in place with the original kept visible. **A negative
counts and is the more likely answer** — "the pointer does not name the gateway this repo
probed" would be the more consequential result, and it closes this.

**A note on the value itself, and a deliberate non-decision.** Whether the un-abbreviated
`host` value may be published is **not settled here and not pre-committed**. Area F's first
draft of this successor promised publication conditional on a scrub-list check; that has been
**removed**, because deciding in advance whether a disclosure is publishable is a disclosure
decision, and it belongs to a human holding the value — not to a research pass writing a
placeholder. **What a reader should take from this row:** the question is answerable for
**3 requests**, the answer decides nothing about the vendor's behaviour, and whether the
answer becomes public is a separate call made by a person, with the value in hand and
`scripts/scrub-patterns.txt` in front of them.

**Assumptions (INFERRED):** that the 2026-10-08 shape record and the 2026-10-13 measurement
describe the same field — the 2026-10-08 pass may have read a different deployment's value, or
abbreviated in a way that dropped a character. Nothing above assumes the value is publishable.

#### Successor to area F — what is in `/patient/configuration/messages/{lang}` now?

#### Addendum (2026-10-14, swarm lane S2, issue #91) — this successor is **CLOSED**: the array is empty and the 6 bytes are formatting

**Recorded as a shape, not prose, and deliberately without the value.** `GET /patient/configuration/messages/en` answers `200 application/json`, **22 B**, one sha256 (`04868b50…`) **byte-identical on all three** patient deployments; the envelope member list is `["messages"]` and the array length is **0** on every one (`OBSERVED`, 6 of a 6 cap, controls first per host: [source: findings-log/2026-10-14-area-s2-messages-en/FINDINGS.md]; `results.jsonl` seq 2 / 4 / 6).

**The 16-vs-22 byte delta is a formatting difference on the same empty array** — the canonical, newline-free rendering of `{"messages":[]}` is **15 B** (`sha256 5e4ce7b3…`), so the 2026-10-08 note's "16 B" was a transcription of a differently-formatted rendering of an empty array, not a different value. That is the **negative** this successor asked for, and it is worth recording precisely because it means the 2026-10-08 record was about the wrong thing.

**The `INFERRED` assumption above is now tested rather than assumed:** `22` and `16` are comparable byte counts of the same envelope, and the array was empty all along. **No customer-facing copy is published** — an empty array has none, and the pass deliberately recorded shape only.

**What this does not settle.** Nothing about *why* the endpoint is empty on all three deployments (an i18n feature flag, a decommissioned path, or a build artefact is **not** established, and no claim is made). Area F's own question — who calls `patient-timeline`, and whether a third-party client can reach it — is untouched by this row.

**Successor, derived from this pass:** the **positive control** used here (`GET /patient/v2/configuration/public`, 24 479–31 698 B, **69 top-level keys** on all three) is the cheapest liveness oracle in the patient namespace, and it is not currently pinned anywhere. A drift sweep that reads the bulk document anyway could assert the key count per deployment at **zero extra requests**. Closes when that count is pinned for all three deployments; a negative (the count already drifts) counts. **Assumptions (INFERRED):** that the 69-key figure is stable rather than build-specific — area E measured the same 69-name vocabulary across deployments on 2026-10-13, so this is corroboration of an existing claim rather than a new one, and the successor's value is the *pin*, not the count.


**Known, labelled.** The route answers `200 application/json` on `.com` and `-trials`
(**22 B**, byte-identical by sha256 across the two) and was recorded `200` returning
`{"messages": []}` (**16 B**) on `.eu` in 2026-10-08 (`OBSERVED`,
[source: findings-log/2026-10-13-area-f-timeline-config/FINDINGS.md "Deliverable 3"];
[`CONFIG-NAMESPACE-DEEP.md`](../findings-log/probe-2026-10-08/recon/CONFIG-NAMESPACE-DEEP.md)
line 90). The live value's **content is not in the ledger**, because bodies are transient.

**Missing, and why it matters.** A **6-byte** difference between a recorded empty array and
what two deployments serve today is a change in an unauthenticated, client-facing i18n
endpoint. `docs/04`'s reader currently cannot tell whether a client can rely on this route
being empty. **It is also the cheapest remaining question in area F** — the bytes are
already known, only the value is not.

**Blocker:** the value is readable only while a body is in hand. **3 requests**, 1 per
deployment, or 1 if the `.com` byte-identity with trials is trusted.

**Closes when:** the response is recorded as a **shape** (member list and array length) rather
than as prose — and if the array is non-empty, **its size and the shape of one entry, never a
translated string**, since this is customer-facing copy. **A negative counts**: "the array is
still empty and the 6 bytes are elsewhere in the envelope" closes it, and is worth recording
precisely because it would mean the recorded 2026-10-08 note is about the wrong thing.

**Assumptions (INFERRED):** that `22` and `16` are comparable byte counts of the same
envelope — the 2026-10-08 record is a transcription in prose, not a measured
`content-length`, so it may have counted a differently-formatted rendering of the same empty
array. **That assumption is the first thing to test**, and a `content-length` header settles
it without reading the body.

#### Addendum (2026-10-13, from `pool-f-config-host`): successor evidence for the published pointer and `messages/en`

**Derived from 6 GETs across the three patient deployments, unauthenticated, cap 6/6,
`results.jsonl` in `findings-log/2026-10-13-pool-f-config-host/`.**

- **Successor 1 (pointer naming).** `personal.patient.timeline.config` is still a
  two-member object (`featureEnabled`, `host`) with the same member set on all three
  deployments; `featureEnabled` boolean `true` everywhere. The `host` member remains
  an `https` string of **79 / 76 / 76** characters with **three distinct digests**
  (`f81e6648…` / `24ee5564…` / `988acbd7…`), **unchanged** since the
  2026-10-13 area-F pass. In-process shape classification shows it is an AWS
  API Gateway host (`.execute-api.`, 10-character gateway id, ending
  `/prod/patient-timeline`) whose region segment is `eu-central-1` on `.eu` and
  `us-east-1` on `.com` and `-trials`. The measured 3-character length delta
  (`79 − 76`) is exactly the difference between `eu-central-1` (13) and
  `us-east-1` (10), leaving no unexplained characters. So the pointer is
  **consistent with naming the gateway this repo probed**; the id segment was
  not compared (it is infrastructure, not published), so this is strong
  consistency rather than proof. **Raw `host` value not published.**

  **Correction (2026-10-14, from lane S1, issue #90).** The id segment *was*
  compared on all three deployments by hashing it while the bulk document was in
  hand, without publishing it: `bfda4356…` (`.eu`) / `30a035af…` (`.com`) /
  `f11b68e5…` (`.trials`). Each equals the SHA-256 of the 10-character
  gateway id published for the same deployment's `patient-timeline` gateway in
  [`findings-log/2026-10-12-published-pointers/enumeration-scrubbed.txt`](../findings-log/2026-10-12-published-pointers/enumeration-scrubbed.txt)
  lines 121 / 187 / 245, so the 2026-10-13 “strong consistency rather than
  proof” sentence is superseded: the pointer carries the *same gateway id* as
  the probed gateway, not merely the same shape. It still names a
  *per-deployment* gateway, not one shared id. See
  [`findings-log/2026-10-14-s1-config-host-pointer/FINDINGS.md`](../findings-log/2026-10-14-s1-config-host-pointer/FINDINGS.md)
  §Deliverable 1. Nothing here makes F's caller/reachability sub-question any
  less open.
- **Successor 2 (`messages/en`).** All three deployments answer `200`,
  `application/json`, 22 bytes, digest `04868b50…` (byte-identical). Envelope
  member list is `["messages"]`; the array length is **0** on all three. The
  16-vs-22-byte difference against the 2026-10-08 record is a formatting
  difference on the same empty array.
- Neither successor closes area F: the caller / reachability question for
  `patient-timeline` is untouched; a third-party client's ability to reach it is
  not settled by either of the above.
- F remains **open**; area count unchanged.


#### Addendum (2026-10-13, from `area-f-dedicated-routes`): independent controls-first re-derivation of the dedicated routes on `.com` and `-trials`

Area F's dedicated-route half (Deliverable 3 of the 2026-10-13 pass) stands, but the
controls behind it had not been re-issued from a clean baseline after the dispatch: both
controls turn out to reproduce byte-for-byte. This pass re-issues them, controls first per
host, on the two remaining patient hosts.

**Derived from 10 GETs (2 controls + 3 routes × 2 hosts), cap 14, `results.jsonl` in
`findings-log/2026-10-13-area-f-dedicated-routes/`.**

- **Controls.** `/patient/configuration/version` and `/patient/configuration/` (root) both
  404 with 0 bytes and no `content-type` on both hosts — the same shape the earlier pass
  recorded.
- **Routes.** All three answer `200 application/json` with the earlier digests:
  `defaultCountry` 20 B (`a8c04033…`), `recaptcha/key` 58 B (differs by host,
  `2018cee4…` com vs `a3e59c56…` trials), `messages/en` 22 B (`04868b50…`), with the
  byte-identical split preserved across `.com` and `-trials` for the first and third.
- **No `content-type` change, no new 404 shape, and no contradiction of the earlier
  record.** Area F's substantive conclusion (a third read path lives on every deployment)
  stands unamended. ⚠ **CORRECTED 2026-10-14 (area S independence audit): the word *corroborated*
  is withdrawn** — `AGENTS.md` §2.1 requires ≥2 independent sources and Area F and this pass
  are both this repository, so the count is **1**
  [findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §3 row 29].
- `EU` is not re-probed; its record stays cited from the earlier pass.

Area F remains open: neither the caller nor the reachability question for
`patient-timeline` moves, and this pass claims no closure. Successors 1 and 2 above stand.
Area count unchanged.

#### Closing addendum (2026-10-14, pool worker F, issue #123): the caller question closes NEGATIVE, and the cause half stays blocked

**Derived from** 17 GETs across 7 hosts, **17 of a 40 cap**, GET only, ≥2.5 s same-host,
**controls first on every host**, `results.jsonl` in
`findings-log/2026-10-14-pool-f-timeline-caller/` ([FINDINGS.md](../findings-log/2026-10-14-pool-f-timeline-caller/FINDINGS.md)).
Every addendum above is preserved above, unedited.

**1. The letter's naming half: closed NEGATIVE, and structurally so.** Both **portal**
builds were re-fetched on their content-hashed asset names and both reproduce their
pinned anchors in full (`2a7fa8e7af519c2b…` 3 397 615 B; `a054555a0f22176e…`
3 410 666 B), so the corpus is the corpus. In **both** bodies these are **0**:
`patient-timeline`, `dialog-lite`, `app-patient-timeline`, `patientTimeline`, both
`personal.patient.timeline.*` spellings, `execute-api`, `prodous`, `/patient/`,
`clcloud`, `carelink.minimed` — and **each of the five 10-character gateway ids**
(`OBSERVED`). The reason is larger than the absence, and it settles the "look for a
server-side proxy in the portal bundle" half of the letter: **`personal.` is 4 hits
per build, and not one of the eight is a key of the 69-name patient document** (the
four literals are the same in each build; the byte offsets differ), while `hcp/patients` is 42 and
`hcp/configuration/public/` 15 — **neither build reads the patient configuration
document at all**, so the pointer is unreachable from that code and no proxy can exist
there to follow it. Counting **per build**, as `grep-out.txt` does: the `m2m` hit the
letter proposed is **1 in each build** (2 across both) and it falls in the **middle** of
`cum2me`, inside a leaked-password list; `baseUrl` is **2 in each build** (4 across both) and
every one is inside an embedded Pusher SDK, not a CareLink base (`OBSERVED`).

**2. The false-hit class, quantified — this is the pass's most reusable number.**
`timeline` scores **196** (66 + 126 + 4, 74 signatures) against `patient-timeline`'s
**0**, and all 196 are GSAP animation internals, Pusher SDK internals, Medtronic's own
snapshot-timelines **report** service (`hcp/reports/getSnapshotTimelinesRange`,
`TIMELINE_RANGE`), two leaked-password words, or one analytics label. Counting rule for
the census is in the log §6.5; a right-context pattern returns **189** and that figure
is a defect of the pattern, not a count.

**3. The letter's reachability half: closed NEGATIVE for GET, unauthenticated.**
The **`BLOCK 7` cells that had never run** ([`AWS-GATEWAYS.md`](../../findings-log/probe-2026-10-08/recon/AWS-GATEWAYS.md):240-242) ran: `v1/events` on
all three deployments, `logbook` on one, plus the `v1` prefix root. **All 11 of 11
`patient-timeline` cells** answer `403 MissingAuthenticationTokenException`, 42 B, one
digest `f249b63cb2fcb66b47e86f906c98f8fd912e82dd035b4e53d7e72fc1960cfd16` — which
reproduces this repo's published `f249b63cb2fc` **in full**, byte-identically, with the
certainly-absent control indistinguishable from every plausible path. Under Oracle A
that is **no matching GET route** on any of the three deployments. **Zero 404s in 17
requests** on both families, which observes the "404 is not in this vocabulary" clause
on this family directly instead of by analogy from `clcloud.*`. `dialog-lite` 500s on
all 4 cells with **one** body digest (`660f19c0…`, 36 B, **new** — the 2026-10-10 pass
recorded the size and no digest), and because the certainly-absent control is
byte-identical to the published root on both regions, **the 500 cannot discriminate the
path** — it is the catch-all's signature, exactly as recorded. Zero of 15 gateway
responses carry any `Access-Control-*`, and the header set is still the same six keys,
so this letter's "neither is browser-callable" premise is re-observed, not re-derived.

**4. What does NOT close, stated before the verdict rather than after.** **Which of the
three readings explains the `403`s — no routes deployed / routes for other verbs only /
the live stage is not `prod` — is unchanged and still blocked**, because separating them
needs an authentication attempt, which `AGENTS.md` §8 and §11 exclude. Four more cells
went into that dead end and did not move it; `docs/10` §1 carries the row and this
addendum does not supersede it. Also unchanged: *why* `dialog-lite` raises, and whether
the raw `…timeline.config.host` value is publishable — **a disclosure judgement for a
maintainer holding the value, not pre-committed here.** `docs/10` §1 gains a row for the
client question that survives this closure.

**5. One scope limit that travels with the negative.** Three builds exist and **only the
patient build has ever named the timeline at all** — and there every hit is an Angular
component selector, with `.featureEnabled` read for rendering and the gateway-host
sibling read by nothing (area V, 2026-10-13; `carelink.minimed.eu` is outside #123's
host set, so that record is **cited, not reproduced**). The negative's honest scope is
*no web caller in any of the three builds this repo has read* (**INFERRED**), which is a
claim about the corpus and not about every client the vendor ships.

**6. What was pinned, and what deliberately was not.** One `check` site in
`regression/hurl/05-public-config.check.sh`: the **EU** bulk document's
`keys | length` = 69, at **zero extra vendor requests** because that body is already
fetched at the top of the suite. `.com` and `-trials` already carried it; EU was the
missing third. **No `regression/hurl/` pin for the gateway cells** — the
`execute-api.*` hosts are in no suite, and adding them would widen the weekly drift
sweep's ~80-request vendor budget from a research pass (area M's log records the same
decision and the same reasoning). It pins the **count, not the set**.

**Measured spacing floor 2.239 s** on the millisecond `t_sent` series (**1** of 10 gaps
under the declared 2.5 s, **0** under the `>=2 s` floor) with **one negative duration**
— seq 9's `t_done` is 552 ms before its `t_sent`, the known corrupt-`t0` class of
`docs/09` §4, **no cause asserted**. The kernel body-mtime oracle puts the floor at
**2.866 s with 0 gaps under 2.5 s**, so no gap was actually short; that oracle is **not
re-derivable from a clean clone** (git does not preserve mtimes, bodies are transient),
and the load-bearing figure is the `t_sent` series, which reproduces from
`results.jsonl` alone.

#### Successor to area F — 1: the portal **lazy-chunk** corpus, the one place a caller could still be hiding

**Derived from what this session actually saw.** The two eager main bundles are now
swept clean — every service-identifying literal, including all five gateway ids, is **0**
in both, and neither build even contains the `app-patient-timeline` component selector the
patient build carries 5 times. So a caller inside a portal build, if one exists, is **not
in the eager main**. The place that leaves is the **lazy-chunk corpus of those two
builds**, which has never been swept for these tokens: area K's 211 chunks are the
**patient** corpus, and the 224 portal chunks are a different set
([area K addendum](#k-the-chunk-corpus-for-real-this-time)).

**Blocker:** **224 chunk requests**, which exceeds any single area's cap in this repo,
and the chunk corpus is not committed — so it is a **multi-pass, hash-ordered** job, not
a session. It also needs no new candidate list: the literal set already exists, gated,
in [`grep.sh`](../findings-log/2026-10-14-pool-f-timeline-caller/grep.sh).

**Closes when:** every chunk of **both** portal builds is hashed and swept with that
token list, both anchor gates and both named method gates applied per build, and the
result recorded **per build** — not as a pooled total, because the pooled form is what
let area E's per-deployment split and area W's deployment-specific 404 content-types go
unrecorded twice. **A negative (0 hits across all 224) counts** and is the likely answer.

**Assumptions (INFERRED):** that a timeline caller, if present in a portal build, lives
in a **lazy chunk** rather than in the eager main. That is **not** a general claim about
where callers live — it is forced by the fact that the eager main is now swept clean, so
this is the only place left in this corpus. **INFERRED, assumption stated:** that the two
portal builds share one chunk corpus rather than two; area A and area G recorded the
builds' eager assets and their `runtime.*`/`polyfills.*` names differ, so the chunk list
must be read from **each** build's own entry document rather than merged.

##### Result (2026-10-15, pool lane A, issue #131) — **the clinic build is closed; the support build is 16 cells and named**

**A negative, on the corpus, per build — never pooled.**

| build | cells swept | verdict |
|---|---:|---|
| **clinic `pow`** | **225 of 225** — complete | **0** on every service-identifying token: `patient-timeline`, `dialog-lite`, `app-patient-timeline`, `patientTimeline`, both `personal.patient.timeline.*` spellings, `prodous`, `/patient/`, `hcp/configuration/public/`, `execute-api`, `clcloud`, `carelink.minimed`, `baseUrl`, `m2m`, and all five gateway ids. **Area F's scoped negative is now unqualified for this build's lazy corpus.** |
| **support `cua`** | **16 of 225** — open | the same **0** on all of them, over 4 build-distinctive cells + 12 bridge cells |

Four tokens score and **all four are code, not pointers**: `Timeline` (104 clinic +
4 support) and `timeline` (44) are Angular state properties, service method names and
CSS classes (`allTimelinePeriod`, `getSnapshotTimelinesRange`, `[1,"timeline-chart"]`);
`personal.` (23 + 14) is i18n translation keys (`patient.invite.to.personal.message`) —
which is why `personal.patient.timeline.config` is **0** while the prefix scores;
`hcp/patients` (1 + 1) is one real call, `POST hcp/patients/checkPhoneNumber`, at the
**identical byte offset in both builds**. ⚠ **Every count on this line is
re-derivable from the committed ledger; every *byte offset* and quoted string is
not** — the response bodies were transient and are gone, so those reads are OBSERVED
as made and unverifiable now. The counts are what a later reader can check; the
offsets are what the pass read. [caveat applies to this paragraph's offsets and
quoted fragments; §1b carries the rule] Case-sensitivity control: in the busiest
chunk `Timeline`=84 / `timeline`=44 / `TIMELINE`=**0**. `m2m` — the token area F included
*expecting* a false hit — is **0** across all 240 chunk bodies. Both anchor gates pass
(`2a7fa8e7…` 3 397 615 B; `a054555a…` 3 410 666 B) and both method gates fire
(`hcp/configuration/public/`=15, `hcp/patients`=42 on each main bundle). 0 of 240 sweep
cells returned the 5 518 B SPA shell. **252 of a 260 cap, GET only**, measured in the log.
[source: findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §3, §5, §8b]

**The block's own INFERRED assumption is now answered — and the answer is "not
quite".** The two builds **do not** share one corpus and **are not two unrelated
ones**: they expose **the same 225 chunk ids**, **221** of them carrying an identical
content hash, the **4** that differ differing by **exactly five bytes** — the webpack
module id `37254` on clinic and `21981` on support, same five bytes in all four. The
4 pairs' token censuses are identical, so those 4 cells carry no content difference
between the builds. **12 of 12** sampled shared-hash cells fetched from the two
different hosts came back **byte-identical** — OBSERVED for those 12, and the
generalisation to the other 209 is **INFERRED** on one sample.
⚠ **What a reader can check, per claim:** the "exactly five bytes" rests on a body
comparison this repository does not retain (bodies are transient, `AGENTS.md` §7), so
**its exhaustiveness is not re-derivable from a clean clone**; what *is* re-derivable is
that each pair has equal `body_bytes` and different `body_sha256`, and that
`prefix + 5 + suffix` equals the body length exactly in all four. The log names every
such claim individually and ships a zero-request script for the checkable half
(§1b).
[source: findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §7, §8b]

**⚠ The limit that travels with this negative, and it is measured, not asserted.**
**A zero on a path-literal token list is a statement about literals, not about
reachability.** Clinic chunk `9481.6977c1a7bd7461f8.js` scores **0 on all 24 tokens**
— a count a later reader **can** re-derive from the ledger — and still calls the
config namespace twice: `getLogBookConfig(){return this.http.get($.C40)`
at byte 6 756 and `$.C40` at 6 798, with `hcp/configuration/public/` **absent** from
that body. ⚠ **Those two offsets and the quoted source are OBSERVED as read and are
not re-derivable from a clean clone** — the bodies are gone (§1b). The *scores* are
verifiable; the *offsets* are the pass's own reading of bytes this repository does
not retain. The point the offsets were read for does not depend on their exact
positions: what matters is that a chunk scoring 0 on every token makes a live call
into a namespace it does not spell.
The route literals live in the eager main bundle; the lazy chunk reaches
them through an imported constant. So `hcp/configuration/public/` = 0 in the lazy
corpus reads as *"the lazy corpus adds no new route literals"*, **not** as *"the lazy
corpus does not read the configuration namespace"* — and the same bound applies with
more force to every service-identifying token reading 0. The `carelink.medtronic.*`
and `carelink-support.medtronic.com` deployments were **not** probed: they serve the
same builds, but that is a claim about the bundles, and nothing here tested their
**chunk** URLs.
[source: findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §5d, §8]

**A discrepancy between this block and the claim, recorded rather than papered over.**
The block and issue #131 both name `carelinkhp.minimed.com` as the support host. **That
host is NXDOMAIN** — area A closed with "there is no `.com` `carelinkhp` variant: all
five `carelinkhp*.minimed.{eu,com}` names outside the baseline are NXDOMAIN" — and the
support build's own host is the one the pinned suite already reads. The pass used
`carelink-support.medtronic.eu` and named the swap in its log.
[source: findings-log/2026-10-12-area-a-clinic-portal-region/FINDINGS.md; `regression/hurl/05-public-config.check.sh:329–330`]

**⚠ And the denominator this repo already published for this corpus is 224 — it is
225 minus one.** `docs/10`'s config-pointer row and this page's own text (found by
`git show ab28f58:docs/11-suggested-research-areas.md | grep -nF '224 lazy chunks are mined for endpoints and field names'`,
**1 hit**, anchored to the `ab28f58` object (line 1254) so the answer cannot drift as this
page is edited) both say "224 chunks".

Run *in-tree*, the same search matches more than the target — **and the in-tree count is
deliberately not published as a number.** This paragraph itself quotes the pattern (in the
command above and in the table below), so the in-tree count is a function of the text
describing it and changes with every edit here; publishing one would be false after the
next commit, which is the very defect this passage documents. The merge-base form above is
fixed at 1; run the in-tree grep yourself if you need the current figure.

| site | what it is | how to resolve it | merge-base |
|---|---|---|---|
| this page, first command slot | self-quote #1 | `grep -nF '224 lazy chunks are mined for endpoints and field names' docs/11-suggested-research-areas.md` | — (not present at ab28f58) |
| this page, second command slot | self-quote #2 | same grep | — (not present at ab28f58) |
| the pre-existing 224 sentence | target prose (section K) | `git show ab28f58:docs/11-… \| grep -nF '224 lazy chunks are mined…'` | 1254 |

**The pattern is the
longer one on purpose, but lengthening does not make the in-tree count stable:** this page
quotes the pattern in its own command slots and its own table, so the in-tree count tracks
this text. The fix that works, and the one the table below records, is the merge-base
qualification `git show ab28f58:…`, whose result set cannot see this pass's own text. The 2026-10-08 record those came from is explicit:
the
runtime holds a **225-entry** map, it built filenames as `<id>.<hash>.js` — the **id**
form — and *"**224 fetched. One entry returned the SPA fallback**"*. The entry it lost
is the one whose id form is not the name `f.u` emits: id **2076**, which `f.u` maps to
`common` (this ledger, OBSERVED on **both** builds — `2076.<hash>.js` → 200 `text/html`
5518 B, `common.<hash>.js` → 200 `application/javascript`). This pass requested the
**emitted** names and got **225 of 225** with **0** fallbacks. **Use 225.** Which entry
the 2026-10-08 run lost is **INFERRED** — that record says "one entry" and does not name
it — and `docs/10` is not this pass's lane to correct, so it is carried as successor §1c.
[source: findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §8a]

#### Successor to area F — 1a: the support build's **209 unswept** chunks — the one place the negative can still be wrong

**Derived from the pass above, not from a topic.** The clinic corpus is closed; the
support corpus was swept to **16 of its 225 cells** because 225 + 225 exceeds any cap
in this repo. The remainder is not "the rest of the corpus" in the abstract — it is a
specific, enumerated set: every support-host cell for the **221 shared-hash ids** except
the **12** already drawn at stride 18, i.e. **209 cells**, all on one host.

**Blocker:** **209 requests** on `carelink-support.medtronic.eu` at 2.5 s (≈ 9 min), and
nothing else. **Zero requests to plan it and zero to resume it:** `chunk-map.tsv` is
committed, `probe.sh` reads the ledger's highest `seq` and continues at 253, and
`plan-cells.py` regenerates the cell list. **The two anchor gates do not need re-sending**
— they were sent on this build in the same ledger and passed.

**Closes when:** the remaining **209** support cells are fetched, discriminated on
content-type, and swept with the same 24 tokens — and the bridge sample grows from
**12 of 221** to **221 of 221**, which converts §6a's **INFERRED** content-identity
step into an **OBSERVED** one. **Either outcome counts:** if the 209 are byte-identical
to their clinic counterparts the support negative closes by arithmetic *and* by fetch;
if any one of them is not, this repo has a content-difference-without-contenthash case
and the support negative needs re-stating. **A negative counts.**

**Assumptions (INFERRED):** that the support host serves its 225 chunk URLs at all.
Nothing in this repository has ever fetched one — this pass fetched **16** and all 16
answered `application/javascript`. The other 209 rest on the support runtime naming
them, and a name in a document is not a served file (`AGENTS.md` §6 item 2). That is
the whole reason the remainder is a successor and not a footnote.

**Duplicate test, run and recorded** (`CONTRIBUTING-research.md:195-200`, "grep both
first"). Commands and hit counts, at head:

| where | command | hits | verdict |
|---|---|---:|---|
| `docs/10` §1 | `grep -ciE '209 cells\|209 chunk\|unswept' docs/10-open-questions.md` | **0** | not there |
| `docs/10` §1, wider | `grep -ciE 'portal .*chunk' docs/10-open-questions.md` | 4 | all incidental — lines 61 (false-hit word list), 63 (config-pointer row), 83 (CHUNK-CORPUS citation), 92 (chunk identifier in a deployment row) |
| Closed table | `awk '/^## Closed areas/,0' docs/11-suggested-research-areas.md \| grep -ciE -e '\b209\b' -e unswept` | **0** | not closed |
| this page | `grep -n '\b209\b' docs/11-suggested-research-areas.md` | **0 at `origin/main`** — every hit lands inside this pass's inserted block, none in the pre-existing text (1 in the Result paragraph above, the rest in successor 1a). The **head count is not published**: it moves with every edit above the block; run the grep yourself. It is **inherently unstable** — delete the block (or the finding) and the count returns to its pre-pass 0 — so it is recorded as a property ("every hit is inside this pass's own text"), not as a fixed number | not a duplicate of itself |

**Non-duplicate, recorded.** ⚠ One related hit **is** a real staleness and is **not**
this successor: `docs/10`'s config-pointer row still reads *"The one thing a web sweep
could still add is the portal lazy-chunk corpus (**224 chunks**, never swept for these
tokens)"*. **224 is the wrong denominator** — it is 225 minus the one entry lost to
the `f.u` id-vs-name form, and the pass that swept 224 said so and left the fallback
unexplained ([findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §8a]). That row
now points at a corpus this pass swept, so it needs restating; **`docs/10` is not this
pass's lane to edit** and the correction is named in §1c below.

#### Successor to area F — 1b: the `$.C40` mechanism — **how many of this repo's "0 hits" sentences are negatives over literals?**

**Derived from the demonstration in §5d, which is the transferable part.** One chunk in
the corpus just closed scores 0 on every token and makes two live calls to the
configuration namespace through an **imported webpack constant** whose literal lives in
a different file. That is a *mechanism*, not an anecdote, and it applies to any negative
in this repository that was produced by grepping for path literals: area F's two
portal bundles, area P's `system.logbook.entry.validation.config` literal (which area K
later found **has** a consumer, in lazy chunk 9481 — "no adjacent field definition" was
true and the conclusion drawn from it was not), area V's `NGP`/`guardian` dictionary
noise, this pass's own `hcp/configuration/public/` = 0.

**Blocker:** **zero requests**, and the first half needs none at all. The eager main
bundles already name their route literals (15 `hcp/configuration/public/` occurrences
per bundle); what is missing is the **reverse index** from each lazy chunk back to the
constants it reads. Countable offline from a corpus that has to be fetched once anyway,
and the 225 chunk bodies are re-fetchable from the committed `chunk-map.tsv`.

**Closes when:** every "0 hits in N chunks/bundles" sentence in `docs/` is either (a)
carries a `Content-Type` and anchor gate, **and** (b) says whether the corpus it swept
carries route **literals** or route **call sites** — and the ones that conflate the two
are corrected with the original wording preserved. **A negative (every sentence already
distinguishes them) counts.** The second half — do the `docs/` claims distinguish them —
is a counting-rule check over committed text, no requests.

**Assumptions (INFERRED):** that a lazy chunk reaches a service either by carrying a
literal, by reading an imported constant, or by assembling the URL at run time from
config — and that the third of those is rare. **The third is not tested and is not
claimed**; it is named because it is the residual that no corpus sweep of any size can
reach, and a reader deserves to know it is still there after 225 chunks read clean.

**The second half is now concrete, and it is a rule about what a corpus pass must
commit.** Verification of the pass above showed the failure this section is about: its
per-hit **byte offsets** and quoted minified source — and the exhaustiveness of its
"exactly five bytes" — are **not re-derivable from a clean clone**, because the bodies
were transient (`AGENTS.md` §7) and were written to a `mktemp -d` that no longer exists.
The *counts* are re-derivable and a stranger can check them; **the reads behind the
counts cannot be checked at all.** That is a gap between what a pass asserts and what a
later reader can verify, and it is cheap to close on the next sweep:

> **A corpus pass commits a per-cell evidence index at capture time** — the offset list
> plus a ~160-byte excerpt for every non-zero hit, and a fixed-width window around each
> distinct-pair divergence. Roughly 30 KB for this corpus, no vendor secret, and it makes
> the literal-vs-code reads and the byte-difference claims checkable from a clone.

The pass above cannot be back-filled without re-fetching 240 bodies, which would break
its closed request accounting; its log names every affected claim individually instead
([source: findings-log/2026-10-15-area-f1-portal-chunks/FINDINGS.md §8b]), and ships a
zero-request `verify-derivable.py` that machine-checks the half that *is* checkable.
**Closing this means the next corpus pass writes the index while the bodies are on disk.**

#### Successor to area F — 1c: the **224** two pages still publish for a **225**-chunk corpus

**Derived from the pass above, and it is a denominator, not a topic.** `docs/10`'s
config-pointer row and this page's own text (`git show ab28f58:docs/11-suggested-research-areas.md
| grep -nF '224 lazy chunks are mined for endpoints and field names'`, **1 hit at
merge-base `ab28f58`, line 1254** — the in-tree count is not published (this page quotes
the command, so the count tracks it; see the note above)) both say the portal lazy-chunk
corpus is **224** chunks. **The count is pinned to merge-base so this passage cannot be
counted into it.** The 2026-10-08 record
that number came from is explicit about
why:
*"holds a 225-entry webpack chunk map … so the filenames are `<id>.<hash>.js`"* and
*"**224 fetched. One entry returned the SPA fallback**"* — it built URLs in the **id**
form, and the one entry whose id form is not the name `f.u` emits is id **2076**, which
`f.u` maps to `common`. This pass re-derived both builds' `f.u`, requested the emitted
names, and got **225 of 225** with **0** fallbacks.

**Blocker:** **zero requests.** Both figures are already in committed text; the question
is which is right, and the arithmetic answers it. **Attribution of the lost entry to
2076 is INFERRED, not tested** — the 2026-10-08 record says "one entry" and does not
name it.

**Closes when:** `docs/10`'s row and this page's own "224 lazy chunks" sentence both read
**225**, with the 224 named as the id-form count and the `f.u` substitution named as the
cause; and area K's §8 successor — *"the 224-chunk clinic sweep had 'One entry returned
the SPA fallback' — never explained"* — is answered by that same sentence. **A negative
counts.**

**Assumptions (INFERRED):** that the unnamed fallback entry is id 2076 rather than a
fetch error, resting on three OBSERVED facts (the id form answers the 5 518 B shell and
the `common` form answers `application/javascript`, on **both** builds — this ledger,
seq 4/5/11/12 — plus `f.u` naming `common` for 2076 and no other id) **and** that
assumption. **Not claimed.**

#### Successor to area F — 2: the new pin's stated limit — the 69-key **count** is not the **set**

**Derived from the pin this pass added.** `regression/hurl/05-public-config.check.sh` now
asserts `keys | length` = 69 on all **three** patient deployments, which completes the
third copy the claim asked for. What it deliberately does **not** do is pin the key
**set**: a deployment that swapped one key for another would keep 69 and pass. Area E
proved the sets identical on 2026-10-13 from its own sweep, and that proof is
**log-level and not re-derivable from a clean clone**, because the response bodies were
transient by design.

**Blocker:** none for the artefact, **zero requests, for the next sweep that is reading
the bulk document anyway.** The bodies are already on disk inside
`05-public-config.check.sh` at the point the three key-count checks run, so a committed
`keys.tsv` — the **sorted key list** per deployment, which is a *vocabulary* and not a
value — can be emitted from the same parse with **no additional request** and no value
disclosure. Area E's `findings-log/2026-10-13-area-w-per-key/keys.txt` is the EU list and
it **already exists**, so the EU row needs nothing new; only `.com` and `-trials` do.

**Closes when:** the suite emits a sorted per-deployment key list alongside the count, or
the prose says plainly that the count is a count and the set claim is log-only. **Either
counts as closed.**

**Assumptions (INFERRED):** none beyond the quoted addenda — this is arithmetic about a
file this repo controls, and the only judgement is whether a *vocabulary* is publishable
when the *values* are held back, which this row does not pre-decide.

#### Addendum (2026-10-15, from pool worker F, issue #123, round 13) — successor: a `^`-anchored scrub pattern cannot work in the gate's diff path

**Derived from this pass, not from a topic**, and **it is a gate finding rather than a
research one**, which is why it is a successor and not a fix.

**What is missing.** `scripts/research-gate.sh:108` builds its **diff-mode** subject text
with a `git diff -U0 | grep '^+' | grep -v '^+++'` construction, which **keeps the
leading plus**. Every line the gate greps on that path therefore begins with `+`, so **a
`^`-anchored pattern can never reach its token.** Measured on the one anchored net in the
list:

| control placed… | `grep -cEi` against the reCAPTCHA pattern |
|---|---:|
| bare, at line start | **1** |
| mid-line | **0** |
| **at line start behind a leading `+` — diff mode** | **0** |

**Which nets, exactly.** `reCAPTCHA site keys` is the **only** `^`-anchored pattern in
`scripts/scrub-patterns.txt` — 1 anchored of 10, checked with the gate's own
`IFS='|' read` parsing. The other nine are unanchored. **CI runs bare
`./scripts/research-gate.sh` — diff mode — on every pull request**
([`research-gate.yml`](../../.github/workflows/research-gate.yml):43-44), with `--all`
running only on push to `main` (`:47`). **So the net is dead on the path every PR is
checked by and live only on the post-merge path.**

**The distinction that is easy to get wrong, recorded because it is the useful part.**
`machine-specific paths|(^|[^a-z])/[hH]ome/…` **does** fire behind a `+`, because
`[^a-z]` matches the plus. **⚠ Corrected 2026-10-15 (area D, #134): this addendum stated that as a two-way
division — anchored at `^` versus has an alternative accepting any non-letter — and it
is not a partition.** The right-hand side is satisfied by **1 of the 10** patterns; the
other eight are unanchored *and* carry no such alternative, and are live anyway. The
rule is **one-directional**: **a net is dead behind `+` iff every alternative is
`^`-anchored.** Carrying a non-letter alternative is one *sufficient* way to satisfy
that, not a necessary one. The mechanism above is unchanged and survives the correction
— it is the partition that was wrong, and all ten patterns are re-classified against the
one-directional rule in [findings-log/2026-10-15-gate-scrub-diffmode/FINDINGS.md §3b].
**The pattern list records which is which for none of its ten entries.**

**Blocker:** **both** available repairs touch the gate's own machinery — strip the `+` at
`research-gate.sh:108`, or rewrite the pattern to tolerate a leading `+` — and `docs/09`
§4 records that widening or altering a check **in the same PR the check passed** is a
maintainer decision, not a research pass's. **Neither is attempted here.**

**Closes when:** either the `+` is stripped from the diff-mode subject lines, **or**
`scripts/scrub-patterns.txt` records per pattern whether it survives a leading `+` —
**and a control exists for each of the ten that proves the answer**, because a net whose
liveness is unstated is a net whose liveness nobody notices has stopped.

**Assumptions (INFERRED):** that `:108` is the only `+`-prefixed subject path — `staged`
mode at `:104` uses the same construction and `--all` at `:106` uses `cat`, so that is a
reading of the three lines together, not of `:108` alone. Zero requests.

> ⚠ **CORRECTED 2026-10-15 (area D, #134) — both halves of the sentence above are false.**
> Read at the file: `:104` is
> `[ -f "$f" ] || continue`, a guard inside the per-file loop, **not** the `staged`
> construction, which is at **`:107`**; and `:108` is **not** the only `+`-prefixed path —
> `:107` is a second one with identical semantics, so the count is **2, not 1**. The
> `105,109` block carries exactly 2 occurrences of `grep '^+' | grep -v '^+++'` and exactly
> 1 `cat "$f"`, counted rather than read. The premise this sentence supports — *"dead on the
> path every PR is checked by"* — also **understates** it: the anchored net is dead on
> **two** paths, `diff` **and** `staged`, and is only partly live in `--all`. Correction,
> counts and the cell table: the next addendum on this page (area D, §"The correction"), and
> [findings-log/2026-10-15-gate-scrub-diffmode/FINDINGS.md §1a]. The correction is also
> appended to the log this addendum came from
> ([`FINDINGS.md`](../findings-log/2026-10-14-pool-f-timeline-caller/FINDINGS.md),
> `## Correction (2026-10-15)`), so the correction is reachable from the source as well as
> from here. **The superseded wording is retained above rather than deleted** — the same
> convention the Closed-areas L row uses.

#### Addendum (2026-10-15, area D, pool lane D, issue #134) — the measurement branch: a control cell for each of the ten

**The close condition's second branch is now met on the measurement side, and the area's
stated assumption above is corrected by the measurement rather than inherited.**

**What was measured** [source: findings-log/2026-10-15-gate-scrub-diffmode/FINDINGS.md §3].
Every verdict comes from running the gate's own bytes — the `84,94` subject selection, the
`105,109` `ADDED` construction and the whole `114,136` matching loop are `eval`'d out of
`scripts/research-gate.sh` at run time, not re-implemented — against a scratch git repo
holding synthetic lines, in **all three modes**. **45 cells × 10 patterns × 3 modes = 1350
rows.** Zero requests.

| | `--all` | `staged` | `diff` |
|---|---|---|---|
| patterns **live** (≥1 cell fires) | **10 of 10** | **9 of 10** | **9 of 10** |
| patterns **dead** (0 of 4 cells fire) | 0 | **1** | **1** |
| patterns **undecidable** | 0 | 0 | 0 |
| dead net | — | `reCAPTCHA site keys` | `reCAPTCHA site keys` |

**The correction.** The assumption recorded above was that `:108` is the only `+`-prefixed
subject path and that `staged` sits at `:104`. Both are wrong: **`:107` is a second
`+`-prefixed path** with identical semantics, and `:104` is `[ -f "$f" ] || continue`, not
a construction. Counted rather than read — the `105,109` block holds **exactly 2**
occurrences of `grep '^+' | grep -v '^+++'` and **exactly 1** `cat "$f"`
[FINDINGS.md §1a]. So the anchored net is dead on **two** paths, not one, and the area's
premise *"dead on the path every PR is checked by"* understates it.

**The finding the addendum did not have: the `$` end-anchor is the larger restriction.**
`reCAPTCHA site keys` is anchored at **both** ends, so it does not merely miss a leading
`+` — it misses **any token not alone on its line**, in `--all` mode too. Cell-for-cell: 1
of 4 in `--all` (bare at line start), **0 of 4** in `staged` and in `diff`
[FINDINGS.md §3a]. A key inside a captured response body — where a key of that shape
actually arrives — would not be caught by this net **in any mode**.

**The distinction the addendum named is now measured, not asserted — and restated, because
the phrasing it used is not a partition.**
`machine-specific paths` fires in **4 of 4** cells in **all three modes**, including behind
a leading `+`, because `[^a-z]` accepts the plus. ⚠ **Corrected 2026-10-15 (verifier round
1, F3):** the area-F addendum stated the dividing line as a two-way partition — anchored at
`^` *versus* has an alternative accepting any non-letter — and **1 of the 10** patterns
satisfies its right-hand side. The other eight are unanchored and carry no such alternative,
and are live anyway. **The rule is one-directional: a net is dead behind `+` iff every
alternative is `^`-anchored.** A non-letter alternative is one *sufficient* way to satisfy
that, not a necessary one — and that is the only correction, because the mechanism is
unchanged and was independently re-derived rather than read back. All ten patterns are
re-classified against the one-directional rule in [FINDINGS.md §3b], and the pattern file
records which is which for **none** of its ten entries.

**Two zero-means-different-things cells** are recorded so a later reader does not merge
them [FINDINGS.md §3c]: an added line whose **content** starts with `++` renders as `+++…`,
is indistinguishable from the `+++ b/file` header, and is **dropped whole** by the
`^+++` filter — no pattern ever sees it. And the loop's only per-pattern carve-out
(`:123-124`) is currently **not load-bearing**: the documented machine-path example reads
**0** with the carve-out and **0** without, and **0** either way across the real `--all`
text at `ab28f58` (206 files, 43,687 non-empty lines).

**Blocker:** the maintenance decision the area already names — strip the `+`, or record
per pattern whether it survives one, or de-anchor the one anchored net. **Not attempted
here**, for the `docs/09` §4 reason above.

**Closes when:** that decision is taken and recorded, **and** the committed control set
(`findings-log/2026-10-15-gate-scrub-diffmode/`) is re-run against it — the harness exits
non-zero if the gate's blocks move, and its mutation test fails if the measurement stops
responding to the thing it measures.

**Assumptions (INFERRED):** that `research-gate.yml:43-44` — bare
`./scripts/research-gate.sh`, i.e. diff mode — is the mode a pull request actually gets.
It is the ordinary case, but `research-gate.sh:76-82` **fails closed into `--all`** when
`origin/main` is unresolvable, and this pass observed no CI run. The verdict table is
therefore stated **per mode** and is not generalised.

> **Update, same day, after the branch was pushed.** The one CI run this PR triggered —
> `pull_request`, head `research/D-scrub-diffmode-control`, SHA `33895ee` — printed
> `--- leak scan (mode: diff) ---` as its own mode line and concluded `GATE PASS`
> [source: findings-log/2026-10-15-gate-scrub-diffmode/FINDINGS.md §4]. So for **one**
> same-repository pull request the mode is **OBSERVED**, not inferred, and the `diff`
> column above is the column that PR was actually checked by. The remaining
> INFERRED part narrows to the `push to main` event and to a **fork** pull request, and
> successor 1 below is re-scoped to exactly those.

#### Successor to the area-D addendum — 1: which mode do the *other* two events get?

**Derived from what this pass could not establish.** Every verdict above is per-mode. The
`pull_request` case is now **observed once** (`FINDINGS.md` §4), which retires half of this
row: what is left is the event CI takes when the diff is gone, and the checkout shape that
makes the gate change mode without saying so.

**Blocker:** none — zero requests. The gate prints its own mode at `:73`, and
`research-gate.yml` keeps logs.

**Closes when:** the `--- leak scan (mode: …) ---` line has been read from a real
`research-gate` run of **each** remaining shape — **`push` to `main`** (which `:47` routes
to `--all`), and a **fork** pull request or any checkout where `origin/main` does not
resolve, which is where `:76-82`'s fail-closed fallback decides the mode on its own. **A
fork PR may not be constructible without an outside contributor's consent, and if so that
counts as the answer with the reason stated.** Any other mode observed counts equally.

**Assumptions (INFERRED):** that `actions/checkout@v4` with `fetch-depth: 0`
(`research-gate.yml:15-17`) leaves `origin/main` resolvable for same-repo pull requests.
⚠ **Corrected 2026-10-15 (verifier round 2) — two axes, and only one of them moved.**
This row said "supported by one observation … which is one source". Both halves were right
and the *observation* half then went stale: a second run (`38766246282`, head `d86a21b`,
`GATE PASS`) has since printed the same `--- leak scan (mode: diff) ---` line, so **two
runs are observed (`38762357329`, `38766246282`) from one source — this repository's own
CI**. `AGENTS.md` §2.1's **independence count is unchanged at 1**: two runs of the same
workflow file, on the same event type, in this repository, are two samples of one source
(`docs/03` §3a.4), so *independently* is still unavailable. The count that was wrong was
the observation count, and saying "once" about it was `AGENTS.md` §6 item 1 — a sentence no
reader could point at. **The INFERRED boundaries are untouched by the second run:** the
`push to main` event, a fork PR, and any checkout where `origin/main` does not resolve.
Not load-bearing: the verdict does not depend on it.

#### Successor to the area-D addendum — 2: a per-pattern liveness column, and the fact that no control set can be committed

**Derived from the control set this pass committed.** Two facts fell out of building it: one
is new to the page, the other restates the addendum above.

⚠ **Partly a restatement, and said so.** The **close condition** below is not new *in shape*
— the addendum's F3 already asks for the same thing: annotate each pattern's `+`-liveness
**and** ship a control that proves the answer. It differs in strength: F3 asks for a control
for **each of the ten**, this successor for **one in ten** (a sample), and it adds the escape
hatch that fact 1 forces — the control must be assembled at run time, because a committed
instance would make the gate fire on itself. Of the two facts below, **only the first is new
to the page** — that no control set can be committed at all; the second (that the `^+++`
filter is positional) is **carried forward** from **this pass's own addendum above**, not
from F3: it is new to `main`, and it is only *not new* to a reader who has just read this
page. Restated here only to keep this successor self-contained. A maintainer reading only
`main` has seen the close condition's **shape** (F3) and neither fact; one reading this page
has seen all of it.

1. **All ten nets are self-referential**, so no control set can live in the repo as a
   fixture: an instance that matches pattern P is by construction text that P matches, and
   committing one makes the gate fire on its own control. The one literal pattern is worse —
   its only positive instance is the published value itself, which only the file the gate
   exempts at `:67` may hold. This pass therefore **assembles instances at runtime from
   fragments** and commits only counts (`cells.tsv`). The generalisable form: *a gate whose
   nets are self-referential has no testable fixture form, so "add a fixture" is not an
   available repair for any of them.*
2. **The `^+++` filter is positional** (`FINDINGS.md` §3c): a line whose content begins with
   `++` is deleted before any pattern sees it, and a scan that reports only counts cannot
   distinguish that from a pattern that did not match.

**Blocker:** none — zero requests, all local.

**Closes when:** `scripts/scrub-patterns.txt` carries a **per-pattern column** stating
whether the net survives a leading `+`, and one in ten patterns ships a committed control
that runs **without** writing an instance into a scanned file — e.g. instances derived from
the exempt pattern file at run time, which is what this pass does and which works. **A
negative counts**: if the maintainer judged per-pattern annotation unnecessary because
`:108` is simply fixed, this successor is moot and should be closed with the reason.
⚠ **The column must state the one-directional rule, not the two-way one this pass first
published.** A column whose test is *"anchored at `^` versus has an alternative accepting
any non-letter"* leaves **8 of 10** entries unclassified (verifier round 1, F3): the test
is **dead behind `+` iff every alternative is `^`-anchored**
[`FINDINGS.md` §3b], which classifies **10 of 10** with **0** disagreements. **Also here:
the `docs/09` §4 `.txt` extension-blindness row (`docs/09:206`) has counts measured at
`cd626d6` that are now stale, and it is annotated in place rather than re-derived** — its
own counting rule is `git ls-files '*.txt'` against `git ls-files '*.md' '*.yml' '*.yaml'
'*.sh' '*.hurl'` minus the two excluded files, so whoever picks it up has the command
already written down and this pass does not vouch for `31`, `126` or `1216`.

**Assumptions (INFERRED):** that a per-pattern annotation is cheaper than the alternative
of stripping the `+`. The opposite is defensible — the area records both repairs, and this
row does not argue for one.


## Tier 2 — cheap, moderate value

### P (closed 2026-10-13) Recover the request schema from the vendor's own app, statically

Half of `docs/10`'s open questions — the `markers[]` per-entry field names, the
`deviceFamily` casing, the NGP alarm vocabulary — are blocked on *one
authenticated response each*. The request side of those shapes is compiled into
the CareLink app itself, and no pass has ever decompiled it: the mobile-artifact
note is store metadata only, and the 2026-10-08 app-emulation pass worked from
the public JS bundle and third-party clients
([findings-log/medtronic-carelink-2026-07-21/09-mobile-artifacts.md];
[findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md]).

**Blocker:** the artefact is not in the repo and no static-analysis tooling has
been run against it. Provenance of a store download is a decision to record, not
an assumption to make (the APKPure mirror is already recorded as
medium-confidence), and `docs/09`'s no-source-maps finding means the JS path
yields little.

**Closes when:** the logbook/marker entry payload and the family-matching
predicate are recovered verbatim from the app artefact with a named static
tool, written to a dated findings-log with the tool, version and evidence class
recorded — enough to answer the *shape* half of at least one token-blocked row in
`docs/10`, even though the response half stays token-gated. A negative — the
shape is not recoverable from the artefact — is equally a result.

**Assumptions (INFERRED):** that a static pass recovers schema the live surface
gates; the bridge's own notes show the app's family-matcher is five tokens wide
while the vendor ships a device it cannot match, which is the shape of a schema
that static analysis *would* settle — but no one has tried, so the recovery rate
is unknown.

> **Area Q is CLOSED — see the Closed table at the foot of this page and
> [`docs/03`](03-discovery-and-versions.md) §3a.** Closed 2026-10-13 on the area's
> **second** close condition — *recorded as community-reported-and-unverifiable, with
> the reason* — because the boundary is a **request-body** field and `AGENTS.md` §11
> permits no vendor POST beyond the two already-pinned public-`client_id` requests.
> The **mechanism** resolved in code; the **boundary values** did not and cannot be
> resolved from outside the project. **The pass spent 21 requests against a cap of
> 20** — a one-request overrun, disclosed in the log and not smoothed away. **The cap
> was restated to 21 by owner authorisation on 2026-10-13, after the pass
> completed**, so the log's accounting line now reads `21 of a 21 cap`; the declared
> 20 is kept readable beside it, in the log's `## Correction (2026-10-13)`. The
> restatement equals the spend exactly and grants no slack.
>
> **The area as written, kept verbatim so the correction stays readable.** One of the
> two claims it rests on no longer holds. **⚠ Withdrawn:** *"corroborated by a xDrip
> maintainer on PR #4711"*. Read at the artefact, PR #4711's three comments are the
> boundary table (**by the same author as the README that repeats it**), a question,
> and an approval that does not restate or retest the boundary values — so the table
> is **one source stated twice**. **Still stands:** the table is SOURCE-PUBLISHED and
> author-reported, and the *mechanism* — that `appVersion` is a **body** field — is
> SOURCE-OBSERVED at `CarlosJPV src/carelink/cumulus.ts:146` @ `0180b89`, which this
> pass read and which is byte-identical at branch head. **Not re-verified here:** the
> xDrip half, `CareLinkClient.java:664`. Original text:
>
> > **Added 2026-10-11.** `docs/00` and `docs/03` describe the **discovery-path**
> > version axis (`android/3.6`–`3.8` → Auth0 + cumulus v13). Third-party source
> > review found a **second, independent axis on the request body** that our docs do
> > not cover: `POST {baseUrlCumulus}/display/message` rejects `appVersion ≤ 3.6.9`
> > with **HTTP 206 `{"message":"Upgrade application"}`** and accepts `≥ 3.7`.
> > (SOURCE-PUBLISHED — author-reported table, corroborated by a xDrip maintainer on
> > PR #4711. The *mechanism*, that it is a **body** field, is SOURCE-OBSERVED at
> > xDrip `CareLinkClient.java:664` and `CarlosJPV src/carelink/cumulus.ts:146`.)
> >
> > The two axes are constrained in **opposite** directions: the discovery URL must
> > stay **≤ 3.8** (3.9+ falls back to a legacy no-Auth0 config), while the body
> > `appVersion` has **no upper bound**. A client can be correct on one axis and
> > broken on the other.
> >
> > **Why it's ours:** nobody publishes a two-axis compatibility matrix. Every client
> > re-derives it independently — `CarlosJPV`, xDrip and this ecosystem's own
> > `discovery.ts` each found one half.
> >
> > **Closes when:** the two axes are documented together in `docs/03` — **or**
> > recorded as community-reported-and-unverifiable, which is a legitimate close.
> >
> > **Assumptions (INFERRED):** that the body gate and the discovery axis could move
> > independently. No client dates either change, so no drift timeline is asserted.
>
> **What the pass added that the area did not ask for:** the two constraints
> **intersect in exactly `{3.7, 3.8}`** *for the `X.Y` forms the discovery axis has
> been probed at* — `3.7.0`/`3.8.0` clear the body gate but are unobserved on the
> discovery path, since no `X.Y.Z` cell was ever probed — and the one client whose
> source is readable feeds **a single constant** into both axes, correct only because
> `3.8` is in that window, so raising it to `3.9` breaks the discovery axis
> *silently*, on a path this repo already pins. That is a bridge-facing coupling and
> it is now a `docs/10` §1 row.

#### Addendum (2026-10-13, from area P): static schema recovered in part — issue #80

The successor pass re-read the hash-pinned patient bundle (`0fb4fbd4…`, 3,417,255 B) and
its 211 lazy chunks, plus both portal bundles (`2a7fa8e7…` / `a054555a…`), and moved
two of the three targets forward:

1. **Per-entry logbook payload shape (a).** Lazy chunk `k-9799-ae484032a07c9d4f-js.b`
   (176,766 B; sha256 `713cd95f…`) carries the client's submission object:
   `entryTs`, `type`, `id`, `comment`, plus `sensorInsertionInfo { sensorLocation,
   otherSensorLocation, timeCapUnscrewed }`, `removalInfo { sensorLocation,
   otherSensorLocation, removalType, removalReason, removalDescription }`,
   `physicalDisturbanceInfo`, `medicationInfo`, `adhesiveAndTapeInfo`, and a dynamic
   `attributes` bag. **Casing correction:** the wire field is **`timeCapUnscrewed`**
   (capital C); docs/10 row 46's `timecapUnscrewed` is wrong. `sensorInsertionLocation`
   is a *form-control* name; the serialized field is `sensorInsertionInfo.sensorLocation`.
2. **`deviceFamily` routing-discriminator casing (b).** The patient bundle defines a
   client-side enum `{ BLE: "BLE", BLE_X: "BLE_X", SIMPLERA: "SIMPLERA",
   SIMPLERA_X: "SIMPLERA_X", GUARDIAN: "GUARDIAN" }` (module 45559, byte 1,723,245) and
   matches `deviceFamily` with `.startsWith(...)` (byte 2,964,121). Area R's first
   observed candidate: uppercase `BLE`/`SIMPLERA`/`GUARDIAN`. Still client-side, so the
   live wire string stays token-gated (`docs/10` row 37).
3. **`system.logbook.entry.validation.config` schema (c)** stays **not recoverable**:
   bundles and all 211 chunks carry the route literal only (offsets 2,768,979 /
   2,769,017) and the patient config-key registry names it without a field set. The
   configured key now also has a name in the patient map (`yt`, `gt.logbookConfiguration`).
   Partial compensating result: NGP `lastAlarm.code` is a **number** on the wire,
   rendered zero-padded by the UI (chunk byte 76,305), which settles the representation
   half of `docs/10` row 39. The NGP alarm *vocabulary* itself (#84) stays unpublished.
   ⚠ **CORRECTED 2026-11-13 — this clause is FALSE and its own sentence is why.** Two
   paragraphs above, this block says the route literal is all the chunks carry; the
   conclusion drawn was that the vocabulary is unpublished. It is published, one
   unauthenticated `GET` away, in an i18n bundle that was **never in the corpus this area
   swept** (`crm/ocl/<version>/i18n/ui/app/<locale>.json`, 137,123 B, sha256 `a6b8180b…`;
   63 `connect.ble.<code>` display strings, 117 symbolic names, 11 groups, 140 bare status
   tokens). `alarmCode` occurring 0 times across patient + portals + 211 chunks stands and
   is not the same question [source:
   findings-log/2026-11-13-i18n-display-strings-bundle/FINDINGS.md §3–§5, §9].

**Close position:** area P closes on this evidence. Prior negative
(`findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md`) is preserved as
the first pass; the successor's log is
`findings-log/2026-10-13-area-p-static-schema/FINDINGS.md`. The first pass's
disclaimer about store metadata and no mobile binary stands and is not weakened.

**Successor (attached, not a new letter):**
- Mobile side (still attached): a sourced, hash-verifiable mobile artefact or a
  clinician token, for live wire values and the validation-config field set.
- Attached to area F: if a fuller NGP alarm vocabulary is recovered, its
  patient-facing i18n shape (`messages/{lang}`).

**Assumptions (INFERRED):** the web bundle represents enough of the mobile client for
the casing/form facts above; area J is the known counter-example where build location
is not stable across builds, so deviceFamily wire strings are candidates, not
confirmed live values.


### R (closed 2026-10-14) Reconcile the `deviceFamily` correction against the client consensus

> **CLOSED 2026-10-14 — on the area's second close condition, and the close is a
> negative.** Issue [#124](https://github.com/NovaLux12/carelink-api-research/issues/124),
> **0 requests of a 0 cap**, ledger committed
> ([findings-log/2026-10-14-pool-r-devicefamily-casing/FINDINGS.md]). The value's
> casing stays **unobserved**, `docs/05` now records that with the reason, and the
> candidate set it will be matched against is reconciled under a counting rule.
> Verdict, evidence and closing issue: the Closed table below. The original area
> text is kept, unedited, under this heading; where the pass corrected it, the
> correction is in the row, not silently absorbed into the area.

**Added 2026-10-11.** `docs/05` is corrected — `deviceFamily` **is** an API field on
`/patient/monitor/data`, agreed by three independent clients at named commits. What
is still missing is the **casing of a `deviceFamily` value**, which no client reports.

**Why the correction does not close it:** a destructuring default makes an absent field
indistinguishable from a present one, so a client that *reads* `deviceFamily` proves the
author believed it existed — not that it does.

**Closes when:** one authenticated `monitor/data` response records the key-name and its
value's casing verbatim, **or** a note in `docs/05` records that the value casing stays
unobserved and why. A negative retires the question honestly instead of leaving it
apparently answered.

#### Addendum (2026-10-14, area S independence audit, issue #125): two successors about the rule, recorded here because no letter is free

Area S closed on 2026-10-14 with a **negative** — "all remaining corroborated claims
are genuinely independent" is what the area asked for, and 12 strength-word claims
were found failing and relabelled rather than a clean sweep
[findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md]. Two questions it
could not answer are attached **here** rather than to a new letter, per
[Why there is no area AA](#why-there-is-no-area-aa) below. Both are about
`AGENTS.md` §2.1, and both bear on this area, whose own premise — *"agreed by three
independent clients at named commits"* — is the §2.1 test applied at its strongest
and the one claim in `docs/` that survives at **count 3**.

**1. Does §2.1 decide the one-organisation, two-method case?**

**What is known.** §2.1's three-part test turns on *authors*, *artefacts* and
*quoting*, and the audit found its sharpest recurring shape to be **two artefacts,
one producer** — this repository reading the same byte twice. That case §2.1 does
decide. The case it does **not** decide is two measurements by the **same**
organisation that are not derived from each other: Medtronic's own status line in
one response and its own log in a later release; this repo's kernel mtime series
against its own `date` series (`docs/09` §4); area L's page accounting and area
S6's re-run of it. Each is single-author and each is non-derived.

**Why it matters.** A reader cannot tell from §2.1's text whether that is one
source or two, and the answer decides whether "corroborated" is ever available for
a **vendor's own** surface — which is most of this repo's claims.

**Blocker:** a **maintainer decision on the rule's own precedent** — §2.1 was one,
and this pass is a research pass (`docs/11:1580-1582`, `docs/09` §4).

**Closes when:** the case is either written into §2.1 with an example, or
explicitly excluded from it in the same sentence. **A negative (excluded) counts.**

**Assumptions (INFERRED):** that §2.1's wording is intended to exclude same-author
pairs entirely, which is what "different authors" says and what no example in the
repo tests.

**2. What is the audited vocabulary — §2.1's exact strings, or their inflections — and does it speak to negated and instrument-verb uses?**

**What is known, measured, in scope at `origin/main` `7d915b8`.** §2.1 lists
**exact strings**, so the automated population is smaller than what a reader counts
by eye. Outside the eleven: `corroboration` **19**, `confirmed` **43**,
`corroborates` **7**, `corroborating` **5**, `confirm` **8**, `support` **41**,
`supported` **19**, `agree` **13**, and smaller sets. Eleven of those lines carry a
real multiplicity claim; two carry the word `independent` directly — `docs/05:60`
(count **1**, fails) and `docs/05:301` (count **2**, survives). Separately, §2.1
is silent on **negated** strength words, so `docs/07:149`'s *"neither confirms nor
refutes"* — which asserts a count of **0** and so cannot overstate — reads as a
literal violation. The audit applied a scope test of its own (logged, and labelled
INFERRED) to leave instrument-verb uses alone: *"403 only ever **confirms** a
negative"*. It survived that test only because **five** other lines whose words
*are* doing multiplicity work were still edited.

**Why it matters.** A rule a reader cannot apply consistently is not a gate. The
scope test above is defensible and it is also unverifiable from the text.

**Blocker:** the same maintainer decision on §2.1's wording. This pass did **not**
widen the vocabulary — `AGENTS.md` §1 makes the rule the source for which words are
gated — and read every excluded line anyway.

**Closes when:** §2.1 states which inflections are gated, whether a negated strength
word is exempt, and whether instrument-verb uses are in or out — **or** a note
records the blind spot and declines to close it, which `docs/09` §4 already
precedent for twice.

**Assumptions (INFERRED):** that the eleven strings were meant as a vocabulary
rather than as exemplars of one; the audit read them as literal, and recorded that
reading rather than choosing the other.

**Assumptions (INFERRED):** that the routing field and the reported-family field stay
distinct. If a future payload collapses them into one, the correction's shape changes.

#### Addendum (2026-10-13, from area G): the offline half is ready — per-build model lists as casing candidates

Area G extracted the device table from **each** portal build separately and found
them identical as data (78 table codes + 9 `SKU-*`, 76 quoted name-pairs + 2
unquoted `MMT5100`/`MMT5101` aliases + 9 `SKU-*` pairs, 80-code whole-file
census — same sets in both builds), with `MMT-8600`/`8601` in module `90991`
in both (OBSERVED,
[source: findings-log/2026-10-13-area-g-device-tables/FINDINGS.md]).

**What this gives R:** the exact candidate strings whose casing a wire
`deviceFamily` value must be compared against. The portal builds carry display
names ("Guardian™ 4 system", "Simplera™ system", "MiniMed™ 780G", …) alongside
every code, so a future authenticated response can be matched three ways:
against the model code, against the display name, and against the patient map's
16 family tokens — and whichever matches names the casing convention.

**Blocker (unchanged, restated with the offline half discharged):** one
authenticated `monitor/data` response (token-gated half stays); the offline
half — G's per-build model lists — is done and needs no re-fetch unless the
builds move (re-anchor by the asset sha256 pair `2a7fa8e7…` /
`a054555a…` first).

**Closes when:** one authenticated response records the `deviceFamily` value
verbatim and it is matched against G's table entries, or `docs/05` records the
casing as unobserved with the reason. A negative (casing unobservable without a
token) counts.

**Assumptions (INFERRED):** that the routing field and reported-family field
stay distinct; that table strings are the wire vocabulary.

> ⚠ **The first of those two assumptions is REFUTED** (area S4, and area R's own
> audit). The routing field and the reported-family field are **one axis** — the
> patient client assigns `n.deviceFamily = i.medicalDeviceFamily` — so a fourth
> match axis is needed ahead of G's three: the **client's own comparison set**
> (`BLE`, `BLE_X`, `SIMPLERA`, `SIMPLERA_X`, `GUARDIAN`, `NGP`). A future
> response matching **none of the four** is itself the finding.
> [findings-log/2026-10-14-area-s4-lazy-chunk-control-flow/FINDINGS.md] §6

#### Addendum (2026-10-14, from area R, issue #124): two successors, because R closes on a negative and a negative leaves work

Attached to closed area R rather than opened under a new letter — every letter
A–Z is in use, and a two-letter heading is invisible to this page's own count
(**Why there is no area AA**, below). *(⚠ Superseded 2026-10-16: two-letter
headings now count — see the Amendment in that section. The successors above
stand.)* **0 requests of a 0 cap**;
[findings-log/2026-10-14-pool-r-devicefamily-casing/FINDINGS.md].

**1. The read-side echo casing of the recovered logbook keys.** Area P and area S4
recovered the **write** payload verbatim, and S4 settled `timeCapUnscrewed` as the
wire form against the form-control name `timecapUnscrewed`. Nothing establishes
that the **read** response echoes any of these keys, and S4 explicitly flags the
submission shape as *not* shown to be the `logbook/entries` response shape.

- **Blocker:** a clinician token. `GET hcp/patients/{patientId}/logbook/entries` is
  patient-scoped and is deliberately not requested by this project.
- **Closes when:** one such response is read with key-names-only logging, **or** a
  note records that read-side casing is unobtainable under this project's
  constraints. **A negative counts.**
- **Assumptions (INFERRED):** that the read path echoes the write schema rather
  than a divergent one — **nothing on disk shows either.**

**2. Whether the `_*` suffixes (`BLE_X`, `SIMPLERA_X`) are a transport axis, a
model axis, or a build discriminator.** The enum declares four `_X`-suffixed
variants and **no committed artefact reads the suffix** — it is declared, never
consumed. A declared-but-unread enum member is exactly the shape that rots
quietly, because the declaration looks like a specification.

- **Blocker:** a client artefact that **branches** on the suffix rather than only
  declaring it. None is on disk; the patient bundle and its lazy chunks were
  swept (area K, 211 chunks) and the enum is module `45559` of the **main**
  bundle.
- **Closes when:** one call site is found that branches on the suffix, or a note
  records the suffix as undocumented-and-unused. **A negative counts.**
- **Assumptions (INFERRED):** that the suffix carries semantics rather than being
  a build or A/B discriminator — the repo holds **no** evidence either way, and
  the client's own matcher is a `startsWith` prefix test, which is consistent
  with both readings.

##### Closed 2026-10-15 — successor 2 (issue #132): documented negative. The suffix is **declared and unread**, and *inert*, not merely unused.

**4 of a 8 cap**, `GET` only, 2.5 s apart under the shared per-host lock; **2 requests of static
analysis**; [findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md].

The row's close condition is met by its second half — *"a note records the suffix as
undocumented-and-unused"*. Measured on the digest-pinned patient bundle
(`0fb4fbd4…`, 3 417 255 B, re-fetched and re-anchored by this pass):

| | measured | source |
|---|---|---|
| consumers of enum module `45559` | **1** — the module id occurs exactly twice, and one of the two is the definition | `census.txt` §C, bundle bytes 1 723 196 / 2 962 721 |
| member reads, total | **3** | `census.txt` §D, bytes 2 964 176 / 2 964 215 / 2 964 259 |
| distinct members read | **3 of 5** — `BLE`, `SIMPLERA`, `GUARDIAN` | `census.txt` §I |
| **`BLE_X`, `SIMPLERA_X`** | **0 reads.** Each occurs twice, both inside the declaration's own key and value | `census.txt` §E |
| consumption shapes other than `<binding>.G.<member>` | **none** across 8 explicit sweeps — bracket read, `Object.values`/`keys`/`entries`, spread, pass-the-object-as-a-whole. **7 of the 8 return 0**; the 8th returns only the already-counted same-token false hit at byte 198 638 | `census.txt` §D |

The three reads are the three arms of one expression, and each is a `startsWith`
**prefix** test (`p.startsWith(o.G.BLE)`). `"BLE_X".startsWith("BLE")` is already
true, so **deleting both `_X` members would change no branch, for any input,
including their own values** (`census.txt` §J, truth table). That is stronger than
"unused": the members are **inert**, and inert is a property no authenticated
response can overturn.

**And the enumeration is closed by the module boundary, not by a token count.** A
global `\bo\.G\b` sweep finds **4** hits, one of them a different module's exported
function; that is a count, not a closure. Bounding the *importing* module instead —
webpack delimiter, module `83644`, bytes 2 962 630 – 2 965 093 — and enumerating
every use of the imported binding gives **4 identifiers: the binding itself
(`o=i(45559`) and three `o.G.<MEMBER>` reads, with no module-level `o`, no
parameter named `o`, no alias and no bare pass-on**. With module `45559` exporting
exactly one binding (`G`), the enum object cannot leave module `83644` by any
route this body contains. So "0 reads" here is a closed enumeration, not a
sampled one [source: findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §11].

So of the three readings the row offers, two are **excluded by this corpus** and
the third is untouched by it:

- **Not a transport axis *at this call site*.** The branch's consequence is a real
  transport decision — `getUploadDeviceInfo` POSTs the CSR periodic-data endpoint
  the public config supplies as `csr.cumulus.periodic.data.endpoints.display_message`,
  else emits `of(null)` (`census.txt` §D, §K, bytes 3 373 390 / 3 373 507) — but it
  is decided on the **base** token and does not distinguish the suffixed values.
- **Not a model axis *at this call site*.** The model axis in this corpus is
  nearby and separate: `deviceModelMapping` with its `StandaloneCGM` and
  `SIMPLERACC` keys (bytes 580 904 / 2 136 000 / 2 136 604), keyed by model, none of
  them enum members.
- **Still open: whether `_X` means anything on the wire.** Values arrive from
  `POST /patient/v2/monitor/data` (byte 3 372 491), and `getDeviceFamily` can
  overwrite the response with `sessionStorage.getItem("deviceFamily")` (byte
  3 372 603). **This pass says nothing about what the server sends** and does not
  narrow the semantic-suffix vs build-discriminator choice.

> **⚠ Scope limit, in the words the row requires.** This pass swept the **eager
> main bundle only**. **"0 reads in the eager main" is a true statement; "0 reads
> anywhere" is not one that can be made.** Area K swept the 211 patient lazy chunks
> for *pointer* tokens, not for `_X` reads and not for module `45559`.

> **⚠ Correction to the line above it, which this pass measured rather than
> assumed.** The original row reads *"declares **four** `_X`-suffixed variants"*.
> The enum has **two**: `BLE_X` and `SIMPLERA_X`, out of five members. Measured
> case-sensitively, each occurs exactly twice in the corpus and both occurrences
> are the declaration's own key and value (`census.txt` §E). The sentence above is
> **left as written** rather than edited — it is the row's record of what was
> believed when the area was opened, and a correction that overwrites the belief
> leaves no evidence that the belief existed.

Three successors, none of which needs a token:

- **(a) The patient lazy corpus, for module `45559` and for `BLE_X`/`SIMPLERA_X`
  reads.** The only thing standing between this result and "0 reads anywhere".
  **Blocker:** none — the candidate list is already committed and closed
  (`findings-log/2026-10-13-area-v-pde-clients/chunks.txt`, 211 entries), so the
  sweep is bounded without enumeration. **Closes when:** either a chunk importing
  `45559` is found (which would reopen the whole row), or the 211 are swept and the
  eager-main negative is promoted to corpus-wide. **Assumptions (INFERRED):** that
  the eager main holds the only importer of a module the main itself defines —
  measured for the main, **assumed, not measured**, for the chunks.
- **(b) Add the `BLE`-shaped rows to the `docs/09` §4 trap list, with offsets.**
  `BLE` has **52** case-sensitive hits in this bundle and **3 169**
  case-insensitively — a **60.9×** multiplier — and those 52 partition as **4** in
  the enum literal + **1** member read + **47** other. Of the 47, **34 are
  substrings** of longer identifiers and **13 are standalone tokens** where `BLE`
  abbreviates Bluetooth Low Energy inside a **debug-log event catalogue** — an
  unrelated third sense of the same token.
  ⚠ **⚠ The 13 are NOT one owner's, and this successor must not record them as one.**
  They fall across **three** arrays in that catalogue, grouped by log source:
  **11** in `source:"sensor"` *"Sensor Traces"* (array 3 314 809 – 3 318 475), **1** in
  `source:"pump"` *"Pump Diagnostic Logs"* (3 318 533 – 3 320 922), **1** in
  `source:"app"` *"Mobile App Logs"* (3 320 974 – 3 322 899). A byte span quoted over
  all 13 — 3 316 707 – 3 321 247 — is **the span of the hits, not of any one
  catalogue**, and calling it "the pump's" names one of three owners. **The register
  rows must carry each hit's own group**, or no span at all [source:
  findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3.2].
  ⚠ **The rule is stated so it does not mis-apply:** *substring* and *standalone* are
  defined over the **47 "other"** hits. Applied to all 52 the same rule gives
  **36 / 16**, because the declaration and member-read hits are themselves standalone
  `BLE` tokens under it. Both splits are right on their own class; only the 47 answers
  "what noise is this?". ⚠ **And the byte frame is named**, because the log publishes
  two and they differ by `len("o.G.")`: a member read spans
  `len("o.G." + MEMBER)`, so building it narrower — `site..site+3`, the length of the
  token `BLE` — yields **4 + 0 + 48** and **34 + 14** instead of the published
  **4 + 1 + 47** and **34 + 13** [source:
  findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §3.1, §3.2, §11].
  `SIMPLERACC` (byte 2 136 604) is a model-map key a substring
  grep reports as a sixth enum member, and lowercase `guardian` (9 hits) is a **human**
  guardian of a minor patient's account, not the CGM family. **Blocker:** none.
  **Closes when:** these token shapes are rows in **`docs/09` §4**, the register that
  already exists and already cites this token in §5 item 2 — so the next sweep reads
  them instead of rediscovering them. ⚠ `docs/09` §4 carries **0** occurrences of
  `BLE` today, so the rows are genuinely absent rather than duplicated. **Narrowed by
  its own duplicate test** ([source:
  findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §10b], re-runnable as
  `dup-test.sh`, which prints the commit it counted at): the register is named rather
  than implied, and area F's equivalent rows for the `timeline` family are the
  precedent, not a second copy of this work.
- **(c) The `NGP` figure does not reproduce.** This pass measures case-sensitive
  `NGP` = **0**; the 94 case-insensitive hits are the letters `ngP` (93) or `ngp`
  (1, inside `bingpreview`) inside `numberingPlan`-class identifiers. The 2026-10-08
  note records "three apparent matches … Samsung user-agent strings" and
  `docs/05:327` / `docs/09:236` repeat the figure; the Samsung regexes are present
  but none carries `NGP`. **Blocker:** none, but **this is a `docs/05`, `docs/09`
  and `docs/10` call, not this lane's** — recorded here and in the log as a
  disagreement with both readings given, and **none of the three pages was
  edited.** (`docs/10` row 38 is **adjacent, not the same figure** — it concerns
  the bundle's `N\d\d` tokens and a Samsung *device* regex — but a human resolving
  this should see it.) **Closes when:** one pass re-derives the figure on the pinned
  build and the pages are corrected together. **Assumptions (INFERRED):** that the
  earlier figure was case-insensitive; nothing on disk states the matching mode.

> **Grep-first duplicate test, run for all three successors** against
> `docs/10` §1, **both** tables that answer "the Closed table" (`docs/10` §2 *"Searched
> and closed"* and this page's *Closed areas*, which disagree with each other) and this
> page — commands, counts and a per-hit verdict for each, plus the two things it
> surfaced that are recorded rather than acted on. **Every count is bound to the commit
> it was taken on**, and the test is re-runnable as `dup-test.sh`, which prints the SHA
> it counted at — a `docs/11` grep count can move whenever a lane edits this page, and
> four lanes edit it at once in this pool [source:
> findings-log/2026-10-15-area-r2-x-suffix/FINDINGS.md §10, `dup-test.sh`].

#### S. Two more evidence classes for third-party source material

*(retained as a `####` subsection so the closed area does not re-enter the open-area count; area S is closed.)*


Area S closed on **a negative**, not on silence. `AGENTS.md` §2.1 now states the
independence rule and SOURCE-OBSERVED / SOURCE-PUBLISHED remain corroboration
descriptors rather than ranks (option (b)); the audit this area's own addendum called
"what remains" then ran at **0 requests** and found **12** live strength-word claims
failing §2.1, all at independent count **1**, and relabelled all 12 — plus **one**
claim that went the other way, from count 1 to count 2, found by reading a PR's author
off the artefact. Verdict, evidence and closing issue:
[findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md].

**The two questions the audit could not answer are attached to open area** R
**as its 2026-10-14 addendum**, not here, because a closed area should not carry
open work.

### K (closed 2026-10-16) The chunk corpus, for real this time

**Closed 2026-10-16 — control-flow mining complete; both clinic (225) and patient
(211) lazy-chunk corpora swept clean of discovery-key tokens; `system.logbook.entry.validation.config`
recovered in lazy chunk `9481`; cross-client differential declined as not meaningful.
Verdict, evidence and closing issue: [findings-log/2026-10-16-k-chunk-corpus/FINDINGS.md](findings-log/2026-10-16-k-chunk-corpus/FINDINGS.md), issue #140.** The original area text is kept, unedited, under this heading; where the pass corrected it, the correction is in the Closed-table row, not silently absorbed into the area.

224 lazy chunks are mined for endpoints and field names. **They were never mined for
control flow** — no analysis of what the call-sites do with the 89 field names, or
what the conditional logic implies about the request shape.

`system.logbook.entry.validation.config` shows entry shapes are **state-dependent**
(picking one removal reason triggers a free-text field). Tracing how the chunks
build the logbook entry payload would recover the request schema, not just the field
names.

#### Addendum (2026-10-13, from area V): the *patient* chunk corpus is a different, unswept set of 211

**Derived and non-duplicate.** Area K's corpus is the **224** chunks of the **clinic
portal** — `CHUNK-CORPUS-FINDINGS.md` names `hp-main.js` as its measure source. The
**patient** app is a separate webpack build with its own runtime chunk map, and that map
has **211 entries**
([findings-log/2026-10-13-area-v-pde-clients/chunks.txt](../../findings-log/2026-10-13-area-v-pde-clients/chunks.txt)).
Three were sampled once in 2026-10-08 (`JSMAP-HUNT §3.3`); **none of the 211 was ever
fetched as a corpus.** So the gap is not "chunks are unmined" — it is **the patient
corpus specifically**, which K's 224 does not cover.

**The candidate list is closed, committed, and current.** `chunks.txt` was written from
the runtime bundle's own map on 2026-10-13 and **reproduces** the 2026-10-08 record: the
map still has 211 entries and the sampled hashes (`12.c22952a522974f5f`,
`985.47eb741416e9cd44`) are unchanged. URL form is `<id>.<hash>.js` at the **asset
root** (`carelink.minimed.eu`, not `/app/`) because the runtime sets `.p=""`;
`JSMAP-HUNT §5` already recorded that the `<base href="/app">` reading is wrong.

**Why it matters now.** Every bundle claim area V made — "no web bundle reads the
discovery document", "the client follows `csr.cumulus.periodic.data.endpoints` but not
`system.gc.gz.transition.flags`" — is a statement about the **eager main bundle only**,
and that limit is stated at every use. A lazy chunk is exactly where a feature-gated
call site would live, so those negatives are provisional until this set is swept.

**Blocker:** 211 GETs of the committed list from one host — a real request budget
(≈9 minutes at a 2.5 s spacing), not a token. Everything else is already done: the
list, the host, the URL form, and the token set (`baseUrl*` / `discover` / `clcloud` /
`pde` / the nine `transition.flags` leaves).

**Closes when:** all 211 carry a verdict for that token set, each hit read to
literal-vs-directive with a case-sensitivity control exactly as area V read its 13
bodies — **and a negative counts**, since "no lazy chunk carries a discovery key" is
the expected outcome and would convert area V's scoped negative into an unqualified one.

**Assumptions (INFERRED):** that the chunk ids and hashes in the runtime map still
resolve — verified today for the two sampled ids only, not for all 211; and that the
patient `main`+`runtime` pair is the entry point for those chunks, which the runtime's
own `f.u` construction implies but this pass did not trace to a loader.

#### Addendum (2026-10-13, from area K): the patient 211 are swept — a positive, and a wrong URL form in the committed list

**This is area K's own addendum above, answered on 2026-10-13 (issue #56). Area K is
NOT closed** — the clinic half of K is untouched, and the successor below is filed
against it. 215 of a 230 cap, GET only, one host, `carelink.minimed.eu`.

**The negative holds in full and is now unqualified.** All 211 chunks were fetched —
**211 distinct digests, 0 duplicates, 0 empty bodies, 2.85 MB** — and every
pointer-shaped token is **0 across all of them**: `baseUrlPde`, `/connect/pde`,
`baseUrlCumulus`/`Cms`/`Aem`/`CareLink`, `discover/android`, `clcloud`,
`api/carepartner`. **No web bundle in the whole patient corpus reads the discovery
document**, not just the eager ones (OBSERVED,
[findings-log/2026-10-13-area-k-patient-chunks/FINDINGS.md §5]).

**And the positive the area predicted, on the sibling axis.** Lazy chunk
`6746.c6795ff7e9ff468d.js` **reads `system.gc.gz.transition.flags` twice** — two
modules of that chunk, both binding **module id `4265`**, which is defined in the main
bundle at byte 91298 and whose export table maps `z2:()=>be` to a selector over
`gt.guardianCumulusPeriodicAPI` = `"system.gc.gz.transition.flags"`. The value read
flows into the URL that is then POSTed. **Area V's "the client does not follow this
subtree" is correct for the eager main bundle and refuted for the patient corpus**; the
measurement is not retracted, the corpus was the limit. **A lazy chunk was exactly
where the feature-gated call site lived** — both reads sit behind `csrEnabled`.

**A correction to a committed artefact, which is why this addendum exists at all.**
`chunks.txt` lists chunk `2076` under its **id**; the runtime's `f.u` special-cases
that one id and emits the **name** `common`. The id form answers **404** (byte-identical
to the certainly-absent control); the emitted name answers **200** /
`application/javascript` / 21,157 B. A sweep that trusted the list would have closed
on "211 cells carry a verdict" with one verdict about a file that does not exist.
**Re-derive filenames from `f.u` and diff by hash before sweeping a chunk list** —
`docs/09` §4 now carries this as a trap.

#### Addendum (2026-10-13, from area K): the clinic 224 carry the same URL-form defect — successor

**Derived.** This could not have been written before 2026-10-13: it needs today's
observation that `f.u` emits one chunk under a *different name*, and nothing in the
2026-10-08 record connects that to the anomaly it already logged.

**Known, with labels.** The clinic build's runtime carries the **same special case** —
`f.u = e => (2076===e?"common":e)+"."+{12:"cfb28faf…",40:"9cffbe…",…}` (OBSERVED,
[findings-log/probe-2026-10-08/recon/JS-API-SURFACE.md:1118]). The clinic sweep
fetched **224 of a 225-entry map** and recorded **"One entry returned the SPA
fallback"** (OBSERVED,
[findings-log/probe-2026-10-08/CHUNK-CORPUS-FINDINGS.md:13]) — **never explained since**,
in either the log or `docs/`. The 5518 B fallback is what `carelinkhp.minimed.eu`
returns for *every* unknown path, so the entry is very likely that one chunk requested
under its id. The id `2076` is **live**: the clinic app requests it
(`uploader-instructions → r.e(2076)+r.e(342)`, OBSERVED, `JS-API-SURFACE.md:1128`).

**What is missing, and why it matters.** `docs/10` §2 currently carries "negative in …
**all 224 lazy chunks**" and the `CHUNK-CORPUS` table is headed "all 224 chunks". If one
of those 224 bodies is the 5518 B SPA page rather than a chunk, the **denominator is
misstated by one, in kind**: the corpus is 223 chunks plus one HTML page. The honest
reading is that this does **not** overturn the negatives — an HTML page can only
contribute false *hits*, not false misses — so the conclusions stand while the
denominator does not. That is exactly the `docs/09` §6 item 5 shape: right number, wrong
scope, propagated.

**Blocker:** the clinic runtime's `2076` **content hash**, which `JS-API-SURFACE.md:1118`
truncates to `cfb28faf…` — it is in the same committed artefact, so **zero requests to
re-derive the map** and at most **2** to settle the cell (`/common.<hash>.js` on
`carelinkhp.minimed.eu`, with `/2076.<hash>.js` as its in-corpus negative twin). Not a
token, not a budget problem: the map is on disk.

**Closes when:** the 2026-10-08 clinic corpus is re-stated with a **body-verified**
denominator — every one of the 225 map entries either fetched as
`application/javascript` under the name `f.u` emits, or recorded as absent — **and**
the unexplained SPA-fallback entry is either identified as that chunk or shown to be
something else. The resulting "0 of N" sentence carries the **measured** N.
**A negative counts:** if `/common.<hash>.js` also 404s on the portal, then the SPA
entry has another cause and the denominator correction stands on its own.

**Assumptions (INFERRED):** that the clinic runtime's `common` chunk is the source of
the SPA-fallback entry. The assumption is that the sweep requested the map's filenames
without applying the `f.u` name substitution — the same mistake the patient list
records, but **not verified**, because the clinic sweep's per-file ledger is not
committed. Nothing observed here demonstrates it; the 5518 B page identifies the
*host family*, not the chunk.

#### Addendum (2026-10-13, pool-K clinic URL-form pass): the id form is now measured absent on the portal

Four GETs to `carelinkhp.minimed.eu` (cap 4, `sleep 2.5` inside the host lock), GET
only. `OBSERVED`: `/common.a62bb847b4ea289e.js` → 200 `application/javascript`, 20731 B,
body begins `push([[2076]` (so the emitted name is genuinely chunk 2076); the
committed-list form `/2076.a62bb847b4ea289e.js` → 200 `text/html` 5518 B,
byte-identical (`0f2c5f62…`) to a certainly-absent name and to the documented SPA
fallback; a known committed clinic chunk `/12.cfb28fafc1fe9cf5.js` returns
`application/javascript`. Oracle (positive control + absent control) confirmed on
this host family before the verdict was taken. **Result: the clinic 2076 entry is a
second instance of the URL-form defect already measured on the patient corpus — the
hash is the join key, the name moved.** `docs/09` §4's trap row stands unchanged and
is not weakened. ⚠ **CORRECTED 2026-10-14 (area S independence audit): the word *corroborated*
is withdrawn** — both that row and this pass are this repository, count **1**
[findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §3 row 31]. **Still NOT measured:** re-fetching all 225 clinic
entries under their `f.u` names; only id 2076 is settled here, and the negatives in
the 2026-10-08 clinic corpus still rest on its uncommitted per-file ledger. K's
denominator therefore stays provisional.
[source: findings-log/2026-10-13-pool-k-clinic-url-form/FINDINGS.md]

#### Addendum (2026-10-13, from area K residual, issue #78): the denominator is now body-verified at 225

**This closes the residual.** The predecessor left the 2026-10-08 clinic sweep's "one
entry returned the SPA fallback" unexplained and the per-file ledger uncommitted.

**OBSERVED — all 225 map entries resolve as `application/javascript` under the
name `f.u` emits** (one GET per map entry, 225 distinct digests, zero duplicates,
zero empty bodies, zero 5518 B fallbacks; host `carelinkhp.minimed.eu`).
Under those names the corpus is **225** JS chunks. Measurement:
`findings-log/2026-10-13-area-k-clinic-denominator/results.jsonl` (seq 1–225),
`spacing.txt` (body-mtime floor 2.561 s, 0 of 224 gaps under 2.5 s).

**INFERRED (bounded)** — the unexplained 5518 B cell is id 2076 fetched under
its id instead of its emitted name `common.a62bb847b4ea289e.js`, reproducing the
defect measured on the patient corpus (pool K pass req 2 vs req 4). The negatives
in the 2026-10-08 record survive (an HTML shell can only add false hits, never
false misses), and the published conclusions now carry N = 225.

**Successor -> K proper (unchanged):** control-flow mining of the call-sites and
the state-dependent shape of `system.logbook.entry.validation.config`.

#### Addendum (2026-10-14, pool K control-flow pass): call sites and write payload settled

The K-proper successor above is partially advanced by the pool K lane (issue #103),
static only, 0 vendor requests. Recovered from the shipped client corpus
(patient bundle `0fb4fbd4…` and lazy chunk `k-9799-ae484032a07c9d4f-js.b`,
digest pinned):

- **Call-site request shapes** — `GET /patient/logbookEntry/filled` and the
  paginated `/patient/logbookEntry` (repeated `type` query param); `POST` and
  `PUT /patient/logbookEntry` with a verbatim body; `DELETE
  /patient/logbookEntry/{id}` with no body; `GET /patient/logbookEntry/last`.
  `addEntry`/`editEntry` pass the built object straight to `http.post`/`http.put`,
  so the wire body is exactly the constructed `result`.
  [source: `findings-log/2026-10-14-pool-k-controlflow/FINDINGS.md` §2]
- **State-dependent write payload** — `attributes` is `null` for the typed
  entries, each of which instead carries its own nested object (sensor
  insertion: `sensorLocation`, `otherSensorLocation`, `timeCapUnscrewed`;
  sensor removal: `sensorLocation`, `otherSensorLocation`, `removalType`,
  `removalReason`, `removalDescription`; …). `attributes` is populated from the
  generic form controls for untyped entries.
  [source: `findings-log/2026-10-14-pool-k-controlflow/FINDINGS.md` §3]
- **Casing corrections** (already in area P, re-anchored to the submission site):
  `timecapUnscrewed` → `timeCapUnscrewed`; `sensorInsertionLocation` is a form
  control name serialised as `sensorInsertionInfo.sensorLocation`.
- **Still token-gated:** read-side echo casing of `/patient/logbookEntry`, and
  the field set of `system.logbook.entry.validation.config`.
- **Remaining work:** `docs/10` row 46 (read-side casing + read `GET
  hcp/patients/{patientId}/logbook/entries`) stays open; the safe successor per
  issue #103 is L (positive control, 0–2 GETs).

#### Addendum (2026-10-14, issue #121): the clinic 225 are swept — and area P's negative is completed, not refuted

**Area K is NOT closed.** This is the clinic half only, and the cross-client
differential it was meant to settle is **not settled** — see the refusal below.

**231 of a 231 cap**, GET only, one host (`carelinkhp.minimed.eu`), **0 requests
to any other host** [source:
`findings-log/2026-10-14-area-k-clinic-controlflow/FINDINGS.md`].

**The corpus did not drift.** 225 of 225 cells returned `application/javascript`,
225 distinct body digests, 0 duplicates, and **0 of 225 differ** from the
sha256s recorded on 2026-10-13. The map was re-derived from the live runtime's
own `f.u` and diffed **by hash**; the `2076 === e ? "common" : e` special case was
read out of the source, and a control confirmed the id-form 404s — docs/09 trap 3
satisfied rather than assumed.

**`system.logbook.entry.validation.config` is RECOVERED — which COMPLETES area P's
negative rather than refuting it.** Area P scoped its claim to *"the reproducible,
hash-verifiable web corpus"* and stated the route literal is followed *"by the
next module; there is no adjacent field definition"*. Both halves hold: `C40` has
**zero property reads** in the eager bundle (0 of 6 logbook constants do; 111 of
188 routes do). P was **right about what it searched**; its corpus was incomplete.
Per the same rule area Z's measurement was kept after a sweep narrowed it — *a
measurement and the inference drawn from it are separate artefacts* — the correct
label here is **completion**, and the earlier "refuted" wording in this addendum
and in the commit subject is withdrawn.

The route constant is in the eager main bundle, but the **call site is in lazy
chunk `9481.6977c1a7bd7461f8`** (module 79481):
`getLogBookConfig(){return this.http.get($.C40).pipe(catchError(()=>of({})))}`
(byte 6,673), stored verbatim as `logbookConfiguration` (byte 15,295) and read
**36 times** as `selectedEntryConfiguration`. The document is an object **keyed by
entry type**, carrying `sensorLocations.options[]`/`freeText[]`, `types`,
`doseUnits.options[]`, `questions[].label`/`.children[].conditionValue`.

**Why area P could not have found it:** in the eager bundle the constant has **0**
property reads outside re-export maps (0 of 6 logbook constants do; 111 of 188
routes do). The control flow lives in a lazy chunk. **This is the same lesson area
K already taught about the patient corpus, on the other half of the corpus.**

**Semantics recovered, values token-gated.** `types` presence makes `removalReason`
required (byte 82,617); `freeText[].triggerOption` selects the conditional
validation on `removalDescription` (byte 99,642); `conditionValue` gates a child
question (`o===i.conditionValue?0:-1`, byte 101k region). The **values** inside the
document are not published and not claimed.

**⚠ A negative that is the useful part: the client cannot tell an empty config
from a failed fetch.** Its own fallback is `of({})`. So a `200` carrying `{}` would
be **equally consistent with a swallowed auth failure** and must not be recorded as
"the schema is empty". Any future sweep of that route must distinguish the two.

**The cross-client differential is NOT reported, deliberately.** S4's committed
`extract-call-sites.py` was run unmodified against the clinic corpus, and it
resolves **220 of 225** clinic call sites as unresolved versus **58 of 233**
patient sites — because the clinic routes through a constant table
(`$.C40`, `$.lwO`, …) where the patient build inlines literals. Comparing the
surviving **5** clinic shapes against the patient's **144** would be meaningless,
so it is not done. The builds were proven distinct first: **0 of 145 shared chunk
ids share a content hash**. Arithmetic stated and checked: patient
`154+20+1+58=233` and `72+49+14+9+0=144`; clinic `5+0+0+220=225` and
`2+3+0+0+0=5`.

**Disclosed rather than smoothed:** on the `t_sent` series, **30 gaps fall under
the declared 2.5 s and 5 under the repo's 2.0 s floor** (min 1.766 s). A kernel
body-mtime series was recorded alongside and shows 0 under either — **and it
cannot settle the question**, because `mtime_gap == t_sent_gap + Δlatency` with
Δlatency swinging by up to 0.895 s, which is larger than the margin under test;
in all five sub-floor cases the +0.653…+0.895 s latency swing is precisely what
lifts those mtime gaps above 2.6 s — the swing does not itself breach 2.0 s, but
the mtime series is therefore not an independent witness. **Both series are
reported and neither is the
authority; no cause is asserted.** Both figures **ARE re-derivable from a clean
clone**, because `results.jsonl` commits `body_mtime_ns` for all 231 rows; an
earlier draft of this addendum said otherwise and was wrong. `body_mtime_ns −
t_sent` spans **[−0.823, +0.356] s, spread 1.180 s** — comparable to the request
latency itself, as a write timestamp should be. ⚠ **Two earlier drafts of this
addendum claimed a constant "3600.000 s" offset here. That was false** and was
introduced by this pass's own first correction round; it is withdrawn. Gaps are
named by seq pair in the log.

**Three instrument defects the pass found in itself**, recorded because a check
that cannot fail is not evidence: a literal detector whose quote-parity flipped
after the first escape (self-test now 6/6, including an absent-token negative);
and **a `scrub-check.sh` that resolved the repo root one level too high, iterated
zero patterns, and printed `PASS`** — now exits non-zero below five parsed
patterns. It also confirms a known-published vendor API key compiled into the
bundle at main byte 3,323,593 is **not** reproduced in any artefact.

**A route-delta negative — and a correction to an earlier draft of this very
addendum.** Counting rule: a route literal is a `hcp/…` or `/hcp/…` string
appearing inside a quoted span, extracted with a **parity-free** anchor
(`"([^"]*hcp/[^"]*)"`) rather than a raw `grep` over raw bytes, because a raw
grep flips quote-parity after the first escaped quote (docs/09 §5 false-hit
class; the same defect is recorded in this pass's own `FINDINGS.md` §5.1).
Set difference is computed under `LC_ALL=C sort -u` — an unsorted `comm` warns
and returns a wrong answer without failing.

| set | count |
|---|---|
| distinct `hcp/` literals in the **eager main bundle** | **184** |
| distinct `hcp/` literals across all **225 lazy chunks** | **3** |
| **shared** | **0** |
| **chunk-only** | **3** — `hcp/countries/dialCodes`, `hcp/patients/checkPhoneNumber`, `/hcp/sso/auth/otc/send` |
| **main-only** | **184** |

**⚠ This addendum's first draft published "168 shared, 1 chunk-only, 0
main-only". That was wrong in all three figures. The verifier caught it; the
correction is kept visible rather than smoothed over.**

**⚠ The first correction's own explanation was ALSO wrong, and is corrected
here.** Round 1 attributed the error to the corpus being incomplete mid-sweep and
said a partial corpus "inflates the shared figure". Both halves are false: a
partial corpus **deflates** shared, and the real defect was the **extraction
rule**. The first draft's rule was a raw byte grep for `hcp/[A-Za-z0-9_/.-]*`,
which reproduces its own erroneous **168** exactly on the complete main bundle.
It silently misses **26** literals that the parity-free rule catches — every
`/hcp/…` leading-slash form, every `((param))` template, the `?`/`=` query
string, and the `" /hcp/linkedPatient"` space-prefixed literal `docs/07` line 65
warns about. A second, separate error compounded it: the main bundle was globbed
onto **both** sides of the set difference.

The generalisable lesson, which is the same one `docs/09` §4 trap 3 records: *a
counting rule that cannot express a form the corpus contains will report that
form as absent, and "absent" is indistinguishable from "not found".*

The substantive conclusion is **unchanged and stronger**: the lazy chunks carry
essentially no route literals of their own. They route through the constant table
in the main bundle — which is the same mechanism behind §4c's 220-unresolved
figure, and the reason the endpoint differential is not reportable. The three
chunk-only literals are not new endpoints: `docs/07` line 47 already attributes
`/hcp/sso/auth/otc/send` to a lazy chunk, and lines 47–48 name the other two as
new literals the chunks contributed.

#### Successor to area K — do the 15 `hcp/configuration/public/*` keys answer?

**Derived from what this pass saw.** The client's own route table carries **15**
keys under `hcp/configuration/public/` (eager main bundle, **module 66703** —
which begins at byte 2,759,689 and owns the export map for these constants;
offsets 2,761,878–2,769,023), and **`docs/07` publishes no per-key verdict for
any of them** —
it publishes the oracle (line 180) and one worked control pair, not which keys
exist. So "the client calls these" is OBSERVED while "these answer" is unmeasured.

**Blocker:** a bounded list already on disk, needing no invention. **19 requests**
(15 keys + positive control `personal/media/config/eu` → 401 + absent control
`zzz.this.does.not.exist.zzz` + case control `CSU.CONTROL.CODES.SETTINGS` vs
`cua.control.codes.settings`), GET only, one host, controls first.

**Closes when:** all 15 carry a verdict under `docs/07`'s own oracle, **and**
`system.logbook.entry.validation.config`'s response is recorded as a **shape**
(members and value types), never as raw content. **A negative counts** — "not
published, and here is the exact reason" closes it. **The `of({})` ambiguity above
is the trap:** a `200` carrying `{}` is not evidence of an empty schema.

**Assumptions (INFERRED):** that the 15 keys in the client's route table are the
complete public config set the clinic app uses. A client may call a subset, so a
404 on a key the client calls would be drift, not absence.

#### L. Recovery of the retired `ipro/hcp` JSF surface

#### Addendum (2026-10-15, from pool L continuation, claim #126): **the window census is complete — 0 of 84 unread — and the family has dates in 2017, 2019, 2020 and 2021**


**188 requests** of the 200 authorised in round 2 (area total **228 of a 240 cap**),
GET only, `index.commoncrawl.org` alone, **zero requests to any Medtronic host**.
**60 of 188 rows failures** (502 ×33, 504 ×24, 400 ×3 — 32%), **54 retries each
with its own row, header capture and three timestamps**; `t_sent` floor **3.536 s**
and kernel-mtime floor **4.156 s** over 187 gaps, **0 under 3.5 s and 0 under the
`>=2 s` floor on either clock**, both series committed in `spacing.txt`. Two
negative durations (`t_done` before `t_sent` — impossible, `docs/09` §4's
corrupt-`t0` class, **no cause asserted**), and both clocks agree the spacing was
honoured at those positions.

**The census is done.** `collinfo.json` publishes **128** indexes, **84** overlap
2013-05-17 → 2022-05-13, and across all three passes of this area **every one now
carries a verdict**: **65 RECORD · 10 ABSENCE · 1 INDETERMINATE** (`-2014-23`) ·
**0 FAILURE** · 8 read by an earlier pass under a row schema this area's reader
does not parse · **0 UNREAD**. `census-84.txt` carries all 128 rows with each
verdict and the pass it came from.

**Eight more crawls carry `/ipro/hcp/*` — 28 members, 2017-06-26 → 2021-09-28** —
dates the corpus previously had **nothing** for: `CC-MAIN-2017-26` (6 members, two
crawl passes of the same three paths on one day), `-2019-35` (3), `-2019-47` (3),
`-2020-45` (6, two dates eleven days apart), `-2021-17` (1),
`-2021-21` (4), `-2021-31` (2), `-2021-39` (3). **Two paths are new to every
corpus:** `/ipro/hcp/privacy.jsf` (**403**, 2021-04-20) and
`/ipro/hcp/login.jsf?bhcp=1` (**200**, 2021-05-06) — the login page captured in
its *queried* form. `CC-MAIN-2021-31` holds the area's only `/ipro/hcp/*` cells
answering **403**. **INFERRED, and labelled because nothing observed separates the
readings:** that those `403`s mark the surface closing rather than a crawler
meeting a gate. The bodies are in Common Crawl and unread; no claim about *why* is
made, and the `403` here is the archived status of a capture, not a probe result.

**This corrects the correction.** The predecessor's pass refuted a "bounded 2020
deployment" reading; **that reading failed the same way** — it read a *sparse*
sweep as a *bounded* one. The statement the completed census supports is the
**negative**, and it is a census now rather than a spread:
**`/ipro/hcp/` is absent from 65 of the 84 in-window crawls**, and from **56 of the
64** this pass read. **The family is not a 2014-and-2020 artifact**: it was being
captured in 2014, 2017, 2019 (×2), 2020 (×3), 2021 (×4) and 2022, on one host,
`carelink.minimed.eu`, across **six paths**.

**What this does not do.** The claim is still **"absent from every crawl this pass
could read"**, and **"absent from Common Crawl" stays disclaimed**: **44 of the 128
published indexes lie outside the window** — **3 entirely before it** (2008–2013) and
**41 entirely after it** (2022-06 onward), `128 − 84 = 44` — and this area has read
**one** of
them, and that one — `CC-MAIN-2022-27` — carried a member. **A member outside the
window has already refuted the window's sufficiency once.** The eight `403`
bodies are unread. `cluster.idx` is still unbuilt. **`CC-MAIN-2018-05`**, which the
first pass selected and never enqueued, is in this pass's queue and **answered: a
readable absence** — control `commoncrawl.org` **200 / 5 records** (seq 82), then
`minimed.eu` domain **404** `No Captures found for: minimed.eu` (seq 83), one
attempt each, no retry.
⚠ **CORRECTED 2026-10-17 (the out-of-window census, #146): "this area has read
exactly **one** of them" is wrong — the figure is two.** `CC-MAIN-2022-21`
(2022-05-16 → 2022-05-29) is also outside the window, and an area-L pass read it
with the same two-cell shape: control `example.com` **200 / 5 records**
(`2026-10-13-area-l-ipro-hcp` seq 26), probe `minimed.eu` **200 / 4 records**
(seq 24), **0** `/ipro/hcp/` members, enumerated at
[findings-log/2026-10-13-area-l-ipro-hcp/FINDINGS.md:374-381]. **Only one of the
two carried a member** — that half stands. The committed inventory in this area's
own log directory carried the right tag all along (`crawl-window.txt`, row
`CC-MAIN-2022-21 … no  prior-L-pass`), so **the prose contradicted a committed
file**: `docs/09` §4's *derived prose contradicting its own source table*, one
level up. Repo-wide the figure is **six** (area M and lane S6 also touched
`-2022-40`, `-2024-42`, `-2025-30`, `-2026-39`) and **38** of the 44 had never been
read by any pass — every figure named, because "this area" and "this repository"
are different populations
[source: findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md §F6].

#### Addendum (2026-10-15, from pool L #126): the census pass — two new crawls, both ends now carried by captures, and area L **closes**

**40 of a 40 cap**, GET only, **`index.commoncrawl.org` alone, zero requests to
any Medtronic host**, ≥ 3.5 s held inside `flock`, measured `t_sent` spacing
floor **4.272 s** over 39 gaps (0 under 3.5 s, 0 under the `>=2 s` floor, 0
negative durations; kernel-mtime oracle 4.035 s, 0 under 3.5 s). **15 of 40 rows
were failures** (502 ×10, 504 ×3, 400 ×2 — 38%), and **a retry is a request**:
12 rows are retries. Evidence:
[source: findings-log/2026-10-14-pool-l-ipro-hcp-census/FINDINGS.md].

**Every cell below is classified under the counting rule that governs this page:**
*a cell is readable as an absence only if some row for that crawl answered 200.*
A failure is labelled a failure and is never smoothed into an absence.

| crawl | control (seq · status) | probe (seq · status · records) | `/ipro/hcp/` | **verdict** |
|---|---|---|---|---|
| `CC-MAIN-2013-20` | 8 · 200 | 9 · 404 | 0 | **readable absence** (host scope) |
| **`CC-MAIN-2014-15`** | 12 · 200 | 15 · **200 · 4** | **4** | **record — new crawl** |
| `CC-MAIN-2014-23` | 16 · 400 · 17 · 502 · 18 · 502 · 40 · 502 | 19 · 404 | 0 | **INDETERMINATE** |
| `CC-MAIN-2015-11` | 20 · 200 | 21 · 200 · 1 | 0 | record, no ipro |
| `CC-MAIN-2016-07` | 22 · 200 | 23 · 200 · 1 | 0 | record, no ipro |
| `CC-MAIN-2017-09` | 24 · 200 | 25 · 200 · 6 | 0 | record, no ipro |
| `CC-MAIN-2019-04` | 26 · 200 | 28 · 200 · 12 | 0 | record, no ipro |
| `CC-MAIN-2020-05` | 29 · 504 · 30 · 200 | 31 · 200 · 3 | 0 | record, no ipro |
| `CC-MAIN-2020-50` | 6 · 502 · **7 · 200** | 7 · 200 · 5 | **3** | **record** (area M's anchor, reproduced) |
| `CC-MAIN-2021-04` | 10 · 200 | 11 · 404 | 0 | **readable absence** (host scope) |
| `CC-MAIN-2021-10` | 32 · 200 | 33 · 200 · 3 | 0 | record, no ipro |
| `CC-MAIN-2022-05` | 2 · 504 · **3 · 200** | 4 · 404 | 0 | **readable absence** — the disputed cell |
| **`CC-MAIN-2022-27`** | 34–36 · 502 ×3 | 39 · **200 · 9** | **1** | **record — new crawl, control failed** |

**Three results, in the order they matter.**

**1. The one contradictory cell is settled, and the disagreement was a
control-ordering artefact.** On `CC-MAIN-2022-05` the control answered **504**,
then **200 with 5 records** on retry, and the `minimed.eu` domain probe sent
immediately after returned **404** `No Captures found for: minimed.eu`. Under the
counting rule that is a **readable absence**. **Both prior readings were true of
their own ledgers and neither was true of the crawl, and neither is retracted:**
the 7crawl pass's Correction records that *its own* two re-issued controls
returned `504`, and pool-L ran a `200`-with-records control but **sent no minimed
probe** and carried its cover across to one it never asked. What moved the cell
is neither ledger alone — it is a control and a probe **on one crawl, in one pass,
in that order** (OBSERVED, seqs 2–4).

**2. `/ipro/hcp/*` reaches 2022-07-03, so the "bounded 2020 deployment" reading
is refuted.** `CC-MAIN-2022-27` holds
`carelink.minimed.eu` `/ipro/hcp/index.jsp` at **`20220703140927`**, **HTTP 200**
(OBSERVED, seq 39). The 2022 end is now carried by a **capture**, 51 days *past*
the 2022-05-13 date `ARCHIVE-URLS §3` records — and past `CC-MAIN-2022-21`, the
crawl the earlier reading rested on, whose window (2022-05-16 → 2022-05-29)
simply precedes it. The earlier reading was not wrong about that crawl; it was
not the nearest crawl that carries the family. **Caveat, stated not smoothed:**
the control gateway-failed 3× here, so this cell is a record behind no succeeded
control — which costs nothing, because a record needs no absence oracle and seq
39 is a `200` on that exact crawl.

**3. `CC-MAIN-2014-15` holds four `/ipro/hcp/login.jsf` captures, all April 2014,
all HTTP 200** — `20140417041651`, `20140423143329`, `20140424054803`,
`20140424231208` (OBSERVED, seq 15). This is the densest cell in the corpus for
this family and the only one holding repeated captures of one path on one crawl.
**INFERRED:** that repeated captures mean a live surface to a crawler — the
records are the observation, the reading is not.

**The family as the corpus now reads it — four paths · one host · five crawls ·
an observed span of 2014-03-10 → 2022-07-03** (both new ends from this pass):

| timestamp | host | path | status | crawl |
|---|---|---|---|---|
| 2014-03-10 | `carelink.minimed.eu` | `/ipro/hcp/login.jsf` | 200 | `CC-MAIN-2014-10` (prior) |
| **2014-04-17 → 04-24 (×4)** | `carelink.minimed.eu` | `/ipro/hcp/login.jsf` | **200** | **`CC-MAIN-2014-15`** |
| 2020-05-27 (×3) | `carelink.minimed.eu` | `index.jsp`, `login.jsf`, `main/home.jsf` | 302 / 200 / 302 | `CC-MAIN-2020-24` (prior) |
| 2020-12-02 (×3) | `carelink.minimed.eu` | `/`, `login.jsf`, `main/home.jsf` | 302 / 200 / 302 | `CC-MAIN-2020-50` (prior, reproduced seq 7) |
| **2022-07-03** | `carelink.minimed.eu` | `/ipro/hcp/index.jsp` | **200** | **`CC-MAIN-2022-27`** |

**The 2013 end stays an absence and stays an absence.** `CC-MAIN-2013-20` and
`-2013-48` are readable absences, the host-scope cells on `-2013-20` and
`-2021-04` are now readable absences too (each behind its own control), and
nothing observed contradicts them. **That discharges
`2026-10-13-area-l-early-crawl-reissue/FINDINGS.md:107-111`** — the third time
the same shape has been run is this time the run that promoted it.

**⚠ The standing INFERRED is unchanged and this pass makes it more load-bearing,
not less.** That `/ipro/hcp/*` names **one** surface over time is **still not
demonstrated**. The 2022 member is a **`.jsp`** and the 2014 members are
**`.jsf`**; the 2020-05 member is a `.jsp` sitting on the same host as the `.jsf`
members, so the shape does not split the family — but one path prefix across
eight years and two server-side technologies (JSF and JSP), on a host that also
serves the patient
portal, is exactly what two corpora agreeing on a string does not establish.
**Assumption:** a shared path prefix implies a shared deployment.

**A third distinct failure shape joins 502/504/503 on this API:** a Python **400**
carrying `ConnectionResetError` (seq 16) *and* one carrying `RemoteDisconnected`
(seq 38), on two different crawls, in one run. `CC-MAIN-2014-23` took **four**
control rows across two control hosts and never produced a `200`, so its `404`
carries no absence weight — **the cell is indeterminate, and that is the finding,
not a gap to be written around.**

**⚠ This pass retracted its own crawl-window count — and the first explanation of
that retraction was itself half wrong.** The published number was **87** where the
answer is **84**, reproducing
`2026-10-13-area-l-ipro-hcp/FINDINGS.md:313-317` exactly. The buggy comparison
made **two opposite mistakes**, because `-` is `0x2D` and sorts below both `0`
(`0x30`) and `2` (`0x32`): it **dropped 2** — the `to` test fails for every 2013
crawl — and it **wrongly included 5**, because the `from` test *passes* for every
post-window 2022 crawl (`'2022-06-24…' <= '20220513'` is true), pulling in
`CC-MAIN-2022-21`, `-2022-27`, `-2022-33`, `-2022-40` and `-2022-49`.
84 − 2 + 5 = 87. **So the rule is restated more weakly and more usefully:
comparing `YYYY-MM-DD` on both sides also gives 84 — full timestamp precision is
not required, and what is forbidden is comparing two different string shapes.**
`AGENTS.md` §6 item 3, caught by re-derivation, and this count is published twice
on this page. No probe, control, cell or verdict was affected; only the
denominator moved, and it moved **toward** the prior figure.

**Why the area closes.** Its close condition was *"the `/ipro/hcp/*` family is
enumerated with a host and a date per member, and the `carelink.minimed.eu` anchor
is either confirmed across the 2013 and 2022 ends or explicitly shown to be a
single-period deployment"* — plus, in claim #126, that every cell is classified as
record / count-absence / **failure** / indeterminate. Both hold: every member has a
host and a date, the 2022 end is now a capture rather than an absence, and all 13
cells are classified with failures labelled as failures. **A negative counts, and
it counted here**: in **7 of the 9** crawls this pass **first read**, `/ipro/hcp/`
did not appear at all — the two exceptions being `CC-MAIN-2014-15` (4 members)
and `CC-MAIN-2022-27` (1 member). **The denominator is stated because two are
defensible:** over all 9 first-read crawls it is **7 of 9**; over the **8
classified cells** it is **6 of 8**, since a `404` behind no control cannot carry
an absence in either direction. Both are given, and they differ by exactly the one
indeterminate cell.

**What closure does not mean.** This is **not** "absent from Common Crawl."
`collinfo.json` publishes **128** crawl indexes, **84** overlap the
2013-05-17 → 2022-05-13 window, **12** had been read by a prior area-L pass, so
**72** were unread when this pass started. This pass first-read **9** of them —
**8 inside the window** and 1 outside it (`CC-MAIN-2022-27`, window
2022-06-24 → 2022-07-07, read precisely because the 2022-end question needed the
crawl *after* the window) — leaving **64 unread in window**. A tenth selection,
`CC-MAIN-2018-05`, was **never queued**: it appears in no `q-*.tsv`, no ledger row
and no header. What the cap actually blocked was the **retry of seq 40**, the
last control attempt, which answered `502` and was re-issued by a loop that found
the cap exhausted. The claim is **"absent from every crawl this pass could
read"**, and the hole in the broader claim stays open and stated.

#### Successors to area L (dated, in place — this page cannot mint a letter)

**S-L1 — CLOSED 2026-10-19 (claim #152). The instrument exists, and the target's
`404` is now a served-and-empty answer rather than an unreadable cell.** The
instrument is `findings-log/2026-10-18-sl1-cluster-servedness/servedness.py`,
committed under its log directory with three subcommands (`pass`, `classify`,
`selftest`) and usable on any named crawl. **The verdict on `CC-MAIN-2014-23`,
OBSERVED on two hosts and in this order:** the crawl is in `collinfo.json`
(**128** published crawls; its window **2014-07-09 → 2014-08-02**, fields
asserted `str`-typed before use); its `cluster.idx` is **SERVED**, `206` with
`Content-Range: bytes 0-8191/153 902 243`; the CDX API answers **`200`** with
**1 785 B** of `google.com` records on that same crawl; and the `minimed.eu`
query then answers **`404`** + `{"message": "No Captures found for: minimed.eu"}`
— the documented absence shape. **The cell retires on the SERVED side: this is
"the index is served and the family is not in it", not "the crawl was
unservable"**, and the two are not interchangeable — `AGENTS.md` §7 records that
`index.commoncrawl.org` TLS-drops from some hosts, so an unreachable host is a
statement about *this box*, never about a crawl. **15 requests of a 15 cap**,
GET only, `data.commoncrawl.org` (11) and `index.commoncrawl.org` (4) only,
**0 to any Medtronic host**, measured `t_sent` floor **3.537 s** over 11
checkable gaps (**0 under 3.5 s, 0 under `AGENTS.md` §8's 2 s floor**), **0
retries spent**, `E[N]` **1.00** for this run — against the **1.25–1.65 span across
the five populations `budget.py` prints** for this API (1.649227 / 1.515625 /
1.421005 / 1.373269 / 1.254848), not a single figure; and **not** a second
population for that model, since **11 of the 15** rows went to the **bulk**
path — 10 of the 13 instrumented, plus the disclosed pre-instrument probe — and
none of them failed
[source: findings-log/2026-10-18-sl1-cluster-servedness/FINDINGS.md §1, §6].

**The locate half did not converge, and that is the recorded negative.** The
`eu,minimed)`-family locate inside `cluster.idx` returned **`UNCONVERGED`** for
both controls at a 3-page budget, so **the control gate did not pass and the
instrument published no family-presence or family-absence verdict for any
crawl** — including the target, whose locate was never run. The bisection
narrowed `CC-MAIN-2022-27` to a **28 991 795 B** window (**18.9% of its
153 702 643 B** file, ≈ 7 further 4 MiB pages) without bracketing the interval;
its `f0 = 0.85` prior landed deep in `org,…`/`pl,…`, which is the wrong place
for a keyspace that is **not uniform over TLDs** (INFERRED, from the three
observed pages). **`UNCONVERGED` is not a negative and was not read as one**
(same log, §5d, §8).

**What S-L1's close condition asked, item by item.** *"served/unserved from
`cluster.idx` for every crawl named"* — **met**: one ranged read per crawl
answers `206` or `404`, and it classified correctly on both controls
(`CC-MAIN-2022-27` and `CC-MAIN-2024-42` both SERVED) against the absent-id
oracle (`CC-MAIN-9999-99` → `404 NoSuchKey`), which is what makes a `206`
readable as a statement about a crawl. *"every crawl a pass names in a negative
carries that verdict alongside its CDX verdict"* — **met for the target**, the
only crawl this pass names a negative for. *"a named crawl that cannot be read
is recorded unservable rather than left as a hole"* — **the branch did not
trigger**: every crawl named was served. ⚠ **And the condition's literal wording
is one this pass argues against**, so its satisfaction is vacuous rather than
demonstrated: S-L1's block says a crawl that cannot be read is recorded
**unservable**, while `FINDINGS.md` §4 argues that `unservable` is the *wrong*
label for exactly that case — a TLS drop is a statement about **this box**, and
the instrument therefore records **`UNREAD-FROM-THIS-HOST`**, which explicitly
**does not discharge** an indeterminate cell. **The condition should be reworded
to name that label**, and until it is, "did not trigger" is all that can be
claimed — the area is not closed on having satisfied it.

⚠ **Correction to this block's own text, on the record.** It named
`CC-MAIN-2024-22` as the readable-absence control. **That crawl's own cited
ledger contradicts it**: its S-L2 row 45 is a **`200`** for `minimed.eu`
carrying **13 records**, not a `404`. `CC-MAIN-2024-22` is a second
`carelink.minimed.eu` member, i.e. a **positive-adjacent** crawl. The
documented `404 No Captures found` is **`CC-MAIN-2024-42`**
(`findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md:349`, behind its
row-25 `200`). The 2026-10-19 pass used `CC-MAIN-2024-42`; claim #152's
descriptor was wrong and is corrected here rather than left standing in a
citation someone will re-read.

**Two buckets, and the instrument refuses to merge them.** `classify` prints
**connection-level failures** (`000`, 5xx, TLS drop, timeout, non-documented 4xx
— a statement about this host, this moment) **separately from served answers**
(`206` on the bulk path; `200`/`301`/`302`/`404` on the CDX API, where `404` is
the documented absence shape) — asserted in code and by `selftest`, which runs
both predicates over every status this API has been recorded producing. A crawl
whose every row failed at connection level is recorded **UNREAD-FROM-THIS-HOST**,
which **does not discharge** any standing indeterminate cell. This pass: **15
attempts, 15 served, 0 connection-level failures**
(same log, §4).


**Blocker:** none — a read of a published index, not a vendor surface.
**Closes when** every crawl a pass names in a negative carries a served/unserved
verdict from `cluster.idx` *as well as* from the CDX API, and a named crawl that
cannot be read is recorded as unservable rather than left as a hole.
`CC-MAIN-2014-23` is the named target: **four control rows, two control hosts, no
`200`** (OBSERVED, this pass seqs 16–18, 40).
**Assumptions (INFERRED):** that `cluster.idx` availability and CDX-API
availability are independent signals, and that a served index with an empty result
is distinguishable from an unserved one. Neither is demonstrated.

**S-L2 — the window census is COMPLETE; what remains is the window itself.**
**0 of the 84 in-window crawls are unread** after the 2026-10-15 continuation, so
this successor is no longer "read more crawls". Same two-cell shape
(per-crawl positive control, then `minimed.eu` `matchType=domain`, `output=json`,
**no `limit`**) was the right one and it worked **188 requests against a
predicted 211** — the corrected per-crawl cost below, budgeted conservatively.
**What is left** *(as S-L2 read it before 2026-10-17 — **superseded in full by the
closure immediately below**, and kept as written so the reasoning survives; both of
its facts are now measured and one of them is wrong, see the correction at the end
of this block)*: **44 of the 128 published indexes lie outside
2013-05-17 → 2022-05-13** — **3 entirely before** (2008–2013) and **41 entirely
after** (2022-06 onward) — this area has read exactly **one** of them, and that
one carried a member. **Blocker:** budget, and the fact that the window is a choice
inherited from `ARCHIVE-URLS`'s two dates. **Closes when** either that
justification is re-examined, or those 44 crawls are read too. **A member outside
the window is the valuable cell** — one has already been found. (per-crawl positive control, then `minimed.eu` `matchType=domain`,
`output=json`, **no `limit`**), continuing with the **64** unread in-window
crawls, in dated batches, against `data.commoncrawl.org` only if a second lock is
held. The crawl list is derived from `GET /collinfo.json`, never guessed.

#### ⚠ CLOSED 2026-10-17 by [`findings-log/2026-10-17-sl2-outwindow-census/`](../../findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md) — **both** halves of S-L2's close condition are met, and the justification does not survive

**114 of a 170 cap**, GET only, **`index.commoncrawl.org` alone, zero requests to
any Medtronic host**, ≥ 3.5 s inside `flock` (`t_sent` floor **3.339 s** over 113
gaps, with **one** gap under the declared delay — which is a corrupt `t_sent`
rather than a short delay: the kernel-mtime oracle puts the floor at **3.992 s**
with **0 of 113** under). **All 44 out-of-window crawls now carry a classified
cell: 40 RECORD · 4 readable ABSENCE · 0 indeterminate · 0 unservable-candidate**,
so the census is complete on **both** sides of the window — **0 of 84 in-window
unread, 0 of 44 out-of-window unread.** **24 of 114 rows were failures**
(502 ×12, 504 ×9, 400 ×3 — **21.1%**), every one labelled a failure and re-issued,
and **23 rows are retries**, each a request with its own row and header capture.

**The census itself reproduces, derived in code.** `GET /collinfo.json` (seq 1,
`200`, 35 226 B) yields **128** indexes; the window count is **84** and the
out-of-window count **44 = 41 after + 3 before**. **This is S-L3's close
condition, satisfied as a by-product of the method the sweep needed anyway:**
comparing `YYYY-MM-DD` on both sides gives **84**, full ISO-8601 gives **84**, and
the area-L dashless-bound variant is re-run and printed as its own **negative
control at 87** — `-` is `0x2D` and sorts below both `0` and `2`.

**The valuable cell: four more out-of-window members, and the family outlives the
window by four years.** All five out-of-window members are on one host,
`carelink.minimed.eu`, and **the four new ones had never been read by any pass in
this repository**:

| crawl | capture timestamp | path | archived status |
|---|---|---|---|
| `CC-MAIN-2022-27` | 2022-07-03 14:09:27 | `/ipro/hcp/index.jsp` | **200** |
| `CC-MAIN-2024-22` | **2024-05-23 08:39:53** | `/ipro/hcp/index.jsp` | **404** |
| `CC-MAIN-2024-26` | **2024-06-24 09:36:38** | `/ipro/hcp/index.jsp` | **404** |
| `CC-MAIN-2026-17` | **2026-04-14 09:26:05** | `/ipro/hcp/privacy.jsf` | **404** |
| `CC-MAIN-2026-25` | **2026-06-10 02:55:55** | `/ipro/hcp/index.jsp` | **404** |

**So the window's inherited justification does not survive, and it fails
asymmetrically.** Its upper bound is `ARCHIVE-URLS` §3's *"last archived
2022-05-13"* for `ipro/hcp/*.jsf`; the last member in the whole published corpus
is dated **2026-06-10** — **4 years and 1 month** past it — and it is a **`.jsp`**
member, so that bound was never on the family at all. Its **lower** bound survives
and is *generous*: the **three** crawls entirely before the window are all readable
absences, and the earliest member is still **2014-03-10**, inside the window. The
window is **loose at the start and four years short at the end.**

**What is now measured, in place of the window:** `/ipro/hcp/` is present in **5 of
the 44** out-of-window crawls and **12 of the 84** in-window, with an observed span
of **2014-03-10 → 2026-06-10** and no member anywhere else — **17 of the 128**
published indexes whole-corpus. **The in-window `12` is re-derived, not inherited**,
and it is **two higher than the figure this page inherited**: `census-84.txt:168`
publishes `11` while its own header at `:161` declares the tally IN-WINDOW-only, and
its list includes `CC-MAIN-2022-27`, which `:119` marks `in_window=no` — the defect
successor **S-L4a** already names, left unreconciled until this pass. The area's own
committed reader (`read-area-l.py census`, which parses the three row schemas its
predecessor could not) re-derives **12 in-window** and **39 in-window member
records**, against `census-84.txt`'s **10** and **35**; the whole difference is two
of the eight `older-schema` crawls, `CC-MAIN-2014-10` (**1** member) and
`CC-MAIN-2020-24` (**3**). **Both figures stand, both are published, and `12` is a
floor** — the reader says so in its own output
[source: findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md §F3c]. **Not claimed:** that the surface is
retired. Every status above is the **archived** status of a capture — not a live
answer, and no body was fetched; a `404` is equally consistent with long
retirement, a gate, and path rewriting, and **nothing observed separates the
three**. INFERRED, and labelled because area L drew the same line for the
in-window `403`s.

**Four corrections to `docs/`, applied in place rather than left standing.** (1)
*"This area has read exactly **one**"* of the out-of-window crawls is **two**:
`CC-MAIN-2022-21` was read too, with a `200` control and a `200` probe carrying
**0** members — only one of the two carried a member. Repo-wide the figure is
**six** and **38 of the 44** had never been read by any pass. The committed
`crawl-window.txt` tagged it correctly all along, so the prose had contradicted a
committed file. (2) This block's own *"exactly one"*, same defect, same fix.
(3) A **third site reached only on verification** — the same sentence, live in
**`docs/10` §1**, which the first pass did not touch; a reader of `docs/10` was
still getting the wrong count, uncorrected and unlabelled. Three sites, all
corrected in place with their correction attached; none deleted.
(4) And the in-window member figure this block published as inherited — **10** — is
**12**, re-derived; see the paragraph above and the log's §F3c. **Four edits, not
two:** the count of corrections a page claims is itself a figure, and this one was
understated.

**What this pass narrows and does not close.** The three pre-window crawls are
**served** — the CDX API answers `200` on the **2008–2009** and **2009–2010**
indexes, which are *older than* `CC-MAIN-2014-23`. So **"the API does not serve
crawls that old"** is now **falsified**, and that cell needs a different answer.
**S-L1 stays open and is not closed here:** this pass did not test that crawl, and
its condition — served/unserved from `cluster.idx` *as well as* from the CDX API —
is untouched. The follow-on this pass *can* name is minted as **AC**.
**Budget 3.3 requests per crawl — not 2 — and take the figure from
`budget.py`, not from prose.** *Counting rule: every `results.jsonl` row whose
crawl is one of the nine first-read crawls, ÷ 9.*

| | figure | how |
|---|---|---|
| **measured** | **3.22** | 29 rows on the nine ÷ 9 crawls |
| **derived** | **3.30** | row failure rate on those 29 rows `p = 13/29 = 0.448`; `probe.sh` sends `N = min(Geom(p), MAXRETRY+1) = min(Geom(p),3)`, so `E[N] = 1 + p + p² = 1.649`; two queries per crawl → **3.30** |

**⚠ The expectation formula this successor used to carry was wrong, and the error
inverted the sentence attached to it.** It read
`(1−p)(1+p+p²) + 3p³`, which expands to **`1 + 2p³`** — an expectation that
*falls* as the failure rate rises. The inner polynomial must be `1 + 2p + 3p²`;
`(1−p)(1+2p+3p²) + 3p³` is the same value, `1 + p + p²`. The published
consequence — "the measured figure exceeds the derived one" — was **backwards**:
under the corrected algebra the derived **3.30 exceeds the measured 3.22** by
2.4%. **Three figures are withdrawn from this successor in turn: "roughly 1.6"
(no derivation at all), "2.4–3.2" (a wrong floor, since 2.4 came from the broken
formula), and the sentence explaining why the measured number was the higher one.**
What survives is the arithmetic above, computed in `budget.py` so it cannot drift
from the prose again. **Checked against a large sample — and the check does NOT have one direction.**
⚠ **CORRECTED 2026-10-15 (verifier round 4): an earlier version of this cell said the
continuation came in "11% below the prediction, the correct direction for a budget"
and that "the model is conservative". Both were wrong, and they were wrong by
conflating two different quantities.** ⚠ **CORRECTED AGAIN 2026-10-15 (verifier round
5): the two percentages in the row below shared one cell and **two different
denominators** — 2.4% was on `measured`, 3.4% on `derived` — and **no denominator
was stated anywhere**, while `budget.py` printed **3.3%**, so the page named the
script as its authority and disagreed with it by 0.1 pp. **The denominator is now
stated once and used throughout: `measured`,** which is `budget.py`'s choice, so
page and script cannot differ again. (The other denominator would give 2.3% and
3.4%; both are correct arithmetic on different bases and only one is published.)

**POPULATION RULES, named in every row** — round 3's finding was that *a published
figure whose population is not named is a typed number wearing a script's name*,
and two rows below were both saying "predecessor" for **two different row sets**:

| id | population | rows |
|---|---|---|
| **S-L2** | every predecessor-ledger row whose crawl is one of the **nine** that pass **first-read**; the 3 re-probed prior-read crawls and the 1 anchor reproduction excluded | 29 over 9 crawls |
| **P-WHOLE** | **every** row in the predecessor ledger, including the inventory fetch and the re-probed cells | 40 over 13 crawls |
| **THIS** | every row in the continuation ledger | 188 over 64 crawls |

| quantity | population | comparison |
|---|---|---|
| **requests per crawl** — measured `rows ÷ crawls` vs derived `2(1+p+p²)` | **S-L2**: **3.2222** vs **3.2985** → measured **BELOW by 2.4%** · **THIS**: **2.9375** vs **2.8420** → measured **ABOVE by 3.3%** | **the sign flips between populations** |
| **mean attempts per query** — `rows ÷ logical queries` vs `E[N]` | **S-L2**: 29 ÷ 19 = **1.5263** vs **1.6492** → observed **BELOW** · **P-WHOLE**: 40 ÷ 28 = **1.4286** vs **1.5156** → observed **BELOW** · **THIS**: 188 ÷ 129 = **1.4574** (**1.46** rounded) vs **1.4210** → observed **ABOVE** | **flips at THIS** |
| **budget headroom** — rows spent vs rows predicted | **THIS**: **188** vs `64 × 3.2985 = 211.1` → **10.9% under budget** | *a third thing, and not the comparison the sentence named* |

**No direction is claimed.** The model is conservative only near the failure rate
it was fitted on; at this pass's lower rate it is slightly optimistic. A single
population cannot license a claim about the error's sign, and both signs are now
published.

**And two figures this cell used to carry are retracted here, by name, because the
table above replaced their sentence without saying so.** At `4c585cd` the cell
published *"the observed mean attempts per query (**1.43** predecessor, **1.45**
continuation)"*. **1.43 was right** for P-WHOLE (`40 ÷ 28 = 1.4286`). **1.45 was
wrong twice** — the continuation's figure is **1.4574**, which is **ABOVE** the
model's 1.4210, not below it, and it rounds to **1.46**. **The corrected pair is
published above**, with each population named; **1.43 and 1.45 are superseded and
neither is silently dropped** (`AGENTS.md` §5 — corrections are preserved, not
smoothed over). **Assumption (INFERRED):** that `p`, measured as the *marginal* row
failure rate, is the per-attempt failure probability a query actually faces — the
divergences above are recorded rather than reconciled, because reconciling them
needs a per-attempt conditional rate this pass did not measure.
**Blocker:** budget, against an API that fails 28–41% of its queries.
**Closes when** every in-window crawl carries a classified cell, or the sweep stops
with the remainder named. **A negative (no `/ipro/hcp/` anywhere else) counts** —
and so does a positive, which is what this pass found twice.
**Assumptions (INFERRED):** that a `/ipro/hcp/` record in one crawl predicts
nothing about the next; nothing here tests that, and the two 2020 crawls holding
records with four empty crawls between them is consistent with either reading.

**S-L4 — one reader for the area's ledgers.** Three passes of this area wrote
**three row schemas** — free-text `role` values in the 2026-10-13 passes,
`ipro_hcp_urls` / `ipro_hcp_members` in one of them, `ipro_hcp` in the two newer —
so **8 of the 84 in-window crawls cannot be re-derived by any script in the tree**
and `census-84.txt` labels them `older-schema` rather than reading them by eye.
This is `docs/11`'s area-Y defect — *the corpus is two sources, not one* — arriving
as a **schema change** rather than a missing file. **Blocker:** none, zero
requests. **Closes when** one script reads every area-L ledger and produces the
census with no manual reading, and the corpus is two sources in the sense that
addendum means. **Assumptions (INFERRED):** that the three schemas carry the same
facts — the free-text roles look like the same queries under other names, but that
is a reading of strings, not a demonstrated equivalence.

**✅ CLOSED 2026-10-15 by [`findings-log/2026-10-15-area-l4-ledger-reader/`](../../findings-log/2026-10-15-area-l4-ledger-reader/FINDINGS.md)
— 0 of a 0 cap, GET/OPTIONS/POST all 0, entirely offline.** `read-area-l.py`
resolves every area-L ledger with **one code path that never reads `role`**: a
row's cell is decided by **what it queried** (the `url=` in `path`, common to
every schema), not by what its author called it. **The three schema names above
are not wrong — they are a count of member-field shapes, and
`read-area-l.py schemas` measures exactly that and returns 3** (rule K2). What the
committed reader could not survive is the **population**, not the shape count:
`2026-10-14-pool-s7-l7crawl` has **no `role` key on any of its 19 rows** (a
`crawl` field instead, and `"200 (curl)"` as a status *string* — so a
`== "200"` test finds **0 of 19** rows), and `2026-10-14-pool-l-crawlcontrol`
carries **no data cell at all**, all 20 of its rows being controls. Both are
area-L work by their own `**Area:**` lines. **⚠ An earlier version of this entry
published "the schema count is five, not three". That aggregate is withdrawn** —
no counting rule produced it; it added a row-schema property to a
query-derivation property. Distinct row key-sets across the population are **10**,
member fields **3**, and the two component facts above stand with their own
numbers (`AGENTS.md` §6 item 7). **Population: 8 ledgers, 380 rows**, counted by
a recorded two-step rule before any row was read — and **`derive.py:169-170` was
reading 6**, missing those two, so **39 rows — 10.3% of the population
(39 ÷ 380) — were not in the corpus the census came from**. `older-schema` is now
emitted **0 times**: all **8 of 8** resolve to a named `ledger seq`, and
**7 → RECORD, 1 → ABSENCE** (`CC-MAIN-2013-48`, behind a `200`).

**⚠ The label had already cost two cells, and this is the finding, not the
cleanup.** The `older-schema` verdict is a bail-out in the committed reader
(`derive.py:182-185`), which called anything without one of three literal `role`
strings `older-schema`; but **`CC-MAIN-2020-24` carries 3 `/ipro/hcp/*` members**
(`2026-10-13-area-l-ipro-hcp` seq 34, `FINDINGS.md:549`, `:265-267`) and
**`CC-MAIN-2014-10` carries 1** (`2026-10-13-area-l-7crawl-reissue` seq 21-22,
`FINDINGS.md:55`) — while `census-84.txt:36` and `:102` score both `older-schema`
with **0** members and omit both from its member tally at `:168`. **Both values
stand.** Re-derived vs committed: RECORD **72** vs **65**, ABSENCE **11** vs
**10**, older-schema **0** vs **8**, in-window members **39** vs **35**, crawls
carrying a member **12** vs **10** in-window (**13** vs **11** counting the one
out-of-window crawl `census-84.txt:168` itself lists). 72+11+1+0 = 84, so the
re-derived tally leaves none unassigned. **The repo already contradicted itself
without any new evidence:** this page's own family table lists both crawls' members
in its two `(prior)` rows — `CC-MAIN-2014-10` / `/ipro/hcp/login.jsf`, and
`CC-MAIN-2020-24` / `index.jsp`, `login.jsf`, `main/home.jsf` — findable with
`grep -rn 'CC-MAIN-2014-10.*(prior)\|CC-MAIN-2020-24.*(prior)' docs/`, **by
content and deliberately with no line number, because this page moves as other
passes land. One of that recipe's rows is this very sentence, which quotes it, so
**no count is printed beside it** — a figure here would be a then-value that moves
every time this page is edited.** ⚠ **Two corrections to this sentence, both recorded because each
replaced one broken citation with another — the failure `AGENTS.md` §6 item 6
names, and the one this pass's own §8a-6 row 4 was written to stop.** It once read
**"lines 1736 and 1738 above"**, stale on the commit it shipped in (those lines are
two successor bullets); the rows are now named above instead. And the replacement
recipe first read **`grep -n '…' docs/` without `-r`**, which GNU grep rejects —
`grep: docs/: Is a directory`, exit 2, no rows — so the fix for a stale pointer
published a pointer that **did not execute**. **The `-r` is load-bearing; the
recipe is quoted with it, and it is re-run verbatim before this page ships.** A
citation that cannot be executed is worse than a wrong line number, because the
wrong number at least fails visibly. **⚠ Every member figure in this sentence — 39 vs 35, 12 vs 10, 13
vs 11, and each crawl's own count — is a LOWER BOUND, not an exact total.** The
evidence is two sentences below and it governs every number printed here; it is
stated here rather than only there because a limit separated from its figure by
other prose reads as an exact figure (`AGENTS.md` §2).

**Assumptions (INFERRED) — the equivalence is NOT closed, and this is the honest
answer.** Measured field by field: all three member shapes normalise to the same
record for **count, path and host**, but **`ipro_hcp_urls` (89 rows) carries no
timestamp and no HTTP status at all** — the `2014-03-10` and `200` the prose
gives for `CC-MAIN-2014-10` live in that pass's `FINDINGS.md`, not its ledger.
**And the five resolved zeros rest on an internal-consistency argument inside
one pass's ledger** (the same field, populated on a sibling crawl, empty on
these) — the bodies that would demonstrate them are outside the tree by
`AGENTS.md` §7. A reader that normalised free text into a schema would have
assumed the equivalence it was asked to test; this one measures the gap instead.
**The defect closes; the assumption stays INFERRED.**

**⚠ `CC-MAIN-2013-48`'s member count is NOT DERIVABLE, not 0.** Its only
member-bearing data row is a **502**
(`2026-10-14-area-l-ipro-early-crawl-supplement` seq 3), and an empty list on a
failed query carries no information — `census-84.txt:20` says a 502 is a FAILURE,
never an absence. The reader now takes member counts **only from `200` rows** and
prints every data row that could not supply one. **No headline number moves
either way** (the cell was `0`, and a not-derivable cell is not carried in the
member tally): RECORD 72, ABSENCE 11, 39 in-window members all stand.

**And every member count published above is a LOWER BOUND, not an exact total.**
A reader cannot distinguish "this crawl holds 3 members" from "this crawl holds at
least 3, and the pass read one page". **Two of the three candidate mechanisms are
measured and excluded, and one is not** — and both measurements are now computed by
a committed script under a stated rule, because a version of this paragraph carried a
count no script produced:

| mechanism | status | measurement — `python3 …/kib-detector.py` |
|---|---|---|
| `limit=` tail truncation | **excluded for 73 of 74** member-source rows | cell **B** (one per crawl, what the reader counts): 74 rows, **68** carry no `limit=`, **6** carry one, and only **1 reached it** — `CC-MAIN-2020-50`, `pool-l-ipro-hcp-census` seq 7, records 5, limit 5. **Carrying a limit and reaching it are different predicates**, and only the second can cut a tail |
| whole-KiB truncation | **excluded** | **0 candidates across 193** successful `200`s. "Successful" means the reader's own `status_of(row) == 200`; the other two obvious rules give **0** (`raw == 200`) and **183** (`raw == "200"`, missing the 10 `"200 (curl)"` rows), which is why the rule is stated beside the number |
| **completeness of the record set** | **NOT MEASUREDABLE OFFLINE** | `docs/10` §1 anticipates it — *"clean for this test is not the same as complete"* — and the bodies are excluded by `AGENTS.md` §7 |

**No upper bound on any crawl's members is claimed anywhere above, and every figure
here is ≥ its stated member count, not =.**

**Successors from this pass:**

**S-L4a — the member tally is mis-scoped, and the fix is a page this pass does
not own.** `census-84.txt:168` publishes **11** crawls carrying a member while
every tally above it is scoped "IN-WINDOW crawls only" (`:161`), and its list
contains `CC-MAIN-2022-27`, which `:119` itself marks `no`. **Blocker:** the
correction belongs in `census-84.txt` and in this area's prose, both outside the
claiming lane. **Closes when** the member tally states its window basis, or
`CC-MAIN-2022-27` is named as the single out-of-window entry.
**Assumptions (INFERRED):** that "crawls carrying a member" was *meant* to be
in-window — the header does not say, and both framings are published rather than
one being chosen.

**S-L4b — every member count is a FLOOR, not an exact total, and the five zeros
need a ledger field that distinguishes "computed, found none" from "not
computed".** **Blocker:** the bodies are outside the tree by `AGENTS.md` §7, so
"does a committed `200` row's member list enumerate every member in that crawl"
is undemonstrable offline. **Closes when** either the bodies are made available
under a disclosure decision, or every ledger row carries the distinction — a
`shape` field as `ipro-hcp` already has, or an explicit `members_computed`.
**Zero requests** for the second route. **Assumptions (INFERRED):** that a boolean
in the ledger is sufficient for the second route; nothing in the tree says a later
pass would populate it.

**S-L4c — one reader for the other committed ledgers.** ⚠ **The heading's "**36**"
is withdrawn (2026-10-19): no counting rule was stated with it and none reproduces
it. The population it means is now named by a command — `git ls-files
'findings-log/*/results.jsonl'` → **50** committed ledgers, of which **8** are
area L's own and appear in this pass's `manifest.tsv`, so the "other" population is
**42**. **That changes what this open successor asks for, and it is recorded here
rather than applied silently: the figure it was scoped against was wrong, and the
scope is now the 42.** Nothing else in the row changes — the blocker, the
`cors-method` half-ledger note, the closer and the zero-request budget all stand. **Blocker, weakened
from "none":** the population contains at least one ledger that is **not
machine-readable** — `2026-10-13-cors-method/results.jsonl` is **16 of its 24 rows
malformed JSON**, on `main` too (commit `8b7b7e9`) — so a reader that must span
it has to decide what a half-ledger counts as. Recorded, **not fixed**: it is
pre-existing and outside this claim. Otherwise zero requests; apply the same
count-then-read method to every `results.jsonl`.
**Closes when** every committed ledger resolves under the same query-derived cell
rule, or each non-resolving ledger is named with its schema and its reason.

> ⚑ **Correction (2026-10-20) — the census figures above are anchored, not live.**
> The `50` and `42` in this block were measured at **`5f37668`**, and they are correct
> *there*. They are **not** correct at any head that adds a ledger, because
> `findings-log/2026-10-17-area-aa-appversion-axis/results.jsonl` — committed by area
> AA, PR #155 — makes the population **51** at **`ad376d8`**. Rather than bump the
> numbers (which would be false again the moment PR #154 merges, adding
> `findings-log/2026-10-18-sl1-cluster-servedness/results.jsonl`), both readings are
> published with the commit each belongs to:
>
> | reading | at `5f37668` (measured) | at `ad376d8` (after AA's merge) |
> |---|---|---|
> | committed ledgers | 50 | 51 |
> | excluding the 8 area-L ledgers | 42 | 43 |
> | refused by the reader | 18 | 19 |
> | `findings-log/` top-level entries | 65 | 66 |
>
> **Counting rule**, unchanged and re-derivable at whatever head you hold:
> `git ls-files 'findings-log/*/results.jsonl'` — population = one such file; an item
> = one such file; a pass = exit 0; fail-closed = non-zero with a named reason.
> **The 19th refusal is area AA's own ledger, refused by design**: its schema carries
> no `http_status`, so it is a *known member* of the population, not an unexplained
> gap. **Two figures survive by coincidence and are not evidence the census is
> stable**: `66 − 51 = 15` still holds, and "not one traceback" still holds across all
> 51 (every exit ∈ {0, 2}).
>
> **The durable property, which is why this is anchored rather than restated:**
> **every merge that adds a `findings-log` ledger moves this census**, so any
> unanchored figure about it is false by construction one merge later. Carried to
> successor **AF** below.
**A negative counts.** **Assumptions (INFERRED):** that the other passes' schemas
are independent of area L's — different passes, different days, and nothing in the
tree asserts the schema set is closed. **Measured here and worth carrying into
that pass:** area L's own population was **not** the 6 its name rule most
obviously suggests but **8**, so expect the slug rule and the `**Area:**` line to
disagree, and report both.

**S-L4d — "absent from 65 of the 84" reconciles with neither reading, and the
sentence is in three places.** The **area-L addendum above** (this area's prose),
this page's **Closed-area row `L`**, and **`docs/10-open-questions.md` §1** all
publish it, while the same rows publish `65 RECORD · 10 ABSENCE · 1
INDETERMINATE` — so the `docs/10` row **contradicts itself inside one table row**.
Under the committed census the absent count is **19** (84 − 65); under this pass's
re-derivation it is **12** (84 − 72). **65 is neither** — it is the census's RECORD
cell read into the absent slot. **Find all three with
`grep -rn 'absent from 65 of the 84' docs/`** — deliberately no line numbers here,
because this page moves as other passes land and a pointer into it went stale
before. (⚠ an earlier version of this successor pointed at `:2170`, which does
**not** contain the sentence — it is the area-F dedicated-routes addendum. The
finding was right; the pointer was wrong.) **Blocker:** all three are out of this
pass's lane (`docs/10` §1, this area's prose, this page's Closed table).
**Closes when** one reading is chosen on stated grounds and the other two retired
with their arithmetic shown, or the sentence is re-derived from a named verdict
rule. **Zero requests.** **Assumptions (INFERRED):** that "absent from X of 84"
means *no member found* rather than *no `200`-bearing probe* — the two coincide
only if RECORD and member-carrying are the same set, and this pass's own
re-derivation shows they are not (**12** crawls carry members; **72** answered
`200`). **Stated because this pass hunted this exact class twice and missed a
third instance on the same page.**

**S-L4e — `account.py` is handed on broken, and this successor exists so it is not.**
`docs/10` §1's own successor tells the next pass to run that tool over **"every other
committed CC ledger"**. Run exactly that way, it **crashes on a member of this very
population**: `2026-10-13-area-l-ipro-hcp` seqs 1–4 carry a **null `t_sent`**, and
`account.py`'s `spacing()` called `strptime(None)` → `TypeError`. This pass did not
fix it — another lane owns that file — and **that is why this successor exists**:
recording the crash as observed is not enough while the row naming the tool still
points the next pass straight at it. **Blocker: none — the closer is a maintainer
decision, and
the earlier wording here ("the fix belongs to the lane that owns `account.py`") named
neither an owner nor a route, so it described the crash without stopping anything.**
`account.py` is a committed analysis script, not a live surface; the next pass that
runs it is whoever reads `docs/10`. **Closes when** EITHER the tool tolerates an
absent `t_sent` — the spacing oracle needs only the rows that have one, so skipping
them is sufficient and correct, not a loosening — OR the `docs/10` §1 successor is
reworded to name the ledgers it can read, which costs nothing and is the smaller
change. **Zero requests either way.** **Assumptions (INFERRED):** that the null is
a malformed row rather than a deliberately blank field — 4 of that ledger's 44 rows,
all at seqs 1–4, and nothing in the tree says which. **Not fixed here.**
⚠ **Three clauses of the entry above are superseded — *"This pass did not fix it —
another lane owns that file"*, the `account.py:109` line number (which this change
invalidated, since `account.py` is a file this correction edits; the call is named by
function instead), and *"**Not fixed here**"* — and this successor is CLOSED
2026-10-17: the
first branch of its own closer was taken, not the cheaper reword.** `account.py` now
tolerates an absent `t_sent`: `parse()` returns `None` for a non-string rather than
letting `strptime(None)` raise `TypeError`, `spacing()` skips the two pairs touching
a row that carries no timestamp **and prints how many it skipped**, and the
inverted-row test reads both keys with `.get()`. **All eight area-L ledgers open
under `python3 findings-log/2026-10-14-lane-s6-public-index/account.py <ledger>`,
run from the repo root** — the ledger path is root-relative, so the bare
`python3 account.py <ledger>` form resolves against the script's own directory and
exits 2. A second crash fell out of the same verification — a 0-row ledger raised
`IndexError`; it now says in words that such a ledger records a pass that sent
nothing. ⚠ **Two claims this paragraph carried are withdrawn.** **"The newest
committed CC ledger in the repository"** is deleted rather than reworded
(`AGENTS.md` §1): it is false at this head, and it had no committed ordering behind
it — `2026-10-15-pool-l-ipro-census-cont` is CC-bearing and carries the same date as
the 0-row ledger, so "newest" named nothing. And **"all eight"** is the area-L
population, a proper subset of what `docs/10` §1's successor actually asks for
(*"every other committed CC ledger"*): run over the population
`git ls-files 'findings-log/*/results.jsonl'` names — **50** committed ledgers —
this tool reads **32** and fails closed with a named reason on **18**, **not one
traceback**. Before this pass, over those same 50, **24** read and **26** died with
an unhandled `KeyError` or `TypeError`. **A ledger this tool cannot read is a gap in
the record, not a negative result**, and it now says so and exits 2 rather than
raising.

> ⚑ **Correction (2026-10-20) — same census, anchored.** The `50`, the `18 refused`
> and the `65` in this row were measured at **`5f37668`** and are correct there. Area
> AA's ledger (PR #155) makes them **51 / 19 / 66** at **`ad376d8`**, and PR #154 adds a
> 52nd. Both readings and the counting rule are published at the
> **S-L4c correction above**; they
> are not restated here, because a second copy is a second thing to falsify. The
> `32 read` figure is **unaffected** — the AA ledger is one of the refusals, not one of
> the reads. **Do not bump these numbers in place**: a per-head figure here is false by
> construction one merge later. (S-L4c is a bolded paragraph opener, not a heading, so
> this cross-reference is plain text on purpose — there is no anchor to link to.)

⚑ **Correction (2026-10-19). The two sentences this replaces — "the population is
named by a command rather than a glob on purpose: a glob in this tree expands to
paths that do not exist" — are withdrawn.** What was measured at **`5f37668`**:
the withdrawn figure **65** is the count of `findings-log/` **top-level entries —
passes, not ledger paths** (`git ls-tree <sha> --name-only findings-log/ | wc -l`
→ **65**), where there are **50** committed ledgers. The population is not
restated here; `git ls-files 'findings-log/*/results.jsonl'` gives it at whatever
head you hold. The **15** difference is exactly the
tracked entries that hold no `results.jsonl` — **14 directories and one tracked
file**, `findings-log/cumulus-v2-spike.md`, which is a `.md` file, not a pass
directory; e.g. `findings-log/2026-10-11-third-party-client-sources/` is a tracked
directory that carries no ledger. **A glob and `git ls-files` name the same 50 files
here, so the counting rule is published as a command to make the population explicit
rather than to correct a glob that was not wrong.** **The census figures did not move because the
enumeration changed — they moved because `account.py` was fixed.** The counting rule
is unchanged and is the command: `git ls-files 'findings-log/*/results.jsonl'` → **50**. **Skipping the rows was the right
fix, not a loosening:** the spacing oracle needs only the rows that carry a
timestamp, and a gap measured *across* a row with none would be a guess. **The
INFERRED assumption above is untouched** — a null may still be a malformed row; the
tool no longer has to assume either way to answer. [source: findings-log/2026-10-15-area-l4-ledger-reader/FINDINGS.md §Correction (2026-10-17) — correction issue #139's eight findings, re-derived at this head]
[source: findings-log/2026-10-15-area-l4-ledger-reader/FINDINGS.md §1, §2b, §6, §7, §7a, §7b, §8a and the correction sections that follow it, §8b, §8c]

⚠ **The other seven of #139's eight findings were already fixed when PR #135
merged** (`aa401b7`, 2026-10-15), by that pass's own **seven** further commits, self-labelled rounds **3–9** — **counted by the filtered command**, `git log --oneline aa401b7^1..aa401b7 | grep -cE '^(24b9601|227a95c|bfc8f55|741cca1|228519f|d88a879|f83137d)'` → **7**, because the **unfiltered** `git log` this sentence first cited prints **12** lines beside a stated seven — a stale
pointer withdrawn, a policy made fatal, an unstated counting rule shipped in
`kib-detector.py`, a reader sentence corrected to the predicate it means, and a
rounding rule that now produces its own figure. **Re-derived at this head rather
than taken from the issue's wording**, with one live instance of the pointer class
found on this page and fixed above. **None of the measurements moved**, and none was
restated. [source: findings-log/2026-10-15-area-l4-ledger-reader/FINDINGS.md §Correction (2026-10-17)]

⚑ **What this correction pass closed, and why it mints no successor.**
**S-L4e is CLOSED above** — the only one of the five S-L4 rows this pass could close,
and it closed by taking its own first branch (fix the tool) rather than the cheaper
one (reword the successor). **No successor area is minted, and the reason is on this
page rather than only in the log: S-L4a, S-L4b and S-L4c are already open rows on
this page and remain claimable, so minting them again would fail
`CONTRIBUTING-research.md` step 7's *Non-duplicate* bar — a new row for work this page
already schedules is a duplicate row, not a successor.** A fourth candidate was
considered and failed the same bar: re-running #139's eight findings as a probe
area. It is **Derived** (the dispositions above give the commands), and it could be
made **Bounded** and **Labelled**, but it is **not Non-duplicate** — it is this
pass's own correction, already executed, and it would ask a next pass to re-probe a
corpus with no host contact to gain. **Bounded** is the bar that also stops a
candidate with no cap: a correction pass that minted a probe successor would have to
name a request budget, and none is derivable from anything on this page. **S-L4d** is
unchanged by this pass and remains open. [source: findings-log/2026-10-15-area-l4-ledger-reader/FINDINGS.md §Correction (2026-10-17) — third pass of this date]

**S-L3 — the census denominator needs a check, because this pass shipped a wrong
one and only a re-derivation caught it.** A one-command verifier for the
crawl-window count, run against `collinfo.json` with the comparison asserted on
its resolved type rather than on a string's byte order — the same lesson
`AGENTS.md` §6 item 3 records for a hash over a `None` lookup.
**Blocker:** none, zero requests.
**Closes when** the window count is derived by code that cannot silently drop a
boundary year, and the count in prose names the rule it was measured under.
**Assumptions (INFERRED):** that a reusable check is worth more here than the
number it checks.

[source: findings-log/2026-10-14-pool-l-ipro-hcp-census/FINDINGS.md]

---

## How to claim one

1. Open an issue using the **Claim a research area** form (labels
   `research-area,claimed`). State the area id and title from this page —
   if it is not on this page, it is not claimable here.
2. Say what you will probe, the request cap, and what "closed" means for that area.
3. When you have a result — positive **or negative** — open a PR with the finding
   and, if it pins something that must not rot, a regression entry.
4. **Negative results are first-class.** This repo's #84 was closed by proving
   something doesn't exist across 73 paths, 28 key names, and four corpora. That is
   a good contribution.
5. **Your PR must leave this page fuller than it found it.** Close the area into
   the Closed table with its evidence, and add at least one successor area with a
   blocker and a definition of done — minting the next free id (`AA`, `AB`, … now
   that `A`–`Z` is spent) — see
   [`CONTRIBUTING-research.md`](../CONTRIBUTING-research.md) step 7 for the
   template and the quality bar. A weekly job files an issue if this page drops
   below three open areas.

### Why there is no area AA
#### Addendum (2026-10-12, from area Y): the corpus is two sources, not one

Found while building area Y's index, and **the correction the rest of this page depends on** —
see [Why there is no area AA](#why-there-is-no-area-aa). Zero requests.

**`results.jsonl` is not the whole corpus.** Host evidence also lives in
`findings-log/probe-2026-10-08/recon/ORACLE-PROBE-MATRIX.md`, the repo's own "one-request-per-row
log". Area Y read the machine-readable ledgers first and found
`connect/carepartner/v6/display/message` `GET` on **zero** hosts — which would have marked a
correctly-evidenced three-host claim **false**. The matrix carries all three.

Two more traps in reading it: the `namespace` column **already includes `connect/`** (prefixing it
again yields `connect/connect/…`), and some rows carry the version in the path tail while others
leave it to the `ver` column. And the index's `--coverage` lookup originally returned **before**
the matrix was merged, so it answered from a smaller corpus than the report printed beside it —
**the same "check that cannot fail" shape this page already warns about**.

**Blocker:** none, zero requests. `audit-index.py` (in the area Y log) merges both sources and
emits both readings where a matrix row is ambiguous, so a claim can never be marked unevidenced
because a parser guessed.
**Closes when:** the two sources are documented as the corpus on this page, and any host-coverage
query reads both.
**Assumptions (INFERRED):** that `results.jsonl` + `ORACLE-PROBE-MATRIX` is sufficient. Other
markdown logs (`VERSION-AXIS.md`, `AWS-GATEWAYS.md`) carry host evidence too; no claim was marked
defective on the index alone.


⚠ **Superseded 2026-10-16 — the namespace now continues past `Z`; see the 2026-10-16
Amendment in this subsection. Kept as written:**

> **Every letter A–Z is now in use** — 0 open plus 26 closed — and the priorities page's own gate
> `.github/ISSUE_TEMPLATE/config.yml`. A two-letter heading therefore fails that count in two ways
> at once: it is invisible to the pattern, and the page's stated count would then disagree with its
> own contents. This was already recorded for the sub-declared-gap question in
> [`docs/09`](09-methodology-and-oracles.md) §4; area Z hit the same wall.

⚠ **Disclosed 2026-10-15 (area R): the Closed table below physically holds 26
rows while the arbiter's pattern measures 25, and the difference is the `S6`
row** — a closed area that fails this page's own rule in exactly the way the rule
two lines above describes. The number is not wrong; it is measured on a stated
pattern, and the pattern cannot see `S6` — ⚠ **both figures are as of 2026-10-15** and move
as rows land (K's row arrived 2026-10-16); re-derive rather than copy. Both figures are given
rather than one
being quietly chosen (`AGENTS.md` §2). Neither is adjusted here: the `S6` row
stays, the counting rule stays, and widening the pattern is a maintainer decision
that `docs/09` §4 already rules out of a research pass — "changing the gate's own
pattern in the same PR the gate passed is not a research pass's side effect". The
residual is a known one-cell divergence, not a hidden one.

> ⚠ **Corrected 2026-10-13 by area M.** This read *"9 open plus 17 closed"*. **The
> words are not mine — `git diff origin/main...HEAD -- docs/ | grep -c 'Every letter A'`
> is 0 — but the values are mine to maintain, because closing area M is what broke
> them.** Measured across the three revisions:
>
> | revision | sentence read | actual | `config.yml` |
> |---|---|---|---|
> | `3166c3a` (this branch's base) | 10 open plus 16 closed | **10 / 16** ✓ | 10 |
> | `cd626d6` (area E merged) | 9 open plus 17 closed | **9 / 17** ✓ | 9 |
> | HEAD (area M closed) | 9 open plus 17 closed | **8 / 18** ✗ | 8 |
>
> So this was **not** a stale sentence I inherited — area E had it right, and my
> own closure took closed 17→18 and open 9→8 while `config.yml` moved 9→8. **8 + 18
> = 26 = A–Z**, both figures re-derived from this page, and `config.yml` agrees.
>
> **This is the third time this exact sentence has been wrong.** Area Z fixed it at
> `fbe5d9b` (from "20 open plus 6 closed" to 19 and 7) and recorded why a green gate
> missed it: `research-checks.py` compares `config.yml` against the **heading** count
> (`^### [A-Z]. `), and **nothing anywhere compares this prose against either number**.
> That blind spot is unchanged, so this will drift again on the next closure unless a
> check is added. **Not added here**: extending the gate's own patterns in the same PR
> the gate passed is a maintainer decision, for the reason `docs/09` §4 already records
> about its count-pattern defect. Recorded as the successor instead.

⚠ **Superseded 2026-10-16 — minting is restored; see the Amendment immediately below. Kept as
written:**

> **So a pass that discovers a successor cannot mint a letter.** The options are: attach it to an
> existing open area as a dated addendum (what area Z did — see area Y), or record it in
> [`docs/10`](10-open-questions.md) §1 as an open question rather than a claimable area. **Neither
> is as good as a real area, and the honest reading is that this repository has exhausted its
> area namespace.** Extending the gate's area pattern to `AA`-style headings is a maintainer
> decision, not a side effect of a research pass — same reasoning as the gate's own pattern in
> [`docs/09`](09-methodology-and-oracles.md) §4.

#### Amendment (2026-10-16, maintainer): the namespace continues past Z — successors mint as `AA`, `AB`, …

> **The maintainer decision the paragraphs above deferred has been taken.** **12 open plus 59 closed** (stated at `eb65889`; the live figures are reported by `python3 scripts/research-checks.py`, not restated here)
stand today (`AL` open — the `/hcp/configuration/` 405 across every host that mounts it;
`AM` minted 2026-11-10 by the PR that closed `AK`, `AK` closed 2026-11-10 by claim #183,
`AG` — `AD` minted 2026-10-19 by lane sl1 and closed 2026-11-10 on claim #164,
stand today (`AL` — `AD` minted 2026-10-19 by lane sl1 and closed 2026-11-10 on claim #164,
`AB` minted by lane l2 and closed 2026-11-10 by this PR, `AG` minted 2026-11-10 by the
pass that closed `AB`, `AC` closed 2026-11-10 by claim #168, `AE` closed 2026-11-10 by
claim #161, `AF` closed 2026-11-10, `AG` closed 2026-11-10 by claim #179, `AI` closed
2026-11-10 by claim #181, which minted `AO` as its successor; counted from the
`^### [A-Z]{1,2}.` headings with
`python3 scripts/research-checks.py`, not inherited).

> **Amendment (2026-11-11, from area AY's close).** The count moved at that head; the 2026-12-05 BH close re-derived the live figures to **12 open plus 59 closed** at that time, and
one thing about it is disclosed rather than smoothed over.

**`AQ` was minted twice.** The `hcp/patients/` area **claimed it first (issue #199, 01:05:47)**
and **merged it (PR #203, 01:38:33)**, closing as the `| AQ —` row; the `OPTIONS`-per-route area
took the same letter as a heading at 01:23:30 and has **not merged**. Neither PR saw the other —
exactly the collision the "Letter allocation" note above warns about, caught this time by the
closing pass. Under merge order the `hcp/patients/` area keeps `AQ` and the `OPTIONS` one is
**`AY`**, so the table carries one `AQ` row and one `AY` row and no letter appears twice. Areas AR
and AS mean the `hcp/patients/` pass when they say "area `AQ`".

**Why open did not fall.** Closing `AY` removed one `###` heading and minting `AZ` added one, so
**9 open** is unchanged while **closed** rose by one to **43**. A closing pass that mints a
successor is count-neutral on the open figure by construction; the Closed table is the half a
reader can check against the row count.

**Amendment (2026-12-05, from area AT's close).** AT closed **negative** on claim #253 and the
next bounded successor was minted as **AZ**, so `### ` headings stay at **12** and the Closed
table rises to **52**; both live count sentences above were re-derived, not inherited.
⚠ **An id collision in the older prose is disclosed rather than smoothed over.** The amendment
above says AY's close "minting `AZ` added one", and the `| AY — |` closed row names **AZ** as
its successor for *"whether the preflight is edge-generated or route-derived"* — but this head
carried no `### AZ.` heading before this PR, and pool lane AT was explicitly reserved that id.
This PR's AZ is the **bare-collection `OPTIONS` portability** question; AY's intended successor
question stays unnamed. The older sentences are preserved as written; the id now resolves to
this area, and that is a mismatch, not an agreement.

**Amendment (2026-12-05, from area BI's close).** BI closed **negative** on claim #263 — the
resolver's argument is the whole wire value, not a truncated prefix — and the next bounded
successor was minted as **`BQ`** (comma-split item trimming on that same call). The `### BI.`
heading was renamed to `### BI (closed …)` so it no longer counts as open; `### BQ.` was added,
so `### ` headings stay at **12** and the Closed table rises to **53**. Both live count sentences
above were re-derived with the gate's own regexes, not inherited; the config `about:` list swaps
`BI` for `BQ`. The earlier amendments' figures are live-count sentences the gate reads, which is
why they carry today's numbers rather than the numbers at their own dates.
**Amendment (2026-12-05, from area BJ's close on claim #264).** BJ closed **positive on
reachability and negative on both gating readings** at 0 requests; its successor **BR** was minted,
so `### ` headings stay at **12** and the Closed table rises to **53**. Both live count sentences
above were re-derived, not inherited; the config.yml `about:` list was re-derived with them.


The authoritative figures are whatever `python3 scripts/research-checks.py` prints — the two
numbers above are quoted from its output at this head, not computed here.
numbers above are quoted from its output at this head, not computed here.
`AK` closed without ever being a `###` heading — it was claimed straight from area AG's
mid-run control — so the open figure did not fall when it closed: it **rose by one**, because
this pass minted `AN` as its successor while `AK` itself never counted toward `open`. The
Closed table grew by one, which is the half of the transaction a reader can check against the
row count.
Both figures are derived, never inherited; re-run `python3 scripts/research-checks.py`. the next bounded successor that clears the step 7 quality bar is minted as a
**two-letter area** (`AA`, `AB`, …) instead of being parked as an addendum or a `docs/10` §1 row.
**`AF` closed 2026-11-10** — its check shipped in `a37f4df` (#159) and the area was never moved
into the Closed table, so the page advertised work the repository already held for two days.
**`AA` was the first such mint** (2026-10-17, [issue #145](https://github.com/NovaLux12/carelink-api-research/issues/145)):
the `android/<app-version>` axis on the two cumulus `.com`/`-trials` hosts — which
had **not** been swept on that axis at base `v13` (⚠ corrected on closing AA, which
this PR did: `.com` had never had the tail varied at any base, and `-trials` only at
`v6` with two tails — see `docs/03` §3b's "What was already swept").
**`AF` was the third** (minted 2026-10-20, by the PR that closed AA, on the `origin/main`
sync — the census anchor below). **`AE` was the second** (minted 2026-10-19 by that same PR, under
[claim #151](https://github.com/NovaLux12/carelink-api-research/issues/151) — the
same claim issue AA was closed under), and is the question AA's cells could not
answer — whether that tail is a lookup table or a threshold.

- The area-counting patterns are widened to `^### [A-Z]{1,2}\.` wherever they live —
  [`scripts/research-checks.py`](../scripts/research-checks.py),
  [`scripts/research-loop.sh`](../scripts/research-loop.sh), and
  [`.github/workflows/priorities-alarm.yml`](../.github/workflows/priorities-alarm.yml) alike.
- The `N + M = 26` invariant is **retired**: every live "N open plus M closed" sentence must merely
  **agree with the page** — heading count, Closed-table rows, and
  [`.github/ISSUE_TEMPLATE/config.yml`](../.github/ISSUE_TEMPLATE/config.yml) — at whatever total.
  The count sentence in this amendment is **live**: `scripts/research-checks.py` parses every
  non-blockquoted "N open plus M closed" and fails on drift, so a minting pass updates it here.
- `S6` stays outside the count exactly as the disclosure above states — it never matched the
  single-letter pattern and does not match the two-letter one, so the physical-row count and the
  measured count keep being given side by side.

This restores what the paragraphs above lost: a bounded successor is a **claimable area** again,
and [`CONTRIBUTING-research.md`](../CONTRIBUTING-research.md) step 7 is the rule that says so.

> **Letter allocation, 2026-10-17.** This area is **`AB`**, not `AA`. Lane l3 minted `AA`
> in PR #148 (`research/discover-3host-matrix`, *the `android/<app-version>` axis*) on the same
> day, and a two-letter id is only a namespace if it is allocated once. Both branches mint
> exactly one area and both touch the same live count sentence below, so the merge queue
> reconciles that one line; it does not need to reconcile the headings.

#### Addendum (2026-10-14, from issue #102): dedicated-route envelopes on `.com` and `-trials` — byte-identical, language-independent

**Derived from 14 GETs across two patient deployments, cap 14/14, controls first,**
`findings-log/2026-10-14-area-f-dedicated-routes-succession/FINDINGS.md`.

- **All three dedicated routes answer `200 application/json` on both**
  `carelink.minimed.com` and `carelink-trials.minimed.com` (controls:
  `/patient/configuration/version` and `/patient/configuration/` both `404` with
  an empty body on both hosts — 4 of 14).
- **Envelopes.** `defaultCountry` → `{"value": <2-char>}` (20 B, same digest
  on both hosts); `recaptcha/key` → `{"value": <40-char>}` (58 B, **different**
  digest per host, consistent with the per-host reCAPTCHA keys already on
  record); `messages/{en,fr,de}` → `{"messages": []}` (22 B, **identical
  digest across both hosts and all three languages**). No language-dependent
  content was observed; the empty array is not an `en`-only artefact.
- **A negative.** No additional 404 shape was produced by this pass — the two
  controls 404 with no `content-type` on both hosts only — so the three-valued
  404 content-type set stays as area E recorded it; this pass does not extend
  it. No regression pin moved.

**Successor (per issue #102):** a pinned cell-digest artefact in any future
per-key sweep (0 requests), so the "0 mismatches" line becomes re-hashable.
**Assumptions (INFERRED):** none beyond the quoted addendum claims.

### AB (closed 2026-11-10) The six direct `/hcp/configuration/*` endpoints — portable, or only on `carelinkhp`?

**What:** the 6 route literals that sit **directly** under `hcp/configuration/` in both
portal builds' route tables, read on the same three deployments lane l2 just swept for the
15 `public/*` siblings: `access/config`, `appContext`, `application`, `productContext`,
`user`, `whitelisted`.

**Why this and not something else.** Lane l2's sweep
([findings-log/2026-10-17-hcp-config-deployments/FINDINGS.md]) closed the `public/*` half on
**15 of 15** and, in the same pass, published — at **zero request cost** — the fact that
**both builds carry an identical 6-literal direct route table**, extracted offline from
assets whose digests were asserted. The candidate list is therefore derived and checkable
before a single request goes out, which is the bar the other candidates on this page do not
clear. `plan.md` in that log prints all six.

**Non-duplicate, and this is the part that matters.** `HCP-CONFIG-SCHEMA.md` §10 says those
six "have been resolved to an existence verdict" — **on `carelinkhp.minimed.eu`, on
2026-10-08**, and §10 is titled *Do not re-run*. So AB is **not** "do they exist". AB is the
question that §10's own scope leaves open and that lane l2's result makes sharp: those six
verdicts are, like the fifteen, a **single-deployment reading**. On the recorded host 3 are
POST-only (`application`, `productContext`, `user` → `405`) and 3 are token-gated
(`appContext`, `access/config`, `whitelisted` → `401`).

**Bounded: 43 requests, and the arithmetic closes.** 6 candidates × 3 hosts = **18**;
4 controls × 3 hosts = **12**; empty-body `OPTIONS` on the 3 POST-only routes × 3 hosts =
**9**; corpus-control re-assertion of the build digests = **4**, one content-hashed asset
fetch per host — the three clinic hosts on `main.fb5f8cb7eb60c4d5.js` and the support host
on `main.759cddab23085086.js`, each asserted against its recorded sha256 **before** any key
list taken from that build is used. **18 + 12 + 9 + 4 = 43**, and the cap is the itemisation,
with no unstated slack. (`OPTIONS` rather than `POST`, on area J's established precedent that
a GET-only sweep cannot see method sensitivity and an empty-body preflight can; `AGENTS.md`
§11 permits the suite's existing POSTs and nothing more, and `OPTIONS` is not a POST.)

> ⚠ **Corrected 2026-10-17, verifier round 2.** This row first read **"Bounded: 44
> requests"** over an itemisation summing to **41**, and described the corpus control as
> **"two build digests"**. Neither number closed against a count a stranger can check
> (`AGENTS.md` §1, §6 item 7): 44 ≠ 18 + 12 + 9 + 2, and l2's own sweep used **four** build
> captures (`b01`–`b04`, one per host), not two — see
> `findings-log/2026-10-17-hcp-config-deployments/plan.md` §Corpus control, which prints all
> four with their recorded digests. **Both defects are the same mistake**: the corpus control
> was counted per *build* where it is performed per *host*, and `2` and `4` are the two ends
> of that. The superseded wording is **preserved verbatim in this blockquote** rather than
> edited away — the same principle `findings-log/` follows at `AGENTS.md` §3, and
> `docs/` carries a dated correction block rather than a silent rewrite for the same reason.

**What would close it:** every one of the 6 carries a verdict under `docs/07`'s oracle **on
each deployment**, with `405`/`401` confirmed per deployment rather than inherited from
`carelinkhp`; the `401` body digest is compared across hosts (the recorded body is
`{"error":{"type":"InvalidToken","group":"AUTH"}}`, 48 B — if a deployment answers `401` with
a *different* body that is a finding, and if it answers `200` that is a much larger one);
and the `OPTIONS` cells establish `allow-methods` per deployment, which nothing on this page
records for this family. **A negative counts** — "the six verdicts are deployment-portable"
closes it as firmly as a positive.

**Assumptions (INFERRED), stated so a pass can falsify them:** that the edge rejects a
header-less request to the direct subtree the way it rejects one under `public/` (untested —
the `412` behaviour was measured only under `public/`, and the header gate may not cover the
direct subtree at all); and that `405` on the recorded host reflects the route rather than a
method filter that differs per deployment. **Controls first per host** settles the first: a
header-absent cell on a direct route is a control here, not a candidate.

#### Closing note (2026-11-10) — CLOSED, and the verdict is a negative

**Closed by** `findings-log/2026-11-10-area-ab-hcp-direct/FINDINGS.md`, claim
[#162](https://github.com/NovaLux12/carelink-api-research/issues/162). **43 of a 43
cap**, `GET` only plus 9 empty-body `OPTIONS`, ≥2.5 s per host inside the shared lock,
**three hosts swept** (`carelink.medtronic.com`, `carelink.medtronic.eu`,
`carelink-support.medtronic.com`) with `carelinkhp.minimed.eu` kept as the recorded
baseline and touched only by the corpus control — which is why the candidate count is
`6 x 3 = 18` and not 24.

**The six verdicts are deployment-portable, 18 of 18 cells** (OBSERVED): `access/config`,
`appContext`, `whitelisted` answer **401** with one 48-byte
`{"error":{"type":"InvalidToken","group":"AUTH"}}` body on all three hosts (one digest,
9 of 9 cells); `application`, `productContext`, `user` answer **405** with 0 bytes and
`Allow: POST, OPTIONS` on all three. **12 of 12 controls reproduced first per host**, so
the oracle is live on each host. Two things this section did not record and the pass adds:
the **9 `OPTIONS` cells all answer 200 with `allow: POST, OPTIONS`** and a 13-byte body
carrying the same list, with **no `access-control-allow-methods` anywhere on this family**
(43 of 43) — so on this surface the method signal is `Allow`, not `ACAM`; and the 401
body digest is the same envelope the repo already records on `carelink.minimed.{eu,com}`
and `-trials` (one source, `AGENTS.md` §2.1).

**Settled and not settled, stated separately.** The second INFERRED assumption above —
that `405` reflects the route rather than a per-deployment method filter — is **settled in
the direction the pass expected**: the three deployments advertise the identical
`Allow`, so what is observed is agreement (the reading that the filter is the route's is
INFERRED from that agreement plus one `server` header across all 43 responses). The first
— that the edge rejects a **header-less** request to the direct subtree the way it does
under `public/` — **was not tested**: every direct cell was sent with the header, and
spending 3 of the 43 on a header-less direct cell would have cost 3 of the 18 candidate
cells the portability claim needs. It is **unmeasured, not answered**, and the honest
statement is only that the direct subtree behaves as `public/` does *when the header is
present*.

**No `docs/07` change.** `docs/07` describes the `public/*` family and the shadow portal's
`/hcp/configuration/{application,user,countries/getAllCountries}` 405s; every sentence it
carries about the direct six is a `carelinkhp` or `.eu` single-deployment reading that
this pass **confirms** and does not move. Recorded in the log's verdict section rather
than edited into a page whose subject is a different subtree.


---




> **Area AT is CLOSED** (2026-12-05, claim #253) — see the Closed table at the foot of
> this page and
> [findings-log/2026-12-05-at-patients-bare-options/FINDINGS.md](../../findings-log/2026-12-05-at-patients-bare-options/FINDINGS.md).
> **Negative: the bare collection is unrouted, and the `GET 404` was the whole answer.**
> `OPTIONS /hcp/patients` answered **`404`, 0 bytes, no `Content-Type`, no `Allow`** on
> `carelinkhp.minimed.eu` — identical on the load-bearing fields to the certainly-absent
> child, while the sibling `OPTIONS /hcp/patients/getPatient` answered **`200` +
> `Allow: POST, OPTIONS`, 13 bytes, sha256 `16f1efa4…`** in the same run. **3 of a 3 cap**,
> empty-body `OPTIONS` only, controls first, measured same-host spacing floor
> **2.728 s** (`t_sent`) / **2.708 s** (body mtime), 0 of 2 gaps under 2.5 s.
> `docs/09`'s "`GET 404` ⇒ absent" reading therefore needs **no** scope note for a
> path that is also a prefix — the positive branch that would have required one
> did not occur. The question as it stood before the run is preserved in the log;
> what the run changed is the successor below.


---

> **Area AZ is CLOSED** (2026-12-06, claim #270) — see the Closed table at the foot of
> this page and
> [findings-log/2026-12-06-az-options-family/FINDINGS.md](../../findings-log/2026-12-06-az-options-family/FINDINGS.md).
> **Negative, and the negative closes it: AT's bare-collection `404` is a
> deployment-family property, not a `carelinkhp` one.** On
> `carelink.medtronic.com`, `carelink.medtronic.eu` and
> `carelink-support.medtronic.com`, `OPTIONS /hcp/patients` → **`404`, 0 B, no
> `Content-Type`, no `Allow`**, identical on every load-bearing field to each
> host's certainly-absent child `…/zz-az3-absent-3141`, while the positive
> sibling `OPTIONS /hcp/patients/getPatient` → **`200` + `Allow: POST, OPTIONS`,
> 13 B, sha256 `16f1efa4…`** on all three, controls first on every host. **9 of
> a 9 cap**, empty-body `OPTIONS` only, `sleep 2.7` inside each per-host
> `flock -w 120`. Spacing, two clocks: `t_sent` floor **2.092 s** with one
> sub-declared gap on the corrupt seq 5 row (`t_done − t_sent` = −0.649 s),
> kernel body-mtime floor **2.799 s, 0 of 6 same-host gaps under 2.5 s**; the
> trusted clock shows no breach and no cause is asserted. So the method axis
> adds nothing on any of the four clinic hosts and `docs/09`'s "`GET 404` ⇒
> absent" needs no scope note for a path that is also a prefix. Successor
> **BS** asks about AQ's *other* POST-only literals' `Allow` value.


---

### AW (closed 2026-12-15) — the `/hcp/` exclusion mechanism is unobservable; UNDETERMINED

**Closed UNDETERMINED FROM REPOSITORY EVIDENCE.** 0 requests; offline review.
The boundary keys on the literal `/hcp/` including the trailing slash
(`/hcp` → 200 fallback; `/hcp/` → real 404; not a mount; no `DirectorySlash`
301; anchored at `^/hcp/` on the normalised path; 0 of 31 recorded 404s carry a
`Content-Type` or body). The three candidate mechanisms — Location selection,
rewrite phase order, configured absence handler — make identical predictions
from outside the edge; distinguishing them needs server configuration or a
vendor-published descriptor, neither in the corpus.
[source: findings-log/2026-12-15-area-aw-exclusion-mechanism/FINDINGS.md]
[source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md]

**Successor minted as DY — Does any vendor-published deployment descriptor,
Helm chart, or public config name the `/hcp/` exclusion or an absence handler?**
Blocker: none for a PUBLISHED source; bounded search of public registries and
vendor docs.

### DY (closed 2026-12-15) — bounded public search found no vendor-published descriptor naming the `/hcp/` exclusion (retired)

**Closed NEGATIVE (bounded search), retired — no successor.** 0 of a 0 cap: 5
web searches and 1 page read, no request to a vendor host. No vendor-published
deployment descriptor, Helm chart, ingress manifest, Apache vhost or public
config names `carelink.minimed.eu` / `carelink.medtronic.eu` or an `/hcp/`
exclusion, absence handler or `Location` handler. One vendor quick-reference
guide (8545-092020) assigns host roles only (patient `carelink.minimed.eu`,
clinic `carelink.medtronic.eu`) — coherence, not corroboration. Recall was poor
(this repo ranked top on 4 of 5 queries): public absence is weak evidence, and
the remaining mechanism question stays answered only at the wire boundary (AW).
[source: findings-log/2026-12-15-area-dy-published-descriptor/FINDINGS.md]

**Retired.** The question is not re-minted: settling it needs a non-public
artefact (archived edge config or incident write-up), not another search.
[source: findings-log/2026-12-15-area-dy-published-descriptor/FINDINGS.md]

### BK (closed 2026-12-15) — absent-object bodies on `clcloud.*` cannot be probed without that leg's token; UNDETERMINED

**Closed UNDETERMINED.** 0 requests; offline review.
`GET https://clcloud.minimed.eu/connect/carepartner/v12/discover/android/3.6`
returns **HTTP 200** with a 282-byte S3 `<Error><Code>NoSuchKey</Code>`
document; v11 (20,345 B) and v13 (20,256 B) serve real JSON; the same path on
`carelink.minimed.eu` is a flat 404, 0 B. Other absent keys require an
authenticated `clcloud.*` token the bridge does not hold for that leg, so
generalisation is not testable in this pass; the caution stands (status-only
scores on `clcloud.*` are unsound where the body is unread).
[source: findings-log/2026-12-15-area-bk-clcloud-absent/FINDINGS.md]

**Successor minted as DZ — With an authenticated `clcloud.*` token and a bounded
absent-key list (≤6 keys, ≥2.5 s spacing), do other absent objects also return
200 with an S3 error body?** Blocker: a `clcloud.*` credential.

### DZ (closed 2026-12-15) — absent `discover` tails do not return `200`+S3 errors; the v13 tail is not an object key

**Closed NEGATIVE.** 6 of a 6 cap, anonymous. On the v13 leg, all four absent
tails returned `200` with **genuine discover JSON** (14.5–19.3 KB), zero S3 error
bodies in five reads; the v13 `3.5` control reproduced 20,256 B `192c47c0…`.
Decisive sentinel: `v13/discover/android/99.9` — a version that cannot exist —
returned a real 18,106 B discover document, so the `{version}` tail is not an
object key on this leg and no tail probe there can prove a version exists.
`v12/discover/android/3.6` anonymous answers `401`, 36 B — confirming BK's
`200`+`NoSuchKey` read was authenticated and is the unbacked v12 base, not a
property of absent objects generally. Floor: 5 gaps ≥2.5 s, 14.08 s wall.
[source: findings-log/2026-12-15-area-dz-clcloud-absent-tails/FINDINGS.md]

**Successor minted as EN — With an authenticated `clcloud` token, do absent
objects on the v12/v14 base paths return `200`+`NoSuchKey`, and what does the
v13 tail actually select on?** Blocker: a `clcloud.*` credential.

### EN. With an authenticated `clcloud` token, do absent objects on the v12/v14 base paths return `200`+`NoSuchKey`, and what does the v13 tail actually select on?

**What is known, labelled and cited.** Anonymous v13 tails always return a
document; v12 anonymous is `401`; BK's authenticated v12 `3.6` returned 282 B
`NoSuchKey` [source: findings-log/2026-12-15-area-dz-clcloud-absent-tails/FINDINGS.md].

**What is missing, and why it matters.** The authenticated half decides whether
`200`+S3 errors are a v12-only base artefact and what the v13 tail keys on.

**Blocker:** a `clcloud.*` credential.

**Closes when:** an authenticated v12/v14 absent key body is read, or the token
cannot be obtained. **Assumptions (INFERRED):** v14 exists behind the token.
**Non-duplicate:** BK recorded one authenticated v12 case; DZ tested the
anonymous leg; EN is the authenticated half.

### BL (closed 2026-12-15) — no PLGM suspend/resume capture; the fourth `plgmLgsState` member is UNDETERMINED

**Closed UNDETERMINED.** 0 requests; offline review.
DP recovered the two `therapyAlgorithmState` vocabularies from a client chunk
(`autoModeShieldState` 3 tokens; `plgmLgsState` 5 tokens: `FEATURE_OFF`,
`REFRACTORY_PERIOD`, `MONITORING`, `SUSPEND_FIRED_PLGM`, `SUSPEND_FIRED_LGS`).
Alarm semantics, analysing **8** `display/message` payloads over **24.2 h**,
records one with `pumpBannerState: [SUSPENDED_BEFORE_LOW]` and `plgmLgsState:
SUSPEND_FIRED_PLGM`, and its §4 maps messageIds 803/808 to the low-SG and
2-hour-maximum suspend names. docs/11's closed BD row claims 4 observed members
with a fourth pending, but its cited log (account-gated-closures) has **0**
`plgm`/`therap` hits; the count is unsettled and `SUSPEND_FIRED_LGS` is
unobserved. Without a captured suspend/resume sequence the fourth member and
the fired-vs-fired distinction cannot be established.
[source: findings-log/2026-12-15-area-bl-plgm-states/FINDINGS.md]

**Successor minted as EA — Across a captured PLGM suspend and resume on
SmartGuard, what sequence of `plgmLgsState` values appears and does
`pumpBannerState` distinguish the two fired states?** Blocker: a continuous
capture spanning an actual suspend/resume.

### EA (closed 2026-12-15) — the GET payload is a 24-byte stub with no algorithm state; undetermined

**Closed UNDETERMINED.** 0 of a 0 cap (shared Area DV's payload): the 24 B body
`{"deviceFamily":"BLE_X"}` contains **zero** occurrences of
`therapyAlgorithmState`, `plgmLgsState`, `pumpBannerState` and
`medicalDeviceSuspended`. No suspend/resume transition was captured and the GET
surface carries no state field at all; a state sequence needs the BLE/cumulus
POST payload. A non-vendor look at the uploader's devicestatus found no loop
algorithm-state field on any row either (one source, not corroboration).
[source: findings-log/2026-12-15-area-ea-plgm-ble-payload/FINDINGS.md]

**Successor minted as EO — From BLE/cumulus POST payloads captured across a
PLGM suspend/resume transition, what sequence of `plgmLgsState` values appears
and does `pumpBannerState` distinguish the two fired states?** Blocker: an
explicit POST capture authorisation spanning an actual suspend/resume.

### EO. From BLE/cumulus POST payloads captured across a PLGM suspend/resume transition, what sequence of `plgmLgsState` values appears and does `pumpBannerState` distinguish the two fired states?

**What is known, labelled and cited.** BL closure: the observed-member count is
unsettled and `SUSPEND_FIRED_LGS` unobserved; EA found the GET payload is a stub
[source: findings-log/2026-12-15-area-ea-plgm-ble-payload/FINDINGS.md].

**What is missing, and why it matters.** The fired-state sequence decides whether
a fourth member exists and whether the banner alone identifies the state.

**Blocker:** an explicit POST capture authorisation spanning an actual
suspend/resume.

**Closes when:** the sequence is recorded; a negative counts. **Assumptions
(INFERRED):** a suspend/resume occurs in a capture window. **Non-duplicate:**
BL/EA read static GET payloads; EO needs the POST stream across a transition.

### BE (closed 2026-12-05) — is the `Auth0SSOConfiguration` / `UseSSOConfiguration` co-presence a **v13** property, or does it hold across the base axis too?

> **Area BE is CLOSED** (2026-12-05, claim #256) — see the Closed table at the foot
> of this page and
> [findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md](../../findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md).
> **Closed on the negative: co-presence is not a v13 artefact in this sample.**
> **OBSERVED, 14 of a 14 cap, GET only, `sleep 2.5` inside the per-host flock,
> controls first on the first host** — at both served bases measured, `v13` and
> `v11`, on both `clcloud.minimed.com` and `clcloud.minimed.eu`, the two keys
> appear together on every `CP[]` entry and no entry carries one without the
> other. The load-bearing cell is `.eu` `v11/android/3.6`: a **different**
> document (20 345 B, raw digest prefix `94b739dda478`, re-deriving the 3-host
> matrix's `.eu`/`-trials` `v11` document) that still carries both keys on all
> three entries. Base `v2` serves **no document** on either host
> (`403 MissingAuthenticationTokenException`, 42 B, no-route digest
> `f249b63cb2fc…`), so it contributes no key verdict. **The two halves are kept
> apart as the close condition demands:** *the keys co-vary at every base where a
> document was served* is answered; *the ADR 0002 guard is inert at runtime* is
> **not**, because that needs a `carelink-bridge` run and no `GET` observes it.
> **19 entries this pass**, plus AO/AH's 67 at `v13`, give **86 entries across
> three bases with 0 lone keys** — one lane, one ledger, one author, no strength
> word (`AGENTS.md` §2.1). ⚠ Two harness defects are disclosed in the log §1a:
> a projection `AttributeError` destroyed the two controls' body projections and
> a recovery re-run overwrote rows 3–14, so `t_sent` is unrecoverable and spacing
> is measured from the kernel header-mtime series (`.com` floor 2.712 s, 7 gaps;
> `.eu` floor 2.636 s, 5 gaps; 0 of 12 under 2.5 s). The log records exactly
> which fields were lost and claims no digest beyond the 12-character prefixes
> printed at send time. Successor: **BN**.
>
> ---

**What is known (OBSERVED).** At base `v13`, across `clcloud.minimed.com`,
`clcloud.minimed.eu` and `clcloud-trials.minimed.com`, **67 `CP[]` entries** — 31 from area AO,
36 from area AH — show the two keys strictly together: `3.5`, `3.6`, `3.7` and `3.8` carry both
on every entry, while `3.4`, `3.9`, `3.10`, `4.0`, `4.1`, `4.2`, `5.0` and three fabricated tails
carry neither. **0 entries** carry one without the other, and every present
`UseSSOConfiguration` holds the literal `Auth0SSOConfiguration`
[source: findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md §4]. So the `??` right
operand is unreachable in that population (INFERRED, from the operator's semantics).

**What is missing.** Every one of those 67 entries is at base **`v13`**. The base axis is not
independent of the tail axis in this repo's records: at `-trials` base `v6` the tail gates
nothing and four tails collapse to one document, and `v11`/`v2` are recorded bases that serve
different documents entirely [source:
findings-log/2026-10-17-area-aa-appversion-axis/FINDINGS.md §3b]. **A document served at
another base could carry the Auth0 key without the `UseSSOConfiguration` selector** — which is
the one state that would make the `??` fallback live — and nothing measured so far rules that
out.

**Blocker:** none on the request side — **≤10 requests**, GET only, no token, no cookie, no
auth, no wordlist: at least 3 bases × 2 tails × 2 hosts, plus **two controls on the host swept
first** (a `v13` cell whose key set is already recorded, and a fabricated tail).

**Closes when:** co-presence is classified at three or more bases on two hosts, with the `v13`
control reproduced first, and the finding states — keeping the two halves apart — whether the
invariant is a base-independent property of the document family or an artefact of `v13`. **A
negative counts:** "the keys co-vary at every base measured" closes it as firmly as finding a
lone key. ⚠ **The client half stays blocked exactly as in `AO`**: whether a lone key makes the
guard inert *at runtime* needs a `carelink-bridge` run, not a `GET`.

**Assumptions (INFERRED):** that a base serving a different document is a place a different
`CP[]` schema could appear, which the `v2`/`v11`/`v13` split makes plausible but does not
establish; and that a 3-base sample can distinguish "invariant" from "coincidence at `v13`",
which it cannot in general — a positive at one other base is evidence of non-invariance, while
a negative at every base probed is bounded by the bases probed.

---

### BN (closed 2026-12-06) — Does the literal `UseSSOConfiguration` value stay `Auth0SSOConfiguration` at base `v11`, and does the `v11` document differ from the `v13` one on any other axis?

> **Area BN is CLOSED** (2026-12-06, claim #273) — see the Closed table at the foot of
> this page and
> [findings-log/2026-12-06-area-bn-v11-literal/FINDINGS.md](../../findings-log/2026-12-06-area-bn-v11-literal/FINDINGS.md).
> **Closed on the negative, with one positive detail.** All **3** `CP[]` entries of the `.eu`
> `v11/android/3.6` document carry the literal `Auth0SSOConfiguration`, so the lookup name
> does **not** change with the base. The positive is that the `v11` document is byte-distinct
> from the `v13` control (20 345 B / raw `94b739dda478…` / tail-erased `a8acd4223ab8…`
> against 20 256 B / `f84886265667…` / `7850cce693d1…`) and advertises one `-trials…/v13`
> base on all three regions where `v13` advertises three region-specific ones. Country count
> (**109**), region set and top-level keys are the same — stated negatives. **OBSERVED,
> 3 of a 3 cap**, GET only, `sleep 2.5` inside the per-host flock, both controls first
> (positive `v13/3.6` key + literal 3/3; fabricated `zz-bn3-absent-3141` a `200` with 0 of 2
> keys), status never used as an oracle. ⚠ A projection defect stored scratch paths in
> `t_sent`/`t_done`; a zero-request repair nulled `t_sent` and used kernel mtimes, disclosed
> in the log §6. **Not established:** any client behaviour, which no `GET` observes.
> Successor: **BV**.
>
> ---

**What is known (labelled and cited).** At base `v13` every present
`UseSSOConfiguration` holds the literal `Auth0SSOConfiguration` (OBSERVED,
[findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md §4]). At base `v11`
the two keys still co-vary on every `CP[]` entry measured — `.com` has neither
key on either tail, `.eu` has both on all three entries of `android/3.6` — and
that `.eu` document is **byte-distinct** from the `v13` present class
(20 345 B, tail-erased digest prefix `a8acd4223ab8` against `7850cce693d1`,
re-deriving the 3-host matrix's `v11` document) (OBSERVED,
[findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md §3, §4]). The literal
**value** at `v11` is **not** recorded: it was in the body projection destroyed
by that pass's ledger-overwrite defect, and the log says so rather than
back-filling it (same source, §1a, §4).

**What is missing, and why it matters.** `??` resolves on its left operand
whenever the selector is present, but the *name* it resolves to is the
`UseSSOConfiguration` value. A non-`v13` document that uses a different literal
would change which config file the client looks up even though the key-membership
invariant holds — which is exactly the distinction BE kept open. The second
half is smaller: the `v11` `.eu` document advertises a `-trials` base and 109
countries, against `.com`'s fallback document's 99; whether that is one more
axis on the document family or a consequence of the base is unmeasured.

**Blocker:** a **bounded re-read of one cell** —
`GET https://clcloud.minimed.eu/connect/carepartner/v11/discover/android/3.6`,
GET only, ≥2.5 s, no token, with the body reduced to per-entry
`UseSSOConfiguration` values, bytes and a tail-erased digest. The 0-request
re-read the claim contemplated is **not available**: bodies were transient and
the values were lost, so the log records the loss and this area buys exactly one
new observation. Do not commit the raw body.

**Closes when:** every present `UseSSOConfiguration` in that document holds the
literal `Auth0SSOConfiguration`, **or** a different literal is named with its
`file:line` in the projection. **A negative counts** — "the literal does not
change with the base" closes it as firmly as a difference. The advertised-base
and country-count half closes when the one re-derived document records both
values alongside the literal.

**Assumptions (INFERRED):** that the `v11` document is stable between the
2026-12-05 pass and the one re-read — one earlier pass re-derived the same raw
digest, which makes this likely but does not establish it; that the literal is a
function of `(host, base, tail)` with no fourth input, which the key-membership
cross-product is consistent with but does not test; and that the literal at
`v11` is a statement about lookup values rather than a second gate elsewhere in
the request path — no cell varies anything but the base and tail.

**Non-duplicate:** AO and BE measured membership across three bases and two
hosts, but the only recorded *literal* is AO's at `v13`; no committed ledger
carries a `v11` `UseSSOConfiguration` value (`2026-10-17-discover-3host-matrix`
and area AA record only a 100-byte body head and digests for `v11`). No
`### BN.` heading or `| BN —` row exists elsewhere on this page.

---

> **Area BH is CLOSED** (2026-12-05, claim #262) — see the Closed table at the foot of
> this page and
> [findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md](../../findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md).
> **Split verdict: negative on the resolver, positive on reachability.** Both build digests were
> asserted before extraction. All **10 export call sites per build** (20 total, from three
> importing modules per build) were enumerated by byte offset: the `AI` export reads only
> `SENSOR`/`StandaloneCGM` and returns **null** for all four long keys, but `dZ` flattens
> `Object.entries(I.PUMP)` and `checkDeviceModel` reads the static table through
> `97298.Zc → 42205.Zc → 68462.Z`, returning the label **`Pump`** for each. `dZ`→`Mk` yields
> `MiniMed™ 780G` if the runtime config table carries the rows (INFERRED). **0 of a 0 cap** —
> no GET, no OPTIONS, no network; `results.jsonl` empty because no request was sent. Controls:
> `MMT-5100JC1` → `Synergy Sensor` through `AI`, fabricated `MMT-9999XZZ` → null on both readers.
> The area's own "three call sites" premise was the three *importing modules*, not three
> invocations; no lazy chunk was read. The question as it stood before the run is preserved in
> issue #262; what the run changed is the successor below.

### BI (closed 2026-12-05) Does the client pass a 13-character `SKU-` code to the device-table resolver, or the 8-character prefix?

> **Area BI is CLOSED** (2026-12-05, claim #263) — see the Closed table at the foot of this page
> and [findings-log/2026-12-05-bi-sku-truncation/FINDINGS.md](../../findings-log/2026-12-05-bi-sku-truncation/FINDINGS.md).
> **Closed NEGATIVE on the hazard: the resolver's argument is the whole wire value, not a
> truncated prefix.** The call sites pass `sensorModel.split(",")` / `deviceModel.split(",")`
> straight from the patient object, with no pre-call cut, in both digest-asserted builds; module
> 1287's `slice(0,8)` is a fallback *inside* the resolver after a whole-key miss. Simulating it
> gives `SKU-78954-01` → `Instinct™ Go` on the whole path but `SKU-7896` → *null* on the truncated
> one, so a truncated SKU would lose the split to a null rather than rename it. **No rendered
> string is claimed** — no authenticated render and no captured `sensorModel` value exists here.
> ⚠ The claim's "13-character" premise is off by one: the committed `SKU-7895x-01` literal is
> **12 bytes**; 12 > 8 either way. Preserved below as the state of knowledge before the run; the
> successor minted by this close is **BQ**.
>

---

**What is known (OBSERVED, [source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md §6]).**
The resolver accepts either form: a whole key wins, and `U.slice(0,8)` is the fallback. Every one of
the nine `INSTINCT` table keys is 13 characters, so the whole-key branch is the one that fires for
them — **but only if the caller passes 13 characters.** Seven of those nine keys share the 8-char
prefix `SKU-7895` (`78953`–`78959`), and they span **both** product names (four `Sensor`, three
`Go`), so a caller that truncated before calling would collapse the split silently. No captured
request in this repository shows which form is sent.

**What is missing.** Which form reaches the resolver, and therefore whether the `Instinct™ Sensor` /
`Instinct™ Go` split survives contact with real patient data. This is the difference between "the
table draws a split" (recorded) and "the portal displays a split" (never observed).

**Blocker:** it needs either an authenticated page render (a token, so blocked) **or** a client-side
call site that shows the argument's provenance — which is readable offline from the two builds but
was not traced by area AV, whose question stopped at the table.

**Closes when:** the argument to the resolver's `sensorModel`/`deviceModel` inputs is traced to its
source in both builds and stated as either whole-code or truncated, **or** a committed capture shows
the rendered string. **A negative counts** — "the call sites take the value straight from the wire
field" retires the hazard.

**Assumptions (INFERRED):** that the split's *display* is the only thing at stake, i.e. that no other
client path maps these codes; and that area AI's family-map row (which publishes the 13-character
form on the patient side) is evidence about the *patient* plane, not the clinic one this table serves.

---

### CB (closed 2026-12-06). Does a repeated authenticated capture show markers back-filled into an earlier gap — and does that separate zero delivery from unlogged delivery?

**What is known, labelled and cited.** Area CA closed **UNDETERMINED FROM REPOSITORY EVIDENCE** at 0 requests: a **present** marker with an unhandled type falls to `default → 0` in the patient client, whereas an **absent** marker is never iterated by `for (const ue in i.unfilteredEventMarkers)` — the `0` is a contributed value, not a fallback for absence. The five-minute bucket re-derives from `anchor − (287 − index) × 300000 ms` (300,000 ms = 5 min, 288 slots), but v13 drops marker `index` outright, so the bucket is not established for v13 markers (INFERRED). The census found `AUTO_BASAL_DELIVERY` in **8 lines / 5 files**, none describing a live response; the only committed marker observations are `LOW_GLUCOSE_SUSPENDED` structural facts, and the only back-fill accounting is on `sgs`/Nightscout — `isBackfill` is reported on `sgs[]` only. **0** committed marker-gap/back-fill aggregates. [source: findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md §§1–6]

**What is missing, and why it matters.** Whether a marker absent at capture *t* appears in a later capture of the same slot — and, if it does, what delivery it represents. Without that before/after accounting, a consumer cannot tell zero delivery from unlogged delivery from data omitted by this payload, and any basal line interpolated across the gap is untruthful. `bolusAmount` is not established as delivered basal.

**Blocker:** a real authenticated account plus a **reduced, redacted aggregate** of repeated captures that can be committed without a raw payload; no token exchange by this repo and no request budget until such an aggregate exists.

**Closes when:** two or more same-account, same-version captures with a stated count, a counting rule for which slot indices lack which marker type, and a before/after comparison that either shows a later fetch adding markers into an earlier gap or shows the gap persisting. A negative closes it only with both fetches committed in aggregate form. **A negative counts.**

**Assumptions (INFERRED):** that the iterator quoted from the client applies to the v13 marker presentation model; that `isBackfill`-style provenance exists for markers at all (committed evidence shows it only on `sgs[]`); and that the two captures would be comparable despite a poll interval. No mechanism is asserted.

**Non-duplicate:** CA settled only what the repository can and cannot say; `docs/10`'s `markers[]` row covers field names, not gap semantics, and no Closed-table row accounts for repeated marker fetches. **Labelled:** all code facts are SOURCE-OBSERVED through dated logs; the capture outcome is unmeasured.

---


### CC (closed 2026-12-06). Does marker back-fill converge over a longer interval, and can a bucket ever disappear?

**What is known, labelled and cited.** Area CB closed POSITIVE on late arrival: two
same-account `display/message` captures 9.5 min apart went 148 → 150 `AUTO_BASAL_DELIVERY`
minute buckets, with 2 added and 0 removed (OBSERVED). The only artefact committed is a
reduced aggregate — marker type counts and minute buckets, no amounts or identifiers. CA
established that a present unhandled marker's `default → 0` is not a fallback for absence,
and that v13 drops marker `index` so the five-minute bucket is not established there
(SOURCE-OBSERVED / INFERRED). [source: findings-log/2026-12-06-area-cb-marker-backfill/FINDINGS.md]

**What is missing.** Two captures establish that late arrival happens, not its bound or
direction over a longer window. A consumer still cannot say after what delay a slot is
final, or whether a bucket can be withdrawn once present — both matter before any
basal-series representation can claim completeness.

**Closes when:** a third capture, or captures at a substantially longer interval, using
the same minute-bucket counting rule and committing only a reduced aggregate, show either
(a) convergence — no new buckets after a stated delay — or (b) a bucket disappearing.
A negative is a valid close. Amounts, identifiers and raw payloads are never committed.

**Assumptions (INFERRED):** that the same account and route remain comparable across the
longer interval; that minute buckets are adequate to detect withdrawal. No mechanism asserted.

**Non-duplicate:** CB settled only whether late arrival occurs; no Closed-table row
accounts for convergence or withdrawal. **Labelled:** the new capture is OBSERVED, all
reading of it INFERRED.

---

### CG (closed 2026-12-06). What truthful representation of SmartGuard basal serves existing users and new users — and when may Nightscout be written?

**Verdict: NOT VIABLE YET — closed with a design, and no write path.** A truthful
partial representation can be specified for both audiences, but it cannot be
turned into a delivered-basal series while CA's UNDETERMINED on absent markers
and the unsettled delivered-basal semantics stand. **No Nightscout write
path ships before CD settles rendering and CI settles delivered-basal units.**
CE closed 2026-12-06 on *wire presence* and the committed-client-body negative;
it did **not** settle delivered-basal semantics, so the gate below moves from
CE to its successor CI. All design rules below are INFERRED; the
facts they rest on are SOURCE-OBSERVED or OBSERVED as cited.
[source: findings-log/2026-12-06-area-cg-basal-representation/FINDINGS.md]
[source: findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md]

**What is known, labelled and cited.** A **present** marker with an unhandled type
reaches `default → 0` in the patient client, but an **absent** marker is never
iterated — the `0` is a client-contributed value, not a fallback for absence. The
5-minute bucket derives from `anchor − (287 − index) × 300000 ms` but v13 drops
marker `index` (and `id`), so neither bucket nor source id is established for v13.
Two captures supplied a reduced aggregate (170 → 172 markers; 148 → 150
`AUTO_BASAL_DELIVERY`; minute buckets only, no amounts or identifiers); CB's
"back-fill" positive was WITHDRAWN by CC, which OBSERVED 0 markers added inside a
previously covered window across three captures — within-window gaps persist
until they roll out. CA leaves the meaning of such a gap UNDETERMINED, and
`bolusAmount` is a schema field, **not** established as delivered basal.
[source: findings-log/2026-12-06-area-cg-basal-representation/FINDINGS.md §1]

**Representation (INFERRED).** For existing data: one discrete event per present
marker, with an explicit timestamp basis (`reported` / `index-derived` /
`unknown`, since v13 has no `index`); a within-window absence shown explicitly as
`not reported`, never `0` and never filled; **no interpolation** and no
backwards extension of a marker into a gap; a source marker carrying `type`,
route/version, capture provenance and the marker `id` where the version has one
(`not reported` otherwise, never a fabricated surrogate); and a correction path
that re-derives events from the retained source reference if semantics change.
For new users: the same fields captured moving forward from an empty series,
never pre-seeded from `bolusAmount` or a derived grid. `isBackfill` stays on
`sgs[]` until shown to attach to markers.

**Nightscout (INFERRED, gated, not authorised here).** A distinct event type is
required if a write is ever contemplated — a basal event carrying a number would
assert delivery the evidence does not establish. Evidence gates, all unmet:
**G1** CD settles `bolusAmount`'s rendering; **G2** CI settles whether it is
delivered basal — CE closed on wire presence only, not on delivered-basal
semantics; **G3** CA's absence semantics resolve, or `not reported` stays
permanent and absence is never `0`; **G4** every event carries a source marker id
or explicit `not reported` plus a version-specific timestamp basis; **G5** a
documented correction path exists. Until G1–G5 hold: no Nightscout write, no
bridge change, no new event type, no interpolated or zero-filled series.

**Assumptions (INFERRED):** that a marker event is the correct unit; that the
committed aggregates represent a capture; that a future semantics decision can
be applied retrospectively from the retained reference; and that one account's
observations do not generalise (independent count 1 — no strength word used).

**Non-duplicate:** CA settled absence meaning, CB/CC settled window movement,
CD/CE own the `bolusAmount` question. None specifies a representation or a
write gate. **0 requests of a 0 cap**; no value, identifier or token committed.


> **Support note (2026-12-06, claim #305) — support note only, no CK area minted; no standard agreed.** Six live
> checks on one account — presence on every marker, exact `0.025 U` grid, distinct type and
> all-hour presence, a rate bounded by `maxAutoBasalRate` (later qualified by CJ/CM: one fetch showed 17/153 markers at 0.225 U — 2.70 U/h on the 5-min grid — against a 2.4635 U/h field, which the CJ log reads as consistent with 0.025 U grid quantisation (INFERRED), not proof of delivery above the bound; and that field changed between fetches, so it is fetch-time metadata rather than a per-slot historical value), stability across three fetches,
> and glucose-coupled delivery shape — are **OBSERVED live (one source)** and make
> "behaviourally validated auto-basal" supportable, but **do not establish absolute delivered
> units**: every check is internal to one payload, so a systematic scale, an offset, or a
> programmed-not-delivered series would pass all six. The payload holds no delivered-total
> field; the internal basal+insulin sum is scratch-only, and the reservoir `300 → 263.8` pair (committed here as an illustrative amount) is a coherence check, not an independent witness. Ranked candidates, with feasibility, cost and a pre-registered
> judgement criterion each: (1) CareLink Daily Report CSV for the same window — highest
> value, **blocked**: ten authenticated `generateReport` POSTs already returned `400`, and
> **no further attempt is proposed without explicit owner authorisation**; (2) reservoir
> delta over a bounded, closed window with all other consumption accounted for — cheap but
> only a witness if the window is closed; (3) device logbook / therapy history — plausible
> but unmapped, needs a pump-origin provenance statement; (4) other corpus surfaces
> (`reportStatus`, `snapshotTimelinesRange`, INSULIN fields) — alternative views of the same
> numbers, not a second source. Promotion would require an independent producer and artefact
> under `AGENTS.md` §2.1, pre-fixed window bounds and tolerance, and publication of any
> negative. Wording stays "identified and behaviourally validated"; **absolute delivery is
> NOT confirmed**, and no closed row or count change is made. **0 of a 0 cap**; methods none;
> delay vacuous; no identifiers, tokens or glucose values are committed — the single reservoir amount pair above is explicitly disclosed.
> [source: findings-log/2026-12-06-area-ck-validation-standard/FINDINGS.md]


### CH (closed 2026-12-15) — no producer of the v13 marker `data` members in the two local bundles; UNDETERMINED

**Closed UNDETERMINED FROM REPOSITORY EVIDENCE.** 0 requests; offline review.
Two digest-asserted local bundles (`patient-main.js` 3,417,255 B `0fb4fbd4…`;
`6746.c6795ff7e9ff468d.js` 101,594 B `eee8093c…`) have **0 hits** for all six
amount tokens and `iconIdentifier`; `AUTO_BASAL_DELIVERY` twice as an enum
member only; the 7 `unfilteredEventMarkers` hits resolve to two consumers
reading `index`/`type`/`value`/`deliverySuspended`. REA coverage was partial
(`semantic.status = partial`, `truncated = true`, 16,259 semantic unknowns). The
v13 `data` + `views` / 104 `iconIdentifier` surface is an uncommitted live
capture; no shipped producer can be named from the repo.
[source: findings-log/2026-12-15-area-ch-v13-producer/FINDINGS.md]

**Successor minted as DW — Which shipped bundle (digest-asserted, ledger only)
contains a producer or reader of the v13 `AUTO_BASAL_DELIVERY` `data` members?**
Blocker: fetch the v13-era client segment by its public asset route and commit
digest + offsets only.

### DW (closed 2026-12-15) — the live patient bundle has not rotated and carries no v13 amount tokens; its lazy chunk has only the enum

**Closed NEGATIVE for the eager bundle.** 2 of a 3 cap: the patient portal still
serves `main.6595daf83bd6d4b1.js` with sha256 `0fb4fbd4…` (3,417,255 B
decompressed; 1,072,157 B gzip on the wire), identical to the known bundle — no
rotation. All six v13 amount tokens and `iconIdentifier` are **0** in it;
controls: `deviceModel` 27, `ngModel` 39, `insulin` 58,
`getDeviceModelMapping` 2. `AUTO_BASAL_DELIVERY` is 1 enum member in lazy chunk
`6746` (offsets 65511, 65532; module `56358`), `basalRate` 16; `BolusAmount` at
78518 is a producer (`n.sLastBolusAmount = y.amount`), not a reader.
[source: findings-log/2026-12-15-area-dw-current-bundle-token-sweep/FINDINGS.md]

**Successor minted as EL — Across all 211 patient lazy chunk bodies, does any
chunk render `AUTO_BASAL_DELIVERY` data or `bolusAmount` values?** Blocker: the
211 chunk-body corpus (offline sweep; no live request needed if held).

### EL (closed 2026-12-15) — the 211 patient lazy chunks declare `AUTO_BASAL_DELIVERY` but none reads `bolusAmount` or renders it

**Closed NEGATIVE (whole population).** 212 of a 215 cap: 1 control + 211
`GET` bodies from the single host `carelink.minimed.eu`, 2.05 s sequential
spacing (minimum measured gap 2.096 s); the 211 sweep bodies total 2,874,939 B
(all 212 responses incl. the 21,157 B control: 2,896,096 B), 211 distinct
digests across the 212 rows because the control is itself population member 48
and was re-fetched in the sweep at seq 49, 211/211 `application/javascript`.
Token census over all 211 bodies:
`bolusAmount` **0**, `maxAutoBasalRate` **0**, `dataValues` **0**,
`iconIdentifier` **0**; `AUTO_BASAL_DELIVERY` **2** in one body (`6746…`) at
offsets 65511, 65532 both inside one enum declaration; the two marker `switch`
statements omit it. `unfilteredEventMarkers` 7 and `deliverySuspended` 1 (a
read for `LOW_GLUCOSE_SUSPENDED` only) in the same body. Every `*Amount` /
`*basalRate` identifier across the population is enumerated and none is
`bolusAmount` or a max-auto-basal rate. Controls: pinned chunk `de1f782d…`
identical, 211/211 JavaScript, matcher-positive tokens found, fabricated token
0.
[source: findings-log/2026-12-15-area-el-lazy-chunk-basal-token/FINDINGS.md]

**Successor minted as EV — does today's live runtime emit any lazy chunk absent
from AU's 211-name list, and does any new body read `bolusAmount` or
`AUTO_BASAL_DELIVERY`?** Blocker: one runtime GET plus an offline diff and token
scan. Closes when the emitted list is re-derived and any delta chunk censused.

### EV (closed 2026-12-24) — today's live runtime emits a moved population: 221 names, empty intersection with AU's 211; 8 new-id delta bodies carry neither token

> **Area EV is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-ev-chunk-census/FINDINGS.md](findings-log/2026-12-24-area-ev-chunk-census/FINDINGS.md). **The population has moved comprehensively:** today's runtime emits **221** names against AU's **211**, sharing **zero** members (202 ids rehashed, 19 new, 9 dropped). The 8 new-id delta bodies fetched first in emitted order (10 of a 10 cap) contain **0 `bolusAmount` and 0 `AUTO_BASAL_DELIVERY`** (fabricated control also 0); the other **213 delta names were not fetched** and are not implied negative — carried as successor **FE** below.

**What is known, labelled and cited.** The 211 committed chunk names from
2026-11-11 contain no `bolusAmount` and no `dataValues`; the only
`AUTO_BASAL_DELIVERY` hits are an enum declaration in `6746…`
[source: findings-log/2026-12-15-area-el-lazy-chunk-basal-token/FINDINGS.md].

**What is missing, and why it matters.** EL did not re-derive `f.u` from a
current runtime; a chunk emitted or renamed after 2026-11-11 was not in this
census and could carry a reader.

**Blocker:** one runtime GET plus an offline diff and token scan.

**Closes when:** the emitted list is re-derived and any delta chunk is censused,
or the lists agree. **Assumptions (INFERRED):** a new chunk would carry a
`bolusAmount` reader if any does. **Non-duplicate:** EL censused the committed
211 bodies; EV checks whether the population moved since.

### CM (closed 2026-12-15) — `maxAutoBasalRate` varies within 27 minutes, not just by day; what sets it is undetermined

**Closed UNDETERMINED.** 0 requests; offline review of committed observations.
`maxAutoBasalRate` is constant across markers **within one fetch** and re-stamped
at fetch time: over 149 common 5-minute slots, `bolusAmount` was identical in
149/149 while the field moved `2.4635 U/h` → `2.4489 U/h` between 23:53:20Z and
00:20:47Z on 2026-12-15; earlier reads `2.3859` (2026-12-06) and `2.4635`
(2026-12-14). "Changes between days" is contradicted — it changes within 27
minutes; what sets it is not derivable offline (no assignment in any committed
body, no paired settings read).
[source: findings-log/2026-12-15-area-cm-maxautobasal-source/FINDINGS.md]
[source: findings-log/2026-12-15-area-cj-second-day/FINDINGS.md]

**Successor minted as DV — Does `maxAutoBasalRate` track the pump's Max basal
rate setting (2.40 U/h) or a different pump parameter?** Blocker: one fetch
paired with a pump-settings read-back. Closes when a setting value and the field
are compared in the same window.

### DV (closed 2026-12-15) — the GET patient payload on a BLE account is a 24-byte stub; pump settings are behind POST routes

**Closed UNDETERMINED (negative on the GET surface).** 2 of a 2 cap:
`GET /patient/monitor/data` → `200`, 24 B, exactly `{"deviceFamily":"BLE_X"}`;
`GET /patient/connect/data?cpSerialNumber=NONE&msgType=last24hours&requestTime=<ts>`
→ `204`, empty body. Zero keys match `basal|limit`, no `maxAutoBasalRate` value
exists on this surface, so `maxAutoBasalRate` (2.4489/2.4635 U/h) cannot be
compared with any setting. From source (INFERRED): on `BLE_X` the
settings-bearing payload sits behind POST routes (`fetchBleDeviceData` / `post`).
[source: findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md]

**Successor minted as EK — On a BLE_X account, does the POST `connect/data`
payload carry a max-basal/pump-setting field that pairs with
`maxAutoBasalRate`?** Blocker: an explicit POST capture authorisation.

### EK (closed 2026-12-15) — the live `display/message` payload carries no pump-setting field to pair with `maxAutoBasalRate`

**Closed NEGATIVE on the pairing question (POSITIVE on the schema).** 3 of a
5 cap (one capture plus two field scans through the bridge client; all
`POST display/message` v13). The body (64 top-level keys, 203 markers) has
`maxAutoBasalRate = 2.4489 U/h`, `maxBolusAmount = 20`, `basal: null`, and a
two-entry `limits` array that is glucose thresholds (`lowLimit 68`, `highLimit
0`) — not delivery limits. A recursive walk for `basal|tdd|total|limit|max|setting|profile|algorithm|autoMode`
finds no max-basal setting, no TDD, no profile and no pump-settings key;
`AUTO_BASAL_DELIVERY.dataValues` is exactly `{bolusAmount, maxAutoBasalRate}` on
159/159 markers. `therapyAlgorithmState` is present with
`autoModeShieldState=AUTO_BASAL`, `autoModeReadinessState=NO_ACTION_REQUIRED`,
`plgmLgsState=FEATURE_OFF`, `waitToCalibrateDuration=0`, `safeBasalDuration=0`.
`connect/data` is a **GET** in the client and answered `204` empty (DV); the
POST payload route is `display/message`. `maxAutoBasalRate` read 2.4489 at
00:20:47Z and again at 13:20:01Z (2.4635 at 23:53:20Z). No setting value exists
on this surface to pair with the field.
[source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md]

**Successor minted as EU — what pump or cloud quantity sets
`maxAutoBasalRate`, given the live payload carries no setting field?** Blocker:
one paired read of the pump's learned-TDD / auto-basal readout across a ceiling
change. Closes when the quantity and the field are read in the same window.

### EU (closed 2026-12-15) — UNDETERMINED: `maxAutoBasalRate` is not any printed setting and no offline quantity was observed moving with it

**Closed UNDETERMINED, one candidate family eliminated (0 of a 0 cap).** Five ceiling reads give three distinct values 2.3859 / 2.4635 / 2.4489 U/h (3.25 % band); only change bracketed by 27 min 27 s; reads 41 s and 12 h 59 m apart are identical. The printed Maximum Basal Rate on the 14/12 settings page is 2.40 U/h while the field read 2.4635 U/h that day (+0.0635 U/h, +2.646 %), and other reads sit at −0.588 % and +2.038 % — so it is not the manual max-basal setting nor a fixed conversion of it, and no printed setting/daily total explains all three. A fixed fraction of daily total insulin is refuted by the 06/12 vs 14/12 totals; a multiple of daily delivered basal fits to 0.50% on the corrected daily series (06/12 29.700 vs 14/12 30.820 U/day) — inside the ceiling's 3.25 % band; n=2, so not proof; nightly recalculation is consistent with one midnight crossing and unproven. The learned-TDD readout does not exist in the offline payloads. Successor **EZ**.
[source: findings-log/2026-12-15-area-eu-maxautobasal-setter/FINDINGS.md]

### EZ. With two dated Settings pages bracketing a change in `maxAutoBasalRate`, does any printed setting or daily total move with the ceiling?

**What is known.** Offline the manual Max Basal setting and every printed setting/total are excluded as a constant or fixed conversion; the ceiling moved once in five reads across midnight [source: findings-log/2026-12-15-area-eu-maxautobasal-setter/FINDINGS.md]. **What is missing:** a second dated settings snapshot bracketing a change. **Blocker:** catching a ceiling change — sample `display/message` daily until the ceiling moves, then generate one 2-day PDF at each end (cap 6: two generates, two fetches, two display reads; ≥ 2 s spacing). **Closes when:** a printed quantity moves with the ceiling, or every printed quantity stays fixed while the ceiling moves. **Assumptions (INFERRED):** a 2-day report's Settings page is dated inside its range. **Non-duplicate:** EU excluded the max-basal family offline; EZ tests whether any printed settings move at all.

> **Addendum 2026-12-24 (offline corpus pass, 0 of a 0 cap).** A 24-day
> personal capture series of the same v13 `display/message` body (30 Nov–23
> Dec) re-derives the marker schema at scale and reports an INFERRED
> relation: `maxAutoBasalRate` tracks a **trailing median TDD over 7–8 days**
> (r 0.952, permutation p 0.008), matching the vendor booklet's "median TDD …
> recalculated every 6-12 days" wording. That is one account's data and an
> inferred rule, not a vendor statement — so **EZ stays open** and this does
> not close it. Schema + quantum facts (INSULIN `activationType`
> {AUTOCORRECTION, RECOMMENDED}; `AUTO_BASAL_DELIVERY.dataValues` always
> `{bolusAmount, maxAutoBasalRate}`; 763 auto-corrections on a 0.025 U grid)
> are logged in [findings-log/2026-12-24-smartguard-loop-payload/FINDINGS.md].
> The series itself (patient data) is not in this repo.

### EQ (closed 2026-12-15) — expanded CSV report flags add nothing: all-sections body refused 403, accepted CSV byte-identical, three sections only

**Closed NEGATIVE on the CSV flag axis.** 9 of a 10 cap: three all-flags bodies
(twelve `reportShow*` true, one with a thirteenth flag) each returned `403`,
0 B, `x-cache: Error from cloudfront`; the control with `reportShowDataTable`,
`reportShowInsulinAssessment`, `reportShowSettingsHistory` false returned `200`
and a 61,012 B CSV **byte-identical** to the default-flag CSV (sha256
`1084a7b5…87f`), with the same three sections: Pump 74 rows, Aggregated Auto
Insulin Data 2 rows, Sensor 569 rows. Keyword census: `AUTO_BASAL` 0, `TDD` 0,
`Total Daily` 0, `Max Basal` 0, `Total Basal` 0, `Daily Total` 0; the two
`CLOSED_LOOP_AUTO_INSULIN` rows are the only auto-insulin totals, one number
per day (selected/delivered). No per-cycle auto-basal values, hourly split or
settings maximum appears.
[source: findings-log/2026-12-15-area-eq-report-flags-expanded/FINDINGS.md]

**Successor minted as ET — does the same report endpoint with a PDF-format
catalogue value carry the sections the CSV renderer never emits?** Blocker: a
bounded report generation in PDF format. Closes when the PDF's section list is
read, or the format refusal is recorded.

### ET (closed 2026-12-15) — the PDF report is served after ~60 s; settings and daily totals are in it

**Closed POSITIVE.** 17 of a 20 cumulative cap (phase A 6 of 8; phase B 3 of 4;
phase C 8 of 8):
`generateReport` with `reportFileFormat: "PDF"` and the accepted baseline flags
returns 200 / 47 B uuid JSON. At ≈ 4.1 s `reportPdf` returns **200 / 28 B
`application/json`** with only field `status: NOT_READY`; at **60.2 s** the same route
returns **200 / 1,208,193 B / `application/pdf` / `%PDF-1.4`, 9 pages**. With
DataTable / InsulinAssessment / SettingsHistory flags `false`, the PDF carries
Device Settings (Basal 1 active `00:00 1.20 U/Hr`, 24-Hour Total **28.800 U**;
Maximum Basal Rate 2.40 U/Hr; Max Bolus 20.0 U; Active Insulin Time 2:00; CR
0:00 7.0 / 12:00 5.0; ISF 0:00 2; target 6.1; SmartGuard On) and Daily Review
totals (13/12: TDD 76.0 U, Total Basal 35 % / **26.7 U**, Total Bolus 65 % /
49.3 U = Bolus 27.5 U + Auto Correction 21.8 U; 14/12: TDD `--`, Total Basal
`--`, Total Bolus 33.0 U = Bolus 21.3 U + Auto Correction 11.7 U). A 200 alone
is not the file oracle: require `application/pdf` and `%PDF-`. A 19-day
daily-detail PDF request returned 400/100 B (a 2-day control returned 200);
2 days accepted and 19 refused, with the 6–8-day attempts spacing-confounded
and untested, so the accepted window lies in [2, 19) days. The printed daily split does not
match physical reservoir drops and is not reconciled with the marker stream;
later closed by EX/EY.
[source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md]

**Successor minted as EY — with `reportShowInsulinAssessment`,
`reportShowSettingsHistory` and `reportShowDataTable` true, does the PDF render
those sections, and does its daily Total Basal / Auto Correction split
reconcile with the marker stream?** Blocker: one wait-first PDF generation with
those three flags true.

### EY (closed 2026-12-15) — PDF flag behaviour: DataTable renders 25 pages of event detail; InsulinAssessment is accepted but adds no page; SettingsHistory is refused 403

**Closed POSITIVE (10 of a 16 cap across three phases; min observed gap 2.20 s).** `reportShowDataTable:true` alone: generate 200 / 47 B; `reportPdf` at 60.05 s returned **200 / 1,346,480 B / application/pdf / 34 pages** — the nine baseline pages plus Data Table pages 9–33 and Daily Review moved to page 34. Printable detail: per-event `N:` bolus rows, `Auto Correction Bolus set for delivery` annotations, `SmartGuard` meal-estimate blocks; 13 Dec Daily Totals 76.025 = 49.253 + 26.772 U, 39 auto corrections 21.75 U, 126 auto-basal deliveries; 14 Dec has no totals block and stops at 21:36:09Z. `reportShowInsulinAssessment:true` alone: 200, 9 pages, 1,208,204 B, text identical to ET baseline apart from the generation clock (no new section). `reportShowSettingsHistory:true` alone: **403 / 0 B** (all three true also 403 / 0 B). Pages 1–8 are token-identical across renders. A second fetch of the same render 60 s later was byte-identical. The all-three refusal is not decomposed further (no DataTable+InsulinAssessment pair cell); SettingsHistory alone returned 403 in its own cell.
[source: findings-log/2026-12-15-area-ey-pdf-flags-expanded/FINDINGS.md]
### EP (closed 2026-12-15; corrected by ER/RECON 2026-12-15) — marker stream vs the Aggregated Auto Insulin total: arithmetic stands; fills retracted; report row closed by EX

**Closed with arithmetic; corrected by ER/RECON.** 0 of a 0 cap (recomputed from 14–15 Dec read-only `display/message` captures and the 13–14 Dec report CSV; one Nightscout CGM read). 2026-12-14 full UTC day: **153 markers, 23.8 U**, slots 153/288 (53.12%), mean 0.992 U/h over 24 h and 1.867 U/h on present cycles. 2026-12-15 00:00–12:10:46: **107 markers, 16.75 U**, 73.21% of 146.15 slots. Report `Aggregated Auto Insulin Data` delivered: Dec 13 40.303 U, Dec 14 33.682 U. Over 00:00→21:37:47Z the markers are 138 / 22.0 U; over 21:18:43Z 137 / 21.9 U. The pass originally read the 22.0→33.682 gap as ruling out zero-fill and fitted a ~1.2 U/h fill; ER/RECON measured delivered basal over that window at **27.510 U** (30.820 U full day) and refuted both the fill and the zero-fill exclusion. Basal + autocorrections is 39.225 U after correcting CI's 17.825 U (the 0.600 U preceding-day marker removed; Dec-14-only window 17.225 U / 27 markers; full day 21.775 U / 32 markers). Marker amounts agree across captures on 149 and 52 common slots. The 33.682 U row composition is **closed by EX** (auto-basal records + delivered auto-corrections).
[source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md]
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md]
[source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md]
### ER (closed 2026-12-15; corrected by RECON 2026-12-15) — marker-less slots carry no measurable basal; the marker stream alone under-counts basal because INSULIN markers carry a quantum

**Closed POSITIVE on the zero-fill; corrected accounting (0 of a 0 cap).** Reservoir mass balance computed from the read-only Nightscout export used the treatment feed's bolus sum, which includes one day-constant quantum per auto-correction. RECON removes it: 14 Dec report window delivered basal **27.510 U** (22.000 `AUTO_BASAL` marker sum + 5.535 U quantum over 27 corrections = 27.535 U; Δ0.025), full day **30.820 U**, 15 Dec partial **18.265 U** over 12.10 h = **1.51 U/h**. The pump DataTable prints 13 Dec total 76.025 = bolus 49.253 + basal 26.772 U, against a reservoir drain of 76.1 U; auto-correction treatments exceed pump delivered amounts by +0.211 U (13 Dec, 39/39) and +0.205 U (14 Dec, 27/27), meals match exactly. The old `drop − treatment bolus = marker basal sum` identity is algebraically forced by that shared quantum and is not independent evidence; the marker-less-fill refutation stands (EP's deepest fill model is still 6.65 U high), and the ≥8 min-gap residual bounds unrecorded delivery at ±0.5 U over 14.51 h. Whether the quantum is co-delivered basal is INFERRED (no per-cycle basal rows exist); the report classifies it in basal. One duplicate 0.600 U `AUTOCORRECTION` was removed. Limits: reservoir one-decimal (±0.1 U per read).
[source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md]
[source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md]
### EW (closed 2026-12-15; corrected by RECON 2026-12-15) — daily SmartGuard auto-basal from reservoir mass balance: 28.54 U/day mean, 1.19 U/h effective

**Closed POSITIVE (11 screened days); corrected by RECON.** 0 of a 0 cap; same local exports. The original series used every treatment row with `insulin>0` as bolus; each auto-correction row carries one day-constant quantum (measured 0.211 U on 13 Dec, 0.205 U on 14 Dec; assumed 0.205 U on the nine days without a DataTable). Corrected daily series: mean **28.54 U/day** (28.536; flat-0.205 sensitivity 28.515), median **29.70**, SD **3.16**, range **23.36–33.07 U**, mean effective **1.19 U/h** over 263.37 h, ~**35.5%** of reservoir insulin (pump prints 35% for 13 Dec). 15 Dec partial (23:59:46→12:05:37) **18.265 U over 12.10 h = 1.51 U/h**. Fills and adjacent duplicate rows remain excluded by rule; 8 excluded days. Validation: 14 Dec markers 23.800 + quantum 6.970 = 30.770 vs 30.820 (Δ0.050); report window 22.000 + 5.535 = 27.535 vs 27.510 (Δ0.025).
[source: findings-log/2026-12-15-area-ew-daily-auto-basal/FINDINGS.md]
[source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md]
### EX (closed 2026-12-15) — report totals reconciled to the pump's DataTable: the CSV row is auto-basal records + delivered auto-corrections; the daily basal series is corrected by RECON

**Closed POSITIVE (0 of a 0 cap; EY's live PDFs supply the DataTable).** On 13 Dec the DataTable prints Total Insulin Delivered **76.025 U** = Total Bolus **49.253 U** + Total Basal **26.772 U** (39 auto corrections 21.75 U, 3 meals 27.5 U, 126 auto-basal deliveries); 14 Dec stops at 21:36:09Z and prints Total Bolus 33.0 U = 21.3 meal + 11.7 correction. Summed `N:` rows give 49.246 / 32.990 U and the `Auto Correction` annotations give 21.746 / 11.690 U (39 / 27 events), closing to 0.007–0.01 U. Every treatment/marker auto-correction amount exceeds the pump's delivered amount by a day-constant **+0.211 U** (13 Dec, 39/39) and **+0.205 U** (14 Dec, 27/27), while meal boluses match exactly; rescued basal is 26.75–26.85 U on 13 Dec (printed 26.772), 27.510 U in the 14 Dec report window and 30.820 U full day. The CSV **Aggregated Auto Insulin Data** row (33.682 U on 14 Dec) equals the auto-basal record sum 22.000 + delivered corrections 11.690 = 33.690 (+0.008 U); 13 Dec 40.303 fits 18.557 implied + 21.746. Residual X's cause is unresolved: adding n×X per correction to the `AUTO_BASAL` records closes the reservoir on both days, consistent with a co-delivered basal quantum at the day's ceiling rate (INFERRED, no per-cycle basal rows exist). Successor **FD** (complete 11–12 Dec DataTable pair).
[source: findings-log/2026-12-15-area-ex-report-totals/FINDINGS.md]
[source: findings-log/2026-12-15-area-recon-datatable-accounting/FINDINGS.md]

### FD. With a complete 2-day DataTable for 11–12 Dec, do the printed basal/bolus totals close against the reservoir and does the per-correction offset X stay day-constant across three complete days?

**What is known.** One complete day (13 Dec) and one partial day (14 Dec) show the report's bolus rows equal delivered boluses, meal rows 0.000 U, correction rows shorter than the treatment stream by a day-constant X (0.211 / 0.205 U), and the pump's total basal 26.772 U against a 76.1 U reservoir drain [source: findings-log/2026-12-15-area-ex-report-totals/FINDINGS.md]. **What is missing:** a second complete day pair, so the composition test has n=1 direct day and X has only two days. **Blocker:** one `reportShowDataTable` PDF for 11–12 Dec (3 requests: generate, wait ≈ 60 s, fetch; 2-day range is accepted by ET). **Closes when:** three complete days' printed totals are compared with the reservoir and X is tested per day. **Assumptions (INFERRED):** the report window accepts 11–12 Dec and the pump rows are complete for both. **Non-duplicate:** EX/EY covered 13–14 Dec only; FD adds the second complete pair.
### CQ (closed 2026-12-15) — an authenticated patient payload has no `sensorModel` key; its sensor field is `sensorProductModel = "SKU-"`

**Closed NEGATIVE for `sensorModel` presence.** Two read-only owner-authorised
CareLink fetches: the payload has **no key named `sensorModel`** anywhere
(recursive scan; 64 top-level keys) and no `deviceModel`; the sensor field
present is **`sensorProductModel = "SKU-"`** — no comma, no whitespace —
with `sensorType = OEM`, `calFreeSensor = true`, `sensorFirmwareRevision =
1.4.2.130`; pump side `medicalDeviceFamily = NGP`, `modelNumber = MMT-1885`.
So the comma-parsing question does not arise on this payload. Value-only table
committed; no body. One account, one day; no strength word.
[source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md]

**Successor minted as DN — Does `sensorProductModel` ever carry a full model
string rather than `SKU-`, and does any client surface read it?** Blocker: 2–3
authenticated fetches across sensor changes plus an offline grep.

### DN (closed 2026-12-15) — `sensorProductModel` reads `SKU-` on two samples 30.5 s apart, and no local bundle reads it

**Closed NEGATIVE on the reader question.** 2 of a 3 cap: two authenticated
read-only fetches 30.517 s apart (`10:20:42.713Z`, `10:21:13.230Z`) returned
identical values — `sensorProductModel` `"SKU-"` (bare), `sensorModel` absent,
`modelNumber` `MMT-1885`, `medicalDeviceFamily` `NGP`, `sensorType` `OEM`,
`calFreeSensor` `true`, `sensorFirmwareRevision` `1.4.2.130`. Offline:
`sensorProductModel` has **0 occurrences** in both patient bundles (`patient-main.js`
3,417,255 B, `0fb4fbd4…`; `6746.c6795ff7e9ff468d.js` 101,594 B, `eee8093c…`);
`sensorModel` has 5 selectors in `patient-main.js` (bytes 2135869, 2135924,
2138304, 2138361, 2138402) reading `deviceDetails.sensorModel` behind a
`NO_SENSOR` sentinel with `deviceDetails.deviceModel` fallback. Controls:
`sensorModel` 5 vs `sensorProductModel` 0 in the same body, `NO_SENSOR` 2,
`deviceModel` 27. Limits: two bodies only; no sensor change occurred.
[source: findings-log/2026-12-15-area-dn-sensorproductmodel-reader/FINDINGS.md]

**Successor minted as EI — Which component produces `deviceDetails.sensorModel`
in the patient bundle, and is the portal's sensor-model path live or dead?**
Blocker: none — offline trace at 0 requests.

### EI (closed 2026-12-15) — POSITIVE on the producer: `deviceDetails.sensorModel` is a member of the authenticated dashboard response saved by one dispatch; wire presence still INFERRED

**Closed POSITIVE on the producer (0 of a 0 cap).** Two local bundles (3,417,255 B patient main and the 101,594 B chunk) have 0 assignments to `deviceDetails` and 0 writes of `sensorModel`; the only three reads are in the dashboard component. The one producer is `fetchPatientDashboard()` → `this.http.get(target_url + dashboard.base_uri)` at offset 2,157,650, dispatched as `dispatch(Rk({dashboardData:j}))` at 2,160,961; the store selector reads `Dashboard.dashboardData.ResponsePayload`. The field is used only as a lookup key into `deviceModelMapping.StandaloneCGM` / a glucose-range map, plus a `"NO_SENSOR"` sentinel guard — not a dead UI path, but no response body is on disk so wire presence is INFERRED; the storing reducer case lives in absent chunk 8699. Successor **FB**.
[source: findings-log/2026-12-15-area-ei-sensormodel-producer/FINDINGS.md]

### FB. Does the authenticated `personalWebView` dashboard response contain a `deviceDetails` member with a `sensorModel` key?

**What is known.** The client stores the dashboard response wholesale and reads `deviceDetails.sensorModel` as a lookup key; no response body has been captured [source: findings-log/2026-12-15-area-ei-sensormodel-producer/FINDINGS.md]. **What is missing:** present/absent and member key names on the wire. **Blocker:** one authenticated GET of the `personalWebView` response (1 of a 1 cap; record only key names, no values or identifiers). **Closes when:** `deviceDetails` and `sensorModel` are observed, one is observed absent, or the route refuses. **Assumptions (INFERRED):** the route name in the published config still resolves. **Non-duplicate:** EI traced the client producer; FB reads the one wire response.
### CV (closed 2026-12-15) — the remaining 14 literals carry the same `OPTIONS` preflight on four hosts

**Closed POSITIVE.** All 14 remaining AQ POST-only `hcp/patients/` literals were
OPTIONS-preflighted anonymously on `carelink.medtronic.com`,
`carelink.medtronic.eu`, `carelink-support.medtronic.com` and
`carelinkhp.minimed.eu`: **56 of 56 cells** answered `200`, **13 B**,
`Allow: POST, OPTIONS`, one body sha256 (`16f1efa415bfdd7a…`), **0 split cells**.
This extends BW's three literals to the whole AQ POST-only set and shows
`carelinkhp` carries the same preflight digest as the other three hosts.
Controls were cited from BW (same day) and AQ, not re-sent, to hold the 56 cap.
Empty-body `OPTIONS` only; anonymous `POST` on these routes remains untested.
[source: findings-log/2026-12-15-area-cv-options-remaining/FINDINGS.md]

**Successor minted as DE — Do the two header-gated `hcp/patients/` literals
(`otc-linking/allowed`, `care-partner/search`), which answer `GET` `412`
anonymously, answer the same `OPTIONS` preflight or a `412` of their own on the
four hosts?** Blocker: a bounded empty-body `OPTIONS` budget (2 × 4 hosts = 8,
plus 4 controls if in-run controls are wanted = 12).

### DE (closed 2026-12-15) — the two gated literals answer a different preflight: `HEAD, GET, OPTIONS`, 18 B

**Closed POSITIVE — the preflight body is per route family, not host-wide.**
Both `otc-linking/allowed` and `care-partner/search` were OPTIONS-preflighted
anonymously on the four hosts: **8 of 8 cells** answered `200`, **18 B**,
`Allow: HEAD, GET, OPTIONS`, `text/plain;charset=UTF-8`, one body sha256
(`0f06a4c8d34690d4…`), **0 split cells** — while an anonymous `GET` to the same
paths is `412` (AQ §5). So the route is GET-shaped but header-gated: the
preflight is not itself gated, and it advertises `HEAD`/`GET` for a path that
still refuses anonymous `GET`. CV's POST-only family returns 13 B /
`POST, OPTIONS` / `16f1efa4…`; these two return 18 B / `HEAD, GET, OPTIONS` /
`0f06a4c8…` on the same four hosts. Controls cited from BW (same day) and AQ, not
re-sent (cap 8). Empty-body `OPTIONS` only; header-present `GET` is DA's lane.
One source; no strength word used.
[source: findings-log/2026-12-15-area-de-gated-options/FINDINGS.md]

**Successor minted as DF — What does `OPTIONS /hcp/patients` (the bare
collection, `404` on `GET`) answer on the four hosts — `404`, one of the two
known preflight bodies, or a third shape — and is it constant?** Blocker: a
bounded empty-body `OPTIONS` budget (4 hosts = 4; 8 with an in-run absent-child
control).

### DF (closed 2026-12-15) — the bare `hcp/patients` collection answers 404 to `OPTIONS` on all four hosts

**Closed NEGATIVE — no bare-collection handler.** All four hosts answer
`OPTIONS /hcp/patients` with **404, 0 B, no `Allow`, no `Content-Type`**, the
same shape as their certainly-absent children and as AZ/AQ's bare-collection
`GET 404`. So a `404` here means "no handler" for both methods; the child
literals' 200 preflights, not the collection root, identify a mounted handler.
4 of a 4 cap, `OPTIONS` only, controls cited from AZ/AQ; one cell per host, so
the delay rule is vacuous (no same-host gap). One source; no strength word.
[source: findings-log/2026-12-15-area-df-bare-options/FINDINGS.md]

**Successor minted as DG — Do the three AQ 404 literals
(`getInviteToPersonalTemplate`, `getInviteToPersonalSubjectPlaceholder`,
`sendInviteToPersonal`) also answer 404 to `OPTIONS` on all four hosts?**
Blocker: a bounded `OPTIONS` budget (12–16).

### DG (closed 2026-12-15) — the three AQ `GET`-404 literals also answer `404` to empty-body `OPTIONS` on all four hosts

**Closed NEGATIVE.** 16 of a 16 cap: 12 subject cells (3 literals × 4 hosts) all
`404`, 0 B, no `Allow`, no `Content-Type`; 4 in-run controls
(`OPTIONS /hcp/patients/getPatient`) all `200`, 13 B, `Allow: POST, OPTIONS`,
sha256 `16f1efa4…`. So the `GET` 404 was not hiding a preflight-capable handler
on any host. Per-host body-mtime floors 3.103–3.174 s, 0 gaps under 2.5 s.
[source: findings-log/2026-12-15-area-dg-options-404-literals/FINDINGS.md]

**Successor minted as EB — Does an unmounted-literal `404` differ in header or
body from a certainly-absent path's `404` on the same host?** Blocker: 4 requests.

### EB (closed 2026-12-24) — unmounted-literal and certainly-absent 404s are the same object on `carelink.medtronic.com`

> **Area EB is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-eb-404-classes/FINDINGS.md](findings-log/2026-12-24-area-eb-404-classes/FINDINGS.md). **No split:** on `carelink.medtronic.com`, empty-body `OPTIONS` to the three DG unmounted literals and two certainly-absent paths all answer the identical **404 / 0 B** object — **11 of 14 header names identical in value**, the 3 per-request fields varying by construction, **0 distinguishing headers** (5 of a 6 cap). The edge cannot tell an unmounted literal from a fabricated path on this host. Successor **FF** varies the parent prefix.

**What is known, labelled and cited.** The three AQ literals answer `404` 0 B
with no `Allow`/`Content-Type` to OPTIONS, matching the absent-control shape
[source: findings-log/2026-12-15-area-dg-options-404-literals/FINDINGS.md].

**What is missing, and why it matters.** If the two 404 shapes are identical the
edge cannot distinguish an unmounted literal from a fabricated path.

**Blocker:** 4-request OPTIONS/GET budget.

**Closes when:** the two 404 classes are compared header-for-header, or a split
is stated. **Assumptions (INFERRED):** both pass through the same edge.
**Non-duplicate:** DG measured the three literals; EB compares them to the
absent-path class.

### CW (closed 2026-12-15) — `clientTime` fractional seconds cause the 400; period-B dates are not required

**Closed POSITIVE.** 5 of a 5 cap (1 `GET /patient/users/me` + 4 authenticated
`POST /patient/reports/generateReport`): baseline 200; removing both period-B
dates still 200; adding `.000` fractional seconds to `clientTime` gives **400,
30 B, `Malformed JSON in request body`** (the exact earlier failure); a UTC `Z`
suffix still 200. So the load-bearing member is the `clientTime` format, not the
period-B dates; second-precision date-time is required and fractional seconds
are rejected, offset optional. The pinned bundle's overridden `z()().format()`
(patient-bundle copy, CJ §4 byte 2 402 607; clinic eager copy byte 2 652 259)
emits the literal `Z` for a UTC instance (CW's accepted `ct_z` cell) and the
empty string for a non-UTC instance (untested; carried to DL). Run interactively under
the owner's standing live-calls instruction on his own account with the bridge
token; sequential calls, no per-request timestamps recorded (spacing not
asserted). One source; no strength word.
[source: findings-log/2026-12-15-area-cw-report-ablation/FINDINGS.md]

**Successor minted as DL — Is the fractional-second rejection specific to
`clientTime`, or field-wide — and what does the bundle's non-UTC empty-string
`clientTime` return?** Blocker: a bounded `generateReport` budget (3–4 POSTs;
6 with a baseline).

### DL (closed 2026-12-15) — `startDate` is date-only and empty `clientTime` is rejected; all three return the same 30 B `Malformed JSON`

**Closed NEGATIVE on both variants.** 5 of a 6 cap: baseline `200`; empty
`clientTime` (`""`, the pinned bundle's non-UTC output) → `400`, 30 B
`Malformed JSON in request body`; `startDate` `2026-12-14T00:00:00.000Z` → `400`;
`startDate` `2026-12-14T00:00:00Z` → `400`. So `startDate` is a date-only field
(date-time spelling fails with or without a fraction), and an empty `clientTime`
is not defaulted — it fails server-side. All three rejections share one generic
deserialiser message. No conclusion on fractional-second handling is drawn from
this lane. [source: findings-log/2026-12-15-area-dl-report-validator-scope/FINDINGS.md]

**Successor minted as EG — Are `endDate` and the period-B date fields also
date-only, and does any report field accept an ISO date-time value?** Blocker:
4–6 POSTs.

### EG. Are `endDate` and the period-B date fields also date-only, and does any report field accept an ISO date-time value?

**What is known, labelled and cited.** `startDate` rejects both date-time
spellings; `clientTime=""` rejects; the generic 30 B message is shared
[source: findings-log/2026-12-15-area-dl-report-validator-scope/FINDINGS.md].

**What is missing, and why it matters.** If every date field is date-only, a
client must send dates in `YYYY-MM-DD` and use `clientTime` for time; a field
accepting ISO date-time would be the exception to document.

**Blocker:** 4–6 POSTs.

**Closes when:** each field's accepted shape is recorded. **Assumptions
(INFERRED):** `endDate` is validated like `startDate`. **Non-duplicate:** CW/DL
tested `clientTime` and `startDate`; EG covers `endDate`/period-B.

### CX (closed 2026-12-15) — blocked: the report snapshot has not advanced; the partial-window comparison stands

**Closed BLOCKED.** 1 of a 2 cap: one read-only
`GET /patient/reports/snapshotTimelinesRange` on 2026-12-15 returned
`{"start":"2016-01-01T00:00:00.000Z","end":"2026-12-14T21:37:47.000Z"}` —
identical to the reads CI records at 23:53Z and 00:43:40Z, 10+ h pinned (ledger
`results.jsonl`). A full-day
report row cannot be generated; CI's partial-window comparison (report 33.682 U
vs 22.0 U marker sum over 53.2 % of 259.6 slots; 11.682 U residual = 1.153 U/h)
stands and is not extended.
[source: findings-log/2026-12-15-area-cx-snapshot-blocked/FINDINGS.md]
[source: findings-log/2026-12-15-area-ci-report-total/FINDINGS.md]

**Successor minted as DX — Once the snapshot end advances past a full local day,
does the Auto Insulin total equal basal + auto-corrections over that day?**
Blocker: snapshot rollover (one GET to check, then one `generateReport` POST).

### DX (closed 2026-12-15) — blocked: the report snapshot is still pinned at `2026-12-14T21:37:47Z`

**Closed BLOCKED.** 1 of a 1 cap: `GET /patient/reports/snapshotTimelinesRange` →
`200`, 69 B, `start` `2016-01-01T00:00:00.000Z`, `end` `2026-12-14T21:37:47.000Z`
— 12.72 h stale and 2 h 22 min short of `2026-12-15T00:00Z`. No report generated.
So the full-day comparison cannot yet be made; CI's partial-window result stands.
[source: findings-log/2026-12-15-area-dx-snapshot-still-pinned/FINDINGS.md]
[source: findings-log/2026-12-15-area-ci-report-total/FINDINGS.md]

**Successor minted as EM — Once `snapshotTimelinesRange` end advances past a
full local day, does the Auto Insulin daily total equal basal +
auto-corrections over that day, and what fills the marker-less slots?**
Blocker: snapshot rollover (one GET to check, then one `generateReport` POST).

### EM (closed 2026-12-15) — BLOCKED: `snapshotTimelinesRange` is still pinned at `2026-12-14T21:37:47Z`

**Closed BLOCKED (1 of a 1 cap ledgered; one earlier exploratory GET returned the same).** At 2026-12-15T14:38:03.881Z–14:38:03.942Z `GET /patient/reports/snapshotTimelinesRange` returned 200 / 69 B with `start 2016-01-01T00:00:00.000Z`, `end 2026-12-14T21:37:47.000Z` — unchanged from CX/DX earlier the same day. No report was generated. Successor **FA**.
[source: findings-log/2026-12-15-area-em-snapshot-recheck/FINDINGS.md]

### FA. Once `snapshotTimelinesRange` advances past a full local day, does a complete DataTable day close the Auto Insulin total against the reservoir?

**What is known.** The snapshot end has been pinned at 2026-12-14T21:37:47Z since 14 Dec 23:53Z; 14 Dec is partial and stops at 21:36:09Z [source: findings-log/2026-12-15-area-em-snapshot-recheck/FINDINGS.md]. **What is missing:** a full day after 13 Dec. **Blocker:** the snapshot rollover; one daily GET until the end advances, then one 2-day PDF (3 requests: generate, 60 s wait, fetch). **Closes when:** a complete day's printed basal/bolus totals are compared with the same-window pump rows, marker sum and reservoir. **Assumptions (INFERRED):** the report aggregates only to the snapshot end. **Non-duplicate:** CX/DX/EM record the pinned end; FA performs the full-day comparison.
### CY (closed 2026-12-15) — `v11` tail `3.5` is one shared 109-country document on all three hosts; `.com` is non-monotone around it

**Closed POSITIVE.** 9 of a 9 cap, `GET` only: at base `v11`, tail `3.5`
returns the **same 109-country, 3-entry, 20,256 B document**
(`192c47c062d71c15…`) on `clcloud.minimed.com`, `clcloud.minimed.eu` and
`clcloud-trials.minimed.com` — one shared table entry. On `.com` the boundary is
exactly `3.5`: `3.4` is 109-country but a different 19,283 B document
(`7469d22a…`), `3.51` and `3.55` are 99-country 18,106 B documents with their
own digests, `3.6` is the 18,105 B 99-class. `.eu` and `-trials` are identical to
each other at `3.5` and `3.6` (the `3.6` document is 109-country, 20,345 B,
`94b739dd…`), so the country-count split at `(v11, 3.6)` is host-scoped and the
shared `3.5` document crosses hosts. One source; no strength word.
[source: findings-log/2026-12-15-area-cy-v11-tails/FINDINGS.md]

**Successor minted as DK — Does the shared `3.5` document stay byte-identical at
`v13` and at the `-trials` host's neighbouring tails, and is `.com` `3.4`
(19,283 B) shared or `.com`-only?** Blocker: a bounded `GET` budget (4–6).

### DK (closed 2026-12-15) — the `vNN` segment is inert at `3.4`/`3.5` and decisive at `3.6`; `v11 3.4` is a shared document

**Closed POSITIVE on both questions.** 6 of a 6 cap. `v13 3.5` is 20,256 B, digest
`192c47c0…`, on `.com`, `.eu` and `-trials` — byte-identical to v11 `3.5`;
`v11 3.4` on `.eu` and `-trials` is 19,283 B, digest `7469d22a…` — the same
document as `.com`, so `3.4` is shared across hosts, not `.com`-only. The base is
**not** decorative in general: `v13 3.6` on `.com` is 20,256 B, digest `f8488626…`,
while `v11 3.6` on `.com` is 18,105 B, digest `2103b7e8…`. Two cells new
(`v11 3.4` on `.eu`/`-trials`); the three `v13 3.5` cells restate AA/AO.
Floor 14.673 s over 3 gaps. [source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md]

**Successor minted as EF — What do the remaining `v12`/`v13` tails `3.4`–`3.6`
return on `.com`, and `.eu`/`-trials` `3.4` — is there a per-base table?**
Blocker: a bounded 6-request GET budget.

### EF (closed 2026-12-24) — `v12` is token-gated at all three tails on `.com`; no per-base table on the anonymous leg

> **Area EF is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-ef-v12-v13-tails/FINDINGS.md](findings-log/2026-12-24-area-ef-v12-v13-tails/FINDINGS.md). **Negative for a per-base table on the anonymous leg:** `v12` answers one **401 / 36 B** token-gated class at tails `3.4`, `3.5` and `3.6` on `.com` (the first measurement of `3.4`/`3.5` anywhere), while `v13 3.4` on `.eu` returns the shared 19,283 B `3.4` document with a digest for the first time (6 of a 6 cap). The authenticated `v12` half is successor **FG**.

**What is known, labelled and cited.** Base-independent at `3.4`/`3.5`;
base-specific at `3.6` on `.com` (`f8488626…` vs `2103b7e8…`)
[source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md].

**What is missing, and why it matters.** A full small matrix distinguishes a
tail-keyed document id from a per-base table and tells a client which base to call.

**Blocker:** a bounded 6-request GET budget.

**Closes when:** the cells are filled or a rule is stated. **Assumptions
(INFERRED):** that `v12` behaves like v11 or v13. **Non-duplicate:** DK filled
the two `3.4` hosts and one `v13 3.6` cell; EF is the remaining matrix.

### CZ (closed 2026-12-15) — the live patient payload has no `deviceModel`; the model string is `modelNumber = MMT-1885`

**Closed NEGATIVE — no live `deviceModel` field.** One read-only
owner-authorised fetch: a recursive key scan finds no `deviceModel` key; the
model strings present are `modelNumber = MMT-1885` (an 8-character pump model,
not one of the 194 mapping codes), `medicalDeviceFamily = NGP`,
`sensorProductModel = SKU-`. So no live patient payload in this pass hits the
non-INSTINCT `shortName`-only class; the eager-vs-chunk split is not
exercisable from this payload's fields. One request, no body committed; one
source; no strength word.
[source: findings-log/2026-12-15-area-cz-devicemodel-live/FINDINGS.md]

**Successor minted as DO — Which client component turns this payload into the
`deviceModel` the mapping tables are keyed by — and is a non-INSTINCT
`shortName`-only code reachable from `modelNumber = MMT-1885`?** Blocker: an
offline grep of the patient bundle for readers of `modelNumber`/`deviceModel`.

### DO (closed 2026-12-15) — the qualified reader `pumpModelNumber` exists in chunk 6746; `MMT-1885` is absent from both bundles' model tables

**Closed CORRECTED — the bare token is absent but a qualified reader exists,
and it excludes `MMT-1885`.** 0 of a 0 cap, offline over the two digest-asserted
local patient artefacts. Bare `modelNumber` has 0 occurrences in both bundles;
**`pumpModelNumber` is read 5× in chunk `6746`** (offsets 46746, 47360, 78697,
78715, 87598; 0 in the eager bundle), with clamp tables at 44040
(`MMT-1800..1817`) and 44139 (`MMT-1818`, `MMT-1880..1882`). `MMT-1885` occurs
**0** times in either artefact (13 distinct `MMT` literals, highest `MMT-1883`);
`shortName` 0 and `deviceModelConfig` 0 in both; eager `mapDeviceModelName`
(581734) returns `features.dataCalendar || null`, no `shortName` fallback. The
mapping is server-side: `getDeviceModelMapping(V)` at byte 3374346 does
`GET patient/configuration/system/model-mapping/{V}`. So a non-INSTINCT
`shortName`-only code is **not** reachable from `MMT-1885` through the observed
code (INFERRED for the server-side half).
[source: findings-log/2026-12-15-area-do-pumpmodelnumber-reader/FINDINGS.md]

**Successor minted as EJ — What does the server-side `model-mapping` route
return, and does it carry `shortName`-only codes?** Blocker: 1–2 authenticated
GETs; the route path as recovered is `patient/configuration/system/model-mapping/{V}`.

### EJ (closed 2026-12-15) — model-mapping is country-keyed: `…/MMT-1885` returns the GB document byte-identically, and that document carries MMT-1885 as a `shortName`-only row

**Closed POSITIVE on the document, NEGATIVE on route keying (2 of a 2 cap, GET, anonymous, one host, min gap 2.80 s).** `GET /patient/configuration/system/model-mapping/MMT-1885` → **200 / 40,105 B / `7f73c467…`**, byte-identical to the `GB` control and to AM/CN's pinned GB digest. The path segment is a country code in the client call site, not a pump version: a pump code in the slot is not rejected and returns the default market document. The GB document has 194 entries (19/14/29/59/73), 65 `dataCalendar` / 125 `shortName` / 4 raw; `PUMP/MMT-1885` has `name "MiniMed™ 780G"`, `shortName "780G"`, `withSensor` for INSTINCT/SIMPLERA, **no `features` key** (no dataCalendar). US not fetched; authenticated variant unobserved. Successor **FC**.
[source: findings-log/2026-12-15-area-ej-model-mapping-shortname/FINDINGS.md]

### FC (closed 2026-12-24) — a certainly-absent `model-mapping/ZZ` returns the `GB` (default) document byte-for-byte

> **Area FC is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md](findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md). **Positive:** `model-mapping/ZZ` returns the host default-country document **byte-for-byte** — identical to `GB`, distinct from `US` — so on `carelink.minimed.eu` the market default is `GB` and the fallback is generic across unrecognised literals, not `MMT-1885`-specific (3 of a 4 cap). Both documents also moved since EJ (GB 40,105 B → 50,476 B, US likewise +10,371 B each; recorded, unpinned). Successor **FH** asks what the bare path with no segment returns.

**What is known.** A pump code in the country slot returns the GB document byte-identically; one unrecognised literal does not discriminate fallback from a specific value [source: findings-log/2026-12-15-area-ej-model-mapping-shortname/FINDINGS.md]. **What is missing:** an absent-literal cell and a US control. **Blocker:** 2 GETs (`…/model-mapping/ZZ` and `…/US` on `.eu`; `ZZ` must be added to a bounded candidate list by a human). **Closes when:** both statuses and digests are recorded and the fallback rule is stated. **Assumptions (INFERRED):** `ZZ` is not a namespace country code. **Non-duplicate:** EJ tested a non-country pump code; FC tests a certainly-absent literal.
### DA (closed 2026-12-15) — the 412 is the missing `X-System-ID`, and the gate lifts to 400/401, not a page

**Closed POSITIVE, at 0 requests — answered by the committed BA pass.** With
`X-System-ID: ProWeb`, `care-partner/search` answers **400**, 237 B JSON naming
`searchCarePartners.arg2`/`arg0` both `"must not be null"`; `otc-linking/allowed`
answers **401**, 48 B, digest `247825a426460798…`; on `.com`, `.eu` and support;
without the header both are **412**, 0 B. Only the `.eu` 400 differs, by entry
order. So the two literals are mounted, header-gated routes whose next gates are
a parameter check and an authorisation check. No request re-sent; BA's 24-of-24
pass is the evidence
[source: findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md].
One source; no strength word.

**Successor minted as DH — Does the `401` carry a `WWW-Authenticate` challenge,
and does the `400` validation list change when a parameter is supplied?**
Blocker: a bounded `GET` budget with the header (4–6).

### DH (closed 2026-12-15) — the header-present `401` carries no `WWW-Authenticate`, and `?arg0=test` does not clear the `400`

**Closed NEGATIVE on both.** 6 of a 6 cap. `GET /hcp/patients/otc-linking/allowed`
with `X-System-ID: ProWeb` answers `401`, 48 B `application/json`, top-level
`error`, **no `WWW-Authenticate`, no `Location`**, digest `247825a4…` identical on
`.com` and `.eu`; the only scheme vocabulary is CORS
`access-control-allow-headers`. `GET /hcp/patients/care-partner/search` with the
header answers `400`, 237 B naming `searchCarePartners.arg0`/`.arg2` (digests
`c9481609…` `.com`, `0a6863f9…` `.eu`, matching BA); adding `?arg0=test` still
returns `400`/237 B with both fields — not query-bound. Unresolved: the `.com`
`?arg0=test` digest equals the `.eu` no-query value (`0a6863f9…`). Floor 3.138 s
over 4 gaps. [source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/FINDINGS.md]

**Successor minted as EC — What do the four 237 B `400` body texts say, and what
is the `401`'s `error` string?** Blocker: 3 requests on `.com`, 6 with `.eu`.

### EC (closed 2026-12-24) — the four 237 B `400` bodies are one envelope in two orders; the `401` error is `InvalidToken`/`AUTH`; DH's flip did not reproduce

> **Area EC is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-ec-400-bodies/FINDINGS.md](findings-log/2026-12-24-area-ec-400-bodies/FINDINGS.md). **The four 237 B `400` bodies are two:** one two-entry envelope (`searchCarePartners.arg0`/`arg2`, both "must not be null") in two deployment orders — `.com` arg2-first (`c9481609…`), `.eu` arg0-first (`0a6863f9…`) — and the `401` error string is **`InvalidToken` / `AUTH`** (6 of a 6 cap). DH's `.com?arg0=test` digest flip to the `.eu` value **did not reproduce**: byte-identical to `.com` bare. Successor **FI** tests order stability across dates.

**What is known, labelled and cited.** Statuses, lengths and digests are recorded;
the `.com` `?arg0=test` digest equals the `.eu` no-query digest
[source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/FINDINGS.md].

**What is missing, and why it matters.** Without the texts the byte-variant flip
and the 401 message are unknown; the error string may name the refused scheme.

**Blocker:** 3 requests on `.com`, 6 with `.eu`.

**Closes when:** the texts are read and the digest flip is explained. **Assumptions
(INFERRED):** bodies are short static JSON. **Non-duplicate:** DH measured
statuses/headers; EC reads the bodies.

### DB (closed 2026-12-15) — header-present deeper pages are slash-insensitive on both hosts

**Closed POSITIVE.** With `X-System-ID: ProWeb`, `cua.crm.settings` and
`logbook.supported.entry.types` answer **200** bare and slashed on `.eu` and
support: `cua` is 104 B on `.eu`, 105 B on support, byte-identical within each
host across forms; `logbook` is 226 B and the **same digest
`44eabb0f401db765…` on all four cells**, including across hosts. So CU's
slash-insensitivity holds under the header, and the `/hcp`-root 200-vs-404
asymmetry does not recur at depth. 8 of a 8 cap, `GET` only, floors 2.795/2.875 s,
0 gaps under 2.5 s. One source; no strength word.
[source: findings-log/2026-12-15-area-db-header-slash/FINDINGS.md]

**Successor minted as DI — Do the same two pairs stay slash-insensitive on
`.com` and `carelinkhp`, and does the logbook digest remain identical on all
four hosts?** Blocker: a bounded `GET` budget with the header (8).

### DI (closed 2026-12-15) — header-present slash pairs hold on all four hosts; `cua.crm.settings` splits 104 B / 105 B across hosts

**Closed POSITIVE.** 8 of an 8 cap: on `.com` and `carelinkhp`, both keys
(`cua.crm.settings`, `logbook.supported.entry.types`) answer `200` with
`X-System-ID: ProWeb`, bare and slashed forms byte-identical per host.
`logbook.supported.entry.types` is 226 B, digest `44eabb0f…`, identical on **all
four hosts**. `cua.crm.settings` is 104 B `3e412c66…` on `.eu` + `carelinkhp`
and 105 B `f197d88e…` on `.com` + support — a split cutting across the CSP and
ACAH groups. `carelinkhp` sends the long ACAH but omits CSP/XCTO/HSTS. Floor
5.719 s; 0 gaps under 2.5 s.
[source: findings-log/2026-12-15-area-di-header-slash-com-hp/FINDINGS.md]

**Successor minted as ED — Do the 104 B and 105 B `cua.crm.settings` bodies
differ in content, and does the host pairing reproduce on a second pass?**
Blocker: 4–8 GETs with the header and body-text read.

### ED (closed 2026-12-24) — the `cua.crm.settings` byte is the `base.uri` region segment; the host pairing reproduces at 83 B / 84 B

> **Area ED is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-ed-cua-bodies/FINDINGS.md](findings-log/2026-12-24-area-ed-cua-bodies/FINDINGS.md). **POSITIVE on both halves:** the one-byte difference is a **value** — the `.eu`/`.com` segment of the `base.uri` pointer — not formatting; and the {`.eu`, `carelinkhp`} vs {`.com`, support} pairing **reproduces** (8 of an 8 cap). Both bodies are **21 bytes smaller** than DB/DI recorded (83 B / 84 B vs 104 B / 105 B), so sizes moved while pairing held; the delta is unattributed. Successor **FJ** asks what shrank and whether the pairing holds on a third date.

**What is known, labelled and cited.** Pairing by digest: `.eu`+`carelinkhp`
104 B, `.com`+support 105 B [source: findings-log/2026-12-15-area-di-header-slash-com-hp/FINDINGS.md].

**What is missing, and why it matters.** A one-byte gap is either a value
difference (region/deployment) or formatting; stability decides its scope.

**Blocker:** 4–8 GETs with the header and body-text read.

**Closes when:** the diff (or its absence) and the pairing are stated. **Assumptions
(INFERRED):** bodies are small plain JSON. **Non-duplicate:** DI recorded
digests; ED reads the content.

### DC (closed 2026-12-15) — `deviceModelConfig` is fed from the authenticated `appContext`; the static eager build carries the four PUMP keys

**Closed, offline (0 of a 0 requests).** Across the 225 digest-asserted clinic
chunks `deviceModelConfig` is never assigned: it is a component `@Input` fed by
`deviceModelConfig$ = store.select(…)`, both selectors naming module 97298 which
chains 97298 → 2728 → 35527 → 92582 to `configState.deviceModelMapping`; that
field is written by one reducer case `on(Wa.xT, …)` at 2 864 823 from the single
dispatch at 3 310 880 inside `loadAppContext()` after
`GET hcp/configuration/appContext` (which answers **401**, 48 B, `247825a4…`
anonymously on three hosts). The unauthenticated static eager build
(`main.fb5f8cb7eb60c4d5.js`, 3 397 615 B, `2a7fa8e7…`) **does** carry all four
long keys in module 68462 `PUMP`, mapped to `MiniMed™ 780G`. Not claimed: that
the authenticated response repeats those rows (0 captured response bodies
contain `deviceModelMapping`). One source; no strength word.
[source: findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md]

**Successor minted as DM — Does one authenticated `GET hcp/configuration/appContext`
carry `deviceModelMapping` rows for the four long PUMP keys, and what product
name does it give them?** Blocker: 1 authenticated GET (cap 1).

### DM (closed 2026-12-15) — the clinic `appContext` route refuses a patient token with `401` 75 B `access.not.allowed`

**Closed NEGATIVE with a discriminator.** 1 of a 1 cap:
`GET carelink.medtronic.eu/hcp/configuration/appContext` with the patient
`Bearer` token, `Accept: application/json` and `X-System-ID: ProWeb` answers
`401`, 75 B, `application/json`, sha256 `ea6e5d45…`, body
`{"field":null,"message":"access.not.allowed","params":null}`. This differs from
the anonymous `401`/48 B/`247825a4…`, so the credential was transmitted and
evaluated — an authorisation refusal, not an expiry. No `WWW-Authenticate`,
`x-ca-err` or `Set-Cookie`. `deviceModelMapping` rows: **not observed** (not
measured-absent); the four `PUMP` keys remain unconfirmed at runtime.
[source: findings-log/2026-12-15-area-dm-appcontext-patient-token/FINDINGS.md]

**Successor minted as EH — With a clinician ProWeb session, what
`deviceModelMapping` rows does `appContext` return for `MMT-1884XCU`,
`MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF`?** Blocker: a clinician credential.

### EH. With a clinician ProWeb session, what `deviceModelMapping` rows does `appContext` return for `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF`?

**What is known, labelled and cited.** The patient token is refused (`401`,
`access.not.allowed`); the static eager build maps the four keys to `MiniMed™
780G` [source: findings-log/2026-12-15-area-dm-appcontext-patient-token/FINDINGS.md].

**What is missing, and why it matters.** Whether the served table carries those
rows decides whether a clinician's rendered view can show `MiniMed™ 780G` at all.

**Blocker:** a clinician credential/ProWeb session.

**Closes when:** the response's mapping rows (or their absence) are recorded.
**Assumptions (INFERRED):** `appContext` is the only writer of
`deviceModelMapping`. **Non-duplicate:** DM tested the patient token; EH needs
the clinic session.

### DD (closed 2026-12-15) — a fresh capture reproduces the ACAH/POP split across five cells; the support asset path is HTML

**Closed POSITIVE on reproduction, with a new cell and an explicit
enforcement-negative.** 15 of a 15 cap, `GET` only, five cells × three hosts:
`access-control-allow-headers` is host-constant (**long** on `.com`/`.eu`,
**short** `X-System-ID` on support) across 200/404/412/405 **and** a static asset
path; `x-amz-cf-pop` is host-constant (`LHR86-P3` / `LHR3-P4` / `LHR61-P7`) and
status-independent — including support's first full `405` cell. CSP/XCTO/HSTS
are present on `.com`/`.eu` for the 200/404/412/405 cells, **absent on the
`.com`/`.eu` asset**, and absent on every support cell. New cell:
`/main.fb5f8cb7eb60c4d5.js` serves 3,397,615 B JavaScript on `.com`/`.eu` but
**5,518 B `text/html`** (the SPA entry `f637c8d0…`) on support, so the asset
exception is `.com`/`.eu`-only and support's 200 is an HTML fallback. Browser
effect: **presence only; enforcement unobserved** (explicit negative). Floors
2.855/2.788/2.892 s on the body-mtime clock (0 gaps under 2.5 s there); the
`t_sent` clock has two corrupt support rows with negative durations, disclosed
in the log. One source; no strength word.
[source: findings-log/2026-12-15-area-dd-fresh-envelope/FINDINGS.md]

**Successor minted as DJ — Is the support asset-path HTML fallback generic, and
do those responses keep the short ACAH / no-CSP shape while `.com`/`.eu` keep the
long ACAH / no-CSP asset shape?** Blocker: a bounded `GET` budget (6–8).

### DJ (closed 2026-12-15) — the 5,518 B asset fallback is generic on three hosts, not support-only; it is per-host, per-path

**Closed POSITIVE on the question, with a correction to DD.** 8 of an 8 cap. On
`.com` and `.eu`, **both** extra asset paths (`/main.759cddab23085086.js`,
`/main.6595daf83bd6d4b1.js`) return the 5,518 B `text/html` fallback digest
`0f2c5f62…`; support serves `/main.759cddab…` as real JS (3,410,666 B, digest
`a054555a…`, reproducing area G) and falls back only on `/main.6595daf…`
(`f637c8d0…`). The fallback is the entry document for any name a host lacks, not
a support property. Shape is host-constant (long ACAH `.com`/`.eu`, short
support; POP per host); CSP/XCTO/HSTS absent on all six cells; in-run 200
controls carry CSP on `.com`. Floor 6.100 s; 0 gaps under 2.5 s.
[source: findings-log/2026-12-15-area-dj-asset-fallback-generic/FINDINGS.md]

**Successor minted as EE — Which asset names does each host's entry document
reference, and do listed names serve real JS while unlisted names fall back?**
Blocker: one fetch each of three entry pages plus listed names (≤8).

### EE (closed 2026-12-24) — listed names serve real JS, the tested unlisted name falls back to the entry document

> **Area EE is CLOSED (2026-12-24, claim #406)** — see the Closed table at the foot of this page and [findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md](findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md). **Positive on the tested pairs:** each entry document lists exactly 3 scripts + 1 stylesheet; a listed `main.*` serves real JS on `.com` and support (the `.eu` listed cell was priced out of the cap and stays INFERRED), while the tested unlisted name falls back to the host's own entry document on all three hosts (8 of an 8 cap). Successors **FK** (the un-bought `.eu` cell) and **FL** (the other listed names) below.

**What is known, labelled and cited.** Two unlisted paths fall back to 5,518 B
HTML on `.com`/`.eu`; support serves one listed bundle as real JS and falls back
on the other [source: findings-log/2026-12-15-area-dj-asset-fallback-generic/FINDINGS.md].

**What is missing, and why it matters.** If the fallback serves the complement of
names the entry document lists, the content type alone identifies unknown assets.

**Blocker:** one fetch each of three entry pages plus listed names (≤8).

**Closes when:** the lists and their served forms are recorded. **Assumptions
(INFERRED):** each entry document lists its real asset names. **Non-duplicate:**
DJ tested two extra names; EE asks what the host lists.

### FE. Token-census today's remaining 213 delta lazy-chunk names

**What is known, labelled and cited.** Today's live patient runtime emits **221** chunk names against AU's **211**, sharing **zero** members — 202 ids rehashed, 19 new, 9 dropped (OBSERVED, 10 of a 10 cap) [source: findings-log/2026-12-24-area-ev-chunk-census/FINDINGS.md]. The 8 new-id bodies fetched carry 0 `bolusAmount` and 0 `AUTO_BASAL_DELIVERY`; EL's negative stands for AU's 211 bodies and does not transfer by id identity, since every hash has moved.

**Blocker:** 213 requests at ≥2.5 s same-host — a multi-pass sweep on AU/EL's model. Fetch order: the 11 un-fetched new-id chunks first, then the 202 rehashed, on emitted names from EV's committed `chunks-today.txt`.

**Closes when:** every emitted name has a recorded token count, or a hit is found and characterised. **A negative over all 221 counts.**

**Assumptions (INFERRED):** that a vendor-added reader would appear in a new-id chunk rather than a rehashed one. **Non-duplicate:** EL censused AU's 211 offline; EV censused 8 of today's delta; FE is the remaining 213.

### FQ. Does bare `/hcp/` `OPTIONS` return the same `404` object on `carelink.medtronic.eu` and `carelink-support.medtronic.com`, or does either fall back?

**What is known, labelled and cited.** Empty-body `OPTIONS` to bare `/hcp/` and to a certainly-absent `/hcp/<child>` both return `404`, 0 B, no `Allow`, no `Content-Type`, identical on all non-per-request header values, on `carelink.medtronic.com` and `carelinkhp.minimed.eu` (OBSERVED, 4 of a 4 cap) [source: findings-log/2026-12-25-area-fm-hcp-apex/FINDINGS.md §2]. For `GET`, AN measured `/hcp/` → real `404` on all four clinic hosts while `/hcp` (no slash) → fallback `200` [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §4].

**What is missing, and why it matters.** FM bought the apex on two of the four clinic hosts. `.eu` and support carry the fallback too (AK §8), and AN's `GET` apex result is four-host, but no `OPTIONS` apex cell exists on either. If either host fell back at the apex under `OPTIONS`, "`status is an oracle under `/hcp/`" would need a per-host qualifier there.

**Blocker:** 2 empty-body `OPTIONS` cells on `carelink.medtronic.eu` and `carelink-support.medtronic.com` (bare `/hcp/` on each; child controls already read on `.com`/`carelinkhp` in FM, or re-bought for a 4-cell budget), ≥2.5 s same-host inside the shared per-host lock.

**Closes when:** both hosts' bare `/hcp/` (and, if bought, child control) cells are compared on status, bytes, `Allow`, `Content-Type` and header-name set. **A negative counts** — identical `404` objects at apex and child on both hosts close it.

**Assumptions (INFERRED):** that the four clinic hosts share the `/hcp/` edge handler for `OPTIONS` as they do for `GET` (AN), and that support's distinct entry build (`f637c8d0…`, AK §8) does not change its `/hcp/` routing.

**Non-duplicate:** AK mapped the fallback's prefix scope for `GET` on four hosts; AN measured the `/hcp` vs `/hcp/` slash split for `GET` on four hosts; FF compared absent child-vs-absent child across two parents on one host under `OPTIONS`; FM bought the `OPTIONS` apex on `.com` and `carelinkhp`. FQ is the remaining two `OPTIONS` apex cells.

### FG. With a valid token, what do `v12` tails `3.4` and `3.5` return?

**What is known, labelled and cited.** Anonymously `v12` is one 401 / 36 B class at `3.4`/`3.5`/`3.6` on `.com` (OBSERVED, 6 of a 6 cap) [source: findings-log/2026-12-24-area-ef-v12-v13-tails/FINDINGS.md]. Authenticated at `3.6` on `.eu` it returns 200 carrying a 282 B S3 `NoSuchKey` document [source: findings-log/2026-11-28-account-gated-closures/CORRECTION-v12-discover.md].

**Blocker:** an authenticated `clcloud.*` credential (the BK/DZ blocker).

**Closes when:** the authenticated `3.4`/`3.5` cells are read with bodies, or a bounded attempt records the token still cannot be obtained. **A negative counts.** Joins **EN**, which asks the general authenticated absent-object question.

**Assumptions (INFERRED):** that the anonymous 401 gate and the authenticated S3 miss are two faces of one absent `v12/discover` object. **Non-duplicate:** the 2026-11-28 correction read only `3.6` on `.eu` with a token; EF supplies the anonymous row.

### FR. Does `carelink-trials.minimed.com` serve the `GB` document at `model-mapping`, and does `ZZ` fall back to it — or does the trials host answer only its entry shell?

**What is known, labelled and cited.** On `carelink.minimed.eu`, `…/model-mapping/ZZ` returns the in-run `GB` document byte-for-byte (50,476 B, `8f779f425f15ca91…`), `…/US` returns a different document (49,528 B), and both bare and trailing-slash forms return **404, 0 B, no `content-type`** — so the fallback is segment-conditional, not a prefix-level default (OBSERVED; 3 of a 4 cap in FC, 4 of a 4 cap in FH) [source: findings-log/2026-12-24-area-fh-model-mapping-bare/FINDINGS.md]; [source: findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md]. FN then measured the other two hosts: on `carelink.minimed.com` `ZZ` ≡ in-run `GB` at the same full digest `8f779f425f15ca91…`, while on `carelink-support.medtronic.com` both `GB` and `ZZ` answer `200`, 2,828 B, `text/html; charset=UTF-8`, `5909c4e2…` — the support entry document EE recorded — so support serves no mapping document at the route (OBSERVED, 4 of a 4 cap) [source: findings-log/2026-12-25-area-fn-model-mapping-hosts/FINDINGS.md §1, §2]. AM's three-host set included `carelink-trials.minimed.com`, but its trials cells were assets and controls, not mapping documents (OBSERVED) [source: findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md §Request accounting].

**What is missing, and why it matters.** Whether the third patient deployment also serves the document with the `GB` fallback, or follows support into the entry-shell class; a client pointed at the trials deployment cannot assume either behaviour from `.eu`/`.com` alone.

**Blocker:** 2 anonymous `GET`s (`GB`, then `ZZ`) on `carelink-trials.minimed.com`, ≥2.5 s same-host inside the shared per-host lock, controls first, `GET` only, no token; judge the `ZZ` cell by its digest against the in-run `GB` anchor.

**Closes when:** the in-run fallback digest is compared with `GB` on the trials host — **a negative counts** (`ZZ ≡ GB` byte-for-byte, or the entry-shell class named with its digest).

**Assumptions (INFERRED):** that the trials host mounts the same `patient/configuration/system/` namespace as `.com`/`.eu` (AM's three-host set), so the cells route at all. **Non-duplicate:** EJ tested a non-country literal, FC a certainly-absent one, FH the absent segment itself, all on `.eu`; FN tested `.com` and support; FR is the remaining patient host, where no `model-mapping` cell exists in any committed ledger.

### FI. Is the `validationErrors` entry order stable per deployment across time?

**What is known, labelled and cited.** `.com` reads arg2-first and `.eu` arg0-first in both BA (2026-12-05) and EC (2026-12-24); DH's one flipped `.com?arg0=test` cell did not reproduce in EC (OBSERVED) [source: findings-log/2026-12-24-area-ec-400-bodies/FINDINGS.md].

**Blocker:** a bounded `GET` budget with the `X-System-ID: ProWeb` header (2 hosts × {bare, `?arg0=test`} = 4) on a later date.

**Closes when:** each cell's order is recorded on ≥2 dates, or a flip is observed and dated. **A negative counts.**

**Assumptions (INFERRED):** that order is a serialisation choice rather than validator output. **Non-duplicate:** BA measured statuses/digests; DH added challenge cells; EC read the texts and tested the flip once.

### FJ. What shrank by 21 bytes in `cua.crm.settings`, and does the pairing hold on a third date?

**What is known, labelled and cited.** The 104/105 B split is the `base.uri` region segment (a value difference, OBSERVED); the pairing reproduced on 2026-12-24 at **83 B / 84 B** — 21 bytes smaller on every host than DB/DI's 2026-12-15 bodies, delta unattributed [source: findings-log/2026-12-24-area-ed-cua-bodies/FINDINGS.md].

**Blocker:** a bounded `GET` budget with the header (4 hosts × 1 = 4) on a later date, bodies kept in scratch long enough to diff.

**Closes when:** the pairing is recorded on a third date (or a host changes pair), and the shrink is attributed or left explicitly open.

**Assumptions (INFERRED):** that `base.uri` is a per-deployment pointer and `product` a constant. **Non-duplicate:** DB/DI recorded digests; ED read the content and dated the shrink.

### FS. Does `carelink-support.medtronic.eu`'s listed `runtime.*` and stylesheet serve the support assets, and does a later-date entry fetch still reproduce `5909c4e2…`?

**What is known, labelled and cited.** FO measured `carelink-support.medtronic.eu` serving the support build: its entry document is byte-identical to support `.com`'s (2,828 B, `5909c4e2…`, EE seq 3) and its extracted listed `main.c04f8488602bfc7a.js` serves real JS byte-identical to EE seq 5 (`5baa5ee9…`, 3,985,231 B), while the clinic build's listed name falls back to that entry HTML on this host (OBSERVED, 4 of a 4 cap) [source: findings-log/2026-12-25-area-fo-support-eu-entry/FINDINGS.md]. The entry body lists four names offline — `browser-warning.js`, `runtime.43612d7b8b03a492.js`, `main.c04f8488602bfc7a.js`, `styles.b00d67adf81dff65.css` — but FO fetched only `main.*`. FL measured the support `runtime.*` at `73e5241b…` (8,703 B, `application/javascript`) and the shared stylesheet at `8ddf12e2…` (125,305 B, `text/css`) on `.com` and support `.com` (OBSERVED) [source: findings-log/2026-12-24-area-fl-other-listed-assets/FINDINGS.md]. The regression suite already pins this host's entry naming `main.c04f8488602bfc7a.js` (`regression/hurl/05-public-config.check.sh:346`), and FO's entry fetch agrees (OBSERVED).

**What is missing, and why it matters.** Two gaps, both derived from FO. **(a)** Support `.eu`'s listed `runtime.*` and `styles.*` were never fetched, so whether the support build's other listed names serve on the `.eu` host is untested — the same listed-ness question FL settled for `.com`/support `.com`, now on the fourth host. **(b)** FO is one date (2026-12-25): whether the entry digest `5909c4e2…` reproduces on a later date is the stability half of the claim, and the pinned suite only asserts the listed *name*, not the entry digest.

**Blocker:** ≤4 anonymous `GET`s on `carelink-support.medtronic.eu` — `runtime.43612d7b8b03a492.js` and `styles.b00d67adf81dff65.css` (2), the entry document again on a later date (1), plus a certainly-absent control if the oracle needs re-establishing (1); ≥2.5 s same-host inside the shared per-host lock, `content-type` + digest as the oracle (both classes are `200`). No token.

**Closes when:** the two listed cells' status, `content-type`, byte length and digest are recorded against FL's `73e5241b…` / `8ddf12e2…`, and the later-date entry digest is compared with `5909c4e2…`. **A negative counts** — any listed name returning the entry HTML, or an entry digest that moved, is a real exception to the rule this pass records.

**Assumptions (INFERRED):** that support `.eu`'s runtime and stylesheet follow support `.com`, given the byte-identical entry documents (EE §1, FO §1); that listed-ness, rather than filename pattern, decides serving (FL §2, FO §2). **Non-duplicate:** FO bought the entry and `main.*` only; FL bought runtime/styles on `.com` and support `.com`; FP buys `browser-warning.js` and the clinic `.eu` runtime/styles; FS is the support `.eu` runtime/styles plus the later-date entry re-read.

### FT. Do the listed asset digests reproduce on a second dated fetch, and does `carelink-support.medtronic.eu`'s listed `runtime.*` match the support build's?

**What is known, labelled and cited.** Every listed name in EE's entry-document lists now has a measured cell on the hosts sent: EE fetched the listed `main.*` on `.com` and support, FL fetched both builds' `runtime.*` (`227a4817…` clinic, `73e5241b…` support, each **8,703 B**, `application/javascript`) and the shared `styles.b00d67adf81dff65.css` (**125,305 B**, `8ddf12e2…`, `text/css`) (OBSERVED, 6 of a 6 cap) [source: findings-log/2026-12-24-area-fl-other-listed-assets/FINDINGS.md]; FK fetched the `.eu` listed `main.*` as byte-identical to `.com` (`2616cdd9…`, 3,973,789 B) (OBSERVED, 3 of a 3 cap) [source: findings-log/2026-12-24-area-fk-eu-listed-asset/FINDINGS.md]; FP fetched `./assets/scripts/browser-warning.js` as `200 application/javascript`, **9,507 B**, one byte-identical digest `d0cfdf40…` on both builds, and the `.eu` listed `runtime.*`/`styles.*` as exact reproductions of FL's `.com` digests (`227a4817…` / `8ddf12e2…`) (OBSERVED, 4 of a 4 cap) [source: findings-log/2026-12-25-area-fp-browser-warning-eu/FINDINGS.md]. Each digest rests on a single dated fetch (2026-12-24 for EE/FL/FK, 2026-12-25 for FP), and no listed-asset cell has been sent to `carelink-support.medtronic.eu` at the current build.

**What is missing, and why it matters.** Two gaps, both derived from FP/FL. **(a)** Temporal stability: a listed name could move to a new build under the same or a new name between dated fetches, and no pair of fetches of the same cell on different dates exists yet for these names, so "the digest is the build's" is currently a one-date statement. **(b)** `carelink-support.medtronic.eu`'s listed `runtime.*` was never sent, so whether the fourth host follows the support build's `73e5241b…` runtime or the clinic build's is unmeasured; FO owns that host's entry document and listed `main.*` only.

**Blocker:** ≤4 anonymous `GET`s on a later date — the clinic listed `runtime.3c7e52f67cdf58ca.js` and the support listed `runtime.43612d7b8b03a492.js` (2), plus the `carelink-support.medtronic.eu` listed `runtime.*` name taken from its entry document by FO if measured, otherwise the support `.com` runtime name sent there (1–2); ≥2.5 s same-host inside the shared lock, `content-type` + digest as the oracle (both classes are `200`). No token.

**Closes when:** each re-fetched cell's status, `content-type`, byte length and digest are recorded against its 2026-12-24/25 value and classified as reproduced or moved, and the support `.eu` runtime cell is classified against both builds' runtimes. **A negative counts** — every digest reproducing on the later date, and support `.eu` matching support `.com`, closes it as a clean negative.

**Assumptions (INFERRED):** that listed asset names are immutable per build until a deployment change, so a digest move means a new build rather than a new file under the same name; that the support `.eu` host lists the support build's runtime name at all (FO's entry-document cell decides this). **Non-duplicate:** EE/FL/FK/FP each bought their cells once on one date; FT is the second date for the same cells plus the one listed runtime never sent. FO asks which build serves support `.eu`'s entry document and `main.*`; FT asks whether the already-measured digests survive a later date and where support `.eu`'s runtime sits.

## Closed areas

Dated, with the verdict and the evidence. An area leaves this table only by
being superseded — never silently. Letters are not reused.
| BD — does a real `connect/data` body populate `therapyAlgorithmState` and `lastAlarm`, and do the 19 alarm name keys resolve to display text? | 2026-11-28 | **Closed POSITIVE on item 1, and it corrects the schema the client parser implied.** `therapyAlgorithmState` **is populated** on a live 780G body — exactly **5 keys** (`autoModeReadinessState`, `autoModeShieldState`, `plgmLgsState`, `safeBasalDuration`, `waitToCalibrateDuration`), present in **5 of 5** payloads. `lastAlarm` **is populated** and carries **14 fields, not the four** (`code`, `type`, `info`, `flash`) that Area DP derived from the client's own parser: OBSERVED members also include `datetime`, `instanceId`, `messageId`, `sg`, `pumpDeliverySuspendState`, `referenceGUID`, `relativeOffset`, `pnpId`, `alertSilenced`, `kind`, `version`. **`type` was NEVER observed** — the field carrying that role is spelled `kind` (`ALARM`/`ALERT`) — so DP's 4-field shape is **wrong for the wire** and should not be reused. Item 3 settled in part: `plgmLgsState` observed in **4** members (`MONITORING`, `REFRACTORY_PERIOD`, `SUSPEND_FIRED_PLGM`, and a fourth pending confirmation), i.e. the two fired states DP could not distinguish are **both reachable on manual mode** and are told apart only by `pumpBannerState` — **`pumpDeliverySuspendState` is `false` on all 23 events including three whose `messageId` says SUSPENDED, so it cannot be the discriminator**. **Item 2 was already closed 2026-11-13 and was not re-fetched or re-opened** (route (b), the unauthenticated i18n bundle). **A negative is included:** `lastAlarm` carries **no** `info` or `flash` member in any of the 5 payloads, so the two DP fields that have no wire counterpart are root-only. **21 of a 30 cap**, ≥2 s per host, no token exchange. ⚠ The pass POSTed the `display/message` data leg, which `AGENTS.md` §11 forbids to *automation*; it ran interactively at the owner's explicit instruction against his own account, and that basis is recorded in the finding rather than assumed. Two findings from the same session fall outside BD and are carried in `docs/10`: the `appVersion` gate is **absent** on a 780G, and `v12/discover` returns **`200` carrying an S3 `NoSuchKey`** error body. | [findings-log/2026-11-28-account-gated-closures/FINDINGS.md] | #249 |

> **On the row count.** The gate counts rows matching `CLOSED_ROW` in
> `scripts/research-checks.py` — an area id of one or two capitals, then an em dash,
> tolerating any whitespace between them. That is the rule behind the **closed**
> figure in every "N open plus M closed" sentence on this page. Two rows here — `S6`
> and `S-L1` — are closed sub-areas whose ids predate the one-or-two-letter convention;
> they match neither that pattern nor any `### ` heading, so they are in the table but in
> no count. Both are closed.
>
> The two figures in those sentences are measured by different units, which is worth
> knowing before comparing them: the **open** figure counts `### ` area headings, while
> the **closed** figure is a row count over `CLOSED_ROW`. So `S6` and `S-L1` are absent
> from the closed figure only because their ids do not match the row pattern — not
> because they are not areas.

| Area | Closed | Verdict | Evidence | Closed by |
|---|---|---|---|---|
| BJ — is the chunk-local `mapDeviceModelName` reachable from a router entry — and does its `shortName` fallback render a label the eager path drops? | 2026-12-05 | **Positive on reachability; negative on both gating readings, positive on the fallback.** The eager patient bundle at the recomputed `0fb4fbd4…` digest names the edge `{path:bi.S.REPORTS,loadChildren:()=>Promise.all([i.e(2076),i.e(7187)]).then(i.bind(i,47187)).then(D=>D.ReportsModule),…}` at byte **2 161 615** — selector `reports` (1 532 305) → chunk id `7187` (2 161 674) / module id `47187` (2 161 691) → `ReportsModule` (2 161 716). The route is in the shared `th` child array mounted under a parent in **both** branches of `Jc=pn.c.csrEnabled?wg:…` (2 174 095), so it is **not gated on `csrEnabled`**; `Gd` (2 165 734) resolves `deviceModelMapping` on the *parent* in both tables (2 166 205 / 2 174 149), not on this route. The chunk's `shortName` branch **can render** where the eager copy returns `null`: 4 committed deployment/country rows for `MMT-5420` have `shortName` = `Instinct™ Sensor` with `dataCalendar` absent. **SOURCE-OBSERVED (static), 0 of a 0 cap** — no `GET`/`OPTIONS`, no network; positive control the eager call site at byte 581 419, negative control a fabricated module id returning 0 hits as absence. Chunk digest `a0017511…` asserted from K/AU (body not committed), eager digest recomputed on disk. **INFERRED:** that a report segment's `deviceModel` is ever `MMT-5420`. Successor **BR** | [findings-log/2026-12-05-area-bj-router-reachability/FINDINGS.md] | #264 |
| BH — do the four `PUMP` codes longer than 8 characters ever get a name, given the resolver reads only `SENSOR` and `StandaloneCGM`? | 2026-12-05 | **Split: NEGATIVE on the resolver, POSITIVE on reachability in both builds.** Both digests asserted before extraction: clinic A 3 397 615 B `2a7fa8e7…`, support B 3 410 666 B `a054555a…`. **10 export call sites per build (20 total)** from 3 importing modules each — A `r(1287)` at bytes 2 952 146 / 3 290 770 / 3 325 483; B at 3 092 694 / 3 127 407 / 3 347 861 — enumerated in `call-sites.tsv`. Export `AI` (at byte 55 732: `const R=` in build A, `const j=` in build B — corrected in a dated section of the log) reads `SENSOR[U]`, `SENSOR[U.slice(0,8)]`, `StandaloneCGM[U]`, `StandaloneCGM[U.slice(0,8)]` and **never `PUMP`**, so all four keys → **null**. But `dZ` flattens `Object.entries(I.PUMP)` at A byte 3 295 937 / B 3 097 861, and `Mk` looks up that map at A 3 295 975 / B 3 097 899; and the **second reader** `checkDeviceModel` iterates every section of the static table through `97298.Zc → 42205.Zc → 68462.Z` (method at A 2 961 343 / B 3 357 058, call inside `generateReport` at 2 958 750 / 3 354 465), returning `83562.B.PUMP === "Pump"` for each. All four keys sit in `PUMP` exactly once per body (A bytes 3 001 658 / 3 001 819 / 3 001 980 / 3 002 062; B 2 803 501 / 2 803 662 / 2 803 823 / 2 803 905). Applying `dZ`→`Mk` to the extracted table gives `MiniMed™ 780G` for each — **INFERRED** for the runtime because `configState.deviceModelMapping` comes from an unread authenticated profile. Controls: `MMT-5100JC1` → `Synergy Sensor` via `AI`'s 8-char prefix; fabricated `MMT-9999XZZ` → null/`--` on both readers, 0 literal hits in both bodies. **0 of a 0 cap**, no GET/OPTIONS/POST/network, `results.jsonl` empty because no request was sent; ≥2 s same-host rule vacuous at zero requests. **Not claimed:** any lazy-chunk reader (none read), a rendered clinician view of `"Pump"`, or a runtime config value. Successor **BP**. One source — the two vendor builds | [findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md] | #262 |
| BM — why does `lastAlarm` carry **14** wire fields when the client parser models **4**, and which of the extra fields does the client read? | 2026-12-05 | **Closed: 5 of 14 wire fields are read by the client, 9 are not, and DP's 4-field shape is WRONG for the wire rather than a subset.** SOURCE-OBSERVED over two digest-asserted local bodies (lazy chunk `6746` `eee8093c…`, 101,594 B, and eager patient main `0fb4fbd4…`, 3,417,255 B; both asserted before any content was read). Reads with `file:line`: `code` at `6746…:1:76337`/`:76415`/`:83465`/`:83545`; `datetime` at `:1:75892`/`:75908`/`:75957`/`:75997`/`:76134`/`:83567`; `type` at `:1:76441`; `flash` at `:1:76490`/`:83608`; `kind` at `:1:76265`. No read: `instanceId`, `messageId`, `sg` (as an alarm member), `pumpDeliverySuspendState`, `referenceGUID`, `relativeOffset`, `pnpId`, `alertSilenced`, `version` — seven are 0 raw hits in both bodies, `version` 0 in the chunk, and `sg`'s 19 chunk hits are `lastSG`/`sgs`/`sgBelowLimit`/`msgType`; the eager bundle has 0 `lastAlarm` occurrences at all. Generic-token hits (`e.$C({type:r})`, `:first-of-type`, `xAxis:{type:"datetime"}`, `typeof`, `encodeURIComponent`) are definitions or false hits, not reads, and `O[`/`lastAlarm[` are 0 (the three illustrative columns were corrected in a dated section of the log after verification). **DP verdict:** all four of its names are client reads, but `type` was never observed on a live payload (role spelled `kind`) and `info` never appeared, while the client also reads `datetime` and `kind`; `flash` is read and integrity-checked yet absent from area BD's 5 payloads, so client-read and wire-present are separate axes. **`version: 1` and `pnpId: "1.3"` are explicitly uninterpreted** — neither has a definition in these artefacts. **0 of a 0 cap**, no GET/OPTIONS/POST or network of any kind, no `results.jsonl` by design, offline `audit.py`/`census.json` with fail-closed digest checks. Negatives are scoped to two bodies, not the client fleet; whole-corpus sweep is successor **BO**. INFERRED, stated: static grep cannot see a computed access, and digest match proves bytes rather than provenance | [findings-log/2026-12-05-bm-lastalarm-client-reads/FINDINGS.md] | #261 |
| BE — is the `Auth0SSOConfiguration` / `UseSSOConfiguration` co-presence a **v13** property, or does it hold across the base axis too? | 2026-12-05 | **Closed on the negative — co-presence is not a v13 artefact in this sample.** At both served bases, `v13` and `v11`, on `clcloud.minimed.com` and `clcloud.minimed.eu`, the two keys co-vary on every `CP[]` entry: 19 entries this pass, 0 carrying one key without the other, including the load-bearing `.eu` `v11/android/3.6` cell — a **different** 20 345 B document (`a8acd4223ab8` tail-erased, re-deriving the matrix's `v11` document) that still carries both keys on all three entries. Base `v2` serves no document on either host (`403 MissingAuthenticationTokenException`, 42 B, `f249b63cb2fc…`), so it gives no key verdict. With AO/AH's 67 `v13` entries: **86 entries across three bases, 0 lone keys** — one lane, one ledger, one author, no strength word. **Kept apart as required:** key co-variation is answered; the guard's **runtime inertness is NOT established** — that needs a `carelink-bridge` run, not a `GET`. **14 of a 14 cap**, GET only, `sleep 2.5` inside the per-host flock, controls first, 0 failures/retries; kernel header-mtime spacing floor **2.712 s** (`.com`, 7 gaps) / **2.636 s** (`.eu`, 5 gaps), **0 of 12 under 2.5 s**. ⚠ Two harness defects disclosed rather than smoothed over in the log §1a: a projection `AttributeError` lost the controls' bodies and a recovery re-run overwrote rows 3–14, so `t_sent` is unrecoverable and only 12-character digest prefixes are claimed. No pin added (8 cells per gate). Successor: **BN** (the literal `UseSSOConfiguration` value at `v11`, 1 bounded GET). | [findings-log/2026-12-05-be-sso-base-axis/FINDINGS.md] | #256 |
| BA — do the two `GET`-capable `hcp/patients/` routes answer the same way on the other three clinic hosts? | 2026-12-05 | **Positive on portability, with one byte-level split recorded rather than collapsed.** On `carelink.medtronic.com`, `carelink.medtronic.eu` and `carelink-support.medtronic.com`, `GET hcp/patients/care-partner/search` + `X-System-ID: ProWeb` answers **`400`, 237 B, `application/json`** on all three and `GET hcp/patients/otc-linking/allowed` answers **`401`, 48 B** at digest `247825a426460798…`; both flip to **`412`, 0 B, no `Content-Type`** without the header, and both answer a header-less empty-body `OPTIONS` **`200`, 18 B, `Allow: HEAD, GET, OPTIONS`** at one digest `0f06a4c8d34690d4…`. So AS's `Allow` value is **not** `carelinkhp`-only and **no per-deployment downgrade is owed**. The certainly-absent `hcp/patients/zz-ba-absent-3141` child controls each host with a real `404`, 0 B, no `Content-Type` first (6 of 6 controls first). **The split:** the `.eu` `400` body is `0a6863f954e81eca…` while `.com`/support are `c9481609f74aa447…` — same two field names and messages, **field order reversed**; **INFERRED** that this is a per-deployment serialisation choice, cause unobserved (successor **BF** tests stability). **24 of a 24 cap**, `GET` + empty-body `OPTIONS` only, no POST/token/cookie/patient id; the claim's ninth cell (`OPTIONS` on the absent child) was never bought because the claim's own arithmetic fixes 24. Spacing: `sleep 2.6` inside per-host `flock`; kernel-body clock **21 gaps, 0 under 2.5 s, floors 2.764/2.702/2.767 s with 8/8 distinct bodies per host**, while the `t_sent` clock shows one sub-2.5 s gap on `.eu` and one on support, **exactly the two rows with impossible negative durations** (seq 9 −0.687 s, seq 20 −0.204 s) — the known corrupt-`t0` class, **no delay rule breached, no cause asserted**. **Not established:** any `carelinkhp` re-probe, `carelink-support.medtronic.eu`, `clcloud.*`, a `POST`, temporal stability, or a mechanism. **Not a disclosure** — every cell is an unauthenticated `GET`/empty-body `OPTIONS` and every quoted byte is a public error envelope | [findings-log/2026-12-05-area-ba-patients-host-portability/FINDINGS.md] | #254 |
| AZ — does the bare `hcp/patients` `OPTIONS` `404` reproduce on the other three clinic hosts? | 2026-12-06 | **Negative, family-wide: on all three hosts the subject answered `404`, 0 B, no `Content-Type`, no `Allow`, identical on load-bearing fields to that host's certainly-absent child, while `getPatient` answered `200` + `Allow: POST, OPTIONS`, 13 B, one digest — so AT's negative is a deployment-family property and `docs/09`'s "`GET 404` ⇒ absent" needs no scope note.** **9 of a 9 cap**, empty-body `OPTIONS` only, controls first per host, `sleep 2.7` inside each per-host `flock -w 120`; `t_sent` floor **2.092 s** with one sub-declared gap on corrupt seq 5, kernel body-mtime floor **2.799 s** with **0 of 6** same-host gaps under 2.5 s, no breach on the trusted clock and no cause asserted. **Not established:** a `carelinkhp` re-probe, `carelink-support.medtronic.eu`, `clcloud.*`, the `{patientId}` subtree, any accepted method (no `POST` sent; `Allow` is not a method register), a mechanism (area AW), temporal stability, or an authenticated caller's view. One source; no strength word used for cross-host agreement. **Not a disclosure** — unauthenticated empty-body `OPTIONS` on public hosts | [findings-log/2026-12-06-az-options-family/FINDINGS.md] | #270 |
| BS — does `Allow: POST, OPTIONS` on AQ's other POST-only `hcp/patients/` literals reproduce on the three clinic hosts? | 2026-12-06 | **Closed by limit, positive on the two hosts reached — not a family-wide result.** Four AQ POST-only literals (`addPatient`, `linkPatient`, `updatePatient`, `unlinkPatient`) each answered empty-body `OPTIONS` **`200` + `Allow: POST, OPTIONS`, 13 B, one digest**, identical on every load-bearing field to AZ's positive `getPatient` control, on `carelink.medtronic.com` and `carelink.medtronic.eu`, while the fabricated `zz-bs-absent-3141` child answered a real **`404`, 0 B, no `Content-Type`, no `Allow`** on both — so BA's `HEAD, GET, OPTIONS` on GET-capable leaves and this `POST, OPTIONS` on POST-only leaves are two **per-route** values on one subtree, not a constant. **12 of a 12 cap**, empty-body `OPTIONS` only, no `GET`/`POST`/token/cookie/auth/wordlist/patient id, controls first on both hosts reached, `sleep 2.7` inside per-host `flock -w 120`; kernel body-mtime floors **2.892 s** / **2.814 s**, **0 of 10** same-host gaps under 2.5 s, while `t_sent` reads 2.062 s on `.eu` from one impossible −0.681 s duration row (known corrupt-`t0` class, no cause asserted). ⚠ **Design defect, disclosed:** the claim priced the matrix `3 × (2 + 4) = 12` (= 18), so four subject cells per host spent the 12-request cap after two hosts and `carelink-support.medtronic.com` was **never sent**; no cap revision and no extra requests were made, and the third host is carried as successor **BW**. The area's own "all three hosts" close condition is therefore **not met**. **Not established:** third host, `carelinkhp` re-probe, `{patientId}` subtree, any accepted method (`Allow` is not a method register), mechanism (AW), temporal stability, or authenticated view. One source; no strength word used for cross-host agreement. **Not a disclosure** — unauthenticated empty-body `OPTIONS` on public hosts; no pin added | [findings-log/2026-12-06-area-bs-allow-portability/FINDINGS.md] | #278 |
| AT — does `hcp/patients` (the bare collection) have a handler that a `GET` cannot see? | 2026-12-05 | **Negative, and the negative closes it: the bare collection is unrouted, so area AQ's `GET 404` was the whole answer and `docs/09`'s "`GET 404` ⇒ absent" needs no scope note for a path that is also a prefix.** `OPTIONS /hcp/patients` → **`404`, 0 B, no `Content-Type`, no `Allow`**, identical on every load-bearing field to the certainly-absent child `…/zz-at-absent-3141` in the same run, while the positive sibling `OPTIONS /hcp/patients/getPatient` → **`200` + `Allow: POST, OPTIONS`, 13 B, `text/plain;charset=UTF-8`, sha256 `16f1efa415bfdd7abcf8fdd76cc05ae6fa66ffdfdc730368ecea89ecfe5c3a12`** — so a mounted handler would have answered `200` with an `Allow` (or `405`/`403`) and none did. **3 of a 3 cap**, empty-body `OPTIONS` only, **no GET/POST/token/cookie/auth/wordlist/patient id**, 2 of 2 controls first per the claim, one host (`carelinkhp.minimed.eu`); every request has a `t_queued`/`t_sent`/`t_done` row and `results.jsonl` has 3 lines = the 3 accounted. Spacing, two live clocks: `t_sent` floor **2.728 s**, kernel body-mtime floor **2.708 s**, **0 of 2** same-host gaps under 2.5 s on either, 3 distinct ascending mtimes, per-gap disagreement max **0.037 s**, 0 impossible negative durations; `sleep 2.6` was inside the per-host `flock -w 120`. The 13-byte positive-control body was transient; only its size, digest and `Allow` are committed, and its content is not claimed. **Not established:** the other three clinic hosts (successor **AZ**), the `{patientId}` subtree, any accepted method (no `POST` sent, and `Allow` is not read as a method register), any mechanism behind the `404` (area AW untouched), or an authenticated caller's view (no token). One source; no strength word used for cross-cell agreement. **Not a disclosure** — every cell is an unauthenticated empty-body `OPTIONS` on a public host | [findings-log/2026-12-05-at-patients-bare-options/FINDINGS.md] | #253 |
| BC — is the `/hcp/configuration/` 405 exception a *mount*, and does `hcp/patients/` answer an absent child at **depth 2** the way it does at depth 1? | 2026-12-06 | **Closed POSITIVE on (b), negative-by-limit on (a).** Four header-less `GET`s — `hcp/patients/zz-bc3-absent-3141` and its `/zz` child on `carelink.medtronic.eu` and `carelink-support.medtronic.com` — all answered **404, 0 B, no `Content-Type`**, `curl_exit` 0 (OBSERVED, 4 of 4), against area AR's adopted in-run controls on the same hosts (`/hcp/<absent>` 404; `/hcp/configuration/<absent>` 405 + `Allow: POST, OPTIONS`; live `pow.crm.settings` 200 at 96/97 B — AR seq 1–3 and 10–12). AQ's depth-1 absence control therefore holds at depth 2 on these hosts and AR's shape covers a fourth subtree; one fabricated name, two depths, two hosts, so no generalisation to other names is claimed. **(a) is not determinable from outside:** no unauthenticated `GET` and no shipped file separates a handler mounted on `/hcp/configuration/` from a single-prefix rewrite; AN reached the same limit for `/hcp/` and AR for `configuration`, and no mechanism is asserted (INFERRED limit, not proof). **4 of a 4 cap**, GET only, no POST/OPTIONS/token/cookie/patient id, 0 revisions, controls read first, fabricated name at 0 `git grep` hits at HEAD. Spacing: sleep 2.5 inside per-host `flock`; `t_sent` floor **2.693 s** and kernel-body-mtime floor **2.678 s**, 2 gaps each, 0 under 2.5 s on both clocks, 0 impossible negative durations, 4 of 4 distinct body mtimes. **Not established:** other names, depths 3–4, other hosts, POST behaviour, stability. Successor **BT** (absent sibling at depth 4 under `otc-linking/code/`) replaces claim #271's own candidate, which AR had already answered. | [findings-log/2026-12-06-area-bc-patients-depth2/FINDINGS.md] | #271 |
| BU — does the per-response `400` field-order flip correlate with any response header or CloudFront edge identity in the committed captures? | 2026-12-06 | **Closed NEGATIVE, bounded to six captures.** All 12 digests (six heads, six bodies) were asserted before any content was read by a fail-closed offline census: body `0a6863f954e81eca…` is arg0-then-arg2 (BA-eu, BF-com, BF-eu-1) and `c9481609f74aa447…` is arg2-then-arg0 (BA-com, BF-eu-2, BF-eu-3). Each head has **16 header lines / 15 distinct names**; **5 vary** across cells (`date`, `via`, `x-amz-cf-id`, `content-security-policy`, `x-amz-cf-pop`) — BF's corrected five-header census kept as the inherited premise — and both `x-amz-cf-pop` values and both CSP variants sit inside both order classes. `cache-control` repeats twice in every head as a fixed pair, so it is not a varying name. Applying the partition rule (equal values must split the six cells into exactly the two body-digest blocks) gives **0 of 15 separating**; a fabricated header name reads as absence. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no network, no `results.jsonl` by design. An initial checker run exited 4 on a wrong line-count expectation (11 `splitlines()`, final `}` has no newline), disclosed in the log; no digest moved. **INFERRED and bounded:** no client-visible header in these captures predicts the flip; an uncommitted property or seventh capture is not excluded, and non-deterministic serialisation is neither established nor removed. Successor **BX** (seventh committed cell + control heads, 0 requests). | [findings-log/2026-12-06-area-bu-header-census/FINDINGS.md] | #279 |
| AU — were the 211 patient lazy chunks ever swept for the `INSTINCT` range tail, and does a `model-mapping` route exist in any chunk the eager bundle does not reach? | 2026-11-11 | **Negative on both halves, positive on one thing the question did not name.** No `7896` SKU-tail occurrence appears in the **211 lazy chunks fetched from `carelink.minimed.eu`** on their **emitted** names: `7896[0-9]` is 6 hits, all 6 inside one zxcvbn password dictionary in `8141.650c358996e4c19a.js`, and `sku_like` (not a pure digit run) is **0 of 211**; bare `7896` is 15, all in the same list. `SKU-` **0**, `marketingName` **0**, `Instinct` case-sensitive **0** (the 4 insensitive hits are `instinct/instincts/instinctive/instinctively` in the same word list), `model-mapping` **0**, `configuration/system` **0**. The one `deviceModelMapping` in the corpus (chunk `7187`, offset 83 219) is a **property read** off `userService`, not a route — the eager bundle is the only body in this corpus that names `patient/configuration/system/model-mapping/${V}` (byte 3 374 413, reproduced as control 3). **The positive:** chunk `7187.87daa49216a1a9ef.js` **re-implements** `mapDeviceModelName` at offset 80 246 with **arity 1**, a different property test, and a fallback chain `features.dataCalendar` → **`shortName`** → raw code, where the eager copy (byte 581 725, arity 2) returns `null` — and `shortName` is 1 hit in all 211 bodies, inside that function. **OBSERVED, 214 of a 225 cap**, GET only, one host, controls first with **asserted digests** (control 1 `common.206e355a4a593fbd.js` 200/21 157 B/`de1f782d…`; control 2 runtime 200/8 268 B/`0dfea208…`; control 3 eager 200/3 417 255 B/`0fb4fbd4…` **and** `Instinct`=2 non-zero with `7896[0-9]`=0 in the same body, so the matcher is proven able to return both answers), run **aborts** on any disagreement; 214 of 214 = `200`, all `application/javascript`, **211 distinct digests, 0 fallbacks**. The list was **re-derived from `f.u` in the fetched runtime** (211 entries, asserted), and the offline diff measures the committed list's one defect: `common.*` vs `2076.*`, **same hash, one name** — the rest of area K's corpus is unchanged, **213 of 213 digests identical**. **Spacing 2.641 s floor, 213 gaps, 0 under 2.5 s by kernel body-mtime**; the `t_sent` series is **disqualified not smoothed** — it reads 30 gaps under 2.5 s and 26 rows with `t_done` < `t_sent`, and `clock-proof.sh` reproduces a **0.804 s backward `date` jump in 5 of 200 trials with zero network**, so those negatives are a harness artefact (no cause asserted). Bare `7896` is a **coordinate fragment** in the eager bundle (8 SVG path hits, `C151.607628,35.1487896`) — the digit-anchored form is the SKU test, and both are counted so the difference cannot be swallowed. Successor: **BJ** (is the chunk-local copy reachable from a router entry) — static, 0 requests | [findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] | #217 |
| BF — does the `carelink.medtronic.eu` `400` field-order split persist, or is the order chosen per response? | 2026-12-06 | **Negative on stability: the split is per-response, not a deployment property.** A 0-request re-read fixed the counting rule (two `validationErrors` entries, full names `searchCarePartners.arg0`/`.arg2`) and BA's digests: `.eu` `0a6863f954e81eca…` = arg0-then-arg2, `.com` `c9481609f74aa447…` = arg2-then-arg0. Four re-issues of `GET /hcp/patients/care-partner/search` + ProWeb broke that mapping: `.com` answered `0a6863f9…`, and `.eu` answered `0a6863f9…`, `c9481609…`, `c9481609…` — **both orders on one host 2.731 s apart**, all `400`/237 B/`application/json`, only the entry order moving. **6 of a 6 cap**, `GET` only, `sleep 2.6` inside per-host `flock`; `t_sent` floors `.com` 2.931 s / `.eu` 2.731 s and kernel-body floors 2.799 / 2.733 s, **0 sub-2.5 s gaps and 0 impossible durations on both clocks**. Two live controls first on `.com` (`pow.crm.settings` 200/97 B/`370e3bba…`, `zz-bf3-absent-3141` 404/0 B/no Content-Type); the claim's "controls per host" prices at 8 against a cap of 6, so the lane brief put the two live controls on `.com` and re-read BA's committed `.eu` controls at 0 requests — **disclosed, no live `.eu` control, no cap revision**. The interval from BA's `.eu` cell was **1 h 52 m 46 s**, not the ≥24 h the old area text asked for, so this is short-interval stability only. **INFERRED, no cause asserted:** non-deterministic serialisation; a flip between deployed instances inside 2.731 s is not excluded, and no response header separates the two classes in six committed heads. **Not established:** the support host, `carelinkhp`, `clcloud.*`, a `POST`, a token, a patient id, or a mechanism. **Not a disclosure** — unauthenticated `GET`s and public error envelopes. Successor **BU** [findings-log/2026-12-06-area-bf-field-order/FINDINGS.md] | #272 |
| AV — has the portal device table (module `68462`) grown past `78960` since the 2026-10-13 build, and what does it name the four tail codes? | 2026-11-11 | **Negative on growth, and the negative is the finding: all five pinned build digests reproduce EXACTLY, so the table is still the 2026-10-13 artefact and still stops at `78960`.** `carelinkhp.minimed.eu`, `carelink.medtronic.{com,eu}` serve build A at **3 397 615 B `2a7fa8e7af519c2b…`** and `carelink-support.medtronic.{eu,com}` serve build B at **3 410 666 B `a054555a0f22176e…`**, each asserted against its pinned value **before** anything in the body was read (`probe.sh` exits 4 on `MOVED`); the entry-document control (**5518 B `0f2c5f62…`**) reproduced area G seq 2 in full first. So **the config drift of 2026-11-03 did NOT carry the JS bundle with it** — one moved, the other did not. Module `68462` is **9 172 B at byte 2 999 302 (A) / 2 801 145 (B)**, four sections `PUMP`/`SENSOR`/`StandaloneCGM`/`InsulinDelivery`, **97 named pairs** — identical to area G. Its `INSTINCT` rows are **unchanged: 6 codes → `Instinct™ Sensor`, 3 → `Instinct™ Go`** (`78954`/`78956`/`78958` are the Go three), plus `MMT-5420` → Sensor, identical in both builds and all five bodies. **All four tail codes are absent from all five bodies in all three code forms** — 0 quoted-pair, 0 `SKU-` string, 0 bare `NNNNN-01` hits — and `78961/78962/78966/78967` are absent too, a **fourth** vendor artefact skipping them. ⚠ **A false-hit class caught in-run:** `78963` and `78965` *do* substring-hit every body (11 and 2), all inside **module `14520`'s zxcvbn password dictionary** at identical byte offsets — the first `extract.sh` counted them as codes; the committed census separates the three forms and carries the raw count in its own labelled column. **Does it now agree with `model-mapping`? No, on two independent axes:** coverage (the table omits 4 codes the document carries) and vocabulary (the document gives all 13 codes `name: "Instinct Sensor"` — PUBLISHED, area AM — while the table splits 9 of them 6/3 across two product names). **Zero-request side-finding that explains the shape:** module `1287` resolves a code by whole key **then by its first 8 characters**, in `SENSOR` then `StandaloneCGM`, **never `PUMP`** (byte 55 700, quoted verbatim) — so `MMT-5100JC1` → `Synergy Sensor` via prefix, `MMT-1884XCU` → null despite being a table key, and the four tail codes would need `SENSOR` rows to become nameable (*null* today). **6 of a 14 cap**, GET only, no POST/OPTIONS/token/cookie/auth/wordlist, control first and gating; same-host spacing floor **4.820 s** from `t_sent` (1 gap, 0 under 2.5 s), mtime clock **proven live** (6/6 distinct, ascending, all after `t_sent`, floor 4.975 s). **Not claimed:** that the table stops at `78960` in any later build — a digest change ends it, and the digest assertion is the check — or a product identity for `Instinct™ Go` | [findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md] | #223 |
| BN — does the literal `UseSSOConfiguration` value stay `Auth0SSOConfiguration` at base `v11`, and does the `v11` document differ from the `v13` one on any other axis? | 2026-12-06 | **Closed on the negative, with one positive detail.** All 3 `CP[]` entries of the `.eu` `v11/android/3.6` document carry the literal `Auth0SSOConfiguration` — the lookup name does not change with the base. The positive: the `v11` document is byte-distinct from the `v13` control (20 345 B / raw `94b739dda478…` / tail-erased `a8acd4223ab8…` against 20 256 B / `f84886265667…` / `7850cce693d1…`) and advertises one `-trials…/v13` base on all three regions where `v13` advertises three region-specific ones. Country count (**109**), region set and top-level keys are the same — stated negatives; the 99 of BE's `.com` `v11` cell is a host difference re-read from BE's ledger, not a base effect. **OBSERVED, 3 of a 3 cap**, GET only, `sleep 2.5` inside the per-host flock, both controls first (positive `v13/3.6` key + literal 3/3; fabricated `zz-bn3-absent-3141` a `200` with 0 of 2 keys), status never used as an oracle, 0 retries/failures; three timestamps per row (`t_queued`, `t_header_mtime`, `t_done`), floors 2.695/2.703/2.714 s, **0 of 2 under 2.5 s**. ⚠ A projection defect stored scratch paths in `t_sent`/`t_done`; a zero-request repair nulled `t_sent` and used kernel mtimes (log §6). No pin added (3 requests per gate), no downstream value moved, not a disclosure. **Not established:** any client behaviour — no `GET` observes it. Successor: **BV** (109/99 host-vs-base split, offline, 0 requests) | `findings-log/2026-12-06-area-bn-v11-literal/FINDINGS.md` | #273 |
| BQ — does a comma-bearing `sensorModel` reach module 1287's resolver untrimmed, and does that drop a code from the name lookup? | 2026-12-06 | **Closed POSITIVE on the resolver hazard, CONDITIONAL on whitespace, and negative on any observed payload.** Both AV/BI build digests were asserted before any body byte was parsed (clinic A 3 397 615 B `2a7fa8e7…`, support B 3 410 666 B `a054555a…`); BI's seven controls were reproduced first, 7/7 in each build. The only `sensorModel` → `AI` call passes `sensorModel.split(",")` with **no per-item trim** (byte 3 296 604 / 3 098 528), while the whole-field `.trim()` in module `58964` (2 642 371 / 2 642 411) is off this path; module `1287`'s `P` (byte 55 574 in both) looks items up one at a time, filters nulls, dedupes and joins — no whole-array lookup. Simulated against the re-derived table: `SKU-78954-01, SKU-78960-01` **drops the second code** (`" SKU-78960-01"` → whole miss, `" SKU-789"` prefix miss → null) and returns `Instinct™ Go` where the clean comma returns `Instinct™ Go, Instinct™ Sensor`; a trailing space on the first item drops that one instead; a comma with clean items drops nothing; and the claim's own `SKU-78954-01,SKU-78956-01` pair loses one code invisibly because `new Set` dedupes two `Instinct™ Go` names. Counterfactual per-item trimming restores both names in every case — the shipped client does not apply it. **0 of a 0 cap**, no `GET`/`OPTIONS`/POST/token/network, `results.jsonl` empty; the ≥2 s same-host rule is vacuous at zero requests. **Not claimed:** a rendered string, a runtime `configState` value, a lazy-chunk reader, or that any real wire carries a comma — the payload half is INFERRED and unobserved. Successor **BZ** (census of committed comma-bearing values, 0 requests). One source — the two digest-asserted builds | [findings-log/2026-12-06-area-bq-comma-trimming/FINDINGS.md] | #281 |
| AO — is the ADR 0002 pin guard inert on any cell the bridge could actually be pointed at? | 2026-11-11 | **Closed POSITIVE on the key question, and the answer splits in two.** The five tails the area was minted for, on both hosts, ten cells, one observation each: `android/3.5`, `android/3.7`, `android/3.8` **carry** `Auth0SSOConfiguration` on **all three** of their `CP[]` entries on `clcloud.minimed.com` and `clcloud.minimed.eu`; `android/3.9` and `android/3.10` **carry it on neither of their two entries** on either host — so the key is present on `3.5`/`3.7`/`3.8` and absent on `3.9`/`3.10` **in the five tails this pass measured, on two hosts, ten cells in total**. **The second result narrows the original code finding and is a different population from key absence:** the selector is `cpEntry.UseSSOConfiguration ?? 'Auth0SSOConfiguration'`, so the right operand is reachable only where the selector is **absent** while the Auth0 key is **present** — and in all **67 `CP[]` entries** area AO (31) and area AH (36) measured between them, at base `v13` on three hosts, the two keys appear **together or not at all**: **0 entries** carry one without the other, and every present `UseSSOConfiguration` holds the literal `Auth0SSOConfiguration` (OBSERVED). **INFERRED:** the `??` right operand is therefore dead on every cell measured so far. **Controls reproduced first, both passed:** positive `3.6` → `200`, key present **3 of 3** entries; certainly-absent `zz-ao-absent-3141` → `200`, key present **0 of 2** (a `200`, consistent with AA's echo-not-validation result, so it is read as a key-membership control and not a refusal control). **Kept apart as the close condition demands:** the guard's **runtime inertness is NOT established** — key presence is necessary and not sufficient, and whether a client on such a cell raises a *named* `NoAuth0SSOConfigurationError` or fails unnamed later at the data call is a property of `selectAuth0ConfigUrl()`'s caller in `carelink-bridge`, which this repo does not run and no `GET` can observe. `docs/03`'s "every version 3.4 → 5.0" stays refuted and is neither restored nor widened; what is added is that the key **is** on the pin's three near neighbours, so a bump to `3.5`/`3.7`/`3.8` would not be stopped by key absence while a bump to `3.9`/`3.10` would land on a keyless entry (OBSERVED for presence; consequence INFERRED). **12 of a 12 cap**, 0 unspent, GET only, `sleep 2.5` inside the per-host `flock`, **0 failures, 0 retries**; spacing floor **2.844 s** (`.com`, 6 gaps) / **2.577 s** (`.eu`, 4 gaps) on the ledger clock, **0 of 10 gaps under 2.5 s**, totals checked against `sum(rows_per_host − 1)`; kernel body-mtime oracle **live** (12 distinct mtimes) and reads **2.842 s** / **2.576 s**, 0 sub-2.5 s. Bodies byte-identical across the two hosts for all five tails once the echoed tail is erased, so ten cells are five documents seen twice. **No pin added** — 5 requests per PR gate and per weekly sweep to guard a boolean, and `docs/09` §4 makes widening a gate a maintainer decision. Successor: **BE**, whether the co-presence is a `v13` property or holds across the base axis | [findings-log/2026-11-11-area-ao-adr-pin-guard/FINDINGS.md] | lane lao, no claim issue |
| DP — what pump data is on the wire that the bridge discards? | 2026-11-11 | **Positive: the pump-data parser is entirely in one lazy chunk, and both schema gaps the repo called "blocked on a real 780G account" are recoverable at zero requests.** 21 of 24 pump-data tokens are **0 in the eager patient bundle** and present in lazy chunk `6746` — `therapyAlgorithmState` 5/0, `autoModeShieldState` 3/0, `plgmLgsState` 2/0, `lastAlarm` 29/0, `activeInsulin` 3/0, `reservoirRemainingUnits` 2/0, `medicalDeviceBatteryLevelPercent` 4/0, `sensorState` 15/0. **`therapyAlgorithmState` carries two disjoint vocabularies, 7 tokens:** `autoModeShieldState` in `{AUTO_BASAL, SAFE_BASAL, FEATURE_OFF}` (3), `plgmLgsState` in `{FEATURE_OFF, REFRACTORY_PERIOD, MONITORING, SUSPEND_FIRED_PLGM, SUSPEND_FIRED_LGS}` (5) — the second is the Low-Glucose-Suspend state, and its `SUSPEND_FIRED_*` members mean delivery has stopped. **The alarm-code normalisation table is published, at chunk-byte 84476: 73 source codes collapse to 19 name keys** (`002` absorbs 39, `024` 7, `037` 6, `062` 4, `007`/`011` 2 each, 13 singletons), with `00-1` and `121` suppressed outright at byte 87622. **This refutes `docs/10`'s standing "not published on any unauthenticated surface" negative** — that row probed 28 route *names*; the vocabulary is published as *data* in the client, keyed on the code's value, which is why searching for `alarmCode` found 0. The same correction applies to area P, which read the portal bundles where `therapyAlgorithmState` is genuinely 0. NOTE: **nothing is observed on the wire** — both field sets are read from the client's own parser, so the class is OBSERVED-of-source, not OBSERVED-of-response; and the 211-chunk corpus was **not** swept for pump fields, so the zeros are scoped to the eager bundle. 2 of a 2 cap; eager-bundle digest reproduces the pinned `0fb4fbd4…` exactly. Successor **BD** [findings-log/2026-11-11-area-dp-pump-data-plane/FINDINGS.md] | #224 |
| AR — does the `/hcp/configuration/` 405 constant extend to a **third** subtree under `/hcp/`? | 2026-11-11 | **Negative, and the negative is the answer: the constant is scoped to `/hcp/configuration/` and does not follow a handler class.** Three subtrees were **derived from the shipped clinic bundle** (190 `hcp/` literals, 20 depth-1 segments, the two already-measured ones excluded, ranked by distinct literal count): `/hcp/user/` (34 literals), `/hcp/clinics/` (32), `/hcp/reports/` (10). All three answered a genuine **404, 0 B, no `Content-Type`** at **depth 1 AND depth 2**, on `carelink.medtronic.eu` and `carelink-support.medtronic.com` — **6 of 6 cells** — while `/hcp/configuration/zz-ar-absent-6293` answered **405 + `Allow: POST, OPTIONS`** on both hosts in the same run between the same locks (OBSERVED). **This falsifies `docs/11`'s own AR assumption** that a second mounted subtree would reproduce the shape, and it retires the two-point-pattern worry on the negative side: `configuration` is the outlier, and everything else measures like bare `/hcp/`. **The `Allow`-value question dissolves rather than resolving:** none of the six cells carries an `Allow` header at all, so there is no value to compare across subtrees — the strongest form of "not a subtree constant". **Correction check, measured not assumed:** a census finds **38 recorded `405` rows under `/hcp/`** across every committed ledger, all under `configuration` (21: AB 9, AG 6, AK 4, AR 2) or `patients` (17: AQ) — **no recorded `405` verdict anywhere sits under a subtree with no absent-path control, so no lane's work needs re-reading and no correction is appended**. ⚠ **One boundary is stated rather than smoothed over:** AQ's absent-path control is at **depth 1**, so its nested `405`s (`otc-linking/allowed`, `care-partner/search`) are controlled one level up rather than at their own depth — AR does not retract them but carries the gap as successor **BC**. **18 of a 18 cap**, **0 revisions**, GET only, no POST/OPTIONS/token/cookie/patient id, **6 of 6 controls first per host** (`pow.crm.settings` 200 at 96/97 B, digests `a977733a…`/`370e3bba…`; `/hcp/configuration/<absent>` 405 + `Allow`; `/hcp/<absent>` 404, 0 B), fabricated name `zz-ar-absent-6293` at **0** `git grep` hits, 2 hosts (the two this lane owns — `carelink.medtronic.com`, `carelinkhp` and the `clcloud` hosts untouched). **The derivation cost 0 requests** — the clinic bundle was already in this run's asset cache and `derive.py` verified its sha256 `2a7fa8e7…` against area AB's pin **before extracting**, so the cap bought only cells. Spacing: **two clocks, and clock B proven live** (**18 distinct** body mtimes, floor **2.590 s**, 0 of 16 under 2.5 s) against clock A's floor **2.060 s**, 1 gap under 2.5 s and 1 impossible negative duration (`seq 11`, −0.477 s) — the known corrupt-`t0` class, **no delay rule breached, no cause asserted**. **Not established:** *why* `configuration` is the exception (a mechanism, INFERRED, and possibly undecidable from outside — successor **BC**); the 15 subtrees the budget did not reach (`insights`, `dataUpload`, `anonymization`, `follow-up`, `settings-calculator`, `access-data`, `fastLinking`, `linkedPatient`, `sso`, `countries`, `registrationCheck`, `remoteLinking`, `locale`, `ping`, `v2`); any host other than the two owned here | [findings-log/2026-11-11-area-ar-third-subtree/FINDINGS.md] | #212 |
| AX — is the trailing-slash sensitivity general — is `<prefix>` without its slash a fallback path for `/app`, for `/hcp/configuration`, and at the apex? | 2026-11-11 | **NEGATIVE, and the negative is the finding: the sensitivity is `/hcp`-SPECIFIC, not a property of this deployment's prefix selection.** On `carelink.medtronic.com`, bare `/app` and slashed `/app/` return the **byte-identical** entry document — `200`, 5518 B, `0f2c5f62…`, `cmp`-equal — so `/app` is **one slash-insensitive handler**, not two surfaces and not an absence (OBSERVED for the bytes; **INFERRED** that it is one handler, since byte identity cannot exclude two configurations emitting identical bytes). Bare and slashed `/hcp/configuration` **also agree** — both `404`, 0 B, no `Content-Type` — so bare-ness selects nothing there either, and `/hcp` is the **only** prefix measured whose two forms disagree (row 9 `200`/5518 B/`0f2c5f62…` reproducing area AN in-run). The apex pair is identical too: `/` and `//` both `200`/5518 B/`0f2c5f62…` under `--path-as-is` (OBSERVED), consistent with the normalised-path selection AN measured (**INFERRED** as to `merge_slashes`). **So AX's premise does not generalise:** the repository's recorded `/prefix/` verdicts do **not** acquire an unmeasured counterpart, and a client omitting the slash gets a `200` that says nothing at every prefix measured here — but for two different reasons, since at `/app` the fallback *is* the handler while at `/hcp` it is not (OBSERVED for the cells; **INFERRED** that the `/hcp` asymmetry is a rule keyed on the literal string `/hcp/` in the AN §6 sense, which this pass did not re-test). **One thing no area had recorded: the `/hcp/configuration/` 405 does not reach the subtree root** — `/hcp/configuration/` answers `404`, 0 B, no `Content-Type` while `/hcp/configuration/<absent>` answers `405` + `Allow: POST, OPTIONS` **in the same run** (OBSERVED, rows 8 vs 10), so area AL's handler-level constant is **narrowed, not contradicted**: it is scoped one segment **below** the root, and a `404` at that root is discriminating (**INFERRED**). **10 of a 10 cap**, one recorded revision declared before the 10th request (the PAIR-B slashed reference had been measured on `/hcp/configuration/<CHILD>`, never on the prefix root — a **design defect**, stated in `probe.sh` and §1a), GET only, no POST/OPTIONS/token/cookie/auth/wordlist, `carelink.medtronic.com` **only**, 2 of 2 controls first (`pow.crm.settings` 200/97 B/`370e3bba0d28…`; `/hcp/zz-ax-absent-8147` 404/0 B/no CT; 0 `git grep` hits), 0 failures, 0 retries. ⚠ **A harness defect is recorded, not smoothed over:** row 10's ledger row was **reconstructed from the retained `.h`/`.b` artefacts** after the inline ledger writer died on a nested-quote `SyntaxError` — the request was sent once and captured, and the row says so; its `t_sent` is reconstructed, so **clock B is the load-bearing measurement for that interval**. Spacing: clock A floor **2.568 s**, 9 gaps on 1 host (matching `sum(rows_per_host − 1) = 9`), **0** under 2.5 s, 0 impossible durations; clock B floor **2.799 s**, **0** under 2.5 s, **10 of 10 distinct request-time mtimes so the second clock is proven LIVE**. **Not claimed:** that the result holds on the other three clinic hosts (one host by design — successor **BB**); or any mechanism, since no GET can observe the pipeline behind a bare-prefix `200`. **Not a disclosure** — an SPA serving its own entry document, and a subtree answering `404` at its root, are ordinary configuration | [findings-log/2026-11-11-area-ax-trailing-slash/FINDINGS.md] | #211 |
| AS — what do `hcp/patients/care-partner/search` and `hcp/patients/otc-linking/allowed` answer once `X-System-ID: ProWeb` is present? | 2026-11-11 | **Positive on both literals, and the `412` is in front of two LIVE routes — not an edge artefact in front of an absent one, so the correction AQ's successor contemplated is NOT owed.** With the header present, `GET hcp/patients/care-partner/search` answers **`400`, 237 B, `application/json`** carrying a Spring Bean-Validation envelope naming **`searchCarePartners.arg0`/`arg2` as `must not be null`** — and `searchCarePartners` is a **method name in no committed file as it stood before this pass** (`git grep -c` against `origin/main` = 0; at this head it is 3, all of them this pass's own output), so the payload is generated by the controller's own argument binder, past routing, past method resolution and past the gate (OBSERVED for the bytes; **INFERRED** for the handler reading). `GET hcp/patients/otc-linking/allowed` answers **`401`, 48 B** at digest **`247825a426460798…`** — the **`{"error":{"type":"InvalidToken","group":"AUTH"}}`** envelope areas AB and O record on **nine** cells of a different subtree (`/hcp/configuration/{access/config,appContext,whitelisted}` × 3 hosts), one source re-read, no strength word (`AGENTS.md` §2.1). **Both flip back to `412`, 0 B, no `Content-Type`** when the header is removed, in the same run and 2.5 s apart on the same host — so the flip is attributable to the header and the `412` column is stable across two passes (OBSERVED). **The `412` is therefore NOT area AG's `Allow`-constant failure wearing a different status code:** satisfying the gate produced route-specific answers on both literals, and **neither answered `404`** — the four possible outcomes were `200`/`401`/`405`/`404` and the observed pair was **`400`/`401`**. A `400` that names a handler method and two of its parameter positions is a stronger liveness proof than a `200` would have been. **New and not previously measured anywhere in this repository:** both literals answer a **header-less `OPTIONS` `200`, 18 B, `Allow: HEAD, GET, OPTIONS`**, one digest `0f06a4c8d34690d4…` — a **different `Allow` value** from the `POST, OPTIONS` all 17 of area AQ's `405` routes carry, so `Allow` here **varies per route** rather than being area AG's constant; and the **certainly-absent child answers `OPTIONS` `404`, 0 B, no `Allow`**, so that `200` is **per-route, not a subtree constant** — the control area AP had to buy on `clcloud-trials` for the `403` line, here landing the same way (OBSERVED). So the gate does **not** precede method resolution on these two: a header-less request for a registered method is `200` while the header-less `GET` is `412` (OBSERVED; **INFERRED** that the `412` is keyed on `GET` reaching the gated handler — two methods, not a rule). **The `OPTIONS` answer did not move the `GET` verdict:** `Allow` says `GET` is registered and the `GET` still answers `400`/`401`, which is what a `GET`-capable route behind a header gate and a token gate looks like. **10 of a 12 cap**, 2 unspent, **no recorded revision** (9 cells fixed before request 1; the 10th, the `OPTIONS` absence control, came out of the two cells the itemisation already reserved and was released only after the first 9 showed why it was load-bearing), `GET` + empty-body `OPTIONS` only, **one host** (`carelinkhp.minimed.eu`, the whole declared set — three sibling lanes held the rest), no POST/token/cookie/auth/wordlist and **no patient id — not even a fabricated one**; the only header ever sent is **`X-System-ID: ProWeb`**, a PUBLISHED non-secret value, printed in full and not redacted. **2 of 2 controls first** — `pow.crm.settings` +ProWeb → **200, 96 B, `a977733a53ee0d5f…`** reproducing AB/AQ on this host, and `/hcp/patients/zz-as-absent-5531` → **404, 0 B, no `Content-Type`** — then a **depth-2** fabricated child also `404`/0 B, so the absence shape holds at the question literals' depth. Fabricated names `zz-as-absent-5531`/`zz-as-depth2-5531`, **0 `git grep` hits** at this head. Spacing: **two clocks, both live** — `t_sent` floor **2.455 s** over **9** gaps (= 10 rows − 1, checked against the row count and not carried), **1** gap under 2.5 s, **0** under 2.0 s, **0** impossible negative durations (**this harness is not in the corrupt-`t0` class**); kernel body mtimes **10 of 10 stat-able and 10 DISTINCT** (AJ's dead-oracle artefact not repeated), floor **2.589 s**, **0** under 2.5 s, **9 of 10** inside their own `[t_sent, t_done]` window with the tenth published at −85 ms rather than dropped. The 37.96 s max is the deliberate between-batch pause before the reserve cell. **The two clocks disagree on a CLEAN series** — `seq 7→8` reads 2.455 s on `t_sent` and 2.589 s on the kernel clock — so **no delay rule is claimed breached and no clean `t_sent` floor is claimed**; the short reading is 45 ms of `date`-call overhead around a `sleep 2.5` (**INFERRED**). **Not established:** anything about the other three clinic hosts or the `clcloud.*` hosts (successor **BA**), the routes' `POST` behaviour (none sent), or the `400`'s validator and the `401`'s authorizer by mechanism (**INFERRED** both). **Not a disclosure** — every cell is an unauthenticated `GET` or empty-body `OPTIONS`, and every byte quoted is an error envelope served to any anonymous caller who sends the one published header | [findings-log/2026-11-11-area-as-header-gate/FINDINGS.md] | #210 |
| AY — do areas C and N's three "POST-only" verdicts survive a **same-subtree** absent-path `OPTIONS` control? | 2026-11-11 | **Positive on all nine cells: `OPTIONS` resolves PER ROUTE in `csr/v2`, bare `v2` and `carepartner/v6`, on `.com`, `.eu` and `-trials` — so all three verdicts STAND and no correction is owed.** Every fabricated sibling answered **`403` at the no-route digest** `f249b63cb2fcb66b47e86f906c98f8fd912e82dd035b4e53d7e72fc1960cfd16`, 42 B, **no `ACAO`/`ACAM`/`Allow`**, while the real `display/message` leaf in the same subtree, host and run answered **`200`, 0 B, `ACAO: *`, `x-cache: Miss from cloudfront`** — 9 pairs, 9 consistent answers. Both controls were **gates** on every host (6 of 6 `GATE OK`: `GET carepartner/v13/display/message` 401 / 36 B / `d5512472…`, `GET carepartner/v2/zz-aq2-absent-7241` 403 / 42 B / `f249b63c…`) and no question cell was issued on a host whose gate had not passed. **24 of a 24 cap**, 0 failures, 0 retries, `GET` + empty-body `OPTIONS` only, `sleep 2.5` inside a per-host `flock`. This is the control `docs/09` §2's `GET 403 + OPTIONS 200 → live, POST-only` rule has always presupposed: established by area AP on `-trials` under one base, now measured on `.com` and `.eu` under three. **`ACAM` ordering reproduced the recorded values exactly** (`OPTIONS,POST` / `POST,OPTIONS` / `OPTIONS`) — corroboration only, being the same source family. **"POST-only" stays INFERRED** (no `POST` sent; `ACAM` is not a method register). **Not established:** any base or host outside the three tested, a preflight keyed on a hard-coded path list, any depth but the leaf's, or whether the preflight is edge-generated or route-derived (successor **AZ**). ⚠ **Letter collision disclosed:** `AQ` was minted twice on `main` — by this area (PR #201) and by the `hcp/patients/` area (PR #203) — so this row is **`AY`**, the later mint renamed; the `hcp/patients/` row keeps `AQ`, which is what area AR's cross-reference means | [findings-log/2026-11-11-area-aq-options-per-route/FINDINGS.md] | #209 |
| AN — does the 5518 B fallback stop at `/hcp/` because of a mount, or because `/hcp/` holds a handler of its own? | 2026-11-11 | **The mechanisms are NOT SEPARABLE by an unauthenticated GET — and the mount reading is falsified, which is the finding.** `/hcp` **without** the trailing slash answers the **`200` fallback entry document** on all four clinic hosts (digests `0f2c5f62…` ×3, `f637c8d0…` on support) while `/hcp/` **with** it answers a real **`404`** — so the boundary is the **literal path string `/hcp/`**, trailing slash included, and area AK's rule is correct as measured but **incomplete as a rule**: the bare prefix is a *fallback path*, not an absence. A mapped directory at `/hcp` would have produced Apache's `DirectorySlash` `301`; **no `301` appears on any host**, and `/hcp/<absent>/` also answers `404` rather than a slash redirect — **so it is not a mount, a directory or a filesystem subtree** (OBSERVED; **INFERRED** that the selector is a string comparison, not a path resolution). The exclusion is **anchored** at `^/hcp/` (`/app/hcp/<absent>` → fallback) and runs on the **normalised** path (`//hcp/<absent>` → the same `404`, OBSERVED). The `404` and the `/hcp/configuration/` `405` are **one layer's answers**, sharing every header but `Allow`, and **`0 of 31`** recorded `404`s on these four hosts across every committed ledger at `c27662f` carry a `Content-Type` or a body — a census with a positive control (**339 of 353** typed `200`s read) and a per-file capability check (**5 of 5** contributing ledgers capable, **0** unable to testify), so the zero is not a reader artefact. **On the title question: five cells were pre-registered with their expected discriminating outcomes and none differed in the separating direction**, because `Location` selection and rewrite phase ordering differ only in the order of two invisible pipeline events on requests where **both** produce identical bytes; the log names the four observations that would decide it and why each is out of reach. A third reading the binary excludes — a configured `ErrorDocument`/absence handler rather than any rewrite — is recorded as the one the evidence leans to (**INFERRED**) and carried as **AQ**; the trailing-slash generalisation is **AR**. **19 harnessed cells of a 20 cap**, GET only, **4 of 4 controls first** (AB's `pow.crm.settings` 97/96/97 B; area G's `0f2c5f62…` in full), 0 failures, 0 retries; fabricated name `zz-an-absent-1913`, **0 `git grep` hits** at `c27662f`. ⚠ **A defect of this pass is recorded, not smoothed over:** one reachability GET was sent **before** the cap was itemised, so **20 requests were made and 19 were harnessed** — the cap was not exceeded and the itemise-first rule was breached by one, disclosed in the log §1a rather than back-filled into the ledger. Spacing: `t_sent` floor **1.726 s**, **1** gap under 2.5 s and **1** impossible negative duration (`seq 6`, −0.807 s) — **the same row that manufactures the short gap** — against a kernel-mtime floor of **2.588 s, 0 of 14 under 2.5 s**, so no delay rule was breached, no cause asserted. **Not claimed:** that a handler rather than a rewrite produces the `404` (INFERRED); or anything about hosts outside the four. **Not a disclosure** — `/hcp` answering its own entry document is a documentation fact, not a security finding | [findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md] | #196 |
| AM — do `SKU-78963/78964/78965/78968-01` carry a product name anywhere the vendor serves publicly? | 2026-11-11 | **Positive, and the name is `Instinct Sensor` — the claim that no source held it was true of the corpora, false of the live surface.** A key-addressable route this repository had only ever **inventoried as a call site, never sent** answers 200 with a full name table: `getDeviceModelMapping(V){return this.http.get(`patient/configuration/system/model-mapping/${V}`)}`, at byte **3374392** of the patient bundle, called at 2165828 with the country store's code. `…/model-mapping/US` → **200, 39 157 B `f0efac1d…`** on `.com` **and** `.eu`; `…/GB`, `…/DE` → **200, 40 105 B `7f73c467…`**. All four tail codes — **and** their bare `7896x-01` forms, twice each per document — carry `"name": "Instinct Sensor"`, `"family": "INSTINCT"` in both markets. **What that does not restore:** `Instinct™ Go` is **not** a `name` anywhere — `0` occurrences in the US body, and in the EU body only inside `features.patientListPremium`/`patientDashboard`; `name` is constant across **all 13** family-map codes, so the portal table's Sensor/Go split is **not reproduced** and which physical SKU is `Instinct™ Go` stays unrecovered. `MMT-5420` keeps `Instinct™ Sensor` in both. `78961/78962/78966/78967` are absent here too — a **third** vendor source skipping them, which corroborates area AI rather than re-deriving it. **Side-observation, uninterpreted:** `MMT-8600`/`8601` → `MiniMed™ Go` carry a two-entry `withSensor` array naming both `SIMPLERA` (50–400) and `INSTINCT` (40–400). **16 of a 16 cap**, GET only, no POST/OPTIONS/token/cookie/auth/wordlist; **6 of 6 controls first per host** (absent → 404 / 0 B / `text/vnd.a`; live → 200 / 281 B / `7f0a5bb4…`), and `probe.sh` **aborts on a control mismatch** rather than proceeding. Assets: patient bundle **3 417 255 B `0fb4fbd4…`** on all 3 hosts (reproduces area V in full) with **`7896\d` = 0 hits**; the clinic asset **404s on every patient host** (196 B `80c3fe2a…`), so the portal table stayed out of reach as the lane required. ⚠ Spacing: kernel body-mtime floor **2.609 s**, 13 gaps (4 + 6 + 3), **0 under 2.5 s**; the `t_sent` series reads **1.751 s** and **two negative durations** (seq 3, 8) — the known corrupt-`t0` class, **no cause asserted**. **Not swept, and named as successors:** the 211 lazy chunks (211 GETs vs a 16 cap — budget, not method) and the two portal builds (another lane's hosts). **The HCP report-config copy needed no request:** three bodies are already committed and hold 214 entries with **no name field at all**, so it is a negative for naming | [findings-log/2026-11-11-area-am-instinct-name-hunt/FINDINGS.md] | #195 |
| CA — what does a missing `AUTO_BASAL_DELIVERY` marker mean: zero delivery, unlogged delivery, omitted data, or something else? | 2026-12-06 | **Closed UNDETERMINED FROM REPOSITORY EVIDENCE — the negative is the close.** Present-vs-absent kept apart: a **present** unhandled type reaches `default → 0` in the patient client, while an **absent** marker is never iterated by `for (const ue in i.unfilteredEventMarkers)`; the `0` is a contributed value, not a fallback for absence (SOURCE-OBSERVED via S4's hash-pinned chunk log; the absence half INFERRED from that iterator and the absence of a committed zero-filling loop). Bucket re-derived from code as `anchor − (287 − index) × 300000 ms` — 5 minutes × 288 slots, not a reported median — but v13 drops marker `index`, so the bucket is **not** established for v13 (INFERRED). Census of the tree at HEAD: `AUTO_BASAL_DELIVERY` **8 lines / 5 files**, **0** describing a live response; **2** logs with `LOW_GLUCOSE_SUSPENDED` marker facts only; **0** committed marker-gap/back-fill aggregates; back-fill and `isBackfill` are scoped to `sgs`/Nightscout. The owner's out-of-repo seed hypothesis is not evidence and no exact values from it were copied. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no network or token; six committed digests asserted before reading, and the uncommitted client chunk bodies disclosed as such. Successor **CB** needs a repeated authenticated capture with gap/back-fill accounting or a committed redacted aggregate; a negative counts only with both fetches committed. | [findings-log/2026-12-06-area-ca-marker-gap-semantics/FINDINGS.md] | #286 |
| CB — does a repeated authenticated capture show markers back-filled into an earlier gap? | 2026-12-06 | **⚠ WITHDRAWN 2026-12-06 by CC — the two added slots were beyond the capture-1 window, not back-fill. Original verdict retained below as superseded: POSITIVE — gaps are not final at capture time.** Two same-account, same-version `display/message` captures 9.5 min apart, supplied by the owner through his own bridge under explicit authorisation; **0 requests in this repo**, no token exchange, and only a reduced aggregate committed (marker type counts + minute buckets; no values, identifiers or tokens). Counting rule: presence of an `AUTO_BASAL_DELIVERY` minute bucket per capture. Capture 1 had **148** buckets; capture 2 **150**; **2 added** (`09:04`, `09:09`), **0 removed**. Both added slots lie inside the window capture 1 already covered, so a later fetch appends markers into an earlier gap (OBSERVED). This narrows CA without overturning it: a gap at time *t* is not proof of zero delivery, but a permanently absent slot is still unexplained — no amount was committed and `bolusAmount` is not established as delivered basal. Five-minute bucket width remains unestablished for v13 (CA). INFERRED: added buckets represent events not yet propagated; first-created-later is not excluded by two captures. Successor **CC** asks whether growth converges and whether any bucket ever disappears. | [findings-log/2026-12-06-area-cb-marker-backfill/FINDINGS.md] | #289 |
| CC — does marker back-fill converge, and can a bucket disappear? | 2026-12-06 | **Closed NEGATIVE — and it withdraws CB.** A third capture 57 min after the first, using three reduced aggregates (minute buckets only; 0 requests in this repo, no token exchange), shows the set **advances** rather than back-fills: capture windows ended 08:59 / 09:09 / 09:54. Both buckets CB called "back-fill" (09:04, 09:09) were **after** capture 1's window end — new leading-edge slots, not late arrivals. Between captures 1→3, 9 buckets were added (all beyond the old window) and 4 removed (all at the trailing ~24 h edge: 2026-12-05 09:29/09:34/09:39/09:54). **Buckets added inside a previously covered window: 0 in every pair** (OBSERVED). CB's positive is withdrawn: it compared against capture instants instead of window boundaries. CA's UNDETERMINED on the meaning of a within-window gap is **not** overturned — those holes persist until they roll out, which is still distinct from zero and from unlogged delivery. No amounts committed in any capture; `bolusAmount` remains unestablished as delivered basal. | [findings-log/2026-12-06-area-cc-marker-window-advance/FINDINGS.md] | #291 |
| CD — does the vendor patient client read `AUTO_BASAL_DELIVERY.data.dataValues.bolusAmount` and present it as delivered basal, and how does it treat a missing slot? | 2026-12-06 | **Closed NEGATIVE FROM REPOSITORY EVIDENCE — the negative is the close.** No committed artefact shows that read or that presentation: `dataValues` occurs in **1 line / 1 file**, the recovered `Marker` schema, whose `dataValues` members exclude `bolusAmount` (it is a **sibling of `data`** — the queried path is not in the schema). The only committed marker reader reads `index`, `type`, `value`, `deliverySuspended` and routes `AUTO_BASAL_DELIVERY` to `default → 0`, a contributed value, not a read amount (SOURCE-OBSERVED through the S4 hash-pinned log); no line pairs `bolusAmount` with a read or display string. v13's `data` + `views` presentation model loses amount detail rather than adding rendering of it (OBSERVED-of-structure). Missing slot: absent markers are never iterated by the only committed iterator, so no value is contributed; `default → 0` is for a present unhandled type, not absence (CA, INFERRED); CC adds that within-window holes persist and are not back-filled. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no network or token; four committed digests asserted before reading; client chunk bodies uncommitted and disclosed as such, so the negative is corpus-scoped, not a claim about an unread build. Successor **CE** asks for a read/render census over committed bodies; a negative counts. | [findings-log/2026-12-06-area-cd-bolus-rendering/FINDINGS.md] | #293 |
| CG — what truthful representation of SmartGuard basal serves existing users and new users, and when may Nightscout be written? | 2026-12-06 | **Closed NOT VIABLE YET — a truthful design, and NO Nightscout write path.** All representation rules are INFERRED; the facts are SOURCE-OBSERVED/OBSERVED as cited. Existing data: one discrete event per **present** marker, timestamp basis explicit (`reported` / `index-derived` / `unknown`, since v13 drops `index` and marker `id`); a within-window absence shown as **`not reported`**, never `0`, never filled; **no interpolation** and no backwards extension; source marker with `type`, route/version, capture provenance and `id` or `not reported` (no surrogate); correction path re-derives from the retained source if semantics change. New users: the same fields captured from an empty series, never pre-seeded from `bolusAmount` or a derived grid. `isBackfill` stays on `sgs[]` until shown to attach to markers. CB's back-fill positive is WITHDRAWN and CC OBSERVED 0 markers added inside a previously covered window across three captures — gaps are durable absences but CA remains UNDETERMINED on their meaning. **No write before G1–G5:** CD settles `bolusAmount` rendering, **CI settles delivered-basal semantics (CE closed on wire presence only, not on delivered units — CG's G2 now points at CI)**, CA absence semantics resolve (or `not reported` is permanent), every event carries a source id or explicit `not reported` plus timestamp basis, and a correction path exists. Until then: no Nightscout write, no bridge change, no new event type, no interpolated or zero-filled series. **0 requests of a 0 cap**, no amount/identifier/token committed. [source: findings-log/2026-12-06-area-cg-basal-representation/FINDINGS.md] | #294 |
 c62fbae (research: close CG — truthful basal representation, no Nightscout write before CD/CE (#294))
| CE — does any committed client body name `bolusAmount` in a read or render context — or is it schema-only? | 2026-12-06 | **Closed WIRE-POSITIVE, with the original client-body negative kept intact.** CE's original question was about *committed client bodies*: that answer stays **NEGATIVE** — area CD found `dataValues` in 1 line / 1 file (the recovered schema, where `bolusAmount` is a sibling of `data`, not a member) and one committed reader that takes `index`/`type`/`value`/`deliverySuspended` and routes `AUTO_BASAL_DELIVERY` to `default → 0`; the two local bodies counted for claim #298 carried `bolusAmount`, `dataValues` and `maxAutoBasalRate` **0 / 0** with working positive and fabricated negative controls. **No client body names the field.** What is NEW is a **different evidence class**: the authenticated `display/message` wire carries `data.dataValues.bolusAmount` and `maxAutoBasalRate` in every v13 `AUTO_BASAL_DELIVERY` marker as **numeric strings**, on an exact 0.025 U grid, stable across three fetches (~160 markers, ceiling 2.3859 U/h, median rate 1.8 U/h), glucose-coupled at +0.317 (OBSERVED, one account, one ~24 h window; hypo band n=2 directional). CE closes on **wire presence plus the retained client-body negative** — not on its original committed-body census (whose premise AGENTS.md §7 forbids), and not on delivered-basal units, which stay INFERRED and move to successor CI. The 143-path census found **no** independent delivered total in the payload, and report generation is a new POST outside the pinned exception (not attempted). No Nightscout write; gaps stay `not reported`, never `0`, never interpolated. **0 of a 0 cap** in this repo — no `GET`/`OPTIONS`/`POST`, no token, no live re-probe, no raw series; only aggregates and field names committed. Successors **CI** (same-window independent total) and **CJ** (second-day reproducibility). | [findings-log/2026-12-06-area-ci-wire-positive/FINDINGS.md] | #303 |
| AQ — is the `hcp/patients/` subtree route-live, and which of its 12 code-named routes exist? | 2026-11-11 | **Positive: the subtree is live and method-filtered, and it does NOT behave like `/hcp/configuration/` — the 405 there is per-route, not a subtree constant.** An absent child under `hcp/patients/` answered a real **`404`, 0 bytes, no `Content-Type`, on 4 of 4 hosts** — the shape of `/hcp/<absent>`, not the `405 + Allow` area AG measured one subtree over — so a `405` inside this subtree **does** discriminate a registered route from an absent path. **This is the second data point `AL`'s successor `AR` asked for, and it lands on the negative side:** the constant does **not** reach `hcp/patients/`, so it is scoped to `/hcp/configuration/`. Two lines of evidence, not one: the absence control 404s at depth 1, **and 15 single-segment candidates 405 while 3 404 at the same depth under the same parent**, which no child-answering handler can produce. **The 12-name list was 11 names short and wrong about 3:** the builds name **22** probeable literals in this subtree (21 eager + 1 chunk-only) against the claim's 12, and **the derived set won** (claim #199's instruction) — `sendInviteToPersonal`, `getInviteToPersonalTemplate` and the bare `hcp/patients` are **not routed**, while 8 of the claim's twelve are routed POST-only and `otc-linking/allowed` is routed behind the header gate. **23 candidates: 17 × `405` `Allow: POST, OPTIONS` (one value, 0 B, no `Content-Type`), 2 × `412`, 4 × `404`.** The two `412`s (`care-partner/search`, `otc-linking/allowed`) make the `X-System-ID` gate **per-route on this subtree** — 17 routes answered `405` header-less — and `412` discriminates presence here because a `404` was measured under the same request shape on the same host in the same run. **36 of a 36 cap**, one recorded revision **24 → 36** (the derivation returned 22 literals, not 12, so the derived set set the price), `GET` only, no POST/token/cookie/**patient id — not even a fabricated one**, 8 of 8 controls first per host (`pow.crm.settings` 200 at 96/97/96/97 B reproducing areas A/AB; `/hcp/<absent>` 404, 0 B), all 15 `((patientId))` literals recorded as **needs-id and never probed**. Spacing: **clock A (`t_sent`) floor 1.841 s, 31 gaps, 2 under 2.5 s, 1 under 2.0 s, 3 impossible negative durations** — and the single sub-2.0 s gap is on one of those three corrupt rows; **clock B (kernel body mtimes, not re-derivable from a clone) floor 2.594 s, 0 of 31 under 2.5 s**, so **no delay rule breached, no cause asserted** (the known corrupt-`t0` class, `docs/09` §4). ⚠ **A static verb extraction was attempted and FAILED** — the bundle's module aliases are 1–2 letter names colliding across scopes (`ht` 323 occurrences), so the alias-keyed search returned Angular internals; **the failed extraction is committed as `callsite-methods.json` so the failure is on the record**, and the method column comes from the live `Allow`, not from code reading. **Not established:** anything behind a `412` (successors **AS**, **AT**), the `{patientId}` subtree (needs a real id), the method each route *accepts* (no POST sent), or portability — every candidate went to **one** host | [findings-log/2026-11-11-area-aq-hcp-patients-subtree/FINDINGS.md] | #199 |
| AL — is the `/hcp/configuration/` 405 a handler-level constant on **every** host that mounts it? | 2026-11-11 | **Positive, on all four hosts, and it cost ZERO requests — the answer was already committed.** `carelink.medtronic.com`, `carelink.medtronic.eu`, `carelink-support.medtronic.com` and **`carelinkhp.minimed.eu`** each answer `/hcp/configuration/<absent>` with **405, 0 B, `Allow: POST, OPTIONS`** and `Server: Apache/2.4.62` — identical on all four — while `/hcp/<absent>` answers a genuine **404, 0 B, no `Content-Type`** on all four [source: findings-log/2026-11-10-area-ak-portal-spa-fallback/results.jsonl seq 3/4, 8/9, 13/14, 18/19]. So the constant is a property of the **handler**, not of any one deployment's configuration (OBSERVED for the invariance; INFERRED for the handler reading). **Area AK had already measured the one cell AL was minted to buy** — `carelinkhp`'s `/hcp/configuration/` absent path, seq 19 — for a different question, so AL closes without a request and `carelinkhp` is never re-probed (§10 respected). **What it settles:** `405 + Allow` under `/hcp/configuration/` carries no information about a route's existence — it is emitted for a path that cannot exist, so any pass reading it as "route present, wrong method" is reading a subtree constant. Area AB's six-route verdicts are unaffected: the header is not false, it is merely not discriminating. **What it does not settle:** whether the constant extends to sibling subtrees (successor **AR**, with `hcp/patients/` tested as **AQ** this run), or any mechanism (area **AN**). **0 of a 0 cap**, no request, no spacing question, no failures — the second area in two runs to close at zero requests by reading a committed ledger instead of re-deriving it | [findings-log/2026-11-11-area-al-405-all-hosts/FINDINGS.md] | #194 |
| AI — what do `SKU-78961-01` … `SKU-78968-01` map to, and are they in the patient document at all? | 2026-11-10 | **Positive on presence, negative on naming, and the range notation in `docs/05` was the defect.** The patient family map's `INSTINCT` row holds **13** `SKU-NNNNN-01` codes, not the 9 the portal builds carry — so of the **76** integers in `78893…78968`, **13** are codes and **63** are skipped, and the row is an **enumeration, not a span**. The **tail splits 4/4**: `78963`, `78964`, `78965`, `78968` are **present** in **both** patient documents; `78961`, `78962`, `78966`, `78967` are **absent** from both. **What they map to is the family `INSTINCT` and no product name** — neither patient document names *any* `SKU-` string, and the portal device table that draws the `Instinct™ Sensor` / `Instinct™ Go` split **stops at `78960`**, so no source held here extends it and none is invented. **This reverses area G's direction:** G read the 9 portal SKUs against a wider recorded range and implied the patient side was smaller; it is **larger**, and the four in the difference are exactly the tail codes — the portal table is the incomplete side again, the same shape as `MMT-8600`/`MMT-8601`. **Method stated because the method is the choice:** two key-addressable documents fetched **whole** per host (`personal.device.family.to.model.mapping`, `personal.common.core.report.generation`) and scanned locally at **zero** further requests — a per-SKU GET would need an `…<key>.<SKU>` sub-key grammar recorded **nowhere** in this repo, i.e. wordlist fuzzing, and 8 probes on one host could not produce a two-table set difference across three deployments. **12 of a 16 cap**, 4 unspent, GET only, no POST/token/cookie/auth/wordlist; 6 of 6 controls passed **first on every host** (absent `zzz.not.a.real.key.zzz` → **404, 0 B, `text/vnd.a`**; live `logbook.supported.entry.types` → **200, 281 B, `7f0a5bb4…`**, reproducing area E seq 2/78 in full); **no deployment split** — one digest per document across all three hosts, the family map reproducing area E seq 40/116 in full (`ae70bde0…`, 3470 B) and its row **byte-identical** to the 2026-10-13 committed row. Measured **same-host spacing floor 2.591 s** by the kernel body-mtime oracle (9 gaps, **0 under 2.5 s**); ⚠ the `t_sent`/`t_done` series reads 1.899 s with one negative duration (seq 6 `t_queued` before seq 5 `t_done`) — the known corrupt-`t0` class `docs/09` §4 records, **no cause asserted**. ⚠ **A body-size drift found and not explained:** the report document reads **9470 B `ef92e9f3…`**, not area E's **10937 B `2f918b71…`**, on all three hosts — while its 236-entry list is **set- and order-identical** to the 2026-11-03 committed capture and its five top-level keys are unchanged, so a serialisation change and a content change are **not separable** from the bytes kept. Side-finding at zero requests: **`MMT-5420`** (the portal's `"Instinct™ Sensor"`) is in **no** family row but **is** in the report list at index 102, so the naming table is not derived from the family map in either direction. **Not claimed:** a name for the four present tail codes (a guess), or that absence from these two documents is absence from every Medtronic surface | [findings-log/2026-11-10-area-ai-instinct-sku-tail/FINDINGS.md] | #181 |
| AG — does `Allow` agree with `access-control-allow-methods` on the same route, and does area N's warning generalise? | 2026-11-10 | **Negative on the title question — no response ever carries both — and a control refuted its own premise, which is the finding.** **0 of 28 live cells and 0 of 2,730 committed ledger rows** carry `Allow` and `ACAM` together. The two headers come from **different server stacks**: portal hosts run `Apache/2.4.62` and emit `Allow` (27 rows) with `ACAM` **0 of 1,700**; cumulus hosts run API Gateway and emit `ACAM` (56 rows) with `Allow` **0 of 248**. They are disjoint by design on both families measured. **The certainly-absent control was not absent:** `/hcp/configuration/zz-ag-absent-8713` (0 `git grep` hits repo-wide) returned **405 + `Allow: POST, OPTIONS`, byte-identical to the real POST-only route `/hcp/configuration/application`** — so `Allow` on this family does **not** discriminate "route exists, wrong method" from "route does not exist", and **area AG's own INFERRED assumption (that `Allow` comes from a route's registered methods) is refuted, not merely unestablished.** A recorded cap revision (24 → 28) bought the boundary: `/zz-ag-absent-8713` → **200, 5518 B** (the SPA fallback, on hosts where `AGENTS.md` §7 does not document it — successor **AK**), `/hcp/zz-ag-absent-8713` → **404**, `/hcp/configuration/zz-ag-absent-8713` → **405 + Allow**. So the 405 is scoped to the `/hcp/configuration/` **subtree** and `Allow` there is a **subtree constant**. **Area N's warning generalises in both directions:** neither header is a method register where it appears. Controls: portal known-live → 412 on 3 of 3 (the recorded `X-System-ID` gate); cumulus known-live → 401, 36 B, digest `d551247201fc8fc2` on 3 of 3; cumulus absent → 403, 42 B, digest `f249b63cb2fcb66b…`, reproducing the repo's published no-route digest in full on 3 of 3. **28 of a 28 cap**, GET + empty-body OPTIONS only, 6 hosts, no POST/token/auth/wordlist; `t_sent` spacing **22 gaps, min 1.894 s, median 2.941 s, 2 under 2.5 s, 1 under the 2.0 s floor, 0 negative gaps** (⚠ **3 negative response durations** — seq 4 −0.749 s, 7 −0.664 s, 11 −0.189 s; the earlier "0 negative" conflated gaps with durations, corrected 2026-11-10) — the sub-floor reading disclosed, **no cause asserted** (the known corrupt-`t0` class, `docs/09` §4), with no kernel-mtime oracle available because the bodies sat in a gitignored scratch dir. **Not established:** that no server anywhere emits both (two families measured); that the 405 constant holds on `carelink-support.medtronic.com` (cells not run, cap) or `carelinkhp` (never tested — successor **AL**); or any mechanism for the 405, only its boundary. Not a disclosure: every cell is an unauthenticated GET or empty-body OPTIONS on a public host | [findings-log/2026-11-10-area-ag-allow-vs-acam/FINDINGS.md] | #179 |

| AJ — does the Instinct-era cumulus v2 base carry a `display/message` route at all? | 2026-11-10 | **Not one number: the leaf is routed on exactly one of the three hosts, and not on either patient host.** `connect/carepartner/v2/display/message` is **dead on both methods on `.com` and on `.eu`** (`GET` 403 + `OPTIONS` 403, all four cells at the no-route digest `f249b63cb2fc…`, byte-identical to the fabricated sibling `v2/zz-aj-absent-8713`), and on **`clcloud-trials.minimed.com` `GET` 403 but `OPTIONS` 200** (0 B, `ACAO: *`, `ACAM: OPTIONS`) — the `docs/09` §2 signature of a route registered with a non-`GET` method. So *"the v2 track has no message route"* is **false** as a global claim and *"the v2 data plane is at `/connect/carepartner/v2/display/message`"* is **false where the vendor publishes that base**: the 3.9-class legacy document advertises `baseUrlCumulus = https://clcloud.minimed.com/connect/carepartner/v2`, and that base answers no-route on that host. **The nearby cell is what makes it interpretable:** on the same host, `v2/discover/android/3.6` is **`GET` 200** (10 053 B, digest **re-derives the recorded `1aab9bb1e721…`**) but **`OPTIONS` 403**, so the `-trials` `OPTIONS` `200` is not a blanket property of that subtree — the two asymmetries point in opposite directions. **"POST-only" is INFERRED, not read from a header** (`ACAM` is not a method register, area N; here it advertises `OPTIONS` on a leaf whose `GET` is unrouted). 6 of 6 controls first, and the absent control was a **gate**: status + size + full digest checked before any question cell, aborting the sweep on mismatch — it reproduced 3 of 3. **18 of a 18 cap**, GET + empty-body `OPTIONS` only, no token; ⚠ **spacing is a single clock on this pass, and it is not clean:** the kernel-mtime cross-check other passes use is **dead here** — all 18 committed body files carry the same mtime (a 43 ms spread), so it cannot measure a 2.5 s rule. The `t_sent` series reads **2.022 s floor over 15 gaps, 1 gap under 2.5 s, and 1 negative duration** (`seq 14`, −0.531 s) — the known corrupt-`t0` class, no cause asserted. **No clean spacing floor is claimed.** (Corrected 2026-11-10 after verification; the previously published 2.611 s mtime figure was an artefact of the dead oracle). **Two things deliberately not claimed:** no same-subtree absent-path `OPTIONS` control was bought, so the `-trials` positive's discriminating power is **unproven**; and no pin was added, because a `GET`-403 pin on `.com`/`.eu` cannot fire on the `-trials` `OPTIONS` drift that is the finding. ⚠ **Corrected 2026-11-11 by area AP (#197), and the correction runs *towards* the original verdict, which is why it is stated plainly:** this row named **AM** as the successor that would buy the control, but `AM` had already been minted for a different question, and the control was minted as **AP**. AP then ran it: a fabricated sibling at the same depth answered **`403` at the full no-route digest** at two depths, so the `-trials` positive **is** discriminating and the sentence above is superseded — see the **AP** row. The verdict in this row is otherwise unchanged and **nothing is retracted** | [findings-log/2026-11-10-area-aj-cumulus-v2-message/FINDINGS.md] | #182 |
| AP — is the `-trials` `OPTIONS 200` under `/connect/carepartner/v2` **path-specific**, or is it subtree-wide? | 2026-11-11 | **Path-specific — area AJ's positive STANDS, so nothing is retracted, and the label on the sentence that was INFERRED is now OBSERVED for this subtree on this host.** The control AJ never bought was bought: an empty-body `OPTIONS` to the **fabricated** name `connect/carepartner/v2/zz-ap-absent-4821` answered **`403` `MissingAuthenticationTokenException`, 42 B, the full no-route digest `f249b63cb2fcb66b…`** — and so did the same name one segment deeper (`…/zz`), and so did the counter-cell `v2/discover/android/3.6` — while `v2/display/message` in the same run answered **`200`, 0 B, `ACAO: *`, `ACAM: OPTIONS`** and its `GET` answered the same `403` no-route digest. **Three absent-or-`OPTIONS`-unrouted paths in the subtree say `403`, the questioned leaf says `200`, so the `200` is a per-path answer**, the `/connect/carepartner/v2/` subtree does **not** blanket-`200`, and AJ's `GET 403 + OPTIONS 200 → route registered with a non-GET method` verdict survives its own missing control. **What the brief expected did not happen:** this lane was chartered to retract AJ if the fabricated path answered `200`, and it answered `403`. **`docs/09` §2 therefore needs no scope correction** — what it gains is its first positive instance of per-route `OPTIONS` resolution, measured rather than assumed, and AJ's §6.1 limit is discharged. **"POST-only" stays INFERRED** (`ACAM` is not a method register, area N: here it advertises `OPTIONS` on a leaf whose `GET` is unrouted) and the result is **this host only** — `.com`/`.eu` were not touched by this lane, because four parallel lanes held them. **7 of a 8 cap**, 1 unspent, 0 failures, 0 retries, `GET` + empty-body `OPTIONS` only, `sleep 2.5` inside the per-host flock; both controls were **gates** (status + size + full digest, aborting the sweep on mismatch) and both printed `GATE OK` before the first question cell. **Two clocks, and this time the second is provably a second clock:** `t_sent` reads a **2.814 s** floor over 6 gaps with **0 under 2.5 s** and **0 negative durations**; kernel body mtimes are **7 distinct** values spread over **30.715 s**, floor **2.812 s**, 0 under 2.5 s, and each mtime falls strictly *inside its own request window* (`t_sent ≤ mtime ≤ t_done`, 7 of 7) — so AJ's dead-oracle artefact is not repeated here. ⚠ **Disclosed:** the first invocation aborted on a `gate()` argument-count bug (`$6` unbound, `set -u`) **after** buying both controls; the resume gated the existing rows instead of re-spending them, so the wire count is 7 and the aborted gate, which died before comparing, is the only one that never returned a verdict | [findings-log/2026-11-11-area-ap-trials-options-specificity/FINDINGS.md] | #197 |
| AK — which prefixes on which clinic hosts serve the 5518 B `text/html` fallback, and is it byte-identical to the documented `carelinkhp` one? | 2026-11-10 | **Positive on all three counts, and the documented trap was wrong three ways.** The 5518 B `text/html` fallback is served at the **apex** and under **`/app/`** on **all four** clinic hosts — `carelink.medtronic.com`, `carelink.medtronic.eu`, `carelink-support.medtronic.com` and `carelinkhp.minimed.eu` — and **stops at `/hcp/`**: an absent path under `/hcp/` answers a real **`404`** (0 B, **no `Content-Type` header at all**) and under `/hcp/configuration/` answers **`405 + Allow: POST, OPTIONS`**, on **8 of 8** such cells, `carelinkhp` included. So `AGENTS.md` §7 was wrong about the **hosts** (four, not one), wrong about the **scope** ("every path that does not exist" is false on the very host it names), and too weak about the **discriminator**: **5518 B is not a fingerprint** — `.com`, `.eu` and `carelinkhp` serve one byte-identical body (`sha256 0f2c5f62…`, `cmp`-verified) while `carelink-support.medtronic.com` serves a **different** 5518 B body (`f637c8d0…`), and the 31 differing bytes in 2 lines are exactly the two builds' content-hashed bundle names, so the fallback **is each deployment's own entry document** (OBSERVED on `carelinkhp`, where `/` and the fabricated path returned the same digest in this run; INFERRED on `.com`/`.eu`, whose real `/` the cap did not buy). **20 of a 20 cap**, GET only, **4 of 4 controls first per host** (AB's `pow.crm.settings` 200 reproduced at 97/96/97 B; area G's `0f2c5f62…` reproduced in full), 0 failures, 0 retries. Fabricated name `zz-ak-absent-4713`, **0 `git grep` hits** at `e71b1a9`. ⚠ **The harness is in the recorded corrupt-`t0` class and both clocks are published:** clock A (`t_sent`) reads floor **1.847 s** with **2** gaps under 2.5 s and **2 impossible negative durations** (`seq 1` −0.557 s, `seq 9` −0.689 s) — and those are exactly the two rows that manufacture the short gaps; clock B (kernel body mtimes, **not** re-derivable from a clone) reads **0 of 16 gaps under 2.5 s, floor 2.595 s**, so **no delay rule was breached** and no cause is asserted. **Negative recorded as a negative:** no prefix outside `{/ , /app/}` was found to serve the fallback; `/hcp/` and `/hcp/configuration/` were each tested on all four hosts and each answered a real absence. **Not a disclosure** — an SPA serving its own entry document is ordinary; this is a measurement limitation the record had understated. **§7's correction is PROPOSED in the log §8 and NOT applied** — `AGENTS.md`, `CONTRIBUTING-research.md` and `docs/09` §4 all carry the same falsehood and all are maintainer surfaces | [findings-log/2026-11-10-area-ak-portal-spa-fallback/FINDINGS.md] | #183 |
| AB — are the six direct `/hcp/configuration/*` verdicts deployment-portable, or only on `carelinkhp`? | 2026-11-10 | **Negative, and that is the answer: the six verdicts are deployment-portable, 18 of 18 cells.** `access/config`, `appContext`, `whitelisted` → **401** with one 48 B `InvalidToken`/`AUTH` body on all three swept hosts (one digest, 9 of 9); `application`, `productContext`, `user` → **405**, 0 B, `Allow: POST, OPTIONS`. 12 of 12 controls first per host; 4 of 4 build digests re-asserted (corpus control **per host**, not per build); both builds name the same 6 direct literals (derived offline, sweep aborts if not). **New:** the 9 empty-body `OPTIONS` cells all answer **200** with `allow: POST, OPTIONS` and a 13 B body carrying the same list, and **`access-control-allow-methods` is absent on 43 of 43** — so on this family the method signal is `Allow`, not `ACAM`. **6 of 6, but one INFERRED assumption left unmeasured, and said so:** the header gate on the **direct** subtree was never tested header-less (every direct cell carried `X-System-ID`), so `412` there is unmeasured, not answered; the second (405 reflects the route) is settled in the expected direction. **43 of a 43 cap**, GET + empty-body OPTIONS only, measured same-host floor **2.595 s** by kernel body-mtime (39 gaps, 0 under 2.5 s; the `t_sent` series reads 2.108 s with 4 sub-2.5 s gaps and 3 impossible negative durations, the known corrupt-`t0` class, no cause asserted) | [findings-log/2026-11-10-area-ab-hcp-direct/FINDINGS.md] | #162 |
| AC — after the window, what does Common Crawl hold for `minimed.eu` from 2022-06 onward, and is `/ipro/hcp/` retired or merely uncrawled? | 2026-11-10 | **The census half was already complete and was NOT re-run; the one open question was a live probe, and its answer splits the host in two.** Enumeration close-condition had been met on 2026-10-17 — **0 of 44 unread**, every cell classified, **165 records / 27 paths / six hosts**, **5 of the 44** carrying a `/ipro/hcp/` member (last dated 2026-06-10, archived `404`), nested shapes recorded as unexplained under F10a — so this pass sent **0 requests to Common Crawl** and **read 0 crawls**. What a ledger could not settle was the catch-all, and **14 of a 20 GET-only cap** (0 failures, 0 retries, floor **2.579 s** between 14 requests, 0 of 13 gaps under the declared 2.5 s) settles it: **no whole-host catch-all** — a fabricated apex path (verified 0 `git grep` hits) answers a real **`404`**, 196 B, digest `80c3fe2ae1062abf`, **byte-identical** to the live `/ipro/hcp/` and `/ipro/hcp/index.html` `404`s and to `/assets/zz-ac-absent-…html` — **but every path under `/app/` returns one identical 1 833-byte SPA shell whether it exists or not**: two invented names at depths 1 and 4 produced digest `8dfb96a70999bdb4`, the same bytes `/app/` itself and all four recorded `/app/assets/…` nesting depths return. **Two handlers, selected by path prefix and visible in `Content-Type`** (`iso-8859-1` Apache 404 vs `UTF-8` shell). So the catch-all is **prefix-scoped, not host-wide**, and **the strong "unanswerable at all" reading does not hold as written** — it holds for `/app/…` URLs and **not** for `/ipro/hcp/`, which is outside `/app/` and stays readable; `/ipro/hcp/` is **not served today** and the archived `404`s still do not date the change. **F10a's nesting pattern is explained in one direction** (the `/app/` shell answers at every depth by construction); which came first stays unestablished. **A measurement limitation, not a disclosure — nothing shows the vendor hiding anything, and this is not a security finding.** ⚠ **The `/robots.txt` control refuted its own premise**: it is **`404` on this host**, byte-identical to the fabricated path, and **no crawl record in this repository has ever shown a `200` at `/robots.txt` on `carelink.minimed.eu`** — the `200` belongs to `carelink-stage3.minimed.eu`. Successor (needs its own claim): which **prefixes** each host in the family serves a shell at — `carelinkhp.minimed.eu` catches **everything** per `AGENTS.md` §7, a different mechanism under the same word | [findings-log/2026-11-10-area-ac-catchall-probe/FINDINGS.md] + [findings-log/2026-10-17-sl2-outwindow-census/FINDINGS.md] | #168 |
| C — extend the oracle set to `pde/v3` and `csr` | 2026-10-11 | **Negative on 10 cells, positive on 2.** PDE `v1/v2/v3` `display/message` and `pde/v3/discover/android/3.6` dead on GET **and** OPTIONS (no route on any tested method); `csr/v1`/`v3` and the bare `connect/carepartner/` prefixes dead on both; `connect/csr/v2/display/message` and `connect/v2/display/message` **live, POST-only** — in no prior note. 30 of a 30 request cap, GET+OPTIONS only | [findings-log/2026-10-11-pde-csr-oracle/FINDINGS.md] | #2 |
| N — do the two new POST-only routes exist on the other two cumulus hosts | 2026-10-12 | **Positive, and no region split.** Both `connect/csr/v2/display/message` and bare `connect/v2/display/message` are live and POST-only on `clcloud.minimed.com` and `clcloud-trials.minimed.com` as well as `.eu` — every cell byte-identical including CORS header ordering, controls first on each host. 16 of a 16 cap, GET+OPTIONS only. The pass also produced a **methodology correction**: `access-control-allow-methods` is not a register of a route's methods (`v13/display/message` advertises `OPTIONS` and is GET-capable on all three hosts) | [findings-log/2026-10-12-csr-cross-host/FINDINGS.md] | #8 |
| U — are the `csr/v1`, `csr/v3` and PDE cells dead on `.com`/`-trials` too, or only on `.eu`? | 2026-10-12 | **Negative, 3 hosts wide.** All six cells dead on **both** methods on both remaining hosts — 24 of 24 cells `403 MissingAuthenticationTokenException`, controls first on each host, 32 of a 32 cap. All 28 no-route bodies byte-identical (42 B, `sha256:f249b63cb2fc`), and that digest matches the `.eu` capture, so the router's no-route response is one artefact shared by three hosts. `docs/00`'s "Not re-probed on `.com`/`-trials`" caveat is **discharged**; nothing flipped to live | [findings-log/2026-10-12-pde-csr-cross-host/FINDINGS.md] | #11 |
| T — does any published document point a client at `csr/v2`? | 2026-10-12 | **Positive, and the premise was wrong.** The public config names `csr/v2` in **two** keys on **all three** deployments (`…csrDisplayMessageUrl` and `csr.cumulus.periodic.data.endpoints.display_message`, same URL), with `useCumulusUrls` already `true`; `baseUrlCsr` does not exist, so the route is addressed from **config, not discovery**. 10 of a 12 cap, GET only. Also found the **`system.gc.gz.transition.flags` switchboard** (absent from every prior key list), the **only** unroutable published base URL (`baseUrlPde`), and two corrections (`personal.data.csv.export.enable` is an object not a boolean; the document is 68 flat dotted keys + 1 nested `captcha`). **The premise had already been refuted on disk** by [findings-log/probe-2026-10-08/recon/ARCHIVE-URLS.md](https://github.com/NovaLux12/carelink-api-research/blob/main/findings-log/probe-2026-10-08/recon/ARCHIVE-URLS.md) §1 line 99 and never reached `docs/` | [findings-log/2026-10-12-published-pointers/FINDINGS.md] | #10 |
| B — the `v12/display/message` routing picture | 2026-10-12 | **Positive on the audit target, and the premise needed no correction.** `v12/display/message` is `401` + `UnauthorizedException` + `x-ca-err: 990` on **all three** hosts, 3 of 3 — but `docs/03` §6 and `docs/06` had asserted "401 on all three hosts" on **one** raw row (`.eu` only, duplicated across two files), so the claim is now *confirmed and evidenced* rather than restated. All 8 controls passed, controls first per host. **`v12` does not differ from `v13` on preflight**: `OPTIONS v{11,12,13}/display/message` all `200` + CORS, and `x-ca-err: 990` is identical across `v11`/`v12`/`v13`. **The gateway does not add CORS uniformly:** `discover/android/3.6` returns `401` with zero `Access-Control-*` at every version, same host and session — but this is **an observation, not a cause**: across all 101 captured heads every CORS-carrying response is a `200`, so "per-route configuration" is **not established** and became successor X. 17 of a 24 cap, ****23 of 24** including hurl validation of the new pins**, GET+OPTIONS only, measured spacing floor **2.033 s** (13 of 14 same-host gaps ≥2.5 s; the one short gap is **arithmetically impossible if both timestamps are faithful** — which assumes a monotonic clock, and `docs/09` declines to assert that cause — and is recorded as a provenance problem, not smoothed over. The 42 B no-route digest `f249b63cb2fc` reproduces the area U artefact ⚠ **CORRECTED 2026-10-14 (area S independence audit): the word *independently* is withdrawn** — area B and area U are both this repository, so the independent count is **1**, however genuinely surprising the digest match [findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §3 row 35]. ⚠ **Its CORS corpus premise was superseded by area X the same day** — the 10 CORS-less `200`s are not all on "a different host surface"; four are `clcloud.*` discovery documents. The observation stands; the inference did not ([findings-log/2026-10-12-area-b-v12-routing/FINDINGS.md] §Correction) | [findings-log/2026-10-12-area-b-v12-routing/FINDINGS.md] | #4 |
| X — why the two `clcloud.*` route families differ in their CORS headers | 2026-10-12 | **Negative on the separating cell the area named, and a correction to the confound it rested on.** The area said no separating cell existed; **one was already in the corpus.** Of the 10 captured `200` heads with no `access-control-allow-origin`, **4 are on `clcloud.*`**, not on "a different host surface" — so on `clcloud.*` a `200` carrying no preflight *does* exist, and status was never standing in for CORS presence. Re-derived live on all three hosts: **25 of a 26 cap**, GET + empty-body OPTIONS only, controls first per host, **all 7 controls passed**; **9 further `200`-without-CORS responses, every one a `GET` of a discovery payload**; **0 non-2xx responses carrying CORS on `clcloud.*` (counter-examples on `commoncore*`: six 403 captures, PR #59/#65)**; and sending `Origin` changed **none** of the **6** paired bare/`Origin` cells (6 route×method pairs, controls excluded), which **excludes** the "ACAO only when an `Origin` is present" mechanism. **It does not exclude area B's reading (b)** — "the route demands a token on `OPTIONS`" — nor reading (a), nor "emitted only on `OPTIONS`": a first draft of this row claimed (b) was refuted, and that was withdrawn, because the reason assumed a configured route would carry `ACAO` on its own `200` `GET`, which is the thing in dispute. **The cause is not established and this row does not establish it** — all three readings fit 25 rows, and separating them needs a CORS-configured `clcloud.*` route that also answers `200` on `GET`, of which **none is recorded on any host**. The four archive heads are **gitignored**, so the 24/14/10 split is not re-derivable from a clean clone. Measured spacing floor **2.291 s** (20 of 21 same-host gaps ≥2.5 s; the one short gap is **arithmetically impossible if both timestamps are faithful** (it assumes a monotonic clock, which `docs/09` declines to assume elsewhere) and is recorded as a provenance problem, **not smoothed over** — the second such gap in two passes). The separating cell is now **pinned** on the public `200` `GET`, at zero extra requests per drift sweep | [findings-log/2026-10-12-area-x-cors-separation/FINDINGS.md] | #15 |
| Z — does any `clcloud.*` route reflect `Origin`, or is `ACAO` a fixed `*`? | 2026-10-12 | **Negative, as predicted: `ACAO` is a CONSTANT `*`, never an echo.** Each preflight route's `OPTIONS` was sent under **three** conditions — bare, `Origin: https://example.invalid`, `Origin: https://probe-two.invalid` — on all three cumulus hosts, because **one `Origin` cannot distinguish an echo from a constant** and that is exactly why the archive (and area X's single-`Origin` pass) could not answer it. **45 of 45 data cells returned `ACAO: *`; 0 echoed; 1 distinct value.** All 6 controls passed **first on every host** (live `401` + `x-ca-err: 990`; dead `403` at the corpus no-route digest `f249b63cb2fc`, byte-identical on all three). `ACAM` is a **per-route constant**, 9 of 9 cells each across 3 hosts × 3 conditions, and **does** differ from the literal `OPTIONS` on two routes — `csr/v2` → `OPTIONS,POST`, bare `v2` → `POST,OPTIONS`, the same method set in a **different declared order**. `ACAC`, `access-control-max-age` and **`vary`** absent on all 51 responses. 60 of a 69 cap (51 harness + 9 hurl pin-validation), GET+OPTIONS only, measured minimum same-host gap **2.042 s** with **5 of 48** gaps under the declared 2.5 s — **none below the `>=2 s` floor**, the third pass in a row to record one (running count in `docs/09` §4). **No cause established.** **Positive side-finding:** `v6/display/message` — the vendor's own published `blePereodicDataEndpoint` — answers `200` + `ACAO: *` on **all three** hosts, closing a gap where it had only a `.eu` yes/no `CORS` flag and **two hosts never `OPTIONS`-probed**. ⚠ **The area's own premise was corrected before probing**: it asserted `ACAO` on all three hosts for `csr/v2`, bare `v2` and `v6`, and that was evidenced for **none** of the three — area Y's defect class. See the "corpus is two sources, not one" note under **Why there is no area AA** | [findings-log/2026-10-12-area-z-origin-reflection/FINDINGS.md] | #17 |
| Y — how many "all three hosts" claims rest on a single row? | 2026-10-12 | **All 29 in-scope claims confirmed by row — the negative result, and it closes the audit.** Every multi-host claim in the area's stated scope (**`docs/03` + `docs/06`**, 29 lines) resolves to a row per host. The `clcloud.*` route claims are three-host evidenced because areas B, X, N, U and Z each swept all three hosts on 2026-10-12. **Four candidate findings — none of them in scope, and two of them withdrawn**, and they are the more useful half of the record: **Y-1 WITHDRAWN** — `docs/03:38`'s "all three hosts return the same document" was alleged to be two-host evidenced on the strength of one pass's ledger, and **area X's tracked ledger refutes that**: all three hosts at 20256 B, one digest. **`docs/03:38`** and `01-discovery-pin.hurl` are unchanged from main — `docs/03` does carry **one** other edit from this pass, the claim-#10 method-axis correction, which is unrelated to Y-1. **Y-2 corrected** — `docs/08:37` claimed five hosts while citing `SECURITY-FINDINGS §S3`, which says **"at least twice"**, and labelled it OBSERVED from a file that forbids that label. **Y-3 WITHDRAWN** — `docs/02` was alleged to over-claim a five-tenant comparison; `AUTH-TENANT-FINDINGS §1`'s three tenants *include* trials, and `docs/02` is unchanged. **Y-4** the 2026-10-12 captures are gitignored, so some pages are not re-derivable from a clean clone — recorded, not fixed. **0 requests, 0 cap.** **The lesson the record carries:** two of the four candidate findings (Y-1 and Y-3) were produced by reading **one file as the corpus** — the exact defect area Z's addendum names, written by the pass immediately before this one. It took **three verification rounds** to repair the arithmetic built on the false premise before anyone checked the premise. `audit-index.py --selftest` now asserts its two views read one corpus | [findings-log/2026-10-12-area-y-three-host-audit/FINDINGS.md] | #19 |
| O — is `/patient/reports/*` on `carelink.*` the reports surface for every region? | 2026-10-12 | **Positive, and the area's split does not exist.** All seven recorded paths answer on **all three** patient deployments — `carelink.minimed.eu`, `carelink.minimed.com`, `carelink-trials.minimed.com` — and the responses are **byte-identical across hosts** (one body digest per path, three hosts). 21 of 21 cells reproduce their recorded code: `supported` / `snapshotTimelinesRange` **401**, `generateReport` / `favoriteReports` / `snapshotTimelinesForCalendar` **405**, `reportStatus` **400**, `report` **404**. **24 of a 30 cap**, GET only, controls first on every host, **all 6 passed** — the certainly-absent path `404`s on each host, so the status oracle is sound here (unlike the `clcloud.*` family, where it is uniform and useless) and the `404` is a true absence. **The negative the area anticipated did not occur.** **Two INFERRED premises are now confirmed rather than carried:** the three deployments share the namespace, and the status code is a usable discriminator. **A provenance correction:** the "live, gated 401/405" this area inherited cited a 2026-10-10 sweep whose committed artefact **disclaims itself** — *"a reconstruction from the agent's report"*, evidence *"not reproduced"*, *"re-verify before treating any row as OBSERVED"* ([`DRIFT-AND-NEW-2026-10-10.md:9`](https://github.com/NovaLux12/carelink-api-research/blob/main/findings-log/probe-2026-10-08/recon/DRIFT-AND-NEW-2026-10-10.md)); the bundle inventory it produced names **none** of the camelCase paths; the only committed file naming `snapshotTimelinesRange` is the **archive** table, whose header says the codes are "as archived, **not** as measured live today" (2020-09-29→2021-03-31). So there was no live probe behind "live" — this pass is the first, and it reproduced the archived codes exactly. **Side-findings:** **`Allow: POST, OPTIONS` on all nine `405`s and on nothing else** — 9 of 24 responses, correlating exactly with the POST-only routes. This is a **scoping clarification** of `docs/09` §4's "no `clcloud.*` response carried `Allow`", not a correction of it: that row was already scoped to `clcloud.*` and to "this host family", so a `carelink.*` response carrying the header does not falsify it — it confirms the observation is **family-specific**, and a reader must not generalise it. (`docs/06:27,28,32` already records `Allow` — and its absence — on other patient routes.) Also a **host-aware CSP** that names **`commoncore-trials.medtronic.com`, a host in no prior note**. **⚠ The pass BREACHED the `>=2 s` delay floor** — 21 of 21 same-host gaps fell below it because a declared `DELAY=2.5` was never actually called; not re-run, because a clean re-run would exceed the 30 cap. Its first report of **min −0.538 s** was measured from `run.log` and **understated the breach**: the body-file mtimes give the true **min +0.092 s / max +0.387 s**, and show **no overlap**. It also added **two** backwards-clock-step occurrences (seq 9→10, seq 20→21), not one. Disclosed in full in the log §1a | [findings-log/2026-10-12-area-o-reports-namespace/FINDINGS.md] | #24 |
| D — the 18-country sweep, completed | 2026-10-12 | **Both close conditions met: the sweep is complete AND the contradictions are enumerated.** **118** country codes requested — the offline-derived union of the codes the vendor's own three published config documents enumerate — **117** country documents served, every key given an ABSENT / NULL / VALUED verdict, **33/34/35 keys** by country, **no key outside the 35-key vocabulary**, no report-vocabulary delta. **51 internal contradictions across 10 classes**, the headline being that the recorded two-country `bgUnits` vs `glucoseUnitsDefault` anomaly is **30 of 117** documents (BE reproduces; **CH no longer contradicts**; **IT and ES have drifted into it** since 2026-10-08), so `docs/04` is corrected in place with the original claim left readable. Also: three keys recorded as `null` are **absent** (41 of 117 for `cpMobileAppAvailable`, 115 for `stateCodes`) — `docs/04:377` had been contradicting the repo's own pinned assertion; **`ID` is enumerated by all three configs and refused by the endpoint**; KZ and PR publish a postal regex that rejects the document's own example. **119 of a 130 cap**, GET only, controls first. **Spacing floor 2.575 s with 0 of 118 gaps under the declared 2.5 s and 0 under the `>=2 s` floor** — measured from body-file mtimes, which the kernel sets at write time and which are therefore independent of the harness's own clock (**counting rule: consecutive pairs in `run.log` request order, 119 bodies, 118 gaps**; mtime span 304.9 s equals the harness span, confirming the series is the run's own). The harness `date` series disagrees with it (**1.642 s, 14 gaps under 2.5 s, 8 under 2 s**) because that pass recorded **11 negative request durations**, which is impossible, so those timestamps cannot all be faithful; **no cause asserted**. **Caveat on reuse: git does not preserve mtimes, so this oracle is valid only on the machine that ran the probe** — see [`docs/09`](09-methodology-and-oracles.md) §4. Three defects found in the reader itself are recorded, two of which would have manufactured findings | [findings-log/2026-10-12-area-d-country-sweep/FINDINGS.md] | #22 |
| A — is `carelinkhp` really the clinician portal for every region? | 2026-10-12 | **Negative on the area's premise, and it corrected two published claims.** There is **no `.com` `carelinkhp` variant**: all five `carelinkhp*.minimed.{eu,com}` names outside the baseline are **NXDOMAIN**, including `carelinkhp-prod.minimed.eu` — the only one the corpus had named and never probed. The portal is on **five hosts, two TLDs, two builds**, and the split is **product role** (clinic `pow` vs support `cua`), **not region**: every `.eu`/`.com` pair serves the same build. **Two refutations:** `carelink.medtronic.eu` **is** a portal deployment serving the byte-identical clinic bundle (3,397,615 B, sha256 `2a7fa8e7af519c2b`) — `docs/01:69` and `docs/10` §2 called it a false positive, which was caused by a document-path probe on a host family where **the catch-all *is* the entry document**; and `carelink-support.medtronic.com` serves the **support** build, not "the same document" as `docs/07:24`, `docs/01:68` and SECURITY-FINDINGS §S3 had it. A third correction: `docs/08`'s `sha256 f637c8d0…` is the **entry document**, not `main.759cddab23085086.js` (which is `a054555a0f22176e…`). **20 of a 20 cap**, GET only, controls first per host, 8 DNS lookups recorded outside the cap, measured minimum consecutive same-host gap **2 s over 15 gaps**: all 15 ≥ the repo's 2 s floor, **0 below it**, 11 of 15 ≥ the declared 2.5 s, 4 below it. `run.log` cannot distinguish truncation from a clock step from a post-hoc edit, so **no cause is asserted** for those 4 (`docs/09` §4). Cross-checked with area O's body-mtime oracle, offline and zero-request, over the **10 of 15** gaps whose bodies are committed: **0 corrupt-`t0` signatures, minimum 2.637 s, and all 4 short readings measure ≥ 2.5 s at sub-second resolution** — so no gap in this pass was actually short. That is OBSERVED for this pass only, it is **not re-derivable from a clean clone** (git does not preserve mtimes), and it does **not** answer the open question, which concerns areas B, X and Z. This pass contributes **1 pass / 4 occurrences** to that row's `n`, reconciled by the merge queue, not here | [findings-log/2026-10-12-area-a-clinic-portal-region/FINDINGS.md] | #21 |
| I — Auth0 tenant behavioural differences | 2026-10-12 | **Negative on the difference the area hunted; positive on one it did not name; and it corrected two `kid` strings already published.** The estate is **five** tenants, not four — reconciling "three" (`AUTH-TENANT` §1, a policy axis) against "four" (`docs/11`/`docs/10`, a key-material axis) was part of the pass, and **neither number was an error**: they counted two different sets over the same five hosts, and the union revealed that **`carelink-login.minimed.com` was in nobody's policy comparison** and **`-trials` was in nobody's key set**. **The negative, in its strongest form:** substituting each tenant's own hostname out of its discovery document leaves **one digest across all five** (`sha256:0c0db635f5e9b08b…`, 2640 B) — the same *bytes*, not merely the same fields; **30 field names, 0 absent from any document**, and exactly **12 of 30** differing raw, every one a URL containing that tenant's hostname. That **corrects** `AUTH-TENANT` §1: `registration_endpoint` is **not** a separate difference, it differs only by hostname like the other eleven. **The positive:** `x-ratelimit-limit` is **500 on both `.eu` tenants and 100 on the other three** — 10 observations, 2 per tenant, constant within a tenant, and invisible in byte-identical documents (INFERRED as tenant configuration, on the stated assumption Auth0 treats it as static). **Also:** `registration_endpoint` is advertised by all five and **404 to GET on all five** (`/oidc/register` → 404 `application/json`, 60 B, one digest `f006bbd60894…` across five hosts) — ⚠ **this pass's `registration_endpoint` headline was REFUTED and is RETRACTED**: a verifier showed the endpoint is **live and POST-only**, which a GET-only sweep cannot see, and the pass's own supplementary OPTIONS run then confirmed it on **3 of 5** tenants (`204` + `allow-methods: POST` against a per-tenant `404` + `x-auth0-not-found: 1` control); the trials tenant's key set is fetched for the first time (2 further disjoint kids → **10 keys, 0 shared**, discharging `docs/02` §9's "Unknown"); and **two corpus transcription defects settled against the corpus** — `AUTH-TENANT` §8's `medtronic.com` kid (`…_lLOJ`) is wrong in favour of `RECON-SUBDOMAINS`' (`…_lOOJ`), which **resolves `docs/02` §8's unresolved disagreement against the very spelling it recommended**, and `minimed.com`'s second kid is the live string **minus one `Q`** (a *deletion*, so no second reading existed to compare — invisible to §8's method by construction). **19 of a 20 cap** (17 curl + 2 hurl), **GET only**, plus an owner-authorised **supplementary budget of 14 of which 13 were used** (10 OPTIONS probes + 3 diagnostics) — **32 requests total, no POST anywhere**; controls first per host, **both certainly-absent controls returned 404** (`x-auth0-not-found: 1`, one digest across two hosts) so the oracle held and **no stop condition fired**; measured spacing floor **2.000 s**, which this ledger's **1-second timestamps cannot resolve** against the declared 2.5 s — a lower bound, not a measurement, recorded rather than smoothed over (4th pass in a row). New pins on the trials tenant validated live. Successor: the three remaining advertised endpoints, added under area J **and rewritten on 2026-10-12 to use empty-body OPTIONS rather than GET**, since all three are POST-only by specification and a GET-only successor would have repeated this pass's error three more times | [findings-log/2026-10-12-area-i-auth0-tenant-behaviour/FINDINGS.md] | #23 |
| G — cross-check the three model tables against each other | 2026-10-13 | **Negative: both builds' device tables are identical as data.** The clinic `pow` asset (`main.fb5f8cb7eb60c4d5.js`, 3,397,615 B, sha256 `2a7fa8e7af519c2b`) and the support `cua` asset (`main.759cddab23085086.js`, 3,410,666 B, sha256 `a054555a0f22176e`) were fetched separately and extracted separately, offline: identical code sets (78 table codes + 9 `SKU-*`), identical display-name pairs (76 quoted + 2 unquoted `MMT5100`/`MMT5101` + 9 `SKU-*`), identical whole-file census (80 `MMT-*`, same set), identical module-`90991` `["MMT-8600","MMT-8601"]` array, identical answers on 23 patient-map spot checks — so G's premise is unchanged and the reconciliation stays three-way. **Side-finding:** `MMT-8200`/`8201` ("Guardian™ 4 system") and `MMT-8400`/`8401` ("Simplera™ system") are present in **both** builds' tables, so the patient map is the only compared source lacking them. **6 of a 12 cap**, GET only, controls first per host (fabricated asset → per-build 5518 B fallback; root anchors build digests, both reproducing area A), spacing floor **2.595 s**, 4/4 gaps ≥ 2.5 s | [findings-log/2026-10-13-area-g-device-tables/FINDINGS.md] | #32 |
| J — `login-errors.ts` against the live error surface (addendum: the three advertised Auth0 endpoints) | 2026-10-13 | **One routed, two dangling — uniform across all five tenants, no shadow split.** `/mfa/challenge` answers the preflight `204` + `ACAO: *` + exact `allow-methods: GET, PUT, POST, DELETE, PATCH, OPTIONS` on all five (the path with no probe result in any source was live); `/bc-authorize` and `/oauth/global-token-revocation/connection/Auth0` are unrouted on all five — preflight byte-identical to per-host one-character-different controls (one 10 B digest `0802559db137…` across 15 bodies). POST-only-ness of `/mfa/challenge` is INFERRED from specification, not established — no POST sent, and the six-method list is a second live instance of `docs/09` §4's allow-methods trap. Revocation verdict scoped to the `Auth0` connection name. ⚠ **Correction history preserved:** this addendum was written 2026-10-12 as a GET sweep on area I's then-claim that `registration_endpoint` was absent everywhere; a verifier refuted the premise (the endpoint is live and POST-only) and the addendum was rewritten to empty-body OPTIONS before probing — the original wording is retained in the area-I log, not here. **23 of a 26 cap** (20 curl + 3 live hurl pin-validations), GET + empty-body OPTIONS only, controls first per host, all 5 passed, measured `t_sent` floor **2.395 s** (all gaps ≥ 2 s floor; 2 under the declared 2.5 s and 4 negative durations recorded with no cause asserted). EU cells pinned (exact allow-methods, not contains); counts re-measured 193→199 static, 401→413 execute. Successor: the parent half (bridge `login-errors.ts` taxonomy vs provoked errors) as a new `docs/10` §1 row | [findings-log/2026-10-13-area-j-advertised-endpoints/FINDINGS.md] | #34 |
| H — the `reportFileNamingSupportedPumpModels` list, entry by entry | 2026-10-13 | **Positive with residue: 214 entries classified, 86 rows matched, 128 not.** The list lives in the **patient** public config (`personal.common.core.report.generation.reportFileNamingSupportedPumpModels`, 69-key document, re-derived live) — not HCP-only as the area premise had it. In code: wire code 129 · display name 71 · bare number 10 · placeholder 4; 82 wire codes matched by family, 47 unmatched by prefix group; placeholders 4/4 matched (all INSTINCT values); bare numbers and display names 0 matched; normalization changes nothing. Anomalies: `MMT-9015` ×2, `Precision Xtra® / Xceed™` ×2, one trailing-space entry matching the map's own padding exactly, ten `MMT-`+bare pairs. Correction attached in `docs/05`: `MMT-8200/8201/8400/8401` are in **both** report lists and **neither** family table. **5 of a 6 cap**, GET only; 3 hp-namespace requests voided by a harness header defect and disclosed as wasted — the close rests on the patient document alone | [findings-log/2026-10-13-area-h-report-naming/FINDINGS.md] | #33 |
| V — given that `baseUrlPde` names a dead namespace, does any vendor client follow it? | 2026-10-13 | **Negative, and the reason is sharper than the area expected.** No vendor **web** bundle contains `baseUrlPde` or `/connect/pde` — and no `baseUrl*` key, `discover/android`, `clcloud` or `api/carepartner` is present either, because **no web bundle in the corpus reads the discovery document at all**. ⚠ **corrected 2026-10-13**: the bare `discover` token **is** present — **12 in each portal build**, every one a zxcvbn password-dictionary word at identical bytes, so the portal builds carry **17 dictionary hits each** (12 `discover` + 5 `pde`) and none is a pointer; this row first published `discover` as 0 [findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md §Correction (2026-10-13) §A]; the two `baseUrl` hits in the patient bundle are `this.baseUrl = getBaseCmsUrl()`, a CMS media base. Every `pde` hit is accounted for: **5 per portal build, all zxcvbn password-dictionary substrings** (`dropdead`, `helpdesk`, `herpderp`, `topdevice`, `hampden`); **0 case-sensitive in the patient bundle**, whose 25 insensitive hits are 7 unrelated identifiers. **INFERRED, and stated as the limit not the finding:** the consumer is the *mobile* client the document's own path names (`discover/android/3.6`), so “does a client follow it” stays **unobserved in both directions** and `docs/03` §9a's reading is unchanged. **Positive on the sibling pointer:** the patient bundle **follows** `csr.cumulus.periodic.data.endpoints` — 1 genuine read, `display_message` destructured and **POSTed** with `{patientId, role, username}` — while naming `system.gc.gz.transition.flags`, exporting its selector as `z2` and reading `.z2` **0 times in the file**; all nine of its leaves are 0 hits everywhere. Also: **56 of 69** published config keys appear as quoted literals in the patient bundle (raw-substring counting would have said `captcha` 152 times, not 5); patient `.eu`/`.com` are byte-identical; both portal digests reproduce areas A and G; the patient build and its **211-chunk map reproduce the 2026-10-08 record**, so it has not bumped. **13 of a 24 cap**, GET only, 8 controls first per host, measured `t_sent` floor **2.566 s** (9 gaps, 0 under 2.5 s) cross-checked by kernel body-mtimes at **2.599 s** — ⚠ **the mtime figure is not re-derivable from the committed ledger**, because `results.jsonl`'s `body_mtime_epoch` came from `stat -c%Y` (whole seconds) and git does not preserve mtimes; the `2.599 s` is re-stat'ed from bodies still on disk by `spacing.sh`, so the load-bearing floor is the millisecond `t_sent` series, which reproduces from `results.jsonl` alone. Spans agree to 15 ms and no negative durations were recorded. Successors: dated addenda to **area F** (timeline-host key named by the bundle but not published) and **area K** (the 211 patient chunks are not K's 224 portal chunks) | [findings-log/2026-10-13-area-v-pde-clients/FINDINGS.md] | #42 |
| W — is the per-key projection a complete enumeration path for the 69-key document? | 2026-10-13 | **Negative, and it closes the area: the key sets are identical on EU.** All 69 bulk names probed per-key plus `captcha`'s four flat-name subkeys — **61 VALUED-match**, 5 NULL-404 (every null-valued key), `captcha`/`default.country` 404 via their dedicated routes, **zero names outside the bulk document**. The per-key form is a projection, not an enumeration path — the `docs/04` framing is retired, not extended. **77 of an 84 cap**, GET only, controls first, measured spacing floor **2.574 s** by kernel body-mtimes (0 of 76 gaps under 2.5 s); the harness `date` series shows 3 sub-floor gaps with 3 negative durations, the known corrupt-`t0` class (`docs/09` §4), no cause asserted. **Side-findings:** `personal.common.core.reporting.enabled.countries` does **not** round-trip — its value carries a stray trailing `]` (reproduced byte-identical on re-issue); real-key 404s carry **no `content-type`** while the certainly-absent control carries `text/vnd.a`; the 35 country keys and 69 bulk keys are **disjoint vocabularies**; and the complete 69-name list is committed (`keys.txt`) for the first time. Successor: dated addendum to area E (remaining two deployments) | [findings-log/2026-10-13-area-w-per-key/FINDINGS.md] | #31 |
| M — is Common Crawl's zero on the API surface real, or was it the method? | 2026-10-13 | **Partially refuted, and the correction is to the METHOD.** Re-derived through the **CDX index API** instead of computed byte offsets, across **six named crawls with dates**, **all four controls first**, both absence oracles established behind their own positive controls. **Refuted:** CC holds **24 records for `minimed.eu` across 5 of the 6 crawls** (8 / 6 / 5 / 2 / 3 in 2018-39 / 2020-50 / 2022-40 / 2025-30 / 2026-39, incl. `/ipro/hcp/login.jsf` **200** on `carelink.minimed.eu` @2020-12-02), and **`medtronic.eu` is non-empty in all 6** — against `COMMONCRAWL §1`'s own table recording `eu,medtronic)` = 0 blocks in the two crawls it used. **Confirmed, for a different reason:** **no captured path in any of the six begins `/patient/` or `/connect/`**, and `clcloud.minimed.eu` / `carelinkhp.minimed.eu` hold **zero**, established by *enumerating* the successful domain responses rather than by their own failed host queries. **So "essentially zero coverage of the API surface" stands; "not one record for any `carelink*` host" does not**, and "in either of two crawls" was a budget artefact — `CC-MAIN-2024-42` really is zero (404 `No Captures found`) and the other five are not. **Offset method, corrected at the mechanism:** of the three byte ranges `COMMONCRAWL §1` records, **one reproduces exactly at both ends, one starts exactly on its bound but overshoots its recorded end into `com,medtryck)`**, and one could not be fetched at all (`503 SlowDown` ×2) — the *opposite* defect from the recorded "alphabetical neighbours" one — and **the first pass's ranges are not re-derivable, because the record names no offsets**. **Side-findings:** the API **failed 17 of 61 (28%)** — 502 / 504 / 400 / 503 — so **one query never settles a zero**. ⚠ **CORRECTED 2026-10-13 (verifier round 1): this row originally read "with **0** failures against known-covered hosts". That was false — `seq 50`/`53` asked for a host `seq 42` had proven covered 32.6 s earlier and both failed.** Under the counting rule in `failclass.py` (only a **record-form** query names a host, so classify by what the ledger knew *before* the row was sent) the 17 split **2 covered / 0 absent / 13 indeterminate / 2 n/a**: **a gateway error on a host whose coverage was never established carries no information in either direction and must be re-issued, and coverage is not a shield either.** `index.commoncrawl.org` answered **200** here on 2026-10-13 (128 crawls published), recorded as an observation about *this host at this time* and **not generalised**. **61 of a 64 cap** (60 under the claim, **1** under owner authorisation for the overshoot re-read; **3 recorded as unspent**), GET only, **zero requests to any Medtronic host**, measured same-host floor **2.873 s** by kernel body-mtimes, cross-checked at **2.736 s** from `t_sent` (0 gaps under 2.5 s on either oracle). **No `regression/hurl/` pin** — those suites are vendor surfaces and `AGENTS.md` §11 bars one research pass from widening the gate's budget; the rot-prone half is pinned as `docs/09` §4 traps instead. Successor: dated addendum to area L | [findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md] | #44 |
| S — two more evidence classes for third-party source material | 2026-10-14 | **Closed on a negative, and the negative found 12.** `AGENTS.md` §2.1 now states the independence rule (added 2026-10-14 by issue #105) and SOURCE-OBSERVED / SOURCE-PUBLISHED remain **corroboration descriptors, not ranks** — option (b) of the area's own close condition. Close condition (a) was already met. What the addendum called "what remains" was the **audit**, and it then ran at **0 requests, 0 of a 0 cap**. **Population counted before it was read:** every occurrence of the eleven phrases `AGENTS.md` §2.1 names, across `docs/*.md` + `README.md` — **68 occurrences on 49 matching lines**, plus **14 on 7** in `AGENTS.md` counted separately as rule text; **6 of the 14 in-scope files carry zero**. ⚠ **The first pattern had no left word boundary and matched `disagrees with` ⊃ `agrees with` — the opposite word — in 3 places**; the superseded count 71/52 is kept beside the corrected one. **Result: 12 live strength-word claims failed §2.1, all at independent count 1, and all 12 were relabelled** (`README.md:50`; `docs/03:241` ×2, `:400`; `docs/05:331`; `docs/09:194`; `docs/10:45`, `:64`; `docs/11:720`, `:1006`, `:1183`, `:1496`, `:1627`). **The recurring shape was one and it is the failure the rule was written for: two artefacts, one producer** — areas O and E on a **byte-identical** CSP line, areas B and U on one no-route digest, five Common Crawl queries by one observer, two read sites inside **one** client chunk. **Three claims survive, each on a count that is real:** `docs/10:37` (**3** — three named clients at three commits), `README.md:340` (**≥2**, enumerated on the line), and `docs/03` §3a.4 **newly, at 2**. **One claim moved from count 1 to count 2 and only reading the artefact could find it:** area Q read PR #4711's three *comments* and correctly found the boundary table to be one source stated twice, but never read the PR's *author* — `bodies/16-xd-pr4711.b` records `user.login: m0rt4l1n`, a **second person** whose body reports testing on 780G+Guardian 4 and InPen+Simplera and never quotes `CarlosJPV`. So "`3.8.0` is accepted by the body gate" now clears §2.1; **where the boundary sits stays at count 1.** **Stated as a limit, not a claim of completeness:** `docs/`, `README.md` and `findings-log/` are covered; `CONTRIBUTING-research.md`, `SECURITY.md`, `regression/`, `scripts/`, `.github/` and `PR.md` are **not audited**; inside `findings-log/` (append-only, §3) **4 claims FAIL and are flagged unedited**, including the 12-entry-type vocabulary called *"double-sourced … two independent surfaces"*, which is **Medtronic twice** and so count **1**. §2.1's own text has **two gaps** this pass recorded rather than resolved — negated strength words, and its exact-string vocabulary missing `corroborates`/`corroborating`/`corroboration`/`confirmed`. **Nothing was pinned and nothing was added to the gate**: a §2.1 check is a maintainer decision (`docs/09` §4, and the note above on extending the gate's own patterns in the PR the gate passed). **A negative counts, and this is one** — a sweep that found 12 and fixed 12, not a sweep that found none | [findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §0–§6] | #125 |
| S6 — Common Crawl public host/path inventory, and is a domain result set complete? | 2026-10-14 | **The completeness half is answered and it is a negative: this API truncates, so a large Common Crawl record count is a LOWER BOUND whenever its byte count is an exact multiple of 1024.** ⚠ Scoped deliberately: the detector has been run over **this lane's ledger only**. Whether other passes' committed counts are floors is **unmeasured** — `docs/10` row 65 carries that as the open successor. An earlier draft of this row said "every large count in this repo", which the row it points at contradicts. The **identical** query — `CC-MAIN-2026-39-index?url=medtronic.com&matchType=domain&fl=url` — answered **5 108 records at exactly 655 360 B (640.0 KiB)** and, **18.8 min later**, **10 942 records at exactly 1 228 800 B (1200.0 KiB)**. The second is a strict superset of the first (every host the first carried, plus 22 more, each sorting earlier in SURT order than every one of the 13 still unreached). A published crawl index does not change between two queries 18.8 min apart, so **at least one was cut short**. ⚠ **but it is NOT a SURT-ordered prefix and that claim is withdrawn**: its furthest host is `www.medtronic.com` at rank 36 of 37 while **12 of the 13 unreached hosts sort before it** — under the canonical SURT key, in which the apex sorts before its subdomains; the numerals are **not** convention-invariant and `FINDINGS.md` §2 states the rule. The conclusion rests only on the byte-identical query returning different counts at two 1024 boundaries; **what produced that ordering is not established**. **Detector (OBSERVED): a record response whose byte count is an exact multiple of 1024 was truncated** — exactly 3 of the ledger's 29 successful answers sit on a whole-KiB boundary (32.0 / 640.0 / 1200.0 KiB) and all three fail to run to completion (for the 32.0 KiB cell that is INFERRED from `pages: 3`, not observed); the other 26 sit on none, and the small ones reproduce byte-for-byte (412 B, 35 226 B, 19 301 B each appear twice, identical). One arithmetic test now audits any committed CC row. **A count in THIS LANE'S OWN ledger is a floor, not a correction to the corpus:** `CC-MAIN-2022-40 / medtronic.com` = **203 records (seq 74)** was **never published** — `git grep '203 records'` at `origin/main` returns **0 hits**, area M's published figure for that cell is `blocks: 14`, and seq 74 belongs to this lane's own earlier attempt, which lands in this same PR. An earlier draft of this row called it "area M's" and "a published figure"; both were wrong and are corrected here. Only **two** re-issues (seq 149, 151) touched that cell; seq 150 re-issued a different one. All three answered **504**, so the ceiling there is **unconfirmed** and the figure stands as a floor. **Method correction to this row's own successor premise:** the field-width invariance test is **not** a truncation detector here — a *narrower* `fl` returns *fewer* records, the opposite of a ceiling; it corroborates only where the response completes (`2015-48 / medtronic.eu`: 132 records at both 19 301 B and 49 350 B, a 2.56× size spread, medium reproduced byte-for-byte). **Mechanism and bound of the ceiling: NOT established** — a proxy cap, a server emit-budget and a client read-cutoff all fit; no cause asserted. **Host inventory:** the 11 522-record `medtronic.com` set on `CC-MAIN-2026-39` (37 hosts, byte count not on a KiB boundary) carries **five host names absent from every tracked file at `origin/main`** — `synchromed2battery.` (label reads as the retired *SyncMed 2* line — **INFERRED, no repo source;** `git grep -i synchromed origin/main` is 0 hits), `e-thoth.`, `oab.`, `bakkeninvitation.`, `kappasigmasnlist.` — which are **candidates for a DNS-only pass, not assets** (counting rule: `git grep -il <name> origin/main` over **all** tracked files, not a subset of extensions — 0 files each; the wording is "absent at main", not "nowhere": at this head all five appear in **2 files each** — `FINDINGS.md` and `results.jsonl` — and **none** in this row, which uses abbreviated forms): presence in a crawl index means a crawler *encountered the name*, not that it resolves or is operated. **Path prefixes:** `/connect/` absent from `medtronic.com` on 2022-40 is **anchored** — that cell is proven non-empty (203 records, seq 74). ⚠ **This is a NEW negative, not a reproduction of area M's claim**: area M's `/patient/` + `/connect/` finding is scoped to **`minimed.eu`** ("across **every** capture recovered for `minimed.eu`"), while this sweep covered only `medtronic.eu` and `medtronic.com` and has **no `minimed.eu` cell**. Area M never enumerated a path on either `medtronic.*` host either — its only record-form queries there are `limit=5` controls. The two pass over different hosts, so this reproduces **none** of area M's cells. The second `/connect/` absence, `medtronic.com` on 2013-48, is **UNANCHORED**; an earlier draft of this row called it anchored on the 112 records of seq 65, which is `medtronic.eu`, not `medtronic.com`. `/ipro/` and `/hcp/` absent from `medtronic.eu` on 2013-48 are anchored, on seq 65. **25 of 30 path-prefix cells answered 502/504 and are unmeasured, not negative**. Three of the five answers are **anchored** (a record-form query on the same cell returned 200). Two are **UNANCHORED** and must not be cited as absences: `2026-39 / medtronic.eu` `/oauth2/` (seq 118) and `2013-48 / medtronic.com` `/connect/` (seq 139) — for the latter the only domain query on that cell is seq 66, which answered 504. Sequences 65 and 66 are the whole of this lane's coverage of **those two cells** — one per host group, not two on `medtronic.com`. **151 of a 400 cap**, GET only, **zero requests to any Medtronic host**, controls first and all three passed (covered host → 5 records, RFC 2606 `.invalid` → 404 true zero), measured same-host floor **2.941 s** (`t_sent`) / **3.123 s** (kernel body-mtime oracle — **not re-derivable from a clean clone**: git does not preserve mtimes and the raw bodies live outside the repository; the `t_sent` figure is the one that reproduces from `results.jsonl` alone), 0 of 74 gaps under 2.5 s, no overlap, **`curl_exit` was hardcoded to 0 on all 151 rows and is not a measurement** — see `FINDINGS.md` §7. **Disclosed defects in the earlier attempt on this claim:** **30 requests wasted** on `\&`-escaped ampersands (all 30 answered 400 `{"message":"output=json\ not supported"}`) and **5 rows recording `t_done` before `t_sent`**, cause not established; both are confined to seq ≤ 28 and this pass's own 75 rows are clean on every check. **No `regression/hurl/` pin** — the suites are vendor surfaces and `AGENTS.md` §11 bars one research pass from widening the gate's budget; the rot-prone half is the whole-KiB test, which is pure arithmetic over a committed ledger | [findings-log/2026-10-14-lane-s6-public-index/FINDINGS.md] | #95 |
| E — is the per-key projection identical on `.com` and `-trials`? | 2026-10-13 | **Negative on the key set, and that is the answer: the 69-name vocabulary is deployment-portable.** All 69 names plus `captcha`'s four flat-name subkeys swept on both remaining patient hosts — **69 top-level keys on each, 0 outside the committed EU list, 0 of the EU list missing**, and **0 value mismatches across 123 valued cells** (62 `.com` + 61 trials VALUED-match), so the per-key form is a projection on all three deployments and the `docs/04` framing is retired rather than extended. **What is *not* identical is which keys 404** — and it is downstream of the bulk null set, not the grammar: EU and `.com` share the same five null-valued keys name for name, trials has six, adding `mmm.data.api.url`, `personal.linking.request.interval` (in no `docs/` page) and `personal.third.party.apps`. **Two positive findings area W could not have had.** (1) **The stray-`]` quirk does not reproduce** — `personal.common.core.reporting.enabled.countries` parses cleanly on `.com` (2 countries) and trials (13), matching their bulk subtrees exactly; the defect is EU-only as measured, and *EU-specific* and *length-dependent* are both left standing because nothing observed separates them. (2) **⚠ Area W's 404 content-type split does not hold on trials** — one real-key 404 there carries `application/vnd.nervana`, a value in no prior reading, so the header is three-valued and deployment-dependent and "the control carries `text/vnd.a` and real keys do not" is false on one deployment of three; `docs/04`'s standing "do not discriminate on it" is confirmed and strengthened. **152 of a 170 cap**, GET only, **all 4 controls first per host** reproducing W's shapes exactly (404 `text/vnd.a`; 200 `application/json` 281 B), measured spacing floor **2.020 s** by kernel body-mtimes (0 of 150 gaps under the ≥2 s floor); the harness `date` series shows 4 sub-floor gaps and **13 negative durations**, the known corrupt-`t0` class, no cause asserted. Successor: dated addendum to area F — the two dedicated-route escapes were read on `.eu` only | [findings-log/2026-10-13-area-e-perkey-deployments/FINDINGS.md] | #41 |
| Q — the `appVersion` body gate — a second version axis our docs do not describe | 2026-10-13 | **Closed on the area's second close condition: recorded as community-reported-and-unverifiable, with the reason.** The two axes are now documented together in `docs/03` §3a. **Mechanism confirmed in code**: `appVersion` is a **body** field, at `CarlosJPV/carelink-cumulus-bridge src/carelink/cumulus.ts:146` @ `0180b89` (SOURCE-OBSERVED). **Boundary values not confirmed and not confirmable here** — a body field needs a POST, `AGENTS.md` §11 permits no vendor POST beyond the two already-pinned public-`client_id` requests, and the author's probe *outputs* are gitignored (`.gitignore:12` resolves exactly), so **no pin is possible either** — the claim is unpinned by necessity, loudly. **The finding the area did not ask for:** for the `X.Y` forms the discovery axis has been probed at, the two constraints **intersect in exactly `{3.7, 3.8}`** (`3.7.0`/`3.8.0` clear the body gate but are **unobserved** on the discovery path — no `X.Y.Z` cell was ever probed), and the readable client feeds **one constant** (`'3.8'`, `cumulus.ts:31`) into **both** axes — correct only because `3.8` is in that window, so raising it to `3.9` satisfies the body gate forever and breaks the discovery axis silently. **Zero drift**: all four subject files byte-identical between pinned commit and branch head (blob SHAs), so every `file:line` resolves identically in either revision. **⚠ Correction:** the area's *"corroborated by a xDrip maintainer on PR #4711"* is **withdrawn** — that PR's three comments are the table (**by the same author as the README that repeats it**), a question, and an approval that does not retest it, so it is **one source stated twice**. **21 requests against a cap of 20** — the overrun is **one** request, because `probe-followup.sh` sets `SEQ=18` rather than reading the ledger and was run twice, re-issuing request 19; **no ledger row was deleted to hide it**. **The cap was restated to 21 by owner authorisation on 2026-10-13, after the pass**, so the log's accounting line reads `21 of a 21 cap` with the declared 20 kept readable in its `## Correction (2026-10-13)`. 0 requests to any Medtronic host, by design. Spacing floor **2.765 s** (kernel body-mtime oracle, 18 measurable gaps, 0 under 2.5 s; harness series disagrees at 2.014 s with 3 impossible negative durations — no cause asserted). **Not verified:** the xDrip `CareLinkClient.java:664` half — the file is not at the package root, and that is **this pass's path-reconstruction error**, not a broken citation. Successor: dated addendum to area S (what *independently corroborated* requires) | [findings-log/2026-10-13-area-q-appversion-axis/FINDINGS.md] | #43 |
| L — recovery of the retired `ipro/hcp` JSF surface, and the census under it | 2026-10-15 | ⚠ **SUPERSEDED IN PART by the 2026-10-15 continuation below — the first pass's "negative seven times" counted 9 first-read crawls; the completed census reads "absent from 65 of the 84", and the family has dates in 2017, 2019, 2020 and 2021 that this row predates.** First pass alone: **Positive twice, negative seven times, and the 2022 end is now a capture rather than an absence — which refutes the "bounded 2020 deployment" reading this area carried.** **40 of a 40 cap**, GET only, **`index.commoncrawl.org` alone, zero requests to any Medtronic host**, ≥ 3.5 s inside `flock`, measured `t_sent` floor **4.272 s** over 39 gaps (0 under 3.5 s, 0 under the `>=2 s` floor, 0 negative durations; kernel-mtime oracle 4.035 s). **13 crawls, every cell classified** under the counting rule — a cell reads as an absence only if some row for that crawl answered `200`, and a failure is labelled a failure: **9 records / 3 readable absences / 1 indeterminate**, with **15 of 40 rows failures** (502 ×10, 504 ×3, 400 ×2 — 38%) and **12 retries, each a request and each with a row**. **New:** `CC-MAIN-2014-15` holds **four** `/ipro/hcp/login.jsf` captures, all April 2014, all **200** (2014-04-17 / 04-23 / 04-24 ×2) — the densest cell in the corpus and the only one with repeated captures of one path on one crawl; `CC-MAIN-2022-27` holds `/ipro/hcp/index.jsp` @ **2022-07-03** **200**, **past** the 2022-05-13 archive end and past `CC-MAIN-2022-21` (window 2022-05-16 → 2022-05-29), the crawl the old reading rested on. **The disputed `CC-MAIN-2022-05` cell is settled:** control 504 → **200 / 5 records** → `minimed.eu` **404** immediately after, in one pass — a readable absence; **both prior readings stand unretracted** (the 7crawl Correction records that *its own* re-issued controls 504'd; #104 ran a control but sent no probe). Host-scope cells on `-2013-20` and `-2021-04` promoted to readable absences, discharging `early-crawl-reissue:107-111`. **The negative:** in **7 of the 9** crawls **first read** it did not appear at all — **8 of 9 would be wrong**, because two of the eight classified cells *do* carry members; over classified cells only it is **6 of 8**, the indeterminate cell being the whole difference. **`CC-MAIN-2014-23` is indeterminate** — four control rows, two control hosts, no `200` — and a third failure shape joins 502/504/503: a Python `400` carrying `ConnectionResetError` **and** one carrying `RemoteDisconnected`. **⚠ This pass retracted its own denominator, and its first explanation of that retraction was half wrong:** comparing dashed timestamps against a dashless bound made **two opposite** errors — `-` `0x2D` sorts below both `0` `0x30` and `2` `0x32`, so it dropped the 2 crawls of 2013 *and* wrongly included all 5 post-window 2022 crawls, 84 − 2 + 5 = **87** where the answer is **84**, reproducing `area-l-ipro-hcp:313-317` exactly. Comparing `YYYY-MM-DD` on both sides gives the same 84, so full timestamp precision is not required and what is forbidden is comparing two different string shapes. `AGENTS.md` §6 item 3, caught only by re-derivation; no probe, cell or verdict was affected. **`CC-MAIN-2022-27` is outside the window** (2022-06-24 → 2022-07-07): 9 crawls first-read, **8 in window** — and it is *precisely because* it sits after the window that no in-window 2022 crawl had carried the family. **Not claimed:** "absent from Common Crawl" — **64 of the 84** in-window crawls remain unread. A tenth selection, `CC-MAIN-2018-05`, was **never queued** (no `q-*.tsv` line, no row, no header); what the cap blocked was the **retry of seq 40**, whose `502` wanted a re-issue. Successors S-L1 (`cluster.idx` served-ness), S-L2 (the remaining census) and S-L3 (a denominator check) are dated addenda above | [findings-log/2026-10-14-pool-l-ipro-hcp-census/FINDINGS.md] | #126 |
| P — recover the request schema from the vendor's own app, statically | 2026-10-13 | **Partial positive, asks (a) and (b); documented negative on the validation-config field set.** Static pass over the hash-pinned patient bundle `0fb4fbd4…` (3,417,255 B), both portal bundles (`2a7fa8e7…` / `a054555a…`) and its 211 lazy chunks, **0 requests**: (a) per-entry logbook submission payload recovered in lazy chunk `k-9799-ae484032a07c9d4f-js.b` — `entryTs`, `type`, `id`, `comment`, `sensorInsertionInfo { sensorLocation, otherSensorLocation, timeCapUnscrewed }`, `removalInfo { sensorLocation, otherSensorLocation, removalType, removalReason, removalDescription }`, plus `physicalDisturbanceInfo`, `medicationInfo`, `adhesiveAndTapeInfo`, dynamic `attributes`; **casing correction `timecapUnscrewed` → `timeCapUnscrewed`**, and `sensorInsertionLocation` is a form-control, serialized as `sensorInsertionInfo.sensorLocation`. (b) `deviceFamily` routing-discriminator casing = client enum `{ BLE, BLE_X, SIMPLERA, SIMPLERA_X, GUARDIAN }` (bundle module 45559 / byte 1,723,245, compared at byte 2,964,121) — candidates for area R, still client-side. (c) **negative**: `system.logbook.entry.validation.config` occurs only as a route literal (offsets 2,768,979 / 2,769,017) and once in the patient config-key registry (`D.logbookConfiguration`, offset 2,190,314; selector `yt` at 96,883), with no field set. `alarmCode` occurs 0 times in patient + portals + 211 chunks. Compensating: NGP `lastAlarm.code` is a **number** on the wire (chunk byte 76,314 / 87,560), settling the shape half of `docs/10` row 39. Prior negative `findings-log/2026-10-13-area-p-static-schema-recovery/FINDINGS.md` preserved as pass 1 | [findings-log/2026-10-13-area-p-static-schema/FINDINGS.md] | #80 |
| F — what the timeline and dialog-lite gateways actually are | 2026-10-14 | **Closed NEGATIVE on the letter's own condition — no caller named, because none exists in the corpus, and no third-party client can reach either service by GET.** The caller half is a **structural** negative, not an absence of evidence: both portal builds were re-fetched on their content-hashed asset names and **reproduce their pinned anchors in full** (`2a7fa8e7af519c2b…` 3 397 615 B; `a054555a0f22176e…` 3 410 666 B), and in **both** bodies `patient-timeline`, `dialog-lite`, `app-patient-timeline`, `patientTimeline`, both `personal.patient.timeline.*` spellings, `execute-api`, `prodous`, `/patient/`, `clcloud`, `carelink.minimed` and **all five 10-character gateway ids** are **0** — while **`personal.` is 4 hits and not one is a key of the 69-name patient document** (`hcp/patients` 42, `hcp/configuration/public/` 15). **Neither build reads the patient configuration document at all**, so the pointer is unreachable from that code and no server-side proxy can exist there to follow it; that also settles the letter's "look for a proxy in the portal bundle" reading. **The `BLOCK 7` cells that had never run ran and are negative: 11 of 11 `patient-timeline` cells answer `403` `MissingAuthenticationTokenException`, 42 B, one digest `f249b63cb2fcb66b47e86f906c98f8fd912e82dd035b4e53d7e72fc1960cfd16` — which reproduces this repo's published `f249b63cb2fc` IN FULL — with the certainly-absent control byte-identical to every plausible path on all three deployments, so under Oracle A there is **no matching GET route**. Zero 404s in 17 requests, so that clause is observed on this family directly rather than by analogy from `clcloud.*`. `dialog-lite` 500s on all 4 cells with one body digest (`660f19c0…`, 36 B, **new** — the 2026-10-10 pass recorded the size and no digest) and the certainly-absent control is byte-identical to the published root on **both** regions, so **the 500 cannot discriminate the path**: it is the catch-all's signature. Zero of 15 gateway responses carry `Access-Control-*` and the header set is still the same six keys, so "neither is browser-callable" is **re-observed, not re-derived**. **Most reusable number:** `timeline` scores **196** (66+126+4, 74 signatures) against `patient-timeline`'s **0**, and all 196 are GSAP / Pusher internals, Medtronic's own snapshot-timelines **report** service, two leaked-password words, or one analytics label — `docs/09` §5's false-positive class quantified on the exact token this area hunts; a right-context census pattern returns **189** and that figure is a defect of the pattern, not a count. Counting **per build**, as `grep-out.txt` does: the `m2m` hit the letter proposed is **1 in each build** (2 across both) and falls in the **middle** of `cum2me`, inside a leaked-password list; `baseUrl` is **2 in each build** (4 across both), every one an embedded Pusher SDK. **17 of a 40 cap**, GET only, 7 hosts, ≥2.5 s same-host, **controls first on every host**, no POST, no token exchange, no authentication. Spacing floor **2.239 s** on the `t_sent` series (1 of 10 gaps under 2.5 s, **0** under the ≥2 s floor) with **one negative duration** (seq 9, −552 ms — the known corrupt-`t0` class, **no cause asserted**); the kernel body-mtime oracle reads **2.866 s with 0 sub-2.5 s gaps**, so no gap was actually short, and that oracle is **not re-derivable from a clean clone**. ⚠ **NOT closed, and this row does not claim it:** the **three readings of the 403s** (no routes / other verbs only / the live stage is not `prod`) need an authentication attempt, excluded by `AGENTS.md` §8/§11 — four more cells went into that dead end and did not move it, and `docs/10` §1 carries the row unchanged. Also unchanged: *why* `dialog-lite` raises, and whether the raw `…timeline.config.host` value is publishable — **a disclosure judgement for a maintainer holding the value, not pre-committed here**. **Scope limit:** three builds exist and only the **patient** build has ever named the timeline at all (there every hit is an Angular component selector; area V, cited not reproduced, since `carelink.minimed.eu` is outside the claim's host set), so the negative's scope is *no web caller in any of the three builds this repo has read* (**INFERRED**, a corpus claim, not a claim about every client). **Pinned:** the EU `keys | length` = 69 assertion, **zero extra vendor requests**, completing the third copy. **Not pinned:** the gateway cells — the `execute-api.*` hosts are in no suite and adding them would widen the drift sweep's vendor budget from a research pass. Successors: the **portal lazy-chunk corpus** (224 chunks, never swept for these tokens) and the new pin's stated limit (**count ≠ set**) | [findings-log/2026-10-14-pool-f-timeline-caller/FINDINGS.md] | #123 |
| R — reconcile the `deviceFamily` correction against the client consensus | 2026-10-14 | **Negative, on the area's second close condition: the value's casing stays UNOBSERVED, and `docs/05` now says so with the reason.** **0 requests of a 0 cap** — no vendor host was touched and no request of any kind was made, because a zero-request pass cannot have an oracle and this one did not manufacture one. Three findings, and the second is the one that mattered: (1) **The reconciled candidate set is 21 strings under a counting rule stated before the number** (three admitted sources hold 27 between them; the difference of **6** is duplicate **occurrences** across **5** distinct shared tokens — `SIMPLERA` is in all three sources — and the sum is printed beside the union so it cannot be mistaken for it). Every member is *extracted from a committed artefact at a named `file:line`*, so the denominator is re-derivable from a clean clone and an anchor that stops resolving exits non-zero. ⚠ **Unpinned, stated rather than left to be discovered:** the suite guards only the **map axis** — `regression/hurl/05-public-config.check.sh` pins `family count is 16`, which this pass independently re-derived — while **nothing pins the union 21, the sum 27, or the `S-CLIENT-DTO` exclusion**. A pin was considered and declined: a new `check` site moves the static count and every site that states it, and `docs/09` §4 records that widening a gate pattern in the same PR the gate passed is a maintainer decision. The gap is the re-derivation script, not a pin. (2) **One of the three candidate vocabularies the area inherited fails the provenance bar the pass sets for itself** — the third-party set `GUARDIAN`/`NGP`/`CGM`/`CC` is recorded at `findings-log/probe-2026-10-08/APP-EMULATION-RESEARCH.md:384-385`, inside a section headed at **`:349`** — *"Round 3 — the full `RecentData` payload schema (from xDrip's message classes)"* — which names **no `file:line` and no named commit**, so `CGM` and `CC` are **not admitted** and the union is **21, not 23**; the repair is one cite, since the 2026-10-11 pass read xDrip at `366c97a8`. (3) **The three vocabularies are not one vocabulary with disagreements** — the 16 map tokens are a *published identifier axis*, the client's 5 enum + `NGP` a *prefix-matched routing classification*, and the third-party four a *product-role DTO enum*; measured overlaps are `{SIMPLERA}`, **none**, and `{GUARDIAN}` respectively, so under the client's five `startsWith` tests `CGM`/`CC` match nothing and under the third-party four `BLE`/`SIMPLERA` match nothing (INFERRED, assumptions stated). **The audit re-counted every surviving `deviceFamily` claim against `AGENTS.md` §2.1 and one was deleted outright**: `docs/05`'s "appears as a call-site field name in the lazy-chunk corpus — independent corroboration of the field name" rested on a source that records that token as **0** across the 224 chunks in its own measure table, attributes its real evidence to a different artefact with no `file:line` and no digest, and whose 224 chunk bodies are **not committed** (independent count **0** — `AGENTS.md` §1 deletes the claim, §2.1 deletes the word). Two more re-labelled: `docs/05`'s "the vendor's bundles do not contain" is **false** (the patient lazy chunk carries `medicalDeviceFamily` at byte 83,893), and `docs/10` row 37's `(GUARDIAN, MINIMED, PARADIGM)` loses **`MINIMED`/`PARADIGM`** — ⚠ **corrected 2026-10-15: the count published as their evidence was false.** The row claimed they had one uncited log line plus the row quoting it; `git grep -w` at base `7d915b8` shows **three** files carrying each token as a claimed value and a **fourth** carrying `PARADIGM` as an era label — and moves from OBSERVED to **SOURCE-OBSERVED**, since no client read here is a live response. `GUARDIAN` survives, sourceable twice. **What would change the verdict:** one authenticated `GET /patient/monitor/data`, key-names-only, value verbatim, matched against four axes (client comparison set, model code, display name, 16 map tokens); **a value matching none of the four is itself the finding**. Two successors filed under the area: read-side echo casing, and whether the `_X` suffixes mean anything | [findings-log/2026-10-14-pool-r-devicefamily-casing/FINDINGS.md] | #124 |
| K — The chunk corpus, for real this time | 2026-10-16 | **Negative on nothing, positive on completion.** Control-flow mining complete: both clinic (225) and patient (211) lazy-chunk corpora swept clean of discovery-key tokens (`baseUrlPde`, `/connect/pde`, `discover/android`, `clcloud`, `api/carepartner`, `system.gc.gz.transition.flags` leaves all 0); `system.logbook.entry.validation.config` recovered in lazy chunk `9481.6977c1a7bd7461f8` (module 79481), structure recorded as `types`/`sensorLocations.options`/`freeText`/`doseUnits.options`/`questions` with values token-gated; cross-client differential declined as not meaningful (5 clinic vs 144 patient unresolved call-site shapes, compared across constant-table vs inlined-routing builds). 0 of a 0 cap — closing on existing committed evidence from issues #56, #78, #103, #121. Successor: the 15 `hcp/configuration/public/*` keys, filed as a docs/10 §1 open question (no new letter can be minted — A–Z all in use). | [findings-log/2026-10-16-k-chunk-corpus/FINDINGS.md] | #140 |
| AA — does the `android/<app-version>` axis gate anything on `.com` and `-trials`, or only on `.eu`? | 2026-10-17 | **Positive, on both hosts, and the area's gate-versus-echo framing is withdrawn as the wrong pair of terms.** The tail is **both** echoed and selective at once. **OBSERVED, 20 of 20 requests, GET only, measured same-host floor 3.304 s** (9 gaps/host, 0 under 2.5 s, controls first per host, `v99` absent -> 403 at `f249b63cb2fc…` and `v11` served -> 200 on both). **No allow-list anywhere**: all 14 `200` bodies echo the requested tail exactly once into `"config"`, and a fabricated tail `android/absent-probe-871` was served verbatim at 3 cells — never 400/404. **At base `v13` on both `.com` and `-trials` the tail gates**: 4 tails select **3** documents, and `3.6`->`3.9` moves advertised `baseUrlCumulus` base (`v13`->`v2`), `baseUrlCareLink` (`v2`->`v1`), `CP[]` length (3->2), country count (109->99 on `.com`, 109->76 on `-trials`) and the SSO config file family: `oauth20_sso_carepartner_*_v6.json` on the 3.5/3.6 class, against `sso_cp_us_v6.json` on `-trials` and both `sso_cp_us_v6.json` + `eu_sso_cp_eu_v6.json` on `.com` for the 3.9 class. The `3.5`/`3.6` documents are byte-identical **across** both hosts; the `3.9`-class document is not, which corrects `docs/00`'s "every cell from 3.9 upward is byte-identical" to *within a host*. **At `-trials` base `v6` the tail gates nothing** — 4 tails including the fabricated one collapse to **one** canonical digest (n=4), re-deriving the digest the 2026-10-17 matrix pass recorded there. **The `v6` 403 split reads as a base-axis effect, not an app-version effect (INFERRED; the refutations are OBSERVED)** — same host, same tail `3.6`, base `v11` -> 200 — but whether `v6` is unrouted on `.com` because of the version segment or the route family is **not established and no choice is made**. **Deviation, disclosed:** claim #151 named `carelink.minimed.com`/`carelink-trials.minimed.com`; the pass sent `clcloud.*`, the host family the route is published on — **the claim's host list was wrong**; it answers the area as posed and does **not** speak to `carelink.*`. **Premise checked:** the closed row on "bare `connect/carepartner/` prefixes dead" probed *prefix parents*, not this routed leaf — **no contradiction**. **No pin added** — a 4-cell pin in `05-public-config` costs 4 requests on **every PR gate** *and* 4 per weekly sweep, and it would not catch the change that matters (the `3.6`-class document departing). **Measure**; counting rule in the log §7. **One source** — no strength word used (`§2.1`). Lookup-vs-threshold **not separable** from 4 tails; carried to **AE** | [findings-log/2026-10-17-area-aa-appversion-axis/FINDINGS.md] | #155 |
| AF — can the findings-log census be made self-deriving, so no lane restates it by hand? | 2026-11-10 | **Positive — the check exists, runs on every gate, and verifies anchors against the tree rather than trusting them.** `scripts/research-checks.py:455 check_ledger_census()` derives the population with the census's own counting rule (`git ls-files 'findings-log/*/results.jsonl'`) and, for every live prose statement of the form "N committed ledgers" in `README.md` and `docs/*.md`, requires a commit anchor **in the same paragraph** that resolves *and whose tree really held that number* (`git ls-tree`) — so the three failure shapes are all caught: no anchor (the bare figure, false one merge later by construction), an anchor that does not resolve, and an anchor whose tree held a different count (the mis-transcribed-reading class). **`docs/` and `README.md` FAIL; `findings-log/` WARNS only**, because that tree is append-only under `AGENTS.md` §3 and a check that failed there would trap a lane between two rules. **The area's close condition is met twice over:** no bare population figure survives in `docs/` without a commit it is true at, *and* the census is reported as derived command output beside the figures. **Adversarial history is the reusable half:** the first check passed every test it was given and was still fooled by two shapes nobody examined — a hard-wrapped figure (`docs/11` is wrapped at ~80 cols, so end-of-line is the *normal* shape) and a blockquote, which v1 skipped as "quoted history" while the house form for a new census figure **is** a dated correction blockquote; the blockquote fix then opened a markdown lazy-continuation bypass. All closed — **the shape matrix lives in `a37f4df`'s commit message** (`git log --format=%B a37f4df`: "Verified against a 12-shape matrix …" and "Verified 12/12 on the shapes that matter …"), while the docstring records the three *failure* shapes instead; this row's first draft cited the docstring and a fresh-context verifier correctly caught the mismatch. **A check authored by the mind that wrote the prose it polices shares that mind's blind spots** — the argument for the fresh-context verifier applied to tooling. **One gap that was open is now closed:** `a37f4df`'s commit message records a residual (a table row inside a blockquote still over-reporting); the round-3 filter closes it, **verified by planting** on 2026-11-10 — two blockquoted table-row shapes leave the check silent while the bare-figure control fails at exit 1. The docstring's "blockquotes … are excluded" sentence is stale against the implementation; it is named here and deliberately not edited, because this is a `docs/` bookkeeping PR and touching the check would be scope creep. **0 of a 0 cap, 0 requests**, static over the working tree. **Row written 2026-11-10, two days after the remedy shipped in `a37f4df` (#159) with no Closed-table row** — the stale-claim failure arriving on the page itself | [findings-log/2026-11-08-area-af-census-self-deriving/FINDINGS.md] | #159, closed #160 |
| AD — can the committed `cluster.idx` locate converge, and what does the `minimed.eu` family interval contain? | 2026-11-10 | **Closed: positive on convergence, negative on the absence proof — and the second is the finding.** The seed fix worked exactly as the area predicted: `servedness.py derive` recovers `f0` from the 2026-10-18 pass's own committed pages at **zero requests** (`CC-MAIN-2022-27` bracket `(66 372 199, 95 363 994)` = `(0.43182, 0.62044)` → `f0 = 0.52613`; `CC-MAIN-2024-42` `(52 641 478, 74 767 913)` → `0.52477`), and both controls then reached a terminal state in **5 and 4 pages of a 10-page budget** where `f0 = 0.85` could not converge in 3 — so the area's `≥10 pages` ceiling was right to set and **did not bind** (5, 4, 5 used). **Then the gate failed for a real reason: `CTRL_A` came back `FAMILY_ABSENT` where area L's CDX record has 9 records.** The cause is structural and now **OBSERVED**: `cluster.idx` carries one line per CDX **block**, keyed by the block's **first** SURT key plus its gz file, offset and byte length (20 190 five-column lines), so a block key bounds a byte **range**, not one URL. Two adjacent block keys straddling the interval prove the interval is **inside** that block — which is where a present family lives. Reading the block keyed `eu,mini-parfemy)` returned **3000 records, 9 of them `eu,minimed,carelink)`, incl. `/ipro/hcp/index.jsp`** — the key-only `FAMILY_ABSENT` was **false**, and the control gate correctly withheld every family claim. **The presence half is unaffected.** The repair publishes an absence only after the one block that must contain the family is read and record-bracketed; `verify-absence.py` re-derives that at 0 requests. **Verdicts: `CC-MAIN-2014-23` FAMILY_ABSENT** (0 family records in `cdx-00236.gz`, neighbours `eu,minimath)/` → `eu,minimini)/` adjacent — a statement about the crawl's keyspace, stronger than a CDX `404`, and it **agrees with** area L/M's `404` on the same crawl by a different surface; one source), `CC-MAIN-2024-42` **FAMILY_ABSENT**, `CC-MAIN-2022-27` **FAMILY_PRESENT**. **32 of a 50 cap**, GET only, `data.commoncrawl.org` (25) + `index.commoncrawl.org` (7), **0 to any Medtronic host**, every bulk read ranged, `t_sent` floor **3.534 s** (30 gaps, 0 under 3.5 s, 0 with `t_done` before `t_sent`). ⚠ The `index.commoncrawl.org` CDX endpoint answered **`504` on 6 of 6** attempts and discharges nothing. ⚠ **A synthetic keyspace cannot falsify this defect** — it is keyed per URL, so it satisfies the very premise the absence proof rests on. | [findings-log/2026-11-10-area-ad-cluster-idx-locate/FINDINGS.md] | #164 |
| S-L1 — the `cluster.idx`-level "is this crawl served at all" instrument, and the verdict on `CC-MAIN-2014-23` | 2026-10-19 | **Closed on its close condition, and the target retired on the SERVED side.** The instrument is committed (`servedness.py`, `pass`/`classify`/`selftest`) and answers served/unserved for any named crawl in **one ranged read**, classified correctly on both controls (`CC-MAIN-2022-27` and `CC-MAIN-2024-42` both **SERVED**) against the absent-id oracle (`CC-MAIN-9999-99` → `404 NoSuchKey`). **`CC-MAIN-2014-23` is SERVED** — `206`, `Content-Range: bytes 0-8191/153 902 243` — and its `minimed.eu` `404` now sits behind a **`200`** control **on that same crawl** (**1 785 B** of `google.com` records), so the standing **indeterminate cell retires as served-but-empty, NOT as "unservable"**; `AGENTS.md` §7 records `index.commoncrawl.org` TLS-dropping from some hosts, so a connection-level failure is a statement about *this box* and discharges nothing. **15 of a 15 cap**, GET only, `data.commoncrawl.org` (11) + `index.commoncrawl.org` (4), **0 to any Medtronic host**, `t_sent` floor **3.537 s** (0 gaps under 3.5 s), **0 retries** at `E[N]` 1.00. **The locate half is the recorded negative: `UNCONVERGED` on both controls** at a 3-page budget, so the control gate withheld every family verdict and the target's locate never ran — `UNCONVERGED` is not a negative. ⚠ **Corrects claim #152's own descriptor**: the readable-absence control is **`CC-MAIN-2024-42`** (area M row 25 `200` / row 45 `404`), **not** `CC-MAIN-2024-22`, whose S-L2 row 45 is a **`200`** with 13 records — a positive-adjacent crawl. Successor: **AD**, the locate with a seed derived from the head read (**0 requests** once the instrument exists). | [findings-log/2026-10-18-sl1-cluster-servedness/FINDINGS.md] | #152 |
| AE — is the `android/<app-version>` tail a lookup table, or a threshold? | 2026-11-10 | **Closed POSITIVE: it is a table keyed on the string, not a threshold — and the discriminator is the ORDER of the documents along the ladder, not the status line and not the document count.** **OBSERVED, 18 of a 20 cap** (2 unspent, GET only, no failures, no retries), controls **first** on each host — `v99` absent -> `403` at the corpus no-route digest `f249b63cb2fc…` on both, `v11` served -> `200` on both — measured same-host floor **3.427 s** over **16** gaps, **0** under 2.5 s. Seven tails strictly inside `(3.6,3.9)` at base `v13` on **both** hosts produce one class sequence, identical on `.com` and `-trials`: `3.61`->L, `3.65`->L, `3.7`->**C**, `3.75`->L, `3.8`->**C**, `3.85`->L, `3.89`->L, where **C** is the `v13`/carelink-v2/CP-3/109-country document (20256 B) and **L** the `v2`/v1/CP-2 one (99 countries on `.com`, 76 on `-trials`). **A threshold is a monotone step function, and a monotone step function that leaves the legacy branch at `3.65`->`3.7` cannot return to it at `3.75` — this sequence returns twice, so no MONOTONE threshold over the numeric value can produce these cells (INFERRED; the sequence it refutes is OBSERVED).** ⚠ **Bound corrected before merge, from a verifier finding:** a *union of disjoint intervals* (`[3.7,3.71) ∪ [3.8,3.81)`) is a step function of the numeric value, is not monotone, and fits all seven cells — so the refuted class is **monotone / single-boundary** thresholds, not every numeric rule; what survives is a string-keyed table **or** a non-monotone interval set, and these cells do not separate them. The current-generation entries among the strings tested are **`{3.6,3.7,3.8}`** — the row `docs/03` §3 carried for `.eu` all along, which retires the generation-step reading AA's two-endpoint sample made possible. **The echo trap held and was defeated:** all 16 `200` bodies echo the requested tail exactly once (`echo_n=1`) and the status is a constant `200` across the whole ladder, so **nothing here is readable from a status code** — the discriminator is the tail-erased digest, computed at send time on the transient body, and no raw body is committed. `3.7` and `3.8` each re-derive AA's `3.6` digest `7ad212402d7f`; the other five re-derive AA's `3.9` digests `7ac09335c7e4` / `9962b3db79b1` (OBSERVED; a **re-derivation — one source**, `§2.1`, no strength word). **A negative stated as one: the ladder found TWO classes, both already known, and NO fourth document** — the verdict rests on ordering alone, and a reader should hold exactly that. **Not measured:** membership across string forms (`3.60`, `3.700`, `3.6.0` — unobserved on this path) and completeness above `3.9`; carried to the AE successor addendum. Truncation to one decimal **is excluded** by the cells themselves (`3.75`/`3.85` -> legacy while `3.7`/`3.8` -> current). **No pin added** — the tempting `3.75`/`3.8` pair would cost 2 requests on every PR gate *and* per weekly sweep while firing on the wrong change; the change that matters is the `3.6`-class entry departing. `docs/03` §3b.5 carries the synthesis | [findings-log/2026-11-10-area-ae-appversion-tail/FINDINGS.md] | #161 |
| AH — do the `android/4.x` discovery cells still serve cumulus v2, and is the Instinct track still reachable? | 2026-11-10 | **Closed: the OBSERVATION holds and the READING does not — and the control, not the candidates, is what decides it.** **The fallback finding comes first because it inverts the question.** The certainly-absent control `android/zz-absent-8713` and a tail above every string this axis has ever served (`99.99`, against a recorded maximum of `12.0`) both answered **`200`** and returned **the same document as all four 4.x cells** — after the echoed tail is replaced with a fixed marker, all six bodies are `cmp`-identical per host (18 104 B on `.com`, 16 368 B on `-trials`, **zero byte delta**). So **`baseUrlCumulus` `/connect/carepartner/v2` is the DEFAULT document, not a version selection**, and *"the 4.x cells return cumulus v2"* carries no more information than *"4.x is not in the table"*. **Only two tails were keyed: `3.4` → cumulus `v11`, `CP[]` 3 with **CLINICAL**, `baseUrlPde` `v2`, 109 countries; `3.6` → cumulus `v13`, `CP[]` 3 with CLINICAL, `baseUrlPde` `v3`, 109 countries** — both byte-identical across the two hosts, and `3.6` re-derives area AE's `7ad212402d7f…` exactly (the same one source). The fallback document is host-specific: 99 countries with an EU SSO entry on `.com`, 76 with a US-only entry on `-trials`. **The spike's Instinct INFERENCE is WITHDRAWN, by this pass, dated 2026-11-10** — `findings-log/cumulus-v2-spike.md:16` argued *"the cumulus-v2 shape may be the transport the Instinct-era Cumulus API rides on"* from the 4.x cells' v2 selection, and that step takes a property **every string** has as evidence about **one string**. The spike file is superseded, **not edited** (append-only). The hypothesis is **not refuted**: it now rests on the xDrip #4318 report alone, which is where it should have been recorded. The same reasoning supersedes the 2026-08-05 note that `4.1` "confirms 4.x is a distinct legacy product track" — **4.x is indistinguishable from a tail the server does not know.** **Two `docs/03` claims refuted and corrected in place:** `docs/03:164`'s *"`Auth0SSOConfiguration` key now exists on every version 3.4 → 5.0"* — measured **present on `3.6` only**, absent on `3.4`/`4.0`/`4.1`/`4.2`/`5.0` and on both fabricated tails, by CP-entry key membership rather than substring; and `docs/03:156`'s grouping of `3.4` with the v2 cells, which its own source (`PROBE-FINDINGS:63`, "3.3, 3.4 → v11, 3 regions") always contradicted. Consequence for the ADR 0002 guard: the `??` fallback has nothing to fall back to on those five cells, so the described failure mode cannot run there — the guard's inertness is **unscoped, not known**, and the five unmeasured tails (`3.5`, `3.7`, `3.8`, `3.9`, `3.10`) are carried to **AM**. **16 of a 20 cap**, GET only, `sleep 2.5` inside the per-host `flock`, **≥ 2.5 s between requests to the same host**, controls first per host, **0 failures, 0 retries**; 4 held back and unspent. The cap was never revised: 12 for the sweep + 2 for the `docs/03:164` lower bound + 2 for the fallback confirmation, both addenda recorded in `probe.sh` **before** sending. Measured same-host floor **2.962 s** (`.com`) / **2.986 s** (`-trials`) by kernel body-mtime, **0 gaps under 2.5 s on either host**; the ledger clock reads 2.399 s with **two negative durations** (seq 4, 5 — the known corrupt-`t0` class, **no cause asserted**). **No pin added** — a 4-cell pin costs 4 requests on every PR gate *and* per weekly sweep to guard a value that no client reads, since the fallback document is not a version selection. **One source** — no strength word used (`AGENTS.md` §2.1) | [findings-log/2026-11-10-area-ah-discovery-4x/FINDINGS.md] | #180 |
| BI — does the client pass a 13-character `SKU-` code to the device-table resolver, or the 8-character prefix? | 2026-12-05 | **Closed NEGATIVE on the hazard — the argument is the WHOLE wire value, not a truncated prefix.** Both builds re-asserted against AV's pinned digests (`2a7fa8e7…` / 3 397 615 B clinic, `a054555a…` / 3 410 666 B support) before any byte was read; `trace.py` exits 0. Module `1287` sits at byte 53 447 in both, its two `slice(0,8)` fallbacks at 55 805 / 55 902; its one `AI` caller passes `(Qe?.sensorModel ?? "").split(",")` at byte 3 296 604 → 3 296 556 (A) / 3 098 528 → 3 098 480 (B), with `deviceModel.split(",")` as `V`, straight from the patient object. Table source is `configState.deviceModelMapping` (byte 3 290 926 / 3 092 850). Truncation is a fallback *inside* `P` after a whole-key miss, never an argument; a second class `mapDeviceModelName` (def 3 127 967 / 2 929 810) does a whole-key `hasOwnProperty` lookup on wire `deviceModel` with no `slice`. Simulated `P`: `SKU-78960-01` → `Instinct™ Sensor`, `SKU-78954-01` → `Instinct™ Go` (whole), `SKU-7895` / `SKU-7896` / `SKU-78963-01` → *null*, `MMT-5100JC1` → `MMT-5100` via the 8-char fallback — in both builds, so nulls are lookup misses, not harness failures. **No rendered string claimed** (no authenticated render, no captured `sensorModel`); that the wire carries the whole key is INFERRED. ⚠ The claim's "13-character" premise is off by one: the literal is **12 bytes** (`SKU-` + 5 digits + `-01`); 12 > 8 either way. **0 of a 0 cap**, `results.jsonl` empty. Successor minted: **BQ** (comma-split item trimming). | [findings-log/2026-12-05-bi-sku-truncation/FINDINGS.md] | #263 |
| CJ — Does the 0.025 U grid and glucose coupling reproduce on a second, non-overlapping day? | 2026-12-15 | **PARTIAL REPRODUCIBILITY — grid reproduced, coupling reproduced in sign, ceiling did NOT reproduce.** On a second non-overlapping window (2026-12-14, 23.67 h, 153 `AUTO_BASAL_DELIVERY` markers, two identical fetches 41 s apart): every one of 153 amounts sits on the exact 0.025 U grid (max deviation 5.96e-9 U; 9 distinct values; median 0.2 U; sum 23.8 U), and glucose coupling is again positive under the 5-minute-grid rate metric (r = **+0.272** vs +0.317 on 2026-12-06; band medians <4.4: n=1 0.6, 4.4–6.1: n=45 1.2, 6.1–8.9: n=82 2.4, ≥8.9: n=25 2.4). **The ceiling did not reproduce:** `maxAutoBasalRate` was **2.4635 U/h** against 2.3859 U/h on 2026-12-06, with the per-marker amount distribution shifted up (median 0.15 → 0.2 U; grid-rate median 1.8 → 2.4 U/h) while the actual-time per-slot rate median stayed flat (1.824 → 1.776 U/h; p90 2.416 → 2.431 U/h). It also does **not** bound the per-slot amount on a ×12 basis: **17 of 153** markers at 0.225 U = **2.70 U/h** exceed 2.4635 U/h by **9.6 %**, so what the field bounds is unresolved (carried to CM). Gaps stay absent-not-zero (script buckets: 110 in 4.8–5.2 min — 38 of them exactly 5.000 — 18 in 5.2–10.2, 14 in 10.2–20.2, 8 in 20.2–60.2, 2 >60.2; max 81.3 min; ~54 % slot coverage). One source (owner's own authenticated fetch series); no strength word used. Successor minted as **CM** (what sets the ceiling, and what it bounds). **0 requests from this repo of a 0 cap** ⚠ **Correction appended 2026-12-15:** a third capture 27 minutes later found **149/149 common 5-minute slots with identical amounts** but a re-stamped `maxAutoBasalRate` (`2.4635 → 2.4489 U/h`), so the field is **fetch-time metadata**, not a per-slot historical value; “did not reproduce” refers to the values read at capture time, not to a day-by-day property. | [findings-log/2026-12-15-area-cj-second-day/FINDINGS.md] | #312 |
| BT — Does an absent sibling at depth 4 under `hcp/patients/otc-linking/code/` answer `404`, while the recorded `email/send` leaf still answers `405`? | 2026-12-15 | **Closed POSITIVE at depth 4 — absence is `404`, the leaf is `405 + Allow: POST, OPTIONS`, on both hosts.** 4 of a 4 cap, GET only, controls first in each host: `carelink.medtronic.eu` and `carelink-support.medtronic.com` each answered the fabricated sibling `zz-bt-absent-3141` at depth 4 with `404`, 0 B, no `Content-Type`, and the recorded leaf `otc-linking/code/email/send` with `405 + Allow: POST, OPTIONS`, 0 B. Same-run positive leaf against the absent sibling: `Allow` discriminates a registered route at depth 4; AQ's per-route reading is controlled at its own depth. Kernel body-mtime floor 2.813 s / 3.031 s per host; 0 gaps under 2.5 s. One source; no strength word used. Successor minted as **CT**. | [findings-log/2026-12-15-area-bt-depth4-absence/FINDINGS.md] | #324 |
| BG — Does the `/hcp` trailing-slash pair survive on a **deeper** `/hcp/<subtree>` path? | 2026-12-15 | **Closed NEGATIVE — all four deeper pairs are slash-insensitive (`404` vs `404`), so the root asymmetry is root-only so far.** 12 of a 12 cap, GET only: on `carelink.medtronic.eu` and `carelink-support.medtronic.com`, the controls passed first (`pow.crm.settings` + `X-System-ID: ProWeb` → 200, 96/97 B, digests `a977733a…`/`370e3bba…`; absent child → 404, 0 B), then `/hcp/user` vs `/hcp/user/` and `/hcp/clinics` vs `/hcp/clinics/` all answered `404`, 0 B, no `Content-Type` (4 hosts×pairs = 4 pairs, both hosts). The `/hcp` (200) vs `/hcp/` (404) asymmetry does not reproduce one segment inside these subtrees. Caveat stated: both subtrees are 404 everywhere, so a live deeper page is untested (successor **CU**). Kernel body-mtime floor 2.791 s / 2.854 s; 0 gaps under 2.5 s. One source; no strength word used. Successor minted as **CU**. | [findings-log/2026-12-15-area-bg-deeper-trailing-slash/FINDINGS.md] | #325 |
| BW — Does `Allow: POST, OPTIONS` reproduce on the third clinic host for AQ's POST-only literals? | 2026-12-15 | **Closed POSITIVE — the value is family-wide for the sampled literals across all three clinic hosts.** 12 of a 12 cap, empty-body `OPTIONS` only: on `carelink.medtronic.com`, `carelink.medtronic.eu` and `carelink-support.medtronic.com`, controls first, every one of 9 positive/subject cells (`getPatient`, `addPatient`, `linkPatient`) answered `200 + Allow: POST, OPTIONS`, 13 B, one digest `16f1efa415bfdd7a…`, and the fabricated absent child answered `404`, 0 B, no `Content-Type` on each host. AZ's single-literal result generalises to two more of AQ's POST-only literals; 14 other literals remain untested (successor **CV**). Kernel body-mtime floor 2.815 s / 2.856 s / 2.866 s; 0 gaps under 2.5 s. One source; no strength word used. Successor minted as **CV**. | [findings-log/2026-12-15-area-bw-options-third-host/FINDINGS.md] | #326 |
| CI — Does the wire-positive `bolusAmount` series agree with an independent delivery total for the same window? | 2026-12-15 | **Closed NEGATIVE — no agreement under either mapping: the CareLink Daily Report's Aggregated Auto Insulin total (33.682 U for 2026-12-14, snapshot end 21:37:47Z) is 53 % above the marker basal sum (22.0 U, 138 markers, 53.2 % slot coverage) and 15.4 % below marker basal + autocorrections (39.825 U).** Residual 11.682 U over 121.6 marker-less slots = 0.0961 U/slot = 1.153 U/h (1.18 U/h after the two USER_SUSPEND intervals) — within 2 % of the report's own 1.2 U/h basal rate; a held-rate model gives 35.53 U. INFERRED: the marker list is partial and missing slots carry delivery (not zero); the report aggregate cannot witness `bolusAmount` as a complete delivered-units series. Snapshot pinned at 21:37:47Z for 50+ min; full-day comparison carried to successor **CX**. 14 of a 20 cap; one source; no strength word. | [findings-log/2026-12-15-area-ci-report-total/FINDINGS.md] | #313 |
| CL — Does the direct `/patient/reports/generateReport` route accept the Cosmos DTO the pinned patient bundle actually builds — and is the `400 "Malformed JSON in request body"` a body-format fault or a route-level guard? | 2026-12-15 | **Closed POSITIVE on route acceptance — the earlier 400 was a body-format rejection, not a route-level guard.** A complete EU browser-shaped JSON body (all report days, period-B dates, 12 flags, `aggregatedCsvEnabled`, `clientTime` local offset, `Content-Type: application/json; charset=UTF-8`, `patientId` = `/patient/users/me` `id` string) with the bridge's own token returned **200** + report id; `reportStatus` went ready on poll 2; `reportCsv` returned 200 `application/csv` 30,089 B (1-day) / 61,012 B (2-day), three sections incl. Aggregated Auto Insulin Data. Field-level cause of the earlier 400 not isolated; bundle-literal `clientTime` shape untested → successor **CW**. 14 of a 20 cap; one source; no strength word. | [findings-log/2026-12-15-area-cl-report-route/FINDINGS.md] | #314 |
| CN — Do any of the non-INSTINCT entries in the committed `model-mapping/{US,GB,DE}` documents lack `features.dataCalendar` — and would the chunk's `shortName` or raw-code branch fire on them? | 2026-12-15 | **Closed POSITIVE — 125 of 194 entries per document lack `features.dataCalendar` and take the `shortName` branch; 4 are raw `DEFAULT` keys.** US 39,157 B `f0efac1d…` and GB 40,105 B `7f73c467…` re-fetched (2 of a 2 cap, body-mtime gap 2.79 s). Per document: `dataCalendar` 65, `shortName` 125, raw 4. INSTINCT 31 = 30 `dataCalendar` + 1 `shortName` (MMT-5420); non-INSTINCT 163 = 35 / 124 / 4. By category: PUMP 4/68/1, METER 0/28/1, StandaloneCGM 3/15/1, SENSOR 44/14/1, InsulinDelivery 14/0/0. The chunk's `shortName` fallback is the dominant branch for non-INSTINCT pumps/meters/CGMs; the eager path would yield `null` for those 125; the 4 `DEFAULT` placeholders would fall to raw code. Static census, no execution or live render; one source; no strength word → successor **CZ**. | [findings-log/2026-12-15-area-cn-model-mapping-full/FINDINGS.md] | #330 |
| CP — At base `v11` on `clcloud.minimed.com`, does any tail return the 109-country three-entry document, or is the whole `v11` base pinned to the 99-country legacy class? | 2026-12-15 | **Closed POSITIVE — the `.com v11` base is NOT pinned to legacy: tail `3.5` returns the 109-country 20,256 B document byte-identical to the recorded `v13 3.5` digest (`192c47c0…`), while `3.6`/`3.7`/`3.8`/`3.9` at the same base return the 99-country 18,105 B class.** 4 of a 4 cap, GET only, control first; body-mtime floor 3.24 s, 0 gaps under 2.5 s. Cells: `3.9` control 200 18,105 B 99 countries 2 CP; `3.5` 200 20,256 B 109 countries 3 CP sha `192c47c062d71c15…`; `3.7` 200 18,105 B 99/2; `3.8` 200 18,105 B 99/2. `v11` tail table on `.com` is non-monotone (`3.5`→109, `3.6`–`3.9`→99); one host, four tails only → successor **CY**. One source; no strength word. | [findings-log/2026-12-15-area-cp-v11-base/FINDINGS.md] | #329 |
| CT — Do the other deeply nested `hcp/patients/` leaves match the 404/405 split at their own depth — and is the `405 + Allow: POST, OPTIONS` value identical across them? | 2026-12-15 | **Closed PARTIAL — the depth-4 leaf `otc-linking/code/sms/send` matches 405+`Allow: POST, OPTIONS`, but the depth-2 literals answer 412 (header-gated), not 405.** 12 of a 14 cap, GET only, two hosts; body-mtime floors 2.79 s / 2.86 s, 0 gaps under 2.5 s. Per host, identical: `otc-linking/code/email/send` control 405 `POST, OPTIONS` 0 B; `otc-linking/code/sms/send` **405 `POST, OPTIONS` 0 B**; `otc-linking/allowed` **412** 0 B; `care-partner/search` **412** 0 B; depth-4 and depth-2 fabricated absence controls both **404** 0 B; no `Content-Type` on 404/412/405. So the split is per route family (405 send leaves vs 412 header-gated depth-2 leaves), not a uniform nested-literal class. One source; no strength word → successor **DA**. | [findings-log/2026-12-15-area-ct-nested-leaves/FINDINGS.md] | #335 |
| CU — On a `/hcp/` subtree that actually answers a page, does the bare-vs-slashed pair disagree — and is the root-only asymmetry a property of the `/hcp` selector itself? | 2026-12-15 | **Closed NEGATIVE for a deeper live page: `pow.crm.settings` bare and slashed are both 200 with the same bytes and digest on both hosts** (96 B `a977733a…` `.eu`; 97 B `370e3bba…` support; `application/octet-stream`). The `/hcp` root asymmetry (`/hcp` 200 vs `/hcp/` 404) does not recur on the live deeper page; it remains a property of the `/hcp` selector. 12 of a 14 cap, GET only, body-mtime floors 2.79 s / 2.91 s, 0 gaps under 2.5 s. `cua.crm.settings` and `logbook.supported.entry.types` answered **412** anonymously on both forms and both hosts (their recorded 200s needed `X-System-ID: ProWeb`; the probe's bare-200 control label was wrong and is corrected in the log). No header sent → header-present deeper pairs to successor **DB**. One source; no strength word. | [findings-log/2026-12-15-area-cu-live-slash/FINDINGS.md] | #336 |
| CV — Do the remaining 14 AQ POST-only `hcp/patients/` literals answer `200 + Allow: POST, OPTIONS`, 13 B, the same digest across the three hosts — and does `carelinkhp` carry the same digest? | 2026-12-15 | **Closed POSITIVE — 56 of 56 cells: `200` / 13 B / `POST, OPTIONS` / one digest.** All 14 remaining literals answered on all four hosts with body sha256 `16f1efa415bfdd7a…` and 0 split cells; `carelinkhp` carries the same digest as the other three hosts. Controls cited from BW (same day) and AQ, not re-sent (cap 56). Empty-body `OPTIONS` only; anonymous `POST` untested. One source; no strength word. Successor minted as **DE** (the two header-gated literals). | [source: findings-log/2026-12-15-area-cv-options-remaining/FINDINGS.md] |
| DE — Do the two header-gated `hcp/patients/` literals answer the same `OPTIONS` preflight on four hosts, or a `412` of their own? | 2026-12-15 | **Closed POSITIVE — a different preflight: `HEAD, GET, OPTIONS`, 18 B, one digest.** 8 of a 8 cap: both `otc-linking/allowed` and `care-partner/search` answered `200` / 18 B / `HEAD, GET, OPTIONS` / sha256 `0f06a4c8d34690d4…` on all four hosts, 0 split cells — while anonymous `GET` to the same paths is `412` (AQ §5). The preflight body is per route family (CV's POST-only family: 13 B / `POST, OPTIONS` / `16f1efa4…`), not host-wide. Controls cited from BW (same day) and AQ, not re-sent. Empty-body `OPTIONS` only; header-present `GET` is DA's lane. One source; no strength word. Successor minted as **DF** (the bare collection). | [source: findings-log/2026-12-15-area-de-gated-options/FINDINGS.md] |
| DA — Does `X-System-ID: ProWeb` alone lift the 412 on the two gated literals — and what status/body does a header-present GET return? | 2026-12-15 | **Closed POSITIVE at 0 requests — answered by BA.** Header-present: `care-partner/search` **400**, 237 B JSON, two `searchCarePartners` fields `"must not be null"`; `otc-linking/allowed` **401**, 48 B, digest `247825a426460798…`; anonymous: both **412**, 0 B. `.eu` 400 differs only by entry order. Both are mounted, header-gated routes whose next gates are a parameter check and an authorisation check. No request re-sent; BA is the evidence. Successor **DH**. | [source: findings-log/2026-12-15-area-da-header-present/FINDINGS.md] |
| DB — With `X-System-ID: ProWeb`, are the header-gated deeper pages slash-insensitive too? | 2026-12-15 | **Closed POSITIVE.** 8 of a 8 cap, GET only: `cua.crm.settings` 200 bare+slashed, 104 B `.eu` / 105 B support, byte-identical within each host; `logbook.supported.entry.types` 200, 226 B, one digest `44eabb0f401db765…` across all four cells. Slash-insensitivity holds under the header; the `/hcp` root asymmetry does not recur at depth. Successor **DI**. | [source: findings-log/2026-12-15-area-db-header-slash/FINDINGS.md] |
| DD — Does the committed-head ACAH/POP host split survive a fresh capture, and do the CSP/XCTO/HSTS omissions have a browser-visible effect? | 2026-12-15 | **Closed POSITIVE on reproduction; enforcement unobserved.** 15 of a 15 cap, GET only, 5 cells × 3 hosts: ACAH host-constant (long `.com`/`.eu`, short support) across 200/404/412/405 **and** an asset path; POP host-constant (`LHR86-P3`/`LHR3-P4`/`LHR61-P7`); CSP/XCTO/HSTS present on `.com`/`.eu` non-asset cells, absent on the `.com`/`.eu` asset and on every support cell. New: the asset path serves 3,397,615 B JS on `.com`/`.eu` but **5,518 B HTML** `f637c8d0…` on support. Browser effect: presence only. Successor **DJ**. | [source: findings-log/2026-12-15-area-dd-fresh-envelope/FINDINGS.md] |
| DF — What does `OPTIONS /hcp/patients` (the bare collection, 404 on GET) answer on the four hosts? | 2026-12-15 | **Closed NEGATIVE — no bare-collection handler.** 4 of a 4 cap: all four hosts answer **404**, 0 B, no `Allow`, no `Content-Type`, same shape as their absent children and the recorded `GET` 404. A 404 means no handler for both methods; child 200 preflights identify a mounted handler. Successor **DG**. | [source: findings-log/2026-12-15-area-df-bare-options/FINDINGS.md] |
| CW — Which field(s) separate the accepted EU report body from the earlier `400 "Malformed JSON"` body — and is the pinned bundle's literal `clientTime` shape accepted? | 2026-12-15 | **Closed POSITIVE.** 5 of a 5 cap (1 GET me + 4 POST generateReport): baseline 200; no period-B dates 200; `clientTime` with `.000` → 400 "Malformed JSON in request body" (30 B); UTC `Z` → 200. Load-bearing member is the `clientTime` format (second precision; offset optional; fractional seconds rejected); period-B dates not required; bundle's overridden `z()().format()` emits literal `Z` for UTC (accepted `ct_z`) and empty string for non-UTC (untested, DL). Owner-authorised interactive live calls with the bridge token; sequential, spacing not measured. Successor **DL**. | [source: findings-log/2026-12-15-area-cw-report-ablation/FINDINGS.md] |
| DC — Where does the clinic's `deviceModelConfig` come from — and does any unauthenticated clinic response or public build literal carry entries keyed by the four long PUMP keys? | 2026-12-15 | **Closed (0 of a 0 cap, offline).** `deviceModelConfig` never assigned in the 225 chunks: `@Input` fed from store selector module 97298 → 92582 → `configState.deviceModelMapping`, written by one reducer case at 2 864 823 from `loadAppContext()` after `GET hcp/configuration/appContext` (401/48 B `247825a4…` anonymously). The static eager build (3 397 615 B `2a7fa8e7…`) does carry the four long keys in module 68462 PUMP → `MiniMed™ 780G`. Runtime repetition not claimed. Successor **DM**. | [source: findings-log/2026-12-15-area-dc-devicemodelconfig/FINDINGS.md] |
| CY — What is the boundary and rule behind the `.com v11` tail table — does `3.5` only match `v13 3.5`, and do neighbouring tails or the `.eu`/`-trials` `v11` bases share the non-monotone table? | 2026-12-15 | **Closed POSITIVE.** 9 of a 9 cap, GET only: `v11` tail `3.5` is one shared 109-country 20,256 B document `192c47c062d71c15…` on `.com`, `.eu` and `-trials`; `.com` `3.4` is a different 109-country 19,283 B doc, `3.51`/`3.55` are 99-country 18,106 B, `3.6` 18,105 B; `.eu`/`-trials` `3.6` is 109-country 20,345 B `94b739dd…`. Successor **DK**. | [source: findings-log/2026-12-15-area-cy-v11-tails/FINDINGS.md] |
| CR — does the 225-chunk clinic lazy corpus name the four long `PUMP` keys, and does the clinic build carry a fourth reader the patient corpus lacks? | 2026-12-15 | **Closed NEGATIVE on the four keys across all 225 digest-asserted clinic chunk bodies — but the clinic corpus is not a copy of the patient one.** All 225 bodies matched area K's committed rows by SHA-256 and byte length (225/225, 0 mismatches, 4 374 660 B, 225 distinct digests) before counting. `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF`: **0 occurrences, 0 bodies, 0 quoted-string hits** each (case-sensitive and `-i`). **Nearest content is real and clinic-specific:** `MiniMed` **4 hits / 2 bodies** (UI copy `"only available for MiniMed Flex, MiniMed Flex 2 and MiniMed 780G"` in `/186` bytes 51 474/51 488/51 507; display table `{normalized:"minimed go",display:"MiniMed™ Go"}` in `/298` byte 22 393); `780G` **6 hits / 2 bodies** (1 UI literal in `/186` byte 51 515, 5 in the identifier `is780GSelected` in `/2503`); only **3 `MMT-` tokens** — `MMT-XXXX` placeholder (`/259` byte 32 116), `MMT-8602` fallback (`/9448` byte 113 696), and short-form `MMT-1886` inside a static fixture `/7883` byte 13 247 (`dM:"MMT-1886"`), not the long key. **The clinic reader exists but has no shipped table:** `/9448.1ea5c77dff62bced.js` byte 117 578 `mapDeviceModelName(t)` looks `t` up in a runtime `deviceModelConfig` object (`hasOwnProperty(t)`) and returns `features.dataCalendar \|\| shortName \|\| t`; `deviceModelMapping` is **0** in all 225 bodies (patient `/7187` had 1) while `deviceModelConfig` is 30 hits/2 bodies and `mapDeviceModelName` 4 hits/1 body, so for the four keys the answer is **0 readers, 0 literals**. The `7896` class is **absent**: bare 0, anchored 0, unanchored 0, `SKU-` 0. Controls: positive `webpackChunkpow` 450/225 bodies, `device_780` 6, `sg` 70/9 (agrees with BO), `mapDeviceModelName` 4; negative `MMT-1884XCX` 0 and `MMT-9999XZZ` 0; traps `1884` 9 (all module id `21884`), `XCE` 1 (`EXCEPTION`), `Minimed` 44 (41 `isMinimedGo*`, 2 logo alt, 1 `regulationMinimed`). `AUTO_BASAL_DELIVERY` and `lastSG` are 0 in clinic, so they were not usable positives. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no token/network. The remaining half — whether runtime `deviceModelConfig` carries rows for the four keys and renders `MiniMed 780G` — is authenticated and unobserved at 0 requests; successor minted as **DC** asks where `deviceModelConfig` is populated from. | [findings-log/2026-12-15-area-cr-clinic-pump-keys/FINDINGS.md] | #332 |
| CO — does the `carelink-support.medtronic.com` response envelope differ from `.com`/`.eu` at the header-vocabulary level across every status, and does any header name identify host rather than status? | 2026-12-15 | **Closed POSITIVE on a host-level `access-control-allow-headers` split across 129 full clinic heads, with two corrections to the 30-head generalisation.** Full census at `765a7d6`: **2,403** tracked `.h` files under `findings-log/` → **2,346** parse as one HTTP response head (2,346 distinct head sha256; 0 status mismatches against sibling `results.jsonl`), **57** are not response heads (37 zero-byte + 20 non-empty `.sent.h`), and **58** of the parsed heads are `KEEP`-whitelist filtered captures that drop CSP/XCTO/HSTS/`x-amz-cf-pop` by harness construction and are excluded from absence claims; the remaining **2,288** are full raw heads. On the **129 full heads** of the three BA/BF hosts (`.com` 35, `.eu` 48, `carelink-support.medtronic.com` 46; statuses `200`/`400`/`401`/`404`/`412`), **`access-control-allow-headers` is host-constant and status/path-independent: support 46/46 `X-System-ID`, `.com` 35/35 and `.eu` 48/48 `X-System-ID, Content-Type, authorization`; 0 breakers.** Under the BX two-block partition rule over 129 cells and 21 header names, **ACAH is the only name matching the support-vs-rest host partition; `x-amz-cf-pop` is the only name matching the three-block host partition (`LHR86-P3` 35 / `LHR3-P4` 48 / `LHR61-P7` 46); neither matches any single-status-vs-rest split.** **Two corrections:** (1) the earlier "every `.com`/`.eu` head carries CSP/XCTO/HSTS" is broken by **8 full heads** (3 `.com`, 5 `.eu`, all `200` static `/main*.js` asset paths, long ACAH + host pop present) — CSP/XCTO/HSTS presence is not a clean host fingerprint; (2) **`carelinkhp.minimed.eu` does have committed heads — 491 (488 full, 3 filtered)** — with a fourth shape (long ACAH, no CSP/XCTO/HSTS, `LHR5-P7`), so "no CSP/XCTO/HSTS" is not support-only; `carelink-support.medtronic.eu` also carries the short support shape (31/31, `LHR95-P2`). 23 paths appear on all three BA/BF hosts and every shared-path cell follows the host rule, so the split is not confounded by the sampled paths/statuses; it remains an association (no mechanism; no live probe). Digest/length check: 2,239 rows record a 64-hex body digest, 2,344 record body bytes; 408 committed bodies present, 404 match, 4 differ only by documented `x-api-key` redaction (`2026-10-17-hcp-config-deployments/REDACTIONS.md`), 1,860 digest rows have no committed body. **0 of a 0 cap**, `GET` 0 / `OPTIONS` 0 / `POST` 0, no network, no `results.jsonl` by design, ≥ 2 s rule vacuous. Successor minted as **DD** (live fresh-capture test of the ACAH/pop host split and browser-visible CSP/XCTO/HSTS behaviour). | [findings-log/2026-12-15-area-co-support-envelope/FINDINGS.md] | #333 |
| CS — do the third-party consumers that declare the nine unread `lastAlarm` members read them — and does any give `version` / `pnpId` a meaning the vendor corpora do not? | 2026-12-15 | **Closed NEGATIVE — consumer declarations are almost entirely unread; no consumer gives `version` or `pnpId` a meaning.** SOURCE-OBSERVED, consumer-side only, over two local working trees at git-resolved commits: carelink-bridge `0491d6c48e833964ef15b6d75d6743f737a98bdf` (`src/types/carelink.ts` sha256 `7ba592a3…`, `src/last-alarm.ts` `c451cd77…`) and xDrip `366c97a8de5fe644b20910ab008da98a07391c7b` (`Alarm.java` `af728567…`, `Notification.java` `b577c875…`). BO named exactly these two trees; no other consumer tree was named. **carelink-bridge reads 3 of 9 on `lastAlarm`**: `referenceGUID` at `src/last-alarm.ts:428–429` (primary `notificationHistory` match), `instanceId` at `:433–434` (fallback match), `sg` at `:470–471` (published on the annotation when positive). It declares but does **not** read `version` (`src/types/carelink.ts:56`), `messageId` (`:93`), `pumpDeliverySuspendState` (`:119`), `alertSilenced` (`:120`); `relativeOffset` and `pnpId` are not on `CareLinkAlarm` (`pnpId` is on `CareLinkMedicalDeviceInformation:444`), and `relativeOffset` is read only on `sgs[]`/`markers[]` elsewhere. **xDrip reads 0 of 9 on its actual `lastAlarm` model `Alarm.java`** (`RecentData.java:123`), which declares `version:24`, `instanceId:25`, `messageId:26`, `sg:27`, `pumpDeliverySuspendState:28`, `referenceGUID:29`; `Notification.java:14–18` (notificationHistory entry, not `lastAlarm`) declares `instanceId`, `messageId`, `pumpDeliverySuspendState`, `pnpId`, `relativeOffset`, and only `Notification.messageId` is ever read via `getMessageId()` (`Notification.java:21–22`, called at `CareLinkDataProcessor.java:252,259`) — not `lastAlarm`. **BO §6 omitted xDrip `Alarm.java`** and its bridge line numbers are stale against this checkout (`pnpId` is `:444`, not `:437`; `CareLinkAlarm` members at `:56/:93/:95/:97/:106/:119/:120`). **No semantics/default for `pnpId` or `lastAlarm.version` in either consumer**: both are bare declarations with no comment, value, default, or read (the only other xDrip `PNP_ID` is an unrelated Bluetooth GATT characteristic token); both remain uninterpreted. **0 of a 0 cap**, no GET/OPTIONS/POST/token/network, `results.jsonl` absent by design; positive control finds real `alarm.code`/`datetime`/`kind` reads, negative control keeps declaration-only names unread. INFERRED, stated: static grep cannot see reflection/computed access; consumer-side facts are not evidence about Medtronic's wire | [findings-log/2026-12-15-area-cs-consumer-reads/FINDINGS.md] | #334 |
| BR — How many committed device-model rows take the chunk's `shortName` branch instead of `features.dataCalendar` — and does any row have both? | 2026-12-15 | **Census positive on the split class; negative on the fall-through and on a both-set split.** Re-derived offline from the committed `instinct-model-mapping.tsv` (`sha256 aee3ec63…`, 14 526 B, **124** INSTINCT rows = 4 deployment/country groups × 31): **120 rows over 30 codes** take `features.dataCalendar` and both implementations return `MiniMed Go`; **4 rows, all the single code `MMT-5420`** (US/.com, US/.eu, GB, DE — two distinct documents served four ways), take the chunk's `shortName` branch, where the chunk returns `Instinct™ Sensor` and the eager copy returns `null` (caller keeps the raw `deviceModelAlias`); **0 rows** fall through to the raw code. **120 rows have both fields set and all 120 differ in value** (`MiniMed Go` vs `Instinct Sensor`), but because `dataCalendar` is tested first in both implementations those rows still agree — **0 rows have both set with equal values and 0 both-set rows split the implementations** (the question's "which would also split" parenthetical does not hold). **OBSERVED** (direct re-measure of the committed TSV) / **SOURCE-OBSERVED** branch order (AU §5; BJ §6) / **INFERRED** only the live-segment assumption; **0 of a 0 cap**, no network. Successor minted as **CN**. | [findings-log/2026-12-15-area-br-device-model-branches/FINDINGS.md] | #315 |
| BX — does the six-capture "no separating header" negative survive a seventh committed `400` capture, and are the five varying headers specific to this response family? | 2026-12-15 | **Closed NEGATIVE at seven captures — the negative is the close, and the five varying names are not `400`-specific.** With BA's seventh subject cell (`sup-cps-with.h` on `carelink-support.medtronic.com`, head sha `75764da5…`, body `c9481609…`, class C) included, the seven-cell order partition is `{BA-eu, BF-com, BF-eu-1}` vs `{BA-com, BA-sup, BF-eu-2, BF-eu-3}`; all nine digests were asserted before any content was parsed. Still **15 distinct header names** across the seven heads, **0 of 15 separating** under the same partition rule (absence counted as a distinct value). The seventh head is a **different host-level vocabulary** — 13 header lines / 12 names, missing `content-security-policy`, `x-content-type-options` and `strict-transport-security`, `access-control-allow-headers: X-System-ID` (not the long value), `x-amz-cf-pop: LHR61-P7` — and all 8 of BA's support heads share it; across all 30 committed BA/BF heads these names are **host-constant** (`.com` / `.eu` / support), so `x-amz-cf-pop` and CSP track host, not order. Eight names vary across the seven cells (the inherited five plus ACAH/XCTO/HSTS through the support absence/shortening). **Controls:** all **five** varying names (`date`, `via`, `x-amz-cf-id`, `content-security-policy`, `x-amz-cf-pop`) are present in both BF non-`400` control heads (`com-c1-pow.h` `200`, `com-c2-absent.h` `404`); the three per-request names vary there too and the other two carry `.com` / `LHR86-P3` values already seen in `400` heads, so **none is specific to the `400` family on `.com`** (both controls are `.com` only). **0 of a 0 cap**, `GET` 0 / `OPTIONS` 0 / `POST` 0, no network, no `results.jsonl` by design, ≥ 2 s spacing rule vacuous at zero requests. **INFERRED:** a header would be association not mechanism; the negative is bounded to these seven captures and an eighth is not excluded; host-vocabulary cause unread. Successor minted as **CO** (support-host header vocabulary across all committed statuses). | [findings-log/2026-12-15-area-bx-header-control/FINDINGS.md] | #316 |
| BV — does the 109/99 country-count split in the discovery document track the host or the base? | 2026-12-15 | **Closed: NEITHER axis alone — the count tracks the document class, selected jointly by `(host, base, tail)`.** **69** committed count-bearing discovery cell records across **6** pass logs (**55** `results.jsonl` rows + **14** area AA `structure.txt` cells; **54** distinct `(host, base, tail)` triples, 0 re-read disagreements). At `(v11, 3.6)` the split is host-scoped: `.com` **99** (18105 B) vs `.eu` and `-trials` **109** (20345 B). At `(.com, 3.6)` it is base-scoped: `v13` **109** (20256 B) vs `v11` **99** (18105 B). At `.eu` `3.6` both bases are **109**. The legacy 2-entry class itself is host-split: **99** on `.com`/`.eu`, **76** on `-trials`; the current 3-entry class is **109** on all three. Host resolved from each harness's `host`/`url` field (0 mismatches), and every count is verified `len(supportedCountries)` in that pass's committed harness; no prose counts admitted. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no network or token. Successor minted as **CP**. | [findings-log/2026-12-15-area-bv-country-split/FINDINGS.md] | #317 |
| BZ — does any committed capture or shipped client path supply a comma-bearing `sensorModel` value, with or without whitespace around the comma? | 2026-12-15 | **Closed NEGATIVE — the committed corpus holds 0 `sensorModel` values, comma-bearing or otherwise.** Digest-asserted census of all **4,748** git-tracked files at `b7fecc9…`: `sensorModel` appears on **82 lines in 16 files**, all Markdown/Python/TSV/log — **0** occurrences in any committed `.json`/`.jsonl`/`.body`/`.b`/`.h` capture or ledger. Wire values/records **0**; comma-bearing values **0**; leading-space **0**, trailing-space **0**, any whitespace around comma **0**. The 82 mentions are field names/schema paths (`y.deviceDetails.sensorModel`), source-code expressions (21 lines mention the double-quoted literal `split(",")`, 23 including two single-quote error-string renderings; BQ/BI's code path, not payloads), offset labels, prose, and BQ's **4** explicitly simulated comma-bearing input strings; the only compared sentinel literal is `"NO_SENSOR"` (no comma, not a recorded value). Positive controls: token search finds the 82 lines and a committed config capture yields a quoted value (`"deviceType": "Cosmos"`, k024 body line 241); negative controls: fabricated token returns **0** and a comma-binding value regex returns **0**. **0 of a 0 cap**, no `GET`/`OPTIONS`/POST/token/network. **Not claimed:** any live/uncommitted payload, a rendered name, a runtime `configState` value; the negative is corpus-scoped and does not generalise beyond committed files. Successor minted as **CQ** asks the authenticated-payload half. | [findings-log/2026-12-15-area-bz-sensormodel-comma/FINDINGS.md] | #318 |
| BP — does any committed patient lazy chunk name the four long `PUMP` keys, or is `"Pump"` the only label the shipped clients can produce? | 2026-12-15 | **Closed NEGATIVE on the chunk corpus — 0 hits for all four keys across all 211 digest-asserted patient chunk bodies.** `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF`: **0 occurrences, 0 bodies, 0 quoted-string hits** each in the 211 bodies (2 874 939 B) whose SHA-256 and byte length were asserted against `census-all.jsonl` before counting; `MiniMed` and `780G` are likewise **0**, so no lazy chunk supplies a product-name reader. The nearest content is **17 short-form `MMT-` codes in 3 bodies** — `MMT-1880…1883` in a `["MMT-1880",…].includes(f)` UI branch at `/6746` byte 47 558, not a name table. **The `7896` false-hit class is separated:** 15 bare `7896` hits, all inside the zxcvbn word list in `/8141`; 6 under the digit-anchored `(?<![0-9])7896[0-9]` form, all in pure digit runs, `sku_like` **0**; `SKU-` 0. Controls: positive `AUTO_BASAL_DELIVERY` **2 hits** (`/6746` bytes 65 511/65 532), `mapDeviceModelName` 4 hits; negative one-char mutation `MMT-1884XCX` **0** and fabricated `MMT-9999XZZ` **0**; substring traps `1884` 5 hits all module id `21884`, `XCE` 1 hit inside `EXCEPTION`. **0 of a 0 cap**, no `GET`/`OPTIONS`/`POST`, no token/network; 211/211 bodies available, 225/225 clinic bodies also present and digest-matching but **not swept**. No fourth reader: the chunk corpus adds no label beyond area BH's eager-build result (`"Pump"` via `checkDeviceModel`; `MiniMed™ 780G` via `dZ`→`Mk` only if `configState.deviceModelMapping` carries the rows — INFERRED). Successor minted as **CR** asks the clinic 225-chunk half offline. | [findings-log/2026-12-15-area-bp-pump-keys-chunks/FINDINGS.md] | #320 |
| BO — does any other named client corpus read the nine unread `lastAlarm` members — and do `version` / `pnpId` have a definition anywhere offline? | 2026-12-15 | **Closed NEGATIVE across all three named corpora — no other corpus names `lastAlarm` at all.** SOURCE-OBSERVED offline over digest-asserted local copies: patient 211 lazy chunks (211/211 sha256 match `census-all.jsonl`, 2,874,939 B, 211 distinct), clinic 225 chunks (225/225 match the denominator `results.jsonl`, 4,374,660 B), portal builds A 3,397,615 B `2a7fa8e7…` and B 3,410,666 B `a054555a…`, and BM's two bodies re-asserted (`eee8093c…`, `0fb4fbd4…`). **`lastAlarm` occurs 29 times, all in chunk `6746`**; it is **0** in the other **437** named-corpus bodies. Six of the nine names are **0 raw hits** in all 438 (`instanceId`, `pumpDeliverySuspendState`, `referenceGUID`, `relativeOffset`, `pnpId`, `alertSilenced`); `messageId` hits 40 times in one patient chunk (`6280`, byte 182,782) and every hit is a duckdb-wasm Worker `postMessage({messageId:…})` field, not an alarm read; `sg` hits are `lastSG`/`sgs`/`sgBelowLimit`/`msgType`, locale `en-sg`, clinic report/translation keys and minified identifiers; `version` hits are `conversion` substrings, library versions (duckdb 1.32.0, Highcharts 11.4.8, core-js 3.41.0, dompurify 3.4.1), SVG `version="1.1"`, dictionary words and one clinic `{version:1,data:t}` sessionStorage state (function named `saveAiFilterToLocalStorage`) — none in an alarm context. **No vendor definition of `version` or `pnpId` exists in any named corpus**: `pnpId` is 0 in all 438, `version` 0 in `6746`; both remain uninterpreted. Only consumer-side type declarations were found offline (bridge `CareLinkAlarm.version: number` and `CareLinkMedicalDeviceInformation.pnpId?: string`; xDrip `Notification.pnpId: String`), with no value or semantics. **0 of a 0 cap**, no GET/OPTIONS/POST/token/network, `results.jsonl` absent by design; positive control `code`/`datetime`/`type`/`flash`/`kind` reproduce BM's 6746 reads (`O.code`=2, `O.datetime`=5, `O.type`=1, `O.flash`=1, `O.kind`=1), negative control a fabricated token 0 across all bodies. INFERRED, stated: static grep cannot see a computed access and digest match proves bytes not provenance. No correction to BM; its two-body negative generalises to the named corpora. Successor minted as **CS**. | [findings-log/2026-12-15-area-bo-lastalarm-members/FINDINGS.md] | #319 |
| BB — does the `/hcp`-ONLY trailing-slash result hold on the **other three** clinic hosts? | 2026-12-05 | **NEGATIVE, and the negative is the finding: AX's result holds on all three.** On `carelink.medtronic.eu`, `carelink-support.medtronic.com` and `carelinkhp.minimed.eu`, `/app` vs `/app/` and `/` vs `//` are byte-identical `200` / `text/html; charset=UTF-8` / 5518 B, both `/hcp/configuration` forms answer `404` / 0 B / no `Content-Type`, and `/hcp` alone disagrees with `/hcp/` (`200` entry vs real `404`, 0 B, no CT) — so the `/hcp`-specific asymmetry is a property of the **deployment family across four clinic hosts**, not one host. The per-build digests reproduce area AN (`0f2c5f62…` on `.eu`/`carelinkhp`, `f637c8d0…` on support, 96/97 B control split `a977733a…`/`370e3bba…`), which a 5518 B size alone would not discriminate. **30 of a 30 cap**, GET only, 6 of 6 controls first, 0 failures, 0 retries; kernel-mtime spacing floors `.eu` 2.596 s / support 2.665 s / `carelinkhp` 2.603 s, 0 gaps under 2.5 s on all three, 10/10 distinct mtimes per host. ⚠ The ledger `t_sent` clock shows 4 short gaps (`.eu` 2.485 s; support 1.927/2.072 s; `carelinkhp` 2.136 s) and 3 corrupt negative durations (seq 13/16/24) — the known corrupt-`t0` class, **no cause asserted**, values written live and not edited; clock B proves no delay rule was breached. **Not claimed:** a census of all prefixes, or any mechanism (INFERRED; AN §6). Successor minted as **BG** (deeper `/hcp/<subtree>` pairs). **Not a disclosure** — an SPA serving its entry document at unmatched paths is ordinary configuration | [findings-log/2026-12-05-bb-trailing-slash-hosts/FINDINGS.md] | #255 |
| CQ — Does an authenticated patient payload carry a `sensorModel` value at all — and if so, is it comma-bearing? | 2026-12-15 | **Closed NEGATIVE for `sensorModel` presence.** 2 of a 2 cap (read-only fetches): no `sensorModel` key anywhere (64 top-level keys); sensor field is `sensorProductModel = "SKU-"` — no comma, no whitespace; `sensorType` OEM, `calFreeSensor` true, `modelNumber` MMT-1885, family NGP. Comma question does not arise on this payload. One account, one day. Successor **DN**. | [source: findings-log/2026-12-15-area-cq-sensormodel-payload/FINDINGS.md] |
| CZ — Does any live patient `deviceModel` hit the non-INSTINCT `shortName`-only class? | 2026-12-15 | **Closed NEGATIVE.** 1 of a 1 cap: authenticated payload has no `deviceModel` key; only `modelNumber = MMT-1885` (8-char, not a mapping code), `medicalDeviceFamily = NGP`, `sensorProductModel = SKU-`. No live hit of the shortName-only class; question retired on this payload. Successor **DO**. | [source: findings-log/2026-12-15-area-cz-devicemodel-live/FINDINGS.md] |
| CM — What sets `maxAutoBasalRate`, and does it change between days? | 2026-12-15 | **Closed UNDETERMINED.** 0 requests; offline. Constant within a fetch, re-stamped at fetch time: 149/149 common slots identical amounts while field moved 2.4635 → 2.4489 U/h over 27 min on 2026-12-15; earlier 2.3859 (Dec 6). "Between days" contradicted; what sets it undetermined. Successor **DV**. | [source: findings-log/2026-12-15-area-cm-maxautobasal-source/FINDINGS.md] |
| CH — Which client surface carries the v13 `AUTO_BASAL_DELIVERY` marker `data` values? | 2026-12-15 | **Closed UNDETERMINED FROM REPOSITORY EVIDENCE.** 0 requests; offline. Two digest-asserted bundles: 0 hits for six amount tokens and `iconIdentifier`; `AUTO_BASAL_DELIVERY` twice as enum; 7 `unfilteredEventMarkers` hits → 2 consumers reading 4 fields; REA partial (16,259 unknowns). Successor **DW**. | [source: findings-log/2026-12-15-area-ch-v13-producer/FINDINGS.md] |
| CX — Composition and cutoff of the `Aggregated Auto Insulin Data` daily total; delivery in marker-less slots | 2026-12-15 | **Closed BLOCKED.** 1 of a 2 cap: `snapshotTimelinesRange` end still 2026-12-14T21:37:47.000Z after 10+ h; full-day row not generable; CI partial-window result (33.682 vs 22.0 U) stands. Successor **DX**. | [source: findings-log/2026-12-15-area-cx-snapshot-blocked/FINDINGS.md] |
| AW — What excludes the 5518 B fallback from `/hcp/…`? | 2026-12-15 | **Closed UNDETERMINED FROM REPOSITORY EVIDENCE.** 0 requests; offline. Boundary (`/hcp/` literal, anchored, normalised) established; three mechanisms indistinguishable externally; no config artefact. Successor **DY**. | [source: findings-log/2026-12-15-area-aw-exclusion-mechanism/FINDINGS.md] |
| BK — Does `clcloud.*` answer 200 with an error body for other absent objects? | 2026-12-15 | **Closed UNDETERMINED.** 0 requests; offline. One known case (282 B S3 NoSuchKey at v12/discover/android/3.6); no `clcloud.*` token for other keys. Successor **DZ**. | [source: findings-log/2026-12-15-area-bk-clcloud-absent/FINDINGS.md] |
| BL — Does `plgmLgsState`'s fourth member exist? | 2026-12-15 | **Closed UNDETERMINED.** 0 requests; offline. one observed member (SUSPEND_FIRED_PLGM) in alarm-semantics (8 payloads, 24.2 h); BD row claims 4 but its cite has 0 plgm hits; no suspend/resume capture. Successor **EA**. | [source: findings-log/2026-12-15-area-bl-plgm-states/FINDINGS.md] |
| DG — Do the three AQ `404` literals answer `404` to empty-body `OPTIONS` on all four hosts? | 2026-12-15 | **Closed NEGATIVE.** 16 of a 16 cap: 12 cells all 404/0 B/no Allow/no Content-Type; 4 `getPatient` controls 200/13 B/`Allow: POST, OPTIONS`/16f1efa4…; floors 3.103–3.174 s. Successor **EB**. | [source: findings-log/2026-12-15-area-dg-options-404-literals/FINDINGS.md] |
| DH — Does the `401` on `otc-linking/allowed` advertise a `WWW-Authenticate`, and is the `400` on `care-partner/search` parameter-sensitive? | 2026-12-15 | **Closed NEGATIVE on both.** 6 of a 6 cap: 401 48 B 247825a4… no WWW-Authenticate/no Location; 400 237 B c9481609… (.com)/0a6863f9… (.eu) naming arg0/arg2; ?arg0=test still 400; .com ?arg0 digest = .eu no-query (unresolved); floor 3.138 s. Successor **EC**. | [source: findings-log/2026-12-15-area-dh-auth-challenge-search-400/FINDINGS.md] |
| DI — Do the two header-present deeper pairs stay slash-insensitive on `.com` and `carelinkhp`? | 2026-12-15 | **Closed POSITIVE.** 8 of an 8 cap: all 200 header-present, pairs byte-identical; logbook 226 B 44eabb0f… on all four hosts; cua 104 B 3e412c66… (.eu+carelinkhp) vs 105 B f197d88e… (.com+support); carelinkhp long ACAH no CSP/XCTO/HSTS; floor 5.719 s. Successor **ED**. | [source: findings-log/2026-12-15-area-di-header-slash-com-hp/FINDINGS.md] |
| DJ — Is the support asset-path HTML fallback generic across `.com`/`.eu` JS assets? | 2026-12-15 | **Closed POSITIVE (corrects DD).** 8 of an 8 cap: .com/.eu both extra paths → 5,518 B HTML 0f2c5f62…; support serves /main.759cddab… real JS 3,410,666 B a054555a…, falls back on 6595daf… f637c8d0…; per-host per-path; floor 6.100 s. Successor **EE**. | [source: findings-log/2026-12-15-area-dj-asset-fallback-generic/FINDINGS.md] |
| DK — Does `3.5` stay byte-identical at v13 and on `-trials` neighbours, and is `3.4` shared? | 2026-12-15 | **Closed POSITIVE.** 6 of a 6 cap: v13 3.5 20,256 B 192c47c0… on three hosts (= v11 3.5); v11 3.4 19,283 B 7469d22a… on .eu/-trials (= .com); v13 3.6 .com 20,256 B f8488626… ≠ v11 3.6 18,105 B 2103b7e8…; floor 14.673 s. Successor **EF**. | [source: findings-log/2026-12-15-area-dk-v13-tails/FINDINGS.md] |
| DL — Is the fractional-second rejection `clientTime`-specific or field-wide, and what does empty `clientTime` return? | 2026-12-15 | **Closed NEGATIVE on variants.** 5 of a 6 cap: baseline 200; `clientTime=""` 400/30 B; startDate `.000Z` 400; startDate `Z` 400; startDate is date-only; empty clientTime rejected; shared "Malformed JSON in request body". Successor **EG**. | [source: findings-log/2026-12-15-area-dl-report-validator-scope/FINDINGS.md] |
| DM — Does an authenticated `GET /hcp/configuration/appContext` carry `deviceModelMapping` rows for the four PUMP keys? | 2026-12-15 | **Closed NEGATIVE (patient token).** 1 of a 1 cap: 401 75 B ea6e5d45… `access.not.allowed`, distinct from anonymous 48 B 247825a4…; mapping rows not observed. Successor **EH**. | [source: findings-log/2026-12-15-area-dm-appcontext-patient-token/FINDINGS.md] |
| DN — Does `sensorProductModel` ever carry a full model string, and does any client read it? | 2026-12-15 | **Closed NEGATIVE on the reader.** 2 of a 3 cap: two fetches 30.517 s apart identical `SKU-`, sensorModel absent, modelNumber MMT-1885; sensorProductModel 0 hits both bundles; sensorModel 5 hits in patient-main reading deviceDetails.sensorModel (bytes 2135869…). Successor **EI**. | [source: findings-log/2026-12-15-area-dn-sensorproductmodel-reader/FINDINGS.md] |
| DO — Which client component turns the payload into the `deviceModel` the mapping tables are keyed by? | 2026-12-15 | **Closed CORRECTED.** 0 of a 0 cap: bare `modelNumber` 0; `pumpModelNumber` 5 hits in `6746` (46746…); `MMT-1885` 0 in either artefact (max MMT-1883); `shortName` 0; mapping server-side `GET patient/configuration/system/model-mapping/{V}` (byte 3374346). Successor **EJ**. | [source: findings-log/2026-12-15-area-do-pumpmodelnumber-reader/FINDINGS.md] |
| DV — Does `maxAutoBasalRate` track the pump's Max basal rate setting? | 2026-12-15 | **Closed UNDETERMINED (GET negative).** 2 of a 2 cap: `/patient/monitor/data` 200 24 B `{"deviceFamily":"BLE_X"}`; `/patient/connect/data` 204; no basal/limit keys, no maxAutoBasalRate value. Successor **EK**. | [source: findings-log/2026-12-15-area-dv-pump-settings-get-negative/FINDINGS.md] |
| DW — Which shipped bundle contains a producer/reader of the v13 marker `data` members? | 2026-12-15 | **Closed NEGATIVE (eager bundle).** 2 of a 3 cap: live main.6595daf… still 0fb4fbd4… 3,417,255 B; six amount tokens + iconIdentifier 0; AUTO_BASAL_DELIVERY enum only (offsets 65511, 65532); BolusAmount producer only. Successor **EL**. | [source: findings-log/2026-12-15-area-dw-current-bundle-token-sweep/FINDINGS.md] |
| DX — Full-day Auto Insulin total after snapshot rollover | 2026-12-15 | **Closed BLOCKED.** 1 of a 1 cap: snapshot end still 2026-12-14T21:37:47Z, 12.72 h stale; no report generated. Successor **EM**. | [source: findings-log/2026-12-15-area-dx-snapshot-still-pinned/FINDINGS.md] |
| DY — Does any vendor-published descriptor name the `/hcp/` exclusion or an absence handler? | 2026-12-15 | **Closed NEGATIVE (bounded search), retired.** 0 of a 0 cap: 5 searches + 1 page read; none names an exclusion/handler; recall poor; no successor. | [source: findings-log/2026-12-15-area-dy-published-descriptor/FINDINGS.md] |
| DZ — Do other absent `clcloud` objects return 200 with an S3 error body? | 2026-12-15 | **Closed NEGATIVE.** 6 of a 6 cap: anonymous v13 tails 3.4/3.10/2.0/99.9 all 200 real discover JSON; sentinel 99.9 returns 18,106 B → tail not an object key; v12 3.6 anonymous 401/36 B. Successor **EN**. | [source: findings-log/2026-12-15-area-dz-clcloud-absent-tails/FINDINGS.md] |
| EA — Across a captured PLGM suspend and resume, what sequence of `plgmLgsState` values appears? | 2026-12-15 | **Closed UNDETERMINED.** 0 of a 0 cap (shared DV payload): 24 B `{"deviceFamily":"BLE_X"}` has 0 therapyAlgorithmState/plgmLgsState/pumpBannerState/medicalDeviceSuspended. Successor **EO**. | [source: findings-log/2026-12-15-area-ea-plgm-ble-payload/FINDINGS.md] |
| EK — On a BLE_X account, does the POST `connect/data` payload carry a max-basal/pump-setting field that pairs with `maxAutoBasalRate`? | 2026-12-15 | **Closed NEGATIVE on the pairing.** 3 of a 5 cap: live v13 `display/message` payload (64 keys) has `maxAutoBasalRate 2.4489`, `maxBolusAmount 20`, `basal null`, `limits` = glucose thresholds, no setting/TDD/profile key; `AUTO_BASAL_DELIVERY.dataValues` `{bolusAmount, maxAutoBasalRate}` 159/159; `therapyAlgorithmState` five values incl. `plgmLgsState FEATURE_OFF`; `connect/data` is GET (204 empty). Successor **EU**. | [source: findings-log/2026-12-15-area-ek-display-message-fields/FINDINGS.md] |
| EQ — Do expanded CSV report flags (DataTable, InsulinAssessment, SettingsHistory) expose auto-basal detail? | 2026-12-15 | **Closed NEGATIVE (CSV flag axis).** 9 of a 10 cap: all-flags bodies 403/0 B; control 200 gives 61,012 B CSV byte-identical to default (3 sections: Pump 74, Aggregated Auto Insulin Data 2, Sensor 569); AUTO_BASAL/TDD/Total Daily/Max Basal/Total Basal 0; only 2 CLOSED_LOOP_AUTO_INSULIN daily rows. Successor **ET**. | [source: findings-log/2026-12-15-area-eq-report-flags-expanded/FINDINGS.md] |
| ET — Does the same report endpoint with a PDF-format catalogue value carry the DataTable / InsulinAssessment / SettingsHistory sections the CSV renderer never emits? | 2026-12-15 | **Closed POSITIVE on the PDF route.** 17 of a 20 cap: `generateReport` PDF 200/47 B; `reportPdf` at ≈4.1 s 200/28 B JSON `NOT_READY`; at 60.2 s 200/1,208,193 B `application/pdf` `%PDF-1.4` 9 pages. Settings: programmed Basal 1 1.20 U/Hr / 28.800 U; max basal 2.40 U/Hr; max bolus 20.0 U; CR 7.0/5.0; ISF 2; target 6.1. Daily Review: 13/12 TDD 76.0 U = basal 26.7 U + bolus 49.3 U (27.5 + 21.8); 14/12 basal/TDD `--`, bolus 33.0 U (21.3 + 11.7). 19-day PDF request 400/100 B; 2-day control 200. Successor **EY**; printed daily split not reconciled with physical reservoir drops (open **EX**). | [source: findings-log/2026-12-15-area-et-pdf-report/FINDINGS.md] |
| EP — What is the best estimate of SmartGuard auto-basal delivery per day from the marker stream and report total, and do they reconcile? | 2026-12-15 | **Closed with arithmetic; corrected by ER/RECON.** 0 of a 0 cap: Dec14 full day 153 markers 23.8 U (53.12 % slots, 0.992 U/h); Dec15 00:00–12:10 107 / 16.75 U (73.21 %); report Dec13 40.303 U, Dec14 33.682 U vs marker 22.0 U (138/259.56 slots); basal+autocorr 39.225 U (Dec-14-only 17.225 U). Original zero-fill exclusion and 1.2 U/h fill retracted by ER; delivered basal corrected to 27.510 U in window / 30.820 U full day by RECON; row composition closed by **EX**. | [source: findings-log/2026-12-15-area-ep-auto-basal-arithmetic/FINDINGS.md] |
| ER — What does the loop deliver in the ~47 % of 5-minute slots with no `AUTO_BASAL_DELIVERY` marker? | 2026-12-15 | **Closed POSITIVE (zero-fill); corrected by RECON 2026-12-15.** Original ER figures used the treatment bolus; reliable partition: 14 Dec partial report window **27.510 U basal** (22.000 markers + 5.535 quantum), full day **30.820 U**; 15 Dec partial 18.265 U; marker-less fill still refuted; marker stream alone under-counts basal (needs INSULIN marker quantum). | [source: findings-log/2026-12-15-area-er-markerless-reservoir/FINDINGS.md] |
| EW — SmartGuard auto-basal delivery per day and effective basal rate from reservoir mass balance? | 2026-12-15 | **Closed POSITIVE (11 screened days); corrected by RECON 2026-12-15.** Mean **28.54 U/day** (28.536; flat-0.205 28.515; per-day quantum 0.19–0.22 gives 27.97–29.06), median 29.70, SD 3.16, range 23.36–33.07 U, mean effective **1.19 U/h**, ~35.5 % of ~80.4 U/day; 15 Dec partial 18.265 U / 12.10 h = 1.51 U/h; original 21.02 U/day was low by n_corr×0.205. | [source: findings-log/2026-12-15-area-ew-daily-auto-basal/FINDINGS.md] |
| EL — Across all 211 patient lazy chunk bodies, does any chunk render `AUTO_BASAL_DELIVERY` data or `bolusAmount` values? | 2026-12-15 | **Closed NEGATIVE (whole population).** 212 of a 215 cap: 211 GET sweep bodies (2,874,939 B; all 212 responses incl. 21,157 B control 2,896,096 B; 211 distinct digests because the control is also member 48 and was re-fetched at seq 49); `bolusAmount`/`maxAutoBasalRate`/`dataValues`/`iconIdentifier` all 0; `AUTO_BASAL_DELIVERY` 2 in `6746…` only (enum declaration, offsets 65511/65532), no renderer case; `deliverySuspended` reader is for LOW_GLUCOSE_SUSPENDED only. Successor **EV**. | [source: findings-log/2026-12-15-area-el-lazy-chunk-basal-token/FINDINGS.md] |
| EX — What is the composition of the CareLink report's insulin totals? | 2026-12-15 | **Closed POSITIVE.** DataTable 13 Dec: 76.025 = bolus 49.253 + basal 26.772 U; 39 auto corrections 21.75 U, 126 auto-basal deliveries. 42/30 `N:` rows sum 49.246/32.990; treatment auto-corrections exceed pump delivered by +0.211 (39/39) / +0.205 (27/27), meals match. CSV 33.682 = 22.000 auto-basal records + 11.690 delivered corrections (+0.008); 13 Dec 40.303 fits 18.557+21.746. Successor **FD**. | [source: findings-log/2026-12-15-area-ex-report-totals/FINDINGS.md] |
| EY — With DataTable / InsulinAssessment / SettingsHistory true, what does the PDF render? | 2026-12-15 | **Closed POSITIVE.** 10 of a 16 cap: DataTable alone 200 / 1,346,480 B / 34 pages (25 Data Table pages, daily totals 76.025 = 49.253 + 26.772); InsulinAssessment alone 200 / 9 pages / 1,208,204 B, no new section; SettingsHistory alone 403 / 0 B; all three 403 / 0 B; min gap 2.20 s. | [source: findings-log/2026-12-15-area-ey-pdf-flags-expanded/FINDINGS.md] |
| EU — What quantity sets `maxAutoBasalRate`? | 2026-12-15 | **Closed UNDETERMINED.** 0 of a 0 cap: five reads three values 2.3859/2.4635/2.4489 U/h; manual max basal 2.40 excluded (+2.646 % day mismatch); no printed setting/total explains all; nightly recalc consistent unproven; learned TDD absent offline. Successor **EZ**. | [source: findings-log/2026-12-15-area-eu-maxautobasal-setter/FINDINGS.md] |
| EI — Which component produces `deviceDetails.sensorModel`? | 2026-12-15 | **Closed POSITIVE on producer.** 0 of a 0 cap: 0 writes in two bundles; single fill `dispatch(Rk({dashboardData:j}))` from authenticated `personalWebView` response; three reads in dashboard; key only, never rendered; wire presence INFERRED. Successor **FB**. | [source: findings-log/2026-12-15-area-ei-sensormodel-producer/FINDINGS.md] |
| EJ — What does `model-mapping` return for `MMT-1885`, and is it `shortName`-only? | 2026-12-15 | **Closed POSITIVE document / NEGATIVE route keying.** 2 of a 2 cap: `…/MMT-1885` 200 / 40,105 B identical to GB control; route is country-keyed; GB doc 194 entries, `PUMP/MMT-1885` `shortName 780G`, no dataCalendar/features; US unobserved. Successor **FC**. | [source: findings-log/2026-12-15-area-ej-model-mapping-shortname/FINDINGS.md] |
| EM — Snapshot rollover full-day Auto Insulin total | 2026-12-15 | **Closed BLOCKED.** 1 of a 1 cap ledgered: snapshot end still 2026-12-14T21:37:47Z at 14:38Z; no report generated. Successor **FA**. | [source: findings-log/2026-12-15-area-em-snapshot-recheck/FINDINGS.md] |
| EV — does today's live runtime emit any lazy chunk absent from AU's 211-name list, and does any new body read `bolusAmount` or `AUTO_BASAL_DELIVERY`? | 2026-12-24 | **Closed POSITIVE on the population move, NEGATIVE on the 8 fetched delta bodies, UNDETERMINED on the other 213.** 221 names vs AU's 211, zero shared members (202 rehashed, 19 new, 9 dropped); 8 new-id bodies carry 0 `bolusAmount`, 0 `AUTO_BASAL_DELIVERY` (10 of a 10 cap). Successor **FE**. | [findings-log/2026-12-24-area-ev-chunk-census/FINDINGS.md] | #406 |
| EB — does an unmounted-literal `404` differ from a certainly-absent path's `404` on the same host? | 2026-12-24 | **Closed SAME — no split.** Three DG literals and two certainly-absent paths, empty-body `OPTIONS` on `carelink.medtronic.com`, all 404 / 0 B with **0 distinguishing headers** (5 of a 6 cap). Successor **FF**. | [findings-log/2026-12-24-area-eb-404-classes/FINDINGS.md] | #406 |
| EF — what do the remaining `v12`/`v13` tails `3.4`–`3.6` return on `.com`, and `.eu`/`-trials` `3.4`? | 2026-12-24 | **Closed NEGATIVE for a per-base table anonymously (OBSERVED).** `v12` one 401 / 36 B class at `3.4`/`3.5`/`3.6` on `.com` (3.4/3.5 first measured); `v13 3.4` on `.eu` shared 19,283 B document with digest (6 of a 6 cap). Successor **FG**. | [findings-log/2026-12-24-area-ef-v12-v13-tails/FINDINGS.md] | #406 |
| FC — does `model-mapping/<certainly-absent>` return the default-country document, and what is the market default? | 2026-12-24 | **Closed POSITIVE (OBSERVED).** `ZZ` returns the `GB` document byte-for-byte (50,476 B); `US` differs (49,528 B). Fallback generic across unrecognised literals; `.eu` default `GB` (3 of a 4 cap). Both documents grew +10,371 B since EJ — recorded, unpinned. Successor **FH**. | [findings-log/2026-12-24-area-fc-model-mapping-absent/FINDINGS.md] | #406 |
| EC — what do the four 237 B `400` texts say, and what is the `401`'s `error` string? | 2026-12-24 | **Closed.** Two bodies, one envelope: `.com` arg2-first (`c9481609…`), `.eu` arg0-first (`0a6863f9…`); `401` error **`InvalidToken`/`AUTH`**. DH's `.com?arg0=test` flip **did not reproduce** (6 of a 6 cap). Successor **FI**. | [findings-log/2026-12-24-area-ec-400-bodies/FINDINGS.md] | #406 |
| ED — do the 104 B / 105 B `cua.crm.settings` bodies differ in content, and does the pairing reproduce? | 2026-12-24 | **Closed POSITIVE on both.** The byte is the `base.uri` region segment (value, not formatting); pairing {.eu, carelinkhp} / {.com, support} reproduces at **83 B / 84 B** — 21 B smaller than DB/DI, delta unattributed (8 of an 8 cap). Successor **FJ**. | [findings-log/2026-12-24-area-ed-cua-bodies/FINDINGS.md] | #406 |
| EE — which asset names does each entry document reference; do listed names serve JS while unlisted fall back? | 2026-12-24 | **Closed POSITIVE on tested pairs.** 3 scripts + 1 stylesheet per entry doc; listed `main.*` serves real JS on `.com`/support (`.eu` listed cell un-bought, INFERRED); unlisted falls back to the entry document on all three hosts (8 of an 8 cap). Successors **FK**/**FL**. | [findings-log/2026-12-24-area-ee-entry-assets/FINDINGS.md] | #406 |
| FF — does a certainly-absent path outside `/hcp/patients/` return the same `404` object? | 2026-12-24 | **Closed SAME — no parent split (OBSERVED).** On `carelink.medtronic.com`, empty-body `OPTIONS` to `/hcp/probe-absent-ff-20261224` and to in-parent `/hcp/patients/zz-ff-absent-1` both answer `404` / 0 B / no `Allow`/`Content-Type`, identical on all 11 non-per-request header values, while `/hcp/patients/getPatient` answers `200` / 13 B / `Allow: POST, OPTIONS` / `16f1efa4…` (3 of a 3 cap, floor 2.810 s `t_sent` / 2.808 s body mtime). Successor **FM**. | [findings-log/2026-12-24-area-ff-404-outside-patients/FINDINGS.md] | #408 |
| FH — what does `model-mapping` with no segment at all return? | 2026-12-24 | **Closed POSITIVE — the route requires a segment.** On `carelink.minimed.eu`, both `…/model-mapping` and `…/model-mapping/` return **404 / 0 B / no `content-type` / `content-length: 0` / `x-cache: Error from cloudfront`**, while the in-run `GB` and `ZZ` controls return the byte-identical 50,476 B `8f779f425f15ca91…` `application/json` document. The `GB` fallback is segment-conditional, not a prefix-level default; EJ/FC's (a)-vs-(b) mechanism stays INFERRED (4 of a 4 cap, GET only, anonymous, kernel-mtime floor 2.596 s with 1 sub-declared `t_sent` gap of 2.333 s recorded verbatim). Successor **FN**. | [findings-log/2026-12-24-area-fh-model-mapping-bare/FINDINGS.md] | #409 |
| FK — the un-bought `.eu` listed-asset cell | 2026-12-24 | **Closed POSITIVE — no `.eu` split; EE's INFERRED promoted to OBSERVED.** 3 of a 3 cap, `GET` only, controls first, `sleep 2.5` inside shared per-host `flock`. Cell 1 (`.com` listed `/main.10afe8c8478e59b6.js`) reproduces EE seq 4; cell 2 (`.eu` certainly-absent `/main.0000000000000000.js`) reproduces EE seq 7 (`text/html`, 2,828 B, `ec708861…`); cell 3 (subject `.eu` listed) answers **`200 application/javascript`, 3,973,789 B, `2616cdd9b16c7686d71446e9ef2ea5004fe6c307f944afd411a67369c963bdcd`** — byte-identical to cell 1 and EE seq 4. Both `.eu` asset cells share long ACAH, POP `LHR3-P4` and no CSP/XCTO/HSTS, so the envelope does not discriminate listed from fallback on `.eu`; `content-type` and digest do (claim #410's original FO premise refuted). Kernel body-mtime same-host floor **2.850 s** (0 of 1 under 2.5 s); `t_sent` reads 2.144 s on the one gap because seq 2 has an impossible −0.416 s `t_done − t_sent` (known corrupt-`t0` class, no delay breach, no cause asserted). One source, no strength word. Successor **FO** (reframed). | [findings-log/2026-12-24-area-fk-eu-listed-asset/FINDINGS.md] | #410 |
| FL — do the other listed names serve real JS, or fall back? | 2026-12-24 | **Closed POSITIVE on all four subject cells (OBSERVED), no listed-name exception.** Both builds' listed `runtime.*` answered `200 application/javascript`, 8,703 B, distinct digests (`227a4817…` clinic, `73e5241b…` support); the shared `styles.b00d67adf81dff65.css` answered `200 text/css`, 125,305 B, one byte-identical digest on `.com` and support (`8ddf12e2…`), none matching either host's entry HTML. In-run controls reproduced EE's listed-JS and certainly-absent-HTML classes first. **6 of a 6 cap**, `GET` only, `sleep 2.5` inside the shared per-host `flock`, kernel body-mtime floor 2.808 s over 4 same-host gaps (0 under 2.5 s) with one disclosed corrupt-`t0` row (seq 4, −0.610 s, no cause asserted). `browser-warning.js` and `.eu` listed cells unmeasured; successor **FP**. | [findings-log/2026-12-24-area-fl-other-listed-assets/FINDINGS.md] | #411 |
| FM — does a certainly-absent path at the `/hcp/` apex itself (no child segment) return the same `404` object, or the four-host SPA fallback? | 2026-12-25 | **Closed SAME — no apex effect (OBSERVED).** Empty-body `OPTIONS` to bare `/hcp/` and to a certainly-absent `/hcp/probe-absent-fm-20261225` child both answer `404` / 0 B / no `Allow` / no `Content-Type` / `x-cache: Error from cloudfront` on `carelink.medtronic.com` and `carelinkhp.minimed.eu`, identical on all non-per-request header values (11 of 14 names on `.com`, 7 of 10 on `carelinkhp`; 0 distinguishing headers). Neither apex cell returns the SPA fallback. **4 of a 4 cap**, `OPTIONS` only, controls first per host, `sleep 2.5` inside the shared per-host `flock`; kernel body-mtime floors 2.688 s (`.com`) / 2.607 s (`carelinkhp`), 0 of 2 same-host gaps under 2.5 s on either clock. `.eu`/support `OPTIONS` apex cells unmeasured; successor **FQ**. | [findings-log/2026-12-25-area-fm-hcp-apex/FINDINGS.md] | #416 |
| FN — does `model-mapping/<segment>` on `carelink.minimed.com` and `carelink-support.medtronic.com` fall back to `GB` for an unrecognised literal, or to a different per-host market default? | 2026-12-25 | **Closed SPLIT (OBSERVED).** On `.com`, `ZZ` ≡ in-run `GB` byte-for-byte (50,476 B, `8f779f425f15ca91…`, `application/json`) — the same full digest `.eu` serves (FC/FH). On support, both `GB` and `ZZ` answer `200`, 2,828 B, `text/html; charset=UTF-8`, `5909c4e2…` — the support entry document (EE seq 3) — so no mapping document is served at the route there. **4 of a 4 cap**, `GET` only, anonymous, controls first per host, `sleep 2.5` inside the shared per-host `flock`; kernel body-mtime floor 2.799 s and `t_sent` floor 2.909 s over 2 same-host gaps (0 under 2.5 s), 4 distinct body mtimes, 0 impossible durations. EJ/FC's (a)-vs-(b) mechanism stays INFERRED; a recognised segment (`US`) today on `.com` is unmeasured. One source; no strength word. Successor **FR**. | [findings-log/2026-12-25-area-fn-model-mapping-hosts/FINDINGS.md] | #417 |
| FO — does `carelink-support.medtronic.eu` serve the current support entry document and its listed `main.*`, or the clinic build's? | 2026-12-25 | **Closed NEGATIVE for a build-vs-TLD split (OBSERVED) — support `.eu` serves the support build.** Entry `200 text/html; charset=UTF-8`, 2,828 B, `5909c4e2a9abadd90593d34525bb74b3d17ff25ab9a120911a7a690252eaa800` — byte-identical to support `.com`'s EE entry, distinct from the clinic entry `ec708861…`; the extracted listed `main.c04f8488602bfc7a.js` serves `200 application/javascript`, 3,985,231 B, `5baa5ee9…`, byte-identical to EE seq 5; the clinic listed name and the certainly-absent control both fall back to that entry HTML on this host. All four cells: short ACAH `X-System-ID`, POP `LHR95-P2`, no CSP/XCTO/HSTS. **4 of a 4 cap**, `GET` only, `sleep 2.5` inside the shared per-host `flock`; `t_sent` floor 2.613 s / body-mtime floor 2.616 s over 3 same-host gaps (0 under 2.5 s), all durations positive. The pinned suite's `05-public-config.check.sh:346` name assertion for this host agrees, so no pin moved. Listed `runtime.*`/`styles.*` unmeasured; successor **FS**. | [findings-log/2026-12-25-area-fo-support-eu-entry/FINDINGS.md] | #418 |
| FP — does `./assets/scripts/browser-warning.js` serve real JS on both builds, and do the `.eu` listed runtime and stylesheet match `.com`? | 2026-12-25 | **Closed POSITIVE on all four subject cells (OBSERVED), no listed-name exception and no `.eu` split.** `browser-warning.js` answered `200 application/javascript`, 9,507 B, one byte-identical digest `d0cfdf40…` on clinic and support, distinct from both entry documents (`ec708861…`/`5909c4e2…`); `.eu` listed `runtime.3c7e52f67cdf58ca.js` reproduced FL's clinic `.com` digest `227a4817…` at 8,703 B and `.eu` listed `styles.b00d67adf81dff65.css` reproduced FL's shared digest `8ddf12e2…` at 125,305 B. **4 of a 4 cap**, `GET` only, no live controls re-fetched (EE/FL digests are the anchors per claim #419), `sleep 2.5` inside the shared per-host `flock`; kernel body-mtime 2.649 s / `t_sent` 2.721 s on the one same-host gap (0 under 2.5 s), 0 impossible durations. Successor **FT**. | [findings-log/2026-12-25-area-fp-browser-warning-eu/FINDINGS.md] | #419 |


---

> **Consumer note.** Findings here are consumed by
> [NovaLux12/carelink-bridge](https://github.com/NovaLux12/carelink-bridge), which
> feeds this repo's regression suite, which the bridge runs before a release.
> If something here moves a value the bridge pins, it reaches their release
> checklist — file it here with the `downstream-bridge` label and name
> the constant. Bridge bugs (login, upload, crash) belong in
> [their bug tracker](https://github.com/NovaLux12/carelink-bridge/issues/new?template=bug.yml).
