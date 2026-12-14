#!/bin/sh
# Tests the change scan-text-locale: tools/scan_text.sh reads bytes in the C
# locale, so a range that adds invalid UTF-8 bytes (the bytes of a binary
# file) scans with no multibyte warning and the answer it has in every
# locale, and a step of the scanner that fails ends it with its own message
# and exit 2, never as a clean scan or as a hit of forbidden text.
# The fixture of invalid bytes is made here, with printf octal escapes, in a
# throwaway repository, and its URL is written split, so this file holds no
# byte above 0x7F and no URL.
# Usage: sh tools/scan_locale_test.sh [GROUP...]   with no group, every group runs;
# groups: bytes
# Run from anywhere; paths come from this file's place.
set -u
here=$(cd "$(dirname "$0")" && pwd)
scan="$here/scan_text.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-scan-locale-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
HOST="example"".org"
SCHEME="https:"

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# holds NAME PATTERN FILE: a line of the file matches the pattern, read as
# bytes.
holds() {
  if ! LC_ALL=C grep -a -q -E -e "$2" "$3"; then
    echo "fail: $1"
    printf 'wanted a line matching: %s\n' "$2"
    printf 'got:\n'
    LC_ALL=C sed 's/^/  | /' "$3" | LC_ALL=C tr -c '[:print:]\n' '?'
    fail=1
  fi
}

# lacks NAME PATTERN FILE: no line of the file matches the pattern.
lacks() {
  if LC_ALL=C grep -a -q -E -e "$2" "$3"; then
    echo "fail: $1"
    printf 'wanted no line matching: %s\n' "$2"
    printf 'got:\n'
    LC_ALL=C sed 's/^/  | /' "$3" | LC_ALL=C tr -c '[:print:]\n' '?'
    fail=1
  fi
}

git_q() {
  git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"
}

# The tools of this test read bytes, whatever locale it runs in.
LC_ALL=C
export LC_ALL

# A directory whose awk is gawk when gawk is on the PATH, and how the label
# of a row says it.
shim="$work/shim"
mkdir -p "$shim"
if gawk_path=$(command -v gawk); then
  ln -s "$gawk_path" "$shim/awk"
  AWK_NOTE="with gawk as awk"
else
  AWK_NOTE="without gawk, with the awk of the PATH"
fi
if [ "$(LC_ALL=C.UTF-8 locale charmap 2> /dev/null)" = UTF-8 ]; then
  LOCALE_NOTE=""
else
  LOCALE_NOTE=", the C.UTF-8 locale missing, so the row ran in the C locale"
fi

# group_bytes: a range of a throwaway repository adds a file of invalid
# UTF-8 bytes (a lone 0xFF, a lead byte with a bad continuation, an overlong
# form), around a URL and on a clean line. The scan under C.UTF-8 prints no
# multibyte warning, and gives the same standard output and status as under
# C: the text of the URL hit holds the bytes after the invalid one.
group_bytes() {
  repo="$work/bytes"
  git init -q "$repo"
  (
    cd "$repo" || exit 1
    echo base > README.md
    git_q add -A
    git_q commit -q -m "chore: base" -m "$TRAILER"
    {
      printf 'clean \303\050 and \340\200\200 here\n'
      printf 'see %s//%s/page\377tail and more\n' "$SCHEME" "$HOST"
      printf '\377 again %s//%s/second\340\200\200end\n' "$SCHEME" "$HOST"
      printf 'a clean line\n'
    } > data.txt
    git_q add -A
    git_q commit -q -m "chore: add bytes" -m "$TRAILER"
  )
  range="HEAD~1..HEAD"
  for locale in C C.UTF-8; do
    (
      cd "$repo" || exit 1
      PATH="$shim:$PATH" LC_ALL=$locale sh "$scan" --log "$range" > "$work/log.$locale.out" 2> "$work/log.$locale.err"
      echo $? > "$work/log.$locale.status"
      PATH="$shim:$PATH" LC_ALL=$locale sh "$scan" data.txt > "$work/file.$locale.out" 2> "$work/file.$locale.err"
      echo $? > "$work/file.$locale.status"
    )
  done
  for form in log file; do
    note="$form scan under C.UTF-8, $AWK_NOTE$LOCALE_NOTE"
    lacks "no multibyte warning ($note)" 'multibyte' "$work/$form.C.UTF-8.err"
    lacks "no standard error at all ($note)" '.' "$work/$form.C.UTF-8.err"
    same "the status is the one of C ($note)" "$(cat "$work/$form.C.status")" "$(cat "$work/$form.C.UTF-8.status")"
    if ! cmp -s "$work/$form.C.out" "$work/$form.C.UTF-8.out"; then
      echo "fail: the standard output is the one of C ($note)"
      echo "C:"
      tr -c '[:print:]\n' '?' < "$work/$form.C.out"
      echo "C.UTF-8:"
      tr -c '[:print:]\n' '?' < "$work/$form.C.UTF-8.out"
      fail=1
    fi
    same "the scan finds a hit ($note)" 1 "$(cat "$work/$form.C.status")"
    holds "the hit holds the bytes after the invalid one ($note)" "url: .*page.tail$" "$work/$form.C.UTF-8.out"
    holds "the second hit holds its bytes ($note)" "url: .*second.*end$" "$work/$form.C.UTF-8.out"
  done
}

all_groups="bytes"
groups=${*:-$all_groups}
for g in $groups; do
  case $g in
    bytes) group_bytes ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   scan locale: $groups"; fi
exit "$fail"
