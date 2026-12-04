#!/bin/sh
# Tests that the git-tools change's panel spec says what the code and docs/plugins.md say.
# It reads the spec only; drop this test once the change is delivered, and its docs/codebase-map.md line with it.
# Usage: sh tools/git_tools_docs_test.sh [GROUP...]   with no group, every group runs; groups: spec
set -u
API=carat/plugin_api.rb
fail=0
SPEC=$(ls openspec/changes/git-tools/specs/git-panel/spec.md openspec/changes/archive/*-git-tools/specs/git-panel/spec.md 2>/dev/null | sed -n 1p)

# says TEXT BLOCK LABEL: the block holds TEXT.
says() {
  case $2 in
    *"$1"*) ;;
    *) echo "fail: $3 does not say: $1"; fail=1 ;;
  esac
}

# denies TEXT BLOCK LABEL: the block does not hold TEXT.
denies() {
  case $2 in
    *"$1"*) echo "fail: $3 still says: $1"; fail=1 ;;
  esac
}

# comment NAME: the comment lines directly above `def NAME(` in the plugin API, one line.
comment() {
  awk -v name="$1" '/^ *#/ { buf = buf " " $0; next } $0 ~ ("def " name "\\(") { print buf; exit } { buf = "" }' "$API" 2>/dev/null | tr -s ' #' ' '
}

group_spec() {
  line=$(grep 'Every git process of the panel SHALL run' "$SPEC" 2>/dev/null)
  says 'checked by the host against `language.trusted_roots`' "$line" "the panel's async-port requirement"
  denies 'accepted only inside the working directory' "$line" "the panel's async-port requirement"
}

groups=${*:-spec}
for g in $groups; do
  case $g in
    spec) group_spec ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
exit $fail
