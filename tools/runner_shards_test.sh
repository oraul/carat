#!/bin/sh
# Tests the shards of the test runner (the change compile-root-cause): the
# runner is split into shards compiled side by side only when the measured
# gain of make test-build beats the noise band, and the design records the
# figures either way; when it is split, every test is in exactly one shard.
# Usage: sh tools/runner_shards_test.sh [GROUP...]   with no group, every group runs;
# groups: decision typed coverage build generator docs
# The groups that compile use the toolchain of PREFIX (tmp/.toolchain when it
# is not set), which this script puts on its own PATH, so it passes run alone
# as well as under make.
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
PATH="${PREFIX:-$repo/tmp/.toolchain}/bin:$PATH"
export PATH
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-runner-shards-test.XXXXXX")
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

# change_file NAME: the path of NAME in the change compile-root-cause, open or archived.
change_file() {
  for dir in "$repo/openspec/changes/compile-root-cause" "$repo"/openspec/changes/archive/*-compile-root-cause; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "$repo/openspec/changes/compile-root-cause/$1"
}

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# group_decision: the design records, in the section "The runner's shards,
# measured", the wall seconds of make test-build's compile of the runner
# against the compile of four shards side by side, cold (an empty cache
# directory) and warm (the same directory again, the sources unchanged),
# three interleaved repeats each, with the peak memory of the Spinel
# processes, at the pin d6d4a5f0; it names the noise band, says in a Cold
# and a Warm bullet what each gain was, and gives the verdict, split or
# stay, with its cost; a runner that stays one program has its entry in
# docs/deferred.md.
group_decision() {
  sec=$(section "$(change_file design.md)" "The runner's shards, measured")
  same "the design has the section" 1 "$(count "$sec" "^## The runner's shards, measured$")"
  same "the section names the pin and the machine" 1 "$(count "$sec" '^- Pin and machine: .*d6d4a5f0.*four cores')"
  same "the table has its head" 1 "$(count "$sec" '^\| variant \| cache \| repeat \| wall s \| analysis s \| peak MB \|$')"
  for variant in single shards4; do
    for cache in cold warm; do
      for r in 1 2 3; do
        same "the table has the row $variant $cache $r" 1 "$(count "$sec" "^\\| $variant \\| $cache \\| $r \\| [0-9]+\\.[0-9] \\| [0-9]+\\.[0-9] \\| [0-9]+ \\|$")"
      done
    done
  done
  same "the section names the noise band" 1 "$(count "$sec" '^- Noise: .*15 s')"
  same "the section reads the cold gain" 1 "$(count "$sec" '^- Cold: .{60,}')"
  same "the section reads the warm gain" 1 "$(count "$sec" '^- Warm: .{60,}')"
  same "the section names the cost" 1 "$(count "$sec" '^- Cost: .*peak')"
  same "the section gives one verdict" 1 "$(count "$sec" '^- Verdict: (split|stay)( |$)')"
  verdict=$(printf '%s\n' "$sec" | sed -n 's/^- Verdict: \([a-z]*\).*/\1/p' | head -n 1)
  deferred=$(grep -c '^## .*(runner-shards)$' "$repo/docs/deferred.md")
  if [ "$verdict" = stay ]; then
    same "a runner that stays one program has its entry in the deferred list" 1 "$deferred"
  else
    same "a split runner has no entry in the deferred list" 0 "$deferred"
  fi
}

# group_typed: the four tests that hand ProgramRead#read an empty hash
# literal give it a typed environment (an instance variable pinned
# Hash[String, String]), so a program that holds them, as a shard does,
# compiles under --strict-rbs: an empty literal with no typed caller beside
# it reaches begin_capture untyped and Spinel refuses the compile, which the
# whole runner hid because other tests hand it a typed hash.
group_typed() {
  root="$work/typed.rb"
  : > "$root"
  for t in drivers_program_task drivers_program_task_cancel plugins_program_task plugins_program_task_limit; do
    echo "require_relative \"$repo/test/$t\"" >> "$root"
  done
  (cd "$repo" && spinel $(spin flags) "$root" -c -O 0 --warn-widen --strict-rbs -o "$work/typed.c") > "$work/typed.out" 2>&1
  same "the four tests compile together under --strict-rbs" 0 "$(grep -c -- '--strict-rbs' "$work/typed.out")"
  same "the compile wrote its C" 1 "$([ -s "$work/typed.c" ] && echo 1 || echo 0)"
  if [ "$(grep -c -- '--strict-rbs' "$work/typed.out")" != 0 ]; then
    grep -- '--strict-rbs' "$work/typed.out" | head -n 3
  fi
}

# fixture DIR: a tree of two tests, a and b, one in each of two shards,
# which the whole runner requires.
fixture() {
  mkdir -p "$1/test/runner"
  for t in a b; do
    echo "module ${t}Test; end" > "$1/test/$t.rb"
  done
  printf 'require_relative "../a"\n\nmodule RunnerShard1\n  def self.run(name)\n    case name\n    when "a" then aTest.main\n    else\n      return false\n    end\n    true\n  end\nend\n' > "$1/test/runner/shard_1.rb"
  printf 'require_relative "../b"\n\nmodule RunnerShard2\n  def self.run(name)\n    case name\n    when "b" then bTest.main\n    else\n      return false\n    end\n    true\n  end\nend\n' > "$1/test/runner/shard_2.rb"
  printf 'require_relative "shard_1"\nrequire_relative "shard_2"\n' > "$1/test/runner/run_all.rb"
}

# checked DIR: what tools/shards.sh check says of the tree DIR, and its status.
checked() {
  SHARDS_ROOT="$1" sh "$here/shards.sh" check 2>&1
  echo "status $?"
}

# group_coverage: sh tools/shards.sh check holds every test in exactly one
# shard, each shard requiring what it runs and the whole runner requiring
# every shard, against a known good tree and a known bad one for each fault,
# and the repository itself passes.
group_coverage() {
  d="$work/cov"
  fixture "$d"
  same "a tree of two tests in two shards passes" "shards: 2 tests in 2 shards, each in one
status 0" "$(checked "$d")"
  echo "module cTest; end" > "$d/test/c.rb"
  same "a test in no shard fails" "shards: c is in no shard
status 1" "$(checked "$d")"
  rm "$d/test/c.rb"
  cp "$d/test/runner/shard_2.rb" "$work/shard_2.keep"
  printf 'require_relative "../a"\n' | cat - "$work/shard_2.keep" | sed 's/^    when "b" then bTest.main$/    when "b" then bTest.main\n    when "a" then aTest.main/' > "$d/test/runner/shard_2.rb"
  same "a test in two shards fails" "shards: a is in two shards (1 and 2)
status 1" "$(checked "$d")"
  cp "$work/shard_2.keep" "$d/test/runner/shard_2.rb"
  sed 's/^    when "b" then bTest.main$/    when "b" then bTest.main\n    when "ghost" then ghostTest.main/' "$work/shard_2.keep" > "$d/test/runner/shard_2.rb"
  same "a name with no test file fails" "shards: shard 2 names ghost, which has no test/ghost.rb
shards: shard 2 has a when line for ghost but does not require it
status 1" "$(checked "$d")"
  grep -v 'when "b"' "$work/shard_2.keep" > "$d/test/runner/shard_2.rb"
  same "a required test that no when line runs fails" "shards: b is in no shard
shards: shard 2 requires b but has no when line for it
status 1" "$(checked "$d")"
  cp "$work/shard_2.keep" "$d/test/runner/shard_2.rb"
  printf 'require_relative "shard_1"\n' > "$d/test/runner/run_all.rb"
  same "a shard the whole runner leaves out fails" "shards: run_all.rb does not require shard_2
status 1" "$(checked "$d")"
  tests=$(ls "$repo"/test/*.rb | wc -l | tr -d ' ')
  want=$(sh "$here/shards.sh" check 2>&1 | head -n 1)
  same "the repository holds each of its tests in one shard" "shards: $tests tests in 4 shards, each in one" "$want"
  same "the list has a line for each test" "$tests" "$(sh "$here/shards.sh" list | wc -l | tr -d ' ')"
}

# stub_shards: a stub spin, spinel, and spinel-doctor under $work/tc, which
# make's PATH puts first. The stub spinel records each root it compiles, with
# the seconds it started and ended (it takes two), writes a binary that
# prints its own path and arguments, and prints the timing lines of a report
# when SP_TIMING is set: an_cls_facts 1000 ms, analysis 1000 ms (3000 for the
# binary named run_all_3, 9000 when STUB_RATIO_BAD names that binary's number),
# and refuses a compile of the binary STUB_FAIL names.
stub_shards() {
  tc="$work/tc"
  mkdir -p "$tc/bin" "$tc/out"
  cat > "$tc/bin/spinel" <<'STUB'
#!/bin/sh
# the questions of tools/up_to_date.sh (the version, the load graph) are no compile
case " $* " in *" --version "* | *" --dump-load-graph "*) exit 0 ;; esac
out=
root=
while [ $# -gt 0 ]; do
  case $1 in
    -o) out=$2; shift ;;
    *.rb) root=$1 ;;
  esac
  shift
done
case $out in
  *.repeat*) exit 0 ;;
esac
k=${out##*_}
echo "$root" >> "$STUB_OUT/compiled"
echo "start $(date +%s)" >> "$STUB_OUT/stamps"
sleep 2
echo "end $(date +%s)" >> "$STUB_OUT/stamps"
if [ "${STUB_FAIL:-}" = "$k" ]; then
  echo "spinel: $root: a stub error" >&2
  exit 1
fi
printf '#!/bin/sh\necho "ran $0 $*"\n' > "$out"
chmod +x "$out"
analysis=1000
[ "$k" = 3 ] && analysis=3000
[ "${STUB_RATIO_BAD:-}" = "$k" ] && analysis=9000
[ -n "${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=1000\nspinel-timing: phase=analysis ms=%s\nspinel-timing: phase=analysis_renarrow rounds=0\n' "$analysis" >&2
exit 0
STUB
  printf '#!/bin/sh\nexit 0\n' > "$tc/bin/spin"
  printf '#!/bin/sh\necho "spinel-doctor: clean"\n' > "$tc/bin/spinel-doctor"
  chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"
}

# shards_make [VAR=VALUE...]: make test-build of the repository on the stubs,
# in a fresh output directory, its output in $work/out.
shards_make() {
  rm -rf "$tc/out"
  mkdir -p "$tc/out"
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" "$@" make -s --no-print-directory -C "$repo" \
    PREFIX="$tc" TEST_BIN="$tc/out/run_all" SPINEL_CACHE_DIR="$tc/cache" test-build > "$work/out" 2>&1
}

# group_build: make test-build compiles the shards side by side (each
# compile starts before another ends), checks each shard's analysis against
# the budget with its own report (a shard over the ratio fails the build, one
# that does not compile fails it naming its root and writes no runner), writes
# the runner build/test/run_all that runs a test from the binary of the shard
# that holds it (an unknown name exits 2), and copies the report of the
# slowest shard to run_all.timing for make metrics and make diagnose.
group_build() {
  stub_shards
  shards_make
  same "make test-build passes on the stubs" 0 "$?"
  same "it compiled four roots" 4 "$(wc -l < "$tc/out/compiled" | tr -d ' ')"
  for k in 1 2 3 4; do
    same "it compiled shard $k" 1 "$(grep -c -x "test/runner/shard_$k.rb" "$tc/out/compiled")"
    same "it wrote the binary of shard $k" 1 "$([ -x "$tc/out/run_all_$k" ] && echo 1 || echo 0)"
    same "it wrote the report of shard $k" 1 "$([ -f "$tc/out/run_all_$k.timing" ] && echo 1 || echo 0)"
  done
  same "it never compiled the whole runner" 0 "$(grep -c -x 'test/runner/run_all.rb' "$tc/out/compiled")"
  last_start=$(sed -n 's/^start //p' "$tc/out/stamps" | sort -n | tail -n 1)
  first_end=$(sed -n 's/^end //p' "$tc/out/stamps" | sort -n | head -n 1)
  same "every shard started before one ended" 1 "$([ "$last_start" -le "$first_end" ] && echo 1 || echo 0)"
  same "the runner is a script" 1 "$([ -x "$tc/out/run_all" ] && head -n 1 "$tc/out/run_all" | grep -c '^#!/bin/sh$')"
  for name in adapters_assembly drivers_main_loop use_cases_toggle_reading; do
    k=$(sh "$here/shards.sh" list | awk -v n="$name" '$2 == n { print $1 }')
    same "the runner runs $name from shard $k" "ran $tc/out/run_all_$k $name" "$("$tc/out/run_all" "$name" | sed "s|^ran [^ ]*/out/|ran $tc/out/|")"
  done
  "$tc/out/run_all" no_such_test > "$work/unknown" 2>&1
  same "an unknown name exits 2" 2 "$?"
  same "it says the name" 1 "$(grep -c '^run_all: unknown test "no_such_test"' "$work/unknown")"
  same "the report is the slowest shard's" "$(grep 'phase=analysis ms=' "$tc/out/run_all_3.timing")" "$(grep 'phase=analysis ms=' "$tc/out/run_all.timing")"

  shards_make STUB_RATIO_BAD=2
  same "a shard over the ratio fails the build" 2 "$?"
  same "it names the shard" 1 "$([ "$(grep -c "test/runner/shard_2.rb" "$work/out")" -ge 1 ] && echo 1 || echo 0)"

  shards_make STUB_FAIL=4
  same "a shard that does not compile fails the build" 2 "$?"
  same "it names its root" 1 "$(grep -c 'test/runner/shard_4.rb did not compile; no test ran' "$work/out")"
  same "it writes no runner" 0 "$([ -e "$tc/out/run_all" ] && echo 1 || echo 0)"
}

# group_generator: tools/new.sh test (make new-test) wires the test into the
# shard with the fewest tests, the lowest number on a tie, in sorted order,
# its require and its when line, and leaves the other shards and
# test/runner/run_all.rb as they were; the tree it leaves passes
# sh tools/shards.sh check.
group_generator() {
  g="$work/gen"
  rm -rf "$g"
  mkdir -p "$g/docs" "$g/tools" "$g/carat" "$g/test/runner"
  cp "$repo/docs/codebase-map.md" "$g/docs/"
  cp "$repo/tools/load_budget.txt" "$g/tools/"
  cp "$repo/carat/testing.rb" "$g/carat/"
  for t in a b c; do
    echo "module ${t}Test; end" > "$g/test/$t.rb"
  done
  printf 'require_relative "../a"\nrequire_relative "../c"\n\nmodule RunnerShard1\n  def self.run(name)\n    case name\n    when "a" then aTest.main\n    when "c" then cTest.main\n    else\n      return false\n    end\n    true\n  end\nend\n' > "$g/test/runner/shard_1.rb"
  printf 'require_relative "../b"\n\nmodule RunnerShard2\n  def self.run(name)\n    case name\n    when "b" then bTest.main\n    else\n      return false\n    end\n    true\n  end\nend\n' > "$g/test/runner/shard_2.rb"
  printf 'require_relative "shard_1"\nrequire_relative "shard_2"\n' > "$g/test/runner/run_all.rb"
  cp "$g/test/runner/shard_1.rb" "$work/gen.shard_1"
  cp "$g/test/runner/run_all.rb" "$work/gen.run_all"
  same "the shard with the fewest tests is the second" "test/runner/shard_2.rb" "$(SHARDS_ROOT="$g" sh "$here/shards.sh" pick)"
  out=$(NEW_ROOT="$g" sh "$here/new.sh" test domain_probe "Window tests" 2>&1)
  same "new test writes a test in a tree of shards" 0 "$?"
  same "it says the shard it wired the test into" 1 "$(printf '%s\n' "$out" | grep -c 'shard_2[.]rb')"
  same "the require is in the shard with the fewest tests, in order" 'require_relative "../b"
require_relative "../domain_probe"' "$(grep '^require_relative' "$g/test/runner/shard_2.rb")"
  same "the when line is in that shard, in order" '    when "b" then bTest.main
    when "domain_probe" then DomainProbeTest.main' "$(grep '^    when' "$g/test/runner/shard_2.rb")"
  same "the other shard is as it was" "$(cat "$work/gen.shard_1")" "$(cat "$g/test/runner/shard_1.rb")"
  same "the whole runner is as it was" "$(cat "$work/gen.run_all")" "$(cat "$g/test/runner/run_all.rb")"
  same "the tree it leaves passes the check" "shards: 4 tests in 2 shards, each in one" "$(SHARDS_ROOT="$g" sh "$here/shards.sh" check 2>&1)"
  out=$(NEW_ROOT="$g" sh "$here/new.sh" test zebra "Window tests" 2>&1)
  same "a second test is written" 0 "$?"
  same "the second goes to the first shard, the tie going to the lowest number" 'require_relative "../a"
require_relative "../c"
require_relative "../zebra"' "$(grep '^require_relative' "$g/test/runner/shard_1.rb")"
  same "and its when line is there" '    when "a" then aTest.main
    when "c" then cTest.main
    when "zebra" then ZebraTest.main' "$(grep '^    when' "$g/test/runner/shard_1.rb")"
  out=$(NEW_ROOT="$g" sh "$here/new.sh" test zebra "Window tests" 2>&1)
  same "a test that a shard runs is refused" 2 "$?"
}

# group_docs: docs/conventions.md says the shape of the runner in the
# bullet about a test program (four shards, test/runner/shard_K.rb, compiled
# side by side by make test-build, held in order by sh tools/shards.sh check,
# the whole runner in test/runner/run_all.rb for the measures), in the row of
# make test-build and in the analysis-budget bullet; docs/examples.md says
# that the generator wires a test into the shard with the fewest tests; the
# map lists every shard and the script and says in its group that the runner
# is shards.
group_docs() {
  conv="$repo/docs/conventions.md"
  bullet=$(grep '^- Each `test/<name>.rb` is a module' "$conv")
  same "the bullet about a test program says the runner is four shards" 1 "$(count "$bullet" 'test/runner/shard_1[.]rb.*four|four.*test/runner/shard_1[.]rb')"
  same "it says they are compiled side by side" 1 "$(count "$bullet" 'side by side')"
  same "it says sh tools/shards.sh check holds each test in one shard" 1 "$(count "$bullet" 'sh tools/shards[.]sh check')"
  same "it names the whole runner for the measures" 1 "$(count "$bullet" 'the whole runner.*test/runner/run_all[.]rb|test/runner/run_all[.]rb.*the whole runner')"
  same "it no longer says every test is compiled once in one program" 0 "$(count "$bullet" 'compiled once, in one program')"
  row=$(grep '^| `make test-build`, `make test-run`' "$conv")
  same "the row of make test-build says the shards" 1 "$(count "$row" 'shards')"
  budget=$(grep '^- The analysis budget fails when' "$conv")
  same "the analysis-budget bullet says each shard is checked" 1 "$(count "$budget" 'each shard')"
  wiring=$(grep '^Wiring: the program and a snapshot' "$repo/docs/examples.md")
  same "docs/examples.md wires a test into the shard with the fewest tests" 1 "$(count "$wiring" 'shard of .test/runner/. with the fewest tests')"
  same "docs/examples.md no longer names run_all.rb as the place of the lines" 0 "$(count "$wiring" 'test/runner/run_all[.]rb')"
  map="$repo/docs/codebase-map.md"
  for f in test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb tools/shards.sh tools/runner_shards_test.sh; do
    same "the map lists $f" 1 "$(grep -c -x -F -e "- \`$f\`" "$map")"
  done
  same "the map's runner group says its shards" 1 "$(awk '/^### Lint smoke and runner$/ { on = 1; next } /^#/ { on = 0 } on && /^Belongs:.*shards/ { n++ } END { print n + 0 }' "$map")"
}

groups=${*:-decision typed coverage build generator docs}
for g in $groups; do
  case $g in
    decision) group_decision ;;
    typed) group_typed ;;
    coverage) group_coverage ;;
    build) group_build ;;
    generator) group_generator ;;
    docs) group_docs ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   runner shards: $g"
done
