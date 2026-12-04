#!/bin/sh
# Tests that the git-tools change's panel spec and the host comments of carat/plugin_api.rb say what the code and docs/plugins.md say, and that the labels of the plugin version test name the host it runs against.
# It reads the spec and the comment above each named method only; drop this test once the change is delivered, and its docs/codebase-map.md line with it.
# Usage: sh tools/git_tools_docs_test.sh [GROUP...]   with no group, every group runs; groups: spec, comments, commit, owner, labels
set -u
API=carat/plugin_api.rb
fail=0
SPEC=$(ls openspec/changes/git-tools/specs/git-panel/spec.md openspec/changes/archive/*-git-tools/specs/git-panel/spec.md 2>/dev/null | sed -n 1p)
HOSTSPEC=$(ls openspec/changes/git-tools/specs/plugin-host/spec.md openspec/changes/archive/*-git-tools/specs/plugin-host/spec.md 2>/dev/null | sed -n 1p)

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

group_comments() {
  cancel=$(comment cancel_task)
  says 'push or pull' "$cancel" "the comment of Host#cancel_task"
  says 'transport' "$cancel" "the comment of Host#cancel_task"
  says 'not one of the plugin' "$cancel" "the comment of Host#cancel_task"
  program=$(comment run_program)
  says 'git commit, push, or pull' "$program" "the comment of Host#run_program"
  says '--git-dir' "$program" "the comment of Host#run_program"
  says '--work-tree' "$program" "the comment of Host#run_program"
  says 'trusted roots' "$program" "the comment of Host#run_program"
}

group_commit() {
  commit=$(comment commit)
  says 'a message may hold at most 16384 bytes' "$commit" "the comment of Host#commit"
  says 'ends with "cannot run git"' "$commit" "the comment of Host#commit"
  denies 'and with "cannot run git"' "$commit" "the comment of Host#commit"
}

# The host runs a commit, a push, or a pull in the working directory's
# repository and reads no repository root: a trusted working directory makes
# no repository above it trusted, so the git plugin owns that check, and the
# comments, the spec, and docs/plugins.md say so.
group_owner() {
  says 'the plugin owns the check of the repository root' "$(comment commit)" "the comment of Host#commit"
  says 'the plugin owns the check of the repository root' "$(comment transport)" "the comment of Host#transport"
  for word in commit transport; do
    spec=$(grep "^API 2.[0-9]* SHALL give a plugin a host request, \`$word(" "$HOSTSPEC" 2>/dev/null)
    says 'the plugin owns the check of the repository root' "$spec" "the plugin-host spec of $word"
    row=$(grep "^| \`$word(" docs/plugins.md 2>/dev/null)
    says 'the plugin owns the check of the repository root' "$row" "the row of $word in docs/plugins.md"
  done
}

# The plugin version test's labels name the host version its assertions run
# against (the VERSION of carat/plugin_api.rb), in the test and its snapshot.
group_labels() {
  version=$(sed -n 's/^ *VERSION = "\([0-9.]*\)".*/\1/p' "$API" 2>/dev/null | sed -n 1p)
  for f in test/use_cases_plugins.rb test/use_cases_plugins.rb.expected; do
    labels=$(grep -o 'still loads on the [0-9.]* host' "$f" 2>/dev/null)
    case $labels in
      "") echo "fail: $f holds no label that names the host version"; fail=1; continue ;;
    esac
    others=$(printf '%s\n' "$labels" | grep -v "still loads on the $version host")
    case $others in
      "") ;;
      *) echo "fail: $f names a host other than $version: $others"; fail=1 ;;
    esac
  done
}

groups=${*:-spec comments commit owner labels}
for g in $groups; do
  case $g in
    spec) group_spec ;;
    comments) group_comments ;;
    commit) group_commit ;;
    owner) group_owner ;;
    labels) group_labels ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
exit $fail
