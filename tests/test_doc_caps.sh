#!/usr/bin/env bash
# Tests for scripts/check-doc-caps.sh
# Run: tests/test_doc_caps.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/check-doc-caps.sh"
TMP="$ROOT/tests/.tmp"
pass=0; fail=0

setup() {                      # fresh fixture dir with a minimal passing doc set
  rm -rf "$TMP"; mkdir -p "$TMP/docs"; cd "$TMP" || exit 1
  printf '# readme\n' > README.md
  printf 'x\n' > AGENTS.local.md
  printf -- '- [ ] one\n' > docs/TODO.md
  printf -- '- **idea** — why: x\n' > docs/FUTURE.md
  printf -- '- [spec](https://example.com) — settles x\n' > docs/REFERENCES.md
  printf -- '- 2026-08-10 — Short. Why it matters: nothing.\n' > docs/MEMORY.md
  printf '## ADR-001 — x\nshort\n' > docs/DESIGN.md
}

# check <name> <expected-exit> [substring that must appear in output]
check() {
  local name="$1" want="$2" needle="${3:-}" out got
  out="$(bash "$SCRIPT" 2>&1)"; got=$?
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

setup; check "clean doc set passes" 0 "Doc caps ok"

setup; rm -f README.md AGENTS.local.md docs/TODO.md docs/FUTURE.md docs/MEMORY.md docs/DESIGN.md \
             docs/REFERENCES.md
check "missing files are skipped, not failed" 0 "Doc caps ok"

setup; printf 'x\n%.0s' $(seq 1 160) > AGENTS.local.md
check "AGENTS.local.md over 150 lines fails" 1 "cap 150"

setup; printf 'x\n%.0s' $(seq 1 210) > README.md
check "README.md over 200 lines fails" 1 "cap 200"

setup; printf 'x\n%.0s' $(seq 1 160) > docs/DELEGATION.md
check "docs/DELEGATION.md over 150 lines fails" 1 "cap 150"

setup; printf 'x\n%.0s' $(seq 1 210) > AGENTS.md
check "AGENTS.md over 200 lines fails" 1 "cap 200"

setup; printf 'x\n%.0s' $(seq 1 160) > docs/SESSION-END.md
check "docs/SESSION-END.md over 150 lines fails" 1 "cap 150"

setup; printf 'x\n%.0s' $(seq 1 310) > docs/ARCHITECTURE.md
check "docs/ARCHITECTURE.md over 300 lines fails" 1 "cap 300"

setup; for i in $(seq 1 33); do echo "- [ ] item $i"; done > docs/TODO.md
check "TODO.md over 30 open items fails" 1 "cap 30"

setup; for i in $(seq 1 55); do echo "- idea $i"; done > docs/FUTURE.md
check "FUTURE.md over 50 items fails" 1 "cap 50"

setup; for i in $(seq 1 55); do echo "- [s$i](https://example.com/$i) — x"; done > docs/REFERENCES.md
check "REFERENCES.md over 50 entries fails" 1 "docs/REFERENCES.md — 55 entries (cap 50)"

setup; { echo "- [s](https://example.com) — a source whose note"; echo "  wraps onto a second line"; } \
  > docs/REFERENCES.md
check "REFERENCES.md counts an entry once, not its wrapped lines" 0 "docs/REFERENCES.md — 1/50 entries"

inv() { mkdir -p docs/investigations; printf '# Why?\n\n%s\n' "$2" > "docs/investigations/$1"; }
setup; inv 2026-10-24-flash-assists.md '**Status:** open'
inv 2026-10-20-old-check.md '**Status:** superseded by 2026-10-24-flash-assists.md'
check "dated investigations with a Status pass" 0 "docs/investigations — 2 dated"

setup; inv 2026-10-24-x.md '**Status:** concluded 2026-10-25'
printf '# index\n' > docs/investigations/README.md; printf '# tpl\n' > docs/investigations/TEMPLATE.md
printf '# index\n' > docs/investigations/index.md
check "an investigation's README.md, TEMPLATE.md, and index.md are not checked" 0 "docs/investigations — 1 dated"

setup; inv flash-assists.md '**Status:** open'
check "an undated investigation fails" 1 "name must be YYYY-MM-DD-<topic>.md"

setup; inv 2026-10-24-flash.md 'no status here'
check "an investigation without a Status line fails" 1 "no valid Status line"

setup; inv 2026-10-24-flash.md '**Status:** done'
check "an investigation with an unknown Status fails" 1 "no valid Status line"

setup; { echo "## ADR-001 — fat"; for i in $(seq 1 45); do echo "line $i"; done; } > docs/DESIGN.md
check "DESIGN.md ADR over 40 lines fails" 1 "cap 40"

setup
printf -- '- 2026-08-10 — %s. Why it matters: x.\n' "$(printf 'padding %.0s' $(seq 1 40))" > docs/MEMORY.md
check "MEMORY.md single-line entry over 240 chars fails" 1 "over 240 chars"

# regression: entries wrap across physical lines; the cap must measure the logical entry
setup
cat > docs/MEMORY.md <<'EOF'
- 2026-08-10 — This entry wraps across several physical lines and goes well past the
  two hundred and forty character budget once every continuation line is joined into
  a single logical entry, which is exactly the case an earlier version of this check
  silently allowed to pass without any complaint whatsoever from the cap enforcement.
EOF
check "MEMORY.md wrapped entry over 240 chars fails (regression)" 1 "over 240 chars"

setup
cat > docs/MEMORY.md <<'EOF'
- 2026-08-10 — Integration tests fail unless Docker has >=4GB RAM.
  Why it matters: the error points at the DB, not at memory.
EOF
check "MEMORY.md legal wrapped entry passes" 0 "Doc caps ok"

setup; printf -- '- 2026-08-10 — Fine. Why: x.\n- Undated lesson.\n' > docs/MEMORY.md
check "MEMORY.md undated entry fails" 1 "missing a leading YYYY-MM-DD"

setup; printf -- '- [ ] a\n- [x] done\n- [x] done\n' > docs/TODO.md
check "TODO.md counts open items only, not completed ones" 0 "1/30 open items"

cd "$ROOT" && rm -rf "$TMP"

# The line caps AGENTS.md §4 lists and the ones the script enforces must be the same set. A cap
# in the script but not the table is a rule nobody reading AGENTS.md can know about (this repo
# only: the table lives in core/AGENTS.md).
# shellcheck disable=SC2016  # the backticks are markdown in the table, not command substitution
table="$(grep -E '^\| `[A-Za-z.-]+` \| [0-9]+ lines \|' "$ROOT/core/AGENTS.md" \
  | sed -E 's/^\| `([^`]+)` \| ([0-9]+) lines.*/\1:\2/' | sort)"
caps="$(grep -oE '"[A-Za-z./-]+:[0-9]+"' "$ROOT/scripts/check-doc-caps.sh" | tr -d '"' \
  | sed 's#.*/##' | sort)"
if [ -n "$table" ] && [ "$table" = "$caps" ]; then
  printf '\033[32m  ok\033[0m %s\n' "AGENTS.md §4 lists exactly the line caps the script enforces"; pass=$((pass+1))
else
  printf '\033[31mFAIL\033[0m %s\n' "AGENTS.md §4 table and the script's line caps differ"
  diff <(printf '%s\n' "$table") <(printf '%s\n' "$caps") | sed 's/^/       /'; fail=$((fail+1))
fi

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
