#!/usr/bin/env bash
# Tests for scripts/check-links.sh
# Run: tests/test_links.sh
set -uo pipefail

# git exports GIT_DIR, GIT_INDEX_FILE and friends to hooks; drop them so fixture git repos stay isolated.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-links.sh"
TMP="$ROOT/tests/.tmp-links"
export GIT_CEILING_DIRECTORIES="$ROOT/tests"
pass=0; fail=0

setup() {
  rm -rf "$TMP"; mkdir -p "$TMP/docs/sub"; cd "$TMP" || exit 1
  printf '# readme\n\nSee [design](docs/DESIGN.md#adr-001) and [ext](https://example.com) and [self](#top).\n' > README.md
  printf '# agents\n' > AGENTS.md
  printf '# local\n' > AGENTS.local.md
  printf '# design\n\nSee [sub](sub/note.md) and [root](../README.md) and [mail](mailto:a@example.com).\n' > docs/DESIGN.md
  printf '# note\n\nSee [design](/docs/DESIGN.md).\n' > docs/sub/note.md
}

check() {
  local name="$1" want="$2" needle="${3:-}" out got
  shift 3
  out="$(bash "$SCRIPT" "$@" 2>&1)"; got=$?
  if [ "$got" -ne "$want" ]; then
    printf '\033[31mFAIL\033[0m %s — exit %d, wanted %d\n' "$name" "$got" "$want"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  if [ -n "$needle" ] && ! grep -q -- "$needle" <<<"$out"; then
    printf '\033[31mFAIL\033[0m %s — output missing: %s\n' "$name" "$needle"
    printf '%s\n' "$out" | sed 's/^/       /'; fail=$((fail+1)); return
  fi
  printf '\033[32m  ok\033[0m %s\n' "$name"; pass=$((pass+1))
}

setup; check "valid relative, root-relative, anchor, and external links pass" 0 "4 relative link(s) checked"

setup
cat >> docs/DESIGN.md <<'EOF'
Inline `[broken](missing.md)` and placeholder [x](<path>) and ![img](missing.png).
<!-- [commented](missing.md) -->
```markdown
[fenced](missing.md)
```
EOF
check "ignores code spans, fenced blocks, comments, images, and placeholders" 0 "Links ok"

setup; printf 'See [bad](docs/nope.md "title").\n' >> README.md
check "broken link in README.md fails with file:line" 1 "README.md:4 — broken link: docs/nope.md"

setup; printf 'See [bad](../missing.md).\n' >> docs/sub/note.md
check "broken relative link in docs/subdir fails" 1 "docs/sub/note.md:4 — broken link: ../missing.md"

setup; printf 'See [bad](/docs/nope.md).\n' >> docs/DESIGN.md
check "broken bundle/repo-root link fails" 1 "docs/DESIGN.md:4 — broken link: /docs/nope.md"

setup; mkdir -p docs/private docs/archive templates
printf 'See [bad](nope.md).\n' > docs/private/p.md
printf 'See [bad](nope.md).\n' > docs/archive/a.md
printf 'See [bad](nope.md).\n' > templates/t.md
check "skips docs/private/, docs/archive/, and templates/" 0 "Links ok"

# --- gitignored missing targets inside a git repo ----------------------------
# Case 1: ignored root dir is absent (clone / CI / worktree) -> local-only
setup
git -C "$TMP" init -q
printf 'reports/validation/\n' > "$TMP/.gitignore"
printf 'See [ev](reports/validation/run/a.json) and [dir](reports/validation/run/).\n' >> "$TMP/README.md"
printf 'See [run](../reports/validation/run/b.md).\n' >> "$TMP/docs/DESIGN.md"
check "missing links under absent ignored root pass as local-only" 0 "3 local-only"

# Case 2: ignored root dir exists on disk (laptop with evidence) -> missing link fails
mkdir -p "$TMP/reports/validation"
check "missing links under an existing ignored root fail" 1 "broken link: reports/validation/run/a.json"

# Case 3: only the file itself is ignored (parent dir exists) -> local-only
setup
git -C "$TMP" init -q
printf 'docs/local-note.md\n*.local.md\n' > "$TMP/.gitignore"
printf 'See [one](docs/local-note.md) and [two](docs/other.local.md).\n' >> "$TMP/README.md"
check "missing file-only ignored targets pass as local-only" 0 "2 local-only"

printf 'See [real-bad](docs/nope.md).\n' >> "$TMP/README.md"
check "non-ignored missing link still fails alongside gitignored local-only links" 1 "broken link: docs/nope.md"

setup
printf 'reports/\n' > "$TMP/.gitignore"
printf 'See [ev](reports/evidence.md).\n' >> "$TMP/README.md"
check "outside a git repo, missing link matching .gitignore still fails" 1 "broken link: reports/evidence.md"

cd "$ROOT" && rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
