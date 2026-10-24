# AGENTS.local.md — repo-specific rules

<!--
Companion to the vendored AGENTS.md. This file is yours to edit; AGENTS.md is not.
On conflict, THIS file wins.
Cap: 150 lines. Commands must be copy-pasteable and actually work.
Delete any section that doesn't apply — do not leave it empty with "N/A".
-->

**Doc set:** all 8 <!-- or: minimal — see Deviations -->

## What this is

<!-- 2-3 sentences. What the project does and who uses it. Not a feature list. -->

## Stack

<!-- Language + version, framework, database, queue, deploy target. One line each. -->

## Commands

| Task | Command |
|---|---|
| Install | |
| Run locally | |
| Unit tests | |
| Integration tests | |
| BDD / Gherkin | |
| Lint + format | |
| Type check | |
| Coverage (threshold: %) | |
| Mutation tests (critical modules) | |
| Security scan | |

## Layout

<!-- Only the directories an AI would guess wrong about. Not a full tree. -->

## Conventions specific to this repo

<!-- Deviations from the language's defaults. Import style, error handling, naming, DI
     patterns. If it matches the ecosystem default, don't write it. -->

<!-- PILOT (ai-docs ADR-014). Using docs/JOURNEYS.md? Copy templates/JOURNEYS.md from ai-docs
     into docs/ and move the line below out of this comment. Otherwise delete the comment.
- **Read `docs/JOURNEYS.md` before planning anything a user will see or touch** — every
  option is judged against the journeys it serves or breaks.
-->

<!-- OPT-IN (ai-docs ADR-021). Using docs/CONCEPTS.md? Copy templates/CONCEPTS.md from ai-docs
     into docs/ and move the line below out of this comment. Otherwise delete the comment.
- **Use the terms in `docs/CONCEPTS.md`.** Read it before naming anything — code, IDs, docs.
-->

<!-- OPT-IN (ai-docs ADR-022). Keeping investigations? Copy templates/INVESTIGATION.md from ai-docs
     to docs/investigations/TEMPLATE.md and move the lines below out of this comment.
- **A trial worth keeping becomes `docs/investigations/YYYY-MM-DD-<topic>.md`**, from its
  `TEMPLATE.md`. Concluded ones are frozen: new evidence goes in a new file that supersedes.
-->

## Boundaries — ask before touching

<!-- Beyond the universal list in AGENTS.md §1. Files, services, or flows that are
     fragile, legacy, compliance-bound, or owned by someone else. -->

## Deviations from the standard doc set

<!-- Which of the 8 files this repo skips, and why. Example:
     - No DESIGN.md — single-purpose script, no decisions worth defending.
-->
