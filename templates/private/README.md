# docs/private/ — yours alone (gitignored)

<!--
OPT-IN (ai-docs ADR-031), not seeded. Copy this folder's files into `docs/private/` in a repo that
uses the standard. Nothing in it is ever committed: `.gitignore` must hold the line `docs/private/`
(`install.sh` warns when the folder exists and is not ignored).
-->

**Here:** what is true for you and means nothing to anyone else who clones the repo. The names of
your other repos, clients and people; local paths, machine facts, accounts; notes you would not
want public if the repo were.

**Not here:** decisions, trade-offs, rejected options, and your reasoning in your own words. They
stay committed — how a project was built is the example. Only the private detail is swapped for a
general phrase ("an adopted repo's handoff prompt").

**`names.txt`** — one name per line, `#` comments. `scripts/check-private-names.sh` fails a commit
whose staged files or message contain any of them, case-insensitively, as plain text. List short
forms too (`projectx` as well as `projectx_service`).

**Limits:** the list lives only on your machine. A fresh clone, a teammate or CI cannot run the
check, and `--no-verify` skips it.
