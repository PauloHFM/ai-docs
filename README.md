# ai-docs

The single source of truth for how AI collaborates across all of my repos.

Everything lives **visibly in each repo** — never in `.claude/` or another tool-specific
folder. Any human and any model sees the same context.

## What's here

The two top directories name *install behavior*, not topic — that is the whole layout:

```
core/       VENDORED — copied byte-identical into every repo, refreshed on every sync,
            never hand-edited downstream. Only three files qualify:
  AGENTS.md         the universal rules
  DELEGATION.md     how to brief and verify delegated subagents
  SESSION-END.md    the wrap-up pass: what the session learned, and which doc gets it
templates/  SEEDED — copied once if absent, then owned and edited by that repo
  AGENTS.local.md   repo-specific stack, commands, quirks
  README.md  ARCHITECTURE.md  DESIGN.md  MEMORY.md  TODO.md  FUTURE.md  REFERENCES.md
  JOURNEYS.md       PILOT, not seeded — user journeys; copy into docs/ by hand (ADR-014)
  CONCEPTS.md       OPT-IN, not seeded — the project's vocabulary; copy by hand (ADR-021)
  INVESTIGATION.md  OPT-IN, not seeded — one dated, frozen file per question (ADR-022)
  pointer.md        the stub a tool-specific path may hold instead of context
  examples/         filled-in reference versions (Python)
scripts/    check-doc-caps.sh — vendored too; cap enforcement (pre-commit + CI)
            check-freshness.sh — vendored too; stale-doc & Proposed-ADR report
            check-links.sh — vendored too; relative Markdown link check (pre-commit + CI)
            check-commit-msg.sh — vendored too; the commit-msg hook for AGENTS.md §5 (ADR-026)
            check-private-names.sh — vendored too; keeps names listed in docs/private/names.txt
              out of commits (ADR-031)
            check-tool-paths.sh — vendored too; blocks tool-specific context commits (ADR-039)
            check-stamps.sh — this repo only; fails a vendored file that changed without a new stamp
tests/      one suite per script, plus test_install.sh and test_hygiene.sh
install.sh  one-command adoption; re-run it to sync, --check to see drift
docs/       THIS repo's own doc set — the instances, not the shippable copies
```

`DESIGN.md`, `MEMORY.md` and the rest aren't in `core/` because they'd be meaningless there:
you ship a *template* for a decision record, never your own ADRs. Only the files that go out
verbatim need a directory that says "do not edit here".

At the root, `AGENTS.md` → `core/AGENTS.md`, and
`docs/DELEGATION.md` and `docs/SESSION-END.md` → `../core/` are **symlinks**, not copies — it eats
its own standard, and a symlink is the only way its copy cannot drift from what it ships.
Consuming repos get real files.

## The split that makes this work

| | |
|---|---|
| `AGENTS.md` | Universal. Copied verbatim. **Never hand-edited in a project.** Updating it = updating it here and re-copying. |
| `AGENTS.local.md` | Per-repo. Owned by the project. **Wins on conflict.** |

Keeping the universal part byte-identical everywhere is what makes updates a file copy
instead of a merge.

Claude Code does not load `AGENTS.local.md` on its own, so `AGENTS.md` imports it
(`@AGENTS.local.md`, line 5; ADR-028). Tools that don't expand imports still follow "Read both".

## Requirements

`git`, `bash`, and [`pre-commit`](https://pre-commit.com) (`brew install pre-commit`).
Nothing else: pre-commit installs each hook's own toolchain, so shellcheck, yamllint and
gitleaks need no separate install. Hooks here avoid `language: docker_image` for that reason.

## Two settings that live on your machine (Claude Code)

Machine config, not repo files (ADR-015), so `install.sh` cannot set them. Merge into
`~/.claude/settings.json`:

```json
{ "autoMemoryEnabled": false, "attribution": false }
```

- `autoMemoryEnabled: false` stops Claude Code writing project notes under `~/.claude/projects/`,
  outside the repo, which `AGENTS.md` §3 forbids. The default is on.
- `attribution: false` removes the attribution lines from commits and PRs (v2.1.281+; older
  versions reject `false` and skip the whole file — use `{"commit": "", "pr": "", "sessionUrl": false}`).
  The commit-msg hook (ADR-026) is the check that does not depend on either.

## Keeping your own names out of the repo (opt-in)

A standard that is meant to be shown should not name your other repos, clients or machine. Decisions
and their reasoning stay committed as the worked example; the private detail goes in a gitignored
`docs/private/` (ADR-031). To use the pattern in a repo:

1. `install.sh` already adds `docs/private/` to `.gitignore` (and warns if it is ever unignored).
2. Copy `templates/private/*` into `docs/private/` and list your names in `names.txt`.
3. `pre-commit install` — the seeded config already runs `scripts/check-private-names.sh` on staged
   files and on the commit message. It passes whenever `names.txt` is absent.

The list lives only on your machine, so a fresh clone or CI cannot run the check, and `--no-verify`
skips it. List short forms as well as full names: the match is plain text.

## Adopting this in a repo

```bash
/path/to/ai-docs/install.sh /path/to/repo
/path/to/ai-docs/install.sh /path/to/repo --dry-run   # preview first
/path/to/ai-docs/install.sh /path/to/repo --check     # drift only, writes nothing
```

Then fill in `AGENTS.local.md` — the commands table first, it's what gets used every session.
`templates/examples/AGENTS.local.python.md` is a filled-in reference worth reading first.

The script never commits, and never overwrites a file you own: `AGENTS.md` and the hook
scripts are **vendored** (always refreshed), everything else is **seeded** (created only when
absent). One `pre-commit install` then sets up both the commit gates and the commit-message check.
An existing `README.md` is left alone and flagged for a manual merge.

It also ends with **Checks** — the cases where the install succeeds but the standard is not
actually in force, each found by a real adoption: no git repo (or a git root belonging to a
parent directory, so commits land elsewhere), an existing `.pre-commit-config.yaml` with no
caps hook, tool-specific context paths like `.github/copilot-instructions.md` that ADR-000
says may hold a pointer but never context, and a `CLAUDE.md` in or above the repo, which makes
Claude Code read it instead of `AGENTS.md` (ADR-024). Warnings only — it never edits them.

**Only create the files the repo will actually use.** All 8 is the default direction, not a
mandate; skipping one is fine if it's recorded under *Deviations* in `AGENTS.local.md`.
An empty placeholder is worse than a missing file — it teaches everyone to stop opening files.

## Updating the universal rules

1. Edit `core/AGENTS.md` here, and **bump the version stamp on line 1**. Every vendored file
   does this on every change; `scripts/check-stamps.sh` fails the commit if one forgets.
2. Re-run `install.sh` against each adopted repo — it refreshes the vendored files and
   leaves everything else untouched, so it is also the sync path.
3. Nothing is lost — `--check` proves it before you sync.

Check what version a repo is on, and whether anyone edited a file they shouldn't have:

```bash
./install.sh /path/to/repo --check    # exits 1 on drift, so CI can run it
```

It separates two cases that look identical in a diff: **stale** (behind the source version —
just sync) and **MODIFIED** (same version stamp, different bytes — someone hand-edited a
vendored file, and syncing would silently destroy their work). Read that one before syncing.

Step 2 is manual today. See [docs/FUTURE.md](docs/FUTURE.md).

## The rules

[core/AGENTS.md](core/AGENTS.md) — one screen, and the only statement of them. It is not
summarized here on purpose: a second copy is a second thing to keep true, and the one that
gets read is never the one that got updated.
