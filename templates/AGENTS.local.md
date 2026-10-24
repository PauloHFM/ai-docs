# AGENTS.local.md — repo-specific rules

<!--
Companion to the vendored AGENTS.md. This file is yours to edit; AGENTS.md is not.
On conflict, THIS file wins.
Cap: 150 lines. Commands must be copy-pasteable and actually work.
Delete any section that doesn't apply — do not leave it empty with "N/A".
-->

**Doc set:** all 7 <!-- or: minimal — see Deviations -->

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

## References

<!-- Where to look before asking. When the AI has a doubt it searches these first
     (AGENTS.md §6), and only then raises it. One line each: the source, and what it
     settles — official docs, specs, standards, the domain's authoritative sources,
     internal docs. URLs or repo paths. This repo's own doc set is not listed; the read
     order covers it. Past ~15 lines? Move it to docs/REFERENCES.md, leave a pointer. -->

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

## Boundaries — ask before touching

<!-- Beyond the universal list in AGENTS.md §1. Files, services, or flows that are
     fragile, legacy, compliance-bound, or owned by someone else. -->

## Deviations from the standard doc set

<!-- Which of the 7 files this repo skips, and why. Example:
     - No DESIGN.md — single-purpose script, no decisions worth defending.
-->
