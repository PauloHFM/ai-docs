# REFERENCES — where to look first

<!-- Authoring rules: templates/REFERENCES.md. On a doubt, search here first (AGENTS.md §6).
     One line per source: what it is, and what it settles here. Cap: 50 entries. -->

Links checked: 2026-10-24

## Lookup order

1. This list, top to bottom.
2. Primary sources on the wider web — official docs, specs, release notes, source code. Note
   the date read.
3. Still unresolved? Say so, naming what you checked and what conflicts, then ask.

A listed source is where to look, not ground truth. When sources conflict, investigate rather
than take the first match.

## Shared — the sources every ai-docs repo uses

- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/) — commit format
  (`AGENTS.md` §5). *Caution:* the spec requires only `feat` and `fix`; the other types are convention.
- [agents.md](https://agents.md/) — the open convention `AGENTS.md` follows.
- [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  — Nygard's ADR: title, context, decision, status, consequences; a reversed decision is kept and
  marked superseded. Options considered come from MADR, not from this post.
- [pre-commit](https://pre-commit.com/) — how the gates run: hook config, what `--all-files` sees.
- [Claude API pricing](https://platform.claude.com/docs/en/about-claude/pricing) — list prices for the
  session cost report (`SESSION-END.md`). *Caution:* prices change and the page has no updated-on
  marker, so quote them with the date read; cache writes differ by TTL, cache reads by model.

## Context and attention — why the caps exist (ADR-002)

- [Effective context engineering for AI agents](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)
  — Anthropic: context is a finite attention budget; aim for the smallest set of high-signal tokens.
- [Context Rot](https://www.trychroma.com/research/context-rot) — Chroma, 2025: across 18 models,
  performance grows increasingly unreliable as input length grows, even on simple tasks. *Caution:*
  a vendor's own benchmark of retrieval-style tasks, not instruction following; cite its tasks,
  not one general number.
- [Lost in the Middle](https://arxiv.org/abs/2307.03172) — Liu et al., 2023: performance is often
  highest when the relevant text is at the start or end of the input and degrades in the middle.
  *Caution:* multi-document QA and key-value retrieval, not instruction following.
- [Claude Code best practices](https://code.claude.com/docs/en/best-practices) — "Bloated CLAUDE.md
  files cause Claude to ignore your actual instructions"; give the agent a check it can run.

## Instruction files — the tool paths `install.sh` flags (ADR-000)

- [Codex: AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) — how Codex loads
  `AGENTS.md`: root down to the working directory, one file per directory (so `AGENTS.local.md`
  is not read), 32 KiB combined by default. *Caution:* the page moved once already (from
  developers.openai.com).
- [Claude Code: memory](https://code.claude.com/docs/en/memory) — where `CLAUDE.md` files load from;
  `AGENTS.md` is read only if no `CLAUDE.md` is in or above the working directory, and
  `AGENTS.local.md` is not read; auto memory (ADR-012 dropped our `CLAUDE.md`; ADR-024, ADR-028).
- [GitHub Copilot: repository instructions](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions)
  — `.github/copilot-instructions.md`, path-specific `.instructions.md`, and `AGENTS.md` itself.
- [Cursor: rules](https://cursor.com/docs/rules) — `.cursor/rules` (`.mdc`; a plain `.md` there is
  ignored) and `AGENTS.md` in the root and subdirectories. The page does not mention `.cursorrules`.

## Working with agents

- [Building effective agents](https://www.anthropic.com/research/building-effective-agents) — start
  with the simplest pattern, add agents only when it pays (§7). *Caution:* the page says the
  tooling it describes has changed since December 2024.
- [Claude Code: subagents](https://code.claude.com/docs/en/sub-agents) — per-agent model and tools,
  for the tier rule (§7).
- [Claude Code settings reference](https://code.claude.com/docs/en/settings-reference) — every key
  and its default: `attribution`, `cleanupPeriodDays`, `autoMemoryEnabled`.
- [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) — Google, 2026: a
  deep-context agent drafts, zero-context subagents review the written doc; "a review in the same
  context is not a Goldfish review". `agents/comprehension.md` paraphrases first;
  `agents/synthesizer.md` counts a reviewer that returned nothing as `not run`, never clean;
  `skills/egm-drift-report/` checks docs against code. *Caution:* the workflow is prose the model
  follows, and the evidence it cites is usage, not measured outcomes.
- [Elephants, Goldfish and the New Golden Age of Software Engineering](https://research.google/pubs/elephants-goldfish-and-the-new-golden-age-of-software-engineering/)
  — Rensin, 2026, the essay behind EGM: a fresh session that cannot follow the design doc from the
  doc alone means the doc needs more detail. *Caution:* read from this abstract; the full text on
  Medium returned 403 (2026-11-04).
- [Open Knowledge Format (OKF) v0.3](https://github.com/open-knowledge-format/open-knowledge-format)
  — Google, 2026 (read 2026-11-22): markdown+frontmatter knowledge bundles, trust tiers
  (`generated` vs `verified`), `stale_after`, relative cross-links, `index.md` progressive
  disclosure, and Attested Computations. *Caution:* minor versions before 1.0 allow breaking
  changes; we adopt its principles, not the wire format.
- [ICM Architect (`RinDig/icm-architect`)](https://github.com/RinDig/icm-architect) —
  Interpretable Context Methodology (Van Clief & McDermott; read 2026-12-06): thin routing root,
  explicit per-step input scoping (`READ`), 4-step *Restructure* migration, and zero-context
  *Walk Test*. *Caution:* prose-only (no deterministic gates) and numbered folders suit linear
  pipelines more than code repos; reviewed via web summaries (`api.github.com` returned 403).

## Decision records

- [MADR](https://adr.github.io/madr/) — Markdown ADR templates; "considered options" with pros and
  cons, as our template asks.

## Tooling

- [ShellCheck wiki](https://www.shellcheck.net/wiki/) — what each `SCxxxx` warning means.
- [yamllint](https://yamllint.readthedocs.io/en/stable/) — rule names for `.yamllint`.
- [gitleaks](https://github.com/gitleaks/gitleaks) — the secrets scan: rules and allowlists.
  *Caution:* its README says "Gitleaks is feature complete." (security patches only); we pin
  `v8.21.2`, its README example uses `v8.24.2`.
- [EGM link-integrity test](https://github.com/google/elephant-goldfish-model/blob/main/tests/unit/test_link_integrity.py)
  — a dependency-free relative-link and anchor check: skips code spans, keeps GitHub's one hyphen
  per space. *Caution:* ported and run here, it flags `templates/` links that resolve only once
  installed.
