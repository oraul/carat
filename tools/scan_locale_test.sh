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
# groups: bytes, steps, pr-failure, pr-locale, docs, backlog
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

# stubs: a directory of one wrapper per tool of the scanner on the text. A
# wrapper counts its calls in a file of $work/count, and fails its call
# number FAIL_AT with the status FAIL_STATUS when FAIL_TOOL is its tool,
# else runs the real tool.
stubs="$work/stubs"
mkdir -p "$stubs" "$work/count"
for tool in awk grep sort sed cut tr wc cat git; do
  real=$(command -v "$tool")
  {
    echo '#!/bin/sh'
    echo "n=0; [ ! -f \"\$COUNT_DIR/$tool\" ] || read n < \"\$COUNT_DIR/$tool\""
    echo 'n=$((n + 1))'
    echo "echo \"\$n\" > \"\$COUNT_DIR/$tool\""
    echo "if [ \"\${FAIL_TOOL:-}\" = $tool ] && [ \"\$n\" = \"\${FAIL_AT:-0}\" ]; then exit \"\${FAIL_STATUS:-134}\"; fi"
    echo "exec $real \"\$@\""
  } > "$stubs/$tool"
  chmod +x "$stubs/$tool"
done

# stubbed TOOL AT STATUS COMMAND...: COMMAND with the stubs first on the PATH,
# failing call AT of TOOL (0: no call) with STATUS; the counts of every tool
# are in $work/count.
stubbed() {
  tool=$1 at=$2 status=$3
  shift 3
  rm -f "$work/count"/*
  env PATH="$stubs:$PATH" COUNT_DIR="$work/count" FAIL_TOOL="$tool" FAIL_AT="$at" FAIL_STATUS="$status" "$@"
}

# calls TOOL: how many times the scan without a failing step called TOOL.
calls() {
  cat "$work/base.count/$1" 2> /dev/null || echo 0
}

# every_step LABEL TOOLS COMMAND...: COMMAND scans a text that holds a hit
# (status 1); each call of each of TOOLS in turn fails with 134, and the
# scan then ends with status 2, its own "scan_text:" message on the standard
# error, and nothing on the standard output.
every_step() {
  label=$1 tools=$2
  shift 2
  stubbed none 0 0 "$@" > "$work/base.out" 2> "$work/base.err"
  same "$label: the scan without a failing step finds the hit" 1 "$?"
  rm -rf "$work/base.count"
  cp -R "$work/count" "$work/base.count"
  for tool in $tools; do
    count=$(calls "$tool")
    if [ "$count" -lt 1 ]; then
      echo "fail: $label: the scan calls $tool at least once"
      fail=1
      continue
    fi
    at=1
    while [ "$at" -le "$count" ]; do
      stubbed "$tool" "$at" 134 "$@" > "$work/step.out" 2> "$work/step.err"
      same "$label: call $at of $tool failing ends the scan with status 2" 2 "$?"
      holds "$label: call $at of $tool failing prints a scan_text message" '^scan_text: ' "$work/step.err"
      lacks "$label: call $at of $tool failing prints nothing on the standard output" '.' "$work/step.out"
      at=$((at + 1))
    done
  done
}

# group_steps: a step of the scanner that fails (awk, grep, sort, cut, sed,
# tr, wc, cat, or git) ends the scan with status 2 and a message of its own,
# for a text read by name, a text on the standard input, and a range.
group_steps() {
  text="$work/steps.txt"
  {
    printf 'see %s//%s/page\n' "$SCHEME" "$HOST"
    printf 'a clean line\n'
  } > "$text"
  every_step "a file" "awk grep sort cut sed cat tr wc" sh "$scan" "$text"
  every_step "standard input" "awk grep sort cut sed cat tr wc" sh -c 'sh "$1" < "$2"' _ "$scan" "$text"
  repo="$work/steps"
  git init -q "$repo"
  (
    cd "$repo" || exit 1
    echo base > README.md
    git_q add -A
    git_q commit -q -m "chore: base" -m "$TRAILER"
    cp "$text" data.txt
    git_q add -A
    git_q commit -q -m "chore: add a hit" -m "$TRAILER"
  )
  every_step "a range" "awk grep sort cut sed cat git" sh -c 'cd "$1" && sh "$2" --log HEAD~1..HEAD' _ "$repo" "$scan"
}

# prsetup: a throwaway repository of two commits, and a copy of pr_scan.sh
# beside a stub scan_text.sh. The stub reads its input (but for a range), and when its
# arguments hold STUB_ON, prints STUB_OUT and exits STUB_STATUS; else it
# exits 0 with nothing printed.
prsetup() {
  prrepo="$work/pr"
  prbin="$work/prbin"
  [ -d "$prrepo" ] || {
    git init -q "$prrepo"
    (
      cd "$prrepo" || exit 1
      echo base > README.md
      git_q add -A
      git_q commit -q -m "chore: base" -m "$TRAILER"
      echo more >> README.md
      git_q add -A
      git_q commit -q -m "chore: more" -m "$TRAILER"
    )
  }
  mkdir -p "$prbin"
  cp "$here/pr_scan.sh" "$prbin/pr_scan.sh"
  {
    echo '#!/bin/sh'
    echo 'case "$*" in *--log*) ;; *) cat > /dev/null ;; esac'
    echo 'case "$*" in'
    echo '  *"${STUB_ON:-no stub}"*) [ -z "${STUB_OUT:-}" ] || echo "$STUB_OUT"; exit "${STUB_STATUS:-0}" ;;'
    echo 'esac'
    echo 'exit 0'
  } > "$prbin/scan_text.sh"
}

# prscan [ENV=VALUE...]: pr_scan.sh over the repository of prsetup, its
# standard output and error in $work/pr.out, its status in $work/pr.status.
prscan() {
  (
    cd "$prrepo" || exit 1
    env BASE_SHA="$(git rev-parse HEAD~1)" HEAD_SHA="$(git rev-parse HEAD)" \
      PR_TITLE="chore: clean" PR_BODY="## Summary" "$@" sh "$prbin/pr_scan.sh" > "$work/pr.out" 2>&1
    echo $? > "$work/pr.status"
  )
}

# group_pr_failure: a failure of the scanner, at each of its four calls
# (the title, the body, a commit message, the added lines), is reported by
# pr_scan as its own FAIL line with exit 2, never as forbidden text; hits
# still end it with 1 and the line of the forbidden text.
group_pr_failure() {
  prsetup
  for status in 2 134; do
    for on in title body commit --log; do
      label="the scanner failing with $status on $on"
      prscan STUB_ON="$on" STUB_STATUS="$status"
      same "$label: pr_scan exits 2" 2 "$(cat "$work/pr.status")"
      holds "$label: its own FAIL line" "^FAIL scan: tools/scan_text[.]sh failed [(]status $status[)], so .* not all read" "$work/pr.out"
      lacks "$label: not the line of forbidden text" 'holds text' "$work/pr.out"
      lacks "$label: not the line of a clean scan" '^ok ' "$work/pr.out"
    done
  done
  prscan STUB_ON="--log" STUB_STATUS=1 STUB_OUT="a.txt:1: url: found"
  same "a hit: pr_scan exits 1" 1 "$(cat "$work/pr.status")"
  holds "a hit: the hit is printed" '^a[.]txt:1: url: found$' "$work/pr.out"
  holds "a hit: the line of forbidden text" '^FAIL scan: the pull request holds text' "$work/pr.out"
  lacks "a hit: not the line of a failed scanner" 'scan_text[.]sh failed' "$work/pr.out"
  prscan STUB_ON="body" STUB_STATUS=134 STUB_OUT="partial"
  same "a failure after a hit: pr_scan exits 2" 2 "$(cat "$work/pr.status")"
  prscan
  same "no failure: pr_scan exits 0" 0 "$(cat "$work/pr.status")"
  holds "no failure: the clean line" '^ok   scan: ' "$work/pr.out"
  # The real scanner with a TMPDIR that does not exist fails its mktemp.
  cp "$scan" "$here/rules.sh" "$prbin/"
  prscan TMPDIR="$work/no/such/dir"
  same "the real scanner failing: pr_scan exits 2" 2 "$(cat "$work/pr.status")"
  holds "the real scanner failing: its own FAIL line" '^FAIL scan: tools/scan_text[.]sh failed [(]status 2[)]' "$work/pr.out"
  lacks "the real scanner failing: not the line of forbidden text" 'holds text' "$work/pr.out"
}

# group_pr_locale: pr_scan runs its tr, sort, and grep in the C locale,
# whatever locale it is called in.
group_pr_locale() {
  prsetup
  rec="$work/prlocale"
  mkdir -p "$rec"
  for tool in tr sort grep; do
    real=$(command -v "$tool")
    {
      echo '#!/bin/sh'
      echo "echo \"\${LC_ALL-unset}\" >> \"$rec/$tool\""
      echo "exec $real \"\$@\""
    } > "$rec/$tool.sh"
    mkdir -p "$rec/bin"
    cp "$rec/$tool.sh" "$rec/bin/$tool"
    chmod +x "$rec/bin/$tool"
  done
  for called in C.UTF-8 en_US.UTF-8 POSIX; do
    rm -f "$rec/tr" "$rec/sort" "$rec/grep"
    prscan PATH="$rec/bin:$PATH" LC_ALL="$called" LANG="$called" STUB_ON="--log" STUB_STATUS=1 STUB_OUT="a.txt:1: url: found"
    for tool in tr sort grep; do
      if [ ! -s "$rec/$tool" ]; then
        echo "fail: pr_scan called from $called runs $tool at least once"
        fail=1
      elif [ "$(LC_ALL=C sort -u "$rec/$tool")" != C ]; then
        echo "fail: pr_scan called from $called runs every $tool in the C locale"
        printf 'got: %s\n' "$(LC_ALL=C sort -u "$rec/$tool" | tr '\n' ' ')"
        fail=1
      fi
    done
  done
}

# group_docs: the scanner's header, docs/codebase-map.md, and
# docs/conventions.md say the scanner reads bytes in the C locale; the header
# keeps its lines at most 76 columns and its Usage block (printed by usage)
# with the Exits lines; no byte of the scanner or its patterns is above 0x7F.
group_docs() {
  root=$(cd "$here/.." && pwd)
  header="$work/header"
  sed -n '1,/^set -u/p' "$scan" | sed -e '$d' -e 's/^# \{0,1\}//' | tr '\n' ' ' | tr -s ' ' > "$header"
  holds "the header says the scanner reads bytes in the C locale" 'bytes in the C locale' "$header"
  long=$(sed -n '1,/^set -u/p' "$scan" | LC_ALL=C awk 'length > 76' | wc -l | tr -d ' ')
  same "no line of the header is over 76 columns" 0 "$long"
  usage_out="$work/usage.out"
  sh "$scan" --log > /dev/null 2> "$usage_out"
  holds "usage prints the Usage line" '^Usage: sh tools/scan_text[.]sh' "$usage_out"
  holds "usage prints the Exits lines" '^Exits 1 when anything matched' "$usage_out"
  holds "usage prints the locale lines" 'C locale' "$usage_out"
  gates="$work/gates.group"
  awk '/^### Rule gates/ { on = 1; next } /^### / { on = 0 } on' "$root/docs/codebase-map.md" | tr '\n' ' ' > "$gates"
  holds "the Rule gates group of the codebase map says the C locale" 'bytes in the C locale' "$gates"
  line="$work/scanner.sentence"
  grep -F 'tools/scan_text.sh` being the one scanner' "$root/docs/conventions.md" > "$line"
  holds "docs/conventions.md says the one scanner reads bytes in the C locale" 'bytes in the C locale' "$line"
  for f in tools/scan_text.sh tools/rules.sh tools/pr_scan.sh tools/scan_locale_test.sh; do
    same "no byte above 0x7F in $f" 0 "$(LC_ALL=C grep -c '[^ -~	]' "$root/$f")"
  done
}

# group_backlog: the backlog groups that read the usage text of the scanner
# still pass with its Exits sentence of this change.
group_backlog() {
  out="$work/backlog.out"
  sh "$here/tools_backlog_test.sh" header-wrap-76 scan-header-wrap > "$out" 2>&1
  same "the header-wrap-76 and scan-header-wrap groups pass" 0 "$?"
  holds "the backlog groups end ok" '^ok   tools backlog: header-wrap-76 scan-header-wrap$' "$out"
}

all_groups="bytes steps pr-failure pr-locale docs backlog"
groups=${*:-$all_groups}
for g in $groups; do
  case $g in
    bytes) group_bytes ;;
    steps) group_steps ;;
    pr-failure) group_pr_failure ;;
    pr-locale) group_pr_locale ;;
    docs) group_docs ;;
    backlog) group_backlog ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   scan locale: $groups"; fi
exit "$fail"
