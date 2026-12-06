#!/usr/bin/env bash
# Tests for install.sh — the only code here that can destroy a downstream file.
# Run: tests/test_install.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture repo must not inherit them:
# one hook run flipped this repo's core.bare and emptied its real index. tests/test_hygiene.sh guards it.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/install.sh"
TMP="$ROOT/tests/.tmp-install"
pass=0; fail=0

# Anything the installer walks upward from a fixture stops here, so a CLAUDE.md or a git
# repo on the machine running the tests cannot change a result.
export GIT_CEILING_DIRECTORIES="$ROOT/tests"
export CLAUDE_PROJECTS_DIR="$TMP/claude-projects"

setup() { rm -rf "$TMP"; mkdir -p "$TMP/repo"; }

# run <args...> — captures output in $out and exit code in $got
run_install() { out="$(bash "$SCRIPT" "$@" 2>&1)"; got=$?; }

ok()   { printf '\033[32m  ok\033[0m %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '\033[31mFAIL\033[0m %s\n' "$1"; printf '%s\n' "${2:-$out}" | sed 's/^/       /'
         fail=$((fail+1)); }

want_exit() {  # want_exit <name> <expected>
  if [ "$got" -eq "$2" ]; then ok "$1"; else bad "$1 — exit $got, wanted $2"; fi
}
want_out() {   # want_out <name> <substring>
  if grep -q -- "$2" <<<"$out"; then ok "$1"; else bad "$1 — output missing: $2"; fi
}

# --- dry run writes nothing ------------------------------------------------
setup
run_install "$TMP/repo" --dry-run
if [ "$got" -eq 0 ] && [ -z "$(ls -A "$TMP/repo")" ]; then
  ok "--dry-run writes nothing"
else
  bad "--dry-run wrote files or failed" "$(ls -Al "$TMP/repo")"
fi

# --- a real install lands the whole set ------------------------------------
setup
run_install "$TMP/repo"
want_exit "install exits 0" 0
missing=""
for f in AGENTS.md AGENTS.local.md README.md docs/DELEGATION.md docs/DESIGN.md \
         docs/MEMORY.md docs/TODO.md docs/FUTURE.md docs/ARCHITECTURE.md docs/REFERENCES.md \
         docs/SESSION-END.md scripts/check-doc-caps.sh scripts/check-freshness.sh \
         scripts/check-links.sh scripts/check-commit-msg.sh \
         scripts/check-private-names.sh scripts/check-tool-paths.sh \
         .pre-commit-config.yaml .yamllint \
         .github/workflows/doc-caps.yml; do
  [ -e "$TMP/repo/$f" ] || missing="$missing $f"
done
if [ -z "$missing" ]; then ok "install lands the full set"; else bad "missing:$missing"; fi
if [ -x "$TMP/repo/scripts/check-doc-caps.sh" ] \
   && [ -x "$TMP/repo/scripts/check-freshness.sh" ] \
   && [ -x "$TMP/repo/scripts/check-links.sh" ] \
   && [ -x "$TMP/repo/scripts/check-tool-paths.sh" ]; then
  ok "cap, freshness, link, and tool-paths scripts are executable"
else
  bad "one of cap/freshness/link/tool-paths scripts is not executable"
fi
# Claude Code does not load AGENTS.local.md by itself ("Not read"); AGENTS.md has to import it
if grep -q '@AGENTS\.local\.md' "$TMP/repo/AGENTS.md"; then
  ok "installed AGENTS.md imports AGENTS.local.md so Claude Code loads it"
else
  bad "installed AGENTS.md does not import AGENTS.local.md"
fi
if [ -x "$TMP/repo/scripts/check-commit-msg.sh" ]; then
  ok "commit-msg script is executable"
else
  bad "commit-msg script not executable"
fi
if grep -q 'entry: scripts/check-commit-msg.sh' "$TMP/repo/.pre-commit-config.yaml" \
   && grep -q 'entry: scripts/check-links.sh' "$TMP/repo/.pre-commit-config.yaml" \
   && grep -q 'entry: scripts/check-tool-paths.sh' "$TMP/repo/.pre-commit-config.yaml" \
   && grep -q 'default_install_hook_types: \[pre-commit, commit-msg\]' "$TMP/repo/.pre-commit-config.yaml" \
   && grep -q '^default_stages: \[pre-commit\]' "$TMP/repo/.pre-commit-config.yaml"; then
  ok "seeded pre-commit config runs commit-msg, doc-links, and tool-paths, installs hook type, keeps gates off it"
else
  bad "seeded pre-commit config lacks commit-msg, doc-links, or tool-paths hook"
fi
if [ -x "$TMP/repo/scripts/check-private-names.sh" ] \
   && [ "$(grep -c 'entry: scripts/check-private-names.sh' "$TMP/repo/.pre-commit-config.yaml")" -eq 2 ]; then
  ok "private-names script is executable and seeded as a staged-files hook and a commit-msg hook"
else
  bad "private-names script or its two hooks are missing"
fi

# the installed set must pass its own cap, link, and freshness checks — templates included
if ( cd "$TMP/repo" && bash scripts/check-doc-caps.sh >/dev/null 2>&1 \
     && bash scripts/check-links.sh >/dev/null 2>&1 \
     && bash scripts/check-freshness.sh --strict >/dev/null 2>&1 ); then
  ok "freshly installed repo passes cap, link, and freshness checks"
else
  bad "fresh install fails cap, link, or freshness check" \
      "$(cd "$TMP/repo" && { bash scripts/check-doc-caps.sh; bash scripts/check-links.sh; bash scripts/check-freshness.sh --strict; } 2>&1)"
fi

# --- opt-in templates are copied by hand, never seeded (ADR-014, ADR-021, ADR-031) ----
seeded_optin=""
for f in docs/JOURNEYS.md docs/CONCEPTS.md docs/investigations docs/private; do
  [ -e "$TMP/repo/$f" ] && seeded_optin="$seeded_optin $f"
done
if [ -z "$seeded_optin" ]; then
  ok "opt-in templates are not seeded"
else
  bad "install seeded opt-in templates:$seeded_optin"
fi

# --- nothing lands in a tool-specific path (ADR-000, ADR-013) ---------------
if [ -e "$TMP/repo/.claude" ]; then
  bad "install created .claude/" "$(find "$TMP/repo/.claude")"
else
  ok "install writes nothing under .claude/"
fi
# the four questions must be answerable — each names the file its answer goes to
missing=""
for d in MEMORY DESIGN TODO FUTURE; do
  grep -q "docs/$d.md" "$TMP/repo/docs/SESSION-END.md" || missing="$missing $d"
done
if [ -z "$missing" ]; then
  ok "SESSION-END.md routes an answer to all four docs"
else
  bad "SESSION-END.md names no destination for:$missing"
fi

# --- re-run is idempotent and preserves what the repo owns ------------------
printf '\n## my own notes\n' >> "$TMP/repo/AGENTS.local.md"
before="$(cat "$TMP/repo/AGENTS.local.md")"
run_install "$TMP/repo"
want_exit "re-run exits 0" 0
want_out  "re-run reports vendored files already current" "already current"
if [ "$(cat "$TMP/repo/AGENTS.local.md")" = "$before" ]; then
  ok "re-run keeps a seeded file the repo edited"
else
  bad "re-run clobbered AGENTS.local.md"
fi

# --- vendored files are refreshed, not kept --------------------------------
printf 'tampered\n' > "$TMP/repo/AGENTS.md"
run_install "$TMP/repo"
if cmp -s "$ROOT/core/AGENTS.md" "$TMP/repo/AGENTS.md"; then
  ok "a vendored file is refreshed from source"
else
  bad "AGENTS.md was not re-vendored"
fi

# --- --check ---------------------------------------------------------------
run_install "$TMP/repo" --check
want_exit "--check exits 0 when in sync" 0
want_out  "--check reports current" "current"

printf 'local edit\n' >> "$TMP/repo/docs/DELEGATION.md"   # same stamp, different bytes
run_install "$TMP/repo" --check
want_exit "--check exits 1 on a hand-edited vendored file" 1
want_out  "--check names the hand edit as MODIFIED" "MODIFIED"

sed -i.bak '1s/ai-docs: [^ ]*/ai-docs: v0/' "$TMP/repo/docs/DELEGATION.md"
rm -f "$TMP/repo/docs/DELEGATION.md.bak"
run_install "$TMP/repo" --check
want_exit "--check exits 1 on an out-of-date vendored file" 1
want_out  "--check reports it stale, not modified" "stale (v0"

rm -f "$TMP/repo/AGENTS.md"
run_install "$TMP/repo" --check
want_out "--check reports a vendored file that is absent" "not installed"

# the cap script is the likeliest hand edit of all (raise a cap to get a commit through),
# so it must carry a stamp too — unstamped, the edit reads as "stale" and sync eats it
printf '# local edit\n' >> "$TMP/repo/scripts/check-doc-caps.sh"
run_install "$TMP/repo" --check
want_out "--check names a hand-edited cap script as MODIFIED" "check-doc-caps.sh — MODIFIED"

printf '# local edit\n' >> "$TMP/repo/scripts/check-links.sh"
run_install "$TMP/repo" --check
want_out "--check names a hand-edited link script as MODIFIED" "check-links.sh — MODIFIED"

# --check must never write
setup; run_install "$TMP/repo" --check
if [ -z "$(ls -A "$TMP/repo")" ]; then
  ok "--check writes nothing"
else
  bad "--check wrote files" "$(ls -Al "$TMP/repo")"
fi

# --- advisories: the install succeeds, but the standard is not in force -----
# Each of these was found by the first real adoption, where the install printed
# success while the caps, the hooks or ADR-000 were quietly not being enforced.

# Every fixture stays inside this repo. That makes the no-git case unreachable on its
# own — anything under $ROOT has ai-docs as its git root — so GIT_CEILING_DIRECTORIES
# stops git ascending past the fixture instead of putting files somewhere else.
setup
GIT_CEILING_DIRECTORIES="$TMP" run_install "$TMP/repo"
want_out "warns when the target is not a git repo" "not a git repo"

setup; git -C "$TMP" init -q            # git belongs to the PARENT dir
run_install "$TMP/repo"
want_out "warns when the git root is a parent directory" "git root is"
rm -rf "$TMP/.git"

setup; git -C "$TMP/repo" init -q       # its own repo — nothing to flag
run_install "$TMP/repo"
want_out "says nothing when there is nothing to flag" "nothing to flag"

setup; git -C "$TMP/repo" init -q       # existing config without the caps hook
printf 'repos:\n  - repo: local\n    hooks:\n      - id: x\n        entry: echo\n' \
  > "$TMP/repo/.pre-commit-config.yaml"
run_install "$TMP/repo"
want_out "warns when an existing pre-commit config lacks the caps hook" "no doc-caps hook"
want_out "prints the hook snippet to paste" "entry: scripts/check-doc-caps.sh"
if grep -q 'id: x' "$TMP/repo/.pre-commit-config.yaml"; then
  ok "never edits the repo's own pre-commit config"
else
  bad "install modified .pre-commit-config.yaml"
fi

want_out "warns when an existing pre-commit config lacks the commit-msg hook" "no commit-msg hook"
want_out "prints the commit-msg hook snippet to paste" "entry: scripts/check-commit-msg.sh"
want_out "says to add default_stages along with the commit-msg hook" "and default_stages: "
want_out "warns when an existing pre-commit config lacks the doc-links hook" "no doc-links hook"
want_out "prints the doc-links hook snippet to paste" "entry: scripts/check-links.sh"
want_out "warns when an existing pre-commit config lacks the private-names hook (even without docs/private/)" "no private-names hook"
want_out "prints the private-names hook snippet" "entry: scripts/check-private-names.sh"
want_out "warns when an existing pre-commit config lacks the tool-paths hook" "no tool-paths hook"
want_out "prints the tool-paths hook snippet" "entry: scripts/check-tool-paths.sh"

setup; git -C "$TMP/repo" init -q       # commit-msg hook present, default_stages missing
printf 'repos:\n  - repo: local\n    hooks:\n      - id: commit-msg-rules\n        entry: scripts/check-commit-msg.sh\n' \
  > "$TMP/repo/.pre-commit-config.yaml"
run_install "$TMP/repo"
want_out "warns when a config with the commit-msg hook has no default_stages" "has no default_stages"

setup; git -C "$TMP/repo" init -q       # config that already has the hook
run_install "$TMP/repo"
if grep -q "no doc-caps hook\|no commit-msg hook\|no default_stages\|no doc-links hook\|no private-names hook\|no tool-paths hook" <<<"$out"; then
  bad "warned about a seeded config that already has all hooks"
else
  ok "no warning when the seeded config already has all hooks"
fi

setup; git -C "$TMP/repo" init -q       # tool-specific context path
mkdir -p "$TMP/repo/.github"
printf '# hidden context\n' > "$TMP/repo/.github/copilot-instructions.md"
run_install "$TMP/repo"
want_out "flags a tool-specific context file" "tool-specific context path"
want_out "points at the pointer template" "templates/pointer.md"
want_out "says a Copilot file can simply be deleted, as Copilot reads AGENTS.md" \
  "Copilot and Cursor read AGENTS.md themselves"

setup; git -C "$TMP/repo" init -q
printf 'rules\n' > "$TMP/repo/.cursorrules"
run_install "$TMP/repo"
want_out "flags .cursorrules too" "\.cursorrules is a tool-specific"
# the Cursor docs do not mention .cursorrules at all, so nothing is claimed about it
if grep -q "read AGENTS.md themselves" <<<"$out"; then
  bad ".cursorrules was told its tool reads AGENTS.md, which no source establishes"
else
  ok "no claim that .cursorrules can be deleted"
fi

# a path that already holds a pointer is the FIXED state — warning about it every run
# is what trains people to stop reading the checks
setup; git -C "$TMP/repo" init -q
mkdir -p "$TMP/repo/.github"
cp "$ROOT/templates/pointer.md" "$TMP/repo/.github/copilot-instructions.md"
run_install "$TMP/repo"
if grep -q "tool-specific context path" <<<"$out"; then
  bad "warned about a path that already holds the pointer template"
else
  ok "no warning when the tool path already holds a pointer"
fi

setup; git -C "$TMP/repo" init -q      # long file that name-drops AGENTS.md is still context
mkdir -p "$TMP/repo/.github"
{ printf 'See AGENTS.md, but first:\n'; for i in $(seq 1 40); do echo "rule $i"; done; } \
  > "$TMP/repo/.github/copilot-instructions.md"
run_install "$TMP/repo"
want_out "still flags a long file that merely mentions AGENTS.md" "tool-specific context path"

setup; git -C "$TMP/repo" init -q      # a tool DIRECTORY holding only the pointer is fixed
mkdir -p "$TMP/repo/.cursor/rules"
cp "$ROOT/templates/pointer.md" "$TMP/repo/.cursor/rules/ai.md"
run_install "$TMP/repo"
if grep -q "tool-specific context path" <<<"$out"; then
  bad "warned about a tool directory that holds only a pointer"
else
  ok "no warning for a tool directory that holds only a pointer"
fi
printf 'real rule\n' > "$TMP/repo/.cursor/rules/style.md"
run_install "$TMP/repo"
want_out "flags a tool directory with a real context file in it" "\.cursor/rules is a tool-specific"

setup; git -C "$TMP/repo" init -q      # .claude/memory & .claude/plans flagged, .claude/worktrees exempt
mkdir -p "$TMP/repo/.claude/memory" "$TMP/repo/.claude/plans" "$TMP/repo/.claude/worktrees/exp"
printf 'gotcha\n' > "$TMP/repo/.claude/memory/note.md"
printf 'plan\n' > "$TMP/repo/.claude/plans/p.md"
printf 'branch\n' > "$TMP/repo/.claude/worktrees/exp/a.txt"
run_install "$TMP/repo"
want_out "flags .claude/memory context dir" "\.claude/memory is a tool-specific"
want_out "flags .claude/plans context dir" "\.claude/plans is a tool-specific"
if grep -q "\.claude/worktrees" <<<"$out"; then
  bad "Check 3 flagged .claude/worktrees"
else
  ok "Check 3 ignores .claude/worktrees"
fi

# --- a CLAUDE.md in or above the target makes Claude Code skip AGENTS.md ----------
# Claude Code reads AGENTS.md only when no CLAUDE.md or CLAUDE.local.md is in or above the
# working directory (its memory docs), so the install succeeds with the standard switched off.
flagged() { grep -q "skip AGENTS.md" <<<"$out"; }

setup; git -C "$TMP/repo" init -q; printf 'old rules\n' > "$TMP/repo/CLAUDE.md"
run_install "$TMP/repo"
want_out "flags a CLAUDE.md that makes Claude Code skip AGENTS.md" "skip AGENTS.md"
want_out "names the one-line fix" "holds only the line: @AGENTS.md"
if [ "$(cat "$TMP/repo/CLAUDE.md")" = "old rules" ]; then
  ok "never edits the repo's own CLAUDE.md"
else
  bad "install modified CLAUDE.md"
fi

setup; git -C "$TMP/repo" init -q; printf 'mine\n' > "$TMP/repo/CLAUDE.local.md"
run_install "$TMP/repo"
want_out "flags a CLAUDE.local.md too" "CLAUDE.local.md makes Claude Code skip"

setup; git -C "$TMP/repo" init -q; printf '@AGENTS.md\n' > "$TMP/repo/CLAUDE.md"
run_install "$TMP/repo"
if flagged; then bad "warned about a CLAUDE.md that imports AGENTS.md"
else ok "no warning when CLAUDE.md imports AGENTS.md"; fi

setup; git -C "$TMP/repo" init -q; ln -s AGENTS.md "$TMP/repo/CLAUDE.md"
run_install "$TMP/repo"
if flagged; then bad "warned about a CLAUDE.md that links to AGENTS.md"
else ok "no warning when CLAUDE.md links to AGENTS.md"; fi

setup; git -C "$TMP/repo" init -q; printf 'parent rules\n' > "$TMP/CLAUDE.md"   # above the target
run_install "$TMP/repo"
want_out "flags a CLAUDE.md in a parent directory" "tests/.tmp-install/CLAUDE.md makes Claude Code skip"

setup; git -C "$TMP/repo" init -q; mkdir -p "$TMP/.claude"; printf 'global\n' > "$TMP/.claude/CLAUDE.md"
HOME="$TMP" run_install "$TMP/repo"
if flagged; then bad "counted the user-level .claude/CLAUDE.md, which Claude Code does not treat as shadowing"
else ok "the user-level .claude/CLAUDE.md does not count"; fi

# --- docs/private/ is added to .gitignore idempotently; Check 5 & Check 6 -----
setup; git -C "$TMP/repo" init -q
run_install "$TMP/repo"
if [ -f "$TMP/repo/.gitignore" ] && grep -qx 'docs/private/' "$TMP/repo/.gitignore" \
   && grep -qx 'scratch/' "$TMP/repo/.gitignore"; then
  ok "install adds docs/private/ and scratch/ to .gitignore in a fresh repo"
else
  bad "install did not add docs/private/ and scratch/ to .gitignore"
fi

setup; git -C "$TMP/repo" init -q; printf '*.log' > "$TMP/repo/.gitignore"
run_install "$TMP/repo"
run_install "$TMP/repo"
if [ "$(grep -cx 'docs/private/' "$TMP/repo/.gitignore")" -eq 1 ] \
   && [ "$(grep -cx 'scratch/' "$TMP/repo/.gitignore")" -eq 1 ] \
   && grep -q '^\*\.log$' "$TMP/repo/.gitignore"; then
  ok "appends docs/private/ and scratch/ cleanly without trailing newline and is idempotent"
else
  bad ".gitignore append failed or duplicated" "$(cat "$TMP/repo/.gitignore")"
fi

setup; git -C "$TMP/repo" init -q; mkdir -p "$TMP/repo/docs/private" "$TMP/repo/scratch"
run_install "$TMP/repo" --dry-run
want_out "dry-run reports it would add docs/private/ and still warns if unignored" "would add docs/private/"
want_out "dry-run reports it would add scratch/" "would add scratch/"
want_out "warns when docs/private/ exists and is not gitignored" "docs/private/ exists but is not gitignored"
want_out "warns when scratch/ exists and is not gitignored" "scratch/ exists but is not gitignored"
if [ -e "$TMP/repo/.gitignore" ]; then bad "--dry-run created .gitignore"; else ok "--dry-run did not create .gitignore"; fi

setup; git -C "$TMP/repo" init -q; mkdir -p "$TMP/repo/docs/private" "$TMP/repo/scratch"
run_install "$TMP/repo"
if grep -q "not gitignored" <<<"$out"; then
  bad "warned about unignored docs/private/ or scratch/ after install added them to .gitignore"
else
  ok "install makes docs/private/ and scratch/ gitignored so Check 5 passes"
fi

setup; git -C "$TMP/repo" init -q
run_install "$TMP/repo"
sed -i.bak 's/\*\*Doc set:\*\* all 8/\*\*Doc set:\*\* all 7/' "$TMP/repo/AGENTS.local.md"
rm -f "$TMP/repo/AGENTS.local.md.bak"
run_install "$TMP/repo"
want_out "Check 6 warns when AGENTS.local.md still says all 7 with REFERENCES.md present" 'still says "all 7"'

sed -i.bak 's/\*\*Doc set:\*\* all 7/\*\*Doc set:\*\* all 8/' "$TMP/repo/AGENTS.local.md"
rm -f "$TMP/repo/AGENTS.local.md.bak"
run_install "$TMP/repo"
if grep -q 'still says "all 7"' <<<"$out"; then
  bad "Check 6 warned on all 8"
else
  ok "Check 6 stays silent when AGENTS.local.md says all 8"
fi

# --- Check 7: per-repo Claude auto-memory directory -------------------------
setup; git -C "$TMP/repo" init -q
repo_real="$(cd "$TMP/repo" && pwd)"
slug="${repo_real//\//-}"
mkdir -p "$CLAUDE_PROJECTS_DIR/$slug/memory"
printf 'stale claude memory\n' > "$CLAUDE_PROJECTS_DIR/$slug/memory/MEMORY.md"
run_install "$TMP/repo"
want_out "Check 7 warns when per-repo Claude auto-memory holds files" "holds Claude auto-memory files"

rm -f "$CLAUDE_PROJECTS_DIR/$slug/memory/MEMORY.md"
run_install "$TMP/repo"
if grep -q "holds Claude auto-memory files" <<<"$out"; then
  bad "Check 7 warned when per-repo Claude auto-memory dir is empty"
else
  ok "Check 7 stays silent when per-repo Claude auto-memory dir is empty"
fi

# --- guard rails -----------------------------------------------------------
run_install "$ROOT"
want_exit "refuses to install into ai-docs itself" 2
want_out  "explains the refusal" "refusing to install into ai-docs itself"

run_install "$TMP/does-not-exist"
want_exit "rejects a missing target" 2

run_install "$TMP/repo" --bogus
want_exit "rejects an unknown flag" 2

# --- a failed write must not report success --------------------------------
setup; chmod 500 "$TMP/repo"
run_install "$TMP/repo"
chmod 700 "$TMP/repo"
want_exit "aborts on a failed write instead of reporting success" 1

rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
