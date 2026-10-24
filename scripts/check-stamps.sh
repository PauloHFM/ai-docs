#!/usr/bin/env bash
# ai-docs only, not vendored. Fails when a vendored file's content changed but its version
# stamp did not, so `install.sh --check` can tell "stale" from "hand-edited" (ADR-025).
#
#   scripts/check-stamps.sh [base-ref]
#
# Compares the index (what a commit would hold) with base-ref, default HEAD. The vendored list is
# read from install.sh, so the two can never disagree about which files are vendored.
set -uo pipefail

base="${1:-HEAD}"
fail=0

stamp() { sed -n '1,2s/.*ai-docs: \([^ ]*\).*/\1/p' | head -n 1; }

list="$(sed -n "/^VENDORED='/,/'\$/p" install.sh | sed "s/^VENDORED='//; s/'\$//")"
n=0
while IFS='|' read -r from _; do
  [ -n "$from" ] || continue
  git cat-file -e "$base:$from" 2>/dev/null || continue     # new file: nothing to compare
  git cat-file -e ":$from" 2>/dev/null || continue          # not in the index
  n=$((n+1))
  cmp -s <(git show "$base:$from") <(git show ":$from") && continue
  old="$(git show "$base:$from" | stamp)"
  new="$(git show ":$from" | stamp)"
  if [ "$old" = "$new" ]; then
    printf '\033[31mFAIL\033[0m %s changed but still says %s\n' "$from" "${new:-no stamp}"
    printf '       bump the stamp on line 1 (or 2): a repo synced earlier cannot tell this from stale\n'
    fail=1
  fi
done <<EOF
$list
EOF

if [ "$fail" -ne 0 ]; then
  printf '\nVersion stamps did not move with their files. See ADR-025.\n'
  exit 1
fi
printf 'Version stamps ok (%d vendored file(s) compared with %s).\n' "$n" "$base"
