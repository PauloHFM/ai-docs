# CONCEPTS — what the words mean here

<!--
OPT-IN (ai-docs ADR-021), not seeded. Copy into docs/ when the project has its own vocabulary:
a domain, a data model, terms people would otherwise use loosely. Then add this to the
Conventions in AGENTS.local.md, so every session uses these words:
  - **Use the terms in `docs/CONCEPTS.md`.** Read it before naming anything — code, IDs, docs.

ONE MEANING PER TERM. A word used in two senses is two terms, or a defect to fix.
EVERY TERM HAS A HOME — where its meaning was decided: an ADR in DESIGN.md, a spec, a source in
  REFERENCES.md, or "here" when this file settled it. A row and its home disagree? The home
  wins, and the row gets fixed.
"IS NOT" IS THE USEFUL COLUMN — the near-miss a reader would otherwise assume.
NOT DECIDED — a term in use whose meaning is still open says *Not decided* in Means. Never guess.
SOURCES ARE NOT DEFINITIONS — a term from an outside guide enters here only once the project
  adopts it; until then it is something a source says (REFERENCES.md).
VOCABULARY, NOT REASONS — why a term means what it does lives in DESIGN.md.
Link `Home` entries with relative Markdown links `[text](path.md)`; optional `Review-by: YYYY-MM-DD`
triggers a freshness reminder in `scripts/check-freshness.sh`.
Delete any section below that does not apply. No cap yet: the first instances set it (ADR-021).
-->

## The model in one picture

<!-- How the main terms relate, as a small text diagram. -->

## Terms

| Term | Means | Is not | Home |
| --- | --- | --- | --- |
| **<term>** | <one sentence> | <the near-miss> | <ADR-NNN, a REFERENCES entry, or here> |

## Naming conventions

<!-- How names are formed in code, IDs and docs: casing, units as suffixes, keys, versions. -->

## Old name → new name

<!-- Renamed terms, so older docs and code stay readable. -->
