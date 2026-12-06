#!/usr/bin/env bash
# Sync or drift-check every adopted repo listed in docs/private/repos.txt.
#
#   ./scripts/sync-all.sh [--check|--dry-run] [repos-file]
#
# Default repos file: docs/private/repos.txt (one path per line; # comments ignored).
# Override with AI_DOCS_REPOS_FILE or a positional [repos-file] argument.
set -uo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
MODE=""
REPOS_FILE=""

for arg in "$@"; do
  case "$arg" in
    --check|--dry-run) MODE="$arg" ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) printf 'unknown flag: %s\n' "$arg" >&2; exit 2 ;;
    *)  REPOS_FILE="$arg" ;;
  esac
done

REPOS_FILE="${REPOS_FILE:-${AI_DOCS_REPOS_FILE:-$SRC/docs/private/repos.txt}}"
if [ ! -f "$REPOS_FILE" ]; then
  printf 'No repos list found at %s.\n' "$REPOS_FILE" >&2
  printf 'Copy %s/templates/private/repos.example.txt there and list one repo path per line.\n' "$SRC" >&2
  exit 2
fi

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

targets=""
while IFS= read -r raw || [ -n "$raw" ]; do
  line="$(trim "$raw")"
  [ -z "$line" ] && continue
  case "$line" in \#*) continue ;; esac
  case "$line" in
    "~"/*) line="${HOME:-~}/${line#\~/}" ;;
    "~")   line="${HOME:-~}" ;;
  esac
  targets="$targets$line"$'\n'
done < "$REPOS_FILE"

if [ -z "$targets" ]; then
  printf 'No repo paths listed in %s (only comments or blank lines).\n' "$REPOS_FILE" >&2
  exit 2
fi

ok_count=0
total=0
fail=0
summary=""

while IFS= read -r repo; do
  [ -z "$repo" ] && continue
  total=$((total + 1))
  printf '=== %s ===\n' "$repo"
  if [ ! -d "$repo" ]; then
    printf 'MISSING  %s\n\n' "$repo"
    summary="$summary"$(printf 'MISSING  %s\n' "$repo")$'\n'
    fail=1
    continue
  fi
  if [ -n "$MODE" ]; then
    bash "$SRC/install.sh" "$repo" "$MODE"
  else
    bash "$SRC/install.sh" "$repo"
  fi
  rc=$?
  printf '\n'
  if [ "$rc" -eq 0 ]; then
    ok_count=$((ok_count + 1))
    summary="$summary"$(printf 'OK       %s\n' "$repo")$'\n'
  elif [ "$MODE" = "--check" ]; then
    summary="$summary"$(printf 'DRIFT    %s\n' "$repo")$'\n'
    fail=1
  else
    summary="$summary"$(printf 'FAIL     %s\n' "$repo")$'\n'
    fail=1
  fi
done <<EOF
$targets
EOF

printf 'Summary: %d/%d ok\n%s' "$ok_count" "$total" "$summary"
exit "$fail"
