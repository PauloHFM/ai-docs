# AGENTS.local.md — repo-specific rules

**Doc set:** 5 of 7 — see *Deviations*

## What this is

The source of truth for how AI collaborates across all my repos. Ships a vendored
`core/AGENTS.md`, templates for the rest of the doc set, and the cap-enforcement script that
consuming repos run in pre-commit and CI. Nothing here is application code.

## Stack

Markdown and POSIX-ish bash. No runtime, no dependencies, no build.

## Commands

| Task | Command |
|---|---|
| All gates | `pre-commit run --all-files` |
| Cap check | `scripts/check-doc-caps.sh` |
| Tests | `tests/test_doc_caps.sh && tests/test_install.sh` |
| Sync check | `./install.sh <repo> --check` (drift only, writes nothing) |
| Lint shell | `shellcheck scripts/*.sh tests/*.sh install.sh` |
| Lint YAML | `yamllint .` |

There is no coverage threshold or mutation testing: the only executable code is two scripts,
each covered by its own suite in `tests/`.

## References

- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/) — commit format (§5).
- [agents.md](https://agents.md) — the open convention the entry file's name follows.
- [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  — the ADR shape `DESIGN.md` uses.
- [pre-commit](https://pre-commit.com) — hook config, `language: script`, what `--all-files` sees.
- [ShellCheck wiki](https://www.shellcheck.net/wiki/) — what each `SCxxxx` warning means.
- [Claude Code settings](https://code.claude.com/docs/en/settings) — tool config such as
  `attribution` and `cleanupPeriodDays`.
- [Claude API pricing](https://platform.claude.com/docs/en/about-claude/pricing) — list prices for
  the session cost report (`SESSION-END.md`).

## Layout

```
core/AGENTS.md        the vendored universal rules — the product
core/DELEGATION.md    vendored too; docs/DELEGATION.md here is a symlink to it
core/SESSION-END.md   vendored; the session wrap-up checklist. docs/ symlinks to it
templates/            starting points copied into consuming repos
  examples/           filled-in reference versions
  github-workflows/   CI to copy (not this repo's own CI)
scripts/              check-doc-caps.sh
tests/                test_doc_caps.sh, test_install.sh
```

`AGENTS.md` at the root is a **symlink** to `core/AGENTS.md`, `docs/DELEGATION.md`
and `docs/SESSION-END.md` to their `core/` originals, and root `.yamllint` to
`templates/.yamllint`. This repo is the one
place where the shipped file isn't a copy — deliberate, so it can never drift from what it
ships. Consuming repos get real copies. **Editing `templates/.yamllint` therefore changes this
repo's own lint gate too**; that is the intent, but check both hats before changing it.

## Conventions specific to this repo

- **"The session is ending" runs `docs/SESSION-END.md`** — the
  wrap-up pass that puts the session's learnings into `DESIGN.md`/`MEMORY.md`/`TODO.md`.
- **`core/AGENTS.md` is the product.** Editing it means bumping the version stamp on line 1
  and re-vendoring to consuming repos. Never edit it casually.
- Templates are written for a *reader who is about to fill them in*: authoring rules live in
  an HTML comment at the top, so they travel with the file and don't survive into the output.
- The cap script must stay dependency-free and work on macOS bash 3.2 — no GNU-only flags,
  no `mapfile`, no `grep -P`.
- Every rule added to `core/AGENTS.md` needs a home in the escalation ladder: if it can't be
  stated in a line or two, it belongs in a template header instead.

## Boundaries — ask before touching

- `core/AGENTS.md` — changes propagate to every repo. Discuss before editing.
- `scripts/check-doc-caps.sh` — gates commits everywhere. Changes need tests first.

## Deviations from the standard doc set

- **No `ARCHITECTURE.md`** — the layout section above is the whole architecture; a separate
  file would just restate it.
- **No `README.md` tutorial section** — the adoption steps are the tutorial.
