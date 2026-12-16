#!/bin/sh
# Tests the up-to-date check of the change make-test-workflow
# (tools/up_to_date.sh): when a compiled binary is current for everything its
# program loads, and what make test-one, make dev-build, and the other
# compiles of the Makefile do with it, on a stub toolchain.
# Usage: sh tools/up_to_date_test.sh [GROUP...]   with no group, every group runs;
# groups: check stamp test-one docs-one figures-one dev-compile types-gen-config steps docs-makefile figures-makefile runner-path single-path both-paths docs-runner figures-runner guard-key
# Run from anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-up-to-date-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# fixture DIR: a project with a test (test/one.rb), two files it loads
# (lib/a.rb, lib/b.rb), a snapshot, and a stub toolchain under DIR/tc/bin:
#   spinel --version             prints the line of DIR/version
#   spinel FLAGS --dump-load-graph ROOT
#                                prints the load graph of DIR/graph, one file
#                                a line, as Spinel does
#   spinel ... -o OUT            logs its arguments to DIR/calls, writes the
#                                program OUT (which prints the file DIR/output
#                                when there is one), and ends as DIR/mode says: ok,
#                                warn (a warning line on standard error and
#                                status 0), or fail (status 1)
#   spin flags                   prints the flags of DIR/flags
#   spin flags --deps            prints the files of DIR/deps
# Every file starts with a modification time of 2020, so a file touched now
# or in 2030 is newer than any stamp written during the test.
fixture() {
  d=$1
  rm -rf "$d"
  mkdir -p "$d/test" "$d/lib" "$d/tc/bin" "$d/tc/lib"
  cp "$root/Makefile" "$d/Makefile"
  ln -s "$root/tools" "$d/tools"
  : > "$d/test/one.rb"
  : > "$d/test/one.rb.expected"
  : > "$d/lib/a.rb"
  : > "$d/lib/b.rb"
  mkdir -p "$d/bin" "$d/bench" "$d/test/runner"
  : > "$d/bin/carat.rb"
  : > "$d/bin/carat-gen-config.rb"
  : > "$d/bench/keys.rb"
  printf '#!/bin/sh\nexit 0\n' > "$d/bench/run.sh"
  for k in 1 2 3 4; do : > "$d/test/runner/shard_$k.rb"; done
  : > "$d/tc/lib/spinel_rt.a"
  echo "spinel unreleased (aaaaaaaaaa) [gcc 13 (cc)]" > "$d/version"
  echo "--strict-require" > "$d/flags"
  echo "$d/tc/lib/spinel_rt.a" > "$d/deps"
  printf '%s\n' "$d/test/one.rb" "$d/lib/a.rb" "$d/lib/b.rb" > "$d/graph"
  echo ok > "$d/mode"
  cat > "$d/tc/bin/spinel" <<'STUB'
#!/bin/sh
dir=${STUB_DIR:?}
case " $* " in
  *" --version "*) cat "$dir/version"; exit 0 ;;
  *" --dump-load-graph "*)
    n=$(wc -l < "$dir/graph" | tr -d ' ')
    [ "$n" = 0 ] && exit 0
    echo "load graph: $n files, 0 sites"
    i=0
    while IFS= read -r f; do echo "file $i $f"; i=$((i + 1)); done < "$dir/graph"
    exit 0 ;;
esac
out=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
echo "$*" >> "$dir/calls"
[ -n "$out" ] && { printf '#!/bin/sh\n' > "$out"; [ -f "$dir/output" ] && printf 'cat "%s"\n' "$dir/output" >> "$out"; chmod +x "$out"; }
if [ -n "${SP_TIMING:-}" ]; then
  printf 'spinel-timing: phase=analysis ms=2500.0\nspinel-timing: phase=analysis_renarrow ms=1.0 rounds=0\nspinel-timing: phase=cc_compile ms=800.0 units=13 miss=2 jobs=4\n' >&2
fi
case $(cat "$dir/mode") in
  warn) echo "spinel: lib/a.rb:1:1: warning: parameter x of f widened to untyped" >&2 ;;
  fail) exit 1 ;;
esac
exit 0
STUB
  cat > "$d/tc/bin/spin" <<'STUB'
#!/bin/sh
dir=${STUB_DIR:?}
if [ "$1" = flags ]; then
  if [ "${2:-}" = --deps ]; then cat "$dir/deps"; else cat "$dir/flags"; fi
  exit 0
fi
if [ "$1" = build ]; then
  mkdir -p build/bin
  if [ "$2" = -- ]; then
    for f in bin/*.rb; do
      n=$(basename "$f" .rb)
      spinel "$f" -o "build/bin/$n" || exit 1
    done
    exit 0
  fi
  exec spinel bin/$2.rb -o build/bin/$2
fi
exit 0
STUB
  chmod +x "$d/tc/bin/spinel" "$d/tc/bin/spin"
  : > "$d/calls"
  find "$d" -type f -exec touch -t 202001010000 {} +
}

# in_fixture DIR COMMAND...: run the command in the fixture with its stub
# toolchain first on the PATH.
in_fixture() {
  d=$1
  shift
  (cd "$d" && env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_DIR="$d" PATH="$d/tc/bin:$PATH" "$@")
}

# check_run DIR [KEY]: tools/up_to_date.sh check of the binary build/one for
# the root test/one.rb in the fixture; prints its first line, then the status.
check_run() {
  out=$(in_fixture "$1" sh "$here/up_to_date.sh" check build/one test/one.rb "${2:-key}" 2> /dev/null)
  status=$?
  printf '%s|%s\n' "$(printf '%s\n' "$out" | sed -n 1p | cut -d: -f1)" "$status"
}

# group_check: tools/up_to_date.sh check says up to date only when the binary,
# its stamp, and the key of the Spinel version, its flags, and the caller's
# key (the pin) agree, and no file of the load graph, no toolchain file the
# flags depend on, is newer than the stamp.
group_check() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/check
  fixture "$d"
  mkdir -p "$d/build"
  same "no binary and no stamp is stale" "stale|1" "$(check_run "$d")"
  printf '#!/bin/sh\n' > "$d/build/one"
  touch -t 202001010000 "$d/build/one"
  same "a binary with no stamp is stale" "stale|1" "$(check_run "$d")"
  in_fixture "$d" sh "$here/up_to_date.sh" stamp build/one test/one.rb key
  same "the stamp written for the key says up to date" "up to date|0" "$(check_run "$d")"
  same "another key (the pin) is stale" "stale|1" "$(check_run "$d" other-key)"
  same "the same key again says up to date" "up to date|0" "$(check_run "$d")"

  # a file of the load graph newer than the stamp, each of the three
  for f in test/one.rb lib/a.rb lib/b.rb; do
    touch -t 203001010000 "$d/$f"
    same "a newer $f is stale" "stale|1" "$(check_run "$d")"
    in_fixture "$d" sh "$here/up_to_date.sh" check build/one test/one.rb key 2> /dev/null | grep -q -F "$f" \
      || { echo "fail: the answer for a newer $f does not name it"; fail=1; }
    touch -t 202001010000 "$d/$f"
    same "$f old again says up to date" "up to date|0" "$(check_run "$d")"
  done

  # a file the load graph names that is gone
  rm "$d/lib/b.rb"
  same "a file of the load graph that is gone is stale" "stale|1" "$(check_run "$d")"
  : > "$d/lib/b.rb"
  touch -t 202001010000 "$d/lib/b.rb"

  # a file outside the graph is not read
  : > "$d/lib/other.rb"
  same "a newer file outside the load graph says up to date" "up to date|0" "$(check_run "$d")"

  # the toolchain: its version, the flags of spin, and the files they depend on
  echo "spinel unreleased (bbbbbbbbbb) [gcc 13 (cc)]" > "$d/version"
  same "another Spinel version is stale" "stale|1" "$(check_run "$d")"
  echo "spinel unreleased (aaaaaaaaaa) [gcc 13 (cc)]" > "$d/version"
  same "the version again says up to date" "up to date|0" "$(check_run "$d")"
  echo "--strict-require --other" > "$d/flags"
  same "other flags of spin are stale" "stale|1" "$(check_run "$d")"
  echo "--strict-require" > "$d/flags"
  touch -t 203001010000 "$d/tc/lib/spinel_rt.a"
  same "a newer toolchain file named by spin flags --deps is stale" "stale|1" "$(check_run "$d")"
  touch -t 202001010000 "$d/tc/lib/spinel_rt.a"
  rm "$d/tc/lib/spinel_rt.a"
  same "a toolchain file that is gone is stale" "stale|1" "$(check_run "$d")"
  : > "$d/tc/lib/spinel_rt.a"
  touch -t 202001010000 "$d/tc/lib/spinel_rt.a"
  same "the toolchain again says up to date" "up to date|0" "$(check_run "$d")"

  # no answer from Spinel is no proof
  : > "$d/graph"
  same "an empty load graph is stale" "stale|1" "$(check_run "$d")"
  printf '%s\n' "$d/test/one.rb" "$d/lib/a.rb" "$d/lib/b.rb" > "$d/graph"
  same "the load graph again says up to date" "up to date|0" "$(check_run "$d")"
  rm "$d/build/one"
  same "a stamp with no binary is stale" "stale|1" "$(check_run "$d")"

  # a stamp of another key is never read as current, a file of the wrong shape neither
  printf '#!/bin/sh\n' > "$d/build/one"
  echo "garbage" > "$d/build/one.stamp"
  touch -t 202001010000 "$d/build/one" "$d/build/one.stamp"
  same "a stamp that holds another key is stale" "stale|1" "$(check_run "$d")"
  in_fixture "$d" sh "$here/up_to_date.sh" nonsense > /dev/null 2>&1
  same "an unknown command is refused with status 2" 2 "$?"
}

# make_run DIR TARGET [VAR=VALUE...]: make TARGET in the fixture, the stub
# toolchain as PREFIX; standard output and error kept in DIR/out.
make_run() {
  d=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_DIR="$d" make -s --no-print-directory -C "$d" PREFIX="$d/tc" "$@" > "$d/out" 2>&1
}

# compiles DIR: how many compiles of a program the stub spinel ran.
compiles() {
  grep -c -e ' -o ' "$1/calls" | tr -d ' '
}

# group_stamp: the stamp is written only after a compile that passed, begun
# by removing the binary and the stamp, and a compile that fails or warns
# leaves neither.
group_stamp() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/stamp
  fixture "$d"
  mkdir -p "$d/build"
  # begin removes the binary and the stamp and marks the start
  printf '#!/bin/sh\n' > "$d/build/one"
  echo old > "$d/build/one.stamp"
  in_fixture "$d" sh "$here/up_to_date.sh" begin build/one
  same "begin removes the binary" no "$([ -e "$d/build/one" ] && echo yes || echo no)"
  same "begin removes the stamp" no "$([ -e "$d/build/one.stamp" ] && echo yes || echo no)"
  # a file edited while the compile ran is newer than the stamp
  printf '#!/bin/sh\n' > "$d/build/one"
  sleep 1
  touch "$d/lib/a.rb"
  in_fixture "$d" sh "$here/up_to_date.sh" stamp build/one test/one.rb key
  same "a file edited during the compile makes the stamp stale" "stale|1" "$(check_run "$d")"
  in_fixture "$d" sh "$here/up_to_date.sh" drop build/one
  same "drop removes the binary" no "$([ -e "$d/build/one" ] && echo yes || echo no)"
  same "drop removes the stamp" no "$([ -e "$d/build/one.stamp" ] && echo yes || echo no)"
  same "drop leaves no start marker" no "$([ -e "$d/build/one.start" ] && echo yes || echo no)"

  # make test-one: a compile that passed leaves the binary and its stamp
  fixture "$d"
  make_run "$d" test-one T=test/one.rb
  same "a passing compile passes" 0 "$?"
  same "a passing compile leaves the binary" yes "$([ -x "$d/build/test-one/one" ] && echo yes || echo no)"
  same "a passing compile writes the stamp" yes "$([ -s "$d/build/test-one/one.stamp" ] && echo yes || echo no)"
  same "the stamp has no start marker left" no "$([ -e "$d/build/test-one/one.start" ] && echo yes || echo no)"
  # a compile that warns leaves neither, and removes those of the compile before
  touch -t 203001010000 "$d/test/one.rb"
  echo warn > "$d/mode"
  make_run "$d" test-one T=test/one.rb
  same "a compile that warns fails the target" 2 "$?"
  same "the warning is reported" yes "$(grep -q warning "$d/out" && echo yes || echo no)"
  same "a compile that warns leaves no binary" no "$([ -e "$d/build/test-one/one" ] && echo yes || echo no)"
  same "a compile that warns leaves no stamp" no "$([ -e "$d/build/test-one/one.stamp" ] && echo yes || echo no)"
  # a compile that fails leaves neither
  echo ok > "$d/mode"
  touch -t 202001010000 "$d/test/one.rb"
  make_run "$d" test-one T=test/one.rb
  same "the passing compile after it passes" 0 "$?"
  touch -t 203001010000 "$d/test/one.rb"
  echo fail > "$d/mode"
  make_run "$d" test-one T=test/one.rb
  same "a compile that fails fails the target" 2 "$?"
  same "a compile that fails leaves no binary" no "$([ -e "$d/build/test-one/one" ] && echo yes || echo no)"
  same "a compile that fails leaves no stamp" no "$([ -e "$d/build/test-one/one.stamp" ] && echo yes || echo no)"
  same "no test ran after the failed compile" 0 "$(grep -c '^ok ' "$d/out" | tr -d ' ')"
}

# group_test_one: make test-one skips the compile and says so when the binary
# is up to date, recompiles when the test, a file it loads, the flags, the
# pin, or Spinel changed, and compares the snapshot on every call.
group_test_one() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/test-one
  fixture "$d"
  make_run "$d" test-one T=test/one.rb
  same "the first call passes" 0 "$?"
  same "the first call compiles" 1 "$(compiles "$d")"
  same "the first call does not say up to date" 0 "$(grep -c 'up to date' "$d/out" | tr -d ' ')"
  # nothing changed: no compile, said so, the snapshot compared
  make_run "$d" test-one T=test/one.rb
  same "an unchanged rerun passes" 0 "$?"
  same "an unchanged rerun compiles nothing" 1 "$(compiles "$d")"
  same "an unchanged rerun says it skipped the compile" 1 "$(grep -c '^test-one: .*up to date, no compile' "$d/out" | tr -d ' ')"
  same "an unchanged rerun still compares the snapshot" 1 "$(grep -c '^ok   one.rb$' "$d/out" | tr -d ' ')"
  # the snapshot is compared on every call: a wrong one fails without a compile
  echo "unexpected" > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "a snapshot that differs fails an unchanged rerun" 2 "$?"
  same "a snapshot that differs is named" 1 "$(grep -c '^FAIL one.rb' "$d/out" | tr -d ' ')"
  same "the failed comparison compiled nothing" 1 "$(compiles "$d")"
  : > "$d/test/one.rb.expected"
  # each change recompiles once, and the rerun skips: the compile took the edit
  n=1
  for f in test/one.rb lib/a.rb lib/b.rb; do
    touch -t 203001010000 "$d/$f"
    make_run "$d" test-one T=test/one.rb
    n=$((n + 1))
    same "a changed $f recompiles" "$n" "$(compiles "$d")"
    same "a changed $f does not say up to date" 0 "$(grep -c 'up to date, no compile' "$d/out" | tr -d ' ')"
    touch -t 202001010000 "$d/$f"
    make_run "$d" test-one T=test/one.rb
    same "the rerun after $f skips: the compile took the edit" "$n" "$(compiles "$d")"
  done
  make_run "$d" test-one T=test/one.rb
  same "then an unchanged rerun skips again" "$n" "$(compiles "$d")"
  # a changed flag
  make_run "$d" test-one T=test/one.rb TEST_OPT=1
  n=$((n + 1))
  same "a changed flag recompiles" "$n" "$(compiles "$d")"
  grep -q -e '-O 1' "$d/calls" || { echo "fail: the changed flag reached Spinel"; fail=1; }
  make_run "$d" test-one T=test/one.rb TEST_OPT=1
  same "the changed flag again skips" "$n" "$(compiles "$d")"
  # a changed pin
  make_run "$d" test-one T=test/one.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  n=$((n + 1))
  same "a changed pin recompiles" "$n" "$(compiles "$d")"
  # a changed Spinel
  make_run "$d" test-one T=test/one.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  same "the pin again skips" "$n" "$(compiles "$d")"
  echo "spinel unreleased (cccccccccc) [gcc 13 (cc)]" > "$d/version"
  make_run "$d" test-one T=test/one.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  n=$((n + 1))
  same "another Spinel recompiles" "$n" "$(compiles "$d")"
  # another test has a binary and a stamp of its own
  : > "$d/test/two.rb"
  : > "$d/test/two.rb.expected"
  touch -t 202001010000 "$d/test/two.rb" "$d/test/two.rb.expected"
  printf '%s\n' "$d/test/two.rb" "$d/lib/a.rb" > "$d/graph"
  make_run "$d" test-one T=test/two.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  n=$((n + 1))
  same "another test compiles" "$n" "$(compiles "$d")"
  make_run "$d" test-one T=test/two.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  same "another test skips on its own stamp" "$n" "$(compiles "$d")"
  # a missing binary recompiles
  rm -f "$d/build/test-one/two"
  make_run "$d" test-one T=test/two.rb TEST_OPT=1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  n=$((n + 1))
  same "a missing binary recompiles" "$n" "$(compiles "$d")"
}

# group_docs_one: docs/conventions.md says what make test-one skips and when.
group_docs_one() {
  doc=$root/docs/conventions.md
  row=$(grep -F -e '| `make test-one T=test/NAME.rb` |' "$doc")
  same "the command table has one row for make test-one" 1 "$(printf '%s\n' "$row" | grep -c . | tr -d ' ')"
  for word in 'up to date' 'skips' 'tools/up_to_date.sh' 'build/test-one/NAME.stamp' 'load graph' 'recompiles' 'the pin' 'the snapshot' 'every call' 'no binary'; do
    same "the row of make test-one says: $word" 1 "$(printf '%s\n' "$row" | grep -c -F -e "$word" | tr -d ' ')"
  done
}

# group_figures_one: design.md records the seconds of an unchanged rerun of
# make test-one T=test/domain_buffer.rb before and after the skip.
group_figures_one() {
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the up-to-date check$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the up-to-date check"; fail=1; return; }
  line=$(printf '%s\n' "$sec" | grep -e '^- make test-one T=test/domain_buffer.rb unchanged rerun: before [0-9.]* s, after [0-9.]* s')
  same "the section has the line of the unchanged rerun of domain_buffer" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
  before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
  after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
  same "the rerun after the skip is faster than before" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b && b > 0) ? "yes" : "no" }')"
  same "the line names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
}

# bins_of DIR BIN...: how many of the binaries and stamps exist, as "B S".
bins_of() {
  d=$1
  shift
  b=0 s=0
  for f in "$@"; do
    [ -e "$d/$f" ] && b=$((b + 1))
    [ -e "$d/$f.stamp" ] && s=$((s + 1))
  done
  echo "$b $s"
}

# dev_compile_case LABEL TARGET WANT FLAG BIN...: make TARGET, which compiles
# WANT programs into the binaries BIN (the label of its compile lines is
# LABEL; FLAG is a make variable the key of its stamp holds),
# skips the compiles when nothing changed and says so, recompiles on a
# changed file it loads, a changed flag, and a missing binary, and leaves no
# binary and no stamp after a compile that warned or failed.
dev_compile_case() {
  label=$1 target=$2 want=$3 flag=$4
  shift 4
  d=$work/dev-$target
  fixture "$d"
  make_run "$d" "$target" ANALYSIS_BOUNDS=
  same "$target: the first call passes" 0 "$?"
  same "$target: the first call compiles" "$want" "$(compiles "$d")"
  same "$target: the first call leaves every binary and its stamp" "$# $#" "$(bins_of "$d" "$@")"
  make_run "$d" "$target" ANALYSIS_BOUNDS=
  same "$target: an unchanged rerun passes" 0 "$?"
  same "$target: an unchanged rerun compiles nothing" "$want" "$(compiles "$d")"
  same "$target: an unchanged rerun says it skipped the compile" "$want" "$(grep -c "^$label: .*up to date, no compile" "$d/out" | tr -d ' ')"
  same "$target: an unchanged rerun keeps every binary and its stamp" "$# $#" "$(bins_of "$d" "$@")"
  touch -t 203001010000 "$d/lib/a.rb"
  make_run "$d" "$target" ANALYSIS_BOUNDS=
  same "$target: a changed file it loads recompiles" "$((want * 2))" "$(compiles "$d")"
  touch -t 202001010000 "$d/lib/a.rb"
  make_run "$d" "$target" ANALYSIS_BOUNDS=
  same "$target: the rerun after the edit skips: the compile took it" "$((want * 2))" "$(compiles "$d")"
  make_run "$d" "$target" ANALYSIS_BOUNDS= $flag
  same "$target: a changed flag recompiles" "$((want * 3))" "$(compiles "$d")"
  rm -f "$d/$1"
  make_run "$d" "$target" ANALYSIS_BOUNDS= $flag
  same "$target: a missing binary recompiles it alone" "$((want * 3 + 1))" "$(compiles "$d")"
  # a compile that warns leaves no binary and no stamp, and removes the old ones
  touch -t 203001010000 "$d/lib/b.rb"
  echo warn > "$d/mode"
  make_run "$d" "$target" ANALYSIS_BOUNDS= $flag
  same "$target: a compile that warns fails the target" 2 "$?"
  same "$target: the warning is reported" yes "$(grep -q warning "$d/out" && echo yes || echo no)"
  same "$target: a compile that warns leaves no binary and no stamp" "0 0" "$(bins_of "$d" "$@")"
  # a compile that fails leaves neither, and a call after it compiles again
  echo ok > "$d/mode"
  touch -t 202001010000 "$d/lib/b.rb"
  make_run "$d" "$target" ANALYSIS_BOUNDS= $flag
  same "$target: the passing compile after it passes" 0 "$?"
  same "$target: the passing compile leaves every binary and its stamp" "$# $#" "$(bins_of "$d" "$@")"
  touch -t 203001010000 "$d/lib/b.rb"
  echo fail > "$d/mode"
  make_run "$d" "$target" ANALYSIS_BOUNDS= $flag
  same "$target: a compile that fails fails the target" 2 "$?"
  same "$target: a compile that fails leaves no binary and no stamp" "0 0" "$(bins_of "$d" "$@")"
}

# group_dev_compile: dev-build, the shards of test-build, and bench-budget
# skip their compile when it is up to date (tools/up_to_date.sh, as make
# test-one does), recompile on a change, and leave no binary after a failed
# or warned compile.
group_dev_compile() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  dev_compile_case dev-build dev-build 1 TEST_OPT=1 build/dev/carat
  dev_compile_case test-build test-build 4 TEST_OPT=1 build/test/run_all_1 build/test/run_all_2 build/test/run_all_3 build/test/run_all_4
  dev_compile_case bench-budget bench-budget 1 TEST_OPT=1 build/bench/keys-budget
}

# group_types_gen_config: make types and make gen-config skip their compile
# when it is up to date by the same check, recompile on a change, and leave
# no output and no stamp after a compile that warned or failed.
group_types_gen_config() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  dev_compile_case types types 1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567 tmp/.types/carat.rbs
  dev_compile_case gen-config gen-config 1 SPINEL_REF=0123456789abcdef0123456789abcdef01234567 build/bin/carat-gen-config
}

# group_steps: the duplicated step the review of the Makefile found, the
# compile of carat-gen-config that make build has just done and make
# gen-config did again, is shared (make build stamps the binary it compiled
# with the key of make gen-config), and the checks before and after are
# listed in the design.
group_steps() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/steps
  fixture "$d"
  gc=build/bin/carat-gen-config
  make_run "$d" build
  same "make build passes" 0 "$?"
  same "make build compiles the editor and the generator once each" 2 "$(compiles "$d")"
  same "make build leaves the stamp of the generator's binary" "1 1" "$(bins_of "$d" $gc)"
  make_run "$d" gen-config
  same "make gen-config after a passing make build passes" 0 "$?"
  same "make gen-config after a passing make build compiles nothing" 2 "$(compiles "$d")"
  same "make gen-config after a passing make build says it skipped the compile" 1 "$(grep -c '^gen-config: .*up to date, no compile' "$d/out" | tr -d ' ')"
  # a changed file the generator loads: make gen-config compiles again
  touch -t 203001010000 "$d/lib/a.rb"
  make_run "$d" gen-config
  same "make gen-config after a changed file compiles again" 3 "$(compiles "$d")"
  touch -t 202001010000 "$d/lib/a.rb"
  make_run "$d" gen-config
  same "make gen-config after that compile skips" 3 "$(compiles "$d")"
  # a build that warns leaves no binary of the generator and no stamp
  echo warn > "$d/mode"
  touch "$d/bin/carat.rb"
  make_run "$d" build
  same "a make build that warns fails" 2 "$?"
  same "a make build that warns leaves no generator binary and no stamp" "0 0" "$(bins_of "$d" $gc)"
  echo ok > "$d/mode"
  make_run "$d" build
  same "the make build after it passes" 0 "$?"
  same "that make build leaves the generator's binary and its stamp" "1 1" "$(bins_of "$d" $gc)"
  n=$(compiles "$d")
  make_run "$d" gen-config
  same "make gen-config after it compiles nothing" "$n" "$(compiles "$d")"
  # a make build with nothing changed compiles nothing and keeps the stamp
  make_run "$d" build
  same "an unchanged make build compiles nothing" "$n" "$(compiles "$d")"
  make_run "$d" gen-config
  same "make gen-config after an unchanged make build skips" "$n" "$(compiles "$d")"

  # the design lists the checks before and after, equal, and what was shared
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## The review of the Makefile$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section The review of the Makefile"; fail=1; return; }
  stages=$(sed -n 's/^CHECK_STAGES := //p' "$root/Makefile")
  same "the design lists the stages before" "- stages before: $stages" "$(printf '%s\n' "$sec" | grep -e '^- stages before: ')"
  same "the design lists the stages after" "- stages after: $stages" "$(printf '%s\n' "$sec" | grep -e '^- stages after: ')"
  for check in 'the assertions of every test' 'every snapshot comparison' 'the analysis budget of each root' 'the guard of every compile'; do
    same "the design lists the check before and after: $check" 1 "$(printf '%s\n' "$sec" | grep -c -e "^- check kept: $check")"
  done
  same "the design says what is shared" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- shared: .*build.*gen-config')"
  same "the design lists the steps reviewed and kept" yes "$([ "$(printf '%s\n' "$sec" | grep -c -e '^- reviewed and kept: ')" -ge 3 ] && echo yes || echo no)"
}

# group_docs_makefile: docs/conventions.md's command table says what dev-build,
# test-build, bench-budget, types, and gen-config skip, and when, and what
# make build shares with gen-config.
group_docs_makefile() {
  doc=$root/docs/conventions.md
  for cmd in '`make dev-build`' '`make test-build`, `make test-run`' '`make bench-budget`' '`make types`' '`make gen-config`'; do
    row=$(grep -F -e "| $cmd |" "$doc")
    same "the command table has one row for $cmd" 1 "$(printf '%s\n' "$row" | grep -c . | tr -d ' ')"
    for word in 'up to date' 'skips' 'tools/up_to_date.sh' 'recompiles' 'no binary' 'no stamp'; do
      same "the row of $cmd says: $word" 1 "$(printf '%s\n' "$row" | grep -c -F -e "$word" | tr -d ' ')"
    done
  done
  row=$(grep -F -e '| `make build` |' "$doc")
  same "the row of make build says it stamps the generator for make gen-config" 1 "$(printf '%s\n' "$row" | grep -c -F -e 'carat-gen-config' | tr -d ' ')"
  row=$(grep -F -e '| `make config-current` |' "$doc")
  same "the row of make config-current says it skips the compile of gen-config" 1 "$(printf '%s\n' "$row" | grep -c -F -e 'up to date' | tr -d ' ')"
}

# group_figures_makefile: design.md records the seconds of the compile stages
# of make check and of make stages, an unchanged rerun, before and after the
# skips of tasks 3.1 to 3.3.
group_figures_makefile() {
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the Makefile review$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the Makefile review"; fail=1; return; }
  for what in 'make check' 'make stages' 'make dev-build' 'make test-build' 'make bench-budget' 'make gen-config'; do
    line=$(printf '%s\n' "$sec" | grep -e "^- $what: unchanged rerun: before [0-9.]* s, after [0-9.]* s")
    same "the section has the line of the unchanged rerun of $what" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
    before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
    after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
    same "the rerun of $what after the skip is faster than before" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b && b > 0) ? "yes" : "no" }')"
    same "the line of $what names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  done
}

# runner_fixture DIR: the fixture with the tests held by a shard, as the
# repository has them: shard 1 holds test/one.rb (a when line and a require),
# the other shards are empty.
runner_fixture() {
  d=$1
  fixture "$d"
  printf 'require_relative "../one"\ncase ARGV[0]\nwhen "one" then OneTest.main\nend\n' > "$d/test/runner/shard_1.rb"
  touch -t 202001010000 "$d/test/runner/shard_1.rb"
}

# built_runner DIR: a runner fixture whose shards are compiled by make
# test-build (four compiles of the stub) and whose dispatcher is written.
built_runner() {
  runner_fixture "$1"
  make_run "$1" test-build ANALYSIS_BOUNDS=
  same "the runner of the fixture builds" 0 "$?"
}

# group_runner_path: make test-one runs the test from build/test/run_all when
# the shard that holds it is up to date for every file the test loads: no
# compile, said so, the snapshot compared, the outputs under build/test-one
# and never the times.tsv of a run of the whole suite.
group_runner_path() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/runner-path
  built_runner "$d"
  same "test-build compiles the four shards" 4 "$(compiles "$d")"
  make_run "$d" test-one T=test/one.rb
  same "make test-one from a current runner passes" 0 "$?"
  same "it compiles nothing" 4 "$(compiles "$d")"
  same "it says the test runs from the runner" 1 "$(grep -c '^test-one: test/one.rb runs from the runner build/test/run_all_1, up to date for every file it loads$' "$d/out" | tr -d ' ')"
  same "it compares the snapshot" 1 "$(grep -c '^ok   one.rb$' "$d/out" | tr -d ' ')"
  same "it leaves no binary of the test alone" no "$([ -e "$d/build/test-one/one" ] && echo yes || echo no)"
  same "it keeps the output of the test under build/test-one" yes "$([ -e "$d/build/test-one/one.out" ] && echo yes || echo no)"
  same "it writes no times.tsv beside the runner" no "$([ -e "$d/build/test/times.tsv" ] && echo yes || echo no)"
  same "it writes the times.tsv of the call under build/test-one" yes "$([ -e "$d/build/test-one/times.tsv" ] && echo yes || echo no)"
  make_run "$d" test-one T=test/one.rb
  same "an unchanged rerun passes the same way" 0 "$?"
  same "an unchanged rerun compiles nothing" 4 "$(compiles "$d")"
  same "an unchanged rerun says the test runs from the runner" 1 "$(grep -c '^test-one: test/one.rb runs from the runner' "$d/out" | tr -d ' ')"
  # a file outside what the test loads changes nothing
  : > "$d/lib/other.rb"
  touch -t 203001010000 "$d/lib/other.rb"
  make_run "$d" test-one T=test/one.rb
  same "a newer file the test does not load still runs from the runner" 4 "$(compiles "$d")"
  # the snapshot is compared on every call
  echo "unexpected" > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "a snapshot that differs fails a run from the runner" 2 "$?"
  same "a snapshot that differs is named" 1 "$(grep -c '^FAIL one.rb' "$d/out" | tr -d ' ')"
  same "the failed comparison compiled nothing" 4 "$(compiles "$d")"
}

# group_single_path: make test-one compiles the test alone when the shard is
# not up to date for it, naming why: the test, a file it loads, or the shard's
# program is newer than the shard's stamp, a flag, the pin, or Spinel changed,
# or the runner or the shard's binary is missing, failed, or warned; and a
# test the runner does not hold never passes from it.
group_single_path() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/single-path
  # each file that makes the shard stale compiles the test alone, and the
  # compile takes the edit: with the file old again the runner is current again
  built_runner "$d"
  n=$(compiles "$d")
  for f in test/one.rb lib/a.rb lib/b.rb test/runner/shard_1.rb; do
    touch -t 203001010000 "$d/$f"
    make_run "$d" test-one T=test/one.rb
    same "a newer $f passes" 0 "$?"
    # the program of the shard is no file the test loads: the binary of the
    # test alone from the call before is still current for it
    case $f in test/runner/*) ;; *) n=$((n + 1)) ;; esac
    same "a newer $f compiles the test alone, or skips it when its own binary is current" "$n" "$(compiles "$d")"
    same "a newer $f says it is not from the runner and names the file" 1 "$(grep -c "^test-one: not from the runner: stale: .*$f" "$d/out" | tr -d ' ')"
    same "a newer $f leaves the binary of the test alone and its stamp" "1 1" "$(bins_of "$d" build/test-one/one)"
    same "a newer $f compares the snapshot" 1 "$(grep -c '^ok   one.rb$' "$d/out" | tr -d ' ')"
    touch -t 202001010000 "$d/$f"
    make_run "$d" test-one T=test/one.rb
    same "with $f old again the test runs from the runner" "$n" "$(compiles "$d")"
    same "with $f old again it says so" 1 "$(grep -c '^test-one: test/one.rb runs from the runner' "$d/out" | tr -d ' ')"
  done
  # a flag, the pin, and Spinel are part of the shard's key
  make_run "$d" test-one T=test/one.rb TEST_OPT=1
  n=$((n + 1))
  same "a changed flag compiles the test alone" "$n" "$(compiles "$d")"
  make_run "$d" test-one T=test/one.rb TEST_OPT=1
  same "the changed flag again skips the compile of the test alone" "$n" "$(compiles "$d")"
  same "the changed flag again says it skipped" 1 "$(grep -c '^test-one: .*up to date, no compile' "$d/out" | tr -d ' ')"
  make_run "$d" test-one T=test/one.rb SPINEL_REF=0123456789abcdef0123456789abcdef01234567
  n=$((n + 1))
  same "a changed pin compiles the test alone" "$n" "$(compiles "$d")"
  echo "spinel unreleased (cccccccccc) [gcc 13 (cc)]" > "$d/version"
  make_run "$d" test-one T=test/one.rb
  n=$((n + 1))
  same "another Spinel compiles the test alone" "$n" "$(compiles "$d")"
  same "another Spinel is not from the runner" 1 "$(grep -c '^test-one: not from the runner' "$d/out" | tr -d ' ')"

  # the runner missing, and its shard's binary missing
  built_runner "$d"
  n=$(compiles "$d")
  rm -f "$d/build/test/run_all"
  make_run "$d" test-one T=test/one.rb
  n=$((n + 1))
  same "a missing runner compiles the test alone" "$n" "$(compiles "$d")"
  same "a missing runner is named" 1 "$(grep -c '^test-one: not from the runner: no runner at build/test/run_all$' "$d/out" | tr -d ' ')"
  built_runner "$d"
  n=$(compiles "$d")
  rm -f "$d/build/test/run_all_1"
  make_run "$d" test-one T=test/one.rb
  n=$((n + 1))
  same "a missing shard binary compiles the test alone" "$n" "$(compiles "$d")"

  # a runner whose build did not finish: a shard compiled again (its stamp is
  # newer than the dispatcher of the build before), the others did not
  built_runner "$d"
  n=$(compiles "$d")
  touch -t 203001010000 "$d/lib/a.rb"
  make_run "$d" test-build-shard-1 ANALYSIS_BOUNDS=
  same "one shard compiled alone passes" 0 "$?"
  touch -t 202001010000 "$d/lib/a.rb"
  n=$((n + 1))
  make_run "$d" test-one T=test/one.rb
  same "make test-one after an unfinished test-build passes" 0 "$?"
  same "make test-one after an unfinished test-build compiles the test alone" "$((n + 1))" "$(compiles "$d")"
  same "make test-one after an unfinished test-build names the dispatcher" 1 "$(grep -c '^test-one: not from the runner: .*build/test/run_all is older than build/test/run_all_1.stamp' "$d/out" | tr -d ' ')"
  make_run "$d" test-build ANALYSIS_BOUNDS=
  make_run "$d" test-one T=test/one.rb
  same "make test-one after the test-build finished runs from the runner" 1 "$(grep -c '^test-one: test/one.rb runs from the runner' "$d/out" | tr -d ' ')"

  # a runner whose build warned or failed left no shard binary: the test alone
  built_runner "$d"
  touch -t 203001010000 "$d/lib/a.rb"
  echo warn > "$d/mode"
  make_run "$d" test-build ANALYSIS_BOUNDS=
  same "a test-build that warns fails" 2 "$?"
  same "a test-build that warns leaves no shard binary" "0 0" "$(bins_of "$d" build/test/run_all_1 build/test/run_all_2 build/test/run_all_3 build/test/run_all_4)"
  make_run "$d" test-one T=test/one.rb
  same "make test-one after a warned runner fails on the warning" 2 "$?"
  same "make test-one after a warned runner runs no test" 0 "$(grep -c '^ok ' "$d/out" | tr -d ' ')"
  same "make test-one after a warned runner leaves no binary and no stamp" "0 0" "$(bins_of "$d" build/test-one/one)"
  echo fail > "$d/mode"
  make_run "$d" test-build ANALYSIS_BOUNDS=
  make_run "$d" test-one T=test/one.rb
  same "make test-one after a failed runner fails" 2 "$?"
  same "make test-one after a failed runner runs no test" 0 "$(grep -c '^ok ' "$d/out" | tr -d ' ')"
  echo ok > "$d/mode"
  make_run "$d" test-one T=test/one.rb
  same "make test-one after the failures passes, from its own compile" 0 "$?"
  same "that run compares the snapshot" 1 "$(grep -c '^ok   one.rb$' "$d/out" | tr -d ' ')"

  # a test the runner does not hold never passes from it
  built_runner "$d"
  printf '#!/bin/sh\necho "run_all: unknown test \\"$1\\"" >&2\nexit 2\n' > "$d/build/test/run_all"
  chmod +x "$d/build/test/run_all"
  make_run "$d" test-one T=test/one.rb
  same "a runner that does not hold the test fails" 2 "$?"
  same "the runner that does not hold the test is named as a failure" 1 "$(grep -c '^FAIL one.rb (exit 2)' "$d/out" | tr -d ' ')"
  same "no test passed from the runner that does not hold it" 0 "$(grep -c '^ok ' "$d/out" | tr -d ' ')"
  # a test in no shard is compiled alone, and says why
  : > "$d/test/two.rb"
  : > "$d/test/two.rb.expected"
  touch -t 202001010000 "$d/test/two.rb" "$d/test/two.rb.expected"
  n=$(compiles "$d")
  make_run "$d" test-one T=test/two.rb
  same "a test in no shard passes from its own compile" 0 "$?"
  same "a test in no shard compiles alone" "$((n + 1))" "$(compiles "$d")"
  same "a test in no shard says so" 1 "$(grep -c '^test-one: not from the runner: test/two.rb is in no shard$' "$d/out" | tr -d ' ')"
}

# group_both_paths: the output of the test equals its snapshot byte for byte
# on both paths, the runner and the compile of the test alone, and a call that
# fails says which path ran and where its output is.
group_both_paths() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  d=$work/both-paths
  runner_fixture "$d"
  printf 'result\n' > "$d/output"
  printf 'result\n' > "$d/test/one.rb.expected"
  touch -t 202001010000 "$d/output" "$d/test/one.rb.expected"
  make_run "$d" test-build ANALYSIS_BOUNDS=
  # the runner path
  make_run "$d" test-one T=test/one.rb
  same "the runner path passes on equal bytes" 0 "$?"
  same "the runner path ran" 1 "$(grep -c '^test-one: test/one.rb runs from the runner' "$d/out" | tr -d ' ')"
  same "the output of the runner path is the snapshot, byte for byte" yes "$(cmp -s "$d/build/test-one/one.out" "$d/test/one.rb.expected" && echo yes || echo no)"
  printf 'result' > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "the runner path fails on a missing final newline" 2 "$?"
  same "the runner path says it failed from the runner and where its output is" 1 "$(grep -c '^test-one: test/one.rb failed from the runner build/test/run_all_1; its output is build/test-one/one.out$' "$d/out" | tr -d ' ')"
  printf 'result \n' > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "the runner path fails on a changed byte" 2 "$?"
  printf 'result\n' > "$d/test/one.rb.expected"
  # the compile of the test alone
  touch -t 203001010000 "$d/lib/a.rb"
  make_run "$d" test-one T=test/one.rb
  same "the path of the test alone passes on equal bytes" 0 "$?"
  same "the path of the test alone ran" 1 "$(grep -c '^test-one: not from the runner' "$d/out" | tr -d ' ')"
  same "the output of the path of the test alone is the snapshot, byte for byte" yes "$(cmp -s "$d/build/test-one/one.out" "$d/test/one.rb.expected" && echo yes || echo no)"
  printf 'result' > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "the path of the test alone fails on a missing final newline" 2 "$?"
  same "the path of the test alone says it failed from its own compile and where its output is" 1 "$(grep -c '^test-one: test/one.rb failed from its own compile build/test-one/one; its output is build/test-one/one.out$' "$d/out" | tr -d ' ')"
  printf 'result \n' > "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "the path of the test alone fails on a changed byte" 2 "$?"
  # a snapshot that is missing fails on both paths
  rm -f "$d/test/one.rb.expected"
  make_run "$d" test-one T=test/one.rb
  same "a missing snapshot fails the path of the test alone" 2 "$?"
  touch -t 202001010000 "$d/lib/a.rb"
  make_run "$d" test-one T=test/one.rb
  same "a missing snapshot fails the runner path" 2 "$?"
  same "a missing snapshot is named" 1 "$(grep -c 'no snapshot test/one.rb.expected' "$d/out" | tr -d ' ')"
}

# group_docs_runner: docs/conventions.md says which path make test-one runs
# and when, in the command table and where the test runner is described.
group_docs_runner() {
  doc=$root/docs/conventions.md
  row=$(grep -F -e '| `make test-one T=test/NAME.rb` |' "$doc")
  same "the command table has one row for make test-one" 1 "$(printf '%s\n' "$row" | grep -c . | tr -d ' ')"
  for word in 'build/test/run_all' 'shard' 'up to date for every file' 'compiles the test alone' 'the runner is missing' 'did not finish' 'in no shard' 'never passes' 'build/test-one' 'byte for byte'; do
    same "the row of make test-one says: $word" 1 "$(printf '%s\n' "$row" | grep -c -F -e "$word" | tr -d ' ')"
  done
  same "the description of the runner no longer says make test-one compiles one test on its own, for quick iteration" 0 "$(grep -c -F -e 'compiles one test on its own, for quick iteration' "$doc" | tr -d ' ')"
  same "the description of the runner says where make test-one runs a test from" 1 "$(grep -c -F -e 'make test-one T=test/NAME.rb` runs one test from the runner' "$doc" | tr -d ' ')"
  same "the stage list paragraph no longer says make test-one compiles and runs one test on its own" 0 "$(grep -c -F -e 'make test-one T=test/NAME.rb` compiles and runs one test on its own' "$doc" | tr -d ' ')"
}

# group_figures_runner: design.md records the seconds of each path of make
# test-one, from the runner and by the compile of the test alone.
group_figures_runner() {
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the runner path$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the runner path"; fail=1; return; }
  for t in domain_buffer editor_motions; do
    line=$(printf '%s\n' "$sec" | grep -e "^- make test-one T=test/$t.rb: runner path [0-9.]* s, own compile [0-9.]* s, own compile skipped [0-9.]* s")
    same "the section has the line of the paths of $t" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
    runner=$(printf '%s\n' "$line" | sed -n 's/.*runner path \([0-9.]*\) s.*/\1/p')
    own=$(printf '%s\n' "$line" | sed -n 's/.*own compile \([0-9.]*\) s,.*/\1/p')
    same "the runner path of $t is faster than the compile alone" yes "$(awk -v r="${runner:-1}" -v o="${own:-0}" 'BEGIN { print (r < o && o > 0) ? "yes" : "no" }')"
    same "the line of $t names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  done
  same "the section says an edit makes the runner stale and the compile alone runs" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- an edit of a file the test loads')"
  same "the section says when the runner path gains" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- the gain of the runner path')"
}

# group_guard_key: the stamp holds the content of the guard of the compile
# (tools/spinel_warnings.sh) and of the check itself (tools/up_to_date.sh), so
# a guard changed after a binary was stamped makes it stale: the compiles of
# dev-build, test-build, bench-budget, types, and gen-config run again, and
# make test-one compiles its test again. The fixture holds a copy of tools
# whose guard is edited, and no file the edit touches is in a load graph.
group_guard_key() {
  [ -f "$here/up_to_date.sh" ] || { echo "fail: tools/up_to_date.sh does not exist"; fail=1; return; }
  # the check alone: a copy of the two scripts, stamped, then the guard edited
  d=$work/guard-check
  fixture "$d"
  rm "$d/tools"
  mkdir "$d/tools"
  cp "$here/up_to_date.sh" "$here/spinel_warnings.sh" "$d/tools/"
  mkdir -p "$d/build"
  printf '#!/bin/sh\n' > "$d/build/one"
  in_fixture "$d" sh tools/up_to_date.sh stamp build/one test/one.rb key
  same "a stamp and a check of the same guard say up to date" "up to date" "$(in_fixture "$d" sh tools/up_to_date.sh check build/one test/one.rb key 2> /dev/null | sed -n 1p)"
  printf '# a tighter guard\n' >> "$d/tools/spinel_warnings.sh"
  same "a guard changed after the stamp is stale" "stale" "$(in_fixture "$d" sh tools/up_to_date.sh check build/one test/one.rb key 2> /dev/null | sed -n 1p | cut -d: -f1)"
  in_fixture "$d" sh tools/up_to_date.sh stamp build/one test/one.rb key
  same "the stamp after the change says up to date" "up to date" "$(in_fixture "$d" sh tools/up_to_date.sh check build/one test/one.rb key 2> /dev/null | sed -n 1p)"
  printf '# a changed check\n' >> "$d/tools/up_to_date.sh"
  same "a check changed after the stamp is stale" "stale" "$(in_fixture "$d" sh tools/up_to_date.sh check build/one test/one.rb key 2> /dev/null | sed -n 1p | cut -d: -f1)"
  # the targets: each compile again after the guard changed, and none before
  for spec in "dev-build 1" "test-build 4" "bench-budget 1" "types 1" "gen-config 1" "test-one 1"; do
    target=${spec% *} want=${spec#* }
    d=$work/guard-$target
    fixture "$d"
    rm "$d/tools"
    cp -R "$root/tools" "$d/tools"
    find "$d/tools" -type f -exec touch -t 202001010000 {} +
    arg=
    [ "$target" = test-one ] && arg=T=test/one.rb
    make_run "$d" "$target" $arg TEST_OPT=1 ANALYSIS_BOUNDS= SPINEL_REF=0123456789abcdef0123456789abcdef01234567
    same "$target: the first call passes" 0 "$?"
    first=$(compiles "$d")
    make_run "$d" "$target" $arg TEST_OPT=1 ANALYSIS_BOUNDS= SPINEL_REF=0123456789abcdef0123456789abcdef01234567
    same "$target: an unchanged rerun compiles nothing" "$first" "$(compiles "$d")"
    printf '# a tighter guard\n' >> "$d/tools/spinel_warnings.sh"
    touch -t 202001010000 "$d/tools/spinel_warnings.sh"
    make_run "$d" "$target" $arg TEST_OPT=1 ANALYSIS_BOUNDS= SPINEL_REF=0123456789abcdef0123456789abcdef01234567
    same "$target: the rerun after a changed guard passes" 0 "$?"
    same "$target: a changed guard compiles again" "$((first * 2))" "$(compiles "$d")"
  done
}

groups=${*:-check stamp test-one docs-one figures-one dev-compile types-gen-config steps docs-makefile figures-makefile runner-path single-path both-paths docs-runner figures-runner guard-key}
for g in $groups; do
  case $g in
    check) group_check ;;
    stamp) group_stamp ;;
    test-one) group_test_one ;;
    docs-one) group_docs_one ;;
    figures-one) group_figures_one ;;
    dev-compile) group_dev_compile ;;
    types-gen-config) group_types_gen_config ;;
    steps) group_steps ;;
    docs-makefile) group_docs_makefile ;;
    figures-makefile) group_figures_makefile ;;
    runner-path) group_runner_path ;;
    single-path) group_single_path ;;
    both-paths) group_both_paths ;;
    docs-runner) group_docs_runner ;;
    figures-runner) group_figures_runner ;;
    guard-key) group_guard_key ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   up to date: $groups"; fi
exit "$fail"
