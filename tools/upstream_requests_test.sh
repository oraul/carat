#!/bin/sh
# Tests the upstream requests of the change compile-root-cause: each cause of
# the slow compile that only Spinel can remove has an entry in
# docs/sprints/deferred.md with its reduced reproducer and its figures at the
# pin, and the entry is written to be offered to Spinel's maintainers with the
# figures (carat never pins a fork or an older Spinel).
# Usage: sh tools/upstream_requests_test.sh [GROUP...]   with no group, every group runs;
# groups: entries
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
DEFERRED=${UPSTREAM_DEFERRED:-$repo/docs/sprints/deferred.md}

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# entry CODE: the lines of the entry of docs/sprints/deferred.md whose heading
# ends in (CODE), its heading line first, up to the next heading.
entry() {
  awk -v c="($1)" '
    /^## / { on = (substr($0, length($0) - length(c) + 1) == c) }
    on { print }' "$DEFERRED"
}

# bullet TEXT LABEL: the text of the bullet "- LABEL: ..." of an entry.
bullet() {
  printf '%s\n' "$1" | sed -n "s/^- $2: //p" | head -n 1
}

# check_entry CODE: the entry has its heading once, the fields of every entry
# of the file, a reproducer, the probe that runs it (its group, its ratio at
# d6d4a5f0 and the band the ratio must stay in), its figures at d6d4a5f0, and
# what carat gains.
check_entry() {
  code=$1
  text=$(entry "$code")
  same "the file holds one entry whose heading ends in ($code)" 1 "$(count "$text" '^## ')"
  title=$(printf '%s\n' "$text" | sed -n 's/^## //p' | head -n 1)
  same "($code) the Heading bullet repeats the heading" "$title" "$(bullet "$text" Heading)"
  for label in From Source Where 'Accepted when' Entry; do
    same "($code) the entry has the bullet $label" 1 "$(count "$text" "^- $label: .{20,}")"
  done
  for label in Reproducer 'Figures at d6d4a5f0' Gain; do
    same "($code) the entry has the bullet $label" 1 "$(count "$text" "^- $label: .{40,}")"
  done
  probe=$(bullet "$text" Probe)
  same "($code) the Probe bullet names its group, its ratio, and its band" 1 "$(printf '%s\n' "$probe" | grep -c -E '^group upstream-[a-z]+ of tools/spinel_pin_test[.]sh, ratio [0-9][0-9.]* at d6d4a5f0 [(]band [0-9][0-9.]* to [0-9][0-9.]*[)]')"
  same "($code) the figures say seconds" 1 "$(count "$(bullet "$text" 'Figures at d6d4a5f0')" '[0-9] s')"
}

# group_entries: the causes only Spinel can remove, the missing cache of the
# analysis between runs (U1, since --incremental caches only the C units) and
# the regression of the analysis passes between the pin and the commit the
# bump named (U2, its first bad commit and its per-pass table), each have an
# entry with their reduced probe and their figures at d6d4a5f0.
group_entries() {
  check_entry U1
  fig=$(bullet "$(entry U1)" 'Figures at d6d4a5f0')
  case $fig in
    *--incremental*) ;;
    *) echo "fail: (U1) the figures do not say they were taken with --incremental"; fail=1 ;;
  esac
  check_entry U2
  text=$(entry U2)
  same "(U2) the entry names the first bad commit" 1 "$(count "$text" '^- First bad commit: 6e15c4cf[0-9a-f]* ')"
  same "(U2) the table's head" 1 "$(count "$text" '^[|] pass [|] d6d4a5f0 ms [|] 5d4a2888 ms [|] times [|]$')"
  num='[0-9][0-9]*([.][0-9]+)?'
  same "(U2) the table has the six passes" 6 "$(count "$text" "^[|] (infer_param_types_settle|infer_write_types|analysis_fixpoint|an_late_widen|an_method_backstops|an_cls_facts) [|] $num [|] $num [|] $num [|]\$")"
}

groups=${*:-entries}
for g in $groups; do
  case $g in
    entries) group_entries ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   upstream requests: $g"
done
