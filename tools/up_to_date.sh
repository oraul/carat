#!/bin/sh
# The up-to-date check of a compiled binary (the change make-test-workflow):
# a compile is skipped only when nothing it depends on changed since the
# compile that made the binary, and a binary that failed the guard of
# tools/spinel_warnings.sh is never left for anything to run.
#
# Usage:
#   tools/up_to_date.sh check BIN ROOT KEY [TEST]
#       print "up to date" and exit 0 when BIN is current for the program
#       ROOT, and print "stale: REASON" and exit 1 otherwise. Current means
#       BIN exists, BIN.stamp exists and holds the key, and no file of the
#       load graph, no toolchain file is newer than the stamp. The key is ROOT,
#       the version line of spinel, the flags of spin flags, the checksum of
#       the content of tools/spinel_warnings.sh and of this script (a guard
#       or a check changed since the stamp makes BIN stale), and KEY, which
#       the caller makes of what else decides the compile (the pin, the
#       flags it adds). The load graph is Spinel's own answer, spinel FLAGS
#       --dump-load-graph ROOT, every file the program loads (about 50 ms),
#       and the toolchain files are those spin flags --deps names. An empty
#       answer, a file that is gone, or a toolchain file that is gone is no
#       proof: stale. With TEST, BIN is the binary of a program that holds
#       TEST (a shard of the test runner, ROOT its program): it is current
#       for TEST when its stamp holds the key and neither ROOT nor any file
#       TEST loads, the load graph asked of TEST, is newer than the stamp,
#       so a test is run from a shard that is current for it, whatever else
#       the shard loads.
#   tools/up_to_date.sh begin BIN
#       remove BIN and BIN.stamp and mark the start of a compile (BIN.start),
#       so that no stale binary is left to run whatever the compile does
#   tools/up_to_date.sh stamp BIN ROOT KEY
#       write BIN.stamp, after a compile that passed: the key, with the
#       modification time of the start the begin marked, so that a file
#       edited while the compile ran is newer than the stamp and the next
#       check compiles again (the time of the stamp itself, with no begin)
#   tools/up_to_date.sh drop BIN
#       remove BIN, BIN.stamp, and BIN.start: what a compile that failed or
#       warned leaves
set -u

usage() {
  sed -n '/^# Usage:/,/^set -u/p' "$0" | sed '$d; s/^# \{0,1\}//' >&2
  exit 2
}

here=$(cd "$(dirname "$0")" && pwd)

# keytext ROOT KEY: the text of the stamp. It holds the checksum of the content
# of the guard of every compile (spinel_warnings.sh) and of this check, both
# beside this script, so a guard or a check changed after a binary was stamped
# makes the binary stale: a compile that a tightened guard would fail is never
# skipped as up to date.
keytext() {
  printf 'root %s\n' "$1"
  printf 'spinel %s\n' "$(spinel --version 2> /dev/null | sed -n 1p)"
  printf 'flags %s\n' "$(spin flags 2> /dev/null)"
  printf 'guard %s\n' "$(cksum < "$here/spinel_warnings.sh" 2> /dev/null | tr ' ' :)"
  printf 'check %s\n' "$(cksum < "$here/up_to_date.sh" 2> /dev/null | tr ' ' :)"
  printf 'key %s\n' "$2"
}

stale() {
  echo "stale: $1"
  exit 1
}

check() {
  bin=$1 rootfile=$2 key=$3 graphroot=${4:-$2}
  stamp=$bin.stamp
  [ -f "$bin" ] || stale "no binary at $bin"
  [ -f "$stamp" ] || stale "no stamp at $stamp"
  [ "$(cat "$stamp")" = "$(keytext "$rootfile" "$key")" ] || stale "the version of Spinel, its flags, or the key changed"
  graph=$(spinel $(spin flags 2> /dev/null) --dump-load-graph "$graphroot" 2> /dev/null | sed -n 's/^file [0-9]* //p')
  [ -n "$graph" ] || stale "Spinel printed no load graph for $graphroot"
  files=$(printf '%s\n%s\n' "$graph" "$rootfile")
  while IFS= read -r f; do
    [ -f "$f" ] || stale "$f is gone"
    [ "$f" -nt "$stamp" ] && stale "$f is newer than the last compile"
  done <<EOF
$files
EOF
  for f in $(spin flags --deps 2> /dev/null); do
    [ -e "$f" ] || stale "the toolchain file $f is gone"
    [ "$f" -nt "$stamp" ] && stale "the toolchain file $f is newer than the last compile"
  done
  echo "up to date"
  exit 0
}

case ${1:-} in
  check)
    [ $# -eq 4 ] || [ $# -eq 5 ] || usage
    check "$2" "$3" "$4" "${5:-$3}" ;;
  begin)
    [ $# -eq 2 ] || usage
    rm -f "$2" "$2.stamp" "$2.start"
    mkdir -p "$(dirname "$2")"
    : > "$2.start" ;;
  stamp)
    [ $# -eq 4 ] || usage
    mkdir -p "$(dirname "$2")"
    keytext "$3" "$4" > "$2.stamp"
    if [ -f "$2.start" ]; then
      touch -r "$2.start" "$2.stamp"
      rm -f "$2.start"
    fi ;;
  drop)
    [ $# -eq 2 ] || usage
    rm -f "$2" "$2.stamp" "$2.start" ;;
  *) usage ;;
esac
