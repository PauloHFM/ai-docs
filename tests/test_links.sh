#!/usr/bin/env bash
# Tests for scripts/check-links.sh
# Run: tests/test_links.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-links.sh"
TMP="$ROOT/tests/.tmp-links"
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

cd "$ROOT" && rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
