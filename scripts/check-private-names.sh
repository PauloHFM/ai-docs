#!/usr/bin/env bash
# ai-docs: v2 — vendored file, do not edit here. Bump on every change to this file.
# Keeps names that are private to you (other repos, clients, people) out of what is committed.
# The list is yours, so it is not committed: docs/private/names.txt, one name per line, '#'
# comments and blank lines ignored, matched case-insensitively as plain text.
#
#   check-private-names.sh             staged content (pre-commit hook)
#   check-private-names.sh <msgfile>   a commit message (commit-msg hook)
#
# No names file (a fresh clone, a teammate, CI)? It passes: the list exists only where you keep it.
set -uo pipefail

names="docs/private/names.txt"
if [ ! -f "$names" ]; then
  common="$(git rev-parse --git-common-dir 2>/dev/null || true)"
  if [ -n "$common" ] && [ -f "$common/../docs/private/names.txt" ]; then
    names="$common/../docs/private/names.txt"
  fi
fi
[ -f "$names" ] || exit 0

list="$(mktemp)"; trap 'rm -f "$list"' EXIT
grep -v '^[[:space:]]*\(#\|$\)' "$names" > "$list"
[ -s "$list" ] || exit 0

if [ $# -ge 1 ]; then
  hits="$(grep -v '^#' "$1" | grep -n -i -F -f "$list")" || hits=""
  where="the commit message"
else
  hits="$(git grep --cached -n -i -F -f "$list" -- . ':!docs/private' 2>/dev/null)" || hits=""
  where="staged files"
fi

if [ -n "$hits" ]; then
  printf '\033[31mFAIL\033[0m a name from docs/private/names.txt is in %s:\n' "$where"
  printf '%s\n' "$hits" | cut -c1-140 | sed 's/^/       /'
  printf '\nKeep it general, or move the detail into docs/private/.\n'
  exit 1
fi
exit 0
