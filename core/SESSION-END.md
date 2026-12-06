<!-- ai-docs: v10 — vendored file, do not edit here. Bump on every change to this file. -->
# SESSION-END — the wrap-up pass

Run whenever the human says the session is ending. Companion to `AGENTS.md` §2: ask four specific
questions and route each answer to its owning doc. Writing nothing is valid; writing filler is not.

## 1. What turned out different from what we assumed? → `docs/MEMORY.md`

Trigger is a **contradicted expectation** (not reading how code works) — what a competent
developer would have gotten wrong. Read `docs/MEMORY.md`'s header for rules (one line, dated,
≤240 chars, deduplicate/delete stale entries, never write grep-able or branch-scoped facts).

## 2. What did we decide, and what did we reject? → `docs/DESIGN.md`

Record decisions where someone could reasonably have chosen otherwise (rejected options stop next
quarter's re-debate). **Quote the human, then say in plain words what they meant**; record their
reasoning if it differed from yours, and flag choices you made that they left open. Append-only,
dated `ADR-NNN`, ≤40 lines (context / options / decision / why / consequences); mark superseded in
place (`SUPERSEDED by ADR-NNN`).

## 3. What is half-done or now blocked? → `docs/TODO.md`

The session-continuity file read second at session start. Half-done work goes under **Now**
(concrete outcome, not an area of concern); waiting work under **Blocked** (*blocked on:* what).
**Delete finished items** (`git log` is the archive).

## 4. What did we decide *not* to do? → `docs/FUTURE.md`

Parked ideas need a **`*Why:*`**; outright rejections go dated under *Explicitly rejected*.

---

## Then

- **Same-commit check (`AGENTS.md` §3):** if code was committed without its doc update, say so.
- **Cap check:** run `scripts/check-doc-caps.sh` (at a cap, follow `AGENTS.md` §4's ladder).
- **Freshness check:** run `scripts/check-freshness.sh` (advisory); include stale `MEMORY.md`
  (>180d), overdue `REFERENCES.md`, `Proposed` ADRs, or past `Review-by:` lines in chat.
- **Flag meaning edits to settled docs:** list any meaning change (not formatting/link fixes) to
  `AGENTS.local.md`, an `Accepted` ADR, or a `concluded` investigation for re-confirmation.
- **Delegation check:** list any multi-file research or non-trivial edit done inline, and which
  `AGENTS.md` §7 exception applied (or note it should have been delegated).
- **Report per question:** state what you wrote and what you skipped in one line each.
- **Report session cost** in chat (not a file): per model, main agent and subagents apart — calls,
  input, cache read, cache write, output tokens, and dollars at API list prices (state price date;
  split 5m and 1h cache writes, and use each model's cache-read rate). Then total, subagent share,
  duration, cache hit rate, and headless runs. Claude Code transcripts live in
  `~/.claude/projects/<dir>/<session>.jsonl` (`<session>/subagents/`); deduplicate repeated message
  ids, and split `usage.cache_creation` into `ephemeral_5m_input_tokens` and
  `ephemeral_1h_input_tokens`. No data or prices? Say so — never estimate.
- **Last, stage and propose the commit** per `AGENTS.md` §5.
