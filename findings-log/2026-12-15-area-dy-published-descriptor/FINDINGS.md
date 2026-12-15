# Area DY — bounded web search for a vendor-published descriptor naming the `/hcp/` exclusion (2026-12-15)

**Verdict: NEGATIVE (bounded search). No vendor-published deployment descriptor, Helm chart, ingress/ingress-controller manifest, Apache vhost or public config names `carelink.minimed.eu` / `carelink.medtronic.eu` or an `/hcp/` exclusion, absence handler or `Location` handler for either.**

**Claim:** #380 · **Requests: 0 of a 0 cap.** (5 web searches + 1 page read; no request reached any vendor host.)

**Methods used:** bounded web search, 5 queries, then 1 page read of the single vendor-domain artefact that surfaced. No live GET to a CareLink host. **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request; web searches were sequential, spacing not asserted.

**Authorisation basis:** owner's standing instruction for autonomous run 2, 2026-12-15.

## 1. Exact queries and what each returned

| # | query | returned |
|---|---|---|
| 1 | `Medtronic CareLink Apache configuration "/hcp/" RedirectMatch Location carelink.minimed.eu` | this repo's own `HCP-CONFIG-SCHEMA.md`, `README.md`, `PR.md`, `docs/11`; a Medtronic AU quick-reference PDF; two `carelink.minimed.eu` FAQ/landing PDFs. **No config artefact.** |
| 2 | `"carelink.medtronic.eu" helm chart OR deployment yaml OR ingress OR kubernetes` | this repo again; clinicaltrials.gov, three PMC papers, an AU data-sharing page — all citing the host as a **URL users visit**. **No manifest.** |
| 3 | `Medtronic diabetes "ingress" OR "reverse proxy" carelink hcp exclusion Location header configuration published` | generic vendors only: Kubernetes ingress-nginx annotations, YARP header guidance, NGINX ingress docs, two StackOverflow threads, a ClassLink reverse-proxy article. **Nothing Medtronic.** |
| 4 | `site:github.com Medtronic carelink "hcp" ingress OR "virtual host" OR apache2 vhost configuration diabetes platform` | this repo, `carelink-bridge` issue #12, then unrelated `hcp` collisions (HashiCorp Boundary/HCP, a SaMD toolkit, Trio releases). **No vhost.** |
| 5 | `"carelink.minimed.eu" "/hcp/" redirect 302 Location not found database` | this repo; the same Medtronic AU PDF; **two peer-reviewed papers citing `https://carelink.minimed.eu/ipro/hcp/` and `.../ipro/hcp/index.jsp`**. |

## 2. The one PUBLISHED artefact that does assign host roles

**PUBLISHED**, vendor domain, fetched and read in full:

> Medtronic Australasia Pty Ltd, *CareLink™ Software Quick Reference Guide — MiniMed™ 700 Series Insulin Pump Systems*, document `8545 -092020`, © 2020 Medtronic.
> `https://hcp.medtronic-diabetes.com.au/sites/default/files/qrg-carelink-software.pdf`
>
> *"Patient: Go to http://Carelink.Minimed.eu — Clinic: Go to http://Carelink.Medtronic.eu"*

This is a **role split**, published by the vendor itself: the patient surface is `.minimed.eu`, the clinic surface is `.medtronic.eu`. It supports the *shape* of an explanation for why an `/hcp/` path might not exist on the patient host — the clinic portal was published on a different hostname. It is **not** a routing rule, does **not** mention `/hcp/`, and does **not** describe any exclusion, rewrite, `Location` or absence handler. It is coherence, not corroboration, and it must not be promoted into "the exclusion exists".

## 3. One third-party datum that keeps the question open

Two peer-reviewed papers **cite** `https://carelink.minimed.eu/ipro/hcp/` (PLOS ONE, `10.1371/journal.pone.0139973`) and `https://carelink.minimed.eu/ipro/hcp/index.jsp` (PMC11011674) as the iPro CareLink address they used. That is **third-party historical witness** that an `/…/hcp/`-shaped path on the patient host was cited as a real URL — consistent with the archived `/ipro/hcp/index.jsp` that `docs/11` records as answering `404` in a 2026 crawl. It is not vendor-published, it is `/ipro/hcp/` rather than `/hcp/`, and it says nothing about how the edge is configured. Under `AGENTS.md` §2.1 it is one source class, corroboration only.

## 4. Why this negative is bounded and not a proof

- A deployment descriptor, if one exists, is **internal**. Its absence from a public index is not evidence of absence, and this lane does not claim otherwise.
- Queries 1, 2, 4 and 5 returned **this repository** in the top positions. The index is dominated by the artefact under study, so recall beyond it is genuinely weak — a negative here has a narrower reach than the same negative would on a topic nobody has published about.
- No query reached a vendor host, so nothing here is OBSERVED about behaviour. Every statement above is PUBLISHED or third-party PUBLISHED.

## 5. Proposed successor

Not a search. Settling this needs an artefact public search cannot hold — an archived edge config, a vendor job posting naming the edge stack, or a public incident writeup. Park until one appears; re-running the query set is not a successor.

## 6. Search ledger

`probe.sh` carries the five queries and the one URL read, verbatim, for re-running.
