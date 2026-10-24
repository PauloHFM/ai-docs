#!/usr/bin/env bash
# ai-docs: v2 — vendored file, do not edit here. Bump on every change to this file.
# Enforces the documentation caps from AGENTS.md §4.
# Missing files are skipped — repos may legitimately deviate (record it in AGENTS.local.md).
#
# At a cap, in order: summarize harder -> move detail to the doc that owns it ->
# split into docs/<topic>.md. The cap itself does not move.
set -uo pipefail

fail=0
note() { printf '  %s\n' "$1"; }
bad() { printf '\033[31mFAIL\033[0m %s\n' "$1"; fail=1; }
ok()  { printf '\033[32m  ok\033[0m %s\n' "$1"; }

# --- line caps: file:max ---------------------------------------------------
for pair in \
  "AGENTS.md:200" \
  "AGENTS.local.md:150" \
  "README.md:200" \
  "docs/DELEGATION.md:150" \
  "docs/SESSION-END.md:150" \
  "docs/ARCHITECTURE.md:300"
do
  f="${pair%:*}"; max="${pair##*:}"
  [ -f "$f" ] || continue
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -gt "$max" ]; then
    bad "$f — $n lines (cap $max)"
    note "summarize harder, then relocate detail, then split into docs/"
  else
    ok "$f — $n/$max lines"
  fi
done

# --- item caps -------------------------------------------------------------
if [ -f docs/TODO.md ]; then
  n=$(grep -c '^- \[ \]' docs/TODO.md || true)
  if [ "$n" -gt 30 ]; then
    bad "docs/TODO.md — $n open items (cap 30)"
    note "finish something, or demote it to docs/FUTURE.md"
  else
    ok "docs/TODO.md — $n/30 open items"
  fi
fi

if [ -f docs/FUTURE.md ]; then
  n=$(grep -c '^- ' docs/FUTURE.md || true)
  if [ "$n" -gt 50 ]; then
    bad "docs/FUTURE.md — $n items (cap 50)"
    note "delete the oldest untouched ideas"
  else
    ok "docs/FUTURE.md — $n/50 items"
  fi
fi

if [ -f docs/REFERENCES.md ]; then
  n=$(grep -c '^- ' docs/REFERENCES.md || true)
  if [ "$n" -gt 50 ]; then
    bad "docs/REFERENCES.md — $n entries (cap 50)"
    note "delete the sources that no longer settle anything"
  else
    ok "docs/REFERENCES.md — $n/50 entries"
  fi
fi

# --- investigations: one dated file per question, each with a Status --------
# Opt-in (ADR-022): checked only when docs/investigations/ exists.
if [ -d docs/investigations ]; then
  n=0; inv_bad=0
  for f in docs/investigations/*.md; do
    [ -e "$f" ] || continue
    b="${f##*/}"
    case "$b" in README.md|TEMPLATE.md) continue ;; esac
    if ! printf '%s\n' "$b" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[A-Za-z0-9_-]+\.md$'; then
      bad "$f — name must be YYYY-MM-DD-<topic>.md"; inv_bad=1
    elif ! grep -Eq '^\*\*Status:\*\* (open|concluded [0-9]{4}-[0-9]{2}-[0-9]{2}|superseded by [0-9]{4}-[0-9]{2}-[0-9]{2}-[A-Za-z0-9_-]+\.md)' "$f"; then
      bad "$f — no valid Status line"; inv_bad=1
      note "**Status:** open | concluded YYYY-MM-DD | superseded by <file>"
    else
      n=$((n+1))
    fi
  done
  [ "$inv_bad" -eq 0 ] && ok "docs/investigations — $n dated, each with a Status"
fi

# --- DESIGN.md: per-ADR cap, no file cap -----------------------------------
# Append-only history: capping the file would mean deleting decisions that still
# explain the system. What must stay tight is each individual ADR.
if [ -f docs/DESIGN.md ]; then
  adr_max=40
  fat=$(awk -v m="$adr_max" '
    function flush() { if (name != "" && n > m) printf "  %s — %d lines (cap %d)\n", name, n, m }
    /^## / { flush(); name = $0; n = 0; next }
    name != "" { n++ }
    END { flush() }
  ' docs/DESIGN.md)
  if [ -n "$fat" ]; then
    bad "docs/DESIGN.md — oversized ADRs:"
    printf '%s\n' "$fat"
    note "context / options / decision / why / consequences. Detail goes in ARCHITECTURE.md."
  else
    ok "docs/DESIGN.md — $(grep -c '^## ' docs/DESIGN.md || true) ADRs, all within $adr_max lines"
  fi
fi

# --- MEMORY.md: per-entry cap, no file cap ---------------------------------
# An old project legitimately accumulates lessons. What must stay small is each
# lesson. Total size is controlled by the 6-month lifecycle review, not a limit.
if [ -f docs/MEMORY.md ]; then
  entry_max=240
  # Entries may wrap across physical lines, so measure the LOGICAL entry: a line
  # starting with "- ", plus any indented continuation lines that follow it.
  long=$(awk -v m="$entry_max" '
    function flush() {
      if (buf != "" && length(buf) > m)
        printf "%d: %s... (%d chars)\n", start, substr(buf, 1, 55), length(buf)
      buf = ""
    }
    /^- [0-9][0-9][0-9][0-9]-/ { flush(); buf = $0; start = NR; next }
    /^[ \t]+[^ \t]/ && buf != "" { sub(/^[ \t]+/, " "); buf = buf $0; next }
    { flush() }
    END { flush() }
  ' docs/MEMORY.md)
  bare=$(grep -n '^- ' docs/MEMORY.md | grep -vE '^[0-9]+:- [0-9]{4}-[0-9]{2}-[0-9]{2}' || true)
  total=$(grep -c '^- [0-9]' docs/MEMORY.md || true)

  if [ -n "$long" ]; then
    bad "docs/MEMORY.md — entries over $entry_max chars:"
    printf '%s\n' "$long" | while IFS= read -r l; do note "$l"; done
    note "one gotcha + why it matters. If it needs more, it belongs in DESIGN.md."
  elif [ -n "$bare" ]; then
    bad "docs/MEMORY.md — entries missing a leading YYYY-MM-DD date:"
    printf '%s\n' "$bare" | while IFS= read -r l; do note "$l"; done
  else
    ok "docs/MEMORY.md — $total entries, all within $entry_max chars"
  fi
fi

if [ "$fail" -ne 0 ]; then
  printf '\nDoc caps exceeded. See AGENTS.md §4.\n'
  exit 1
fi
printf '\nDoc caps ok.\n'
