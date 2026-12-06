# Offline static analysis with REA

REA (Reverse Engineer Anything) is a local static-analysis CLI and MCP server.
For this repository its useful capability is JavaScript application analysis:
it reconstructs an application graph from an extracted app directory or `.asar`
without executing the app or contacting a vendor. Evidence is returned with
authority, confidence, locations, limitations and unknowns attached.

This page describes the CLI-only workflow. It does not install anything into an
agent, does not change MCP configuration, and does not contact any vendor host.

## When to use it

- A question about what a **client bundle** does with a field, where string
  search found a token but not its consumer.
- A question about a v13 `display/message` presentation path that hand-reading
  logs cannot answer.
- Comparing two bundle versions for changed handling of the same field.

It does **not** establish what a live payload did. Static analysis says what the
bundle can do, not what happened on a particular account at a particular time.
Keep that evidence class distinct from OBSERVED live-capture claims.

## Run a pass

`scripts/rea-analyze.sh` wraps the documented invocation and records provenance:

```bash
./scripts/rea-analyze.sh /absolute/path/to/app-dir /absolute/output-dir [view-kind]
```

`view-kind` is `summary` (default), `javascript-facts` or `page-modules` (a `page` view over the `modules` collection). `modules` alone is not a valid view kind.

The script writes:

| File | Commit? | Meaning |
|---|---|---|
| `manifest.json` | **yes** | REA spec/version, Node/npm, dist-tag, evidence id, subject digest, digests and sizes |
| `view.json` | **yes** | Small projection for chat or git — this is what a finding cites |
| `analysis.json` | no | CLI summary with the evidence id |
| `evidence.json` | **never** | Full REA Evidence, can be hundreds of MB |
| `view-request.json` | no| Projection request, derived from the saved bundle |
| `*.stderr.log`, version files | no | Diagnostics and provenance inputs |

It refuses to overwrite an existing `analysis.json` or `evidence.json`, and it
never writes into `findings-log/`. A human or an agent decides whether a finding
is worth filing.

The underlying commands, for reference:

```bash
npx -y rea-agents@latest analyze-javascript-application /absolute/app --detail summary \
  --evidence_output evidence.json --json > analysis.json
# request: {"source":{"kind":"evidence-file","path":"/absolute/evidence.json"},
#           "view":{"kind":"summary"}}
npx -y rea-agents@latest inspect-analysis-view view-request.json --json > view.json
```

A single `.js` file is **not** a valid target: `analyze-javascript-application`
accepts only a directory or an `.asar`. Put the file in a scratch directory.

## Version and reproducibility

The script uses `REA_SPEC` (default `rea-agents@latest`) and records:

- `rea_spec` and the exact resolved `rea_version` (currently 7.0.0);
- `node_version`, `npm_version` and npm's `dist-tags.latest`;
- `evidence_id`, `subject_sha256`, and SHA-256 of evidence, analysis and view.

`@latest` keeps ad-hoc passes current. For a finding that will be cited later,
pin the exact version actually used (`REA_SPEC=rea-agents@7.0.0`) and keep the
manifest. The docs distinguish `@latest` from the repository `main`: main may
carry unreleased code, and the current release is what `@latest` resolves.

Node is a prerequisite, not something REA manages. Its current requirement is
`^22.23.4 || ^24.22.1 || >=26.12.1`.

## Findings-log contract

A finding that relies on REA records, in its dated directory:

1. **Seed** — the exact field or symbol traced, and why it was chosen.
2. **Command** — the script invocation or the exact CLI command.
3. **Version** — `rea_version`, `node_version`, `npm_version` from the manifest.
4. **Digests** — `evidence_id`, `subject_sha256`, and the evidence/analysis/view
   SHA-256 values.
5. **View** — which projection was read (`summary`, `javascript-facts`, `page-modules`,
   offset/limit) and where the cited line came from.
6. **Limitations/coverage** — REA's own `coverage`, limitations and unknowns,
   copied from the view, plus the repo's OBSERVED / SOURCE-OBSERVED / INFERRED
   class. A negative from an exhausted page is NOT absence outside coverage.
7. **Ledger** — `Requests: 0 of a 0 cap`, methods none, delay vacuous, with the
   file paths of the retained manifest and view.

Commit only the manifest and the view. Do not commit full Evidence, do not paste
it into chat, and do not put it in `findings-log/` — the gate's size and
append-only rules forbid it.

## Parallel lanes

REA passes are local and read-only on static artifacts. They belong in the
offline batch, alongside zero-request censuses. Do not mix them into a lane that
is fetching vendor data: the evidence classes are easy to confuse in the
write-up, even though the tool itself cannot conflict.

## What not to do

- Do not run `rea setup --all-detected`; it registers REA with every detected
  agent. No MCP registration is needed for this workflow.
- Do not install Hopper or use native providers for a static JS question.
- Do not add `rea-agents` to this repository's `package.json`; `npx` keeps it
  outside the project.
- Do not use a source checkout. A checkout needs `npm ci && npm run build:cached`
  and is only for unreleased features.
- Do not treat a successful exit as complete coverage. Inspect the view's
  `coverage`, `exhausted` flag and limitations before relying on a negative.

## Future: pinned CI

REA ships a pinned GitHub Actions example that installs the tool in a runner
temp directory, runs static analysis and uploads `analysis.json`, stderr and
exit code, with no secrets or native engine. This is a possible way to make a
committed REA result reproducible. Do not wire it into this repo until a
one-off pass has produced a finding worth pinning; exit zero is not a
completeness verdict, and the repo's gate is stricter than the example.
