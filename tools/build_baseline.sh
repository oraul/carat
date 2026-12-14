#!/bin/sh
# The build-time baseline: the rows of the table the Spinel bump recorded in
# docs/spinel-notes.md, one per compile, taken the same way by every sprint.
# A row holds the pin of the toolchain that ran it, the compile (one test or
# the runner), the cache (cold, warm, or after a one-line edit), the wall
# seconds, and the milliseconds of the phases of SP_TIMING=1's report:
# frontend, the sum of every an_ phase, the analysis phase itself (the
# whole of Spinel's analysis, which the sum is not: the an_ phases leave out
# the passes of analysis_fixpoint and analysis_renarrow, so it reads as
# about half of it), an_cls_facts, analysis_fixpoint, codegen_program, and
# cc_compile; then the bytes of the C the compile generated and the number
# of slots --warn-widen printed and the peak memory of the compile, in
# megabytes: the high-water mark of the Spinel process (VmHWM of its
# /proc status, sampled while it runs), "?" where there is no /proc.
#
# Usage:
#   tools/build_baseline.sh header
#       print the head of the table
#   tools/build_baseline.sh row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED [PEAK]
#       print one row from the phase report file REPORT, "?" for a phase the
#       report lacks, each figure rounded to whole milliseconds, PEAK (the
#       megabytes of the peak memory) last, "?" when not given
#   tools/build_baseline.sh run TEST ROOT EDIT DIR FLAGS...
#       from the root of a tree: compile the test program TEST and the
#       compile root ROOT (the test runner) each cold, warm, and after a
#       one-line edit of the file EDIT, in a copy of the tree under DIR, and
#       print the head and the six rows; FLAGS are the compiler flags after
#       the root, those of make test-one and make test-build; run through
#       make build-baseline. BASELINE_KEEP=1 keeps the copy and the caches.
#       BASELINE_COUNT_SCOPE=1 counts the slots outside RBS_WIDEN_SCOPE and
#       fails none of them (the before rows); without it there is no scope.
set -u

here=$(cd "$(dirname "$0")" && pwd)

usage() {
  echo "usage: tools/build_baseline.sh header" >&2
  echo "       tools/build_baseline.sh row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED [PEAK]" >&2
  echo "       tools/build_baseline.sh run TEST ROOT EDIT DIR FLAGS..." >&2
  exit 2
}

header() {
  echo "| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |"
  echo "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"
}

# row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED
row() {
  awk -v pin="$1" -v compile="$2" -v cache="$3" -v wall="$4" -v cbytes="$6" -v widened="$7" -v peak="${8:-?}" '
    /^spinel-timing: phase=/ {
      name = $2
      sub(/^phase=/, "", name)
      v = ""
      for (i = 3; i <= NF; i++) if ($i ~ /^ms=/) { v = substr($i, 4); break }
      if (v == "") next
      if (name ~ /^an_/) { an += v; has_an = 1 }
      val[name] = v
      seen[name] = 1
    }
    function fmt(name) { return seen[name] ? sprintf("%.0f", val[name]) : "?" }
    END {
      printf "| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n", pin, compile, cache, wall, \
        fmt("frontend"), has_an ? sprintf("%.0f", an) : "?", fmt("analysis"), fmt("an_cls_facts"), fmt("analysis_fixpoint"), \
        fmt("codegen_program"), fmt("cc_compile"), cbytes, widened, peak
    }' "$5"
}


# copy_tree SRC WORK DEST: every top-level entry of SRC into DEST,
# leaving out the VCS directory, the build output, the toolchain's tmp, the
# packed dist, and WORK, the directory the baseline works in, which may sit
# anywhere under SRC.
copy_tree() {
  for entry in "$1"/* "$1"/.[!.]*; do
    [ -e "$entry" ] || continue
    case ${entry##*/} in .git|build|tmp|dist) continue ;; esac
    case "$2/" in "$entry"/*) continue ;; esac
    cp -R "$entry" "$3/"
  done
}

# refuse WHAT VALUE WHY: say why run takes no such value, and stop.
refuse() {
  echo "build-baseline: refusing $1 '$2': $3" >&2
  exit 2
}

# canon PATH: the absolute PATH with its empty and . components dropped, so
# the root is the empty text and a directory has no trailing slash.
canon() {
  printf '%s\n' "$1" | awk -F/ '{ out = ""; for (i = 1; i <= NF; i++) if ($i != "" && $i != ".") out = out "/" $i; print out }'
}

# real PATH NAME: sets resolved to the canonical absolute PATH with every
# symlink of its existing part resolved and the components that do not
# exist yet appended as they are; a link to nowhere among them is refused,
# naming NAME as DIR. It sets a variable, since refuse must exit this shell.
real() {
  r=$(canon "$1")
  rest=
  while [ ! -d "${r:-/}" ]; do
    [ ! -L "$r" ] || refuse DIR "$2" "it holds a link to nowhere"
    rest=/${r##*/}$rest
    r=${r%/*}
  done
  resolved=$(canon "$(cd "${r:-/}" && pwd -P)$rest")
}

# check_pair D S NAME: refuse the canonical absolute directory D, which
# the user gave as NAME, unless it lies strictly below the build/ or tmp/
# of the tree S, also canonical. D and S are two arguments, since a path
# may hold a space.
check_pair() {
  case "$2/" in
    "$1"/*) refuse DIR "$3" "it is the tree or holds it" ;;
  esac
  case "$1/" in
    "$2"/tmp/.*) refuse DIR "$3" "it lies in a hidden directory of tmp/" ;;
    "$2"/build/?*/|"$2"/tmp/?*/) ;;
    "$2"/build/|"$2"/tmp/) refuse DIR "$3" "it is build/ or tmp/ itself" ;;
    "$2"/*) refuse DIR "$3" "it lies in the tree outside build/ and tmp/" ;;
    *) refuse DIR "$3" "it lies outside the tree, not below its build/ or tmp/" ;;
  esac
}

# check_values SRC DIR EDIT: stop before anything is removed or written
# unless DIR is a place run may empty and EDIT a file inside the copy. DIR
# holds only A-Za-z0-9._/- and no .. component, so it names one place. It
# is refused when it is the tree or a directory that holds it (the root
# too), and when, once its links are resolved, it is not strictly below
# the tree's build/ or tmp/, where the tree's own build output lives: not
# build/ or tmp/ themselves, not a hidden directory of tmp/ (the
# toolchain, the Spinel checkout, the worktrees of the deliveries), and
# not a directory of the tree elsewhere. A place outside the tree, a
# system directory among them, is refused too, since run empties DIR. EDIT
# does not start with / and has no .. component, does not start in .git,
# build, tmp, or dist (the copy leaves them out), and is no symlink and
# has none among its directories, so the edit stays in the copy.
check_values() {
  [ -n "$2" ] || refuse DIR "$2" "it is empty"
  case $2 in
    *[!A-Za-z0-9._/-]*) refuse DIR "$2" "it holds a character outside A-Za-z0-9._/-" ;;
  esac
  case /$2/ in
    */../*) refuse DIR "$2" "it holds a .. component" ;;
  esac
  case $3 in
    /*) refuse EDIT "$3" "it starts with /" ;;
  esac
  case /$3/ in
    */../*) refuse EDIT "$3" "it holds a .. component" ;;
  esac
  case $(canon "/$3") in
    /.git|/.git/*|/build|/build/*|/tmp|/tmp/*|/dist|/dist/*)
      refuse EDIT "$3" "the copy of the tree leaves out .git, build, tmp, and dist" ;;
  esac
  p=$1
  links=$(printf '%s\n' "$3" | tr / '\n' | while IFS= read -r part; do
    p=$p/$part
    [ ! -L "$p" ] || echo link
  done)
  [ -z "$links" ] || refuse EDIT "$3" "it is or holds a symlink"
  case $2 in /*) d=$2 ;; *) d=$1/$2 ;; esac
  d=$(canon "$d")
  s=$(canon "$1")
  real "$d" "$2"
  dp=$resolved
  sp=$(canon "$(cd "$1" && pwd -P)")
  check_pair "$d" "$s" "$2"
  check_pair "$dp" "$sp" "$2"
}

# run TEST ROOT EDIT DIR FLAGS...: the six compiles. The tree is copied
# into DIR/tree and every compile runs there, so the edit of the third
# compile of each root, a comment line after the first line of EDIT, which
# moves every line number of the file and so every unit that holds a method
# of it, is made in the copy and undone before the next root, never in the
# tree it was started from. Each root has a cache directory of its own under
# DIR, empty for its cold compile and the same for the warm and the edit
# compile, so the cache the build uses is never read or written. The
# compile is spinel with the flags of spin flags (read in the copy), the
# root, FLAGS, and -o, as make test-one and make test-build run it, with
# SP_TIMING=1; SPINEL_SKIP_BUILD_IF names a script that Spinel runs with the
# generated C before the C compiler, which records its size and answers 1, so
# the build goes on without a second analysis for -c. The copy and the caches
# go at the end unless BASELINE_KEEP is set; the logs stay.
run() {
  [ $# -ge 5 ] || usage
  test_root=$1
  runner_root=$2
  edit=$3
  dir=$4
  shift 4
  src=$(pwd)
  check_values "$src" "$dir" "$edit"
  case $dir in /*) ;; *) dir=$src/$dir ;; esac
  [ -f "$edit" ] || { echo "build-baseline: $edit is not a file" >&2; exit 2; }
  rm -rf "$dir"
  mkdir -p "$dir/out" "$dir/tree"
  tree=$dir/tree
  if [ -z "${BASELINE_KEEP:-}" ]; then
    trap 'rm -rf "$dir/tree" "$dir"/cache-*' EXIT
  fi
  compile_pid=
  trap 'kill "$compile_pid" 2> /dev/null; exit 130' INT
  trap 'kill "$compile_pid" 2> /dev/null; exit 143' TERM
  copy_tree "$src" "$dir" "$tree"
  hook=$dir/hook.sh
  quoted=$(printf '%s' "$dir/cbytes" | sed "s/'/'\\\\''/g")
  printf '#!/bin/sh\nwc -c < "$2" | tr -d " " > '"'%s'"'\nexit 1\n' "$quoted" > "$hook"
  pin=$(spinel -v 2> /dev/null | sed -n 's/.*(\([0-9a-f]\{8\}\).*/\1/p' | head -n 1)
  flags=$(cd "$tree" && spin flags)
  header
  for pair in "one test:$test_root:one" "runner:$runner_root:runner"; do
    label=${pair%%:*}
    rest=${pair#*:}
    root=${rest%%:*}
    name=${rest#*:}
    cache=$dir/cache-$name
    rm -rf "$cache"
    mkdir -p "$cache"
    for state in cold warm edit; do
      if [ "$state" = edit ]; then
        cp "$tree/$edit" "$dir/edit.orig" &&
          awk 'NR == 1 { print; print "# build-baseline: a one-line edit"; next } { print }' "$dir/edit.orig" > "$tree/$edit" || {
          echo "build-baseline: the edit of $edit failed in the copy" >&2
          exit 1
        }
      fi
      rm -f "$dir/cbytes"
      log=$dir/$name-$state.log
      echo "build-baseline: $root, $state" >&2
      start=$(date +%s)
      # The compile runs in the background, exec'd so that its process is
      # Spinel's own, whose high-water mark of memory is read while it runs.
      # shellcheck disable=SC2086
      (cd "$tree" && exec env SP_TIMING=1 SPINEL_CACHE_DIR="$cache" SPINEL_SKIP_BUILD_IF="$hook" spinel $flags "$root" "$@" -o "$dir/out/$name") 2> "$log" &
      compile_pid=$!
      peak_kb=
      while kill -0 "$compile_pid" 2> /dev/null; do
        kb=$(sed -n 's/^VmHWM:[[:space:]]*\([0-9][0-9]*\) kB.*/\1/p' "/proc/$compile_pid/status" 2> /dev/null)
        [ -z "$kb" ] || peak_kb=$kb
        sleep 0.2 2> /dev/null || sleep 1
      done
      wait "$compile_pid"
      status=$?
      compile_pid=
      peak=?
      [ -z "$peak_kb" ] || peak=$(((peak_kb + 512) / 1024))
      end=$(date +%s)
      [ "$state" != edit ] || mv "$dir/edit.orig" "$tree/$edit" || {
        echo "build-baseline: the edit of $edit was not undone in the copy" >&2
        exit 1
      }
      # the guard names a refusal (--strict-rbs) and a widened slot, and fails
      # the baseline on either
      # the widening scope of the environment counts only on
      # BASELINE_COUNT_SCOPE=1 (the before rows, which count what a tree
      # that predates the guard widens and fail none of it)
      count=
      [ "${BASELINE_COUNT_SCOPE:-}" != 1 ] || count=--count-scope
      if ! sh "$here/spinel_warnings.sh" check ${count:+"$count"} "build-baseline: $root, $state" "$log"; then
        echo "build-baseline: $root did not pass the guard" >&2
        exit 1
      fi
      if [ "$status" != 0 ]; then
        tail -n 20 "$log" >&2
        echo "build-baseline: $root did not compile" >&2
        exit 1
      fi
      widened=$(grep -c 'widened to untyped' "$log")
      cbytes=$(cat "$dir/cbytes" 2> /dev/null || echo "?")
      row "${pin:-unknown}" "$label" "$state" "$((end - start))" "$log" "$cbytes" "$widened" "$peak"
    done
  done
}

case "${1:-}" in
  header) [ $# -eq 1 ] || usage; header ;;
  row) [ $# -eq 8 ] || [ $# -eq 9 ] || usage; shift; row "$@" ;;
  run) shift; run "$@" ;;
  *) usage ;;
esac
