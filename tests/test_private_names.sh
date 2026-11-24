#!/usr/bin/env bash
# Tests for scripts/check-private-names.sh
# Run: tests/test_private_names.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture repo must not inherit them:
# one hook run flipped this repo's core.bare and emptied its real index. tests/test_hygiene.sh guards it.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-private-names.sh"
TMP="$ROOT/tests/.tmp-private-names"
pass=0; fail=0

git_() { git -C "$TMP" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }

setup() {                      # a repo with one clean tracked file and a names list
  rm -rf "$TMP"; mkdir -p "$TMP/docs/private"; git_ init -q
  printf 'general text\n' > "$TMP/notes.md"
  printf '# names kept out of commits\n\nsecretrepo\nOther Client\n' > "$TMP/docs/private/names.txt"
  git_ add notes.md; git_ commit -q -m init
}

ok()   { printf '\033[32m  ok\033[0m %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '\033[31mFAIL\033[0m %s\n' "$1"; printf '%s\n' "${2:-$out}" | sed 's/^/       /'; fail=$((fail+1)); }

# check <name> <expected-exit> [substring that must appear in output] [script args]
check() {
  local name="$1" want="$2" needle="${3:-}" out got
  shift 3
  out="$(cd "$TMP" && bash "$SCRIPT" "$@" 2>&1)"; got=$?
  if [ "$got" -ne "$want" ]; then
    bad "$name — exit $got, wanted $want"; return
  fi
  if [ -n "$needle" ] && ! grep -q -- "$needle" <<<"$out"; then
    bad "$name — output missing $needle"; return
  fi
  ok "$name"
}

setup; check "clean staged files pass" 0
setup; printf 'see SecretRepo for details\n' >> "$TMP/notes.md"; git_ add notes.md
check "a listed name in a staged file fails" 1 "notes.md"
setup; printf 'see SECRETREPO\n' >> "$TMP/notes.md"; git_ add notes.md
check "the match ignores case" 1 "notes.md"
setup; printf 'we worked for Other Client last year\n' >> "$TMP/notes.md"; git_ add notes.md
check "a name with a space matches" 1 "Other Client"
setup; printf 'see secretrepo\n' >> "$TMP/notes.md"
check "an unstaged edit is not what a commit holds, so it passes" 0
setup; printf 'see secretrepo\n' > "$TMP/docs/private/NOTES.md"; git_ add -f docs/private/NOTES.md
check "files under docs/private/ may name anything" 0
setup; rm "$TMP/docs/private/names.txt"; printf 'secretrepo\n' >> "$TMP/notes.md"; git_ add notes.md
check "no names file means nothing to check" 0
setup; printf '# only comments\n\n' > "$TMP/docs/private/names.txt"; printf 'secretrepo\n' >> "$TMP/notes.md"; git_ add notes.md
check "a names file with only comments checks nothing" 0
setup; printf 'x\n' > "$TMP/other.md"; git_ add other.md
check "a staged file without a name passes" 0

setup; printf 'fix: tidy the docs\n\nWhy it matters.\n' > "$TMP/msg"
check "a message without a name passes" 0 "" "$TMP/msg"
setup; printf 'fix: sync with SecretRepo\n' > "$TMP/msg"
check "a listed name in a commit message fails" 1 "commit message" "$TMP/msg"
setup; printf 'fix: tidy\n# secretrepo is only in a comment line\n' > "$TMP/msg"
check "comment lines in a message are ignored" 0 "" "$TMP/msg"

# --- linked worktrees: docs/private/names.txt lives only in the main checkout ---
setup
git_ worktree add -q "$TMP/wt" -b wt-branch
out="$(cd "$TMP/wt" && bash "$SCRIPT" 2>&1)"; got=$?
if [ "$got" -eq 0 ]; then ok "clean worktree passes"
else bad "clean worktree failed (exit $got)"; fi

printf 'see SecretRepo for details\n' >> "$TMP/wt/notes.md"
git -C "$TMP/wt" add notes.md
out="$(cd "$TMP/wt" && bash "$SCRIPT" 2>&1)"; got=$?
if [ "$got" -eq 1 ] && grep -q -- "notes.md" <<<"$out"; then
  ok "worktree catches a listed name from main checkout's docs/private/names.txt"
else
  bad "worktree missed a listed name (exit $got)"
fi

printf 'fix: sync with SecretRepo\n' > "$TMP/wt-msg"
out="$(cd "$TMP/wt" && bash "$SCRIPT" "$TMP/wt-msg" 2>&1)"; got=$?
if [ "$got" -eq 1 ] && grep -q -- "commit message" <<<"$out"; then
  ok "worktree catches a listed name in a commit message"
else
  bad "worktree missed a listed name in a commit message (exit $got)"
fi
git_ worktree remove --force "$TMP/wt"

cd "$ROOT" && rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
