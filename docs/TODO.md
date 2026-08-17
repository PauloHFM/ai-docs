# TODO

<!--
COMMITTED near-term work only. If it's a maybe, it belongs in FUTURE.md.
Cap: 30 open items. Done items are DELETED — git log is the archive.
Every item names a concrete outcome, not an area of concern.
-->

## Now

<!-- Everything below came out of the first real adoption (2026-08-16). -->

- [ ] Push to a private remote and confirm the `doc caps` workflow runs green on a PR.
- [ ] Re-run `install.sh` against the first adopted repo once the advisories exist — it was adopted before
      them, so confirm all three fire on a repo whose problems are already known.

## Next

- [ ] Get `AGENTS.md` under 200 again — it is at exactly 200/200 after ADR-009, so the next
      genuine rule has nowhere to land. Next cut: §2's guidance list, into `AGENTS.local.md`.
- [ ] Write the adoption guide for a repo that already has docs — `docs/ADOPTION.md`, linked
      from README. The install is 30 seconds; the merge was the whole job, and the standard
      currently covers it in one line ("merge by hand"). Recipe from the first adoption: README splits
      into README + DESIGN + ARCHITECTURE, a plan file splits into TODO + FUTURE, hidden tool
      files become pointers, work artifacts go to `docs/archive/` — moved, never deleted,
      since a repo with no commits has no undo.
- [ ] Add the markdown link check to CI (currently in `FUTURE.md`). Evidence twice now: a dead
      link in this repo's README, then every doc link in an adopted repo's README broken because the
      files had moved to `docs/`. Both were found by reading, which does not scale.
- [ ] Run `install.sh --check` against every adopted repo once there is more than one, and
      decide whether it belongs in each repo's CI or stays a manual sync-time command.
- [ ] Decide whether `AGENTS.local.md` should carry a stack-specific security checklist
      (what to scan, where the threat surface is) rather than one universal guidance line.
- [ ] Confirm English as the doc language, or translate the core file to Portuguese.

## Blocked

- [ ] Make the CI workflow reusable via `workflow_call` — *blocked on:* this repo being
      hosted remotely.
