#!/usr/bin/env bash
# Tests for scripts/check-stamps.sh
# Run: tests/test_check_stamps.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks. A fixture repo must not inherit them:
# one hook run flipped this repo's core.bare and emptied its real index. tests/test_hygiene.sh guards it.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-stamps.sh"
TMP="$ROOT/tests/.tmp-stamps"
pass=0; fail=0

git_() { git -C "$TMP" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }

setup() {                      # a repo with one vendored file, stamped v1, committed
  rm -rf "$TMP"; mkdir -p "$TMP/core"; git_ init -q
  printf "VENDORED='core/A.md|A.md\ncore/B.md|docs/B.md'\n" > "$TMP/install.sh"
  printf '<!-- ai-docs: v1 — vendored file, do not edit here. -->\nbody\n' > "$TMP/core/A.md"
  git_ add -A; git_ commit -q -m init
}

# check <name> <expected-exit> [substring that must appear in output] [script args]
check() {
  local name="$1" want="$2" needle="${3:-}" out got
  shift 3
  out="$(cd "$TMP" && bash "$SCRIPT" "$@" 2>&1)"; got=$?
  if [ "$got" -ne "$want" ]; then
    printf '\033[31mFAIL\033[0m %s — exit %d, wanted %d\n' "$name" "$got" "$want"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  if [ -n "$needle" ] && ! grep -q -- "$needle" <<<"$out"; then
    printf '\033[31mFAIL\033[0m %s — output missing %s\n' "$name" "$needle"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  printf '\033[32m  ok\033[0m %s\n' "$name"; pass=$((pass+1))
}

setup; check "nothing staged passes" 0 "1 vendored file"

setup; printf '<!-- ai-docs: v1 — vendored file, do not edit here. -->\nchanged\n' > "$TMP/core/A.md"
git_ add -A
check "changed content with the same stamp fails" 1 "still says v1"

setup; printf '<!-- ai-docs: v2 — vendored file, do not edit here. -->\nchanged\n' > "$TMP/core/A.md"
git_ add -A
check "changed content with a new stamp passes" 0 "Version stamps ok"

setup; printf '<!-- ai-docs: v2 — vendored file, do not edit here. -->\nbody\n' > "$TMP/core/A.md"
git_ add -A
check "a stamp-only change passes" 0 "Version stamps ok"

setup; printf '<!-- ai-docs: v1 — vendored file, do not edit here. -->\nchanged\n' > "$TMP/core/A.md"
check "an unstaged edit is not what a commit holds, so it passes" 0 "Version stamps ok"

setup; printf '<!-- ai-docs: v1 — vendored file, do not edit here. -->\nnew\n' > "$TMP/core/B.md"
git_ add -A
check "a new vendored file has nothing to compare and passes" 0 "Version stamps ok"

setup; printf 'no stamp\nbody\n' > "$TMP/core/A.md"; git_ add -A; git_ commit -q -m unstamped
printf 'no stamp\nedited\n' > "$TMP/core/A.md"; git_ add -A
check "an edited file that carries no stamp fails" 1 "no stamp"

setup; printf '#!/usr/bin/env bash\n# ai-docs: v1 — vendored file.\nx\n' > "$TMP/core/A.md"
git_ add -A; git_ commit -q -m shebang
printf '#!/usr/bin/env bash\n# ai-docs: v1 — vendored file.\ny\n' > "$TMP/core/A.md"; git_ add -A
check "a stamp on line 2, after a shebang, is read" 1 "still says v1"

setup; printf '<!-- ai-docs: v1 — vendored file, do not edit here. -->\nchanged\n' > "$TMP/core/A.md"
git_ add -A; git_ commit -q -m "same stamp"
check "an earlier base-ref catches a change already committed" 1 "still says v1" HEAD~1
check "HEAD against itself passes" 0 "Version stamps ok"

cd "$ROOT" && rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
