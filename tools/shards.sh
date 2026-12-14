#!/bin/sh
# The shards of the test runner. The runner is split into shards,
# test/runner/shard_K.rb, each a Spinel program of its own holding about a
# quarter of the tests, which make test-build compiles side by side (the
# change compile-root-cause: the analysis of the whole runner is one process,
# and four of a quarter each finish in two thirds of its wall time). A shard
# requires its tests and runs the one a name asks for; test/runner/run_all.rb
# requires every shard and is the whole runner in one program.
#
# Usage:
#   tools/shards.sh list
#       one line per test a shard runs: the shard's number, a space, the name
#   tools/shards.sh check
#       fail when a test is in no shard or in two, when a shard names a test
#       that has no file or runs one it does not require (or requires one it
#       does not run), or when the whole runner leaves a shard out
#   tools/shards.sh pick
#       the path of the shard with the fewest tests, the lowest number on a
#       tie, where tools/new.sh puts a new test
#   tools/shards.sh dispatcher BIN
#       write the script BIN, which runs a test from the binary BIN_K of the
#       shard that holds it and exits 2 for a name no shard holds
#   tools/shards.sh report BIN
#       copy the phase report BIN_K.timing of the shard with the most analysis
#       milliseconds to BIN.timing, which make metrics and make diagnose read
# SHARDS_ROOT names the tree it reads (default: the repository of this script).
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=${SHARDS_ROOT:-$(cd "$here/.." && pwd)}
cd "$root" || exit 2

# shard_files: the shard programs, one per line, in order of their numbers.
shard_files() {
  ls test/runner/shard_*.rb 2> /dev/null | sort -t_ -k2 -n
}

# number_of FILE: the number in the name shard_K.rb.
number_of() {
  basename "$1" .rb | sed 's/^shard_//'
}

# names_of FILE: the tests a shard runs, one per line.
names_of() {
  sed -n 's/^ *when "\([^"]*\)" then .*/\1/p' "$1"
}

# required_by FILE: the tests a shard requires, one per line.
required_by() {
  sed -n 's|^require_relative "\.\./\([^"/]*\)"$|\1|p' "$1"
}

list() {
  for f in $(shard_files); do
    k=$(number_of "$f")
    names_of "$f" | while read -r name; do
      echo "$k $name"
    done
  done
}

check() {
  files=$(shard_files)
  if [ -z "$files" ]; then
    echo "shards: test/runner holds no shard_K.rb"
    return 1
  fi
  problems=0
  say() {
    echo "shards: $1"
    problems=$((problems + 1))
  }
  held=$(list)
  for t in test/*.rb; do
    [ -f "$t" ] || continue
    name=$(basename "$t" .rb)
    holders=$(printf '%s\n' "$held" | awk -v n="$name" '$2 == n { print $1 }' | tr '\n' ' ')
    case $holders in
      '') say "$name is in no shard" ;;
      *' '*' '*) say "$name is in two shards ($(printf '%s' "$holders" | sed 's/ $//; s/ / and /'))" ;;
    esac
  done
  for f in $files; do
    k=$(number_of "$f")
    for name in $(names_of "$f"); do
      [ -f "test/$name.rb" ] || say "shard $k names $name, which has no test/$name.rb"
      required_by "$f" | grep -q -x -F "$name" || say "shard $k has a when line for $name but does not require it"
    done
    for name in $(required_by "$f"); do
      names_of "$f" | grep -q -x -F "$name" || say "shard $k requires $name but has no when line for it"
    done
    grep -q -x -F "require_relative \"shard_$k\"" test/runner/run_all.rb 2> /dev/null || say "run_all.rb does not require shard_$k"
  done
  if [ "$problems" -ne 0 ]; then
    return 1
  fi
  total=$(ls test/*.rb | wc -l | tr -d ' ')
  count=$(printf '%s\n' "$files" | wc -l | tr -d ' ')
  echo "shards: $total tests in $count shards, each in one"
}

pick() {
  best=
  best_n=
  for f in $(shard_files); do
    n=$(names_of "$f" | wc -l | tr -d ' ')
    if [ -z "$best" ] || [ "$n" -lt "$best_n" ]; then
      best=$f
      best_n=$n
    fi
  done
  [ -n "$best" ] || { echo "shards: test/runner holds no shard_K.rb" >&2; return 1; }
  echo "$best"
}

dispatcher() {
  bin=$1
  base=$(basename "$bin")
  {
    echo '#!/bin/sh'
    echo '# Written by tools/shards.sh dispatcher: runs a test from the binary of the shard that holds it.'
    echo 'here=$(dirname "$0")'
    echo 'case "${1:-}" in'
    for f in $(shard_files); do
      k=$(number_of "$f")
      names=$(names_of "$f" | tr '\n' '|' | sed 's/|$//')
      [ -n "$names" ] || continue
      printf '  %s) exec "$here/%s_%s" "$@" ;;\n' "$names" "$base" "$k"
    done
    echo '  *) echo "run_all: unknown test \"${1:-}\"; add it to a shard under test/runner/" >&2; exit 2 ;;'
    echo 'esac'
  } > "$bin" && chmod +x "$bin"
}

report() {
  bin=$1
  slowest=$(for f in $(shard_files); do
    k=$(number_of "$f")
    awk -v f="${bin}_$k.timing" '/^spinel-timing: phase=analysis ms=/ { sub(/^.*ms=/, ""); print $1 + 0, f }' "${bin}_$k.timing" 2> /dev/null
  done | sort -n -r | head -n 1 | awk '{ print $2 }')
  [ -n "$slowest" ] || { echo "shards: no shard wrote a report at ${bin}_K.timing" >&2; return 1; }
  cp "$slowest" "$bin.timing"
}

case ${1:-} in
  list) list ;;
  check) check ;;
  pick) pick ;;
  dispatcher) [ $# -eq 2 ] || { echo "usage: sh tools/shards.sh dispatcher BIN" >&2; exit 2; }; dispatcher "$2" ;;
  report) [ $# -eq 2 ] || { echo "usage: sh tools/shards.sh report BIN" >&2; exit 2; }; report "$2" ;;
  *) echo "usage: sh tools/shards.sh list|check|pick|dispatcher BIN|report BIN" >&2; exit 2 ;;
esac
