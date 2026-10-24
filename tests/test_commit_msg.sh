#!/usr/bin/env bash
# Tests for scripts/check-commit-msg.sh
# Run: tests/test_commit_msg.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-commit-msg.sh"
TMP="$ROOT/tests/.tmp-commit-msg"
pass=0; fail=0
rm -rf "$TMP"; mkdir -p "$TMP"

# check <name> <expected-exit> <message text> [substring that must appear in output]
check() {
  local name="$1" want="$2" text="$3" needle="${4:-}" out got
  printf '%b' "$text" > "$TMP/msg"
  out="$(bash "$SCRIPT" "$TMP/msg" 2>&1)"; got=$?
  if [ "$got" -ne "$want" ]; then
    printf '\033[31mFAIL\033[0m %s — exit %d, wanted %d\n' "$name" "$got" "$want"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  if [ -n "$needle" ] && ! printf '%s' "$out" | grep -q -- "$needle"; then
    printf '\033[31mFAIL\033[0m %s — output missing %s\n' "$name" "$needle"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  printf '\033[32m  ok\033[0m %s\n' "$name"; pass=$((pass+1))
}

check "type and subject pass" 0 'fix: handle empty input\n'
check "a scope passes" 0 'feat(core): add the thing\n\nWhy it matters.\n'
for t in feat fix chore docs test refactor; do check "type $t passes" 0 "$t(a): x\n"; done
check "a breaking-change mark passes" 0 'feat(api)!: drop the old flag\n'
check "an unknown type fails" 1 'wip: stuff\n' "subject must be"
check "a missing type fails" 1 'add the thing\n' "subject must be"
check "a missing space after the colon fails" 1 'fix:no space\n' "subject must be"
check "an empty description fails" 1 'fix: \n' "subject must be"
check "a merge commit passes" 0 'Merge branch x into y\n'
check "a git revert subject passes" 0 'Revert "feat: x"\n'
check "comment lines are ignored" 0 '# Please enter the commit message\nfix: real subject\n# more\n'
check "a comment cannot hide a bad subject" 1 '# fix: looks fine\nstuff\n' "subject must be"
check "Co-Authored-By fails" 1 'fix: x\n\nCo-Authored-By: Some Model <m@example.com>\n' "Co-Authored-By"
check "Co-authored-by in any case fails" 1 'fix: x\n\nco-authored-by: a <a@b.c>\n' "Co-Authored-By"
check "an indented trailer fails" 1 'fix: x\n\n  Co-Authored-By: a <a@b.c>\n' "Co-Authored-By"
check "Generated with fails" 1 'fix: x\n\nGenerated with Some Tool\n' "Generated with"
check "an emoji prefix does not hide it" 1 'fix: x\n\n🤖 Generated with [Tool](https://example.com)\n' "Generated with"
check "'co-authored' inside a sentence is not a trailer" 0 'fix: x\n\nWe never write co-authored-by lines.\n'
check "both problems are both reported" 1 'oops\n\nCo-Authored-By: a <a@b.c>\n' "Co-Authored-By"

# the script is called by git with the message file as its only argument
out="$(bash "$SCRIPT" 2>&1)"; got=$?
if [ "$got" -ne 0 ] && printf '%s' "$out" | grep -q "usage"; then
  printf '\033[32m  ok\033[0m %s\n' "no argument prints usage and fails"; pass=$((pass+1))
else
  printf '\033[31mFAIL\033[0m no argument prints usage and fails\n'; fail=$((fail+1))
fi

rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
