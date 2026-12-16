#!/bin/sh
# Tests the build parts build-repeats left (the change compile-root-cause):
# each of the four parts, make build, the tdd proof, make diagnose, and the
# subsets of tools/workflow_test.sh that make tools-test runs twice, is
# measured as main leaves it, in seconds, and the design says whether main
# gives it already or leaves it; each part left is then changed, and a row
# fails before its change.
# Usage: sh tools/build_wiring_test.sh [GROUP...]   with no group, every group runs;
# groups: measured fresh inputs subsets tdd diagnose
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-build-wiring-test.XXXXXX")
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

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# design_file: the design of the change compile-root-cause, open or archived.
design_file() {
  d="$repo/openspec/changes/compile-root-cause/design.md"
  [ -f "$d" ] || d=$(ls "$repo"/openspec/changes/archive/*-compile-root-cause/design.md 2> /dev/null | head -1)
  echo "$d"
}

# group_measured: the design holds each of the four parts as main leaves it,
# in seconds of a verify run at the pin, and says for each whether main gives
# it (the tdd proof, memoized by build-repeats) or leaves it (the others); a
# part main gives is recorded and not changed, so the row reads the memo in
# tools/workflow.sh.
group_measured() {
  sec=$(section "$(design_file)" "The build parts as main leaves them")
  same "the design has the section" 1 "$(count "$sec" '^## The build parts as main leaves them$')"
  same "the section names the pin" 1 "$(count "$sec" '^- Pin and load: .*d6d4a5f0')"
  for part in 'make build' 'The tdd proof' 'make diagnose' 'tools-test'; do
    same "the section has the bullet $part" 1 "$(count "$sec" "^- $part [(](given|left)[)]: .{60,}")"
    same "the bullet $part gives its seconds" 1 "$(printf '%s\n' "$sec" | grep -E "^- $part " | head -1 | grep -c -E '[0-9]+(\.[0-9]+)? s')"
  done
  for part in 'make build' 'make diagnose' 'tools-test'; do
    same "main leaves $part" 1 "$(count "$sec" "^- $part [(]left[)]: ")"
  done
  same "main gives the tdd proof" 1 "$(count "$sec" '^- The tdd proof [(]given[)]: ')"
  same "tools/workflow.sh memoizes the tdd verdicts under build/workflow/memo" 1 "$(grep -c -F 'build/workflow/memo/' "$repo/tools/workflow.sh" | awk '{ print ($1 > 0) ? 1 : 0 }')"
}

# stub_tree DIR: a tree make build can run in with a stub toolchain: the
# Makefile and tools of the repository (linked), a program, a library file, and
# spin.toml, and a toolchain whose spinel counts its calls in DIR/out/calls and
# writes the binary it is asked for.
stub_tree() {
  d=$1
  mkdir -p "$d/bin" "$d/carat" "$d/out" "$d/tc/bin"
  ln -s "$repo/Makefile" "$d/Makefile"
  ln -s "$repo/tools" "$d/tools"
  echo 'puts 1' > "$d/bin/carat.rb"
  echo 'X = 1' > "$d/carat/a.rb"
  printf '[package]\nname = "carat"\n' > "$d/spin.toml"
  cat > "$d/tc/bin/spinel" <<EOF
#!/bin/sh
out=
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out=\$2; shift; done
echo call >> "$d/out/calls"
[ -n "\$out" ] && { : > "\$out"; chmod +x "\$out"; }
exit 0
EOF
  cat > "$d/tc/bin/spin" <<EOF
#!/bin/sh
[ "\$1" = build ] && exec spinel bin/carat.rb -o "$d/out/carat"
exit 0
EOF
  chmod +x "$d/tc/bin/spinel" "$d/tc/bin/spin"
}

# stub_build DIR [VAR=VALUE...]: make build in the stub tree.
stub_build() {
  d=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -C "$d" PREFIX="$d/tc" "$@" \
    BUILD_LOG="$d/out/release.log" BUILD_BINS="$d/out/carat" BUILD_STAMP="$d/out/build.stamp" build 2>&1
}

# calls DIR: how many times the stub spinel ran.
calls() {
  if [ -f "$1/out/calls" ]; then wc -l < "$1/out/calls" | tr -d ' '; else echo 0; fi
}

# group_fresh: make build compiles again only when something it compiles
# changed. spin build with flags never takes a binary for up to date (spin
# skips a build only when it is given no flags, and every compile of carat
# carries RBS_FLAGS), so the Makefile keeps its own stamp, written after a
# build that passed and removed before one starts. A second make build with
# unchanged sources does not invoke spinel; a changed source, a changed flag,
# a newer toolchain, a missing binary, and a failed build each build again.
group_fresh() {
  t="$work/fresh"
  stub_tree "$t"
  stub_build "$t" > "$work/fresh1.out"
  same "the first make build invokes spinel once" 1 "$(calls "$t")"
  same "the first make build prints where the binary is" 1 "$(count "$(cat "$work/fresh1.out")" '^Built ')"
  stub_build "$t" > "$work/fresh2.out"
  same "a second make build with unchanged sources does not invoke spinel" 1 "$(calls "$t")"
  same "a second make build still prints where the binary is" 1 "$(count "$(cat "$work/fresh2.out")" '^Built ')"
  same "a second make build says it is up to date" 1 "$(count "$(cat "$work/fresh2.out")" 'up to date')"
  # a source newer than the stamp builds again
  touch -d '2 days ago' "$t/out/build.stamp"
  touch "$t/carat/a.rb"
  stub_build "$t" > /dev/null
  same "a changed library file builds again" 2 "$(calls "$t")"
  touch -d '2 days ago' "$t/out/build.stamp"
  touch "$t/bin/carat.rb"
  stub_build "$t" > /dev/null
  same "a changed program builds again" 3 "$(calls "$t")"
  stub_build "$t" > /dev/null
  same "an unchanged tree after a build does not build" 3 "$(calls "$t")"
  # a changed flag builds again, and the flag is kept for the next run
  stub_build "$t" RBS_FLAGS=--warn-widen > /dev/null
  same "a changed flag builds again" 4 "$(calls "$t")"
  stub_build "$t" RBS_FLAGS=--warn-widen > /dev/null
  same "the same changed flag does not build again" 4 "$(calls "$t")"
  # a newer toolchain builds again
  touch -d '2 days ago' "$t/out/build.stamp"
  touch "$t/tc/bin/spinel"
  stub_build "$t" > /dev/null
  same "a newer spinel builds again" 5 "$(calls "$t")"
  # a missing binary builds again
  rm -f "$t/out/carat"
  stub_build "$t" > /dev/null
  same "a missing binary builds again" 6 "$(calls "$t")"
  # a build that warns leaves no stamp and no binary, so the next one builds
  rm -f "$t/out/carat" "$t/out/build.stamp"
  printf '#!/bin/sh\necho call >> "%s/out/calls"\necho "spinel: x.rb:1:1: warning: a stub warning" >&2\nexit 0\n' "$t" > "$t/tc/bin/spinel"
  stub_build "$t" > /dev/null
  same "a build that warns leaves no stamp" 0 "$([ -f "$t/out/build.stamp" ] && echo 1 || echo 0)"
  same "a build that warns leaves no binary" 0 "$([ -e "$t/out/carat" ] && echo 1 || echo 0)"
  before=$(calls "$t")
  stub_build "$t" > /dev/null
  same "the build after a failed one builds again" $((before + 1)) "$(calls "$t")"
}

# group_inputs: bin/carat.rb requires the top-level carat.rb, the require graph
# and the plugin list, which lies beside the carat directory and not under it,
# so a change to carat.rb alone builds again, and a build with nothing changed
# does not.
group_inputs() {
  t="$work/inputs"
  stub_tree "$t"
  echo 'require_relative "carat/a"' > "$t/carat.rb"
  stub_build "$t" > /dev/null
  same "the first make build invokes spinel once" 1 "$(calls "$t")"
  stub_build "$t" > /dev/null
  same "a second make build with unchanged sources does not invoke spinel" 1 "$(calls "$t")"
  # every input and directory older than the stamp, so only carat.rb is newer
  touch -d '3 days ago' "$t/bin" "$t/bin/carat.rb" "$t/carat" "$t/carat/a.rb" "$t/carat.rb" "$t/spin.toml" "$t/tc/bin/spinel"
  touch -d '2 days ago' "$t/out/build.stamp"
  touch "$t/carat.rb"
  stub_build "$t" > /dev/null
  same "a changed carat.rb builds again" 2 "$(calls "$t")"
  stub_build "$t" > /dev/null
  same "an unchanged tree after that build does not build" 2 "$(calls "$t")"
}

# group_subsets: make tools-test runs tools/workflow_test.sh once with no
# group, which runs every group of its default list, so a row that names
# groups of that list repeats them. The rows that name groups name only those
# the default run leaves out (the one-time checks of a migration, run only by
# name), no group is named in two rows, and the one every-group row stays.
group_subsets() {
  wt="$repo/tools/workflow_test.sh"
  tt="$repo/tools/tools_test.sh"
  default=$(sed -n 's/^for g in ${\*:-\(.*\)}; do$/\1/p' "$wt" | tr '_' '-')
  same "the default list of tools/workflow_test.sh is found" 1 "$([ -n "$default" ] && echo 1 || echo 0)"
  rows=$(grep -F 'sh "$here/workflow_test.sh"' "$tt")
  same "tools-test runs the workflow tests in one every-group row" 1 "$(printf '%s\n' "$rows" | grep -c -E 'sh "\$here/workflow_test[.]sh"$')"
  named=$(printf '%s\n' "$rows" | grep -v -E 'sh "\$here/workflow_test[.]sh"$' | sed 's/.*sh "$here\/workflow_test[.]sh" //' | tr ' ' '\n' | tr '_' '-' | grep -v '^$')
  repeated=
  for g in $named; do
    case " $default " in *" $g "*) repeated="$repeated $g" ;; esac
  done
  same "no row names a group the every-group row runs" "" "$repeated"
  twice=$(printf '%s\n' "$named" | sort | uniq -d | tr '\n' ' ')
  same "no group is named in two rows" "" "$twice"
  same "the one-time groups stay in a row of their own" 1 "$(printf '%s\n' "$named" | grep -c -x -e 'tidy3' -e 'v1-records' | awk '{ print ($1 == 2) ? 1 : 0 }')"
  # the default list runs each group once
  dup=$(printf '%s\n' "$default" | tr ' ' '\n' | sort | uniq -d | tr '\n' ' ')
  same "the default list names no group twice" "" "$dup"
  # the registry group reads the every-group row, not a subset
  same "the tdd-registry group names no subset row" 0 "$(grep -c -F 'workflow_test.sh" tdd-shared' "$wt")"
}

# group_tdd: the tdd proof runs only for the tasks whose commits changed,
# because build-repeats memoized it: a verdict is keyed by the commit, the
# normalized command, the compiler's digest, and the pin, so a task whose
# commits and command are the same reads its verdict and runs nothing. Main
# gives that, so nothing is changed: the design records the key, the hit, the
# seconds, and that no change was made, and the memo's rows of
# tools/workflow_test.sh pass (a hit skips the run, the key holds the commit).
group_tdd() {
  sec=$(section "$(design_file)" "The tdd proof, as the memo gives it")
  same "the design has the section" 1 "$(count "$sec" '^## The tdd proof, as the memo gives it$')"
  for label in Key Hit Seconds Change; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{40,}")"
  done
  bullet=$(printf '%s\n' "$sec" | grep -E '^- Key: ' | head -1)
  for word in 'commit' 'normalized command' 'build/workflow/memo/' 'sha256' 'pin'; do
    same "the Key bullet names $word" 1 "$(printf '%s\n' "$bullet" | grep -c -F -e "$word")"
  done
  same "the Seconds bullet gives seconds" 1 "$(printf '%s\n' "$sec" | grep -E '^- Seconds: ' | head -1 | grep -c -E '[0-9]+ s')"
  same "the Change bullet says none" 1 "$(printf '%s\n' "$sec" | grep -E '^- Change: ' | head -1 | grep -c -F 'none')"
  same "tools/workflow.sh says a verdict is keyed by the commit" 1 "$(grep -c -F 'keyed by the commit' "$repo/tools/workflow.sh" | awk '{ print ($1 > 0) ? 1 : 0 }')"
  same "the memo rows of tools/workflow_test.sh pass" 0 "$(sh "$repo/tools/workflow_test.sh" tdd-memo-hit tdd-memo-key > /dev/null 2>&1; echo $?)"
}

# diag_tree DIR: a tree make diagnose can run in with a stub toolchain: the
# stub spinel logs its arguments in DIR/out/spinel.log, prints the report lines
# of a compile and writes its output, spin prints no flags, and the stub
# spinel-doctor logs the root and the legs it is told to skip in
# DIR/out/doctor.log and prints clean.
diag_tree() {
  d=$1
  mkdir -p "$d/bin" "$d/carat" "$d/test/runner" "$d/out" "$d/tc/bin"
  ln -s "$repo/Makefile" "$d/Makefile"
  ln -s "$repo/tools" "$d/tools"
  echo 'puts 1' > "$d/bin/carat.rb"
  echo 'X = 1' > "$d/carat/a.rb"
  echo 'puts 2' > "$d/test/runner/run_all.rb"
  for k in 1 2 3 4; do echo "puts $k" > "$d/test/runner/shard_$k.rb"; done
  : > "$d/carat.rb"
  cat > "$d/tc/bin/spinel" <<EOF
#!/bin/sh
# the questions of tools/up_to_date.sh (the version, the load graph) are no compile: not logged
case " \$* " in *" --version "* | *" --dump-load-graph "*) exit 0 ;; esac
echo "\$*" >> "$d/out/spinel.log"
out=
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out=\$2; shift; done
[ -n "\$out" ] && { : > "\$out"; chmod +x "\$out"; }
[ -n "\${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=1.0\nspinel-timing: phase=analysis ms=1.0\nspinel-timing: phase=analysis_renarrow rounds=0\n' >&2
exit 0
EOF
  cat > "$d/tc/bin/spin" <<EOF
#!/bin/sh
exit 0
EOF
  cat > "$d/tc/bin/spinel-doctor" <<EOF
#!/bin/sh
skip=
root=
while [ \$# -gt 0 ]; do
  case \$1 in
    --skip) skip=\$2; shift ;;
    --quiet) ;;
    --) break ;;
    *) root=\$1 ;;
  esac
  shift
done
echo "\$root skip=\$skip" >> "$d/out/doctor.log"
echo "spinel-doctor: clean"
EOF
  chmod +x "$d/tc/bin/spinel" "$d/tc/bin/spin" "$d/tc/bin/spinel-doctor"
}

# diag DIR: make diagnose in the diag tree.
diag() {
  d=$1
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -C "$d" PREFIX="$d/tc" \
    TEST_BIN="$d/out/run_all" DIAGNOSE_LOG="$d/out/warnings.log" diagnose 2>&1
}

# runner_compiles DIR: the compiles of the test runner the stub spinel saw,
# as the compiles of its first shard, since make test-build compiles each of
# the four shards once.
runner_compiles() {
  if [ -f "$1/out/spinel.log" ]; then grep -c -F 'shard_1.rb' "$1/out/spinel.log"; else echo 0; fi
}

# group_diagnose: make diagnose analyzed the runner again, three times in the
# doctor (its build, its C, and its signatures), for legs that make test-build
# already runs on the same root: the build, the unsupported constructs, the
# unresolved calls (SPINEL_WARN_UNRESOLVED), and the requires. It reads the
# report test-build wrote instead (the guard fails its warnings), compiles the
# runner through make test-build only when that report is missing or older
# than a source, and tells the doctor to skip those legs for the runner, so
# the doctor's compiles of the runner are the ones its inference and advice
# legs need. The other roots keep every leg but the behavior one.
group_diagnose() {
  t="$work/diagnose"
  diag_tree "$t"
  diag "$t" > "$work/diagnose1.out"
  same "make diagnose passes on clean stubs" 1 "$(count "$(cat "$work/diagnose1.out")" '^spinel-doctor: clean$' | awk '{ print ($1 > 0) ? 1 : 0 }')"
  same "the doctor ran on bin/carat.rb with every leg but the behavior one" 1 "$(count "$(cat "$t/out/doctor.log")" '^bin/carat[.]rb skip=behavior$')"
  runner_skip=$(sed -n 's/^test\/runner\/run_all[.]rb skip=//p' "$t/out/doctor.log")
  for leg in behavior build unsupported unresolved requires; do
    same "the doctor skips the leg $leg on the runner" 1 "$(printf '%s\n' "$runner_skip" | tr ',' '\n' | grep -c -x "$leg")"
  done
  for leg in inference advice; do
    same "the doctor keeps the leg $leg on the runner" 0 "$(printf '%s\n' "$runner_skip" | tr ',' '\n' | grep -c -x "$leg")"
  done
  same "no report: make diagnose compiled the runner once, through make test-build" 1 "$(runner_compiles "$t")"
  same "make test-build left its report" 1 "$([ -f "$t/out/run_all.timing" ] && echo 1 || echo 0)"
  # a current report is reused: no compile of the runner
  touch -d '2 days ago' "$t/carat/a.rb" "$t/carat.rb" "$t/test/runner/run_all.rb"
  diag "$t" > /dev/null
  same "a current report is reused: the runner is not compiled again" 1 "$(runner_compiles "$t")"
  # a source newer than the report: the report is stale, so test-build runs
  touch "$t/carat/a.rb"
  diag "$t" > /dev/null
  same "a stale report is made again by make test-build" 2 "$(runner_compiles "$t")"
  # a warning in the report fails diagnose with no compile
  printf 'spinel: x.rb:1:1: warning: a stub warning\n' >> "$t/out/run_all.timing"
  diag "$t" > "$work/diagnose2.out"
  status=$?
  same "a warning in the reused report fails make diagnose, named once" 1 "$(count "$(cat "$work/diagnose2.out")" 'Spinel printed 1 warning')"
  same "a warning in the reused report does not compile the runner again" 2 "$(runner_compiles "$t")"
  same "the reused report's warning is the line it holds" 1 "$(count "$(cat "$work/diagnose2.out")" 'a stub warning')"
  same "a warning in the reused report makes make diagnose exit nonzero" 1 "$([ "$status" -ne 0 ] && echo 1 || echo 0)"
}

groups=${*:-measured fresh inputs subsets tdd diagnose}
for g in $groups; do
  case $g in
    fresh) group_fresh ;;
    inputs) group_inputs ;;
    subsets) group_subsets ;;
    tdd) group_tdd ;;
    diagnose) group_diagnose ;;
    measured) group_measured ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   build wiring: $g"
done
