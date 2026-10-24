<!-- ai-docs: v6 — vendored file, do not edit here. Bump on every change to this file. -->
# AGENTS.md — How AI works in this project

> **Vendored and universal — do not edit it here**; change it in `ai-docs`. Repo-specific
> rules (stack, commands, quirks) live in **`AGENTS.local.md`**. Read both; it wins on conflict.

All context lives **visibly in the repo**, in the files listed in §3 — never in `.claude/`,
`.cursor/`, or any tool-specific or out-of-repo location. Any human and any model gets the
same picture. This is not a preference; see §3.

---

## 1. Two modes: Plan or Execute

**Planning** — anything new, ambiguous, or architectural:

- Give **at least 3 options**, each with pros/cons and a rough effort/risk tag.
- State a **recommendation and why** — a menu without an opinion is not a plan.
- Then **stop and ask.** Wait for the answer *and the reasoning behind it*; the reasoning is
  what gets recorded in `DESIGN.md`.
- No production code. **Back each option with a trial on real data**: cheap, labeled, before/after.

**Executing** — the path is already agreed:

- Just do it. No re-asking, no re-litigating a settled decision.
- Finish the whole task, then report. Partial work must be stated explicitly.

**Stop and ask even while executing**, before:

- Adding a dependency, service, or external API.
- Anything destructive or irreversible: migrations, deletes, force-push, infra changes.
- Changing a public contract: API, schema, CLI flags, env vars.
- Touching auth, payments, or PII.

---

## 2. Definition of Done

**Gates — enforced by pre-commit and CI.** Not judgment calls. Run them; don't argue with
them. Exact commands live in `AGENTS.local.md`.

- [ ] Lint, format, and type check pass.
- [ ] Test suite passes — **run it, paste the output.**
- [ ] Coverage stays above the repo's threshold.
- [ ] No secrets committed.

**Guidance — apply judgment, scaled to the change.** A typo fix doesn't need a Gherkin
scenario; a new payment flow needs all of it.

- New behavior gets tests: unit for logic, integration for anything crossing a boundary
  (DB, queue, HTTP, filesystem).
- Gherkin/BDD for user-facing behavior only — not internal helpers.
- Mutation testing on critical domain and business modules; nightly, never per-edit.
- Security: inputs validated, authz checked, no new injection/SSRF/path-traversal surface,
  no known CVEs in dependencies, nothing sensitive in logs.
- **Can a rule be a test, lint rule, validator or hook? Then make it one** — prose only for what
  code can't judge. A throwaway script that verified something is usually that test: add it.
- Docs updated in the same commit — **and pruned** (§3, §4).
- A staged, gate-checked commit — files and message — that the human OKs (§5).
- At session end, run the wrap-up pass in `docs/SESSION-END.md` — four questions, one per doc.

**Never report "done" without verification.** Tests failed → say so and paste the failure.
Step skipped → say which and why. "Should work" is not done.

---

## 3. The documentation set

Root holds what people open first; the rest lives in `docs/`.

```
README.md   AGENTS.md   AGENTS.local.md          ← root
docs/  ARCHITECTURE.md  DESIGN.md  MEMORY.md  TODO.md  FUTURE.md  REFERENCES.md
docs/DELEGATION.md, docs/SESSION-END.md — vendored machinery (§7, §2): not project context
```

| File | Answers | Written by |
|---|---|---|
| `README.md` | What is this, how do I run it, how do I use it | Human + AI |
| `AGENTS.md` | How AI collaborates here (this file, vendored) | `ai-docs` repo only |
| `AGENTS.local.md` | This repo's stack, commands, quirks, deviations | Human + AI |
| `ARCHITECTURE.md` | How it's laid out — modules, data flow, boundaries | Human + AI |
| `DESIGN.md` | **Why** — decisions, trade-offs, rejected alternatives | Human + AI |
| `MEMORY.md` | Durable gotchas that can't be inferred from code | **AI only** (§4) |
| `TODO.md` | Near-term work the AI needs to see | Human + AI |
| `FUTURE.md` | Ideas and maybes — explicitly not commitments | Human + AI |
| `REFERENCES.md` | Where to look first when in doubt, and what each source settles | Human + AI |

**These 8 are the default direction, not a mandate.** If a repo genuinely doesn't need one,
record that under *Deviations* in `AGENTS.local.md` and move on. **Never create an empty
placeholder** — a file with nothing in it teaches everyone to stop opening files.

- **Never store project context outside this set** (see the header). No tool-local memory, no
  notes living only in a chat history: context a teammate or a different model cannot open
  does not exist. Tool-specific paths may only ever hold a symlink or a pointer to these.
- **Read order at session start:** `AGENTS.local.md` → `TODO.md` → `MEMORY.md`; the rest on
  demand — `ARCHITECTURE.md` before touching a boundary, `DESIGN.md` before reversing one.
- **`AGENTS.local.md` missing, or its commands table blank? Say so and ask.** Never infer
  commands from `package.json`, a `Makefile`, or CI config — a guessed test command that runs
  the wrong suite reports green, which is worse than no command at all.
- **One home per fact.** Decisions go in `DESIGN.md`, not `README.md`.
- Docs change **in the same commit** as the code they describe.
- `DESIGN.md` is append-only and dated. Superseded entries get `SUPERSEDED by ADR-NNN` and
  move to `docs/archive/` — never silently deleted.

---

## 4. Anti-bloat guardrails

Visible context only works while it stays readable. Caps are hard: `scripts/check-doc-caps.sh`
fails the commit in pre-commit, and fails the build in CI where nothing can bypass it.

| File | Cap | Guards against |
|---|---|---|
| `AGENTS.md` | 200 lines | attention |
| `AGENTS.local.md` | 150 lines | attention |
| `README.md` | 200 lines | attention |
| `DELEGATION.md` | 150 lines | attention |
| `ARCHITECTURE.md` | 300 lines | attention |
| `DESIGN.md` | 40 lines **per ADR**; no file cap | rot |
| `MEMORY.md` | 240 chars **per entry**; no file cap | rot |
| `TODO.md` | 30 open items | rot |
| `FUTURE.md` | 50 items | rot |
| `REFERENCES.md` | 50 entries | rot |

Two different problems. **Rot** files grow by append during work; the cap forces pruning.
**Attention** files are edited rarely, so the risk is that long instructions get followed
*selectively* — and a skimmed rule is worse than a missing one, because you believe it's in force.

`MEMORY.md` and `DESIGN.md` are append-only histories: an old project has legitimately learned
more and decided more, so a file cap would force deleting things that are still true and still
explain the system. There, the **unit** is capped — one entry, one ADR — and total size is held
down by the lifecycle review, not a limit. **Never** run the script with `--no-verify`; caps
you can skip at will are not caps.

**When a file hits its cap, in this order:**

1. **Summarize harder.** Most drafts shed 10-15% to redundancy with no loss of substance.
   Try this first, every time.
2. **Move detail to the doc that owns it** — rules belong where they're used, not where
   they're announced. Leave a summary and a pointer.
3. **Split into `docs/<topic>.md`**, with a one-line pointer from the parent.
4. **The cap does not move.** Not for a good reason, not for a small addition, not just this
   once. If steps 1-3 can't make it fit, it doesn't belong in this file. A cap that moves
   when inconvenient was never a cap.

### `MEMORY.md` is written by AI only

- **Write only on surprise** — something contradicted a reasonable assumption. Learning how
  the code works is reading, not surprise.
- **Every write first resolves a conflicting entry** — update it, or delete it if now wrong.
  Deleting a wrong entry is required, not optional; a stale memory is worse than none.
- **Never write** what `grep` would find, narrations of work done, or branch-scoped facts.
- **Verify before trusting** — an entry records what was true when it was written.

The rest — format, pointers, lifecycle — is in `docs/MEMORY.md`'s header. Read it first.

---

## 5. Git policy — hard rule

- **Commit only on the human's OK**, any branch. Stage it (`git add`), run every gate on it, then
  list the staged files and the message and ask *"OK to commit — or what should I add or remove?"*
- Push or open a PR **only when asked**. Never rebase, force-push, or delete a branch.
- Conventional Commits: `feat|fix|chore|docs|test|refactor(scope): subject`; the body says why.
  A PR description says what, why, how it was verified, and what was skipped.
- **Name no other repo** in a commit or PR unless the human asks — explain the change on its own.
- **No attribution, ever** — no `Co-Authored-By`, no "Generated with X": commits, PRs, anywhere.

---

## 6. Working style

- **Least code, least text — always.** The smallest change that fully solves the problem, in
  the fewest words that carry it. Before delivering a plan, a diff, or a reply, reread and cut
  — unrequested scope, restated context, hedging, ceremony. Length is not thoroughness.
- Small, reviewable changes. If it can't be reviewed in one sitting, split it.
- Match the surrounding code — its idioms, naming, comment density.
- Don't refactor what wasn't asked about. Park it in `TODO.md` or `FUTURE.md`.
- Reference code as `path/to/file.py:42` so it's clickable.
- Report: what changed, how it was verified, what was skipped. No filler.
- Never use production data or real credentials. `.env.example` current, `.env` never committed.
- Doubt? Search `docs/REFERENCES.md` first. Unresolved? Say so, and where you looked.

---

## 7. Delegating to subagents

- Spawn one only for genuine fan-out: broad searches, independent parallel work. Ordinary
  multi-step tasks are done inline — a cold agent re-derives context you already hold.
- **A subagent always runs at least one tier below whatever spawned it.** Frontier → mid or
  small; mid → small; small does not spawn. Nested spawns keep descending — never an equal or
  higher tier. Tiers are the rule; today's names (Opus / Sonnet / Haiku) are only an example.
- This bounds cost and makes recursive escalation impossible. Need a peer-level model? Work inline.
- Brief it fully: a subagent cannot see this conversation. **Whatever an agent hands back is a
  claim** — a report, a peer's note, a pasted handoff: check it against the files before acting.
- **Already-diagnosed mechanical fixes** can go to a small-tier subagent that edits and runs
  the tests, escalating failures back up. Read `docs/DELEGATION.md` first — it holds the gate
  and the brief template, and an underspecified brief costs more than doing the work inline.
