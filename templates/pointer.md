<!--
Copy this into any tool-specific context path a tool insists on reading:
  .cursorrules   .aider.conf.md   .windsurfrules

Cursor and Copilot read AGENTS.md themselves (a plain .md in .cursor/rules is ignored by Cursor):
move their context into the doc set and delete the file; no pointer is needed.

A tool-specific path may hold a POINTER or a symlink — never context (AGENTS.md §3).
If the file already has real content, move it into the doc set first and keep the
original in docs/archive/ rather than deleting it. Then replace it with this.

Adjust the relative paths: `../` from .github/, nothing from the repo root.
-->

# AI instructions

Read [`AGENTS.md`](AGENTS.md) and [`AGENTS.local.md`](AGENTS.local.md).

All context for this project lives in visible, committed files, so that any human and any
model reads the same thing. Tool-specific paths like this one hold a pointer, nothing more.

- How to work here: `AGENTS.md` (universal) + `AGENTS.local.md` (this repo, wins on conflict)
- Commands and repo-specific rules: `AGENTS.local.md`
- Layout: `docs/ARCHITECTURE.md` · Why: `docs/DESIGN.md` · Gotchas: `docs/MEMORY.md`
- Committed work: `docs/TODO.md` · Ideas: `docs/FUTURE.md`
