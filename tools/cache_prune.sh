#!/bin/sh
# The prune of the shared compile cache (make cache-prune), run by hand.
# Usage: sh tools/cache_prune.sh DIR DAYS
#   removes the objects of the cache DIR (SPINEL_CACHE_DIR) whose access time
#   is older than DAYS days, a whole number from 1 to 99999, and says the size, the
#   number of objects, and the free space before and after. An object is a
#   regular file objects/XX/NAME.o of the cache, as Spinel lays them out: the
#   cache directory, its objects directory and their subdirectories stay, and
#   so does anything else (a file beside objects or deeper, a link, whatever
#   a link leads to). DIR may be a link to the cache; it must have an objects
#   directory that is no link, and it is never the root of the machine.
#   It removes nothing, and says why, while a compile uses the cache: a spin,
#   a spinel, or a C compiler process whose cache is DIR (SPINEL_CACHE_DIR,
#   else XDG_CACHE_HOME/spinel, else HOME/.cache/spinel, as Spinel reads them),
#   or one whose environment cannot be read, which may be, unless it has ended
#   (a zombie, or gone); the read is tried once more after 0.1 s before the
#   prune refuses. It refuses on a
#   mount with noatime, whose access times say nothing, and when it cannot read
#   the mount options (/proc/self/mountinfo, the mount point that holds DIR and
#   is longest decides; CACHE_PRUNE_MOUNTINFO names another table, for the tools
#   tests). Under relatime the kernel moves an access time forward at most once
#   a day, so access times are day-grained and the cutoff is DAYS and one more
#   day.
#   It ends with status 1 and says it failed when find cannot list the objects
#   or rm cannot remove one, and says the count removed only after the rm passed.
# Exit: 0 pruned, 1 refused or failed, 2 a bad argument.
set -u

dir=${1-}
days=${2-}

case $days in
  '' | *[!0-9]* | 0 | 0[0-9]* | [0-9][0-9][0-9][0-9][0-9][0-9]*)
    echo "cache-prune: the days of N must be a whole number from 1 to 99999, not '$days'" >&2
    exit 2 ;;
esac
[ -n "$dir" ] || { echo "usage: sh tools/cache_prune.sh DIR DAYS" >&2; exit 2; }

refuse() {
  echo "cache-prune: refused: $1, nothing was removed" >&2
  exit 1
}

[ -d "$dir" ] || refuse "$dir is no directory"
phys=$(cd "$dir" && pwd -P)
[ "$phys" != / ] || refuse "/ is the root of the machine"
[ ! -L "$phys/objects" ] || refuse "$dir has an objects directory that is a link"
[ -d "$phys/objects" ] || refuse "$dir is no Spinel cache, it has no objects directory"

# objects TEST...: the objects of the cache, with the find tests given, NUL
# ended: regular files named *.o two levels under objects, never a link.
objects() {
  find "$phys/objects" -mindepth 2 -maxdepth 2 -type f -name '*.o' "$@"
}

# resolve CWD PATH: PATH as a physical directory, from CWD when it is relative,
# or as written when it is none.
resolve() {
  case $2 in
    /*) r=$(cd "$2" 2> /dev/null && pwd -P) ;;
    *) r=$(cd "$1" 2> /dev/null && cd "$2" 2> /dev/null && pwd -P) ;;
  esac
  printf '%s' "${r:-$2}"
}

# read_environ PROC: the environment of the process, one variable a line; the
# 2> comes before the redirect that can fail, so its error stays silent.
read_environ() {
  tr '\0' '\n' 2> /dev/null < "$1/environ"
}

# ended PROC: succeeds when the process is gone or a zombie, which uses nothing.
ended() {
  [ -d "$1" ] || return 0
  state=$(sed -n 's/^State:[[:space:]]*\(.\).*/\1/p' "$1/status" 2> /dev/null | head -n 1)
  case $state in
    Z | X | x | '') return 0 ;;
  esac
  return 1
}

# using_cache: prints "NAME, pid N" of the first compile process that uses the
# cache and returns 0, or returns 1 when none does.
using_cache() {
  for p in /proc/[0-9]*; do
    { read -r comm < "$p/comm"; } 2> /dev/null || continue
    case $comm in
      spin | spinel | spinel-* | cc | c99 | gcc | gcc-* | clang | clang-* | cc1 | cc1plus | tcc | collect2 | ld | as | *-gcc | *-gcc-*) ;;
      *) continue ;;
    esac
    pid=${p#/proc/}
    if ! env_text=$(read_environ "$p"); then
      # a process that is gone, a zombie, or ending has no environment and no cache
      ended "$p" && continue
      sleep 0.1
      if ! env_text=$(read_environ "$p"); then
        ended "$p" && continue
        printf '%s, pid %s' "$comm" "$pid"
        return 0
      fi
    fi
    pick() { printf '%s\n' "$env_text" | sed -n "s/^$1=//p" | head -n 1; }
    eff=$(pick SPINEL_CACHE_DIR)
    if [ -z "$eff" ]; then
      xdg=$(pick XDG_CACHE_HOME)
      home=$(pick HOME)
      if [ -n "$xdg" ]; then eff=$xdg/spinel; elif [ -n "$home" ]; then eff=$home/.cache/spinel; else continue; fi
    fi
    if [ "$(resolve "$(readlink "$p/cwd" 2> /dev/null || echo /)" "$eff")" = "$phys" ]; then
      printf '%s, pid %s' "$comm" "$pid"
      return 0
    fi
  done
  return 1
}

# mount_options: the options of the mount that holds the cache, or nothing.
mount_options() {
  awk -v d="$phys" '
    { mp = $5; gsub(/\\040/, " ", mp)
      if ((d == mp || mp == "/" || index(d, mp "/") == 1) && length(mp) >= best) { best = length(mp); opts = $6; found = 1 } }
    END { if (found) print opts }' "${CACHE_PRUNE_MOUNTINFO:-/proc/self/mountinfo}" 2> /dev/null
}

# refuse_mount: refuses on noatime and when the options cannot be read, and says
# the day grain of relatime.
refuse_mount() {
  if ! opts=$(mount_options) || [ -z "$opts" ]; then
    echo "cache-prune: refused: the mount options of the cache cannot be read, nothing was removed" >&2
    exit 1
  fi
  case ",$opts," in
    *,noatime,*)
      echo "cache-prune: refused: the cache is on a mount with noatime, whose access times say nothing, nothing was removed" >&2
      exit 1 ;;
    *,relatime,*)
      grace=1
      echo "cache-prune: mounted relatime: access times are day-grained, so the cutoff is $((days + 1)) days" ;;
  esac
}

# refuse_running: refuses, removing nothing, while a compile uses the cache.
refuse_running() {
  if who=$(using_cache); then
    echo "cache-prune: refused: a compile is running that uses the cache ($who), nothing was removed" >&2
    exit 1
  fi
}

# record WHAT: the size (KiB), the objects, and the free space (KiB) of the cache.
record() {
  kib=$(du -sk "$phys" | awk '{ print $1 }')
  count=$(objects -print | wc -l | tr -d ' ')
  free=$(df -Pk "$phys" | awk 'NR == 2 { print $4 }')
  echo "cache-prune: $1: $kib KiB in $count objects, $free KiB free"
}

grace=0
refuse_mount
minutes=$(((days + grace) * 1440))
refuse_running
record before
list=$(mktemp "${TMPDIR:-/tmp}/carat-cache-prune.XXXXXX")
trap 'rm -f "$list"' EXIT
trap 'exit 1' HUP INT TERM
failed() {
  echo "cache-prune: failed: $1" >&2
  exit 1
}
objects -amin "+$minutes" -print0 > "$list" || failed "find could not list the objects, nothing was removed"
listed=$(tr -cd '\0' < "$list" | wc -c | tr -d ' ')
# a compile may have started while the list was made
refuse_running
if [ "$listed" -ne 0 ]; then
  xargs -0 rm -f -- < "$list" || failed "rm could not remove every object listed, the prune is incomplete"
fi
removed=$listed
echo "cache-prune: removed $removed objects not read in $days days"
record after
