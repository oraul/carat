#!/bin/sh
# Tests the scoped guard of tools/spinel_warnings.sh and the compiles of the
# Makefile that run through it: a widened slot Spinel's --warn-widen prints,
# or a --strict-rbs error, fails a build when it is located in a path of the
# scope (RBS_WIDEN_SCOPE and RBS_STRICT_SCOPE, lists of files and of
# directories with a trailing slash), and is counted and printed when it is
# outside it. Every build runs against a stub toolchain, with every output in
# a temporary directory.
# Usage: sh tools/rbs_guard_test.sh [GROUP...]   with no group, every group runs;
# groups: widen
# Run from the repository root.
set -u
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
[ -n "${SP_TIMING:-}" ] && printf 'spinel-timing: phase=analysis ms=1.0\nspinel-timing: phase=analysis_renarrow rounds=0\n' >&2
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
spinel: carat/b.rb:10:5: note: from `h` is untyped -- born here: no untyped input'
OUT='spinel: carat/out/c.rb:7:3: warning: the return of `r` widened to untyped (boxed poly slow path)
spinel: note: untraced: no record of what widened it
spinel: carat/out/c.rb:8:3: warning: parameter `y` of `r` widened to untyped (boxed poly slow path)
spinel: note: never bound: no call site gives it a type'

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
    matches "$label: it prints where the value was born" '^spinel: carat/b[.]rb:10:5: note: from `h` is untyped' "$out"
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

groups=${*:-widen}
for g in $groups; do
  case $g in
    widen) group_widen ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs guard: $groups"; fi
exit "$fail"
