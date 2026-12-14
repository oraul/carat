#!/bin/sh
# Tests the placement of the plugins (the change compile-root-cause): the
# plugins leave carat.rb, and each program that names one requires it, only
# when the measured gain of the analysis beats the noise band, and the design
# records the figures either way; a registry that stays in carat.rb has its
# entry in docs/sprints/deferred.md.
# Usage: sh tools/plugins_out_test.sh [GROUP...]   with no group, every group runs;
# groups: decision
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0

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

# group_decision: the design records, in the section "The plugins in or out of
# carat.rb, measured", the analysis seconds of seven programs (the whole
# runner, bin/carat.rb, and a sampled test of each of five layers) with the
# registry required by carat.rb ("in") and not ("out"), three interleaved
# repeats each, with the peak memory of the Spinel process, at the pin
# d6d4a5f0; it names the noise band, says what the runner, bin/carat.rb and
# the tests gained, names the cost, and gives the verdict, move or stay. A
# registry that stays in carat.rb has its entry in docs/sprints/deferred.md
# and carat.rb requires it still; one that moves leaves carat.rb, and the
# deferred list has no entry for it.
group_decision() {
  sec=$(section "$(change_file design.md)" "The plugins in or out of carat.rb, measured")
  same "the design has the section" 1 "$(count "$sec" '^## The plugins in or out of carat[.]rb, measured$')"
  same "the section names the pin and the machine" 1 "$(count "$sec" '^- Pin and machine: .*d6d4a5f0.*four cores')"
  same "the table has its head" 1 "$(count "$sec" '^\| variant \| program \| repeat \| analysis s \| peak MB \|$')"
  for variant in in out; do
    for program in test/runner/run_all.rb bin/carat.rb test/adapters_key_decoder_split.rb test/drivers_ansi_terminal_reply_grows.rb test/editor_cmdline.rb test/use_cases_docs_surface.rb test/domain_theme_groups.rb; do
      for r in 1 2 3; do
        same "the table has the row $variant $program $r" 1 "$(count "$sec" "^\\| $variant \\| $program \\| $r \\| [0-9]+\\.[0-9] \\| [0-9]+ \\|\$")"
      done
    done
  done
  same "the section names the noise band" 1 "$(count "$sec" '^- Noise: .*15 s')"
  same "the section reads the runner's gain" 1 "$(count "$sec" '^- Runner: .{60,}')"
  same "the section reads bin/carat.rb's gain" 1 "$(count "$sec" '^- Entry point: .{60,}')"
  same "the section reads the tests' gain" 1 "$(count "$sec" '^- Tests: .{60,}')"
  same "the section names the cost" 1 "$(count "$sec" '^- Cost: .{60,}')"
  same "the section gives one verdict" 1 "$(count "$sec" '^- Verdict: (move|stay)( |$)')"
  verdict=$(printf '%s\n' "$sec" | sed -n 's/^- Verdict: \([a-z]*\).*/\1/p' | head -n 1)
  deferred=$(grep -c '^## .*(plugins-out)$' "$repo/docs/sprints/deferred.md")
  required=$(grep -c '^require_relative "carat/plugins/registry"$' "$repo/carat.rb")
  if [ "$verdict" = stay ]; then
    same "a registry that stays has its entry in the deferred list" 1 "$deferred"
    same "carat.rb still requires the registry" 1 "$required"
    same "bin/carat.rb does not repeat the require" 0 "$(grep -c 'plugins/registry' "$repo/bin/carat.rb")"
  else
    same "a registry that moves has no entry in the deferred list" 0 "$deferred"
    same "carat.rb no longer requires the registry" 0 "$required"
    same "bin/carat.rb requires the registry" 1 "$(grep -c 'plugins/registry' "$repo/bin/carat.rb")"
  fi
}

groups=${*:-decision}
for g in $groups; do
  case $g in
    decision) group_decision ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   plugins out: $g"
done
