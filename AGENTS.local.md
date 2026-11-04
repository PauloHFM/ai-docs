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
| Stamp check | `scripts/check-stamps.sh [base-ref]` (staged vendored files against HEAD) |
| Tests | `for t in tests/test_*.sh; do bash "$t"; done` (cap script, installer, stamps, commit-msg, private-names) |
| Sync check | `./install.sh <repo> --check` (drift only, writes nothing) |
| Lint shell | `shellcheck scripts/*.sh tests/*.sh install.sh` |
| Lint YAML | `yamllint .` |

There is no coverage threshold or mutation testing: the only executable code is five scripts,
each covered by its own suite in `tests/`.

## Layout

```
core/AGENTS.md        the vendored universal rules — the product
core/DELEGATION.md    vendored too; docs/DELEGATION.md here is a symlink to it
core/SESSION-END.md   vendored; the session wrap-up checklist. docs/ symlinks to it
templates/            starting points copied into consuming repos
  examples/           filled-in reference versions
  github-workflows/   CI to copy (not this repo's own CI)
scripts/              check-doc-caps.sh, check-commit-msg.sh, check-private-names.sh (vendored);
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
- **Zero-context read before a commit (pilot, ADR-033).** Before proposing a commit (§5) that
  changes what `core/` or an ADR says (a typo or a stamp does not count), send it to a fresh
  subagent one tier down — here, a second reason to spawn beside §7's fan-out; a small-tier
  session skips it. The reader has the repo but none of the session. Its brief names the target,
  what it may read and the report format, never what the text is meant to say. It paraphrases
  what the text requires and assumes, then lists findings, each with an exact quote; a wrong
  paraphrase is a finding. It finds; the parent judges: match every quote (`DELEGATION.md` §4,
  research variant), fix or decline each finding with why, and end the commit body with
  `Zero-context read: <fixed> of <found> fixed`. The brief is in
  `docs/investigations/2026-11-04-zero-context-review.md`.

## Boundaries — ask before touching

- `core/AGENTS.md` — changes propagate to every repo. Discuss before editing.
- `scripts/check-doc-caps.sh` — gates commits everywhere. Changes need tests first.

## Deviations from the standard doc set

- **No `ARCHITECTURE.md`** — the layout section above is the whole architecture; a separate
  file would just restate it.
- **No `README.md` tutorial section** — the adoption steps are the tutorial.
