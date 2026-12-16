#!/bin/sh
# Tests the architecture-and-map sprint's documents and the checks that hold
# them: what tools/docs_lint.sh refuses of a reference to docs/architecture.md,
# which paths tools/rules.sh and tools/workflow.sh treat as documentation, and
# what the documents say.
# Usage: sh tools/architecture_map_test.sh [GROUP...]   with no group, every group runs;
# groups: refs, stages, moved, rules, tree-refs, new-groups, new-uses, generator-text, conventions,
# concurrency-tags, refs-fence, change-notes, cruby-scope, queue-groups, thread-kinds,
# deferred-tests, guard-group, agent-wording
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
# the groups that read the tree read this repository, whatever the caller's directory
cd "$here/.." || exit 2
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-architecture-map.XXXXXX")
trap 'rm -rf "$work"' EXIT

# tree NAME: a tree of the documents docs_lint.sh reads, all passing, whose
# docs/architecture.md holds the headings Ports and Use cases; prints its path.
tree() {
  d="$work/$1"
  rm -rf "$d"
  mkdir -p "$d/docs" "$d/tools"
  printf '# Rules\n' > "$d/CLAUDE.md"
  echo "# readme" > "$d/README.md"
  echo "# design" > "$d/docs/design.md"
  printf '# Carat architecture\n\n## Ports\n\nThe table.\n\n## Use cases\n\nOne call each.\n' > "$d/docs/architecture.md"
  echo "$d"
}

# lints DIR: docs_lint.sh on the tree, its output.
lints() {
  (cd "$1" && sh "$here/docs_lint.sh" . 2>&1)
}

# refuses NAME TEXT WORDS: a document of the tree holding TEXT makes the
# refs check fail with WORDS in its output.
refuses() {
  d=$(tree "$1")
  printf '# Notes\n\n%s\n' "$2" > "$d/docs/notes.md"
  out=$(lints "$d")
  case $out in
    *"FAIL refs: "*"$3"*) ;;
    *) echo "fail: docs_lint does not refuse $1 with: $3"; printf '%s\n' "$out" | sed 's/^/  | /'; fail=1 ;;
  esac
}

# accepts NAME TEXT: the same, and the refs check passes.
accepts() {
  d=$(tree "$1")
  printf '# Notes\n\n%s\n' "$2" > "$d/docs/notes.md"
  out=$(lints "$d")
  case $out in
    *"ok   refs: "*) ;;
    *) echo "fail: docs_lint does not accept $1"; printf '%s\n' "$out" | sed 's/^/  | /'; fail=1 ;;
  esac
}

# group_refs: tools/docs_lint.sh checks every reference to docs/architecture.md:
# a numbered section reference is refused (a section that moves breaks it),
# and a heading-name reference, a backticked docs/architecture.md, a comma,
# and a capitalized name, must start with a heading of the file as written.
group_refs() {
  accepts "heading" 'Rules: (`docs/architecture.md`, Ports) and `docs/architecture.md`, Use cases.'
  accepts "no-reference" 'A section 3 of another file and the architecture in general.'
  refuses "numbered" 'See `docs/architecture.md` section 6 for the port table.' "docs/notes.md:3:"
  refuses "numbered-plural" 'Rules: `docs/architecture.md` sections 2.1 and 6.' "docs/notes.md:3:"
  refuses "numbered-after" 'Read section 4.2 of `docs/architecture.md` first.' "docs/notes.md:3:"
  refuses "unresolved" 'See (`docs/architecture.md`, Nonexistent heading) for it.' "docs/notes.md:3:"
  d=$(tree "self")
  printf '# Carat architecture\n\n## Ports\n\nThe table (section 7).\n' > "$d/docs/architecture.md"
  out=$(lints "$d")
  case $out in
    *"FAIL refs: "*"docs/architecture.md:5:"*) ;;
    *) echo "fail: docs_lint does not refuse a numbered section reference inside docs/architecture.md"; fail=1 ;;
  esac
}

# group_stages: docs/architecture.md is a document the lint test and the tools
# tests read, so a change touching only it is no documentation-only change:
# documentation() of tools/rules.sh answers false for it, TOOLS_RE matches it,
# and tools/workflow.sh stages prints the build and every fast stage for a diff
# of it alone, test-run, which runs the lint test, among them.
group_stages() {
  if (. "$here/rules.sh"; documentation docs/architecture.md); then
    echo "fail: documentation() of tools/rules.sh says docs/architecture.md is documentation no test reads"
    fail=1
  fi
  if ! (. "$here/rules.sh"; documentation docs/notes.md); then
    echo "fail: documentation() of tools/rules.sh no longer says docs/notes.md is documentation"
    fail=1
  fi
  if ! (. "$here/rules.sh"; printf '%s\n' docs/architecture.md | grep -q -E "$TOOLS_RE"); then
    echo "fail: TOOLS_RE of tools/rules.sh does not match docs/architecture.md"
    fail=1
  fi
  d="$work/stages"
  rm -rf "$d"
  mkdir -p "$d/docs"
  (
    cd "$d" || exit 1
    git -c init.defaultBranch=main init -q
    echo base > README
    git add -A
    git -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m "chore: base"
    git tag base
    echo x > docs/architecture.md
    git add -A
    git -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m "chore: touch the architecture"
    BASE=base sh "$here/workflow.sh" stages
  ) > "$work/stages.out" 2>&1
  case $(cat "$work/stages.out") in
    "build docs-lint dev-build test-build test-run "*) ;;
    *) echo "fail: stages for a diff of docs/architecture.md alone prints: $(cat "$work/stages.out")"; fail=1 ;;
  esac
}

# has_phrases FILE LABEL: each phrase read from standard input is in FILE,
# word for word; a missing one is reported under LABEL.
has_phrases() {
  while IFS= read -r phrase; do
    if ! grep -q -F -e "$phrase" "$1" 2> /dev/null; then
      echo "fail: $1 does not hold ($2): $phrase"
      fail=1
    fi
  done
}

# group_moved: the testing section of docs/architecture.md is in
# docs/conventions.md under its own heading, and the Spinel pin facts of its
# runtime section (the compiler, the toolchain location) are in
# docs/spinel-notes.md, Toolchain; docs/architecture.md holds neither.
group_moved() {
  if grep -q -E '^#+ .*[Tt]esting' docs/architecture.md 2> /dev/null; then
    echo "fail: docs/architecture.md still has a testing heading"
    fail=1
  fi
  if ! grep -q -E '^## Testing$' docs/conventions.md 2> /dev/null; then
    echo "fail: docs/conventions.md has no Testing heading"
    fail=1
  fi
  has_phrases docs/conventions.md testing << 'PHRASES'
`test/runner/run_all.rb` requires every shard, the whole runner in one program
`make test-one T=test/NAME.rb` runs one test from the runner when its shard is up to date for every file the test loads
`spinel -O 0` and, for the runner and a single test, `--incremental`
`carat/testing.rb` is Carat's assertion harness
It is about one hundred lines, uses no reflection, and is the only test dependency.
so a new failure shows up as a diff with the failing table row in it.
(cursor moves, scrolling, typing, word motion, line edits, undo, and redo on 100,000 lines
the explorer open, the dot command beside the commands it repeats, a thousand single-line edits, grep over 150,000 lines, and the reading view's row ruler down a generated Markdown file
The test doubles are not in the production require graph
`test/adapters_assembly.rb` is the shared-instance guard
The analysis budget fails when Spinel's analysis of a compile root needs more than 1 re-narrowing round
`make diagnose` runs `spinel-doctor`
Continuous integration is two workflows.
PHRASES
  has_phrases docs/spinel-notes.md toolchain << 'PHRASES'
- Compiler: Spinel parses Ruby with Prism, infers types across the whole program, emits C, and calls the system C compiler
The project pins one exact Spinel commit in the Makefile
`make toolchain` fetches the pinned commit into `tmp/.spinel`
`SPINEL_SRC` and `PREFIX` override them
`make toolchain-clean`
A clone needs a C compiler, `make`, `git`, and `curl`.
PHRASES
  for gone in 'Toolchain location' 'one exact Spinel commit' 'tmp/.toolchain' 'toolchain-clean' 'It is about one hundred lines' 'test/runner/run_all.rb' 'make test-one T=test/NAME.rb' 'SPINEL_CACHE_DIR' 'make bench-budget'; do
    if grep -q -F -e "$gone" docs/architecture.md 2> /dev/null; then
      echo "fail: docs/architecture.md still holds moved text: $gone"
      fail=1
    fi
  done
}

# arch_section NAME: the lines of docs/architecture.md under the second-level
# heading "## NAME", up to the next second-level heading.
arch_section() {
  awk -v h="## $1" '$0 == h { on = 1; next } /^## / { on = 0 } on' docs/architecture.md 2> /dev/null
}

# rule_phrases NAME: each phrase read from standard input is in the section.
rule_phrases() {
  text=$(arch_section "$1")
  if [ -z "$text" ]; then
    echo "fail: docs/architecture.md holds no section $1"
    fail=1
    return
  fi
  while IFS= read -r phrase; do
    case $text in
      *"$phrase"*) ;;
      *) echo "fail: docs/architecture.md, $1, does not say: $phrase"; fail=1 ;;
    esac
  done
}

# group_rules: the layer sections of docs/architecture.md (Layers, Entities,
# Edit path, Syntax path, Use cases, Ports, Adapters, Drivers, Plugins) give
# each layer's concept and its hard rules and no class description: every
# bullet is a rule that starts with its tag, "lint-checked:" for a rule a
# test or a gate fails on, "review:" for one the reviewer holds; no section
# has a subsection; the rules the sprint keeps are there.
group_rules() {
  for name in "Layers" "Entities" "Edit path" "Syntax path" "Use cases" "Ports" "Adapters" "Drivers" "Plugins"; do
    text=$(arch_section "$name")
    if [ -z "$text" ]; then
      echo "fail: docs/architecture.md holds no section $name"
      fail=1
      continue
    fi
    untagged=$(printf '%s\n' "$text" | grep -E '^- ' | grep -v -E '^- (lint-checked|review): ' | head -1)
    if [ -n "$untagged" ]; then
      echo "fail: docs/architecture.md, $name, has a bullet with no lint-checked or review tag: $(printf '%s' "$untagged" | cut -c1-60)"
      fail=1
    fi
    if ! printf '%s\n' "$text" | grep -q -E '^- (lint-checked|review): '; then
      echo "fail: docs/architecture.md, $name, holds no tagged rule"
      fail=1
    fi
  done
  if awk '/^## (Layers|Entities|Edit path|Syntax path|Use cases|Ports|Adapters|Drivers|Plugins)$/ { on = 1; next } /^## / { on = 0 } on && /^### /' docs/architecture.md 2> /dev/null | grep -q .; then
    echo "fail: a layer section of docs/architecture.md has a subsection"
    fail=1
  fi
  rule_phrases "Layers" << 'PHRASES'
`Carat::Domain`
`Carat::Ports`
`Carat::UseCases`
`Carat::Adapters`
`Carat::Drivers`
`Carat::Doubles`
`Carat::Plugins::<Name>`
- lint-checked: a file requires only files of its own rank or a lower one.
- lint-checked: a line of code names only layers of its own rank or a lower one
- lint-checked: the doubles and the drivers never name each other.
- lint-checked: the test doubles are not in the production require graph
- review: plain values cross a boundary
- review: waiting work starts only through the async port
PHRASES
  rule_phrases "Entities" << 'PHRASES'
- review: entities do no I/O
- review: one owner per piece of state
PHRASES
  rule_phrases "Edit path" << 'PHRASES'
- lint-checked: only `Buffer` changes its line array
five primitives
one private splice
transactions
- review: undo and redo replay
PHRASES
  rule_phrases "Syntax path" << 'PHRASES'
Highlighting follows the edit path instead of rescanning.
end state
- review: only the rows a window shows
PHRASES
  rule_phrases "Use cases" << 'PHRASES'
- lint-checked: a use case has one public method, `call`
`private_constant`
required keyword arguments
- lint-checked: a concern holds behavior only
- review: input ports live in `use_cases/`
`use_cases/plugins/`
PHRASES
  rule_phrases "Ports" << 'PHRASES'
- lint-checked: the table below names every method of every port
| Port | Methods | Driver | Test double |
- review: three bases answer a failure value
PHRASES
  rule_phrases "Adapters" << 'PHRASES'
- review: presenters read the editor state only
- review: gateways give use cases plain values
PHRASES
  rule_phrases "Drivers" << 'PHRASES'
- review: drivers are the only place that names a concrete terminal
`bin/carat.rb`
PHRASES
  rule_phrases "Plugins" << 'PHRASES'
- lint-checked: a compiled plugin requires only `carat/plugin_api.rb` and files of its own directory
`registry.rb`
`Ports::`
- review: the editor starts, edits, saves, and quits with every plugin disabled
- review: a plugin that raises is disabled
PHRASES
}

# group_tree_refs: no document, test, tool, or agent file of the repository
# names a section of docs/architecture.md by number, and every reference that
# names a heading resolves to one: docs_lint.sh's refs check passes on the
# tree, and a search of the files it does not read (the agents, the tests, the
# tools, the OpenSpec configuration) finds no numbered reference.
group_tree_refs() {
  out=$(sh "$here/docs_lint.sh" . 2>&1)
  case $out in
    *"ok   refs: "*) ;;
    *) echo "fail: docs_lint.sh refs fails on the tree"; printf '%s\n' "$out" | grep -A8 'FAIL refs' | cut -c1-160 | sed 's/^/  | /'; fail=1 ;;
  esac
  hits=$(grep -n -E -e 'architecture([.]md)?`?[:,]? +sections? +[0-9]' -e 'sections? +[0-9][0-9.]*[^`]* (of|in) `?docs/architecture' -e 'architecture sections? [0-9]' \
    .claude/agents/*.md openspec/config.yaml README.md CLAUDE.md test/*.rb tools/*.sh Makefile 2> /dev/null |
    grep -v -e '^tools/architecture_map_test.sh:' -e '^tools/docs_lint.sh:' -e '^tools/tools_test.sh:' || true)
  if [ -n "$hits" ]; then
    echo "fail: a numbered reference to docs/architecture.md outside the documents:"
    printf '%s\n' "$hits" | cut -c1-160 | sed 's/^/  | /'
    fail=1
  fi
}

# kit NAME: a copy of the files tools/new.sh writes into, from this
# repository's tree; prints its path.
kit() {
  d="$work/$1"
  rm -rf "$d"
  mkdir -p "$d"
  tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md docs/actions.md docs/compatibility.md \
    test/runner test/lint.rb config/plugins.caratrc config/default.caratrc carat/testing.rb tools/load_budget.txt | (cd "$d" && tar -xf -)
  echo "$d"
}

# generate DIR ARGS...: tools/new.sh on the copy DIR, its output.
generate() {
  d=$1
  shift
  NEW_ROOT="$d" sh "$here/new.sh" "$@" 2>&1
}

# placed DIR PATH: the group heading and the line after the entry of PATH in
# the map of DIR, as "HEADING|NEXT", NEXT the line that follows the entry.
placed() {
  awk -v path="$2" '/^#+ / { g = $0 }
    taken == 0 && hit == 1 { next_line = $0; taken = 1 }
    index($0, "- `" path "`") == 1 { hit = 1; heading = g }
    END { print heading "|" next_line }' "$1/docs/codebase-map.md"
}

# group_new_groups: tools/new.sh takes the name of a context group of the map
# where it took the number of an area: the entry lands after the last entry
# of that group, a number or an unknown name is refused with nothing written,
# the action and ex command generators default to the groups of their
# handlers, and a plugin with no group named gets a group of its own in the
# Plugins layer with a boundary and a Uses: line.
group_new_groups() {
  d=$(kit use)
  out=$(generate "$d" use-case scroll_view "Windows tabs and buffers" windows)
  case $out in
    *"wrote carat/use_cases/windows/scroll_view.rb"*"Windows tabs and buffers"*) ;;
    *) echo "fail: new.sh use-case does not name the group it wrote to: $out"; fail=1 ;;
  esac
  got=$(placed "$d" carat/use_cases/windows/scroll_view.rb)
  case $got in
    "### Windows tabs and buffers|") ;;
    *) echo "fail: the use case entry is not the last of its group: $got"; fail=1 ;;
  esac
  if ! grep -q -x -F -e '- `carat/use_cases/windows/scroll_view.rb`: `ScrollView`' "$d/docs/codebase-map.md"; then
    echo "fail: the use case entry lists its class name only"
    fail=1
  fi
  before=$(cat "$d/carat.rb" "$d/docs/codebase-map.md" | cksum)
  out=$(generate "$d" use-case scroll_more 11)
  case $out in
    *"has no group 11"*) ;;
    *) echo "fail: new.sh does not refuse a section number as a group: $out"; fail=1 ;;
  esac
  out=$(generate "$d" use-case scroll_more "No such group")
  case $out in
    *"has no group No such group"*) ;;
    *) echo "fail: new.sh does not refuse an unknown group: $out"; fail=1 ;;
  esac
  if [ -e "$d/carat/use_cases/scroll_more.rb" ] || [ "$(cat "$d/carat.rb" "$d/docs/codebase-map.md" | cksum)" != "$before" ]; then
    echo "fail: a refused group wrote something"
    fail=1
  fi
  d=$(kit action)
  generate "$d" action wiggle wiggle.now > /dev/null
  got=$(placed "$d" carat/use_cases/actions/wiggle_handler.rb)
  case $got in
    "### Dispatch and key handling|") ;;
    *) echo "fail: the action handler does not default to its group: $got"; fail=1 ;;
  esac
  d=$(kit ex)
  generate "$d" ex-command sort 'sor[t]' > /dev/null
  got=$(placed "$d" carat/use_cases/ex/sort_command_handler.rb)
  case $got in
    "### Ex commands and files|") ;;
    *) echo "fail: the ex handler does not default to its group: $got"; fail=1 ;;
  esac
  d=$(kit test)
  generate "$d" test domain_widget "Window tests" > /dev/null
  got=$(placed "$d" test/domain_widget.rb)
  case $got in
    "### Window tests|") ;;
    *) echo "fail: the test entry is not in its group: $got"; fail=1 ;;
  esac
  d=$(kit plugin)
  generate "$d" plugin greeter > /dev/null
  got=$(placed "$d" carat/plugins/greeter/plugin.rb)
  case $got in
    "### Greeter plugin|") ;;
    *) echo "fail: a plugin with no group is not in a group of its own: $got"; fail=1 ;;
  esac
  group=$(awk '/^### Greeter plugin$/ { on = 1; next } on && /^#/ { exit } on' "$d/docs/codebase-map.md")
  for line in 'Belongs: ' 'Stays out: ' 'Uses: Plugin contract' 'Rules: '; do
    case $group in
      *"$line"*) ;;
      *) echo "fail: the new plugin group has no $line line"; fail=1 ;;
    esac
  done
  if ! awk '/^## Plugins$/ { on = 1; next } on && /^## / { exit } on && /^### Greeter plugin$/ { found = 1 } END { exit !found }' "$d/docs/codebase-map.md"; then
    echo "fail: the new plugin group is not in the Plugins layer"
    fail=1
  fi
  generate "$d" plugin helper "Hello plugin" > /dev/null
  got=$(placed "$d" carat/plugins/helper/plugin.rb)
  case $got in
    "### Hello plugin|") ;;
    *) echo "fail: a plugin named into a group is not in it: $got"; fail=1 ;;
  esac
}

# entry_uses DIR: the "Uses:" text of the Entry points group in the map of
# DIR, whose files the generated plugin registry requires.
entry_uses() {
  awk '$0 == "### Entry points" { on = 1; next } on && /^#/ { exit } on && /^Uses: / { sub(/^Uses: /, ""); print; exit }' "$1/docs/codebase-map.md"
}

# group_new_uses: make new-plugin regenerates the plugin registry, which
# requires the new plugin, so the Entry points group must name the plugin's
# group in its "Uses:" line, in sorted order, whether the group is new or
# named, or lint refuses the tree the generator leaves.
group_new_uses() {
  d=$(kit plugin-uses)
  generate "$d" plugin greeter > /dev/null
  uses=$(entry_uses "$d")
  case ", $uses," in
    *", Greeter plugin,"*) ;;
    *) echo "fail: a plugin with no group leaves Entry points not naming its group"; fail=1 ;;
  esac
  if ! printf '%s\n' "$uses" | sed 's/, /\
/g' | LC_ALL=C sort -c 2> /dev/null; then
    echo "fail: the Uses: line of Entry points is not in sorted order after a plugin"
    fail=1
  fi
  d=$(kit plugin-uses-named)
  generate "$d" plugin helper "Hello plugin" > /dev/null
  case ", $(entry_uses "$d")," in
    *", Hello plugin,"*) ;;
    *) echo "fail: a plugin named into a group leaves Entry points not naming it"; fail=1 ;;
  esac
}

# group_concurrency_tags: the rule that Thread.new appears only in drivers
# and Fiber.new only in the fiber runner is checked by lint, so it is tagged
# lint-checked, in Drivers, and the Concurrency section keeps no review
# bullet that carries it; one editor thread stays a review rule.
group_concurrency_tags() {
  if arch_section "Concurrency" | grep -E '^- review: ' | grep -q -E 'Thread[.]new|Fiber[.]new'; then
    echo "fail: docs/architecture.md, Concurrency, tags the Thread.new and Fiber.new rule review"
    fail=1
  fi
  if ! arch_section "Concurrency" | grep -q -x -F -e '- review: there is one editor thread.'; then
    echo "fail: docs/architecture.md, Concurrency, does not keep the review rule of one editor thread"
    fail=1
  fi
  if ! arch_section "Drivers" | grep -q -F -e '- lint-checked: `Thread.new` appears only in drivers and `Fiber.new` only in the fiber runner'; then
    echo "fail: docs/architecture.md, Drivers, does not tag the Thread.new and Fiber.new rule lint-checked"
    fail=1
  fi
}

# group_refs_fence: reference_faults of tools/docs_lint.sh reads every line,
# a fenced block included, so a numbered reference in a fence is refused as
# one outside; it keeps no flag of the fence that no rule reads.
group_refs_fence() {
  d=$(tree "fence")
  printf '# Notes\n\n```\nSee section 6 of `docs/architecture.md`.\n```\n' > "$d/docs/notes.md"
  out=$(lints "$d")
  case $out in
    *"FAIL refs: "*"docs/notes.md:4:"*) ;;
    *) echo "fail: docs_lint does not refuse a numbered reference inside a fenced block"; fail=1 ;;
  esac
  if awk '/^reference_faults\(\) \{/ { on = 1 } on && /^\}/ { exit } on' "$here/docs_lint.sh" | grep -q 'inline'; then
    echo "fail: reference_faults of tools/docs_lint.sh sets a code-fence flag no rule reads"
    fail=1
  fi
}

# group_change_notes: the change's design.md names the one production edit
# of a docs-and-tools change, ListTree#listing in carat/use_cases/files/
# list_tree.rb, and the analysis budget check that justifies it; the file is
# read from the change or, once archived, from its archive entry.
group_change_notes() {
  design=openspec/changes/architecture-map/design.md
  [ -f "$design" ] || design=$(ls openspec/changes/archive/????-??-??-architecture-map/design.md 2> /dev/null | tail -1)
  if [ -z "$design" ] || [ ! -f "$design" ]; then
    echo "fail: no design.md of the architecture-map change"
    fail=1
    return
  fi
  for phrase in \
    '`carat/use_cases/files/list_tree.rb`' \
    '`ListTree#listing`' \
    'no test is red before it' \
    '`make test-build`' \
    'ANALYSIS_ROUNDS'; do
    if ! grep -q -F -e "$phrase" "$design"; then
      echo "fail: design.md of the architecture-map change does not say: $phrase"
      fail=1
    fi
  done
}

# group_generator_text: the text around the generators says GROUP, the name
# of a context group of the map, where it said AREA, a section number: the
# Makefile targets and their comment, the arguments table and the wiring
# lists of docs/examples.md, and the performance line of docs/conventions.md,
# which no longer says the map names scenarios per area.
group_generator_text() {
  if awk '/^new-(use-case|action|ex-command|test|plugin):/ { on = 1; print; next } on && /^\t/ { print; on = 0 }
    /^## new-/ || /^# snake_case; / { print }' Makefile | grep -q 'AREA'; then
    echo "fail: a make new-* target still names AREA"
    fail=1
  fi
  for kind in use-case action ex-command test plugin; do
    if ! awk -v k="new-$kind:" '$1 == k { getline; print }' Makefile | grep -q '"$(GROUP)"'; then
      echo "fail: make new-$kind does not pass GROUP to tools/new.sh"
      fail=1
    fi
  done
  if ! grep -q -F 'GROUP is the name of a context group of docs/codebase-map.md' Makefile; then
    echo "fail: the Makefile does not say what GROUP is"
    fail=1
  fi
  if grep -q -E 'AREA|the area.s Tests line|an area of its own' docs/examples.md; then
    echo "fail: docs/examples.md still names AREA or an area"
    fail=1
  fi
  has_phrases docs/examples.md generator-text << 'PHRASES'
`make new-use-case NAME= [DIR=] GROUP=`
`make new-test NAME= GROUP=`
`GROUP` is the name of a context group of `docs/codebase-map.md`
its entry in the map group (generator)
PHRASES
  if grep -q -F 'named per area in the map' docs/conventions.md; then
    echo "fail: docs/conventions.md still says the map names scenarios per area"
    fail=1
  fi
  if ! grep -q -F 'its entry in a map group' docs/conventions.md; then
    echo "fail: docs/conventions.md does not say the generators write an entry in a map group"
    fail=1
  fi
}

# group_conventions: docs/conventions.md records that a class header comment
# is the class documentation, read with ruby-lsp, and that ruby-lsp as a
# reading tool is allowed while CRuby still never builds or tests carat; the
# rule is in the Coding conventions, and the header rule of test/lint.rb is
# named there.
group_conventions() {
  text=$(awk '/^## Coding conventions$/ { on = 1; next } /^## / { on = 0 } on' docs/conventions.md 2> /dev/null)
  if [ -z "$text" ]; then
    echo "fail: docs/conventions.md holds no Coding conventions section"
    fail=1
    return
  fi
  for phrase in \
    'class header comment is the class documentation' \
    'read with `ruby-lsp`' \
    'allowed as a reading tool' \
    'CRuby never builds or tests carat' \
    '`lint` refuses a class under `carat/` with no header comment'; do
    case $text in
      *"$phrase"*) ;;
      *) echo "fail: docs/conventions.md, Coding conventions, does not say: $phrase"; fail=1 ;;
    esac
  done
}

# group_cruby_scope: the Stack section of docs/conventions.md scopes its
# CRuby rule to building and testing carat and names ruby-lsp as the one
# reading-tool exception, in place of "No CRuby anywhere"; CLAUDE.md's hard
# rule stays as it is.
group_cruby_scope() {
  text=$(awk '/^## Stack$/ { on = 1; next } /^## / { on = 0 } on' docs/conventions.md 2> /dev/null)
  if [ -z "$text" ]; then
    echo "fail: docs/conventions.md holds no Stack section"
    fail=1
    return
  fi
  case $text in
    *'No CRuby anywhere'*) echo "fail: docs/conventions.md, Stack, still says: No CRuby anywhere"; fail=1 ;;
  esac
  for phrase in \
    'CRuby never builds or tests carat' \
    'not even to build Spinel' \
    '`ruby-lsp` is the one reading-tool exception'; do
    case $text in
      *"$phrase"*) ;;
      *) echo "fail: docs/conventions.md, Stack, does not say: $phrase"; fail=1 ;;
    esac
  done
  if ! grep -q -F 'Ruby 4 through Spinel only, never CRuby' CLAUDE.md; then
    echo "fail: CLAUDE.md no longer holds its hard rule: Ruby 4 through Spinel only, never CRuby"
    fail=1
  fi
}

# guard_says COMMAND: the contributor guard's exit status and output for a
# Bash call of COMMAND, given already escaped for JSON, in a project /w that
# does not exist: the guard refuses every call while the repository's own
# configuration sets a risky key, as the CI checkout's http.extraheader does.
guard_says() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" |
    CLAUDE_PROJECT_DIR=/w sh tools/agent_guard.sh contributor 2>&1
  echo "exit $?"
}

# group_agent_wording: the contributor agent's reading list says the map
# gives the group of each file, the map having groups and no areas.
group_agent_wording() {
  if ! grep -q -F 'the group of each file, and the Rules line naming what applies there' .claude/agents/contributor.md; then
    echo "fail: .claude/agents/contributor.md does not say: the group of each file, and the Rules line naming what applies there"
    fail=1
  fi
  if grep -n -i -F 'the area of each file' .claude/agents/contributor.md > /dev/null; then
    echo "fail: .claude/agents/contributor.md still says the map gives the area of each file"
    fail=1
  fi
}

# group_guard_group: the generators take GROUP, so the contributor guard
# admits the make variable GROUP, with a value of spaces, and no longer
# AREA; the guard case of tools/tools_test.sh says GROUP and a case holds a
# GROUP value with spaces passing.
group_guard_group() {
  out=$(guard_says 'make new-use-case NAME=x GROUP=\"Windows tabs and buffers\"')
  case $out in
    *"exit 0") ;;
    *) echo "fail: the contributor guard refuses make new-use-case with a GROUP of spaces"; printf '%s\n' "$out" | sed 's/^/  | /'; fail=1 ;;
  esac
  out=$(guard_says 'make new-test NAME=x GROUP=Window')
  case $out in
    *"exit 0") ;;
    *) echo "fail: the contributor guard refuses make new-test with a one-word GROUP"; fail=1 ;;
  esac
  out=$(guard_says 'make new-ex-command NAME=sort SPEC=\"sor[t]\" AREA=12')
  case $out in
    *"exit 2"*) ;;
    *) echo "fail: the contributor guard still admits the make variable AREA"; fail=1 ;;
  esac
  if grep -q 'AREA' tools/tools_test.sh; then
    echo "fail: tools/tools_test.sh still names AREA"
    fail=1
  fi
  if ! grep -q -F 'GROUP=\"Ex commands and files\"' tools/tools_test.sh; then
    echo "fail: the guard case of tools/tools_test.sh does not take GROUP=\"Ex commands and files\""
    fail=1
  fi
  if ! grep -q -F 'GROUP=\"Windows tabs and buffers\"' tools/tools_test.sh; then
    echo "fail: tools/tools_test.sh holds no guard case of a GROUP value with spaces"
    fail=1
  fi
}

# group_queue_groups: no item of the lane queues cites a map area number,
# the map having context groups and no numbered areas; an item names its
# group by the heading text instead.
group_queue_groups() {
  for f in docs/queue-backlog.md docs/queue-feature.md; do
    if [ ! -f "$f" ]; then
      echo "fail: $f is missing"
      fail=1
      continue
    fi
    hits=$(grep -n -E '(^|[^a-z])area [0-9]+' "$f" || true)
    if [ -n "$hits" ]; then
      echo "fail: $f cites a map area number the codebase map no longer has"
      printf '%s\n' "$hits" | cut -c1-80 | sed 's/^/  | /'
      fail=1
    fi
  done
}

# group_thread_kinds: the Stack of docs/conventions.md, the Concurrency row
# of the Decisions table, and the Concurrency section of
# docs/architecture.md name the three kinds of thread ProcessRunner starts
# (reader and writer per server, the escalate thread, the Process.detach
# waiters), not a reader and a writer alone.
group_thread_kinds() {
  stack=$(awk '/^## Stack$/ { on = 1; next } /^## / { on = 0 } on' docs/conventions.md 2> /dev/null)
  row=$(grep -F '| Concurrency |' docs/architecture.md 2> /dev/null)
  sect=$(awk '/^## Concurrency$/ { on = 1; next } /^## / { on = 0 } on' docs/architecture.md 2> /dev/null)
  for pair in "docs/conventions.md, Stack:$stack" "docs/architecture.md, the Concurrency row:$row" "docs/architecture.md, Concurrency:$sect"; do
    where=${pair%%:*}
    text=${pair#*:}
    if [ -z "$text" ]; then
      echo "fail: $where is missing"
      fail=1
      continue
    fi
    for phrase in 'escalate' 'Process.detach'; do
      case $text in
        *"$phrase"*) ;;
        *) echo "fail: $where does not name the $phrase threads of the process runner"; fail=1 ;;
      esac
    done
    case $text in
      *'a reader and a writer thread'*) echo "fail: $where still lists only a reader and a writer thread"; fail=1 ;;
      *'are the only threads so far'*) echo "fail: $where still says the reader and writer threads are the only ones"; fail=1 ;;
    esac
  done
}

# group_deferred_tests: every test group that a task under "Deferred to the
# user" in the change's tasks.md names exists in this script's case list, so
# a deferred task never names a group nothing holds.
group_deferred_tests() {
  tasks=
  for f in openspec/changes/architecture-map/tasks.md openspec/changes/archive/????-??-??-architecture-map/tasks.md; do
    if [ -f "$f" ]; then tasks=$f; fi
  done
  if [ -z "$tasks" ]; then
    echo "fail: no tasks.md for the change architecture-map"
    fail=1
    return
  fi
  names=$(awk '/^## Deferred to the user$/ { on = 1; next } /^## / { on = 0 } on' "$tasks" |
    sed -n 's/.*(test: sh tools\/architecture_map_test[.]sh \([a-z-]*\)).*/\1/p')
  if [ -z "$names" ]; then
    echo "fail: $tasks names no test group under Deferred to the user"
    fail=1
    return
  fi
  for g in $names; do
    if ! grep -q "^    $g) group_" tools/architecture_map_test.sh; then
      echo "fail: a deferred task of $tasks names the group $g, which tools/architecture_map_test.sh does not have"
      fail=1
    fi
  done
}

groups=${*:-refs stages moved rules tree-refs new-groups new-uses generator-text conventions concurrency-tags refs-fence change-notes cruby-scope queue-groups thread-kinds deferred-tests guard-group agent-wording}
for g in $groups; do
  case $g in
    refs) group_refs ;;
    stages) group_stages ;;
    moved) group_moved ;;
    rules) group_rules ;;
    tree-refs) group_tree_refs ;;
    new-groups) group_new_groups ;;
    new-uses) group_new_uses ;;
    concurrency-tags) group_concurrency_tags ;;
    refs-fence) group_refs_fence ;;
    change-notes) group_change_notes ;;
    generator-text) group_generator_text ;;
    conventions) group_conventions ;;
    cruby-scope) group_cruby_scope ;;
    queue-groups) group_queue_groups ;;
    thread-kinds) group_thread_kinds ;;
    deferred-tests) group_deferred_tests ;;
    agent-wording) group_agent_wording ;;
    guard-group) group_guard_group ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   architecture map: $groups"; fi
exit "$fail"
