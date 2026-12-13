#!/bin/sh
# Tests the scoped guard of tools/spinel_warnings.sh and the compiles of the
# Makefile that run through it: a widened slot Spinel's --warn-widen prints,
# or a --strict-rbs error, fails a build when it is located in a path of the
# scope (RBS_WIDEN_SCOPE and RBS_STRICT_SCOPE, lists of files and of
# directories with a trailing slash), and is counted and printed when it is
# outside it. Every build runs against a stub toolchain, with every output in
# a temporary directory.
# Usage: sh tools/rbs_guard_test.sh [GROUP...]   with no group, every group runs;
# groups: widen strict targets design origin unplaced reasoned reasoned-defaults
# exported
# Run from the repository root.
set -u
# A caller may export the scopes (make does, for tools-test); each case sets
# its own, so none is read from the environment.
unset RBS_WIDEN_SCOPE RBS_STRICT_SCOPE
here=$(cd "$(dirname "$0")" && pwd)
script="$here/spinel_warnings.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-guard-test.XXXXXX")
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

# A stub toolchain under $work/tc, which the Makefile's PATH puts first. The
# stub spinel logs its arguments, refuses a compile that carries --strict-rbs
# with the lines of strict.txt when that file exists (Spinel's refusal: status
# 1, no output file), and otherwise writes its -o file, prints the timing
# lines of a report when SP_TIMING is set and the lines of stderr.txt, and
# exits STATUS (the file status.txt, 0 when absent). spin build runs spinel
# with the words after its --, as spin does; the stub spinel-doctor runs the
# compiler SPINEL twice on its root, with the words after its --, as its legs
# do.
tc="$work/tc"
mkdir -p "$tc/bin" "$tc/out"
cat > "$tc/bin/spinel" <<'EOF'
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
[ -n "${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=1.0\nspinel-timing: phase=analysis ms=1.0\nspinel-timing: phase=analysis_renarrow rounds=0\n' >&2
[ -f "$STUB_OUT/stderr.txt" ] && cat "$STUB_OUT/stderr.txt" >&2
[ -f "$STUB_OUT/status.txt" ] && exit "$(cat "$STUB_OUT/status.txt")"
exit 0
EOF
cat > "$tc/bin/spin" <<'EOF'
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
EOF
cat > "$tc/bin/spinel-doctor" <<'EOF'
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
EOF
chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"

# reset: no output of a previous case is left.
reset() {
  rm -f "$tc/out/stderr.txt" "$tc/out/strict.txt" "$tc/out/status.txt" "$tc/out/args.log" "$tc/out/carat" "$tc/out/gen-config"
}

# stub_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs.
stub_make() {
  target=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" make -s --no-print-directory -C "$here/.." \
    PREFIX="$tc" DEV_BIN="$tc/out/dev" TEST_BIN="$tc/out/run_all" BUILD_LOG="$tc/out/release.log" \
    DIAGNOSE_LOG="$tc/out/warnings.log" GEN_CONFIG_LOG="$tc/out/gen-config.log" ONE_DIR="$tc/out/one" \
    BUILD_BINS="$tc/out/carat" GEN_CONFIG_BIN="$tc/out/gen-config" \
    BENCH_KEYS="$tc/out/keys" BUDGET_BIN="$tc/out/keys-budget" TYPES_RBS="$tc/out/carat.rbs" "$@" "$target"
}

# build TARGET [VAR=VALUE...]: run it and keep its output (standard output
# and error together) in $out and its status in $st.
build() {
  out=$(stub_make "$@" 2>&1)
  st=$?
}

# A widened slot inside the scope carat/in/ (with a note of its chain), and
# two outside it, of the form --warn-widen prints.
IN='spinel: carat/in/a.rb:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: carat/in/a.rb:4:5: note: returned `g(x)` is untyped
spinel: carat/in/a.rb:10:5: note: from `h` is untyped -- born here: no untyped input'
OUT='spinel: carat/out/c.rb:7:3: warning: the return of `r` widened to untyped (boxed poly slow path)
spinel: carat/out/c.rb:6:3: note: from `q` is untyped -- born here: no untyped input
spinel: carat/out/c.rb:8:3: warning: parameter `y` of `r` widened to untyped (boxed poly slow path)
spinel: carat/out/c.rb:9:3: note: passed `z` is untyped -- born here: no untyped input'

# group_widen: a widened slot located in a path of the widening scope fails a
# build of each kind (the report-checked ones, the run-mode ones, build and
# gen-config, which keep a log and remove their binary, and diagnose, which
# runs the compiler through the wrapper), one outside the scope passes with
# its count printed, and a warning of another kind fails whatever the scope.
group_widen() {
  # every target with its label, in-scope failing and out-of-scope passing
  for t in dev-build test-build bench-budget "test-one T=test/lint.rb" bench build types gen-config diagnose "diagnose-one T=test/lint.rb"; do
    label=${t%% *}
    reset
    printf '%s\n%s\n' "$IN" "$OUT" > "$tc/out/stderr.txt"
    # shellcheck disable=SC2086
    build $t RBS_WIDEN_SCOPE=carat/in/
    same "$label: a widened slot inside the scope fails the build" 2 "$st"
    matches "$label: the failure counts its one warning" "^$label: Spinel printed 1 warning" "$out"
    matches "$label: it prints the slot inside the scope" '^spinel: carat/in/a[.]rb:3:9: warning: parameter `x` of `f` widened to untyped' "$out"
    matches "$label: it prints the chain of the slot" '^spinel: carat/in/a[.]rb:4:5: note: returned `g[(]x[)]` is untyped$' "$out"
    matches "$label: it prints where the value was born" '^spinel: carat/in/a[.]rb:10:5: note: from `h` is untyped' "$out"
    matches "$label: it counts the two slots outside the scope" "^$label: 2 widened slot[(]s[)] and 0 --strict-rbs error[(]s[)] outside the scope" "$out"
    lacks "$label: it prints no slot outside the scope" 'carat/out/c[.]rb' "$out"
    reset
    printf '%s\n' "$OUT" > "$tc/out/stderr.txt"
    # shellcheck disable=SC2086
    build $t RBS_WIDEN_SCOPE=carat/in/
    case $label in
      test-one|bench|bench-budget) ;;
      *) same "$label: widened slots outside the scope pass the build" 0 "$st" ;;
    esac
    matches "$label: it prints their count" "^$label: 2 widened slot[(]s[)] and 0 --strict-rbs error[(]s[)] outside the scope: counted, not failed" "$out"
    lacks "$label: it does not fail the compile" "Spinel printed|did not compile|failed [(]|build failed" "$out"
    lacks "$label: it prints no slot of them" 'carat/out/c[.]rb' "$out"
  done

  # the scope is a list of files and of directories
  reset
  printf '%s\n%s\n' "$IN" "$OUT" > "$tc/out/stderr.txt"
  build dev-build RBS_WIDEN_SCOPE="carat/in/a.rb carat/out/"
  same "a file and a directory of the scope" 2 "$st"
  matches "both are in the scope" '^dev-build: Spinel printed 3 warning' "$out"
  lacks "none is outside it" 'outside the scope' "$out"
  build dev-build RBS_WIDEN_SCOPE=carat/in
  same "a directory without its slash is no prefix" 0 "$st"
  matches "so the slot is outside the scope" '^dev-build: 3 widened slot[(]s[)]' "$out"
  build dev-build RBS_WIDEN_SCOPE=carat/in/b.rb
  same "another file of the directory is not in the scope" 0 "$st"
  build dev-build RBS_WIDEN_SCOPE=
  same "an empty scope fails nothing" 0 "$st"
  matches "and counts every slot" '^dev-build: 3 widened slot[(]s[)]' "$out"
  build dev-build
  same "no scope is an empty scope" 0 "$st"

  # a slot Spinel prints twice is one slot
  reset
  printf '%s\n%s\n' "$OUT" "$OUT" > "$tc/out/stderr.txt"
  build dev-build
  matches "a warning printed twice counts once" '^dev-build: 2 widened slot[(]s[)]' "$out"

  # a warning of another kind fails whatever the scope, beside widened slots
  reset
  printf '%s\nspinel: carat/out/d.rb:1:1: warning: inline RBS: a stub warning\nspinel: warning: type inference did not converge\n' "$OUT" > "$tc/out/stderr.txt"
  build dev-build RBS_WIDEN_SCOPE=carat/in/
  same "a warning of another kind fails the build" 2 "$st"
  matches "it counts the two" '^dev-build: Spinel printed 2 warning' "$out"
  matches "it prints the located one" '^spinel: carat/out/d[.]rb:1:1: warning: inline RBS: a stub warning$' "$out"
  matches "it prints the one without a location" '^spinel: warning: type inference did not converge$' "$out"
  matches "the slots outside the scope are still counted" '^dev-build: 2 widened slot[(]s[)]' "$out"

  # a warning of a compile that run streams is printed once, not again by the summary
  reset
  printf 'spinel: carat/out/d.rb:1:1: warning: inline RBS: a stub warning\n' > "$tc/out/stderr.txt"
  build types
  same "a streamed warning is printed once" 1 "$(printf '%s\n' "$out" | grep -c 'a stub warning')"
  matches "and counted" '^types: Spinel printed 1 warning' "$out"

  # check mode reads the files it is given, with the scope of the environment
  printf '%s\n' "$IN" > "$work/in.log"
  printf '%s\n' "$OUT" > "$work/out.log"
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check label "$work/out.log" "$work/missing.log" 2>&1)
  same "check passes a slot outside the scope" 0 "$?"
  same "and prints its count" "label: 2 widened slot(s) and 0 --strict-rbs error(s) outside the scope: counted, not failed" "$got"
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check label "$work/out.log" "$work/in.log" 2>&1)
  same "check fails a slot inside the scope" 1 "$?"
  matches "and says how many" '^label: Spinel printed 1 warning' "$got"
  got=$(sh "$script" check label "$work/out.log" 2>&1 < /dev/null; echo "status $?")
  matches "without a scope check passes" '^status 0$' "$got"
}

# Three --strict-rbs errors of the forms Spinel prints (FILE:LINE:, a root's
# call located at its line 0, and FILE: alone): the first inside the scope
# carat/in/, the others outside it.
S_IN='spinel: carat/in/a.rb:7: --strict-rbs: inline RBS annotation contradicted: parameter h of send is declared Hash[String, Integer] at carat/in/a.rb:2 but this call passes Hash[untyped, untyped]'
S_OUT='spinel: carat/out/b.rb:9: --strict-rbs: return pin of B#c (declared Hash[String, untyped]) widened to untyped
spinel: bin/carat.rb:0: --strict-rbs: inline RBS annotation contradicted: parameter m of g is declared Array[String] at carat/out/b.rb:3 but this call passes Array[untyped]'
S_NOLINE='spinel: carat/out/d.rb: --strict-rbs: ivar pin @x on D (declared Integer) dropped: ancestor E pins it as String'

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

# exists PATH: 1 when the file is there, else 0.
exists() {
  if [ -e "$1" ]; then echo 1; else echo 0; fi
}

# group_strict: Spinel refuses a compile that carries --strict-rbs and holds
# an error, wherever it is, and writes nothing. An error located in the
# strict scope fails the build; when every error is outside it the guard
# compiles again without the flag, counts and prints them, and passes.
group_strict() {
  printf '%s\n' "$OUT" > "$work/out.log"
  run="sh $script run lbl $tc/out/lbl.log"

  # an error inside the scope fails, with one compile and no retry
  reset
  rm -f "$tc/out/lbl.bin"
  printf '%s\n%s\n' "$S_IN" "$S_OUT" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/in/ $run "lbl did not compile" -- spinel a.rb --warn-widen --strict-rbs -o "$tc/out/lbl.bin"
  same "a strict-rbs error inside the scope fails the build" 1 "$st"
  matches "it prints the error" '^spinel: carat/in/a[.]rb:7: --strict-rbs: inline RBS annotation contradicted' "$out"
  matches "it counts the failing ones" '^lbl: Spinel printed 1 warning' "$out"
  matches "it counts those outside the scope" '^lbl: 0 widened slot[(]s[)] and 2 --strict-rbs error[(]s[)] outside the scope: counted, not failed' "$out"
  same "it does not compile again" 1 "$(compiles)"
  lacks "it does not blame the compile" 'lbl did not compile' "$out"
  same "it leaves no binary" 0 "$(exists "$tc/out/lbl.bin")"

  # every error outside the scope: the compile is made again without the flag
  reset
  rm -f "$tc/out/lbl.bin"
  printf '%s\n%s\n' "$S_OUT" "$S_NOLINE" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/in/ $run "lbl did not compile" -- spinel a.rb --warn-widen --strict-rbs -o "$tc/out/lbl.bin"
  same "strict-rbs errors outside the scope pass the build" 0 "$st"
  matches "it says it compiles again" '^lbl: --strict-rbs refused the compile: 3 error[(]s[)] outside the scope, compiling again without it' "$out"
  matches "it counts them" '^lbl: 0 widened slot[(]s[)] and 3 --strict-rbs error[(]s[)] outside the scope: counted, not failed' "$out"
  same "it compiles twice, the second time without --strict-rbs" "a.rb --warn-widen --strict-rbs -o $tc/out/lbl.bin
a.rb --warn-widen -o $tc/out/lbl.bin" "$(cat "$tc/out/args.log")"
  same "the second compile wrote the binary" 1 "$(exists "$tc/out/lbl.bin")"
  same "each error is printed once" 1 "$(printf '%s\n' "$out" | grep -c '^spinel: carat/out/b[.]rb:9: --strict-rbs')"
  same "the log keeps the report of the second compile and the errors of the first" "1 3" "$(grep -c '^spinel-timing: phase=analysis ms' "$tc/out/lbl.log") $(grep -c -e '--strict-rbs:' "$tc/out/lbl.log")"

  # a slot of --warn-widen inside the widening scope still fails after the retry
  reset
  printf '%s\n' "$S_OUT" > "$tc/out/strict.txt"
  printf '%s\n' "$IN" > "$tc/out/stderr.txt"
  # shellcheck disable=SC2086
  guard env RBS_WIDEN_SCOPE=carat/in/ $run "lbl did not compile" -- spinel a.rb --warn-widen --strict-rbs -o "$tc/out/lbl.bin"
  same "a widened slot inside its scope fails after the retry" 1 "$st"
  matches "it names the slot" '^spinel: carat/in/a[.]rb:3:9: warning: parameter' "$out"

  # an error located by its file alone, and one with no place at all
  reset
  printf '%s\n' "$S_NOLINE" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/out/ $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "an error located by its file alone is in the scope of its directory" 1 "$st"
  matches "it counts it as failing" '^lbl: Spinel printed 1 warning' "$out"
  reset
  printf 'spinel: --strict-rbs: the program contradicts a signature\n' > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/in/ $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "an error with no place is in no scope, so it fails" 1 "$st"
  same "and is not compiled again" 1 "$(compiles)"

  # a prefix is not a name
  printf '%s\n' "$S_OUT" > "$tc/out/strict.txt"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/ou $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "a directory without its slash is no prefix" 0 "$st"
  # shellcheck disable=SC2086
  guard env RBS_STRICT_SCOPE=carat/out/b.rb $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "a file of the scope is in it" 1 "$st"

  # a compile that fails for another reason fails as it did
  reset
  printf '3\n' > "$tc/out/status.txt"
  # shellcheck disable=SC2086
  guard $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "a failed compile without a strict-rbs error fails" 1 "$st"
  matches "it says which" '^lbl: lbl did not compile$' "$out"
  same "and is not made again" 1 "$(compiles)"
  printf '%s\n' "$S_OUT" > "$tc/out/strict.txt"
  rm -f "$tc/out/args.log"
  # shellcheck disable=SC2086
  guard $run "lbl did not compile" -- spinel a.rb --strict-rbs -o "$tc/out/lbl.bin"
  same "a second compile that fails fails the build" 1 "$st"
  matches "and says which" '^lbl: lbl did not compile$' "$out"
  same "after two compiles" 2 "$(compiles)"

  # a command without the flag runs once
  reset
  printf '%s\n' "$IN" > "$tc/out/stderr.txt"
  # shellcheck disable=SC2086
  guard $run "lbl did not compile" -- spinel a.rb -o "$tc/out/lbl.bin"
  same "a command without --strict-rbs runs once" 1 "$(compiles)"

  # the compiler of spinel-doctor: the same, and a root is refused once
  reset
  : > "$tc/out/wrapped.log"
  printf '%s\n' "$S_OUT" > "$tc/out/strict.txt"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" RBS_STRICT_SCOPE=carat/in/ "$script" x.rb --warn-widen --strict-rbs -c -o "$tc/out/w.c"
  same "the wrapper passes strict-rbs errors outside the scope" 0 "$st"
  same "it compiled twice" 2 "$(compiles)"
  same "it logged the errors" 2 "$(grep -c -e '--strict-rbs:' "$tc/out/wrapped.log")"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" RBS_STRICT_SCOPE=carat/in/ "$script" x.rb --warn-widen --strict-rbs -c -o "$tc/out/w.c"
  same "the next compile of the root does not ask for strict-rbs again" 3 "$(compiles)"
  same "its arguments have no --strict-rbs" "x.rb --warn-widen -c -o $tc/out/w.c" "$(tail -n 1 "$tc/out/args.log")"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" RBS_STRICT_SCOPE=carat/in/ "$script" y.rb --warn-widen --strict-rbs -c -o "$tc/out/w.c"
  same "another root asks again" 5 "$(compiles)"
  got=$(RBS_STRICT_SCOPE=carat/in/ sh "$script" check diagnose "$tc/out/wrapped.log" 2>&1)
  same "check passes the log" 0 "$?"
  matches "and counts the errors of both roots, each once" '^diagnose: 0 widened slot[(]s[)] and 2 --strict-rbs error[(]s[)] outside the scope: counted, not failed' "$got"
  : > "$tc/out/wrapped.log"
  rm -f "$tc/out/args.log"
  printf '%s\n' "$S_IN" > "$tc/out/strict.txt"
  guard env SPINEL_WARNINGS_LOG="$tc/out/wrapped.log" RBS_STRICT_SCOPE=carat/in/ "$script" z.rb --strict-rbs -c -o "$tc/out/w.c"
  same "the wrapper keeps the failing status of an error inside the scope" 1 "$st"
  same "without a second compile" 1 "$(compiles)"
  got=$(RBS_STRICT_SCOPE=carat/in/ sh "$script" check diagnose "$tc/out/wrapped.log" 2>&1)
  same "and check fails the log" 1 "$?"
  matches "naming the error" '^spinel: carat/in/a[.]rb:7: --strict-rbs:' "$got"

  # check mode: a log of strict-rbs errors
  printf '%s\n%s\n' "$S_IN" "$S_OUT" > "$work/strict.log"
  got=$(RBS_STRICT_SCOPE=carat/in/ sh "$script" check label "$work/strict.log" 2>&1)
  same "check fails an error inside the scope" 1 "$?"
  matches "it counts it" '^label: Spinel printed 1 warning' "$got"
  got=$(RBS_STRICT_SCOPE=carat/in/ RBS_WIDEN_SCOPE=carat/in/ sh "$script" check label "$work/out.log" "$work/strict.log" 2>&1)
  matches "the two scopes are apart" '^label: 2 widened slot[(]s[)] and 2 --strict-rbs error[(]s[)] outside the scope' "$got"
  got=$(sh "$script" check label "$work/strict.log" 2>&1)
  same "with no scope no error fails" 0 "$?"
  matches "and all are counted" '^label: 0 widened slot[(]s[)] and 3 --strict-rbs error[(]s[)] outside the scope' "$got"
}

# group_targets: every Spinel compile of the Makefile carries --warn-widen
# and --strict-rbs and runs through the guard, so the scopes reach it; CI
# compiles only through those targets; the documents say where the scopes
# are.
group_targets() {
  # the compile each target makes carries both flags, in every spinel it runs
  for t in dev-build test-build bench-budget build "test-one T=test/lint.rb" bench types gen-config diagnose "diagnose-one T=test/lint.rb"; do
    label=${t%% *}
    reset
    # shellcheck disable=SC2086
    build $t
    same "$label: it compiles" 1 "$([ "$(compiles)" -gt 0 ] && echo 1 || echo 0)"
    same "$label: every compile has --warn-widen and --strict-rbs" 0 "$(grep -c -v -e '--warn-widen --strict-rbs' "$tc/out/args.log")"
  done
  reset
  build gen-config
  same "gen-config compiles carat-gen-config, as spin build does, and runs it" 1 "$(grep -c '^bin/carat-gen-config[.]rb ' "$tc/out/args.log")"
  lacks "gen-config no longer lets spin run compile with no flags" '^spin run' "$out"

  # a strict-rbs error inside the scope fails each kind of build, one outside passes it
  for t in dev-build test-build bench-budget build "test-one T=test/lint.rb" bench types gen-config diagnose "diagnose-one T=test/lint.rb"; do
    label=${t%% *}
    reset
    printf '%s\n%s\n' "$S_IN" "$S_OUT" > "$tc/out/strict.txt"
    # shellcheck disable=SC2086
    build $t RBS_STRICT_SCOPE=carat/in/
    same "$label: a strict-rbs error inside the scope fails the build" 2 "$st"
    matches "$label: it names the error" '^spinel: carat/in/a[.]rb:7: --strict-rbs:' "$out"
    matches "$label: it counts it" "^$label: Spinel printed 1 warning" "$out"
    reset
    printf '%s\n' "$S_OUT" > "$tc/out/strict.txt"
    # shellcheck disable=SC2086
    build $t RBS_STRICT_SCOPE=carat/in/
    case $label in
      test-one|bench|bench-budget) ;;
      *) same "$label: strict-rbs errors outside the scope pass the build" 0 "$st" ;;
    esac
    matches "$label: it counts them" "^$label: 0 widened slot[(]s[)] and 2 --strict-rbs error[(]s[)] outside the scope: counted, not failed" "$out"
    lacks "$label: it is not blamed on the compile" 'spin build failed|did not compile|carat-gen-config failed' "$out"
  done

  # CI compiles through make only, and the steps are the ones with the guard
  same "CI runs no spinel or spin directly" 0 "$(grep -h -E '^[[:space:]]*(- )?run: ' .github/workflows/*.yml | grep -c -E 'spinel |spin ')"
  for step in dev-build config-current test-build bench-budget; do
    same "CI's pull request workflow compiles with make $step" 1 "$(sed -n '/^  checks:$/,/^  generators:$/p' .github/workflows/ci.yml | grep -c "run: make $step\$")"
  done
  same "main's workflow builds with make build" 1 "$(grep -c 'run: make build$' .github/workflows/main.yml)"

  # the variables and the documents
  vars=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -pn 2> /dev/null)
  same "the Makefile defines RBS_WIDEN_SCOPE and RBS_STRICT_SCOPE" 2 "$(printf '%s\n' "$vars" | grep -c -E '^RBS_(WIDEN|STRICT)_SCOPE (\?|:)?= ')"
  for v in RBS_WIDEN_SCOPE RBS_STRICT_SCOPE; do
    same "docs/spinel-notes.md names $v" 1 "$([ "$(grep -c "$v" docs/spinel-notes.md)" -gt 0 ] && echo 1 || echo 0)"
    same "docs/conventions.md names $v" 1 "$([ "$(grep -c "$v" docs/conventions.md)" -gt 0 ] && echo 1 || echo 0)"
  done
  same "the notes say a build fails on a widened slot in the scope" 1 "$([ "$(grep -c 'widened slot.*widening scope' docs/spinel-notes.md)" -gt 0 ] && echo 1 || echo 0)"
}

# group_origin: a widened slot counts where its chain starts, the file of the
# last note of the chain that has a location (the hop where the value was
# born), and where it is located only when its chain has no note: one that
# starts in the widening scope fails the build wherever it is located, one
# that starts outside it is counted and printed as outside even when it is
# located inside.
group_origin() {
  START_IN='spinel: carat/out/c.rb:7:3: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)
spinel: carat/out/c.rb:8:3: note: passed `v` is untyped
spinel: carat/in/a.rb:2:1: note: from `w` is untyped -- born here: no untyped input'
  START_OUT='spinel: carat/in/a.rb:7:3: warning: the return of `r` widened to untyped (boxed poly slow path)
spinel: carat/in/a.rb:8:3: note: returned `g` is untyped
spinel: carat/out/c.rb:2:1: note: from `w` is untyped -- born here: no untyped input'
  NO_NOTE='spinel: carat/in/a.rb:11:3: warning: parameter `n` of `k` widened to untyped (boxed poly slow path)'
  printf '%s\n' "$START_IN" > "$work/start_in.log"
  printf '%s\n' "$START_OUT" > "$work/start_out.log"
  printf '%s\n' "$NO_NOTE" > "$work/no_note.log"

  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/start_in.log" 2>&1)
  same "a slot located outside the scope that starts inside it fails" 1 "$?"
  matches "it counts the one warning" '^lbl: Spinel printed 1 warning' "$got"
  matches "it prints the slot where it is located" '^spinel: carat/out/c[.]rb:7:3: warning: parameter `x` of `f` widened to untyped' "$got"
  matches "it prints where the value was born" '^spinel: carat/in/a[.]rb:2:1: note: from `w` is untyped' "$got"
  lacks "it counts nothing outside the scope" 'outside the scope' "$got"

  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/start_out.log" 2>&1)
  same "a slot located inside the scope that starts outside it passes" 0 "$?"
  same "it is counted outside the scope, where it starts" "lbl: 1 widened slot(s) and 0 --strict-rbs error(s) outside the scope: counted, not failed" "$got"

  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/start_in.log" "$work/start_out.log" 2>&1)
  same "both together fail on the one that starts inside" 1 "$?"
  matches "and count the other outside" '^lbl: 1 widened slot[(]s[)] and 0 --strict-rbs error[(]s[)] outside the scope' "$got"

  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/no_note.log" 2>&1)
  same "a slot with no note starts where it is located, inside the scope" 1 "$?"
  got=$(RBS_WIDEN_SCOPE=carat/out/ sh "$script" check lbl "$work/no_note.log" 2>&1)
  same "and outside it when it is located outside" 0 "$?"

  # the last hop decides, not the first
  printf '%s\n' 'spinel: carat/in/a.rb:1:1: warning: parameter `p` of `f` widened to untyped (boxed poly slow path)
spinel: carat/in/a.rb:2:1: note: passed `v` is untyped
spinel: carat/out/c.rb:3:1: note: from `w` is untyped -- born here: no untyped input' > "$work/last_out.log"
  printf '%s\n' 'spinel: carat/out/c.rb:1:1: warning: parameter `p` of `f` widened to untyped (boxed poly slow path)
spinel: carat/out/c.rb:2:1: note: passed `v` is untyped
spinel: carat/in/a.rb:3:1: note: from `w` is untyped -- born here: no untyped input' > "$work/last_in.log"
  RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/last_out.log" > /dev/null 2>&1
  same "hops inside and the value born outside: outside" 0 "$?"
  RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/last_in.log" > /dev/null 2>&1
  same "hops outside and the value born inside: inside" 1 "$?"

  # the same slot printed with another chain is another slot
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/start_out.log" "$work/start_in.log" "$work/start_out.log" 2>&1)
  same "a slot printed again with a chain that starts inside fails" 1 "$?"
  matches "and the repeated one counts once" '^lbl: 1 widened slot[(]s[)] and 0 --strict-rbs error[(]s[)] outside the scope' "$got"

  # a build of each kind reads the origin
  for t in test-build diagnose "test-one T=test/lint.rb"; do
    label=${t%% *}
    reset
    printf '%s\n' "$START_IN" > "$tc/out/stderr.txt"
    # shellcheck disable=SC2086
    build $t RBS_WIDEN_SCOPE=carat/in/
    same "$label: a slot that starts inside the scope fails the build" 2 "$st"
    matches "$label: it counts its one warning" "^$label: Spinel printed 1 warning" "$out"
    reset
    printf '%s\n' "$START_OUT" > "$tc/out/stderr.txt"
    # shellcheck disable=SC2086
    build $t RBS_WIDEN_SCOPE=carat/in/
    case $label in
      test-one) ;;
      *) same "$label: a slot that starts outside the scope passes the build" 0 "$st" ;;
    esac
    matches "$label: it counts the slot outside the scope" "^$label: 1 widened slot[(]s[)] and 0 --strict-rbs error[(]s[)] outside the scope: counted, not failed" "$out"
  done
}

# group_unplaced: the slots Spinel makes itself, and the ones of a signature
# that says untyped, have no place a layer can type, so a rule that names
# them leaves them out of the scope: the splat parameters __condr and
# __condk, a chain of notes with no location that says it is by
# construction, never bound, or a synthesized node, a chain that ends at a
# value with no typed form, and a chain that only says untraced. They are
# counted and printed apart, never failed, whatever the scope; every other
# slot, a parameter named __cond0 among them, counts where its chain
# starts.
group_unplaced() {
  W='widened to untyped (boxed poly slow path)'
  {
    echo "spinel: carat/in/a.rb:1:1: warning: parameter \`__condr\` of \`f\` $W"
    echo 'spinel: note: by construction: a splat parameter holds the extra arguments of every call, untyped'
    echo "spinel: carat/in/a.rb:1:1: warning: parameter \`__condk\` of \`f\` $W"
    echo 'spinel: note: by construction: a splat parameter holds the extra keywords of every call, untyped'
    echo "spinel: carat/in/a.rb:2:1: warning: parameter \`__cond0\` of \`g\` $W"
    echo 'spinel: note: never bound: no call site gives it a type'
    echo "spinel: carat/in/a.rb:3:1: warning: the return of \`h\` $W"
    echo 'spinel: note: returned a synthesized node (no source) is untyped -- born here: no untyped input'
    echo "spinel: carat/in/a.rb:4:1: warning: the return of \`running\` $W"
    echo 'spinel: carat/in/a.rb:5:1: note: returned `list` is Array[untyped]'
    echo 'spinel: carat/in/a.rb:6:1: note: written `[]` is untyped (no type of its own); the Item pushed into it makes an Array of objects, which has no typed form: Array[untyped] by representation'
    echo "spinel: carat/in/a.rb:7:1: warning: parameter \`__condr\` of \`k\` $W"
    echo 'spinel: carat/in/a.rb:8:1: note: passed `v` is untyped -- born here: no untyped input'
  } > "$work/made.log"
  {
    echo "spinel: carat/in/a.rb:9:1: warning: parameter \`rows\` of \`table\` $W"
    echo 'spinel: note: untraced: no record of what widened it'
    echo "spinel: carat/in/a.rb:10:1: warning: the return of \`cell\` $W"
    echo 'spinel: note: untraced: no record of what widened it'
  } > "$work/declared.log"
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/made.log" "$work/declared.log" 2>&1)
  same "the slots Spinel makes and the declared ones pass inside the scope" 0 "$?"
  same "they are counted apart, six made by Spinel and two declared" "lbl: 6 widened slot(s) made by Spinel and 2 declared untyped: counted apart, not failed" "$got"
  lacks "they are not counted as outside the scope" 'outside the scope' "$got"
  got=$(sh "$script" check lbl "$work/made.log" "$work/declared.log" 2>&1)
  same "they are counted apart with no scope too" "lbl: 6 widened slot(s) made by Spinel and 2 declared untyped: counted apart, not failed" "$got"

  # a slot that is not named by the rule fails where its chain starts
  {
    echo "spinel: carat/in/a.rb:20:1: warning: parameter \`__cond0\` of \`g\` $W"
    echo 'spinel: carat/in/a.rb:21:1: note: passed `v` is untyped -- born here: no untyped input'
    echo "spinel: carat/in/a.rb:22:1: warning: parameter \`x\` of \`g\` $W"
    echo 'spinel: note: passed a value of an unknown kind'
    echo "spinel: carat/in/a.rb:23:1: warning: the return of \`m\` $W"
    echo 'spinel: carat/in/a.rb:24:1: note: returned `n` is untyped -- born here: no untyped input'
  } > "$work/named.log"
  got=$(RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl "$work/made.log" "$work/named.log" 2>&1)
  same "a __cond0 slot with a chain, and a note of an unknown kind, fail inside the scope" 1 "$?"
  matches "three fail" '^lbl: Spinel printed 3 warning' "$got"
  matches "the parameter named __cond0 is printed" '^spinel: carat/in/a[.]rb:20:1: warning: parameter `__cond0` of `g`' "$got"
  matches "its chain is printed" '^spinel: carat/in/a[.]rb:21:1: note: passed `v` is untyped' "$got"
  matches "the note of an unknown kind has no place, so its own file" '^spinel: carat/in/a[.]rb:22:1: warning: parameter `x` of `g`' "$got"
  lacks "a slot the rule names is not printed" 'a[.]rb:(1|2|3|4|7):1: warning' "$got"
  matches "the ones the rule names are counted apart" '^lbl: 6 widened slot[(]s[)] made by Spinel and 0 declared untyped: counted apart' "$got"
  got=$(RBS_WIDEN_SCOPE=carat/other/ sh "$script" check lbl "$work/named.log" 2>&1)
  same "outside the scope the same slots pass" 0 "$?"
  same "and are counted outside it" "lbl: 3 widened slot(s) and 0 --strict-rbs error(s) outside the scope: counted, not failed" "$got"

  # a build of each kind
  for t in test-build diagnose "test-one T=test/lint.rb"; do
    label=${t%% *}
    reset
    cat "$work/made.log" "$work/declared.log" > "$tc/out/stderr.txt"
    # shellcheck disable=SC2086
    build $t RBS_WIDEN_SCOPE=carat/in/
    case $label in
      test-one) ;;
      *) same "$label: the slots Spinel makes pass the build" 0 "$st" ;;
    esac
    matches "$label: it counts them apart" "^$label: 6 widened slot[(]s[)] made by Spinel and 2 declared untyped: counted apart, not failed" "$out"
    lacks "$label: it prints none of them" 'carat/in/a[.]rb' "$out"
  done
}

# group_reasoned: a located chain whose only note says that an untyped local
# is passed on untraced (or the transient of that) is counted as declared
# untyped when the local is a parameter of the method the note is located
# in and that method's signature says untyped for it with a reason after the
# signature, the reason lint holds; a chain from a parameter with no
# reasoned untyped, one at another position, one with more notes, or one
# whose file is not there still counts where its chain starts. The rule
# reads the source, so the cases run in a tree of their own.
group_reasoned() {
  W='widened to untyped (boxed poly slow path)'
  tree="$work/tree"
  mkdir -p "$tree/carat/in"
  cat > "$tree/carat/in/a.rb" <<'RUBY'
module A
  # Writes a value.
  #: (untyped, Integer) -> void # JSON values are genuinely mixed
  def write(value, depth)
    if value.is_a?(Array)
      write_array(value, depth)
    elsif value.is_a?(String)
      write_string(value)
    end
  end

  #: (Integer, untyped) -> void # a value of any kind
  def second(n, value)
    other(value)
  end

  #: (untyped) -> void
  def bare(v)
    other(v)
  end

  #: (untyped, Integer) -> void # a value of any kind
  def late(a, value)
    other(value)
  end

  #: (Array[untyped]) -> void # a list of program objects
  def list(v)
    other(v)
  end

  #: (untyped) -> void # a value of any kind
  def local(v)
    x = v.to_s
    other(x)
  end
end
RUBY
  U='(how the local was typed is not recorded)'
  {
    echo "spinel: carat/in/a.rb:20:7: warning: parameter \`__cond0\` of \`write_array\` $W"
    echo "spinel: carat/in/a.rb:6:23: note: passed \`value\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:30:7: warning: parameter \`__cond0\` of \`write_string\` $W"
    echo 'spinel: carat/in/a.rb:8:20: note: passed `value` is String; on round 3 of inference it was still untyped and the slot kept that (a transient)'
    echo "spinel: carat/in/a.rb:31:7: warning: parameter \`__cond0\` of \`other\` $W"
    echo "spinel: carat/in/a.rb:14:11: note: passed \`value\` is untyped -- untraced from here $U"
  } > "$tree/reasoned.log"
  got=$(cd "$tree" && RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl reasoned.log 2>&1)
  same "the chains of a reasoned untyped parameter pass inside the scope" 0 "$?"
  same "they are counted apart as declared untyped" "lbl: 0 widened slot(s) made by Spinel and 3 declared untyped: counted apart, not failed" "$got"
  got=$(cd "$tree" && sh "$script" check lbl reasoned.log 2>&1)
  same "they are counted apart with no scope too" "lbl: 0 widened slot(s) made by Spinel and 3 declared untyped: counted apart, not failed" "$got"

  # a parameter with no reason, one at another position, one that is not
  # untyped itself, a local that is no parameter, a second note, and a file
  # that is not there fail where the chain starts
  {
    echo "spinel: carat/in/a.rb:40:7: warning: parameter \`__cond0\` of \`bare\` $W"
    echo "spinel: carat/in/a.rb:19:11: note: passed \`v\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:41:7: warning: parameter \`__cond0\` of \`late\` $W"
    echo "spinel: carat/in/a.rb:24:11: note: passed \`value\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:42:7: warning: parameter \`__cond0\` of \`list\` $W"
    echo "spinel: carat/in/a.rb:29:11: note: passed \`v\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:43:7: warning: parameter \`__cond0\` of \`local\` $W"
    echo "spinel: carat/in/a.rb:35:11: note: passed \`x\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:44:7: warning: parameter \`__cond0\` of \`two\` $W"
    echo "spinel: carat/in/a.rb:6:23: note: passed \`value\` is untyped -- untraced from here $U"
    echo "spinel: carat/in/a.rb:5:10: note: passed \`value\` is untyped -- born here: no untyped input"
    echo "spinel: carat/in/a.rb:45:7: warning: parameter \`__cond0\` of \`gone\` $W"
    echo "spinel: carat/in/gone.rb:6:23: note: passed \`value\` is untyped -- untraced from here $U"
  } > "$tree/refused.log"
  got=$(cd "$tree" && RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl refused.log 2>&1)
  same "every one of them fails inside the scope" 1 "$?"
  matches "the six fail" '^lbl: Spinel printed [0-9]+ warning' "$got"
  for f in bare late list local two; do
    matches "the chain of $f is printed" "warning: parameter .__cond0. of .$f. widened" "$got"
  done
  matches "the chain of the missing file is printed" 'warning: parameter .__cond0. of .gone. widened' "$got"
  lacks "no declared slot is counted" 'declared untyped' "$got"
  cat "$tree/reasoned.log" "$tree/refused.log" > "$tree/both.log"
  got=$(cd "$tree" && RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl both.log 2>&1)
  matches "the declared ones are counted apart beside the failing ones" 'made by Spinel and 3 declared untyped: counted apart' "$got"
  lacks "none of them is printed as failing" 'of .(write_array|write_string|other). widened' "$got"
}

# group_reasoned_defaults: the rule of group_reasoned reads the parameters of
# the def line at depth 1, as it reads the types of the signature: a default
# value that holds a comma (brackets, parens, or braces) does not shift the
# position of the parameters after it, so a parameter that is typed in its
# signature is never read as the untyped one, and the untyped one is found.
group_reasoned_defaults() {
  W='widened to untyped (boxed poly slow path)'
  U='(how the local was typed is not recorded)'
  tree="$work/defaults"
  mkdir -p "$tree/carat/in"
  cat > "$tree/carat/in/a.rb" <<'RUBY'
module A
  #: (Array[Integer], Integer, untyped) -> void # a value of any kind
  def list(a = [1, 2], b, c)
    other(b)
    other(c)
  end

  #: (Hash[Symbol, Integer], Integer, untyped) -> void # a value of any kind
  def hash(a = { x: 1, y: 2 }, b, c)
    other(b)
    other(c)
  end

  #: (Integer, Integer, untyped) -> void # a value of any kind
  def call(a = max(1, 2), b, c)
    other(b)
    other(c)
  end
end
RUBY
  {
    for f in list:4:5 hash:10:11 call:16:17; do
      name=${f%%:*}
      rest=${f#*:}
      lb=${rest%%:*}
      lc=${rest#*:}
      echo "spinel: carat/in/a.rb:50:7: warning: parameter \`__cond0\` of \`${name}_b\` $W"
      echo "spinel: carat/in/a.rb:$lb:11: note: passed \`b\` is untyped -- untraced from here $U"
      echo "spinel: carat/in/a.rb:51:7: warning: parameter \`__cond0\` of \`${name}_c\` $W"
      echo "spinel: carat/in/a.rb:$lc:11: note: passed \`c\` is untyped -- untraced from here $U"
    done
  } > "$tree/defaults.log"
  got=$(cd "$tree" && RBS_WIDEN_SCOPE=carat/in/ sh "$script" check lbl defaults.log 2>&1)
  same "the typed parameters after a default fail inside the scope" 1 "$?"
  for f in list hash call; do
    matches "the chain of the typed parameter after the $f default is printed" "warning: parameter .__cond0. of .${f}_b. widened" "$got"
    lacks "the chain of the untyped parameter after the $f default is not printed" "of .${f}_c. widened" "$got"
  done
  matches "the untyped parameters are counted apart" '3 declared untyped: counted apart, not failed' "$got"
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# group_design: the design records, in the section "The scoped guard", the
# form --strict-rbs takes at d6d4a5f0 and at 5d4a2888 (it refuses the
# compile), and for one test and the runner at each pin the seconds a
# compile took with no flag, with --warn-widen, and with both, and what the
# guarded compile took while strict-rbs errors remain outside the scope (the
# refused compile and the second one); docs/sprints/deferred.md holds the
# request to Spinel with those figures.
group_design() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(sed -n '/^## The scoped guard$/,/^## /p' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c '^## The scoped guard$')"
  matches "it says Spinel refuses the compile" 'refuses the compile' "$sec"
  matches "it says what the refused compile prints and leaves" 'exits? (with status )?1.*(no|writes nothing)|no (C|file|output)' "$sec"
  matches "it names the second compile" 'compiles again without' "$sec"
  same "it names the two pins" 2 "$(for p in d6d4a5f0 5d4a2888; do printf '%s\n' "$sec" | grep -q "$p" && echo x; done | wc -l | tr -d ' ')"
  same "it holds the table's head" 1 "$(printf '%s\n' "$sec" | grep -c '^| pin | compile | flags | status | wall s | analysis ms | strict-rbs errors | widened |$')"
  num='[0-9][0-9]*'
  for pin in d6d4a5f0 5d4a2888; do
    for root in test/editor_motions.rb test/runner/run_all.rb; do
      for flags in none --warn-widen "--warn-widen --strict-rbs"; do
        want=0
        [ "$flags" = "--warn-widen --strict-rbs" ] && want=1
        same "the row of $pin, $root, $flags" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $root \| $flags \| $want \| $num \| ($num|-) \| $num \| $num \|\$")"
      done
      same "the guarded compile of $pin, $root" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^- guarded compile at $pin, $root: $num s, the refused compile $num s and the second $num s\$")"
    done
  done
  deferred=docs/sprints/deferred.md
  same "deferred.md holds the request to Spinel" 1 "$([ "$(grep -c -E '^## .*strict-rbs' "$deferred")" -gt 0 ] && echo 1 || echo 0)"
}

# group_exported: the groups hold under the scopes a caller exports, as make
# does for tools-test, naming test/, bench/, and bin/ as the Makefile does: no
# group reads a scope from the environment it was run in.
group_exported() {
  for g in widen strict; do
    got=$(RBS_WIDEN_SCOPE="carat/in/ test/ bench/ bin/" RBS_STRICT_SCOPE="carat/in/ test/ bench/ bin/" sh "$0" "$g" 2>&1)
    same "the $g group passes under exported scopes" 0 "$?"
    matches "it says $g is ok" "^ok   rbs guard: $g\$" "$got"
  done
}

groups=${*:-widen strict targets design origin unplaced reasoned reasoned-defaults exported}
for g in $groups; do
  case $g in
    widen) group_widen ;;
    strict) group_strict ;;
    targets) group_targets ;;
    design) group_design ;;
    origin) group_origin ;;
    unplaced) group_unplaced ;;
    reasoned) group_reasoned ;;
    reasoned-defaults) group_reasoned_defaults ;;
    exported) group_exported ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs guard: $groups"; fi
exit "$fail"
