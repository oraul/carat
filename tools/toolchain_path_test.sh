#!/bin/sh
# Tests that the test scripts of the change compile-root-cause find the
# toolchain on their own: each runs spinel and spin by bare name, so each
# puts PREFIX/bin (tmp/.toolchain/bin when PREFIX is not set) on its own PATH,
# the way tools/rbs_strict_test.sh does, and passes when it is run alone, as
# the proof of tools/workflow.sh tdd runs it in a throwaway worktree, not only
# under make, whose PATH holds PREFIX/bin. Each script runs a group that
# compiles against a stub toolchain, with a PATH that holds no spinel and no
# spin, and the stub's log must show the call. The tasks.md of the archived
# change begins the test command of each task that runs one of them with the
# same PATH, since the proof runs the command of a task as it stands, which
# history must not rewrite.
# Usage: sh tools/toolchain_path_test.sh [GROUP...]   with no group, every group runs;
# groups: compile-root-cause narrow-loads balloon-fixes runner-shards seed-reruns commands
# Run from anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-toolchain-path-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# A stub toolchain under $work/tc/bin: its spinel and spin log their
# arguments to STUB_LOG and give up, so a group that compiles ends at once.
tc="$work/tc"
mkdir -p "$tc/bin"
cat > "$tc/bin/spinel" <<'STUB'
#!/bin/sh
echo "spinel $*" >> "$STUB_LOG"
out=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
[ -n "$out" ] && : > "$out"
exit 1
STUB
cat > "$tc/bin/spin" <<'STUB'
#!/bin/sh
echo "spin $*" >> "$STUB_LOG"
exit 0
STUB
chmod +x "$tc/bin/spinel" "$tc/bin/spin"

# clean_path: the PATH of this run without any directory that holds a spinel
# or a spin, as a run alone has it.
clean_path() {
  out=
  old_ifs=$IFS
  IFS=:
  for d in $PATH; do
    [ -x "$d/spinel" ] || [ -x "$d/spin" ] || out="${out:+$out:}$d"
  done
  IFS=$old_ifs
  printf '%s' "$out"
}

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# alone SCRIPT TOOL ARG...: run tools/SCRIPT with ARG... from the root, its
# PATH clean and PREFIX the stub toolchain, and check that the stub TOOL
# (spinel or spin) was called, and that no line of its output says a command
# was not found.
alone() {
  script=$1
  tool=$2
  shift 2
  log="$work/$script.$1.log"
  : > "$log"
  out=$(cd "$repo" && env PATH="$(clean_path)" PREFIX="$tc" STUB_LOG="$log" sh "tools/$script" "$@" 2>&1)
  same "$script $*: no command was not found" 0 "$(printf '%s\n' "$out" | grep -c -E ': (spinel|spin): not found')"
  if grep -q -E "^$tool " "$log"; then got=yes; else got=no; fi
  same "$script $*: the stub $tool of PREFIX was called" yes "$got"
}

group_compile_root_cause() {
  alone compile_root_cause_test.sh spinel load
  alone compile_root_cause_test.sh spin load
}

group_narrow_loads() {
  alone narrow_loads_test.sh spinel library
  alone narrow_loads_test.sh spin library
}

group_balloon_fixes() {
  alone balloon_fixes_test.sh spinel constructs
  alone balloon_fixes_test.sh spin constructs
}

group_runner_shards() {
  alone runner_shards_test.sh spinel typed
  alone runner_shards_test.sh spin typed
}

group_seed_reruns() {
  alone seed_reruns_test.sh spinel typed
  alone seed_reruns_test.sh spin typed
  alone seed_reruns_test.sh spinel host
  alone seed_reruns_test.sh spinel named
}

# group_commands: each task of the archived tasks.md whose test command or
# search runs one of the five scripts begins it with the PATH assignment, the
# script and its group after it, and no such task is left bare.
group_commands() {
  tasks=$(ls "$repo"/openspec/changes/archive/*-compile-root-cause/tasks.md 2> /dev/null | head -n 1)
  if [ -z "$tasks" ]; then
    echo "fail: no archived tasks.md of the change compile-root-cause"
    fail=1
    return
  fi
  # the proof runs a gone task's search in the worktree, with no PREFIX set,
  # so the assignment falls back to PWD
  want='PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" '
  bare=$(grep -E '\((test|gone): sh tools/(compile_root_cause|narrow_loads|balloon_fixes|runner_shards|seed_reruns)_test\.sh ' "$tasks" | grep -c -v -F 'PATH=' || true)
  same "no task runs its script without the toolchain PATH" 0 "$bare"
  withpath=$(grep -c -E "\\((test|gone): PATH=\"\\\$\\{PREFIX:-\\\$PWD/tmp/\\.toolchain\\}/bin:\\\$PATH\" sh tools/(compile_root_cause|narrow_loads|balloon_fixes|runner_shards|seed_reruns)_test\\.sh [a-z-]+" "$tasks" || true)
  all=$(grep -c -E '\((test|gone): .*tools/(compile_root_cause|narrow_loads|balloon_fixes|runner_shards|seed_reruns)_test\.sh ' "$tasks" || true)
  same "every such task begins with $want" "$all" "$withpath"
}

groups=${*:-compile-root-cause narrow-loads balloon-fixes runner-shards seed-reruns commands}
for g in $groups; do
  case $g in
    compile-root-cause) group_compile_root_cause ;;
    narrow-loads) group_narrow_loads ;;
    balloon-fixes) group_balloon_fixes ;;
    runner-shards) group_runner_shards ;;
    seed-reruns) group_seed_reruns ;;
    commands) group_commands ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   toolchain path: $g"
done
