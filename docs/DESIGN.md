# DESIGN — decision record for ai-docs

## ADR-000 — All AI context is visible, committed repo files

- **Date:** 2026-08-10
- **Status:** Accepted
- **Context:** Every AI tool ships its own hidden context store — `.claude/`, `.cursor/rules`,
  `.github/copilot-instructions.md`, plus per-tool memory outside the repo entirely. Adopting
  them fragments the project's knowledge by vendor and hides it from humans.
- **Options considered:**
  1. **Use each tool's native location** — pro: zero setup, tools find it automatically /
     con: context fragments per vendor, is invisible in review, and dies when you switch tools.
  2. **One visible doc set, tool files as pointers only** — pro: one source of truth, humans
     and every model read the same thing, survives tool changes / con: needs a symlink or
     pointer per tool.
  3. **Both, kept in sync** — pro: native ergonomics / con: two sources of truth is not a
     source of truth.
- **Decision:** Option 2. Tool-specific paths may only ever hold a symlink or a pointer.
- **Why:** Hidden context can't be reviewed in a PR, can't be read by a teammate, and can't be
  read by a different model. It also silently rots, because nobody opens it. Committed files
  get reviewed like code, which is the only durable forcing function.
- **Consequences:** `CLAUDE.md` is a symlink to `AGENTS.md`. Anything a tool wants to store
  privately must instead be written to the doc set. Stated in `AGENTS.md` header and §3.

## ADR-001 — Vendored `AGENTS.md` + per-repo `AGENTS.local.md`

- **Date:** 2026-08-10
- **Status:** Accepted
- **Context:** Every repo needs identical collaboration rules but different stacks, commands,
  and quirks. The universal half must be updatable across ~10+ repos without manual merging.
- **Options considered:**
  1. **Single `AGENTS.md` with a marked repo-specific section** — pro: one file to read /
     con: the sync step performs surgery on a file humans also edit, guaranteeing conflicts.
  2. **Vendored universal file + separate local file** — pro: sync is a dumb file copy, zero
     conflicts, trivial staleness check / con: two files, needs a pointer line.
  3. **Generate `AGENTS.md` from a YAML config** — pro: strongest consistency /
     con: a generator to maintain, and editing docs becomes editing YAML.
- **Decision:** Option 2.
- **Why:** File-copy sync is the only variant that survives 10+ repos without babysitting
  merges. The universal file being byte-identical everywhere is the property that makes this
  work, so it must never be hand-edited in a project.
- **Consequences:** `core/AGENTS.md` is read-only in consuming repos. Anything repo-specific
  has to have a home in `AGENTS.local.md`, which wins on conflict.

## ADR-002 — Doc size caps guard two different failure modes

- **Date:** 2026-08-10
- **Status:** Accepted
- **Context:** The caps were written as one uniform rule ("never raise"), but the files they
  cover fail in different ways, and the right response at the limit differs.
- **Decision:** Two cap families, labeled in the `AGENTS.md` §4 table.
  - **Rot** (`MEMORY`, `TODO`, `FUTURE`) — grow by append during work; the cap is the only
    thing forcing pruning.
  - **Attention** (`AGENTS`, `AGENTS.local`, `ARCHITECTURE`) — edited rarely and deliberately,
    so rot isn't the risk; length is. Long instruction files get followed selectively.
- **Why:** A skimmed rule is worse than an absent one — you believe it's in force. That means
  an attention cap is a *compliance budget*, not a tidiness budget: raising it doesn't buy
  more obeyed rules, it buys more ignored ones.
- **Consequences:** Escalation ladder is now explicit — summarize → relocate → split → stop;
  the cap itself is never an option (see ADR-003). Rot files prune; attention files split.

## ADR-003 — `AGENTS.md` cap set to 200 lines, once, at authoring time

- **Date:** 2026-08-10
- **Status:** Accepted
- **Context:** The first draft of `core/AGENTS.md` landed at 156 lines against a 150 cap.
  Trimming to 150 cost only redundancy — no rule weakened — but left zero headroom, meaning
  the next genuine addition would arrive as pressure to raise the cap under bad conditions.
- **Options considered:**
  1. **Prune to ~130, keep 150** — pro: cap keeps full force / con: another pass over already
     tight content.
  2. **Raise to 200** — pro: real headroom now / con: risks setting the precedent that caps
     move when inconvenient.
  3. **Keep 150 and split `MEMORY.md` rules out** — pro: removes genuine duplication /
     con: core file only summarizes the memory contract.
- **Decision:** Raise to 200 **and** perform the split from option 3.
- **Why:** The raise is bounded by *when* it happened — during initial authoring, before the
  file was in use anywhere, with no pending edit to justify. That is the only moment a cap can
  move without eroding it. The split was worth doing regardless: the `MEMORY.md` rules were
  written twice, and the template header is the better home because it's what's open when
  someone is writing an entry.
- **Consequences:** ~50 lines of headroom instead of a file pinned at its limit. **This was the
  one and only cap change.** The door is now closed completely: §4 step 4 reads "the cap does
  not move — not for a good reason, not just this once." A conditional escape clause ("only
  while authoring") would have been argued into existence again later, since every edit feels
  like an exception at the time. If 200 is ever hit, the answer is split, permanently.

## ADR-004 — `MEMORY.md` caps the entry, not the file

- **Date:** 2026-08-10
- **Status:** Accepted (amends ADR-002)
- **Context:** `MEMORY.md` was capped at 100 lines / ~40 entries as a rot file. But a
  long-lived project has legitimately learned more than a young one — the cap would
  eventually force deleting things that are still true and still useful.
- **Decision:** No file cap. Each entry is capped at 240 characters. Total size is governed by
  the 6-month lifecycle review (re-date / archive / delete).
- **Why:** The failure mode being defended against is *low-value entries*, not *many entries*.
  A per-entry cap targets that directly: if a lesson can't fit on one line, it isn't a gotcha,
  it's a decision, and it belongs in `DESIGN.md`. A file cap punishes age instead of noise.
- **Consequences:** Growth is now bounded by pruning discipline rather than a hard number, so
  the lifecycle review carries more weight than before. If files bloat in practice, the answer
  is a *staleness report* in CI, not a reinstated cap.

## ADR-005 — `TODO.md` is AI-facing context, not a tracker mirror

- **Date:** 2026-08-10
- **Status:** Accepted
- **Context:** For repos using an issue tracker, `TODO.md` risked becoming a second source of
  truth for committed work — the duplication ADR-000 rejects. But an AI cannot read a tracker:
  no credentials, no network.
- **Decision:** The tracker stays the source of truth where one exists. `TODO.md` holds only
  what the AI needs in front of it, wired in deliberately by a human. It is never a mirror.
- **Why:** Different content means no drift. A human choosing what to surface is also a
  useful filter — it forces the work to be stated as a concrete outcome.
- **Consequences:** `TODO.md` completeness is the human's responsibility; an AI should not
  assume it reflects everything planned.

## ADR-006 — `MEMORY.md` is also an index; pointers are not duplication

- **Date:** 2026-08-10
- **Status:** Accepted (amends the "no restatements" rule)
- **Context:** Routing the borderline cases exposed a conflict. Environment traps belong in
  `README.md` and rejected approaches belong in `DESIGN.md` — but filing them *only* there
  means they're never seen mid-task, and get re-learned the expensive way. The original rule
  banned "restatements of `ARCHITECTURE.md` / `DESIGN.md`", which forbade the fix.
- **Decision:** Detail goes in the owning doc **and** a one-line pointer goes in `MEMORY.md`.
  The ban now covers copying the *explanation*, not naming the trap.
- **Why:** `MEMORY.md` is the file read first and read whole — it's cheap to scan, unlike a
  300-line `ARCHITECTURE.md`. That makes it the natural index. The line between index and
  duplication is workable: if an entry is fully understandable without opening the target,
  it's duplication; if it's a warning plus a pointer, it's an index.
- **Consequences:** Slight tension with "one home per fact" (§3), accepted deliberately — the
  *fact* still has one home; `MEMORY.md` holds a signpost. The per-entry cap (ADR-004) is what
  keeps signposts from growing into copies.

## ADR-007 — Tiered delegation with no agent config file

- **Date:** 2026-08-12
- **Status:** Accepted
- **Context:** Mechanical, already-diagnosed fixes are expensive on a frontier model. The
  wanted loop: a cheap model implements and runs tests, failures escalate back up for
  diagnosis, repeat. Claude Code discovers subagents only in `.claude/agents/`, which
  ADR-000 puts off-limits.
- **Options considered:**
  1. **Symlink `.claude/agents/x.md` → visible `agents/x.md`** — pro: named, autodiscovered /
     con: needs a dangling-link checker, breaks on Windows, one more file class to sync.
  2. **Committed `.claude/agents/implementer.md`** — pro: simplest named agent / con: needs
     ADR-000 amended to "knowledge, not configuration".
  3. **No agent file: spawn general-purpose with an explicit lower model, brief inline** —
     pro: zero tool-specific files, nothing to sync, portable / con: brief rebuilt from a
     template each time; no named agent in tooling.
  4. **CLI wrapper script** — rejected: more tool-coupled than either alternative.
- **Decision:** Option 3. Doctrine in vendored `core/DELEGATION.md`, three-line pointer in
  `AGENTS.md` §7, no `.claude/` footprint at all.
- **Why:** It buys the cost tiering without a new file class, a symlink, a checker, or an
  amendment to ADR-000. Promoting it to a named agent later is a ten-minute change, and by
  then the contract will have been tested by use.
- **Consequences:** No `/agents` entry; the parent fills a brief template per delegation. The
  gate — "tedious and certain", never "unclear and small" — carries the whole design; applied
  loosely, delegation costs more than it saves. A skill wrapper was rejected as a third
  mechanism duplicating the `AGENTS.md` pointer.

## ADR-008 — Agent-doc caps re-baselined to 150, once, as a set

- **Date:** 2026-08-13
- **Status:** Accepted (amends ADR-003)
- **Context:** `DELEGATION.md`'s cap of 100 was set when it was a 62-line single-agent sketch.
  Once it also had to cover concurrent batches — field-tested material, not speculation — the
  honest minimum was 118 lines. The alternatives were splitting a doc that reads better whole,
  or deleting the *why* behind each rule, which is what stops the rules being trimmed later.
- **Decision:** The agent-instruction family (`AGENTS.local.md`, `DELEGATION.md`) is capped at
  **150**. `AGENTS.md` stays at 200. `DELEGATION-BATCH.md` was deleted and merged back in.
- **Why:** These files are explanations *for* agents, and ~150 lines is still well short of the
  length at which instructions start being followed selectively — the risk the attention cap
  exists to prevent. The 100 was miscalibrated for the file's eventual scope, not violated.
- **Consequences:** This is the second cap change, and ADR-003 said the door was closed. It is
  reopened exactly once more, deliberately, by the owner, for a whole family at once rather
  than to land one edit — that distinction is the only thing separating a re-baseline from
  erosion. `AGENTS.md` at 199/200 is now the tightest file in the system, and the honest
  reading is that it is next: at 200 lines it is closer to the skimming threshold than
  anything else here. Prefer splitting §4 out over a third cap change.

## ADR-009 — §4 made room by deleting a duplicate, not by splitting

- **Date:** 2026-08-16
- **Status:** Accepted (closes the question ADR-008 left open)
- **Context:** `AGENTS.md` sat at 200/200 with four agreed rules still to add (read order,
  unfilled `AGENTS.local.md`, model-tier wording, `DELEGATION.md` placement). ADR-008
  predicted the answer would be splitting §4 into a new vendored `docs/CAPS.md`.
- **Options considered:**
  1. **Split §4 into `docs/CAPS.md`** — pro: what ADR-008 predicted, lots of room /
     con: a third vendored file to sync, and the cap table is most useful next to the rules
     it constrains.
  2. **Delete §4's duplicated `MEMORY.md` contract** — the format, pointer-vs-duplication and
     lifecycle rules were already written verbatim in `templates/MEMORY.md`'s header.
     pro: removes a real duplicate, no new file / con: only ~6 lines of headroom.
  3. **Raise the cap to 250** — rejected on sight; ADR-003 and ADR-008 are the whole argument.
- **Decision:** Option 2. §4 keeps the cap table, the rot/attention split and the ladder;
  the write-time `MEMORY.md` mechanics live only in the file's own header.
- **Why:** The ladder's own step 1 is "summarize harder" and step 2 is "move detail to the doc
  that owns it" — a duplicate is the cheapest possible instance of both, and skipping to
  step 3 would have created a new file class while leaving the duplicate in place. ADR-003
  had already established the principle: memory rules belong where entries get written.
- **Consequences:** No third vendored file. The file is back at exactly 200/200, so this bought
  the four rules and nothing more — the next addition still needs a real cut, tracked in
  `TODO.md`. `AGENTS.md` v1 → v3; adopted repos need a re-vendor.

## ADR-010 — No session log, no per-task action docs

- **Date:** 2026-08-22
- **Status:** Accepted
- **Context:** Two widely-shared write-ups on AI project docs were reviewed for ideas worth
  taking. Both converge on things this standard already does — entry file as an index,
  progressive disclosure, contract-first across repos, "if you skim it, the agent skims it".
  Two of their files have no equivalent here, and the question is whether that is a gap.
- **Options considered:**
  1. **Adopt `SESSIONS.md`** — a dated log of what happened, what you are waiting on, and
     facts you keep re-explaining. Its author would keep it over every other file.
     pro: answers "where did I leave off" directly / con: three-way overlap with what we
     have, and it is the one file that rots fastest because appending is always easier
     than pruning.
  2. **Adopt per-task action docs** (`create-component.md`, `create-modal.md`) — standard
     procedures for repetitive work. pro: real repetition deserves a recipe / con: a new
     file class outside the set, and §4 step 3 already permits `docs/<topic>.md` for exactly
     this, referenced from `AGENTS.local.md`.
  3. **Take neither; state why.** pro: the set stays at 7 / con: the rejection is invisible
     unless recorded, so it gets re-proposed every time someone reads a popular article.
- **Decision:** Option 3. No `SESSIONS.md`, no action-doc file class.
- **Why:** `SESSIONS.md` splits cleanly across three files we already have: *where I left off*
  is `TODO.md` **Now** (capped at 1-3 items), *what I am waiting on* is **Blocked**, and *facts
  I keep re-explaining* is precisely `MEMORY.md`. What is left over is a narrative of work
  done — which `MEMORY.md` explicitly bans and `git log` already keeps, better, without
  anyone maintaining it. Adopting it would mean four files where three carry the same load,
  and the fourth is append-only prose no cap can police.
- **Consequences:** `TODO.md` **Now** is load-bearing for session continuity — if it is stale,
  this decision is wrong and the gap is real. That is the thing to watch. Repeatable
  procedures get a `docs/<topic>.md`, never a new file class. Taken from the same reading:
  a non-goals line in the `README.md` template, which was a genuine gap.

## ADR-011 — `/end-session` runs a vendored checklist, not a hook

- **Date:** 2026-09-12
- **Status:** Accepted (amends ADR-010; supersedes nothing)
- **Context:** A full session ended with `DESIGN.md` and `MEMORY.md` untouched; the human had
  to say "the session is ending, fill these in" to get the pass to happen. The rule existed —
  `AGENTS.md` §2, *"anything worth a `MEMORY.md` entry?"* — and still did not fire, for three
  structural reasons: it sat last in a ten-item **guidance** list (not a gate), it asked a
  yes/no question whose cheapest honest answer is always *no*, and "task end" has no moment
  an AI can observe. ADR-010 predicted exactly this: it made `TODO.md` **Now** load-bearing
  for continuity and named a stale one as the signal that the decision was wrong.
- **Options considered:**
  1. **Vendored `core/SESSION-END.md` + a pointer command in `.claude/commands/`** — pro: the
     checklist is a visible committed file, the tool path holds only a pointer, so ADR-000
     needs no amendment / con: a third vendored file, which ADR-009 declined to create.
  2. **`scripts/end-session.sh`** — fail when code changed but the docs did not. pro: the
     only option that makes this a real **gate**, tool-agnostic, testable / con: can judge
     only that a file is untouched, never whether anything was worth writing; a noisy
     heuristic trains you to ignore it.
  3. **A `Stop` hook in `.claude/settings.json`** — pro: automatic, nothing to remember /
     con: *configuration* in a tool path, so it needs ADR-000 amended to "knowledge, not
     configuration" — the amendment ADR-007 deliberately dodged; Claude-Code-only; fires on
     every stop rather than every session, so it cries wolf.
  4. **Reword the §2 bullet only** — rejected on sight: that is the thing that just failed,
     and `AGENTS.md` is at 200/200 with no room to make it longer.
- **Decision:** Option 1, docs-only in scope — four questions, no gate-running, no commit
  message beyond what §5 already requires. Owner accepted the recommendation as argued.
- **Why:** The failure was a vague prompt with no trigger, and option 1 fixes both while
  staying inside ADR-000. Option 3 buys automation by making `.claude/` a legitimate home for
  behaviour, and once that hole exists it is hard to re-close. Option 2 is the right
  enforcement but the wrong thing to build first: a staleness heuristic needs a known-good
  manual pass to calibrate against. ADR-010 already named `docs/<topic>.md` as the home for a
  repeatable procedure, so this is the mechanism it prescribed, not a new file class.
- **Consequences:** Third vendored file; `AGENTS.md` v4 → v5 and adopted repos need a
  re-vendor. §2's bullet was **swapped, not added** — two lines out, two in — so the 200/200
  cap held and the rule now points at the doc that owns it (§4 ladder, step 2). Still
  human-triggered: forget to type it and nothing happens. That is the thing to watch, and
  option 2 is its answer once this pass has run enough times to calibrate one.

## ADR-012 — Drop the `CLAUDE.md` symlink; ban model attribution

- **Date:** 2026-09-25
- **Status:** Accepted (amends ADR-000's consequence that `CLAUDE.md` symlinks to `AGENTS.md`)
- **Context:** Owner: "`CLAUDE.md` is not needed anymore." Separately, tools append
  "Generated with X" / `Co-Authored-By: <model>` to commits and PRs by default.
- **Decision:** `install.sh` no longer creates `CLAUDE.md`, and this repo's root symlink is
  gone. An existing `CLAUDE.md` in a consuming repo is left alone — deleting it is the
  owner's call. §5 gains a hard rule: no model attribution in commits, PRs, or any message.
- **Why:** Owner decision; reasoning not recorded beyond "not needed". Attribution lines are
  tool advertising, not information the human asked to publish under their name.
- **Consequences:** `AGENTS.md` stays v5 (unreleased, bundled with ADR-011); adopted repos
  need a re-vendor. Room for the §5 rule came from folding two header lines and two §5
  bullets, so the 200-line cap held.

## ADR-013 — No `.claude/commands/`; no session-start script

- **Date:** 2026-10-03
- **Status:** Accepted (amends ADR-011: keeps option 1's checklist, drops its pointer command)
- **Context:** Owner: `.claude/commands/` "goes against the repo objectives". ADR-011 shipped a
  `/end-session` pointer there, making ai-docs itself seed a tool-specific path in every repo.
  Raised alongside: is a `SESSION-START` counterpart needed?
- **Decision:** Remove `.claude/commands/` here and from `install.sh`. The pass is triggered by
  the human saying the session is ending, as `SESSION-END.md` already allowed. No session-start
  script or doc.
- **Why:** A standard that bans hidden tool paths should not plant one, even a pointer.
  Session start needs no trigger: the tool loads `AGENTS.md` first, and §3's read order is the
  whole procedure. Session end has no observable moment, which is why it alone got a doc.
- **Consequences:** One fewer seeded file; tests assert nothing lands under `.claude/`. A
  repo's existing `.claude/commands/end-session.md` is left alone. `AGENTS.md`/`SESSION-END.md`
  stay v5 (still unreleased, bundled with ADR-011/012). Losing the slash command makes the pass
  easier to forget — ADR-011 option 2 remains the answer.

## ADR-014 — `JOURNEYS.md`: user journeys, piloted as an opt-in template

- **Date:** 2026-10-09
- **Status:** Accepted (pilot — promotion to the core set is a later decision)
- **Context:** Owner: no project survives without a statement of what it should achieve for
  the person using it. The set records what, how, why and next, but nothing a plan's options
  can be judged against from the user's side.
- **Options considered:**
  1. **First-class 8th doc** — row in §3, cap in §4 and the script, seeded, read trigger in
     §1. pro: universal, enforced / con: `AGENTS.md` is at 199/200 and this costs about three
     lines; touches both boundary files; the cap would be set with no real instance to measure.
  2. **Opt-in template, piloted in one repo** — `templates/JOURNEYS.md`, not seeded; the read
     trigger is one line in that repo's `AGENTS.local.md`. pro: no core change, already legal
     under §4 step 3, trigger sits in the file read first / con: nothing enforces it, and the
     set says 7 while an informal 8th exists.
  3. **A section in the `README.md` template** — pro: nothing to wire / con: README is not in
     the AI's read order, so no trigger (ADR-011's failure again), and it competes with the
     quickstart for 200 lines.
- **Decision:** Option 2. The doc holds **journeys, not features**: per person, where they
  arrive from, the path they take, what they should feel, when it is done, and what brings
  them back or makes them share it. Plus 3-5 experience principles as tie-breakers.
- **Why:** Owner wants to test it in a new repo before it becomes a rule everywhere. On
  content, owner: it must be user paths — a library's install and first real use; a game's ad,
  the emotions, the sharing with friends, the playable UI and why; a website's UX objectives —
  "almost what we would sell to people". The name is the AI's pick from that framing, not the
  owner's: a file called `PRODUCT` or `USE-CASES` invites the feature list this must not be.
- **Consequences:** No cap, deliberately — the first real instance sets it. Human-owned: an
  AI proposes a journey and waits, never invents one. The `README.md` template's doc table
  does not list it, so a repo that skips it gets no dead link; adopting repos add the row by
  hand. Promotion to option 1 needs the pilot's result and `AGENTS.md` headroom (`TODO.md`).

## ADR-015 — The AI commits; the human pushes and asks for PRs

> **Superseded in part by ADR-018:** the Decision's "The AI commits once the gates pass". The
> rest stands: push and PR on request only, and no attribution.

- **Date:** 2026-10-23
- **Status:** Accepted (replaces §5's "the human commits and pushes"; extends ADR-012).
  Its "commit once the gates pass" is SUPERSEDED by ADR-018; the rest stands, so it stays here.
- **Context:** A handoff prompt from an adopted repo listed the owner's habits, one being "stage
  with `git add`, suggest a message, never commit". Owner: "Its not that AI never should add
  and commit. AI may commit and even open PRs, if they are valid, human should just review
  things and say ok" — the human's job is to review, not to type the commit.
- **Options considered:**
  1. **AI commits on a branch and opens a PR** when the gates pass. pro: git and the PR are a
     full record, with a home for a session summary / con: work leaves the machine unasked.
  2. **AI commits locally; the human pushes and asks for PRs.** pro: nothing reaches the
     remote without the human / con: a per-session summary has no natural home.
  3. **Keep §5, add `docs/sessions/`.** con: reverses ADR-010 for prose no cap can police.
  4. **Report in chat only.** con: a chat history is not a record (ADR-000).
- **Decision:** Option 2. The AI commits once the gates pass, on any branch, `main` included.
  It pushes or opens a PR only when asked; rebase, force-push and branch deletion stay banned.
  Conventional Commits with a body that says why; a PR description says what, why, how it
  was verified, and what was skipped.
- **Why:** Owner: "openning PRs should be a ask from the user", "AI can commit on main too" —
  the AI may record its own work locally, but what reaches the remote is the owner's call.
  The recommendation was option 1; the owner kept the remote in their own hands.
- **Attribution:** Owner: "We never say co-authored by in any circunstance, not in commits,
  not in pr descriptions, anywhere" — ADR-012's ban now has no exceptions. Where the tool
  allows, it is set in code too: Claude Code's user settings hold `attribution` with empty
  `commit`/`pr` and `sessionUrl: false`. That is machine config, not repo context, so
  ADR-000 does not apply to it.
- **Consequences:** `AGENTS.md` and `SESSION-END.md` v5 → v6; adopted repos need a re-sync.
  §5 was rewritten inside its own five lines, so the 200-line cap held. Commits carry the git
  user's identity, so git cannot tell the AI's commits from the owner's — the owner's review
  is the accountability. The session cost summary is a separate, open question.

## ADR-016 — Session cost goes in the end-of-session report, from the transcript

- **Date:** 2026-10-24
- **Status:** Accepted (extends ADR-011; keeps ADR-010)
- **Context:** Owner: "Every end-session should have a clear summary of its cost and resource
  usage (sub agents, which models, cache usage, input size, output size, total cost)". A
  session had already produced one unprompted; nothing in `SESSION-END.md` asked for it.
- **Options considered:**
  1. **A vendored `scripts/session-cost.py`** — same numbers every run, testable / con: a
     new shipped file for something a session already does on request. The AI's pick.
  2. **The code inline in `SESSION-END.md`** — con: about 145/150 lines, half of it Python.
  3. **An instruction only** — what to report and where the data is; the session reads its
     own transcript. pro: one bullet, no machinery / con: each session writes its own parser.
  4. **Store it** (`docs/costs.csv`, a commit trailer) — con: telemetry, not project context.
- **Decision:** Option 3. One bullet in *Then*: per model, main and subagents apart — calls,
  input, cache read/write, output, dollars at dated list prices — then total, subagent share,
  duration, cache hit rate, headless runs. Chat only. No data or no prices: say so.
- **Why:** Owner: "I asked claude session to give me costs, it is giving me, without needing
  scripts or anything" — the capability exists already; the doc only has to ask for it.
- **Consequences:** The bullet names the one trap a session hits: the transcript repeats
  each message (80 usage entries for 34 messages here), so a plain sum more than doubles
  it. Claude-Code-specific path; other tools report what they expose. If the numbers drift
  between sessions, option 1 is the answer.

## ADR-017 — References: search them before raising a doubt

> **Superseded in part by ADR-020:** the Decision's home, a section in `AGENTS.local.md`. The
> search-first rule stands.

- **Date:** 2026-10-24
- **Status:** Accepted (amends §6's "Uncertain? Say so plainly"). Its home, `AGENTS.local.md`,
  is SUPERSEDED by ADR-020; the search-first rule stands, so it stays here.
- **Context:** Owner: "if the agent has any doubts, should first search those references, and
  if nothing found, then yes, keep as a doubt" — a doubt is legitimate only once the sources
  have been checked. §6 said "say so" with no step before it, so the AI could raise a doubt
  that one lookup would have settled.
- **Options considered:**
  1. **A `## References` section in `AGENTS.local.md`** — pro: read first every session, so
     the list is in view when a doubt arises; per repo, as sources are; no new file / con: an
     attention file (150 lines), so a long list has to move out.
  2. **A new `docs/REFERENCES.md`** — pro: room to grow / con: an 8th doc needs a §3 row, a
     cap and a trigger in a file at 199/200, for lists that are usually short.
  3. **In `README.md`** — con: not in the read order, so the trigger never meets the list.
- **Decision:** Option 1. §6 now reads "Doubt? Search **References** in `AGENTS.local.md`
  first. Unresolved? Say so, and where you looked." The template carries the section and its
  authoring rules; past ~15 lines it moves to `docs/REFERENCES.md` (§4 step 3). The repo's
  own doc set is not listed there — the read order already covers it.
- **Why:** The owner left the home open ("somewhere"); option 1 is the AI's pick. "And where
  you looked" makes the search visible, so a skipped one shows: a named step, not a sentence
  (MEMORY, 2026-09-12).
- **Consequences:** `AGENTS.md` stays v6 (unreleased) and at 199/200 — the line was swapped,
  not added. Adopted repos add the section by hand (`TODO.md`). Every URL listed in this
  repo's own section resolved when checked on 2026-10-24.

## ADR-018 — The AI proposes each commit and waits for the human's OK

- **Date:** 2026-10-24
- **Status:** Accepted (supersedes ADR-015's "commit once the gates pass"; the rest of ADR-015
  stands — push and PR on request only, no attribution ever)
- **Context:** Owner, after ADR-015 had run for three commits: "Im not liking the commit
  rule... lets revert to ask before commiting". No further reason was given.
- **Options considered:**
  1. **Back to the original §5** — the human commits; the AI only suggests a message. con:
     the human retypes what the AI already holds; not what the owner asked for.
  2. **The AI proposes the files and the message, and commits on OK.**
  3. **Keep ADR-015** and review afterwards — con: the owner's objection.
- **Decision:** Option 2. The AI stages the change (`git add`), runs every gate on what is
  staged — tests and pre-commit — then lists the staged files and the message and ends with
  *"OK to commit — or what should I add or remove?"* On OK it commits; on changes it applies
  them and asks again. It is the last item of `SESSION-END.md`'s *Then* list.
- **Why:** Owner: "AI commits and gives which files is being commited and which commite
  message, and person just says OK or NOK (add this and that etc)" — the human approves each
  commit before it exists but does none of the typing. On the wording: "make the message to
  the user always ask 'what to add or remove'" — one fixed question, so the approval point
  is never buried in a report. And on the order: "git add do all tests and pre commits, then
  propose a commit message, show files that changed" — staging first means the gates check
  exactly what will be committed; pre-commit skips untracked files (an adopted repo's MEMORY.md).
- **Consequences:** §5, §2 and `SESSION-END.md` changed; still v6, unreleased. The three
  commits made under ADR-015 stand. Room in `AGENTS.md` came from ADR-019's folds.

## ADR-019 — Four working habits move into the vendored rules

- **Date:** 2026-10-24
- **Status:** Accepted
- **Context:** An adopted repo's handoff prompt (2026-10-15) listed how the owner works. Five
  habits had no home in any doc, so they lived only in prompts — context ADR-000 says does
  not exist. The fifth, staging, became ADR-015 and then ADR-018.
- **Options considered:**
  1. **Core: `AGENTS.md` and `SESSION-END.md`**, each as a swap for an existing line.
  2. **A "How the owner works" section in the `AGENTS.local.md` template** — con: one owner
     across every repo, so the copies drift; exactly what vendoring prevents.
  3. **Park in `FUTURE.md`** until a second repo shows them — con: they stay prompt-only.
- **Decision:** Option 1. §1: "Back each option with a trial on real data". §2: "Can a rule be
  a test, lint rule, validator or hook? Then make it one". §7: "Whatever an agent hands back
  is a claim". `SESSION-END.md` §2: "Quote the human, then say in plain words what they
  meant"; the `DESIGN.md` template's *Why* field says the same.
- **Why:** Owner, on each: trials — "this is really good. we should put it"; quoting — "yes
  ok", after "direct quoting is good if there's explanation too"; agents' claims — "yes";
  checks — "we need code tests whenever possible. keep it clear in the instructions", i.e. a
  test is the default, so the line is a bold question rather than soft guidance.
- **Consequences:** `AGENTS.md` stays at 199/200. Room came from folding §2's session-end
  bullet (its second line repeated `SESSION-END.md`) and §7's rationale to one line each.
  The checks habit covers rules that guard correctness: ADR-016 kept a report as prose by
  the owner's choice.

## ADR-020 — References get their own file, `docs/REFERENCES.md`

- **Date:** 2026-10-24
- **Status:** Accepted (supersedes ADR-017's home; its search-first rule stands)
- **Context:** ADR-017 put References in `AGENTS.local.md`, the AI's pick. Owner: "Maybe
  References should live somewhere else" — and, offered three homes: "Lets put in
  REFERENCES.md".
- **Options considered:**
  1. **Keep them in `AGENTS.local.md`** — con: shares a 150-line attention cap with the rules;
     a research-heavy repo outgrows it.
  2. **A `docs/REFERENCES.md` per repo, seeded with the shared sources.**
  3. **Shared sources in a vendored `core/REFERENCES.md`, repo ones in `AGENTS.local.md`** —
     con: two places to search, and a fourth vendored file.
- **Decision:** Option 2, an 8th doc: a §3 row, a cap of 50 entries (rot — links die, sources
  date), enforced by `check-doc-caps.sh` v2, seeded by `install.sh` from
  `templates/REFERENCES.md` with five shared sources and a *This repo* section. One line per
  source: what it is, and what it settles. §6: "Doubt? Search `docs/REFERENCES.md` first."
- **Why:** The owner took the recommendation: references are lookup material, not rules, and
  `AGENTS.local.md`'s cap exists to keep rules readable. Then: "Lets find some referecences
  for this repo of docs for AI" — this repo's list holds 21 sources, every URL checked and
  listed where it lands after redirects; eight had moved.
- **Consequences:** `AGENTS.md` stays at 199/200 — the header (3 → 2 lines) and the
  `MEMORY.md` pointer (2 → 1) paid for the two table rows. Cap script v1 → v2; with
  `AGENTS.md` v6 it needs the re-sync, and the re-run seeds the file in adopted repos. The
  shared entries are copies, so they can drift per repo; accepted, as such links rarely move.

## ADR-021 — `CONCEPTS.md` as an opt-in template; REFERENCES gains a lookup order

- **Date:** 2026-10-24
- **Status:** Accepted
- **Context:** Owner, of one adopted repo's `CONCEPTS.md` and `SOURCES.md`: "Maybe we should merge
  those and do a template. This is where we have general concepts about the topic and it can
  have 'sources/references' too". Another adopted repo had grown the same doc independently
  (`GLOSSARY.md`), so two of three adopted repos wrote one unprompted.
- **Options considered:**
  1. **Merge into one `docs/DOMAIN.md`** replacing `REFERENCES.md` — con: decided vocabulary
     and unvetted sources in one file; that repo's own docs keep them apart ("a preferred website is
     a discovery priority, not automatic ground truth"); undoes ADR-020 a day later.
  2. **`CONCEPTS.md` as an opt-in template; REFERENCES takes `SOURCES.md`'s best ideas.**
  3. **`CONCEPTS.md` in the core set** — con: 2 more `AGENTS.md` lines with none free, and
     repos with no real vocabulary get a placeholder.
- **Decision:** Option 2. `templates/CONCEPTS.md`, not seeded: a Term · Means · Is not · Home
  table, an optional model picture, naming conventions, old → new names. Its read trigger
  sits commented in the `AGENTS.local.md` template, as JOURNEYS' does. REFERENCES gains a
  lookup order (the list, then primary sources on the web, then ask) and an optional
  per-source *Caution*.
- **Why:** Owner: "Lets do option 2" — the AI's recommendation, accepted. Two instances
  justify a template, not yet a rule for every repo. Columns are taken from both: the first
  repo's "Is not", the second's "Home" and its stance "this file decides nothing … the home is
  right".
- **Consequences:** No cap yet: the two instances are 190 and 128 lines; promotion decides one.
  A new test asserts install seeds neither opt-in template — the rule was prose until now.
  The repo with `SOURCES.md` joins the re-sync item in `TODO.md`.

## ADR-022 — Investigations: one dated, frozen file per question (opt-in)

- **Date:** 2026-10-24
- **Status:** Accepted
- **Context:** Dated investigations — the evidence behind a decision — had no shape in the
  standard. Without one, they accrete: one adopted repo has a 1,279-line file of appended
  dated reviews. Habit 1 (ADR-019) now asks for trials on real data, which need a home.
- **Options considered:**
  1. **An opt-in `templates/INVESTIGATION.md`,** with a name-and-Status check in the cap script.
  2. **In the core set** with an enforced per-file cap and a fifth `SESSION-END.md` question —
     con: 2 `AGENTS.md` lines with none free; small libraries would rarely use it.
  3. **A one-line convention, no template** — con: no shape, so files grow into logs again.
- **Decision:** Option 1. `docs/investigations/YYYY-MM-DD-<topic>.md`, one per question, with
  Status, question and scope, pinned inputs, method, results, counterexamples and rejected
  explanations, what it does not establish, conclusion and where it went, reproduce. The cap
  script, when that folder exists, fails an undated name or a missing or unknown Status.
- **Why:** Owner: "lets do 1" — the recommendation. On freezing: "yeah, it can be frozen, and
  checked if needed". Read two ways, both kept: a concluded file is frozen but re-runnable —
  a re-check that matches adds one `Re-checked` line, a different result is a new file; and a
  check enforcing the freeze is wanted when needed (`FUTURE.md`, as it needs git history).
- **Consequences:** No line cap yet — one question per file is the size control until real
  files exist. Tested against a real 162-line investigation, the sections mapped one-for-one;
  status and "where it went" were what it lacked. Cap script stays v2 (unreleased).

## ADR-023 — Commits and PRs name no other repo unless the human asks

- **Date:** 2026-10-24
- **Status:** Accepted (extends ADR-018's commit rule). Its consequence "Commits already made keep
  their wording" is SUPERSEDED in part by ADR-032; the rest stands.
- **Context:** A proposed commit message cited the repos its idea came from. Owner: "you dont
  need to refer to other repos in the commits, just explain".
- **Options considered:**
  1. **A §5 rule in `AGENTS.md`** — every repo, since the owner is the same everywhere.
  2. **A line in each repo's `AGENTS.local.md`** — con: one owner, many copies to drift.
  3. **Fix that one message only** — con: the owner asked for a rule.
- **Decision:** Option 1: "**Name no other repo** in a commit or PR unless the human asks —
  explain the change on its own." ADRs still record where an idea came from; that is context,
  and `DESIGN.md` is where it belongs.
- **Why:** Owner: "No reference to other repos, should be a rule yes. only adding if
  specicficaly said so" — a commit explains the change in this repo's own terms; another repo
  is named only on explicit request.
- **Consequences:** Room in `AGENTS.md` came from summarizing §4's rot-versus-attention
  paragraph (4 → 3 lines), so it stays at 199/200. Commits already made keep their wording —
  rewriting them would need a rebase, which §5 forbids. Not a check yet: it would need the list
  of other repos' names (`FUTURE.md`, repo registry).

## ADR-024 — The installer warns when a `CLAUDE.md` makes Claude Code skip `AGENTS.md`

- **Date:** 2026-10-24
- **Status:** Accepted (completes ADR-013's premise; keeps ADR-012)
- **Context:** ADR-013 assumed "the tool loads `AGENTS.md` first". Claude Code's memory page
  says it reads `AGENTS.md` only when no `CLAUDE.md` or `CLAUDE.local.md` is in or above the
  working directory (v2.1.277+). A scratch repo holding both made `install.sh` print "nothing
  to flag" (`docs/investigations/2026-10-24-references-review.md`, row 1).
- **Options considered:**
  1. **An installer advisory** for such a file in the target or any parent, with the one-line
     fix. pro: ADR-012 stands, small, tested / con: warns at install time only.
  2. **Seed a `CLAUDE.md` holding `@AGENTS.md` in every repo.** pro: also covers Claude Code
     before v2.1.277 / con: undoes ADR-012, a file the owner called unneeded.
  3. **A `MEMORY.md` entry only.** con: nothing fires; that is the 2026-09-12 lesson again.
- **Decision:** Option 1. `install.sh` Checks flags a `CLAUDE.md`, `CLAUDE.local.md` or
  `.claude/CLAUDE.md` in the target or a parent (not `~/.claude/CLAUDE.md`) unless the target's
  own `CLAUDE.md` imports `AGENTS.md` or links to it. It never edits the file.
- **Why:** Owner: "commit and do all the recommendations you did there" — take the recommended
  option for each of the five top findings. The options were left open, so this is the AI's
  pick, accepted as argued.
- **Consequences:** Eight tests; against the old installer the four positive ones fail. The walk
  stops at `GIT_CEILING_DIRECTORIES`, which the suite now sets so no `CLAUDE.md` on the host
  changes a result. Not detected: Claude Code older than v2.1.277, or its `AGENTS.md` plugin
  disabled — the repo cannot see either. Option 2 remains the answer if a repo needs those.

## ADR-025 — Version stamps are checked: a vendored file that changes moves its stamp

- **Date:** 2026-10-24
- **Status:** Accepted (ends the "unreleased" practice noted in ADR-012, 013, 017, 018, 022)
- **Context:** Line 1 of each vendored file says "Bump on every change to this file." History:
  8 of 13 content changes to vendored files shipped without a bump, and `core/AGENTS.md` exists
  in four byte-different versions that all say `v6`. A repo synced at an earlier one gets from
  `install.sh --check`: "MODIFIED at v6. A sync would overwrite this; diff it first." — the same
  text a really hand-edited file gets (investigation row 4).
- **Options considered:**
  1. **Make the stated rule a check:** `scripts/check-stamps.sh` fails when a vendored file's
     staged content differs from HEAD and its stamp does not. pro: `--check` becomes reliable;
     the rule was prose and failed 62% of the time / con: version numbers move faster.
  2. **Keep "unreleased", define it on line 1, and soften `--check`** to "differs from source".
     pro: no churn / con: loses the stale-versus-MODIFIED split that stops a hand edit being
     overwritten silently.
  3. **Leave it.** con: the message is wrong today for any repo synced mid-batch.
- **Decision:** Option 1. The vendored list is read from `install.sh`, so the two cannot
  disagree. It runs in pre-commit and, on pull requests, in CI against the base branch.
- **Why:** Owner: "commit and do all the recommendations you did there" — take the recommended
  option; the AI's pick, accepted as argued. Replayed over this repo's history in a scratch
  clone, the check fails 6 of the 8 commits that touched a vendored file.
- **Consequences:** Ten tests. Not covered: a direct push to `main` (CI compares pull requests
  only) and `--no-verify`. A stamp says that a file changed, not that the change was worth a
  new version. A repo that synced a mid-`v6` copy is reported MODIFIED once, until its next sync.

## ADR-026 — A vendored `commit-msg` hook enforces two of §5's rules

- **Date:** 2026-10-24
- **Status:** Accepted (extends ADR-012, 015 and 018; reverses none)
- **Context:** Two of §5's rules can be decided from the message text alone: a Conventional
  Commits subject, and no `Co-Authored-By` / "Generated with". Both were prose. ADR-015
  enforced attribution only through the owner's Claude Code user settings, which another tool
  or machine does not have. "Unlike CLAUDE.md instructions which are advisory, hooks are
  deterministic and guarantee the action happens." (Claude Code best practices); `AGENTS.md` §2
  already asks "Can a rule be a test, lint rule, validator or hook? Then make it one"
  (investigation row 3).
- **Options considered:**
  1. **A vendored `scripts/check-commit-msg.sh`, run as a pre-commit `commit-msg` hook.**
     pro: tool-agnostic, visible in the repo, tested / con: one more vendored file; `--no-verify`
     skips it.
  2. **Document the user-settings snippet only.** pro: nothing to ship / con: covers one tool
     on one machine.
  3. **Keep the prose.**
- **Decision:** Option 1. The subject must match `type(scope)!: subject` with the six §5 types;
  `Merge` and `Revert "` subjects pass; a `Co-Authored-By:` line or "Generated with" anywhere
  fails. The template config sets `default_install_hook_types: [pre-commit, commit-msg]`, so one
  `pre-commit install` sets up both hooks; the installer warns on an existing config without it.
- **Why:** Owner: "commit and do all the recommendations you did there" — the recommended
  option, accepted as argued. On real data the hook passes 11 of this repo's 12 commit messages;
  the one it rejects is the first, from before the standard. In a scratch repo a plain
  `pre-commit install` blocked three bad messages and let a good one through.
- **Consequences:** Script stamped `v1`; 25 tests for it and five more in the installer suite.
  CI does not check messages, so `--no-verify` still gets through. "Generated with" inside an
  ordinary sentence is rejected; rephrase. The user-settings snippet is still worth recording
  (investigation row 6, not done).

## ADR-027 — `AGENTS.md` sheds restatements, not rules

- **Date:** 2026-10-24
- **Status:** Accepted (restores ADR-009's "mechanics live only in the file's own header")
- **Context:** `AGENTS.md` sat at 199/200, and `TODO.md` planned to move §2's guidance list
  into `AGENTS.local.md`. Read against "For each line, ask: "Would removing this cause Claude
  to make mistakes?" If not, cut it." (Claude Code best practices), several lines said what
  another line already says: docs in the same commit (twice), the human's OK (§2 and §5),
  what to report (three places), no tool-local memory (header and §3), and the `MEMORY.md`
  write rules, which ADR-009 had moved to that file's header while the header and §4 each
  pointed at the other as the full version (investigation row 5).
- **Options considered:**
  1. **Cut the restatements** — six edits, no rule dropped. pro: rule count unchanged, room
     appears / con: a few lines read more tersely.
  2. **TODO's plan: move §2's test bullets into `AGENTS.local.md`.** con: MEMORY 2026-09-12 says
     guidance bullets are not followed, so moving them fixes nothing; the template's Commands
     table already carries a row for each.
  3. **Leave it at 199.** con: the next real rule has nowhere to land.
- **Decision:** Option 1, plus unbolding 13 spans that are labels or step titles (46 → 28 bold
  spans; "If you emphasize many lines, none of them stands out."). `templates/MEMORY.md` and
  `docs/MEMORY.md` now say their header holds the full rules.
- **Why:** Owner: "commit and do all the recommendations you did there" — the recommended
  option, the AI's pick, accepted as argued.
- **Consequences:** 199 → 187 lines, 10,727 → 9,853 bytes; 9-word runs shared with the other
  core, MEMORY and README files 38 → 16. Stamp `v7`; adopted repos need a re-sync. The
  headroom item in `TODO.md` is done and deleted. Behaviour is not measured: this removes
  repetition, and no agent was run before and after.

## ADR-029 — Superseded ADRs stay in place; the cap table lists every cap

- **Date:** 2026-10-24
- **Status:** Accepted (replaces the "move to `docs/archive/`" rule in `AGENTS.md` §3; no earlier ADR
  recorded that rule)
- **Context:** §3 said a superseded entry moves to `docs/archive/`. "If a decision is reversed,
  we will keep the old one around, but mark it as superseded." (Nygard); MADR's status field
  takes "superseded by ADR-0123" in place. Here `docs/archive/` has never received an ADR, and
  ADR-015 and ADR-017, superseded in part, sat in `DESIGN.md` with Decision text that §5 now
  contradicts, while §3 sends the AI there "before reversing one". Separately, §4's table left
  out the 150-line cap on `SESSION-END.md` that the script enforces (investigation rows 9, 10).
- **Options considered:**
  1. **Mark in place:** a first line `Superseded in part by ADR-NNN: <which sentence>`, and
     `Status: Proposed` for a pick the owner has not confirmed. pro: matches both sources; the
     reader meets the warning before the stale text / con: `DESIGN.md` never shrinks by moving.
  2. **Keep the move and split partly superseded ADRs in two.** con: rewrites history, and the
     move has never once been used.
  3. **Leave it.** con: the rule and the practice disagree.
- **Decision:** Option 1. The two existing partly superseded entries carry the marker. The §4
  table gains the `SESSION-END.md` row, and the next commit adds a test that compares the table
  with the script's caps.
- **Why:** Owner: "commit and do all the recommendations you did there" and, for the rest,
  "Lets do everything" — the recommended option, the AI's pick, accepted as argued.
- **Consequences:** `AGENTS.md` v9, 190 lines. Two small wording fixes ride along in §1 ("not
  production data") and §3 ("The 8 you own"), since the table has nine rows and `AGENTS.md`
  is not one the repo owns. `Status: Proposed` is now the way to avoid same-day reversals
  such as ADR-017 to ADR-020.

## ADR-030 — Seeded templates carry their own weight

- **Date:** 2026-10-24
- **Status:** Accepted (reverses where ADR-014, ADR-021 and ADR-022 put the read triggers; their
  other decisions stand)
- **Context:** A fresh install opens every session with 17,075 bytes in the four read-order
  files, and 105 of 164 lines of the `AGENTS.local.md`, `TODO.md` and `MEMORY.md` templates sit
  inside `<!-- -->`. "Block-level HTML comments (<!-- maintainer notes -->) in CLAUDE.md files
  are stripped before the content is injected into Claude's context." — only for injected
  files; these three are read with the Read tool, so the comments cost context every session.
  16 lines of `AGENTS.local.md` told every repo about three opt-in docs it may not use, and the
  `MEMORY.md` header carried 25 lines this repo's own copy never had (investigation row 11).
- **Options considered:**
  1. **Trim the `MEMORY.md` header to the form this repo runs on, and move each read trigger into
     its own opt-in template's header.** pro: nothing to read for docs a repo does not have /
     con: adopting an opt-in doc means copying a line instead of un-commenting one.
  2. **Strip comments when installing.** con: removes authoring rules that travel with the file,
     and puts a rewrite step in a script that must never edit what a repo owns.
  3. **Leave it.** con: about 2.3 KB of every repo's session start, for text few sessions use.
- **Decision:** Option 1. `templates/MEMORY.md` drops "THE TEST" (the TRIGGER paragraph already
  says it) and "CALIBRATION"; the three opt-in blocks leave `templates/AGENTS.local.md`.
- **Why:** Owner: "Lets do everything" — the recommended option, the AI's pick, accepted as argued.
- **Consequences:** Measured by a fresh install: `AGENTS.local.md` 70 → 53 lines (−1,001 bytes),
  `MEMORY.md` 58 → 33 (−1,254); the four files together 17,075 → 14,131 bytes, 363 → 312
  lines, which also counts the `AGENTS.md` cuts of ADR-027 and ADR-029. The calibration examples
  stay in git history. Not measured: whether entries get written worse without them.

## ADR-031 — What is private to one person lives in a gitignored `docs/private/`

Superseded in part by ADR-037: `install.sh` now adds `docs/private/` to `.gitignore` and warns
unconditionally on missing private-names hooks.

- **Date:** 2026-10-24
- **Status:** Accepted (amends ADR-000: context stays visible, except what is private to one person;
  makes ADR-023 a check). Option 3's rejection is SUPERSEDED in part by ADR-032; the rest stands,
  so it stays here.
- **Context:** Thirteen lines in tracked files named adopted repos, `README.md` carried a local path
  and `MEMORY.md` a fact about one machine; part of it is already on the remote. Owner: "Any
  mentions to anything not general for anyone should be on gitignored". ADR-023 had said its rule
  was "not a check yet": it needed the list of other repos' names.
- **Options considered:**
  1. **A gitignored `docs/private/` with a names list, and a check against it.** pro: keeps the
     detail, stops it coming back / con: the list exists on one machine only.
  2. **Generic wording only.** pro: nothing hidden / con: the list of adopted repos has no home,
     and nothing stops the names returning.
  3. **Rewrite the unpushed history too.** con: destroys provenance; the AI may not rebase (§5).
  4. **Leave it.** con: the next push publishes more; a public repo would publish all.
- **Decision:** Option 1, shipped as a pattern. `AGENTS.md` §3 gains one bullet (v10); the vendored
  `scripts/check-private-names.sh` runs as a staged-files hook and a commit-msg hook; the installer
  warns only where `docs/private/` exists; `templates/private/` is for others to copy. Here: 14
  tracked lines made general (a listed short form caught one the full names missed), the machine
  fact moved out of `MEMORY.md`, and a gitignored `docs/private/` holds the names and the adopted list.
- **Why:** Owner: "the private part should be ai-docs pattern, for other people to implement it too
  and its ok somethings to show, but not private things like my repos, but tings like decisions etc
  its ok to have in the repo as an example of how the repo was built". In plain words: what is
  private to one person stays out of the repo, and that keeping-out is itself part of the
  standard; decisions and the reasoning behind them stay committed as the worked example.
- **Consequences:** The list is local, so a fresh clone, a teammate or CI cannot run the check, and
  `--no-verify` skips it. Already-written history is untouched: one commit body and the remote's
  `TODO.md` lines still name repos, and rewriting is the owner's call (`TODO.md`). On real data the
  check flagged the same 13 lines a manual search had found, before the scrub, and none after.

## ADR-028 — `AGENTS.md` imports `AGENTS.local.md`

- **Date:** 2026-10-24
- **Status:** Accepted (amends ADR-013's "§3's read order is the whole procedure" for this one file)
- **Context:** Claude Code lists `AGENTS.local.md` as "Not read", and Codex loads one file per
  directory, so the pair "read both, local wins" depended on one prose line being obeyed
  (investigation row 2). The memory page says `@path` imports written inside an `AGENTS.md`
  are expanded.
- **Options considered:**
  1. **Keep the prose.** pro: nothing changes / con: the rules that win on conflict are the ones
     the tool skips.
  2. **Import `AGENTS.local.md` only** (`@AGENTS.local.md`, end of line 5). pro: loaded without
     a tool call; no extra line / con: other tools show the literal text; every subagent that
     loads `AGENTS.md` now loads the local file too.
  3. **Also import `TODO.md` and `MEMORY.md`.** pro: the whole read order becomes mechanical /
     con: those are session-continuity files for the main agent, and subagents would carry them.
- **Decision:** Option 2.
- **Why:** Owner: "commit and do all the recommendations you did there" — the recommendation was
  to trial the import first, then decide on option 3. Trial, headless on scratch repos (Haiku;
  no tools allowed): with no import the model answered `NONE`; with it, the marker word in
  `AGENTS.local.md`; with two imports of files that do not exist, still the marker; and the real
  edited `core/AGENTS.md`, the marker. Option 3 was not adopted for the subagent reason; that
  is the AI's call inside the recommendation.
- **Consequences:** `AGENTS.md` v8. One installer test asserts the import stays. §3's read order
  still lists `AGENTS.local.md` first, a duplicate read where the import already loaded it.
  Codex and other tools were not tried; they should only see an inert `@AGENTS.local.md`.
  Option 3 is open if the subagent cost proves small.

## ADR-032 — History is rewritten once, pushed root included, to name no private name

- **Date:** 2026-10-25
- **Status:** Accepted (supersedes in part ADR-031's option 3 and ADR-023's consequence on written
  commits)
- **Context:** ADR-031 left written history alone and called a rewrite "the owner's call". `main` was
  31 commits ahead of `origin/main`, a single root commit pushed in August. 8 of the 31 added a
  listed name in their diff, one message named one, and the root held 4 lines. Owner: "This is the
  cheapest moment ever to do it, before the first push." Asked whether to leave the root's 4 lines:
  "we need everything clean so lets apply remotely as well". In plain words: no listed name in
  anything published, even at the price of replacing the remote's one commit.
- **Options considered:**
  1. **`git filter-branch` over `origin/main..main` only.** pro: no force-push, the remote is never
     touched / con: the root's 4 lines stay published, so the repo is not clean.
  2. **The same from the root commit, then a force-push of `main`.** pro: nothing listed anywhere /
     con: §5 bars force-push; the old root stays fetchable by hash until the host collects it, and
     anyone who fetched it keeps it.
  3. **`git filter-repo`.** pro: faster, maintained / con: a new dependency (`AGENTS.md` §1) for 32 commits.
  4. **Accept it (ADR-031's option 4).** con: the push publishes the names for good.
- **Decision:** Option 2, as a script whose substitutions come from the gitignored names list, so the
  script itself holds no names; it was first applied to the unpushed range (option 1), then redone
  from the root. `main` moves only on the owner's OK, after a local backup branch,
  `pre-rewrite-backup`. The push is `--force-with-lease` pinned to the old root. The OK lifts §5's
  "never rebase" and "never force-push" for this task only.
- **Why:** The owner set the proof: the same final tree, the same subjects, authors and dates, and no
  listed name in any commit's message or blobs. Told that cleaning the remote means a force-push:
  "to clean remote you need to push to it, so... do the commands needed to do B". Option 2 over 3
  is the AI's pick from the owner's candidates (filter-repo needs a dependency, which §1 says to
  ask about); the owner confirmed it by approving the apply.
- **Consequences:** Provenance survives (32 commits keep subject, author and dates; the final tree is
  identical; 29 trees and 1 message change bytes), so ADR-031's objection to option 3 no longer
  holds. Every hash changes, the root's included. The old hashes live on `pre-rewrite-backup` and any
  worktree branch the coding tool made: never push them. Not covered: clones and fetches made before
  the force-push, and whatever the host keeps of the old root.

## ADR-033 — A zero-context read of `core/` changes and new ADRs, piloted here

- **Date:** 2026-11-04
- **Status:** Accepted. The read is a pilot in this repo only, a reason to spawn beside those in
  `AGENTS.md` §7; the `not run` sentence ships to every repo in `DELEGATION.md`. The last sentence
  of the Consequences, the promotion bar, is SUPERSEDED by ADR-034; the rest stands.
- **Context:** Google's Elephant-Goldfish Model (EGM, `REFERENCES.md`) has a "Goldfish", a subagent
  with none of the authoring session, review a written design: "a review in the same context is
  not a Goldfish review". `AGENTS.md` §3 says context nobody else can open does not exist (ADR-000's
  why), but nothing tests it: whoever checks a rule holds the session that wrote it. §7 counts a
  fresh agent's missing context as a cost; for a review it is the instrument. EGM also counts a
  reviewer that returned nothing as `not run`, never as zero findings; `DELEGATION.md` had no rule
  for an empty reply.
- **Options considered:**
  1. **References only.** pro: no risk / con: a reference is opened only on a doubt, and only gates
     and named triggers get followed (`MEMORY.md`, 2026-09-12).
  2. **Vendor the `not run` rule and a caveat test** (a caveat stays only if it changes a reader's
     decision) **in `AGENTS.md` §6.** pro: small / con: §6 already says to cut hedging, and EGM's
     main idea stays unused.
  3. **The `not run` rule, the read piloted in `AGENTS.local.md`, EGM's other ideas parked.** pro:
     tries the main idea where it is cheap to undo; `core/AGENTS.md` unchanged / con: one subagent
     per such commit.
- **Decision:** Option 3. `DELEGATION.md` v5 → v6, one sentence in §4; the convention in
  `AGENTS.local.md`; in `FUTURE.md`, a note on the doc-freshness item (EGM's drift report),
  installer markers, a PR-size notice and the caveat test.
- **Why:** Owner: "Lets do the recommended option C" (option 3 here). In plain words: the owner took
  the recommendation as given and added no reasoning, so the why is the recommendation's: EGM cites
  usage, not measured outcomes, so the read earns `core/` only by catching things here. Trial
  (`docs/investigations/2026-11-04-zero-context-review.md`): two Sonnet readers, 44 findings, every
  quote exact. On §7 and ADR-007, 20, among them three answers to when to spawn. On this ADR's
  first draft, 24, 22 fixed and 2 in part: a link to a file not yet written, a clash with
  `DELEGATION.md` §6, and no threshold for promotion.
- **Consequences:** The reader loads `AGENTS.md` and `AGENTS.local.md`: no session, not no context,
  which is the test ADR-000 needs, since the repo is what every reader gets. One tier down (§7):
  whether a smaller reader misses what a peer would catch is untested. Not taken from EGM: one
  question per turn (§1 asks for three options at once), five reviewers in sequence per design
  (cost), banned-word lists (guidance, which is not followed). After five reads, counted with
  `git log --grep 'Zero-context read:'`, the owner decides: promote to `core/AGENTS.md` if at least
  two led to a fix; drop it if none did.

## ADR-034 — The pilot's pass mark counts only what the fresh reader adds

> **Superseded in part by ADR-040:** pilot concluded at 7 reads; zero-context read stays local
> for `core/` meaning changes only (mid-tier reader).

- **Date:** 2026-11-04
- **Status:** Accepted (supersedes ADR-033's last sentence, the promotion bar)
- **Context:** ADR-033's bar, "promote to `core/AGENTS.md` if at least two led to a fix", was the
  AI's pick and never put to the owner. A side review called it easy to hit: the trial reads
  (`docs/investigations/2026-11-04-zero-context-review.md`) returned 20 and 24 findings, and the
  parent both fixes and counts them. The one pilot read passes bars 1 and 2 below; bar 3 needs a
  list written first, which it lacked; bar 4 was not tried. The data could not choose.
- **Options considered:**
  1. **Any fix (ADR-033).** con: passes almost always; the parent grades itself.
  2. **Only fixed Blocker or Major findings.** pro: a one-word change / con: still passes almost
     always, still self-graded.
  3. **Blind baseline:** the parent writes its own findings before the read; only fixed Blocker or
     Major findings missing from that list count, and the owner judges those at the end. pro:
     tests what EGM is for, a reader without the author's assumptions finding what the author
     misses / con: a lazy list flatters the reader; minutes per commit.
  4. **The owner grades every read.** pro: no self-grading / con: owner time on most commits
     (2026-10-04 to 11-04: 21 of 33 touched `core/` or `DESIGN.md`, an upper bound).
- **Decision:** Option 3. Reads count from the next commit; the trial (`d04a074`) had no list.
  After five (`git log --grep 'Zero-context read:'`, not counting `not run` or `skipped`), the
  owner reads their commit bodies. At least three with a new Blocker or Major the owner agrees
  mattered: the convention moves from `AGENTS.local.md` to `core/AGENTS.md`. At most one: it is
  deleted from `AGENTS.local.md`, and the `not run` sentence stays. Otherwise five more, judged
  alone by the same bar. `TODO.md` carries the review.
- **Why:** Owner: "Okay, lets do B" (the chat's A, B and C are options 2, 3 and 4 here), after
  asking which process the options change and whether it reaches other repos. In plain words:
  once it was clear this is a trial in this repo only, the owner took the recommendation. Asked
  whether the `not run` sentence should stay local too: "Delegation doc is super important!
  should be everywhere." It stays in the shared `DELEGATION.md`.
- **Consequences:** The commit body shows the parent's list beside the reader's new findings, so
  the owner can check each match; that the list came first rests on the parent's word. Bars 2 and
  3 both count the reader's own labels, which the parent may not change, so a Nit that mattered
  does not count: the bar errs strict. Hand-counting the trial's severities got both splits wrong,
  so the parent counts from the reader's saved report.

## ADR-035 — `AGENTS.md` §7 names fan-out and the delegation gate as its reasons to spawn

> **Superseded in part by ADR-038:** the inline default and narrow spawn list in `AGENTS.md` §7.
> The `VERIFY`-only rule stands.

- **Date:** 2026-11-04
- **Status:** Accepted
- **Context:** The zero-context trial's read of §7 (G1 in
  `docs/investigations/2026-11-04-zero-context-review.md`) found three answers to when to spawn:
  §7's "only for genuine fan-out", its own bullet for a single mechanical fix, and
  `DELEGATION.md`'s "**tedious and certain**; size is not the criterion." It also found that §7's
  subagent, in v10, "runs the tests", where `DELEGATION.md`'s brief says "Run ONLY these — never
  the full suite".
- **Options considered:**
  1. **Name both reasons in §7:** genuine fan-out, or work that passes `DELEGATION.md`'s gate.
     pro: smallest change; keeps §7's warning against spawning for ordinary tasks / con: §7 and
     `DELEGATION.md` both still describe when to delegate.
  2. **`DELEGATION.md`'s gate only:** §7 drops its own list. pro: one source of truth / con: a
     reader of `AGENTS.md` alone no longer sees fan-out as a reason.
  3. **Narrow `DELEGATION.md` to §7:** only fan-out and mechanical fixes. pro: strictest / con:
     drops delegations that work, such as backlog audits and analysis run in the background.
- **Decision:** Option 1, `AGENTS.md` v10 → v11. §7 now says: spawn for fan-out or for work that
  passes the gate, "Everything else is done inline"; the mechanical-fix subagent runs "only its
  brief's `VERIFY` command, returning failures to the parent". "Recursive escalation" became "no
  chain of spawns can climb to a stronger model"; `AGENTS.md` no longer says "escalation" at all.
- **Why:** Owner chose option 1 ("Name both reasons (Recommended)" in the chat's question), with no
  reasoning of their own, so the why is the recommendation's: the smallest change that answers
  the question once, and §7 keeps its warning against spawning for ordinary tasks.
- **Consequences:** In this repo, ADR-033's read is a third reason (`AGENTS.local.md`). "Gate" still
  has two senses, `DELEGATION.md` §1's checklist in §7 and the pre-commit checks in §2; the file
  path tells them apart, so it stays.

## ADR-036 — Adopt OKF learnings as vendored gates and rules, not its wire format

Superseded in part by ADR-037 (Decision's `check-links.sh` v1): v2 treats missing targets under
an absent gitignored root or ignored as a file only as local-only inside git repos.

- **Date:** 2026-11-22
- **Status:** Accepted
- **Context:** Reviewed OKF (v0.1 blog → v0.3 spec, `REFERENCES.md`) for ideas to adopt across
  repos. Measuring this repo today found: 339 backtick doc mentions vs 2 relative `.md` links
  (0 inside `docs/`), honor-system 6-month freshness (`MEMORY.md`, `REFERENCES.md`), and no
  conflict order or re-confirmation trigger. Piloting OKF v0.3 `validate.py --strict` on `docs/`
  hit `W120` on vendored files, collided with line-1 stamps, and walked `docs/private/`.
- **Options considered:**
  1. **Vendored bash gates + trust/conflict rules (no OKF frontmatter).** pro: dependency-free
     macOS bash 3.2; closes `TODO.md` link check and `FUTURE.md` stale-memory check; fits caps
     and `docs/private/` / con: 2 more vendored scripts and a pre-commit hook to wire on sync.
  2. **Freshness report + trust rules only (skip link check).** pro: smallest diff; zero hook
     changes / con: leaves the broken-link problem open (`TODO.md`).
  3. **Option 1 + opt-in `docs/knowledge/` OKF bundle template.** pro: ready multi-file graph /
     con: adds a new doc class before any repo outgrows a single-file `CONCEPTS.md` (ADR-021).
- **Decision:** Option 1. Add vendored `scripts/check-freshness.sh` v1 (advisory; flags
  `MEMORY.md` >180d, `REFERENCES.md` >180d, `Status: Proposed`, `Review-by:`) and
  `scripts/check-links.sh` v1 (pre-commit + CI; `install.sh` advisory 2d); skip `index.md` in
  `check-doc-caps.sh` v5 for `docs/investigations/`. Add the 3-line conflict rule to
  `core/AGENTS.md` v13 §3 (199/200), freshness + re-confirmation to `core/SESSION-END.md` v9,
  and 1-line notes (sanctioned commands, relative links, `index.md`, `Review-by:`) to templates.
- **Why:** Owner: "Yeah I want to implement learnings from OKF to ai-docs, its not needed to be
  exatcly the same thing", then "lets do 1", "we should share to other repos too, later", and
  "yes lets do it" — approving the `core/AGENTS.md` addition. In plain words: adopt OKF's
  operational guarantees through `ai-docs`' own zero-dependency bash gates and vendored rules,
  skipping OKF's pre-1.0 YAML schema.
- **Consequences:** Adopted repos get the new scripts on sync and an advisory until `doc-links` is
  added to `.pre-commit-config.yaml`. OKF's session `log.md` stays excluded from the doc set (ADR-010).

## ADR-037 — Local-only link targets, automatic `docs/private/` ignore, wired names hooks, and `all 8` doc-set check

- **Date:** 2026-11-23
- **Status:** Accepted (amends ADR-030's "must never edit what a repo owns" for `.gitignore`
  only, ADR-031, and ADR-036)
- **Context:** Re-syncing consuming repos exposed four gaps: (1) committed docs linking to a
  gitignored folder pass locally but failed in CI/clones; (2) `install.sh` only warned after
  `docs/private/` existed, leaving a newly created folder committable; (3) `install.sh` gated
  `private-names` hook warnings on `names.txt`; (4) older `AGENTS.local.md` files still said
  `all 7` after `REFERENCES.md` joined the doc set.
- **Options considered (on `.gitignore` and `all 7`):**
  1. **Append `docs/private/` to `.gitignore` idempotently and check `all 7` in `Checks:`.**
     pro: prevents accidental commits on day 1; keeps `--check` vendored-only for CI / con: one
     explicit exception to `install.sh` never editing repo-owned files.
  2. **Warn only on `.gitignore`; check `all 7` in `--check` too.** pro: keeps invariant /
     con: leaves fresh repos unprotected and mixes prose checks into `--check`.
- **Decision:** Adopt all four fixes: (1) `scripts/check-links.sh` v2 runs `git check-ignore`
  on missing targets and trailing-slash ancestors inside git: if the shortest ignored ancestor
  exists on disk, fail (caught on the machine that holds the evidence); if absent (clone/CI/
  worktree) or only the file itself is ignored, count as `local-only` (outside git, always fail);
  (2) `install.sh` idempotently adds `docs/private/` to `.gitignore` (respecting `--dry-run`,
  keeping Check 5 as defense-in-depth); (3) `install.sh` Check 2e warns unconditionally when
  `check-private-names` hooks are missing; (4) `install.sh` Check 6 warns when
  `docs/REFERENCES.md` exists and `AGENTS.local.md` still says `all 7`.
- **Why:** Owner: "lets try to fix everything first ... we need that ai-docs session to do all the
  fixes in other repos too." In plain words: close all four downstream gaps in `ai-docs` first
  so every adopted repo gets the complete, safe baseline in one sync.
- **Consequences:** `.gitignore` is the sole repo-owned file `install.sh` may append to. Repos
  with gitignored evidence folders pass `check-links.sh` in CI and clones without hiding deleted
  reports locally; `check-links.sh` v2 rolls out with the re-sync in `TODO.md`.

## ADR-038 — Orchestrator-first delegation and zero-rule-loss compression of `core/`

- **Date:** 2026-12-06
- **Status:** Accepted (supersedes in part ADR-035's inline default; keeps ADR-000 and ADR-007)
- **Context:** Agents were orchestrating inline instead of delegating: `AGENTS.md` §7 defaulted
  to inline (*"Everything else is done inline"*) and narrowed spawning to fan-out or
  `DELEGATION.md`'s mechanical-fix gate, while `DELEGATION.md` assumed the parent orchestrates.
  Meanwhile `core/AGENTS.md` (199L) and `core/SESSION-END.md` (93L) held 30% and 23% cross-
  instructions, duplicates, and rationale prose.
- **Options considered:**
  1. **3-file progressive-disclosure slimdown** (`AGENTS.md` ~140L; keep `DELEGATION.md` and
     `SESSION-END.md` on-demand, deduped). pro: ~32% lighter across turns/subagents, keeps all
     batch safety guardrails (`MEMORY.md` 2026-08-13) and structured wrap-up, no `install.sh`
     migration / con: 3 vendored files remain.
  2. **Drop `DELEGATION.md` (2 files).** con: bloats `AGENTS.md` or drops batch guardrails right
     as delegation increases; reverses ADR-007.
  3. **Single `AGENTS.md` (1 file) or split `CAPS.md` (4 files).** con: either wastes per-turn
     context and breaks ADR-011's trigger, or reverses ADR-009.
- **Decision:** Option 1. `AGENTS.md` v14 §7 flips the default: **parent orchestrates, everything
  else is delegated** (listing the exact inline exceptions), adds a 1-line pre-action split
  trigger, and maps tiers (frontier → mid/small; mid → small; small inline). `DELEGATION.md` v8
  replaces the conflicting §1 gate with Read-only vs Edits/tests tracks and a 4-line read-only
  brief while keeping all §2–§6 guardrails. `SESSION-END.md` v10 adds a delegation audit bullet.
- **Why:** Owner: *"yeah lets do 1, but remember we want to delegate, so summarizing and deleting
  the things we talked about earlier is really important too. maybe we just state what the
  orchestrator do, and everything else is delegated?"* In plain words: define only what the
  parent keeps inline, delegate the rest, and cut duplicate prose so `AGENTS.md` stays crisp
  across repos. In a 6-task Flash trial, Baseline sent an approved 4-file change inline citing
  *"Everything else is done inline"*; the new rule delegated research and designed edits with a
  pre-action split. Compression reduced `core/` from 420L (23,764B) to 286L (16,480B).
- **Consequences:** `AGENTS.md` v13 → v14 (199L → 140L), `DELEGATION.md` v7 → v8 (128L → 95L),
  `SESSION-END.md` v9 → v10 (93L → 51L); `TODO.md` updated for the repo re-sync.

## ADR-039 — Enforce tool-agnostic context while keeping worktrees and global auto-memory

- **Date:** 2026-12-06
- **Status:** Accepted (extends ADR-000, ADR-013, ADR-024, ADR-037)
- **Context:** Agents kept writing memories into `~/.claude/projects/*/memory/` (7 files across
  3 dirs on the owner's machine) and tool folders. `AGENTS.md` §3 banned `.claude/` without an
  explicit routing override for preferences or an exemption for git worktrees, `install.sh` Check 3
  skipped `.claude/` subdirs, and no pre-commit hook blocked committed tool-context files.
- **Options considered:**
  1. **Rules-only + disable global `autoMemoryEnabled`.** con: no gate stops tool-path commits.
  2. **Explicit routing override + worktree exemption (`AGENTS.md` v15), `check-tool-paths.sh`
     pre-commit/CI gate, and `install.sh` Check 3/Check 7 advisories.** pro: closes instruction,
     install, and commit leaks without forcing global settings / con: one new vendored script.
  3. **Option 2 + seed `.claude/settings.json` in repos.** con: reverses ADR-000/ADR-013.
- **Decision:** Option 2, keeping global `autoMemoryEnabled` on as the owner asked. `AGENTS.md`
  v15 §3 explicitly overrides built-in memory/plan/rule tools, routes gotchas/decisions/tasks/
  ideas/prefs/private facts to `ai-docs`, and exempts ephemeral folders (git worktrees).
  `scripts/check-tool-paths.sh` v1 blocks non-pointer `.claude/*` (except `.claude/worktrees/*`),
  `.cursor/rules/*`, `.cursorrules`, `.codex/*`, `.gemini/*`, `.windsurf/rules/*`, `.windsurfrules`,
  `.aider.conf.md`, and `.github/copilot-instructions.md` / `.github/instructions/*`.
  `install.sh` extends Check 3 to `.claude/` context dirs, adds Check 2f (`tool-paths` hook), and
  adds Check 7 warning only when per-repo Claude auto-memory files exist.
- **Why:** Owner: *"worktrees is ok. but memories need to go to MEMORY.md... ai-docs serves for
  NOT doing that. to be easy to go through different agents"* and *"lets do option 2... 1: let keep
  it on. 2: yeah ok, lets bump, no problems"*. In a 4-scenario Flash trial against a simulated
  tool prompt, Baseline had no destination for user preferences and blocked `.claude/worktrees/`;
  v15 routed all 4 cleanly. Per-repo Check 7 avoids forcing global settings across non-`ai-docs`
  repos while still surfacing existing memories to migrate.
- **Consequences:** `AGENTS.md` v15 (145L), `check-tool-paths.sh` v1 (12 tests), `install.sh`
  (78 tests); `TODO.md` updated for the repo re-sync.

## ADR-040 — Conclude zero-context read pilot (`core/` only), slim templates, and add fleet sync

- **Date:** 2026-12-06
- **Status:** Accepted (supersedes in part ADR-034's pilot scope and ADR-033's ADR-read trigger)
- **Context:** ADR-034's 5-read pilot reached 7 reads (`6289c5f`..`6fa0b5f`, 2.21M tokens): 3 of
  the first 5 mid-tier reads caught 17 new Blocker/Majors, while the last 3 `flash_lite`/routine
  reads caught 0. Meanwhile `templates/` comments cost 9.4 KB at session start, `install.sh`
  Check 3 duplicated `is_pointer_file()`, and syncing adopted repos stayed manual.
- **Options considered:**
  1. **Compression & housekeeping only.** con: keeps manual per-repo sync and Check 3 duplication.
  2. **`scripts/sync-all.sh` + shared `is_pointer_file()` + slim `templates/` + conclude ADR-034.**
  3. **Option 2 + doc-drift hook & reusable CI.** con: `workflow_call` still blocked (`TODO.md`).
- **Decision:** Option 2, with ADR-034 kept **for `core/` meaning changes only** (mid-tier
  reader, ~5 lines in `AGENTS.local.md`, not promoted to `core/`). Add `scripts/sync-all.sh`
  (reading gitignored `docs/private/repos.txt` from `templates/private/repos.example.txt`), share
  `is_pointer_file()` from `scripts/check-tool-paths.sh` v2 (`AI_DOCS_LIB=1`), trim template
  comments/local docs, and delete completed `TODO.md`/`FUTURE.md` items.
- **Why:** Owner: *"lets do 2, 034 for core only"*. In plain words: the read paid off on `core/`
  rules with a mid-tier reviewer, not on small-tier checks or standalone ADRs; fleet sync and
  lighter session-start templates cut ongoing friction across repos. Template headers shrank
  232L → 161L (9,393B → 5,594B, −40%) with zero rules dropped.
- **Consequences:** `check-tool-paths.sh` v2, `scripts/sync-all.sh` (13 tests), `AGENTS.local.md`
  and `README.md` tightened; `core/` unchanged.

## ADR-041 — Standardize visible, gitignored `scratch/` at the repo root

- **Date:** 2026-12-06
- **Status:** Accepted (extends ADR-037 and ADR-039)
- **Context:** `AGENTS.md` §3 and `DELEGATION.md` allowed temporary scratch without naming a path,
  so agents routed one-off scripts and outputs to `/tmp`, `/private/tmp`, or hidden tool dirs
  (`~/.agent/scratch/`). No hook blocked staged scratch files or added a scratch dir to `.gitignore`.
- **Options considered:**
  1. **Rules-only (`AGENTS.md` + `DELEGATION.md`).** con: scratch files can be staged accidentally.
  2. **Visible `scratch/` rule + auto-gitignore in `install.sh` + `check-tool-paths.sh` guard.**
     pro: visible repo-root folder, auto-ignored everywhere, blocks commits without blocking work.
  3. **Option 2 + auto-delete at session end + `PreToolUse` `/tmp` block.** con: deletes
     unfinished inspection work; breaks ADR-000/ADR-013 and `mktemp` in test suites.
- **Decision:** Option 2 using **`scratch/`** (zero Rails/Docker `tmp/` collisions; matches
  `DELEGATION.md`). `AGENTS.md` v16 §3 and `DELEGATION.md` v9 require temporary scripts/files in
  visible repo-root `scratch/` (delete when done or promote to tests). `install.sh` adds
  `scratch/` alongside `docs/private/` via `ensure_gitignored()` and warns in Check 5 if present
  and unignored. `scripts/check-tool-paths.sh` v3 rejects staged/tracked `scratch/*` while allowing
  untracked files on disk.
- **Why:** Owner: *"Lets now check how to make the agents always code temporary scripts and
  temporary files inside a gitignored folder in the repo, not in /private/ not in hidden folder"*,
  *"option 2 yes. always git ignore that in every repo"*, and *"okay lets do \"scratch\" then"*. In
  a 4-scenario Flash trial, Baseline sent T1–T3 to hidden `~/.agent/scratch/`; the rule routed all
  to `<repo>/scratch/`.
- **Consequences:** `AGENTS.md` v16 (149L), `DELEGATION.md` v9 (97L), `check-tool-paths.sh` v3
  (+3 tests), `install.sh` (+4 `.gitignore`/Check 5 assertions); `TODO.md` updated for re-sync.

## ADR-042 — Adopt ICM conceptual learnings (`docs/ADOPTION.md` and `READ` scoping)

- **Date:** 2026-12-06
- **Status:** Accepted (extends ADR-038 and ADR-040)
- **Context:** `RinDig/icm-architect` (Interpretable Context Methodology, `docs/REFERENCES.md`)
  was reviewed for patterns applicable without adding new templates or numbered-folder pipelines.
  `docs/TODO.md` still lacked a merge guide (`docs/ADOPTION.md`) for existing repos, and
  subagents had no explicit `READ` field to curb full-repo wandering (previous reads hit 746k–941k
  tokens).
- **Options considered:**
  1. **Reference only in `docs/REFERENCES.md`.** con: leaves `docs/ADOPTION.md` open and subagent
     context unscoped.
  2. **Add `REFERENCES.md` entry, `docs/ADOPTION.md` (Restructure + Walk Test), and `READ` scoping
     in `core/DELEGATION.md` v10.** pro: closes the adoption TODO and tightens subagent token
     budgets with zero new templates / con: bumps `DELEGATION.md`.
  3. **Option 2 + opt-in ICM pipeline template.** con: premature template before two repo
     instances exist (ADR-021).
- **Decision:** Option 2. `core/DELEGATION.md` v10 adds an optional `READ` scope line and
  token-discipline rule. `docs/ADOPTION.md` (linked from `README.md`) captures the 4-step
  *Restructure* + *Walk Test* flow for existing repos, closing `docs/TODO.md`'s adoption-guide
  item. Numbered pipeline folders and `.claude/skills/` packaging stay rejected (ADR-000/013).
- **Why:** Owner: *"no other templates, just conceptual learning from it. So option 2?"* In plain
  words: keep the repo's template set lean and adopt only the architectural habits that cut
  migration friction and token waste.
- **Consequences:** `DELEGATION.md` v10 (99L); `docs/ADOPTION.md` created; `docs/TODO.md` re-sync
  updated and adoption-guide item deleted.
