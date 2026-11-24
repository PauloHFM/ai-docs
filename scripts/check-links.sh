#!/usr/bin/env bash
# ai-docs: v2 — vendored file, do not edit here. Bump on every change to this file.
# Verifies relative Markdown links [text](target) resolve to real files in the repo.
# For missing gitignored targets inside a git repo, checks the ignored root (shortest
# ignored ancestor directory): fails if that root exists on disk, counts as local-only
# if absent or if only the file itself is ignored. Outside git, missing targets fail.
# Checks README.md, AGENTS.md, AGENTS.local.md, and docs/**/*.md (skipping docs/private/,
# docs/archive/, code blocks, comments, external URIs, and #anchors).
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

missing_file="$(mktemp)"
ignored_file="$(mktemp)"
existing_dirs_file="$(mktemp)"
trap 'rm -f "$missing_file" "$ignored_file" "$existing_dirs_file"' EXIT

file_count=0
link_count=0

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
      printf '%s\t%s\t%s\t%s\n' "$file" "$lineno" "$raw" "$resolved" >> "$missing_file"
    fi
  done <<<"$extracted"
done <<<"$files"

local_only=0
fail=0

if [ -s "$missing_file" ]; then
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    # Emit each unique normalized target plus its ancestor directories (trailing `/`)
    # so git check-ignore reveals both whether the target is ignored and its ignored root.
    # shellcheck disable=SC2016
    awk -F '\t' '
      function norm_path(p,   trail, n, parts, i, top, stk, res) {
        trail = (substr(p, length(p), 1) == "/") ? "/" : ""
        n = split(p, parts, "/")
        top = 0
        for (i = 1; i <= n; i++) {
          if (parts[i] == "" || parts[i] == ".") continue
          if (parts[i] == "..") {
            if (top > 0 && stk[top] != "..") top--
            else stk[++top] = ".."
          } else {
            stk[++top] = parts[i]
          }
        }
        if (top == 0) return "."
        res = stk[1]
        for (i = 2; i <= top; i++) res = res "/" stk[i]
        return res trail
      }
      function emit(cand) {
        if (!(cand in seen)) { seen[cand] = 1; print cand }
      }
      {
        np = norm_path($4)
        if (np == "." || substr(np, 1, 3) == "../" || np == "..") next
        emit(np)
        base = np
        sub(/\/$/, "", base)
        n = split(base, parts, "/")
        anc = ""
        for (i = 1; i < n; i++) {
          anc = (anc == "") ? parts[i] : anc "/" parts[i]
          emit(anc "/")
        }
      }
    ' "$missing_file" | git check-ignore --stdin > "$ignored_file" 2>/dev/null || true

    while IFS= read -r ig; do
      case "$ig" in
        */) [ -d "$ig" ] && printf '%s\n' "$ig" >> "$existing_dirs_file" ;;
      esac
    done < "$ignored_file"
  fi

  # Partition missing targets: non-ignored or under an existing ignored root -> FAIL;
  # under an absent ignored root or ignored as a file only -> local-only.
  # Read files in BEGIN so an empty ignored/existing_dirs file never triggers NR == FNR.
  # shellcheck disable=SC2016
  res="$(awk -F '\t' -v ig="$ignored_file" -v ed="$existing_dirs_file" '
    function norm_path(p,   trail, n, parts, i, top, stk, res) {
      trail = (substr(p, length(p), 1) == "/") ? "/" : ""
      n = split(p, parts, "/")
      top = 0
      for (i = 1; i <= n; i++) {
        if (parts[i] == "" || parts[i] == ".") continue
        if (parts[i] == "..") {
          if (top > 0 && stk[top] != "..") top--
          else stk[++top] = ".."
        } else {
          stk[++top] = parts[i]
        }
      }
      if (top == 0) return "."
      res = stk[1]
      for (i = 2; i <= top; i++) res = res "/" stk[i]
      return res trail
    }
    BEGIN {
      while ((getline line < ig) > 0) ignored[line] = 1
      close(ig)
      while ((getline line < ed) > 0) existing_dir[line] = 1
      close(ed)
    }
    {
      np = norm_path($4)
      if (!(np in ignored)) {
        printf "FAIL\t%s\t%s\t%s\n", $1, $2, $3
        broken++
        next
      }
      base = np
      sub(/\/$/, "", base)
      n = split(base, parts, "/")
      anc = ""
      root = ""
      for (i = 1; i < n; i++) {
        anc = (anc == "") ? parts[i] : anc "/" parts[i]
        if ((anc "/") in ignored) {
          root = anc "/"
          break
        }
      }
      if (root != "" && (root in existing_dir)) {
        printf "FAIL\t%s\t%s\t%s\n", $1, $2, $3
        broken++
      } else {
        local_only++
      }
    }
    END { printf "COUNTS\t%d\t%d\n", local_only + 0, broken + 0 }
  ' "$missing_file")"

  while IFS=$'\t' read -r kind a b c; do
    case "$kind" in
      FAIL)
        printf '\033[31mFAIL\033[0m %s:%s — broken link: %s\n' "$a" "$b" "$c"
        fail=1
        ;;
      COUNTS)
        local_only="$a"
        ;;
    esac
  done <<<"$res"
fi

if [ "$fail" -ne 0 ]; then
  printf '\nBroken relative links found. Fix the path or remove the dead link.\n'
  exit 1
fi

if [ "$local_only" -gt 0 ]; then
  printf 'Links ok (%d file(s), %d relative link(s) checked, %d local-only).\n' \
    "$file_count" "$link_count" "$local_only"
else
  printf 'Links ok (%d file(s), %d relative link(s) checked).\n' "$file_count" "$link_count"
fi
