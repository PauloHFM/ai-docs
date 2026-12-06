# ai-docs

Single source of truth for how AI collaborates across repos. Context lives **visibly in each
repo** — never in `.claude/` or other tool-specific folders — so any human or model sees the same
picture.

## What's here

Top directories name *install behavior*, not topic:

```
core/       VENDORED — copied byte-identical into every repo, refreshed on sync, never edited downstream:
  AGENTS.md         universal rules
  DELEGATION.md     how to brief and verify delegated subagents
  SESSION-END.md    wrap-up pass: what the session learned, and which doc gets it
templates/  SEEDED — copied once if absent, then owned by the repo:
  AGENTS.local.md   repo-specific stack, commands, quirks
  README.md  ARCHITECTURE.md  DESIGN.md  MEMORY.md  TODO.md  FUTURE.md  REFERENCES.md
  JOURNEYS.md  CONCEPTS.md  INVESTIGATION.md   OPT-IN, not seeded (copy by hand: ADR-014/021/022)
  pointer.md        stub a tool path may hold instead of context
  examples/         filled-in Python reference versions
scripts/    check-doc-caps.sh, check-freshness.sh, check-links.sh, check-commit-msg.sh,
            check-private-names.sh, check-tool-paths.sh (vendored gates);
            check-stamps.sh, sync-all.sh (this repo only)
tests/      one suite per script, plus test_install.sh and test_hygiene.sh
install.sh  adopt or re-sync a repo (--dry-run, --check)
docs/       THIS repo's own doc set (root AGENTS.md and docs/DELEGATION.md, SESSION-END.md symlink to core/)
```

## The split that makes this work

| File | Scope |
|---|---|
| `AGENTS.md` | Universal. Copied verbatim; **never hand-edited downstream.** |
| `AGENTS.local.md` | Per-repo. Owned by the project. **Wins on conflict.** |

Claude Code does not load `AGENTS.local.md` alone, so `AGENTS.md` imports it (`@AGENTS.local.md`,
ADR-028). Other tools follow "Read both".

## Requirements & Claude Code machine settings

Needs `git`, `bash`, and [`pre-commit`](https://pre-commit.com) (`brew install pre-commit`), which
installs `shellcheck`, `yamllint`, and `gitleaks` automatically (no Docker hooks).

Machine config (not repo files, ADR-015) lives in `~/.claude/settings.json`:
```json
{ "autoMemoryEnabled": false, "attribution": false }
```
- `autoMemoryEnabled: false` stops Claude writing to `~/.claude/projects/` instead of `docs/MEMORY.md` (default: on).
- `attribution: false` drops commit/PR trailers (pre-v2.1.281: `{"commit": "", "pr": "", "sessionUrl": false}`; `check-commit-msg.sh` enforces §5 regardless).

## Keeping your own names out of the repo (opt-in)

Keep repo/client/people names and machine facts in gitignored `docs/private/` (ADR-031):
`install.sh` adds `docs/private/` and `scratch/` to `.gitignore` automatically; copy `templates/private/*`
there, list names (including short forms) in `names.txt`, and `pre-commit install` enforces it on
staged files and commit messages locally.

## Adopting and syncing repos

```bash
/path/to/ai-docs/install.sh /path/to/repo              # install or re-sync
/path/to/ai-docs/install.sh /path/to/repo --dry-run    # preview first
/path/to/ai-docs/install.sh /path/to/repo --check      # exit 1 on drift (stale vs MODIFIED)
```

Fill in `AGENTS.local.md` (start with **Commands**; see `templates/examples/AGENTS.local.python.md`),
delete unused docs (record in *Deviations* — never leave placeholders), and run `pre-commit install`.
Adopting into a repo that already has docs or tool rules? Follow [docs/ADOPTION.md](docs/ADOPTION.md).
`install.sh` refreshes vendored files, seeds missing ones, leaves existing `README.md` alone, and
prints **Checks** advisories (git root, missing hooks, non-pointer tool paths, shadowing `CLAUDE.md`,
unignored `docs/private/` or `scratch/`, stale `all 7`, or per-repo Claude auto-memory files) without editing them.

**Updating universal rules:** edit `core/` and bump line 1's stamp (`scripts/check-stamps.sh`
enforces it), then sync all adopted repos listed in gitignored `docs/private/repos.txt`
(`templates/private/repos.example.txt`):

```bash
./scripts/sync-all.sh --check   # check all repos for stale or MODIFIED drift
./scripts/sync-all.sh           # refresh vendored files across all listed repos
```

## The rules

[core/AGENTS.md](core/AGENTS.md) is the single statement of the universal rules (never duplicated here).
