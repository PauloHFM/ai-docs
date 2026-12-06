#!/usr/bin/env bash
# Adopt the ai-docs standard into a repo.
#
#   ./install.sh [target-repo] [--dry-run|--check]
#
# Safe to re-run: this is also the sync path. Vendored files are always refreshed;
# seeded files are created only when missing, and `.gitignore` gets `docs/private/`
# appended idempotently so nothing else you own is ever overwritten.
#
#   --dry-run   show what a sync would do, write nothing
#   --check     report drift only: version behind, or hand-edited. Exit 1 if either.
set -uo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
DRY=0
CHECK=0
TARGET=""

# One list, used by both the install path and --check, so they can never disagree
# about which files are vendored.  from|to
VENDORED='core/AGENTS.md|AGENTS.md
core/DELEGATION.md|docs/DELEGATION.md
core/SESSION-END.md|docs/SESSION-END.md
scripts/check-doc-caps.sh|scripts/check-doc-caps.sh
scripts/check-freshness.sh|scripts/check-freshness.sh
scripts/check-links.sh|scripts/check-links.sh
scripts/check-commit-msg.sh|scripts/check-commit-msg.sh
scripts/check-private-names.sh|scripts/check-private-names.sh
scripts/check-tool-paths.sh|scripts/check-tool-paths.sh'

# version stamp from line 1 (line 2 after a shebang), empty for files that carry none
stamp() { sed -n '1,2s/.*ai-docs: \([^ ]*\).*/\1/p' "$1" 2>/dev/null | head -n 1; }

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --check) CHECK=1 ;;
    -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) printf 'unknown flag: %s\n' "$arg" >&2; exit 2 ;;
    *)  TARGET="$arg" ;;
  esac
done
TARGET="${TARGET:-$PWD}"

[ -d "$TARGET" ] || { printf 'no such directory: %s\n' "$TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"

if [ "$TARGET" = "$SRC" ]; then
  printf 'refusing to install into ai-docs itself — it already follows the standard,\n' >&2
  printf 'and its AGENTS.md is a symlink into core/ that this would clobber.\n' >&2
  exit 2
fi

version="$(stamp "$SRC/core/AGENTS.md")"

# --check: report drift, write nothing. The case that matters is a vendored file that
# was hand-edited downstream — a plain sync overwrites it silently and without asking.
if [ "$CHECK" -eq 1 ]; then
  printf 'ai-docs %s (source) vs %s\n\n' "${version:-unknown}" "$TARGET"
  drift=0
  while IFS='|' read -r from to; do
    [ -n "$from" ] || continue
    if [ ! -f "$TARGET/$to" ]; then
      printf '  ?  %s — not installed\n' "$to"; drift=1
    elif cmp -s "$SRC/$from" "$TARGET/$to"; then
      printf '  =  %s — current\n' "$to"
    else
      src_v="$(stamp "$SRC/$from")"; dst_v="$(stamp "$TARGET/$to")"
      if [ -n "$src_v" ] && [ "$src_v" = "$dst_v" ]; then
        printf '  !  %s — MODIFIED at %s. A sync would overwrite this; diff it first.\n' "$to" "$dst_v"
      else
        printf '  ^  %s — stale (%s -> %s), re-run without --check\n' \
          "$to" "${dst_v:-unstamped}" "${src_v:-unstamped}"
      fi
      drift=1
    fi
  done <<EOF
$VENDORED
EOF
  [ "$drift" -eq 0 ] && printf '\nup to date\n' || printf '\ndrift found\n'
  exit "$drift"
fi

printf 'ai-docs %s -> %s\n' "${version:-unknown}" "$TARGET"
[ "$DRY" -eq 1 ] && printf '(dry run — nothing will be written)\n'
printf '\n'

vendored=0; seeded=0; kept=0

# Abort on a failed write. Without this a read-only target still reports "6 created".
run() {
  [ "$DRY" -eq 1 ] && return 0
  "$@" || { printf 'FAILED: %s\n' "$*" >&2; exit 1; }
}

# vendor: always refreshed, never hand-edited downstream
vendor() {
  local from="$1" to="$2"
  if [ -f "$TARGET/$to" ] && cmp -s "$from" "$TARGET/$to"; then
    printf '  =  %s (already current)\n' "$to"; return
  fi
  run cp "$from" "$TARGET/$to"
  printf '  ^  %s (vendored)\n' "$to"; vendored=$((vendored+1))
}

# seed: create only when absent
seed() {
  local from="$1" to="$2"
  if [ -e "$TARGET/$to" ]; then
    printf '  .  %s (kept yours)\n' "$to"; kept=$((kept+1)); return
  fi
  run cp "$from" "$TARGET/$to"
  printf '  +  %s\n' "$to"; seeded=$((seeded+1))
}

run mkdir -p "$TARGET/docs/archive" "$TARGET/scripts" "$TARGET/.github/workflows"

while IFS='|' read -r from to; do
  [ -n "$from" ] || continue
  vendor "$SRC/$from" "$to"
done <<EOF
$VENDORED
EOF
run chmod +x "$TARGET/scripts/check-doc-caps.sh" "$TARGET/scripts/check-freshness.sh" \
  "$TARGET/scripts/check-links.sh" "$TARGET/scripts/check-commit-msg.sh" \
  "$TARGET/scripts/check-private-names.sh"

seed "$SRC/templates/AGENTS.local.md"        "AGENTS.local.md"
seed "$SRC/templates/ARCHITECTURE.md"        "docs/ARCHITECTURE.md"
seed "$SRC/templates/DESIGN.md"              "docs/DESIGN.md"
seed "$SRC/templates/MEMORY.md"              "docs/MEMORY.md"
seed "$SRC/templates/TODO.md"                "docs/TODO.md"
seed "$SRC/templates/FUTURE.md"              "docs/FUTURE.md"
seed "$SRC/templates/REFERENCES.md"          "docs/REFERENCES.md"
seed "$SRC/templates/.pre-commit-config.yaml" ".pre-commit-config.yaml"
seed "$SRC/templates/.yamllint"              ".yamllint"
seed "$SRC/templates/github-workflows/doc-caps.yml" ".github/workflows/doc-caps.yml"

if [ -f "$TARGET/README.md" ]; then
  printf '  !  README.md exists — merge templates/README.md by hand\n'
else
  seed "$SRC/templates/README.md" "README.md"
fi

# Ensure docs/private/ and scratch/ are gitignored in every repo (ADR-037, ADR-041).
ensure_gitignored() {
  local dir="$1" probe="$2"
  if git -C "$TARGET" check-ignore -q "$probe" 2>/dev/null \
     || { [ -f "$TARGET/.gitignore" ] && grep -Eq "^[[:space:]]*${dir%/}/?[[:space:]]*$" "$TARGET/.gitignore"; }; then
    printf '  =  .gitignore (%s already ignored)\n' "$dir"
  elif [ "$DRY" -eq 1 ]; then
    printf '  +  .gitignore (would add %s)\n' "$dir"
  elif [ -f "$TARGET/.gitignore" ]; then
    if [ -s "$TARGET/.gitignore" ] && [ -n "$(tail -c 1 "$TARGET/.gitignore")" ]; then
      run printf '\n%s\n' "$dir" >> "$TARGET/.gitignore"
    else
      run printf '%s\n' "$dir" >> "$TARGET/.gitignore"
    fi
    printf '  ^  .gitignore (added %s)\n' "$dir"
  else
    run printf '%s\n' "$dir" > "$TARGET/.gitignore"
    printf '  +  .gitignore (added %s)\n' "$dir"; seeded=$((seeded+1))
  fi
}
ensure_gitignored "docs/private/" "docs/private/names.txt"
ensure_gitignored "scratch/"      "scratch/probe.tmp"

printf '\n%d vendored, %d created, %d left alone\n' "$vendored" "$seeded" "$kept"

# --- advisories: what the install cannot fix for you ------------------------
# Each one is a case where the install reports success but the standard is not
# actually in force. Warn loudly; never edit a file the repo owns.
warn() { printf '  !  %s\n' "$1"; advisories=$((advisories+1)); }
advisories=0
printf '\nChecks:\n'

# 1. no git, or git that belongs to a parent directory (a folder under a $HOME repo
#    looks initialised and silently commits into the wrong tree)
top="$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null)"
if [ -z "$top" ]; then
  warn "not a git repo — pre-commit and the doc-caps workflow cannot run. Run: git init"
elif [ "$top" != "$TARGET" ]; then
  warn "git root is $top, not this directory."
  printf '     If that is not a deliberate monorepo, this folder is inside another\n'
  printf '     repo and commits will land there. Run: git init\n'
fi

# 2. an existing pre-commit config that never runs the caps. This is the one case
#    where "kept yours" is the wrong outcome, so say so instead of editing it.
pc="$TARGET/.pre-commit-config.yaml"
if [ -f "$pc" ] && ! grep -q 'check-doc-caps' "$pc"; then
  warn ".pre-commit-config.yaml has no doc-caps hook — caps will not run locally."
  printf '     Add to its repos: list (CI already enforces this; the hook is the\n'
  printf '     fast local copy):\n\n'
  sed 's/^/       /' <<'SNIPPET'
- repo: local
  hooks:
    - id: doc-caps
      name: documentation caps (AGENTS.md §4)
      entry: scripts/check-doc-caps.sh
      language: script
      pass_filenames: false
      always_run: true
SNIPPET
  printf '\n'
fi

# 2b. likewise for the commit-message hook: without it nothing checks the AGENTS.md §5
#     rules a message can break on its own (Conventional Commits, no attribution).
if [ -f "$pc" ] && ! grep -q 'check-commit-msg' "$pc"; then
  warn ".pre-commit-config.yaml has no commit-msg hook — AGENTS.md §5 will not be checked."
  printf '     Add to its repos: list, and default_stages: [pre-commit] at the top (see 2c), then\n'
  printf '     run: pre-commit install --hook-type commit-msg\n\n'
  sed 's/^/       /' <<'SNIPPET'
- repo: local
  hooks:
    - id: commit-msg-rules
      name: commit message rules (AGENTS.md §5)
      entry: scripts/check-commit-msg.sh
      language: script
      stages: [commit-msg]
SNIPPET
  printf '\n'
fi

# 2c. a hook with no `stages:` runs at every installed hook type, so once commit-msg is
#     installed every such gate runs a second time on the message. default_stages stops it.
if [ -f "$pc" ] && grep -q 'check-commit-msg' "$pc" && ! grep -q '^default_stages:' "$pc"; then
  warn ".pre-commit-config.yaml has no default_stages — its gates run again on every commit message."
  printf '     Add at the top level: default_stages: [pre-commit]\n'
fi

# 2d. relative Markdown links check: keeps doc cross-references clickable and valid.
if [ -f "$pc" ] && ! grep -q 'check-links' "$pc"; then
  warn ".pre-commit-config.yaml has no doc-links hook — broken relative links will not be checked locally."
  printf '     Add to its repos: list:\n\n'
  sed 's/^/       /' <<'SNIPPET'
- repo: local
  hooks:
    - id: doc-links
      name: relative doc links
      entry: scripts/check-links.sh
      language: script
      pass_filenames: false
      always_run: true
SNIPPET
  printf '\n'
fi

# 2e. private-names hooks: wired unconditionally so creating docs/private/names.txt works at once (ADR-037).
if [ -f "$pc" ] && ! grep -q 'check-private-names' "$pc"; then
  warn ".pre-commit-config.yaml has no private-names hook — docs/private/names.txt will not be enforced."
  printf '     Add to its repos: list (the second hook needs the commit-msg hook type installed):\n\n'
  sed 's/^/       /' <<'SNIPPET'
- repo: local
  hooks:
    - id: private-names
      name: no private names in staged files
      entry: scripts/check-private-names.sh
      language: script
      pass_filenames: false
      always_run: true
    - id: private-names-msg
      name: no private names in the commit message
      entry: scripts/check-private-names.sh
      language: script
      stages: [commit-msg]
SNIPPET
  printf '\n'
fi

# 2f. tool-paths hook: blocks durable context from being committed under tool-specific dirs.
if [ -f "$pc" ] && ! grep -q 'check-tool-paths' "$pc"; then
  warn ".pre-commit-config.yaml has no tool-paths hook — tool-local context commits will not be blocked."
  printf '     Add to its repos: list:\n\n'
  sed 's/^/       /' <<'SNIPPET'
- repo: local
  hooks:
    - id: tool-paths
      name: no tool-specific context files (AGENTS.md §3)
      entry: scripts/check-tool-paths.sh
      language: script
      pass_filenames: false
      always_run: true
SNIPPET
  printf '\n'
fi

# 3. tool-specific context files — ADR-000 says these may hold a pointer, never context.
#    A path that already holds one is the fixed state, so warning about it trains people
#    to ignore the check. Reuses is_pointer_file() from scripts/check-tool-paths.sh.
#    .claude/worktrees/ is never scanned (ephemeral runtime workspace).
# shellcheck source=scripts/check-tool-paths.sh
AI_DOCS_LIB=1 . "$SRC/scripts/check-tool-paths.sh"
for p in .github/copilot-instructions.md .github/instructions .cursorrules .cursor/rules \
         .aider.conf.md .windsurfrules .windsurf/rules \
         .claude/memory .claude/plans .claude/rules .claude/agents .claude/commands \
         .codex .gemini; do
  [ -e "$TARGET/$p" ] || [ -L "$TARGET/$p" ] || continue
  if [ -d "$TARGET/$p" ] && [ ! -L "$TARGET/$p" ]; then
    context=0
    while IFS= read -r f; do [ -z "$f" ] || is_pointer_file "$f" || context=1; done <<EOF
$(find "$TARGET/$p" \( -type f -o -type l \))
EOF
    [ "$context" -eq 0 ] && continue           # every file is a pointer
  elif is_pointer_file "$TARGET/$p"; then
    continue                                   # already a pointer
  fi
  warn "$p is a tool-specific context path (AGENTS.md §3)."
  printf '     If it holds real context, move that into the doc set, keep the original\n'
  printf '     in docs/archive/, then replace it with: %s/templates/pointer.md\n' "$SRC"
  case "$p" in
    .github/copilot-instructions.md|.cursor/rules)
      printf '     (Copilot and Cursor read AGENTS.md themselves, so once the context has\n'
      printf '     moved this file can simply be deleted instead.)\n' ;;
  esac
done

# 4. a CLAUDE.md in or above the target. Claude Code then reads it INSTEAD of AGENTS.md
#    (its docs: "When Claude Code reads AGENTS.md"), so the whole standard is silently off.
#    The fixed state is a CLAUDE.md in the target that imports AGENTS.md or links to it.
#    ~/.claude/CLAUDE.md does not count. The walk stops at GIT_CEILING_DIRECTORIES, so the
#    tests do not depend on what sits above them on the machine that runs them.
imports_agents() {
  [ "$(readlink "$1" 2>/dev/null)" = AGENTS.md ] || grep -q '@AGENTS\.md' "$1" 2>/dev/null
}
shadow=""
d="$TARGET"
while :; do
  case ":${GIT_CEILING_DIRECTORIES:-}:" in *":$d:"*) break ;; esac
  for f in CLAUDE.md CLAUDE.local.md .claude/CLAUDE.md; do
    [ -e "$d/$f" ] && [ "$d/$f" != "${HOME:-}/.claude/CLAUDE.md" ] && shadow="${shadow:-$d/$f}"
  done
  [ "$d" = / ] && break
  d="$(dirname "$d")"
done
if [ -n "$shadow" ]; then
  fixed=0
  for f in CLAUDE.md .claude/CLAUDE.md; do
    [ -e "$TARGET/$f" ] && imports_agents "$TARGET/$f" && fixed=1
  done
  if [ "$fixed" -eq 0 ]; then
    warn "$shadow makes Claude Code skip AGENTS.md — the standard is not loaded."
    printf '     Fix: a CLAUDE.md next to AGENTS.md that holds only the line: @AGENTS.md\n'
  fi
fi

# 5. gitignored private-notes and scratch dirs (ADR-031/ADR-037/ADR-041). Defense-in-depth when present.
for pair in "docs/private|docs/private/names.txt" "scratch|scratch/probe.tmp"; do
  dir="${pair%|*}"; probe="${pair#*|}"
  if [ -d "$TARGET/$dir" ]; then
    if [ -n "$top" ] && ! git -C "$TARGET" check-ignore -q "$probe" 2>/dev/null; then
      warn "$dir/ exists but is not gitignored — its contents would be committed."
      printf '     Add this line to .gitignore: %s/\n' "$dir"
    fi
  fi
done

# 6. stale "all 7" doc-set header in AGENTS.local.md once REFERENCES.md is present (ADR-037).
if [ -f "$TARGET/docs/REFERENCES.md" ] && [ -f "$TARGET/AGENTS.local.md" ] \
   && grep -Eq '^\*\*Doc set:\*\*.*all 7\b' "$TARGET/AGENTS.local.md"; then
  warn "AGENTS.local.md still says \"all 7\" while docs/REFERENCES.md is in the doc set."
  printf '     Update its Doc set line to "all 8" and list docs/REFERENCES.md if it lists topic docs.\n'
fi

# 7. per-repo Claude Code auto-memory directory: remind to migrate durable notes to docs/.
slug="${TARGET//\//-}"
memdir="${CLAUDE_PROJECTS_DIR:-${HOME:-}/.claude/projects}/$slug/memory"
if [ -d "$memdir" ]; then
  memfiles="$(find "$memdir" -type f 2>/dev/null)"
  if [ -n "$memfiles" ]; then
    warn "$memdir holds Claude auto-memory files for this repo (AGENTS.md §3)."
    printf '     Move durable gotchas into docs/MEMORY.md (or prefs into AGENTS.local.md),\n'
    printf '     then remove them so every agent sees the same context.\n'
  fi
fi

[ "$advisories" -eq 0 ] && printf '  =  nothing to flag\n'

if [ "$DRY" -eq 0 ]; then
  printf '\nNext:\n'
  printf '  1. Fill in AGENTS.local.md — the commands table first, it is used every session.\n'
  printf '  2. Delete any doc you will not use, and record it under Deviations.\n'
  printf '     An empty placeholder is worse than a missing file.\n'
  printf '  3. pre-commit install   (sets up the commit-message hook too)\n'
  printf '  4. Mark "doc caps" a required check on the protected branch.\n'
  printf '  5. End each working session with "the session is ending" — docs/SESSION-END.md.\n'
  printf '  6. Review, then commit. This script never commits.\n'
fi
