# MEMORY

<!--
WRITTEN BY AI ONLY. Humans: if you have a lesson, tell the AI — don't hand-edit.
The full rules are here; AGENTS.md §4 only points to this header. In short:

TRIGGER — write only on SURPRISE. Something contradicted a reasonable assumption.
  "I learned how X works" is reading, not surprise. If a competent developer would
  have expected it, it is not a memory.

BEFORE APPENDING — find the overlapping entry. Update it, or delete it if now wrong.
  Deleting a wrong entry is required, not optional.

NEVER WRITE — anything grep can find; narrations of work done; branch-scoped facts.

POINTERS ARE NOT DUPLICATION — when the detail belongs in README.md or DESIGN.md, put
  it there AND leave one line here pointing to it. This file is read first.

FORMAT — one line, dated:
  - YYYY-MM-DD — <the gotcha>. Why it matters: <consequence if ignored>.

VERIFY BEFORE TRUSTING — an entry records what was true when it was written. If it names
  a file, flag or command, confirm that still exists before acting on it.

CAP — 240 chars PER ENTRY. No cap on the file.
LIFECYCLE — entries older than 6 months, on sight: still true → re-date;
  stale → docs/archive/MEMORY.md; wrong → delete.
-->

- 2026-08-11 — Memory entries wrap, so cap checks must measure the logical entry, not the
  physical line. Why it matters: the first version passed a 322-char entry.
- 2026-08-11 — Root `AGENTS.md` here is a symlink into `core/`; other repos get copies.
  Why it matters: editing it edits the product, and repos see nothing until re-vendored.
- 2026-08-16 — Root `.yamllint` is a symlink into `templates/`, so editing the template also
  changes this repo's own gate. Why it matters: a template-only change can fail your commit.
  Layout: `AGENTS.local.md`.
- 2026-08-13 — `DELEGATION.md`'s clauses are traceable to a real multi-agent batch, not
  reasoned from first principles. Why it matters: they look like boilerplate and read as
  trimmable, but each one prevented a specific failure.
- 2026-09-12 — A rule in `AGENTS.md` §2's *guidance* list does not get followed; only gates
  and named triggers do. Why it matters: new behaviour needs a trigger, not a sentence. See
  ADR-011.
- 2026-10-24 — Claude Code reads `AGENTS.md` only if no `CLAUDE.md` or `CLAUDE.local.md` is in
  or above the working dir. Why it matters: one such file switches the standard off silently;
  `install.sh` now warns. ADR-024.
- 2026-10-24 — Git exports GIT_DIR and GIT_INDEX_FILE to hooks, so a suite that runs git in a
  fixture must unset them. Why it matters: one hook run flipped core.bare and emptied the real
  index; `tests/test_hygiene.sh` guards it.
- 2026-10-24 — Under pipefail, `printf … | grep -q` fails when grep exits before printf finishes
  (179 of 3000 runs under load). Why it matters: flaky suites and missed matches; use
  `grep -q … <<<"$x"`. Same guard.
- 2026-11-04 — pre-commit runs a hook with no `stages:` at every installed hook type, so installing
  commit-msg ran every gate twice per commit. Why it matters: configs need
  `default_stages: [pre-commit]`; `install.sh` check 2c warns.
- 2026-11-05 — A subagent spawned from a worktree session preloads the launch checkout's
  `AGENTS.md`, not the worktree's. Why it matters: reading a `core/AGENTS.md` change, it also sees
  the old rules.
- 2026-12-06 — `scripts/check-doc-caps.sh` scans `MEMORY.md` for lines starting with `- ` even
  inside HTML comments. Why it matters: template header rules using `- ` bullets fail fresh installs
  as undated entries.
- 2026-12-06 — Fixture tests running `git rev-parse` climb into the parent repo unless
  `GIT_CEILING_DIRECTORIES` is exported. Why it matters: outside-git test cases silently run in
  git mode without it.
- 2026-12-06 — Claude Code slugs replace both `/` and `_` with `-` in
  `~/.claude/projects/<slug>`. Why it matters: `install.sh` Check 7 only replaces `/`, missing
  underscore repo dirs.
