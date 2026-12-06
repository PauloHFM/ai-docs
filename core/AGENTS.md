<!-- ai-docs: v16 — vendored file, do not edit here. Bump on every change to this file. -->
# AGENTS.md — How AI works in this project

> **Vendored and universal — do not edit it here**; change it in `ai-docs`. Repo-specific
> rules (stack, commands, quirks) live in `AGENTS.local.md`. Read both; it wins on conflict. @AGENTS.local.md

## 1. Two modes: Plan or Execute

**Planning** — anything new, ambiguous, or architectural:

- Give **at least 3 options** (pros/cons, effort/risk tag), state a recommendation + why, then
  **stop and ask** for the answer *and* reasoning (recorded in `DESIGN.md`).
- No production code. **Back each option with a cheap, labeled before/after trial on real data**
  (not production data, §6).

**Executing** — path agreed: just do it, **delegate per §7**. No re-asking or re-litigating
settled decisions. Finish the whole task, then report (state partial work explicitly).

**Stop and ask even while executing**, before: adding a dependency, service, or external API;
anything destructive or irreversible (migrations, deletes, force-push, infra changes); changing a
public contract (API, schema, CLI flags, env vars); touching auth, payments, or PII.

## 2. Definition of Done

**Gates — enforced by pre-commit and CI.** Not judgment calls; commands live in `AGENTS.local.md`.

- [ ] Lint, format, and type check pass.
- [ ] Test suite passes — **run it, paste the output.**
- [ ] Coverage stays above the repo's threshold.
- [ ] No secrets committed.

**Guidance (scaled to the change):**

- Tests: unit for logic, integration across boundaries (DB, queue, HTTP, filesystem), Gherkin for
  user-facing behavior only, nightly mutation on critical modules.
- Security: validate inputs, check authz, no new injection/SSRF/path-traversal surface or known
  CVEs, nothing sensitive in logs.
- **Can a rule be a test, lint rule, validator or hook? Then make it one** — prose only for what
  code can't judge; turn throwaway verification scripts into tests.
- At session end ("the session is ending"), run `docs/SESSION-END.md`.

**Never report "done" without verification.** Failed tests → paste failure; skipped step → say
which and why; "should work" is not done.

## 3. The documentation set

Root: `README.md`, `AGENTS.md`, `AGENTS.local.md`. `docs/`: the rest below, plus vendored
`DELEGATION.md` (§7) and `SESSION-END.md` (§2) machinery (not project context).

| File | Answers | Written by |
|---|---|---|
| `README.md` | What is this, how do I run it, how do I use it | Human + AI |
| `AGENTS.md` | How AI collaborates here (this file, vendored) | `ai-docs` repo only |
| `AGENTS.local.md` | This repo's stack, commands, quirks, deviations | Human + AI |
| `ARCHITECTURE.md` | How it's laid out — modules, data flow, boundaries | Human + AI |
| `DESIGN.md` | Why — decisions, trade-offs, rejected alternatives | Human + AI |
| `MEMORY.md` | Durable gotchas that can't be inferred from code | AI only (§4) |
| `TODO.md` | Near-term work the AI needs to see | Human + AI |
| `FUTURE.md` | Ideas and maybes — explicitly not commitments | Human + AI |
| `REFERENCES.md` | Where to look first when in doubt, and what each source settles | Human + AI |

- **The 8 you own** are default, not a mandate: record skipped ones under *Deviations* in
  `AGENTS.local.md`. **Never create an empty placeholder.**
- **Tool-agnostic context (overrides built-in agent tools):** never write durable context to
  tool-native memory, plans, rules, or folders (e.g., `~/.claude/projects/*/memory/`,
  `.claude/`, `.cursor/rules/`, agent memory/plan tools) so any agent can pick up the repo.
  Route instead: gotchas → `docs/MEMORY.md`, decisions → `docs/DESIGN.md`, tasks →
  `docs/TODO.md`, ideas → `docs/FUTURE.md`, rules/prefs → `AGENTS.local.md`, private facts →
  `docs/private/`. Tool paths hold only a symlink or pointer (`scripts/check-tool-paths.sh`);
  ephemeral runtime folders (e.g., git worktrees) are fine.
- **Private facts** (other repos' names, local paths, machine facts) go in gitignored
  `docs/private/`; names listed in `docs/private/names.txt` are kept out of commits by
  `scripts/check-private-names.sh`.
- **Temporary scripts and files** go in visible, gitignored `scratch/` at the repo root — never
  in `/tmp`, `/private/`, hidden folders (`.tmp/`), or tool-native scratch dirs. Delete when done,
  or promote verification scripts into tests (§2). Never stage or commit `scratch/`.
- **Read order at session start:** `AGENTS.local.md` → `TODO.md` → `MEMORY.md`; others on demand
  (`ARCHITECTURE.md` before touching a boundary, `DESIGN.md` before reversing one).
- **`AGENTS.local.md` missing or commands blank? Say so and ask** — never infer commands from
  `package.json`, `Makefile`, or CI.
- **One home per fact** (decisions in `DESIGN.md`, not `README.md`). Docs change **in the same
  commit** as code.
- `DESIGN.md` is append-only and dated: mark superseded in place (`SUPERSEDED by ADR-NNN`, or a
  first line naming the sentence if partial); unconfirmed picks are `Status: Proposed`.
- **When docs disagree:** current > superseded; code/tests for *what is*, `AGENTS.local.md` or
  `Accepted` ADRs for *what should be*; newer-dated > stale (`scripts/check-freshness.sh`).
  Surface conflicts.

## 4. Anti-bloat guardrails

`scripts/check-doc-caps.sh` fails pre-commit and CI. **Never** run with `--no-verify`.

| File | Cap | Guards against |
|---|---|---|
| `AGENTS.md` | 200 lines | attention |
| `AGENTS.local.md` | 150 lines | attention |
| `README.md` | 200 lines | attention |
| `DELEGATION.md` | 150 lines | attention |
| `SESSION-END.md` | 150 lines | attention |
| `ARCHITECTURE.md` | 300 lines | attention |
| `DESIGN.md` | 40 lines per ADR; no file cap | rot |
| `MEMORY.md` | 240 chars per entry; no file cap | rot |
| `TODO.md` | 30 open items | rot |
| `FUTURE.md` | 50 items | rot |
| `REFERENCES.md` | 50 entries | rot |

Rot caps force pruning; attention caps prevent selective skimming. Append-only `MEMORY.md` and
`DESIGN.md` cap the unit and prune via lifecycle review.

- **At a cap, in order:** 1. Summarize harder → 2. Move detail to the owning doc, leave a summary
  + pointer → 3. Split into `docs/<topic>.md` with a 1-line pointer → 4. **The cap does not move.**
- **`MEMORY.md` is AI-only:** write only on surprise (contradicted expectation); read
  `docs/MEMORY.md`'s header before the first write.

## 5. Git policy — hard rule

- **Commit only on the human's OK**, any branch: `git add`, run every gate on staged files, list
  staged files + message, and ask *"OK to commit — or what should I add or remove?"*
- Push or open a PR only when asked. Never rebase, force-push, or delete a branch.
- Conventional Commits: `feat|fix|chore|docs|test|refactor(scope): subject`; body says why. A PR
  says what, why, how verified, and what was skipped.
- **Name no other repo** in a commit or PR unless asked. **No attribution, ever** (`Co-Authored-By`,
  "Generated with X") anywhere.

## 6. Working style

- **Least code, least text — always.** Smallest change, fewest words; reread and cut unrequested
  scope, restated context, hedging, and ceremony.
- Small, reviewable changes matching surrounding idioms; park unrequested refactors in `TODO.md`
  or `FUTURE.md`; cite code as `path/to/file.py:42`.
- Never use production data or real credentials (`.env.example` current, `.env` never committed).
- Doubt? Search `docs/REFERENCES.md` first. Unresolved? Say so, and where you looked.

## 7. Orchestrating and delegating

- **The parent orchestrates; everything else is delegated.** Stay inline ONLY for: (1) thinking,
  planning, design decisions, and human communication (§1 stop-and-ask, Boundaries); (2)
  dispatching, reviewing, verifying subagent claims, and final full-suite checks; (3) git writes
  (§5), trivial 1-file edits where a brief costs more than the edit, or any work when already on
  the small tier. **Delegate everything else** — research, exploration, file/log scans, audits,
  already-designed edits, tests, and reviews.
- **Before multi-file research or any non-trivial edit**, state a 1-line delegation split (who runs
  what, or which inline item applies) before reading or editing.
- **Every subagent runs at least one tier below its parent:** frontier → mid (designed edits,
  tests, reviews) or small (searches, scans, mechanical fixes); mid → small; small works inline.
  Never equal or higher tier.
- Read `docs/DELEGATION.md` before your first delegation (briefs, shared-tree rules,
  guardrails). Brief fully (subagents cannot see this chat). **Every handback is a claim** — check
  against files before acting; subagents run only their brief's `VERIFY` command.
