#!/bin/sh
# Tests the widening origins of tools/widen_origins.sh and make
# widen-origins: the counts a --warn-widen output gives per file and per
# origin, split into test and its helpers against carat's own code, the
# compile that makes them, the target and its documents, and the figures
# the design records.
# Usage: sh tools/widen_origins_test.sh [GROUP...]   with no group, every group runs;
# groups: count target design queue
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/widen_origins.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-widen-test.XXXXXX")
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

# warn_file: a --warn-widen output of the form Spinel prints, in $work/warn:
# eleven warnings with their chains, one of them twice, a timing line, and
# two warnings of other kinds. A note with a location is a hop of the chain;
# the last one names the file where the value was born. The slots, in order:
#   1 carat/a.rb       untraced, so it starts in its own file
#   2 carat/a.rb       born in carat/b.rb
#   3 carat/c.rb       born in test/t.rb: a test handed the value
#   4 carat/testing.rb born in itself, a helper
#   5 carat/doubles/fake_x.rb untraced, a double
#   6 a builtin of the toolchain, never bound
#   7 carat/a.rb       the same warning as 1, printed again
#   8 carat/e.rb       born in a builtin of the toolchain
#   9 test/t.rb        passed from itself
#  10 carat/test_support.rb  by construction, a splat
#  11 carat/e.rb       the return of a block, with no chain at all
warn_file() {
  cat > "$work/warn" <<'WARN'
spinel-timing: phase=frontend ms=1.0
spinel: carat/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: note: untraced: no record of what widened it
spinel: carat/a.rb:3:3: warning: the return of `f` widened to untyped (boxed poly slow path)
spinel: carat/a.rb:4:5: note: returned `g(x)` is untyped
spinel: carat/b.rb:10:5: note: from `h` is untyped -- born here: no untyped input
spinel: carat/c.rb:7:15: warning: parameter `t` of `e` widened to untyped (boxed poly slow path)
spinel: test/t.rb:9:3: note: passed `input[0]` is untyped
spinel: test/t.rb:9:3: note: from `input` is Array[untyped] -- untraced from here (how the local was typed is not recorded)
spinel: carat/testing.rb:55:15: warning: parameter `rows` of `table` widened to untyped (boxed poly slow path)
spinel: carat/testing.rb:56:7: note: returned `rows.each do |row|...` is Array[untyped]
spinel: carat/doubles/fake_x.rb:5:7: warning: the return of `read` widened to untyped (boxed poly slow path)
spinel: note: untraced: no record of what widened it
spinel: /opt/tc/lib/spinel/builtins/enumerable.rb:316:3: warning: parameter `__self` of `__enum_count__0` widened to untyped (boxed poly slow path)
spinel: note: never bound: no call site gives it a type
spinel: carat/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: note: untraced: no record of what widened it
spinel: carat/e.rb:2:2: warning: the return of `m` widened to untyped (boxed poly slow path)
spinel: carat/e.rb:3:3: note: returned `File.read(p)` is untyped
spinel: test/t2.rb:4:4: note: from `k` is untyped
spinel: /opt/tc/lib/spinel/builtins/file.rb:1:1: note: from `read` is untyped -- born here: no untyped input
spinel: carat/d.rb:1:1: warning: inline RBS: the signature of `n` is not applied: its method was not found
spinel: test/t.rb:20:3: warning: parameter `y` of `g` widened to untyped (boxed poly slow path)
spinel: test/t.rb:21:3: note: passed `y` is untyped
spinel-timing: phase=analysis ms=2.0
spinel: carat/test_support.rb:8:3: warning: parameter `kwargs` of `go` widened to untyped (boxed poly slow path)
spinel: note: by construction: a splat parameter holds the extra keywords of every call
spinel: warning: --rbs ivar pin @x dropped on Y: ancestor Z pins it as Integer (layouts must stay cast-compatible)
spinel: carat/e.rb:9:7: warning: the return of `blk` widened to untyped (boxed poly slow path)
WARN
}

# The counts of the file above: eleven slots, ten places (the warning of
# slot 1 is printed twice), by the side of the file where the chain starts
# and by the side of the file the slot is in.
want_all='widened: 11 (10 distinct)
by origin: test 5, carat 4, toolchain 2
by file: test 4, carat 6, toolchain 1
pins not applied or dropped: 2
per file:
     3 carat/a.rb
     2 carat/e.rb
     1 /opt/tc/lib/spinel/builtins/enumerable.rb
     1 carat/c.rb
     1 carat/doubles/fake_x.rb
     1 carat/test_support.rb
     1 carat/testing.rb
     1 test/t.rb
per origin:
     2 carat/a.rb
     2 test/t.rb
     1 /opt/tc/lib/spinel/builtins/enumerable.rb
     1 /opt/tc/lib/spinel/builtins/file.rb
     1 carat/b.rb
     1 carat/doubles/fake_x.rb
     1 carat/e.rb
     1 carat/test_support.rb
     1 carat/testing.rb'

# A stub toolchain under $work/tc: spin flags names an include path, and
# spinel logs its arguments and the cache variable, answers the --warn-widen
# output above and a timing report with the builds of an_elab_points on
# standard error, writes the C file of -o, and fails when STUB_STATUS says.
stub_toolchain() {
  mkdir -p "$work/tc"
  cat > "$work/tc/spin" <<'STUB'
#!/bin/sh
[ "${1:-}" = flags ] && echo "--stub-flag -I $PWD"
exit 0
STUB
  cat > "$work/tc/spinel" <<'STUB'
#!/bin/sh
echo "cwd=$PWD timing=${SP_TIMING:-} args=$*" >> "$STUB_DIR/log"
out=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
[ -z "$out" ] || : > "$out"
cat "$STUB_DIR/warn" >&2
echo "spinel-timing: phase=an_elab_points ms=411.4 builds=17 extends=5" >&2
exit "${STUB_STATUS:-0}"
STUB
  chmod +x "$work/tc/spin" "$work/tc/spinel"
}

# group_count: count TOP FILE... prints the slots a --warn-widen output
# widened, each once per warning, with the distinct places, the slots by the
# side of the file the chain starts in (test: test/, carat/testing.rb,
# carat/test_support.rb, carat/doubles/; carat: any other path of the
# repository; toolchain: a path outside it) and by the side of the file the
# slot is in, the warnings of other kinds that say a pin is not applied or
# dropped, and the files and origins with most slots (all of them when TOP
# is 0); run ROOT TOP DIR FLAGS... compiles the root to C and counts its log.
group_count() {
  [ -f "$script" ] || { echo "fail: tools/widen_origins.sh does not exist"; fail=1; return; }
  warn_file
  got=$(sh "$script" count 0 "$work/warn" 2>&1)
  same "the counts of the fixed output" "$want_all" "$got"
  got=$(sh "$script" count 2 "$work/warn" 2>&1)
  want=$(printf '%s\n' "$want_all" | awk '/^per /{n=0} /^ +[0-9]/{if (++n > 2) next} {print}')
  same "TOP limits each list" "$want" "$got"
  got=$(sh "$script" count 0 < "$work/warn" 2>&1)
  same "no file reads standard input" "$want_all" "$got"
  got=$(sh "$script" count 0 "$work/warn" "$work/warn" 2>&1 | sed -n 1p)
  same "two files are two outputs" "widened: 22 (10 distinct)" "$got"
  got=$(sh "$script" count 0 "$work/none" 2>&1 | sed -n 1p)
  same "a missing file has no slots" "widened: 0 (0 distinct)" "$got"
  printf 'spinel: carat/x.rb:1:1: warning: parameter `a` of `b` widened to untyped (boxed poly slow path)\n' > "$work/one"
  got=$(sh "$script" count 5 "$work/one" 2>&1)
  same "a slot with no chain starts in its own file" "widened: 1 (1 distinct)
by origin: test 0, carat 1, toolchain 0
by file: test 0, carat 1, toolchain 0
pins not applied or dropped: 0
per file:
     1 carat/x.rb
per origin:
     1 carat/x.rb" "$got"
  sh "$script" count > /dev/null 2>&1
  same "count without TOP is refused with status 2" 2 "$?"
  sh "$script" nonsense > /dev/null 2>&1
  same "an unknown command is refused with status 2" 2 "$?"

  stub_toolchain
  rm -rf "$work/tree" "$work/stub"
  mkdir -p "$work/tree" "$work/stub"
  cp "$work/warn" "$work/stub/warn"
  (cd "$work/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" sh "$script" run test/editor_motions.rb 3 build/widen -c -O 0 --warn-widen) > "$work/out" 2> "$work/err"
  # the output holds slots that start in carat's code and warnings of
  # another kind, which the guard fails after the report is printed
  same "the run prints its report and fails the slots that fail a build" 1 "$?"
  same "it compiles the root once, with the spin flags, the root, and its flags" "cwd=$work/tree timing=1 args=--stub-flag -I $work/tree test/editor_motions.rb -c -O 0 --warn-widen -o build/widen/test_editor_motions.c" "$(cat "$work/stub/log")"
  same "it keeps the log and the C file in the directory" "test_editor_motions.c
test_editor_motions.log" "$(ls "$work/tree/build/widen")"
  want_out="root: test/editor_motions.rb
elaboration builds: 17
$(printf '%s\n' "$want_all" | awk '/^per /{n=0} /^ +[0-9]/{if (++n > 3) next} {print}')"
  same "it prints the root, the builds, then the counts" "$want_out" "$(head -n "$(printf '%s\n' "$want_out" | wc -l)" "$work/out")"
  rest=$(tail -n +"$(($(printf '%s\n' "$want_out" | wc -l) + 1))" "$work/out")
  same "it prints the slots counted apart by cause after the counts" "widen-origins: test/editor_motions.rb: 5 slot(s) counted apart in 14 classes" "$(printf '%s\n' "$rest" | sed -n 1p)"
  same "it prints each class once" 14 "$(printf '%s\n' "$rest" | grep -c '^class ')"
  same "it ends with the guard's own line of the counted-apart slots" "widen-origins: test/editor_motions.rb: 3 widened slot(s) made by Spinel and 2 declared untyped: counted apart, not failed" "$(printf '%s\n' "$rest" | tail -n 1)"
  rm -f "$work/stub/log"
  (cd "$work/tree" && env PATH="$work/tc:$PATH" STUB_DIR="$work/stub" STUB_STATUS=3 sh "$script" run test/editor_motions.rb 3 build/widen -c) > "$work/out" 2> "$work/err"
  same "a compile that fails fails the run" 1 "$?"
  same "and says which" 1 "$(grep -c 'widen-origins: test/editor_motions.rb did not compile' "$work/err")"
  same "and prints no counts" 0 "$(grep -c 'widened:' "$work/out")"
}

# make_n TARGET [VAR=VALUE...]: the commands make would run for TARGET, with
# the quotes of the recipe dropped.
make_n() {
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -s --no-print-directory "$@" 2>&1 | tr -d '"'
}

# group_target: make widen-origins runs the script over bin/carat.rb (or the
# root T names, the test runner or a test) with -c and --warn-widen, writing
# the C and the log under build/widen and printing the 15 files and origins
# with most slots; make help lists it; docs/conventions.md has its row of the
# command table, docs/spinel-notes.md points to it, and the map lists the two
# scripts.
group_target() {
  want="sh tools/widen_origins.sh run bin/carat.rb 15 build/widen -c -O 0 --warn-widen --strict-rbs"
  same "the target's recipe" "$want" "$(make_n widen-origins | grep -F 'tools/widen_origins.sh' | head -n 1)"
  same "T names another root" "sh tools/widen_origins.sh run test/domain_buffer.rb 15 build/widen -c -O 0 --warn-widen --strict-rbs" \
    "$(make_n widen-origins T=test/domain_buffer.rb | grep -F 'tools/widen_origins.sh' | head -n 1)"
  same "WIDEN_TOP sets the length of the lists" "sh tools/widen_origins.sh run bin/carat.rb 40 build/widen -c -O 0 --warn-widen --strict-rbs" \
    "$(make_n widen-origins WIDEN_TOP=40 | grep -F 'tools/widen_origins.sh' | head -n 1)"
  same "make help lists the target" 1 "$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory help 2>&1 | grep -c '^  widen-origins')"
  same "the target is phony" 1 "$(grep -c '^\.PHONY:.* widen-origins ' Makefile)"
  same "the command table has its row" 1 "$(grep -c '^| `make widen-origins' docs/conventions.md)"
  same "the row names T and the files and origins" 1 "$(grep '^| `make widen-origins' docs/conventions.md | grep -c 'T=test/NAME.rb.*origin')"
  same "the notes point to it" 1 "$(grep -c 'make widen-origins' docs/spinel-notes.md)"
  same "the map lists the script" 1 "$(grep -c '^- `tools/widen_origins.sh`$' docs/codebase-map.md)"
  same "the map lists the test" 1 "$(grep -c '^- `tools/widen_origins_test.sh`$' docs/codebase-map.md)"
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# roots: the programs the design measures, one per line: bin/carat.rb, the
# test runner, and a sample of test programs that holds test/domain_buffer.rb,
# test/editor_motions.rb, and one test of each layer.
roots() {
  printf '%s\n' bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb test/ports_async.rb \
    test/use_cases_actions.rb test/adapters_hover.rb test/drivers_disk_files.rb test/plugins_explorer.rb
}

# group_design: the design of the change records, in the section "Widening
# origins", what make widen-origins and the other compiles printed at
# d6d4a5f0 and at 5d4a2888: the commands, for each pin and each root one row
# of the table with a figure in every column (the slots widened, by the side
# where the value was born, the --strict-rbs errors, the untyped lines of
# the signatures --emit-rbs prints, the pins not applied or dropped, the
# builds of an_elab_points), per file and per origin lists of the roots with
# most slots, the table of the runner's slots by the sprint that owns the
# file, and the order of the remaining RBS sprints that table names.
group_design() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(sed -n '/^## Widening origins$/,/^## /p' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c '^## Widening origins$')"
  same "it names make widen-origins" 1 "$(printf '%s\n' "$sec" | grep -c 'make widen-origins')"
  same "it names the strict compile" 1 "$(printf '%s\n' "$sec" | grep -c -e '--strict-rbs')"
  same "it names the types compile" 1 "$(printf '%s\n' "$sec" | grep -c -e '--emit-rbs')"
  same "it holds the table's head" 1 "$(printf '%s\n' "$sec" | grep -c '^| pin | root | widened | origin test | origin carat | origin toolchain | strict-rbs errors | untyped in types | pins not applied | elab builds |$')"
  num='[0-9][0-9]*'
  for pin in d6d4a5f0 5d4a2888; do
    for root in $(roots); do
      same "the row of $pin, $root" 1 "$(printf '%s\n' "$sec" | grep -c "^| $pin | $root | $num | $num | $num | $num | $num | $num | $num | $num |\$")"
    done
    for root in bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb; do
      for kind in file origin; do
        same "the list of $pin, $root, per $kind" 1 "$(printf '%s\n' "$sec" | grep -c -E "^- $pin, $root, per $kind: ([^ ,]+ $num, ){4,}[^ ,]+ $num\$")"
      done
    done
  done
  same "it holds the head of the sprint table" 1 "$(printf '%s\n' "$sec" | grep -c '^| pin | sprint | slots in its files | slots it starts |$')"
  for pin in d6d4a5f0 5d4a2888; do
    for sprint in rbs-foundations rbs-tests rbs-domain rbs-use-cases rbs-adapters rbs-plugins; do
      same "the sprint row of $pin, $sprint" 1 "$(printf '%s\n' "$sec" | grep -c "^| $pin | $sprint | $num | $num |\$")"
    done
  done
  order=$(printf '%s\n' "$sec" | sed -n 's/^Order of the remaining RBS sprints: \(.*\)\.$/\1/p')
  same "it states the order once" 1 "$(printf '%s\n' "$order" | grep -c .)"
  same "the order names the six sprints once each" "rbs-adapters rbs-domain rbs-plugins rbs-strict rbs-tests rbs-use-cases" \
    "$(printf '%s\n' "$order" | tr ',' '\n' | sed 's/^ *//' | sort | paste -s -d' ' -)"
  same "rbs-strict is last" "rbs-strict" "$(printf '%s\n' "$order" | tr ',' '\n' | sed 's/^ *//' | tail -n 1)"
  # The rule of the sprint file: rbs-tests follows this sprint when the test
  # side starts most of the widened slots of the runner at 5d4a2888, else it
  # follows the layer sprints, which go in the order of the slots they start.
  runner=$(printf '%s\n' "$sec" | grep "^| 5d4a2888 | test/runner/run_all.rb | ")
  total=$(printf '%s\n' "$runner" | awk -F'|' '{ gsub(/ /, "", $4); print $4 }')
  testside=$(printf '%s\n' "$runner" | awk -F'|' '{ gsub(/ /, "", $5); print $5 }')
  first=$(printf '%s\n' "$order" | tr ',' '\n' | sed 's/^ *//' | head -n 1)
  if [ "$((testside * 2))" -gt "${total:-0}" ]; then want_first=rbs-tests; else want_first=notests; fi
  if [ "$want_first" = rbs-tests ]; then
    same "the test side starts most of the slots, so rbs-tests comes first" rbs-tests "$first"
  else
    same "the carat side starts most of the slots, so rbs-tests does not come first" 0 "$([ "$first" = rbs-tests ] && echo 1 || echo 0)"
    layers=$(printf '%s\n' "$sec" | grep -E '^\| 5d4a2888 \| rbs-(domain|use-cases|adapters|plugins) \| ' |
      awk -F'|' '{ gsub(/ /, "", $3); gsub(/ /, "", $5); print $5, $3 }' | sort -k1,1nr -k2,2 | awk '{ print $2 }' | paste -s -d' ' -)
    same "the layer sprints go in the order of the slots they start" "$layers" \
      "$(printf '%s\n' "$order" | tr ',' '\n' | sed 's/^ *//' | grep -E '^rbs-(domain|use-cases|adapters|plugins)$' | paste -s -d' ' -)"
  fi
}

# group_queue: the order line of docs/queue-feature.md (the decision "Order",
# which names the tracks) names the order of the remaining RBS sprints the
# design records, word for word, and the file stays within the
# feature lane's budget of 6976 bytes.
group_queue() {
  design=$(change_file design.md)
  order=$(sed -n '/^## Widening origins$/,/^## /p' "$design" 2> /dev/null | sed -n 's/^Order of the remaining RBS sprints: \(.*\)\.$/\1/p')
  same "the design states the order" 1 "$(printf '%s\n' "$order" | grep -c .)"
  line=$(grep '^- Order ' docs/queue-feature.md)
  same "the queue has one order line" 1 "$(printf '%s\n' "$line" | grep -c .)"
  case $line in
    *"$order"*) ;;
    *) echo "fail: the order line names the order of the design"; printf 'wanted: %s\n' "$order"; printf 'got:    %s\n' "$line"; fail=1 ;;
  esac
  same "the order line says it is the measured order" 1 "$(printf '%s\n' "$line" | grep -c 'widening origins')"
  same "the queue file is within its budget" 1 "$([ "$(wc -c < docs/queue-feature.md | tr -d ' ')" -le 6976 ] && echo 1 || echo 0)"
}

groups=${*:-count target design queue}
for g in $groups; do
  case $g in
    count) group_count ;;
    target) group_target ;;
    design) group_design ;;
    queue) group_queue ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   widen origins: $groups"; fi
exit "$fail"
