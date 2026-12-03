#!/bin/sh
# Tests the architecture-and-map sprint's documents and the checks that hold
# them: what tools/docs_lint.sh refuses of a reference to docs/architecture.md,
# which paths tools/rules.sh and tools/workflow.sh treat as documentation, and
# what the documents say.
# Usage: sh tools/architecture_map_test.sh [GROUP...]   with no group, every group runs;
# groups: refs, stages, moved
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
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
`test/runner/run_all.rb`, the test runner, requires every test
`make test-one T=test/NAME.rb` compiles one test on its own
`spinel -O 0` and, for the runner and a single test, `--incremental`
`carat/testing.rb` is Carat's assertion harness
It is about one hundred lines, uses no reflection, and is the only test dependency.
so a new failure shows up as a diff with the failing table row in it.
(cursor moves, scrolling, typing, word motion, line edits, undo, and redo on 100,000 lines
the explorer open, the dot command beside the commands it repeats, a thousand single-line edits, and grep over 150,000 lines
The test doubles are not in the production require graph
`test/adapters_assembly.rb` is the shared-instance guard
The analysis budget fails when Spinel's analysis of a compile root needs more than 2 re-narrowing rounds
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

groups=${*:-refs stages moved}
for g in $groups; do
  case $g in
    refs) group_refs ;;
    stages) group_stages ;;
    moved) group_moved ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   architecture map: $groups"; fi
exit "$fail"
