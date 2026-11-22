<!-- ai-docs: v9 — vendored file, do not edit here. Bump on every change to this file. -->
# SESSION-END — the wrap-up pass

Run it whenever the human says the session is ending. Companion to
`AGENTS.md` §2; the four questions below are what that section's "anything worth recording?"
actually means.

**This exists because the general version does not fire.** "Anything worth a `MEMORY.md`
entry?" is a yes/no question whose cheapest honest answer is always *no*, it names one file
out of four, and "task end" has no moment an AI can observe. So: ask four **specific**
questions, each answerable only with a fact, and route each answer to the file that owns it.

Writing nothing is a legitimate outcome. Writing *something* to look thorough is not — every
line added here is a line every future session has to read.

---

## 1. What turned out different from what we assumed? → `docs/MEMORY.md`

Not "what did I learn" — learning how the code works is reading, not surprise. The trigger is
a **contradicted expectation**: the thing a competent developer would have gotten wrong.

- Would `grep` have found it? Then it is not a memory.
- Is it true only on this branch, or only until this PR lands? Not a memory.
- **Before appending, find the entry it overlaps.** Update it, or delete it if now wrong.
  Deleting a wrong entry is required, not optional — a stale memory is worse than none.
- One line, dated, ≤240 chars: `- YYYY-MM-DD — <gotcha>. Why it matters: <consequence>.`

## 2. What did we decide, and what did we reject? → `docs/DESIGN.md`

A decision is recordable when someone could reasonably have chosen otherwise. The rejected
options are the valuable half — they are what stops the same debate next quarter.

- Was a real alternative on the table and turned down? That is an ADR, even a three-line one.
- **Quote the human, then say in plain words what they meant** — their phrasing is often terse,
  and a bare quote leaves the next reader guessing. Did their reasoning differ from the
  recommendation? Record theirs, not yours: that difference is the whole point of the record.
  Did you pick something they left open? Say so, so it is clear whose decision it was.
- Append-only and dated. Next free `ADR-NNN`, ≤40 lines: context / options / decision / why /
  consequences. Superseding an old ADR means marking it `SUPERSEDED by ADR-NNN`, never
  deleting it.

## 3. What is half-done or now blocked? → `docs/TODO.md`

This is the session-continuity file: `AGENTS.md` §3's read order opens it second, and a separate
session log was rejected *because* this section carries that load. If it is stale, the next
session starts blind.

- Anything left mid-flight goes under **Now**, naming a concrete outcome — not an area of
  concern.
- Waiting on a human, a deploy, or another team? **Blocked**, with *blocked on:* what.
- **Delete what got finished.** `git log` is the archive. A checked-off list is not a record,
  it is 30 items of noise against a cap of 30.

## 4. What did we decide *not* to do? → `docs/FUTURE.md`

The idea raised and parked. Cheap to write, and the thing that stops it being re-proposed
every few weeks by whoever reads the same article next.

- One line, with a **`*Why:*`** — an idea with no reason attached gets deleted on sight later.
- Rejected outright, with a reason? *Explicitly rejected*, dated. That is a real answer.

---

## Then

- **Docs change in the same commit as the code they describe.** If code is already committed
  and the doc is not, say so — that is the one thing this pass cannot fix after the fact.
- **Run the cap check** (`scripts/check-doc-caps.sh`). At a cap, the ladder in `AGENTS.md` §4
  applies: summarize harder → move detail to the doc that owns it → split. The cap does not
  move.
- **Run the freshness report** (`scripts/check-freshness.sh`) — advisory: stale means *check
  again*, not *wrong*. Include any stale `MEMORY.md` entries (>180d), overdue `REFERENCES.md`
  checks, lingering `Proposed` ADRs, or past `Review-by: YYYY-MM-DD` lines in the chat report.
- **Flag meaning edits to settled docs** — if this session changed the meaning (not formatting
  or link fixes) of `AGENTS.local.md`, an `Accepted` ADR, or a `concluded` investigation, list it
  in the chat report so the human re-confirms it.
- **Report what you wrote and what you skipped**, per question, in one line each. "Nothing for
  `DESIGN.md` — no alternative was on the table" is a complete and useful answer. Silence is
  not: an untouched file reads the same whether nothing happened or nobody checked.
- **Report what the session cost** — in the chat, not a file. Per model, main agent and
  subagents apart: calls, input, cache read, cache write, output tokens, and dollars at API
  list prices (say their date). Cache writes are priced by TTL (5 minutes and 1 hour differ)
  and cache reads by model, so use each model's own rates. Then the total, the subagents'
  share, duration, cache hit rate, and any headless runs. Claude Code keeps usage in the
  transcript, `~/.claude/projects/<dir>/<session>.jsonl`, subagents under
  `<session>/subagents/`; one message appears there several times, so count each message id
  once. `usage.cache_creation` splits writes into `ephemeral_5m_input_tokens` and
  `ephemeral_1h_input_tokens`. No data, or no current prices? Say so — never estimate.
- **Last, stage and propose the commit** — `git add` the change, run every gate on what is
  staged, then list the staged files and the message and end with
  *"OK to commit — or what should I add or remove?"* Commit on OK (`AGENTS.md` §5); push or
  open a PR only when asked.
