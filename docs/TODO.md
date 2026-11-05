# TODO

<!--
COMMITTED near-term work only. If it's a maybe, it belongs in FUTURE.md.
Cap: 30 open items. Done items are DELETED — git log is the archive.
Every item names a concrete outcome, not an area of concern.
-->

## Now

<!-- Everything below came out of the first real adoption (2026-08-16). -->

- [ ] Open one PR to see the `doc caps` stamp step (ADR-025) run: it is PR-only, so it has never
      run. `main` itself is green since the 2026-10-25 push.
- [ ] Re-sync every adopted repo (the list is in `docs/private/ADOPTED.md`): `AGENTS.md` v11,
      `SESSION-END.md` v7, `DELEGATION.md` v7, cap script v4, `check-commit-msg.sh` v2,
      `check-private-names.sh` v1. The re-run seeds `docs/REFERENCES.md` (fill its *This repo*
      part, ADR-020); where it warns of
      a missing commit-msg hook, add it (ADR-026) and run `pre-commit install` again; where it
      warns of a `CLAUDE.md`, fix it (ADR-024). Check each repo for a shadowing `CLAUDE.md` first.

## Next

- [ ] At five zero-context reads after `d04a074` (`git log --grep 'Zero-context read:'`, not
      counting `not run` or `skipped`), put ADR-034's review to the owner: the new findings in
      those commit bodies, then promote, delete, or five more.
- [ ] Make `check-private-names.sh` find `docs/private/names.txt` from a worktree too (the main
      checkout sits beside `git rev-parse --git-common-dir`); today it passes there unchecked
      (`MEMORY.md`, 2026-11-05). Test first: it is a vendored gate.

- [ ] Re-run `install.sh` against the first adopted repo once the advisories exist — it was
      adopted before them, so confirm they fire on a repo whose problems are already known.
- [ ] Run the `SESSION-END.md` pass for a few real sessions and note what it *missed* — that list is the
      spec for the staleness check in `FUTURE.md` (ADR-011, option 2).
- [ ] Pilot `JOURNEYS.md` in a new repo (ADR-014): write one real instance, then decide —
      promote to the core set with a cap taken from that file, or drop it. Promotion costs
      about three `AGENTS.md` lines; there is room (190/200).
- [ ] Write the adoption guide for a repo that already has docs — `docs/ADOPTION.md`, linked
      from README. The install is 30 seconds; the merge was the whole job, and the standard
      currently covers it in one line ("merge by hand"). Recipe from the first adoption: README splits
      into README + DESIGN + ARCHITECTURE, a plan file splits into TODO + FUTURE, hidden tool
      files become pointers, work artifacts go to `docs/archive/` — moved, never deleted,
      since a repo with no commits has no undo.
- [ ] Add the markdown link check to CI. Evidence twice now: a dead
      link in this repo's README, then every doc link in an adopted repo's README broken because the
      files had moved to `docs/`. Both were found by reading, which does not scale. Start from EGM's
      test (`REFERENCES.md`), in bash with its own suite; a port flagged the 7 `templates/README.md`
      links, which resolve only once installed, so templates need checking at their install path.
- [ ] Run `install.sh --check` against every adopted repo once there is more than one, and
      decide whether it belongs in each repo's CI or stays a manual sync-time command.
- [ ] Decide whether `AGENTS.local.md` should carry a stack-specific security checklist
      (what to scan, where the threat surface is) rather than one universal guidance line.
- [ ] Confirm English as the doc language, or translate the core file to Portuguese.

## Blocked

- [ ] Make the CI workflow reusable via `workflow_call`, so CI runs ai-docs' cap script rather
      than the repo's own (editable in the same PR) — *blocked on:* the owner choosing how a
      consuming repo reads this **private** repo (make it public / PAT secret / other).
