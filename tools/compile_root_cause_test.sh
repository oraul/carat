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
# groups: load required rerun figures bisect wired note
# Run from the repository root. The groups that compile use the toolchain of
# PREFIX (tmp/.toolchain when it is not set), which this script puts on its
# own PATH, so it passes run alone as well as under make.
set -u
PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH"
export PATH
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

# change_file NAME: the path of NAME in the change compile-root-cause, open or archived.
change_file() {
  for dir in openspec/changes/compile-root-cause openspec/changes/archive/*-compile-root-cause; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/compile-root-cause/$1"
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

# holds SHA: HEAD holds the commit SHA. A checkout marked shallow that lacks
# the commit (CI's, with two commits of history) cannot say, so it counts as
# holding it; a checkout that has the commit, or the whole history, is asked.
holds() {
  git merge-base --is-ancestor "$1" HEAD 2> /dev/null && return 0
  [ "$(git rev-parse --is-shallow-repository 2> /dev/null)" = true ] || return 1
  git cat-file -e "$1^{commit}" 2> /dev/null && return 1
  return 0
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

# group_figures: the design records, in the section "Measures at d6d4a5f0",
# the measures of the amendment of 2026-12-13 taken through make
# analysis-budget, interleaved in one session, three repeats each, with the
# peak memory: the runner, the runner without the tests of the test-only
# Plugin subclasses, the runner of domain and adapters tests only,
# test/json.rb, test/domain_buffer.rb, and test/editor_motions.rb with the
# memo's default and with SPINEL_IMEMO=tree, each row read as a table row.
FIG_HEAD='| variant | repeat | wall s | analysis s | an_cls_facts s | fixpoint s | rounds | peak MB |'
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Measures at d6d4a5f0")
  same "the design has the section" 1 "$(count "$sec" '^## Measures at d6d4a5f0$')"
  same "the table's head" 1 "$(count "$sec" "^$(printf '%s' "$FIG_HEAD" | sed 's/[|]/[|]/g')\$")"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it measured" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design says the machine and its noise" 1 "$(count "$sec" '^- Machine and noise: ')"
  num='[0-9][0-9]*([.][0-9]+)?'
  for variant in runner runner-noplug runner-domadp json domain-buffer editor-motions editor-motions-imemo-tree; do
    for rep in 1 2 3; do
      same "the row of $variant, repeat $rep" 1 "$(count "$sec" "^[|] $variant [|] $rep [|] $num [|] $num [|] $num [|] $num [|] [0-9]+ [|] $num [|]\$")"
    done
    same "the reading of $variant" 1 "$(count "$sec" "^- Reading $variant: ")"
  done
}

# group_bisect: the design records, in the section "Bisect of
# d6d4a5f0..5d4a2888", the first commit of Spinel's history between the pin
# and the bumped commit whose compiles are slower (found in a scratch clone,
# diagnosis only, never a pin) or why the bisect could not run, and a table
# of the passes at both ends; the root-cause note of docs/spinel-notes.md
# names the same commit.
group_bisect() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Bisect of d6d4a5f0..5d4a2888")
  same "the design has the section" 1 "$(count "$sec" '^## Bisect of d6d4a5f0[.][.]5d4a2888$')"
  first=$(printf '%s\n' "$sec" | sed -n 's/^- First bad commit: \([0-9a-f]\{9,40\}\) .*/\1/p' | head -n 1)
  could_not=$(count "$sec" '^- The bisect could not run: .')
  same "the design names the first bad commit or why none was found" 1 "$([ -n "$first" ] || [ "$could_not" -gt 0 ] && echo 1 || echo 0)"
  if [ -n "$first" ]; then
    notes=$(grep -c -F -- "$first" "$NOTES")
    same "the note names the first bad commit $first" 1 "$([ "$notes" -gt 0 ] && echo 1 || echo 0)"
  fi
  same "the table's head" 1 "$(count "$sec" '^[|] pass [|] d6d4a5f0 ms [|] 5d4a2888 ms [|] times [|]$')"
  num='[0-9][0-9]*([.][0-9]+)?'
  rows=$(count "$sec" "^[|] (infer_param_types_settle|infer_write_types|analysis_fixpoint|an_late_widen|an_method_backstops|an_cls_facts) [|] $num [|] $num [|] $num [|]\$")
  same "the table has the six passes the sprint names" 6 "$rows"
}

# group_wired: the script is in the code map, and tools/tools_test.sh holds a
# row for each group named in this file's header, and one that refuses an
# unknown group, so make tools-test (which make check runs) runs every probe.
group_wired() {
  same "the code map lists the script" 1 "$(grep -c -x -F -- '- `tools/compile_root_cause_test.sh`' docs/codebase-map.md)"
  names=$(sed -n 's/^# groups: //p' tools/compile_root_cause_test.sh | head -n 1)
  same "the header names the groups" 1 "$([ -n "$names" ] && echo 1 || echo 0)"
  for g in $names; do
    same "tools/tools_test.sh runs the group $g" 1 "$(grep -c -F -- "sh tools/compile_root_cause_test.sh $g' _ " tools/tools_test.sh)"
  done
  same "tools/tools_test.sh refuses an unknown group" 1 "$(grep -c -F -- 'expect "compile root cause: an unknown group is refused" 2' tools/tools_test.sh)"
}

# group_note: the note of docs/spinel-notes.md, in its section "The compile
# root cause", gives each cause a bullet of its own with the label named here
# (the chain, the load, what is required and not called, the dropped seeds, the
# new pin and its first bad commit, the candidates measured one by one, the
# miscompile that belongs to the bump), a probe claim for each probe group of
# this script, and each open question as an "Open:" bullet that says what was
# tried.
group_note() {
  sec=$(section "$NOTES" "The compile root cause")
  same "the note has its section" 1 "$(count "$sec" '^## The compile root cause$')"
  for label in 'Load' 'Required, not called' 'Dropped seeds' 'The new pin' 'Candidates' 'Miscompile'; do
    same "the note has the bullet $label" 1 "$(count "$sec" "^- $label: ")"
  done
  for probe in load required rerun; do
    same "the note claims a ratio for the probe $probe" 1 "$(count "$sec" "Probe $probe claims at least [0-9][0-9.]* times")"
  done
  # A question the recheck of a pin closed keeps its bullet as "Closed at SHA:
  # the question: what was measured", the key in the question; one still open
  # says what was tried.
  for key in 'PluginLink' 'comparable.rb:134' 'desugar' '3f2edb3f'; do
    asked=$(count "$sec" "^- Open: .*$key.* tried: ")
    closed=$(count "$sec" "^- Closed at [0-9a-f]{8}: [^:]*$key")
    same "the note has one question on $key, open with what was tried or closed at a pin" 1 "$((asked + closed))"
  done
  for cand in 'the whole-program load' 'the widened slots' 'the untyped receivers' 'the method families' 'the size of the graph' 'the flags'; do
    same "the candidates bullet says $cand" 1 "$(count "$sec" "^- Candidates: .*$cand")"
  done
}

groups=${*:-load required rerun figures bisect wired note}
for g in $groups; do
  case $g in
    load) group_load ;;
    required) group_required ;;
    rerun) group_rerun ;;
    figures) group_figures ;;
    bisect) group_bisect ;;
    wired) group_wired ;;
    note) group_note ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   compile root cause: $g"
done
