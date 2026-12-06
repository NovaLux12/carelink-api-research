# Methodology and oracles

How this research was actually done, so it can be repeated or extended without
re-deriving the hard parts — or repeating the mistakes. Everything here comes
from the append-only logs; the method facts were re-verified three times
[source: findings-log/probe-2026-10-08/work/METHOD-FACTS.md]. Extends
[`00-summary-the-map.md`](00-summary-the-map.md).

Legend — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor
document served without a login · **INFERRED** = reasoned, not seen.

Citations are `[source: findings-log/<file> §n]`; inside tables the bare
filename is the same file: `VERSION-AXIS` =
`findings-log/probe-2026-10-08/recon/VERSION-AXIS.md`, `AWS-GATEWAYS` =
`findings-log/probe-2026-10-08/recon/AWS-GATEWAYS.md`, `HCP-SCHEMA` =
`findings-log/probe-2026-10-08/recon/HCP-CONFIG-SCHEMA.md`, `METHOD-FACTS` =
`findings-log/probe-2026-10-08/work/METHOD-FACTS.md`, `CLAIM-AUDIT` =
`findings-log/probe-2026-10-08/audit/CLAIM-AUDIT-2026-10-09.md`, `CONFIG-DEEP` =
`findings-log/probe-2026-10-08/recon/CONFIG-NAMESPACE-DEEP.md`, `CONFIG-NS` =
`findings-log/probe-2026-10-08/recon/CONFIG-NAMESPACE.md`, `RECON-SUBDOMAINS` =
`findings-log/probe-2026-10-08/recon/RECON-SUBDOMAINS.md`, `CROSS-REGION` =
`findings-log/probe-2026-10-08/CROSS-REGION-CONFIG-FINDINGS.md`, `COMMONCRAWL` =
`findings-log/probe-2026-10-08/recon/cc/COMMONCRAWL-URLS.md`, `CHUNK-CORPUS` =
`findings-log/probe-2026-10-08/CHUNK-CORPUS-FINDINGS.md`, `JSMAP-HUNT` =
`findings-log/probe-2026-10-08/recon/JSMAP-HUNT.md`, `PROBE-FINDINGS` =
`findings-log/probe-2026-10-08/PROBE-FINDINGS.md`, `DRIFT-AND-NEW` =
`findings-log/probe-2026-10-08/recon/DRIFT-AND-NEW-2026-10-10.md`.

## 1. The constraints every pass ran under

| Constraint | How it was honoured |
|---|---|
| Read-only | GET and empty-body probes only; no `-X` overrides, no POST that writes. The one credential-adjacent act in the whole project was sending the published bundle key to the reports host to test validity — it returned 403 [source: findings-log/probe-2026-10-08/SECURITY-FINDINGS.md §Scope, S3] |
| Unauthenticated | no `Authorization`, no `Cookie`, no token, no api-key of the vendor's. A dummy `X-Api-Key: DUMMY-NOT-A-KEY-000000000000` was the only auth-ish header ever sent [AWS-GATEWAYS §8] |
| Low rate | ≥1.2 s spacing on probe rounds; ≥2 s per host enforced in-harness (`last_hit[]`); 2.5 s measured floor on the gateway sweep; ≥3 s on archive calls [VERSION-AXIS §Method; AWS-GATEWAYS §1; recon/ARCHIVE-URLS.md §0] |
| Hard request caps | per pass, and never exceeded: 30 (22 used), 60 (42 used), 80 (80), 70 (70), 90 (90), 26 archive, 41 Wayback, ~600 total across the day's passes [CONFIG-NS §Method; HCP-SCHEMA §1; CONFIG-DEEP §cap; VERSION-AXIS §Method; AWS-GATEWAYS §1; COMMONCRAWL §0; SECURITY-FINDINGS §Scope] |
| No dev/stage contact | dev/stage/test/load hosts are **enumerated passively and listed, never probed** [PROBE-FINDINGS §1; RECON-SUBDOMAINS §7.2] |
| No scanning | no port scans, no DNS bruteforce, no vhost fuzzing, no path enumeration beyond bounded, justified candidate lists [RECON-SUBDOMAINS §0; CONFIG-NS §Method] |
| Hosts that looked internal | recorded and left alone — every internal-looking name refuses the public network [RECON-SUBDOMAINS §4.5] |

## 2. Oracle A — the AWS API-Gateway family (inverted)

On `clcloud.*` and the five `*.execute-api.*.amazonaws.com` gateways the
surface is AWS API Gateway behind CloudFront, so every response carries
`x-amzn-errortype` — and Amazon uses **different error types for "no route"
versus "reached a backend authorizer"** [source: VERSION-AXIS §1].

| Signal | Meaning | Verdict |
|---|---|---|
| `x-amzn-errortype: MissingAuthenticationTokenException` (403, 42 B) | **no matching route** | dead — path does not exist |
| `UnauthorizedException` + `x-ca-err: 990` (401) | request reached Medtronic's Layer7 authorizer | live — route exists, token-gated |
| no errortype (200/204) | public | live, unauthenticated |

**The inversion, stated plainly:** on these gateways **403 is the unmatched-route
error**, a 404 is never emitted (it is simply not in the gateway's response
vocabulary — zero 404s in 90 requests), so "403 = exists, auth-gated" is false
and "404 = absent" is unreachable. A certainly-absent control UUID returns
byte-identical output to the published root. **403 can never positively confirm a
route; it only ever confirms a negative** [source: AWS-GATEWAYS §0, §2].

> **⚠ The "404 is never emitted" clause is now observed on this family itself, not
> only by analogy from `clcloud.*` (2026-10-14, area F, #123).** 17 further requests
> — 15 of them gateway cells across both families — returned **zero 404s**, and the certainly-absent
> control UUID was byte-identical to every plausible path on all three
> `patient-timeline` deployments — one 42-byte body, one digest, 11 of 11 cells
> [findings-log/2026-10-14-pool-f-timeline-caller/FINDINGS.md §3]. That digest
> `f249b63cb2fcb66b…` reproduces the `f249b63cb2fc` this page publishes **in full**.
> One pass does not make "404 is not in this stack's vocabulary" a law; it removes
> the *analogy* from the citation, which is what `docs/10` flagged.

The full oracle needs **both** methods, or it under-reports liveness:

```
GET 403 + OPTIONS 403 → dead
GET 403 + OPTIONS 200 → live, POST-only      (CORS headers present)
GET 401              → live with GET
GET 200/204          → public
```

`access-control-allow-origin: *` on an OPTIONS request is the cleanest proof that
a resource exists with no GET method — that is how POST-only
`v6/display/message` was found [source: VERSION-AXIS §1]. **But
`access-control-allow-methods` is not a register of the route's methods:**
`carepartner/v13/display/message` advertises `OPTIONS` on its preflight and is
GET-capable (`GET` → 401 `UnauthorizedException` + `x-ca-err: 990`) on all three
hosts (OBSERVED, 3-of-3 with a captured GET+OPTIONS pair each,
[findings-log/2026-10-12-csr-cross-host/FINDINGS.md]). The list therefore
**cannot be read as evidence that a method is absent**. Settle **GET**
registration from the GET probe and treat the CORS method list as corroboration
only; the header's *mechanism* is not established (n = 3 routes, two of which
merely agree with it).

⚠ **And on the `commoncore*` deployments an `OPTIONS`-time `ACAO` is not proof of a
resource either — the no-route error carries it too.** **8 of 8 cells**, 2 hosts × {recorded
path, certainly-absent path} × {`GET`, empty-body `OPTIONS`}: `403`
`MissingAuthenticationTokenException`, `ACAO`/`ACAM`/`ACAH` all `*`, no `ACAC`, no
`Allow`, no `Vary`, and all 8 byte-identical once the per-request headers are
stripped — including the body. So on this origin stack the CORS set is **not
method-conditional**: two methods on the same path differ in nothing. **The bound travels
with the claim — every one of those cells is a `non-2xx` no-route `403`, so this says
nothing about a `2xx` on either method** (OBSERVED,
[findings-log/2026-10-13-cors-method/FINDINGS.md §3, §4]). The `OPTIONS 200` in the table
above is therefore the part that carries the signal, not the header.

**One positive instance of the assumption, measured 2026-11-11 (area AP).** The
`GET 403 + OPTIONS 200` row above presupposes that a gateway resolves `OPTIONS`
**per route**. That had never been tested with a same-subtree absent-path control
on any `clcloud.*` host. On `clcloud-trials.minimed.com`, under
`/connect/carepartner/v2/`, it now has: an empty-body `OPTIONS` to the fabricated
name `zz-ap-absent-4821` → **`403` `MissingAuthenticationTokenException`, 42 B,
`f249b63cb2fcb66b…`**, the same name one segment deeper → the same `403`, and
`discover/android/3.6` → the same `403` — while `v2/display/message` answered
**`200`, 0 B, `ACAO: *`, `ACAM: OPTIONS`**, three cells away, in one run. So on
that subtree the `200` **is** path-specific and the row above carries real signal
there (OBSERVED, [findings-log/2026-11-11-area-ap-trials-options-specificity/FINDINGS.md
§3–§4]). **Scope, because one subtree is not a family:** one host, one subtree,
two fabricated depths; `.com`, `.eu` and every other base were **untested** for
this by that pass, which is why it named a successor.

**And the per-route reading is a REPRODUCTION, not a single observation (measured
2026-11-11, area AZ).** The same nine fabricate-vs-real pairs were re-run on all three
cumulus hosts with the same fabricated literal, and **18 of 18 cells match the earlier pass
on status, byte count, full body digest, `ACAO`, `ACAM` and `x-amzn-errortype`** — nine
fabricated siblings still `403` at `f249b63cb2fc…`, nine leaves still `200` / 0 B /
`ACAO: *`. A fabricated name one segment **below** the leaf also answered the same `403` on
two of the three hosts, so the leaf-depth control was not a depth artefact (OBSERVED,
[findings-log/2026-11-11-area-az-options-stability/FINDINGS.md §3–§4]). **Bound, and it is
the interval:** the gap was **10.23 h**, not the 24 h that pass's own closure condition asked
for, so this is stability over ten hours and **not** over a day — nothing here measures the
gateway's deployment cadence. ⚠ **The mechanism of the preflight remains unestablished and
this pass did not attempt it:** an edge-generated `OPTIONS` reply and a per-route
registration table predict every cell an unauthenticated request can send, and no observed
response field distinguishes which layer answered (INFERRED).

**What the path axis does and does not show — read this before reusing the number.**
The recorded path and the certainly-absent path are byte-identical here, but that is **not**
a path-conditionality result: **all 8 cells returned the same no-route envelope, so nothing
was ever matched** and the question is untested, not answered. What it does show is that
**`ACAO` does not discriminate between a path a prior pass recorded and one the gateway has
never heard of.** An earlier draft of this paragraph said "neither method-conditional nor
path-conditional" and the log's own table did not support the second half — `AGENTS.md` §6 item 5.

**Scope, stated because it is load-bearing: no `clcloud.*` host was probed**, and `clcloud.*`
emits **no** CORS at all on the same error — `regression/hurl/04-deep-surface.hurl:182` records its
negative cells as "All GET+OPTIONS 403 with MissingAuthenticationTokenException and no
CORS", and `:444` **asserts** `access-control-allow-origin` *not exists* on a `401` carrying
`x-ca-err: 990`. Same error family, opposite header behaviour, different stage, already
pinned. So **the header is a property of the stage's configuration, not of the error type**,
which is exactly why it cannot be read as evidence about a route, and **"emitted only on
`OPTIONS`" is excluded for `commoncore*`, not globally** — `04-deep-surface.hurl:424` still lists that reading
as unresolved on `clcloud.*`. One more instance of the `allow-methods` warning above: the `*`
sits on a **no-route** response, so it describes the stage rather than any route's methods.
`allow-methods: *` on a `403` here is not a method list and is not read as one. The one positive
direction on the bare gateways: on `dialog-lite`, `500
InternalServerErrorException` proves a path **is** matched (the Lambda raised),
which is how the stage-wide catch-all was identified; on `patient-timeline` 403
positively confirms *no* GET/OPTIONS route [source: AWS-GATEWAYS §2, §11].
`x-cache: Miss/Error from cloudfront` tracks the same split but is a weaker,
derived signal — keep `x-amzn-errortype` as the authority. **Latency is not an
oracle**: host dominates, not version [source: VERSION-AXIS §1].

## 3. Oracle B — the portal family (reliable)

On `carelinkhp.*` / `/hcp/*` the status set **is** reliable, because the SPA
fallback is distinguishable by content-type and the namespace is case-sensitive
[source: HCP-SCHEMA §3, §4]:

| Response | Meaning |
|---|---|
| `200` + `application/json` | key exists, published unauthenticated |
| `401` + `InvalidToken` | **key exists but is token-gated** |
| `404`, 0 bytes | **key does not exist** |
| `412`, 0 bytes | header check failed (missing/invalid `X-System-ID`) |
| `405` | exists, POST-only |
| `200` + `text/html` + 5518 B | SPA fallback — says nothing about existence |

Validated with a positive control: `…/public/personal/media/config/eu` → 401
(exists, gated) versus `…/public/personal/media/config` → 404 and a fabricated
key → 404. And with a case control: `CSU.CONTROL.CODES.SETTINGS` → 404 while
`cua.control.codes.settings` → 200, so a lower-case 404 is a true absence. Two
controls convert 28 "not found" verdicts into a defensible negative
[source: HCP-SCHEMA §4, §7].

**What neither oracle can prove:** content behind a gate; and on the `configs/v1`
S3 bucket, `AccessDenied` is returned for absent keys too — a 403 there is
indistinguishable from "exists but unreadable", so the honest phrasing is "no
evidence of existence", never "confirmed absent" [source: CONFIG-NS TARGET 3;
AUTH-TENANT-FINDINGS §6].

### Oracle C — the Auth0 tenant family (two 404s, not one)

Added 2026-10-12 from area I's controls. The `carelink-login.*` hosts are
Auth0's tenant front door, and they answer a `404` in **two structurally
different ways**. Discriminating on status alone — the advice everywhere else on
this page — collapses both into "not found" and loses the distinction.

| Signal | Meaning | Verdict |
|---|---|---|
| `404` + `content-type: text/plain; charset=utf-8`, 10 B, **`x-auth0-not-found: 1`** | the tenant's front door **does not know this path** | absent — unrouted |
| `404` + `content-type: application/json; charset=utf-8`, 60 B, `cache-control: no-cache`, **no** `x-auth0-not-found` | reached Auth0's API layer and a handler had nothing to return | **routed, resource absent** — a different claim, and for an endpoint a document advertises, the one worth making |
| `200` + `application/json` | the document exists | live, public |

`x-auth0-not-found: 1` is the better oracle on this host family: it appears on
the unrecognised path and on **nothing else** across area I's 19 responses, so
it identifies "this path is unknown to the tenant" where a status code cannot.

**INFERRED, and it matters that it is labelled:** that the two signatures
correspond to two different *routing states*. Observed is the separation; the
meaning assigned to it is not. Nothing in area I depends on the reading — only on
the fact that the two shapes are distinguishable, which lets a sweep say "absent"
and "advertised-but-absent" as different verdicts rather than one.

**Establish it per host.** One host's 404 proves nothing about the next host's
front door, which is why area I spent a second control on a differently
configured tenant and recorded both digests rather than assuming
[source: findings-log/2026-10-12-area-i-auth0-tenant-behaviour/FINDINGS.md §4].

## 4. The trap list

| Trap | Detail | Fix |
|---|---|---|
| Parked wildcard namespaces | `*.carelink.{eu,com}` and `*.clcloud.eu` are wildcard DNS on parking operators — a random, certainly-unregistered string resolves and 302s to a parked page; a Let's Encrypt wildcard reissued on a ~90-day cadence injects the names into every CT scraper. 49 collected names are false positives | never attribute a name from this space to Medtronic; the proof is a name that cannot exist [RECON-SUBDOMAINS §3; PROBE-FINDINGS deep §8] |
| 5518-byte SPA fallback | **Prefix-scoped, and on FOUR hosts** — `carelinkhp.minimed.eu`, `carelink.medtronic.{com,eu}` and `carelink-support.medtronic.com` return 200 `text/html`, exactly 5518 B, for any unknown path **at the apex or under `/app/`**, including fabricated chunk names (225 copies of `index.html` nearly entered the chunk sweep). **It stops at `/hcp/`**: `/hcp/<absent>` is a real `404` (0 B, **no `Content-Type` header at all**) and `/hcp/configuration/<absent>` is `405 + Allow: POST, OPTIONS` — on all four, `carelinkhp` included | status **is** an oracle under `/hcp/` and is worthless at the apex and under `/app/`. **5518 B is not a fingerprint** — the clinic build serves `sha256 0f2c5f62…` and the support build a different 5518 B body `f637c8d0…`, differing in the two content-hashed bundle names; discriminate on the **digest**. `carelink.medtronic.eu` serves the same page gzipped, so compare sizes after decompression [CHUNK-CORPUS; CONFIG-DEEP TARGET 5; findings-log/2026-11-10-area-ak-portal-spa-fallback/FINDINGS.md §8] |
| **A committed filename list is not a URL list** | webpack's `f.u` is `(2076===e?"common":e)+"."+{12:"…",…}+".js"` — it emits **one chunk id under a different NAME**, in the patient build *and* the clinic build (same special case in both runtimes). Area V's committed `chunks.txt` therefore lists that chunk under its id, and the id form answers **404** — byte-identical to the certainly-absent control — while the emitted name answers **200** / `application/javascript`. A sweep that trusts a committed list closes on "N cells carry a verdict" with one verdict about a file that does not exist, and the defect is invisible to any control that does not compare the list against its generator | **re-derive the filenames from the runtime's `f.u` and diff by HASH, not by name** — a name diff cannot tell "same file, wrong name" from "two different files". The hash is the join key; the name is what moved. Compare the re-derived list to the committed one *before* the sweep, and re-request any cell whose name differs (2026-10-13: 1 of 211, 21,157 B, `de1f782d…`) [findings-log/2026-10-13-area-k-patient-chunks/FINDINGS.md §2; `recon/JS-API-SURFACE.md:1118` for the clinic build] |
| Unconditional gzip | `carelink.minimed.eu` serves gzip ignoring `Accept-Encoding` (RFC 9110 §8.4); hurl's jsonpath returns `none` because hurl only decodes what it asked for — which is why the config regression is a shell script, not a `.hurl` file | `curl --compressed`, or decompress locally; do not re-request [HURL-05 header; README rule 6] ⚠ **Both readings given, 2026-10-13 (area K) — the HAZARD is confirmed; the MECHANISM sentence is not what was observed today.** Across **215 responses** on that host, one host, one run: **183 carried `content-encoding: br` (brotli), 32 carried none at all, and 0 carried gzip.** The 32 uncompressed are the small bodies — including both 196 B 404s — which the server is evidently declining to compress. So today it negotiates **brotli** when it compresses and sends **identity** otherwise. **The rule is unchanged and if anything more pressing**: `curl --compressed` is what made this sweep parse, and brotli is decoded less universally than gzip, so a client handling only gzip fails *harder* than this row suggests. **Not claimed:** that the server has stopped emitting gzip — that would need captures taken *without* `--compressed`, which this repo does not hold. One day, one host, one request shape [findings-log/2026-10-13-area-k-patient-chunks/headers] |
| `index.commoncrawl.org` unreachable | both attempts failed (`curl (56)` / `(52)`) while `data.commoncrawl.org` over the identical TLS path worked — a host-level failure, not rate limiting. ⚠ **Reachability is a fact about a host at a time, not a property: it answered 200 here on 2026-10-13 (`collinfo.json`, 35 226 B, 128 crawl indexes). Do not generalise either direction** | used the bulk path (binary-search `cluster.idx`, ranged `cdx-NNNNN.gz` fetches); coverage capped to two crawls instead of ~100, and that cap is stated rather than papered over [COMMONCRAWL §0–§1]. Area M then re-derived it through the API and **found the cap was load-bearing**: see the next row [findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md §1] |
| **The CC index API fails ~28% of the time, so one query never settles a zero — and a covered host is not protected** | Area M: **17 of 61** requests answered `502` ×6, `504` ×7, `400` ×2, `503 SlowDown` ×2 — nginx `text/html` gateway pages, an S3 rate-limit body, and one HTTP **400 whose body is a Python `RemoteDisconnected`**. ⚠ **CORRECTED 2026-10-13 (verifier round 1): this row originally read "0 of the 20 queries against hosts known to be covered ever failed". That was false and is retracted.** `seq 50`/`53` query `carelink.minimed.eu` on `CC-MAIN-2018-39`, a host `seq 42` had returned 200 for **32.6 s earlier**; both failed. **Counting rule first** (`failclass.py`): only a **record-form** query names a host, so classify each row by what the ledger had established about that host on that crawl *before the row was sent* — covered / absent / indeterminate / n/a. **Result: 2 covered, 0 absent, 13 indeterminate, 2 n/a.** The absence answers remain **`404` + `{"message": "No Captures found for: …"}`** and **`200` + `{"pages": 0, "blocks": 0}`**, each established behind a positive control first | **treat `502`/`504`/`503`/`400` from this API as a failure and re-issue it — never as an absence.** **A gateway error on a host whose coverage was never established carries no information in either direction**: it is neither a coverage failure nor an absence, and a fabricated sibling of a covered host inherits nothing. **And coverage is not a shield** — 2 of 2 queries for a just-proven-covered host still failed. Re-check reachability at the start of a pass rather than inheriting an older pass's conclusion either way [findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md §2 Correction, §5] |
| `curl -d` forcing POST | an earlier "GET vs POST" matrix was wrong because `-d` forces POST — cases labelled "GET with body" were actually POSTs | re-probe with a clean GET and discriminate on `x-amzn-errortype`, **not** the status. There is no `Allow` header to fall back on: across all 42 captured `clcloud.*` responses on disk (26 from 2026-10-11, 16 from 2026-10-12) **not one carried `Allow`**, so the GET probe is the only method authority this host family offers [METHOD-FACTS §Correction]. **That is a fact about `clcloud.*`, not about the vendor's edge, and must not be generalised:** on the `carelink.*` **patient** plane `Allow` is common — `/patient/monitor/data` carries `Allow: HEAD, GET, OPTIONS` and `/patient/dataUpload/recentUploads` carries `Allow: POST, OPTIONS` ([`06-patient-api-surface.md`](06-patient-api-surface.md)), though `/patient/connect/data` carries none. Area O found it is **per-route** there too: across 24 responses on `/patient/reports/*` it appears on **9 of 24**, exactly the POST-only `405`s, and on no `401`, `400` or `404` [findings-log/2026-10-12-area-o-reports-namespace/FINDINGS.md §6a] |
| CORS `allow-methods` read as a method register | `access-control-allow-methods` is gateway CORS configuration, not the route's registered methods. `carepartner/v13/display/message` advertises `OPTIONS` and is GET-capable (`GET` → 401 `UnauthorizedException` + `x-ca-err: 990`) on all three hosts | settle method registration from the **GET probe**; treat `allow-methods` as corroboration. The header is also not canonicalised: two routes that are *both* GET-403 and OPTIONS-200 advertise different lists, in different orders, with different allow-headers (OBSERVED: `csr/v2` → `OPTIONS,POST`, bare `v2` → `POST,OPTIONS` + three extra allow-headers) [findings-log/2026-10-12-csr-cross-host/FINDINGS.md]. Area Z then showed the header is a **per-route constant** — 9 of 9 cells per route across 3 hosts × 3 `Origin` conditions, never varying by request — while `ACAO` itself is the literal `*` in **45 of 45** cells and is **not** an echo of `Origin` [findings-log/2026-10-12-area-z-origin-reflection/FINDINGS.md §4–§5]. Pin the **exact** value, not `contains "POST"`: a reordering of the same method set is a change this header makes and a `contains` assertion cannot see. The two orderings are now pinned verbatim in `04-deep-surface.hurl`, and `Allow: POST, OPTIONS` on a report route is pinned verbatim in `03-patient-api.hurl` |
| jq `//` swallowing `false` | a country sweep conflated "key absent" with "value false" | re-derive with `has()` [PROBE-FINDINGS deep §8] |
| Mis-offset CDX fetches | an earlier pass's computed byte ranges landed on alphabetical neighbours; the `raw-*.cdx` artefacts look like results and are not. **The corrected replacements were re-fetched verbatim by area M and one is still mis-bounded, in the opposite direction:** `cdx-00101.gz` 45 560 954–47 031 753 starts exactly on its recorded bound but ends at `com,medtryck)/…`, past its recorded upper bound `com,medtronicdiabetes,origin)`, so that 15 000-record artefact holds other domains too. `cdx-00102.gz` reproduces at both ends; the 2024-42 range could not be fetched at all (`503 SlowDown` ×2). **And the first pass's ranges are not re-derivable — the defect is recorded without the numbers** | fetch a candidate range and read its own first and last SURT keys before trusting what came back — a correct range begins on the bound you computed and ends on the bound you recorded. Record the byte offsets **and** the boundary keys for any range you keep, or the correction is not re-derivable later [findings-log/2026-10-13-area-m-commoncrawl-cdx/FINDINGS.md §4; COMMONCRAWL §1] |
| Self-measurement artefact | `deep-matrix.jsonl`'s `x-api-key: "len=10"` is the length of the scrubber's own `[REDACTED]` placeholder — the pass measured itself | length column ignored; further scrubbing added [CONFIG-DEEP §Measurement artifact] |
| A gap below the harness's own declared `sleep` | **Observed in four passes, same signature, and area Z makes it five occurrences in one run — but area O breaks the pattern's premise, because its harness never called the sleep at all.** In areas B, X and Z each `req()` ends with an unconditional `sleep 2.5` and timestamps with `date` *before* `curl`, so a same-host gap **cannot** be under 2.5 s — yet area B measured 2.033 s, area X measured **2.291 s** (`clcloud.minimed.eu`, req 12→13), and **area Z measured 5 such gaps out of 48, minimum 2.042 s** (2.044 / 2.449 / 2.042 s on `.eu`, 2.470 s on `.com`, 2.449 s on `-trials`). All satisfy the repo's real `>=2 s` floor, so none is a rule breach. **Area O is not in this class and must not be counted as if it were:** it *declared* `DELAY=2.5` and the `sleep` was never emitted, so all 21 of its same-host gaps are sub-floor by construction — a **rule breach**, not a timing artefact ⚠ **Area K exhibits the signature too, and re-deriving this page's own pass list is the larger finding: the list is 11 passes, not six or seven.** Its 214 gaps split **22 under the declared 2.5 s and 7 under the 2 s floor by `date`, against 0 and 0 by kernel mtime**, with **16 impossible durations** and 22 bodies written before their own `t_sent` — so the rule the next row states applies, and **K's 7 are artefacts of that corruption and are not added to the 22**, which stays five passes, on the same ground as the CORS pass above. Every figure here was re-derived from `results.jsonl` by a second implementation (`spacing-recheck.sh`, **zero requests**). **The pass's own worst number was its validation, and that is the transferable part.** Its span check compared `max(max(sends),max(mtimes)) − min(min(sends),min(mtimes))` against `max(mtimes) − min(mtimes)`; that difference **telescopes to the first row's own latency**, so every interior timestamp cancels and the check could not detect a corrupted series short of total collapse — **a number that cannot fail is not evidence, however small it comes out** (`AGENTS.md` §6 item 2). Replaced by a **per-gap** comparison, which fires: max **0.873 s**, **20 of 214 gaps disagreeing by >0.5 s**, each named. **When validating one clock against another, compare them where they differ, not at their endpoints.** ⚠ **The pass list, re-derived — and neither ordinal this page published survives it.** Eleven passes show a sub-declared gap on their own `t_sent` series: **B 1** (2.033 s), **X 1** (2.291 s), **Z 5** (min 2.042 s), **O 21**, **D 14** (min 1.642 s), **J 2** (min 2.395 s), **Q 2** (min 2.014 s), **E 4** (min 1.770 s), **F 1** (1.803 s), **CORS 1** (2.273 s), **K 7** (min 1.835 s). Ordering by the commit time at which each pass's `FINDINGS.md` entered the repository — the only ordering proxy on disk, and **INFERRED**, since it dates the write-up and not the probe — yields B, X, Z, O, D, J, Q, E, F, CORS, K, which makes **F the ninth** and **O the fourth**. **So F's *sixth occurrence* and O's *sixth pass to exhibit the signature* are superseded by the list rather than confirmed**, and both sentences are kept above rather than edited away (`AGENTS.md` §3). **Three passes this page never named exhibit the signature — E, J and Q** — each against its own committed `spacing.txt`. **Q's instance is on `api.github.com`, not a vendor host**, which is the point rather than an excuse: the defect is in the harness's clock, and it does not need Medtronic's edge to happen [findings-log/2026-10-13-area-k-patient-chunks/spacing.txt](../findings-log/2026-10-13-area-k-patient-chunks/spacing.txt); re-derived in [spacing-recheck.txt](../findings-log/2026-10-13-area-k-patient-chunks/spacing-recheck.txt)]| Record the measured floor and the sub-declared gap in the pass's own accounting, **never rounded away**, and do not assert a cause. Area B's INFERRED reading was a transient backwards clock step (the error appears then cancels against its neighbour); that is **not** established, and a post-hoc edit to `run.log` would produce the same arithmetic, so neither candidate is excluded. Open: *why does a sub-declared gap appear at all?* — **n = 4 passes, 9 occurrences as of area O (B, X, Z and O). Area D's own run adds 14 more, so across five passes the figure is 23 — see the next row, which carries D's 14. Zero requests needed, answerable entirely from timestamps already on disk.** ⚠ **Corrected 2026-10-13 (area F, verification round 2) — the figure above does not sum, and neither did the "9".** Kept verbatim rather than edited away, because a correction that silently replaces another pass's sentence is a retraction (`AGENTS.md` §3). **The counting rule, stated because it was never written down:** *a sub-declared gap is one same-host consecutive pair, measured on the pass's own timestamp series, below the delay that pass declared it would hold — counted only for passes whose harness actually emitted the sleep.* Under that rule the three passes named above are **B 1 + X 1 + Z 5 = 7**, not the 9 stated; **7 + D's 14 = 21**, not the 23 stated; and **21 + area F's 1 = 22**. **The "9" is not reconstructible from any counting rule I can state**, and I am not going to guess which pass it was counting — area O contributed 21 gaps by construction, which fits 9 no better than 7 does. **Both figures were wrong by the same arithmetic, and neither was carried forward.** ⚠ **Area O showed the in-band timestamps are not always trustworthy**, and shipped a better oracle: `date` read before curl can come back **later** than the body curl then wrote, which makes `mtime - t0` negative and manufactures a gap that never happened. **Prefer the body-file mtimes and cross-check against `t0`; if `mtime - t0` is negative, the `t0` is corrupt, not the request concurrent** [findings-log/2026-10-12-area-o-reports-namespace/FINDINGS.md §1a]. Not filed as a `docs/11` area because **every letter A–Z is now in use** and a two-letter heading is invisible to the gate's area checks (verified against its own regexes), so adding one would leave the priorities page's stated count disagreeing with its own contents (⚠ **superseded 2026-10-16**: two-letter headings now count — `docs/11` → "Why there is no area AA" → Amendment 2026-10-16) ⚠ **ANSWERED 2026-10-12 by area D, and not the way it was framed:** the gaps were not sub-declared at all — the `date` series is the faulty instrument (that pass recorded 11 negative request durations, which is impossible), while the kernel mtime series shows **0 of 118 gaps under 2.5 s**. The mechanism by which `date` misreports is still **not** established and no cause is asserted; a post-hoc edit to `run.log` remains indistinguishable. **See the next row for the method and its counting rule.** ⚠ **Sixth occurrence, area F, 2026-10-13 — and it is the cleanest instance yet, because the two oracles disagree on exactly the row that is provably corrupt.** 21 same-host gaps; the harness `t_sent` series shows **1 gap under 2.5 s (1.803 s, seq 11→12)** while the kernel body-mtime series shows **0 of 21 under 2.5 s**, minimum **2.542 s**. The `date` series on that very row records a **negative duration of −0.740 s** (`t_done` before `t_sent`), and its body mtime precedes its own `t_sent` by −0.744 s, while all 23 other rows carry positive durations and positive offsets (**0.045–0.547 s**, corrected 2026-10-13 on verification — this first read 0.125–0.547 s from the four rows printed during the run; seq 2 is the true minimum at +0.045 s). So the two independent series conflict **only** where the harness clock is demonstrably wrong — which is the strongest form of the cross-check `docs/09` §4 asks for, because it is not merely that the mtimes look better, it is that they differ *exactly* on the impossible row. **The occurrence count for this class is now five passes and 22 gaps** — B 1, X 1, Z 5, D 14, F 1, which sums — **under the counting rule stated in the previous cell of this row. Area F is the fifth pass whose harness emitted the sleep.** Area O remains the sixth pass to exhibit the signature and contributes **0 to this class**: its 21 sub-floor gaps are by construction and are counted in the class this row already isolates, which is why folding it in is what produced the arithmetic that had to be corrected above. **F's single gap is the smallest recorded anywhere in this repo, and it is a timing artefact rather than a rule breach** — the mtime floor clears the real `>=2 s` floor with no exception. **No cause is asserted for the corrupt row**, for the reason already stated above. ⚠ **The sentence area F ended that paragraph with is RETRACTED as this page's trustworthiness test on 2026-10-13, and is kept verbatim rather than deleted, because a check this page published once and then retired is evidence (`AGENTS.md` §3):** *"The mtime series is **validated, not assumed**: its span is 75.880 s against `t_sent`'s 75.655 s, agreeing to 225 ms, which is the trustworthiness test this page sets for the mtime series."* [findings-log/2026-10-13-area-f-timeline-config/FINDINGS.md "Method"] That subtraction is **arithmetic with no discriminating power** — `mtime_span − t_sent_span` is identically `dur[n] − dur[1]`, computed from the two `date` series alone and never from an mtime, so it comes out small or large according to how long the last request happened to take and cannot tell a sound mtime series from an unsound one. **The trustworthiness test this page now sets is the `t_done` comparison, and it is stated in full in the next row.** ⚠ **One more pass exhibits this signature — 2026-10-13, the #61 CORS-method pass — and it contributes 0 to the count above, which is the point of the rule the next row states.** The passes before it are B, X, Z, D, O and F. **No ordinal is claimed for this one, because this page's own do not agree at this point** — F is called the *sixth occurrence* and O the *sixth pass to exhibit the signature* in the two paragraphs above, so there is no seventh-occurrence figure to inherit — and a count nobody can reproduce is the defect this row exists to correct (`AGENTS.md` §6 item 7). 6 same-host gaps in the attempt the kernel mtimes cover: the harness `t_sent` series shows **1 under 2.5 s (2.273 s, seq 23→24)** and the kernel body-mtime series shows **0 of 6 under 2.5 s**, minimum **2.737 s**. The row that manufactures the apparent gap is `seq 23`, which records `t_sent` 15:50:51.525 and `t_done` 15:50:51.191 — a **negative duration of −0.334 s**, which is impossible — and the kernel mtimes read 2.753 s on that very pair; `seq 18` is the mirror image, 0.42 s later than its own body write. So the two series again conflict *only* where the harness clock convicts itself, exactly as they did for area F. **Its one nominal sub-declared gap is therefore an artefact of that corruption and is not added to the 22 above**, which stays five passes and unchanged; adding it would count a clock fault as an occurrence. That is the same shape as area O's exclusion (the sleep was never emitted) reached by a different ground (the series is provably impossible), and the two are counted apart on purpose [findings-log/2026-10-13-cors-method/spacing.txt] |
| **The `date` series itself is the suspect** — use body-file mtimes instead | **Area D answered the open question above, and the answer was that the instrument is the problem.** That pass made the same finding four passes running (14 gaps under 2.5 s, min 1.642 s) **and recorded 11 of 119 requests with a NEGATIVE duration** — `t_done` earlier than `t_sent`, which is impossible — so those timestamps cannot all be faithful. **The settling evidence was on disk the whole time and nobody looked:** `curl -o bodies/cc-XX.json` makes the **kernel** set each body's mtime at write time, and that series is independent of the harness's clock. Measured: **118 gaps, min 2.575 s, max 2.636 s, 0 under 2.5 s and 0 under the `>=2 s` floor** (OBSERVED, [findings-log/2026-10-12-area-d-country-sweep/spacing.txt](../findings-log/2026-10-12-area-d-country-sweep/spacing.txt)). **So the answer is: the requests were spaced correctly and the `date` readings are what moved** — which does **not** explain the mechanism, and no cause is asserted for it. ⚠ **One more pass exhibits the signature, and it is the first to settle this class by correcting the check the row above published rather than by adding another occurrence** (2026-10-13, the #61 CORS-method pass): `seq 23` records `t_sent` 15:50:51.525 and `t_done` 15:50:51.191 — a **negative duration of −0.334 s**, which is impossible — and it is exactly the row that manufactures the apparent **2.273 s** gap in the `t_sent` series where the kernel mtimes read **2.753 s**; `seq 18` is the mirror image, 0.42 s later than its own body write. Measured floor on the mtime series: **2.737 s, 0 of 6 same-host gaps under 2.5 s** (OBSERVED, [findings-log/2026-10-13-cors-method/spacing.txt](findings-log/2026-10-13-cors-method/spacing.txt)) | **When the harness writes response bodies, measure spacing from their mtimes, not from `date`.** **Counting rule:** one gap per consecutive pair **in request order** (from `run.log`), measured `mtime[n+1] − mtime[n]`, including error envelopes; N bodies give N−1 gaps. **Validate the series before trusting it** — git does **not** preserve mtimes, so on a fresh clone or `git archive` every body carries the checkout time and the spread collapses to 0.0 s; a trustworthy run's mtime span **equals the harness span** (area D: 304.9 s both ways). Report the `date` series alongside, never instead. ⚠ **CORRECTED 2026-10-13 (the #61 CORS-method pass) — the validation this row and the row above published does not survive its own arithmetic, and the trustworthiness test this page sets changes with it.** Both sentences are kept above rather than deleted, because replacing a check this page published is a correction, not a silent edit (`AGENTS.md` §3). (i) *"a trustworthy run's mtime span **equals the harness span**"* is true and silent about which harness series: `t_sent`, `t_done` and the mtime series have three different spans and only one of them can corroborate a body write. (ii) The check the previous row published for this class — *"its span is 75.880 s against `t_sent`'s 75.655 s, agreeing to 225 ms, which is the trustworthiness test this page sets"* — is **retired**: `mtime_span − t_sent_span` is identically `dur[n] − dur[1]`, computed from the two `date` series **alone and never from an mtime**, so it is arithmetically incapable of telling a sound mtime series from an unsound one however small the number comes out. **The test this page now sets is the `t_done` comparison**, because a body-write mtime physically corresponds to the stamp taken when curl returns and to nothing else: the 2026-10-13 run agrees to **0.000294 s over a 19.651 s span**, and **per row to about −4 ms on 7 of 8** (the kernel stamps the body, curl exits, `date` runs), the eighth being the row its own harness convicts. **Validate against `t_done`, not against `t_sent`.** Two recording rules, both paid for by this pass: **record the mtime series at the resolution you measured at, and in the ledger** — git does not preserve mtimes, so a verifier on a fresh clone cannot re-derive it from the files, and this pass's own `body_mtime_epoch` is at **integer-second** resolution and cannot separate 2.737 from 2.744, so the re-derivable copy is the microsecond series printed in `spacing.txt` §1; and **restrict the counting rule above to same-host pairs**, because the rule is per host (this run's one cross-host pair, 2.999 s, is reported separately and is not part of the floor). **And the rule that makes the previous row's arithmetic consistent, stated because without it that row contradicts itself:** *where a pass's harness series is shown to carry an impossible duration, its sub-declared gaps are artefacts of that corruption and are not evidence of underspacing; the kernel mtime series is the counter.* That is why the 22 above is a count of **nominal** occurrences and not of established underspacing. **This rule is not applied retroactively to area D's 14 or area F's 1, which stand as recorded** — a rule published after a figure is written down does not re-derive it, and the asymmetry is stated here rather than smoothed over ⚠ **And the check that can fail is the per-gap one: compare the two series interval by interval, not at their endpoints.** Area K's span check is arithmetically incapable of detecting interior corruption, and the retraction above arrived **by a separate route** from the `t_done` test this cell sets, and agrees with it ⚠ **CORRECTED 2026-10-14 (area S independence audit): the word `independently` is withdrawn.** `AGENTS.md` §2.1 makes it a strength word requiring ≥2 **independent sources**, and both the retraction and this cell were produced by this repository — one author, two artefacts, independent count **1**. `by a separate route` says what the word was carrying [findings-log/2026-10-14-pool-s-independence-audit/FINDINGS.md §3 row 18] — **both endpoint comparisons are weak, in different ways.** The `t_sent`-to-`t_done` difference telescopes to the first row's latency; the mtime-span-vs-harness-span difference telescopes to the first row's latency plus the last. What discriminates is the per-gap difference `abs(send_gap − mtime_gap)` for every consecutive pair: on area K's 214 gaps that is max **0.873 s**, median **0.0145 s**, **20 disagreeing by >0.5 s**, each named [findings-log/2026-10-13-area-k-patient-chunks/spacing.txt](../findings-log/2026-10-13-area-k-patient-chunks/spacing.txt). **A two-clock validation that compares only the clocks' extents is a tautology wearing a number; run the comparison over the interval both clocks actually measured.** **And when a pass re-derives its own artefact, publish the disagreement, not only the match** — the single figure that moved here was a *median* reported as `sorted(x)[n//2]`, the upper-middle element of an even-length list, where the true median is the mean of the two central elements (0.0149 s against 0.0145 s) [spacing-recheck.txt](../findings-log/2026-10-13-area-k-patient-chunks/spacing-recheck.txt)]|
| A count the gate's regex cannot see | `README.md` stated **two** assertion counts. Line 440 reads `147 pinned assertions` and the gate reads it. Line 384-385 reads `` `regression/hurl/` holds **147⏎pinned assertions** `` — **wrapped across a line break inside a bold span**, so the gate's pattern `(\d+) pinned assertions` does not match it, the site was already satisfied by line 440, and the numbers check reported `ok`. It was reporting green about a value it had never seen | the numbers check is **not** evidence that every count site agrees — it only sees counts on one line with a single space before the phrase. Verify counts by re-running `scripts/measure_assertions.py` and grepping for the number yourself. **Not fixed here**: changing the gate's own pattern in the same PR the gate passed is a decision for a maintainer, not a side effect of a research pass |
| A leak scan that cannot see the file it was written for | The `machine-specific paths` pattern exists, fires correctly, and is named in `AGENTS.md` §7 — but **all three leak-scan modes choose their subjects by file extension** (`md`/`yml`/`yaml`/`sh`/`hurl`), so the **31 tracked `.txt` files — 30 raw `findings-log/` text artefacts, including all four `hurl-validation.txt` captures, plus `scripts/scrub-patterns.txt` itself — are read by no scrub pattern in any mode, `--all` included** (measured 2026-10-13, at `cd626d6`: the `--all` subject list holds 126 files, **0** of them `.txt`). Area B's captured `hurl` run carried an absolute home-directory path *and* the account name on `main` for exactly this reason, and issue #48's whole-tree grep found it in one command the gate never runs. **It is not diff-scoping:** that line was an *addition* when area B's PR was written, so a diff-scoped scan would have caught it had the extension matched — the same lesson as the row above, with the same shape | After writing a `.txt` artefact, screen it yourself against `scripts/scrub-patterns.txt`; the gate will not. **Widening the filter is deliberately not done here**, for the reason in the row above — a maintainer's decision, not a research pass's side effect — and it deserves raising on its own merits, because `--all` calls itself "check every tracked file" while reading 126 of the repo's 1216. These counts move as passes land; re-derive rather than trust them — count the lines of `git ls-files '*.txt'`, and of `git ls-files '*.md' '*.yml' '*.yaml' '*.sh' '*.hurl'` with `scripts/research-gate.sh` and `scripts/scrub-patterns.txt` excluded. ⚠ **The counts in this cell are stale and this pass does not vouch for them.** Measured 2026-10-15 at `076c040` (round 2 re-measured at the commit this cell ships in; the row's own counting rule is used verbatim): `git ls-files '*.txt'` returns **326**, not 31, and the `--all` subject list holds **208** files of **3 418** tracked — the row's own re-derive instruction still works, and `31`, `126` and `1216` are withdrawn as current. They are **not** re-derived here: this row is a `docs/09` §4 maintainer surface, `AGENTS.md` §1 makes a statement without a source a sentence to delete, and widening or re-deriving a check in the same PR the check passed is a maintainer's decision. The staleness is recorded by the pass that measured it ([findings-log/2026-10-15-gate-scrub-diffmode/FINDINGS.md §7], issue #134) and the re-derivation is carried as a successor in [`docs/11`](11-suggested-research-areas.md) — *area D, successor 2*. A second lane (C) reached the same judgement from the other side without editing this file, which is why it stayed stale. **The extension blindness this row describes still stands**; only the numbers moved. Note also that the two directions differ: `check_append_only` is **whole-tree and extension-agnostic**, so it *did* govern the redaction in this row's source file — the two checks do not cover the same files [findings-log/2026-10-12-area-b-v12-routing/FINDINGS.md] |
| A corpus count scoped to one host family | The CORS confound stood for two passes on a count that was right and a scope that was not: of 24 captured `200` heads, 14 carried `access-control-allow-origin` and the 10 that did not were labelled "on a different host surface" — **4 of them are `clcloud.*` discovery documents, across the three cumulus hosts (two on `.com`)**. The false premise propagated into five pages | before scoping any corpus count to a host family, resolve each counted item to its host **from the committed harness that fetched it**, not from the filename prefix. `disc-*` meant `clcloud.*`; `config-*`/`countries-*` meant `carelink.*`. The 4-of-10 table is in [`2026-10-12-area-b-v12-routing/FINDINGS.md`](../findings-log/2026-10-12-area-b-v12-routing/FINDINGS.md) §Correction — **not** in `2026-10-12-area-x-cors-separation/FINDINGS.md` §4, which covers only that pass's own 25 rows and names no capture. Separately: those four heads are **gitignored** (`published-pointers/.gitignore` lists `docs/`), so the 24/14/10 split cannot be re-derived from a clean clone |
| A ledger that cannot resolve the delay it claims | Area I's ledger timestamps at **1-second resolution**, so the 12 same-host gaps quantise onto 2.000 s and 3.000 s and the declared 2.5 s sleep is **unmeasurable from the ledger**. The measured floor of 2.000 s is a **lower bound**, not a measurement — the same class of defect as the sub-declared gap above, but quieter: that one produced gaps *below* the declared delay and looked like a clock fault, this one produces plausible-looking numbers that simply cannot answer the question asked | state the resolution next to the number ("measured floor 2.000 s **at 1-second ledger resolution**, which cannot resolve the declared 2.5 s") and point at the harness as the authority for the delay itself. Emit **millisecond** timestamps (`date -u +%FT%T.%3NZ`) in new harnesses. Do not report a 2.000 s floor as though it evidenced 2.5 s of spacing [findings-log/2026-10-12-area-i-auth0-tenant-behaviour/FINDINGS.md §Method] |
| A transcribed identifier mistaken for a disagreement | `carelink-login.minimed.com`'s second JWKS `kid` was recorded **20 characters long where the live string is 21** — one `Q` dropped, in two files at once. The companion defect on another tenant was a transposition, which `docs/02` §8 had already caught by holding both readings open; a **deletion** leaves only one reading, so no amount of cross-file comparison finds it | compare identifiers **in code** against a named `file:line`, never by eye — `findings-log/2026-10-12-area-i-auth0-tenant-behaviour/corpus-audit.py` prints observed-vs-corpus token matches with their locations. A recorded identifier that appears in no capture is not evidence of agreement. Both of area I's corrections were found this way, and **both were against the more thorough earlier pass** [findings-log/2026-10-12-area-i-auth0-tenant-behaviour/FINDINGS.md §6] |
| A prose count no check reads | `docs/11`'s "Every letter A–Z is now in use — N open plus M closed" states the page's own open/closed count, and **nothing compared it against anything**: `research-checks.py` cross-checks `config.yml` against the heading count only. It drifted **twice** — area Z fixed "20 open plus 6 closed" against a 19/7 page at `fbe5d9b`, and area M's closure moved 9/17 to 8/18 without touching the sentence, which three fix rounds then failed to notice | `scripts/research-checks.py` now parses the prose instead of the structure: every live (non-blockquote) "N open plus M closed" must equal the heading count, the Closed-table row count and `config.yml`. ⚠ **Amended 2026-10-16 (maintainer): `N+M=26` is retired** — the area namespace widens past Z (`docs/11` → "Why there is no area AA" → Amendment 2026-10-16), so ids may be one or two letters and the sum is unbounded; the check demands agreement at whatever total. Quoted history inside blockquotes is excluded — a correction quoting a past count is evidence, not a claim |
| A citation the gate cannot see | The gate's citation check scans `docs/*.md` + `README.md` + `AGENTS.md` as sources and reads `findings-log/` **only as valid targets**, so a broken cite inside a raw pass is structurally invisible — area O's log documents the blind spot at length, and two 2026-10-08 cites (a never-committed Files-table render listed under `recon/`; a correspondence draft excluded by design) stood broken beside it | `scripts/research-checks.py` now scans `findings-log/**/*.md` as sources too. A cite that dangles **by policy** carries a machine-readable exemption naming the reason — `<!-- allow-unresolved-cites: <path> — <reason> -->` — so a reader can tell it from a cite that dangles by mistake; an exemption without a reason fails, and a stale one warns |
| An `ok` printed below its own `!!` | `research-checks.py`'s config.yml check called `ok('…config.yml agrees')` at function-body level, unguarded — so a wrong count printed **both** `!! config.yml states 7 areas, measured 6` **and** `ok … agrees` in the same run. The exit code was honest (the `fail()` still set it), but the log read green line-by-line | the `ok` is now guarded by an `areas_fail` flag, the way the static-count check two dozen lines above already guards its own — the neighbour was the template, not a new invention |
| An append-only guard that never sees a new document | `check_append_only` handles **two** statuses — `D` at `scripts/research-checks.py:473` and `M` at `:476` — and **status `A` matches neither arm**, so the row falls through to `if not violations:` at `:482` and the check prints `ok` for a file it never read. No other status is handled (`R`, `C`, `T` likewise). **`A` is every new `findings-log/` document a research pass writes**, and because the diff is three-dot (`origin/main...HEAD`, `:461`) a document added on the branch and then **rewritten in place** by a later commit on the same branch still reports `A`, never `M` — so an in-place rewrite of a brand-new log, the exact audit-trail destruction the check exists to prevent, passes silently. **Reproduced 2026-10-13** in a scratch repo against a real `origin`: commit 1 adds a new dated pass document under `findings-log/` (status `A`), commit 2 rewrites that same file in place with no `## Correction (YYYY-MM-DD)` section — the three-dot diff still prints `A`, and `check_append_only()` prints `ok findings-log changes are append-only`. **The `M` arm is wrong in the other direction too, and the screen in the Fix cell depends on it.** Its test (`^## Correction \(\d{4}-\d{2}-\d{2}\)`, `scripts/research-checks.py:478`) matches neither of this pass's own headings — `### ⚠ Correction (2026-10-13)` (`FINDINGS.md:135`) and `## 5. Correction (2026-10-13)` (`FINDINGS.md:479`). Counting rule: every tracked `.md` under `findings-log/`, taken by `git ls-files \| grep -E '^findings-log/.*\.md$'` — **62** files, of which **19** carry a Correction heading at some level and **18** one this regex accepts, the single rejection being this branch's `FINDINGS.md`. (Note the counting rule: `git ls-files 'findings-log/**/*.md'` returns **61**, silently missing `findings-log/cumulus-v2-spike.md`, which sits at the top level.) So were the gate ever to see that file as `M` — which the screen below hands a reader — it would fail it, and the remedy would read as a false positive. **The regex is too strict; the headings are not changed to satisfy it**, and this is a second, independent reason widening this check is a maintainer's decision | "additions free" in the docstring is right *about the first commit*; it is not what the check enforces. A green append-only line means **no deletions, and no rewrite of a document already on `main`, without a dated Correction** — it says **nothing** about the logs your own branch is introducing. Screen those yourself: `git diff <first-add-commit> HEAD -- findings-log/` forces a `M` the gate cannot see — **and drop the `~1`**, because it walks the base back *past* the add, leaving the document absent at base so it reports `A` again and reproduces the exact blind spot the command exists to escape. Measured on this branch's own history, whose three-dot diff prints **88 `A`, 0 `M`, 0 `D`**: with `~1`, **121 `A` and 0 `M`** — no signal at all, and a reader who copy-pastes it concludes their rewrite was clean; without it, **33 `A` and 4 `M`**, the four in-place rewrites the gate cannot see, `FINDINGS.md` among them (added `d7f76f7`, rewritten at `5bad47a`, `1f278ee`, `b6e5efc`, `4320342`). **Not fixed here**, for the reason in the row above — widening a check in the same PR the check passed is a maintainer's decision, not a research pass's side effect |

## 5. Verification discipline — the four ways this project has been wrong

Each of these actually happened. Each produced a mechanism, not an apology.

**1. A claim without evidence.** The `pde/v3` status was recorded as 401 in the
notes when the live probe returned 403; a review round then "corrected" the
architecture doc from 403 to 401, and a later round marked it VERIFIED — four
rounds, all trusting the previous hop. Re-probed twice: **403**. The distinction
matters: on `clcloud.*` that body is a gateway-level rejection (the host does
not route the path at all), not an app-level token gate. **Fix:** re-probe the
numbers, don't re-read the notes; the correction-of-a-correction is recorded as
such [source: CLAIM-AUDIT §FOUND WRONG]. Same class: the METHOD-FACTS `curl -d`
artifact, and the S3-bucket 403 that was never evidence of non-existence even
though the conclusion it supported held [source: METHOD-FACTS; CONFIG-NS].

**2. A grep that hit without proving.** "Neither `main.js` nor `runtime.js`
contains a `sourceMappingURL` comment" was false — `hp-main.js` contains the
token at byte offset 1791807, as a `worker-loader` string literal, not a
directive. The conclusion (no source maps) survived; the stated reason did not.
Same class twice more: the apparent `ngp`/`guardian` matches in the clinic bundle
were zxcvbn dictionary noise (case-sensitive grep: 0 hits), and the patient
bundle's three "NGP" hits were Samsung user-agent strings. And once more in the
2026-10-10 drift sweep: a prose note quoted the family-map hash as `215e6671de09`
when it actually hashes to `8ce419a22fd3` on every artefact on disk and live —
the pinned regression assertion had been right all along and the hand-written
note was wrong, which is how it surfaced [source: DRIFT-AND-NEW §Documented
defect]. **Fix:** prove what a hit *is* — literal vs directive, byte offset,
case-sensitive control — and replace sampling with an exhaustive offline grep
plus 62 live probes and written reopen conditions; "values quoted in prose notes
are not evidence. The pinned assertion is" [source: CHUNK-CORPUS §source maps;
HCP-SCHEMA §4; recov/PATIENT-APP-VOCABULARY.md; JSMAP-HUNT §7; DRIFT-AND-NEW].

**3. A hash comparison over a lookup that silently returned null.** The
cross-region config comparison reported four "SAME" rows where only three were
same: the walker looked up dotted-nested paths with a single
`dict.get("a.b.c")`, got `None`, and hashed `None` — two genuinely different
values produced identical digests and looked like agreement. **Fix:** walk the
path segment-by-segment and assert the resolved type; `HURL-05` treats an
all-zero digest (`e3b0c442…`, the sha256 of the empty string) as a failure
rather than a comparison. "A hash check over a lookup that can silently return
`null` will manufacture consensus" [source: CROSS-REGION §Verification note;
HURL-05].

**4. A dead test-file typecheck.** In the bridge repo, neither `npx tsc
--noEmit` nor CI could see a type error in any test file — the base tsconfig
excludes `test/` — which is how a TS2322 in a test went unnoticed. **Fix:**
`tsconfig.test.json`, which has to restate both `include` and `exclude` (the
base excludes `test/`) and set `rootDir: "."` (the base sets `rootDir: "src"`);
verified by injecting a type error and watching CI's new step fail. Recorded
downstream in the consumer repo:
[source: [NovaLux12/carelink-bridge CHANGELOG #87](https://github.com/NovaLux12/carelink-bridge/blob/main/CHANGELOG.md)].

The generalisation behind all four: a check that *looks* like it ran is worse
than no check, because it converts a gap into a green tick.

## 6. The append-only log / canonical-docs split

`docs/` is canonical, synthesised, dated. `findings-log/` is append-only,
verbatim, dated — the audit trail. **`docs/` supersedes `findings-log/` where
they disagree**, and the logs are kept anyway, because conclusions were retracted
and re-derived and that history is itself evidence (a retraction you cannot see
is a claim you cannot audit) [source: README].

Practical consequences, all visible in this repo:

- Corrections are **appended, never edited away**: the `pde/v3` 403→401→403
  chain, the S3 scope widening, the source-map claim's wrong reason, and the
  four-tenant upgrade all live in the logs with their reasoning intact
  [source: CLAIM-AUDIT; SECURITY-FINDINGS addendum; CHUNK-CORPUS;
  AUTH-TENANT-FINDINGS §8].
- Claims are pinned by a regression suite so they fail loudly rather than rot:
  `regression/hurl/` holds 217 assertions (431 execute per run, counting the
  16-family loop expansion and hurl's status-line checks); exit 0 = the public
  surface has not drifted *past the pinned values* since 2026-10-08
  [source: docs/00-summary-the-map.md;
  findings-log/probe-2026-10-08/work/VALIDATION-RUNBOOK.md Tier 5].
- **⚠ Corrected 2026-10-12 — the counting rule counted INDENTATION as "inside
  the loop", and said 423 where 363 was right.** Area D added four checks
  inside an `if`/`else` in `05-public-config.check.sh`; they are indented, and
  the rule read indentation as loop membership, so it multiplied four
  once-executed checks by 16. `executed_05` went **61 → 125** and the derived
  runtime **359 → 423**, against the **363** the live suite printed. **Both
  numbers stood in prose** until the owner ruled it a rule bug rather than a
  prose bug. The rule is now **structural** — a check site is a loop site iff a
  `for`/`while`/`until` lexically encloses it — and measures loop structure, not
  layout. **The pre-fix figures (171/363) are stated here rather than at the count
  site above, which the merge corrected to 176/378 — so the retraction history
  stays visible**, and the evidence that the fix discriminates rather than merely
  differing: the old rule returns **1** loop site at base `b275e2b` and **5** on
  area D's branch, while the corrected rule returns **1** on **both**, and
  `executed_05_derived` (65) now equals the live `N passed` (65) without being
  told it. `scripts/measure_assertions.py --self-test` exercises the rule
  against 16 synthetic shell shapes and exits non-zero on any regression
  [source: scripts/measure_assertions.py header + `_loop_sites()`;
  findings-log/2026-10-12-area-d-country-sweep/FINDINGS.md §11]. The config
  checks deliberately pin the vendor's *current wrong* `lhpro` bound so a vendor
  fix breaks the test and updates the note [source: HURL-05].
- Where a pass's own evidence could not be written to disk, the log says so
  instead of implying it exists: the 2026-10-10 drift sweep is explicitly a
  **reconstruction from the agent's report**, "re-verify before treating any row
  as OBSERVED" — a provenance caveat, not a finding [source: DRIFT-AND-NEW
  §Provenance].
- Redaction rules (six of them in the README) exist because breaking them
  leaked something: never commit a credential, never publish internal hostnames,
  never publish raw archive captures, never report a parked-namespace name,
  discriminate on content-type not status, use `curl --compressed`
  [source: README §Rules].

## 7. Reproducing

The pass harnesses and machine logs are named in each source file and are the
authoritative artefacts: `vaxis-probe.sh` / `vaxis.jsonl` (oracle + 70-cell
sweep), `aws-gw-probe.py` / `gw-probe-results.jsonl` (cap + delay + scrub),
`hcp2probe.sh` / `hcp2-matrix.jsonl`, `deep-probe.sh` / `deep-matrix.jsonl`,
`cdx/q.sh` + `request-log.tsv` (archive passes), `locate.py` / `qr.sh` /
`ccparse.py` (Common Crawl bulk path), and `hurl/run.sh` + `05-public-config.check.sh`
(drift detection) [source: VERSION-AXIS §8; AWS-GATEWAYS §9; HCP-SCHEMA §1;
CONFIG-DEEP §cap; COMMONCRAWL §10; HURL-05]. Re-derive the oracle controls
before trusting any future 404 or 403 from these hosts [source: HCP-SCHEMA
§10].

## Addendum (2026-12-06, area AZ): the bare-collection `OPTIONS` negative is family-wide

Empty-body `OPTIONS /hcp/patients` answered **`404`, 0 B, no `Content-Type`,
no `Allow`** on `carelink.medtronic.com`, `carelink.medtronic.eu` and
`carelink-support.medtronic.com`, each preceded on that host by a positive
sibling `OPTIONS /hcp/patients/getPatient` → **`200` + `Allow: POST, OPTIONS`,
13 B, one digest** and by a certainly-absent child → `404` (OBSERVED,
[source: findings-log/2026-12-06-az-options-family/FINDINGS.md] §"Raw cells",
§"Controls as gates"). Together with area AT's `carelinkhp` cell, the bare
collection is unrouted on all four clinic hosts: Oracle A's "`GET 404` ⇒
absent" reading needs no scope note for a path that is also a prefix, because
the positive branch a `POST`-only handler would have produced did not occur.
The pass used **9 of a 9 cap**, controls first per host, `sleep 2.7` inside
per-host `flock -w 120`; kernel body-mtime spacing floor **2.799 s** with
**0 of 6** same-host gaps under 2.5 s, while the `t_sent` floor **2.092 s**
owes its single sub-declared gap to a row with an impossible negative duration
— the known corrupt-`t0` class, no cause asserted. No `POST` was sent, so
`Allow` is not read as a method register here.

## Addendum (2026-12-06, area BS): `Allow` is per-route on `/hcp/patients/`, and a cap that cannot price its own matrix is a design defect

Empty-body `OPTIONS` to four area-AQ POST-only literals — `addPatient`,
`linkPatient`, `updatePatient`, `unlinkPatient` — answered **`200` + `Allow:
POST, OPTIONS`, 13 B, one digest** on `carelink.medtronic.com` and
`carelink.medtronic.eu`, identical to AZ's positive `getPatient` control on
each host, while the fabricated `zz-bs-absent-3141` child answered a real
**`404`, 0 B, no `Content-Type`, no `Allow`** (OBSERVED,
[source: findings-log/2026-12-06-area-bs-allow-portability/FINDINGS.md]
§"Raw cells"). So BA's `HEAD, GET, OPTIONS` on two *GET-capable* leaves and this
`POST, OPTIONS` on four *POST-only* leaves are **two per-route values on one
subtree**; neither is a subtree constant, and a client cannot infer one leaf's
`Allow` from another's. **Not established for the third clinic host** — see the
defect below — and `Allow` is not read as a method register: no `POST` was sent.

**The transferable defect, stated because it cost the third host.** The claim
priced the matrix as `3 × (2 + 4) = 12`, which is **18**, and the pass followed
the literal itemisation (four subject cells per host) instead of its cap, so
the **12-request cap was consumed after two hosts** and
`carelink-support.medtronic.com` received no request. The repository's own
area text priced the same pass as **12 = 2 controls + 2 named literals per
host**. Rule for the next pass: **reconcile the itemisation against the cap
before the first request; where a claim's arithmetic contradicts its cap, the
cap and the repository's area text govern, not the claim's parenthesised sum.**
The pass closed by limit, carried the third host as successor **BW**, issued no
extra requests and revised no cap — a design defect in the harness, not a
vendor result (OBSERVED about this pass; the reading that support would match
is INFERRED and is not claimed).

Spacing, two clocks: kernel body-mtime floors **2.892 s** (`.com`, 5 gaps) and
**2.814 s** (`.eu`, 5 gaps), **0 of 10** same-host gaps under 2.5 s; the
`t_sent` series reads **2.062 s** on `.eu` because seq 11 carries an impossible
**−0.681 s** duration — the corrupt-`t0` class already described above, no
cause asserted, and the kernel clock is the authority. **12 of a 12 cap**,
`sleep 2.7` inside each per-host `flock -w 120`, controls first on both hosts
reached [source: findings-log/2026-12-06-area-bs-allow-portability/FINDINGS.md
§"Spacing — two clocks, reported separately"].
