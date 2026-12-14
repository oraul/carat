#!/bin/sh
# Tests the readme-demo change: the recording script tools/record_demo.sh
# refuses to record without ruby-lsp, the renderer, or a built carat, and
# never runs the language server in those cases (the stubs of these rows
# write a marker when run, and no row may find it).
# Usage: sh tools/readme_demo_test.sh [GROUP...]   with no group, every
# group runs; groups: refusals
# Run from the repository root; the groups read this repository and make
# their own temporary directory.
set -u
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/.." || exit 2
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-readme-demo.XXXXXX")
trap 'rm -rf "$work"' EXIT

# refused NAME ROOT PATH WANT: runs ROOT's copy of the recording script with
# PATH as its whole search path; it exits 1, its output says WANT (an
# extended regular expression) after "refused: ", it wrote no file under
# ROOT, and no stub ran.
refused() {
  find "$2" | sort > "$work/before"
  PATH=$3 "$shell" "$2/tools/record_demo.sh" > "$work/output" 2>&1
  status=$?
  if [ "$status" -ne 1 ]; then
    echo "fail: $1 exits $status, not 1"
    fail=1
  fi
  if ! grep -q -E "^refused: .*$4" "$work/output"; then
    echo "fail: $1 does not say \"refused: ...$4\""
    sed 's/^/  | /' "$work/output"
    fail=1
  fi
  find "$2" | sort > "$work/after"
  if ! cmp -s "$work/before" "$work/after"; then
    echo "fail: $1 wrote files under its root"
    fail=1
  fi
  if [ -e "$work/ran" ]; then
    echo "fail: $1 ran a stub of ruby-lsp or agg"
    fail=1
  fi
}

# group_refusals: no ruby-lsp, no agg, and no build/bin/carat each stop the
# script before anything is recorded, with a clear message.
group_refusals() {
  shell=$(command -v sh)
  if [ ! -f tools/record_demo.sh ]; then
    echo "fail: tools/record_demo.sh does not exist"
    fail=1
    return
  fi
  if ! "$shell" -n tools/record_demo.sh; then
    echo "fail: tools/record_demo.sh does not parse"
    fail=1
  fi
  root=$work/root
  mkdir -p "$root/tools" "$work/empty" "$work/stubs"
  cp tools/record_demo.sh "$root/tools/record_demo.sh"
  refused "a PATH with no ruby-lsp" "$root" "$work/empty" "ruby-lsp is not on the PATH"
  printf '#!/bin/sh\n: > "%s"\n' "$work/ran" > "$work/stubs/ruby-lsp"
  chmod +x "$work/stubs/ruby-lsp"
  refused "a PATH with no renderer" "$root" "$work/stubs" "agg is not on the PATH"
  printf '#!/bin/sh\n: > "%s"\n' "$work/ran" > "$work/stubs/agg"
  chmod +x "$work/stubs/agg"
  refused "a root with no build/bin/carat" "$root" "$work/stubs" "build/bin/carat is not built"
}

groups=${*:-refusals}
for g in $groups; do
  case $g in
    refusals) group_refusals ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   readme demo: $groups"; fi
exit "$fail"
