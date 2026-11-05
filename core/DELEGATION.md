<!-- ai-docs: v7 — vendored file, do not edit here. Bump on every change to this file. -->
# DELEGATION — running work on cheaper models

Companion to `AGENTS.md` §7. The parent orchestrates and does all the thinking; cheaper
subagents do typing they cannot get wrong. No agent config file — spawn a general-purpose
subagent with an explicit lower model and the brief below. It reads the same for one subagent
or eight — assume other work is always in flight, because the parent's own edits count. The
prompt, not the model, decides whether you get verified work or confident nonsense.

## 1. The gate

Delegate work that is **tedious and certain**; size is not the criterion. Clearest wins:
independent defects in disjoint files, backlog audits, bounded analysis run in the background.

- [ ] Already diagnosed — no open design decisions.
- [ ] Named files; no new dependencies, no public-contract change.
- [ ] Acceptance is a command that exits 0.
- [ ] Outside every *Boundaries* entry in `AGENTS.local.md`.

Do **not** delegate: whole-tree sweeps that edit (a read-only fan-out is fine, see §4);
anything needing a judgement you have not made yet; work with a dependency chain; docs for
code changing at the same time — sequence those last.

## 2. Decide before dispatching

**If the work were done well, could the result still conflict with a decision made elsewhere?**
If yes, that is a parent decision — answer it in the brief. Three agents once each invented a
different failure sentinel (`-1`, `None`, a narrowed `except`): each locally right, together
worse. Partitioning by file cannot protect a decision that does not live in a file.

**Specify the shape of a restriction.** Agents default to denylists because denylists are easy
to write passing tests for. Say "prefer an allowlist, fail closed; if you propose a denylist,
first show me the alias that defeats it."

**Every file has exactly one owner.** Map items → files and confirm each is assigned — an item
spanning four files with two assigned silently half-happens. Partition files that do not exist
yet *by name*, or two workers create the same directory. `conftest` and shared fixtures get one
owner, told *plain fixtures only, nothing `autouse`*. Anything several workers could reasonably
touch — backlog, CHANGELOG, README, barrel `__init__.py` — belongs to the parent: collect
verdicts, apply once, driven by something that reports **unmatched** keys, since a reworded
entry otherwise fails closed and looks exactly like success.

## 3. The brief

```text
GOAL       <one sentence>
CONTEXT    <repo path, language and tooling, plus one framing line — "this is a
           library, not an application". That prevents whole classes of wrong fix.>
FILES      <exact paths — the only files you may touch. Touch NOTHING else, and do
           not "helpfully" fix a neighbouring file.>
CHANGE     <precisely what to do. If two items interact, number them and say why the
           order matters — otherwise they get done top-to-bottom by convenience.>
VERIFY     <exact command(s). Run ONLY these — never the full suite or a repo-wide
           type check: other work is in flight and will look like your failure.>
ACCEPT     <that command exits 0>
CARVE-OUT  <helper> is called from files you do not own. Do not rename it, remove it,
           or change its signature. (Say this even for private-looking helpers with no
           local callers — those are exactly what gets deleted.)

PROVE IT   Test the behaviour. Do not reason from the source.
MAY BE WRONG  <name where: "items 2 and 4 may already be fixed in X">. Verify first
           and report ALREADY DONE rather than re-doing it.
DO NOT     redesign, refactor beyond the change, rename, add dependencies, touch any
           file outside FILES, or run any git command. Do not edit TODO.md, MEMORY.md
           or CHANGELOG — the parent updates those centrally from your report.
INSTEAD    To check a test fails pre-fix, `cp` your file to the scratchpad and `cp` it
           back. Never `git stash` / `checkout` / `restore` — there is uncommitted
           work in this tree that is not yours.
ON FAILURE Retry ONCE if the cause is obviously mechanical. Otherwise stop.
```

**"Don't do X" without "do Y instead" resolves to X.** When a brief forbids a category of
command *and* asks for something whose obvious implementation is in that category, name the
permitted mechanism — two agents reached for `git stash` in a shared tree for exactly this.

Naming *where* the brief may be stale beats a generic "this may be wrong": it turns a
judgement call into a lookup. Prime with a prior conclusion only as a **hypothesis to test,
with an if-yes/if-no branch** — otherwise you get agreement instead of investigation.

Docs written against code changing at the same time **will** be stale. Sequence docs last, or
require *do not document in-flight modules, do not import or introspect them, mark dependent
claims UNVERIFIED* — and budget a reconciliation pass.

## 4. What comes back

```text
- What changed, per item.
- The FULL command output, verbatim. Never summarised.
- PASS or FAIL.
- Per test: did you CONFIRM it fails pre-fix? List separately any test that does NOT
  discriminate old from new behaviour, and why you kept it.
- Anything you found but did NOT fix, with file:line.
- Anything in this brief that was WRONG.
- Any doc or comment your change invalidates in a file you do not own.
```

The last three catch the *parent's* mistakes and routinely yield as much as the per-item results.
A paraphrased error is a failed delegation — re-request the real output. No report at all (a
timeout, an empty reply, or one missing what the brief asked for) means the agent did not run:
re-request once, then finish it inline (§5) or tell the human it is `not run`, never a pass or
zero findings. For a from-scratch test file, also ask for a whole-file-revert result ("13 of 101
pass against the old code"): one number proving the suite is not vacuous.

**Research, not edits.** For a read-only fan-out over sources or files, FILES becomes "write
only to this scratch directory", and the report is one line per claim — `Q|id|exact quote|where`
— plus the path of the saved copy each quote came from. The parent matches every quote against
that copy (`grep -F`, or a short script) and re-reads the ones it will cite; a quote that does
not match is a failed delegation. A Claude Code subagent already has `AGENTS.md` and
`AGENTS.local.md` loaded, and still cannot see this conversation.

## 5. The loop, and the parent's job afterwards

1. Parent diagnoses and writes the brief.
2. Subagent implements, runs `VERIFY`, returns raw output.
3. **PASS → re-verify; do not accept the report.** Spot-checks have caught "already fixed"
   items that were fixed for the wrong reason.
4. **FAIL** → diagnose from the raw output, issue a corrected brief.
5. **After two failed round trips, finish it inline.** Two failures mean the gate was wrong,
   not the worker.
6. **Nobody has run the full suite** — every worker verified only its own scope. Do one clean
   run on the quiet tree, and check the seams: a module that was changed and something else
   calls.

## 6. Never delegate

- Anything in `AGENTS.md` §1 that requires stopping to ask.
- Any git write (§5). Absolute, at every tier.
- Judgement about whether the work is *right* — only whether the command passed.
