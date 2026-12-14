#!/bin/sh
# Tests the build-time baseline of tools/build_baseline.sh and make
# build-baseline: the row a phase report gives, the compiles of one test and
# the runner in a copy of the tree, the target and its documents, the
# figures the design records, and the values of the directory and the edited
# file it refuses.
# Usage: sh tools/build_baseline_test.sh [GROUP...]   with no group, every group runs;
# groups: rows compiles target design refusals bare-dirs outside-dirs symlink-dirs
#         symlink-edit edit-left-out space-tree
# Run from the repository root.
set -u

here=$(cd "$(dirname "$0")" && pwd)
script="$here/build_baseline.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-baseline-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# squash: the table rows on the input with the blanks around each bar dropped.
squash() {
  sed 's/ *| */|/g; s/^ *//; s/ *$//'
}

# A phase report of the form SP_TIMING=1 prints: the an_ phases sum to
# 13032.4 ms (a pass line and the analysis total are not phases of the sum).
report_file() {
  cat > "$work/report" <<'REPORT'
spinel-timing: phase=frontend ms=333.4
spinel-timing: phase=an_elab_record ms=100.0
spinel-timing: phase=an_cls_facts ms=8382.0
spinel-timing: phase=analysis_fixpoint ms=15393.2 rounds=4
spinel-timing: phase=analysis_renarrow ms=2.0 rounds=2
spinel-timing: pass=an_latch_range_self_boxed ms=777.0 calls=3 changed=0
spinel-timing: phase=an_late_widen ms=4500.4
spinel-timing: phase=an_elab_points ms=50.0 builds=3 extends=0
spinel-timing: phase=analysis ms=19427.0
spinel-timing: phase=codegen_program ms=39120.4
spinel-timing: phase=cc_compile ms=16406.1 units=10 miss=10 jobs=4
REPORT
}

# group_rows: header prints the columns of the bump's table with the widened
# count, and row prints one compile's row from its report, wall seconds, C
# bytes, and widened count, each figure rounded to whole milliseconds, "?"
# for a phase the report lacks.
group_rows() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  report_file
  head=$(sh "$script" header 2>&1)
  same "header" "| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |" "$head"
  got=$(sh "$script" row d6d4a5f0 "one test" cold 59 "$work/report" 18718017 1171 2>&1)
  same "a row holds each column of the report" "| d6d4a5f0 | one test | cold | 59 | 333 | 13032 | 19427 | 8382 | 15393 | 39120 | 16406 | 18718017 | 1171 | ? |" "$got"
  grep -v 'cc_compile' "$work/report" > "$work/report.nocc"
  got=$(sh "$script" row 5d4a2888 runner warm 611 "$work/report.nocc" 61296303 0 2>&1)
  same "a phase the report lacks reads ?" "| 5d4a2888 | runner | warm | 611 | 333 | 13032 | 19427 | 8382 | 15393 | 39120 | ? | 61296303 | 0 | ? |" "$got"
  sh "$script" nonsense > /dev/null 2>&1
  same "an unknown command is refused with status 2" 2 "$?"
}

# A stub toolchain under $work/tc: spinel answers its version, and a compile
# logs where and how it ran (the call's number, its directory, its cache
# directory and whether that was empty, its root, whether the copy of
# carat/domain/buffer.rb holds the edit, its flags), writes its -o file, the
# report of SP_TIMING with every figure its call number times a constant,
# three widening warnings with their notes and one warning of another kind,
# and a C file of 100 plus its number bytes it hands to the script
# SPINEL_SKIP_BUILD_IF names, as Spinel does before the C compiler; STUB_STATUS
# makes it fail. spin flags names the include path of the directory it runs in.
stub_toolchain() {
  mkdir -p "$work/tc" "$work/stub"
  cat > "$work/tc/spinel" <<'STUB'
#!/bin/sh
if [ "${1:-}" = -v ]; then echo "spinel unreleased (abcdef0123) [gcc 13.3.0 (cc)]"; exit 0; fi
n=$(cat "$STUB_DIR/calls" 2> /dev/null || echo 0)
n=$((n + 1))
echo "$n" > "$STUB_DIR/calls"
empty=1
[ -z "$(ls -A "$SPINEL_CACHE_DIR" 2> /dev/null)" ] || empty=0
mkdir -p "$SPINEL_CACHE_DIR"
: > "$SPINEL_CACHE_DIR/unit"
edited=$(grep -c 'build-baseline' carat/domain/buffer.rb)
root=
out=
prev=
for a in "$@"; do
  case $a in *.rb) [ -n "$root" ] || root=$a ;; esac
  [ "$prev" = -o ] && out=$a
  prev=$a
done
echo "$n cwd=$PWD cache=$SPINEL_CACHE_DIR empty=$empty root=$root edited=$edited timing=${SP_TIMING:-} flags=$*" >> "$STUB_DIR/log"
[ -z "$out" ] || : > "$out"
cat >&2 <<REPORT
spinel-timing: phase=frontend ms=${n}00.0
spinel-timing: phase=an_cls_facts ms=${n}0.0
spinel-timing: phase=an_late_widen ms=$n.0
spinel-timing: phase=analysis ms=${n}50.0
spinel-timing: phase=analysis_fixpoint ms=$((n * 13)).0 rounds=2
spinel-timing: phase=codegen_program ms=${n}000.0
spinel-timing: phase=cc_compile ms=$((n * 7)).0 units=1 miss=1 jobs=1
REPORT
cat >&2 <<'WARNINGS'
spinel: carat/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: note: untraced: no record of what widened it
spinel: carat/a.rb:3:3: warning: the return of `f` widened to untyped (boxed poly slow path)
spinel: test/b.rb:5:7: warning: parameter `y` of `g` widened to untyped (boxed poly slow path)
spinel: test/b.rb:6:8: note: passed `y` is untyped
spinel: x.rb:1:1: note: a stub note
WARNINGS
c="$STUB_DIR/c$n.c"
printf "%0$((100 + n))d" 0 > "$c"
[ -z "${SPINEL_SKIP_BUILD_IF:-}" ] || sh -- "$SPINEL_SKIP_BUILD_IF" "$root" "$c"
exit "${STUB_STATUS:-0}"
STUB
  cat > "$work/tc/spin" <<'STUB'
#!/bin/sh
[ "${1:-}" = flags ] && echo "--stub-flag -I $PWD"
exit 0
STUB
  chmod +x "$work/tc/spinel" "$work/tc/spin"
}

# fake_tree: a repository of the files the baseline names, with a build
# directory and a tmp directory the copy leaves out, in $work/tree.
fake_tree() {
  rm -rf "$work/tree" "$work/stub" "$work/shared"
  mkdir -p "$work/tree/carat/domain" "$work/tree/test/runner" "$work/tree/build/junk" "$work/tree/tmp/toolchain" "$work/tree/.git"
  printf '# buffer\nclass Buffer\nend\n' > "$work/tree/carat/domain/buffer.rb"
  echo "# motions" > "$work/tree/test/editor_motions.rb"
  echo "# runner" > "$work/tree/test/runner/run_all.rb"
  echo "junk" > "$work/tree/build/junk/file"
  echo "ref" > "$work/tree/.git/HEAD"
  mkdir -p "$work/stub"
  : > "$work/stub/log"
}

# baseline_run [ENV=VALUE...]: the baseline in the fake tree on the stub
# toolchain, its standard output in $work/out and its standard error in
# $work/err; the status is the script's.
baseline_run() {
  (cd "$work/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" SPINEL_CACHE_DIR="$work/shared" "$@" \
    env BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/ sh "$script" run test/editor_motions.rb test/runner/run_all.rb carat/domain/buffer.rb build/baseline -O 0 --incremental --warn-widen) > "$work/out" 2> "$work/err"
}

# group_compiles: run compiles one test and then the runner, each cold, warm,
# and after a one-line edit of the named file, in a copy of the tree (never
# the tree itself), with an empty cache directory of its own per root that
# the warm and edit compiles share and the shared cache never sees, with
# SP_TIMING on and the flags it was given after the spin flags of the copy;
# prints the head and six rows with the pin of the toolchain, the widened
# count, and the C bytes the compile handed the hook; removes the copy and
# the caches unless BASELINE_KEEP is set, and fails on a compile that failed.
group_compiles() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  fake_tree
  baseline_run
  same "the run passes" 0 "$?"
  same "the table is its head and six rows" 8 "$(wc -l < "$work/out" | tr -d ' ')"
  same "the head is the table's" "$(sh "$script" header)" "$(sed -n 1,2p "$work/out")"
  rows=$(sed -n '3,$p' "$work/out" | awk -F'|' '{ print $2 "|" $3 "|" $4 "|" $6 "|" $7 "|" $8 "|" $9 "|" $10 "|" $11 "|" $12 "|" $13 "|" $14 }')
  want=" abcdef01 | one test | cold | 100 | 11 | 150 | 10 | 13 | 1000 | 7 | 101 | 3 
 abcdef01 | one test | warm | 200 | 22 | 250 | 20 | 26 | 2000 | 14 | 102 | 3 
 abcdef01 | one test | edit | 300 | 33 | 350 | 30 | 39 | 3000 | 21 | 103 | 3 
 abcdef01 | runner | cold | 400 | 44 | 450 | 40 | 52 | 4000 | 28 | 104 | 3 
 abcdef01 | runner | warm | 500 | 55 | 550 | 50 | 65 | 5000 | 35 | 105 | 3 
 abcdef01 | runner | edit | 600 | 66 | 650 | 60 | 78 | 6000 | 42 | 106 | 3 "
  same "each row holds its compile's figures" "$(printf '%s\n' "$want" | squash)" "$(printf '%s\n' "$rows" | squash)"
  same "six compiles ran" 6 "$(wc -l < "$work/stub/log" | tr -d ' ')"
  same "the roots in order" "test/editor_motions.rb test/editor_motions.rb test/editor_motions.rb test/runner/run_all.rb test/runner/run_all.rb test/runner/run_all.rb" \
    "$(sed -n 's/.* root=\([^ ]*\) .*/\1/p' "$work/stub/log" | paste -s -d' ' -)"
  same "the first compile of a root finds an empty cache, the next two a filled one" "1 0 0 1 0 0" "$(sed -n 's/.* empty=\([01]\) .*/\1/p' "$work/stub/log" | paste -s -d' ' -)"
  same "the edit is in the third compile of each root" "0 0 1 0 0 1" "$(sed -n 's/.* edited=\([0-9]*\) .*/\1/p' "$work/stub/log" | paste -s -d' ' -)"
  same "SP_TIMING is on for every compile" 6 "$(grep -c ' timing=1 ' "$work/stub/log")"
  same "a root's three compiles share one cache and two roots do not" "2" "$(sed -n 's/.* cache=\([^ ]*\) .*/\1/p' "$work/stub/log" | sort -u | wc -l | tr -d ' ')"
  same "the first three share a cache" 1 "$(sed -n '1,3s/.* cache=\([^ ]*\) .*/\1/p' "$work/stub/log" | sort -u | wc -l | tr -d ' ')"
  same "the shared cache directory was not touched" "none" "$([ -e "$work/shared" ] && echo touched || echo none)"
  same "every compile ran in the copy, under build/baseline" 6 "$(grep -c " cwd=$work/tree/build/baseline/tree " "$work/stub/log")"
  same "the spin flags come from the copy" 6 "$(grep -c -e "flags=--stub-flag -I $work/tree/build/baseline/tree test/" "$work/stub/log")"
  same "the flags follow the root, then -o" 6 "$(grep -c -e '-O 0 --incremental --warn-widen -o ' "$work/stub/log")"
  same "the tree's own file has no edit" 0 "$(grep -c 'build-baseline' "$work/tree/carat/domain/buffer.rb")"
  same "the edit line follows the first line of the copy's file" "# buffer" "$(head -n 1 "$work/tree/carat/domain/buffer.rb")"
  same "the copy is removed" "gone" "$([ -e "$work/tree/build/baseline/tree" ] && echo kept || echo gone)"
  same "the caches are removed" "gone" "$(ls -d "$work"/tree/build/baseline/cache* 2> /dev/null | head -n 1 | grep . || echo gone)"
  baseline_run BASELINE_KEEP=1
  same "a run with BASELINE_KEEP keeps the copy" "kept" "$([ -f "$work/tree/build/baseline/tree/carat/domain/buffer.rb" ] && echo kept || echo gone)"
  same "the copy leaves out the build directory, tmp, and .git" "none" "$(ls -d "$work/tree/build/baseline/tree/build" "$work/tree/build/baseline/tree/tmp" "$work/tree/build/baseline/tree/.git" 2> /dev/null | head -n 1 | grep . || echo none)"
  rm -f "$work/stub/calls"
  : > "$work/stub/log"
  baseline_run STUB_STATUS=3
  same "a compile that fails fails the run" 1 "$?"
  same "and says which" 1 "$(grep -c 'build-baseline: test/editor_motions.rb did not compile' "$work/err")"
}

# make_n TARGET [VAR=VALUE...]: the commands make would run for TARGET, with
# the quotes of the recipe dropped.
make_n() {
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -s --no-print-directory "$@" 2>&1 | tr -d '"'
}

# group_target: make build-baseline runs the script over one test (T, default
# test/editor_motions.rb) and the test runner with the flags make test-one and
# make test-build compile with and --warn-widen, editing BASELINE_EDIT
# (default carat/domain/buffer.rb) in a copy under build/baseline; make help
# lists it; docs/conventions.md has its row of the command table, the notes
# of docs/spinel-notes.md point to it, and the map lists the two scripts.
group_target() {
  want="sh tools/build_baseline.sh run test/editor_motions.rb test/runner/run_all.rb carat/domain/buffer.rb build/baseline -O 0 --incremental --warn-widen --strict-rbs"
  same "the target's recipe" "$want" "$(make_n build-baseline | grep -F 'tools/build_baseline.sh' | head -n 1)"
  same "T names another test" "sh tools/build_baseline.sh run test/domain_buffer.rb test/runner/run_all.rb carat/domain/buffer.rb build/baseline -O 0 --incremental --warn-widen --strict-rbs" \
    "$(make_n build-baseline T=test/domain_buffer.rb | grep -F 'tools/build_baseline.sh' | head -n 1)"
  same "BASELINE_EDIT names another file" "sh tools/build_baseline.sh run test/editor_motions.rb test/runner/run_all.rb carat/domain/json.rb build/baseline -O 0 --incremental --warn-widen --strict-rbs" \
    "$(make_n build-baseline BASELINE_EDIT=carat/domain/json.rb | grep -F 'tools/build_baseline.sh' | head -n 1)"
  same "make test-one compiles with the flags the baseline passes" 1 "$(make_n test-one T=test/editor_motions.rb | grep -F -e '-O 0 --incremental --warn-widen --strict-rbs -o' | head -n 1 | grep -c .)"
  same "make help lists the target" 1 "$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory help 2>&1 | grep -c '^  build-baseline')"
  same "the target is phony" 1 "$(grep -c '^\.PHONY:.* build-baseline ' Makefile)"
  same "the command table has its row" 1 "$(grep -c '^| `make build-baseline' docs/conventions.md)"
  same "the row names T and the cold, warm, and edit compiles" 1 "$(grep '^| `make build-baseline' docs/conventions.md | grep -c 'T=test/NAME.rb.*cold.*warm.*edit')"
  same "the notes point to it" 1 "$(grep -c 'make build-baseline' docs/spinel-notes.md)"
  same "the map lists the script" 1 "$(grep -c '^- `tools/build_baseline.sh`$' docs/codebase-map.md)"
  same "the map lists the test" 1 "$(grep -c '^- `tools/build_baseline_test.sh`$' docs/codebase-map.md)"
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# group_design: the design of the change records the rows make build-baseline
# printed at d6d4a5f0 and at 5d4a2888: the section "Baseline rows", the
# command that made them, and for each pin and each of the two compiles
# (one test, the runner) and each cache state (cold, warm, edit) one row of
# the table with a figure in every column.
group_design() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  same "the design has the section" 1 "$(grep -c '^## Baseline rows$' "$design")"
  same "it names the command" 1 "$(sed -n '/^## Baseline rows$/,/^## /p' "$design" | grep -c 'make build-baseline')"
  sec=$(sed -n '/^## Baseline rows$/,/^## /p' "$design")
  same "it holds the table's head" 1 "$(printf '%s\n' "$sec" | grep -c '^| pin | compile | cache | wall s | frontend | an_\* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |$')"
  num='[0-9][0-9]*'
  for pin in d6d4a5f0 5d4a2888; do
    for compile in "one test" runner; do
      # A runner that does not compile at 5d4a2888 on main's tree is said
      # once, with the C compiler's error, in place of its three rows; the
      # rows are measured again once main holds the bump.
      refused=0
      if [ "$pin" = 5d4a2888 ] && [ "$compile" = runner ]; then
        refused=$(printf '%s\n' "$sec" | grep -c '^The runner of main at [0-9a-f]\{8\} does not compile at 5d4a2888: .*message_history[.]rb:19')
      fi
      for cache in cold warm edit; do
        rows=$(printf '%s\n' "$sec" | grep -c "^| $pin | $compile | $cache | $num | $num | $num | $num | $num | $num | $num | $num | $num |\$")
        if [ "$refused" = 1 ] && [ "$rows" = 0 ]; then rows=1; fi
        same "the row of $pin, $compile, $cache" 1 "$rows"
      done
    done
  done
}

# refuse NAME DIR EDIT: the baseline over a tree of its own, in
# $work/box/tree, started with the directory DIR and the edited file EDIT,
# whose standard output is in $work/out and standard error in $work/err;
# the box holds the file outside.rb that a refused EDIT must leave alone,
# and the function named by plant, when set, runs in the tree first. A
# refused run exits 2 with a line "build-baseline: refusing ", compiles
# nothing, removes and writes nothing, and runs nothing its values hold.
refuse() {
  name=$1
  fake_tree
  box=$work/box
  rm -rf "$box"
  mkdir -p "$box"
  mv "$work/tree" "$box/tree"
  echo "outside" > "$box/outside.rb"
  [ -z "${plant:-}" ] || (cd "$box/tree" && "$plant")
  (cd "$box/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" SPINEL_CACHE_DIR="$work/shared" \
    env BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/ sh "$script" run test/editor_motions.rb test/runner/run_all.rb "$3" "$2" -O 0 --incremental --warn-widen) > "$work/out" 2> "$work/err"
  status=$?
  same "$name: the status is 2" 2 "$status"
  same "$name: it says it refuses" 1 "$(grep -c '^build-baseline: refusing ' "$work/err")"
  same "$name: nothing compiled" 0 "$(wc -l < "$work/stub/log" | tr -d ' ')"
  same "$name: nothing was printed" 0 "$(wc -l < "$work/out" | tr -d ' ')"
  for f in carat/domain/buffer.rb test/editor_motions.rb test/runner/run_all.rb .git/HEAD build/junk/file; do
    same "$name: $f is still there" "kept" "$([ -f "$box/tree/$f" ] && echo kept || echo gone)"
  done
  same "$name: the file outside is untouched" "outside" "$(cat "$box/outside.rb" 2> /dev/null || echo gone)"
  same "$name: no copy of the file outside was written" "none" "$(find "$box/tree" -name outside.rb 2> /dev/null | head -n 1 | grep . || echo none)"
  same "$name: no value was run as shell" "none" "$(find "$box" -name pwned 2> /dev/null | head -n 1 | grep . || echo none)"
}

# group_refusals: run refuses, before it removes or writes anything, a DIR
# that is empty, holds a character outside A-Za-z0-9._/-, holds a ..
# component, equals the source tree or contains it, or lies inside it
# anywhere but under build/ or tmp/; and an EDIT that starts with / or
# holds a .. component. A plain DIR under build/ or tmp/ still runs
# (group outside-dirs refuses one outside the tree). The cases never name
# a path above the box of the test, since a script that lacks the checks
# would remove it.
group_refusals() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  edit=carat/domain/buffer.rb
  refuse "an empty DIR" "" "$edit"
  refuse "DIR ." "." "$edit"
  refuse "DIR ./" "./" "$edit"
  refuse "DIR .." ".." "$edit"
  refuse "DIR build/.." "build/.." "$edit"
  refuse "DIR build/../.." "build/../.." "$edit"
  refuse "the parent of the tree, by its path" "$work/box" "$edit"
  refuse "the tree, by its path" "$work/box/tree" "$edit"
  refuse "DIR carat" "carat" "$edit"
  refuse "DIR .git" ".git" "$edit"
  refuse "DIR test/runner" "test/runner" "$edit"
  refuse "a DIR with a space" "build/a b" "$edit"
  refuse "a DIR with a dollar sign" 'build/a$b' "$edit"
  refuse "a DIR with a command substitution" 'build/$(touch pwned)' "$edit"
  refuse "a DIR with a double quote" 'build/a"b' "$edit"
  refuse "a DIR with a single quote" "build/a'b" "$edit"
  refuse "a DIR with a semicolon" 'build/a;b' "$edit"
  refuse "an EDIT above the tree" build/baseline ../outside.rb
  refuse "an EDIT with a .. component" build/baseline carat/../../outside.rb
  refuse "an absolute EDIT" build/baseline "$work/box/outside.rb"
  for ok in build/other tmp/base; do
    fake_tree
    box=$work/box
    rm -rf "$box"
    mkdir -p "$box"
    mv "$work/tree" "$box/tree"
    (cd "$box/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" SPINEL_CACHE_DIR="$work/shared" \
      env BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/ sh "$script" run test/editor_motions.rb test/runner/run_all.rb carat/domain/buffer.rb "$ok" -O 0 --incremental --warn-widen) > "$work/out" 2> "$work/err"
    same "the DIR $ok runs" 0 "$?"
    same "the DIR $ok prints the head and six rows" 8 "$(wc -l < "$work/out" | tr -d ' ')"
  done
}

# group_bare_dirs: run refuses a DIR that is the build/ or tmp/ directory
# itself, with or without a trailing slash or a . component, and one of
# the hidden directories under tmp/ (the toolchain, the Spinel checkout,
# the worktrees of the deliveries), since it empties DIR and so would
# remove what every delivery shares; a directory strictly below build/ or
# tmp/ still runs (group refusals).
group_bare_dirs() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  edit=carat/domain/buffer.rb
  refuse "DIR build" "build" "$edit"
  refuse "DIR build/" "build/" "$edit"
  refuse "DIR ./build/." "./build/." "$edit"
  refuse "DIR tmp" "tmp" "$edit"
  refuse "DIR tmp/" "tmp/" "$edit"
  refuse "DIR tmp/.toolchain" "tmp/.toolchain" "$edit"
  refuse "DIR tmp/.toolchain/bin" "tmp/.toolchain/bin" "$edit"
  refuse "DIR tmp/.spinel" "tmp/.spinel" "$edit"
  refuse "DIR tmp/.deliver-other" "tmp/.deliver-other" "$edit"
}

# group_outside_dirs: run refuses an absolute DIR that lies outside the
# tree, since it empties DIR before the first compile and again at its
# end, so BASELINE_DIR=/etc or a mistyped absolute path would delete a
# directory of the system; an absolute DIR strictly below the build/ of
# the tree still runs. The directories refused are stand-ins under the
# work directory of the test (a system directory, a library directory, a
# directory under the system temporary directory with no marker file),
# since a script that lacks the check would remove them; each keeps its
# file.
group_outside_dirs() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  edit=carat/domain/buffer.rb
  for stand in sys/etc sys/usr sys/var/lib sys/root sys/tmp/other; do
    dir=$work/$stand
    mkdir -p "$dir"
    echo keep > "$dir/keep"
    refuse "the outside DIR $stand" "$dir" "$edit"
    same "the outside DIR $stand: its file is still there" "kept" "$([ -f "$dir/keep" ] && echo kept || echo gone)"
  done
  fake_tree
  box=$work/box
  rm -rf "$box"
  mkdir -p "$box"
  mv "$work/tree" "$box/tree"
  (cd "$box/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" SPINEL_CACHE_DIR="$work/shared" \
    env BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/ sh "$script" run test/editor_motions.rb test/runner/run_all.rb "$edit" "$box/tree/build/absolute" -O 0 --incremental --warn-widen) > "$work/out" 2> "$work/err"
  same "the absolute DIR below build/ runs" 0 "$?"
  same "the absolute DIR below build/ prints the head and six rows" 8 "$(wc -l < "$work/out" | tr -d ' ')"
}

# plant_links: the links of group symlink-dirs, made in the tree of refuse:
# lnk points to a directory outside the tree (sys, in the box), lc to the
# tree itself, and gone to a path that does not exist.
plant_links() {
  mkdir -p ../sys
  echo keep > ../sys/keep
  ln -s "$PWD/../sys" build/lnk
  ln -s "$PWD" build/lc
  ln -s "$PWD/../nowhere" build/gone
}

# group_symlink_dirs: run refuses a DIR that does not exist yet but has a
# symlink among its ancestors that leads outside the tree or into it
# outside build/ and tmp/, and one whose ancestor is a link to nowhere,
# since run makes DIR and the copy of the tree below it, which would write
# through the link. Each case keeps what the link points to as it was.
group_symlink_dirs() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  edit=carat/domain/buffer.rb
  plant=plant_links
  for dir in build/lnk build/lnk/foo build/lnk/a/b/c build/lc/x build/lc/carat/y build/gone build/gone/foo; do
    refuse "the linked DIR $dir" "$dir" "$edit"
    same "the linked DIR $dir: nothing was written outside" "keep" "$(ls "$box/sys" | tr '\n' ' ' | sed 's/ $//')"
    same "the linked DIR $dir: nothing was written into the tree" "none" "$(find "$box/tree" -path "$box/tree/*" \( -name out -o -name tree -o -name x -o -name y -o -name foo -o -name c \) -print 2> /dev/null | head -n 1 | grep . || echo none)"
  done
  plant=
}

# plant_edit_links: the links of group symlink-edit, made in the tree of
# refuse: carat/lout.rb points to outside.rb above the tree, carat/lin.rb
# to a file of the tree, and carat/ldir to a directory of the tree.
plant_edit_links() {
  ln -s "$PWD/../outside.rb" carat/lout.rb
  ln -s "$PWD/carat/domain/buffer.rb" carat/lin.rb
  ln -s "$PWD/carat/domain" carat/ldir
}

# group_symlink_edit: run refuses an EDIT that is a symlink, or has one
# among its directories, since cp -R keeps links in the copy and the
# one-line edit would be written through the link into the file it points
# to, which can be a file of the tree it was started from. Each case keeps
# what the link points to as it was.
group_symlink_edit() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  plant=plant_edit_links
  for edit in carat/lout.rb carat/lin.rb carat/ldir/buffer.rb; do
    refuse "the linked EDIT $edit" build/baseline "$edit"
    same "the linked EDIT $edit: the file outside is as it was" "outside" "$(cat "$box/outside.rb")"
    same "the linked EDIT $edit: the file of the tree is as it was" "0" "$(grep -c 'build-baseline' "$box/tree/carat/domain/buffer.rb")"
  done
  plant=
}

# plant_left_out: the files of group edit-left-out, made in the tree of
# refuse: one under each directory the copy of the tree leaves out.
plant_left_out() {
  mkdir -p dist .git/sub
  for f in build/e.rb tmp/toolchain/e.rb dist/e.rb .git/sub/e.rb; do
    echo "# a file the copy lacks" > "$f"
  done
}

# group_edit_left_out: run refuses an EDIT whose first component is .git,
# build, tmp, or dist, however it is spelled, since the copy of the tree
# leaves those out, so the edit would fail inside the copy and the edit
# rows would be plain recompiles that report a figure never measured. The
# files exist in the tree, so only the check can refuse them.
group_edit_left_out() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  plant=plant_left_out
  for edit in build/e.rb ./build/e.rb build//e.rb tmp/toolchain/e.rb dist/e.rb .git/sub/e.rb ./.git/sub/e.rb; do
    refuse "the left-out EDIT $edit" build/baseline "$edit"
  done
  plant=
}

# space_run DIR: the baseline over a tree whose path holds a space, in
# "$work/my box/my tree", started with DIR; its standard output is in
# $work/out and standard error in $work/err, its status in $?.
space_run() {
  fake_tree
  box="$work/my box"
  rm -rf "$box"
  mkdir -p "$box"
  mv "$work/tree" "$box/my tree"
  (cd "$box/my tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" SPINEL_CACHE_DIR="$work/shared" \
    env BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/ sh "$script" run test/editor_motions.rb test/runner/run_all.rb carat/domain/buffer.rb "$1" -O 0 --incremental --warn-widen) > "$work/out" 2> "$work/err"
}

# group_space_tree: the checks of run read the path of the tree as one
# value, so a tree under a path with a space runs a DIR below its build/
# and refuses the others for their own reasons, not for a reading of the
# path cut at the space.
group_space_tree() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  stub_toolchain
  space_run build/other
  same "a tree with a space: DIR build/other runs" 0 "$?"
  same "a tree with a space: it prints the head and six rows" 8 "$(wc -l < "$work/out" | tr -d ' ')"
  space_run build
  same "a tree with a space: DIR build is refused" 2 "$?"
  same "a tree with a space: DIR build is build/ itself" 1 "$(grep -c "^build-baseline: refusing DIR 'build': it is build/ or tmp/ itself\$" "$work/err")"
  space_run carat
  same "a tree with a space: DIR carat is refused" 2 "$?"
  same "a tree with a space: DIR carat is in the tree" 1 "$(grep -c "^build-baseline: refusing DIR 'carat': it lies in the tree outside build/ and tmp/\$" "$work/err")"
  space_run /nowhere/else
  same "a tree with a space: an absolute DIR outside is refused" 2 "$?"
  same "a tree with a space: it lies outside" 1 "$(grep -c "^build-baseline: refusing DIR '/nowhere/else': it lies outside the tree" "$work/err")"
}

groups=${*:-rows compiles target design refusals bare-dirs outside-dirs symlink-dirs symlink-edit edit-left-out space-tree}
for g in $groups; do
  case $g in
    rows) group_rows ;;
    compiles) group_compiles ;;
    target) group_target ;;
    design) group_design ;;
    refusals) group_refusals ;;
    bare-dirs) group_bare_dirs ;;
    outside-dirs) group_outside_dirs ;;
    symlink-dirs) group_symlink_dirs ;;
    symlink-edit) group_symlink_edit ;;
    edit-left-out) group_edit_left_out ;;
    space-tree) group_space_tree ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   build baseline: $groups"; fi
exit "$fail"
