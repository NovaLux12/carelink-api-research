# Area BP — do the four long `PUMP` keys appear in a committed patient lazy chunk?

**Pass date:** 2026-12-06 · **Claim issue:** #280 · **Branch:** `research/bp-pump-chunk-census`
**Cap:** 0 requests. **Used:** **0 of a 0 cap** — no GET, no OPTIONS, no POST, no token,
no cookie, no authentication, no DNS, no wordlist, no network of any kind. The repo's
≥ 2 s between requests to the same host rule is stated and vacuous at zero requests
(no same-host pair exists to space). `results.jsonl` is empty by construction: this
pass has no request ledger because it sends no request. The gate's pinned 05 suite is
the separate CI-mandated process, run under the serial `.loop/gate.lock`, not a
research request.
**Instrument:** `census.py` (fail-closed, exits 4 on any digest or control failure).
**Outputs:** `population.tsv` (211), `digest-assertions.tsv` (4), `census.tsv` (60),
`zxcvbn.tsv` (5), `summary.json`.

## Verdict — split, and the split is the finding

**1. The question's second half is CLOSED NEGATIVE from already-committed code.** `"Pump"`
is **not** the only label the shipped clients can produce for these four keys. Area BH
enumerated both digest-asserted clinic builds and found a second reader: `dZ` flattens
`Object.entries(I.PUMP)` and `Mk` looks up the flattened map, yielding `MiniMed™ 780G`
for each of `MMT-1884XCU`, `MMT-1885XCE`, `MMT-1886XCE`, `MMT-1886XCF` — OBSERVED for
the code path and the table rows, **INFERRED** that the runtime
`configState.deviceModelMapping` carries the keys (0 requests; that value comes from an
authenticated profile this pass did not read). `checkDeviceModel` independently returns
the section label `Pump`. [source: findings-log/2026-12-05-area-bh-pump-code-names/FINDINGS.md]
§4–§6. No chunk was needed to settle this half.

**2. The question's first half is INCONCLUSIVE at 0 requests, and the reason is a
defect in the area's own premise, not a negative result.** Area BP's *Blocker* line says
the chunk corpus is "already on disk with committed digests". It is not. AU records this
explicitly: *"Bodies are not committed. Digests, sizes and the census are; the bytes are
not"* ([source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §6), and
`docs/11` §BO says a verifier needs digest-asserted local copies of the named corpora
before any offline grep; without them the question is **unanswerable, not answered no**.
Measured here: **1 of 211 AU bodies is present as a digest-asserted local copy
(`6746.c6795ff7e9ff468d.js`); 210 of 211 are absent.** With a 0-request cap there is no
route to the other 210 bytes, so **"no chunk names the four keys" is not claimed** —
that would generalise one body into a 211-body negative, the exact subset-count failure
`AGENTS.md` §6 item 7 records.

**3. What the available bodies do say, bounded and measured.** Over four digest-asserted
bodies (two clinic eager builds, the patient eager bundle, one lazy chunk), the four
keys have **0 hits in all three separated forms in both patient-plane bodies** and
exactly **1 quoted-pair hit per key in each clinic build**, at the byte offsets BH
recorded. The one available lazy chunk names **15 other `MMT-` codes** in a literal array
at byte 44 051 and **none of the four long keys** — so the matcher is proven able to see
`MMT-` literals in a lazy chunk, and a zero for these four keys is discriminating rather
than a broken matcher (OBSERVED of source; no chunk was executed).

## 1. Digest assertions, before any body was read

`census.py` asserts three things and exits 4 on disagreement; nothing below was extracted
from a body whose digest had not passed.

| Assertion | Result | Evidence |
|---|---|---|
| AU's committed population: `census-all.jsonl` (211 rows) cross-checks against `response-heads.tsv` (path, bytes, sha256) and `results.jsonl` | **PASS** — 211 = 211, every row agrees | `population.tsv`; AU `census-all.jsonl`, `response-heads.tsv` |
| Local copies of AU's 211 bodies | **1 present and PASS, 210 ABSENT** | `population.tsv` column `local_state`; the present row is `6746` at AU's pinned `eee8093c…` |
| Four bodies' pinned digests | **4 of 4 PASS** | `digest-assertions.tsv`; pins from BH §1, AU §Method control 3, BM §2 / DP seq 2 |

| Body | Bytes | sha256 (asserted) | Pin source |
|---|---:|---|---|
| `a-hp-main.b` (clinic A, `pow`) | 3 397 615 | `2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba` | BH §1 / AV seq 2 |
| `a-sup-main.b` (support B, `cua`) | 3 410 666 | `a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954` | BH §1 / AV seq 5 |
| `patient-main.js` | 3 417 255 | `0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa` | AU §Method control 3 |
| `6746.c6795ff7e9ff468d.js` | 101 594 | `eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9` | BM §2 / DP seq 2 |

**One source** for the two builds (the vendor's two shipped bodies), no strength word
attached to their agreement (`AGENTS.md` §2.1). A digest MOVED is a hard stop (exit 4),
not a comparison: `AGENTS.md` §6 item 3 and `docs/09` §5 item 3.

## 2. Three separated forms, exhaustively counted

Per key, following AV's `census-7896x.tsv` separation: **quoted_pair** = `"KEY":` (the
`68462` table-row form), **prefixed** = the `MMT-` literal anywhere, **bare** = `KEY`
without the `MMT-` prefix. Counts from `census.tsv`.

| Body | Key | quoted_pair | prefixed | bare | Classification |
|---|---|---:|---:|---:|---|
| `a-hp-main` | all four | 1 each | 1 each | 1 each | module `68462` `PUMP` rows (byte 3 001 657 / 1 818 / 1 979 / 2 061) |
| `a-sup-main` | all four | 1 each | 1 each | 1 each | module `68462` `PUMP` rows (byte 2 803 500 / 661 / 822 / 904) |
| `patient-main` | all four | **0** | **0** | **0** | — |
| `6746` | all four | **0** | **0** | **0** | — |
| any body | `MMT-9999XZZ` (fabricated) | **0** | **0** | **0** | negative control passes |

The bare form is the resolver's `U.slice(0,8)` family (BH §2; BI) and is counted
separately because a whole-key miss followed by a prefix hit is a different claim from a
whole-key hit. All 4 keys in the clinic table are longer than 8 characters, so the
prefix form is the one `AI` uses and never reads.

## 3. zxcvbn false hits, separated rather than smoothed

The false-hit class is already on the record twice: AV caught `78963`/`78965` as module
`14520` password-dictionary entries counted as codes, and AU caught `7896` as pure digit
runs in `8141`'s zxcvbn list ([source: findings-log/2026-11-11-area-av-portal-device-table/FINDINGS.md]
§3, [source: findings-log/2026-11-11-area-au-lazy-chunk-sweep/FINDINGS.md] §4.1). This
instrument classifies by enclosing identifier, so a dictionary entry cannot be promoted
to a device code. `zxcvbn.tsv`:

| Body | Token | Hits | Class | First offset / context |
|---|---|---:|---|---|
| `a-hp-main` | `78963` | 11 | `zxcvbn_digit_run` | 208 746 — `…irina,element,1478963,zipper,alpine…` |
| `a-hp-main` | `78965` | 2 | `zxcvbn_digit_run` | 214 899 — `…luckydog,789654,pistol,whocares…` |
| `a-sup-main` | `78963` | 11 | `zxcvbn_digit_run` | 208 746 — identical word list |
| `a-sup-main` | `78965` | 2 | `zxcvbn_digit_run` | 214 899 — identical word list |
| `6746` | `MMT-<any>` | 15 distinct | `literal_array` | 44 051 — `["MMT-1800",…,"MMT-1883"]` |

**None of the four long keys is a digit run or a dictionary word** — every one of their
hits is a quoted table pair immediately followed by `{name:…}` (OBSERVED, `census.tsv`).
The `6746` array is the positive control for *lazy-chunk* matching: 15 real `MMT-`
literals in a lazy chunk, none of them one of the four keys.

## 4. Controls (fail-closed)

- **Positive, table keys:** each of the four keys has ≥ 1 quoted-pair hit in **both**
  clinic builds (`census.py` aborts if any is 0). All 8 cells PASS.
- **Negative, fabricated key:** `MMT-9999XZZ` has **0** hits in all three forms in all
  four bodies (12 cells). It was asserted to have 0 literal hits in both builds by BH §5;
  this pass re-derives it by a different route (three forms rather than one).
- **Lazy matcher control:** `6746` has 15 distinct `MMT-` literals, so a zero over that
  body is produced by a matcher known to return non-zero on the same token family.
- **Population control:** the 211-row census is cross-checked against AU's 214-row
  response ledger; a shifted corpus fails before any body is read.

## 5. Request accounting and limits

**0 of a 0 cap.** GET 0, OPTIONS 0, POST 0, no token exchange, no authentication, no
port scan, no DNS brute force, no wordlist, no patient id — not even a fabricated one.
The ≥ 2 s same-host delay is vacuous (0 gaps, 0 requests apart). No `results.jsonl` by
design: zero requests means zero ledger rows. The gate's pinned 05 suite is a CI-mandated
process under `.loop/gate.lock`, explicitly not counted as research traffic
(`STATE.md` "Requests").

**Not established:** (a) what the 210 absent chunk bytes contain — the question's first
half stays open at 0 requests; (b) that any lazy chunk is reachable from a router edge
(BJ settled this for `7187` only, not for these keys); (c) that
`configState.deviceModelMapping` carries the four keys at runtime (INFERRED, BH §7);
(d) that `checkDeviceModel`'s `"Pump"` is clinician-visible (INFERRED, BH §7); (e) any
live rendering — no token was used. **One source**; no `independently`, `corroborated`
or `confirms` in this log.

## Evidence table

| Claim | Class | Source |
|---|---|---|
| AU's 211-body population cross-asserts against its 214-row ledger | OBSERVED | `population.tsv`; AU `census-all.jsonl` / `response-heads.tsv` |
| 1 of 211 AU bodies present with asserted digest, 210 absent | OBSERVED | `population.tsv` `local_state`; AU §6 for the "bodies not committed" premise |
| Four local bodies' digests assert before extraction | OBSERVED | `digest-assertions.tsv`; BH §1, AU §Method, BM §2 |
| Four keys present as quoted pairs in both clinic builds | OBSERVED | `census.tsv` 24 positive rows; BH §5 |
| Four keys 0 in all three forms in patient eager bundle and chunk 6746 | OBSERVED | `census.tsv` 24 zero rows |
| Fabricated key 0 in all forms in all bodies | OBSERVED | `census.tsv` 12 control rows |
| zxcvbn `7896x` hits are dictionary digit runs, not codes | OBSERVED | `zxcvbn.tsv`; AV §3, AU §4.1 |
| No 211-body negative is claimed; the bytes are not on disk | INFERRED | 210 `ABSENT` rows; 0-request cap; `docs/11` §BO |
| Runtime config carries the four keys | INFERRED | BH §7 — populated from an authenticated profile, unread |
| `"Pump"` is not the only reachable label | OBSERVED (code) / INFERRED (config) | BH §4–§6 |

## Reproducing (0 requests)

```bash
cd <worktree>
python3 findings-log/2026-12-06-area-bp-pump-chunk-census/census.py . \
  --bodies-root=<checkout-with-.loop-scratch>
```

The bodies are gitignored (`.gitignore` vendor artefacts), so `<checkout-with-.loop-scratch>`
is the checkout that holds `.loop/av-assets/` and `.loop/av-scratch/`. From a clean clone
the instrument **exits 4 at the first missing body** — fail-closed, not a silent zero.
The AU population assertion runs regardless of local bodies, so `population.tsv` is
reproducible from a clean clone alone.

## Correction note (none this pass)

No prior claim is corrected by this pass; the BP area's Blocker line is **disclosed as
false** in the verdict above and corrected in the synthesised page, not silently edited
away here.
