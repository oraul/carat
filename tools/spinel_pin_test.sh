#!/bin/sh
# Tests the Spinel bump: the pin, the compile times recorded beside the old
# pin's, and the notes and architecture text rechecked at the new pin.
# Usage: sh tools/spinel_pin_test.sh [GROUP...]   with no group, every group runs;
# groups: pin header generator gate newest alias-cc rounds timing facts open-notes pin-cites concurrency poly-slice baseline escape-rows recorded-pins live-pin sprint-tags program-job-slot workarounds when-const closed-notes support-probes adopt-places bench-signatures bench-cc pr-text pr-text-whole notes-clash
# upstream groups: upstream-cache upstream-regression upstream-sga upstream-handed upstream-miscompile upstream-seeds upstream-reachable upstream-pin
# The upstream groups run the reduced probe of an entry of docs/deferred.md (the
# change compile-root-cause, what only Spinel can change) through the toolchain of PATH and
# fail when the entry is missing, or when the ratio they measure is outside the band the
# entry records at the pin (22c7b3d3, in its Probe and Site bullets), which is how a Spinel that fixed the cost, or made it worse, shows
# at a bump; UPSTREAM_DEFERRED names another list, for the tools tests.
# Run from the repository root.
set -u
NEW=26bc71e318914867f966ed1af0d9c94d7526c007
NEW_SHORT=26bc71e3
OLD_SHORT=22c7b3d3
fail=0

# group_pin: make spinel-rev prints the head of Spinel's master branch.
group_pin() {
  got=$(make -s spinel-rev 2>&1)
  if [ "$got" != "$NEW" ]; then
    echo "fail: make spinel-rev prints $got, not $NEW"
    fail=1
  fi
}

# group_header: every array lib/sp_poly_cold.c of the Spinel checkout reads
# (SPINEL_SRC, default tmp/.spinel, at the pin) is one the vendored header holds.
group_header() {
  src=${SPINEL_SRC:-tmp/.spinel}
  header=tools/spinel/spinel_rt_responds_generated.h
  head=$(git -C "$src" rev-parse HEAD 2>&1)
  if [ "$head" != "$NEW" ]; then
    echo "fail: the Spinel checkout $src is at $head, not $NEW"
    fail=1
    return
  fi
  for name in $(grep -o -E 'sp_gen_responds_[a-z_]*[a-z]' "$src/lib/sp_poly_cold.c" | sort -u); do
    if ! grep -q "const char [*]const $name\[\]" "$header"; then
      echo "fail: $header holds no $name, which lib/sp_poly_cold.c reads"
      fail=1
    fi
  done
  # The ported generator says it was checked against Spinel's own at the new
  # pin and found unchanged, so no port was due.
  gen=tools/spinel/gen_respond_to_tables.rb
  if ! grep -q -F -- "the generator of $NEW_SHORT, which is the one of $OLD_SHORT, unchanged" "$gen" 2> /dev/null; then
    echo "fail: $gen does not say: the generator of $NEW_SHORT, which is the one of $OLD_SHORT, unchanged"
    fail=1
  fi
  # The claim is read from the checkout too when it holds the old pin: Spinel's
  # own two generator files are byte for byte the same at both commits.
  old=$(git -C "$src" rev-parse --verify -q "$OLD_SHORT^{commit}" 2> /dev/null)
  if [ -n "$old" ] && ! git -C "$src" diff --quiet "$old" "$NEW" -- tools/gen_respond_to_tables.rb tools/builtin_row_gen.rb; then
    echo "fail: Spinel's tools/gen_respond_to_tables.rb or tools/builtin_row_gen.rb differ between $OLD_SHORT and $NEW_SHORT: port the change to $gen"
    fail=1
  fi
}

# change_design: the design of this change, open or archived.
change_design() {
  ls openspec/changes/spinel-bump-four/design.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-four/design.md 2> /dev/null | head -1
}

# design_section HEADING: the lines of the change's design from the heading
# line that starts with HEADING up to the next heading of any level.
design_section() {
  awk -v h="$1" 'index($0, h) == 1 { on = 1; next } /^#/ { on = 0 } on' "$(change_design)" 2> /dev/null
}

# design_pin: the commit the design's section ## The pin pins, in full, the one
# the figures of the change are measured at (the constant NEW names it once the
# Makefile moves).
design_pin() {
  design_section '## The pin' | sed -n 's/^- Pinned: \([0-9a-f]\{40\}\)[ ,].*/\1/p' | head -1
}

# group_generator: the ported header generator compiles with --strict-rbs and
# the warning guard's flags with the toolchain of PREFIX (default
# tmp/.toolchain), with no warning, and run on the Spinel checkout (SPINEL_SRC,
# default tmp/.spinel) it writes the vendored header, byte for byte: Spinel
# refuses an empty array literal it takes for Array[untyped], where the
# generator's name lists are typed Array[String].
group_generator() {
  gen=tools/spinel/gen_respond_to_tables.rb
  if [ ! -f "$gen" ]; then
    echo "fail: $gen is missing"
    fail=1
    return
  fi
  root=$(pwd)
  src=${SPINEL_SRC:-tmp/.spinel}
  PATH="${PREFIX:-$root/tmp/.toolchain}/bin:$PATH"
  if ! spinel "$gen" --warn-widen --strict-rbs -o "$upwork/gen_respond_to_tables" > "$upwork/gen.log" 2>&1; then
    echo "fail: $gen did not compile with --strict-rbs"
    grep -E '(warning|--strict-rbs)' "$upwork/gen.log" | head -5 | sed 's/^/  | /'
    fail=1
    return
  fi
  if grep -q -E '(warning|--strict-rbs)' "$upwork/gen.log"; then
    echo "fail: $gen compiled with a warning"
    grep -E '(warning|--strict-rbs)' "$upwork/gen.log" | head -5 | sed 's/^/  | /'
    fail=1
    return
  fi
  if ! "$upwork/gen_respond_to_tables" "$src" > "$upwork/header.h" 2> "$upwork/gen.err"; then
    echo "fail: the generator failed on $src"
    head -3 "$upwork/gen.err" | sed 's/^/  | /'
    fail=1
    return
  fi
  if ! cmp -s "$upwork/header.h" tools/spinel/spinel_rt_responds_generated.h; then
    echo "fail: the generator writes a header that differs from tools/spinel/spinel_rt_responds_generated.h"
    fail=1
  fi
}

# group_gate: the design records, under "## The gate", the gate of the
# amendment of 2026-12-13 at the commit measured: make analysis-budget and make
# metrics-compare passed with their bounds as they stand, and every verify step
# took 600 s or less, each line naming that one commit in full, and a verdict;
# SPINEL_REF may leave the old pin only when the verdict says the gate holds,
# and a gate that failed leaves the regression's entry in docs/deferred.md.
group_gate() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The gate')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The gate"
    fail=1
    return
  fi
  old_full=22c7b3d31bb98d5a77fa637f91d336e591135688
  pins=$(printf '%s\n' "$sec" | sed -n 's/^- [A-Za-z-]* [A-Za-z -]*at \([0-9a-f]\{40\}\)[: ].*/\1/p' | sort -u)
  if [ "$(printf '%s\n' "$pins" | grep -c .)" -ne 1 ]; then
    echo "fail: the lines of ## The gate do not all name one commit in full ($(printf '%s' "$pins" | tr '\n' ' '))"
    fail=1
  fi
  line=$(printf '%s\n' "$sec" | grep -E '^- analysis-budget at ' | head -1)
  case $line in
    *passed*"ratio"*) ;;
    *) echo "fail: ## The gate has no line '- analysis-budget at COMMIT: passed ... ratio ...'"; fail=1 ;;
  esac
  line=$(printf '%s\n' "$sec" | grep -E '^- metrics-compare at ' | head -1)
  case $line in
    *passed*) ;;
    *) echo "fail: ## The gate has no line '- metrics-compare at COMMIT: passed ...'"; fail=1 ;;
  esac
  for step in docs-lint build dev-build test-build test-run bench-budget metrics tools-test gates generators-check; do
    line=$(printf '%s\n' "$sec" | grep -E "^- verify $step at " | head -1)
    secs=$(printf '%s\n' "$line" | sed -n 's/.*at [0-9a-f]\{40\}: \([0-9][0-9]*\) s.*/\1/p')
    if [ -z "$secs" ]; then
      echo "fail: ## The gate has no line '- verify $step at COMMIT: N s'"
      fail=1
    elif [ "$secs" -gt 600 ]; then
      echo "fail: verify $step took $secs s, over the 600 s of the gate"
      fail=1
    fi
  done
  verdict=$(printf '%s\n' "$sec" | grep -E '^- Verdict: ' | head -1)
  pinned=$(make -s spinel-rev 2>&1)
  case $verdict in
    '- Verdict: the gate holds at '*) ;;
    '- Verdict: the gate fails at '*)
      if [ "$pinned" != "$old_full" ]; then
        echo "fail: the gate failed, so SPINEL_REF stays at $old_full, not $pinned"
        fail=1
      fi
      if ! grep -q -F 'the gate of spinel-bump-four failed' docs/deferred.md 2> /dev/null; then
        echo "fail: the gate failed and docs/deferred.md holds no entry that says: the gate of spinel-bump-four failed"
        fail=1
      fi ;;
    *) echo "fail: ## The gate has no line '- Verdict: the gate holds at COMMIT' or '- Verdict: the gate fails at COMMIT'"; fail=1 ;;
  esac
  case $verdict in
    '- Verdict: the gate holds at '*) ;;
    *) if [ "$pinned" != "$old_full" ]; then echo "fail: SPINEL_REF moved to $pinned with no verdict that the gate holds"; fail=1; fi ;;
  esac
}

# group_newest: the design records, under "## The pin", the one commit the
# delivery pins as "- Pinned: COMMIT (...), found with git ls-remote ...": the
# newest commit of Spinel's default branch when the delivery measured the gate,
# in full, never the commit of an earlier run (5d4a2888) nor the old pin
# (22c7b3d3, and d6d4a5f0 before it); when a Spinel checkout is there (SPINEL_SRC, default tmp/.spinel)
# it holds that commit.
group_newest() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The pin"
    fail=1
    return
  fi
  line=$(printf '%s\n' "$sec" | grep -E '^- Pinned: ' | head -1)
  commit=$(printf '%s\n' "$line" | sed -n 's/^- Pinned: \([0-9a-f]\{40\}\)[ ,].*/\1/p')
  if [ -z "$commit" ]; then
    echo "fail: ## The pin has no line '- Pinned: COMMIT' with the commit in full"
    fail=1
    return
  fi
  case $line in
    *"git ls-remote"*) ;;
    *) echo "fail: the pinned line does not say it was found with git ls-remote"; fail=1 ;;
  esac
  for banned in 5d4a28885c4a22bf633db91e758fa282afafa9c6 d6d4a5f06dde0e9d452227096c5278f04d82596a 22c7b3d31bb98d5a77fa637f91d336e591135688; do
    if [ "$commit" = "$banned" ]; then
      echo "fail: the design pins $commit, the commit of an earlier run or the old pin, not the newest"
      fail=1
    fi
  done
  src=${SPINEL_SRC:-tmp/.spinel}
  if [ -d "$src/.git" ] && ! git -C "$src" cat-file -e "$commit^{commit}" 2> /dev/null; then
    echo "fail: the Spinel checkout $src holds no commit $commit"
    fail=1
  fi
}

# group_alias_cc: the design records, under "## The cc failures at the pin", the
# failures of the C compiler at the pin that this change fixes in carat's code:
# a line "- Walker: ..." naming sp_Walker_initialize_entry, the sp_oint it
# assigns to an sp_int member, and walker.rb:24; a line "- MessageHistory: ..."
# naming sp_MessageHistory_initialize_entry1, the sp_int it assigns to an
# sp_StrArray, -Werror=int-conversion, and message_history.rb:19; and the pin in
# full, which is the commit the failures were seen at.
group_alias_cc() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The cc failures at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The cc failures at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## The cc failures at the pin does not name the pin $NEW in full"
    fail=1
  fi
  line=$(printf '%s\n' "$sec" | grep -E '^- Walker: ' | head -1)
  for word in sp_Walker_initialize_entry sp_oint sp_int walker.rb:24; do
    case $line in
      *"$word"*) ;;
      *) echo "fail: ## The cc failures at the pin has no line '- Walker: ...' naming $word"; fail=1 ;;
    esac
  done
  line=$(printf '%s\n' "$sec" | grep -E '^- MessageHistory: ' | head -1)
  for word in sp_MessageHistory_initialize_entry1 sp_StrArray sp_int -Werror=int-conversion message_history.rb:19; do
    case $line in
      *"$word"*) ;;
      *) echo "fail: ## The cc failures at the pin has no line '- MessageHistory: ...' naming $word"; fail=1 ;;
    esac
  done
}

# group_rounds: Spinel's analysis of the test runner needs no more than the
# one re-narrowing round of the budget (make analysis-budget on the runner
# alone, which compiles it to C and reads the rounds of its report).
group_rounds() {
  out=$(make -s analysis-budget ANALYSIS_ROOTS=test/runner/run_all.rb 2>&1)
  if [ $? -ne 0 ]; then
    echo "$out" | grep -E 're-narrowing|did not compile' | head -3
    echo "fail: the test runner's analysis is over the budget of re-narrowing rounds"
    fail=1
  fi
}

# group_timing: the compile-time note of docs/spinel-notes.md (the one that
# names 2440954d1) records make test-build and make diagnose at the new pin
# beside the old pin's.
group_timing() {
  line=$(grep -F '2440954d1' docs/spinel-notes.md | head -1)
  for need in "$NEW_SHORT" "$OLD_SHORT" 'make test-build' 'make diagnose'; do
    case $line in
      *"$need"*) ;;
      *) echo "fail: the compile-time note of docs/spinel-notes.md does not say: $need"; fail=1 ;;
    esac
  done
  # The new pin's own sentence comes after the old pin's, and gives both checks in seconds.
  case $line in
    *"$OLD_SHORT"*"At $NEW_SHORT"*"make test-build took "*" s"*"make diagnose took "*" s"*) ;;
    *) echo "fail: the compile-time note does not close with: At $NEW_SHORT, make test-build took N s ... make diagnose took N s"; fail=1 ;;
  esac
  # Each figure of the new pin stands beside the old pin's, both measured in
  # the same tree (the runner is built in shards now, so the seconds of the
  # old sentences are not comparable with them).
  case $line in
    *"At $NEW_SHORT"*"make test-build took "*" s against "*" s at $OLD_SHORT"*"make diagnose took "*" s against "*" s at $OLD_SHORT"*) ;;
    *) echo "fail: the compile-time note gives no figure against the old pin's: make test-build took N s against N s at $OLD_SHORT ... make diagnose took N s against N s at $OLD_SHORT"; fail=1 ;;
  esac
}

# note_line KEY: the line of docs/spinel-notes.md holding the fixed string KEY.
note_line() {
  grep -F -- "$1" docs/spinel-notes.md 2> /dev/null | head -1
}

# group_facts: each dated fact of docs/spinel-notes.md says it was rechecked at
# the new pin.
group_facts() {
  for key in 'Symbol#to_s` allocates' '`String#inspect` and `#dump`' \
             '`Process.wait` of a child inside a `Fiber`' '`private_constant` compiled' \
             '`File.file?` answers true for a FIFO' 'Only UTF-8 and binary encodings exist' \
             'its bundled `tmpdir` package' 'Sockets compile and run nonblocking' \
             'Threads run in parallel with no global lock' 'Spinel drops a method whose name nothing in the program holds'; do
    line=$(note_line "$key")
    case $line in
      "") echo "fail: docs/spinel-notes.md holds no note with: $key"; fail=1 ;;
      *"echecked at $NEW_SHORT"*)
        # The recheck names the probe it ran, not only the commit.
        case $line in
          *probe*) ;;
          *) echo "fail: the note with '$key' says it was rechecked but names no probe"; fail=1 ;;
        esac ;;
      *) echo "fail: the note with '$key' does not say: Rechecked at $NEW_SHORT"; fail=1 ;;
    esac
  done
  # The encodings note holds the fact that changed: at the new pin the case
  # methods raise on text with an illegal byte, as the index methods do.
  line=$(note_line 'Only UTF-8 and binary encodings exist')
  case $line in
    *'read the bytes as other characters'*) echo "fail: the encodings note still says upcase and downcase read the bytes as other characters"; fail=1 ;;
  esac
  case $line in
    *capitalize*) ;;
    "") ;;
    *) echo "fail: the encodings note does not say that capitalize raises on an illegal byte too"; fail=1 ;;
  esac
  # The FIFO note holds the two facts that changed: a File.open that asks for
  # O_NONBLOCK answers at once as open(2) does, and an open File's stat is the
  # descriptor's (fstat), not the path's.
  line=$(note_line '`File.file?` answers true for a FIFO')
  case $line in
    *'whatever `O_NONBLOCK` asked'*) echo "fail: the FIFO note still says File.open of a FIFO waits whatever O_NONBLOCK asked"; fail=1 ;;
  esac
  case $line in
    *'A `File::Stat` holds its path, not the answer'*) echo "fail: the FIFO note still says a File::Stat holds its path, not the answer"; fail=1 ;;
  esac
  case $line in
    "") ;;
    *'answers at once'*'fstat'*) ;;
    *) echo "fail: the FIFO note does not say that File.open with O_NONBLOCK answers at once and that File#stat is the descriptor's fstat"; fail=1 ;;
  esac
  # The design records the probe of each fact and what it printed at the pin.
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The dated facts at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The dated facts at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## The dated facts at the pin does not name the pin $NEW in full"
    fail=1
  fi
  for label in open3 Symbol#to_s String#inspect Process.wait private_constant File.file? encodings sockets threads dropped-methods; do
    row=$(printf '%s\n' "$sec" | grep -F -- "- $label: " | head -1)
    case $row in
      "") echo "fail: ## The dated facts at the pin has no line '- $label: ...'"; fail=1 ;;
      *printed*) ;;
      *) echo "fail: the line '- $label: ...' does not say what the probe printed"; fail=1 ;;
    esac
  done
}

# group_open_notes: each open note of docs/spinel-notes.md says it was
# rechecked at the new pin, or says its pitfall is gone at the new pin and
# names spinel-workarounds, the theme that removes the workaround. The note on
# make types is no longer open (its backlog entry was fixed by the backlog
# sweep), so it is not one of the keys.
group_open_notes() {
  for key in 'Open: `line[i, 1]`' 'Open: values destructured' 'Open: some string returns' \
             'Open: an empty array literal' 'Open: the runtime releases free slab' \
             'a method a later file may still redefine' 'a `when CONST` whose bare name' \
             'A nullable local keeps its nullable type' 'what makes PluginLink unreferenced' \
             'the refusal at comparable.rb:134' "desugar takes 3.7 s" 'whether the runner links and passes'; do
    line=$(note_line "$key")
    case $line in
      "") echo "fail: docs/spinel-notes.md holds no note with: $key"; fail=1 ;;
      *"echecked at $NEW_SHORT"*)
        # The recheck names the probe it ran, or the source it read (the slab note).
        case $line in
          *probe*|*sp_slab.c*) ;;
          *) echo "fail: the open note with '$key' says it was rechecked but names no probe"; fail=1 ;;
        esac ;;
      *"one at $NEW_SHORT"*)
        case $line in
          *spinel-workarounds*) ;;
          *) echo "fail: the gone note with '$key' does not name spinel-workarounds"; fail=1 ;;
        esac ;;
      *"losed at $NEW_SHORT"*)
        # An investigation the new pin ended says what it measured.
        case $line in
          *measured*|*probe*|*compiled*) ;;
          *) echo "fail: the closed note with '$key' does not say what was measured"; fail=1 ;;
        esac ;;
      *) echo "fail: the open note with '$key' does not say: Rechecked at $NEW_SHORT"; fail=1 ;;
    esac
  done
  # The design records the verdict of each note and the probe behind it.
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The open notes at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The open notes at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## The open notes at the pin does not name the pin $NEW in full"
    fail=1
  fi
  for label in nullable-local line-slice destructured string-returns empty-array slab versioned-entries when-const plugin-link comparable desugar runner-links; do
    row=$(printf '%s\n' "$sec" | grep -F -- "- $label: " | head -1)
    case $row in
      "") echo "fail: ## The open notes at the pin has no line '- $label: ...'"; fail=1 ;;
      "- $label: still open"*|"- $label: gone"*|"- $label: closed"*) ;;
      *) echo "fail: the line '- $label: ...' does not start with still open, gone, or closed"; fail=1 ;;
    esac
  done
}

# group_pin_cites: no note cites the old pin alone, as the pin: a line of
# docs/spinel-notes.md, of its backlog entries, or of docs/architecture.md,
# that names it names the new pin too, as a note does that compares the two.
# A row of a table of figures whose first cell is the old pin is the figure
# measured at that pin (the rows of the typing baseline, which the figures
# tests of the typing changes compare with their designs, row for row), not a
# claim that it is the pin, so it stands as it is.
group_pin_cites() {
  for file in docs/spinel-notes.md docs/backlog/docs/spinel-notes.md.md docs/architecture.md; do
    grep -n -F "$OLD_SHORT" "$file" 2> /dev/null | while IFS= read -r hit; do
      case $hit in
        *"$NEW_SHORT"*) ;;
        *:"| $OLD_SHORT | "*) ;;
        *) echo "fail: $file:${hit%%:*} cites $OLD_SHORT with no $NEW_SHORT"; echo x >> "$cites_marker" ;;
      esac
    done
  done
  if [ -s "$cites_marker" ]; then fail=1; fi
}

# section_text HEADING: the lines of docs/architecture.md from the heading
# line that starts with HEADING up to the next heading of any level.
section_text() {
  awk -v h="$1" 'index($0, h) == 1 { on = 1; next } /^#/ { on = 0 } on' docs/architecture.md 2> /dev/null
}

# need_in HEADING KEY...: the section names the commit and each fixed string.
need_in() {
  heading=$1
  shift
  text=$(section_text "$heading")
  if [ -z "$text" ]; then
    echo "fail: docs/architecture.md holds no section $heading"
    fail=1
    return
  fi
  for key in "$NEW_SHORT" "$@"; do
    case $text in
      *"$key"*) ;;
      *) echo "fail: docs/architecture.md, $heading, does not say: $key"; fail=1 ;;
    esac
  done
}

# group_concurrency: the Principles, Spinel rules, Concurrency, and Decisions
# sections of docs/architecture.md name the commit the concurrency facts were
# checked at and record them: threads
# run in parallel on an M:N scheduler with no global lock, work stealing, and
# preemption, and Ractor has no runtime; every rule of the section starts with
# its tag, lint-checked or review; the text no longer says Spinel never
# mentions Ractor.
group_concurrency() {
  need_in '## Principles' 'Ractor' 'no runtime' 'threads and queues'
  need_in '## Spinel rules' 'Ractor' 'no global lock' 'M:N' 'work stealing' 'preemption'
  need_in '## Concurrency' 'M:N' 'true parallelism' 'sleep and blocking IO' 'Fiber.scheduler' 'Ractor' 'no runtime'
  need_in '## Decisions' 'Ractor' 'no runtime' 'Fiber.scheduler' 'always nil' 'M:N'
  untagged=$(section_text '## Spinel rules' | grep -E '^- ' | grep -v -E '^- (lint-checked|review): ' | head -1)
  if [ -n "$untagged" ]; then
    echo "fail: docs/architecture.md, Spinel rules, has a bullet with no lint-checked or review tag"
    fail=1
  fi
  if grep -q 'never mentions' docs/architecture.md 2> /dev/null; then
    echo "fail: docs/architecture.md still says Spinel never mentions Ractor"
    fail=1
  fi
  # The design records the source each fact was confirmed against at the pin.
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The concurrency facts at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The concurrency facts at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## The concurrency facts at the pin does not name the pin $NEW in full"
    fail=1
  fi
  for label in ractor fiber-scheduler threads scheduler-aware-io; do
    row=$(printf '%s\n' "$sec" | grep -F -- "- $label: " | head -1)
    case $row in
      "") echo "fail: ## The concurrency facts at the pin has no line '- $label: ...'"; fail=1 ;;
      *docs/limitations.md*|*docs/thread.md*|*src/builtin_names.c*) ;;
      *) echo "fail: the line '- $label: ...' names no source of Spinel it was confirmed against"; fail=1 ;;
    esac
  done
}

# group_poly_slice: the design records, under "## The two-argument slices at the
# pin", what the compile of the runner at the pin (the full commit, named in the
# section) still fails on in the slices of an untyped receiver: a line
# "- Verdict: none is left" when the shard compiles hold none once the alias of
# the message history is gone, or a line "- Typed: FILE:LINE ..." for each
# receiver this change typed.
group_poly_slice() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The two-argument slices at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The two-argument slices at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## The two-argument slices at the pin does not name the pin $NEW in full"
    fail=1
  fi
  if ! printf '%s\n' "$sec" | grep -q -E '^- (Verdict: none is left|Typed: [a-z_/]+[.]rb:[0-9]+)'; then
    echo "fail: ## The two-argument slices at the pin has no line '- Verdict: none is left' or '- Typed: FILE:LINE ...'"
    fail=1
  fi
}

# group_baseline: the design records, under "## The build-time baseline", the
# table of tools/build_baseline.sh at the old pin and at the new pin (the pin
# short in the first column): for each pin one row for the editor test and one
# for the runner, each cold and with a warm cache, whose wall seconds, phase
# figures, bytes of C, and widened count are numbers.
group_baseline() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The build-time baseline')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The build-time baseline"
    fail=1
    return
  fi
  for pin in "$OLD_SHORT" "$NEW_SHORT"; do
    for compile in test runner; do
      for cache in cold warm; do
        row=$(printf '%s\n' "$sec" | grep -E "^[|] $pin [|] $compile [|] $cache [|]" | head -1)
        if [ -z "$row" ]; then
          echo "fail: ## The build-time baseline has no row of $pin, $compile, $cache"
          fail=1
        elif printf '%s\n' "$row" | awk -F'|' '{ for (i = 5; i <= 14; i++) { v = $i; gsub(/ /, "", v); if (v !~ /^[0-9][0-9.]*$/) exit 1 } }'; then
          :
        else
          echo "fail: the row of $pin, $compile, $cache holds a figure that is no number"
          fail=1
        fi
      done
    done
  done
}

# group_escape_rows: the design records, under "## The escape rows at the pin",
# the count of each class the ratchet counts per root at the pin (the full
# commit, named in the section), as lines "- ROOT CLASS COUNT", and the rows of
# tools/escape_budget.txt equal them: the ratchet holds what the pin measures,
# only lowered from the rows of the old pin.
group_escape_rows() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The escape rows at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The escape rows at the pin"
    fail=1
    return
  fi
  pin=$(design_pin)
  if [ -z "$pin" ]; then
    echo "fail: $design holds no '- Pinned: COMMIT' line under ## The pin, the commit the rows are measured at"
    fail=1
  elif ! printf '%s\n' "$sec" | grep -q -F -- "$pin"; then
    echo "fail: ## The escape rows at the pin does not name the pin $pin in full"
    fail=1
  fi
  budget=tools/escape_budget.txt
  missing=$(grep -v '^#' "$budget" 2> /dev/null | while read -r root class count; do
    [ -n "$root" ] || continue
    if ! printf '%s\n' "$sec" | grep -q -x -- "- $root $class $count"; then
      echo "fail: $budget holds '$root $class $count', which ## The escape rows at the pin does not record"
    fi
  done)
  if [ -n "$missing" ]; then
    printf '%s\n' "$missing"
    fail=1
  fi
}

# group_recorded_pins: the figures tests of the typing changes (tools/rbs_*_test.sh)
# check the figures their designs recorded at the pin those figures were
# measured at, d6d4a5f0, and do not read the pin of the Makefile, which a bump
# moves: the figures of an archived change stay at the pin they were measured.
group_recorded_pins() {
  recorded=d6d4a5f0
  reads="pin=\$(sed -n 's/^SPINEL_REF"
  for name in adapters domain helpers plugins strict tests use_cases; do
    f=tools/rbs_${name}_test.sh
    if [ ! -f "$f" ]; then
      echo "fail: $f does not exist"
      fail=1
      continue
    fi
    if grep -q -F -- "$reads" "$f"; then
      echo "fail: $f reads the pin of the figures it checks from the Makefile: a bump moves it, and the figures the design records stay at $recorded"
      fail=1
    fi
    if ! grep -q -F -- "pin=$recorded" "$f"; then
      echo "fail: $f does not name the pin $recorded of the figures it checks"
      fail=1
    fi
  done
}

# group_live_pin: the row "the Makefile names a pin" of the figures tests of the
# typing changes (tools/rbs_*_test.sh) measures the pin the Makefile holds, not the
# constant of the pin their figures were taken at: in a tree whose Makefile names
# no pin, each of those groups fails the row, as rbs_helpers_test.sh's does.
group_live_pin() {
  sb=$upwork/live_pin
  rm -rf "$sb"
  mkdir -p "$sb"
  for e in *; do
    if [ "$e" != Makefile ]; then ln -s "$PWD/$e" "$sb/$e"; fi
  done
  printf 'all:\n' > "$sb/Makefile"
  for pair in adapters:figures domain:after helpers:figures plugins:figures strict:deferred strict:figures tests:deferred tests:figures use_cases:figures; do
    name=${pair%%:*}
    group=${pair#*:}
    f=tools/rbs_${name}_test.sh
    if [ ! -f "$f" ]; then
      echo "fail: $f does not exist"
      fail=1
      continue
    fi
    out=$(cd "$sb" && sh "$f" "$group" 2>&1)
    if ! printf '%s\n' "$out" | grep -q -x -F 'fail: the Makefile names a pin'; then
      echo "fail: the row 'the Makefile names a pin' of group $group of $f does not read the Makefile: with no pin in it the row still passes"
      fail=1
    fi
  done
}

# group_sprint_tags: the change's tasks.md tags each task of section N with
# "[sprint N]", the number of the sprint task it serves, so the outcome step
# reports every sprint task done.
group_sprint_tags() {
  tasks=$(ls openspec/changes/archive/*-bump-spinel/tasks.md openspec/changes/bump-spinel/tasks.md 2> /dev/null | head -1)
  if [ -z "$tasks" ]; then
    echo "fail: no tasks.md for the change bump-spinel"
    fail=1
    return
  fi
  bad=$(awk '
    /^- \[[ x]\] [0-9]+[.][0-9]+ / && /\[sprint [0-9]+\]/ {
      id = $3; sub(/[.].*/, "", id)
      tag = $0; sub(/.*\[sprint /, "", tag); sub(/\].*/, "", tag)
      if (id != tag && id <= 4) print $3 " is tagged [sprint " tag "]"
    }' "$tasks")
  if [ -n "$bad" ]; then
    echo "$bad" | while IFS= read -r line; do echo "fail: $tasks: task $line, not its own sprint task"; done
    fail=1
  fi
}

# group_workarounds: the design of the change (spinel-bump-four) lists, under
# "## Workaround judgments", one line for each workaround the notes name, which
# says it was removed or kept at the new pin and names the probe that judged
# it, and the placeholder the proposal left there is gone.
group_workarounds() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  judged=$(design_section "## Workaround judgments")
  case $judged in
    "") echo "fail: $design holds no section: Workaround judgments"; fail=1; return ;;
  esac
  case $judged in
    *"Filled in by task"*) echo "fail: $design still holds the placeholder of the workaround judgments"; fail=1 ;;
  esac
  if ! printf '%s\n' "$judged" | grep -q -F -- "$NEW"; then
    echo "fail: ## Workaround judgments does not name the pin $NEW in full"
    fail=1
  fi
  # Each workaround the notes name is a line of its own led by its name in
  # backquotes, and the line says the pin it was judged at.
  for key in 'Mode.visual_kind' 'KeyNotation' 'Config#merge_runs' 'HandleKey' 'Utf8.boundary' \
             'public_class_method' 'Position.sure' 'super()' 'SPINEL_SLAB_HUGE' \
             'Utf8.lower' 'CompletionPort' 'AsyncPort#submit' 'ListTree#listing' \
             'ListTree#walk' 'SmokeEditorTest.plain_run' 'LineSplice' 'FakeContainers#keep' \
             'DiskFiles#read_open' 'PluginTasks#hold_job' 'PluginEntry#attach' 'Host#stat' \
             'CommandContainers#submit' 'InputController#submit' 'ReadingRebuild#submit' \
             'FakeContainers#submit' 'Explorer::Tree#lower' 'line slices' 'destructured' \
             'string returns' 'lint rules'; do
    line=$(printf '%s\n' "$judged" | grep -F -- "- \`$key" | head -1)
    case $line in
      "") echo "fail: $design judges no workaround named: $key"; fail=1; continue ;;
    esac
    case $line in
      *"$NEW_SHORT"*) ;;
      *) echo "fail: the judgment of $key does not name the pin $NEW_SHORT"; fail=1 ;;
    esac
    case $line in
      *removed*|*kept*) ;;
      *) echo "fail: the judgment of $key says neither removed nor kept"; fail=1 ;;
    esac
    case $line in
      *probe*) ;;
      *) echo "fail: the judgment of $key names no probe"; fail=1 ;;
    esac
  done
}

# group_closed_notes: a question the recheck of a pin closed keeps the bullet
# form of the root-cause note, "- Closed at SHA: the question: what was
# measured" (tools/compile_root_cause_test.sh, group note), the SHA the 8
# characters of the pin that closed it, and says it still holds at the new pin.
group_closed_notes() {
  for key in 'what makes PluginLink unreferenced' "desugar takes 3.7 s" 'whether the runner links and passes'; do
    line=$(note_line "$key")
    case $line in
      "") echo "fail: docs/spinel-notes.md holds no note with: $key"; fail=1; continue ;;
    esac
    if ! printf '%s\n' "$line" | grep -q -E '^- Closed at [0-9a-f]{8}: [^:]*'; then
      echo "fail: the closed note with '$key' does not read: - Closed at SHA: the question: what was measured"
      fail=1
    fi
    case $line in
      *"losed at $NEW_SHORT"*) ;;
      *) echo "fail: the closed note with '$key' does not say it is still closed at $NEW_SHORT"; fail=1 ;;
    esac
  done
}

# group_when_const: the `when CONST` pitfall is gone at the new pin, so
# Mode.visual_kind is a case on the constants again, with no comment that
# calls the case a miscompilation; the note of docs/spinel-notes.md says it is
# a fact now, and the backlog entry of the versioned entries no longer names
# the case constants or Mode.visual_kind.
group_when_const() {
  mode=carat/domain/mode.rb
  body=$(awk '/def self[.]visual_kind/ { p = 1 } p { print } p && /^      end$/ { exit }' "$mode" 2> /dev/null)
  if [ -z "$body" ]; then
    echo "fail: $mode holds no Mode.visual_kind"
    fail=1
  else
    for want in 'case mode' 'when VISUAL then' 'when VISUAL_LINE then' 'when VISUAL_BLOCK then'; do
      case $body in
        *"$want"*) ;;
        *) echo "fail: Mode.visual_kind of $mode has no: $want"; fail=1 ;;
      esac
    done
    case $body in
      *"mode == VISUAL"*) echo "fail: Mode.visual_kind of $mode still compares with ==, the workaround of the pitfall gone at $NEW_SHORT"; fail=1 ;;
    esac
  fi
  if grep -q -F -- 'folds `when VISUAL` to false' "$mode" 2> /dev/null; then
    echo "fail: $mode still says Spinel folds when VISUAL to false"
    fail=1
  fi
  line=$(note_line 'a `when CONST` whose bare name')
  case $line in
    "") echo "fail: docs/spinel-notes.md holds no note with: a \`when CONST\` whose bare name"; fail=1 ;;
    *"which rewrites this note"*) echo "fail: the note of the when CONST pitfall still says the removal will rewrite it"; fail=1 ;;
    *'`Mode.visual_kind` is a `case`'*) ;;
    *) echo "fail: the note of the when CONST pitfall does not say: \`Mode.visual_kind\` is a \`case\`"; fail=1 ;;
  esac
  entries=docs/backlog/docs/spinel-notes.md.md
  if ! grep -q -x -F -- '## Spinel f34005bf miscompiles versioned entries' "$entries" 2> /dev/null; then
    echo "fail: $entries has no entry titled: Spinel f34005bf miscompiles versioned entries"
    fail=1
  fi
  if grep -q -E 'case constants|visual_kind' "$entries" 2> /dev/null; then
    echo "fail: $entries still names the case constants or visual_kind of the half that is gone"
    fail=1
  fi
}

# group_program_job_slot: the design of the change (spinel-bump-four) holds,
# under "## The slot of a ProgramJob and an AsyncTask", the pin in full and
# the finding of make widen-origins and make build at the pin: a line
# "- Slot:" naming the slot where a ProgramJob and an AsyncTask meet, its
# file and line, and "two kinds meet", or a line "- Not widened:" saying that
# the pin no longer widens it, naming the pin, both commands, and "two kinds
# meet"; and one or more lines "- Printed:" with the lines the guard printed
# there, each file and line of them one the tree holds.
group_program_job_slot() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## The slot of a ProgramJob and an AsyncTask')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## The slot of a ProgramJob and an AsyncTask"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "- Pin: $NEW"; then
    echo "fail: ## The slot of a ProgramJob and an AsyncTask has no line '- Pin: $NEW'"
    fail=1
  fi
  slot=$(printf '%s\n' "$sec" | grep -F -- '- Slot: ' | head -1)
  gone=$(printf '%s\n' "$sec" | grep -F -- '- Not widened: ' | head -1)
  if [ -z "$slot" ] && [ -z "$gone" ]; then
    echo "fail: ## The slot of a ProgramJob and an AsyncTask has neither a line '- Slot:' nor a line '- Not widened:'"
    fail=1
  fi
  if [ -n "$slot" ]; then
    for key in ProgramJob AsyncTask 'two kinds meet'; do
      case $slot in
        *"$key"*) ;;
        *) echo "fail: the Slot line does not name: $key"; fail=1 ;;
      esac
    done
    case $slot in
      *carat/*.rb:[0-9]*) ;;
      *) echo "fail: the Slot line gives no file and line of the slot (carat/FILE.rb:LINE)"; fail=1 ;;
    esac
  fi
  if [ -n "$gone" ]; then
    for key in ProgramJob AsyncTask 'two kinds meet' 'make widen-origins' 'make build' "$NEW_SHORT"; do
      case $gone in
        *"$key"*) ;;
        *) echo "fail: the Not widened line does not name: $key"; fail=1 ;;
      esac
    done
  fi
  printed=$(printf '%s\n' "$sec" | grep -F -- '- Printed: ')
  if [ -z "$printed" ]; then
    echo "fail: ## The slot of a ProgramJob and an AsyncTask has no line '- Printed:' with the lines the guard printed"
    fail=1
  fi
  printf '%s\n' "$printed" | grep -o 'carat/[A-Za-z0-9_/]*[.]rb:[0-9]*' | while IFS=: read -r file line; do
    if [ ! -f "$file" ] || [ "$line" -gt "$(wc -l < "$file")" ]; then
      echo "fail: the Printed line names $file:$line, which the tree does not hold"
      echo bad > "$upwork/pjs_bad"
    fi
  done
  if [ -f "$upwork/pjs_bad" ]; then
    rm -f "$upwork/pjs_bad"
    fail=1
  fi
}

# group_support_probes: the design of the change (spinel-bump-four) holds,
# under "## Support probes at the pin", the pin in full and one line for each
# support the request names, which says it is confirmed, missing, or wrong at
# the pin and names the probe and what it printed.
group_support_probes() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## Support probes at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## Support probes at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## Support probes at the pin does not name the pin $NEW in full"
    fail=1
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$OLD_SHORT"; then
    echo "fail: ## Support probes at the pin does not compare the pin with $OLD_SHORT"
    fail=1
  fi
  # The supports that landed after the old pin each name the Spinel commit
  # that brought them, as a hexadecimal run of eight or more characters.
  landed='Array#chunk|Array#slice_before|Array#slice_after|Process.waitall|Module#const_get with a path|Struct with Comparable|--embed-file'
  for key in 'Array#|' 'Array#&' 'Array#-' 'Array#join' 'Array#flatten!' 'Array#compact' \
             'Array#transpose' 'String#gsub with a hash' 'Kernel#sprintf' 'Integer.sqrt' 'const_defined?' \
             'Array#chunk' 'Array#slice_before' 'Array#slice_after' 'Process.waitall' \
             'Module#const_get with a path' 'Struct with Comparable' '--embed-file'; do
    line=$(printf '%s\n' "$sec" | grep -F -- "- \`$key\`" | head -1)
    case $line in
      "") echo "fail: ## Support probes at the pin has no line for the support: $key"; fail=1; continue ;;
    esac
    case $line in
      *confirmed*|*missing*|*wrong*) ;;
      *) echo "fail: the line of $key says neither confirmed, missing, nor wrong"; fail=1 ;;
    esac
    case $line in
      *"The probe"*|*"The probe:"*) ;;
      *) echo "fail: the line of $key names no probe"; fail=1 ;;
    esac
    case $line in
      *printed*) ;;
      *) echo "fail: the line of $key says nothing of what the probe printed"; fail=1 ;;
    esac
    case "|$landed|" in
      *"|$key|"*)
        if ! printf '%s\n' "$line" | grep -q -E '[0-9a-f]{8,}'; then
          echo "fail: the line of $key names no Spinel commit that brought it"
          fail=1
        fi ;;
    esac
  done
}

# group_adopt_places: the design of the change (spinel-bump-four) holds,
# under "## Adoption judgments at the pin", the pin in full and one line for
# each place the support could replace and each support with no place, which
# says it is adopted, left, or none found, with its reason; the place the
# design says is adopted no longer holds its hand-written form and holds the
# supported one (Keymap#group_key joins its codes), so the group fails while
# the loop stands.
group_adopt_places() {
  design=$(change_design)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-four"
    fail=1
    return
  fi
  sec=$(design_section '## Adoption judgments at the pin')
  if [ -z "$sec" ]; then
    echo "fail: $design holds no section ## Adoption judgments at the pin"
    fail=1
    return
  fi
  if ! printf '%s\n' "$sec" | grep -q -F -- "$NEW"; then
    echo "fail: ## Adoption judgments at the pin does not name the pin $NEW in full"
    fail=1
  fi
  for key in 'BufferList#restore_recent' 'BufferWords' 'JsonRpcLanguageGateway' 'ListTree' \
             'Explorer::Tree#visible' 'VimPattern.escape' 'Json#write_escape' 'FileUri.uri_of' \
             'LinePainter#hex_digit' 'Keymap#group_key' 'GlobalCommand#listed' 'PrintCommandHandler' \
             'flatten!' 'Integer.sqrt' 'const_defined?' \
             'Array#chunk' 'Array#slice_before' 'Process.waitall' 'Module#const_get with a path' \
             'Struct with Comparable' '--embed-file'; do
    line=$(printf '%s\n' "$sec" | grep -F -- "- \`$key" | head -1)
    case $line in
      "") echo "fail: ## Adoption judgments at the pin has no line for: $key"; fail=1; continue ;;
    esac
    case $line in
      *": adopted"*|*": left"*|*": none found"*) ;;
      *) echo "fail: the line of $key says neither adopted, left, nor none found"; fail=1 ;;
    esac
    case $line in
      *because*) ;;
      *) echo "fail: the line of $key gives no reason (because ...)"; fail=1 ;;
    esac
  done
  adopted=$(printf '%s\n' "$sec" | grep -F -- '- `Keymap#group_key`: adopted' | head -1)
  if [ -z "$adopted" ]; then
    echo "fail: ## Adoption judgments at the pin adopts no place: Keymap#group_key is the one the supports make plainly simpler"
    fail=1
  fi
  # The place adopted at the old pin stays adopted, and its line says since
  # which pin: a place adopted again would be a second line.
  case $adopted in
    "") ;;
    *"$OLD_SHORT"*) ;;
    *) echo "fail: the line of Keymap#group_key does not say it was adopted at $OLD_SHORT"; fail=1 ;;
  esac
  # A note or a lint message a supported method contradicts is rewritten:
  # const_get with a name known only at run time compiles (a static dispatch
  # over the program's constants), so neither may call it not compiled.
  if grep -q -F -- 'or `const_get` with a runtime name.' docs/spinel-notes.md 2> /dev/null; then
    echo "fail: docs/spinel-notes.md still lists const_get with a runtime name as unsupported, which compiles at the pin"
    fail=1
  fi
  if grep -q -F -- 'runtime constant lookup is not compiled by Spinel' test/lint.rb 2> /dev/null; then
    echo "fail: test/lint.rb still says a runtime constant lookup is not compiled by Spinel"
    fail=1
  fi
  keymap=carat/domain/keymap.rb
  if grep -q -F -- 'text << " " if i > 0' "$keymap" 2> /dev/null; then
    echo "fail: $keymap still joins the codes of a group key by hand: use codes.join"
    fail=1
  fi
  if ! grep -q -F -- 'codes.join(" ")' "$keymap" 2> /dev/null; then
    echo "fail: $keymap does not join the codes of a group key with codes.join(\" \")"
    fail=1
  fi
}

# group_bench_signatures: make bench-budget compiles the key benchmark with
# its own terminal double, which overrides the port's methods, and prints
# no Spinel warning: every override declares the one return signature the
# port does, or a build fails on "the return type is not applied".
group_bench_signatures() {
  out=$(make -s bench-budget 2>&1)
  hits=$(printf '%s\n' "$out" | grep -E '^spinel: (.*: )?warning: ' | head -3)
  if [ -n "$hits" ]; then
    printf '%s\n' "$hits"
    echo "fail: make bench-budget printed a Spinel warning"
    fail=1
  fi
}

# group_bench_cc: the C compiler prints no diagnostic for make bench-budget's
# compile of the key benchmark, on a cold cache so that every unit compiles:
# a newer C compiler refuses a pointer type mismatch that an older one only
# warns of, and the benchmark's top-level method named like a buffer method
# made Spinel emit one in the call of the buffer's.
group_bench_cc() {
  cache=$(mktemp -d)
  out=$(SPINEL_CACHE_DIR="$cache" make -s bench-budget 2>&1)
  rm -rf "$cache"
  hits=$(printf '%s\n' "$out" | grep -E '[.]rb:[0-9]+: (warning|error): ' | head -3)
  if [ -n "$hits" ]; then
    printf '%s\n' "$hits"
    echo "fail: the C compiler printed a diagnostic for make bench-budget"
    fail=1
  fi
}

# names_group LINE GROUP: succeeds when LINE names GROUP as a whole item, set
# off by spaces, commas, or the end of the line: grep -w would find pin in
# pin-cites, since it counts the hyphen as a separator.
names_group() {
  printf '%s\n' "$1" | grep -q -E -- "(^|[ ,])$2([ ,.]|$)"
}

# group_pr_text: the change's pr.md says "of the N tasks" with N the number of
# tasks its tasks.md holds, and names every group that script had when the
# change was archived (a fixed list: the header of this script has grown with
# later changes, and an archived pr.md is not edited).
group_pr_text() {
  dir=$(ls -d openspec/changes/spinel-bump-two openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-two 2> /dev/null | head -1)
  if [ -z "$dir" ] || [ ! -f "$dir/pr.md" ] || [ ! -f "$dir/tasks.md" ]; then
    echo "fail: no pr.md and tasks.md for the change spinel-bump-two"
    fail=1
    return
  fi
  count=$(grep -c -E '^- \[[ x]\] [0-9]+[.][0-9]+ ' "$dir/tasks.md")
  if ! grep -q -F -- "every one of the $count tasks" "$dir/pr.md"; then
    echo "fail: $dir/pr.md does not say every one of the $count tasks"
    fail=1
  fi
  listed="pin header rounds timing facts open-notes pin-cites concurrency sprint-tags workarounds bench-signatures bench-cc pr-text pr-text-whole notes-clash"
  for g in $listed; do
    if ! names_group "$(grep -E '^- Run the groups ' "$dir/pr.md")" "$g"; then
      echo "fail: $dir/pr.md names no group $g of this script"
      fail=1
    fi
  done
}

# group_pr_text_whole: a group name is matched as a whole item of the list, so
# the group pin is not found inside pin-cites, and a listed name still is.
group_pr_text_whole() {
  line='- Run the groups header, pin-cites, and notes-clash of the script'
  if names_group "$line" pin; then
    echo "fail: the group pin is found inside pin-cites"
    fail=1
  fi
  if ! names_group "$line" pin-cites || ! names_group "$line" notes-clash; then
    echo "fail: a group the line names is not found"
    fail=1
  fi
}

# group_notes_clash: docs/spinel-notes.md names the pitfall the benchmark met:
# a top-level method named like a class method makes Spinel emit a pointer
# type mismatch in the call of the class method, and the workaround is a
# longer name (bench/keys.rb file_text beside Buffer#text_of).
group_notes_clash() {
  for want in 'top-level method' 'pointer type mismatch' 'text_of' 'file_text'; do
    if ! grep -q -F -- "$want" docs/spinel-notes.md 2> /dev/null; then
      echo "fail: docs/spinel-notes.md names no $want"
      fail=1
    fi
  done
}

UPSTREAM=${UPSTREAM_DEFERRED:-docs/deferred.md}

# up_entry CODE: the lines of the entry of the deferred list whose heading ends in (CODE).
up_entry() {
  awk -v c="($1)" '
    /^## / { on = (substr($0, length($0) - length(c) + 1) == c) }
    on { print }' "$UPSTREAM" 2> /dev/null
}

# up_band CODE: read the ratio and the band of the entry's Probe bullet into
# UP_RATIO, UP_LOW, UP_HIGH; fail when the entry or the numbers are missing.
up_band() {
  text=$(up_entry "$1")
  if [ -z "$text" ]; then
    echo "fail: $UPSTREAM holds no entry whose heading ends in ($1)"
    fail=1
    return 1
  fi
  nums=$(printf '%s\n' "$text" | grep -E '^- Probe: ' | head -n 1 |
    sed -n "s/.*ratio \([0-9][0-9.]*\) at $NEW_SHORT (band \([0-9][0-9.]*\) to \([0-9][0-9.]*\)).*/\1 \2 \3/p")
  if [ -z "$nums" ]; then
    echo "fail: the entry ($1) has no Probe bullet with its ratio at $NEW_SHORT and its band"
    fail=1
    return 1
  fi
  set -- $nums
  UP_RATIO=$1 UP_LOW=$2 UP_HIGH=$3
}

# up_compile NAME FILE [FLAG...]: compile the probe to C with the flags of every
# compile through the guard, Spinel's phase report kept in $upwork/NAME.log.
up_compile() {
  name=$1
  file=$2
  shift 2
  SP_TIMING=1 sh tools/spinel_warnings.sh run "$name" "$upwork/$name.log" "$name did not compile" -- \
    spinel $(spin flags) "$file" -c -O 0 --warn-widen --strict-rbs "$@" -o "$upwork/$name.c" > "$upwork/$name.out" 2>&1
}

# up_compile_plain NAME FILE: the same without the guard and without --warn-widen and
# --strict-rbs, for a probe that Spinel's strict check refuses (the report is kept).
up_compile_plain() {
  SP_TIMING=1 spinel $(spin flags) "$2" -c -O 0 -o "$upwork/$1.c" > "$upwork/$1.out" 2> "$upwork/$1.log"
}

# up_phase LOG PHASE KEY: the value of KEY on the line of a phase or a pass of the report.
up_phase() {
  awk -v phase="$2" -v key="$3" '
    index($0, "phase=" phase " ") || index($0, "pass=" phase " ") {
      for (i = 1; i <= NF; i++) if (index($i, key "=") == 1) { print substr($i, length(key) + 2); exit }
    }' "$1"
}

# up_ratio A B: A over B to two places, 0 when B is empty or zero.
up_ratio() {
  awk -v a="$1" -v b="$2" 'BEGIN { if (b + 0 > 0) printf "%.2f", a / b; else print 0 }'
}

# up_judge CODE GROUP RATIO WHAT: fail unless the ratio is in the entry's band.
up_judge() {
  if ! awk -v r="$3" -v lo="$UP_LOW" -v hi="$UP_HIGH" 'BEGIN { exit !(r != "" && r + 0 >= lo + 0 && r + 0 <= hi + 0) }'; then
    echo "fail: $2 measured $3 ($4), outside the band $UP_LOW to $UP_HIGH the entry ($1) records at $NEW_SHORT (ratio $UP_RATIO): Spinel changed the cost it describes, a fix or a regression; measure the reproducer again and update the entry"
    fail=1
  fi
}

# unreached_probe N: a program of N+1 classes of five methods each, whose
# method names the one class it calls holds: the other N classes are never
# instantiated and no method of theirs is called.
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

# group_upstream_cache: Spinel keeps no analysis between runs (U1): a program
# compiled twice with --incremental and one cache directory analyzes as long
# the second time as the first.
group_upstream_cache() {
  up_band U1 || return
  unreached_probe 450 > "$upwork/cache.rb"
  mkdir -p "$upwork/cachedir"
  if ! (SPINEL_CACHE_DIR="$upwork/cachedir"; export SPINEL_CACHE_DIR; up_compile cache_a "$upwork/cache.rb" --incremental && up_compile cache_b "$upwork/cache.rb" --incremental); then
    cat "$upwork/cache_a.out" "$upwork/cache_b.out" 2> /dev/null
    echo "fail: the probe of the cache did not compile"
    fail=1
    return
  fi
  first=$(up_phase "$upwork/cache_a.log" analysis ms)
  second=$(up_phase "$upwork/cache_b.log" analysis ms)
  up_judge U1 upstream-cache "$(up_ratio "$second" "$first")" "the analysis of the second run, $second ms, over the first's, $first ms"
}

# group_upstream_regression: the passes of the fixpoint cost several times more
# at 5d4a2888 than at the pin (U2): the pass analysis_fixpoint over an_cls_facts,
# which the regression multiplies and nothing else moves, for the program that
# requires the whole library.
group_upstream_regression() {
  up_band U2 || return
  echo 'require "carat"' > "$upwork/regression.rb"
  if ! up_compile regression "$upwork/regression.rb"; then
    cat "$upwork/regression.out"
    echo "fail: the probe of the regression did not compile"
    fail=1
    return
  fi
  fix=$(up_phase "$upwork/regression.log" analysis_fixpoint ms)
  facts=$(up_phase "$upwork/regression.log" an_cls_facts ms)
  up_judge U2 upstream-regression "$(up_ratio "$fix" "$facts")" "the fixpoint, $fix ms, over an_cls_facts, $facts ms"
}

# up_sites CODE: each Site bullet of the entry names a file and a line of Spinel's
# sources at the pin and the text that line holds there, which the checkout at
# the pin (SPINEL_SRC, default tmp/.spinel) must still show, so a request never
# cites a line a bump moved.
up_sites() {
  src=${SPINEL_SRC:-tmp/.spinel}
  sites=$(up_entry "$1" | sed -n "s/^- Site: \(src\/[a-z_]*[.]c\):\([0-9][0-9]*\) at $NEW_SHORT holds \`\([^\`]*\)\`.*/\1 \2 \3/p")
  if [ -z "$sites" ]; then
    echo "fail: the entry ($1) has no Site bullet"
    fail=1
    return
  fi
  : > "$upwork/sites.bad"
  printf '%s\n' "$sites" | while IFS= read -r site; do
    file=${site%% *}
    rest=${site#* }
    line=${rest%% *}
    text=${rest#* }
    if ! sed -n "${line}p" "$src/$file" 2> /dev/null | grep -F -q -- "$text"; then
      echo "fail: line $line of $file at the pin does not hold: $text"
      echo x >> "$upwork/sites.bad"
    fi
  done
  if [ -s "$upwork/sites.bad" ]; then fail=1; fi
}

# class_calls_probe CLASSES CALLS: CLASSES classes of one method each, one of
# which the program calls CALLS times through a typed receiver.
class_calls_probe() {
  awk -v n="$1" -v m="$2" 'BEGIN {
    for (i = 0; i < n; i++) printf "class K%d\n  def initialize\n    @v = %d\n  end\n  def zork\n    @v\n  end\nend\n", i, i
    printf "def run(k)\n  t = 0\n"
    for (j = 0; j < m; j++) printf "  t += k.zork\n"
    printf "  t\nend\nputs run(K0.new)\n"
  }'
}

# up_min NAME FILE: the lowest analysis ms of two compiles of the file.
up_min() {
  best=
  for run in 1 2; do
    if ! up_compile "$1_$run" "$2"; then
      cat "$upwork/$1_$run.out"
      echo "fail: the probe $1 did not compile"
      fail=1
      return 1
    fi
    ms=$(up_phase "$upwork/$1_$run.log" analysis ms)
    best=$(awk -v a="$best" -v b="$ms" 'BEGIN { if (a == "" || b + 0 < a + 0) print b; else print a }')
  done
  echo "$best"
}

# group_upstream_sga: the any-count ask for a `class << self` accessor (S1): every
# call the plan asks about, whatever its receiver's type, first walks the lists of
# every class (sga_index's key loop) before the test that the receiver is boxed. The
# analysis of 3000 typed calls over 3000 classes against that of 300 calls: at the
# pin the code is not there (the ratio is the calls' own), at 3f2edb3f it is.
group_upstream_sga() {
  up_band S1 || return
  up_sites S1
  class_calls_probe 3000 300 > "$upwork/sga_few.rb"
  class_calls_probe 3000 3000 > "$upwork/sga_many.rb"
  few=$(up_min sga_few "$upwork/sga_few.rb") || return
  many=$(up_min sga_many "$upwork/sga_many.rb") || return
  up_judge S1 upstream-sga "$(up_ratio "$many" "$few")" "the analysis of 3000 calls, $many ms, over that of 300, $few ms, with 3000 classes"
}

# group_upstream_handed: the local reads of class_value_escapes (S2): for each
# local that holds a class and each round of the fixpoint, a scan of every read
# of a local in the tree. The analysis of N methods that each hold the class in
# a local and call it, over the same methods calling the constant.
group_upstream_handed() {
  up_band S2 || return
  up_sites S2
  for mode in local direct; do
    awk -v m=12000 -v mode="$mode" 'BEGIN {
      printf "class Kind\n  def self.zork\n    1\n  end\nend\n"
      for (i = 0; i < m; i++) {
        printf "def m%d\n", i
        if (mode == "local") printf "  k = Kind\n  k.zork\n"
        else printf "  Kind.zork\n"
        printf "end\n"
      }
      printf "t = 0\n"
      for (i = 0; i < m; i++) printf "t += m%d\n", i
      printf "puts t\n"
    }' > "$upwork/handed_$mode.rb"
  done
  local_ms=$(up_min handed_local "$upwork/handed_local.rb") || return
  direct_ms=$(up_min handed_direct "$upwork/handed_direct.rb") || return
  up_judge S2 upstream-handed "$(up_ratio "$local_ms" "$direct_ms")" "the analysis with a local holding the class, $local_ms ms, over the constant called directly, $direct_ms ms"
}

# group_upstream_miscompile: a keyword_init Struct subclass with a zero-argument
# initialize, built and run through Spinel and the C compiler beside a boxed
# two-argument [] (S3). The ratio is 1 when the program builds and prints what
# CRuby would, 0 when it does not: the reduced shape builds at the pin and at
# 3f2edb3f, the miscompile is seen only in the runner at 3f2edb3f.
group_upstream_miscompile() {
  up_band S3 || return
  up_sites S3
  cat > "$upwork/miscompile.rb" << 'PROBE'
module Carat
  module Domain
    class History < Struct.new(:texts, keyword_init: true)
      # @rbs @texts: Array[String]

      #: () -> void
      def initialize
        super()
        self.texts = []
      end

      #: (String) -> void
      def add(text)
        texts << text
      end
    end
  end
end

module Check
  D = Carat::Domain
  H = D::History

  #: (untyped) -> Array[String] # a table value is mixed
  def self.show(lines)
    out = []
    lines.each do |line|
      out << line[0, 2].to_s
    end
    out
  end

  #: () -> void
  def self.main
    h = H.new
    h.add("one")
    puts h.texts.length
    puts show(["hello"]).inspect
  end
end
Check.main
PROBE
  got=0
  if spinel "$upwork/miscompile.rb" -o "$upwork/miscompile.bin" > "$upwork/miscompile.out" 2>&1 &&
     [ "$("$upwork/miscompile.bin" 2> /dev/null | tr '\n' ' ')" = '1 ["he"] ' ]; then
    got=1
  else
    cat "$upwork/miscompile.out"
  fi
  up_judge S3 upstream-miscompile "$got" "1 when the reduced shape builds and prints what CRuby does"
}

# group_upstream_seeds: a dropped seed re-runs the whole fixpoint (S4): a method
# nothing calls that writes an untyped value into a member the class pins
# Array[String] makes an_settle_seed_boxes change a slot, and infer_write_types
# runs 7 times against 3 for the same program without that method.
group_upstream_seeds() {
  up_band S4 || return
  up_sites S4
  for variant in unreached control; do
    {
      printf 'class Holder\n  # @rbs @items: Array[String]\n\n  #: () -> void\n  def initialize\n    @items = []\n  end\n\n'
      if [ "$variant" = unreached ]; then
        printf '  # nothing calls it\n  #: (untyped) -> void\n  def never(x)\n    @items = x\n  end\n\n'
      fi
      printf '  #: () -> Array[String]\n  def items\n    @items\n  end\nend\n\n#: (Array[String]) -> Integer\ndef count(a)\n  a.size\nend\n\nh = Holder.new\nputs count(h.items)\n'
    } > "$upwork/seeds_$variant.rb"
    if ! up_compile_plain "seeds_$variant" "$upwork/seeds_$variant.rb"; then
      cat "$upwork/seeds_$variant.log"
      echo "fail: the probe of the seeds did not compile"
      fail=1
      return
    fi
  done
  changed=$(up_phase "$upwork/seeds_unreached.log" an_settle_seed_boxes changed)
  if [ "${changed:-0}" -lt 1 ]; then
    echo "fail: an_settle_seed_boxes changed no slot for the unreached writer (changed=${changed:-none}): Spinel no longer drops the seed of a writer nothing reaches"
    fail=1
  fi
  up_judge S4 upstream-seeds "$(up_ratio "$(up_phase "$upwork/seeds_unreached.log" infer_write_types calls)" "$(up_phase "$upwork/seeds_control.log" infer_write_types calls)")" "the calls of infer_write_types with the unreached writer over those without it"
}

# group_upstream_reachable: the analysis follows what a program requires, not
# what it reaches (S5): tripling the classes nothing instantiates multiplies
# the analysis while the C of both programs holds the same methods.
group_upstream_reachable() {
  up_band S5 || return
  up_sites S5
  unreached_probe 150 > "$upwork/reachable_small.rb"
  unreached_probe 450 > "$upwork/reachable_large.rb"
  small=$(up_min reachable_small "$upwork/reachable_small.rb") || return
  large=$(up_min reachable_large "$upwork/reachable_large.rb") || return
  up_judge S5 upstream-reachable "$(up_ratio "$large" "$small")" "the analysis of 450 unreached classes, $large ms, over that of 150, $small ms"
}

# group_upstream_pin: each entry of the deferred list that the upstream groups
# run (U1, U2, S1 to S5) was measured again at the new pin and says so, with no
# toolchain: its Probe bullet gives a ratio at the pin that lies inside the band
# beside it, it has a "Figures at 22c7b3d3" bullet that gives seconds, and each
# Site bullet gives the line the pin holds, then the lines of d6d4a5f0 and of
# 3f2edb3f it held before (the groups above read the first, from the checkout).
group_upstream_pin() {
  for code in U1 U2 S1 S2 S3 S4 S5; do
    text=$(up_entry "$code")
    up_band "$code" || continue
    if ! awk -v r="$UP_RATIO" -v lo="$UP_LOW" -v hi="$UP_HIGH" 'BEGIN { exit !(lo + 0 <= r + 0 && r + 0 <= hi + 0) }'; then
      echo "fail: the entry ($code) gives the ratio $UP_RATIO outside its band $UP_LOW to $UP_HIGH"
      fail=1
    fi
    fig=$(printf '%s\n' "$text" | sed -n "s/^- Figures at $NEW_SHORT: //p" | head -n 1)
    case $fig in
      "") echo "fail: the entry ($code) has no Figures at $NEW_SHORT bullet"; fail=1 ;;
      *[0-9]' s'*|*[0-9]' ms'*) ;;
      *) echo "fail: the entry ($code) says no seconds in its Figures at $NEW_SHORT bullet"; fail=1 ;;
    esac
    case $code in
      S*)
        sites=$(printf '%s\n' "$text" | grep -E '^- Site: ')
        bad=$(printf '%s\n' "$sites" | grep -v -E "^- Site: src/[a-z_]+[.]c:[0-9]+ at $NEW_SHORT holds \`[^\`]+\`, at $OLD_SHORT src/[a-z_]+[.]c:[0-9]+, at 3f2edb3f src/[a-z_]+[.]c:[0-9]+: .{10,}" | head -n 1)
        if [ -z "$sites" ]; then
          echo "fail: the entry ($code) has no Site bullet"
          fail=1
        elif [ -n "$bad" ]; then
          echo "fail: a Site bullet of the entry ($code) does not read: FILE:LINE at $NEW_SHORT holds \`TEXT\`, at $OLD_SHORT FILE:LINE, at 3f2edb3f FILE:LINE: WHAT: $bad"
          fail=1
        fi ;;
    esac
  done
}

groups=${*:-pin header generator gate newest alias-cc rounds timing facts open-notes pin-cites concurrency poly-slice baseline escape-rows recorded-pins live-pin sprint-tags program-job-slot workarounds when-const closed-notes support-probes adopt-places bench-signatures bench-cc pr-text pr-text-whole notes-clash upstream-cache upstream-regression upstream-sga upstream-handed upstream-miscompile upstream-seeds upstream-reachable upstream-pin}
cites_marker=$(mktemp)
upwork=$(mktemp -d)
trap 'rm -rf "$cites_marker" "$upwork"' EXIT
for g in $groups; do
  case $g in
    pin) group_pin ;;
    header) group_header ;;
    generator) group_generator ;;
    gate) group_gate ;;
    newest) group_newest ;;
    alias-cc) group_alias_cc ;;
    rounds) group_rounds ;;
    timing) group_timing ;;
    facts) group_facts ;;
    open-notes) group_open_notes ;;
    pin-cites) group_pin_cites ;;
    concurrency) group_concurrency ;;
    poly-slice) group_poly_slice ;;
    baseline) group_baseline ;;
    escape-rows) group_escape_rows ;;
    recorded-pins) group_recorded_pins ;;
    live-pin) group_live_pin ;;
    sprint-tags) group_sprint_tags ;;
    program-job-slot) group_program_job_slot ;;
    workarounds) group_workarounds ;;
    when-const) group_when_const ;;
    closed-notes) group_closed_notes ;;
    support-probes) group_support_probes ;;
    adopt-places) group_adopt_places ;;
    bench-signatures) group_bench_signatures ;;
    bench-cc) group_bench_cc ;;
    pr-text) group_pr_text ;;
    pr-text-whole) group_pr_text_whole ;;
    notes-clash) group_notes_clash ;;
    upstream-cache) group_upstream_cache ;;
    upstream-regression) group_upstream_regression ;;
    upstream-sga) group_upstream_sga ;;
    upstream-handed) group_upstream_handed ;;
    upstream-miscompile) group_upstream_miscompile ;;
    upstream-seeds) group_upstream_seeds ;;
    upstream-reachable) group_upstream_reachable ;;
    upstream-pin) group_upstream_pin ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   spinel pin: $groups"; fi
exit "$fail"
