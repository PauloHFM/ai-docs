#!/usr/bin/env bash
# Tests for scripts/check-tool-paths.sh
# Run: tests/test_tool_paths.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture repo must not inherit them:
# one hook run flipped this repo's core.bare and emptied its real index. tests/test_hygiene.sh guards it.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-tool-paths.sh"
TMP="$ROOT/tests/.tmp-tool-paths"
export GIT_CEILING_DIRECTORIES="$ROOT/tests"
pass=0; fail=0

git_() { git -C "$TMP" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }

setup_git() {
  rm -rf "$TMP"; mkdir -p "$TMP"; git_ init -q
  printf '# agents\n' > "$TMP/AGENTS.md"
  git_ add AGENTS.md; git_ commit -q -m init
}

setup_nogit() {
  rm -rf "$TMP"; mkdir -p "$TMP"
  printf '# agents\n' > "$TMP/AGENTS.md"
}

ok()   { printf '\033[32m  ok\033[0m %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '\033[31mFAIL\033[0m %s\n' "$1"; printf '%s\n' "${2:-$out}" | sed 's/^/       /'; fail=$((fail+1)); }

check() {  # check <name> <expected-exit> [substring]
  local name="$1" want="$2" needle="${3:-}" out got
  out="$(cd "$TMP" && bash "$SCRIPT" 2>&1)"; got=$?
  if [ "$got" -ne "$want" ]; then
    bad "$name — exit $got, wanted $want" "$out"; return
  fi
  if [ -n "$needle" ] && ! grep -q -- "$needle" <<<"$out"; then
    bad "$name — output missing $needle" "$out"; return
  fi
  ok "$name"
}

setup_git
check "clean repo passes" 0 "Tool paths ok."

setup_git; mkdir -p "$TMP/.claude/memory"
printf 'remember X\n' > "$TMP/.claude/memory/note.md"
git_ add .claude/memory/note.md
check "staged .claude/memory/note.md fails" 1 ".claude/memory/note.md"

setup_git; mkdir -p "$TMP/.claude/plans"
printf '# plan\n' > "$TMP/.claude/plans/plan.md"
git_ add .claude/plans/plan.md
check "staged .claude/plans/plan.md fails" 1 ".claude/plans/plan.md"

setup_git; mkdir -p "$TMP/.claude/rules" "$TMP/.cursor/rules" "$TMP/.codex" "$TMP/.gemini"
printf 'r\n' > "$TMP/.claude/rules/r.md"
printf 'r\n' > "$TMP/.cursor/rules/r.mdc"
printf 'r\n' > "$TMP/.codex/notes.md"
printf 'r\n' > "$TMP/.gemini/notes.md"
git_ add .claude/rules/r.md .cursor/rules/r.mdc .codex/notes.md .gemini/notes.md
check "staged .claude/rules, .cursor/rules, .codex, .gemini fail" 1 ".gemini/notes.md"

setup_git; mkdir -p "$TMP/.claude/worktrees/exp"
printf 'branch file\n' > "$TMP/.claude/worktrees/exp/foo.md"
git_ add .claude/worktrees/exp/foo.md
check "staged .claude/worktrees/* passes (worktrees exempt)" 0

setup_git; mkdir -p "$TMP/.claude/worktrees/exp"
printf 'untracked branch file\n' > "$TMP/.claude/worktrees/exp/bar.md"
check "untracked .claude/worktrees/* passes" 0

setup_git; mkdir -p "$TMP/.claude/commands"
ln -s ../../AGENTS.md "$TMP/.claude/commands/x.md"
git_ add .claude/commands/x.md
check "staged symlink under .claude/commands passes" 0

setup_git; mkdir -p "$TMP/.cursor/rules"
printf 'See AGENTS.md\n' > "$TMP/.cursor/rules/p.mdc"
git_ add .cursor/rules/p.mdc
check "staged short pointer under .cursor/rules passes" 0

setup_git; mkdir -p "$TMP/.cursor/rules"
{ printf 'See AGENTS.md, but:\n'; for i in $(seq 1 35); do echo "rule $i"; done; } > "$TMP/.cursor/rules/long.mdc"
git_ add .cursor/rules/long.mdc
check "staged >30L file naming AGENTS.md fails" 1 ".cursor/rules/long.mdc"

setup_git; mkdir -p "$TMP/.claude/memory"
printf 'untracked note\n' > "$TMP/.claude/memory/x.md"
check "untracked .claude/memory/x.md passes in git mode" 0

setup_nogit; mkdir -p "$TMP/.claude/worktrees/exp"
printf 'wt\n' > "$TMP/.claude/worktrees/exp/a.md"
check "outside git, .claude/worktrees/* passes" 0

setup_nogit; mkdir -p "$TMP/.claude/memory"
printf 'real\n' > "$TMP/.claude/memory/x.md"
check "outside git, .claude/memory/x.md fails" 1 ".claude/memory/x.md"

setup_git; mkdir -p "$TMP/scratch"
printf 'print(1)\n' > "$TMP/scratch/check.py"
check "untracked scratch/check.py passes in git mode" 0

git_ add -f scratch/check.py
check "staged scratch/check.py fails in git mode" 1 "scratch/check.py"

setup_nogit; mkdir -p "$TMP/scratch"
printf 'print(1)\n' > "$TMP/scratch/check.py"
check "outside git, scratch/check.py on disk passes" 0

rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
