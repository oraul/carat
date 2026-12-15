#!/bin/sh
# Compiles what the generators write, as the stage generators-check of make
# check and of CI: tools/new.sh's five generators (make new-use-case,
# new-action, new-ex-command, new-test, new-plugin) write files and wire
# them in, and nothing else would say that a later change to a base class,
# an anchor's neighbor, or a lint rule left them writing code that no longer
# compiles, lints, or passes.
#
# Usage: sh tools/generators_check.sh generators|header|budget [ROOT]
#   (default: this repository)
#   generators  copy ROOT (without .git, tmp, and build) to a temporary
#               directory (the same one on every run of a root, so Spinel's
#               compile cache serves its units; another run of the same root
#               at the same time uses a directory of its own), start a git
#               repository with one empty commit there, run each generator
#               there once, then run make
#               gen-config, lint, test-build, and test-run in the copy, the
#               toolchain, the compile cache, and the editor binary being
#               ROOT's; the copy is removed. Exits 1 on the first failure,
#               naming it.
#   header      compile tools/spinel/gen_respond_to_tables.rb with spinel,
#               the Ruby 4 port of Spinel's header generator, and, when
#               SPINEL_SRC is a checkout at SPINEL_REF (what make toolchain
#               leaves, not CI's restored toolchain), run it there and fail
#               when its output is not the vendored
#               tools/spinel/spinel_rt_responds_generated.h; any other
#               checkout is said and not compared. A bump of SPINEL_REF
#               regenerates the header with make spinel-header.
#   budget      print the rows of the held escape counts the copy of the
#               generators step compiles against: the rows of ROOT's
#               tools/escape_budget.txt, each shard of the test runner
#               (test/runner/shard_N.rb) with the slots the five scaffolds
#               add held exactly (never-bound 2, synth-return 3 at Spinel
#               d6d4a5f0), so a lowered real row lowers the copy's and a
#               scaffold that adds one slot more fails the copy's compile.
# Environment: MAKE (default make), PREFIX (the toolchain, default
# ROOT/tmp/.toolchain), CARAT_BIN (the editor binary the smoke test runs,
# default build/dev/carat, a relative path read from ROOT), SPINEL_SRC and
# SPINEL_REF (the header step; make passes them), RBS_FLAGS (the flags of
# every compile, default --warn-widen --strict-rbs; make passes it).
set -u

here=$(cd "$(dirname "$0")" && pwd)

usage() {
  sed -n '/^# Usage:/,/^# Environment:/p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

[ $# -ge 1 ] || usage
step=$1
root=${2:-$(cd "$here/.." && pwd)}
root=$(cd "$root" && pwd) || exit 2

fail() {
  echo "generators-check: $*" >&2
  exit 1
}

generators() {
  # The copy is made at a directory that names ROOT, the same on every run:
  # the C Spinel generates holds the path of its sources, so a copy at a new
  # directory each time misses every unit of the compile cache and a copy at
  # the same one is served by it (the second run of a root with nothing
  # changed compiles no unit). The directory lives in carat-generators-UID,
  # which the run makes with mode 0700 and uses only when it is a real
  # directory (no link) owned by the user running the check with that mode,
  # so no other user can plant a copy or a lock there; any other case copies
  # to a directory of mktemp. It is held by a lock holding the process that
  # made it; a run that finds a live lock (another run of the same root)
  # copies to a directory of its own, and a lock whose process is gone is
  # taken over by the one run that wins the claim LOCK.takeover.PID (a lock
  # with no pid, older than a minute, the claim LOCK.takeover.none); a claim
  # older than a minute, left by a run killed during its takeover, is
  # removed before the claim is tried, under a claim of its own
  # (LOCK.takeover.PID.reap).
  uid=$(id -u)
  parent=${TMPDIR:-/tmp}/carat-generators-$uid
  stable=$parent/$(printf '%s' "$root" | cksum | cut -d' ' -f1)
  held=
  mkdir -m 700 "$parent" 2> /dev/null
  if [ -n "$(find "$parent" -maxdepth 0 -type d -user "$uid" -perm 700 2> /dev/null)" ]; then
    if mkdir "$stable.lock" 2> /dev/null; then
      held=$stable.lock
    else
      old=$(cat "$stable.lock/pid" 2> /dev/null)
      case $old in *[!0-9]*) old= ;; esac
      # A lock with a pid is dead when its process is gone, or when it is
      # older than an hour (a pid reused by another live process; a run of
      # the check ends within the 600 s guard, far sooner); a lock with no
      # pid file, left by a run killed between making it and writing its
      # pid, is dead once it is older than a minute (its pid is written
      # within moments), and its claim is LOCK.takeover.none.
      dead=
      if [ -n "$old" ]; then
        if ! kill -0 "$old" 2> /dev/null || [ -n "$(find "$stable.lock" -maxdepth 0 -mmin +60 2> /dev/null)" ]; then
          dead=$old
        fi
      elif [ ! -e "$stable.lock/pid" ] && [ -n "$(find "$stable.lock" -maxdepth 0 -mmin +1 2> /dev/null)" ]; then
        dead=none
      fi
      # One run alone wins the claim for a dead lock; under it the lock must
      # still be that one (the same pid and still dead, or still no pid file
      # and still old), so a lock another run just made is never removed. A
      # claim older than a minute was left by a run killed during its
      # takeover (a takeover holds it for a few statements), so it is
      # removed first, and the claim below is tried again. The removal is
      # itself exclusive: one run alone wins the claim
      # LOCK.takeover.PID.reap, and under it the claim is checked again, so
      # a fresh claim another run made after the old one went is never
      # removed (two runs would both win the claim). A run that loses it
      # goes on and finds the claim made, so it copies to a directory of its
      # own. A reap claim left by a run killed within these statements is
      # never removed: later runs copy to a directory of mktemp (correct,
      # without the cache).
      if [ -n "$dead" ] && [ -n "$(find "$stable.lock.takeover.$dead" -maxdepth 0 -type d -mmin +1 2> /dev/null)" ] &&
        mkdir "$stable.lock.takeover.$dead.reap" 2> /dev/null; then
        if [ -n "$(find "$stable.lock.takeover.$dead" -maxdepth 0 -type d -mmin +1 2> /dev/null)" ]; then
          rmdir "$stable.lock.takeover.$dead" 2> /dev/null
        fi
        rmdir "$stable.lock.takeover.$dead.reap"
      fi
      if [ -n "$dead" ] && mkdir "$stable.lock.takeover.$dead" 2> /dev/null; then
        same_lock=0
        if [ "$dead" != none ]; then
          if [ "$(cat "$stable.lock/pid" 2> /dev/null)" = "$dead" ]; then
            if ! kill -0 "$dead" 2> /dev/null || [ -n "$(find "$stable.lock" -maxdepth 0 -mmin +60 2> /dev/null)" ]; then
              same_lock=1
            fi
          fi
        elif [ ! -e "$stable.lock/pid" ] && [ -n "$(find "$stable.lock" -maxdepth 0 -mmin +1 2> /dev/null)" ]; then
          same_lock=1
        fi
        if [ "$same_lock" = 1 ]; then
          rm -rf "$stable.lock"
          mkdir "$stable.lock" 2> /dev/null && held=$stable.lock
        fi
        rmdir "$stable.lock.takeover.$dead"
      fi
    fi
  fi
  if [ -n "$held" ]; then
    echo $$ > "$held/pid"
    copy=$stable
    rm -rf "$copy"
    mkdir "$copy" || exit 2
  else
    copy=$(mktemp -d "${TMPDIR:-/tmp}/carat-generators.XXXXXX") || exit 2
  fi
  trap 'rm -rf "$copy" "$held"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$copy" && tar -xf -) ||
    fail "cannot copy $root"
  # Tests that read git history need a repository, which the copy lacks.
  git -C "$copy" init -q &&
    git -C "$copy" -c user.name=probe -c user.email=probe -c commit.gpgsign=false \
      -c core.hooksPath=/dev/null commit -q --allow-empty -m probe ||
    fail "cannot start a git repository in the copy"
  # new KIND ARGS...: one generator in the copy.
  new() {
    NEW_ROOT=$copy sh "$here/new.sh" "$@" > "$copy/new.out" 2>&1 || {
      cat "$copy/new.out" >&2
      fail "new.sh $1 failed"
    }
  }
  new use-case probe_use_case "Windows tabs and buffers"
  new action probe_action buffer.probe
  new ex-command probe_ex jxprobe
  new test probe_test "Window tests"
  new plugin probe_plugin
  rm -f "$copy/new.out"
  # The ratchet stays on for the copy, against the real rows plus the slots
  # the scaffolds add (budget_rows): the copy's file of held counts is that.
  if [ -f "$root/tools/escape_budget.txt" ]; then
    budget_rows > "$copy/tools/escape_budget.txt"
  fi
  bin=${CARAT_BIN:-build/dev/carat}
  case $bin in /*) ;; *) bin=$root/$bin ;; esac
  for target in gen-config lint test-build test-run; do
    (cd "$copy" && ${MAKE:-make} "$target" PREFIX="${PREFIX:-$root/tmp/.toolchain}" \
      CARAT_BIN="$bin") ||
      fail "make $target failed on the output of the generators"
  done
  echo "generators-check: the output of the five generators compiles, lints, and passes its tests"
}

# budget_rows: the rows of ROOT's tools/escape_budget.txt, a shard's
# never-bound and synth-return raised by the slots the scaffolds add, held
# exactly: the generated use case's two never-bound param slots (its call) and
# the three synthesized returns of the generated plugin (activate,
# deactivate, on_action), each in every shard. No other class, and no root
# but the four shards, gets a delta, and no figure is read from a compile.
budget_rows() {
  [ -f "$root/tools/escape_budget.txt" ] || return 0
  LC_ALL=C awk '
    /^#/ { next }
    NF == 3 {
      d = 0
      if ($1 ~ /^test\/runner\/shard_[0-9]+\.rb$/) {
        if ($2 == "never-bound") d = 2
        if ($2 == "synth-return") d = 3
      }
      print $1, $2, $3 + d
    }' "$root/tools/escape_budget.txt"
}

header() {
  command -v spinel > /dev/null 2>&1 || fail "no spinel installed; run make toolchain first"
  [ -n "${SPINEL_REF:-}" ] || fail "SPINEL_REF is not set"
  src=${SPINEL_SRC:-$root/tmp/.spinel}
  work=$(mktemp -d "${TMPDIR:-/tmp}/carat-header.XXXXXX") || exit 2
  trap 'rm -rf "$work"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  # through the guard, with both flags: a strict-rbs error or a widened slot
  # fails it
  # shellcheck disable=SC2086
  sh "$here/spinel_warnings.sh" run header "$work/gen.log" "tools/spinel/gen_respond_to_tables.rb did not compile" -- \
    spinel "$root/tools/spinel/gen_respond_to_tables.rb" ${RBS_FLAGS:---warn-widen --strict-rbs} -o "$work/gen" ||
    fail "tools/spinel/gen_respond_to_tables.rb did not compile"
  head=$(git -C "$src" rev-parse HEAD 2> /dev/null)
  if [ "$head" != "$SPINEL_REF" ]; then
    echo "generators-check: no checkout of $SPINEL_REF in $src; the header generator compiled, its output was not compared"
    return 0
  fi
  "$work/gen" "$src" > "$work/header.h" || fail "the header generator failed on $src"
  cmp -s "$work/header.h" "$root/tools/spinel/spinel_rt_responds_generated.h" ||
    fail "the vendored header differs from the generator's output at $SPINEL_REF; run make spinel-header and commit the header"
  echo "generators-check: the vendored header matches the generator's output at $SPINEL_REF"
}

case $step in
  generators) generators ;;
  header) header ;;
  budget) budget_rows ;;
  *) usage ;;
esac
