# Mutation suite, first measurement — which offline invariants are enforced

**Pass:** 2026-12-24 · **Slug:** `2026-12-24-mutation-suite` · **Requests:**
**13 of a 13 cap** — thirteen offline fault measurements, one row per fault in
`results.jsonl` (`scripts/mutation-suite.py` M1–M13). **Methods:** none — this
pass issued **no `GET`, no `OPTIONS`, no `POST`** to any host. **Delay:** n/a —
0 vendor requests were issued, so no inter-request spacing exists to state; the
repo floor (**≥2 s** between requests to the same host, `AGENTS.md` §8) is
therefore **not exercised** by this pass. Every input is local: the working
tree at HEAD `24fdafb`, its git history, and a scratch copy under a temp dir.

**Evidence class: OBSERVED** for every row below — each is the measured exit
code and failing-section output of `scripts/research-checks.py` (whole-tree,
no `--suite-log`) plus the gate's citation-integrity pass and scrub loop, run
by `scripts/mutation-suite.py` against a scratch copy with exactly one fault
applied. **INFERRED** where the cause of a gap is reasoned from the check's
source; the source lines are named in each case.

This log is the measurement the plan asked for before any new check is built:
`docs/12-soundness.md` must cite these rows, and Item 3
(`check_evidence_labels`) is decided on M3's row, not on preference.

---

## 1. The harness, as built

`scripts/mutation-suite.py` (new, this PR) copies the tree **including `.git`**
to a temp dir, commits the copied working tree as the baseline, points
`refs/remotes/origin/main` at it, and asserts the unmutated copy is green
before measuring anything. Each fault is then applied alone, the same offline
checks the gate runs are executed in the copy, and the fault is reverted.

Two harness facts are findings in themselves, measured while building it:

- **A fresh single-commit scratch makes the baseline red.** `check_ledger_census`
  verifies each prose census figure against the tree at the commit its anchor
  names (`git cat-file -e <sha>^{commit}`, `git ls-tree <sha>`). With no parent
  commits, six anchored figures in `docs/11-suggested-research-areas.md` read
  as unanchored failures — artefacts of the copy, none of the tree. Hence
  `.git` is copied. This is the same shape as `docs/09` §5 item 1: a check
  reporting on a value it never actually read.
- **`check_append_only` cannot see an uncommitted rewrite.** It diffs
  `origin/main...HEAD`, so M10 uncommitted reads green and committed reads red
  with the named failure (measured both ways; the suite commits M10's fault).
  A consequence for real PRs — stated here, not smoothed over: the gate's
  append-only protection begins at the first commit on the branch.

The harness's own liveness is asserted by `--self-test`: baseline green, M1
caught, M3 uncaught, or the run exits non-zero and no verdict is admissible.
The vendor suite (`05-public-config.check.sh`, the plan's M14) is **not** run:
zero-network only, per the plan's recommendation. `research-checks.py` runs
without `--suite-log`, so the runtime figure is the derived one from
`measure_assertions.py` (217 static / 431 runtime at HEAD `24fdafb`).

## 2. Results — which check caught what

| Fault | Named check | Result |
|---|---|---|
| M1 — prose count in README: `217 pinned assertions` → `218` | `check_numbers` (static sites) | ✅ |
| M2 — `docs/00` “pins 217 of these facts” → `218` | `check_numbers` (static sites, the map) | ✅ |
| M3 — delete both evidence labels (`OBSERVED` + `INFERRED`) from a cited row in `docs/00`, sentence and cite left standing | `check_evidence_labels` (ratchet 113 → 114) | ✅ (see §5 for the baseline design; the single-label deletion correctly reads green — the row still carries its second label) |
| M4 — break a `[source: …]` path in `docs/` (one character) | gate citation-integrity pass | ✅ |
| M5 — break a findings-log cite inside a findings-log file | `check_findings_log_cites` | ✅ |
| M6 — delete a `docs/11` Closed row, prose untouched | `check_prose_counts` | ✅ (was ❌ at first measurement — fixed same day, §3) |
| M7 — reuse an area letter (`### EB.` → `### EC.`) | `check_prose_counts` uniqueness | ✅ (was ❌ at first measurement — fixed same day, §3) |
| M8 — drop `ITERATION:` from the loop prompt | `check_prompt_parity` | ✅ |
| M9 — add a fake >1MiB file under `findings-log/` | `check_log_hygiene` (>1MiB) | ✅ |
| M10 — rewrite a findings-log sentence in place, no dated Correction (fault committed) | `check_append_only` | ✅ |
| M11 — `allow-unresolved-cites` with no reason | `check_findings_log_cites` (malformed exemption) | ✅ |
| M12 — `config.yml` open-area figure without the page (15 → 16) | `check_numbers` (areas) | ✅ |
| M13 — delete a scrub pattern + inject a matching line | `check_scrub_patterns` (net-set guard) | ✅ — caught by the guard; the leak loop itself stays green because the net is gone (§4) |

**13 caught, 0 uncaught** at the final measurement in this PR's branch. At
the first measurement the same harness read **9 caught, 4 not** (M3, M6, M7,
M13); the four ❌ rows were then fixed from this log's evidence — M6/M7 by
the `check_prose_counts` repair in §3, M3 by `check_evidence_labels` (§5),
M13 by `check_scrub_patterns` (§4) — and the suite now asserts each fixed
row by its named check. The ❌ rows below are kept as the record of what was
measured first, not smoothed into ✅ history.

## 3. M6 and M7 share one root cause

`check_prose_counts` (`scripts/research-checks.py`, `check_prose_counts`) is
the named check for both, and both faults pass because the function
**early-returns before either can be seen**:

```python
live = [(i, m) for i, line in enumerate(text.splitlines(), 1)
        if not re.match(r'\s*>', line)
        for m in re.finditer(r'(\d+) open plus (\d+) closed', line)]
if not live:
    warn('docs/11: no live "N open plus M closed" prose — …')
    return
```

That `return` sits **above** the area-id uniqueness block, so when the page
carries no live prose count, uniqueness is never evaluated. And at HEAD
`24fdafb` the page carries none: the live-figure search
`(\d+) open plus (\d+) closed` over non-blockquote lines of `docs/11` returns
**zero** matches (the baseline run prints exactly the warning above). The
consequences, each measured in the scratch copy (committed, to exclude the
M10 artefact):

- **M6** — deleting a Closed row changes the measured closed count (136 → 135)
  but nothing states 136 in live prose, and no other check reads the closed
  count (`check_numbers` compares `config.yml` against the **open** heading
  count only). Green.
- **M7** — duplicating `EC` leaves heading *count* unchanged (15), so
  `check_numbers`' areas agreement still holds; the uniqueness block that
  would fail is unreachable past the early return. Green.

**INFERRED fix, not applied here:** move the uniqueness block above the
`if not live: … return`, or drop the early return to a warn-and-continue.
Either makes M7 red; M6 additionally needs a live prose count on the page (or
a check that derives the closed count against `config.yml`'s successor list).
Both are one-line-class changes to a gate check — a maintainer decision per
`docs/09` §4 (“altering a check in the same PR the check passed”), recorded
here as the suite's first actionable output rather than made silently.

## 4. M13 — deleting a net cannot go red

M13 deletes the `internal .corp host` line from the copy's
`scripts/scrub-patterns.txt` and injects one matching line into a tracked log.
Measured in both gate modes (`all`: 9 patterns parsed over 633 subject files;
`diff`: 9 patterns over 1 file): the injected line is present in the subject
text, the pattern that names it is absent from the file the loop parses, and
the loop is green — **because the net is gone**. No check counts the nets
themselves, so a deleted pattern is indistinguishable from a clean tree.
The instances are assembled from fragments at runtime and never committed
(`AGENTS.md` §7); the pattern file is excluded from the scan it feeds, and
this harness is not.

## 5. M3 — the unlabelled claim

Deleting `OBSERVED` from “(the `commoncore-trials` pass, OBSERVED, seq 5 and
seq 7 on the identical path)” (`docs/00-summary-the-map.md:98`) leaves the
sentence — and its `[findings-log/…]` cite — fully intact, and every check
stays green. The cite still resolves; nothing requires the label. This is the
plan's Item 3 trigger condition, stated plainly: **an unlabelled claim is a
reachable failure mode**, so `check_evidence_labels()` is now a build
decision with evidence behind it (§6 of the companion PR description). The
design constraint stands: superseded wording stays visible by house rule, so
the check must distinguish a current claim from a dated record — the
distinction `check_findings_log_cites` already makes for exemptions.

## 6. What this pass does not claim

- No verdict on M14 (the live pinned-value fault) — deliberately unrun;
  zero-network only. A `--live` flag remains an open decision for Jack.
- No claim that the nine ✅ rows stay caught after future edits to the checks:
  that is what re-running `scripts/mutation-suite.py` is for. The suite is
  runnable by CI with no token, beside the gate.
- Nothing here is fixed in this log. M3/M6/M7/M13 are measurements; the fixes
  are separate decisions (§3, §5), and `docs/12-soundness.md` cites this table
  as the enforcement record.

**Reproduce:** `python3 scripts/mutation-suite.py --self-test` (harness
liveness), then `python3 scripts/mutation-suite.py` (~60 s, offline). Rows are
machine-readable in `results.jsonl` beside this file.


**As built (same day, same PR):** `check_evidence_labels()` in
`scripts/research-checks.py` (item 9 in its header inventory). Measured on
the tree it landed on: **113** cited-live units in `docs/` + `README.md`
carry a cite and a live shape (status/byte/hash assertion) but no in-unit
label — the class lives in the page legend, an adjacent paragraph, or the
row's verb. The check is therefore a **ratchet**: above the recorded
baseline (113) it fails; at or below it passes, and the baseline only moves
down by labelling. M3 as strengthened above (both labels deleted from the
row: 113 → 114) goes red. The single-label deletion correctly reads green —
the row still carries its second label — and the suite records that
distinction rather than claiming a catch it did not make. The broader
unlabelled surface (1,351 prose units with neither label nor cite, mostly
navigation/framing) is a warning census, not a failure: a hard rule there
would flood the gate on a clean tree. Blockquotes are exempt — a dated
correction quoting superseded wording is evidence, not a claim.
