# Area BA — the two `GET`-capable `hcp/patients/` routes are portable on all three clinic hosts; one `400` body is not byte-portable

**Claim:** [NovaLux12/carelink-api-research#254](https://github.com/NovaLux12/carelink-api-research/issues/254) ·
**Date:** 2026-12-05 · **Area:** BA · **Branch:** `research/ba-patients-host-portability`
**Hosts swept:** `carelink.medtronic.com`, `carelink.medtronic.eu`, `carelink-support.medtronic.com` — all three, 8 cells each. `carelinkhp.minimed.eu` is **not** re-probed; its readings are area AS's.

Legend (`AGENTS.md` §2) — **OBSERVED** = seen in a live response · **PUBLISHED** = in a vendor document served without a login · **INFERRED** = reasoned, not seen.

---

## The answer in one paragraph

**The route verdicts are portable; one body is not.** On all three hosts, `GET /hcp/patients/care-partner/search` with `X-System-ID: ProWeb` answers **`400`, 237 B, `application/json`**, `GET /hcp/patients/otc-linking/allowed` with the header answers **`401`, 48 B** at digest `247825a426460798…`, both answer **`412`, 0 B, no `Content-Type`** with the header removed, and both answer an empty-body, header-less `OPTIONS` **`200`, 18 B, `Allow: HEAD, GET, OPTIONS`** at one digest `0f06a4c8d34690d4…` (OBSERVED for all 18 question cells; [source: findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl] lines 3–8, 11–16, 19–24). The certainly-absent child answers `404`, 0 B, no `Content-Type` on each host first (OBSERVED, same ledger lines 2, 10, 18). That `GET` absence control plus the named `OPTIONS` positives supports — **INFERRED**, not directly observed on these three hosts, because no `OPTIONS` was sent to the absent child here — the reading that the `Allow` value is route-specific rather than a subtree constant. Area AS did observe the direct `OPTIONS` absence cell on `carelinkhp` (one source, not re-run here).

**The split, recorded rather than collapsed:** the `400` envelope's **field order differs on `carelink.medtronic.eu`**. `.com` and `carelink-support` carry `searchCarePartners.arg2` first and `arg0` second at digest `c9481609f74aa447…`; `.eu` carries `arg0` first and `arg2` second at digest `0a6863f954e81eca…` (OBSERVED, [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.b] lines 3, 7 and [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.b] lines 3, 7). The two `field` values, both `must not be null` messages and both `params: null` are the same; **only their order moves**, and the byte counts stay 237. No cause was observed: **INFERRED** that the ordering reflects a per-deployment serialisation choice, and no mechanism is claimed.

So the close condition is met on its status and `Allow` halves with **no per-deployment downgrade of `Allow`**, and the one non-portable observation is a byte-order split inside a `400` body, not a verdict split. Area AS's `carelinkhp` digest `c9481609f74aa447…` agrees with the `.com`/support bodies; only `.eu` differs, and AS is one source not re-probed here (`AGENTS.md` §2.1 — no strength word is used for that agreement).

---

## 1. Request accounting — 24 of a 24 cap

| | n |
|---|---:|
| **Cap, declared in claim #254 before the first request** | **24** |
| Requests sent | **24** |
| Rows in `results.jsonl` | **24** |
| `curl_exit` ≠ 0 | **0** |
| Hosts contacted | **3** — 8 cells each |
| Methods | **18 `GET`, 6 empty-body `OPTIONS`** |
| Headers sent | 9 × `X-System-ID: ProWeb`, 15 × none |

The cap is itemised in `probe.sh` as **3 hosts × (2 routes × 3 cells + 2 controls) = 24**:

```
per host, controls first:
  1  GET /hcp/configuration/public/pow.crm.settings  + ProWeb
  1  GET /hcp/patients/zz-ba-absent-3141             no header
  2  GET care-partner/search     {+ ProWeb, no header}
  2  GET otc-linking/allowed     {+ ProWeb, no header}
  2  OPTIONS (empty body, no header) on the same two literals
  = 8 cells × 3 hosts = 24 issued of a 24 cap
```

**No recorded cap revision.** The claim issue's step 5 also names `OPTIONS` on the absent child, a ninth cell per host; the claim's own arithmetic fixes 24, so the cap is authoritative and that cell was never bought. It is listed as a limit in §7. `verify.py` re-derives every figure above from the ledger at zero requests.

**Method:** `GET` and empty-body `OPTIONS` only (`AGENTS.md` §8; area AB's precedent). No `POST`, no token, no cookie sent, no `Authorization`, no wordlist, no new host, and **no patient id — not even a fabricated one**. The only request header ever sent is `X-System-ID: ProWeb`, a **PUBLISHED, non-secret** value used by areas AB/AG/AK/AQ/AS; it is printed in full, never redacted. Every request carries `--compressed` and `--max-time 120`.

**Locks and delay:** `DELAY=2.6` s, with `sleep` **inside** the per-host `flock` on the shared pool lock file for that host (`flock -w 120`; the sibling lane working these hosts cannot interleave on one host). Every row in the ledger carries `t_queued`, `t_sent` and `t_done` at millisecond resolution. No request was issued outside this harness.

---

## 2. Controls first, on each host

Both controls precede every question cell on their host (`probe.sh` aborts a host before its question cells on a control mismatch). No mismatch occurred.

| host | seq | control | OBSERVED | what it proves |
|---|---:|---|---|---|
| `carelink.medtronic.com` | 1 | `pow.crm.settings` + ProWeb | **200**, 97 B, `370e3bba0d28…`, `application/octet-stream` | the published header is accepted here (reproduces AB seq 5) |
| `carelink.medtronic.com` | 2 | fabricated child, no header | **404**, 0 B, no `Content-Type` | a header-less child of this subtree can be absent |
| `carelink.medtronic.eu` | 9 | `pow.crm.settings` + ProWeb | **200**, 96 B, `a977733a53ee…` | reproduces AB seq 18 |
| `carelink.medtronic.eu` | 10 | fabricated child, no header | **404**, 0 B, no `Content-Type` | absence control |
| `carelink-support.medtronic.com` | 17 | `pow.crm.settings` + ProWeb | **200**, 97 B, `370e3bba0d28…` | reproduces AB seq 31 |
| `carelink-support.medtronic.com` | 18 | fabricated child, no header | **404**, 0 B, no `Content-Type` | absence control |

The fabricated name is **`zz-ba-absent-3141`**; `git grep -c 'zz-ba-absent-3141' origin/main -- .` returns **0** at the claim's base, so no tracked file carried it before the sweep.

---

## 3. The matrix — one host, one run, eight cells

| host | seq | cell | status | bytes | `Content-Type` | `Allow` | body digest (16) |
|---|---:|---|---:|---:|---|---|---|
| `.com` | 3 | `GET care-partner/search` + ProWeb | **400** | 237 | `application/json` | — | `c9481609f74aa447` |
| `.com` | 4 | `GET otc-linking/allowed` + ProWeb | **401** | 48 | `application/json` | — | `247825a426460798` |
| `.com` | 5 | `GET care-partner/search`, no header | **412** | 0 | (none) | — | — |
| `.com` | 6 | `GET otc-linking/allowed`, no header | **412** | 0 | (none) | — | — |
| `.com` | 7 | `OPTIONS care-partner/search` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |
| `.com` | 8 | `OPTIONS otc-linking/allowed` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |
| `.eu` | 11 | `GET care-partner/search` + ProWeb | **400** | 237 | `application/json` | — | **`0a6863f954e81eca`** |
| `.eu` | 12 | `GET otc-linking/allowed` + ProWeb | **401** | 48 | `application/json` | — | `247825a426460798` |
| `.eu` | 13 | `GET care-partner/search`, no header | **412** | 0 | (none) | — | — |
| `.eu` | 14 | `GET otc-linking/allowed`, no header | **412** | 0 | (none) | — | — |
| `.eu` | 15 | `OPTIONS care-partner/search` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |
| `.eu` | 16 | `OPTIONS otc-linking/allowed` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |
| support | 19 | `GET care-partner/search` + ProWeb | **400** | 237 | `application/json` | — | `c9481609f74aa447` |
| support | 20 | `GET otc-linking/allowed` + ProWeb | **401** | 48 | `application/json` | — | `247825a426460798` |
| support | 21 | `GET care-partner/search`, no header | **412** | 0 | (none) | — | — |
| support | 22 | `GET otc-linking/allowed`, no header | **412** | 0 | (none) | — | — |
| support | 23 | `OPTIONS care-partner/search` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |
| support | 24 | `OPTIONS otc-linking/allowed` | **200** | 18 | `text/plain;charset=UTF-8` | `HEAD, GET, OPTIONS` | `0f06a4c8d34690d4` |

All 18 rows above are OBSERVED in [source: findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl]. `access-control-allow-methods` and `access-control-allow-origin` are absent on all 24 rows, as on area AB's family (OBSERVED, same ledger): `Allow`, not `ACAM`, is the method signal here. No claim is made about what method the route *accepts* — `Allow` is not a method register (`AGENTS.md` §6 item 2, area AG).

---

## 4. The one split — the `400` body on `.eu`

Both bodies are 237 B and carry the same two validation entries. The `.com` body reads, in order:

```
"field" : "searchCarePartners.arg2"     ← line 3
"field" : "searchCarePartners.arg0"     ← line 7
```

[source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-with.b] lines 3, 7. The `.eu` body reads, in order:

```
"field" : "searchCarePartners.arg0"     ← line 3
"field" : "searchCarePartners.arg2"     ← line 7
```

[source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.b] lines 3, 7. Both entries carry `"message": "must not be null"` and `"params": null` on the same lines in both files; the digests differ because the *order* differs (OBSERVED).

**Not collapsed into a verdict.** The status, size, content type, field names and messages are the same on all three hosts; this is a byte-order split in one body, and a client that parsed the two field names into a set would see the same envelope. A client that compared raw bytes or relied on the first field would not. **INFERRED, and labelled:** that the ordering is a per-deployment serialisation difference rather than two different validators — both bodies name the same method and the same two parameter positions, and no handler was read.

---

## 5. The `OPTIONS` column

All six `OPTIONS` cells answer `200`, 18 B, `text/plain;charset=UTF-8`, `Allow: HEAD, GET, OPTIONS`, one digest `0f06a4c8d34690d4…` (OBSERVED; [source: findings-log/2026-12-05-area-ba-patients-host-portability/headers/com-cps-options.h] lines 1–6 and results.jsonl lines 7, 8, 15, 16, 23, 24). The absent child's `404` on each host is the control bearing on the subtree-constant reading; because it is a `GET` cell and no `OPTIONS` was sent to the absent child on these hosts, **"route-specific rather than a subtree constant" is INFERRED here** — the direct `OPTIONS` absence cell was observed only by area AS on `carelinkhp` (one source, not re-run here). So area AS's `Allow: HEAD, GET, OPTIONS` is **not** a `carelinkhp`-only value: it reproduces on all three hosts (OBSERVED for these cells). No per-deployment downgrade of AS §5's reading is owed.

The `OPTIONS` answer was header-less on all three hosts, as in AS; the **`412` gate on `GET` is not tested against an `OPTIONS`-with-header cell**, and "the gate does not precede method resolution" is inherited from AS rather than re-derived here.

---

## 6. Delay accounting — two clocks, no rule breach claimed on the live clock

`DELAY=2.6` s, sleep inside the per-host lock. `verify.py` re-derives the table from `results.jsonl` and the kernel body-file mtimes at zero requests.

| host | `t_sent` gaps | floor | sub-2.5 s | negative durations | kernel-mtime floor | distinct bodies |
|---|---:|---:|---|---|---:|---:|
| `.com` | 7 | **2.768 s** | 0 | 0 | **2.764 s** | 8/8 |
| `.eu` | 7 | **1.953 s** | 1 (seq 9→10) | seq 9: −0.687 s | **2.702 s** | 8/8 |
| support | 7 | **2.437 s** | 1 (seq 20→21) | seq 20: −0.204 s | **2.767 s** | 8/8 |

The two sub-2.5 s readings occur **exactly on the two rows whose own `t_sent` is later than their `t_done`** — an impossible duration, i.e. the documented corrupt-`t0` class (`docs/09` §4). On those same intervals the independent kernel-body clock reads 2.724 s and 2.776 s, and **all 21 same-host kernel gaps are ≥2.5 s, with 8 of 8 distinct body mtimes on each host**, so the second clock is live and the delay rule is not breached (OBSERVED). No cause for the corrupt `t_sent` values is asserted; no clean `t_sent` floor is claimed on `.eu` or support. The `.com` `t_sent` series is clean at 2.768 s.

Gap count checked against the ledger rather than carried: 8 rows per host → `sum(rows_per_host − 1) = 7` per host, 21 total, which is what `verify.py` asserts.

---

## 7. What this does not establish

- **No `POST`, no token, no cookie sent, no patient id.** Nothing here reads a patient record; the `400` and `401` are error envelopes served to any anonymous caller who sends the published header.
- **No `OPTIONS` on the absent child.** The claim issue names that ninth cell; the claim's own cap of 24 does not buy it. The absence control here is a `GET` (as in area AQ), so "OPTIONS resolves per route" is supported on these hosts by a `GET` absence control and not by an `OPTIONS` one.
- **Not `carelinkhp`, not the `clcloud.*` hosts, and not `carelink-support.medtronic.eu`.** Only the three claim hosts were addressed.
- **No temporal stability.** This is one run; whether the `.eu` field order, the `Allow` value or the `400` method name survives a later deployment is unmeasured.
- **No mechanism.** That a validator generated the `400`, that an authorizer generated the `401`, and that the ordering is a deployment serialisation choice are **INFERRED** readings; no handler or configuration was read.
- **Not a disclosure.** Every cell is an unauthenticated `GET` or an empty-body `OPTIONS` on a public host, and every quoted byte is an error envelope or a published config value served to any anonymous caller.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| Status/bytes/CT/Allow on all 18 question cells and 6 controls | OBSERVED | `findings-log/2026-12-05-area-ba-patients-host-portability/results.jsonl:1-24` |
| `.eu` `400` field order differs from `.com`/support | OBSERVED | `findings-log/2026-12-05-area-ba-patients-host-portability/headers/eu-cps-with.b:3,7`; `headers/com-cps-with.b:3,7` |
| `OPTIONS 200 + Allow: HEAD, GET, OPTIONS` reproduces on all three hosts | OBSERVED | `results.jsonl:7,8,15,16,23,24` |
| It is a per-route answer, not a subtree constant | INFERRED (direct `OPTIONS` absence cell observed only by AS on `carelinkhp`) | `results.jsonl:2,10,18` (`GET` absence controls) |
| Per-deployment serialisation causes the field-order split | INFERRED | `headers/eu-cps-with.b:3,7` vs `headers/com-cps-with.b:3,7` — same names and messages, order only |
| Spacing floors and corrupt-`t0` rows | OBSERVED | `results.jsonl` (`t_sent`, `t_done`, `body_mtime_ns`); `verify.py` | 

## Correction (2026-12-05) — append-only restoration of the pre-verifier wording

A fresh-context `carelink-verifier` found that commit `b77204e` rewrote this
file in place relative to its add commit `0afd9a6` (4 insertions, 3 deletions)
with no dated Correction section. The rewrite made the claims **more** honest —
it downgraded "per-route, not a subtree constant" from OBSERVED to INFERRED,
because this pass sent no `OPTIONS` to the absent child on these three hosts —
but `AGENTS.md` §3 preserves the retraction history rather than smoothing it
over. The three replaced passages are kept verbatim here; the current wording
above stands as the corrected reading.

1. **§"The answer in one paragraph", superseded sentence (OBSERVED as first
   published):**
   > The certainly-absent child answers `404`, 0 B, no `Content-Type` on each
   > host first, so the `Allow` value is route-specific rather than a subtree
   > constant on these three hosts (OBSERVED, same ledger lines 2, 10, 18).

   **Corrected reading:** the `404` is a `GET` control; the route-specific
   reading is **INFERRED** here, and the direct `OPTIONS` absence cell was
   observed only by area AS on `carelinkhp` (one source, not re-run here).

2. **§5, superseded sentence (OBSERVED as first published):**
   > The absent child's `404` on each host is the control that keeps this from
   > being a subtree constant.

   **Corrected reading:** it is a control bearing on that reading, not a direct
   `OPTIONS` absence control; "route-specific rather than a subtree constant"
   is INFERRED on these three hosts.

3. **Evidence table, superseded row (OBSERVED as first published):**
   > `OPTIONS 200 + Allow: HEAD, GET, OPTIONS` is a per-route answer, not a
   > subtree constant | OBSERVED | `results.jsonl:2,7,8,10,15,16,18,23,24`

   **Corrected rows:** the `OPTIONS` reproduction on all three hosts stays
   OBSERVED (`results.jsonl:7,8,15,16,23,24`); the per-route/not-subtree-constant
   inference is labelled INFERRED and cites the `GET` absence controls at
   `results.jsonl:2,10,18`.

No status, digest, byte count, spacing figure or verdict changed. The central
portability claim was independently re-derived by the verifier and CONFIRMS.
