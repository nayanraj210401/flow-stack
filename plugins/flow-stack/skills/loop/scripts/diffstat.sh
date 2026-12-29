#!/usr/bin/env bash
# diffstat.sh: how much code this change adds vs removes (uncommitted, vs HEAD).
#   diffstat.sh [glob ...]    limit to repo-relative globs (e.g. a slice's fence)
# Prints:  added=<n> removed=<n> net=<n> changed=<n> new_files=<n> deleted_files=<n>
# followed by per-file rows. .flow/ is always excluded.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "diffstat: needs a git repo" >&2; exit 2; }
cd "$root"
. "$here/../../../hooks/lib.sh"
specs=("." ":(exclude).flow")
# Fences match the way the fence hook does (glob_match: * crosses /), not as git pathspecs.
want() { local g; [ ${#globs[@]} -eq 0 ] && return 0; for g in "${globs[@]}"; do glob_match "$1" "$g" && return 0; done; return 1; }
globs=("$@")
# A rename counts when either side is in the fence: -z gives "a r <empty>" then the old and new paths.
tracked() {
  local a r p old
  while IFS=$'\t' read -r -d '' a r p; do
    old=""; [ -n "$p" ] || { IFS= read -r -d '' old; IFS= read -r -d '' p; }
    want "$p" || { [ -n "$old" ] && want "$old"; } || continue
    [ "$a" = - ] && a=0; [ "$r" = - ] && r=0
    printf '%s\t%s\t%s\tM\n' "$a" "$r" "$p"
  done
}

rows="$({
  git diff --numstat -z -M HEAD -- "${specs[@]}" 2>/dev/null | tracked
  git -c core.quotepath=off ls-files --others --exclude-standard -- "${specs[@]}" 2>/dev/null | while IFS= read -r f; do
    want "$f" || continue
    n="$(git diff --numstat --no-index /dev/null "$f" 2>/dev/null | cut -f1)"   # numstat count, like tracked files; "-" = binary
    printf '%s\t0\t%s\tA\n' "$([ "${n:--}" = - ] && echo 0 || echo "$n")" "$f"
  done
})"
deleted="$(git -c core.quotepath=off diff --diff-filter=D --name-only -M HEAD -- "${specs[@]}" 2>/dev/null | while IFS= read -r f; do want "$f" && echo x; done | wc -l | tr -d ' ')"

awk -F'\t' -v del="$deleted" '
  NF >= 3 { a += $1; r += $2; if ($4 == "A") n++; rows[++k] = sprintf("  %+5d %-5s %s%s", $1 - $2, "-" $2, $3, ($4 == "A" ? "  (new)" : "")) }
  END {
    printf "added=%d removed=%d net=%+d changed=%d new_files=%d deleted_files=%d\n", a, r, a - r, a + r, n, del
    for (i = 1; i <= k; i++) print rows[i]
  }' <<<"$rows"
