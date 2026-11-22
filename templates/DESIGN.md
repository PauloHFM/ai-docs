# DESIGN — decision record

<!--
WHY, not what. Append-only, dated, numbered ascending — new ADRs go at the END of
the file. One decision per entry. Cap: 40 lines per ADR, no cap on the file.
Superseding: the old entry stays where it is, marked `SUPERSEDED by ADR-NNN`. Only a sentence
of it superseded? Add a first line under the title: `Superseded in part by ADR-NNN: <which>`.
A pick the owner has not confirmed is `Status: Proposed`, not Accepted.
Never silently rewrite history — the rejected options are the most valuable part.

Write an entry when a choice would be expensive to reverse, or when someone in six
months would reasonably ask "why on earth is it like this?".
Do NOT write an entry for choices the ecosystem already makes for you.

Every entry records the OPTIONS CONSIDERED — a decision without its rejected
alternatives is just an assertion.
Use relative Markdown links `[text](path.md)` for doc cross-references (checked by `scripts/check-links.sh`).
-->

## ADR-001 — <title>

- **Date:** YYYY-MM-DD
- **Status:** Accepted <!-- Proposed | Accepted | Superseded by ADR-NNN -->
- **Context:** <!-- What forced a decision. Constraints, deadline, scale, team. -->
- **Options considered:**
  1. **<option>** — pro: … / con: …
  2. **<option>** — pro: … / con: …
  3. **<option>** — pro: … / con: …
- **Decision:** <!-- What was chosen. -->
- **Why:** <!-- The reasoning — the point of the file. The human's words quoted, then what they mean. -->
- **Consequences:** <!-- What this now costs us, and what it rules out later. -->
