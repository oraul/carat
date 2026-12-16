#!/bin/sh
# Where the widened slots start: the slots Spinel's --warn-widen prints, per
# file and per origin, split into the test side (test/, carat/testing.rb,
# carat/test_support.rb, carat/doubles/) and carat's own code.
#
# Spinel types a method's parameters once for the whole program, so an
# untyped value a test hands a carat method widens that method for every
# test. A warning names the slot and its notes the chain back to the value:
#   spinel: FILE:LINE:COL: warning: parameter `x` of `f` widened to untyped (...)
#   spinel: FILE:LINE:COL: note: returned `g(x)` is untyped
#   spinel: FILE:LINE:COL: note: from `h` is untyped -- born here: ...
#   spinel: note: untraced: no record of what widened it
# The slot's file is the file of the warning; its origin is the file of the
# last note that has a location, the hop where the value was born, and the
# slot's own file when the chain has none (untraced, never bound, by
# construction, or no note). A path outside the repository (an absolute one,
# the toolchain's builtins) is the toolchain's side, a path of the test side
# above the test side, and any other path carat's own.
#
# Usage:
#   tools/widen_origins.sh count TOP [FILE...]
#       read the --warn-widen output of the files (standard input with none)
#       and print: the slots (each warning once; the places they are at, the
#       warnings that repeat counted once), the slots by the side of the
#       origin and by the side of the file, the warnings that say a pin is
#       not applied or dropped, and the TOP files and TOP origins with most
#       slots (0 prints all of them)
#   tools/widen_origins.sh run ROOT TOP DIR FLAGS...
#       from the root of a tree: compile ROOT with spin flags, FLAGS, and -o
#       DIR/NAME.c, SP_TIMING=1 on, keep the log as DIR/NAME.log, and print
#       the root, the builds of the elaboration (an_elab_points), the
#       count, and the slots counted apart by cause (tools/spinel_warnings.sh
#       classes); run through make widen-origins
set -u

here=$(cd "$(dirname "$0")" && pwd)

usage() {
  echo "usage: tools/widen_origins.sh count TOP [FILE...]" >&2
  echo "       tools/widen_origins.sh run ROOT TOP DIR FLAGS..." >&2
  exit 2
}

# count TOP [FILE...]
count() {
  [ $# -ge 1 ] || usage
  case $1 in ''|*[!0-9]*) usage ;; esac
  top=$1
  shift
  if [ $# -eq 0 ]; then
    cat
  else
    for f in "$@"; do cat "$f" 2> /dev/null; done
  fi | LC_ALL=C awk -v top="$top" '
    function side(p) {
      if (p ~ /^\//) return "toolchain"
      if (p ~ /^(test\/|carat\/testing\.rb$|carat\/test_support\.rb$|carat\/doubles\/)/) return "test"
      return "carat"
    }
    function located(line,    p) {
      if (!match(line, /^spinel: [^ :]+:[0-9]+:[0-9]+: /)) return ""
      p = substr(line, 9, RLENGTH - 8)
      sub(/:[0-9]+:[0-9]+: $/, "", p)
      sub(/^\.\//, "", p)
      return p
    }
    function settle() {
      if (!open) return
      byfile[file]++
      byorigin[origin]++
      fside[side(file)]++
      oside[side(origin)]++
      open = 0
    }
    # sorted: the keys of the array in order of count, largest first, then
    # name, into the array order; returns how many
    function sorted(arr, order,    k, n, i, j, t) {
      n = 0
      for (k in arr) order[++n] = k
      for (i = 2; i <= n; i++) {
        t = order[i]
        for (j = i - 1; j >= 1 && (arr[order[j]] < arr[t] || (arr[order[j]] == arr[t] && order[j] > t)); j--) order[j + 1] = order[j]
        order[j + 1] = t
      }
      return n
    }
    function list(arr,    order, n, i) {
      n = sorted(arr, order)
      if (top > 0 && n > top) n = top
      for (i = 1; i <= n; i++) printf "%6d %s\n", arr[order[i]], order[i]
    }
    /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?warning: / {
      settle()
      p = located($0)
      if (p != "" && $0 ~ /widened to untyped/) {
        slots++
        if (!($0 in seen)) { seen[$0] = 1; distinct++ }
        file = p
        origin = p
        open = 1
      } else if ($0 ~ /not applied|dropped/) {
        pins++
      }
      next
    }
    /^spinel: [^ :]+:[0-9]+:[0-9]+: note: / {
      if (open) origin = located($0)
      next
    }
    END {
      settle()
      printf "widened: %d (%d distinct)\n", slots, distinct
      printf "by origin: test %d, carat %d, toolchain %d\n", oside["test"], oside["carat"], oside["toolchain"]
      printf "by file: test %d, carat %d, toolchain %d\n", fside["test"], fside["carat"], fside["toolchain"]
      printf "pins not applied or dropped: %d\n", pins
      print "per file:"
      list(byfile)
      print "per origin:"
      list(byorigin)
    }'
}

# run ROOT TOP DIR FLAGS...
run() {
  [ $# -ge 3 ] || usage
  root=$1
  top=$2
  dir=$3
  shift 3
  name=$(printf '%s\n' "$root" | sed 's/\.rb$//; s#[/ ]#_#g')
  mkdir -p "$dir"
  log=$dir/$name.log
  flags=$(spin flags)
  echo "widen-origins: $root" >&2
  # shellcheck disable=SC2086
  if ! SP_TIMING=1 spinel $flags "$root" "$@" -o "$dir/$name.c" 2> "$log"; then
    # the guard names a refusal (--strict-rbs); the tail is what else it said,
    # without the lines the guard printed
    sh "$here/spinel_warnings.sh" check "widen-origins: $root" "$log" || true
    grep -v -E '^spinel-timing|^spinel: (.*: )?(warning|note): |^spinel: ([^ ]+: )?--strict-rbs: ' "$log" | tail -n 20 >&2
    echo "widen-origins: $root did not compile" >&2
    exit 1
  fi
  builds=$(sed -n 's/^spinel-timing: phase=an_elab_points .* builds=\([0-9]*\).*/\1/p' "$log" | head -n 1)
  echo "root: $root"
  echo "elaboration builds: ${builds:-?}"
  count "$top" "$log"
  # the slots the guard counts apart, by cause (tools/spinel_warnings.sh classes)
  sh "$here/spinel_warnings.sh" classes --top "$top" "widen-origins: $root" "$log"
  # the report is printed; the guard fails the target on a slot that starts
  # in carat's code or a --strict-rbs error
  sh "$here/spinel_warnings.sh" check "widen-origins: $root" "$log"
}

case "${1:-}" in
  count) shift; count "$@" ;;
  run) shift; run "$@" ;;
  *) usage ;;
esac
