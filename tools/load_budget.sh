#!/bin/sh
# The files a program loads, and the budget of them for the sampled test
# programs. Spinel inlines require_relative at compile time and analyzes every
# method of every file a program loads whether or not anything calls it, so
# the analysis of a test follows the files it requires (the change
# compile-root-cause). A program loads itself and every file it requires with
# require_relative, through other files too; a comment line requires none.
# Usage: sh tools/load_budget.sh count FILE   prints the number of files FILE loads
#        sh tools/load_budget.sh list FILE    prints them, FILE first, one per line
#        sh tools/load_budget.sh check [BUDGET]   reads the rows of BUDGET (default
#            tools/load_budget.txt), each a program and the files it may load, and
#            fails a program that loads more (narrow its requires), a program that
#            loads fewer (tighten its row: a budget is only ever tightened, never
#            raised), and a row of a program that is gone
# LOAD_BUDGET_ROOT names the tree it reads (default: the repository of this script).
# make tools-test runs the check on the repository (tools/tools_test.sh).
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=${LOAD_BUDGET_ROOT:-$(cd "$here/.." && pwd)}
cd "$root" || exit 2

# closure FILE: the files FILE loads, FILE first, one per line.
closure() {
  awk -v start="$1" '
    function norm(path,   n, parts, i, depth, stack, out) {
      n = split(path, parts, "/")
      depth = 0
      for (i = 1; i <= n; i++) {
        if (parts[i] == "" || parts[i] == ".") continue
        if (parts[i] == ".." && depth > 0) { depth--; continue }
        stack[++depth] = parts[i]
      }
      out = stack[1]
      for (i = 2; i <= depth; i++) out = out "/" stack[i]
      return out
    }
    BEGIN {
      head = 1; tail = 0
      queue[++tail] = norm(start); seen[queue[tail]] = 1
      while (head <= tail) {
        file = queue[head++]
        print file
        dir = file; sub(/[^\/]*$/, "", dir)
        while ((getline line < file) > 0) {
          if (line !~ /^[ \t]*require_relative[ \t]+["\x27][^"\x27]+["\x27]/) continue
          target = line
          sub(/^[ \t]*require_relative[ \t]+["\x27]/, "", target)
          sub(/["\x27].*$/, "", target)
          path = norm(dir target ".rb")
          if (!(path in seen)) { seen[path] = 1; queue[++tail] = path }
        }
        close(file)
      }
    }'
}

case ${1:-} in
  count) [ -n "${2:-}" ] || { echo "usage: sh tools/load_budget.sh count FILE" >&2; exit 2; }; closure "$2" | wc -l | tr -d ' ' ;;
  list) [ -n "${2:-}" ] || { echo "usage: sh tools/load_budget.sh list FILE" >&2; exit 2; }; closure "$2" ;;
  check)
    budget=${2:-tools/load_budget.txt}
    [ -f "$budget" ] || { echo "load budget: $budget does not exist" >&2; exit 1; }
    status=0
    while read -r program limit; do
      case $program in '' | '#'*) continue ;; esac
      if [ ! -f "$program" ]; then
        echo "$program has a row in $budget and does not exist"
        status=1
        continue
      fi
      loaded=$(closure "$program" | wc -l | tr -d ' ')
      if [ "$loaded" -gt "$limit" ]; then
        echo "$program loads $loaded files, over its budget of $limit: require only the files it names"
        status=1
      elif [ "$loaded" -lt "$limit" ]; then
        echo "$program loads $loaded files, under its budget of $limit: tighten the budget to $loaded"
        status=1
      fi
    done < "$budget"
    exit $status ;;
  *) echo "usage: sh tools/load_budget.sh count FILE | list FILE | check [BUDGET]" >&2; exit 2 ;;
esac
