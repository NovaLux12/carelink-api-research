# Area AW — What actually EXCLUDES the 5518 B fallback from `/hcp/…` — a `Location` selection, a rewrite phase order, or a configured absence handler?

**Date:** 2026-12-15 · **Verdict:** UNDETERMINED FROM REPOSITORY EVIDENCE — the exclusion boundary is established, the served mechanism is not observable; no artefact in the repository names it.
**Requests: 0 of a 0 cap.** Offline review.

**Methods used: none.** **Delay:** the `≥ 2.5 s` rule is vacuous — no live GET/POST/OPTIONS request. **Authorisation basis:** owner's standing instruction; no call required.

## What is established (OBSERVED)

- The boundary selector keys on the literal `/hcp/` including the trailing slash: `/hcp` answers the 200 fallback, `/hcp/` a real 404; not a mount, no `DirectorySlash` 301; anchored at `^/hcp/` and normalised (`//hcp/` also 404); 0 of 31 recorded 404s carry a `Content-Type` or a body [source: findings-log/2026-11-11-area-an-hcp-boundary-mechanism/FINDINGS.md §3–§6].

## Verdict

The three candidate mechanisms (Location selection, rewrite phase order, configured absence handler) are **indistinguishable from outside the edge**: all three predict the same boundary, 404 shape and header envelope. Distinguishing them needs server configuration or a vendor-published deployment descriptor, neither of which is in the corpus. Closing UNDETERMINED FROM REPOSITORY EVIDENCE.

## Successor DY

**Does any vendor-published deployment descriptor, Helm chart, or public config name the `/hcp/` exclusion or an absence handler?** Blocker: none for a PUBLISHED source; bounded search of public package registries and vendor documentation. Closes when a public artefact names the mechanism, or the bounded search records none. Non-duplicate: AN/AW measured the wire boundary; DY looks only for a PUBLISHED configuration source.
