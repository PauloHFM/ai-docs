# Does each rule, file and reference in ai-docs still earn its place against the 21 sources it cites?

**Status:** concluded 2026-10-24

## Question and scope

Asked by the owner on 2026-10-24: review the repo as an outside consultant against the 21 sources
in `docs/REFERENCES.md`; sort findings into CUT, FIX, IMPROVE, GAP and KEEP; measure what can be
measured. Planning mode (`AGENTS.md` §1): findings and recommendations only. Nothing in `core/`,
`templates/`, `scripts/` or `tests/` was changed.

Left out: the three adopted repos (not opened, so harm there is unmeasured); any claim that a cut
leaves model behaviour unchanged (no agent was run on a changed rule); sources beyond the 21, except
`settings-reference`, which the cited settings page links to.

Ranked by (how much it changes what an AI loads or does in every consuming repo) × (strength of
the evidence). Rows marked **needs a decision** would reverse or reshape an ADR.

## Inputs

- Repo: `main` at `22013a1`, clean tree. `AGENTS.md` v6 (199 of 200 lines), cap script v2.
  Baseline before any work: cap script ok; `tests/test_doc_caps.sh` 20 passed, 0 failed;
  `tests/test_install.sh` 40 passed, 0 failed. `origin/main` is at `09b4084`, 10 commits behind.
- Sources: the 21 URLs in `docs/REFERENCES.md` plus `https://code.claude.com/docs/en/settings-reference`,
  read 2026-10-24. All 21 return 200 with no redirect. The Claude Code pages describe v2.1.277-v2.1.285
  behaviour. The pricing page carries no "last updated" marker, so the read date is its only date.
- Readers: six Haiku-tier subagents (one tier below the main model, `AGENTS.md` §7), 2-5 sources
  each, briefed per `docs/DELEGATION.md` and adapted to read-only work. They saved the page text
  and returned quotes as `Q|` lines.

## Method

1. Read in `AGENTS.md` §3 order, then `core/`, `templates/`, `scripts/`, `install.sh`, `tests/`,
   `README.md`, `docs/`; ran the baseline gates.
2. Treated every subagent report as a claim. A ~50-line script matched each returned quote against
   the page text its author saved: every quote in a final report matched (the misses were the brief's
   template line, "NOT ON PAGE" markers, text from draft messages, and table rows containing `|`).
   Then I re-fetched the 16 pages behind the quotes cited here and matched 34 of 34 myself, and a
   last scan found every quoted span of 20+ characters in this file (56) on a cited page or in a repo file.
   Four of the 21 entry verdicts changed on my reading (Conventional Commits and subagents
   PARTLY→TRUE; Lost in the Middle and memory TRUE→PARTLY).
3. Measured: line and byte counts; shared 9-word runs between files; git history of version
   stamps; `install.sh` on scratch repos (fresh; with a `CLAUDE.md`; synced at an earlier `v6`);
   mutation of each cap in a scratch copy of the cap script; a draft of the `AGENTS.md` cuts applied
   to a scratch copy. The repo was not touched by any of these.

## Results

### Findings, ranked

| # | Category | Where | Evidence | Proposed change | Effort · risk | ADR |
|---|---|---|---|---|---|---|
| 1 | GAP | `install.sh:178-201`; `docs/DESIGN.md:305`; `core/AGENTS.md:96` | "By default, Claude reads AGENTS.md only when you have no CLAUDE.md in your working directory or above it." and "Reading AGENTS.md directly requires Claude Code v2.1.277 or later." ([memory](https://code.claude.com/docs/en/memory)). ADR-013 assumes "the tool loads `AGENTS.md` first". **Measured:** a scratch repo holding `CLAUDE.md` and `CLAUDE.local.md` → `install.sh` prints `nothing to flag`. | Add a Checks advisory: a `CLAUDE.md`, `CLAUDE.local.md` or `.claude/CLAUDE.md` in the target or any parent (not `~/.claude/CLAUDE.md`) means Claude Code skips `AGENTS.md`; print the fix, a `CLAUDE.md` holding only `@AGENTS.md` ("putting an @AGENTS.md import in a CLAUDE.md next to it", same page). Two tests. Do not seed the file. | S · low | ADR-013 (premise). Seeding the pointer instead = **needs a decision**, ADR-012 |
| 2 | GAP | `core/AGENTS.md:5,96-97` | "Not read: AGENTS.local.md, AGENTS.override.md, or anything under a .agents/ directory" ([memory](https://code.claude.com/docs/en/memory)). Codex: "stops adding files once the combined size reaches the limit defined by project_doc_max_bytes (32 KiB by default)" and loads one file per directory, so `AGENTS.local.md` cannot sit beside `AGENTS.md` ([Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md)). This session: the harness injected `AGENTS.md` only; `AGENTS.local.md`, `TODO.md`, `MEMORY.md` were read because lines 5 and 96 say so. (Paraphrase, not a quote: the memory page says `@path` imports written inside an `AGENTS.md` are expanded.) | Trial on a scratch repo (`/memory` lists what loaded): `@AGENTS.local.md` on line 5; if a missing import is harmless, `@docs/TODO.md @docs/MEMORY.md` on line 96. Adopt only if Claude Code loads them and other tools ignore the lines harmlessly; otherwise keep the prose. | S · medium (core file; missing-import behaviour untested) | **needs a decision** — ADR-013 ("§3's read order is the whole procedure"), ADR-001 |
| 3 | GAP | `core/AGENTS.md:56,162-168`; `templates/.pre-commit-config.yaml` | "Unlike CLAUDE.md instructions which are advisory, hooks are deterministic and guarantee the action happens." ([best practices](https://code.claude.com/docs/en/best-practices)). `AGENTS.md:56` asks "Can a rule be a test, lint rule, validator or hook? Then make it one". Two of §5's rules are decidable from the message text (Conventional Commits subject; no `Co-Authored-By` / "Generated with"). ADR-015 enforces attribution only through the owner's user settings. "pre-commit install will install hooks from default_install_hook_types if --hook-type is not specified on the command line." ([pre-commit](https://pre-commit.com/)). | Vendor `scripts/check-commit-msg.sh` (~12 lines: the §5 subject regex; reject the two attribution patterns) as a `commit-msg` hook in the template config; add `pre-commit install --hook-type commit-msg` to install.sh's Next steps; tests. | M · low (one more vendored file) | ADR-012, 015, 018 — extends, reverses none |
| 4 | FIX | `core/AGENTS.md:1`; `core/SESSION-END.md:1`; `scripts/check-doc-caps.sh:2`; `install.sh:63-70`; `docs/DESIGN.md:290,309,423,450,554` | Line 1: "Bump on every change to this file." **Measured:** 8 of 13 content changes to vendored files shipped without a bump (AGENTS.md 4 of 6, SESSION-END 3 of 4, cap script 1 of 3); `core/AGENTS.md` exists in 4 byte-different versions that all say `v6`. A scratch repo synced at the first `v6` gets from `--check`: `MODIFIED at v6. A sync would overwrite this; diff it first.` — the same text a really hand-edited file gets. Five ADR Consequences call the practice "unreleased". | A: make the stated rule a check (pre-commit/CI: a vendored file differs from HEAD but its stamp does not → fail) plus a test. B: keep "unreleased", define it on line 1, and make `--check` say "differs from source" without claiming stale or modified. Recommend A. | S · low | **needs a decision** — ADR-012, 013, 017, 018, 022 (record the practice) |
| 5 | CUT | `core/AGENTS.md:58,59,93-95,147-156,181`; `templates/MEMORY.md:5` | "For each line, ask: "Would removing this cause Claude to make mistakes?" If not, cut it." ([best practices](https://code.claude.com/docs/en/best-practices)). Stated twice or more: docs "in the same commit" (58, 102); the human's OK (59, 162-163); report what was skipped (26, 62-63, 181); no tool-local memory (7-9, 93-95); the MEMORY write rules (147-156), which ADR-009 says "live only in the file's own header" and which `templates/MEMORY.md:5` sends back to "AGENTS.md §4" — a loop. **Measured on a scratch draft** (6 edits, no rule dropped): 199 → 187 lines; 10,727 → 9,905 bytes; 9-word runs shared with other core/MEMORY/README files 38 → 16 (of 1,680 → 1,546). | Apply the draft; reword `templates/MEMORY.md:5` to say the full rules are in that header. That gives the headroom `docs/TODO.md:28` wants without moving §2's list. Also trim bold on explanatory phrases: 46 of 199 lines carry bold, and "If you emphasize many lines, none of them stands out." (same page). | S · low | ADR-009 (restores it); ADR-003 ladder step 1. Core file: owner's OK |
| 6 | GAP | `core/AGENTS.md:93`; `docs/DESIGN.md:366-370` | "Each project gets its own memory directory at ~/.claude/projects/<project>/memory/." ([memory](https://code.claude.com/docs/en/memory)). `autoMemoryEnabled` defaults to `true`; when `false`, "Claude doesn't read from or write to the auto memory directory" ([settings-reference](https://code.claude.com/docs/en/settings-reference)). §3 forbids tool-local memory and nothing turns the tool's off: this session's harness told me to use that directory and I followed `AGENTS.md` instead — the rule held by the model's choice, not a setting. ADR-015 sets the precedent ("it is set in code too"), yet the `attribution` snippet it relies on is recorded nowhere in the repo. | README "Machine settings" block (user settings, not repo files): `autoMemoryEnabled: false` and `attribution` (`false` on v2.1.281+: "object with commit and pr strings and a sessionUrl Boolean, or false to hide all attribution", same reference). One home for both. | XS · none | ADR-000, ADR-015 |
| 7 | FIX | `docs/REFERENCES.md:22-23,32-36,45-50,57-58`; `:62-65` | 1 of 21 summaries is false and 6 are partly true (table below). The settings entry names `attribution` and `cleanupPeriodDays`; neither occurs on the cited page (0 hits; 30 and 5 on `settings-reference`). The Cursor page never mentions `.cursorrules` (0 hits). ADR-020 records "every URL checked and listed where it lands after redirects" — resolution, not content. MADR and Diátaxis are cited nowhere else in the repo. | Reword the 7 one-liners; point the settings entry at `settings-reference`; say in the Copilot, Codex and Cursor entries that they read `AGENTS.md` natively; drop MADR and Diátaxis or tie them to a rule. | XS · none | ADR-020 |
| 8 | FIX | `core/SESSION-END.md:75-81` | The bullet asks for one "cache write" figure at list prices. [Pricing](https://platform.claude.com/docs/en/about-claude/pricing): `1-hour cache write` costs "2x base input price", `5-minute cache write` "1.25x base input price"; cache read is "0.1x base input price (0.025x on Claude Fable 5.1 and Claude Mythos 5.1; 0.05x on Claude Opus 5.5 and Claude Sonnet 5.5)". Transcript usage records the split (`ephemeral_5m_input_tokens`, `ephemeral_1h_input_tokens`); in this session the main agent wrote 679,844 tokens at 1 hour and none at 5 minutes, while the six subagents wrote 616,070 at 5 minutes and none at 1 hour. One flat 1.25x rate understates the main agent's writes by 37.5%; one flat 2x overstates the subagents'. | Add to the bullet: split cache writes by TTL (name the two fields) and use each model's own cache-read rate. | XS · none | ADR-016 |
| 9 | IMPROVE | `core/AGENTS.md:103-104`; `templates/DESIGN.md:6`; `docs/DESIGN.md:343-375,359` | "If a decision is reversed, we will keep the old one around, but mark it as superseded." ([Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)); MADR's status field takes "superseded by ADR-0123" in place ([MADR](https://adr.github.io/madr/)). The repo says move it to `docs/archive/`; no ADR has ever been moved there (the folder is empty), and ADR-015, partly superseded, still reads "The AI commits once the gates pass" (359) against §5. Nine ADRs in two days; ADR-018 reversed 015's commit rule after three commits, ADR-020 moved 017's home the same day. §3 sends the AI to `DESIGN.md` "before reversing one". | Replace "move to archive" with "mark in place": first line `Superseded in part by ADR-NNN: <which sentence>`. Use `Status: Proposed` for an AI pick the owner has not confirmed (the cause of 017 → 020). | S · low | None reversed: no ADR records the archive rule; touches §3 |
| 10 | IMPROVE | `tests/test_doc_caps.sh:37-111`; `scripts/check-doc-caps.sh:16-23`; `core/AGENTS.md:113-124` | **Measured** by mutation in a scratch copy: set each line cap to 99999 → the suite stays green for `AGENTS.md:200`, `docs/SESSION-END.md:150` and `docs/ARCHITECTURE.md:300` (3 of 6 survive). The script enforces SESSION-END's 150; the §4 table does not list it. | Three test cases (~6 lines) and one test that reads the §4 table and compares it with the script's caps — a §2 "make it a test" case. | XS · none | ADR-002, 008 |
| 11 | CUT | `templates/AGENTS.local.md:44-59`; `templates/MEMORY.md:29-56` | A fresh install opens each session with 17,075 bytes (≈4.3k tokens at 4 bytes per token, approximate) before any repo content; 105 of 164 lines in the `AGENTS.local.md`, `TODO.md` and `MEMORY.md` templates sit inside `<!-- -->`. "Block-level HTML comments (<!-- maintainer notes -->) in CLAUDE.md files are stripped before the content is injected into Claude's context." ([memory](https://code.claude.com/docs/en/memory)); these three are read with the Read tool, so the comments cost context every session. 16 lines (1,000 B) tell each repo about three opt-in docs it may not have; 28 lines (1,418 B) of MEMORY's "THE TEST" and "CALIBRATION" are absent from this repo's own `docs/MEMORY.md`, which works. | Ship the 26-line header this repo already uses; move each opt-in trigger into its own template's header (`templates/CONCEPTS.md:4-6` already tells the reader to move the trigger out of that comment). ≈ −44 lines, −2.4 KB per repo per session. | S · low | **needs a decision** — ADR-021, 022 (they put the triggers in the `AGENTS.local.md` template), ADR-014 |
| 12 | FIX | `AGENTS.local.md:3`; `core/AGENTS.md:21,89,182`; `templates/examples/AGENTS.local.python.md:6`; `docs/TODO.md:13,36,47-49`; `docs/FUTURE.md:17-20`; `core/SESSION-END.md:45`; `scripts/check-doc-caps.sh:67` | Each checked by `ls`/`grep`: "6 of 8" — 7 of 8 files exist; "These 8" over a 9-row table (79-87); example says "all 7"; TODO says the link check is "currently in `FUTURE.md`" — 0 hits there; FUTURE says "local-only", TODO says pushed to `origin` (which is 10 commits behind), and one item sits in both; TODO Now holds 4 items (template: 1-3); vendored text cites ai-docs-only ADR numbers (`ADR-010`, `ADR-022`) that mean something else downstream; §1 "trial on real data" vs §6 "Never use production data". | Fix each in place (~10 one-line edits); the two vendored ones need a stamp bump (row 4). | XS · none | — |
| 13 | IMPROVE | `templates/pointer.md:3`; `install.sh:186-201` | "A plain .md file in .cursor/rules is ignored by the rules system because it has no frontmatter" ([Cursor](https://cursor.com/docs/rules)) — yet `pointer.md:3` says to copy the pointer to `.cursor/rules/*.md`. Cursor, Copilot and Codex read `AGENTS.md` themselves: "Cursor supports AGENTS.md in the project root and subdirectories."; "You can create one or more AGENTS.md files, stored anywhere within the repository." ([Copilot](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions)); "Codex reads AGENTS.md files before doing any work." ([Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md)). | Drop `.cursor/rules/*.md` from the pointer; make the advisory say that these tools read `AGENTS.md`, so the context moves into the doc set and the file is deleted; keep the pointer for tools not checked (aider, Windsurf). | XS · low | ADR-000 |
| 14 | IMPROVE | `core/DELEGATION.md:20,42-69`; `core/AGENTS.md:189` | §7 says spawn "for genuine fan-out: broad searches"; DELEGATION §1 says not to delegate "whole-tree sweeps", and its brief (FILES / CHANGE / ACCEPT = a command that exits 0) is built for edits. This review needed six read-only briefs written from scratch. What made the reports checkable was asking for one line per quote (question id, exact quote, heading) plus the saved page path: one ~50-line script then matched every quote. | Add a research variant to DELEGATION.md (~6 lines; 118 of 150 used): return exact quotes with the file they came from, so "Whatever an agent hands back is a claim" (§7) can be tested. | S · low | ADR-007, 019 |

### The 21 summaries in `docs/REFERENCES.md`, checked against their pages

14 true, 6 partly true, 1 false.

| Line | Source | Verdict | What the page says |
|---|---|---|---|
| 22-23 | Documenting Architecture Decisions | PARTLY | Title, Context, Decision, Status, Consequences. No options, no date. Keeps superseded records in place (row 9). |
| 32-34 | Context Rot | PARTLY | Not "performance drops": "models do not use their context uniformly; instead, their performance grows increasingly unreliable as input length grows." ([Chroma](https://www.trychroma.com/research/context-rot)). Retrieval-style tasks on 2025 models. |
| 35-36 | Lost in the Middle | PARTLY | Hedged, not "best / worst": "performance is often highest when relevant information occurs at the beginning or end of the input context, and significantly degrades when models must access relevant information in the middle of long contexts" ([arXiv](https://arxiv.org/abs/2307.03172)). Multi-document QA and key-value retrieval, 2023. |
| 45-46 | Claude Code: memory | PARTLY | True, but omits what matters here: when `AGENTS.md` loads (row 1), `AGENTS.local.md` "Not read" (row 2), auto memory (row 6). |
| 47-48 | Copilot | PARTLY | Covers `.github/copilot-instructions.md`; the page also lists `AGENTS.md` and a root `CLAUDE.md` or `GEMINI.md`. |
| 49 | Cursor | PARTLY | `.cursor/rules` yes; `.cursorrules` and "deprecated" are not on the page. |
| 57-58 | Claude Code settings | FALSE | The two keys live on `settings-reference`, not this page. |

True: Conventional Commits (only `feat` and `fix` are in the spec; the other types in §5 are convention); agents.md; pre-commit; pricing (no "last updated" marker; rates vary by cache TTL and model, row 8); Effective context engineering ("minimal does not necessarily mean short"); Claude Code best practices; Codex; Building effective agents ("Much of the tooling landscape described in this post has changed since December 2024."); Claude Code subagents; MADR; Diátaxis; ShellCheck; yamllint; gitleaks (its README: "Gitleaks is feature complete." — security patches only; the repo pins `v8.21.2` at `.pre-commit-config.yaml:40` and `templates/.pre-commit-config.yaml:43`, the README example `rev: v8.24.2`).

### Measurements, before and after

| Measure | Before | After (scratch draft) | Denominator |
|---|---|---|---|
| `core/AGENTS.md` lines | 199 | 187 | cap 200 |
| `core/AGENTS.md` bytes | 10,727 | 9,905 | — |
| 9-word runs shared with other core/MEMORY/README files | 38 | 16 | 1,680 → 1,546 runs in AGENTS.md |
| Fresh-install session-start read (4 files) | 17,075 B, 363 lines | −2,418 B, −44 lines if row 11 is applied | bytes ÷ 4 ≈ tokens |
| Cap-script mutations caught by the suite | 3 of 6 | — | 6 line caps |
| Vendored-file changes shipped with a version bump | 5 of 13 | — | 13 content changes since first stamp |

### Kept, and why (so the next cleanup leaves them)

- **200-line cap on `AGENTS.md`** — "target under 200 lines per CLAUDE.md file. Longer files consume more context and reduce adherence." ([memory](https://code.claude.com/docs/en/memory)). The only cap with a source; 150, 200 (README) and 300 are judgement.
- **Attention versus rot, and "the cap does not move"** (ADR-002, 003) — "If your CLAUDE.md is too long, Claude ignores half of it because important rules get lost in the noise." and "Treat CLAUDE.md like code: review it when things go wrong, prune it regularly, and test changes by observing whether Claude's behavior actually shifts." ([best practices](https://code.claude.com/docs/en/best-practices)).
- **One visible instruction file, no tool files** (ADR-000, 012) — Cursor, Copilot and Codex read `AGENTS.md` natively (row 13). Only Claude Code has conditions (row 1): keep the decision, add the advisory.
- **Cap the unit, not the file, for MEMORY and DESIGN** (ADR-004) — "minimal does not necessarily mean short" ([Anthropic](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)): length is a proxy.
- **§2 "Can a rule be a test, lint rule, validator or hook?"** — the hooks quote above; rows 3, 4 and 10 are three more cases.
- **`SESSION-END.md`'s four named questions, each routed to one file** (ADR-011; MEMORY 2026-09-12): a vague prompt does not fire.
- **`install.sh` Checks and `--check`'s stale versus MODIFIED split** — fix the stamps (row 4), keep the idea; also the test that opt-in templates are not seeded.
- **Investigations: dated names, Status line, freeze, cap-script check with five tests** (ADR-022).
- **"A listed source is where to look, not ground truth"** — 7 of 21 summaries were off; the caution earns its place.
- **"Whatever an agent hands back is a claim"** (§7) — four of 21 verdicts changed when checked.

## Counterexamples and rejected explanations

- **First estimate: ~21 lines cuttable from `AGENTS.md`.** The scratch draft removes 12 (199 → 187). The rest was restatement I could not remove without losing a rule. Reported: 12.
- **Idea: Context Rot and Lost in the Middle justify the caps.** Rejected. Both test retrieval, not instruction following; neither page mentions instruction length. The sources that speak to instruction files are the best-practices and memory pages.
- **The task text said the investigations line sits commented-out in `AGENTS.local.md`.** It does not: this repo's file never had it; the comment is in the template (`templates/AGENTS.local.md:55-59`). I added the active bullet to `AGENTS.local.md` using the template's wording.
- **Idea: stamp collisions are only theoretical.** Partly right: `docs/TODO.md:20` lists the re-sync to `v6` as still to do. But a repo synced at any earlier `v6` commit gets the wrong `--check` message today (scratch demo). Harm in the adopted repos is not measured.
- **ADR-007's premise, "Claude Code discovers subagents only in `.claude/agents/`".** The subagents page says "Project subagents are discovered by walking up from the current working directory" and lists a user directory, a session-only `--agents` flag, plugins and managed settings. The decision stands (options 1 and 2 still use `.claude/`, option 3 still needs no file), so it is not a row.
- **Subagent verdicts I overruled.** Conventional Commits and subagents were marked PARTLY because the page lacks things the entry never claimed; Lost in the Middle and memory were marked TRUE though the summary overstates or omits what matters here.

## What this does not establish

- That any cut leaves model behaviour unchanged. `AGENTS.md` §1 asks for trials on real data; what was measured is size and duplication, not behaviour.
- Anything about tools other than Claude Code beyond "reads `AGENTS.md`": aider and Windsurf, named in `install.sh:186-187`, were not checked. The Claude Code pages describe v2.1.277-v2.1.285; older versions differ.
- Whether the three adopted repos have a shadowing `CLAUDE.md` or a mid-`v6` stamp. They were not opened.
- Token figures: bytes ÷ 4, not a tokenizer.
- "NOT ON PAGE" means a grep of the page text found nothing, not proof of absence.

## Conclusion

Most of the standard holds against its sources: 14 of 21 summaries are true, the 200-line cap matches Anthropic's stated target, and one visible instruction file plus rules-as-checks is what the sources recommend. The weaknesses sit where the sources document how the tool actually behaves: what gets loaded (rows 1, 2, 6), rules that are still prose though a check is possible (3, 4, 10), and duplication that costs attention every session (5, 11).

Decided 2026-10-24, after this report was committed: the owner took the recommended option for every row ("commit and do all the recommendations you did there", then "Lets do everything"). Row 1 → ADR-024. Row 2, after a headless trial, import `AGENTS.local.md` only → ADR-028. Row 3 → ADR-026. Row 4 → ADR-025. Row 5 → ADR-027. Row 6 → a README block. Row 7 → the `REFERENCES.md` one-liners, with Diátaxis dropped. Row 8 → `SESSION-END.md` v7. Row 9 → ADR-029. Row 10 → `tests/test_doc_caps.sh`: all 6 caps are now caught, from 3 of 6. Row 11 → ADR-030. Row 12 → fixed in place. Row 13 → `pointer.md` and the installer advice. Row 14 → `DELEGATION.md` v5. The `MEMORY.md` entry for row 1 was written. Left for later at the owner's request: re-syncing the adopted repos and checking them for a shadowing `CLAUDE.md` (`TODO.md`). `CONCEPTS.md`: nothing.

## Reproduce

```bash
git rev-parse --short HEAD                                   # 22013a1
scripts/check-doc-caps.sh; tests/test_doc_caps.sh; tests/test_install.sh
wc -l core/AGENTS.md; wc -c core/AGENTS.md                   # 199, 10727

# row 4: stamp versus content, per commit
for c in $(git log --reverse --format=%h -- core/AGENTS.md); do
  echo "$c $(git show $c:core/AGENTS.md | head -1 | sed -n 's/.*ai-docs: \([^ ]*\).*/\1/p') $(git show $c:core/AGENTS.md | shasum | cut -c1-8)"; done
r=$(mktemp -d); git -C "$r" init -q; ./install.sh "$r" >/dev/null
git show 9a3c048:core/AGENTS.md > "$r/AGENTS.md"; ./install.sh "$r" --check   # MODIFIED at v6

# row 1: a CLAUDE.md in the target is not flagged
c=$(mktemp -d); git -C "$c" init -q; echo x > "$c/CLAUDE.md"; ./install.sh "$c" | sed -n '/^Checks:/,/^Next:/p'

# row 10: copy scripts/ and tests/ to a scratch dir, change one cap to 99999, run tests/test_doc_caps.sh

# row 7: keys on the cited page versus the reference page
curl -sL https://code.claude.com/docs/en/settings.md | grep -c attribution            # 0
curl -sL https://code.claude.com/docs/en/settings-reference.md | grep -c attribution  # 30
curl -sL https://cursor.com/docs/rules.md | grep -c -i cursorrules                    # 0

# any quote: fetch the page, strip markdown, search
curl -sL <url>[.md] | tr -s ' \n' ' ' | tr -d '*`' | grep -F "<quote>"
```

The draft `AGENTS.md`, the quote matcher and the saved page text lived in the session's scratch
directory and were not kept; rows 5 and 11 name every edit, and the quote check is the last command above.
