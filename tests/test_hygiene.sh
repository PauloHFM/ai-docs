#!/usr/bin/env bash
# Guards against two ways a suite or script misbehaves inside a git hook or under load.
#
# 1. Git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture `git init` or `git add -A` that
#    inherits them acts on the REAL repository (it once flipped core.bare and emptied the index).
# 2. Under `set -o pipefail`, `printf ... | grep -q X` fails when grep exits at the first match before printf
#    has finished writing (SIGPIPE): a false failure, or a missed match in a check. Use `grep -q X <<<"$var"`.
#
# Run: tests/test_hygiene.sh
set -uo pipefail
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$ROOT/tests/.tmp-hygiene"
pass=0; fail=0
ok()  { printf '\033[32m  ok\033[0m %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '\033[31mFAIL\033[0m %s\n' "$1"; fail=$((fail+1)); }

# 1a. static: a suite that runs git has to drop the hook variables first
for f in "$ROOT"/tests/test_*.sh; do
  b="${f##*/}"
  [ "$b" = "test_hygiene.sh" ] && continue
  grep -Eq 'git -C|git_ |git init' "$f" || continue
  if grep -q '^unset GIT_DIR' "$f"; then ok "$b unsets git's hook variables"
  else bad "$b runs git but does not unset GIT_DIR and GIT_INDEX_FILE"; fi
done

# 1b. behaviour: run a fast git-using suite with the variables pointing at a decoy repository. If the suite
#     inherits them it writes into the decoy (index, commits) or fails; it must do neither.
rm -rf "$TMP"; mkdir -p "$TMP"; git init -q --bare "$TMP/decoy.git"
for s in test_check_stamps test_private_names test_tool_paths test_sync_all; do
  [ -f "$ROOT/tests/$s.sh" ] || continue
  out="$(GIT_DIR="$TMP/decoy.git" GIT_INDEX_FILE="$TMP/decoy.git/index" bash "$ROOT/tests/$s.sh" 2>&1)"; got=$?
  if [ "$got" -eq 0 ]; then ok "$s passes with GIT_DIR and GIT_INDEX_FILE set"
  else bad "$s fails with git's hook variables set"; tail -5 <<<"$out" | sed 's/^/       /'; fi
  if [ ! -e "$TMP/decoy.git/index" ] && [ -z "$(git --git-dir="$TMP/decoy.git" rev-list --all 2>/dev/null)" ]; then
    ok "$s left the decoy repository untouched"
  else bad "$s wrote into the repository its environment pointed at"; fi
done
rm -rf "$TMP"

# 2. static: no `printf ... | grep` (also split over a backslash-newline) in the suites, the scripts or the installer
hits="$(grep -nE 'printf [^|]*\|[[:space:]]*grep|^[[:space:]]*\|[[:space:]]*grep -[A-Za-z]*q' \
  "$ROOT"/tests/test_*.sh "$ROOT"/scripts/*.sh "$ROOT/install.sh" 2>/dev/null | grep -v 'test_hygiene.sh')" || hits=""
if [ -z "$hits" ]; then ok "no printf-into-grep pipelines under pipefail"
else
  bad "printf-into-grep pipelines (use grep -q PATTERN <<<\"\$var\"):"
  while IFS= read -r l; do printf '       %s\n' "$l"; done <<<"$hits"
fi

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
