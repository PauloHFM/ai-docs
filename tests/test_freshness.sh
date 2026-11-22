#!/usr/bin/env bash
# Tests for scripts/check-freshness.sh
# Run: tests/test_freshness.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-freshness.sh"
TMP="$ROOT/tests/.tmp-freshness"
pass=0; fail=0

setup() {
  rm -rf "$TMP"; mkdir -p "$TMP/docs"; cd "$TMP" || exit 1
  printf '# readme\n' > README.md
  printf 'x\n' > AGENTS.local.md
  printf -- '- 2026-10-01 — Short. Why it matters: x.\n' > docs/MEMORY.md
  printf 'Links checked: 2026-10-01\n\n- [s](https://example.com) — x\n' > docs/REFERENCES.md
  printf '## ADR-001 — x\n\n- **Date:** 2026-10-01\n- **Status:** Accepted\n' > docs/DESIGN.md
}

check() {
  local name="$1" want="$2" needle="${3:-}" out got
  shift 3
  out="$(bash "$SCRIPT" --today 2026-11-22 "$@" 2>&1)"; got=$?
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

setup; check "clean doc set passes" 0 "Freshness ok." --strict

setup; rm -f README.md AGENTS.local.md docs/MEMORY.md docs/REFERENCES.md docs/DESIGN.md
check "missing files are skipped" 0 "Freshness ok." --strict

setup; printf -- '- 2026-01-01 — Old entry. Why it matters: x.\n' > docs/MEMORY.md
check "MEMORY.md >180d reports finding and exits 0 by default" 0 "entry from 2026-01-01"
check "MEMORY.md >180d exits 1 under --strict" 1 "1 item(s) to review" --strict

setup; printf -- '- 2026-05-26 — Boundary 180d. Why it matters: x.\n' > docs/MEMORY.md
check "MEMORY.md at exactly 180d passes" 0 "Freshness ok." --strict
printf -- '- 2026-05-25 — Boundary 181d. Why it matters: x.\n' > docs/MEMORY.md
check "MEMORY.md at 181d flags" 1 "181d old" --strict

setup; printf 'Links checked: 2026-01-01\n' > docs/REFERENCES.md
check "REFERENCES.md >180d flags" 1 "links last checked 2026-01-01" --strict

setup; printf -- '## ADR-002 — open pick\n\n- **Status:** Proposed\n' >> docs/DESIGN.md
check "DESIGN.md Status: Proposed flags" 1 "ADR-002 — open pick is still Status: Proposed" --strict

setup
cat >> docs/DESIGN.md <<'EOF'
<!--
- **Status:** Proposed
-->
```markdown
## ADR-999 — example
- **Status:** Proposed
```
EOF
check "HTML comments and fenced code blocks are ignored" 0 "Freshness ok." --strict

setup; printf 'Review-by: 2026-11-22\n' >> README.md
check "Review-by reached today flags" 1 "Review-by 2026-11-22 reached" --strict

setup; printf -- '- **Review-by:** 2026-11-01\n' > docs/guide.md
check "bulleted **Review-by:** past due flags" 1 "docs/guide.md:1 — Review-by 2026-11-01 reached" --strict

setup; printf 'Review-by: 2026-12-31\n' > docs/guide.md
check "future Review-by passes" 0 "Freshness ok." --strict

setup; mkdir -p docs/private docs/archive
printf 'Review-by: 2025-01-01\n' > docs/private/secret.md
printf 'Review-by: 2025-01-01\n' > docs/archive/old.md
check "docs/private/ and docs/archive/ are ignored" 0 "Freshness ok." --strict

setup; check "--max-age override flags 52d-old MEMORY entry" 1 "52d old, > 30d" --max-age 30 --strict

cd "$ROOT" && rm -rf "$TMP"
printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
