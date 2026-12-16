#!/bin/sh
# The prune of the shared compile cache (make cache-prune), run by hand.
# Usage: sh tools/cache_prune.sh DIR DAYS
#   removes the objects of the cache DIR (SPINEL_CACHE_DIR) whose access time
#   is older than DAYS days, a whole number from 1, and says the size, the
#   number of objects, and the free space before and after.
# Exit: 0 pruned, 1 refused (nothing removed), 2 a bad argument.
set -u

dir=${1-}
days=${2-}

case $days in
  '' | *[!0-9]* | 0 | 0[0-9]*)
    echo "cache-prune: the days of N must be a whole number from 1, not '$days'" >&2
    exit 2 ;;
esac
[ -n "$dir" ] || { echo "usage: sh tools/cache_prune.sh DIR DAYS" >&2; exit 2; }

# record WHAT: the size (KiB), the objects, and the free space (KiB) of the cache.
record() {
  kib=$(du -sk "$dir" | awk '{ print $1 }')
  count=$(find "$dir" -type f -name '*.o' | wc -l | tr -d ' ')
  free=$(df -Pk "$dir" | awk 'NR == 2 { print $4 }')
  echo "cache-prune: $1: $kib KiB in $count objects, $free KiB free"
}

minutes=$((days * 1440))
record before
removed=$(find "$dir" -type f -name '*.o' -amin "+$minutes" -print -exec rm -f -- {} + | wc -l | tr -d ' ')
echo "cache-prune: removed $removed objects not read in $days days"
record after
