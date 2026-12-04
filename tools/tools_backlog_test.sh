#!/bin/sh
# Tests the fixes of the tools-backlog change: what tools/agent_guard.sh
# admits and refuses, and the other tools the sprint's tasks touch.
# tools/tools_test.sh runs every group as a case.
# Usage: sh tools/tools_backlog_test.sh [GROUP...]   with no group, every group runs;
# groups: redirect-read, cp-target, openspec-pin
# Run from anywhere; paths come from this file's place.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
proj=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-backlog.XXXXXX")
trap 'rm -rf "$proj"' EXIT
git init -q "$proj" > /dev/null 2>&1

# check NAME WANT PATTERN COMMAND...: COMMAND exits with WANT and its
# output matches the extended regular expression PATTERN.
check() {
  name=$1 want=$2 pattern=$3
  shift 3
  out=$("$@" 2>&1)
  got=$?
  if [ "$got" = "$want" ] && printf '%s\n' "$out" | grep -q -E -- "$pattern"; then
    [ "${TOOLS_TEST_VERBOSE:-}" = 1 ] && echo "ok   $name"
  else
    echo "FAIL $name (exit $got, wanted $want and /$pattern/)"
    printf '%s\n' "$out" | sed 's/^/  | /'
    fail=1
  fi
}

# bash_call COMMAND: the contributor profile's answer to a Bash call of
# COMMAND, given already escaped for JSON, in the project PROJECT (default
# the scratch repository).
bash_call() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" |
    CLAUDE_PROJECT_DIR=${PROJECT:-$proj} sh "$here/agent_guard.sh" contributor
}

group_redirect_read() {
  check "redirect-read: refuses a read of /dev/tcp" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat < /dev/tcp/example/80'
  check "redirect-read: refuses a read of /dev/udp" 2 'an input redirection from /dev/udp/example/53' \
    bash_call 'cat </dev/udp/example/53'
  check "redirect-read: refuses a read of /dev/tcp after a descriptor" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat 3< /dev/tcp/example/80'
  check "redirect-read: refuses a quoted /dev/tcp" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat < \"/dev/tcp/example/80\"'
  check "redirect-read: admits a read of a project file" 0 '^$' bash_call 'cat < Makefile'
  check "redirect-read: admits a read of /dev/null" 0 '^$' bash_call 'cat < /dev/null'
  check "redirect-read: admits a read of a file named tcp" 0 '^$' bash_call 'cat < tmp/tcp'
}

group_cp_target() {
  check "cp-target: refuses cp -r -tbuild" 2 'the cp option -tbuild' bash_call 'cp -r -tbuild pipeline'
  check "cp-target: refuses cp -rt with its directory word" 2 'the cp option -rt' bash_call 'cp -rt build pipeline'
  check "cp-target: refuses cp -T" 2 'the cp option -T' bash_call 'cp -T a b'
  check "cp-target: refuses cp -S" 2 'the cp option -S' bash_call 'cp -S .bak a b'
  check "cp-target: refuses mv -t" 2 'the mv option -t' bash_call 'mv -t build a'
  check "cp-target: refuses mv -ft" 2 'the mv option -ft' bash_call 'mv -ft build a'
  check "cp-target: refuses mv -T" 2 'the mv option -T' bash_call 'mv -T a b'
  check "cp-target: admits cp -r and cp -a" 0 '^$' bash_call 'cp -r tools/a tmp/b && cp -a x y'
  check "cp-target: admits mv -f and mv -n" 0 '^$' bash_call 'mv -f tmp/a tmp/b && mv -n tmp/c tmp/d'
  check "cp-target: admits rm -rf, mkdir -p, and touch -t" 0 '^$' bash_call 'rm -rf tmp/a && mkdir -p tmp/b && touch -t 200101010000 tmp/c'
}

group_openspec_pin() {
  pin='npx @fission-ai/openspec@2.1.1'
  check "openspec-pin: refuses the bare command" 2 'the bare openspec command' bash_call 'openspec status --change c --json'
  check "openspec-pin: refuses the bare command alone" 2 'the bare openspec command' bash_call 'openspec'
  check "openspec-pin: refuses the bare command after a pinned one" 2 'the bare openspec command' \
    bash_call "$pin validate --all && openspec archive c -y"
  check "openspec-pin: names the pinned form" 2 'npx @fission-ai/openspec@2[.]1[.]1' bash_call 'openspec list'
  check "openspec-pin: admits the pinned npx form" 0 '^$' bash_call "$pin status --change c --json"
  check "openspec-pin: admits the pinned npx form with -y" 0 '^$' bash_call "npx -y @fission-ai/openspec@2.1.1 new change c"
  check "openspec-pin: still refuses another version" 2 'npx of other than' bash_call 'npx @fission-ai/openspec@2.1.0 list'
}

groups=${*:-redirect-read cp-target openspec-pin}
for g in $groups; do
  case $g in
    redirect-read) group_redirect_read ;;
    cp-target) group_cp_target ;;
    openspec-pin) group_openspec_pin ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   tools backlog: $groups"; fi
exit "$fail"
