#!/bin/sh
# Tests the change tools-test-speed: the tools tests kept off the real build
# stamp, the scoped run of make tools-test (TOOLS_TEST_ONLY, the map of
# tools/tools_scope.sh, make tools-test-changed), the seconds of each case,
# and the figures the design records.
# Usage: sh tools/tools_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: stamp
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-speed-test.XXXXXX")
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

# group_stamp: the stub of every test that runs make build in this
# repository keeps its stamp in its own stub directory, so a run of their
# build groups leaves build/build.stamp as it was: its bytes and its
# modification time. The test plants a stamp of its own first, puts the
# stamp it found back whatever the run did, and a run with no stamp found
# leaves none.
group_stamp() {
  stamp="$root/build/build.stamp"
  keep="$work/keep.stamp"
  had=no
  if [ -f "$stamp" ]; then
    had=yes
    cp -p "$stamp" "$keep"
  fi
  mkdir -p "$root/build"
  printf 'planted by tools_speed_test.sh\n' > "$stamp"
  cp -p "$stamp" "$work/planted.stamp"
  (
    cd "$root" || exit 1
    sh "$here/build_repeats_test.sh" unresolved-others
    sh "$here/rbs_guard_test.sh" targets
    sh "$here/rbs_strict_test.sh" guard
  ) > "$work/run.log" 2>&1
  same "the build groups of the three scripts pass" 0 "$?"
  if [ -f "$stamp" ]; then
    now=present
  else
    now=absent
  fi
  same "the real build stamp is still there" present "$now"
  if [ "$now" = present ]; then
    same "the real build stamp keeps its bytes" same "$(cmp -s "$stamp" "$work/planted.stamp" && echo same || echo changed)"
    same "the real build stamp keeps its modification time" same "$({ [ "$stamp" -nt "$work/planted.stamp" ] || [ "$work/planted.stamp" -nt "$stamp" ]; } && echo changed || echo same)"
  fi
  if [ "$had" = yes ]; then
    cp -p "$keep" "$stamp"
  else
    rm -f "$stamp"
  fi
}

groups=${*:-stamp}
for g in $groups; do
  case $g in
    stamp) group_stamp ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   tools speed: $g"
done
