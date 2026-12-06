<!-- ai-docs: v10 — vendored file, do not edit here. Bump on every change to this file. -->
# DELEGATION — briefing and verifying subagents

Companion to `AGENTS.md` §7. `AGENTS.md` §7 sets *what* to delegate (everything outside the
orchestrator's inline list); this file covers *how* to dispatch safely. No agent config file —
spawn general-purpose with an explicit lower model and the right brief below. Assume other work
is always in flight, because the parent's own edits count.

## 1. Two tracks

- **Read-only** (research, exploration, audits, reviews): small tier (mid for complex synthesis);
  use the 4-line read-only brief (§3); write only to `scratch/` if needed; return exact quotes
  and `file:line` (or saved-copy path per `OUTPUT`).
- **Edits & tests** (already-designed work, fixes, tests): mid tier (designed edits/tests) or
  small tier (mechanical fixes); use the full brief (§3). Prerequisites: no open design
  decisions, named files, a `VERIFY` command whose exit 0 defines done, outside `AGENTS.local.md`
  *Boundaries*. Do **not** delegate whole-tree editing sweeps or dependency chains; sequence docs
  last (or require *do not introspect in-flight modules, mark dependent claims UNVERIFIED*, and
  reconcile).

## 2. Decide before dispatching

- **Answer cross-file decisions upfront.** If well-done work could conflict with a choice elsewhere
  (e.g., three agents inventing `-1`, `None`, and narrowed `except`), state the choice in the brief.
- **Specify restriction shapes.** Agents default to denylists. Require "prefer an allowlist, fail
  closed; any proposed denylist must show the alias that defeats it."
- **Every file has one owner.** Map items → files; partition new files *by name* so workers don't
  collide on creation. `conftest`/shared fixtures get one owner (*plain fixtures only, nothing
  `autouse`*). Shared files (backlog, CHANGELOG, README, barrel `__init__.py`) belong to the
  parent — collect verdicts and apply once using something that reports **unmatched** keys.

## 3. The briefs

**Read-only brief:**
```text
GOAL     <one sentence>
TARGET   <exact paths, line ranges, URLs, or scope — do not roam outside TARGET>
OUTPUT   <exact format, e.g. file:line | summary, or Q|id|exact quote|where + saved copy path>
DO NOT   edit, create, or delete repo files (write only to scratch/ if needed) or run git writes.
```

**Full edit/batch brief:**
```text
GOAL       <one sentence>
CONTEXT    <repo path, language/tooling, plus framing line e.g. "library, not application">
FILES      <exact paths — only files you may touch. Do not "helpfully" fix neighbours.>
READ       <exact files/line ranges to inspect, if any — do not scan beyond READ + FILES>
CHANGE     <exact change. Number interacting items and state why order matters.>
VERIFY     <exact command(s). Run ONLY these — never full suite or repo-wide check: other work is in flight.>
ACCEPT     <that command exits 0>
CARVE-OUT  <helper> is called outside FILES. Do not rename, remove, or change its signature.
PROVE IT   Test the behaviour. Do not reason from the source.
MAY BE WRONG  <name where: "items 2 and 4 may already be fixed in X">. Verify first; report ALREADY DONE.
DO NOT     redesign, refactor beyond CHANGE, rename, add deps, touch outside FILES, run git, or
           edit TODO.md/MEMORY.md/CHANGELOG (parent updates centrally).
INSTEAD    To check pre-fix failure: `mkdir -p scratch`, `cp` pre-edit to `scratch/<id>.orig`, edit,
           `cp` edited to `.new`, restore `.orig` to test, then `cp` `.new` back. Never `git stash`/`checkout`/`restore`.
ON FAILURE Retry ONCE if the cause is obviously mechanical. Otherwise stop.
```

Scope `READ` / `TARGET` tightly so subagents load only what the task needs instead of wandering the
repo. **"Don't do X" without "do Y instead" resolves to X** — always name the permitted mechanism (e.g.,
`cp` instead of `git stash`). Name *where* a brief may be stale; prime prior conclusions only as
**hypotheses to test with an if-yes/if-no branch**, or workers agree instead of investigating.

## 4. What comes back

```text
- What changed, per item.
- FULL command output, verbatim (never summarised).
- PASS or FAIL.
- Per test: confirmed failing pre-fix? List any non-discriminating test and why kept.
- Anything found but NOT fixed, with file:line.
- Anything in this brief that was WRONG.
- Any doc/comment invalidated outside FILES.
```

- A paraphrased error is a failed delegation — re-request the real output.
- No report (timeout, empty, or off-brief reply) = `not run`: re-request once, then finish inline
  (§5) or report `not run`, never pass or zero findings.
- From-scratch test files must include a whole-file-revert result ("13 of 101 pass against old code").
- **Research verification:** match every `Q|id|exact quote|where` against the saved copy (`grep -F`
  or script) and re-read cited passages; a mismatch is a failed delegation. Note: subagents already
  load `AGENTS.md` and `AGENTS.local.md`, not this chat.

## 5. The loop, and the parent's job afterwards

1. Parent diagnoses/designs and writes the brief.
2. Subagent executes, runs `VERIFY`, returns raw output.
3. **PASS → re-verify; do not accept blindly.** Spot-check against files.
4. **FAIL** → diagnose from raw output, issue a corrected brief.
5. **After two failed round trips, finish inline.**
6. **Run the clean full suite on the quiet tree** and check seams between modified modules.

## 6. Never delegate

- Anything in `AGENTS.md` §1 requiring stop-and-ask.
- Any git write (`AGENTS.md` §5). Absolute, at every tier.
- Judgement about whether the work is *right* — only whether `VERIFY` passed.
