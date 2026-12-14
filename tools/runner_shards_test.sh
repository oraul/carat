#!/bin/sh
# Tests the shards of the test runner (the change compile-root-cause): the
# runner is split into shards compiled side by side only when the measured
# gain of make test-build beats the noise band, and the design records the
# figures either way; when it is split, every test is in exactly one shard.
# Usage: sh tools/runner_shards_test.sh [GROUP...]   with no group, every group runs;
# groups: decision typed coverage
# The groups that compile use the toolchain of PATH, as the Makefile does
# (tmp/.toolchain/bin).
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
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
# docs/sprints/deferred.md.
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
  deferred=$(grep -c '^## .*(runner-shards)$' "$repo/docs/sprints/deferred.md")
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

groups=${*:-decision typed coverage}
for g in $groups; do
  case $g in
    decision) group_decision ;;
    typed) group_typed ;;
    coverage) group_coverage ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   runner shards: $g"
done
