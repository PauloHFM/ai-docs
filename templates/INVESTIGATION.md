# <The question, as a question>

<!--
OPT-IN (ai-docs ADR-022). One file per question: docs/investigations/YYYY-MM-DD-<topic>.md,
dated the day it started. Copy this file once to docs/investigations/TEMPLATE.md, then copy
that to start each investigation. The cap script checks every name and Status line. Then add
this to the Conventions in AGENTS.local.md:
  - **A trial worth keeping becomes `docs/investigations/YYYY-MM-DD-<topic>.md`**, from its
    `TEMPLATE.md`. Concluded ones are frozen: new evidence goes in a new file that supersedes.

STATUS — the line under the title, exactly one of:
  **Status:** open
  **Status:** concluded YYYY-MM-DD
  **Status:** superseded by YYYY-MM-DD-<topic>.md
FROZEN ONCE CONCLUDED. New evidence goes in a new file that supersedes this one; here only the
  Status line changes. Re-ran it and got the same result? Add one line under Status:
  `Re-checked YYYY-MM-DD: same result.` A different result is a new file.
EVIDENCE, NOT DECISIONS. A conclusion that decides something becomes an ADR in DESIGN.md; a
  gotcha, a MEMORY.md entry; a term, CONCEPTS.md; next work, TODO.md. Say where each went.
EVERY NUMBER CARRIES ITS DENOMINATOR, and every input is pinned, so anyone can check it again.
Optional `Review-by: YYYY-MM-DD` flags when to re-check; optional `docs/investigations/index.md` maps many files.
Run sanctioned queries/commands in `## Reproduce` verbatim — parameterize only, never rewrite.
Delete any section that does not apply.
-->

**Status:** open

## Question and scope

<!-- What is asked, who asked, and what is deliberately left out. -->

## Inputs

<!-- Pinned: data files with hashes, versions or commits, source URLs with the date read. -->

## Method

<!-- What was run, in order. -->

## Results

<!-- Tables and numbers, each with its denominator. -->

## Counterexamples and rejected explanations

<!-- What contradicted the first idea, and each explanation tried and dropped, with why. -->

## What this does not establish

<!-- Claims a reader might draw from the results that the evidence does not support. -->

## Conclusion

<!-- The answer, and where each part went: ADR-NNN, MEMORY.md, CONCEPTS.md, TODO.md. -->

## Reproduce

<!-- The exact commands that produce the results again. -->
