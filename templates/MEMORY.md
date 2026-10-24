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
  it there AND leave one line here pointing to it. This file is read first. Copying the
  explanation across is duplication; a warning plus a pointer is an index.

FORMAT — one line, dated:
  - YYYY-MM-DD — <the gotcha>. Why it matters: <consequence if ignored>.

VERIFY BEFORE TRUSTING — an entry records what was true when it was written. If it names
  a file, flag or command, confirm that still exists before acting on it.

CAP — 240 chars PER ENTRY. No cap on the file: an old project has legitimately
  learned more. If a lesson needs more than one line, it's a decision — DESIGN.md.
LIFECYCLE — entries older than 6 months, on sight: still true → re-date;
  stale → docs/archive/MEMORY.md; wrong → delete. This, not a file cap, is what
  keeps the file from growing without bound.

THE TEST — not "did I learn something" but "would a competent developer reading this
  codebase have predicted it?" If yes, it's discoverable: not memory. If no, the code
  is misleading about itself, and that gap is what's worth recording.

CALIBRATION — the borderline cases, settled:

  WRITE — code contradicts itself:
    - 2026-08-10 — `orders` has no FK to `customers` on purpose; the legacy import
      writes orphan rows. Why it matters: adding the constraint breaks the nightly job.

  WRITE + fuller detail in README — environment traps:
    - 2026-08-10 — Integration tests fail cryptically unless Docker has >=4GB RAM.
      Why it matters: the error points at the DB, not at memory. Setup: README.

  WRITE + full ADR in DESIGN.md — negative results:
    - 2026-08-10 — Async rewrite of the report worker was reverted; the driver
      deadlocks under load. Why it matters: it looks obviously worth doing. See ADR-007.

  WRITE — a repeatedly wrong assumption, even if no single instance was dramatic.
    The pattern is the surprise.

  DON'T WRITE — grep finds it:        - The project uses PostgreSQL.
  DON'T WRITE — a work narration:     - Fixed the rounding bug in invoices.
  DON'T WRITE — true only this week:  - The staging DB is down.
-->

<!-- Entries below, newest last. -->
