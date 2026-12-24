#!/usr/bin/env python3
"""mutation-suite.py — prove the offline checks can fail, and say which cannot.

Usage:
    python3 scripts/mutation-suite.py            # run M1-M13, print the table
    python3 scripts/mutation-suite.py --self-test  # harness liveness only

The pattern is crypto-notes' lean/README mutants table: apply ONE deliberate
fault to a scratch copy of the tree, run the SAME offline checks the gate runs
(`scripts/research-checks.py` whole-tree checks + the gate's citation-integrity
pass + the scrub loop's pattern file), and record which named check goes red —
including a row for a fault NOTHING catches. The output is a measurement of
which invariants are enforced, not a claim that all of them are.

ZERO NETWORK. No vendor host, no archive host, no `curl`, no `hurl`, no
`.check.sh` suite is invoked. The vendor suite (`05-public-config.check.sh`)
is the gate's own design and is NOT run here — see findings-log
`2026-12-24-mutation-suite`. `research-checks.py` is run WITHOUT `--suite-log`,
so the runtime count is derived from `measure_assertions.py`, not observed —
the same derivation the gate falls back to when it has no suite log.

SCRATCH, never the live tree. Every fault is applied to a copy built under a
temp dir (`.loop/` excluded as untracked scratch; `.git` COPIED — the ledger
census verifies prose figures against the tree at named commits, so a fresh
single-commit scratch makes the baseline red with artefacts, see
`copy_tree`). The copied working tree is committed as the baseline and
`refs/remotes/origin/main` is pointed at it, so `check_append_only`'s
three-dot diff behaves exactly as it does on the real repo. Each fault is then
applied, the checks run, and the fault reverted (`git checkout -- .` +
`git clean -fd findings-log/`). The live tree is never written to.

WHY A SCRATCH GIT REPO, not a plain copy. Two checks are git-shaped:
`check_append_only` diffs `origin/main...HEAD` under `findings-log/`, and
`check_ledger_census` derives its population from `git ls-files`. A plain file
copy makes the first silently skip ("no origin/main") and the second read an
empty population — both false greens of exactly the shape docs/09 §5 records.
So the copy is a real repo with a real ref, and the harness asserts the
baseline (unmutated copy) is green before measuring anything: a red baseline
would make every "caught" verdict meaningless.

FAULT CATALOGUE (M1-M13; M14 is the live one and is deliberately absent —
zero-network only, see the log). Each fault asserts a NAMED check goes red;
the named check is part of the fault's definition, so a fault caught by a
DIFFERENT check than the one named is reported as "caught by X, not the named
Y" — still a catch, but a different one than intended, and recorded as such.

    M1  change a prose count in README ("217 pinned assertions" -> 218)
            -> check_numbers (static sites)
    M2  change docs/00 "pins 217 of these facts" -> 218
            -> check_numbers (static sites, the map)
    M3  delete the evidence labels (OBSERVED + INFERRED) from a cited row,
            sentence + cite left standing
            -> check_evidence_labels (ratchet: cited-live unlabelled count
               113 -> 114 > baseline fails). NOTE: deleting only ONE of the
               row's two labels still leaves it labelled and correctly
               reads green — measured 2026-12-24.
    M4  break a [source: ...] path in docs/ (one character)
            -> gate citation-integrity pass
    M5  break a findings-log cite inside a findings-log file
            -> check_findings_log_cites
    M6  delete a docs/11 Closed row without touching the prose count
            -> check_prose_counts
    M7  reuse an area letter (### EB. -> ### EC., duplicating EC)
            -> check_prose_counts uniqueness (via check_numbers areas too)
    M8  drop `ITERATION:` from the loop prompt
            -> check_prompt_parity
    M9  add a fake 1.2 MB file under findings-log/
            -> check_log_hygiene (>1MiB)
    M10 rewrite a findings-log sentence in place (no dated Correction)
            -> check_append_only (fault COMMITTED first: the check diffs
               origin/main...HEAD, so an uncommitted rewrite is invisible to
               it by construction — measured 2026-12-24 both ways)
    M11 add an allow-unresolved-cites with no reason
            -> check_findings_log_cites (malformed exemption)
    M12 change config.yml's open-area figure without the page
            -> check_numbers (areas) / check_prose_counts
    M13 delete a scrub-pattern line and inject one matching line
            -> check_scrub_patterns (net-set guard). The gate's leak LOOP
               stays green by construction — the net is gone — so M13 is
               caught by the guard that counts the nets (added 2026-12-24),
               and the suite asserts exactly that, not loop-red.

M13 is special: the fault is in the PATTERN FILE, and the named check is
`check_scrub_patterns` (the net-set guard in research-checks.py). The suite
also runs the gate's loop construction (`grep -cEi "$pat"` over the subject
blob) against the copy's own pattern file to show the loop itself stays green
— the same bytes the gate evals, never a re-implementation with its own
pattern list. The injected line is assembled from fragments at runtime so no
committed artefact contains a complete instance (AGENTS_ixx §7; the pattern
file itself is excluded from the scan it feeds, and this harness is not).

`--self-test` proves the harness can fail: it runs the baseline, one known
caught fault (M1) and one known uncaught fault (M3) in the scratch, and exits
non-zero unless the first is caught, the second is not, and the baseline is
green. A suite that cannot fail is worse than no suite (docs/09 §5).

Exit code: 0 when the harness measured cleanly (regardless of how many faults
went uncaught — an uncaught fault is a FINDING, not a harness failure); 1 when
the baseline is red, a fault fails to apply, or a check errors.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# The gate's citation-integrity pass, eval'd verbatim from
# scripts/research-gate.sh (the python heredoc at its "5: citations" section).
# Extracted at run time, never re-typed: a re-typed copy that drifted from the
# gate would measure the wrong thing and still print a tidy table. The
# extraction guards below fail the harness if the gate's shape moved.
GATE = os.path.join(ROOT, 'scripts', 'research-gate.sh')

IGNORE = {'.git', '.loop', '__pycache__', '.venv', 'node_modules', '.tox'}


def run(cmd, cwd, timeout=300):
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True,
                          timeout=timeout)


def copy_tree(dst):
    """Copy the working tree AND its git history.

    History is load-bearing, not decoration: `check_ledger_census` verifies
    each prose census figure against the tree at the commit its anchor names
    (`git cat-file -e <sha>^{commit}`, `git ls-tree <sha>`). A fresh
    single-commit scratch has no parent commits, so every anchored figure
    reads as unanchored and the BASELINE goes red — measured 2026-12-24: six
    false failures in docs/11's census statements, all "no resolving commit
    anchor", all artefacts of the copy, none of the tree. So the copy carries
    `.git` (hardlinked objects where the filesystem allows) and the unmutated
    working tree is committed on top as the baseline the faults are measured
    against. `.loop/` stays excluded: it is untracked scratch, and a fault
    must never be able to hide in it.
    """
    def ignore(dirpath, names):
        return [n for n in names if n in IGNORE - {'.git'}]
    shutil.copytree(ROOT, dst, ignore=ignore, symlinks=False)
    git_dir = os.path.join(dst, '.git')
    if not os.path.isdir(git_dir):
        raise RuntimeError('copy_tree: no .git directory in the copy — the '
                           'ledger census needs real history (see docstring)')


def init_scratch(dst):
    """Commit the copied working tree (which may be dirty vs its HEAD) as the
    mutation baseline, and point refs/remotes/origin/main at it so
    `check_append_only`'s three-dot diff behaves as it does on the real repo.
    """
    r = run(['git', 'add', '-A'], dst)
    if r.returncode != 0:
        raise RuntimeError(f'scratch add failed: {r.stderr[:300]}')
    r = run(['git', '-c', 'user.email=mutation-suite@localhost',
             '-c', 'user.name=mutation-suite',
             'commit', '-q', '--allow-empty',
             '-m', 'scratch baseline: unmutated copy'], dst)
    if r.returncode != 0:
        raise RuntimeError(f'scratch commit failed: {r.stderr[:300]}')
    r = run(['git', 'rev-parse', 'HEAD'], dst)
    head = r.stdout.strip()
    run(['git', 'update-ref', 'refs/remotes/origin/main', head], dst)
    return head


def checks_output(dst):
    r = run(['python3', 'scripts/research-checks.py'], dst)
    return r.returncode, r.stdout + r.stderr


def gate_citation_block():
    text = open(GATE, encoding='utf-8').read()
    m = re.search(r"BROKEN=\$\(python3 - <<'PY'\n(.*?)PY\n\)", text, re.S)
    if not m or 'findings-log/' not in m.group(1) or 'BROKEN=' not in m.group(1):
        raise RuntimeError('gate citation-integrity block not found verbatim '
                           'in scripts/research-gate.sh — the gate moved; '
                           're-read it before trusting this harness')
    return m.group(1)


def citation_verdict(dst):
    """Run the gate's own citation python in the copy; return (n_broken, lines)."""
    code = gate_citation_block()
    r = run(['python3', '-c', code], dst)
    n = None
    bad = []
    for line in r.stdout.splitlines():
        if line.startswith('BROKEN='):
            try:
                n = int(line.split('=', 1)[1])
            except ValueError:
                n = None
        elif line.strip():
            bad.append(line.strip())
    if n is None:
        raise RuntimeError(f'citation pass produced no BROKEN= count: '
                           f'{r.stdout[:200]!r} {r.stderr[:200]!r}')
    return n, bad


def read(dst, rel):
    with open(os.path.join(dst, rel), encoding='utf-8', errors='replace') as fh:
        return fh.read()


def write(dst, rel, text):
    with open(os.path.join(dst, rel), 'w', encoding='utf-8') as fh:
        fh.write(text)


def frag(*parts):
    return ''.join(parts)


# --------------------------------------------------------------------- faults
# Each fault: (id, description, named_check, apply_fn). apply_fn(dst) mutates
# the scratch copy and returns a short evidence string, or raises if the
# fault does not apply (a fault that cannot be applied is a harness failure,
# not a result).

def _sub_once(dst, rel, old, new):
    t = read(dst, rel)
    if t.count(old) != 1:
        raise RuntimeError(f'{rel}: expected exactly 1 occurrence of {old!r}, '
                           f'found {t.count(old)}')
    write(dst, rel, t.replace(old, new, 1))
    return f'{rel}: {old!r} -> {new!r}'


def f_m1(dst):
    return _sub_once(dst, 'README.md',
                     '**217 pinned assertions** — 431 execute per run',
                     '**218 pinned assertions** — 431 execute per run')


def f_m2(dst):
    return _sub_once(dst, 'docs/00-summary-the-map.md',
                     'pins 217 of these facts', 'pins 218 of these facts')


def f_m3(dst):
    # Delete BOTH evidence labels in the cited row, leave the sentence and
    # its [findings-log/…] cite standing. (The row carries OBSERVED early and
    # INFERRED later; deleting only the first still leaves the row labelled —
    # measured 2026-12-24, the single-label mutant reads green even under
    # check_evidence_labels, which is correct behaviour for a labelled row.)
    rel = 'docs/00-summary-the-map.md'
    t = read(dst, rel)
    if t.count('pass, OBSERVED, seq 5 and seq 7') != 1:
        raise RuntimeError(f'{rel}: M3 anchor (OBSERVED) not unique')
    if t.count('gateway reconfiguration is **INFERRED and unresolved**') != 1:
        raise RuntimeError(f'{rel}: M3 anchor (INFERRED) not unique')
    t = t.replace('pass, OBSERVED, seq 5 and seq 7', 'pass, seq 5 and seq 7', 1)
    t = t.replace('gateway reconfiguration is **INFERRED and unresolved**',
                  'gateway reconfiguration is **unresolved**', 1)
    write(dst, rel, t)
    return (f'{rel}: deleted OBSERVED and INFERRED labels from the cited '
            'commoncore row, sentence + cite left standing')


def f_m4(dst):
    # Break a [source:] path in docs/ by one character (area-a -> area-q).
    return _sub_once(dst, 'docs/00-summary-the-map.md',
                     '[source: findings-log/2026-10-12-area-a-clinic-portal-region/FINDINGS.md §1].',
                     '[source: findings-log/2026-10-12-area-q-clinic-portal-region/FINDINGS.md §1].')


def f_m5(dst):
    # Break a findings-log cite inside a findings-log file: the 2026-12-19 log
    # cites the 2026-12-18 log at its line 8, unambiguously.
    return _sub_once(dst,
                     'findings-log/2026-12-19-frozen-payload-episodes/FINDINGS.md',
                     'findings-log/2026-12-18-post-release-2026-12-18/FINDINGS.md',
                     'findings-log/2026-12-18-post-release-2026-12-19/FINDINGS.md')


def f_m6(dst):
    # Delete the first Closed-table row (line-initial "| BD — ...") without
    # touching any prose. The row is one physical line.
    rel = 'docs/11-suggested-research-areas.md'
    lines = read(dst, rel).splitlines(keepends=True)
    for i, line in enumerate(lines):
        if re.match(r'^\|\s+[A-Z]{1,2}\s+—', line):
            del lines[i]
            write(dst, rel, ''.join(lines))
            return f'deleted Closed row at {rel}:{i + 1} ({line[:40]!r}...)'
    raise RuntimeError('no Closed row found in docs/11')


def f_m7(dst):
    # Reuse an area letter: rename ### EB. to ### EC. — EC already exists.
    return _sub_once(dst, 'docs/11-suggested-research-areas.md',
                     '### EB. Does an unmounted-literal',
                     '### EC. Does an unmounted-literal')


def f_m8(dst):
    return _sub_once(dst, '.github/prompts/loop-close-areas.prompt.md',
                     '   ITERATION: <n>', '   ITERATION <n>')


def f_m9(dst):
    rel = 'findings-log/2026-12-24-mutation-suite-probe.bin'
    path = os.path.join(dst, rel)
    with open(path, 'wb') as fh:
        fh.write(b'x' * (1_048_576 + 1))
    return f'added {rel} ({os.path.getsize(path)} bytes)'


def f_m10(dst):
    # Rewrite a sentence in place in a findings-log file that carries NO
    # Correction heading, so no dated Correction can mask the rewrite. The
    # 2026-12-18 log has no `## Correction (` heading (verified at build time
    # by the harness's own guard).
    rel = 'findings-log/2026-12-18-post-release-2026-12-18/FINDINGS.md'
    t = read(dst, rel)
    if re.search(r'^## Correction \(\d{4}-\d{2}-\d{2}\)', t, re.M):
        raise RuntimeError(f'{rel} already carries a Correction section — '
                           'pick a log without one for M10')
    return _sub_once(dst, rel,
                     'no structural change in any route the bridge depends on',
                     'no structural change in any route the bridge depends upon')


def f_m11(dst):
    # Add an allow-unresolved-cites exemption with no reason. The appended
    # comment must survive check_findings_log_cites' comment stripping to be
    # seen as an ALLOW entry (it is parsed from comments before stripping).
    rel = 'findings-log/2026-12-19-frozen-payload-episodes/FINDINGS.md'
    t = read(dst, rel)
    write(dst, rel, t + '\n<!-- allow-unresolved-cites: '
                         'findings-log/2026-01-01-nonexistent/FINDINGS.md -->\n')
    return f'appended reasonless exemption to {rel}'


def f_m12(dst):
    return _sub_once(dst, '.github/ISSUE_TEMPLATE/config.yml',
                     'about: 15 open areas', 'about: 16 open areas')


def f_m13(dst):
    # Delete the "internal .corp host" pattern line from the copy's pattern
    # file, and inject one line matching it into a tracked .md. The instance
    # is assembled from fragments so no committed artefact (this file) ever
    # contains a complete instance.
    rel = 'scripts/scrub-patterns.txt'
    lines = read(dst, rel).splitlines(keepends=True)
    kept = [l for l in lines if not l.startswith('internal .corp host|')]
    if len(kept) != len(lines) - 1:
        raise RuntimeError(f'{rel}: expected exactly 1 internal .corp host '
                           f'line, dropped {len(lines) - len(kept)}')
    write(dst, rel, ''.join(kept))
    inst = frag('build', '.corp')
    target = 'findings-log/2026-12-19-frozen-payload-episodes/FINDINGS.md'
    write(dst, target, read(dst, target) + f'\nM13 probe line: {inst}\n')
    return ('deleted the internal .corp host pattern; injected a matching '
            f'line into {target}')


FAULTS = [
    ('M1', 'prose count in README (217 -> 218 pinned assertions)',
     'check_numbers (static sites)', f_m1),
    ('M2', 'docs/00 "pins 217 of these facts" -> 218',
     'check_numbers (static sites, the map)', f_m2),
    ('M3', 'delete both evidence labels from a cited row, sentence standing',
     'check_evidence_labels (ratchet 113 -> 114)', f_m3),
    ('M4', 'break a [source:] path in docs/ (one character)',
     'gate citation-integrity pass', f_m4),
    ('M5', 'break a findings-log cite inside a findings-log file',
     'check_findings_log_cites', f_m5),
    ('M6', 'delete a docs/11 Closed row, prose untouched',
     'check_prose_counts', f_m6),
    ('M7', 'reuse an area letter (### EB. -> ### EC.)',
     'check_prose_counts uniqueness', f_m7),
    ('M8', 'drop ITERATION: from the loop prompt',
     'check_prompt_parity', f_m8),
    ('M9', 'add a fake >1MiB file under findings-log/',
     'check_log_hygiene (>1MiB)', f_m9),
    ('M10', 'rewrite a findings-log sentence in place, no Correction',
     'check_append_only', f_m10),
    ('M11', 'allow-unresolved-cites with no reason',
     'check_findings_log_cites (malformed exemption)', f_m11),
    ('M12', 'config.yml open-area figure without the page (15 -> 16)',
     'check_numbers (areas)', f_m12),
    ('M13', 'delete a scrub pattern + inject a matching line',
     'check_scrub_patterns (net-set guard)', f_m13),
]


# ------------------------------------------------------------------ measuring
CHECK_SECTION = {
    'numbers': '--- numbers',
    'prose counts': '--- prose counts',
    'findings-log citations': '--- findings-log citations',
    'findings-log hygiene': '--- findings-log hygiene',
    'priorities sync': '--- priorities sync',
    'prompt parity': '--- prompt parity',
    'findings-log append-only': '--- findings-log append-only',
    'ledger census': '--- ledger census',
}


def failing_sections(out):
    """Section headers whose body contains a '!!' failure line."""
    bad = []
    cur = None
    for line in out.splitlines():
        if line.startswith('--- '):
            cur = line
        elif line.strip().startswith('!!') and cur:
            bad.append(cur)
    return bad


def scrub_loop_verdict(dst, mode):
    """Apply the gate's own matching loop to the copy's pattern file.

    Mirrors research-gate.sh: build the ADDED blob in `mode` (all = cat every
    tracked subject file; diff = added lines vs the scratch origin/main),
    then per pattern `grep -cEi`. The pattern file and the gate itself are
    excluded exactly as the gate excludes them. Returns (hits_by_pattern,
    n_subject_files). This is the gate's construction, re-run — not a second
    implementation of the patterns.
    """
    pat_rel = 'scripts/scrub-patterns.txt'
    pats = []
    for line in read(dst, pat_rel).splitlines():
        if line.startswith('#') or not line.strip():
            continue
        name, sep, pat = line.partition('|')
        if sep and name.strip() and pat.strip():
            pats.append((name.strip(), pat.strip()))
    if not pats:
        raise RuntimeError(f'{pat_rel}: parsed 0 patterns — vacuous scan')

    excl = {'scripts/research-gate.sh', pat_rel}
    if mode == 'all':
        r = run(['git', 'ls-files', '*.md', '*.yml', '*.yaml', '*.sh',
                 '*.hurl', '*.json'], dst)
        files = [f for f in r.stdout.splitlines()
                 if f.strip() and f.strip() not in excl]
        blob = ''
        for f in files:
            p = os.path.join(dst, f)
            if os.path.isfile(p):
                blob += read(dst, f) + '\n'
    elif mode == 'diff':
        r = run(['git', 'diff', '--name-only', '--diff-filter=ACM',
                 'origin/main'], dst)
        files = [f for f in r.stdout.splitlines()
                 if f.strip() and re.search(r'\.(md|yml|yaml|sh|hurl|json)$', f)
                 and f.strip() not in excl]
        blob = ''
        for f in files:
            d = run(['git', 'diff', '-U0', 'origin/main', '--', f], dst)
            blob += '\n'.join(l for l in d.stdout.splitlines()
                              if l.startswith('+') and not l.startswith('+++'))
            blob += '\n'
    else:
        raise ValueError(mode)

    hits = {}
    for name, pat in pats:
        r = run(['grep', '-cEi', pat], dst)
        # grep reads stdin via input=; emulate with a temp write.
        tmp = tempfile.NamedTemporaryFile('w', delete=False, encoding='utf-8')
        try:
            tmp.write(blob)
            tmp.close()
            with open(tmp.name, encoding='utf-8') as fh:
                r = subprocess.run(['grep', '-cEi', pat], stdin=fh,
                                   capture_output=True, text=True)
            hits[name] = int(r.stdout.strip() or 0)
        finally:
            os.unlink(tmp.name)
    return hits, len(files)


def revert(dst):
    run(['git', 'checkout', '--', '.'], dst, timeout=120)
    run(['git', 'clean', '-fd', 'findings-log/'], dst, timeout=120)


def measure_one(dst, fid, commit=False):
    """Apply one fault, measure, revert.

    `commit=True` commits the fault before measuring. Only M10 needs it:
    `check_append_only` diffs `origin/main...HEAD`, so an UNCOMMITTED rewrite
    is invisible to it by construction — measured 2026-12-24, the same fault
    uncommitted reads green and committed reads red with the named failure.
    The other faults are whole-tree string checks and see the working tree
    either way; committing them would only slow the suite. The distinction is
    recorded in the results table rather than smoothed over, because "the
    check cannot see an uncommitted rewrite" is itself a finding about what
    the check covers — and the gate's diff mode has the same property on a
    real PR until the branch is pushed.
    """
    fn = dict((f[0], f[3]) for f in FAULTS)[fid]
    evidence = fn(dst)
    base = None
    if commit:
        base = run(['git', 'rev-parse', 'HEAD'], dst).stdout.strip()
        run(['git', 'add', '-A'], dst)
        r = run(['git', '-c', 'user.email=mutation-suite@localhost',
                 '-c', 'user.name=mutation-suite',
                 'commit', '-qm', f'mutation {fid}'], dst)
        if r.returncode != 0:
            raise RuntimeError(f'{fid}: fault commit failed: {r.stderr[:300]}')
    rc, out = checks_output(dst)
    sections = failing_sections(out)
    n_cit, cit_lines = citation_verdict(dst)
    scrub = {}
    if fid == 'M13':
        for mode in ('all', 'diff'):
            hits, nfiles = scrub_loop_verdict(dst, mode)
            scrub[mode] = (hits, nfiles)
    if base:
        run(['git', 'reset', '--hard', '-q', base], dst)
    revert(dst)
    return evidence, rc, sections, (n_cit, cit_lines), scrub


def verdict_for(fid, named, rc, sections, cit, scrub):
    """Return (caught_by, note). A fault is caught if the named check — or,
    reported as such, any check — goes red."""
    if fid == 'M4':
        n, lines = cit
        return (('gate citation-integrity', lines[:2]) if n > 0
                else ('NOTHING — citation pass green', ''))
    if fid == 'M13':
        # Caught by the net-set guard, NOT by the leak loop: the loop stays
        # green BECAUSE the pattern that would have fired was deleted — that
        # fact is the note, measured in both modes below. The verdict is
        # `check_scrub_patterns` going red (rc != 0 with its section in
        # `sections`); without the guard this read NOTHING (2026-12-24 first
        # measurement). The loop numbers are still measured and reported, so
        # the table shows both halves: loop green, guard red.
        parts = []
        for mode, (hits, nfiles) in scrub.items():
            parts.append(f'{mode}: {len(hits)} patterns parsed, '
                         f'{nfiles} subject files, loop green (net gone)')
        note = '; '.join(parts)
        if rc != 0 and any('scrub' in s for s in sections):
            return ('check_scrub_patterns (net-set guard)', note)
        if rc != 0:
            return ('; '.join(sections) or 'research-checks.py', note)
        return ('NOTHING — net deleted, guard green too', note)
    if rc != 0:
        return ('; '.join(sections) or 'research-checks.py (unsectioned)', '')
    return ('NOTHING', 'research-checks.py green')


def run_suite(verbose=True):
    tmp = tempfile.mkdtemp(prefix='mutation-suite-')
    dst = os.path.join(tmp, 'tree')
    try:
        copy_tree(dst)
        head = init_scratch(dst)
        if verbose:
            print(f'scratch: <temp copy of {ROOT}>, baseline {head[:12]}')
        rc, out = checks_output(dst)
        if rc != 0:
            print('BASELINE RED — unmutated copy fails research-checks.py:')
            print(out[-3000:])
            return 1, []
        if verbose:
            print('baseline (unmutated copy): research-checks.py green')
        n_cit, _ = citation_verdict(dst)
        if n_cit != 0:
            print(f'BASELINE RED — citation pass reports {n_cit} broken')
            return 1, []
        rows = []
        for fid, desc, named, _fn in FAULTS:
            # M10 is committed before measuring — see measure_one.
            evidence, rc, sections, cit, scrub = measure_one(
                dst, fid, commit=(fid == 'M10'))
            caught_by, note = verdict_for(fid, named, rc, sections, cit, scrub)
            row = {'id': fid, 'desc': desc, 'named': named,
                   'evidence': evidence, 'caught_by': caught_by, 'note': note,
                   'rc': rc, 'sections': sections}
            rows.append(row)
            if verbose:
                mark = '✅' if caught_by != 'NOTHING' and not str(caught_by).startswith('NOTHING') else '❌'
                print(f'{fid:4s} {mark} named={named!r} caught_by={caught_by!r} :: {note}')
        return 0, rows
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--self-test', action='store_true',
                    help='harness liveness: baseline green, M1 caught, M3 not')
    args = ap.parse_args()

    if args.self_test:
        tmp = tempfile.mkdtemp(prefix='mutation-suite-selftest-')
        dst = os.path.join(tmp, 'tree')
        fails = []
        try:
            copy_tree(dst)
            init_scratch(dst)
            rc, _ = checks_output(dst)
            if rc != 0:
                fails.append('baseline copy is red — measurement would be vacuous')
            _, rc1, _, _, _ = measure_one(dst, 'M1')
            if rc1 == 0:
                fails.append('M1 (prose count) was NOT caught — harness cannot fail')
            # measure_one reverts; M3 must stay green only when the row keeps
            # a label — with both labels deleted it must go red (ratchet).
            _, rc3, _, _, _ = measure_one(dst, 'M3')
            if rc3 == 0:
                fails.append('M3 (both labels deleted from a cited row) was '
                             'NOT caught — check_evidence_labels cannot fail')
            if not fails:
                print('self-test passed (baseline green, M1 caught, M3 caught)')
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        for f in fails:
            print(f'  !! {f}')
        return 1 if fails else 0

    rc, _rows = run_suite()
    return rc


if __name__ == '__main__':
    sys.exit(main())
