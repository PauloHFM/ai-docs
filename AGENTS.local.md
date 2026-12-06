# AGENTS.local.md — repo-specific rules

**Doc set:** 7 of 8 — see *Deviations*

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
| Freshness | `scripts/check-freshness.sh` |
| Link check | `scripts/check-links.sh` |
| Tool-paths check | `scripts/check-tool-paths.sh` |
| Stamp check | `scripts/check-stamps.sh [base-ref]` (staged vendored files against HEAD) |
| Tests | `for t in tests/test_*.sh; do bash "$t"; done` (caps, freshness, links, tool-paths, install, stamps, commit-msg, private-names) |
| Sync check | `./install.sh <repo> --check` (drift only, writes nothing) |
| Lint shell | `shellcheck scripts/*.sh tests/*.sh install.sh` |
| Lint YAML | `yamllint .` |

There is no coverage threshold or mutation testing: the only executable code is eight scripts,
each covered by its own suite in `tests/`.

## Layout

```
core/AGENTS.md        the vendored universal rules — the product
core/DELEGATION.md    vendored too; docs/DELEGATION.md here is a symlink to it
core/SESSION-END.md   vendored; the session wrap-up checklist. docs/ symlinks to it
templates/            starting points copied into consuming repos
  examples/           filled-in reference versions
  github-workflows/   CI to copy (not this repo's own CI)
scripts/              check-doc-caps.sh, check-freshness.sh, check-links.sh,
                      check-commit-msg.sh, check-private-names.sh, check-tool-paths.sh (vendored);
                      check-stamps.sh (here only)
tests/                one suite per script, plus test_install.sh and test_hygiene.sh
docs/private/         GITIGNORED: other repos' names, machine facts (ADR-031); never committed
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
  and re-vendoring to consuming repos. Never edit it casually. Every vendored file bumps its
  stamp on every change — `scripts/check-stamps.sh` fails the commit otherwise (ADR-025).
- Templates are written for a *reader who is about to fill them in*: authoring rules live in
  an HTML comment at the top, so they travel with the file and don't survive into the output.
- The cap script must stay dependency-free and work on macOS bash 3.2 — no GNU-only flags,
  no `mapfile`, no `grep -P`.
- Every rule added to `core/AGENTS.md` needs a home in the escalation ladder: if it can't be
  stated in a line or two, it belongs in a template header instead.
- **A trial worth keeping becomes `docs/investigations/YYYY-MM-DD-<topic>.md`**, from its
  `TEMPLATE.md`. Concluded ones are frozen: new evidence goes in a new file that supersedes.
- **Zero-context read before a commit (pilot, ADR-033, ADR-034).** Before proposing a commit
  (`AGENTS.md` §5) that adds an ADR or changes what `core/` or an ADR says (a typo or a stamp
  does not count). A small-tier session cannot spawn: its commit body says
  `Zero-context read: skipped (small tier)`. Otherwise, in order:
  1. Write your own findings, one `P|<severity>|<file:line>|<what>` line each, to a scratch file
     outside the repo, where the reader cannot see it.
  2. Spawn a fresh subagent one tier down: a reason to spawn beside those in `AGENTS.md` §7, and
     the one exception to its "Brief it fully", since the brief never says what the text is
     meant to say. Use the brief in `docs/investigations/2026-11-04-zero-context-review.md`, with
     "Do not edit, create or delete files" replaced by "Create only your report, at <a second
     scratch file>".
  3. You judge what it finds. Match every quote and count from its report file, never by eye
     (`DELEGATION.md` §4, "Research, not edits"). A paraphrase that misreads the text is a Major
     against the text. Fix or decline each finding.
  4. No report after one retry: write `Zero-context read: not run`. Never review it inline in its
     place — that is a same-session review. Then stage and run the gates.
  5. The commit body lists your `P|` lines, then each Blocker or Major (the reader's label) not
     among them — same problem, same place — as `fixed` or `declined: <why>`. It ends
     `Zero-context read: <found> found, <new> new Blocker/Major fixed, <tokens> reader tokens`,
     `?` where the tool shows no count.

## Boundaries — ask before touching

- `core/AGENTS.md` — changes propagate to every repo. Discuss before editing.
- `scripts/check-doc-caps.sh` — gates commits everywhere. Changes need tests first.

## Deviations from the standard doc set

- **No `ARCHITECTURE.md`** — the layout section above is the whole architecture; a separate
  file would just restate it.
- **No `README.md` tutorial section** — the adoption steps are the tutorial.
