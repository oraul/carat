#!/bin/sh
# Tests the strict RBS of every compile (the change rbs-strict): the guard of
# tools/spinel_warnings.sh has no scope, so a widened slot Spinel's
# --warn-widen prints, or a --strict-rbs error, fails a build wherever it
# starts or is located, a slot born in a file bundled with the toolchain
# aside, and a compile --strict-rbs refuses is never compiled again. Every
# build runs against a stub toolchain, with every output in a temporary
# directory.
# Usage: sh tools/rbs_strict_test.sh [GROUP...]   with no group, every group runs;
# groups: guard, once, runner-once, header, measures, probes, wired, docs-rule,
# deferred, tighten, figures, anchor, ignore, strict-var, profile, no-spinel,
# once-report, deferred-where, design-groups, classify-note, notes-scope,
# notes-wherever
# Run from the repository root. The groups that compile use the toolchain of
# PREFIX, as the Makefile does.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
# no group reads a scope from the environment it was run in
unset RBS_WIDEN_SCOPE RBS_STRICT_SCOPE
here=$(cd "$(dirname "$0")" && pwd)
script="$here/spinel_warnings.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-strict-test.XXXXXX")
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
  if ! printf '%s\n' "$3" | grep -q -E -e "$2"; then
    echo "fail: $1"
    printf 'wanted a line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# lacks NAME PATTERN TEXT: no line of the text matches the pattern.
lacks() {
  if printf '%s\n' "$3" | grep -q -E -e "$2"; then
    echo "fail: $1"
    printf 'wanted no line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# A stub toolchain under $work/tc, which the Makefile's PATH puts first. The
# stub spinel logs its arguments, refuses a compile that carries --strict-rbs
# with the lines of strict.txt when that file exists (Spinel's refusal: status
# 1, no output file), and otherwise writes its -o file, prints the timing
# lines of a report when SP_TIMING is set and the lines of stderr.txt, and
# exits the status of status.txt (0 when absent). spin build runs spinel with
# the words after its --, as spin does; the stub spinel-doctor runs the
# compiler SPINEL twice on its root, as its legs do.
tc="$work/tc"
mkdir -p "$tc/bin" "$tc/out"
cat > "$tc/bin/spinel" <<'STUB'
#!/bin/sh
echo "$*" >> "$STUB_OUT/args.log"
out=
strict=0
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  [ "$a" = --strict-rbs ] && strict=1
  prev=$a
done
if [ "$strict" = 1 ] && [ -f "$STUB_OUT/strict.txt" ]; then
  cat "$STUB_OUT/strict.txt" >&2
  exit 1
fi
if [ -n "$out" ]; then
  : > "$out"
  chmod +x "$out"
fi
[ -n "${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=1.0\nspinel-timing: phase=analysis ms=1.0\nspinel-timing: phase=analysis_renarrow rounds=%s\n' "${STUB_ROUNDS:-0}" >&2
[ -f "$STUB_OUT/stderr.txt" ] && cat "$STUB_OUT/stderr.txt" >&2
[ -f "$STUB_OUT/status.txt" ] && exit "$(cat "$STUB_OUT/status.txt")"
exit 0
STUB
cat > "$tc/bin/spin" <<'STUB'
#!/bin/sh
case "${1:-}" in
  build|run)
    shift
    target=carat
    case "${1:-}" in ''|--) ;; *) target=$1 ;; esac
    while [ $# -gt 0 ] && [ "$1" != -- ]; do shift; done
    [ $# -gt 0 ] && shift
    dest=$target
    [ "$target" = carat-gen-config ] && dest=gen-config
    exec spinel "bin/$target.rb" "$@" -o "$STUB_OUT/$dest"
    ;;
esac
exit 0
STUB
cat > "$tc/bin/spinel-doctor" <<'STUB'
#!/bin/sh
root=
while [ $# -gt 0 ] && [ "$1" != -- ]; do
  case $1 in *.rb) root=$1 ;; esac
  shift
done
[ $# -gt 0 ] && shift
"$SPINEL" "$root" "$@" -c -o "$STUB_OUT/doctor.c" > /dev/null 2>&1
"$SPINEL" "$root" "$@" -c -o "$STUB_OUT/doctor.c" > /dev/null 2>&1
echo "spinel-doctor: clean"
STUB
chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"

# reset: no output of a previous case is left.
reset() {
  rm -f "$tc/out/stderr.txt" "$tc/out/strict.txt" "$tc/out/status.txt" "$tc/out/args.log" "$tc/out/carat" "$tc/out/gen-config" "$tc/out/run_all.timing"
}

# stub_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs.
stub_make() {
  target=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" make -s --no-print-directory -C "$here/.." \
    PREFIX="$tc" DEV_BIN="$tc/out/dev" TEST_BIN="$tc/out/run_all" BUILD_LOG="$tc/out/release.log" \
    DIAGNOSE_LOG="$tc/out/warnings.log" GEN_CONFIG_LOG="$tc/out/gen-config.log" ONE_DIR="$tc/out/one" \
    BUILD_BINS="$tc/out/carat" BUILD_STAMP="$tc/out/build.stamp" GEN_CONFIG_BIN="$tc/out/gen-config" \
    BENCH_KEYS="$tc/out/keys" BUDGET_BIN="$tc/out/keys-budget" TYPES_RBS="$tc/out/carat.rbs" "$@" "$target"
}

# build TARGET [VAR=VALUE...]: run it and keep its output (standard output
# and error together) in $out and its status in $st.
build() {
  out=$(stub_make "$@" 2>&1)
  st=$?
}

# guard ARGS...: the command on the stubs, with the timing report on; its
# output (standard output and error together) in $out and its status in $st.
guard() {
  out=$(env PATH="$tc/bin:$PATH" STUB_OUT="$tc/out" SP_TIMING=1 "$@" 2>&1)
  st=$?
}

# compiles: how many times the stub spinel ran.
compiles() {
  if [ -f "$tc/out/args.log" ]; then wc -l < "$tc/out/args.log" | tr -d ' '; else echo 0; fi
}

# The kinds of build, each with its label: the report-checked ones, the
# run-mode ones, build and gen-config, which keep a log and remove their
# binary, and diagnose, which runs the compiler through the wrapper.
TARGETS='dev-build test-build bench-budget test-one bench profile build types gen-config diagnose diagnose-one'

# target_args LABEL: the make arguments of a kind of build.
target_args() {
  case $1 in
    test-one|diagnose-one) echo "$1 T=test/lint.rb" ;;
    profile) echo "profile PROFILE_BIN=$tc/out/profile/keys PERF=false" ;;
    *) echo "$1" ;;
  esac
}

# A widened slot in a path no layer named (tools/other/), with the note of its
# chain where the value was born, and a --strict-rbs error located in another
# such path, and one with no place.
WIDE='spinel: tools/other/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: tools/other/a.rb:4:5: note: returned `g(x)` is untyped
spinel: tools/other/a.rb:10:5: note: from `h` is untyped -- born here: no untyped input'
STRICT='spinel: tools/spinel/b.rb:9: --strict-rbs: inline RBS annotation contradicted: parameter names of render is declared Array[String] at tools/spinel/b.rb:4 but this call passes untyped'
STRICT_NOPLACE='spinel: --strict-rbs: the program contradicts a signature'
# A slot born in a file bundled with the toolchain, located there, and one
# located in carat whose chain ends there.
BUNDLED='spinel: /opt/tc/lib/spinel/builtins/process_detach.rb:21:3: warning: the return of `pid` widened to untyped (boxed poly slow path)
spinel: /opt/tc/lib/spinel/builtins/process_detach.rb:22:5: note: returned `self[:pid]` is untyped
spinel: /opt/tc/lib/spinel/builtins/process_detach.rb:22:5: note: from `self[:pid]` is untyped -- born here: no untyped input'
BUNDLED_FAR='spinel: carat/in/a.rb:7:3: warning: parameter `e` of `each` widened to untyped (boxed poly slow path)
spinel: carat/in/a.rb:8:3: note: passed `v` is untyped
spinel: /opt/tc/lib/spinel/builtins/enumerable.rb:420:3: note: from `w` is untyped -- born here: no untyped input'
# A slot located in the bundled file whose value was born in carat's own code.
BUNDLED_HOME='spinel: /opt/tc/lib/spinel/builtins/enumerable.rb:420:12: warning: parameter `ifnone` of `find` widened to untyped (boxed poly slow path)
spinel: /opt/tc/lib/spinel/builtins/enumerable.rb:421:3: note: passed `v` is untyped
spinel: carat/domain/x.rb:2:1: note: from `w` is untyped -- born here: no untyped input'

# group_guard: no scope. A widened slot that starts in a path no layer named
# fails each kind of build, as does a --strict-rbs error located in one or with
# no place; a slot born in a file bundled with the toolchain is counted apart
# and passes, and one that starts in carat's code fails wherever it is
# located; the Makefile defines no scope and refuses one.
group_guard() {
  for t in $TARGETS; do
    # shellcheck disable=SC2046
    set -- $(target_args "$t")
    label=$t
    reset
    printf '%s\n' "$WIDE" > "$tc/out/stderr.txt"
    build "$@"
    same "$label: a widened slot in a path no layer named fails the build" 2 "$st"
    matches "$label: it counts its one warning" "^$label: Spinel printed 1 warning" "$out"
    matches "$label: it prints the slot" '^spinel: tools/other/a[.]rb:3:9: warning: parameter `x` of `f` widened to untyped' "$out"
    lacks "$label: it counts no slot outside a scope" 'outside the scope' "$out"
    reset
    printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
    build "$@"
    same "$label: a strict-rbs error in a path no layer named fails the build" 2 "$st"
    matches "$label: it prints the error" '^spinel: tools/spinel/b[.]rb:9: --strict-rbs:' "$out"
    matches "$label: it counts the error" "^$label: Spinel printed 1 warning" "$out"
    reset
    printf '%s\n' "$STRICT_NOPLACE" > "$tc/out/strict.txt"
    build "$@"
    same "$label: a strict-rbs error with no place fails the build" 2 "$st"
    reset
    printf '%s\n%s\n' "$BUNDLED" "$BUNDLED_FAR" > "$tc/out/stderr.txt"
    build "$@"
    case $label in
      test-one|bench|bench-budget) ;;
      *) same "$label: slots born in the toolchain's bundled files do not fail the build" 0 "$st" ;;
    esac
    matches "$label: they are counted apart with the slots Spinel makes" "^$label: 2 widened slot[(]s[)] made by Spinel and 0 declared untyped: counted apart, not failed" "$out"
    lacks "$label: it fails on none of them" 'Spinel printed' "$out"
    reset
    printf '%s\n' "$BUNDLED_HOME" > "$tc/out/stderr.txt"
    build "$@"
    same "$label: a slot in a bundled file that starts in carat's code fails the build" 2 "$st"
    matches "$label: it prints the slot" '^spinel: /opt/tc/lib/spinel/builtins/enumerable[.]rb:420:12: warning: parameter `ifnone` of `find`' "$out"
  done

  # check mode reads the files it is given, with no scope in the environment
  printf '%s\n' "$WIDE" > "$work/wide.log"
  printf '%s\n%s\n' "$BUNDLED" "$BUNDLED_FAR" > "$work/bundled.log"
  got=$(sh "$script" check label "$work/wide.log" 2>&1)
  same "check fails a slot that starts anywhere" 1 "$?"
  matches "and says how many" '^label: Spinel printed 1 warning' "$got"
  got=$(sh "$script" check label "$work/bundled.log" 2>&1)
  same "check passes the slots of the bundled files" 0 "$?"

  # the Makefile names no scope and refuses one
  vars=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -pn 2> /dev/null)
  same "the Makefile defines no RBS_WIDEN_SCOPE and no RBS_STRICT_SCOPE" 0 "$(printf '%s\n' "$vars" | grep -c -E '^RBS_(WIDEN|STRICT)_SCOPE ')"
  for v in RBS_WIDEN_SCOPE RBS_STRICT_SCOPE; do
    reset
    build dev-build "$v=carat/in/"
    same "make refuses $v on its command line" 2 "$st"
    matches "and names it" "$v" "$out"
    same "and compiles nothing" 0 "$(compiles)"
    got=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL env "$v=carat/in/" make -s --no-print-directory -C "$here/.." PREFIX="$tc" stages 2>&1)
    same "make refuses $v in its environment" 2 "$?"
    matches "and names it" "$v" "$got"
  done
}

# group_once: a compile that --strict-rbs refuses, whatever path its errors
# are in, fails at once with the errors printed and is never compiled again:
# the runner is analyzed once.
group_once() {
  run="sh $script run lbl $tc/out/lbl.log"
  reset
  rm -f "$tc/out/lbl.bin"
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard $run "lbl did not compile" -- spinel a.rb --warn-widen --strict-rbs -o "$tc/out/lbl.bin"
  same "a refused compile fails" 1 "$st"
  matches "it prints the error" '^spinel: tools/spinel/b[.]rb:9: --strict-rbs:' "$out"
  matches "it counts the error" '^lbl: Spinel printed 1 warning' "$out"
  lacks "it does not say it compiles again" 'compiling again' "$out"
  same "it compiles once" 1 "$(compiles)"
  same "it leaves no binary" 0 "$([ -e "$tc/out/lbl.bin" ] && echo 1 || echo 0)"

  # an error with no place is the same
  reset
  printf '%s\n' "$STRICT_NOPLACE" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "an error with no place fails" 1 "$st"
  same "and is compiled once" 1 "$(compiles)"

  # the compiler of spinel-doctor does the same, and asks for the flag again
  reset
  : > "$tc/out/wrapped.log"
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" "$script" x.rb --warn-widen --strict-rbs -c -o "$tc/out/w.c"
  same "the wrapper keeps the failing status of the refusal" 1 "$st"
  same "and compiles once" 1 "$(compiles)"
  lacks "the log holds no marker of a second compile" 'spinel-guard' "$(cat "$tc/out/wrapped.log")"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" "$script" x.rb --warn-widen --strict-rbs -c -o "$tc/out/w.c"
  same "the next compile of the root asks for strict-rbs again" "x.rb --warn-widen --strict-rbs -c -o $tc/out/w.c" "$(tail -n 1 "$tc/out/args.log")"

  # make test-build runs each shard's compile once
  reset
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  build test-build
  same "make test-build fails on the refusal" 2 "$st"
  same "it compiles each of the four shards once" 4 "$(compiles)"
  lacks "it says nothing of compiling again" 'compiling again' "$out"
}

# group_runner_once: the runner's real compile, make test-build, passes both
# flags with the whole program in the guard and analyzes it once: its output
# holds no line of compiling again, its timing report holds one analysis
# phase, and no strict-rbs error or slot that fails a build was printed.
group_runner_once() {
  out="$work/test-build.out"
  make -s --no-print-directory test-build > "$out" 2>&1
  same "make test-build compiles the runner" 0 "$?"
  same "its output holds no line of compiling again" 0 "$(grep -c 'compiling again' "$out")"
  same "its output holds no strict-rbs error" 0 "$(grep -c -e '--strict-rbs:' "$out")"
  same "its output holds no slot that fails the build" 0 "$(grep -c 'that fail a build' "$out")"
  timing=build/test/run_all.timing
  same "the runner's timing report is there" 1 "$([ -f "$timing" ] && echo 1 || echo 0)"
  same "the runner is analyzed once" 1 "$(grep -c '^spinel-timing: phase=analysis ms' "$timing")"
}

# group_header: the header generator (tools/spinel/gen_respond_to_tables.rb)
# is signed so --strict-rbs passes: its real compile, through the guard with
# both flags, prints no error and no slot. Every compile of it, the one of
# make spinel-header and the one of tools/generators_check.sh header, goes
# through the guard with both flags, so a refusal or a widened slot fails
# it.
group_header() {
  root=$(cd "$here/.." && pwd)
  toolchain=${PREFIX:-$root/tmp/.toolchain}
  out=$(cd "$root" && env PATH="$toolchain/bin:$PATH" sh "$script" run header "$work/header.log" "the header generator did not compile" -- spinel tools/spinel/gen_respond_to_tables.rb --warn-widen --strict-rbs -o "$work/header-gen" 2>&1)
  st=$?
  same "the header generator compiles with both flags through the guard" 0 "$st"
  lacks "it prints no strict-rbs error" '--strict-rbs:' "$out"
  lacks "it prints no widened slot" 'widened to untyped' "$out"

  # generators-check compiles it on the stubs: both flags, through the guard
  mkdir -p "$work/nosrc"
  header_check() {
    out=$(env PATH="$tc/bin:$PATH" STUB_OUT="$tc/out" SPINEL_REF=pin SPINEL_SRC="$work/nosrc" sh "$here/generators_check.sh" header "$root" 2>&1)
    st=$?
  }
  reset
  header_check
  same "generators-check compiles the header generator" 0 "$st"
  matches "its compile carries both flags" 'gen_respond_to_tables[.]rb .*--warn-widen --strict-rbs' "$(cat "$tc/out/args.log")"
  reset
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  header_check
  same "generators-check fails on a strict-rbs error" 1 "$st"
  matches "it prints the error" '^spinel: tools/spinel/b[.]rb:9: --strict-rbs:' "$out"
  matches "it counts the error" 'Spinel printed 1 warning' "$out"
  reset
  printf '%s\n' "$WIDE" > "$tc/out/stderr.txt"
  header_check
  same "generators-check fails on a widened slot" 1 "$st"
  matches "it prints the slot" '^spinel: tools/other/a[.]rb:3:9: warning: parameter `x` of `f` widened to untyped' "$out"

  # make spinel-header compiles it through the guard with both flags
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory -C "$root" PREFIX="$tc" spinel-header 2>&1)
  matches "make spinel-header compiles the generator through the guard with both flags" 'spinel_warnings[.]sh run .*spinel .*gen_respond_to_tables[.]rb.* --warn-widen --strict-rbs' "$dry"
}

# group_measures: the analysis budget, the build-time baseline, and the widen
# origins compile with both flags, through the guard: each compile of each
# carries --warn-widen and --strict-rbs, a compile --strict-rbs refuses fails
# the target with the errors, and a widened slot fails it with the count.
group_measures() {
  # the baseline's directory lies below build/ of the tree, which it requires
  bdir=build/rbs-strict-test-baseline
  trap 'rm -rf "$work" "$here/../$bdir"' EXIT
  for t in analysis-budget build-baseline widen-origins; do
    label=$t
    reset
    build "$t" ANALYSIS_ROOTS=bin/carat.rb BASELINE_DIR="$bdir" WIDEN_DIR="$tc/out/widen"
    same "$label: a clean compile passes" 0 "$st"
    same "$label: it compiled" 1 "$([ "$(grep -c -e ' -o ' "$tc/out/args.log")" -gt 0 ] && echo 1 || echo 0)"
    same "$label: every compile carries both flags" 0 "$(grep -e ' -o ' "$tc/out/args.log" | grep -v -c -e '--warn-widen --strict-rbs')"
    reset
    printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
    build "$t" ANALYSIS_ROOTS=bin/carat.rb BASELINE_DIR="$bdir" WIDEN_DIR="$tc/out/widen"
    same "$label: a strict-rbs error fails it" 2 "$st"
    matches "$label: it prints the error" '^spinel: tools/spinel/b[.]rb:9: --strict-rbs:' "$out"
    reset
    printf '%s\n' "$WIDE" > "$tc/out/stderr.txt"
    build "$t" ANALYSIS_ROOTS=bin/carat.rb BASELINE_DIR="$bdir" WIDEN_DIR="$tc/out/widen"
    same "$label: a widened slot fails it" 2 "$st"
    matches "$label: it counts the slot" 'Spinel printed 1 warning' "$out"
    matches "$label: it prints the slot" '^spinel: tools/other/a[.]rb:3:9: warning: parameter `x` of `f` widened to untyped' "$out"
  done
  rm -rf "$here/../$bdir"
}

# group_probes: a check run by make compiles a probe that widens a slot and
# one that hands a typed parameter an untyped value, through the guard with the flags of every
# compile, and fails unless each fails, and a clean probe that passes; a flag
# dropped from RBS_FLAGS turns the check red, and make tools-test runs it.
group_probes() {
  root=$(cd "$here/.." && pwd)
  real_make() {
    out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -C "$root" "$@" 2>&1)
    st=$?
  }
  real_make rbs-probes
  same "make rbs-probes passes with both flags" 0 "$st"
  matches "the widening probe fails the guard" '^rbs-probes: widen[.]rb fails the guard: ' "$out"
  matches "the contradicting probe fails the guard" '^rbs-probes: contradict[.]rb fails the guard: ' "$out"
  matches "the clean probe passes the guard" '^rbs-probes: clean[.]rb passes the guard' "$out"
  real_make rbs-probes RBS_FLAGS=--strict-rbs
  same "dropping --warn-widen turns the check red" 2 "$st"
  matches "it names the widening probe" 'widen[.]rb compiled' "$out"
  real_make rbs-probes RBS_FLAGS=--warn-widen
  same "dropping --strict-rbs turns the check red" 2 "$st"
  matches "it names the flag" 'RBS_FLAGS lacks --strict-rbs' "$out"
  real_make rbs-probes RBS_FLAGS=
  same "dropping both turns the check red" 2 "$st"
  matches "it names the probes that compiled" 'contradict[.]rb compiled' "$out"
  # a guard that counts and does not fail: the stub spinel widens a slot in the
  # clean probe, which must fail the check
  reset
  printf '%s\n' "$WIDE" > "$tc/out/stderr.txt"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" make -s --no-print-directory -C "$root" PREFIX="$tc" rbs-probes 2>&1)
  same "a clean probe that widens a slot turns the check red" 2 "$?"
  matches "it names the clean probe" 'clean[.]rb' "$out"
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory -C "$root" tools-test 2>&1)
  matches "make tools-test runs the probes" 'rbs_probes[.]sh' "$dry"
}

# group_wired: every group that needs no compile of the real toolchain has a
# case in tools/tools_test.sh, which make tools-test runs; the groups that
# compile it (the runner's make test-build, the header generator, the probes)
# are run by name.
group_wired() {
  compiling="runner-once header probes"
  for g in $all_groups; do
    case " $compiling " in *" $g "*) continue ;; esac
    same "tools/tools_test.sh has a case for the group $g" 1 "$(grep -c -F -e "sh tools/rbs_strict_test.sh $g' _" "$here/tools_test.sh")"
    same "and its row says it passes" 1 "$(grep -c -F -e "expect \"rbs strict: the $g group passes\" 0 \"^ok   rbs strict: $g\$\"" "$here/tools_test.sh")"
  done
}

# has NAME WORD TEXT: the text holds the word, as written (no pattern).
has() {
  if ! printf '%s\n' "$3" | grep -q -F -e "$2"; then
    echo "fail: $1"
    printf 'wanted the text: %s\n' "$2"
    fail=1
  fi
}

# hasnt NAME WORD TEXT: the text does not hold the word.
hasnt() {
  if printf '%s\n' "$3" | grep -q -F -e "$2"; then
    echo "fail: $1"
    printf 'wanted no text: %s\n' "$2"
    fail=1
  fi
}

# group_docs_rule: docs/conventions.md and docs/spinel-notes.md say the rule:
# every Ruby file Spinel compiles carries inline RBS, and every compile of
# carat's fails on a widened slot or a strict-rbs error, with no scope, a
# compile --strict-rbs refuses never compiled again, and the slots born in the
# toolchain's bundled files counted apart; no document or layer script reads
# the scopes that are gone.
group_docs_rule() {
  rule='- Every method, attribute, and instance variable '
  for doc in conventions spinel-notes; do
    line=$(grep -F -e "$rule" "docs/$doc.md")
    same "docs/$doc.md has the inline RBS rule once" 1 "$(printf '%s\n' "$line" | grep -c .)"
    has "docs/$doc.md says every Ruby file Spinel compiles" 'every Ruby file Spinel compiles' "$line"
    has "the inline RBS rule of docs/$doc.md says every compile fails on a widened slot or a strict-rbs error" 'every compile fails on a widened slot or a strict-rbs error' "$line"
  done
  untyped=$(grep -F -e "$rule" docs/conventions.md)
  has "docs/conventions.md says an untyped needs its reason" ' ends its line with ' "$untyped"
  has "docs/conventions.md says the count only goes down" 'so it only goes down' "$untyped"

  row=$(grep -F -e '| `RBS_FLAGS` |' docs/conventions.md)
  same "docs/conventions.md has the RBS_FLAGS row once" 1 "$(printf '%s\n' "$row" | grep -c .)"
  for word in '`--warn-widen --strict-rbs`' 'no scope' 'every compile' 'wherever' 'a widened slot' 'a strict-rbs error' 'never compiled again' 'RBS_WIDEN_SCOPE' 'RBS_STRICT_SCOPE' 'bundled'; do
    has "the RBS_FLAGS row says $word" "$word" "$row"
  done
  same "docs/conventions.md has no row of the scope variables" 0 "$(grep -c -F -e '| `RBS_WIDEN_SCOPE`, `RBS_STRICT_SCOPE` |' docs/conventions.md)"

  notes=$(grep -F -e '- Every Spinel compile carat runs (' docs/spinel-notes.md)
  same "docs/spinel-notes.md has the compile rule once" 1 "$(printf '%s\n' "$notes" | grep -c .)"
  for word in '`RBS_FLAGS`' '`--warn-widen` and `--strict-rbs`' 'no scope' 'wherever' 'lib/spinel/' 'docs/deferred.md' 'never compiled again' 'tools/spinel_warnings.sh'; do
    has "the compile rule of the notes says $word" "$word" "$notes"
  done
  for word in 'both scopes name' 'strict scope' 'widening scope' 'compiles again without the flag'; do
    hasnt "the compile rule of the notes no longer says $word" "$word" "$notes"
  done

  # the layer scripts read the rule where it is now
  for f in "$here"/rbs_*_test.sh; do
    [ "$f" = "$here/rbs_strict_test.sh" ] && continue
    same "$(basename "$f") reads no row of the scope variables" 0 "$(grep -c -F -e 'RBS_WIDEN_SCOPE`, `RBS_STRICT_SCOPE` |' "$f")"
    same "$(basename "$f") reads no line that names both scopes" 0 "$(grep -c -F -e 'both scopes name the test helpers' "$f")"
  done
}

# entry TITLE: the lines of the entry of docs/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md
}

# The roots the deferred entry counts: every program Spinel compiles has one
# of them as its root, or the runner holds it.
STRICT_ROOTS="bin/carat.rb bin/carat-gen-config.rb bench/keys.rb tools/spinel/gen_respond_to_tables.rb test/runner/run_all.rb test/domain_buffer.rb test/adapters_container_listing_deadline.rb test/plugins_tasks.rb test/editor_finder_groups.rb test/lint.rb"

# group_deferred: the slots born in the toolchain's bundled files (a path
# under lib/spinel/, which the guard counts apart and does not fail) are one
# entry of docs/deferred.md, with their counts per root at the pin, a
# row of the table naming the files of its count, and every repository file
# the entry names present.
group_deferred() {
  title="The slots born in the toolchain's bundled files"
  body=$(entry "$title")
  same "deferred.md holds the entry once" 1 "$(grep -c -x -F -e "## $title" docs/deferred.md)"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  same "the Heading line repeats the title" 1 "$(printf '%s\n' "$body" | grep -c -x -F -e "- Heading: $title")"
  for word in 'lib/spinel/' process_detach enumerable pty rbs-strict d6d4a5f0 'tools/spinel_warnings.sh' 'classify'; do
    has "the entry names $word" "$word" "$body"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c -x -F '| pin | root | slots born in a bundled file | files |')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  num='[0-9][0-9]*'
  file='[a-z_/]*[.]rb'
  for root in $STRICT_ROOTS; do
    row=$(printf '%s\n' "$body" | grep -E -e "^\| $pin \| $root \| $num \| (none|$file $num(, $file $num)*) \|\$")
    same "the row of $root at $pin" 1 "$(printf '%s\n' "$row" | grep -c .)"
    got=$(printf '%s\n' "$row" | awk -F' [|] ' '{ sub(/ [|]$/, "", $4); n = split($4, F, ", "); s = 0; for (i = 1; i <= n; i++) if (F[i] != "none") { split(F[i], P, " "); s += P[2] } print $3 + 0, s }')
    same "the files of the row of $root add up to its count" "$(printf '%s\n' "$got" | awk '{ print $1, $1 }')" "$got"
  done
  same "the table has a row for no other root" "$(printf '%s\n' $STRICT_ROOTS | wc -l | tr -d ' ')" "$(printf '%s\n' "$body" | grep -c -E -e "^\| $pin \| ")"
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools|bench|bin)/[A-Za-z0-9_./-]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# group_tighten: the analysis budget allows 1 re-narrowing round, the figure
# both roots measure at the pin, and no document, comment, or test says 2: the
# Makefile's default, what make dev-build, make test-build, and make
# analysis-budget refuse (a report of 2 rounds fails, one of 1 passes), and
# the places that name it agree; ANALYSIS_ROUNDS is never raised.
group_tighten() {
  val=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -pn -C "$here/.." 2> /dev/null | sed -n 's/^ANALYSIS_ROUNDS *[:?]*= *//p' | head -n 1)
  same "the Makefile's ANALYSIS_ROUNDS is 1" 1 "$val"
  same "the Makefile assigns ANALYSIS_ROUNDS once" 1 "$(grep -c -E -e '^ANALYSIS_ROUNDS +[?:]*=' "$here/../Makefile")"
  for t in dev-build test-build; do
    reset
    export STUB_ROUNDS=1
    build "$t"
    same "$t: a report of 1 re-narrowing round passes" 0 "$st"
    reset
    export STUB_ROUNDS=2
    build "$t"
    same "$t: a report of 2 re-narrowing rounds fails" 2 "$st"
    matches "$t: it says what the budget is" 'needs 2 re-narrowing rounds, more than 1' "$out"
  done
  reset
  export STUB_ROUNDS=1
  build analysis-budget ANALYSIS_ROOTS=bin/carat.rb
  same "analysis-budget: a report of 1 round passes" 0 "$st"
  reset
  export STUB_ROUNDS=2
  build analysis-budget ANALYSIS_ROOTS=bin/carat.rb
  same "analysis-budget: a report of 2 rounds fails" 2 "$st"
  matches "analysis-budget: it says what the budget is" 'needs 2 re-narrowing rounds, more than 1' "$out"
  unset STUB_ROUNDS
  reset

  # what says the number agrees
  row=$(grep -F -e '| `make analysis-budget` |' "$here/../docs/conventions.md")
  has "the conventions' row of analysis-budget says 1 round" 'more than 1 re-narrowing round,' "$row"
  rule=$(grep -F -e '- The analysis budget fails when ' "$here/../docs/conventions.md")
  has "the conventions' rule says 1 round" 'more than 1 re-narrowing round;' "$rule"
  mk=$(grep -F -e '## analysis-budget:' "$here/../Makefile")
  has "the Makefile's help says the default is 1" 'more than ANALYSIS_ROUNDS re-narrowing rounds (default 1)' "$mk"
  for f in "$here/../docs/conventions.md" "$here/../docs/spinel-notes.md" "$here/../Makefile" "$here/architecture_map_test.sh" "$here/spinel_pin_test.sh"; do
    same "$(basename "$f") does not say the budget is 2 rounds" 0 "$(grep -c -E -e 'more than 2 re-narrowing|(budget|within) (of )?(the )?(two|2) re-narrowing|(the )?two re-narrowing rounds of the budget|default 2[);]' "$f")"
  done
}

# change_file NAME: the path of NAME in the change rbs-strict, open or archived.
change_file() {
  for dir in openspec/changes/rbs-strict openspec/changes/archive/*-rbs-strict; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-strict/$1"
}

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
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

FIG_BASE_HEAD='| pin | typing | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |'
FIG_SLOT_HEAD='| pin | typing | root | widened | failing the guard | made by Spinel | declared untyped | born in a bundled file |'
FIG_PHASE_HEAD='| pin | typing | phase | seconds |'

# thousands N: N with a comma between its thousands, as the notes write it.
thousands() {
  printf '%s\n' "$1" | sed -e ':a' -e 's/\([0-9]\)\([0-9]\{3\}\)\($\|,\)/\1,\2\3/' -e 'ta'
}

# group_figures: the design records, in the section "Figures before and after
# the typing", the pin the Makefile names, the commit of main it merged (which
# HEAD holds), that no other sprint was open, the rows of make build-baseline
# before rbs-foundations and after this sprint (one test and the runner, each
# cold, warm, and edit), the slots of each root counted with the guard of the
# whole program (none failing after), the seconds of the phases the bump
# regressed, and the runner's analysis; docs/spinel-notes.md holds the same
# rows and says the counts and the phases.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Figures before and after the typing")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## Figures before and after the typing')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  has "the design names the pin" "$pin" "$sec"
  has "the design says the bump is held" '5d4a2888' "$sec"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design says no other sprint was open" 1 "$(printf '%s\n' "$sec" | grep -c '^- Figures taken while the other sprints were open: ')"
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$FIG_BASE_HEAD")"
  num='[0-9][0-9]*'
  for typing in before after; do
    for compile in "one test" runner; do
      for cache in cold warm edit; do
        same "the baseline row of $typing, $compile, $cache" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $typing \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
      done
    done
  done
  same "the slots table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$FIG_SLOT_HEAD")"
  for root in $STRICT_ROOTS; do
    same "$root before the typing has its row" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \| $num \| $num \|\$")"
    same "$root after the typing has its row, and the guard fails none" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| 0 \| $num \| $num \| $num \|\$")"
  done
  same "the phases table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$FIG_PHASE_HEAD")"
  for typing in before after; do
    for phase in analysis analysis_fixpoint infer_param_types_settle infer_write_types an_late_widen an_method_backstops; do
      same "the phase $phase of the runner $typing" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $typing \| $phase \| [0-9][0-9]*[.][0-9] \|\$")"
    done
  done
  rounds=$(printf '%s\n' "$sec" | sed -n 's/^- Analysis of the runner: before [0-9.][0-9.]* s, fixpoint [0-9][0-9]* rounds* and re-narrowing \([0-9][0-9]*\) rounds*; after [0-9.][0-9.]* s, fixpoint [0-9][0-9]* rounds* and re-narrowing \([0-9][0-9]*\) rounds*[.;:,].*$/\1 \2/p')
  same "the design gives the runner's analysis seconds and rounds before and after" 1 "$([ -n "$rounds" ] && echo 1 || echo 0)"
  if [ -n "$rounds" ]; then
    same "the runner's re-narrowing after is within the budget of 1 round" 1 "$([ "${rounds#* }" -le 1 ] && echo 1 || echo 0)"
  fi
  same "the design gives the re-narrowing rounds of bin/carat.rb" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -E -e '^- Analysis of bin/carat.rb: before [0-9.]+ s and re-narrowing [0-9]+ rounds*; after [0-9.]+ s and re-narrowing 1 round[.;:,]')" -gt 0 ] && echo 1 || echo 0)"

  # the notes hold the same rows, the same figures, and say the phases
  notes=$(grep -F -e '- The figures of full RBS coverage at ' docs/spinel-notes.md)
  same "docs/spinel-notes.md has the figures line once" 1 "$(printf '%s\n' "$notes" | grep -c .)"
  has "the notes name the pin" "$pin" "$notes"
  for phase in infer_param_types_settle infer_write_types an_late_widen an_method_backstops; do
    has "the notes name the phase $phase" "$phase" "$notes"
  done
  before=$(printf '%s\n' "$sec" | sed -n "s/^| $pin | before | test\\/domain_buffer.rb | \\([0-9][0-9]*\\) |.*\$/\\1/p")
  after=$(printf '%s\n' "$sec" | sed -n "s/^| $pin | after | test\\/domain_buffer.rb | \\([0-9][0-9]*\\) |.*\$/\\1/p")
  same "the design has the widened count of test/domain_buffer.rb" 1 "$([ -n "$before" ] && [ -n "$after" ] && echo 1 || echo 0)"
  if [ -n "$before" ] && [ -n "$after" ]; then
    has "the notes say test/domain_buffer.rb went from $before to $after widened slots" "test/domain_buffer.rb went from $(thousands "$before") to $(thousands "$after")" "$notes"
  fi
  want=$(printf '%s\n' "$sec" | grep -E -e "^\| $pin \| (before|after) \| (one test|runner) \| (cold|warm|edit) \| ")
  got=$(grep -E -e "^\| $pin \| (before|after) \| (one test|runner) \| (cold|warm|edit) \| " docs/spinel-notes.md)
  same "docs/spinel-notes.md holds the baseline rows of the design" "$want" "$got"
  same "docs/spinel-notes.md holds the table's head once" 1 "$(grep -c -x -F "$FIG_BASE_HEAD" docs/spinel-notes.md)"
}

# group_anchor: the rule of the bundled files is anchored to the toolchain's
# own lib/spinel/ directory: a path that holds lib/spinel/ only above the
# repository root (a checkout under /x/lib/spinel/), or a relative path, or a
# path in the repository outside its tmp/ directory is carat's own code, and
# its slot fails; a path under lib/spinel/ outside the repository, or under
# the repository's tmp/ (the default toolchain prefix), is bundled.
group_anchor() {
  root="$work/lib/spinel/carat"
  mkdir -p "$root/tools"
  cp "$script" "$root/tools/spinel_warnings.sh"
  mine="$root/tools/spinel_warnings.sh"
  slot() {
    printf 'spinel: %s:7:3: warning: parameter `e` of `each` widened to untyped (boxed poly slow path)\n' "$1"
    printf 'spinel: %s:7:3: note: passed `v` is untyped\n' "$1"
    printf 'spinel: %s:8:3: note: from `w` is untyped -- born here: no untyped input\n' "$1"
  }
  slot "$root/carat/a.rb" > "$work/under_root.log"
  slot "$root/lib/spinel/a.rb" > "$work/under_root_lib.log"
  slot "lib/spinel/a.rb" > "$work/relative.log"
  slot "$root/tmp/.toolchain/lib/spinel/builtins/enumerable.rb" > "$work/prefix.log"
  slot "/opt/tc/lib/spinel/builtins/enumerable.rb" > "$work/outside.log"
  got=$(sh "$mine" check anchor "$work/under_root.log" 2>&1)
  same "a slot in a checkout under a lib/spinel/ directory fails" 1 "$?"
  matches "and is printed" "^spinel: $root/carat/a[.]rb:7:3: warning: parameter" "$got"
  got=$(sh "$mine" check anchor "$work/under_root_lib.log" 2>&1)
  same "a slot in the repository's own lib/spinel/ fails" 1 "$?"
  got=$(sh "$mine" check anchor "$work/relative.log" 2>&1)
  same "a slot in a relative path fails" 1 "$?"
  got=$(sh "$mine" check anchor "$work/prefix.log" 2>&1)
  same "a slot in the toolchain under the repository's tmp/ is bundled" 0 "$?"
  got=$(sh "$mine" check anchor "$work/outside.log" 2>&1)
  same "a slot in a toolchain outside the repository is bundled" 0 "$?"
}

# group_ignore: the guard of a compile has no scope even when the environment
# of a caller sets RBS_WIDEN_SCOPE, set empty or naming a place nothing starts
# in: check without a counting flag and run fail every widened slot; only
# check --count-scope, the mode the layer tests count in, reads the variable.
group_ignore() {
  slot() {
    printf 'spinel: carat/in/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)\n'
    printf 'spinel: carat/in/a.rb:4:5: note: passed `v` is untyped\n'
    printf 'spinel: carat/in/a.rb:5:5: note: from `w` is untyped -- born here: no untyped input\n'
  }
  slot > "$work/ig.log"
  for sc in "nowhere/" "" "carat/other/"; do
    got=$(RBS_WIDEN_SCOPE="$sc" sh "$script" check lbl "$work/ig.log" 2>&1)
    same "check fails a slot under RBS_WIDEN_SCOPE='$sc'" 1 "$?"
    matches "and counts it under RBS_WIDEN_SCOPE='$sc'" '^lbl: Spinel printed 1 warning' "$got"
    lacks "and counts none outside a scope under '$sc'" 'outside the scope' "$got"
    got=$(RBS_WIDEN_SCOPE="$sc" sh "$script" run lbl "$work/ig.run.log" what -- sh -c "cat '$work/ig.log' >&2" 2>&1)
    same "run fails a slot under RBS_WIDEN_SCOPE='$sc'" 1 "$?"
    matches "and counts it under RBS_WIDEN_SCOPE='$sc' for run" '^lbl: Spinel printed 1 warning' "$got"
    got=$(RBS_WIDEN_SCOPE="$sc" sh "$script" check --count-scope lbl "$work/ig.log" 2>&1)
    same "check --count-scope reads RBS_WIDEN_SCOPE='$sc': nothing fails" 0 "$?"
    matches "and counts the slot outside it" '^lbl: 1 widened slot[(]s[)] outside the scope' "$got"
  done
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check --count-scope lbl "$work/ig.log" 2>&1)
  same "check --count-scope fails a slot inside the scope" 1 "$?"
  matches "and counts it" '^lbl: Spinel printed 1 warning' "$got"
  got=$(env -u RBS_WIDEN_SCOPE sh "$script" check --count-scope lbl "$work/ig.log" 2>&1)
  same "check --count-scope with no scope set is the whole program" 1 "$?"
  got=$(sh "$script" check --count-scope 2>&1)
  same "check --count-scope with no label and file is a usage error" 2 "$?"
}

# group_strict_var: the measuring groups of the layer scripts count a strict
# error the way the guard fails it, wherever it is located: none of their
# check calls sets RBS_STRICT_SCOPE, which the guard does not read, and the
# label of each strict check says the error is looked for anywhere in the root.
group_strict_var() {
  for l in adapters domain plugins tests use_cases helpers; do
    f="$here/rbs_${l}_test.sh"
    same "rbs_${l}_test.sh sets no RBS_STRICT_SCOPE in a call of the guard" 0 "$(grep -c -E -e 'RBS_STRICT_SCOPE=.*spinel_warnings[.]sh' "$f")"
    same "rbs_${l}_test.sh has no label that scopes a strict-rbs error" 0 "$(grep -c -E -e 'same ".*strict.*error is located (in|there)' "$f")"
    same "rbs_${l}_test.sh has the label of the strict check, anywhere in the root" 1 "$([ "$(grep -c -F -e 'strict-rbs error anywhere in the root' "$f")" -ge 1 ] && echo 1 || echo 0)"
  done
}

# group_profile: make profile compiles the benchmark the way make bench does,
# through the guard with both flags, so a widened slot or a strict-rbs error
# fails it, the docs name it among the compiles that carry them, and its
# output is a variable the tests point away from the tree.
group_profile() {
  reset
  rm -rf "$tc/out/profile"
  build profile PROFILE_BIN="$tc/out/profile/keys" PERF=false
  same "profile: a clean compile passes" 0 "$st"
  same "profile: it compiled once" 1 "$(compiles)"
  same "profile: the compile carries both flags" 1 "$(grep -c -e '--warn-widen --strict-rbs' "$tc/out/args.log")"
  same "profile: the compile profiles" 1 "$(grep -c -e ' --profile ' "$tc/out/args.log")"
  same "profile: it writes where PROFILE_BIN says" 1 "$([ -f "$tc/out/profile/keys" ] && echo 1 || echo 0)"
  profile_line=$(grep -F -e 'bench/keys.rb' "$here/../Makefile" | grep -F -e '--profile')
  has "the profile target compiles through the guard" '$(SPINEL_RUN) profile ' "$profile_line"
  has "the profile target carries RBS_FLAGS" '$(RBS_FLAGS)' "$profile_line"
  row=$(grep -F -e '| `RBS_FLAGS` |' "$here/../docs/conventions.md")
  has "the RBS_FLAGS row names profile among the compiles" '`bench-budget`, `profile`' "$row"
  notes=$(grep -F -e '- Every Spinel compile carat runs (' "$here/../docs/spinel-notes.md")
  has "the compile rule of the notes names profile" '`bench-budget`, `profile`' "$notes"
}

# group_no_spinel: the probes need the compiler, which CI installs only when
# the checks run, and make tools-test also runs on a change of documents
# alone: with no spinel on the path the probes exit 2 and name the missing
# compiler (a red check exits 1), make tools-test passes --skip-missing, which
# skips them and exits 0, and a failing probe does not pass because the
# compiler died without a report.
group_no_spinel() {
  root=$(cd "$here/.." && pwd)
  sh_bin=$(command -v sh)
  bare="$work/bare"
  mkdir -p "$bare"
  # a path of the system's tools with no spinel among them
  set --
  for f in /usr/bin/* /bin/*; do
    case ${f##*/} in spin | spinel*) ;; *) set -- "$@" "$f" ;; esac
  done
  ln -sf "$@" "$bare/"
  probes() {
    out=$(cd "$root" && env PATH="$bare" "$@" 2>&1)
    st=$?
  }
  probes "$sh_bin" tools/rbs_probes.sh
  same "no spinel: the probes exit 2" 2 "$st"
  matches "no spinel: it names the missing compiler" '^rbs-probes: spinel is not on the PATH' "$out"
  lacks "no spinel: no probe is said to fail the guard" 'fails the guard' "$out"
  probes "$sh_bin" tools/rbs_probes.sh --skip-missing
  same "no spinel: --skip-missing exits 0" 0 "$st"
  matches "no spinel: --skip-missing says the probes were skipped" '^rbs-probes: skipped: spinel is not on the PATH' "$out"
  lacks "no spinel: --skip-missing runs no probe" 'fails the guard|passes the guard' "$out"
  # with the compiler, the flag changes nothing: the stub compiles every probe
  # and the widening one is let through, which turns the check red (status 1)
  reset
  out=$(cd "$root" && env PATH="$tc/bin:$bare" STUB_OUT="$tc/out" "$sh_bin" tools/rbs_probes.sh --skip-missing 2>&1)
  same "no spinel: --skip-missing with a compiler still runs the probes" 1 "$?"
  matches "no spinel: the widening probe that compiled is named" 'widen[.]rb compiled' "$out"
  # a compiler that dies with no report of its own is not a probe that fails
  # the guard
  reset
  echo 1 > "$tc/out/status.txt"
  out=$(cd "$root" && env PATH="$tc/bin:$bare" STUB_OUT="$tc/out" "$sh_bin" tools/rbs_probes.sh 2>&1)
  same "no spinel: a compiler that dies with no report turns the check red" 1 "$?"
  matches "no spinel: it says the widening probe had no report" 'widen[.]rb failed with no report of the guard' "$out"
  reset
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory -C "$root" tools-test 2>&1)
  matches "make tools-test skips the probes when there is no compiler" 'rbs_probes[.]sh --skip-missing' "$dry"
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory -C "$root" rbs-probes 2>&1)
  lacks "make rbs-probes does not skip" 'skip-missing' "$dry"
}

# group_once_report: a compile that --strict-rbs refuses prints each error of
# the root once in the output of tools/widen_origins.sh run, not again in the
# tail of the log, and the tail still shows what else the compiler said.
group_once_report() {
  reset
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  out=$(env PATH="$tc/bin:$PATH" STUB_OUT="$tc/out" PREFIX="$tc" sh "$here/widen_origins.sh" run bin/carat.rb tools/ "$tc/out/widen" --warn-widen --strict-rbs 2>&1)
  st=$?
  same "once-report: a refused compile fails" 1 "$st"
  matches "once-report: it names the refusal" 'did not compile' "$out"
  same "once-report: the error is printed once" 1 "$(printf '%s\n' "$out" | grep -c -F -e '--strict-rbs: inline RBS annotation contradicted')"
  # a line the compiler printed that the guard does not print stays in the tail
  reset
  printf '%s\n' "$STRICT" > "$tc/out/strict.txt"
  printf 'spinel: some other failure\n' >> "$tc/out/strict.txt"
  out=$(env PATH="$tc/bin:$PATH" STUB_OUT="$tc/out" PREFIX="$tc" sh "$here/widen_origins.sh" run bin/carat.rb tools/ "$tc/out/widen" --warn-widen --strict-rbs 2>&1)
  same "once-report: the error is printed once beside another line" 1 "$(printf '%s\n' "$out" | grep -c -F -e '--strict-rbs: inline RBS annotation contradicted')"
  matches "once-report: the tail keeps the other line" '^spinel: some other failure$' "$out"
}

# group_deferred_where: the Where line of the deferred entry says what the
# guard does: a slot located in a bundled file whose chain starts in carat's
# code fails, and a slot located in carat's code whose chain starts in a
# bundled file is among the counted ones, never the reverse.
group_deferred_where() {
  title="The slots born in the toolchain's bundled files"
  where=$(entry "$title" | grep '^- Where: ')
  same "the Where line is there once" 1 "$(printf '%s\n' "$where" | grep -c .)"
  lacks "the Where line does not fail a slot whose chain ends in a bundled file" 'whose chain ends in one of them' "$where"
  matches "the Where line fails a slot located in a bundled file whose chain starts in carat's code" "located in (one of them|a bundled file).*chain starts in carat's code.*fails" "$where"
  matches "the Where line counts a slot located in carat's code whose chain starts in a bundled file" "located in carat's code.*chain starts in (one of them|a bundled file).*(among|counted)" "$where"
}

# group_design_groups: the Tests section of the design lists every group of
# this script, so a group added later is named there too.
group_design_groups() {
  line=$(grep -F -e '`tools/rbs_strict_test.sh` holds the groups' "$(change_file design.md)")
  same "the design lists the groups on one line" 1 "$(printf '%s\n' "$line" | grep -c .)"
  listed=$(grep -E '^all_groups=' "$here/rbs_strict_test.sh" | sed -e 's/^all_groups="//' -e 's/"$//')
  for g in $listed; do
    has "the design names the group $g" "\`$g\`" "$line"
  done
}

# group_classify_note: the comment of classify in the guard says a slot with no
# place is counted apart, as the code does, never that it is left out of a scope
# the guard no longer has.
group_classify_note() {
  note=$(sed -n '/^# classify FILE/,/^classify() {/p' "$script" | tr '\n' ' ' | sed -e 's/# / /g' -e 's/  */ /g')
  lacks "the comment of classify names no scope a slot is left out of" 'left out of the scope' "$note"
  has "the comment of classify says the rule counts the slot apart" 'is counted apart by the rule that names it' "$note"
}

# group_notes_scope: the notes say the guard counts the slots no signature can
# name apart, and name no scope as if one were still held.
group_notes_scope() {
  notes="$here/../docs/spinel-notes.md"
  line=$(grep -F -e 'The guard counts apart' "$notes")
  has "the notes say the guard counts apart the slots no signature can name" 'The guard counts apart, and does not fail, the slots no signature in carat can name' "$line"
  lacks "the notes name no scope the guard leaves a slot out of" 'leaves out of the scope' "$(cat "$notes")"
  lacks "the notes name no two scopes of the directories" 'Both scopes name' "$(cat "$notes")"
}

# group_notes_wherever: the notes say a widened slot and a strict-rbs error fail
# a build wherever they start or are located, and never that they fail it only
# inside some scopes.
group_notes_wherever() {
  notes="$here/../docs/spinel-notes.md"
  lacks "the notes say no slot fails only inside scopes" 'only inside the scopes' "$(cat "$notes")"
  lacks "the notes name no scopes the guard bullet names" 'scopes the guard bullet' "$(cat "$notes")"
}

all_groups="guard once runner-once header measures probes wired docs-rule deferred tighten figures anchor ignore strict-var profile no-spinel once-report deferred-where design-groups classify-note notes-scope notes-wherever"
groups=${*:-$all_groups}
for g in $groups; do
  case $g in
    guard) group_guard ;;
    once) group_once ;;
    runner-once) group_runner_once ;;
    header) group_header ;;
    measures) group_measures ;;
    probes) group_probes ;;
    wired) group_wired ;;
    docs-rule) group_docs_rule ;;
    deferred) group_deferred ;;
    tighten) group_tighten ;;
    figures) group_figures ;;
    anchor) group_anchor ;;
    ignore) group_ignore ;;
    strict-var) group_strict_var ;;
    profile) group_profile ;;
    no-spinel) group_no_spinel ;;
    once-report) group_once_report ;;
    deferred-where) group_deferred_where ;;
    design-groups) group_design_groups ;;
    classify-note) group_classify_note ;;
    notes-scope) group_notes_scope ;;
    notes-wherever) group_notes_wherever ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs strict: $groups"; fi
exit "$fail"
