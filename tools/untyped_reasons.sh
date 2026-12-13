#!/bin/sh
# The reasons on untyped: every `untyped` in a signature under carat/ is
# typed, or carries a short reason after the signature, as
#   #: (untyped) -> Integer # JSON values are mixed
#   # @rbs @items: Array[untyped] # a list of program objects
#   attr_reader :value #: untyped # a JSON value
# which Spinel reads as the same signature. The number of reasoned untyped is
# held in one place, UNTYPED_REASONS of test/lint.rb, and the tree may not
# have more, so the count only goes down. test/lint.rb checks the same rule
# line by line; this script is its quick form, with no compile.
#
# Usage:
#   tools/untyped_reasons.sh count DIR...        print the reasoned untyped
#   tools/untyped_reasons.sh bare DIR...         print each untyped with no
#                                                reason as FILE:LINE: TEXT,
#                                                fail when there is one
#   tools/untyped_reasons.sh held                print the held count
#   tools/untyped_reasons.sh check LIMIT DIR...  fail on a bare untyped or on
#                                                more reasoned ones than LIMIT
#   tools/untyped_reasons.sh recorded DESIGN DIR...
#                                                fail when the count DESIGN
#                                                records, in its section "The
#                                                reasons on untyped", is
#                                                below the tree's: the record
#                                                is a ceiling
set -u

usage() {
  echo "usage: tools/untyped_reasons.sh count DIR..." >&2
  echo "       tools/untyped_reasons.sh bare DIR..." >&2
  echo "       tools/untyped_reasons.sh held" >&2
  echo "       tools/untyped_reasons.sh check LIMIT DIR..." >&2
  echo "       tools/untyped_reasons.sh recorded DESIGN DIR..." >&2
  exit 2
}

# scan KIND DIR...: print the lines of the Ruby files of the directories, in
# order, that sign an untyped, KIND being reasoned or bare: FILE:LINE: TEXT.
# A line signs an untyped when the type after `#:` (a signature line, or the
# trailing one of an attr_*) or after `# @rbs` holds the word, before a `#`
# that starts the reason; the reason is a word after that `#`.
scan() {
  kind=$1
  shift
  find "$@" -name '*.rb' | LC_ALL=C sort | while IFS= read -r file; do
    LC_ALL=C awk -v kind="$kind" -v file="$file" '
      {
        s = $0
        sub(/^[ \t]+/, "", s)
        sub(/[ \t]+$/, "", s)
        text = ""
        if (s ~ /^#:/) text = substr(s, 3)
        else if (s ~ /^# @rbs /) text = substr(s, 8)
        else if (s ~ /^attr_/) {
          at = index(s, " #: ")
          if (at > 0) text = substr(s, at + 4)
        }
        if (text == "") next
        type = text
        reason = ""
        at = index(text, "#")
        if (at > 0) {
          type = substr(text, 1, at - 1)
          reason = substr(text, at + 1)
          gsub(/[ \t]/, "", reason)
        }
        if ((" " type " ") !~ /[^A-Za-z_]untyped[^A-Za-z_]/) next
        if ((reason != "") == (kind == "reasoned")) print file ":" NR ": " s
      }' "$file"
  done
}

# held: the count test/lint.rb holds, from the root of the repository.
held() {
  root=$(cd "$(dirname "$0")/.." && pwd)
  sed -n 's/^  UNTYPED_REASONS = \([0-9][0-9]*\)$/\1/p' "$root/test/lint.rb"
}

# recorded_count DESIGN: the first count of `N reasoned untyped` in the
# section "The reasons on untyped" of the design, empty when it has none.
recorded_count() {
  awk '/^## / { inside = ($0 == "## The reasons on untyped") } inside' "$1" | grep -o -E '[0-9]+ reasoned untyped' | head -n 1 | grep -o -E '^[0-9]+'
}

[ $# -ge 1 ] || usage
mode=$1
shift
case $mode in
  count)
    [ $# -ge 1 ] || usage
    scan reasoned "$@" | wc -l | tr -d ' '
    ;;
  bare)
    [ $# -ge 1 ] || usage
    out=$(scan bare "$@")
    [ -z "$out" ] && exit 0
    printf '%s\n' "$out"
    exit 1
    ;;
  held)
    held
    ;;
  check)
    [ $# -ge 2 ] || usage
    limit=$1
    shift
    case $limit in ''|*[!0-9]*) usage ;; esac
    status=0
    out=$(scan bare "$@")
    if [ -n "$out" ]; then
      printf '%s\n' "$out"
      status=1
    fi
    n=$(scan reasoned "$@" | wc -l | tr -d ' ')
    if [ "$n" -gt "$limit" ]; then
      echo "the tree has $n reasoned untyped, more than the $limit held"
      status=1
    elif [ "$n" -lt "$limit" ]; then
      echo "the tree has $n reasoned untyped, fewer than the $limit held: lower UNTYPED_REASONS"
    fi
    exit "$status"
    ;;
  recorded)
    [ $# -ge 2 ] || usage
    design=$1
    shift
    [ -f "$design" ] || { echo "$design does not exist"; exit 1; }
    found=$(recorded_count "$design")
    if [ -z "$found" ]; then
      echo "the design records no count of reasoned untyped"
      exit 1
    fi
    n=$(scan reasoned "$@" | wc -l | tr -d ' ')
    if [ "$found" -lt "$n" ]; then
      echo "the design records $found reasoned untyped, fewer than the $n of the tree"
      exit 1
    fi
    ;;
  *) usage ;;
esac
