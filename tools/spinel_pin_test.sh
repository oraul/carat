#!/bin/sh
# Tests the Spinel bump: the pin, the compile times recorded beside the old
# pin's, and the notes and architecture text rechecked at the new pin.
# Usage: sh tools/spinel_pin_test.sh [GROUP...]   with no group, every group runs;
# groups: pin header rounds timing baseline facts open-notes pin-cites concurrency sprint-tags workarounds bench-signatures bench-cc pr-text pr-text-whole notes-clash poly-slice support-probes adoptions map-order in-place-guard out-of-scope
# Run from the repository root.
set -u
NEW=5d4a28885c4a22bf633db91e758fa282afafa9c6
NEW_SHORT=5d4a2888
OLD_SHORT=d6d4a5f0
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
}

# group_rounds: Spinel's analysis of the test runner needs no more than the
# two re-narrowing rounds of the budget (make analysis-budget on the runner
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
  # Both pins were measured again in one session, with an empty cache, and
  # the sentence gives the runner's analysis seconds and its re-narrowing rounds.
  for need in 'same session' 'empty `SPINEL_CACHE_DIR`' 're-narrowing rounds'; do
    case $line in
      *"At $NEW_SHORT"*"$need"*) ;;
      *) echo "fail: the compile-time note does not say: $need"; fail=1 ;;
    esac
  done
}

# group_baseline: docs/spinel-notes.md holds, below the compile-time note, the
# baseline of the build-time sprint: a table with one row for each pin (the
# old and the new), each compile (one editor test, the test runner), and each
# cache (cold, warm), whose cells are numbers: the wall seconds, the phase
# milliseconds of Spinel's SP_TIMING report (frontend, the an_ phases, the
# fixpoint, codegen_program, cc_compile), and the bytes of the generated C. The
# note beside it gives the seed figure of 2026-12-11 and says nothing is
# chased here.
group_baseline() {
  notes=docs/spinel-notes.md
  head=$(grep -E '^[|] pin [|]' "$notes" 2> /dev/null | head -1)
  if [ -z "$head" ]; then
    echo "fail: $notes holds no baseline table (a row starting: | pin |)"
    fail=1
    return
  fi
  for col in wall frontend 'an_*' an_cls_facts an_fixpoint codegen_program cc_compile 'C bytes'; do
    case $head in
      *"$col"*) ;;
      *) echo "fail: the baseline table has no column $col"; fail=1 ;;
    esac
  done
  for pin in "$OLD_SHORT" "$NEW_SHORT"; do
    for compile in 'one test' runner; do
      for cache in cold warm; do
        row=$(grep -E "^[|] $pin [|] $compile [|] $cache [|]" "$notes" | head -1)
        if [ -z "$row" ]; then
          echo "fail: the baseline table has no row: $pin, $compile, $cache"
          fail=1
          continue
        fi
        bad=$(printf '%s\n' "$row" | awk -F'|' '{ for (i = 5; i <= NF - 1; i++) if ($i !~ /^ *[0-9]+([.][0-9]+)? *$/) { print i; exit } }')
        if [ -n "$bad" ]; then
          echo "fail: the baseline row $pin, $compile, $cache holds no number in cell $bad"
          fail=1
        fi
      done
    done
  done
  text=$(grep -v -E '^[|]' "$notes")
  for need in 'build-time sprint' 'an_cls_facts' 'codegen_program' '19 MB' 'chases no bottleneck'; do
    case $text in
      *"$need"*) ;;
      *) echo "fail: the note of the baseline does not say: $need"; fail=1 ;;
    esac
  done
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
             '`open3` compiles but is not used' 'Sockets compile and run nonblocking'; do
    line=$(note_line "$key")
    case $line in
      "") echo "fail: docs/spinel-notes.md holds no note with: $key"; fail=1 ;;
      *"echecked at $NEW_SHORT"*)
        # The recheck names the probe it ran, not only the commit, and says
        # how it compares with the old pin's (as at the old pin, or what changed).
        case $line in
          *probe*) ;;
          *) echo "fail: the note with '$key' says it was rechecked but names no probe"; fail=1 ;;
        esac
        case $line in
          *"$OLD_SHORT"*) ;;
          *) echo "fail: the note with '$key' does not compare its recheck with $OLD_SHORT"; fail=1 ;;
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
             'A port method a double and a driver both override' 'A local that holds an empty array literal'; do
    line=$(note_line "$key")
    case $line in
      "") echo "fail: docs/spinel-notes.md holds no note with: $key"; fail=1 ;;
      *"echecked at $NEW_SHORT"*)
        # The recheck names the probe it ran, or the source it read (the slab note).
        case $line in
          *probe*|*sp_slab.c*) ;;
          *) echo "fail: the open note with '$key' says it was rechecked but names no probe"; fail=1 ;;
        esac
        # It says how the recheck compares with the old pin's.
        case $line in
          *"$OLD_SHORT"*) ;;
          *) echo "fail: the open note with '$key' does not compare its recheck with $OLD_SHORT"; fail=1 ;;
        esac ;;
      *"one at $NEW_SHORT"*)
        case $line in
          *spinel-workarounds*) ;;
          *) echo "fail: the gone note with '$key' does not name spinel-workarounds"; fail=1 ;;
        esac ;;
      *) echo "fail: the open note with '$key' does not say: Rechecked at $NEW_SHORT"; fail=1 ;;
    esac
  done
}

# group_pin_cites: no note cites the old pin alone, as the pin: a line of a
# document under docs/ (docs/*.md), of the notes' backlog entries, or of the
# Makefile, that names it names the new pin too, as a note does that compares
# the two. A row of the baseline table is keyed by its pin in its first cell,
# so it is no cite.
group_pin_cites() {
  for file in docs/*.md docs/backlog/docs/spinel-notes.md.md Makefile; do
    grep -n -F "$OLD_SHORT" "$file" 2> /dev/null | grep -v -E "^[0-9]+:[|] $OLD_SHORT [|] " | while IFS= read -r hit; do
      case $hit in
        *"$NEW_SHORT"*) ;;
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
# run in parallel on an M:N scheduler with no global lock (allocation alone
# crosses one heap lock), work stealing, and preemption, and Ractor has no
# runtime; every rule of the section starts with
# its tag, lint-checked or review; the text no longer says Spinel never
# mentions Ractor.
group_concurrency() {
  need_in '## Principles' 'Ractor' 'no runtime' 'threads and queues'
  need_in '## Spinel rules' 'Ractor' 'no global lock' 'heap lock' 'M:N' 'work stealing' 'preemption'
  need_in '## Concurrency' 'M:N' 'heap lock' 'true parallelism' 'sleep and blocking IO' 'Fiber.scheduler' 'Ractor' 'no runtime'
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
}

# group_sprint_tags: the change's tasks.md tags each task of section N with
# "[sprint N]", the number of the sprint task it serves, so the outcome step
# reports every sprint task done, and docs/sprints/deferred.md holds no entry
# the outcome step wrote for the sprint of the Spinel bump.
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
  if grep -q -F -x -- '- From: docs/sprints/sprint.20261202T094742Z.md' docs/sprints/deferred.md 2> /dev/null; then
    echo "fail: docs/sprints/deferred.md holds an entry from sprint.20261202T094742Z.md, whose tasks are done"
    fail=1
  fi
}

# group_workarounds: the design of the change (spinel-bump-three) lists, under
# "## Workaround judgments", one line for each workaround the notes name, which
# says it was removed or kept at the new pin and names the probe that judged
# it, and the placeholder the proposal left there is gone.
group_workarounds() {
  design=$(ls openspec/changes/spinel-bump-three/design.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-three/design.md 2> /dev/null | head -1)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-three"
    fail=1
    return
  fi
  judged=$(awk 'index($0, "## Workaround judgments") == 1 { on = 1; next } /^#/ { on = 0 } on' "$design")
  case $judged in
    *"Filled in by task 3.1"*) echo "fail: $design still holds the placeholder of the workaround judgments"; fail=1 ;;
  esac
  for key in 'Mode.visual_kind' 'KeyNotation' 'Config#merge_runs' 'HandleKey' 'Utf8.boundary' \
             'public_class_method' 'Position.sure' 'super()' 'SPINEL_SLAB_HUGE' \
             'Utf8.lower' 'CompletionPort' 'AsyncPort#submit' 'ListTree#listing' \
             'SmokeEditorTest.plain_run' 'LineSplice'; do
    line=$(printf '%s\n' "$judged" | grep -F -- "$key" | head -1)
    case $line in
      "") echo "fail: $design judges no workaround named: $key"; fail=1; continue ;;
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

# group_support_probes: the design of the change (spinel-bump-three) lists,
# under "## Support probes", one line for each support the request names,
# which says it was confirmed or missing at the new pin and names the probe
# that judged it and what it printed, and the placeholder is gone.
group_support_probes() {
  design=$(ls openspec/changes/spinel-bump-three/design.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-three/design.md 2> /dev/null | head -1)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-three"
    fail=1
    return
  fi
  probed=$(awk 'index($0, "## Support probes") == 1 { on = 1; next } /^#/ { on = 0 } on' "$design")
  case $probed in
    *"Filled in by task 4.1"*) echo "fail: $design still holds the placeholder of the support probes"; fail=1 ;;
  esac
  for key in 'Array#|' 'Array#&' 'Array#-' 'Array#join' 'Array#flatten!' 'Array#compact' \
             'Array#transpose' 'String#gsub with a hash' 'Kernel#sprintf' 'Integer.sqrt' \
             'const_defined?'; do
    line=$(printf '%s\n' "$probed" | grep -F -- "$key" | head -1)
    case $line in
      "") echo "fail: $design probes no support named: $key"; fail=1; continue ;;
    esac
    case $line in
      *confirmed*|*missing*) ;;
      *) echo "fail: the probe of $key says neither confirmed nor missing"; fail=1 ;;
    esac
    case $line in
      *probe*) ;;
      *) echo "fail: the probe of $key names no probe"; fail=1 ;;
    esac
    case $line in
      *printed*) ;;
      *) echo "fail: the probe of $key records no output (printed)"; fail=1 ;;
    esac
  done
}

# group_adoptions: the design of the change (spinel-bump-three) lists, under
# "## Adoption judgments", one line for each candidate place of the sprint's
# fourth task, which says it was adopted or left and why, a line for the
# supports with no hand-written place, and the deferred entry that keeps the
# part left holds the sprint's fourth task.
group_adoptions() {
  design=$(ls openspec/changes/spinel-bump-three/design.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-three/design.md 2> /dev/null | head -1)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-three"
    fail=1
    return
  fi
  judged=$(awk 'index($0, "## Adoption judgments") == 1 { on = 1; next } /^#/ { on = 0 } on' "$design")
  if [ -z "$judged" ]; then
    echo "fail: $design has no Adoption judgments section"
    fail=1
    return
  fi
  for key in 'BufferList#restore_recent' 'BufferWords' 'JsonRpcLanguageGateway' 'ListTree' \
             'Explorer::Tree#visible' 'VimPattern.escape' 'Json#write_escape' 'FileUri.uri_of' \
             'LinePainter#hex_digit' 'Keymap#group_key' 'GlobalCommand#listed' \
             'PrintCommandHandler' 'flatten!' 'transpose' 'Integer.sqrt' 'const_defined?'; do
    line=$(printf '%s\n' "$judged" | grep -F -- "$key" | head -1)
    case $line in
      "") echo "fail: $design judges no candidate named: $key"; fail=1; continue ;;
    esac
    case $line in
      *adopted*|*left*|*none*) ;;
      *) echo "fail: the judgment of $key says neither adopted, left, nor none"; fail=1 ;;
    esac
    case $line in
      *probe*|*because*|*reason*) ;;
      *) echo "fail: the judgment of $key gives no reason"; fail=1 ;;
    esac
  done
  deferred=docs/sprints/deferred.md
  if ! grep -q -x -F "## Task 4: Adopt the new Spinel support where it makes carat's code simpler, each with a test" "$deferred" 2> /dev/null; then
    echo "fail: $deferred holds no entry of the sprint's task 4 for the places left"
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
# tasks its tasks.md holds, and names every group of this script's header, so
# the pull request text does not lag the tasks and groups added after it.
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
  listed=$(grep -E '^# groups: ' "$0" | sed 's/^# groups: //')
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


# group_poly_slice: the C Spinel generates for the test files that slice an
# untyped value with two arguments holds no versioned entry of a record
# initializer that takes the two integers (sp_MessageHistory_initialize_entry1
# with sp_int parameters): at 5d4a2888 a two-argument [] on a receiver that is
# not typed dispatches to the new of every Struct record with an initialize,
# and that entry stores an integer into a pinned array member, which the C
# compiler refuses. A root requiring the files is compiled to C only (-c),
# about two minutes, and the C is searched.
group_poly_slice() {
  mkdir -p build
  root=build/poly_slice.rb
  : > "$root"
  for name in plugins_dockerfile_state plugins_dockerfile_tokens plugins_ruby editor_tabs editor_windows domain_plugin_manifest domain_messages; do
    echo "require \"test/$name\"" >> "$root"
  done
  {
    echo 'case ARGV[0]'
    for pair in plugins_dockerfile_state:PluginsDockerfileState plugins_dockerfile_tokens:PluginsDockerfileTokens plugins_ruby:PluginsRuby editor_tabs:EditorTabs editor_windows:EditorWindows domain_plugin_manifest:DomainPluginManifest domain_messages:DomainMessages; do
      echo "when \"${pair%%:*}\" then ${pair##*:}Test.main"
    done
    echo 'end'
  } >> "$root"
  rm -f build/analysis/build_poly_slice.c
  # The rounds budget is not this group's: a large one lets the compile through.
  out=$(make -s analysis-budget ANALYSIS_ROOTS="$root" ANALYSIS_ROUNDS=99 2>&1)
  if [ ! -s build/analysis/build_poly_slice.c ]; then
    echo "$out" | tail -3
    echo "fail: the root of the files that slice an untyped value did not compile to C"
    fail=1
  elif grep -q -E 'sp_[A-Za-z]*_initialize_entry[0-9]+[(][^)]*sp_int lv___cond[0-9]+, sp_int' build/analysis/build_poly_slice.c; then
    echo "fail: the C holds a versioned initializer entry taking two sp_int, from a two-argument [] on an untyped value"
    fail=1
  fi
}

# group_map_order: the entries of the Lint smoke and runner group of
# docs/codebase-map.md are in byte order, so a new test sits where it sorts.
group_map_order() {
  map=docs/codebase-map.md
  entries=$(awk 'index($0, "### Lint smoke and runner") == 1 { on = 1; next } /^##/ { on = 0 } on && index($0, "- `") == 1' "$map")
  if [ -z "$entries" ]; then
    echo "fail: $map has no entries under Lint smoke and runner"
    fail=1
    return
  fi
  sorted=$(printf '%s\n' "$entries" | LC_ALL=C sort)
  if [ "$entries" != "$sorted" ]; then
    echo "fail: the entries of Lint smoke and runner in $map are not in sorted order"
    fail=1
  fi
}

# group_in_place_guard: the design says what keeps ListTree#walk and
# ListTree#visit from going back to returning the array their caller
# assigns: the existing rows alone, since both forms answer the same files
# at the pinned Spinel, so no new row or lint rule can fail for the old form.
group_in_place_guard() {
  design=$(ls openspec/changes/spinel-bump-three/design.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-three/design.md 2> /dev/null | head -1)
  if [ -z "$design" ]; then
    echo "fail: no design.md for the change spinel-bump-three"
    fail=1
    return
  fi
  judged=$(awk 'index($0, "## Workaround judgments") == 1 { on = 1; next } /^#/ { on = 0 } on' "$design")
  line=$(printf '%s\n' "$judged" | grep -F -- 'ListTree#walk' | head -1)
  for need in 'guarded only by the existing rows' 'test/use_cases_plugin_files.rb' 'no row or lint rule can tell' 'red commit'; do
    case $line in
      *"$need"*) ;;
      *) echo "fail: the judgment of ListTree#walk in $design does not say: $need"; fail=1 ;;
    esac
  done
}

# group_out_of_scope: the Out of scope section of the change's proposal does
# not say docs/sprints/deferred.md stays as it is, since the change appends
# the entry of the sprint's task 4 to it: the line names that entry.
group_out_of_scope() {
  proposal=$(ls openspec/changes/spinel-bump-three/proposal.md openspec/changes/archive/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-spinel-bump-three/proposal.md 2> /dev/null | head -1)
  if [ -z "$proposal" ]; then
    echo "fail: no proposal.md for the change spinel-bump-three"
    fail=1
    return
  fi
  scope=$(awk 'index($0, "## Out of scope") == 1 { on = 1; next } /^##/ { on = 0 } on' "$proposal")
  line=$(printf '%s\n' "$scope" | grep -F -- 'deferred.md' | head -1)
  case $line in
    "") echo "fail: the Out of scope section of $proposal names no deferred.md"; fail=1 ;;
    *'stays as it is'*) echo "fail: the Out of scope section of $proposal says deferred.md stays as it is, but task 4's entry is added to it"; fail=1 ;;
  esac
  case $line in
    *'task 4'*) ;;
    *) echo "fail: the Out of scope section of $proposal does not name the task 4 entry it adds to deferred.md"; fail=1 ;;
  esac
}

groups=${*:-pin header rounds timing baseline facts open-notes pin-cites concurrency sprint-tags workarounds bench-signatures bench-cc pr-text pr-text-whole notes-clash poly-slice support-probes adoptions map-order in-place-guard out-of-scope}
cites_marker=$(mktemp)
trap 'rm -f "$cites_marker"' EXIT
for g in $groups; do
  case $g in
    pin) group_pin ;;
    header) group_header ;;
    rounds) group_rounds ;;
    timing) group_timing ;;
    baseline) group_baseline ;;
    facts) group_facts ;;
    open-notes) group_open_notes ;;
    pin-cites) group_pin_cites ;;
    concurrency) group_concurrency ;;
    sprint-tags) group_sprint_tags ;;
    workarounds) group_workarounds ;;
    bench-signatures) group_bench_signatures ;;
    bench-cc) group_bench_cc ;;
    pr-text) group_pr_text ;;
    pr-text-whole) group_pr_text_whole ;;
    notes-clash) group_notes_clash ;;
    poly-slice) group_poly_slice ;;
    support-probes) group_support_probes ;;
    adoptions) group_adoptions ;;
    map-order) group_map_order ;;
    in-place-guard) group_in_place_guard ;;
    out-of-scope) group_out_of_scope ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   spinel pin: $groups"; fi
exit "$fail"
