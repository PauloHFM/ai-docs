# REFERENCES — where to look first

<!--
Search first on doubts (AGENTS.md §6). One line/source: `- [Title](url or path) — what it settles.`
Skip this repo's own doc set. Add `*Caution:*` for weak spots; list resolved redirect URLs and
update `Links checked:` when verified. Cap: 50 entries.
-->

Links checked: 2026-10-24

## Lookup order

1. This list, top to bottom. <!-- Should one source come first? Name it here. -->
2. Primary sources on the wider web — official docs, specs, release notes, source code. Note
   the date read.
3. Still unresolved? Say so, naming what you checked and what conflicts, then ask.

A listed source is where to look, not ground truth. When sources conflict, investigate rather
than take the first match. A term from a source enters `CONCEPTS.md` only once the project
adopts it.

## Shared — the sources every ai-docs repo uses

- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/) — commit format
  (`AGENTS.md` §5). *Caution:* the spec requires only `feat` and `fix`; the other types are convention.
- [agents.md](https://agents.md/) — the open convention `AGENTS.md` follows.
- [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  — Nygard's ADR: title, context, decision, status, consequences; a reversed decision is kept and
  marked superseded. Options considered come from MADR, not from this post.
- [pre-commit](https://pre-commit.com/) — how the gates run: hook config, what `--all-files` sees.
- [Claude API pricing](https://platform.claude.com/docs/en/about-claude/pricing) — list prices for the
  session cost report (`SESSION-END.md`). *Caution:* prices change and the page has no updated-on
  marker, so quote them with the date read; cache writes differ by TTL, cache reads by model.

## This repo

<!-- The stack's official docs, specs, standards, the domain's sources. For example:
     - [FastAPI](https://fastapi.tiangolo.com/) — routing, dependencies, request validation.
     - `docs/specs/po-matching.md` — finance's matching rules; the code follows it. -->
