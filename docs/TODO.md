# TODO

<!--
COMMITTED near-term work only. If it's a maybe, it belongs in FUTURE.md.
Cap: 30 open items. Done items are DELETED — git log is the archive.
Every item names a concrete outcome, not an area of concern.
-->

## Now

<!-- Everything below came out of the first real adoption (2026-08-16). -->

- [ ] Finish downstream rollout for adopted repos (listed in `docs/private/ADOPTED.md`, already
      synced locally to `AGENTS.md` v16, `DELEGATION.md` v10, `SESSION-END.md` v10,
      `check-tool-paths.sh` v3, and `scratch/` in `.gitignore` via `scripts/sync-all.sh`): wire the
      missing `tool-paths` (and any `private-names`) hooks, fix `all 7` → `all 8` where flagged,
      run `pre-commit install`, and commit in each repo.
- [ ] Fix `install.sh` Check 7 slug mapping to replace `_` as well as `/` with `-` so
      underscore repo names match `~/.claude/projects/<slug>/memory`.

## Next

- [ ] Re-run `install.sh` against the first adopted repo once the advisories exist — it was
      adopted before them, so confirm they fire on a repo whose problems are already known.
- [ ] Run the `SESSION-END.md` pass for a few real sessions and note what it *missed* — that list is the
      spec for the staleness check in `FUTURE.md` (ADR-011, option 2).
- [ ] Pilot `JOURNEYS.md` in a new repo (ADR-014): write one real instance, then decide —
      promote to the core set with a cap taken from that file, or drop it. Promotion costs
      about three `AGENTS.md` lines; there is room (145/200).
- [ ] Run `install.sh --check` against every adopted repo once there is more than one, and
      decide whether it belongs in each repo's CI or stays a manual sync-time command.
- [ ] Decide whether `AGENTS.local.md` should carry a stack-specific security checklist
      (what to scan, where the threat surface is) rather than one universal guidance line.
- [ ] Confirm English as the doc language, or translate the core file to Portuguese.

## Blocked

- [ ] Make the CI workflow reusable via `workflow_call`, so CI runs ai-docs' cap script rather
      than the repo's own (editable in the same PR) — *blocked on:* the owner choosing how a
      consuming repo reads this **private** repo (make it public / PAT secret / other).
