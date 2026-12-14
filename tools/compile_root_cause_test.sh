#!/bin/sh
# Tests the root cause of the slow compile (the change compile-root-cause):
# each cause the root-cause note of docs/spinel-notes.md names is reproduced
# by a reduced probe, which runs through Spinel and the guard of
# tools/spinel_warnings.sh and fails when it does not show the cost the note
# claims. The probes are written into a temporary directory by this script,
# so none lives in the repository, and each is judged by a ratio of two
# measures of one run, never by a second, since the time depends on the
# machine. The note states each claim as "Probe NAME claims at least N
# times", and the group of NAME measures the ratio and fails when it is
# lower.
# Usage: sh tools/compile_root_cause_test.sh [GROUP...]   with no group, every group runs;
# groups: load required rerun
# Run from the repository root. The groups that compile use the toolchain of
# PATH, as the Makefile does (tmp/.toolchain/bin).
set -u
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-root-cause-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
NOTES=docs/spinel-notes.md

# claim NAME: the number the note gives as the lowest ratio the probe NAME
# must show, empty when the note holds no such claim.
claim() {
  grep -F -- "Probe $1 claims at least " "$NOTES" 2> /dev/null | head -1 |
    sed -n "s/.*Probe $1 claims at least \\([0-9][0-9.]*\\) times.*/\\1/p"
}

# compile NAME FILE: compile the probe to C with the flags of every compile
# (spin flags, -O 0, --warn-widen, --strict-rbs) through the guard, with
# Spinel's phase report kept in $work/NAME.log; the status is the guard's.
compile() {
  SP_TIMING=1 sh tools/spinel_warnings.sh run "$1" "$work/$1.log" "$1 did not compile" -- \
    spinel $(spin flags) "$2" -c -O 0 --warn-widen --strict-rbs -o "$work/$1.c" > "$work/$1.out" 2>&1
}

# phase LOG PHASE KEY: the value of KEY (ms, methods, rounds, calls, changed)
# on the line of a phase or a pass of the report, empty when absent.
phase() {
  awk -v phase="$2" -v key="$3" '
    index($0, "phase=" phase " ") || index($0, "pass=" phase " ") {
      for (i = 1; i <= NF; i++) if (index($i, key "=") == 1) { print substr($i, length(key) + 2); exit }
    }' "$1"
}

# same NAME WANT GOT: fail unless the two texts are equal and not empty.
same() {
  if [ -z "$3" ] || [ "$2" != "$3" ]; then
    echo "fail: $1: wanted $2, got $3"
    fail=1
  fi
}

# at_least NAME GOT WANT WHAT: fail unless GOT is a number of at least WANT.
at_least() {
  if ! awk -v g="$2" -v w="$3" 'BEGIN { exit !(g != "" && g + 0 >= w + 0) }'; then
    echo "fail: $1: $4 is $2, the note claims at least $3"
    fail=1
  fi
}

# ratio A B: A over B to two places, 0 when B is empty or zero.
ratio() {
  awk -v a="$1" -v b="$2" 'BEGIN { if (b + 0 > 0) printf "%.2f", a / b; else print 0 }'
}

# group_load: a program that requires the whole library and calls nothing
# analyzes several times longer than one that requires only the domain layer
# (the entities, which carat.rb requires first), whose methods it never calls
# either.
group_load() {
  want=$(claim load)
  if [ -z "$want" ]; then
    echo "fail: the root-cause note of $NOTES holds no line \"Probe load claims at least N times\""
    fail=1
    return
  fi
  grep -E '^require_relative "carat/(version|plugin_api|domain/)' carat.rb | sed 's/^require_relative/require/' > "$work/load_domain.rb"
  echo 'require "carat"' > "$work/load_library.rb"
  if ! compile load_domain "$work/load_domain.rb" || ! compile load_library "$work/load_library.rb"; then
    cat "$work/load_domain.out" "$work/load_library.out"
    echo "fail: a probe of the load did not compile"
    fail=1
    return
  fi
  domain=$(phase "$work/load_domain.log" analysis ms)
  library=$(phase "$work/load_library.log" analysis ms)
  at_least load "$(ratio "$library" "$domain")" "$want" "the analysis of the whole library over the domain layer's ($library ms over $domain ms)"
}

# unreached_probe N: a program of N+1 classes of five methods each, whose
# method names the one class it calls holds, so Spinel keeps them: the other
# N classes are never instantiated and no method of theirs is called.
unreached_probe() {
  awk -v n="$1" 'BEGIN {
    for (i = 0; i <= n; i++) {
      printf "class Box%d\n  def initialize\n    @a = []\n    @n = %d\n  end\n", i, i
      for (m = 0; m < 5; m++) {
        printf "  def m%d(x)\n    s = x.to_s\n    t = s + \"%d\"\n    @a << t\n    @n = @n + t.size\n", m, i
        printf "    if @n > 100\n      @a = []\n    end\n    @n\n  end\n"
      }
      printf "end\n"
    }
    printf "b = Box0.new\n"
    for (m = 0; m < 5; m++) printf "puts b.m%d(%d)\n", m, m
  }'
}

# group_required: the analysis follows what a program requires, not what it
# calls: tripling the classes nothing instantiates multiplies the analysis,
# while the C of both programs holds the same methods.
group_required() {
  want=$(claim required)
  if [ -z "$want" ]; then
    echo "fail: the root-cause note of $NOTES holds no line \"Probe required claims at least N times\""
    fail=1
    return
  fi
  unreached_probe 150 > "$work/required_small.rb"
  unreached_probe 450 > "$work/required_large.rb"
  if ! compile required_small "$work/required_small.rb" || ! compile required_large "$work/required_large.rb"; then
    cat "$work/required_small.out" "$work/required_large.out"
    echo "fail: a probe of the unreached classes did not compile"
    fail=1
    return
  fi
  small=$(phase "$work/required_small.log" analysis ms)
  large=$(phase "$work/required_large.log" analysis ms)
  at_least required "$(ratio "$large" "$small")" "$want" "the analysis of 450 unreached classes over that of 150 ($large ms over $small ms)"
  same "the C of both programs holds the same methods" "$(phase "$work/required_small.log" cg_methods methods)" "$(phase "$work/required_large.log" cg_methods methods)"
}

# rerun_probe PIN: a Data record whose member the signature says is PIN, handed
# to a method signed for an Array of Strings, the shape of Manifest#bindings
# handed to key_of: with untyped for PIN the array is boxed and the seed of
# the method's parameter is dropped.
rerun_probe() {
  cat << PROBE
class Manifest < Data.define(:name, :bindings)
  # @rbs @name: String
  # @rbs @bindings: $1
end

#: (Array[String], String) -> String
def key_of(lines, action)
  lines.each do |line|
    words = line.split(" ")
    return words[1].to_s if words.length == 3 && words[2] == action
  end
  ""
end

m = Manifest.new(name: "git", bindings: ["keymap.normal gg top"])
puts key_of(m.bindings, "top")
PROBE
}

# group_rerun: a seed the analysis drops (a signed parameter whose argument
# is boxed) makes Spinel settle the slot and run its fixpoint's passes again
# (an_settle_seed_boxes changes it, infer_write_types is called again); the
# guard fails the build on the widened parameter, and typing the member
# brings the passes and the report back to one run.
group_rerun() {
  want=$(claim rerun)
  if [ -z "$want" ]; then
    echo "fail: the root-cause note of $NOTES holds no line \"Probe rerun claims at least N times\""
    fail=1
    return
  fi
  rerun_probe untyped > "$work/rerun_boxed.rb"
  rerun_probe "Array[String]" > "$work/rerun_typed.rb"
  if compile rerun_boxed "$work/rerun_boxed.rb"; then
    echo "fail: the guard passed a probe whose signed parameter widens to untyped"
    fail=1
  fi
  if ! compile rerun_typed "$work/rerun_typed.rb"; then
    cat "$work/rerun_typed.out"
    echo "fail: the probe with a typed member did not compile through the guard"
    fail=1
    return
  fi
  same "the typed probe settles no slot" 0 "$(phase "$work/rerun_typed.log" an_settle_seed_boxes changed)"
  at_least rerun "$(phase "$work/rerun_boxed.log" an_settle_seed_boxes changed)" 1 "the slots an_settle_seed_boxes changed in the boxed probe"
  boxed=$(phase "$work/rerun_boxed.log" infer_write_types calls)
  typed=$(phase "$work/rerun_typed.log" infer_write_types calls)
  at_least rerun "$(ratio "$boxed" "$typed")" "$want" "the calls of infer_write_types in the boxed probe over the typed one's ($boxed over $typed)"
}

groups=${*:-load required rerun}
for g in $groups; do
  case $g in
    load) group_load ;;
    required) group_required ;;
    rerun) group_rerun ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   compile root cause: $g"
done
