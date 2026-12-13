#!/bin/sh
# Tests the reasons on untyped of tools/untyped_reasons.sh: an untyped in a
# signature under carat/ carries a short reason after the signature, as
# ` # genuinely mixed`, which Spinel reads as the same signature; the number
# of reasoned untyped is held in one place, UNTYPED_REASONS of test/lint.rb,
# and the tree may not have more; the sweep that gave every untyped its
# reason; and the documents that say the rule and where the count lives.
# Usage: sh tools/untyped_reasons_test.sh [GROUP...]   with no group, every group runs;
# groups: count sweep docs recorded figure wired
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/untyped_reasons.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-untyped-test.XXXXXX")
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

# tree: a tree of two files under $work/tree, in the shapes of the signatures
# of carat/: three reasoned untyped (a signature line, a trailing attribute
# type, a pin), one bare one, typed signatures, a prose comment and a line of
# code that name the word, and a name that only holds it.
tree() {
  mkdir -p "$work/tree/sub"
  cat > "$work/tree/a.rb" <<'RB'
class A
  # @rbs @items: Array[untyped] # a list of program objects
  # @rbs @name: String

  #: (untyped) -> Integer # JSON values are mixed
  def a(value)
    1
  end

  #: (String) -> Integer
  def b(text)
    2
  end

  #: (String) -> untyped
  def c(text)
    text
  end

  attr_reader :value #: untyped # a JSON value
  attr_reader :name #: String

  # The value stays untyped here.
  #: (untypedness) -> Integer
  def d(x)
    x = value.is_a?(untyped)
  end
end
RB
  cat > "$work/tree/sub/b.rb" <<'RB'
class B
  # @rbs edits: Array[untyped] # the plugin API's edit list
  # @rbs return: Integer
  def e(edits)
    3
  end
end
RB
}

# group_count: the script counts the reasoned untyped of a tree, names the
# bare ones, and fails when the tree has more than the count it is given or
# holds a bare one; the count is held in one place and the tree does not
# exceed it.
group_count() {
  tree
  same "the reasoned untyped of the tree" "4" "$(sh "$script" count "$work/tree")"
  same "the bare untyped of the tree" "$work/tree/a.rb:15: #: (String) -> untyped" "$(sh "$script" bare "$work/tree" 2>&1 | head -1)"
  sh "$script" bare "$work/tree" > /dev/null 2>&1
  same "a bare untyped fails bare" 1 "$?"

  # The tree without its bare line: only reasoned ones remain.
  grep -v '(String) -> untyped' "$work/tree/a.rb" > "$work/tree/a.new" && mv "$work/tree/a.new" "$work/tree/a.rb"
  same "a tree of reasons has no bare untyped" "" "$(sh "$script" bare "$work/tree" 2>&1)"
  sh "$script" bare "$work/tree" > /dev/null 2>&1
  same "no bare untyped passes bare" 0 "$?"

  # Rows are [limit, status, text]: a row one above the count fails, the
  # count itself passes, one below the tree passes with a note to lower it.
  out=$(sh "$script" check 4 "$work/tree" 2>&1)
  same "the count itself passes" 0 "$?"
  same "the count itself says nothing" "" "$out"
  out=$(sh "$script" check 3 "$work/tree" 2>&1)
  same "a count one below the tree fails" 1 "$?"
  same "it names both numbers" "the tree has 4 reasoned untyped, more than the 3 held" "$out"
  out=$(sh "$script" check 5 "$work/tree" 2>&1)
  same "a count above the tree passes" 0 "$?"
  same "it says to lower the count" "the tree has 4 reasoned untyped, fewer than the 5 held: lower UNTYPED_REASONS" "$out"

  # a bare untyped fails check whatever the limit
  tree
  out=$(sh "$script" check 99 "$work/tree" 2>&1)
  same "a bare untyped fails check" 1 "$?"
  same "it names the line" "$work/tree/a.rb:15: #: (String) -> untyped" "$(printf '%s\n' "$out" | head -1)"

  # The count lint holds is one definition, a number.
  same "UNTYPED_REASONS is defined once" 1 "$(grep -c '^  UNTYPED_REASONS = [0-9][0-9]*$' test/lint.rb)"
  held=$(sh "$script" held)
  same "the held count is a number" "" "$(printf '%s' "$held" | tr -d '0-9')"
  same "the held count is not empty" 1 "$([ -n "$held" ] && echo 1 || echo 0)"
  # No other file under test/ or tools/ holds a count of its own.
  same "no other file holds the count" 0 "$(grep -l '^ *UNTYPED_REASONS = ' test/*.rb test/runner/*.rb tools/*.sh 2>/dev/null | grep -vc '^test/lint.rb$')"
  # The tree does not exceed it.
  count=$(sh "$script" count carat)
  same "the carat tree does not exceed the held count" 1 "$([ -n "$held" ] && [ -n "$count" ] && [ "$count" -le "$held" ] && echo 1 || echo 0)"
}

# group_sweep: the sweep that gave every untyped signature under carat/ its
# reason: no untyped is bare, the tree holds the count lint holds, and lint
# applies the rule to the tree.
group_sweep() {
  held=$(sh "$script" held)
  same "no untyped signature under carat/ is bare" 0 "$(sh "$script" bare carat 2>&1 | wc -l | tr -d ' ')"
  sh "$script" bare carat > /dev/null 2>&1
  same "bare passes on carat/" 0 "$?"
  same "the held count is the tree's count" "$held" "$(sh "$script" count carat)"
  same "check passes on carat/" 0 "$(sh "$script" check "$held" carat > /dev/null 2>&1; echo $?)"
  same "lint applies the rule to every line of the tree" 1 "$([ "$(grep -c 'untyped_reason_problem(' test/lint.rb)" -ge 2 ] && echo 1 || echo 0)"
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# group_docs: docs/conventions.md and docs/spinel-notes.md say the rule (an
# untyped in a signature under carat/ ends its line with ` # reason`, which
# Spinel reads as the same signature) and where the count lives
# (UNTYPED_REASONS of test/lint.rb, checked by lint, tools/untyped_reasons.sh
# its quick form), and the design records the form and why it was chosen.
group_docs() {
  conv=$(grep -n 'reason' docs/conventions.md | grep 'untyped' | grep -c 'UNTYPED_REASONS')
  same "conventions say the rule and the count in one place" 1 "$conv"
  same "conventions name the form" 1 "$(grep -c 'untyped.* # .*reason\|# reason' docs/conventions.md | awk '{print ($1 > 0)}')"
  same "conventions name the quick check" 1 "$(grep -c 'tools/untyped_reasons.sh' docs/conventions.md | awk '{print ($1 > 0)}')"
  same "conventions say the count only goes down" 1 "$(grep 'UNTYPED_REASONS' docs/conventions.md | grep -c 'only goes down')"
  same "the notes say the rule and the count" 1 "$(grep 'reason' docs/spinel-notes.md | grep 'untyped' | grep -c 'UNTYPED_REASONS')"
  same "the notes say Spinel reads the same signature" 1 "$(grep 'UNTYPED_REASONS' docs/spinel-notes.md | grep -c 'same signature')"
  same "the notes point to the quick check" 1 "$(grep -c 'tools/untyped_reasons.sh' docs/spinel-notes.md | awk '{print ($1 > 0)}')"
  design=${UNTYPED_DESIGN:-$(change_file design.md)}
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  same "the design has the section" 1 "$(grep -c '^## The reasons on untyped$' "$design")"
  sec=$(sed -n '/^## The reasons on untyped$/,/^## /p' "$design")
  same "it records the form the reason takes" 1 "$(printf '%s\n' "$sec" | grep -c '^- Form: ')"
  same "it records the forms Spinel refused" 1 "$(printf '%s\n' "$sec" | grep -c 'inline RBS syntax error')"
  same "the sweep's recorded count is a ceiling of the tree's, which only goes down" 0 "$(sh "$script" recorded "$design" carat > /dev/null 2>&1; echo $?)"
  same "it records the rules that read a signature" 1 "$(printf '%s\n' "$sec" | grep -c '^- Readers: ')"
}

# group_recorded: the count a design records for its sweep is a ceiling of
# the tree's: the script reads it from the section "The reasons on untyped"
# and refuses one below the tree's count, which the tree's four would be at
# three, and a design that records none.
group_recorded() {
  tree
  mkdir -p "$work/design"
  printf '## The reasons on untyped\n\n- Sweep: 9 reasoned untyped under `carat/`.\n\n## Next\n\n- 2 reasoned untyped elsewhere.\n' > "$work/design/high.md"
  printf '## The reasons on untyped\n\n- Sweep: 4 reasoned untyped under `carat/`.\n' > "$work/design/equal.md"
  printf '## The reasons on untyped\n\n- Sweep: 3 reasoned untyped under `carat/`.\n' > "$work/design/low.md"
  printf '## The reasons on untyped\n\n- Sweep: all of them reasoned.\n' > "$work/design/none.md"
  printf '## Other\n\n- Sweep: 9 reasoned untyped under `carat/`.\n' > "$work/design/outside.md"
  out=$(sh "$script" recorded "$work/design/high.md" "$work/tree" 2>&1)
  same "a recorded count above the tree's passes" 0 "$?"
  same "it says nothing" "" "$out"
  out=$(sh "$script" recorded "$work/design/equal.md" "$work/tree" 2>&1)
  same "the recorded count itself passes" 0 "$?"
  out=$(sh "$script" recorded "$work/design/low.md" "$work/tree" 2>&1)
  same "a recorded count below the tree's fails" 1 "$?"
  same "it names both numbers" "the design records 3 reasoned untyped, fewer than the 4 of the tree" "$out"
  out=$(sh "$script" recorded "$work/design/none.md" "$work/tree" 2>&1)
  same "a design recording no count fails" 1 "$?"
  same "it says so" "the design records no count of reasoned untyped" "$out"
  out=$(sh "$script" recorded "$work/design/outside.md" "$work/tree" 2>&1)
  same "a count outside the section is not read" 1 "$?"
  design=$(change_file design.md)
  same "the design of rbs-foundations passes against carat/" 0 "$(sh "$script" recorded "$design" carat > /dev/null 2>&1; echo $?)"
}

# group_figure: the docs group reads the figure the design recorded, it does
# not hold one of its own: on a copy of the design that records one less than
# the held count the docs group fails, and on copies that record the held
# count and one more it passes.
group_figure() {
  held=$(sh "$script" held)
  src=$(change_file design.md)
  if [ ! -f "$src" ]; then echo "fail: $src does not exist"; fail=1; return; fi
  for delta in -1 0 1; do
    n=$((held + delta))
    sed "s/Sweep: [0-9][0-9]* reasoned untyped/Sweep: $n reasoned untyped/" "$src" > "$work/design.$n.md"
    UNTYPED_DESIGN="$work/design.$n.md" sh "$0" docs > /dev/null 2>&1
    got=$?
    want=0
    [ "$delta" -lt 0 ] && want=1
    same "the docs group on a design that records $n, the held count being $held" "$want" "$got"
  done
}

# dispatched: the groups of this script's final case statement.
dispatched() {
  sed -n 's/^    \([a-z][a-z-]*\)) group_[a-z_]* ;;$/\1/p' "$here/untyped_reasons_test.sh"
}

# group_wired: each group of this script has a case of tools/tools_test.sh
# that runs it from the root, which make tools-test and CI run.
group_wired() {
  for g in $(dispatched); do
    same "tools/tools_test.sh runs untyped_reasons_test.sh $g" 1 "$(grep -c -F -e "sh tools/untyped_reasons_test.sh $g' _" tools/tools_test.sh)"
  done
}

groups=${*:-count sweep docs recorded figure wired}
for g in $groups; do
  case $g in
    count) group_count ;;
    sweep) group_sweep ;;
    docs) group_docs ;;
    recorded) group_recorded ;;
    figure) group_figure ;;
    wired) group_wired ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   untyped reasons: $groups"; fi
exit "$fail"
