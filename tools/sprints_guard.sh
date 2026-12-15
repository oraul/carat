#!/bin/sh
# The guard against a returning sprint directory: the plans live in
# openspec/changes/NAME/plan.md and the deferred list in docs/deferred.md, so
# nothing may keep, track, cite, or read the old directory of sprint files.
# Usage: sh tools/sprints_guard.sh [ROOT]   ROOT defaults to the repository.
# It fails, one line "sprints guard: FAULT" each, when the directory exists or
# is tracked, when a document (any .md under docs/, README.md, CLAUDE.md) holds
# a backticked path into it or a path on a line inside a fenced code block, and
# when a file of tools/ or .claude/ holds a path into it; a plain text citation
# of a finished sprint in a document, a file of another name that starts the
# same (the retired sprints.tsv), and a pattern written split (as this script
# writes its own) pass. It prints
# "ok   sprints guard: ..." and exits 0 when nothing is found, 1 otherwise.
set -u
root=${1:-$(cd "$(dirname "$0")/.." && pwd)}
cd "$root" || exit 2
p="docs/sp""rints"
found=0

fault() { echo "sprints guard: $1"; found=1; }

[ ! -e "$p" ] || fault "the directory exists"
if git rev-parse --git-dir > /dev/null 2>&1 && [ -n "$(git ls-files "$p")" ]; then
  fault "a path is tracked"
fi
for f in $(find docs -name '*.md' 2> /dev/null | sort) README.md CLAUDE.md; do
  [ -f "$f" ] || continue
  hit=$(awk -F'`' -v p="$p" '
    /^[ \t]*(```|~~~)/ {
      rest = substr($0, match($0, /[`~]/))
      m = substr(rest, 1, 1)
      match(rest, /^[`~]+/)
      len = RLENGTH
      tail = substr(rest, len + 1)
      if (fence == "") { fence = m; flen = len }
      else if (fence == m && len >= flen && tail ~ /^[ \t]*$/) fence = ""
      next
    }
    fence != "" { if (match($0, p "(/|$)")) n++; next }
    { for (i = 2; i <= NF; i += 2) if (match($i, p "(/|$)")) n++ }
    END { print n + 0 }' "$f")
  [ "$hit" -eq 0 ] || fault "a backticked path in $f"
done
for f in $(grep -r -l -I -E "$p([^[:alnum:]_.]|\$)" tools .claude 2> /dev/null); do
  fault "a path in $f"
done
[ "$found" -eq 0 ] || exit 1
echo "ok   sprints guard: no directory, no tracked path, no backticked path, no read"
