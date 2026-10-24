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

- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/) — commit format (`AGENTS.md` §5).
- [agents.md](https://agents.md/) — the open convention `AGENTS.md` follows.
- [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
  — the ADR shape `DESIGN.md` uses.
- [pre-commit](https://pre-commit.com/) — how the gates run: hook config, what `--all-files` sees.
- [Claude API pricing](https://platform.claude.com/docs/en/about-claude/pricing) — list prices for the
  session cost report (`SESSION-END.md`). *Caution:* prices change; quote them with the date read.

## Context and attention — why the caps exist (ADR-002)

- [Effective context engineering for AI agents](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)
  — Anthropic: context is a finite attention budget; aim for the smallest set of high-signal tokens.
- [Context Rot](https://www.trychroma.com/research/context-rot) — Chroma, 2025: across 18 models,
  performance drops as input grows, even on simple tasks. *Caution:* a vendor's own benchmark;
  cite its tasks, not one general number.
- [Lost in the Middle](https://arxiv.org/abs/2307.03172) — Liu et al., 2023: a model recalls the start
  and end of a long input best and the middle worst.
- [Claude Code best practices](https://code.claude.com/docs/en/best-practices) — "Bloated CLAUDE.md
  files cause Claude to ignore your actual instructions"; give the agent a check it can run.

## Instruction files — the tool paths `install.sh` flags (ADR-000)

- [Codex: AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) — how Codex loads
  `AGENTS.md`: root down to the working directory, 32 KiB combined by default. *Caution:* the
  page moved once already (from developers.openai.com).
- [Claude Code: memory](https://code.claude.com/docs/en/memory) — where `CLAUDE.md` files load from
  (ADR-012 dropped ours).
- [GitHub Copilot: repository instructions](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions)
  — `.github/copilot-instructions.md`.
- [Cursor: rules](https://cursor.com/docs/rules) — `.cursor/rules` and the deprecated `.cursorrules`.

## Working with agents

- [Building effective agents](https://www.anthropic.com/research/building-effective-agents) — start
  with the simplest pattern, add agents only when it pays (§7).
- [Claude Code: subagents](https://code.claude.com/docs/en/sub-agents) — per-agent model and tools,
  for the tier rule (§7).
- [Claude Code settings](https://code.claude.com/docs/en/settings) — tool config such as `attribution`
  and `cleanupPeriodDays`.

## Decision records and doc structure

- [MADR](https://adr.github.io/madr/) — Markdown ADR templates; "considered options" with pros and
  cons, as our template asks.
- [Diátaxis](https://diataxis.fr/) — four kinds of docs (tutorial, how-to, reference, explanation);
  a test for which file a section belongs in.

## Tooling

- [ShellCheck wiki](https://www.shellcheck.net/wiki/) — what each `SCxxxx` warning means.
- [yamllint](https://yamllint.readthedocs.io/en/stable/) — rule names for `.yamllint`.
- [gitleaks](https://github.com/gitleaks/gitleaks) — the secrets scan: rules and allowlists.
