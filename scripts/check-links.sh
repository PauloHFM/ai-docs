#!/usr/bin/env bash
# ai-docs: v1 — vendored file, do not edit here. Bump on every change to this file.
# Verifies relative Markdown links [text](target) resolve to real files in the repo.
# Checks README.md, AGENTS.md, AGENTS.local.md, and docs/**/*.md (skipping docs/private/,
# docs/archive/, fenced/inline code, HTML comments, external URIs, and #anchors).
set -uo pipefail

files=""
if [ $# -gt 0 ]; then
  for f in "$@"; do
    [ -e "$f" ] && files="$files$f"$'\n'
  done
else
  for f in README.md AGENTS.md AGENTS.local.md; do
    [ -e "$f" ] && files="$files$f"$'\n'
  done
  if [ -d docs ]; then
    found="$(find docs \( -type f -o -type l \) -name '*.md' 2>/dev/null \
      | grep -v '^docs/private/' | grep -v '^docs/archive/' | sort)" || found=""
    [ -n "$found" ] && files="$files$found"$'\n'
  fi
fi

if [ -z "$files" ]; then
  printf 'Links ok (0 file(s), 0 relative link(s) checked).\n'
  exit 0
fi

file_count=0
link_count=0
fail=0

while IFS= read -r file; do
  [ -n "$file" ] || continue
  file_count=$((file_count + 1))
  dir="$(dirname "$file")"

  # Extract <lineno>\t<raw_target> for non-image Markdown links outside code/comments.
  # shellcheck disable=SC2016
  extracted="$(awk '
  BEGIN { in_fence = 0; in_comment = 0 }
  {
    line = $0
    if (line ~ /^[[:space:]]*(```|~~~)/) {
      in_fence = !in_fence
      next
    }
    if (in_fence) next

    if (in_comment) {
      if (index(line, "-->") > 0) {
        sub(/^.*-->/, "", line)
        in_comment = 0
      } else {
        next
      }
    }
    while (match(line, /<!--/)) {
      before = substr(line, 1, RSTART - 1)
      rest = substr(line, RSTART + 4)
      end_pos = index(rest, "-->")
      if (end_pos > 0) {
        line = before substr(rest, end_pos + 3)
      } else {
        line = before
        in_comment = 1
        break
      }
    }

    # Remove inline code spans so example links in backticks are ignored.
    while (gsub(/`[^`]*`/, "", line) > 0) {}

    # Scan [text](target) matches left to right.
    pos = 1
    while (match(substr(line, pos), /\[[^\[\]]*\]\([^)]+\)/)) {
      mstart = pos + RSTART - 1
      mlen = RLENGTH
      is_img = (mstart > 1 && substr(line, mstart - 1, 1) == "!")
      token = substr(line, mstart, mlen)
      pos = mstart + mlen
      if (is_img) continue
      sub(/^\[[^\[\]]*\]\(/, "", token)
      sub(/\)$/, "", token)
      # Take first whitespace-delimited token (drops optional link title)
      gsub(/^[[:space:]]+/, "", token)
      sub(/[[:space:]].*$/, "", token)
      if (token != "") {
        printf "%d\t%s\n", NR, token
      }
    }
  }
  ' "$file")"

  while IFS=$'\t' read -r lineno raw; do
    [ -n "$lineno" ] || continue
    case "$raw" in
      *[\<\>]*) continue ;; # template placeholder like <path>
      \#*) continue ;;      # same-file anchor
    esac
    # External URI scheme (https:, http:, mailto:, etc.)
    grep -Eq '^[A-Za-z][A-Za-z0-9+.-]*:' <<<"$raw" && continue

    target="${raw%%#*}"
    target="${target%%\?*}"
    [ -n "$target" ] || continue

    link_count=$((link_count + 1))
    case "$target" in
      /*) resolved="./${target#/}" ;;
      *)
        if [ "$dir" = "." ]; then
          resolved="$target"
        else
          resolved="$dir/$target"
        fi
        ;;
    esac

    if [ ! -e "$resolved" ]; then
      printf '\033[31mFAIL\033[0m %s:%s — broken link: %s\n' "$file" "$lineno" "$raw"
      fail=1
    fi
  done <<<"$extracted"
done <<<"$files"

if [ "$fail" -ne 0 ]; then
  printf '\nBroken relative links found. Fix the path or remove the dead link.\n'
  exit 1
fi
printf 'Links ok (%d file(s), %d relative link(s) checked).\n' "$file_count" "$link_count"
