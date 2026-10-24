#!/usr/bin/env bash
# ai-docs: v1 — vendored file, do not edit here. Bump on every change to this file.
# commit-msg hook: the two AGENTS.md §5 rules a message can break on its own — a Conventional
# Commits subject, and no model attribution. Usage: check-commit-msg.sh <commit-message-file>
set -uo pipefail

msg="${1:?usage: check-commit-msg.sh <commit-message-file>}"
body="$(grep -v '^#' "$msg")"            # git strips comment lines; so do we
subject="$(printf '%s\n' "$body" | sed -n '1p')"
fail=0
bad() { printf '\033[31mFAIL\033[0m %s\n' "$1"; fail=1; }

case "$subject" in
  Merge\ *|Revert\ \"*) ;;              # git's own subjects
  *) printf '%s\n' "$subject" \
       | grep -Eq '^(feat|fix|chore|docs|test|refactor)(\([A-Za-z0-9._/-]+\))?!?: .+' \
       || bad "subject must be type(scope): subject, type one of feat|fix|chore|docs|test|refactor — got: $subject" ;;
esac
printf '%s\n' "$body" | grep -Eiq '^[[:space:]]*co-authored-by:' \
  && bad "Co-Authored-By line: no attribution, ever (AGENTS.md §5)"
printf '%s\n' "$body" | grep -Eiq 'generated with' \
  && bad "'Generated with' line: no attribution, ever (AGENTS.md §5)"

[ "$fail" -eq 0 ] || { printf '\nCommit message rejected. See AGENTS.md §5.\n'; exit 1; }
exit 0
