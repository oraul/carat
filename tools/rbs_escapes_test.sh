#!/bin/sh
# Tests the escapes of the RBS the change rbs-escapes closed: the classes of
# the slots Spinel's --warn-widen prints that the guard of
# tools/spinel_warnings.sh counts apart, and the table of them the design of
# the change holds per root.
# Usage: sh tools/rbs_escapes_test.sh [GROUP...]   with no group, every group runs;
# groups: classes table closed ratchet budget_env deferred generators wired archived marker_words docs bench_compile pr_text pr_review_count
# Run from the repository root.
set -u
# The ratchet group reads the budget of its own fixtures, never one a caller names.
unset ESCAPE_BUDGET CARAT_TOOLS_TEST
here=$(cd "$(dirname "$0")" && pwd)
script="$here/spinel_warnings.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-escapes-test.XXXXXX")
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

# matches NAME PATTERN TEXT: the text holds a line the extended pattern matches.
matches() {
  if ! printf '%s\n' "$3" | grep -q -E "$2"; then
    echo "fail: $1"
    printf 'wanted a line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# lacks NAME PATTERN TEXT: no line of the text matches the pattern.
lacks() {
  if printf '%s\n' "$3" | grep -q -E "$2"; then
    echo "fail: $1"
    printf 'wanted no line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# fixture: a source file and a --warn-widen log in $work/tree, one slot of
# every class of the classifier, and a slot that fails the guard:
#   splat           the splat parameter Spinel adds, __condk
#   construction    a chain that says by construction, of a named parameter
#   no-form         a chain that ends at a value with no typed form
#   declared        a parameter the signature says untyped with a reason,
#                   once untraced and once by a note that passes it on
#   toolchain       a slot born in a file bundled with the toolchain
#   untraced-whole  untraced at a method that carries a whole signature
#   untraced-pins   untraced at a method with parameter pins only
#   untraced-skip   untraced at a # @rbs skip method
#   untraced-other  untraced where the slot is no def (an attribute)
#   never-bound     a parameter no call site gives a type
#   synth-return    the synthesized return of a signed method
#   skip-return     the synthesized return of a # @rbs skip method
#   abstract-return the synthesized return of a base that raises
#                   NotImplementedError, its return only in prose
#   representation  a return typed Hash[String, untyped] by representation
fixture() {
  tree="$work/tree"
  mkdir -p "$tree/carat/in"
  cat > "$tree/carat/in/a.rb" <<'RUBY'
module A
  #: (Integer) -> Integer
  def whole_u(x)
    x
  end

  # @rbs x: Integer
  def pins_u(x)
    x
  end

  # @rbs skip
  def skip_u(x)
    x
  end

  #: (Integer) -> Integer
  def unbound(x)
    x
  end

  #: (Integer) -> Integer
  def synth_ret(x)
    x
  end

  # @rbs skip
  def skip_ret(x)
    x
  end

  # @rbs x: Integer
  def abstract_ret(x)
    raise NotImplementedError, "A#abstract_ret"
  end

  #: (Integer) -> Hash[String, untyped]
  def repr_ret(x)
    {}
  end

  #: (untyped) -> Integer # JSON values are genuinely mixed
  def reasoned_u(v)
    v.to_i
  end

  #: (untyped) -> Integer # a value of any kind
  def reasoned_note(v)
    other(v)
  end

  attr_reader :shown
end
RUBY
  W='widened to untyped (boxed poly slow path)'
  U='(how the local was typed is not recorded)'
  ln() { grep -n "def $1(" "$tree/carat/in/a.rb" | cut -d: -f1; }
  {
    echo "spinel-timing: phase=frontend ms=1.0"
    echo "spinel: carat/in/a.rb:$(ln whole_u):9: warning: parameter \`__condk\` of \`whole_u\` $W"
    echo "spinel: note: by construction: a splat parameter holds the extra keywords of every call"
    echo "spinel: carat/in/a.rb:$(ln whole_u):9: warning: parameter \`x\` of \`construct\` $W"
    echo "spinel: note: by construction: spinel builds this call itself"
    echo "spinel: carat/in/a.rb:$(ln whole_u):9: warning: parameter \`x\` of \`noform\` $W"
    echo "spinel: carat/in/a.rb:4:5: note: from \`list\` is Array[Item] -- born here: an array of objects has no typed form"
    echo "spinel: carat/in/a.rb:$(ln reasoned_u):9: warning: parameter \`v\` of \`reasoned_u\` $W"
    echo "spinel: note: untraced: no record of what widened it"
    echo "spinel: carat/in/a.rb:$(ln reasoned_note):9: warning: parameter \`__cond0\` of \`other\` $W"
    echo "spinel: carat/in/a.rb:$(($(ln reasoned_note) + 1)):11: note: passed \`v\` is untyped -- untraced from here $U"
    echo "spinel: /opt/tc/lib/spinel/builtins/enumerable.rb:316:3: warning: parameter \`__self\` of \`__enum_count__0\` $W"
    echo "spinel: note: never bound: no call site gives it a type"
    echo "spinel: carat/in/a.rb:$(ln whole_u):9: warning: parameter \`x\` of \`whole_u\` $W"
    echo "spinel: note: untraced: no record of what widened it"
    echo "spinel: carat/in/a.rb:$(ln pins_u):9: warning: parameter \`x\` of \`pins_u\` $W"
    echo "spinel: note: untraced: no record of what widened it"
    echo "spinel: carat/in/a.rb:$(ln skip_u):9: warning: parameter \`x\` of \`skip_u\` $W"
    echo "spinel: note: untraced: no record of what widened it"
    echo "spinel: carat/in/a.rb:$(grep -n 'attr_reader' "$tree/carat/in/a.rb" | cut -d: -f1):3: warning: the return of \`shown\` $W"
    echo "spinel: note: untraced: no record of what widened it"
    echo "spinel: carat/in/a.rb:$(ln unbound):9: warning: parameter \`x\` of \`unbound\` $W"
    echo "spinel: note: never bound: no call site gives it a type"
    echo "spinel: carat/in/a.rb:$(ln synth_ret):3: warning: the return of \`synth_ret\` $W"
    echo "spinel: note: returned a synthesized node (no source) is untyped -- born here: no untyped input"
    echo "spinel: carat/in/a.rb:$(ln skip_ret):3: warning: the return of \`skip_ret\` $W"
    echo "spinel: note: returned a synthesized node (no source) is untyped -- born here: no untyped input"
    echo "spinel: carat/in/a.rb:$(ln abstract_ret):3: warning: the return of \`abstract_ret\` $W"
    echo "spinel: note: returned a synthesized node (no source) is untyped -- born here: no untyped input"
    echo "spinel: carat/in/a.rb:$(ln repr_ret):3: warning: the return of \`repr_ret\` $W"
    echo "spinel: note: returned a synthesized node (no source) is Hash[String, untyped] -- born here: an empty hash"
  } > "$tree/all.log"
  # a chain that starts in carat's code is no counted slot: the guard fails it
  {
    cat "$tree/all.log"
    echo "spinel: carat/in/a.rb:$(ln whole_u):9: warning: parameter \`x\` of \`failing\` $W"
    echo "spinel: carat/in/a.rb:4:5: note: passed \`x\` is untyped"
    echo "spinel: carat/in/a.rb:4:5: note: from \`x\` is untyped -- born here: no untyped input"
  } > "$tree/failing.log"
}

# group_classes: a classifier that reads the log the guard reads puts each
# counted-apart slot in exactly one class; the classes sum to what the guard
# counts apart, and the guard says what it said.
group_classes() {
  fixture
  cd "$tree" || exit 1
  got=$(sh "$script" classes --top 3 lbl all.log 2>&1)
  same "the classifier exits 0" 0 "$?"
  for want in "splat spinel 1" "construction spinel 1" "no-form spinel 1" "declared declared 2" \
    "toolchain toolchain 1" "untraced-whole carat 1" "untraced-pins carat 1" "untraced-skip carat 1" \
    "untraced-other carat 1" "never-bound carat 1" "synth-return carat 1" "skip-return carat 1" \
    "abstract-return carat 1" "representation carat 1"; do
    matches "the class line $want" "^class $want\$" "$got"
  done
  same "the classes are the fourteen of the list" 14 "$(printf '%s\n' "$got" | grep -c '^class ')"
  same "the classes sum to the slots counted apart" "lbl: 15 slot(s) counted apart in 14 classes" "$(printf '%s\n' "$got" | sed -n 1p)"
  sum=$(printf '%s\n' "$got" | awk '/^class / { s += $4 } END { print s }')
  guard=$(sh "$script" check lbl all.log 2>&1)
  same "the guard counts the same slots apart" "lbl: 9 widened slot(s) made by Spinel and 6 declared untyped: counted apart, not failed" "$guard"
  same "the classes sum to the guard's made plus declared" 15 "$sum"
  same "the table ends with the guard's own line" "$guard" "$(printf '%s\n' "$got" | tail -n 1)"
  matches "a class names the file its slots fall in" '^top untraced-whole file 1 carat/in/a.rb$' "$got"
  matches "a class names the method its slots fall in" '^top untraced-pins method 1 carat/in/a.rb#pins_u$' "$got"
  matches "a class of Spinel's own names its method" '^top splat method 1 carat/in/a.rb#whole_u$' "$got"
  same "the top is cut at the number asked" 1 "$(printf '%s\n' "$got" | grep -c '^top declared file ')"
  all=$(sh "$script" classes --top 0 lbl all.log 2>&1)
  same "top 0 prints every method of a class" 2 "$(printf '%s\n' "$all" | grep -c '^top declared method ')"
  cut=$(sh "$script" classes --top 1 lbl all.log 2>&1)
  same "top 1 prints one method of a class of two" 1 "$(printf '%s\n' "$cut" | grep -c '^top declared method ')"

  # the guard's verdict, its failing lines, and its summary are the same
  # with the classifier there: a failing slot is no class, and nothing the
  # classifier prints reaches the guard's output
  guard=$(sh "$script" check lbl failing.log 2>&1)
  same "the guard still fails the slot it failed" 1 "$?"
  matches "its summary line is kept" '^lbl: Spinel printed 1 warning\(s\) that fail a build' "$guard"
  matches "its counted-apart line is kept" '^lbl: 9 widened slot\(s\) made by Spinel and 6 declared untyped: counted apart, not failed$' "$guard"
  lacks "the guard prints no class line" '^(class|top|@slot) ' "$guard"
  got=$(sh "$script" classes --top 3 lbl failing.log 2>&1)
  same "a failing slot is no class" "lbl: 15 slot(s) counted apart in 14 classes" "$(printf '%s\n' "$got" | sed -n 1p)"
  sh "$script" classes lbl > /dev/null 2>&1
  same "the classifier needs a log" 2 "$?"
  sh "$script" classes --top x lbl all.log > /dev/null 2>&1
  same "the top is a number" 2 "$?"
  cd "$here/.." || exit 1
}

# change_file NAME: the path of NAME in the change rbs-escapes, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-escapes openspec/changes/archive/????-??-??-rbs-escapes; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-escapes/$1"
}

# group_table: the design holds, for each root the guard compiles as a whole
# (bin/carat.rb, the runner, and each of its shards), the table of its
# counted-apart slots by class, and its counts sum to the guard's line
# recorded beside it: made by Spinel plus declared untyped.
group_table() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(sed -n '/^## Counted-apart slots by cause$/,/^## /p' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c '^## Counted-apart slots by cause$')"
  same "it names the pin once" 1 "$(printf '%s\n' "$sec" | grep -c '^Pin: Spinel d6d4a5f0\.$')"
  same "it says what the session's 1,172 and the guard's 1,147 are" 1 "$(printf '%s\n' "$sec" | grep -c '1,172.*1,147')"
  classes="splat construction no-form declared toolchain untraced-whole untraced-pins untraced-skip untraced-other never-bound synth-return skip-return abstract-return representation"
  for root in bin/carat.rb test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb; do
    one=$(printf '%s\n' "$sec" | sed -n "/^### $(printf '%s' "$root" | sed 's#/#\\/#g')\$/,/^### /p")
    same "the table of $root is there" 1 "$(printf '%s\n' "$one" | grep -c "^### $root\$")"
    guard=$(printf '%s\n' "$one" | sed -n 's/^The guard says: \([0-9]*\) widened slot(s) made by Spinel and \([0-9]*\) declared untyped: counted apart, not failed\.$/\1 \2/p')
    same "the table of $root records the guard's line" 1 "$(printf '%s\n' "$guard" | grep -c '^[0-9][0-9]* [0-9][0-9]*$')"
    want=$(printf '%s\n' "$guard" | awk '{ print $1 + $2 }')
    for c in $classes; do
      same "the table of $root has the row of $c" 1 "$(printf '%s\n' "$one" | grep -c "^| $c | [a-z]* | [0-9][0-9]* | ")"
    done
    sum=$(printf '%s\n' "$one" | awk -F'|' -v cl="$classes" 'BEGIN { n = split(cl, C, " "); for (i = 1; i <= n; i++) k[C[i]] = 1 } { g = $2; gsub(/ /, "", g); if (g in k) s += $4 } END { print s + 0 }')
    total=$(printf '%s\n' "$one" | sed -n 's/^| total | | \([0-9][0-9]*\) | | |$/\1/p')
    same "the classes of $root sum to the guard's made plus declared" "$want" "$sum"
    same "the total row of $root is that sum" "$want" "$total"
  done
}

# source_skips: every method that carries `# @rbs skip` in carat/ and bin/,
# as FILE#METHOD, one per line, in the order of the files.
source_skips() {
  find carat bin -name '*.rb' | LC_ALL=C sort | while read -r f; do
    awk -v f="$f" '
      /^ *# @rbs skip$/ { pending = 1; next }
      pending && /^ *def / { n = $0; sub(/^ *def (self\.)?/, "", n); sub(/[ (].*$/, "", n); print f "#" n; pending = 0; next }
      pending && !/^ *#/ { pending = 0 }' "$f"
  done
}

# group_closed: the design holds, for each root the guard compiles as a
# whole, the counts of its fourteen classes before and after the signatures
# of task 3, each after the pin, with what the closing changed: the classes
# a signature closes fall, none grows apart from the ones the design names,
# the after counts sum to the guard's line recorded beside them, and the
# analysis of the root (its rounds, its seed settles, its write sweeps, and
# its milliseconds) holds or falls; every `# @rbs skip` that stays is named
# with its reason.
group_closed() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(sed -n '/^## Closing the carat-side classes (task 3)$/,/^## [^C]/p' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c '^## Closing the carat-side classes (task 3)$')"
  same "it names the pin once" 1 "$(printf '%s\n' "$sec" | grep -c '^Pin: Spinel d6d4a5f0\.$')"
  before=$(sed -n '/^## Counted-apart slots by cause$/,/^## /p' "$design")
  classes="splat construction no-form declared toolchain untraced-whole untraced-pins untraced-skip untraced-other never-bound synth-return skip-return abstract-return representation"
  for root in bin/carat.rb test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb; do
    one=$(printf '%s\n' "$sec" | sed -n "/^### After: $(printf '%s' "$root" | sed 's#/#\\/#g')\$/,/^###* /p")
    task1=$(printf '%s\n' "$before" | sed -n "/^### $(printf '%s' "$root" | sed 's#/#\\/#g')\$/,/^### /p")
    same "the after table of $root is there" 1 "$(printf '%s\n' "$one" | grep -c "^### After: $root\$")"
    guard=$(printf '%s\n' "$one" | sed -n 's/^The guard says after: \([0-9]*\) widened slot(s) made by Spinel and \([0-9]*\) declared untyped: counted apart, not failed\.$/\1 \2/p')
    same "the table of $root records the guard's line after" 1 "$(printf '%s\n' "$guard" | grep -c '^[0-9][0-9]* [0-9][0-9]*$')"
    want=$(printf '%s\n' "$guard" | awk '{ print $1 + $2 }')
    sum=0
    for c in $classes; do
      row=$(printf '%s\n' "$one" | grep "^| $c | [a-z]* | [0-9][0-9]* | [0-9][0-9]* |\$")
      same "the table of $root has one row of $c" 1 "$(printf '%s\n' "$row" | grep -c '^|')"
      b=$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/ /, "", $4); print $4 }')
      a=$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/ /, "", $5); print $5 }')
      t1=$(printf '%s\n' "$task1" | grep "^| $c | " | awk -F'|' '{ gsub(/ /, "", $4); print $4 }')
      same "the before of $c at $root is the count of the table of task 1" "$t1" "$b"
      case $c in
        splat | construction | no-form | toolchain | never-bound | representation)
          same "$c at $root is not closed by a signature and does not move" "$b" "$a" ;;
        abstract-return | skip-return | synth-return)
          if [ -n "$a" ] && [ -n "$b" ] && [ "$a" -gt "$b" ]; then echo "fail: $c at $root grew from $b to $a"; fail=1; fi ;;
      esac
      sum=$((sum + ${a:-0}))
    done
    same "the classes after of $root sum to the guard's made plus declared" "$want" "$sum"
    total=$(printf '%s\n' "$one" | sed -n 's/^| total | | \([0-9][0-9]*\) | \([0-9][0-9]*\) |$/\1 \2/p')
    same "the total row of $root is the sum before and after" "$(printf '%s\n' "$task1" | sed -n 's/^| total | | \([0-9][0-9]*\) | | |$/\1/p') $want" "$total"
    same "the total of $root falls" 1 "$(printf '%s\n' "$total" | awk '{ print ($2 < $1) ? 1 : 0 }')"
    for c in abstract-return skip-return; do
      row=$(printf '%s\n' "$one" | grep "^| $c | ")
      same "$c at $root falls to at most one" 1 "$(printf '%s\n' "$row" | awk -F'|' '{ gsub(/ /, "", $5); print ($5 <= 1) ? 1 : 0 }')"
    done
  done

  # the analysis: rounds, seed settles, write sweeps, milliseconds
  rounds=$(sed -n 's/^ANALYSIS_ROUNDS[ ?:]*=[ ]*\([0-9][0-9]*\)$/\1/p' Makefile)
  same "the Makefile holds one ANALYSIS_ROUNDS" 1 "$(printf '%s\n' "$rounds" | grep -c '^[0-9]')"
  an=$(printf '%s\n' "$sec" | sed -n '/^### Analysis before and after$/,/^###* [^A]/p')
  same "the analysis table is there" 1 "$(printf '%s\n' "$an" | grep -c '^### Analysis before and after$')"
  for root in bin/carat.rb test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb; do
    row=$(printf '%s\n' "$an" | grep -m 1 "^| $root | ")
    same "the analysis of $root has its row" 1 "$(printf '%s\n' "$row" | grep -c '^| [^|]* | [0-9]* | [0-9]* | [0-9]* | [0-9]* | [0-9]* | [0-9]* | [0-9]* | [0-9]* | [0-9.]* | [0-9.]* |$')"
    same "the fixpoint rounds of $root hold or fall" 1 "$(printf '%s\n' "$row" | awk -F'|' '{ print ($4 + 0 <= $3 + 0) ? 1 : 0 }')"
    same "the re-narrowing rounds of $root hold or fall" 1 "$(printf '%s\n' "$row" | awk -F'|' '{ print ($6 + 0 <= $5 + 0) ? 1 : 0 }')"
    same "the re-narrowing rounds of $root are within ANALYSIS_ROUNDS" 1 "$(printf '%s\n' "$row" | awk -F'|' -v max="$rounds" '{ print ($6 + 0 <= max + 0) ? 1 : 0 }')"
    same "the seed settles of $root are none" 0 "$(printf '%s\n' "$row" | awk -F'|' '{ print $8 + 0 }')"
    same "the write sweeps of $root hold or fall" 1 "$(printf '%s\n' "$row" | awk -F'|' '{ print ($10 + 0 <= $9 + 0) ? 1 : 0 }')"
  done

  # what stays: every `# @rbs skip` of carat/ and bin/ is named, once, with
  # its reason, and the count is the one the design says
  stay=$(printf '%s\n' "$sec" | sed -n '/^### What stays `# @rbs skip`$/,/^###* [^W]/p')
  same "the stays list is there" 1 "$(printf '%s\n' "$stay" | grep -c '^### What stays `# @rbs skip`$')"
  skips=$(source_skips)
  n=$(printf '%s\n' "$skips" | grep -c '#')
  same "the design counts the skips that stay" 1 "$(printf '%s\n' "$stay" | grep -c "^92 \`# @rbs skip\` of carat/ and bin/ before, $n after\.\$")"
  for m in $skips; do
    same "the skip of $m is named once with its reason" 1 "$(printf '%s\n' "$stay" | grep -c -F -- "- \`$m\`: ")"
  done
  same "the stays list names no more than the source holds" "$n" "$(printf '%s\n' "$stay" | grep -c '^- `[^`]*#[^`]*`: ')"
}

# ratchet_tree: a tree under $work/rt with a copy of the guard, an empty
# held-counts file (rows of ROOT CLASS COUNT), the fixture of group_classes, and a second source file b.rb with one more synthesized
# return; the logs all.log (one slot of every class) and more.log (all.log
# with that one more).
ratchet_tree() {
  fixture
  rt="$work/rt"
  rm -rf "$rt"
  mkdir -p "$rt/tools"
  cp -R "$tree/carat" "$rt/carat"
  cp "$tree/all.log" "$rt/all.log"
  cp "$script" "$rt/tools/spinel_warnings.sh"
  : > "$rt/tools/escape_budget.txt"
  printf 'module B\n  #: (Integer) -> Integer\n  def extra(x)\n    x\n  end\nend\n' > "$rt/carat/in/b.rb"
  {
    cat "$rt/all.log"
    echo "spinel: carat/in/b.rb:3:3: warning: the return of \`extra\` widened to untyped (boxed poly slow path)"
    echo "spinel: note: returned a synthesized node (no source) is untyped -- born here: no untyped input"
  } > "$rt/more.log"
  {
    cat "$rt/all.log"
    echo "spinel: carat/in/b.rb:3:3: warning: parameter \`__condk\` of \`extra\` widened to untyped (boxed poly slow path)"
    echo "spinel: note: by construction: a splat parameter holds the extra keywords of every call"
  } > "$rt/splat.log"
}

# ratchet_run LOG ROOT: the run mode of the copy of the guard on a stub
# compile of ROOT that prints the log; status and output in $rt/status and
# $rt/out.
ratchet_run() {
  (cd "$rt" && sh tools/spinel_warnings.sh run lbl "$rt/run.log" "stub failed" -- sh -c 'cat "$1" >&2' stub "$1" -c "$2" -o x > "$rt/out" 2>&1; echo $? > "$rt/status")
}

# group_ratchet: the run mode of the guard holds the counts of the classes
# of carat's own code per root, in tools/escape_budget.txt, once each, and
# fails a compile over them with the root, the class, the counts, and the
# slots; the real file holds no count above the ones the design records
# after task 3.
group_ratchet() {
  held="bin/carat.rb untraced-whole 1
bin/carat.rb untraced-pins 1
bin/carat.rb untraced-skip 1
bin/carat.rb untraced-other 1
bin/carat.rb never-bound 1
bin/carat.rb synth-return 1
bin/carat.rb skip-return 1
bin/carat.rb abstract-return 1
bin/carat.rb representation 1"
  ratchet_tree
  printf '%s\n' "$held" > "$rt/tools/escape_budget.txt"

  ratchet_run all.log bin/carat.rb
  same "a compile at the held counts passes" 0 "$(cat "$rt/status")"
  lacks "a compile at the held counts prints no ratchet line" 'the class ' "$(cat "$rt/out")"
  matches "the guard's own line is kept" '^lbl: 9 widened slot\(s\) made by Spinel and 6 declared untyped: counted apart, not failed$' "$(cat "$rt/out")"

  ratchet_run more.log bin/carat.rb
  out=$(cat "$rt/out")
  same "a compile over a held count fails" 1 "$(cat "$rt/status")"
  matches "the line names the root, the class, the found and the held counts" '^lbl: bin/carat.rb: the class synth-return has 2 slot\(s\), over the 1 held in tools/escape_budget.txt$' "$out"
  matches "it names the slot of the new escape with its file and line" '^  carat/in/b.rb:3 return extra$' "$out"
  matches "it names the slots the class held" '^  carat/in/a.rb:[0-9]+ return synth_ret$' "$out"
  same "only the class that grew is named" 1 "$(printf '%s\n' "$out" | grep -c 'the class ')"
  lacks "the guard prints no class line" '^(class|top|@slot) ' "$out"

  ratchet_run splat.log bin/carat.rb
  same "a slot Spinel makes is not ratcheted" 0 "$(cat "$rt/status")"

  ratchet_run more.log test/runner/shard_1.rb
  same "a root with no held count is not ratcheted" 0 "$(cat "$rt/status")"

  printf '%s\n' "$held" | sed 's/synth-return 1/synth-return 3/' > "$rt/tools/escape_budget.txt"
  ratchet_run more.log bin/carat.rb
  out=$(cat "$rt/out")
  same "a compile under the held count passes" 0 "$(cat "$rt/status")"
  matches "it says to lower the number" '^lbl: bin/carat.rb: the class synth-return has 2 slot\(s\), under the 3 held: lower its row in tools/escape_budget.txt to 2$' "$out"

  printf '%s\n' "$held" > "$rt/tools/escape_budget.txt"
  RBS_WIDEN_SCOPE="carat/in/b.rb" ratchet_run more.log bin/carat.rb
  same "RBS_WIDEN_SCOPE changes nothing of the ratchet" 1 "$(cat "$rt/status")"
  matches "the class is still named whole" 'the class synth-return has 2 slot' "$(cat "$rt/out")"

  # the guard still fails every slot it fails: the ratchet adds, never hides
  {
    cat "$rt/all.log"
    echo "spinel: carat/in/a.rb:3:9: warning: parameter \`x\` of \`failing\` widened to untyped (boxed poly slow path)"
    echo "spinel: carat/in/a.rb:4:5: note: passed \`x\` is untyped"
    echo "spinel: carat/in/a.rb:4:5: note: from \`x\` is untyped -- born here: no untyped input"
  } > "$rt/failing.log"
  ratchet_run failing.log bin/carat.rb
  same "a failing slot still fails" 1 "$(cat "$rt/status")"
  matches "its summary line is kept" '^lbl: Spinel printed 1 warning\(s\) that fail a build' "$(cat "$rt/out")"

  # the real file: nine classes of carat's own code for each of six roots,
  # each defined once, none above the count the design records after task 3
  # (the bump of Spinel lowered them: the group escape-rows of
  # tools/spinel_pin_test.sh holds the file to the figures at the pin)
  budget=tools/escape_budget.txt
  if [ ! -f "$budget" ]; then echo "fail: $budget does not exist"; fail=1; return; fi
  design=$(change_file design.md)
  sec=$(sed -n '/^## Closing the carat-side classes (task 3)$/,/^## [^C]/p' "$design")
  for root in bin/carat.rb test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb; do
    one=$(printf '%s\n' "$sec" | sed -n "/^### After: $(printf '%s' "$root" | sed 's#/#\\/#g')\$/,/^###* /p")
    for c in untraced-whole untraced-pins untraced-skip untraced-other never-bound synth-return skip-return abstract-return representation; do
      same "the row of $c at $root is there once" 1 "$(grep -c -x "$root $c [0-9][0-9]*" "$budget")"
      held_n=$(grep -x "$root $c [0-9][0-9]*" "$budget" | awk '{ print $3 }')
      after_n=$(printf '%s\n' "$one" | grep "^| $c | " | awk -F'|' '{ gsub(/ /, "", $5); print $5 }')
      under=0
      [ "$held_n" -le "$after_n" ] && under=1
      same "the held count of $c at $root is at most the one measured after task 3: the ratchet is only lowered" 1 "$under"
    done
  done
  same "no class of Spinel's own or of the toolchain is held" 0 "$(grep -v '^#' "$budget" | grep -c -E ' (splat|construction|no-form|declared|toolchain) ')"
  same "no row outside the six roots and the nine classes" 54 "$(grep -c -E '^[^#]' "$budget")"
  same "the counts are defined in one file" "$budget" "$(grep -l -r --exclude='*_test.sh' -E '^(bin/carat|test/runner/[a-z_0-9]+)\.rb [a-z-]+ [0-9]+$' tools Makefile test carat 2> /dev/null)"

  same "only the guard, the Makefile that refuses it, the tools tests, and the two docs that say so name ESCAPE_BUDGET" "Makefile
docs/conventions.md
docs/spinel-notes.md
tools/spinel_warnings.sh" "$(grep -l -r ESCAPE_BUDGET Makefile .github tools docs bin carat 2> /dev/null | grep -v -e '_test\.sh$' | sort)"

  # the design records the ratchet with its pin, and the roots it leaves out
  rat=$(sed -n '/^## The ratchet (task 4)$/,/^## [^T]/p' "$design")
  same "the design has the ratchet section" 1 "$(printf '%s\n' "$rat" | grep -c '^## The ratchet (task 4)$')"
  same "it names the pin once" 1 "$(printf '%s\n' "$rat" | grep -c '^Pin: Spinel d6d4a5f0\.$')"
  matches "it names the file of the held counts" 'tools/escape_budget\.txt' "$rat"
  matches "it names a root it leaves out and why" '^- `[^`]*\.rb`: .' "$rat"
  matches "it says the delivery changes no Makefile" 'changes no Makefile' "$rat"
}

# group_budget_env: ESCAPE_BUDGET turns the ratchet off, so nothing but a
# tools test may set it: the guard reads the variable only when
# CARAT_TOOLS_TEST is set (the tools test scripts that run the guard over a
# stub toolchain set both), and make refuses a run that sets it with no
# marker, as it refuses RBS_WIDEN_SCOPE.
group_budget_env() {
  held="bin/carat.rb untraced-whole 1
bin/carat.rb untraced-pins 1
bin/carat.rb untraced-skip 1
bin/carat.rb untraced-other 1
bin/carat.rb never-bound 1
bin/carat.rb synth-return 1
bin/carat.rb skip-return 1
bin/carat.rb abstract-return 1
bin/carat.rb representation 1"
  ratchet_tree
  printf '%s\n' "$held" > "$rt/tools/escape_budget.txt"

  ESCAPE_BUDGET=/dev/null ratchet_run more.log bin/carat.rb
  same "ESCAPE_BUDGET with no marker leaves the ratchet on" 1 "$(cat "$rt/status")"
  matches "the class over its held count is still named" 'the class synth-return has 2 slot' "$(cat "$rt/out")"

  ESCAPE_BUDGET=/dev/null CARAT_TOOLS_TEST=1 ratchet_run more.log bin/carat.rb
  same "ESCAPE_BUDGET with the tools-test marker names another file of rows" 0 "$(cat "$rt/status")"

  CARAT_TOOLS_TEST=1 ratchet_run more.log bin/carat.rb
  same "the marker alone changes nothing of the ratchet" 1 "$(cat "$rt/status")"

  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL ESCAPE_BUDGET=/dev/null make -n --no-print-directory dev-build 2>&1)
  st=$?
  same "make refuses ESCAPE_BUDGET with no marker" 1 "$([ "$st" -ne 0 ] && echo 1 || echo 0)"
  matches "the refusal names the variable" 'ESCAPE_BUDGET' "$out"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL ESCAPE_BUDGET=/dev/null CARAT_TOOLS_TEST=1 make -n --no-print-directory dev-build 2>&1)
  same "make takes ESCAPE_BUDGET from a tools test, with the marker" 0 "$?"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory dev-build 2>&1)
  same "make with neither variable runs" 0 "$?"

  scripts=$(grep -l '^export ESCAPE_BUDGET=' tools/*_test.sh | sort)
  marked=$(grep -l '^export CARAT_TOOLS_TEST=1' tools/*_test.sh | sort)
  same "every tools test that sets ESCAPE_BUDGET sets the marker" "$scripts" "$marked"
}

# group_deferred: what only Spinel can change is held by docs/deferred.md,
# in the list's format, with its figures per root at the pin as the design
# measured them after task 3: the entry of the slots Spinel makes and the
# signatures it refuses, a row per root, and the rows of the toolchain's
# entry, where that class already was held; no entry says anything went to
# Spinel or its maintainers.
group_deferred() {
  def=docs/deferred.md
  design=$(change_file design.md)
  head="## What only Spinel can change in the counted-apart slots of each root"
  entry=$(awk -v h="$head" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$def")
  same "the entry is there" 1 "$(printf '%s\n' "$entry" | grep -c -x -F -- "$head")"
  order=$(printf '%s\n' "$entry" | sed -n 's/^- \(From\|Source\|Heading\|Where\|Accepted when\|Entry\): .*/\1/p' | tr '\n' ',')
  same "it has the six bullets of the list's format, in order" "From,Source,Heading,Where,Accepted when,Entry," "$order"
  same "its heading bullet repeats its heading" 1 "$(printf '%s\n' "$entry" | grep -c -x -F -- "- Heading: ${head#\#\# }")"
  lacks "it holds no link and no address" 'https?:|[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]' "$entry"
  lacks "it says nothing went to Spinel or its maintainers" '(sent|filed|reported|opened|offered)[^.]*(Spinel|maintainer)' "$entry"
  matches "it names the pin" 'd6d4a5f0' "$entry"
  matches "it names the held counts it leaves to the ratchet" 'tools/escape_budget\.txt' "$entry"
  sec=$(sed -n '/^## Closing the carat-side classes (task 3)$/,/^## [^C]/p' "$design")
  for root in bin/carat.rb test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_3.rb test/runner/shard_4.rb; do
    one=$(printf '%s\n' "$sec" | sed -n "/^### After: $(printf '%s' "$root" | sed 's#/#\\/#g')\$/,/^###* /p")
    figs=
    for c in splat construction no-form synth-return abstract-return; do
      figs="$figs$(printf '%s\n' "$one" | grep "^| $c | " | awk -F'|' '{ gsub(/ /, "", $5); print $5 }') | "
    done
    same "the row of $root holds the figures of the design" 1 "$(printf '%s\n' "$entry" | grep -c -x -F -- "| d6d4a5f0 | $root | ${figs% | } |")"
    tc=$(printf '%s\n' "$one" | grep '^| toolchain | ' | awk -F'|' '{ gsub(/ /, "", $5); print $5 }')
    toolchain=$(awk '/^## The slots born in the toolchain.s bundled files$/ { on = 1; next } /^## / { on = 0 } on { print }' "$def")
    same "the toolchain's entry has a row of $root with the count of the design" 1 "$(printf '%s\n' "$toolchain" | grep -c -E "^\| d6d4a5f0[^|]* \| $root \| $tc \| ")"
  done
  # a path with a hash is no path for docs lint: the file and the method are two spans
  for m in $(source_skips); do
    same "the skip of $m that stays is named once with its reason" 1 "$(printf '%s\n' "$entry" | grep -c -F -- "- \`${m%%#*}\`, \`${m#*#}\`: ")"
  done
  same "no other skip is named" "$(source_skips | grep -c '#')" "$(printf '%s\n' "$entry" | grep -c '^- `[^`]*`, `[^`]*`: ')"
}

# group_generators: make generators-check compiles a copy of the tree with
# the five scaffolds written in, under the ratchet, against a held budget of
# its own: the real rows of tools/escape_budget.txt plus the exact slots the
# scaffolds add (per shard, never-bound 2 and synth-return 3 at the pin),
# derived when the check runs, so a lowered real row lowers the copy's, a
# scaffold that adds a slot more fails the copy's compile, and nothing turns
# the ratchet off for the copy.
group_generators() {
  gc="$here/generators_check.sh"
  budget=tools/escape_budget.txt
  design=$(change_file design.md)
  want=$(awk '/^#/ { next } NF == 3 { d = 0; if ($1 ~ /^test\/runner\/shard_[1-4]\.rb$/) { if ($2 == "never-bound") d = 2; if ($2 == "synth-return") d = 3 } print $1, $2, $3 + d }' "$budget")
  same "the budget has its 54 rows" 54 "$(printf '%s\n' "$want" | grep -c .)"
  same "the copy's budget is the real rows plus the held deltas" "$want" "$(sh "$gc" budget 2>&1)"

  mkdir -p "$work/gcroot/tools"
  printf '%s\n' '# a comment' 'bin/carat.rb never-bound 5' 'test/runner/shard_1.rb never-bound 10' 'test/runner/shard_1.rb synth-return 20' 'test/runner/shard_1.rb untraced-whole 7' > "$work/gcroot/tools/escape_budget.txt"
  same "a lowered real row lowers the copy's, and a root with no delta keeps its row" "bin/carat.rb never-bound 5
test/runner/shard_1.rb never-bound 12
test/runner/shard_1.rb synth-return 23
test/runner/shard_1.rb untraced-whole 7" "$(sh "$gc" budget "$work/gcroot" 2>&1)"

  same "the generators step writes the budget into the copy" 1 "$(grep -c -F -- '> "$copy/tools/escape_budget.txt"' "$gc")"
  same "nothing in the script turns the ratchet off" 0 "$(grep -c -E 'ESCAPE_BUDGET|CARAT_TOOLS_TEST' "$gc")"

  sec=$(sed -n '/^## The generators. copy (task 8)$/,/^## [^T]/p' "$design")
  same "the design has the section of the copy" 1 "$(printf '%s\n' "$sec" | grep -c '^## The generators. copy (task 8)$')"
  same "it names the pin once" 1 "$(printf '%s\n' "$sec" | grep -c '^Pin: Spinel d6d4a5f0\.$')"
  matches "it holds the delta of never-bound with its cause" '^\| never-bound \| 2 \| .*call' "$sec"
  matches "it holds the delta of synth-return with its cause" '^\| synth-return \| 3 \| .*activate.*deactivate.*on_action' "$sec"
  matches "it says no held count rises" 'no held count rises' "$sec"
  matches "it says the ratchet stays on for the copy" 'ratchet stays on' "$sec"
}

# group_wired: the suite CI runs, tools/tools_test.sh, runs every group of
# this script: a group named in the usage line of its header has the row
# that expects its "ok" line, so a group that proves a guard cannot be
# dropped from the suite with nothing failing.
group_wired() {
  listed=$(sed -n 's/^# groups: //p' "$here/rbs_escapes_test.sh")
  same "the usage line names the groups" 1 "$([ -n "$listed" ] && echo 1 || echo 0)"
  for g in $listed; do
    same "tools/tools_test.sh has the row of the group $g" 1 "$(grep -c -F -- "\"^ok   rbs escapes: $g\$\" sh -c 'cd \"\$1\" && sh tools/rbs_escapes_test.sh $g'" "$here/tools_test.sh")"
  done
  same "the default groups are the listed ones" "$listed" "$(sed -n 's/^groups=${\*:-\(.*\)}$/\1/p' "$here/rbs_escapes_test.sh")"
}

# group_archived: once the plan of a change and the change are both archived,
# their directories end in the same name (2026-01-01-plan-rbs-escapes and
# 2026-01-02-rbs-escapes): change_file reads the one of the change, never the
# one of its plan.
group_archived() {
  tree="$work/archived"
  mkdir -p "$tree/openspec/changes/archive/2026-01-01-plan-rbs-escapes" "$tree/openspec/changes/archive/2026-01-02-rbs-escapes"
  : > "$tree/openspec/changes/archive/2026-01-01-plan-rbs-escapes/design.md"
  : > "$tree/openspec/changes/archive/2026-01-02-rbs-escapes/design.md"
  same "change_file picks the archive of the change, not of its plan" "openspec/changes/archive/2026-01-02-rbs-escapes/design.md" "$(cd "$tree" && change_file design.md)"
}

# group_marker_words: only the scripts that compile a real root through the
# guard over a stub toolchain set CARAT_TOOLS_TEST (12 of the 53 at the
# pin), so no text of the guard, of this test, or of the design says all of
# them do, and each names the ones that do.
group_marker_words() {
  every="every tools test"
  every="$every script"
  which="tools test scripts that run the guard"
  for f in "$here/spinel_warnings.sh" "$here/rbs_escapes_test.sh" "$(change_file design.md)"; do
    same "$(basename "$f") does not say $every sets the marker" 0 "$(grep -c -F -- "$every" "$f")"
    same "$(basename "$f") says which scripts set the marker" 1 "$([ "$(grep -c -F -- "$which" "$f")" -ge 1 ] && echo 1 || echo 0)"
  done
  total=$(ls "$here"/*_test.sh | wc -l)
  marked=$(grep -l '^export CARAT_TOOLS_TEST=1' "$here"/*_test.sh | wc -l)
  same "the marker is set by some tools test scripts, not all" 1 "$([ "$marked" -lt "$total" ] && echo 1 || echo 0)"
}

# group_docs: the binding docs say what the ratchet of task 4 does, so a
# developer who meets its failure finds how to lower a row: docs/spinel-notes.md
# (its guard bullets) and docs/conventions.md (the RBS_FLAGS row and the inline
# RBS rule) name tools/escape_budget.txt, say that a compile over a held count
# fails and one under it says to lower the row, and say that only the tools
# tests may name ESCAPE_BUDGET; the bullet that lists what is never failed no
# longer lists the slots of carat's own code the ratchet holds.
group_docs() {
  notes="$here/../docs/spinel-notes.md"
  conv="$here/../docs/conventions.md"
  for f in "$notes" "$conv"; do
    name=$(basename "$f")
    same "$name names the file of held counts" 1 "$([ "$(grep -c -F 'tools/escape_budget.txt' "$f")" -ge 1 ] && echo 1 || echo 0)"
    same "$name says a compile over a held count fails" 1 "$([ "$(grep -c -E 'over (its|the) held count' "$f")" -ge 1 ] && echo 1 || echo 0)"
    same "$name says a compile under a row says to lower it" 1 "$([ "$(grep -c -E 'under (it|its row|a row).*lower|lower.*row' "$f")" -ge 1 ] && echo 1 || echo 0)"
    same "$name says only the tools tests name ESCAPE_BUDGET" 1 "$([ "$(grep -c -E 'ESCAPE_BUDGET.*(tools tests|CARAT_TOOLS_TEST)' "$f")" -ge 1 ] && echo 1 || echo 0)"
  done
  same "spinel-notes holds the per-root rows" 1 "$([ "$(grep -c -E 'held per root in .tools/escape_budget.txt' "$notes")" -ge 1 ] && echo 1 || echo 0)"
  same "spinel-notes no longer lists a synthesized node as never failed" 0 "$(grep -c -F 'the splat parameters `__condr` and `__condk`, a synthesized node, a value with no typed form' "$notes")"
  same "spinel-notes says the carat-side classes fail over their count" 1 "$([ "$(grep -c -E 'carat-side classes.*(fail|over)' "$notes")" -ge 1 ] && echo 1 || echo 0)"
}

# group_bench_compile: the benchmark program of make bench-budget compiles
# with a cold cache and the C compiler prints nothing of a pointer type
# mismatch. The typed return of AsyncTask#run left the tick of the manual
# async double with a nil receiver branch typed const char * against the
# sp_String * of the dispatch: a warning for an older C compiler, an error
# for the one CI has, which ends the compile before the budget runs.
group_bench_compile() {
  root=$(cd "$here/.." && pwd)
  toolchain=${PREFIX:-$root/tmp/.toolchain}
  out=$(cd "$root" && env PATH="$toolchain/bin:$PATH" SPINEL_CACHE_DIR="$work/bench-cache" spinel bench/keys.rb -O 0 --incremental -o "$work/bench-keys" 2>&1)
  st=$?
  same "the benchmark program compiles with a cold cache" 0 "$st"
  lacks "the C compiler prints no pointer type mismatch" 'pointer type mismatch' "$out"
}

# group_pr_text: the pull request text of the change (pr.md) is kept with the
# tasks: its Testing section names the range of tasks 1.1 to the last task of
# tasks.md, and its Changes section names the typed present of the tick of
# the manual async double that task 11.1 added.
group_pr_text() {
  pr=$(change_file pr.md)
  tasks=$(change_file tasks.md)
  last=$(sed -n 's/^- \[.\] \([0-9][0-9]*\.[0-9][0-9]*\) .*/\1/p' "$tasks" | sort -t. -k1,1n -k2,2n | tail -n 1)
  same "tasks.md holds a last task" 1 "$([ -n "$last" ] && echo 1 || echo 0)"
  same "the Testing section names the range of tasks 1.1 to $last" 1 "$([ "$(grep -c -F -- "of tasks 1.1 to $last," "$pr")" -ge 1 ] && echo 1 || echo 0)"
  same "the Changes section names the manual async double" 1 "$([ "$(grep -c -F -- 'carat/doubles/manual_async.rb' "$pr")" -ge 1 ] && echo 1 || echo 0)"
}

# group_pr_review_count: the Testing section of the pull request text names
# the review tasks of tasks.md by their count, the lines marked [review], and
# no longer says how many rounds or findings there were, a figure that went
# stale each time a round added a task.
group_pr_review_count() {
  pr=$(change_file pr.md)
  tasks=$(change_file tasks.md)
  n=$(grep -c -E '^- \[.\] [0-9]+\.[0-9]+ .*\[review\]' "$tasks")
  same "tasks.md holds review tasks" 1 "$([ "$n" -ge 1 ] && echo 1 || echo 0)"
  same "the Testing section names the $n review tasks of tasks.md" 1 "$([ "$(grep -c -F -- "closed by the $n review tasks" "$pr")" -ge 1 ] && echo 1 || echo 0)"
  lacks "the Testing section counts no round or finding" 'in [a-z]+ rounds|raised [a-z0-9]+ findings' "$(cat "$pr")"
}

groups=${*:-classes table closed ratchet budget_env deferred generators wired archived marker_words docs bench_compile pr_text pr_review_count}
for g in $groups; do
  case $g in
    classes) group_classes ;;
    table) group_table ;;
    closed) group_closed ;;
    ratchet) group_ratchet ;;
    budget_env) group_budget_env ;;
    deferred) group_deferred ;;
    generators) group_generators ;;
    wired) group_wired ;;
    archived) group_archived ;;
    marker_words) group_marker_words ;;
    docs) group_docs ;;
    bench_compile) group_bench_compile ;;
    pr_text) group_pr_text ;;
    pr_review_count) group_pr_review_count ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs escapes: $groups"; fi
exit "$fail"
