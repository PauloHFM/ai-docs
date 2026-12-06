#!/usr/bin/env bash
# Tests for scripts/sync-all.sh
# Run: tests/test_sync_all.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture repo must not inherit them.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/sync-all.sh"
TMP="$ROOT/tests/.tmp-sync-all"
pass=0; fail=0

export GIT_CEILING_DIRECTORIES="$ROOT/tests"
export CLAUDE_PROJECTS_DIR="$TMP/claude-projects"

setup() {
  rm -rf "$TMP"
  mkdir -p "$TMP/r1" "$TMP/r2"
  git -C "$TMP/r1" init -q
  git -C "$TMP/r2" init -q
}

ok()   { printf '\033[32m  ok\033[0m %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '\033[31mFAIL\033[0m %s\n' "$1"; printf '%s\n' "${2:-$out}" | sed 's/^/       /'; fail=$((fail+1)); }

run_sync() { out="$(bash "$SCRIPT" "$@" 2>&1)"; got=$?; }
want_exit() { if [ "$got" -eq "$2" ]; then ok "$1"; else bad "$1 — exit $got, wanted $2"; fi; }
want_out()  { if grep -q -- "$2" <<<"$out"; then ok "$1"; else bad "$1 — output missing: $2"; fi; }

setup
run_sync "$TMP/missing-repos.txt"
want_exit "missing repos file exits 2" 2
want_out  "missing repos file points to repos.example.txt" "repos.example.txt"

setup
printf '# comment only\n\n' > "$TMP/repos.txt"
run_sync "$TMP/repos.txt"
want_exit "comments-only repos file exits 2" 2

setup
printf '# adopted repos\n%s/r1\n  %s/r2  \n' "$TMP" "$TMP" > "$TMP/repos.txt"
run_sync "$TMP/repos.txt"
want_exit "syncs two repos cleanly" 0
want_out  "reports 2/2 ok" "Summary: 2/2 ok"

run_sync --check "$TMP/repos.txt"
want_exit "--check exits 0 when both repos are in sync" 0

printf 'tampered\n' >> "$TMP/r2/AGENTS.md"
run_sync --check "$TMP/repos.txt"
want_exit "--check exits 1 when a repo drifts" 1
want_out  "--check reports DRIFT" "DRIFT    $TMP/r2"

setup
printf '%s/r1\n%s/r2\n' "$TMP" "$TMP" > "$TMP/repos.txt"
run_sync --dry-run "$TMP/repos.txt"
want_exit "--dry-run exits 0" 0
if [ ! -e "$TMP/r1/AGENTS.md" ] && [ ! -e "$TMP/r2/AGENTS.md" ]; then
  ok "--dry-run writes nothing to targets"
else
  bad "--dry-run wrote files"
fi

setup
printf '%s/missing\n%s/r1\n' "$TMP" "$TMP" > "$TMP/repos.txt"
run_sync "$TMP/repos.txt"
want_exit "missing target directory exits 1" 1
want_out  "reports MISSING target" "MISSING  $TMP/missing"
want_out  "still syncs remaining valid target" "OK       $TMP/r1"

rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
