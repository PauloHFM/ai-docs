# FUTURE — automation for ai-docs

Deferred on purpose. The files and the process come first; tooling only pays off once the
rules have survived contact with a few real repos.

## Worth doing eventually

- **Repo registry** — a `repos.txt` listing which projects have adopted this.
  *Why:* without it, "copy to each repo that should get the change" has no definition of
  *each*.

- **Stale-`MEMORY.md`-entry report in CI** — list entries past the 6-month review date.
  *Why:* removing the `MEMORY.md` file cap (ADR-004) left the lifecycle review as the only
  thing bounding growth, and it is honor-system. This is its missing enforcement — a report,
  not a failure, since an old entry may still be true.

- **Doc-freshness hook** — fail when source changed under a watched path but its doc didn't.
  *Why:* the cap check catches bloat; nothing yet catches silent drift. Promoted by ADR-011:
  it is that decision's option 2, and the answer to the wrap-up pass being human-triggered.
  Build it once the manual pass has run enough times to calibrate what "stale" means.
  **Constraint:** must only *fail*, never rewrite docs — auto-rewriting produces noise nobody
  reviews. (Size caps: **done**, `scripts/check-doc-caps.sh`.) EGM's drift report is the
  report-only form (`REFERENCES.md`): run weekly, it lists only differences, and the human picks
  whether the doc or the code changes.

- **Freeze check for concluded investigations** — fail when a file marked `concluded` changes
  beyond its Status or a `Re-checked` line. *Why:* ADR-022 freezes them in prose only; the
  check needs git history, which the cap script does not read today.

## Interesting, unproven

- **Import `TODO.md` and `MEMORY.md` from `AGENTS.md` too** — *why:* it would make the whole
  read order mechanical in Claude Code. Held back because subagents load `AGENTS.md` and would
  carry both files (ADR-028). Revisit if the cost per subagent proves small.

- **Check commit messages, and stamps on pushes to `main`, in CI** — *why:* the commit-msg and
  stamp hooks are skippable with `--no-verify`, and CI compares pull requests only
  (ADR-025, ADR-026). Needs the commit range of a push, which a workflow has to fetch.

- **GitHub template repo** — good for new projects, does nothing for existing ones, and locks
  the process to one host. Revisit only if most new repos start on GitHub.

- **Generating `AGENTS.local.md` commands by inspecting the repo** — read `package.json` /
  `Makefile` / `pyproject.toml` and pre-fill the commands table. Nice, but the table is
  filled once per repo; low payoff.

- **Markers around installer-written content** — what the installer writes into a file humans
  also edit sits between HTML markers, so a re-run replaces only that block. *Why:* the merge was
  the whole job of the first adoption (`TODO.md`); EGM's bootstrap keeps human text this way.

- **PR-size notice** — CI comments, without failing, when a change passes a set size; §6 gains
  the counterweight "do not split one change only to get under it". *Why:* "small, reviewable"
  is prose only; EGM uses 100 non-test lines or 3 core files.

- **A caveat test for §6** — a caveat stays only if it changes a decision the reader makes;
  otherwise drop it, narrow it to what was verified, or move it to the step where that decision
  is made. *Why:* sharper than "cut hedging"; parked by ADR-033, since §6 already points that way.

## Explicitly rejected

- **Generator from a YAML config** (considered 2026-08-10) — *rejected because:* maintaining a
  generator to produce seven markdown files is more machinery than the problem deserves, and
  editing docs would mean editing YAML.

- **Git submodule for `core/`** — *rejected because:* submodules break shallow clones and
  confuse every tool that reads the repo, for a benefit a file copy already provides.
