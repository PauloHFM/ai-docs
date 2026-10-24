# REFERENCES — where to look first

<!--
WHERE TO LOOK BEFORE ASKING. AGENTS.md §6: on a doubt, the AI searches this file first and
raises the doubt only when nothing here settles it — naming where it looked.

ONE LINE PER SOURCE: `- [Title](url or repo path) — what it settles here.`
  The second half is the point: it tells the AI which source to open for which question.
  Official docs, specs, standards, the domain's authoritative sources, internal docs.
  Not this repo's own doc set — the session read order already covers it.

ADD A SOURCE when one settled a doubt and is not listed yet. That is how the list stays useful.
LINKS MOVE — list the URL a link lands on after redirects. Dead? Fix it or delete it, and
  update the date below whenever you re-check.
CAP — 50 entries. At the cap, delete what no longer settles anything.
-->

Links checked: 2026-10-24

## Shared — the sources every ai-docs repo uses

- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/) — commit format (`AGENTS.md` §5).
- [agents.md](https://agents.md/) — the open convention `AGENTS.md` follows.
- [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  — the ADR shape `DESIGN.md` uses.
- [pre-commit](https://pre-commit.com/) — how the gates run: hook config, what `--all-files` sees.
- [Claude API pricing](https://platform.claude.com/docs/en/about-claude/pricing) — list prices for the
  session cost report (`SESSION-END.md`).

## This repo

<!-- The stack's official docs, specs, standards, the domain's sources. For example:
     - [FastAPI](https://fastapi.tiangolo.com/) — routing, dependencies, request validation.
     - `docs/specs/po-matching.md` — finance's matching rules; the code follows it. -->
