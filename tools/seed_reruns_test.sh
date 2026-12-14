#!/bin/sh
# Tests the dropped seeds of the fixpoint (the change compile-root-cause):
# Spinel drops the seed of a signed parameter or return when an untyped value
# or a raising method with no return signature reaches it, settles the slot
# in the pass an_settle_seed_boxes, and runs the passes of its fixpoint again
# from the start, once for each dropped seed. The check of
# tools/analysis_budget.sh fails a root whose report shows that pass changing
# a slot, the typing and the answers that remove the re-runs are read through
# Spinel, and the design records the figures.
# Usage: sh tools/seed_reruns_test.sh [GROUP...]   with no group, every group runs;
# groups: guard typed figures host library
#   sh tools/seed_reruns_test.sh named [REPORT...]   is a search, not a group: it prints each
#   root whose report shows an_settle_seed_boxes changing a slot, the roots being bin/carat.rb,
#   the test runner, and a program that requires the library (compiled here, or the reports
#   given), and exits 0 when it names one, 1 when it names none (the task of the raisers is
#   gone when the search finds none), 2 when a root did not compile
# The groups that compile use the toolchain of PREFIX (tmp/.toolchain when it
# is not set), which this script puts on its own PATH, so it passes run alone
# as well as under make.
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
PATH="${PREFIX:-$repo/tmp/.toolchain}/bin:$PATH"
export PATH
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-seed-reruns-test.XXXXXX")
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

# report CHANGED: the lines of Spinel's phase report that the budget reads,
# the pass an_settle_seed_boxes having changed CHANGED slots; "none" leaves
# the pass's line out, as a toolchain that does not print it does.
report() {
  printf 'spinel-timing: phase=an_cls_facts ms=1000.0\n'
  printf 'spinel-timing: phase=analysis_fixpoint ms=3000.0 rounds=9\n'
  printf 'spinel-timing: phase=analysis_renarrow ms=100.0 rounds=1\n'
  printf 'spinel-timing: pass=infer_write_types ms=500.0 calls=14 changed=9\n'
  if [ "$1" != none ]; then
    printf 'spinel-timing: pass=an_settle_seed_boxes ms=10.0 calls=3 changed=%s\n' "$1"
  fi
  printf 'spinel-timing: phase=analysis ms=4000.0\n'
}

# stub_spinel CHANGED: a spinel on the path of $work/tc that writes its -o
# file and prints the report of CHANGED on its standard error when SP_TIMING
# is set.
stub_spinel() {
  mkdir -p "$work/tc"
  {
    printf '#!/bin/sh\n'
    printf 'out=\n'
    printf 'while [ $# -gt 0 ]; do [ "$1" = -o ] && out=$2; shift; done\n'
    printf '[ -n "$out" ] && : > "$out"\n'
    printf '[ -n "${SP_TIMING:-}" ] && cat "%s" >&2\n' "$work/stub.report"
    printf 'exit 0\n'
  } > "$work/tc/spinel"
  chmod +x "$work/tc/spinel"
  report "$1" > "$work/stub.report"
}

# group_guard: a check run by make fails a root whose report shows
# an_settle_seed_boxes changing a slot: the check of one report (make
# dev-build and make test-build check their own reports so), and the compiles
# of make analysis-budget, each with a failing and a passing report, and a
# report that lacks the pass, which counts no slot and fails nothing.
group_guard() {
  root=test/runner/run_all.rb
  report 2 > "$work/two.timing"
  report 0 > "$work/zero.timing"
  report none > "$work/none.timing"

  out=$(sh "$here/analysis_budget.sh" --check 1 45000 "$root" "$work/two.timing" 2>&1)
  same "a report that settled 2 slots fails the check" 1 "$?"
  same "the failure names the pass and the count" 1 "$(printf '%s\n' "$out" | grep -c 'an_settle_seed_boxes changed 2 slot')"
  same "the failure names the root" 1 "$(printf '%s\n' "$out" | grep -c "$root.*an_settle_seed_boxes")"
  same "the failure says a dropped seed made the fixpoint run again" 1 "$(printf '%s\n' "$out" | grep -c 'dropped seed')"

  out=$(sh "$here/analysis_budget.sh" --check 1 45000 "$root" "$work/zero.timing" 2>&1)
  same "a report that settled no slot passes the check" 0 "$?"
  same "the pass prints the root's rounds" 1 "$(printf '%s\n' "$out" | grep -c 'within 1 re-narrowing rounds')"

  out=$(sh "$here/analysis_budget.sh" --check 1 45000 "$root" "$work/none.timing" 2>&1)
  same "a report without the pass passes the check" 0 "$?"

  stub_spinel 2
  out=$(cd "$work" && PATH="$work/tc:$PATH" sh "$here/analysis_budget.sh" 1 45000 "$root" 2>&1)
  same "make analysis-budget fails a root that settled 2 slots" 1 "$?"
  same "its failure names the pass and the count" 1 "$(printf '%s\n' "$out" | grep -c 'an_settle_seed_boxes changed 2 slot')"

  stub_spinel 0
  out=$(cd "$work" && PATH="$work/tc:$PATH" sh "$here/analysis_budget.sh" 1 45000 "$root" 2>&1)
  same "make analysis-budget passes a root that settled none" 0 "$?"

  # the Makefile's three checks run the script, so each has the guard
  same "make analysis-budget runs tools/analysis_budget.sh" 1 "$(grep -c '^	SPIN_FLAGS=.* sh tools/analysis_budget.sh ' "$repo/Makefile")"
  same "make dev-build and make test-build check their reports with it" 2 "$(grep -c 'sh tools/analysis_budget.sh --check ' "$repo/Makefile")"
}

# compile NAME ROOT: compile the root to C from the repository with the flags
# of every compile (spin flags, -O 0, --warn-widen, --strict-rbs) through the
# guard, with Spinel's phase report and warnings kept in $work/NAME.log and
# the guard's status in $work/NAME.status.
compile() {
  (
    cd "$repo" || exit 2
    SP_TIMING=1 sh tools/spinel_warnings.sh run "$1" "$work/$1.log" "$1 did not compile" -- \
      spinel $(spin flags) "$2" -c -O 0 --warn-widen --strict-rbs -o "$work/$1.c" > "$work/$1.out" 2>&1
    echo "$?" > "$work/$1.status"
  )
}

# settled NAME: the slots an_settle_seed_boxes changed in the report of NAME.
settled() {
  sh "$here/analysis_budget.sh" --counts "$work/$1.log" | awk '{ print $2 }'
}

# group_typed: the manifest of every plugin answers a Manifest by signature,
# the base Plugin's included, and so does every test double, so the family
# agrees and Spinel applies the return (it refuses a return the overrides
# disagree on, and widens the return of a method it versions without one);
# the two tests that hand a manifest's keymap lines to key_of keep them in a
# typed list; and the roots that load them settle no slot, which the guard
# checks as a whole. Manifest#bindings stays untyped: ManifestCheck reads a
# manifest of the wrong shape and reports it, and its rows build one, so a
# pinned member would lose them, and the pin gains no second at this toolchain
# (the design of compile-root-cause).
group_typed() {
  skipped=$(cd "$repo" && grep -rn -B1 -E '^ *def manifest$' carat test --include='*.rb' | grep -c '@rbs skip')
  same "no def manifest is under @rbs skip" 0 "$skipped"
  unsigned=$(cd "$repo" && grep -rn -B1 -E '^ *def manifest$' carat test --include='*.rb' | grep -c -- '-  *#: () -> Carat::PluginApi::Manifest$')
  total=$(cd "$repo" && grep -rn -E '^ *def manifest$' carat test --include='*.rb' | grep -c .)
  same "every def manifest carries the signature of a Manifest" "$total" "$unsigned"

  compile typed_git test/plugins_git_docs.rb &
  compile typed_containers test/plugins_containers_table.rb &
  compile typed_plugins test/domain_reading_diagram.rb &
  wait
  for name in typed_git typed_containers typed_plugins; do
    same "$name compiled through the guard" 0 "$(cat "$work/$name.status" 2> /dev/null)"
    if [ "$(cat "$work/$name.status" 2> /dev/null)" != 0 ]; then
      cat "$work/$name.out" 2> /dev/null
    fi
    same "$name: the return of manifest is not widened" 0 "$(grep -c 'the return of `manifest` widened' "$work/$name.log")"
    same "$name: no return is refused for the overrides disagreeing" 0 "$(grep -c 'return type of manifest is not applied' "$work/$name.log")"
    same "$name settled no slot" 0 "$(settled "$name")"
  done
  for name in typed_git typed_containers; do
    same "$name: key_of takes its lines typed" 0 "$(grep -c 'parameter `lines` of `key_of` widened' "$work/$name.log")"
  done
}

# group_figures: the design records, in the section "The runner's dropped
# seeds, before and after", the runner's sweeps, seconds, and slots before
# and after the typing of the manifest defs at d6d4a5f0 (two repeats each)
# and at 3f2edb3f (one each, diagnosis only, never a pin), as table rows,
# and says whether the --strict-rbs refusal and the second compile of
# tools/spinel_warnings.sh are gone, and why Manifest#bindings stays untyped.
FIG_HEAD='| variant | pin | repeat | analysis s | an_cls_facts s | fixpoint s | sweeps | settle calls | settle changed | made by Spinel | declared untyped |'
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "The runner's dropped seeds, before and after")
  same "the design has the section" 1 "$(count "$sec" "^## The runner's dropped seeds, before and after$")"
  same "the table's head" 1 "$(count "$sec" "^$(printf '%s' "$FIG_HEAD" | sed 's/[|]/[|]/g')\$")"
  num='[0-9][0-9]*([.][0-9]+)?'
  int='[0-9]+'
  for variant in runner-before runner-after; do
    for rep in 1 2; do
      same "the row of $variant at d6d4a5f0, repeat $rep" 1 "$(count "$sec" "^[|] $variant [|] d6d4a5f0 [|] $rep [|] $num [|] $num [|] $num [|] $int [|] $int [|] $int [|] $int [|] $int [|]\$")"
    done
    same "the row of $variant at 3f2edb3f" 1 "$(count "$sec" "^[|] $variant [|] 3f2edb3f [|] 1 [|] $num [|] $num [|] $num [|] $int [|] $int [|] $int [|] $int [|] $int [|]\$")"
  done
  same "no row of after has a slot settled" 0 "$(printf '%s\n' "$sec" | awk -F'|' '/^[|] runner-after / { gsub(/ /, "", $10); if ($10 != "0") n++ } END { print n + 0 }')"
  for label in 'Premise' 'Refusal' 'Bindings' 'Reading'; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{30,}")"
  done
  attempts=$(grep -c '^  attempt "$log" "$@"$' "$repo/tools/spinel_warnings.sh")
  same "tools/spinel_warnings.sh compiles once, with no second compile after a refusal" 1 "$attempts"
}

# group_host: the base Host, PluginLink, and every double that is a Host
# define read_buffer under the one signature (Integer) -> BufferView, since
# Spinel refuses a return the overrides of a family do not all declare, and
# the program that compiles them settles no slot.
group_host() {
  files=$(cd "$repo" && grep -rl -E '^ *class Host$|< (Carat::)?(PluginApi::)?Host$' carat test --include='*.rb' | sort)
  defs=0
  for f in $files; do
    prev=""
    while IFS= read -r line; do
      case $line in
        *"def read_buffer("*)
          defs=$((defs + 1))
          case $prev in
            *"#: (Integer) -> "*BufferView) ;;
            *) echo "fail: $f: def read_buffer has no signature (Integer) -> BufferView, its line above is: $prev"; fail=1 ;;
          esac
          ;;
      esac
      prev=$line
    done < "$repo/$f"
  done
  same "the base host and PluginLink define read_buffer" 1 "$([ "$defs" -ge 2 ] && echo 1 || echo 0)"
  compile host_read test/plugins_host_read_buffer.rb
  same "the test of the base host compiled through the guard" 0 "$(cat "$work/host_read.status" 2> /dev/null)"
  same "no return is refused for the overrides disagreeing" 0 "$(grep -c 'return type of read_buffer is not applied' "$work/host_read.log")"
  same "the program settled no slot" 0 "$(settled host_read)"
}

# group_library: the design records, in the section "The library root's
# dropped seeds, before and after", the fixpoint and re-narrowing seconds,
# the rounds, the calls of infer_write_types, and the slots an_settle_seed_boxes
# changed for a program that requires the library, before and after the
# answer of Host#read_buffer, at d6d4a5f0 and at 3f2edb3f (diagnosis only,
# never a pin), and what the search of the roots found.
LIB_HEAD='| variant | pin | fixpoint s | renarrow s | renarrow rounds | infer_write_types calls | settle calls | settle changed |'
group_library() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "The library root's dropped seeds, before and after")
  same "the design has the section" 1 "$(count "$sec" "^## The library root's dropped seeds, before and after$")"
  same "the table's head" 1 "$(count "$sec" "^$(printf '%s' "$LIB_HEAD" | sed 's/[|]/[|]/g')\$")"
  num='[0-9][0-9]*([.][0-9]+)?'
  int='[0-9]+'
  for variant in library-before library-after; do
    for pin in d6d4a5f0 3f2edb3f; do
      same "the row of $variant at $pin" 1 "$(count "$sec" "^[|] $variant [|] $pin [|] $num [|] $num [|] $int [|] $int [|] $int [|] $int [|]\$")"
    done
  done
  same "no row of after has a slot settled" 0 "$(printf '%s\n' "$sec" | awk -F'|' '/^[|] library-after / { gsub(/ /, "", $9); if ($9 != "0") n++ } END { print n + 0 }')"
  same "the before row at 3f2edb3f has the re-runs" 1 "$(printf '%s\n' "$sec" | awk -F'|' '/^[|] library-before [|] 3f2edb3f / { gsub(/ /, "", $9); if ($9 + 0 > 0) n++ } END { print n + 0 }')"
  for label in 'Roots' 'Reading'; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{30,}")"
  done
}

# named [REPORT...]: the search of the raisers without a return signature
# whose void drops a seed: the roots whose report shows an_settle_seed_boxes
# changing a slot, one line each, the status 0 when there is one and 1 when
# there is none. The reports given are read as they are, named by their path;
# with none, the three roots of the analysis are compiled through the guard.
named() {
  found=0
  if [ "$#" -gt 0 ]; then
    for r in "$@"; do
      n=$(sh "$here/analysis_budget.sh" --counts "$r" | awk '{ print $2 }')
      case $n in '' | '?' | 0) ;; *) echo "named: $r: an_settle_seed_boxes changed $n slot(s)"; found=1 ;; esac
    done
  else
    echo 'require "carat"' > "$work/library.rb"
    compile named_carat bin/carat.rb &
    compile named_runner test/runner/run_all.rb &
    compile named_library "$work/library.rb" &
    wait
    for name in named_carat named_runner named_library; do
      if [ "$(cat "$work/$name.status" 2> /dev/null)" != 0 ]; then
        cat "$work/$name.out" 2> /dev/null
        echo "named: $name did not compile"
        return 2
      fi
      n=$(settled "$name")
      case $n in '' | '?' | 0) ;; *) echo "named: $name: an_settle_seed_boxes changed $n slot(s)"; found=1 ;; esac
    done
  fi
  if [ "$found" -eq 1 ]; then return 0; fi
  return 1
}

if [ "${1:-}" = named ]; then
  shift
  named "$@"
  exit $?
fi

groups=${*:-guard typed figures host library}
for g in $groups; do
  case $g in
    guard) group_guard ;;
    typed) group_typed ;;
    figures) group_figures ;;
    host) group_host ;;
    library) group_library ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   seed reruns: $g"
done
