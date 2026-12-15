# Area BG — deeper `/hcp/<subtree>` bare-vs-slashed pairs are slash-insensitive (404 = 404) on both hosts; the `/hcp` asymmetry is root-only so far (2026-12-15)

**Claim:** #325 · **Date:** 2026-12-15 · **Requests: 12 of a 12 cap.** · **Revisions:** 0

**Evidence class:** **OBSERVED** (live unauthenticated GETs, one source — this pass).
**INFERRED** only where marked.

## 0. Accounting, stated before the finding

**Requests: 12 of a 12 cap.** Per host (2 hosts): two controls first
(known-live `pow.crm.settings` with `X-System-ID: ProWeb`; fabricated `/hcp/`
absent child), then four pair cells (`/hcp/user` vs `/hcp/user/`,
`/hcp/clinics` vs `/hcp/clinics/`). No token, no cookie, no `OPTIONS`, no
`POST`, no wordlist, no new host. **Methods used: `GET` only.** **Delay:** the `≥ 2.5 s` same-host floor is met by `sleep 2.7` inside the per-host `flock`; kernel body-mtime floor **2.791 s**
(`carelink.medtronic.eu`) and **2.854 s** (`carelink-support.medtronic.com`)
over 5 gaps each, **0 gaps under 2.5 s**. `results.jsonl` holds 12 rows.

## 1. Controls (first, per host)

| seq | host | request | status | bytes | Content-Type | body sha256 |
|---:|---|---|---:|---:|---|---|
| 1 | `carelink.medtronic.eu` | `GET` `/hcp/configuration/public/pow.crm.settings` + `X-System-ID: ProWeb` | 200 | 96 | application/octet-stream | `a977733a53ee0d5f…` |
| 2 | `carelink.medtronic.eu` | `GET` `/hcp/zz-bg-absent-3141` | 404 | 0 | (none) | — |
| 7 | `carelink-support.medtronic.com` | `GET` `/hcp/configuration/public/pow.crm.settings` + `X-System-ID: ProWeb` | 200 | 97 | application/octet-stream | `370e3bba0d28c540…` |
| 8 | `carelink-support.medtronic.com` | `GET` `/hcp/zz-bg-absent-3141` | 404 | 0 | (none) | — |

The 200 digests reproduce area BB's recorded pair (`a977733a…` / `370e3bba…`)
exactly; the absent control is a real 404 (0 B, no `Content-Type`).

## 2. Pair cells

| host | bare | slashed | comparison |
|---|---|---|---|
| `carelink.medtronic.eu` | `/hcp/user` → **404**, 0 B, no CT | `/hcp/user/` → **404**, 0 B, no CT | identical |
| `carelink.medtronic.eu` | `/hcp/clinics` → **404**, 0 B, no CT | `/hcp/clinics/` → **404**, 0 B, no CT | identical |
| `carelink-support.medtronic.com` | `/hcp/user` → **404**, 0 B, no CT | `/hcp/user/` → **404**, 0 B, no CT | identical |
| `carelink-support.medtronic.com` | `/hcp/clinics` → **404**, 0 B, no CT | `/hcp/clinics/` → **404**, 0 B, no CT | identical |

**Result:** every deeper pair is slash-insensitive (404 vs 404 on all four
pairs, both hosts). The two known-live host controls confirm the runs reached
the deployment. This closes BG **NEGATIVE** on the generalising hypothesis: for
these two named subtrees, whether a client normalises a trailing slash does not
change the response; the root `/hcp` (200) vs `/hcp/` (404) asymmetry
[source: findings-log/2026-12-05-bb-trailing-slash-hosts/FINDINGS.md] does not
reproduce one segment inside `/hcp/user` or `/hcp/clinics`.

## 3. Limits and assumptions (INFERRED)

- Both named subtrees answer 404 at every cell, so this pass cannot say whether
  a deeper **existing** page behaves like `/hcp` or like `/hcp/configuration`;
  it only shows that absent deeper paths do not inherit the root asymmetry.
- Two hosts, two subtrees (`/hcp/user`, `/hcp/clinics`), named from the shipped
  bundle's literals; the other two clinic hosts and the 15 other subtrees are
  unmeasured.
- The subtrees' 404 shape is the real Apache-style 404 (0 B, no CT) that the
  absent control carries — no fallback 200.
- One source (this pass); no strength word is used.

## 4. Successor

**CU — On a `/hcp/` subtree that actually answers a page (e.g.
`/hcp/configuration/public/pow.crm.settings` and its bare form, or another live
`/hcp/` route), does the bare-vs-slashed pair disagree — and is the root-only
asymmetry a property of the `/hcp` selector itself?** What is comparable: both
subtrees BG tested were 404 at every cell. Blocker: a bounded GET budget on the
same hosts; no token needed for the `pow.crm.settings` key. Closes when a live
deeper path's bare/slashed pair is scored the same way and compared with the root
pair. A negative counts. **Assumptions (INFERRED):** that a live deeper path
exists and is unauthenticated; that `/hcp/user` and `/hcp/clinics` remain absent.
**Non-duplicate:** BB measured prefix roots and the apex; BG measured two
deeper absent subtree pairs; neither tested a live deeper page.
