# Soundness — what the evidence rests on, and what no claim here covers

**Dated 2026-12-24.** One page: the trust boundary of everything in this repo,
stated once, in one place. The labels, the gate and the counting rule were
already here (`AGENTS.md` §2, `docs/09`); what was missing was the boundary
drawn as a single artefact a reviewer can read top to bottom — the shape this
repo borrows from `anthropics/crypto-notes` note 000001's `SOUNDNESS.md`, whose
own boundary is stated the same way: what the proofs trust, and what they do
not cover.

Enforcement of the invariants below is **measured, not assumed**:
`scripts/mutation-suite.py` applies one deliberate fault at a time to a
scratch copy and records which named check goes red — including the faults
nothing catches. The table at
[source: findings-log/2026-12-24-mutation-suite/FINDINGS.md] is the enforcement
record this page cites; re-running the suite is how it stays true.

---

## 1. Trusted base

What each evidence class actually rests on. Nothing below rests on anything
else.

| # | Class | Rests on | Does **not** rest on |
|---|---|---|---|
| T1 | **OBSERVED** | One live HTTP response, captured by the harness named in the log entry, on the date the log states. The response head (status, headers, byte count, hash) is the evidence; the log's transcription of it is trusted only where the harness's own output is committed beside it. | Any other response, any other date, the vendor's intent, or a second reader's paraphrase. |
| T2 | **PUBLISHED** | A body served without a login — a vendor document, a JS bundle, a config document — as fetched on the stated date, or recovered from a public web archive with its capture window stated. | That the body is current beyond its capture date, that it describes the deployment probed, or that a client printing a field proves the vendor sends it. |
| T3 | **INFERRED** | Reasoning from T1/T2 above, with every assumption named in the same cell or the sentence carrying it. An inference whose assumptions are not named is not a claim this repo makes. | Repetition. An inference quoted in five pages is still one inference (see T5). |
| T4 | **SOURCE-OBSERVED / client source** | Third-party client code a reader can open: what a client *prints*, *parses* or *assumes*. Never evidence of vendor behaviour — a client printing a field does not prove the vendor sends it (`AGENTS.md` §2). | Vendor behaviour. SOURCE-OBSERVED is a statement about the client, full stop. |
| T5 | **Independence** | Two sources count as independent only with **different authors, different artefacts, neither quoting the other** (`AGENTS.md` §2.1). Strength words (`independently`, `corroborated`) are permitted only where that count is ≥ 2. | Coherence. `consistent with` / `supports` describe agreement, not multiplicity, and are never upgraded into corroboration. |
| T6 | **The gate** | `scripts/research-gate.sh` + `scripts/research-checks.py`: leak scan, citation integrity, the counting rule's self-test, whole-tree numbers/prose/hygiene/cites/parity/census, and the `05` suite. Exit 0 means every check that ran agreed with what it measured. | That a claim is **true**. The gate stops the irreversible mistakes; truth is a human's or a second pass's (`research-gate.sh` header, deliberately). |
| T7 | **The counting rule** | `scripts/measure_assertions.py` — the one place the assertion counts are derived, with a structural self-test (16 shell shapes) in the gate. Prose states the measured static count; runtime is checked when the suite log is present. | Hand-maintained figures. Two constants remain hand-maintained and are documented as such in that file (loop trip count, inline-branch count) — stale in the **under**-counting direction, which is the dangerous one. |

## 2. What no claim here covers

Mapped from crypto-notes' “what no theorem covers”, for this surface:

- **No behaviour behind a valid token.** Every “blocked on a token” row in
  `docs/11` is a standing ceiling, not a gap in effort: what an authenticated
  response carries is **unobserved** here, and nothing in this repo proves it.
  A 401 is an **auth gate**, not a payload shape.
- **No timing, side-channel, or rate-limit claims** about the vendor. Inter-
  request delay in a log is **this repo's** discipline (`AGENTS.md` §8), never
  a measurement of the vendor's throttling, caching or ordering.
- **No clinical meaning.** No field here carries a dosing interpretation, a
  safety claim, or a statement about a patient. This repo records a vendor
  surface; what a value means for a person is out of scope by construction.
- **No claim about a deployment that was not probed on the date stated.**
  “OBSERVED” is dated or it is nothing (T1); a row probed in October states
  October, however the page around it was edited later.
- **No claim about a host `AGENTS.md` §11 forbids probing** — internal-looking
  hosts are recorded and left alone, and automation never POSTs, authenticates
  or exchanges a token against any vendor host beyond the two pinned,
  documented exceptions in `04`.
- **“No hit” is not absence.** A grep that returns nothing proves the token is
  absent from the text searched, not that the thing does not exist — the
  defect class `docs/09` §5 records four times with mechanisms. The
  append-only log keeps the retractions visible for the same reason: a
  superseded sentence is evidence, not clutter.
- **No invariant is enforced because it is written down.** §1's T6/T7 are
  enforced only where a check measures them. The mutation suite's ❌ rows
  (unlabelled claim, deleted Closed row, duplicated area letter with no live
  prose count, deleted scrub net) are the measured boundary of that
  enforcement at HEAD `24fdafb`
  [source: findings-log/2026-12-24-mutation-suite/FINDINGS.md §2–§4].

## 3. How to read a page

1. Find the label. No label, no claim — and if you find one, that is a defect
   the suite already knows about (M3); say so on the page.
2. Follow the `[source: findings-log/…]` cite to the dated log. The log is
   append-only; a correction there supersedes, it does not rewrite.
3. At the log, check the accounting line (§8: requests / cap / methods /
   delay). A pass that cannot state its own cost has not earned its verdict.
4. Where the page and the log disagree, the log wins — `docs/` synthesises,
   `findings-log/` is the record (§3 of `AGENTS.md`).

*Related:* [`09 methodology & oracles`](09-methodology-and-oracles.md) (the
four ways this project has been wrong, with mechanisms) ·
[`00 the map`](00-summary-the-map.md) (the entry point) ·
[`11 suggested research areas`](11-suggested-research-areas.md) (what is
still blocked, and on what).
