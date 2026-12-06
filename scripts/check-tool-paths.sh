#!/usr/bin/env bash
# ai-docs: v3 — vendored file, do not edit here. Bump on every change to this file.
# Blocks durable context from being committed under tool-specific paths, and staged/tracked
# files under scratch/ (AGENTS.md §3). Untracked scratch/ files always pass.
# Symlinks and short pointers (<=30 lines naming AGENTS.md) pass; .claude/worktrees/* are exempt.
# Set AI_DOCS_LIB=1 before sourcing to reuse is_tool_path/is_pointer_content/is_pointer_file.

is_tool_path() {
  case "$1" in
    .claude/worktrees/*) return 1 ;;
    .claude/*|.cursor/rules/*|.cursorrules|.github/copilot-instructions.md|\
    .github/instructions/*|.aider.conf.md|.windsurfrules|.windsurf/rules/*|\
    .codex/*|.gemini/*) return 0 ;;
    *) return 1 ;;
  esac
}

is_pointer_content() {
  local body="$1" n
  grep -q 'AGENTS\.md' <<<"$body" || return 1
  n="$(wc -l <<<"$body" | tr -d ' ')"
  [ "$n" -le 30 ]
}

is_pointer_file() {
  local p="$1" body
  [ -L "$p" ] && return 0
  body="$(cat "$p" 2>/dev/null || true)"
  is_pointer_content "$body"
}

if [ "${AI_DOCS_LIB:-0}" != "1" ]; then
  set -uo pipefail

  fail=0
  bad() { printf '\033[31mFAIL\033[0m %s\n' "$1"; fail=1; }

  check_disk_file() {
    is_pointer_file "$1" || bad "$1 holds tool-specific context (AGENTS.md §3); keep only a symlink/pointer or move context to docs/."
  }

  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      mode="${line%% *}"
      path="${line#*$'\t'}"
      case "$path" in
        scratch/*) bad "$path is inside scratch/ (AGENTS.md §3); temporary files must never be committed."; continue ;;
      esac
      is_tool_path "$path" || continue
      [ "$mode" = "120000" ] && continue
      body="$(git show ":$path" 2>/dev/null || true)"
      is_pointer_content "$body" || bad "$path holds tool-specific context (AGENTS.md §3); keep only a symlink/pointer or move context to docs/."
    done <<EOF
$(git -c core.quotePath=false ls-files -s 2>/dev/null)
EOF
  else
    for p in .claude .cursor/rules .cursorrules .github/copilot-instructions.md \
             .github/instructions .aider.conf.md .windsurfrules .windsurf/rules \
             .codex .gemini; do
      [ -e "$p" ] || [ -L "$p" ] || continue
      if [ -d "$p" ] && [ ! -L "$p" ]; then
        while IFS= read -r f; do
          [ -z "$f" ] && continue
          is_tool_path "$f" && check_disk_file "$f"
        done <<EOF
$(find "$p" -path '.claude/worktrees' -prune -o \( -type f -o -type l \) -print 2>/dev/null | sort)
EOF
      else
        is_tool_path "$p" && check_disk_file "$p"
      fi
    done
  fi

  if [ "$fail" -eq 0 ]; then
    printf 'Tool paths ok.\n'
  else
    printf '\nTool-specific context found. See AGENTS.md §3.\n'
    exit 1
  fi
fi
