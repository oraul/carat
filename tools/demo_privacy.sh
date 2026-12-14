#!/bin/sh
# The privacy check of the README demo: a recording's asciicast must show no
# user name, no host name, and no path of the machine it was made on.
#
# Usage: sh tools/demo_privacy.sh CAST [PATHWORD...]
#   PATHWORD: a path of the machine (the home, the repository root, the work
#   directory) that no frame may show. A path word under 6 characters is
#   skipped, since it would match any frame (a home of /root); the user
#   name and the host name are matched as whole words at any length, so a
#   user ann or a host box is found in a path or a line, and annual or
#   boxes is not.
# Called by tools/record_demo.sh and run by tools/readme_demo_test.sh. It
# reads CAST and runs id and uname only. It exits 0 when no frame shows
# one, and 1 with "refused:" and a reason on the standard error, else.
set -u

refuse() {
  echo "refused: $1" >&2
  exit 1
}

[ "$#" -ge 1 ] || refuse "usage: sh tools/demo_privacy.sh CAST [PATHWORD...]"
cast=$1
shift
[ -f "$cast" ] || refuse "the cast $cast is not a file"
for tool in id uname grep; do
  command -v "$tool" > /dev/null 2>&1 || refuse "$tool is not on the PATH"
done

for word in "$@"; do
  case $word in
    ??????*) ;;
    *) continue ;;
  esac
  ! grep -q -F -e "$word" "$cast" || refuse "a frame shows a path of this machine"
done
for name in "$(id -un)" "$(uname -n)"; do
  [ -n "$name" ] || continue
  ! grep -q -w -F -e "$name" "$cast" || refuse "a frame shows the user name or the host name of this machine"
done
