# ai-docs

Single source of truth for how AI collaborates across repos. Context lives **visibly in each
repo** — never hidden in `.claude/`, `.cursor/`, or tool-native memory — so any human or model
sees the same picture.

## What it gives you

- **Tool-agnostic context:** works across Claude Code, Codex, Cursor, Copilot, and Antigravity
  without vendor lock-in (`scripts/check-tool-paths.sh`).
- **Orchestrator-first delegation:** frontier models think and decide; cheaper subagents research,
  implement, and verify (`core/DELEGATION.md`).
- **Anti-bloat caps & zero-dependency gates:** POSIX/bash pre-commit and CI hooks enforce doc
  line/entry caps, relative links, freshness, Conventional Commits, and zero attribution.
- **Clean workspaces:** visible gitignored `scratch/` for temporary scripts/files and opt-in
  gitignored `docs/private/` for client/repo names.

**Non-goals:** not an agent framework, orchestration runtime, or MCP server — just plain Markdown,
git hooks, and a bash installer.

## Quickstart

```bash
git clone https://github.com/PauloHFM/ai-docs.git   # or fork and tailor core/AGENTS.md
./ai-docs/install.sh /path/to/your-repo --dry-run
./ai-docs/install.sh /path/to/your-repo
```

Fill in `AGENTS.local.md` (start with **Commands**; see `templates/examples/AGENTS.local.python.md`),
delete unused docs (record in *Deviations* — never leave placeholders), and run `pre-commit install`.
Adopting into a repo that already has docs or tool rules? Follow [docs/ADOPTION.md](docs/ADOPTION.md).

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
  private/          opt-in gitignored templates (names.example.txt, repos.example.txt)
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

Optional machine config (not repo files, ADR-015) lives in `~/.claude/settings.json`:
```json
{ "autoMemoryEnabled": false, "attribution": false }
```
- `autoMemoryEnabled: false` *(optional)* stops Claude writing to `~/.claude/projects/` globally;
  leave it on if you also work in non-`ai-docs` repos (`install.sh` Check 7 warns per-repo if
  auto-memory files appear).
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

## The rules & worked example

- [core/AGENTS.md](core/AGENTS.md) — single statement of the universal rules (never duplicated here).
- [docs/DESIGN.md](docs/DESIGN.md) — 43 ADRs recording how the standard evolved.
