#!/usr/bin/env bash
# ai-docs: v1 — vendored file, do not edit here. Bump on every change to this file.
# Reports stale docs and pending reviews (OKF-inspired freshness check):
#   1. docs/MEMORY.md entries older than --max-age days (default 180)
#   2. docs/REFERENCES.md "Links checked: YYYY-MM-DD" older than --max-age days
#   3. docs/DESIGN.md ADRs still marked Status: Proposed
#   4. Review-by: YYYY-MM-DD dates reached or passed in root/docs markdown
#
# Exits 0 by default (stale means "check again", not "false"); pass --strict to exit 1.
set -uo pipefail

strict=0
max_age=180
today="${FRESHNESS_TODAY:-$(date -u +%Y-%m-%d)}"

while [ $# -gt 0 ]; do
  case "$1" in
    --strict) strict=1; shift ;;
    --today)
      [ $# -ge 2 ] || { printf 'missing value for --today\n' >&2; exit 2; }
      today="$2"; shift 2 ;;
    --max-age)
      [ $# -ge 2 ] || { printf 'missing value for --max-age\n' >&2; exit 2; }
      max_age="$2"; shift 2 ;;
    -h|--help) sed -n '3,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) printf 'unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' <<<"$today" \
  || { printf 'invalid --today date (expected YYYY-MM-DD): %s\n' "$today" >&2; exit 2; }
grep -Eq '^[0-9]+$' <<<"$max_age" \
  || { printf 'invalid --max-age (expected integer days): %s\n' "$max_age" >&2; exit 2; }

files=""
for f in README.md AGENTS.local.md; do
  [ -f "$f" ] && files="$files$f"$'\n'
done
if [ -d docs ]; then
  found="$(find docs \( -type f -o -type l \) -name '*.md' 2>/dev/null \
    | grep -v '^docs/private/' | grep -v '^docs/archive/' | sort)" || found=""
  [ -n "$found" ] && files="$files$found"$'\n'
fi

if [ -z "$files" ]; then
  printf 'Freshness ok.\n'
  exit 0
fi

file_args=()
while IFS= read -r f; do
  [ -n "$f" ] && file_args+=("$f")
done <<<"$files"

# Run all four checks in POSIX awk using Julian Day Number math (portable across macOS and Linux).
# shellcheck disable=SC2016
out="$(awk -v today="$today" -v max_age="$max_age" '
function jdn(ymd,   a, y, m, d, t) {
  split(ymd, a, "-")
  y = a[1] + 0; m = a[2] + 0; d = a[3] + 0
  t = int((14 - m) / 12)
  y = y + 4800 - t
  m = m + 12 * t - 3
  return d + int((153 * m + 2) / 5) + 365 * y + int(y / 4) - int(y / 100) + int(y / 400) - 32045
}
function flush_adr() {
  if (adr_name != "" && adr_proposed) {
    printf "proposed: %s:%d — %s is still Status: Proposed\n", FILENAME, adr_line, adr_name
    findings++
  }
  adr_name = ""; adr_line = 0; adr_proposed = 0
}
BEGIN {
  today_jdn = jdn(today)
  findings = 0
}
FNR == 1 {
  if (prev_file == "docs/DESIGN.md") flush_adr()
  prev_file = FILENAME
  in_comment = 0
  in_fence = 0
}
{
  line = $0
  # Strip fenced code blocks
  if (line ~ /^[[:space:]]*(```|~~~)/) {
    in_fence = !in_fence
    next
  }
  if (in_fence) next

  # Strip HTML comments (single-line and multi-line)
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
  if (line ~ /^[[:space:]]*$/) next

  # 1. MEMORY.md entries older than max_age days
  if (FILENAME == "docs/MEMORY.md" && line ~ /^- [0-9]{4}-[0-9]{2}-[0-9]{2}/) {
    d = substr(line, 3, 10)
    age = today_jdn - jdn(d)
    if (age > max_age) {
      printf "stale: %s:%d — entry from %s (%dd old, > %dd)\n", FILENAME, FNR, d, age, max_age
      findings++
    }
  }

  # 2. REFERENCES.md "Links checked: YYYY-MM-DD" older than max_age days
  if (FILENAME == "docs/REFERENCES.md" && line ~ /^Links checked:[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}/) {
    tmp = line
    sub(/^Links checked:[[:space:]]*/, "", tmp)
    d = substr(tmp, 1, 10)
    age = today_jdn - jdn(d)
    if (age > max_age) {
      printf "stale: %s:%d — links last checked %s (%dd ago, > %dd)\n", FILENAME, FNR, d, age, max_age
      findings++
    }
  }

  # 3. DESIGN.md ADRs still Status: Proposed
  if (FILENAME == "docs/DESIGN.md") {
    if (line ~ /^## /) {
      flush_adr()
      adr_name = substr(line, 4)
      adr_line = FNR
    } else if (adr_name != "" && line ~ /^- \*\*Status:\*\*/ && line ~ /Proposed/) {
      adr_proposed = 1
    }
  }

  # 4. Review-by: YYYY-MM-DD anywhere in root/docs markdown
  if (line ~ /^(-[[:space:]]+)?(\*\*)?Review-by:(\*\*)?[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}/) {
    tmp = line
    sub(/^(-[[:space:]]+)?(\*\*)?Review-by:(\*\*)?[[:space:]]*/, "", tmp)
    d = substr(tmp, 1, 10)
    if (today_jdn >= jdn(d)) {
      printf "review: %s:%d — Review-by %s reached\n", FILENAME, FNR, d
      findings++
    }
  }
}
END {
  if (prev_file == "docs/DESIGN.md") flush_adr()
  printf "__COUNT__=%d\n", findings
}
' "${file_args[@]}")"

count="${out##*__COUNT__=}"
report="${out%__COUNT__=*}"
[ -n "$report" ] && printf '%s' "$report"

if [ "${count:-0}" -eq 0 ]; then
  printf 'Freshness ok.\n'
  exit 0
fi

printf '\nFreshness: %d item(s) to review.\n' "$count"
[ "$strict" -eq 1 ] && exit 1
exit 0
