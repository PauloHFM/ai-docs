# Adopting `ai-docs` in an Existing Repo

Fresh repos run `install.sh` and fill in `AGENTS.local.md`. Existing repos need a deliberate merge:
the install takes 30 seconds; consolidating scattered docs, prompts, and tool rules is the job.

## 4-Step Restructure Workflow

1. **Inventory and classify** every existing doc, prompt, and tool rule (`.cursor/`, `.claude/`,
   `.github/copilot-instructions.md`, long `README.md`, plan files) into five buckets:
   - **Routing & commands** → `AGENTS.local.md` (stack, exact test/lint commands, boundaries).
   - **Architecture & layout** → `docs/ARCHITECTURE.md` (modules, boundaries, data flow).
   - **Decisions & trade-offs** → `docs/DESIGN.md` (why things are built this way).
   - **Active vs parked work** → `docs/TODO.md` (committed now/next) and `docs/FUTURE.md` (ideas).
   - **Historical artifacts** → `docs/archive/` (**moved, never deleted** — a repo with no commits
     has no undo).

2. **Propose the migration map** (a `source → destination` table) and get human OK before moving
   or editing anything.

3. **Install and merge:**
   - Run `/path/to/ai-docs/install.sh /path/to/repo`.
   - Trim the existing `README.md` down to quickstart/usage (`≤200` lines), moving design rationale
     to `docs/DESIGN.md` and module structure to `docs/ARCHITECTURE.md`.
   - Split existing plan files into `docs/TODO.md` (committed outcomes) and `docs/FUTURE.md`
     (ideas/maybes).
   - Replace non-native tool files with [templates/pointer.md](../templates/pointer.md), or delete
     Copilot/Cursor files once their rules live in `AGENTS.md` / `AGENTS.local.md` (since both tools
     read `AGENTS.md` directly).
   - Resolve every warning under `Checks:` — especially any shadowing `CLAUDE.md` (replace with a
     one-line `@AGENTS.md` file) and missing `pre-commit` hooks — then run `pre-commit install` and
     `scripts/check-doc-caps.sh`.

4. **Walk Test (zero-context check):**
   Spawn a fresh lower-tier subagent at the repo root with zero conversation context and ask it to
   state the stack, exact build/test/lint commands, boundaries, and top `TODO.md` item purely from
   the repo docs. Fix anything it misreads or cannot find before declaring adoption done.

## Large or Multi-Module Repos

Keep `AGENTS.local.md` a thin root catalog (`≤150` lines). When `docs/ARCHITECTURE.md` nears its
300-line cap, split subsystem contracts into `docs/<topic>.md` (or per-subsystem `AGENTS.md` files
for tools that load directory-scoped instructions) and link them from `AGENTS.local.md`.

See [README.md](../README.md) for install flags and [core/AGENTS.md](../core/AGENTS.md) for the
universal rules.
