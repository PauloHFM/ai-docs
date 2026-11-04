# Does a zero-context read find real problems in this repo's docs?

**Status:** concluded 2026-11-04

## Question and scope

The owner chose option C of the EGM review (ADR-033): pilot EGM's "Goldfish" read, a fresh
subagent with none of the authoring session reviewing written text. Before relying on it: on this
repo's docs, does it find problems that are real, with quotes that hold? Two reads: one on
committed text, one on text written minutes before. Left out: EGM's
five-stage pipeline, peer-tier readers, tools other than Claude Code.

## Inputs

- Repo: branch `docs/zero-context-review` at `64f9fcd`, plus the uncommitted first draft of
  ADR-033's change (pinned below, as the reader saw it).
- Readers: Claude Code `Agent` tool, `general-purpose` type, model Sonnet (one tier below the
  Opus parent, `AGENTS.md` §7). Each loads `AGENTS.md` and `AGENTS.local.md`; neither sees the session.
- Method source: `google/elephant-goldfish-model` at `0dfb5bf` (read 2026-11-04),
  `agents/comprehension.md` (paraphrase first; "A wrong paraphrase is a finding.").

## Method

1. One brief, below; only `TARGET` differs. It names no intent.
2. G1, committed text: `core/AGENTS.md` 181-193 (§7, last changed 2026-10-24) and
   `docs/DESIGN.md` 136-161 (ADR-007, last changed 2026-08-16).
3. G2, new text: `docs/DESIGN.md` 844-873 (ADR-033), `AGENTS.local.md` 67-72,
   `core/DELEGATION.md` 97-101, all first drafts.
4. Both run in parallel. Every quote is checked with `grep -F` against the file it names.
5. The parent judges each G2 finding as fixed or declined. G1 findings are recorded, not fixed:
   `core/AGENTS.md` is a boundary and ADR-007 is append-only.

The brief, the one the `AGENTS.local.md` convention points to:

```text
You are reviewing written documentation in the repository at <repo path>. You have no other
context about it, and that is the point: you are a reader who just joined.

TARGET   <file lines a-b>; <file lines c-d>.
YOU MAY  read any file inside the repository that the target points to. Do not use the web.
         Do not edit, create or delete files. Do not run git or any command that writes.

1. PARAPHRASE FIRST. In your own words, under two headings, for each target:
   **What this requires** — 2-5 sentences.
   **What it assumes already exists** — 2-5 sentences: the files, tools, rules or roles it
   takes for granted, as the text describes them.
   If you cannot paraphrase a part, that part is a Blocker.
2. FINDINGS. Then one line per finding, in exactly this form:
   F|<Blocker|Major|Nit>|<file:line>|"<exact quote, copied character for character, at most
   120 chars>"|<what a new reader would get wrong or cannot tell, and why>
   Flag a term only if it is specific to this project and is defined neither in the target nor
   in a file it points to. Do not flag general engineering terms. Do not suggest style
   rewrites: report only where meaning is missing, ambiguous, or contradicted by another file.
   For a contradiction, give one F line per side, each with its own exact quote.
3. End with one line: FILES READ: <comma-separated paths>.
No preamble, no closing summary.
```

## Results

| Reader | Target | Findings (Blocker / Major / Nit) | Quotes exact | Subagent tokens | Time |
|---|---|---|---|---|---|
| G1 | §7, ADR-007 | 20 (0 / 10 / 10) | 20 of 20 | 100,409 | 4 min 6 s |
| G2 | first draft of ADR-033's change | 24 (1 / 9 / 14) | 24 of 24 | 85,569 | 3 min 43 s |

Both paraphrases matched the intent; neither was a finding.

**G2, new text: 22 of 24 fixed, 2 in part.** By kind:

- A link to a file not yet written: the brief, in this file (the Blocker). Fixed by this file.
- Clashes with other files: "briefed with file paths only" against §7's "Brief it fully"; a
  reader that judges the text against `DELEGATION.md` §6, "Never delegate … Judgement about
  whether the work is *right*"; a second reason to spawn, stated only in the ADR's Status. Fixed:
  the brief names target, permissions and format; "It finds; the parent judges"; the exception
  is now in the convention.
- Missing thresholds and homes: "a few real commits", where the verdicts go, "before the human
  sees it", "off-brief", "clean". Fixed: five reads and two fixes, a tally line in the commit
  body, "before proposing a commit (§5)", "one missing the list above", "a pass or zero findings".
- Loose citations: ADR-000 credited with `AGENTS.md` §3's wording; a `MEMORY.md` entry stretched
  to cover pointers; EGM and "Goldfish" never expanded; options naming things defined only in
  `FUTURE.md`; "three ideas" where four were parked. Fixed in place.
- Declined in part: "`core/DELEGATION.md:106-108` also adds text beyond the `not run`
  sentence" is wrong, since the diff adds one sentence and the rest is rewrapped (the reader sees
  the tree, not the diff). "Whole-file-revert does not say what is reverted" is about existing
  text, and its example already says "against the old code".

**G1, existing text: 2 findings worth a decision.** Both checked against the files:

- §7 gives three answers to when to spawn: "Spawn one only for genuine fan-out"
  (`core/AGENTS.md:183`), the mechanical-fix bullet (`:191`), and `DELEGATION.md:12`'s
  "tedious and certain; size is not the criterion".
- §7's subagent "runs the tests" (`:192`); `DELEGATION.md:53` says "Run ONLY these — never the
  full suite".

The other 18 are wording in ADR-007 ("either alternative" with three listed, a skill wrapper
that is not among the options, a "three-line pointer" that is now 13 lines) and words used in two
senses ("escalation", "gate").

## Counterexamples and rejected explanations

- *Committed text would come back clean.* It did not: G1's two findings are real, and both are
  in the committed text.
- *A fresh reader mostly flags missing context it could have looked up.* The brief let it read
  whatever the target points to, and it did (nine files each). Most findings were clashes
  between files, not missing definitions.
- One G2 claim was wrong because the reader gets the tree, not the diff. Naming the changed
  lines would fix that without leaking intent; not tried.

## What this does not establish

- Two reads, one model, one parent: no rate, and no comparison with a peer-tier reader or with the
  author re-reading their own text.
- That the fixed text reads better to a human; only that the reader's objections were answered.
  The fixed text was not re-read.
- Cost in dollars: 186k subagent tokens for both reads, not priced here.

## Conclusion

Yes. Both reads found real problems, in committed text as well as new text, and all 44 quotes
were exact. Where each part went: the pilot is ADR-033 and the convention in
`AGENTS.local.md`; G2's fixes are in the same commit; G1's two findings are in `TODO.md`, since
they change `core/AGENTS.md`. Nothing for `MEMORY.md` or `CONCEPTS.md`.

## Reproduce

Spawn a reader with the brief above (Claude Code: `Agent`, `general-purpose`, a lower model), then
check its quotes. `quotes.txt` holds one `file|exact quote` line per finding:

```sh
while IFS='|' read -r f q; do grep -qF -- "$q" "$f" || echo "NO MATCH $f: $q"; done < quotes.txt
```

G1's targets are unchanged at `64f9fcd`. G2's target was the first draft:

```markdown
- **Zero-context read before the human sees it (pilot, ADR-033).** A change to `core/` or a new
  ADR first goes to a fresh subagent one tier down, briefed with file paths only, never the
  intent. It paraphrases what the text requires and what it assumes exists, then lists findings,
  each with an exact quote. A wrong paraphrase is a finding. The parent checks every quote,
  decides, and reports each finding as fixed or declined, with why. The brief:
  `docs/investigations/2026-11-04-zero-context-review.md`.
```

```markdown
A paraphrased error is a failed delegation — re-request the real output. No report at all — a
timeout, an empty or off-brief reply — means the agent did not run: re-request once, then report
it `not run`, never as clean. For a from-scratch test file, also ask for a whole-file-revert
result ("13 of 101 pass against the old code"): one number proving the suite is not vacuous.
```

```markdown
## ADR-033 — A zero-context read of `core/` changes and new ADRs, piloted here

- **Date:** 2026-11-04
- **Status:** Accepted (pilot, this repo only: a second reason to spawn beside `AGENTS.md` §7's
  "genuine fan-out")
- **Context:** Google's Elephant-Goldfish Model (`REFERENCES.md`) has subagents with none of the
  authoring session review a written design: "a review in the same context is not a Goldfish
  review". ADR-000 says context nobody else can open does not exist, but nothing tests it: whoever
  checks a rule holds the session that wrote it. §7 counts a fresh agent's missing context as a
  cost; for a review it is the instrument. EGM also counts a reviewer that returned nothing as
  `not run`; `DELEGATION.md` had no rule for an empty reply.
- **Options considered:**
  1. **References only.** pro: no risk / con: a pointer is not a trigger (`MEMORY.md`, 2026-09-12).
  2. **Vendor the `not run` line and a caveat test in `AGENTS.md` §6.** pro: small / con: §6
     already says to cut hedging, and EGM's main idea stays unused.
  3. **The `not run` line, a zero-context read piloted in `AGENTS.local.md`, three ideas parked in
     `FUTURE.md`.** pro: tries the main idea where it is cheap to undo; `core/AGENTS.md` unchanged /
     con: one subagent per `core/` change or ADR.
- **Decision:** Option 3. `DELEGATION.md` v6 gains one sentence in §4; `AGENTS.local.md` gains the
  convention; the caveat test is parked in `FUTURE.md`.
- **Why:** Owner: "Lets do the recommended option C" (option 3 here). In plain words: the owner took
  the recommendation as given and added no reasoning of their own, so the why is the
  recommendation's: EGM cites usage, not measured outcomes, so the read earns a place in `core/`
  only by catching something here first. Trial: `docs/investigations/2026-11-04-zero-context-review.md`.
- **Consequences:** The reader is a Claude Code subagent with `AGENTS.md` and `AGENTS.local.md`
  loaded: no conversation, not no context. That is the test ADR-000 needs, since the repo is what
  every reader gets. It is one tier down (§7); whether a smaller reader misses what a peer would
  catch is untested. Not taken from EGM: one question per turn (§1 asks for three options at
  once), the five-stage pipeline, and lists of banned words (guidance that is not followed).
  Promote to `core/AGENTS.md` only after the read has changed a few real commits.
```
