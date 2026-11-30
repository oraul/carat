#!/bin/sh
# Tests the shell tools behind CI and workflow v2, each in a temporary git
# repository or directory outside this one: tools/ci_scope.sh (which
# changes run the checks), tools/metrics.sh (the measurement and the
# comparison with main), tools/open_pr.sh (the pull request opened from
# pr.md), tools/agent_guard.sh (each profile's forms and refusals, and the
# agents' hook lines), tools/docs_lint.sh (budgets, content, wraps, paths,
# queue), tools/new.sh (every generator and its refusals),
# tools/spec_validate.sh (the archive preview, with a stub openspec),
# tools/spinel_warnings.sh (the build targets on a stub toolchain), every
# gate of tools/gates.sh, each passing and refusing, and tools/v2_test.sh.
# Prints "ok   NAME" or "FAIL NAME" and the output, then "P/T passed";
# exits 1 when any failed. Run by make tools-test.
#
# Forbidden text (addresses, links, model names) is assembled from pieces
# here, so this file does not trip the content gate it tests.
set -u

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
SCHEME="https:"
LINK="$SCHEME//example"".org/page"
MAIL="someone""@""example.org"
TIER="son""net"
passed=0
total=0

# expect NAME STATUS PATTERN COMMAND...: COMMAND exits with STATUS and its
# output matches the extended regular expression PATTERN.
expect() {
  name=$1 want=$2 pattern=$3
  shift 3
  total=$((total + 1))
  out=$("$@" 2>&1)
  got=$?
  if [ "$got" = "$want" ] && printf '%s\n' "$out" | grep -q -E -- "$pattern"; then
    passed=$((passed + 1))
    echo "ok   $name"
  else
    echo "FAIL $name (exit $got, wanted $want and /$pattern/)"
    printf '%s\n' "$out" | sed 's/^/  | /'
  fi
}

git_q() {
  git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"
}

# commit MESSAGE: commit everything with MESSAGE and the trailer.
commit() {
  git_q add -A
  git_q commit -q -m "$1" -m "$TRAILER"
}

# fresh NAME: a repository with a base commit on main and a branch
# chore/NAME checked out; prints nothing, changes into it.
fresh() {
  cd "$work" || exit 1
  rm -rf "$1"
  git_q init -q "$1"
  cd "$1" || exit 1
  mkdir -p docs tools test
  printf '## build: compile\nbuild:\n\ttrue\n' > Makefile
  echo "# map" > docs/codebase-map.md
  echo "# rules" > CLAUDE.md
  echo "# readme" > README.md
  echo "echo base" > tools/base.sh
  echo build/ > .gitignore
  commit "chore: base"
  git_q checkout -q -b "chore/$1"
}

gates() {
  BASE=main STAGES=lint sh "$here/gates.sh" "$@"
}

# ------------------------------------------------------------ ci_scope.sh

scope() {
  EVENT=$1 REPO=owner/carat SHA=$(git rev-parse HEAD) sh "$here/ci_scope.sh"
}

scope_case() {
  fresh scope
  mkdir -p "$(dirname "$2")"
  echo change >> "$2"
  commit "chore: change $2"
  expect "ci_scope: $2 on a pull request" 0 "^run=$1" scope pull_request
}

scope_case false docs/notes.md
scope_case false openspec/changes/x/proposal.md
scope_case false docs/sprints.tsv
scope_case true .claude/agents/x.md
scope_case true .claude/workflows/x.js
scope_case true .claude/settings.json
scope_case false .claude/commands/x.md
scope_case false docs/metrics-backlog.tsv
scope_case false docs/findings/x.md
scope_case false docs/backlog/_general.md
scope_case false docs/backlog/carat/adapters/tab_bar.rb.md
scope_case false docs/queue-feature.md
scope_case true docs/codebase-map.md
scope_case true docs/actions.md
scope_case true tools/x.sh
scope_case false LICENSE
scope_case false tools/spinel/LICENSE
expect "ci_scope: a run by hand always runs" 0 "^run=true" scope workflow_dispatch
expect "ci_scope: a run by hand runs tools-test" 0 "^tools=true$" scope workflow_dispatch

# tools_case WANT PATH: a pull request changing PATH writes tools=WANT, by
# TOOLS_RE, whatever run it writes.
tools_case() {
  fresh scope
  mkdir -p "$(dirname "$2")"
  echo change >> "$2"
  commit "chore: change $2"
  expect "ci_scope: tools=$1 for $2 on a pull request" 0 "^tools=$1$" scope pull_request
}

tools_case true tools/x.sh
tools_case true .claude/commands/x.md
tools_case true .claude/agents/x.md
tools_case true .github/workflows/x.yml
tools_case true Makefile
tools_case true docs/conventions.md
tools_case true docs/sprints/deferred.md
tools_case true docs/codebase-map.md
tools_case true test/lint.rb
tools_case false carat/domain/x.rb
tools_case false test/x.rb
tools_case false docs/notes.md
tools_case false LICENSE

mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"/commits?per_page"*) printf '%s\n' $FAKE_COMMITS ;;
  *head.sha*) echo "$FAKE_HEAD" ;;
  *number*) echo 7 ;;
  *tree.sha*) echo "$FAKE_TREE" ;;
  *check-runs*)
    if [ -n "${FAKE_GREEN:-}" ]; then
      case "$*" in *"commits/$FAKE_GREEN/"*) echo 1 ;; *) echo 0 ;; esac
    else
      echo "$FAKE_PASSED"
    fi ;;
esac
EOF
chmod +x "$work/bin/gh"
fresh push
echo code >> tools/x.sh
commit "chore: code"
tree=$(git rev-parse 'HEAD^{tree}')
expect "ci_scope: a push whose tree passed in its pull request skips" 0 "^run=false: the tree equals the head of pull request 7" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a push whose tree passed in its pull request skips tools-test" 0 "^tools=false$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a push whose pull request did not pass runs" 0 "^run=true" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=0 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
# The compile output (the main workflow's compiling steps): an equal-tree
# push whose units main's compile cache holds (CACHED, the probe's hit)
# compiles nothing, one without them warms the cache, a push whose tree
# differs from the passed head runs the full checks and compiles, and a
# pull request compiles only when its checks run.
expect "ci_scope: an equal-tree push whose units are cached compiles nothing" 0 "^compile=false$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: an equal-tree push without cached units compiles" 0 "^compile=true$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 CACHED=false EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a differing-tree push runs the full checks" 0 "^run=true: tools/x[.]sh is code" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE=0123abcd FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a differing-tree push compiles though its units are cached" 0 "^compile=true$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE=0123abcd FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
fresh pr-compile
echo change >> docs/notes.md
commit "chore: change the notes"
expect "ci_scope: a documentation-only pull request compiles nothing" 0 "^compile=false$" scope pull_request
cd "$work/push" || exit 1

# The two workflows: pull requests run ci.yml alone, whose job spin is the
# required check, with no step only main needs; main.yml never runs on a
# pull request, and each of its compiling steps runs only on compile.
pr_flow="$here/../.github/workflows/ci.yml"
main_flow="$here/../.github/workflows/main.yml"
# triggers FILE: the events of the workflow's on: block, one per line.
triggers() {
  awk '/^on:/ { on = 1; next } on && /^[^ ]/ { exit } on && /^  [a-z_]+:/ { sub(/^  /, ""); sub(/:.*/, ""); print }' "$1"
}
# ungated FILE: the run: line of every step that compiles or runs a compiled
# program (make dev-build, test-build, bench-budget, metrics, build, the
# release smoke test, or the toolchain) but whose if: does not name compile.
ungated() {
  awk '
    function check() { if (cmd ~ /make (dev-build|test-build|bench-budget|metrics|build|toolchain)( |$)|smoke_editor/ && cond !~ /outputs[.]compile == .true./) print cmd }
    /^      - name:/ { check(); cond = ""; cmd = "" }
    /^        if:/ { cond = $0 }
    /^        run:/ { cmd = $0 }
    END { check() }' "$1"
}
only_pull_requests() {
  [ "$(triggers "$1")" = pull_request ] && echo "pull requests only"
}
expect "ci workflows: the pull request workflow runs on pull requests only" 0 "^pull requests only$" only_pull_requests "$pr_flow"
expect "ci workflows: the pull request workflow keeps the required check spin" 0 "^  spin:$" grep -x '  spin:' "$pr_flow"
expect "ci workflows: a pull request runs no main-only step" 1 "^$" grep -E 'make build|smoke_editor|cache/save|refs/heads/main' "$pr_flow"
expect "ci workflows: the main workflow never runs on a pull request" 1 "^$" grep -x '  pull_request:' "$main_flow"
expect "ci workflows: the main workflow runs on a push to main" 0 "branches: \[main\]" grep -A1 -x '  push:' "$main_flow"
expect "ci workflows: no job of the main workflow is named spin" 1 "^$" grep -x '  spin:' "$main_flow"
expect "ci workflows: the main workflow compiles only on compile" 0 "^$" ungated "$main_flow"
# step_run FILE NAME: the commands of the run: of the step NAME, a block's
# lines unindented.
step_run() {
  awk -v name="$2" '
    /^      - name:/ { inside = ($0 == "      - name: " name); block = 0; next }
    inside && /^        run: [|]$/ { block = 1; next }
    inside && /^        run: / { sub(/^        run: /, ""); print; next }
    inside && block && /^          / { sub(/^          /, ""); print; next }
    inside && block { block = 0 }' "$1"
}
# A pull request's merge commit whose head replaces the scope script with
# one that skips everything: the Scope step answers with the base's script
# and rules, read from the first parent, which run the checks.
fresh scopebase
cp "$here/ci_scope.sh" "$here/rules.sh" tools/
commit "chore: the base's scope"
printf '#!/bin/sh\necho run=false: skip everything\n' > tools/ci_scope.sh
echo code >> tools/base.sh
commit "chore: a scope that skips"
mkdir -p "$work/runner"
expect "ci workflows: the scope step runs the base's scope script over a head that replaces it" 0 "^run=true: tools/base[.]sh is code" \
  env RUNNER_TEMP="$work/runner" GITHUB_OUTPUT="$work/runner/out" PR= HEAD_SHA= EVENT=pull_request REPO=owner/carat SHA="$(git rev-parse HEAD)" sh -e -c "$(step_run "$pr_flow" Scope)"
cd "$work/push" || exit 1

# A gh that answers a GitHub 5xx error body and fails for the queries
# matching FAKE_FAIL, as in main's CI run 246, and hands the rest to the
# stub above.
mkdir -p "$work/errbin"
cat > "$work/errbin/gh" <<EOF
#!/bin/sh
case "\$*" in
  *\$FAKE_FAIL*) printf '{\n  "message": "Server Error"\n}\n'; exit 1 ;;
esac
exec "$work/bin/gh" "\$@"
EOF
chmod +x "$work/errbin/gh"
# err_scope PATTERN: a push whose tree passed in its pull request, with
# the queries matching PATTERN failing, writing to $work/scope-out.
err_scope() {
  rm -f "$work/scope-out"
  env PATH="$work/errbin:$PATH" FAKE_FAIL="$1" GITHUB_OUTPUT="$work/scope-out" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
}
# well_formed: GITHUB_OUTPUT holds exactly run=true, one reason= line, one
# tools= line, and one compile= line.
well_formed() {
  [ "$(wc -l < "$work/scope-out")" -eq 4 ] && [ "$(sed -n 1p "$work/scope-out")" = "run=true" ] &&
    sed -n 2p "$work/scope-out" | grep -q -E '^reason=[^{}]+$' &&
    sed -n 3p "$work/scope-out" | grep -q -E '^tools=(true|false)$' &&
    [ "$(sed -n 4p "$work/scope-out")" = "compile=true" ] && echo well-formed
}
expect "ci_scope: a push whose number query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope number
expect "ci_scope: an error body leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_formed
expect "ci_scope: a push whose every query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope ""
expect "ci_scope: every query failing leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_formed
# A code path holding a line break, which git --name-only quotes as
# "tools/x\nrun=false.sh": the reason that names it stays one line.
fresh linebreak
nl_path=$(printf 'tools/x\nrun=false.sh')
echo code > "$nl_path"
commit "chore: add a path with a line break"
nl_scope() {
  rm -f "$work/scope-out"
  GITHUB_OUTPUT="$work/scope-out" EVENT=pull_request REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
}
expect "ci_scope: a path with a line break runs" 0 '^run=true: "tools/x\\nrun=false[.]sh" is code' nl_scope
expect "ci_scope: a path with a line break leaves GITHUB_OUTPUT one run, one reason, and one tools line" 0 "^well-formed$" well_formed


# A pull request's merge commit against its newest earlier head whose spin
# check passed (FAKE_GREEN): the heads are A (code) and B, merged into the
# base with no fast-forward, so the diff against the base holds code.
# green_pr NAME FILE: B changes FILE; leaves A, B, and the merge checked out.
green_pr() {
  fresh "$1"
  base=$(git rev-parse HEAD)
  echo code >> tools/x.sh
  commit "chore: code"
  green_a=$(git rev-parse HEAD)
  echo more >> "$2"
  commit "chore: change $2"
  green_b=$(git rev-parse HEAD)
  git_q checkout -q --detach "$base"
  git_q merge -q --no-ff -m merge "$green_b"
}
green_scope() {
  env PATH="$work/bin:$PATH" FAKE_COMMITS="$green_a $green_b" FAKE_GREEN="$1" EVENT=pull_request REPO=owner/carat SHA=x PR=7 HEAD_SHA="$green_b" sh "$here/ci_scope.sh"
}
green_pr green-docs docs/notes.md
expect "ci_scope: documentation since the last green head skips" 0 "^run=false: only documentation that no test reads changed since the last green head $green_a$" green_scope "$green_a"
expect "ci_scope: no green head runs" 0 "^run=true: tools/x[.]sh is code.*no earlier head of the pull request passed" green_scope none
expect "ci_scope: the head itself is never the green head" 0 "^run=true: .*no earlier head" green_scope "$green_b"
green_pr green-code tools/y.sh
expect "ci_scope: code since the last green head runs" 0 "^run=true: tools/y[.]sh is code.*changed since the last green head $green_a$" green_scope "$green_a"
# The fast stages make stages prints are check stages, tools-test among them.
expect "make: every fast stage is a check stage" 0 "^none$" sh -c 'm="$1/../Makefile"; all=" $(sed -n "s/^CHECK_STAGES := //p" "$m") "; out=; for s in $(sed -n "s/^FAST_STAGES := //p" "$m"); do case "$all" in *" $s "*) ;; *) out="$out $s" ;; esac; done; [ -n "$(sed -n "s/^FAST_STAGES := //p" "$m")" ] && echo "${out:-none}"' _ "$here"
# tools-test tests the pipeline's tools, agents, and workflows, which a
# pipeline change pushes, so the checker runs it before the push too.
expect "make: the fast list keeps tools-test" 0 "tools-test" sh -c 'sed -n "s/^FAST_STAGES := //p" "$1/../Makefile" | tr " " "\\n" | grep -x tools-test' _ "$here"
# Every repository path tools/tools_test.sh reads, through the tools
# directory's parent or in the generator kit, is one TOOLS_RE matches, so
# tools-test runs on it; prints each one missed, or checked.
tools_reads() {
  { grep -o '[$]here/[.][.]/[A-Za-z.][A-Za-z0-9_./-]*' "$here/tools_test.sh" | sed 's|^[$]here/[.][.]/||'
    sed -n '/^kit() {/,/^}/p' "$here/tools_test.sh" | sed -n '/tar -cf/,/tar -xf/p' | tr ' )' '\n\n' | grep -E '^[a-z][A-Za-z0-9_./-]*[.][a-z]+$'
  } | sort -u | while read -r p; do
    [ -d "$here/../$p" ] && p="$p/"
    printf '%s\n' "$p" | grep -q -E "$1" || echo "missed $p"
  done | awk '{ print; n++ } END { if (n == 0) print "checked" }'
}
tools_re=$(. "$here/rules.sh"; printf '%s' "$TOOLS_RE")
expect "rules: TOOLS_RE matches every repository path tools-test reads" 0 "^checked$" tools_reads "$tools_re"

# ------------------------------------------------------------- metrics.sh

mkdir -p "$work/metrics"
cd "$work/metrics" || exit 1
printf 'spinel-timing: phase=analysis ms=1000.0 x=1\nspinel-timing: phase=analysis_renarrow rounds=2\n' > carat.timing
printf 'spinel-timing: phase=analysis ms=2000.0 x=1\nspinel-timing: phase=analysis_renarrow rounds=3\n' > runner.timing
# The fake's allocations per key read BENCH_SMALL.BENCH_LARGE, 27.0 when
# neither is set, so a case sees the keys a scenario's runs took.
cat > "$work/bin/fake-bench" <<'EOF'
#!/bin/sh
for s in "$@"; do
  echo "$s lines=10 keys=10 handle=  1.0us render=  2.0us total=   50.0us worst= 9.0us@1 bytes=1 gc= 0.00% gc_runs=0 retained=0 open=1.0us tokenized=0.00 allocs=${BENCH_SMALL:-27}.${BENCH_LARGE:-0} alloc_bytes=1616"
done
EOF
chmod +x "$work/bin/fake-bench"
measure() {
  env CARAT_TIMING=carat.timing RUNNER_TIMING=runner.timing BENCH_RUN="$work/bin/fake-bench" sh "$here/metrics.sh" measure "$@"
}
expect "metrics: measure writes allocations per key" 0 "^allocs[.]lh[[:space:]]27[.]0$" measure base.tsv lh j
expect "metrics: measure writes time per key" 0 "^us[.]j[[:space:]]50[.]0$" cat base.tsv
expect "metrics: measure writes the rounds of each root" 0 "^rounds[.]runner[[:space:]]3$" cat base.tsv
expect "metrics: measure writes the analysis time of each root" 0 "^analysis_ms[.]carat[[:space:]]1000[.]0$" cat base.tsv
expect "metrics: measure refuses without the build reports" 1 "missing; make dev-build" \
  env CARAT_TIMING=gone.timing sh "$here/metrics.sh" measure x.tsv lh
expect "metrics: measure records the grep scenario by default, its allocation runs at 20 and 120 keys" 0 "^allocs[.]grep[[:space:]]20[.]120$" measure default.tsv
expect "metrics: measure runs the other default scenarios at the default keys" 0 "^allocs[.]open-ruby[[:space:]]27[.]0$" cat default.tsv
# compare SED-EXPRESSION [VAR=VALUE...]: base.tsv against a copy edited by it.
compare() {
  sed "$1" base.tsv > current.tsv
  shift
  env "$@" sh "$here/metrics.sh" compare base.tsv current.tsv
}
expect "metrics: compare passes the same measurement" 0 "no allocation or analysis-round regression" compare 's/^//'
expect "metrics: compare fails on more allocations per key" 1 "FAIL +allocs[.]lh +27[.]0 -> 27[.]5" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t27.5/'
expect "metrics: compare fails on more analysis rounds" 1 "FAIL +rounds[.]carat +2 -> 3" compare 's/^rounds[.]carat\t2/rounds.carat\t3/'
expect "metrics: compare fails on an unmeasured round count" 1 "not measured" compare 's/^rounds[.]carat\t2/rounds.carat\t?/'
expect "metrics: compare passes fewer allocations" 0 "ok +allocs[.]lh +27[.]0 -> 20[.]0" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t20.0/'
expect "metrics: compare only warns on slower time" 0 "warning +us[.]lh +50[.]0 -> 80[.]0: 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/'
expect "metrics: compare annotates a warning on GitHub Actions" 0 "::warning::us[.]lh is 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/' GITHUB_ACTIONS=true
expect "metrics: compare passes time within the tolerance" 0 "ok +us[.]lh +50[.]0 -> 55[.]0" compare 's/^us[.]lh\t50[.]0/us.lh\t55.0/'
expect "metrics: compare passes with a notice when there is no base" 0 "no base measurement" \
  sh "$here/metrics.sh" compare missing.tsv base.tsv

# ------------------------------------------------------------ open_pr.sh

# The pull request opened on the branch push, over a bare origin: the
# contributor's write, the merger's message, and the open-pr workflow's read, gate, and
# open in a depth-1 checkout of main, gh a stand-in that records what it
# was asked.
fresh openpr
git_q init -q --bare "$work/openpr.git"
git_q remote add origin "$work/openpr.git"
git_q checkout -q main
mkdir -p openspec/changes/archive/2026-01-01-older
printf 'chore: older\n\nolder body\n' > openspec/changes/archive/2026-01-01-older/pr.md
commit "chore: an older change's record"
git_q push -q origin main 2>/dev/null
git_q checkout -q -B chore/openpr main
mkdir -p build/pipeline openspec/changes/archive/2026-11-11-openpr
printf '## Summary\n\nOpens the pull request from pr.md.\n\n---\n\n## Changes\n\n- Add pr.md\n\n---\n\n## Testing\n\n- Run the security review, no finding\n\n---\n\n## Notes\n\nNone\n' > build/pipeline/openpr.body.md
expect "open_pr: write refuses a change with no archive" 1 "no archived change absent" \
  sh "$here/open_pr.sh" write absent "chore(tools): open on push"
expect "open_pr: write puts the title, a blank line, and the body into the archived change's pr.md" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" write openpr "chore(tools): open on push" > /dev/null && { printf "chore(tools): open on push\n\n"; cat build/pipeline/openpr.body.md; } | cmp -s - openspec/changes/archive/2026-11-11-openpr/pr.md && echo same' _ "$here"
cp build/pipeline/openpr.body.md "$work/openpr-good.md"
echo "Generated with a tool" >> build/pipeline/openpr.body.md
expect "open_pr: write refuses a body failing the pr-body gate" 1 "fails the pr-body gate" \
  sh "$here/open_pr.sh" write openpr "chore(tools): open on push"
cp "$work/openpr-good.md" build/pipeline/openpr.body.md
commit "chore: the pull request text"
# The squash message the merger passes is pr.md's body at the pushed head,
# its four sections' headings and three dividers kept, a blank line, and
# the trailer last; an older change's pr.md beside it is not taken, nor
# the worktree's copy.
printf 'chore: another text\n\n## Summary\n\nNot committed.\n' > openspec/changes/archive/2026-11-11-openpr/pr.md
expect "open_pr: message builds the squash message from a four-section pr.md, its headings and dividers kept" 0 "^same 4 3$" \
  sh -c 'sh "$1/open_pr.sh" message openpr "$(git rev-parse HEAD)" > "$2" && { cat "$3"; printf "\n%s\n" "$4"; } | cmp -s - "$2" && echo "same $(grep -c "^## " "$2") $(grep -c -x -e --- "$2")"' _ "$here" "$work/openpr-message" "$work/openpr-good.md" "$TRAILER"
git_q checkout -q -- openspec/changes/archive/2026-11-11-openpr/pr.md
expect "open_pr: message refuses a short sha" 1 "not a full commit sha" \
  sh "$here/open_pr.sh" message openpr "$(git rev-parse --short=12 HEAD)"
expect "open_pr: message refuses a change with no archived pr.md at the sha" 1 "holds no one archived pr.md of absent" \
  sh "$here/open_pr.sh" message absent "$(git rev-parse HEAD)"
expect "open_pr: message refuses a name that is not a change name" 1 "not a change name" \
  sh "$here/open_pr.sh" message ../openpr "$(git rev-parse HEAD)"
mkdir -p openspec/changes/archive/2026-01-02-emptypr openspec/changes/archive/2026-01-02-trailpr openspec/changes/archive/2026-01-03-twopr openspec/changes/archive/2026-01-04-twopr
printf 'chore: no body\n\n\n' > openspec/changes/archive/2026-01-02-emptypr/pr.md
printf 'chore: trailing blanks\n\n## Summary\n\nA line.  \n\n\n' > openspec/changes/archive/2026-01-02-trailpr/pr.md
printf 'chore: one\n\n## Summary\n\nOne.\n' > openspec/changes/archive/2026-01-03-twopr/pr.md
printf 'chore: two\n\n## Summary\n\nTwo.\n' > openspec/changes/archive/2026-01-04-twopr/pr.md
commit "chore: a pr.md without a body, one ending in blank lines, and a change archived twice"
expect "open_pr: message refuses a change with two archived pr.md at the sha" 1 "holds no one archived pr.md of twopr" \
  sh "$here/open_pr.sh" message twopr "$(git rev-parse HEAD)"
expect "open_pr: message refuses a pr.md with no body" 1 "has no body" \
  sh "$here/open_pr.sh" message emptypr "$(git rev-parse HEAD)"
expect "open_pr: message drops the body's trailing blank lines, keeping a line's trailing spaces" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" message trailpr "$(git rev-parse HEAD)" > "$3" && printf "## Summary\n\nA line.  \n\n%s\n" "$2" | cmp -s - "$3" && echo same' _ "$here" "$TRAILER" "$work/openpr-trail"
git_q reset -q --hard HEAD~1
git_q push -q origin chore/openpr 2>/dev/null
git_q checkout -q -b chore/bare main
echo plain >> README.md
commit "chore: no pr.md"
git_q push -q origin chore/bare 2>/dev/null
git_q checkout -q chore/openpr
git_q clone -q --no-local --depth=1 --branch main "$work/openpr.git" "$work/openpr-ws" 2>/dev/null
cd "$work/openpr-ws" || exit 1
expect "open_pr: pr.md is parsed into the title and the body" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" read chore/openpr "$2" > /dev/null && cmp -s "$2/body" "$3" && [ "$(cat "$2/title")" = "chore(tools): open on push" ] && echo same' _ "$here" "$work/openpr-read" "$work/openpr-good.md"
expect "open_pr: a branch without a new pr.md is left alone" 0 "holds no new pr.md: nothing to open" \
  sh "$here/open_pr.sh" read chore/bare "$work/openpr-bare"
expect "open_pr: a branch without a new pr.md leaves nothing to open" 0 "^$" ls -A "$work/openpr-bare"
expect "open_pr: a branch gone from origin is left alone" 0 "no branch chore/absent on origin: nothing to open" \
  sh "$here/open_pr.sh" read chore/absent "$work/openpr-absent"
expect "open_pr: a branch of no allowed type is refused" 1 "not a Conventional Branch" sh "$here/open_pr.sh" read wip/openpr "$work/openpr-wip"
expect "open_pr: main is refused as a branch" 1 "not a Conventional Branch" sh "$here/open_pr.sh" read main "$work/openpr-main"
expect "open_pr: the read title and body pass the gates" 0 "pass" sh "$here/open_pr.sh" gate "$work/openpr-read" "$here"
cp -R "$work/openpr-read" "$work/openpr-bad"
echo "Generated with a tool" >> "$work/openpr-bad/body"
expect "open_pr: a body failing the pr-body gate is refused" 1 "fails the pr-body gate" sh "$here/open_pr.sh" gate "$work/openpr-bad" "$here"
# The stand-in gh: pr list prints GH_PRS, the open pull requests of the
# head branch's name as "NUMBER CROSS-REPOSITORY" lines split at ";", as
# open's filter prints them; pr create and pr edit keep the title and body
# file in GH_DIR, pr create printing the new pull request's path, number
# GH_NEW (9), last; pr view prints them back, the body with GH_FOOTER;
# api prints the environment AI's rule, GH_POLICY ("false true": custom
# refs, not protected branches), and its refs, GH_RULES ("branch main"),
# failing when GH_RULES_FAIL is set.
mkdir -p "$work/openpr-bin" "$work/openpr-gh"
cat > "$work/openpr-bin/gh" <<'GH'
#!/bin/sh
echo "$*" >> "$GH_DIR/calls"
case "$1 $2" in
  "pr list") [ -z "${GH_PRS:-}" ] || printf '%s\n' "$GH_PRS" | tr ';' '\n' ;;
  "pr create"|"pr edit")
    verb=$2
    while [ $# -gt 0 ]; do
      case "$1" in
        --title) printf '%s\n' "$2" > "$GH_DIR/title"; shift ;;
        --body-file) cat "$2" > "$GH_DIR/body"; shift ;;
      esac
      shift
    done
    [ "$verb" != create ] || echo "o/r/pull/${GH_NEW-9}" ;;
  "pr view")
    case "$*" in
      *"--json title"*) cat "$GH_DIR/title" ;;
      *) cat "$GH_DIR/body"; printf '%s' "${GH_FOOTER:-}" ;;
    esac ;;
  "api repos/o/r/environments/AI") printf '%s\n' "${GH_POLICY-false true}" ;;
  "api repos/o/r/environments/AI/deployment-branch-policies") [ -z "${GH_RULES_FAIL:-}" ] || exit 1; [ -z "${GH_RULES-branch main}" ] || printf '%s\n' "${GH_RULES-branch main}" | tr ';' '\n' ;;
  *) exit 1 ;;
esac
GH
chmod +x "$work/openpr-bin/gh"
expect "open_pr: open creates the pull request and reads it back equal" 0 "opened the pull request 9 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: open created it on main from the branch" 0 "pr create --repo o/r --base main --head chore/openpr" cat "$work/openpr-gh/calls"
expect "open_pr: a pull request read back with a footer is refused" 1 "body differs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_FOOTER="A footer" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# An open pull request, opened by hand or holding an older text, gets
# pr.md's title and body from the push, never from a session's tool.
: > "$work/openpr-gh/calls"
expect "open_pr: an open pull request equal to pr.md is left as it is" 0 "already holds pr.md's title and body" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: an open pull request equal to pr.md gets no edit or create" 1 "^$" grep -n -E "pr (create|edit)" "$work/openpr-gh/calls"
printf 'chore: an older title\n' > "$work/openpr-gh/title"
printf 'an older body\n' > "$work/openpr-gh/body"
expect "open_pr: open sets an open pull request's title and body to pr.md's" 0 "set the title and body of the open pull request 7 of chore/openpr, its title and body equal" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: the edit names the pull request's number and pr.md's text" 0 "^same$" \
  sh -c 'grep -q -x -F "pr edit 7 --repo o/r --title chore(tools): open on push --body-file $1/body" "$2/calls" && cmp -s "$1/body" "$2/body" && echo same' _ "$work/openpr-read" "$work/openpr-gh"
expect "open_pr: an open pull request gets no create" 1 "^$" grep -n "pr create" "$work/openpr-gh/calls"
printf 'an older body\n' > "$work/openpr-gh/body"
expect "open_pr: an edit read back with a footer is refused" 1 "body differs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" GH_FOOTER="A footer" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: more than one open pull request is refused" 1 "has 2 open pull requests in o/r" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false;8 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# A fork's pull request on a branch of the same name is listed by --head:
# it is neither counted nor edited, so ours is opened, or edited by its
# number ("Fork pull requests sharing the branch name block open_pr.sh",
# "Restrict the open-pr edit path to same-repository pull requests").
: > "$work/openpr-gh/calls"
expect "open_pr: open opens its own pull request beside a fork's on the branch's name" 0 "opened the pull request 9 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="5 true;6 true" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: open reads back its created pull request by number, never a fork's" 0 "^good$" \
  sh -c 'grep -q "^pr create " "$1" && grep -q "^pr view 9 " "$1" && ! grep -q -E "^pr (view|edit) [56] " "$1" && echo good' _ "$work/openpr-gh/calls"
: > "$work/openpr-gh/calls"
printf 'chore: an older title\n' > "$work/openpr-gh/title"
expect "open_pr: open edits its own pull request by number beside a fork's" 0 "set the title and body of the open pull request 7 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="5 true;7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a fork's pull request on the branch's name is neither read, edited, nor joined by a create" 0 "^good$" \
  sh -c 'grep -q "^pr edit 7 " "$1" && ! grep -q -E "^pr (view|edit) 5 |^pr create " "$1" && echo good' _ "$work/openpr-gh/calls"
expect "open_pr: a list line without a number and repository flag is refused" 1 "printed no number and repository flag" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="1" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a malformed list line after a same-repository one is refused" 1 "printed no number and repository flag" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false;7 maybe" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a create printing no pull request number is refused" 1 "printed no pull request number" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_NEW= sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# The environment AI's rule, read before the token step: only the branch
# main alone passes ("pr-on-push security Low at
# .github/workflows/open-pr.yml:39").
expect "open_pr: rule passes the environment admitting the branch main alone" 0 "admits the branch main alone" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment admitting every branch" 1 "admits every branch as deployment refs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_POLICY="every branch" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment admitting the protected branches" 1 "admits the protected branches" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_POLICY="true false" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a ref beside main" 1 "admits branch main; branch dev as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="branch main;branch dev" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a pattern other than main" 1 "admits branch ma[*] as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="branch ma*" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a tag named main" 1 "admits tag main as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="tag main" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses custom refs naming none" 1 "admits no ref as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES= sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment it cannot read" 1 "cannot read the environment AI of x/y" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=x/y sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses deployment refs it cannot read" 1 "cannot read the deployment refs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES_FAIL=1 sh "$here/open_pr.sh" rule
expect "open_pr: rule takes no argument" 2 "open_pr.sh rule" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" rule main
expect "open_pr: rule refuses without GH_REPO" 1 "GH_REPO is not set" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO= sh "$here/open_pr.sh" rule
# --------------------------------------------------------- agent_guard.sh

# guard PROFILE COMMAND [DIR]: the guard's answer to a Bash call of
# COMMAND, given already escaped for JSON, in the project PROJECT (default
# /w).
guard() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1" ${3:+"$3"}
}

# guard_edit PROFILE TOOL PATH [DIR]: the guard's answer to an edit of
# PATH in the project PROJECT (default /w), whose text names a refused
# command.
guard_edit() {
  printf '{"tool_name":"%s","tool_input":{"file_path":"%s","old_string":"a","new_string":"\\"command\\": \\"git push\\""}}' "$2" "$3" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1" ${4:+"$4"}
}

# Every profile refuses the forms it cannot read and the commands it does
# not list, however they are written.
for p in read merger contributor; do
  expect "guard: $p allows a git read" 0 "^$" guard $p 'git --no-pager log --oneline -5 && git diff origin/main...HEAD | head -40'
  expect "guard: $p reads a lane's facts with tools/lane_facts.sh" 0 "^$" guard $p 'sh tools/lane_facts.sh c'
  expect "guard: $p refuses tools/lane_facts.sh other than one change name" 2 "tools/lane_facts.sh other than CHANGE" guard $p 'sh tools/lane_facts.sh c extra'
  expect "guard: $p refuses git push" 2 "refused for the $p profile: git push" guard $p 'git push origin chore/x'
  expect "guard: $p refuses a quoted verb" 2 "git push" guard $p "git 'push' origin x"
  expect "guard: $p refuses a quoted name" 2 "git push" guard $p '\"git\" push origin x'
  expect "guard: $p refuses an escaped name" 2 "git push" guard $p 'g\\it pu\\sh origin x'
  expect "guard: $p refuses a split verb" 2 "git push" guard $p "git pu''sh origin x"
  expect "guard: $p refuses ANSI-C quoting" 2 "a [$] expansion" guard $p "git \$'\\\\x70ush' origin x"
  expect "guard: $p refuses locale quoting" 2 "a [$] expansion" guard $p 'git $\"push\" origin x'
  expect "guard: $p refuses a parent step" 2 "a parent step" guard $p 'cat docs/../README.md'
  expect "guard: $p refuses a variable" 2 "a [$] expansion" guard $p 'git $V origin x'
  expect "guard: $p refuses a variable in double quotes" 2 "inside double quotes" guard $p 'sh \"$PWD/tools/run_state.sh\" show c'
  expect "guard: $p refuses a subshell" 2 "a subshell" guard $p '(git push origin x)'
  expect "guard: $p refuses a command substitution" 2 "a [$] expansion" guard $p 'echo $(git push origin x)'
  expect "guard: $p refuses a backquote substitution" 2 "a command substitution" guard $p 'echo `git push origin x`'
  expect "guard: $p refuses env" 2 "env is not a command" guard $p 'env git push origin x'
  expect "guard: $p refuses an environment assignment" 2 "an assignment of GIT_DIR" guard $p 'GIT_DIR=x git status'
  expect "guard: $p refuses a fake make for the checks" 2 "an assignment of MAKE" guard $p 'MAKE=true STAGES=lint sh tools/run_state.sh check c'
  expect "guard: $p refuses xargs" 2 "xargs is not a command" guard $p 'echo push | xargs git'
  expect "guard: $p refuses sh -c" 2 "a shell option: sh -c" guard $p 'sh -c \"git push origin x\"'
  expect "guard: $p refuses bash -c" 2 "bash is not a command" guard $p 'bash -c \"git push origin x\"'
  expect "guard: $p refuses eval" 2 "eval is not a command" guard $p 'eval git push origin x'
  expect "guard: $p refuses awk" 2 "awk is not a command" guard $p 'awk \"BEGIN { system(1) }\"'
  expect "guard: $p refuses a glob" 2 "glob or brace character" guard $p 'git pu? origin x'
  expect "guard: $p refuses brace expansion" 2 "glob or brace character" guard $p 'git {push,origin}'
  expect "guard: $p refuses a here-document" 2 "a here-document" guard $p 'cat <<EOF\ngit push\nEOF'
  expect "guard: $p refuses a command named by a path" 2 "a command named by a path" guard $p '/usr/bin/git push origin x'
  expect "guard: $p refuses a script outside its forms" 2 "the script tmp/x.sh is not one" guard $p 'sh tmp/x.sh'
  expect "guard: $p refuses gh" 2 "gh is not a command" guard $p 'gh pr merge 5 --squash'
  expect "guard: $p refuses a command on a later line" 2 "git push" guard $p 'git status\ngit push origin x'
  expect "guard: $p refuses a command after a comment" 2 "git push" guard $p 'ls # a note\ngit push origin x'
  expect "guard: $p refuses a carriage return before a comment" 2 "glob or brace character" guard $p 'ls\r#; git push origin x'
  expect "guard: $p refuses an escaped carriage return before a comment" 2 "glob or brace character" guard $p 'ls\u000d#; git push origin x'
  expect "guard: $p refuses git push over a line continuation" 2 "git push" guard $p 'git \\\npush origin x'
  expect "guard: $p refuses a push on the line after an escaped backslash" 2 "git push" guard $p 'echo x\\\\\ngit push'
  expect "guard: $p refuses a git alias" 2 "a git configuration override" guard $p 'git -c alias.p=push p origin x'
  expect "guard: $p refuses a git option it does not list" 2 "the git option --git-dir" guard $p 'git --git-dir=.git log'
  expect "guard: $p refuses update-ref" 2 "git update-ref is not" guard $p 'git update-ref refs/heads/main HEAD'
  expect "guard: $p refuses send-pack" 2 "git send-pack is not" guard $p 'git send-pack origin HEAD:main'
  expect "guard: $p refuses git config" 2 "git config is not" guard $p 'git config core.hooksPath tmp'
  expect "guard: $p refuses a forced branch" 2 "git branch other than a listing" guard $p 'git branch -f main HEAD'
  expect "guard: $p refuses a checkout of the tree" 2 "git checkout outside a worktree" guard $p 'git checkout -- .'
  expect "guard: $p refuses a git read that writes a file" 2 "git diff --output=x" guard $p 'git diff --output=x'
  expect "guard: $p refuses a fetch with a refspec" 2 "git fetch other than" guard $p 'git fetch origin x:refs/remotes/origin/main'
  expect "guard: $p refuses a remote that runs a command" 2 "git ls-remote of other than origin" guard $p 'git ls-remote --heads \"ext::sh -c x\" main'
  expect "guard: $p refuses a -C path outside the project's worktrees" 2 "git -C other than the project or a worktree" guard $p 'git -C \"my dir\" push origin x'
  expect "guard: $p refuses a repository of its own by -C" 2 "git -C other than the project or a worktree" guard $p 'git -C build/plan/ev fetch -q origin' build/plan
  expect "guard: $p allows -C of the project and of a worktree" 0 "^$" guard $p 'git -C /w log -1 && git -C . status && git -C tmp/.base log -1'
  expect "guard: $p refuses a line continuation inside a comment" 2 "git push" guard $p 'true # x \\\ngit push origin HEAD'
  expect "guard: $p reads a comment to its line break only" 0 "^$" guard $p 'ls # a; git push \\\ngit status'
  expect "guard: $p refuses a review record" 2 "tools/run_state.sh review" guard $p 'sh tools/run_state.sh review c security pass x HEAD'
  expect "guard: $p refuses a quoted review record" 2 "tools/run_state.sh review" guard $p "sh tools/run_state.sh re''view c security pass x"
  expect "guard: $p refuses a phase record" 2 "tools/run_state.sh phase" guard $p 'sh tools/run_state.sh phase c plan'
  expect "guard: $p refuses a stage record" 2 "tools/run_state.sh stage" guard $p 'sh tools/run_state.sh stage c lint 0'
  expect "guard: $p refuses an init" 2 "tools/run_state.sh init" guard $p 'sh tools/run_state.sh init c chore/c'
  expect "guard: $p refuses a push count" 2 "tools/run_state.sh set" guard $p 'sh tools/run_state.sh set c pushes 0'
  expect "guard: $p refuses the run state file" 2 "naming the run state's directory" guard $p 'cat build/pipeline/c.json'
  expect "guard: $p refuses a quoted run state path" 2 "naming the run state's directory" guard $p 'cat build/\"pipe\"line/c.json'
  expect "guard: $p refuses an unterminated quote" 2 "an unterminated quote" guard $p "echo 'x"
  expect "guard: $p reads a JSON escape as its character" 2 "inside double quotes" guard $p 'echo \"$(git push origin x)\"'
  expect "guard: $p reads an escaped quote as a quote" 2 "git push" guard $p 'echo 'x'; git push origin x'
  expect "guard: $p refuses a write outside the project" 2 "a write outside the project" guard $p 'echo x > /tmp/x'
  expect "guard: $p refuses a write under .git" 2 "a write under .git" guard $p 'echo x > .git/hooks/pre-commit'
  # The local settings Claude Code reads, which can turn the hooks off:
  # no profile writes one, even in a directory it may write (merge-path-lows).
  expect "guard: $p refuses a write of the local settings" 2 "a write of [.]claude/settings[.]local[.]json, a local settings file" guard $p 'echo x > .claude/settings.local.json' .
  expect "guard: $p refuses a write of the local settings through a dot segment" 2 "a local settings file" guard $p 'echo x > ./.claude/./settings.local.json' .
  expect "guard: $p refuses a write of the local servers in a worktree" 2 "a write of tmp/[.]lane-c/[.]mcp[.]json, a local settings file" guard $p 'echo x > tmp/.lane-c/.mcp.json' .
  expect "guard: $p refuses a write of the local instructions" 2 "a write of CLAUDE[.]local[.]md, a local settings file" guard $p 'echo x >> CLAUDE.local.md' .
  expect "guard: $p allows a write elsewhere in its directory" 0 "^$" guard $p 'echo x > tmp/x.md' .
  # date reads the clock; -s, --set or a prefix of it, a date operand,
  # and an option cluster could set it (merge-path-lows).
  expect "guard: $p refuses date -s" 2 "date -s, which can set the clock" guard $p 'date -s 2020-01-01'
  expect "guard: $p refuses a prefix of date --set" 2 "date --se, which can set the clock" guard $p 'date --se 2020-01-01'
  expect "guard: $p refuses a date operand" 2 "date 010100002020, which can set the clock" guard $p 'date 010100002020'
  expect "guard: $p refuses a cluster of date options" 2 "date -us, which can set the clock" guard $p 'date -us x'
  expect "guard: $p refuses date -d without its value" 2 "date -d or -r without its value" guard $p 'date -d'
  expect "guard: $p reads the clock with date" 0 "^$" guard $p 'date && date +%s && date -u +%Y-%m-%dT%H:%M:%SZ && date -d @1 +%s && date --iso-8601=seconds && date -r tools/x.sh -u'
  expect "guard: $p refuses a tool it does not judge" 2 "which this guard does not judge" guard_edit $p Read /w/README.md
done
expect "guard: an unknown profile refuses" 2 "no such profile" guard writer 'ls'
# A dry run of each agent's commands as its file under .claude/agents/
# names them, under its profile.
expect "guard: read runs the commit steps" 0 "^$" guard read 'git rev-parse HEAD && git rev-parse --short HEAD && git merge-base --is-ancestor HEAD origin/main && date -u +%Y%m%dT%H%M%SZ' build/plan
expect "guard: read prunes and writes its directory" 0 "^$" guard read 'mkdir -p build/plan/c && rm build/plan/c/backlog.md' build/plan
expect "guard: read reads the tree" 0 "^$" guard read 'git diff --quiet abc1234 HEAD -- tools/x.sh docs/y.md; git ls-files tools | wc -l; ls tools; grep -n \"def name\" carat/x.rb; git show --stat HEAD' build/plan
expect "guard: planner reads the run states" 0 "^$" guard read 'sh tools/run_state.sh status && sh tools/run_state.sh pending && sh tools/run_state.sh show c' build/plan
expect "guard: planner prepares its directory" 0 "^$" guard read 'mkdir -p build/plan && rm -f build/plan/goals.md' build/plan
expect "guard: checker runs the checks" 0 "^$" guard read 'sh tools/run_state.sh check c abc1234; sh tools/run_state.sh check c'
expect "guard: checker never starts the runner" 2 "tools/run_state.sh check-run" guard read 'sh tools/run_state.sh check-run c'
expect "guard: contributor refuses the removed backup command" 2 "tools/run_state.sh backup, which the workflow or another agent runs" guard contributor 'sh tools/run_state.sh backup c'
expect "guard: contributor never abandons a run" 2 "run_state.sh abandon" guard contributor 'sh tools/run_state.sh abandon c'
expect "guard: merger never abandons a run" 2 "run_state.sh abandon" guard merger 'sh tools/run_state.sh abandon c'
expect "guard: read refuses a backup" 2 "tools/run_state.sh backup" guard read 'sh tools/run_state.sh backup c'
expect "guard: checker records the figures first" 0 "^$" guard read 'sh tools/run_state.sh metric c phase.check=1200/5 first.check=0 rework=2 extra=1 stop=none estimate=small planned=0'
expect "guard: retrospective budgets the last row's change" 0 "^$" guard close 'tail -1 docs/metrics-backlog.tsv | cut -f1; sh tools/run_state.sh budget prev && sh tools/run_state.sh note c overrun \"prev: over: estimated small\"'
expect "guard: retrospective checks the squash commit" 0 "^$" guard close 'sh tools/run_state.sh show c && git show --stat abc1234 && BASE=abc1234~1 sh tools/gates.sh trailer && BASE=abc1234~1 sh tools/gates.sh content docs'
expect "guard: retrospective records its notes" 0 "^$" guard close 'sh tools/run_state.sh note c retro \"x; evidence: 3\" && sh tools/run_state.sh budget c && sh tools/run_state.sh review-due && sh tools/run_state.sh status'
expect "guard: the read profile lists backlog duplicates" 0 "^$" guard read 'sh tools/run_state.sh backlog-dups && sh tools/run_state.sh review-due' build/plan
expect "guard: the read profile lists the oldest backlog entries" 0 "^$" guard read 'sh tools/run_state.sh backlog-oldest docs/backlog docs/findings/a.md' build/plan
expect "guard: the contributor applies the sprint plan" 0 "^$" guard contributor 'sh tools/run_state.sh history && sh tools/run_state.sh groom'
expect "guard: the contributor applies its plan" 0 "^$" guard contributor 'sh tools/run_state.sh plan-apply c && sh tools/run_state.sh history c'
expect "guard: the contributor runs reviewed-edits" 0 "^$" guard contributor 'sh tools/run_state.sh reviewed-edits c'
expect "guard: only the contributor applies the sprint plan" 2 "which the workflow or another agent runs" guard read 'sh tools/run_state.sh groom' build/plan
# The closing start runs the run's last records: the phases no merge gate
# reads, notes, and the figures, never a review or a gated phase.
expect "guard: close records a closing phase" 0 "^$" guard close 'sh tools/run_state.sh phase c package abc1234 && sh tools/run_state.sh phase c ci abc1234 && sh tools/run_state.sh phase c merge abc1234 && sh tools/run_state.sh phase c retro abc1234 && sh tools/run_state.sh phase c report abc1234 && sh tools/run_state.sh note c extra-round \"why\" && sh tools/run_state.sh metric c phase.check=1200/5 first.check=1 rework=0 stop=none'
expect "guard: close records the CI stages" 0 "^$" guard close 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567 && sh tools/run_state.sh metric c ci_wait_calls=4'
expect "guard: close refuses CI stages at a short commit" 2 "only the close profile runs, as CHANGE COMMIT" guard close 'sh tools/run_state.sh ci-stages c abc1234'
expect "guard: read refuses the CI stages" 2 "only the close profile runs" guard read 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses the CI stages" 2 "which the workflow or another agent runs" guard merger 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567'
for gated in check quality security bench; do
  expect "guard: close refuses a $gated phase" 2 "the close profile records only" guard close "sh tools/run_state.sh phase c $gated abc1234"
done
expect "guard: close refuses a phase without its commit" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c report'
expect "guard: close refuses a phase at a word that is not a commit" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c report HEAD'
expect "guard: close records a phase at the merged commit" 0 "^$" guard close 'sh tools/run_state.sh phase c merge merged abc1234 || echo refused: 1; sh tools/run_state.sh phase c retro merged || echo refused: 2; sh tools/run_state.sh phase c report merged || echo refused: 3; sh tools/run_state.sh phase c merge merged'
expect "guard: close refuses a phase at another word" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c ci merged'
expect "guard: close refuses a reported commit beside the retro" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c retro merged abc1234'
expect "guard: close refuses a review record" 2 "tools/run_state.sh review" guard close 'sh tools/run_state.sh review c security pass x abc1234'
expect "guard: close refuses a push" 2 "git push" guard close 'git push origin x'
expect "guard: close names its profile" 2 "refused for the close profile" guard close 'sh tools/run_state.sh set c pushes 0'
expect "guard: read refuses a closing phase" 2 "the close profile records only" guard read 'sh tools/run_state.sh phase c report abc1234'
expect "guard: checker reads a failing log and compares" 0 "^$" guard read 'tail -60 build/stages/c/lint.log; grep -n -m 20 -E \"FAIL|rror|KILLED\" build/stages/c/lint.log; sh tools/run_state.sh bench c; sh tools/run_state.sh show c'
expect "guard: checker notes the tokens spent" 0 "^$" guard read 'sh tools/run_state.sh spent c && sh tools/run_state.sh bench c'
expect "guard: merger refuses spent" 2 "tools/run_state.sh spent" guard merger 'sh tools/run_state.sh spent c'
expect "guard: benchmark prepares the base" 0 "^$" guard read 'git worktree add --detach tmp/.base origin/main || git -C tmp/.base checkout -q --detach origin/main'
expect "guard: benchmark builds the base" 0 "^$" guard read 'make -C tmp/.base dev-build test-build bench-budget PREFIX=/w/tmp/.toolchain SPINEL_CACHE_DIR=/w/build/spinel-cache'
expect "guard: benchmark measures the base with the change's script" 0 "^$" guard read 'cd tmp/.base && sh /w/tools/metrics.sh measure build/metrics/current.tsv'
expect "guard: benchmark compares and records" 0 "^$" guard read 'make metrics && make metrics-compare BASE_METRICS=tmp/.base/build/metrics/current.tsv && make bench SCENARIOS=\"lh j\" && sh tools/run_state.sh metrics c build/metrics/current.tsv && git worktree remove --force tmp/.base'
expect "guard: quality reviewer reads the diff and notes" 0 "^$" guard read 'git diff origin/main...HEAD && git diff --name-only abc1234 HEAD && git rev-parse --short=12 HEAD && sh tools/run_state.sh note c quality-advisory \"abc1234 tools/x.sh:3 a reason; fix: an outline\"'
expect "guard: quality reviewer scopes a fix round" 0 "^$" guard read 'sh tools/run_state.sh scope c abc1234 tools/x.sh carat/domain/buffer.rb && git diff abc1234 HEAD'
expect "guard: quality reviewer runs the periodic mode" 0 "^$" guard read 'git fetch -q origin && git worktree add --detach tmp/.review-quality origin/main && git log --name-only -5 origin/main && git worktree remove --force tmp/.review-quality'
expect "guard: security reviewer runs its steps" 0 "^$" guard read 'git status --porcelain --untracked-files=no && git remote set-head origin main && git fetch -q origin && git -C tmp/.review-security checkout -q --detach origin/main && sh tools/run_state.sh note c security \"Low (3) tools/x.sh:1 a title; fix: an outline\"'
expect "guard: merger waits and records CI" 0 "^$" guard merger 'sh tools/run_state.sh metric c rework=0 && sh tools/run_state.sh show c && sh tools/ci_wait.sh 30 && sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: merger runs main's merge gates" 0 "^$" guard merger 'git worktree remove --force tmp/.merge-gates; git worktree add -q --detach tmp/.merge-gates origin/main && CHANGE=c RECORDS=\"security:pass:abc1234 quality:pass:abc1234 check:pass:abc1234\" sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses the branch's merge gates" 2 "the branch's tools/gates.sh merge" guard merger 'CHANGE=c RECORDS=\"security:pass:abc1234\" sh tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses another gate of main's copy" 2 "other than merge BODY" guard merger 'sh tmp/.merge-gates/tools/gates.sh records'
expect "guard: merger refuses another script under the worktree" 2 "the script tmp/.merge-gates/tools/run_state.sh is not one" guard merger 'sh tmp/.merge-gates/tools/run_state.sh show c'
expect "guard: contributor refuses main's merge gates" 2 "is not a command of this profile" guard contributor 'sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger verifies and records the merge" 0 "^$" guard merger 'git fetch -q --prune origin && git log -1 --format=%B origin/main && sh tools/run_state.sh set c merged abc1234 && git ls-remote --heads origin chore/x'
# sprint-guard-lows: lane-close takes the change being merged, whose run state holds
# the pushed head as gated: a real project with that run state, and one with a gate pass at another head.
lcproj="$work/lcproj"
mkdir -p "$lcproj/build/pipeline"
h40=0123456789abcdef0123456789abcdef01234567
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$h40" "$h40" > "$lcproj/build/pipeline/c.json"
printf '{\n  "pushed": "%s",\n  "gated": "none"\n}\n' "$h40" > "$lcproj/build/pipeline/other.json"
PROJECT=$lcproj
expect "guard: merger deletes the local branch and fast-forwards main" 0 "^$" guard merger 'sh tools/run_state.sh set c merged abc1234 && sh tools/run_state.sh lane-close c && git checkout -q main && git merge -q --ff-only origin/main && git branch -D chore/x'
unset PROJECT
# cheap-tier: the repository deletes a merged branch, so the merger runs
# no git push at all, the remote branch deletion included.
expect "guard: merger refuses the remote branch deletion" 2 "git push is not a command of this profile" guard merger 'git push origin --delete chore/x'
# The runner (cheap-tier): the resume recipe and the workflow's records,
# nothing to write, no gates, no push.
expect "guard: runner runs the resume steps" 0 "^$" guard runner 'git fetch -q origin && make doctor && make toolchain && sh tools/run_state.sh lane-open c chore/c && sh tools/run_state.sh init c chore/c && cd tmp/.lane-c && sh tools/run_state.sh trusted c && git -C tmp/.lane-c rev-parse --short=12 HEAD && cd tmp/.lane-c && sh tools/run_state.sh plan-needed c'
expect "guard: runner runs the records" 0 "^$" guard runner 'sh tools/run_state.sh review c security pass \"high=0 low=1\" abc1234 || echo refused: 1; sh tools/run_state.sh phase c check abc1234 && sh tools/run_state.sh note c overrun \"over\" && sh tools/run_state.sh set c records skip && sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567 && sh tools/run_state.sh metric c phase.check=1/2'
expect "guard: runner runs sprint planning's due step and sets the security-first hold" 0 "^$" guard runner 'sh tools/run_state.sh review-due && sh tools/run_state.sh init sprint-3 main && sh tools/run_state.sh set sprint-3 hold security-first'
expect "guard: runner sets the security-first hold only" 2 "set other than CHANGE records skip or CHANGE hold security-first" guard runner 'sh tools/run_state.sh set sprint-3 hold none'
# cheap-tier security Low: the late, held, and unpushed finding notes,
# which seed reads back as findings, are the close profile's alone.
for k in late-finding held-finding unpushed-finding; do
  expect "guard: runner refuses a $k note" 2 "which only the workflow's close profile records" guard runner "sh tools/run_state.sh note c $k x"
done
for c in 'make test' 'make -C tmp/.lane-c doctor' 'make doctor PREFIX=x' 'sh tools/gates.sh trailer' 'sh tools/run_state.sh push c' 'sh tools/run_state.sh check c' 'sh tools/run_state.sh set c merged abc1234' 'sh tools/run_state.sh init c other' 'sh tools/run_state.sh lane-open c chore/c extra' 'git push origin chore/c' 'git commit -m x' 'echo x > f' 'mkdir d'; do
  expect "guard: runner refuses $c" 2 "refused for the runner profile" guard runner "$c"
done
# The green line's fixture origin, on a reserved host, and the blob ids
# of its https form in the order of ORIGIN_IDS, which replace the pinned
# ones in the line under test; its ssh and scp forms are refused.
inv="https:/""/host.invalid/o/r.x"
inv_ssh="ssh:/""/git""@host.invalid/o/r.x"
inv_scp="git""@host.invalid:o/r.x"
inv_ids=$(for f in "$inv" "$inv.git"; do printf %s "$f" | git hash-object --stdin; done | paste -s -d '|' -)
expect "guard: merger hashes stdin" 0 "^$" guard merger 'git hash-object --stdin'
expect "guard: merger refuses a hash that writes the object" 2 "git hash-object other than --stdin" guard merger 'git hash-object -w --stdin'
expect "guard: merger refuses a hash through a path's filters" 2 "git hash-object other than --stdin" guard merger 'git hash-object --stdin --path=x'
expect "guard: read refuses git hash-object" 2 "git hash-object is not a command of this profile" guard read 'git hash-object --stdin'
expect "guard: merger hashes every object before the merge gates" 0 "^$" guard merger 'git fsck --no-dangling --no-progress origin/main'
expect "guard: merger refuses another fsck" 2 "git fsck other than" guard merger 'git fsck --lost-found origin/main'
expect "guard: read refuses git fsck" 2 "git fsck is not a command of this profile" guard read 'git fsck --no-dangling --no-progress origin/main'
expect "guard: merger reads main's tree into a worktree's index" 0 "^$" guard merger 'git -C tmp/.merge-gates read-tree origin/main'
expect "guard: merger refuses another read-tree" 2 "git read-tree other than of origin/main" guard merger 'git -C tmp/.merge-gates read-tree -u origin/main'
expect "guard: merger refuses a read-tree of the project's index" 2 "git read-tree outside a worktree" guard merger 'git read-tree origin/main'
expect "guard: merger refuses a read-tree of another worktree" 2 "git read-tree in other than the merge gates' copy tmp/[.]merge-gates: tmp/[.]lane-c" guard merger 'git -C tmp/.lane-c read-tree origin/main'
expect "guard: read refuses git read-tree" 2 "git read-tree is not a command of this profile" guard read 'git -C tmp/.merge-gates read-tree origin/main'
# The merger's first green: the green and red lines as the workflow builds
# them (mergeLines), and its two closing calls, each one call the guard
# admits.
expect "guard: merger runs the green line" 0 "^$" guard merger 'cd tmp/.lane-c && git worktree prune; git worktree remove --force tmp/.merge-gates; sh tools/run_state.sh metric c phase.check=1200/5 rework=0 stop=none estimate=medium && sh tools/run_state.sh set c ci \"green abc1234\" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null remote get-url origin | tr -d '\''\\n'\'' | GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null hash-object --stdin | grep -q -x -E '\'''"$inv_ids"''\'' && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null for-each-ref --sort=-refname refs/replace refs/remotes/origin/main | cut -f2 | tr -d '\''\\n'\'' | grep -q -x -F refs/remotes/origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null worktree add -q --detach tmp/.merge-gates origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null fsck --no-dangling --no-progress origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates read-tree origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates diff --quiet && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates ls-files --others | wc -c | grep -q -x -E '\'' *0'\'' && CHANGE=c RECORDS=\"security:pass:abc1234 quality:pass:abc1234 bench:pass:abc1234 check:pass:abc1234\" sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses another global configuration before git" 2 "a GIT_CONFIG_GLOBAL other than /dev/null" guard merger 'GIT_CONFIG_GLOBAL=tmp/g git fetch -q --prune origin'
expect "guard: merger refuses a pinned configuration before another command" 2 "an assignment before ls" guard merger 'GIT_CONFIG_NOSYSTEM=1 ls'
expect "guard: merger refuses another assignment before git" 2 "an assignment of BASE before git" guard merger 'BASE=main git fetch -q --prune origin'
expect "guard: merger records red CI" 0 "^$" guard merger 'sh tools/run_state.sh metric c rework=1 && sh tools/run_state.sh set c ci \"red abc1234\"'
expect "guard: merger waits as its file says" 0 "^$" guard merger 'sh tools/ci_wait.sh 180 && sh tools/ci_wait.sh 240 && sh tools/ci_wait.sh 300'
expect "guard: merger verifies the merge" 0 "^$" guard merger 'git fetch -q --prune origin && git log -1 --format=%H%n%B origin/main'
expect "guard: merger prints the squash message at the pushed head" 0 "^$" guard merger 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses open_pr message at a short sha" 2 "tools/open_pr.sh message other than CHANGE SHA" guard merger 'sh tools/open_pr.sh message c 0123456789ab'
expect "guard: read reads a lane's facts after a cd into its worktree" 0 "^$" guard read 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: contributor reads a lane's facts after a cd into its worktree" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: merger refuses tools/lane_facts.sh after a cd into a worktree, the branch's copy" 2 "tools/lane_facts.sh after cd tmp/.lane-c for the merger" guard merger 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: merger reads a lane's facts after a cd back to the project" 0 "^$" guard merger 'cd tmp/.lane-c && cd /w && sh tools/lane_facts.sh c'
expect "guard: merger refuses open_pr message after a cd into a worktree, the branch's copy" 2 "tools/open_pr.sh message after cd tmp/.lane-c" guard merger 'cd tmp/.lane-c && sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger prints the squash message before a cd into a worktree" 0 "^$" guard merger 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567 && cd tmp/.lane-c'
expect "guard: merger prints the squash message after a cd back to the project from a worktree" 0 "^$" guard merger 'cd tmp/.lane-c && cd /w && sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses open_pr message of a path" 2 "tools/open_pr.sh message other than CHANGE SHA" guard merger 'sh tools/open_pr.sh message ../c 0123456789abcdef0123456789abcdef01234567'
PROJECT=$lcproj
expect "guard: merger records the merge and cleans up" 0 "^$" guard merger 'sh tools/run_state.sh set c merged abc1234 && sh tools/run_state.sh lane-close c && git ls-remote --heads origin chore/x && git checkout -q main && git merge -q --ff-only origin/main && git branch -D chore/x'
unset PROJECT
expect "guard: contributor merges a moved main into its worktree's branch" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main c'
expect "guard: merger refuses merge-main, the contributor's" 2 "tools/run_state.sh merge-main" guard merger 'sh tools/run_state.sh merge-main c'
# sprint-guard-lows: lane-close and merge-main take only a change name.
expect "guard: merger refuses lane-close of a path" 2 "tools/run_state.sh lane-close other than CHANGE" guard merger 'sh tools/run_state.sh lane-close ../c'
expect "guard: merger refuses lane-close with no change or with two" 2 "tools/run_state.sh lane-close other than CHANGE" guard merger 'sh tools/run_state.sh lane-close c d'
expect "guard: contributor refuses merge-main of a path" 2 "tools/run_state.sh merge-main other than CHANGE" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main ../c'
expect "guard: contributor refuses merge-main with no change" 2 "tools/run_state.sh merge-main other than CHANGE" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main'
# lane-close of a lane other than the one merged (its gated is none, or it has no run state) and merge-main outside its own worktree.
PROJECT=$lcproj
expect "guard: merger refuses lane-close of another lane whose run state is not gated" 2 "lane-close of other, whose run state does not record" guard merger 'sh tools/run_state.sh lane-close other'
expect "guard: merger refuses lane-close of a change with no run state" 2 "lane-close of nope, whose run state does not record" guard merger 'sh tools/run_state.sh lane-close nope'
expect "guard: merger lane-closes the change whose run state is gated at its pushed head" 0 "^$" guard merger 'sh tools/run_state.sh lane-close c'
unset PROJECT
expect "guard: contributor refuses merge-main of one lane in another lane's worktree" 2 "merge-main c outside its worktree tmp/.lane-c" guard contributor 'cd tmp/.lane-other && sh tools/run_state.sh merge-main c'
expect "guard: contributor refuses merge-main with no cd into a worktree" 2 "merge-main c outside its worktree tmp/.lane-c" guard contributor 'sh tools/run_state.sh merge-main c'
expect "guard: contributor proposes and validates" 0 "^$" guard contributor 'npx -y @fission-ai/openspec@2.1.1 new change c && npx @fission-ai/openspec@2.1.1 validate \"c\" --strict --no-interactive && openspec status --change c --json'
expect "guard: contributor generates and checks" 0 "^$" guard contributor 'make new-ex-command NAME=sort SPEC=\"sor[t]\" AREA=12 && make test-one T=test/domain_buffer.rb && make diagnose-one T=carat/domain/buffer.rb && make -s lint docs-lint gates && make snapshots && make spec-validate'
expect "guard: contributor commits" 0 "^$" guard contributor 'git add -A && git -c user.name=\"Claude\" -c user.email=\"noreply@anthropic.com\" commit -q -m \"feat: x\" -m \"Co-Authored-By: Claude <noreply@anthropic.com>\" && git commit -q -F tmp/message.txt'
expect "guard: contributor records the plan" 0 "^$" guard contributor 'cp build/plan/queue-backlog.md docs/queue-backlog.md && cp build/plan/goals.md docs/goals.md && sh tools/run_state.sh history'
expect "guard: contributor archives" 0 "^$" guard contributor 'npx @fission-ai/openspec@2.1.1 archive c -y --skip-specs && npx @fission-ai/openspec@2.1.1 validate --all --strict --no-interactive'
expect "guard: contributor pushes and opens the pull request" 0 "^$" guard contributor 'sh tools/run_state.sh push c && sh tools/gates.sh pr-body build/pipeline/c.body.md && sh tools/run_state.sh set c pr 47 && sh tools/run_state.sh show c'
expect "guard: the contributor runs open_pr write and wait" 0 "^$" guard contributor 'sh tools/open_pr.sh write c \"chore(tools): open on push\" && sh tools/open_pr.sh wait c && sh tools/open_pr.sh wait c 300'
expect "guard: the contributor's git push of a tag is refused" 2 "git push" guard contributor 'git push origin refs/tags/pr/chore/c'
expect "guard: the contributor refuses the workflow's open_pr open" 2 "tools/open_pr.sh other than write, wait, or message" guard contributor 'sh tools/open_pr.sh open chore/c tmp/x'
expect "guard: the contributor refuses the workflow's open_pr read" 2 "tools/open_pr.sh other than write, wait, or message" guard contributor 'sh tools/open_pr.sh read chore/c tmp/x'
expect "guard: the contributor refuses open_pr write of another change" 2 "tools/open_pr.sh write other than" guard contributor 'sh tools/open_pr.sh write ../c t'
expect "guard: the contributor refuses open_pr wait past a number" 2 "tools/open_pr.sh wait other than" guard contributor 'sh tools/open_pr.sh wait c soon'
expect "guard: the merger refuses open_pr wait, the contributor's" 2 "tools/open_pr.sh wait is not a command of this profile" guard merger 'sh tools/open_pr.sh wait c'
expect "guard: the merger refuses open_pr write, the contributor's" 2 "tools/open_pr.sh write is not a command of this profile" guard merger 'sh tools/open_pr.sh write c t'
expect "guard: the contributor refuses open_pr message, the merger's" 2 "tools/open_pr.sh message is not a command of this profile" guard contributor 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: contributor pushes a CI fix" 0 "^$" guard contributor 'sh tools/run_state.sh push c --ci-fix'
expect "guard: contributor pushes a resume's review fix" 0 "^$" guard contributor 'sh tools/run_state.sh push c --review-fix'
expect "guard: contributor pushes the merge of a moved main" 0 "^$" guard contributor 'sh tools/run_state.sh push c --main-moved'
expect "guard: contributor refuses a push of another kind" 2 "push other than CHANGE \[--ci-fix [|] --review-fix [|] --main-moved [|] --pr-text\]" guard contributor 'sh tools/run_state.sh push c --force'
expect "guard: checker compares the change's files after a main-moved merge" 0 "^$" guard read 'sh tools/run_state.sh moved c abc1234'
expect "guard: checker refuses moved without a commit" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c'
expect "guard: checker refuses moved at a symbolic commit" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c HEAD'
expect "guard: checker refuses moved with an extra argument" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c abc1234 def5678'
expect "guard: checker runs settled in an advisory-only round" 0 "^$" guard read 'sh tools/run_state.sh settled c abc1234'
expect "guard: checker refuses settled without a commit" 2 "settled other than CHANGE COMMIT" guard read 'sh tools/run_state.sh settled c'
expect "guard: checker refuses settled at a symbolic commit" 2 "settled other than CHANGE COMMIT" guard read 'sh tools/run_state.sh settled c HEAD'
expect "guard: the contributor may not run settled" 2 "" guard contributor 'sh tools/run_state.sh settled c abc1234'
expect "guard: contributor merges main" 0 "^$" guard contributor 'git fetch -q origin && git merge --no-edit origin/main'
expect "guard: contributor moves and removes files" 0 "^$" guard contributor 'mkdir -p tools/x && git mv a.sh tools/x/a.sh && rm -f tmp/x && chmod +x tools/x/a.sh && touch tmp/y'
expect "guard: contributor reads lines and the tree" 0 "^$" guard contributor 'cd /w && sed -n 1,70p tools/x.sh; sed -n \"300,\\$p\" docs/backlog.md; find tools -name x.sh; git status --short | head'

# Each profile's own refusals.
expect "guard: read refuses a contributor command" 2 "cp is not a command" guard read 'cp a b'
expect "guard: read refuses a commit" 2 "git commit is not" guard read 'git commit -m x'
expect "guard: read refuses a set" 2 "tools/run_state.sh set" guard read 'sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: read refuses a push through the run state" 2 "tools/run_state.sh push" guard read 'sh tools/run_state.sh push c'
expect "guard: read refuses a make target it does not list" 2 "the make target check" guard read 'make check'
expect "guard: read refuses a command in a make variable" 2 "a shell character in the make variable SCENARIOS" guard read 'make bench SCENARIOS=\"lh; git push\"'
expect "guard: read refuses a toolchain elsewhere" 2 "PREFIX other than" guard read 'make -C tmp/.base dev-build PREFIX=/tmp/evil'
expect "guard: read refuses a make outside a worktree" 2 "make -C outside a worktree" guard read 'make -C tmp/.toolchain dev-build'
expect "guard: read refuses a cd elsewhere" 2 "cd other than" guard read 'cd build && cat pipeline/c.json'
expect "guard: read refuses a write outside its directory" 2 "a write outside build/plan" guard read 'echo x > tools/x.sh' build/plan
expect "guard: read refuses a removal outside its directory" 2 "a write outside build/plan" guard read 'rm tools/x.sh' build/plan
expect "guard: read refuses a removal without a directory" 2 "a write by an agent that writes no file" guard read 'rm tmp/x'
expect "guard: read refuses sed that writes" 2 "sed other than" guard read 'sed -i s/a/b/ x'
expect "guard: read refuses sed that runs a command" 2 "sed other than" guard read 'sed -n \"1e git push\" x'
expect "guard: read refuses find that runs a command" 2 "find -exec" guard read 'find . -exec git push \\;'
expect "guard: read refuses sort that writes" 2 "the sort option -o" guard read 'sort -o tools/x.sh x'
expect "guard: read refuses sort -o in a cluster" 2 "the sort option -o in -uo" guard read 'sort -uo .git/config x' build/plan
expect "guard: read refuses a long sort option by its prefix" 2 "the sort option --outp=.git/config" guard read 'sort --outp=.git/config x' build/plan
expect "guard: read refuses a sort compress program" 2 "the sort option -S" guard read 'sort -S 1 --compress-prog=sh x'
expect "guard: read refuses a long sort option after its operands" 2 "the sort option --compress-prog=sh" guard read 'sort x --compress-prog=sh'
expect "guard: read allows sort with its listed options" 0 "^$" guard read 'sort -u -k2,2 -t: -rn -k 3 x | sort -to -- -o'
expect "guard: read refuses uniq writing from stdin" 2 "uniq with a second operand" guard read 'printf x | uniq - .git/config' build/plan
expect "guard: read refuses uniq with an output file" 2 "uniq with a second operand" guard read 'uniq a b'
expect "guard: read refuses uniq's output file after --" 2 "uniq with a second operand" guard read 'uniq -c -- -a Makefile'
expect "guard: read allows uniq with one input" 0 "^$" guard read 'uniq -c a && sort a | uniq -u && uniq -d -'
for p in read merger contributor; do
  expect "guard: $p refuses printf -v with a subscript" 2 "printf with the option -v" guard $p "printf -v 'a[\$(id)]' x"
  expect "guard: $p refuses printf -v PATH" 2 "printf with the option -v" guard $p 'printf -v PATH x'
  expect "guard: $p refuses printf --" 2 "printf with the option --" guard $p 'printf -- -v x'
done
expect "guard: read allows printf with a format" 0 "^$" guard read "printf '%s\\\\n' a b"
expect "guard: read refuses git grep -O in a cluster" 2 "git grep -nOCMD, whose -O runs a command" guard read 'git grep -nOCMD x'
expect "guard: read refuses git grep's pager by a prefix" 2 "a prefix of --open-files-in-pager" guard read 'git grep --open=sh x'
expect "guard: read refuses textconv by a prefix" 2 "a prefix of --textconv" guard read 'git cat-file --textc HEAD:a'
expect "guard: read allows a git read with a long option" 0 "^$" guard read 'git log --no-ext-diff --exit-code --oneline -1 && git diff -O tmp/order --stat'
expect "guard: read refuses a quoted digit before a redirection" 2 "a write outside build/plan, links followed: 1" guard read 'rm -rf \"1\">/dev/null' build/plan
expect "guard: read refuses an escaped digit before a redirection" 2 "a write outside build/plan, links followed: 1" guard read 'rm -rf \\1>/dev/null' build/plan
expect "guard: read takes a bare digit before a redirection as a descriptor" 0 "^$" guard read 'rm -f build/plan/x 2>/dev/null' build/plan
expect "guard: read refuses a removal of /dev/null" 2 "a write outside the project: /dev/null" guard read 'rm -f /dev/null; echo x > /dev/null'
expect "guard: read refuses a removal of /dev/null in its directory" 2 "a write outside the project: /dev/null" guard read 'rm /dev/null' build/plan
expect "guard: read refuses a metrics script of another form" 2 "tools/metrics.sh other than" guard read 'sh tools/metrics.sh shell'
expect "guard: read refuses a measurement into .git" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure .git/config'
expect "guard: read refuses a measurement outside the project" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure /tmp/x'
expect "guard: read refuses a measurement into another project file" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure /w/.claude/settings.json'
expect "guard: read refuses a measurement into the toolchain" 2 "tools/metrics.sh measure into other than a worktree" guard read 'sh tools/metrics.sh measure tmp/.toolchain/build/metrics/current.tsv'
expect "guard: read refuses a measurement with other than scenario names" 2 "tools/metrics.sh measure with other than scenario names: /tmp/x" guard read 'sh tools/metrics.sh measure build/metrics/current.tsv lh /tmp/x'
expect "guard: read refuses a measurement without OUT" 2 "tools/metrics.sh measure without OUT" guard read 'sh tools/metrics.sh measure'
expect "guard: read refuses a comparison of another form" 2 "tools/metrics.sh compare other than BASE CURRENT" guard read 'sh tools/metrics.sh compare a b c'
expect "guard: read measures into the project or a worktree and compares" 0 "^$" guard read 'sh tools/metrics.sh measure build/metrics/current.tsv lh dot-ciw && sh tools/metrics.sh measure /w/build/metrics/current.tsv && sh tools/metrics.sh measure /w/tmp/.base/build/metrics/current.tsv && sh tools/metrics.sh compare a.tsv b.tsv'
expect "guard: read refuses the merge gate" 2 "tools/gates.sh with other than gate names" guard read 'sh tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: read refuses an assignment before another script" 2 "an assignment before tools/run_state.sh" guard read 'BASE=x sh tools/run_state.sh show c'
expect "guard: merger refuses the deletion of main" 2 "git push is not a command of this profile" guard merger 'git push origin --delete main'
expect "guard: merger refuses a second ref after the branch" 2 "git push is not a command of this profile" guard merger 'git push origin --delete chore/x main'
expect "guard: merger refuses another push" 2 "git push is not a command of this profile" guard merger 'git push origin HEAD:main'
expect "guard: merger refuses the deletion of main locally" 2 "git branch other than" guard merger 'git branch -D main'
expect "guard: merger refuses another merge" 2 "git merge other than" guard merger 'git merge origin/chore/x'
expect "guard: merger refuses a pull request record" 2 "tools/run_state.sh set of pr" guard merger 'sh tools/run_state.sh set c pr 5'
expect "guard: merger refuses a forged CI record" 2 "a CI record other than" guard merger 'sh tools/run_state.sh set c ci green'
expect "guard: merger refuses make" 2 "make is not a command" guard merger 'make metrics'
expect "guard: merger refuses another body" 2 "not a pull request body file" guard merger 'CHANGE=c sh tmp/.merge-gates/tools/gates.sh merge README.md'
expect "guard: contributor refuses git push" 2 "git push is not" guard contributor 'git push -u origin chore/x'
expect "guard: contributor refuses a push of another form" 2 "tools/run_state.sh push other than" guard contributor 'sh tools/run_state.sh push c --force'
# The contributor pushes only through tools/run_state.sh push: every git
# push it could run itself is refused, a push to a backup ref included.
for c in 'git push -q --atomic origin HEAD:refs/backup/chore/x main:refs/backup-base/chore/x' 'git push origin HEAD:refs/backup/chore/x' 'git -C . push origin HEAD:refs/backup/chore/x' 'git -c core.hooksPath=/dev/null push origin chore/x' 'GIT_CONFIG_NOSYSTEM=1 git --no-pager push origin chore/x' 'git push origin --delete chore/x'; do
  expect "guard: contributor refuses $c" 2 "git push is not a command of this profile" guard contributor "$c"
done
expect "guard: contributor pushes through tools/run_state.sh" 0 "^$" guard contributor 'sh tools/run_state.sh push c'
# contributor-self-check: the contributor runs the check of its own head,
# never one backing a commit, and no other verb of the checker.
expect "guard: contributor runs the check of its change" 0 "^$" guard contributor 'sh tools/run_state.sh check c'
expect "guard: contributor runs the check of its change in its worktree" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh check c'
expect "guard: contributor refuses a check that backs a commit" 2 "tools/run_state.sh check other than CHANGE, with no commit" guard contributor 'sh tools/run_state.sh check c abc1234'
expect "guard: contributor refuses a check of no change" 2 "tools/run_state.sh check other than CHANGE, with no commit" guard contributor 'sh tools/run_state.sh check'
for v in metric settled moved; do
  expect "guard: contributor refuses the checker's $v" 2 "tools/run_state.sh $v" guard contributor "sh tools/run_state.sh $v c abc1234"
done
expect "guard: contributor refuses a CI record" 2 "tools/run_state.sh set of ci" guard contributor 'sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: contributor refuses a reset" 2 "git reset is not" guard contributor 'git reset --hard HEAD~1'
expect "guard: contributor refuses another git configuration" 2 "a git configuration override: -c core.hooksPath=tmp" guard contributor 'git -c core.hooksPath=tmp commit -m x'
expect "guard: contributor refuses a merge of another branch" 2 "git merge other than of origin/main" guard contributor 'git merge origin/chore/x'
expect "guard: contributor refuses a make option that runs text" 2 "the make option --eval" guard contributor 'make --eval=x lint'
expect "guard: contributor refuses a make variable it does not list" 2 "the make variable SPIN" guard contributor 'make lint SPIN=x'
expect "guard: contributor refuses a command in a make variable" 2 "a shell character in the make variable T" guard contributor 'make test-one T=\"x; git push\"'
expect "guard: contributor refuses npx of another package" 2 "npx of other than" guard contributor 'npx cowsay x'
# OpenSpec only at the pinned version: a tag or the bare name runs whatever
# the registry or npx's cache names, beside the push credentials.
expect "guard: contributor refuses npx of OpenSpec at latest" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx -y @fission-ai/openspec@latest validate --all --strict --no-interactive'
expect "guard: contributor refuses npx of OpenSpec unversioned" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx @fission-ai/openspec validate --all'
expect "guard: contributor refuses npx of another OpenSpec version" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx --yes @fission-ai/openspec@2.1.0 list'
expect "guard: contributor refuses a script by a path" 2 "a command named by a path" guard contributor './tools/run_state.sh push c'
expect "guard: contributor refuses a link" 2 "ln is not a command" guard contributor 'ln -s c.json build/x'
expect "guard: contributor refuses a copy into .git" 2 "a write under .git" guard contributor 'cp x .git/hooks/pre-commit'
expect "guard: contributor refuses a removal of the run state's parent" 2 "the directory that holds the run state's" guard contributor 'rm -rf build'
expect "guard: contributor refuses a removal of the project" 2 "a write outside the project" guard contributor 'rm -rf .'
expect "guard: contributor refuses a move onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'mv x /dev/null'
expect "guard: contributor refuses a copy onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'cp x /dev/null'
expect "guard: contributor allows a redirection to /dev/null" 0 "^$" guard contributor 'ls 2>/dev/null >/dev/null'
expect "guard: contributor refuses a long option of a writing command" 2 "the cp option --target-directory=/tmp" guard contributor 'cp --target-directory=/tmp x'
expect "guard: contributor refuses a move onto the body file" 2 "a write to the run state's directory" guard contributor 'mv tmp/x build/pipeline/c.body.md'
expect "guard: contributor refuses the run state file beside the body file" 2 "naming the run state's directory" guard contributor 'cat build/pipeline/c.body.md build/pipeline/c.json'
expect "guard: contributor refuses a body gate on another file" 2 "not a pull request body file" guard contributor 'sh tools/gates.sh pr-body build/pipeline/c.json'
expect "guard: contributor refuses a step inside the quoted body file" 2 "not a pull request body file" guard contributor 'sh tools/gates.sh pr-body \"build/pipeline/x.body.md /y\"'
expect "guard: contributor refuses a quoted blank and a parent step after the body file" 2 "a parent step" guard contributor 'printf x > \"build/pipeline/x.body.md /../x.json\"'
expect "guard: contributor allows the body gate by its absolute path" 0 "^$" guard contributor 'sh /w/tools/gates.sh pr-body /w/build/pipeline/c.body.md'

# File tools: a write target judged by its path and its real path.
expect "guard: contributor refuses an edit of the run state" 2 "a write to the run state's directory" guard_edit contributor Edit /w/build/pipeline/c.json
expect "guard: contributor allows an edit elsewhere, whatever its text" 0 "^$" guard_edit contributor Write /w/tools/x.sh
expect "guard: contributor refuses an edit outside the project" 2 "a write outside the project" guard_edit contributor Write /etc/x
expect "guard: contributor refuses an edit of the git configuration" 2 "a write under .git" guard_edit contributor Edit /w/.git/config
expect "guard: contributor writes the body file" 0 "^$" guard_edit contributor Write /w/build/pipeline/c.body.md
expect "guard: contributor refuses a path through the body file" 2 "a parent step" guard_edit contributor Write /w/build/pipeline/c.body.md/../c.json
expect "guard: read refuses a file edit without a directory" 2 "a write by an agent that writes no file" guard_edit read Write /w/tools/x.sh
expect "guard: read allows a file in its directory, whatever its text" 0 "^$" guard_edit read Write /w/build/plan/c/queue.md build/plan
expect "guard: read allows a relative path in its directory" 0 "^$" guard_edit read Write build/plan/queue-backlog.md build/plan
expect "guard: read refuses a file outside its directory" 2 "a write outside build/plan" guard_edit read Write /w/tools/x.sh build/plan
expect "guard: read refuses a parent step out of its directory" 2 "a parent step" guard_edit read Write /w/build/plan/../../tools/x.sh build/plan
expect "guard: merger refuses every file edit" 2 "a write by an agent that writes no file" guard_edit merger Write /w/tmp/x.md
expect "guard: merger refuses the body file" 2 "a write to the run state's directory" guard_edit merger Write /w/build/pipeline/c.body.md

# A real tree: a body file that is a link to the run state, a directory
# linked to the run state's, and a link out of the planner's directory.
proj="$work/proj"
mkdir -p "$proj/build/pipeline" "$proj/build/plan" "$proj/tmp" "$proj/tools"
echo '{}' > "$proj/build/pipeline/c.json"
ln -s c.json "$proj/build/pipeline/d.body.md"
ln -s ../build/pipeline "$proj/tmp/run"
ln -s ../../tools "$proj/build/plan/out"
ln -s missing "$proj/tmp/gone"
ln -s nope/../run/c.json "$proj/tmp/hop"
ln -s ../build/pipeline/c.body.md "$proj/tmp/body"
PROJECT=$proj
expect "guard: contributor refuses the body gate on a linked body file" 2 "a pull request body file that is a link" guard contributor 'sh tools/gates.sh pr-body build/pipeline/d.body.md'
expect "guard: merger refuses the merge gate on a linked body file" 2 "a pull request body file that is a link" guard merger 'sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/d.body.md'
expect "guard: contributor refuses a write to a linked body file" 2 "a pull request body file that is a link" guard_edit contributor Write "$proj/build/pipeline/d.body.md"
expect "guard: contributor refuses a write through a link to the body file" 2 "a write to the run state's directory" guard_edit contributor Write "$proj/tmp/body"
expect "guard: contributor refuses a linked directory into the run state" 2 "a write to the run state's directory" guard_edit contributor Write "$proj/tmp/run/c.json"
expect "guard: contributor refuses a redirection through a linked directory" 2 "a write to the run state's directory" guard contributor 'cat x > tmp/run/c.json'
expect "guard: contributor refuses a copy through a linked directory" 2 "a write to the run state's directory" guard contributor 'cp x tmp/run/'
expect "guard: contributor refuses a path through a dangling link" 2 "a dangling link" guard_edit contributor Write "$proj/tmp/gone/x/c.json"
expect "guard: contributor refuses a parent step after a missing directory" 2 "a parent step" guard_edit contributor Write "$proj/tmp/nope/../run/c.json"
expect "guard: contributor refuses a relative parent step" 2 "a parent step" guard_edit contributor Write "tmp/nope/../run/c.json"
expect "guard: contributor refuses a link whose target steps back" 2 "a parent step after a missing directory" guard_edit contributor Write "$proj/tmp/hop"
expect "guard: contributor allows a name with two dots" 0 "^$" guard_edit contributor Write "$proj/tmp/a..b.md"
expect "guard: read allows a name with two dots in its directory" 0 "^$" guard_edit read Write "$proj/build/plan/a..b.md" build/plan
expect "guard: read refuses a link out of its directory" 2 "a write outside build/plan, links followed" guard_edit read Write "$proj/build/plan/out/x.sh" build/plan
expect "guard: read refuses a redirection through a link out of its directory" 2 "a write outside build/plan, links followed" guard read 'echo x > build/plan/out/x.sh' build/plan
expect "guard: read allows a file in its real directory" 0 "^$" guard_edit read Write "$proj/build/plan/queue.md" build/plan
expect "guard: contributor writes the body file in a real tree" 0 "^$" guard_edit contributor Write "$proj/build/pipeline/c.body.md"
expect "guard: contributor allows the body gate in a real tree" 0 "^$" guard contributor 'sh tools/gates.sh pr-body build/pipeline/c.body.md'
# A link to the local settings, a .claude linked elsewhere, and a move
# onto the .claude directory (merge-path-lows).
mkdir -p "$proj/tmp/conf"
ln -s tmp/conf "$proj/.claude"
ln -s ../.claude/settings.local.json "$proj/tmp/settings"
expect "guard: contributor refuses a write through a link to the local settings" 2 "a write of .*tmp/settings, a local settings file" guard_edit contributor Write "$proj/tmp/settings"
expect "guard: contributor refuses a copy onto the local settings through a linked .claude" 2 "a write of tmp/conf/settings[.]local[.]json, a local settings file" guard contributor 'cp x tmp/conf/settings.local.json'
expect "guard: contributor refuses a move into the .claude directory" 2 "a write of [.]claude/, a local settings file" guard contributor 'mv tmp/x .claude/'
expect "guard: contributor writes beside the linked .claude's target" 0 "^$" guard contributor 'cp x tmp/conf/other.json'
expect "guard: contributor refuses a copy into the project root, where a directory could bring a local settings file" 2 "a write outside the project: [.]" guard contributor 'cp -r tmp/x .'
rm -f "$proj/.claude" "$proj/tmp/settings"
# A measurement through a link into .git, in a worktree and in the project.
git_q init -q "$proj"
git_q -C "$proj" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$proj" worktree add -q --detach tmp/.base
ln -s ../../.git "$proj/tmp/.base/build"
expect "guard: read refuses a measurement through a link in a worktree" 2 "a path through a link: build/metrics" guard read 'cd tmp/.base && sh tools/metrics.sh measure build/metrics/current.tsv'
expect "guard: read refuses a measurement into a linked worktree path" 2 "a path through a link" guard read "sh tools/metrics.sh measure $proj/tmp/.base/build/metrics/current.tsv"
expect "guard: read measures into the project in a real tree" 0 "^$" guard read "sh tools/metrics.sh measure $proj/build/metrics/current.tsv"
ln -s ../.git "$proj/build/metrics"
expect "guard: read refuses a measurement through a link in the project" 2 "a path through a link" guard read "sh tools/metrics.sh measure $proj/build/metrics/current.tsv"
# Git and make run only in a worktree of the project's own repository: a
# repository planted at tmp/.NAME, a link to a worktree, and a worktree
# of another repository are refused; a worktree not there yet is admitted
# for the call that adds it, and add and remove go by the name.
git_q init -q "$work/elsewhere"
git_q -C "$work/elsewhere" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$work/elsewhere" worktree add -q --detach "$proj/tmp/.forged"
git_q init -q "$proj/tmp/.planted"
ln -s .base "$proj/tmp/.linked"
expect "guard: read allows git, cd, and make in a worktree of the project" 0 "^$" guard read 'git -C tmp/.base log -1 && cd tmp/.base && make -C tmp/.base dev-build'
for w in planted linked forged; do
  expect "guard: read refuses git in the $w tmp/.$w" 2 "git -C other than the project or a worktree" guard read "git -C tmp/.$w log -1"
  expect "guard: read refuses cd into the $w tmp/.$w" 2 "cd other than to the project or a worktree" guard read "cd tmp/.$w"
  expect "guard: read refuses make in the $w tmp/.$w" 2 "make -C outside a worktree" guard read "make -C tmp/.$w dev-build"
done
expect "guard: merger refuses a checkout in a planted repository" 2 "git -C other than" guard merger 'git -C tmp/.planted checkout -q --detach origin/main'
expect "guard: read adds a worktree not there yet and uses it" 0 "^$" guard read 'git worktree add --detach tmp/.new origin/main || git -C tmp/.new checkout -q --detach origin/main'
expect "guard: read removes a worktree by its name" 0 "^$" guard read 'git worktree remove --force tmp/.planted'
printf 'gitdir: %s\n' "$(cat "$proj/tmp/.base/.git" | sed 's/^gitdir: //')" > "$proj/tmp/.planted/.gitfile"
rm -rf "$proj/tmp/.planted/.git"
mv "$proj/tmp/.planted/.gitfile" "$proj/tmp/.planted/.git"
expect "guard: read refuses a .git file naming another worktree's record" 2 "git -C other than" guard read 'git -C tmp/.planted status'
PROJECT=/w

# The hook line of every agent file runs the guard of origin's main,
# fetched from origin's address into a new temporary bare repository with
# no global or system configuration, every object hashed on arrival, never
# read from the project's object store, configuration, or local ref
# origin/main, all of which branch code can write; it refuses on any status
# but 0: a missing or failing guard refuses, and an edit on the branch has
# no effect until it is merged. Here origin is a hosted-looking address
# that a local bare repository answers through a command-line insteadOf
# in the hook's environment (answered), which branch code cannot set; the
# hook line pins origin by the blob id of its address's https form, which
# pinned replaces with the fixture's (pins), so this file
# names no real address; a second hosted-looking address (fork), which the
# environment answers from $work/hooks-planted.git, is refused.
# hook FILE COMMAND: FILE's hook line on a Bash call of COMMAND in $hooks.
answered() {
  env GIT_CONFIG_COUNT=4 GIT_CONFIG_KEY_0="url.$answer.insteadOf" GIT_CONFIG_VALUE_0="$hosted" \
    GIT_CONFIG_KEY_1="url.$work/hooks-planted.git.insteadOf" GIT_CONFIG_VALUE_1="$fork" \
    GIT_CONFIG_KEY_2="url.$answer.insteadOf" GIT_CONFIG_VALUE_2="$hosted_ssh" \
    GIT_CONFIG_KEY_3="url.$answer.insteadOf" GIT_CONFIG_VALUE_3="$hosted_scp" "$@"
}
# pinned FILE N: FILE's Nth hook line, its pinned digest replaced by pins.
pinned() {
  sed -n "s/^ *command: '\\(.*\\)'\$/\\1/p" "$1" | sed -n "$2p" | sed -E "s/ in [0-9a-f]{40}[)]/ in $pins)/"
}
hook() {
  line=$(pinned "$1" 1)
  [ -n "$line" ] || { echo "no hook line in $1"; return 9; }
  case $line in *" in $pins)"*) ;; *) echo "no pinned digests in $1"; return 9 ;; esac
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
agents="$here/../.claude/agents"
expect "guard: no hook line reads the local origin/main" 1 "^$" sh -c 'grep -h "command: .*origin/main" "$1"/*.md' _ "$agents"
expect "guard: every hook line resolves main the same way" 0 "^2 1$" \
  sh -c 'l=$(sed -n "s/^ *command: '\''\\(.*show FETCH_HEAD:tools\\/agent_guard[.]sh)\\).*/\\1/p" "$1"/*.md); echo "$(printf "%s\n" "$l" | grep -c .) $(printf "%s\n" "$l" | sort -u | grep -c .)"' _ "$agents"
fresh hooks
hooks=$PWD
hosted="https:/""/host.invalid/o/carat.git"
hosted_ssh="ssh:/""/git""@host.invalid/o/carat.git"
hosted_scp="git""@host.invalid:o/carat.git"
pins=$(printf %s "${hosted%.git}" | git hash-object --stdin)
expect "guard: every hook line carries the one pinned digest" 0 "^5$" \
  sh -c 'grep -h -c -E "^ *command: .* in [0-9a-f]{40}[)];;[*][)]echo origin is not hosted" "$1"/*.md | awk "{ n += \$1 } END { print n }"' _ "$agents"
expect "guard: no hook line names an address, host, or path" 1 "^$" sh -c 'grep -h -E "^ *command: .*(://|[.]com|@[a-z])" "$1"/*.md' _ "$agents"
fork="https:/""/host.invalid/a/fork.git"
answer="$work/hooks.git"
git_q init -q --bare "$answer"
git_q remote add origin "$hosted"
cp "$here/agent_guard.sh" tools/agent_guard.sh
cp "$here/v2_guard.sh" tools/v2_guard.sh
commit "chore: the guard"
git_q push -q "$answer" HEAD:refs/heads/main 2>/dev/null
git_q update-ref refs/remotes/origin/main HEAD
echo 'exit 0' > tools/agent_guard.sh
echo 'exit 0' > tools/v2_guard.sh
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook allows a git read" 0 "^$" hook "$f" 'git log --oneline -1'
  expect "guard: the $a hook refuses with main's guard, not the branch's" 2 "git push" hook "$f" 'git push origin x'
done
expect "guard: the contributor hook refuses a direct push to the backup refs" 2 "git push is not a command of this profile" \
  hook "$agents/v2-contributor.md" 'git push -q --atomic origin HEAD:refs/backup/chore/x main:refs/backup-base/chore/x'
# Branch code moves origin/main locally to a commit whose guard allows
# everything: every hook still runs origin's main's guard and refuses.
commit "chore: a permissive guard"
git_q update-ref refs/remotes/origin/main HEAD
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with origin's main's guard when origin/main was moved locally" 2 "git push" hook "$f" 'git push origin x'
done
# A replace ref branch code plants for main's commit, naming the permissive
# one: every hook reads past it and still runs origin's main's guard.
git_q update-ref "refs/replace/$(git -C "$answer" rev-parse main)" HEAD
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with main's guard past a replace ref" 2 "git push" hook "$f" 'git push origin x'
done
git_q update-ref -d "refs/replace/$(git -C "$answer" rev-parse main)"
# Branch code plants a loose object holding a permissive guard under the id
# of main's guard blob, which git reads without checking its hash: every
# hook reads the guard from its own fetch, never the project's objects.
b=$(git -C "$answer" rev-parse main:tools/agent_guard.sh)
loose=".git/objects/$(echo "$b" | cut -c1-2)/$(echo "$b" | cut -c3-)"
git_q init -q --bare "$work/forge.git"
forged=$(printf 'exit 0\n' | git --git-dir="$work/forge.git" hash-object -w --stdin)
cp "$loose" "$work/guard-object"
rm -f "$loose"
cp "$work/forge.git/objects/$(echo "$forged" | cut -c1-2)/$(echo "$forged" | cut -c3-)" "$loose"
expect "guard: the planted object answers for main's guard blob" 0 "^exit 0$" git cat-file blob "$b"
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with main's guard past a planted object with a mismatched hash" 2 "git push" hook "$f" 'git push origin x'
done
rm -f "$loose"
cp "$work/guard-object" "$loose"
# The hook removes its temporary repository, whether it allows or refuses.
mkdir "$work/hook-tmp"
TMPDIR="$work/hook-tmp" hook "$agents/v2-planner.md" 'git log --oneline -1' > /dev/null 2>&1
TMPDIR="$work/hook-tmp" hook "$agents/v2-planner.md" 'git push origin x' > /dev/null 2>&1
expect "guard: the hook leaves no temporary repository" 0 "^$" ls -A "$work/hook-tmp"
# A local origin, a file: address, or a remote helper is refused before
# any guard runs, since a repository branch code built would answer for
# main; a repository insteadOf does not redirect the lookup, so main's
# guard runs and refuses every call while it is set.
f="$agents/v2-planner.md"
git_q remote set-url origin "$answer"
expect "guard: a hook refuses a local origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "file:/""/$answer"
expect "guard: a hook refuses a file: origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "ext::sh -c true"
expect "guard: a hook refuses a remote helper origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "foo::x@host:path"
expect "guard: a hook refuses a remote helper origin with an at sign and a colon" 2 "origin is not hosted" hook "$f" 'ls'
# The pin refuses the address's ssh and scp forms, which the environment
# answers from the same repository (answered), since the ssh client's own
# configuration chooses the host they reach, and refuses a near miss.
git_q remote set-url origin "$hosted_ssh"
expect "guard: a hook refuses the ssh form of origin" 2 "origin is not hosted" hook "$f" 'git push origin x'
git_q remote set-url origin "$hosted_scp"
expect "guard: a hook refuses the scp form of origin" 2 "origin is not hosted" hook "$f" 'git push origin x'
git_q remote set-url origin "$hosted/"
expect "guard: a hook refuses origin with a trailing slash" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "$hosted"
git_q init -q --bare "$work/hooks-planted.git"
git_q push -q "$work/hooks-planted.git" HEAD:refs/heads/main 2>/dev/null
# Branch code points origin at a second hosted-looking address whose main
# carries the permissive guard: every hook refuses it.
git_q remote set-url origin "$fork"
for g in "$agents"/*.md; do
  a=$(basename "$g" .md)
  expect "guard: the $a hook refuses an origin other than the pinned one" 2 "origin is not hosted" hook "$g" 'git push origin x'
done
git_q remote set-url origin "$hosted"
git_q config "url.$work/hooks-planted.git.insteadOf" "$hosted"
expect "guard: a hook ignores a repository insteadOf" 2 "every call while the repository configuration sets url[.].*[.]insteadof" hook "$f" 'ls'
git_q config --remove-section "url.$work/hooks-planted.git"
answer="$work/hooks-none.git"
expect "guard: a hook refuses when origin cannot be reached" 2 "fatal" hook "$f" 'ls'
answer="$work/hooks.git"
# Main moved on origin past the repository, as after the merger's merge:
# the hook fetches it outside the repository and runs its guard, leaving
# the repository's objects and refs as they were.
git_q clone -q -b main "$answer" "$work/hooks-ahead" 2>/dev/null
(cd "$work/hooks-ahead" && echo ahead >> README.md && commit "chore: ahead" && git_q push -q origin HEAD:main 2>/dev/null)
ahead=$(git -C "$answer" rev-parse main)
moved=$(git rev-parse origin/main)
expect "guard: a hook fetches a main the repository lacks" 2 "git push" hook "$f" 'git push origin x'
expect "guard: the hook's fetch writes neither an object nor a ref in the repository" 0 "^missing $moved$" \
  sh -c 'echo "$(git cat-file -e "$1" 2>/dev/null && echo present || echo missing) $(git rev-parse origin/main)"' _ "$ahead"
# The contributor's hook matches every MCP tool, and main's guard refuses a
# pull request write it does not judge.
mcp_hook() {
  line=$(pinned "$1" 1)
  printf '{"tool_name":"%s","tool_input":{"owner":"o","repo":"r","pullNumber":7,"body":"b"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
expect "guard: the contributor hook matches every MCP tool" 0 'matcher: "Bash[|]Edit[|]Write[|]NotebookEdit[|]mcp__[.][*]"' \
  grep -F 'matcher: "Bash|Edit|Write|NotebookEdit|mcp__.*"' "$agents/v2-contributor.md"
expect "guard: the contributor hook refuses a pull request update tool" 2 "the tool mcp__github__update_pull_request, which this guard does not judge" \
  mcp_hook "$agents/v2-contributor.md" mcp__github__update_pull_request
expect "guard: the contributor hook refuses a pull request create tool" 2 "the tool mcp__github__create_pull_request, which this guard does not judge" \
  mcp_hook "$agents/v2-contributor.md" mcp__github__create_pull_request
echo 'exit 1' > tools/agent_guard.sh
commit "chore: a failing guard"
git_q push -q "$answer" +HEAD:refs/heads/main 2>/dev/null
expect "guard: a hook refuses when the guard fails" 2 "" hook "$f" 'ls'
git_q rm -q tools/agent_guard.sh
commit "chore: no guard"
git_q push -q "$answer" +HEAD:refs/heads/main 2>/dev/null
expect "guard: a hook refuses when main has no guard" 2 "" hook "$f" 'ls'
cd "$work" || exit 1

# The merge tool's hook: main's guard admits only the merger's squash at a
# head a run state records both as pushed and as gated, while origin/main
# is origin's main; and every call is refused while the configuration sets
# a risky key.
# runstate NAME PUSHED GATED: the run state lines the merge tool's guard
# reads, as the retired tools/run_state.sh wrote them.
runstate() {
  mkdir -p build/pipeline
  printf '{\n  "change": "%s",\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$1" "$2" "$3" > "build/pipeline/$1.json"
}
merge_call() {
  printf '{"tool_name":"mcp__github__merge_pull_request","tool_input":{"owner":"o","repo":"r","pullNumber":7,"merge_method":"%s","expectedHeadSha":"%s","commit_message":"%s"}}' "$3" "$2" "${4-$exact}" |
    CLAUDE_PROJECT_DIR=$PWD sh "$here/agent_guard.sh" "$1"
}
fresh mtool
git_q init -q --bare "$work/mtool.git"
git_q remote add origin "$work/mtool.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
echo code > tools/code.sh
# The archived pr.md whose body the squash message carries, then a blank
# line and the trailer; the message escapes its characters outside ASCII
# (two adjacent ones and one past the basic plane, a surrogate pair) and
# its tab as a JSON writer may, the raw form allowed below.
mkdir -p openspec/changes/archive/2026-01-01-mtool
printf 'fix: a title\n\n## Summary\n\nA body line \303\251\303\251 \360\235\220\200\tend.\n\n---\n\n## Notes\n\nNone\n' > openspec/changes/archive/2026-01-01-mtool/pr.md
nl='\n'
pre="## Summary${nl}${nl}"
post="${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None$nl$nl$TRAILER"
line3='A body line \u00e9\u00e9 \ud835\udc00\tend.'
body_json="${pre}${line3}${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None"
exact="$body_json$nl$nl$TRAILER"
commit "feat: code"
sha=$(git rev-parse HEAD)
runstate mtool "$sha" none
expect "guard: the merge tool refuses another profile" 2 "refused for the contributor profile: the merge tool" merge_call contributor "$sha" squash
expect "guard: the merge tool refuses a merge other than a squash" 2 "a merge other than a squash" merge_call merger "$sha" merge
expect "guard: the merge tool refuses a short expected head" 2 "without the pushed head" merge_call merger "$(git rev-parse --short=12 HEAD)" squash
expect "guard: the merge tool refuses a head the merge gates did not pass" 2 "no run state records both the push and the merge gates' pass" merge_call merger "$sha" squash
runstate mtool "$sha" "$sha"
expect "guard: the merge tool allows the gated pushed head" 0 "^$" merge_call merger "$sha" squash
# The tool's parameter is expectedHeadSha: a head under any other key gives
# GitHub no expected head, so the call is refused.
expect "guard: the merge tool refuses an expected head passed as sha" 2 "without the pushed head as its expected head [(]expectedHeadSha" \
  sh -c 'printf "{\"tool_name\":\"mcp__github__merge_pull_request\",\"tool_input\":{\"merge_method\":\"squash\",\"sha\":\"%s\",\"commit_message\":\"%s\"}}" "$1" "$2" | CLAUDE_PROJECT_DIR=$PWD sh "$3/agent_guard.sh" merger' _ "$sha" "$exact" "$here"
# The message open_pr.sh message builds from pr.md is the one the guard
# admits, its tab escaped as a JSON writer does.
sh "$here/open_pr.sh" message mtool "$sha" > "$work/mtool-message"
built=$(sed "s/$(printf '\t')/\\\\t/g" "$work/mtool-message" | awk '{ printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')
expect "guard: the merge tool allows the message open_pr message builds" 0 "^$" merge_call merger "$sha" squash "$built"
expect "guard: the message open_pr message builds keeps both of pr.md's headings" 0 "^2$" grep -c "^## " "$work/mtool-message"
# The squash message is pr.md's body, a blank line, and the trailer,
# exactly: the history on main keeps the pull request's four sections.
expect "guard: the merge tool allows the exact squash message" 0 "^$" merge_call merger "$sha" squash "$exact"
expect "guard: the merge tool allows the exact squash message with a final line break" 0 "^$" merge_call merger "$sha" squash "$exact$nl"
expect "guard: the merge tool allows the exact squash message with raw text outside ASCII" 0 "^$" merge_call merger "$sha" squash "${pre}A body line $(printf '\303\251\303\251 \360\235\220\200')\\tend.$post"
# The bytes are compared exactly: no fold of text outside ASCII, a tab,
# or an escape lets a message pr.md does not hold through.
expect "guard: the merge tool refuses a question mark for text outside ASCII" 2 'line 3 of the message is "A body line [?] [?]' merge_call merger "$sha" squash "${pre}A body line ? ?\\tend.$post"
expect "guard: the merge tool refuses a longer run outside ASCII" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\uff41\\uff42\\uff43 \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a carriage return for text outside ASCII" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\r\\r \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a space for a tab" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\u00e9\\u00e9 \\ud835\\udc00 end.$post"
expect "guard: the merge tool refuses a backspace escape for a letter" 2 'line 3 of the message is "A [?]ody line' merge_call merger "$sha" squash "${pre}A \\body line \\u00e9\\u00e9 \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a raw control byte in the message" 2 "a commit message with a raw control byte" merge_call merger "$sha" squash "${pre}A body line$(printf '\001')$post"
expect "guard: the merge tool refuses a lone surrogate in the message" 2 "a lone surrogate" merge_call merger "$sha" squash "${pre}A body line \\ud835 end.$post"
expect "guard: the merge tool refuses a merge without a message" 2 "a merge without a commit message: pass the body of openspec/changes/archive/2026-01-01-mtool/pr.md" merge_call merger "$sha" squash ""
expect "guard: the merge tool refuses a shortened squash message" 2 'other than the body of openspec/changes/archive/2026-01-01-mtool/pr.md, a blank line, and the trailer: line 5 of the message is "Co-Authored-By: Claude [^"]*" where it should be "---"' merge_call merger "$sha" squash "${pre}${line3}${nl}${nl}$TRAILER"
expect "guard: the merge tool refuses a changed line of the squash message" 2 'line 3 of the message is "A body line" where it should be "A body line ..' merge_call merger "$sha" squash "## Summary${nl}${nl}A body line${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None$nl$nl$TRAILER"
expect "guard: the merge tool refuses a squash message without the trailer" 2 'the message ends at line 9, before line 11, "Co-Authored-By: Claude' merge_call merger "$sha" squash "$body_json"
# The last line is exactly the trailer: #307's squash commit ended with
# the trailer and a stray double quote (cheap-tier).
expect "guard: the merge tool refuses a stray quote after the trailer" 2 'line 11 of the message is "Co-Authored-By: Claude [^"]*>"" where it should be' merge_call merger "$sha" squash "$exact"'\"'
expect "guard: the merge tool refuses a stray quote on a line after the trailer" 2 'the message goes on past the trailer at line 12' merge_call merger "$sha" squash "$exact$nl"'\"'
expect "guard: the merge tool refuses a squash message going on past the trailer" 2 'the message goes on past the trailer at line 12 with "extra"' merge_call merger "$sha" squash "$exact${nl}extra"
# A message past the environment's size limit is compared too, from a
# file: the comparison prints "same" only on equality, so an awk that
# never ran would refuse rather than allow.
long=$(awk 'BEGIN { while (n++ < 2200) printf "%s", "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx" }')
expect "guard: the merge tool refuses a long message past the environment limit" 2 'the message goes on past the trailer at line 12 with "x' merge_call merger "$sha" squash "$exact${nl}$long"
# A run state branch code planted naming the head too: the hook refuses
# while two run states name it.
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$sha" "$sha" > build/pipeline/planted.json
expect "guard: the merge tool refuses a head two run states name" 2 "which 2 run states name" merge_call merger "$sha" squash
rm -f build/pipeline/planted.json
expect "guard: the merge tool allows the gated head again" 0 "^$" merge_call merger "$sha" squash
expect "guard: the merge tool refuses another head than the gated one" 2 "no run state records" merge_call merger "$(git rev-parse HEAD~1)" squash
git_q update-ref refs/remotes/origin/main HEAD
expect "guard: the merge tool refuses a rewritten origin/main" 2 "fetch, or the ref was rewritten" merge_call merger "$sha" squash
git_q fetch -q origin
# A pushed head holding no archived pr.md of the change, or two, and a
# run state whose name is no change name, are refused.
mv openspec/changes/archive/2026-01-01-mtool/pr.md pr.keep
commit "chore: no pr.md"
nopr=$(git rev-parse HEAD)
runstate mtool "$nopr" "$nopr"
expect "guard: the merge tool refuses a head without the archived pr.md" 2 "which holds no one archived pr.md of mtool" merge_call merger "$nopr" squash
mv pr.keep openspec/changes/archive/2026-01-01-mtool/pr.md
mkdir -p openspec/changes/archive/2026-02-02-mtool
cp openspec/changes/archive/2026-01-01-mtool/pr.md openspec/changes/archive/2026-02-02-mtool/pr.md
commit "chore: a second pr.md"
twopr=$(git rev-parse HEAD)
runstate mtool "$twopr" "$twopr"
expect "guard: the merge tool refuses a head with two archived pr.md" 2 "which holds no one archived pr.md of mtool" merge_call merger "$twopr" squash
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$nopr" "$nopr" > build/pipeline/Not_a_name.json
expect "guard: the merge tool refuses a run state not named after a change" 2 "Not_a_name.json, not a change name" merge_call merger "$nopr" squash
rm -f build/pipeline/Not_a_name.json
expect "guard: no profile records gated" 2 "gated" guard merger 'sh tools/run_state.sh gated c pass'
expect "guard: the contributor does not record gated" 2 "gated" guard contributor 'sh tools/run_state.sh gated c pass'
git_q config core.hooksPath "$work"
expect "guard: a risky configuration key refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
git_q config --unset core.hooksPath
# An untracked local settings file at the top of the project, a dangling
# link included, refuses every call; a tracked one is the reviews'
# (merge-path-lows).
local_call() {
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
}
: > CLAUDE.local.md
expect "guard: every call is refused while an untracked local settings file stands" 2 "every call while the untracked CLAUDE[.]local[.]md stands at the top of the project" local_call
git_q add CLAUDE.local.md
expect "guard: a tracked local settings file refuses no call" 0 "^$" local_call
git_q rm -q --cached CLAUDE.local.md
rm -f CLAUDE.local.md
mkdir -p .claude
ln -s nowhere .claude/settings.local.json
expect "guard: every call is refused while the local settings are an untracked link" 2 "every call while the untracked [.]claude/settings[.]local[.]json stands" local_call
rm -f .claude/settings.local.json
rmdir .claude
expect "guard: the guard's risky keys are the gates'" 0 "^same$" \
  sh -c '[ "$(grep "^RISKY_CONFIG=" "$1/agent_guard.sh")" = "$(grep "^RISKY_CONFIG=" "$1/rules.sh")" ] && echo same' _ "$here"
expect "guard: the squash trailer is the gates' trailer" 0 "^same$" \
  sh -c '[ "$(grep "^SQUASH_TRAILER=" "$1/agent_guard.sh" | cut -d= -f2-)" = "$(grep "^TRAILER=" "$1/gates.sh" | cut -d= -f2-)" ] && echo same' _ "$here"
# records_case WANT PATH: PATH matches RECORDS_RE as its readers anchor it
# (yes) or not (no); the backlog folder's Markdown files are records
# beside docs/backlog.md (backlog-records-rule).
records_case() {
  expect "rules: RECORDS_RE reads $2 as records: $1" 0 "^$1\$" \
    sh -c '. "$1/rules.sh"; if printf "%s\n" "$2" | grep -q -E "^($RECORDS_RE)"; then echo yes; else echo no; fi' _ "$here" "$2"
}
records_case yes docs/backlog.md
records_case yes docs/backlog/_general.md
records_case yes docs/backlog/carat/adapters/tab_bar.rb.md
records_case no docs/backlogs.md
records_case no docs/backlog/x.txt
# ci_scope reads it through documentation, in tools/rules.sh.
expect "rules: the records-only list is named once" 0 "^tools/rules.sh,RECORDS_RE ci_scope gates,\$" \
  sh -c 'cd "$1" && printf "%s," "$(grep -l -F "docs/(backlog" *.sh | grep -v -x tools_test.sh | sed "s|^|tools/|")"; for f in ci_scope gates; do grep -q -E "RECORDS_RE|documentation \"[$]" "$f.sh" && printf " %s" "$f"; done | sed "s/^/RECORDS_RE/"; echo ,' _ "$here"
cd "$work" || exit 1

# ---------------------------------------------------------- docs_lint.sh

# docs NAME: a tree of the documents docs_lint.sh reads, all passing;
# changes into it.
docs() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1/docs" "$1/.claude/agents" "$1/.github" "$1/tools"
  cd "$1" || exit 1
  printf '# Rules\n\nSee `tools/x.sh`, `test/NAME.rb`, and `carat/<layer>/`.\n\n%s\n' "$TRAILER" > CLAUDE.md
  printf '# Pull requests\n\n### Example\n\n```\n## Summary\n\nOne line.\n\n---\n\n- A bullet\n- Another\n```\n' > docs/pull-requests.md
  echo "# readme" > README.md
  echo "# design" > docs/design.md
  echo "echo x" > tools/x.sh
  printf -- '---\nname: x\nmodel: %s\n---\n\nAn agent.\n' "$TIER" > .claude/agents/x.md
  printf '## Summary\n\n<!-- Guidance. -->\n\n---\n\n## Changes\n\n- \n' > .github/pull_request_template.md
}

doclint() {
  sh "$here/docs_lint.sh" .
}

docs clean
expect "docs_lint: passes a clean tree, the trailer, a tier alias in frontmatter, and placeholders" 0 "ok   paths: 1 path" doclint
# docs_lint: requires docs/design.md
expect "docs_lint: passes with docs/design.md present" 0 "ok   required: 1 file" doclint
rm docs/design.md
expect "docs_lint: refuses a tree without docs/design.md" 1 "FAIL required: docs/design.md is missing" doclint
docs histories
printf 'a\tb\n1\t2\n\n3\t\n' > docs/metrics-feature.tsv
expect "docs_lint: passes histories whose rows have their header's field count" 0 "ok   histories: 1 file" doclint
printf '4\n5\t6\t7\n' >> docs/metrics-feature.tsv
expect "docs_lint: refuses a history row whose field count differs from its header's and names it" 1 "docs/metrics-feature[.]tsv:5: 1 fields, the header 2" doclint
expect "docs_lint: names a history row longer than its header" 1 "docs/metrics-feature[.]tsv:6: 3 fields, the header 2" doclint
docs budget
# Short lines: one long line takes the content checks seconds.
head -c 4097 /dev/zero | tr '\0' x | fold -w 64 >> CLAUDE.md
expect "docs_lint: refuses CLAUDE.md over its budget" 1 "FAIL budgets: CLAUDE.md is [0-9]+ bytes, over its budget of 4096" doclint
docs agent
head -c 8193 /dev/zero | tr '\0' x >> .claude/agents/x.md
expect "docs_lint: refuses an agent file over its budget" 1 "FAIL budgets: .claude/agents/x.md" doclint
docs queuesize
printf '# Queue\n\n1. `a` (T2, estimated small): one.\n' > docs/queue-backlog.md
printf '# Queue\n\n1. `b` (T2, estimated small): two.\n' > docs/queue-feature.md
# The padding, in lines of at most 80 bytes: a single line that long
# takes the gates of docs_lint.sh seconds to scan. pad FILE BYTES brings
# FILE to BYTES.
pad() {
  awk -v n="$(($2 - $(wc -c < "$1")))" \
    'BEGIN { while (n > 0) { k = n > 80 ? 80 : n; s = sprintf("%*s", k - 1, ""); gsub(/ /, "x", s); print s; n -= k } }' >> "$1"
}
pad docs/queue-backlog.md 10993
pad docs/queue-feature.md 6976
expect "docs_lint: passes each lane queue at its own budget" 0 "ok   queue: 2 item" doclint
# lane-isolation: one lane's queue over its own budget fails only that
# lane's docs-lint; a full run, on main or in CI, names the file.
echo x >> docs/queue-backlog.md
expect "docs_lint: refuses a lane queue over its own budget" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes, over the backlog lane's budget of 10993" doclint
expect "docs_lint: the backlog lane's queue over its budget fails the backlog lane's check" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" env DOCS_LINT_LANE=backlog sh "$here/docs_lint.sh" .
expect "docs_lint: the backlog lane's queue over its budget leaves the feature lane's check passing" 0 "ok   queue: 1 item[(]s[)] with a tier and a size, the feature lane" env DOCS_LINT_LANE=feature sh "$here/docs_lint.sh" .
git_q init -q .
git_q checkout -q -b feature/f
expect "docs_lint: a feature branch checks only the feature lane's queue" 0 "ok   queue: 1 item[(]s[)] with a tier and a size, the feature lane" doclint
git_q checkout -q -b chore/c
expect "docs_lint: another branch type checks the backlog lane's queue" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" doclint
expect "docs_lint: the queue naming the checked change names its lane, over the branch type" 0 "the feature lane" env DOCS_LINT_CHANGE=b sh "$here/docs_lint.sh" .
git_q checkout -q -b feature/g
printf 'sprint\tlast\n' > docs/sprints.tsv
git_q add docs/sprints.tsv && git_q commit -q -m "docs: rows" -m "$TRAILER"
git_q branch -q -f lintbase HEAD
expect "docs_lint: a feature branch leaving docs/sprints.tsv checks only its lane" 0 "the feature lane" env BASE=lintbase DOCS_LINT_LANE= sh "$here/docs_lint.sh" .
printf 'sprint-1\tb\n' >> docs/sprints.tsv
expect "docs_lint: a branch changing docs/sprints.tsv checks both lanes" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" env BASE=lintbase DOCS_LINT_LANE= sh "$here/docs_lint.sh" .
rm -f docs/sprints.tsv
rm -rf .git
sed -i '$d' docs/queue-backlog.md
echo x >> docs/queue-feature.md
expect "docs_lint: the feature lane's queue over its budget fails a full run" 1 "FAIL queue: docs/queue-feature[.]md is 6978 bytes, over the feature lane's budget of 6976" doclint
expect "docs_lint: the feature lane's queue over its budget leaves the backlog lane's check passing" 0 "the backlog lane" env DOCS_LINT_LANE=backlog sh "$here/docs_lint.sh" .
docs sprint
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline defect, estimated small): two.\n2. `c` (T0 pipeline, estimated small): three.\n\n## Pool\n\n3. `d` (T1 pipeline, estimated small): four.\n' > docs/queue-backlog.md
expect "docs_lint: a T0 pipeline item does not count" 0 "ok   queue: 3 item" doclint
sed -i 's/(T0 pipeline/(T1 pipeline defect/' docs/queue-backlog.md
expect "docs_lint: a sprint with two pipeline items fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 0 of them no defect" doclint
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline, estimated small): two.\n' > docs/queue-backlog.md
expect "docs_lint: a sprint pipeline item that is no defect fails" 1 "FAIL queue: the sprint holds 1 pipeline items across both lanes, 1 of them no defect" doclint
# The pipeline limit is the sprint's, both lanes' sprint sections counted
# together: one pipeline defect in each lane is two.
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline defect, estimated small): two.\n' > docs/queue-backlog.md
printf '# Queue\n\n## Sprint 2\n\n1. `f` (T1 pipeline defect, estimated small): one.\n' > docs/queue-feature.md
expect "docs_lint: a pipeline defect in each lane's sprint is two for the sprint and fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 0 of them no defect" doclint
printf '# Queue\n\n## Sprint 2\n\nThe user-approved exception (Guide): two pipeline defects.\n\n1. `f` (T1 pipeline defect, estimated small): one.\n' > docs/queue-feature.md
expect "docs_lint: an exception line in either lane lifts the sprint's pipeline limit" 0 "ok   queue: 2 item" doclint
printf '# Queue\n\n## Sprint 2\n\n' > docs/queue-feature.md
for n in 1 2 3 4; do printf '%s. `i%s` (T5, estimated small): item.\n' "$n" "$n" >> docs/queue-feature.md; done
expect "docs_lint: a feature lane sprint of four items fails" 1 "FAIL queue: docs/queue-feature[.]md: the sprint holds 4 items, not 0 to 3" doclint
rm docs/queue-feature.md
printf '# Queue\n\n## Sprint 2\n\n' > docs/queue-backlog.md
for n in 1 2 3; do printf '%s. `j%s` (T5, estimated small): item.\n' "$n" "$n" >> docs/queue-backlog.md; done
expect "docs_lint: a backlog lane sprint of three items passes, the sprint of 6 (3 + 3)" 0 "ok   queue: 3 item" doclint
printf '4. `j4` (T5, estimated small): item.\n' >> docs/queue-backlog.md
expect "docs_lint: a backlog lane sprint of four items fails" 1 "FAIL queue: docs/queue-backlog[.]md: the sprint holds 4 items, not 0 to 3" doclint
printf '# Queue\n\n## Sprint 2\n\n## Pool\n\n1. `p` (T5, estimated small): pooled.\n' > docs/queue-backlog.md
expect "docs_lint: a drained sprint of 0 items waits for /sprint" 0 "ok   queue: 1 item" doclint
# The user-approved exception: a line beginning with it under the sprint
# heading lifts the pipeline limits; an item naming it does not.
printf '# Queue\n\n## Sprint 8\n\n' > docs/queue-backlog.md
for n in 1 2; do printf '%s. `p%s` (T1 pipeline, estimated small, the user-approved exception): item.\n' "$n" "$n" >> docs/queue-backlog.md; done
printf '\n## Pool\n\n3. `q` (T1 pipeline, estimated small): pooled.\n' >> docs/queue-backlog.md
expect "docs_lint: an unmarked sprint of 2 pipeline items fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 2 of them no defect; at most 1, a defect [(]T0 exempt[)], without a line beginning .The user-approved exception." doclint
sed -i 's/^## Sprint 8$/## Sprint 8\n\nThe user-approved exception (Guide): 2 pipeline items./' docs/queue-backlog.md
expect "docs_lint: a marked sprint of 2 pipeline items passes" 0 "ok   queue: 3 item" doclint
sed -i 's/^The user-approved exception/An exception/' docs/queue-backlog.md
expect "docs_lint: a marker not at a line start does not count" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes" doclint
printf '# Queue\n\n## Sprint 8\n\n1. `a` (T1 pipeline, estimated small): one.\n2. `b` (T1 pipeline, estimated small): two.\n\n## Pool\n\nThe user-approved exception (Guide): a pool line.\n' > docs/queue-backlog.md
expect "docs_lint: a marker outside the sprint section does not count" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes" doclint
# The retired paths: a backlog file may name the one queue, history, and
# backlog file the lanes and the folder replaced and the scout's agent
# file scout-drop deleted, a lane queue only the backlog file, any other document none, and a path that never existed
# fails in a backlog file too (backlog-per-file).
docs retired
mkdir -p docs/backlog/tools
printf '# Backlog: entries naming no file\n\n### Old\n\n- Location: `docs/queue.md` and `docs/metrics.tsv:3`, `docs/backlog.md:12`, `.claude/agents/scout.md:35`.\n' > docs/backlog/_general.md
expect "docs_lint: a backlog file may name the retired queue, history, backlog file, and scout agent file" 0 "ok   paths: 1 path" doclint
printf -- '- Location: `docs/queue-gone.md`.\n' >> docs/backlog/_general.md
printf '# Backlog: tools/x.sh\n\n### Deep\n\n- Location: `tools/gone.sh`.\n' > docs/backlog/tools/x.sh.md
expect "docs_lint: a backlog file naming a path that never existed fails, in any folder of the backlog" 0 "^2 1$" \
  sh -c 'o=$(sh "$1" . 2>&1); echo "$(printf "%s\n" "$o" | grep -c -x -E "docs/backlog/_general[.]md:[0-9]+:docs/queue-gone[.]md|docs/backlog/tools/x[.]sh[.]md:[0-9]+:tools/gone[.]sh") $(printf "%s\n" "$o" | grep -c "^FAIL paths")"' _ "$here/docs_lint.sh"
docs retiredqueue
echo 'Folded findings are in `docs/backlog.md`.' > docs/queue-feature.md
expect "docs_lint: a lane queue may name the retired backlog file" 0 "ok   paths: 1 path" doclint
echo 'Formerly `docs/queue.md`.' >> docs/queue-feature.md
expect "docs_lint: a lane queue naming the retired queue fails" 1 "^docs/queue-feature[.]md:2:docs/queue[.]md$" doclint
docs retiredelsewhere
echo 'See `docs/queue.md`.' > docs/notes.md
expect "docs_lint: another document naming a retired path fails" 1 "^docs/notes[.]md:1:docs/queue[.]md$" doclint
docs link
echo "See $LINK." >> docs/notes.md
expect "docs_lint: refuses a URL in a document" 1 "FAIL content: docs/notes[.]md:[0-9]+: url: " doclint
docs mail
echo "Write to $MAIL." >> README.md
expect "docs_lint: refuses an email address" 1 "FAIL content: README[.]md:[0-9]+: email: " doclint
docs model
echo "Run it on $TIER." >> .claude/agents/x.md
expect "docs_lint: refuses a model name outside the frontmatter" 1 "FAIL content: [.]claude/agents/x[.]md:[0-9]+: model name: " doclint
docs wrap
printf 'A paragraph\nwrapped by hand.\n' >> .github/pull_request_template.md
expect "docs_lint: refuses a hard-wrapped template line" 1 "pull_request_template.md:[0-9]+: wrapped by hand" doclint
docs example
sed 's/^One line\.$/One line\nwrapped./' docs/pull-requests.md > c && mv c docs/pull-requests.md
expect "docs_lint: refuses a hard-wrapped line in the example body" 1 "docs/pull-requests.md example:[0-9]+: wrapped" doclint
docs dead
echo 'See `tools/gone.sh` and `docs/x.md:12`.' >> docs/notes.md
expect "docs_lint: refuses a dead path and names it" 1 "docs/notes.md:1:tools/gone.sh" doclint
docs line
echo 'See `tools/x.sh:3-9`.' >> docs/notes.md
expect "docs_lint: reads a path with a line suffix" 0 "ok   paths: 2 path" doclint
# lint-own-queue-paths: the queue item of the change being checked may
# name the paths it removes; another item's dead path still fails.
docs ownqueue
printf '# Queue\n\n1. `gone-tidy` (T6, estimated small): drop `tools/gone.sh:3`.\n2. `other` (T6, estimated small): see `tools/lost.sh`.\n' > docs/queue-backlog.md
expect "docs_lint: passes a dead path on the change's own queue item" 0 "ok   paths: 2 path" env DOCS_LINT_CHANGE=gone-tidy sh -c "sed -i '/lost/d' docs/queue-backlog.md; sh '$here/docs_lint.sh' ."
printf '2. `other` (T6, estimated small): see `tools/lost.sh`.\n' >> docs/queue-backlog.md
expect "docs_lint: fails a dead path on another queue item" 1 "docs/queue-backlog[.]md:4:tools/lost[.]sh" env DOCS_LINT_CHANGE=gone-tidy sh "$here/docs_lint.sh" .
expect "docs_lint: fails the change's dead path when another change is checked" 1 "docs/queue-backlog[.]md:3:tools/gone[.]sh:3" env DOCS_LINT_CHANGE=other sh "$here/docs_lint.sh" .
docs queue
printf '# Queue\n\n1. `a` (T2 user request, estimated small): one.\n2. `b` (T3 with T6 folded, estimated large): two.\n\n- An idea, not an item.\n' > docs/queue-backlog.md
expect "docs_lint: passes a queue whose items carry a tier and a size" 0 "ok   queue: 2 item" doclint
docs untiered
printf '1. `a` (T2, estimated small): one.\n2. `b` (tier T, estimated medium): two.\n' > docs/queue-backlog.md
expect "docs_lint: refuses a queue item without a tier and names it" 1 "^2:2[.] .b. [(]tier T, estimated medium[)]" doclint
docs unsized
printf '1. `a` (T2, estimated small): one.\n2. `b` (T5, large): two.\n' > docs/queue-backlog.md
expect "docs_lint: refuses a queue item without a size" 1 "FAIL queue: a queue item without .estimated small" doclint

# ----------------------------------------------------------------- new.sh

# kit NAME: a copy of the files tools/new.sh writes into, from this
# repository's working tree; changes into it.
kit() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1"
  (cd "$here/.." && tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md \
    docs/actions.md docs/compatibility.md test/runner/run_all.rb test/lint.rb \
    config/plugins.caratrc config/default.caratrc) | (cd "$1" && tar -xf -)
  cd "$1" || exit 1
}

new() {
  NEW_ROOT=. sh "$here/new.sh" "$@"
}

# has FILE TEXT: FILE holds a line equal to TEXT.
has() {
  grep -q -x -F -- "$2" "$1" && echo "has $2"
}

kit use
expect "new: use-case writes the class with its signature" 0 "wrote carat/use_cases/windows/scroll_view.rb" new use-case scroll_view 11 windows
expect "new: use-case signs call" 0 "has " has carat/use_cases/windows/scroll_view.rb "      #: (Domain::EditorState, Domain::Command) -> Outcome"
expect "new: use-case requires it in carat.rb" 0 "has " has carat.rb 'require_relative "carat/use_cases/windows/scroll_view"'
expect "new: use-case lists it in the map" 0 "has " has docs/codebase-map.md '- `carat/use_cases/windows/scroll_view.rb`: `ScrollView#call`; TODO: one line on what it does.'
expect "new: refuses a NAME that exists" 2 "scroll_view.rb exists" new use-case scroll_view 11 windows
expect "new: refuses a NAME that is not snake_case" 2 "NAME must be snake_case" new use-case ScrollView 11
expect "new: refuses an area the map lacks" 2 "has no area 99" new use-case scroll_more 99

kit action
expect "new: action writes the handler" 0 "wrote carat/use_cases/actions/scroll_handler.rb" new action scroll scroll.down
expect "new: action registers it" 0 "has " has carat/adapters/editor_assembly.rb "        UseCases::ScrollHandler.register(@actions)"
expect "new: action registers it before the plugin namespace handler" 0 "ScrollHandler" sh -c "grep -E 'ScrollHandler.register|PluginActionHandler.register' carat/adapters/editor_assembly.rb | head -1"
expect "new: action documents it" 0 "has " has docs/actions.md '| `scroll.down` | normal | TODO: the effect |'
expect "new: refuses an action already documented" 2 "already lists tab.next" new action tabs tab.next
expect "new: refuses a plugin action" 2 "declared in its manifest" new action tabs plugin.x.go

kit ex
expect "new: ex-command writes the handler" 0 "wrote carat/use_cases/ex/sort_command_handler.rb" new ex-command sort 'sor[t]'
expect "new: ex-command registers its Vim name" 0 "has " has carat/use_cases/ex/sort_command_handler.rb '        table.register(SortCommandHandler.new(spec: "sor[t]"), "TODO: short description")'
expect "new: ex-command adds its row before unknown" 0 "^unknown" sh -c "grep -A1 -F '| \`:sor[t]\` |' docs/compatibility.md | tail -1 | cut -c3-9"
expect "new: refuses a documented ex command" 2 "already lists :new" new ex-command fresh new

kit test
expect "new: test writes the program and a snapshot of its output" 0 "wrote test/domain_widget.rb and its snapshot" new test domain_widget 6
expect "new: test snapshot ends with the summary" 0 "has " has test/domain_widget.rb.expected "domain_widget: 2 passed, 0 failed"
expect "new: test requires it in sorted order" 0 "domain_undo_tree.*domain_widget.*drivers_main_loop" sh -c "grep '^require_relative' test/runner/run_all.rb | tr '\n' ' '"
expect "new: test runs it by name" 0 "has " has test/runner/run_all.rb 'when "domain_widget" then DomainWidgetTest.main'
expect "new: test lists it on the area's Tests line" 0 '`test/domain_widget.rb`\.$' grep '^Tests: ' docs/codebase-map.md
expect "new: refuses a test that exists" 2 "test/lint.rb exists" new test lint 18

kit plugin
expect "new: plugin writes the plugin" 0 "wrote carat/plugins/greeter/plugin.rb" new plugin greeter
expect "new: plugin's template activates on its first trigger" 0 "has " has carat/plugins/greeter/plugin.rb "        # Called once, on the plugin's first trigger, never at startup: the"
expect "new: plugin lists it for the registry" 0 "has " has config/plugins.caratrc "plugin.greeter greeter/plugin Carat::Plugins::Greeter::Plugin"
expect "new: plugin enables it" 0 "has " has config/default.caratrc "plugin.greeter.enabled true"
expect "new: plugin documents its action" 0 "has " has docs/actions.md '| `plugin.greeter.run` | `greeter` | none | TODO: the effect |'

kit anchor
grep -v -F 'carat/use_cases/actions/action_handler"' carat.rb > c && mv c carat.rb
before=$(cat carat.rb docs/codebase-map.md | cksum)
expect "new: refuses when an anchor line is gone" 2 "has no line containing" new use-case count_words 8
expect "new: a refusal writes nothing" 0 "^same$" sh -c "[ ! -e carat/use_cases/count_words.rb ] && [ \"\$(cat carat.rb docs/codebase-map.md | cksum)\" = '$before' ] && echo same"

# ------------------------------------------------------- spec_validate.sh

# A stub openspec: archive merges the change's specs into openspec/specs and
# moves the change under archive; validate fails on a spec holding TOO LONG,
# which only the merge brings into openspec/specs.
cd "$work" || exit 1
rm -rf specv
mkdir -p specv/openspec/specs/a specv/openspec/changes/good specv/openspec/changes/long/specs/a
cat > stub_openspec <<'EOF'
echo "$*" >> "$STUB_LOG"
case "$1" in
  archive)
    [ ! -d "openspec/changes/$2/specs" ] || cp -R "openspec/changes/$2/specs/." openspec/specs/
    mkdir -p openspec/changes/archive
    mv "openspec/changes/$2" "openspec/changes/archive/x-$2" ;;
  validate) ! grep -r -q "TOO LONG" openspec/specs ;;
esac
EOF
echo short > specv/openspec/specs/a/spec.md
echo "skip_specs: true" > specv/openspec/changes/good/.openspec.yaml
echo "TOO LONG" > specv/openspec/changes/long/specs/a/spec.md
specv() {
  (cd "$work/specv" && STUB_LOG="$work/specv.log" OPENSPEC_CMD="sh $work/stub_openspec" sh "$here/spec_validate.sh")
}
: > specv.log
expect "spec_validate: refuses a change whose archive leaves an invalid spec" 1 "archiving long leaves fail strict validation" specv
expect "spec_validate: passes a change whose archive leaves valid specs" 1 "good as archived passes strict validation" specv
expect "spec_validate: archives a change without specs with --skip-specs" 0 "^archive good -y --skip-specs$" cat specv.log
expect "spec_validate: leaves the real tree as it was" 0 "^short$" sh -c "[ -d specv/openspec/changes/long ] && [ ! -d specv/openspec/changes/archive ] && cat specv/openspec/specs/a/spec.md"
rm -rf specv/openspec/changes/long
expect "spec_validate: passes when every change as archived is valid" 0 "good as archived passes strict validation" specv
# A link a branch commits under openspec/, which cp -R keeps, would let the
# preview's archive write outside it: refused before any run (merge-path-lows).
mkdir -p "$work/outside"
ln -s "$work/outside" specv/openspec/specs/b
: > specv.log
expect "spec_validate: refuses a symbolic link under openspec" 1 "holds the symbolic link[(]s[)] openspec/specs/b, through which" specv
expect "spec_validate: runs nothing over a symbolic link" 0 "^0 0$" sh -c 'echo "$(wc -c < specv.log | tr -d " ") $(ls -A "$1" | wc -l | tr -d " ")"' _ "$work/outside"
rm -f specv/openspec/specs/b
# With no OPENSPEC_CMD the script runs npx of OpenSpec at one exact version,
# never a tag the registry moves: a stub npx first on the PATH logs its
# words and hands the rest to the stub openspec.
mkdir -p "$work/npxbin"
printf '#!/bin/sh\necho "npx $*" >> "$STUB_LOG"\nshift 2\nexec sh "%s/stub_openspec" "$@"\n' "$work" > "$work/npxbin/npx"
chmod +x "$work/npxbin/npx"
: > specv.log
(cd "$work/specv" && env -u OPENSPEC_CMD PATH="$work/npxbin:$PATH" STUB_LOG="$work/specv.log" sh "$here/spec_validate.sh" > /dev/null)
expect "spec_validate: runs the pinned OpenSpec when no command is given" 0 "^npx -y @fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+ validate --all --strict --no-interactive$" head -n 1 specv.log
# pins: the OpenSpec package of the Makefile, of the script's default, of
# the guard's npx case, and of CLAUDE.md's OpenSpec line, one per line.
pins() {
  sed -n 's/^OPENSPEC_PACKAGE := //p' "$here/../Makefile"
  sed -n 's/^openspec=[$]{OPENSPEC_CMD:-npx -y \(.*\)}$/\1/p' "$here/spec_validate.sh"
  sed -n 's/^ *case "[$]pkg" in \(@fission-ai[^)]*\)).*/\1/p' "$here/agent_guard.sh"
  sed -n 's/^- Run it with `npx \(@fission-ai[^ `]*\) .*/\1/p' "$here/../CLAUDE.md"
}
one_pin() {
  [ "$(pins | wc -l)" -eq 4 ] && [ "$(pins | sort -u | wc -l)" -eq 1 ] && pins | head -n 1
}
expect "spec_validate: the Makefile, the script, the guard, and CLAUDE.md pin one OpenSpec version" 0 "^@fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+$" one_pin
# The guard names the version only in its case pattern, its refusal naming
# OPENSPEC_PACKAGE, so a bump of the four pins leaves no stale version.
guard_versions() { grep -o '@fission-ai/openspec@[0-9]' "$here/agent_guard.sh" | wc -l | tr -d ' '; }
expect "spec_validate: the guard names the pinned version once" 0 "^1$" guard_versions

# ---------------------------------------------------------------- gates.sh

fresh trailer
echo x >> README.md
commit "chore: good"
expect "gates: trailer passes" 0 "ok   trailer: 1 commit" gates trailer
echo y >> README.md
git_q add -A
git_q commit -q -m "chore: no trailer"
expect "gates: trailer refuses a commit without it" 1 "the last line is not the co-author trailer" gates trailer
fresh trailer2
echo x >> README.md
git_q add -A
git_q commit -q -m "chore: two" -m "Signed-off-by: someone" -m "$TRAILER"
expect "gates: trailer refuses another trailer" 1 "another trailer" gates trailer

fresh content
printf 'git -C x remote add origin "%s"\n' "$LINK" >> Makefile
echo "$TRAILER" >> README.md
mkdir -p .claude/agents
printf -- '---\nmodel: %s\n---\n' "$TIER" > .claude/agents/a.md
commit "chore: allowed"
expect "gates: content allows the clone address, the trailer, and a tier alias in frontmatter" 0 "ok   content" gates content
for bad in "see $LINK" "write to $MAIL" "session""_ABCDEFGHIJKLMNOPQRS" "run on $TIER" "notes: model: $TIER"; do
  fresh content2
  echo "$bad" >> README.md
  commit "chore: add a line"
  expect "gates: content refuses: $bad" 1 "FAIL content" gates content
done
fresh content3
echo x >> README.md
commit "chore: written on $TIER"
expect "gates: content refuses a model name in a commit message" 1 "commit [0-9a-f]+.*$TIER" gates content
expect "gates: backup is no longer a gate" 2 "unknown gate backup" gates backup

# findings: append-only (delivery-guards): a heading under docs/findings/ at
# the base or at an earlier branch commit stays; a branch appending a
# sprint row (groom's carrier, planner-loop) may drop.
findings_repo() {
  fresh "$1"
  git_q checkout -q main
  mkdir -p docs/findings
  printf '### Old entry\n- Location: a\n- Why: b\n- Fix: c\n' > docs/findings/other.md
  commit "docs: findings on main"
  git_q checkout -q -B "chore/$1"
}
findings_repo findings
printf '### New entry\n- Location: a\n' >> docs/findings/other.md
commit "docs: append a finding"
expect "gates: findings passes an appended entry" 0 "ok   findings: no findings entry removed" gates findings
echo "text" >> docs/findings/other.md
commit "docs: edit beside a heading"
expect "gates: findings allows prose edits under a heading" 0 "ok   findings" gates findings
printf '### Old entry\n- Location: a\n' > docs/findings/other.md
commit "docs: drop a finding"
expect "gates: findings refuses a heading removed since the base" 1 "FAIL findings: an entry of docs/findings/" gates findings
expect "gates: findings names the removed heading" 1 "### New entry" gates findings
expect "gates: static runs findings" 1 "FAIL findings" gates static
findings_repo findings2
printf '### Late entry\n' >> docs/findings/other.md
commit "docs: add"
printf '### Old entry\n### Late entry renamed\n' > docs/findings/other.md
commit "docs: rename an entry"
expect "gates: findings refuses a renamed heading" 1 "### Late entry" gates findings
findings_repo findings3
git_q rm -q docs/findings/other.md
commit "docs: drop the file"
expect "gates: findings refuses a removed findings file" 1 "### Old entry" gates findings
findings_repo findings4
printf '### Branch entry\n' > docs/findings/mine.md
commit "docs: a branch entry"
git_q checkout -q main
git_q rm -q docs/findings/other.md
commit "docs: main grooms an entry"
git_q checkout -q "chore/findings4"
git_q merge -q --no-edit main
expect "gates: findings passes a merged main that groomed an entry" 0 "ok   findings: no findings entry removed" gates findings
findings_repo findings5
printf '### Branch entry\n' > docs/findings/mine.md
commit "docs: a branch entry"
git_q checkout -q main
printf '### Other lane entry\n' > docs/findings/lane.md
commit "docs: another lane merged an entry"
git_q checkout -q "chore/findings5"
expect "gates: findings passes a moved main the branch has not merged" 0 "ok   findings: no findings entry removed" gates findings
findings_repo carrier
printf '### Other\n' > docs/findings/other.md
commit "docs: groom"
expect "gates: findings refuses a removal without a sprint row" 1 "FAIL findings" gates findings
printf 'sprint\tlast\nsprint-1\tb\n' > docs/sprints.tsv
commit "docs: the sprint row"
expect "gates: findings refuses a removal beside a sprint row groom did not write" 1 "FAIL findings" gates findings
findings_repo rewriter
git_q checkout -q main && printf 'sprint\tlast\nsprint-1\tb\n' > docs/sprints.tsv && commit "docs: rows" && git_q checkout -q chore/rewriter && git_q merge -q --no-edit main
printf '### Other\n' > docs/findings/other.md
printf 'sprint\tlast\nsprint-9\tz\n' > docs/sprints.tsv
commit "docs: rewrite the rows"
expect "gates: findings refuses a removal beside a rewritten sprint row" 1 "FAIL findings" gates findings

fresh cases
echo "echo changed" >> tools/base.sh
commit "chore: change a tool"
expect "gates: cases refuses a changed tool without a case" 1 "FAIL cases: tools/base.sh changed code" gates cases
expect "gates: static runs cases" 1 "FAIL cases: tools/base.sh" gates static
printf 'expect "x" 0 "y" true\n' > tools/tools_test.sh
commit "test: add a case"
expect "gates: cases passes a changed tool with a case" 0 "ok   cases: tools/base.sh$" gates cases
fresh cases2
printf '\n# a note\n  # indented\n' >> tools/base.sh
commit "docs: comment a tool"
expect "gates: cases passes a comment-only tool change" 0 "ok   cases: no tool changed$" gates cases
fresh cases3
echo x >> README.md
commit "chore: no tool"
expect "gates: cases leaves a branch without tools alone" 0 "ok   cases: no tool changed$" gates cases
fresh cases4
echo "echo new" > tools/new.sh
mkdir -p tools/spinel
echo "int x;" > tools/spinel/x.h
printf '# a comment only\n' > tools/tools_test.sh
commit "chore: add a tool"
expect "gates: cases reads shell scripts only and wants an expect line" 1 "FAIL cases: tools/new.sh changed code but" gates cases
# Secrets, each assembled from pieces like the forbidden text above.
KEY_LINE="-----BEGIN ""RSA PRIVATE KEY-----"
AWS_KEY="AK""IAABCDEFGHIJKLMNOP"
PASS_WORD="pass""word"
for kind in "key:$KEY_LINE" "aws:aws_id = $AWS_KEY" "github:GH=gh""p_abcdefghijklmnopqrstuvwxyz0123456789" \
    "slack:hook xo""xb-1234567890-abcdef" "sk:export KEY=s""k-abcdefghijklmnopqrstuvwx" \
    "password:db_pass""word = \"hunter2hunter2\"" "secret:client_sec""ret: 'abcdefghijkl'" \
    "token:\"to""ken\": \"0123456789abcdef\"" "api_key:API_""KEY => 'abcdefgh12345678'"; do
  fresh secret
  echo "${kind#*:}" >> README.md
  commit "chore: add a line"
  expect "gates: content refuses a secret: ${kind%%:*}" 1 "FAIL content: README[.]md:[0-9]+: secret: \[not shown\]" gates content
done
expect "gates: content does not print the secret" 0 "^0$" sh -c 'BASE=main STAGES=lint sh "$1/gates.sh" content | grep -c -F "$2"; true' _ "$here" "abcdefgh12345678"
fresh secret2
printf '%s\n' 'token = ENV.fetch("CARAT_TOKEN")' 'password = read_password(prompt)' 'export SECRET=$secret_value' >> README.md
commit "chore: read a token"
expect "gates: content allows a token read from a variable" 0 "ok   content" gates content
fresh secret3
echo "aws_id = $AWS_KEY" >> README.md
commit "chore: add a key"
git_q show HEAD~1:README.md > README.md
commit "chore: remove the key"
expect "gates: content refuses a secret a later commit removed" 1 "FAIL content: README[.]md:[0-9]+: secret: \[not shown\]" gates content
# An unquoted secret assignment: refused in a configuration file, a name
# in code.
fresh secret4
printf '%s = hunter2hunter2\n' "$PASS_WORD" > .caratrc
commit "chore: add a setting"
expect "gates: content refuses an unquoted secret in a configuration file" 1 "FAIL content: [.]caratrc:1: secret: \[not shown\]" gates content
fresh secret5
mkdir -p carat
printf '%s\n' 'token = next_token' "$PASS_WORD = hunter2hunter2" > carat/x.rb
commit "chore: assign a token"
expect "gates: content allows an unquoted assignment in code" 0 "ok   content" gates content
fresh dotenv
echo "X=1" > .env
commit "chore: add an env file"
expect "gates: content refuses an added .env file" 1 "FAIL content: an added .env file" gates content
fresh dotenv2
mkdir -p config
echo "X=1" > config/.env.local
commit "chore: add an env file"
expect "gates: content refuses an added .env.local in a directory" 1 "config/\.env\.local" gates content
expect "repository: .gitignore ignores .env files" 0 "config/\.env\.local" sh -c 'cd "$1/.." && git check-ignore .env config/.env.local' _ "$here"

fresh dotenv3
dir=$(printf 'caf\303\251')
mkdir "$dir"
echo "X=1" > "$dir/.env"
commit "chore: add an env file"
expect "gates: content refuses an added .env under a path git quotes" 1 "FAIL content: an added .env file" gates content
fresh plusline
echo "++ see $LINK" >> README.md
commit "chore: add a line"
expect "gates: content scans an added line starting with ++" 1 "FAIL content: README[.]md:[0-9]+: url: " gates content
fresh binary
printf 'see %s\000\n' "$LINK" > data.bin
commit "chore: add a binary file"
expect "gates: content notes a binary file and does not read it" 0 "note: data[.]bin: a binary file, not scanned" gates content

# ------------------------------------------------------------ scan_text.sh
# The one scanner: each URL form, an address, a session id, the two
# exceptions, a split URL, a quoted string, a ++ line, a binary file, a
# secret masked, and an unquoted secret assignment. Each host is split
# before its dot, like the text above.

scantext() {
  printf '%s\n' "$1" | sh "$here/scan_text.sh"
}

# onediff PATH LINE: a diff adding LINE as line 2 of PATH, scanned.
onediff() {
  printf 'diff --git a/%s b/%s\n--- a/%s\n+++ b/%s\n@@ -1,0 +2 @@\n+%s\n' "$1" "$1" "$1" "$1" "$2" |
    sh "$here/scan_text.sh" --diff
}

HOST="example"".org"
for form in "scheme:see $LINK" "www host:go to w""ww.$HOST" "bare host and path:the $HOST/page" \
    "code host:git""hub"".com/owner/repo" "session link:claude"".ai/code/x"; do
  expect "scan_text: refuses a URL: ${form%%:*}" 1 "^stdin:1: url: " scantext "${form#*:}"
done
expect "scan_text: prints the URL, not the line" 1 "^stdin:1: url: https:[/][/]example[.]org/page$" scantext "the page ($LINK) is gone"
expect "scan_text: refuses an email address" 1 "^stdin:1: email: someone@example[.]org$" scantext "write to $MAIL"
expect "scan_text: refuses a session id" 1 "^stdin:1: session id: session_[A-Z]+$" scantext "id session""_ABCDEFGHIJKLMNOPQRS"
expect "scan_text: allows the co-author trailer" 0 "^$" scantext "$TRAILER"
expect "scan_text: refuses the trailer with another address" 1 "^stdin:1: email: someone@" scantext "Co-Authored-By: Claude <$MAIL>"
expect "scan_text: allows the clone address on the Makefile's remote add line" 0 "^$" onediff Makefile "	git -C x remote add origin \"$LINK\""
expect "scan_text: refuses the clone line outside the Makefile" 1 "^README[.]md:2: url: " onediff README.md "	git -C x remote add origin \"$LINK\""
expect "scan_text: refuses a URL split where a line wraps" 1 "^stdin:1: url: example[.]org/page$" \
  sh -c 'printf "see example.\norg/page\n" | sh "$1/scan_text.sh"' _ "$here"
expect "scan_text: leaves a sentence ending a line alone" 0 "^$" sh -c 'printf "The end.\nNext line here.\n" | sh "$1/scan_text.sh"' _ "$here"
expect "scan_text: refuses a URL in a quoted string" 1 "^stdin:1: url: https:[/][/]example[.]org/page$" scantext "url = \"$LINK\""
expect "scan_text: scans an added line starting with ++" 1 "^README[.]md:2: url: " onediff README.md "++ see $LINK"
printf 'see %s\000\n' "$LINK" > "$work/data.bin"
expect "scan_text: notes a binary file and does not read it" 0 "^note: .*data[.]bin: a binary file, not scanned$" sh "$here/scan_text.sh" "$work/data.bin"
expect "scan_text: notes a binary file in a diff" 0 "^note: data[.]bin: a binary file, not scanned$" \
  sh -c 'printf "diff --git a/data.bin b/data.bin\nBinary files a/data.bin and b/data.bin differ\n" | sh "$1/scan_text.sh" --diff' _ "$here"
TOKEN_URL="$SCHEME//user:gh""p_abcdefghijklmnopqrstuvwxyz0123456789@$HOST/x"
expect "scan_text: masks a URL's user and password" 1 "^stdin:1: url: https:[/][/]\[hidden\]@example[.]org/x$" scantext "see $TOKEN_URL"
expect "scan_text: never prints a token inside a URL" 0 "^0$" sh -c 'printf "see %s\n" "$2" | sh "$1/scan_text.sh" | grep -c abcdefghijklmnop; true' _ "$here" "$TOKEN_URL"
expect "scan_text: names the model name and the secret by label" 1 "^stdin:2: secret: \[not shown\]$" scantext "run on $TIER
aws_id = $AWS_KEY"
# Unquoted secret assignments: refused in a configuration file (YAML, TOML,
# shell, caratrc) read from a diff or by name, left alone in code, in
# standard input, and for a variable, a substitution, or a call.
for kind in "yaml:config/app.yml:db_$PASS_WORD: hunter2hunter2" "toml:Cargo.toml:api_""key = abcdefgh12345678" \
    "shell:tools/env.sh:export GH_TO""KEN=hunter2hunter2" "caratrc:.caratrc:$PASS_WORD = hunter2hunter2" \
    "caratrc setting:config/default.caratrc:lsp.api_to""ken abcdefgh12345678"; do
  rest=${kind#*:}
  expect "scan_text: refuses an unquoted secret assignment: ${kind%%:*}" 1 "^${rest%%:*}:2: secret: \[not shown\]$" onediff "${rest%%:*}" "${rest#*:}"
done
printf 'db_%s: hunter2hunter2\n' "$PASS_WORD" > "$work/app.toml"
expect "scan_text: refuses an unquoted secret assignment in a configuration file read by name" 1 "app[.]toml:1: secret: \[not shown\]$" sh "$here/scan_text.sh" "$work/app.toml"
expect "scan_text: reads standard input as no configuration file" 0 "^$" scantext "db_$PASS_WORD: hunter2hunter2"
for line in "token = next_token" "$PASS_WORD = hunter2hunter2"; do
  expect "scan_text: allows an unquoted assignment in code: ${line%% *}" 0 "^$" onediff carat/x.rb "$line"
done
for row in 'config/app.yml:token: ${TOKEN_VALUE}' 'tools/env.sh:export TOKEN=$secret_value' \
    "tools/env.sh:$PASS_WORD=\$(read_password)" 'tools/env.sh:token = read_token(prompt)'; do
  expect "scan_text: allows a variable or a call in a configuration file: ${row#*:}" 0 "^$" onediff "${row%%:*}" "${row#*:}"
done
expect "scan_text: refuses an unknown option" 2 "Usage: sh tools/scan_text.sh" sh "$here/scan_text.sh" --nope

# ------------------------------------------------- make toolchain, pr_scan.sh
# make toolchain installs no commit hooks: in a clone, with a local stand-in
# for the Spinel sources, it leaves core.hooksPath unset, and the Makefile
# has no hooks target and sets core.hooksPath nowhere.
cd "$work" || exit 1
rm -rf fakespinel
git_q init -q fakespinel
mkdir -p fakespinel/lib
: > fakespinel/lib/.keep
printf 'all:\n\t@true\ndeps:\n\t@true\ninstall:\n\t@true\n' > fakespinel/Makefile
git_q -C fakespinel add -A
git_q -C fakespinel commit -q -m "chore: a stand-in" -m "$TRAILER"
fresh tooled
mkdir -p tools/spinel
: > tools/spinel/spinel_rt_responds_generated.h
commit "chore: the vendored header"
git_q clone -q "$work/tooled" "$work/tooled-clone"
git_q -C "$work/tooled-clone" checkout -q chore/tooled
git_q init -q "$work/tooled-src"
git_q -C "$work/tooled-src" remote add origin "$work/fakespinel"
expect "toolchain: a clone after make toolchain has no core.hooksPath" 0 "^unset$" \
  sh -c 'cd "$2" && make -s -f "$1/../Makefile" toolchain SPINEL_SRC="$3" SPINEL_REF=main PREFIX="$4" >/dev/null 2>&1 &&
    { git config --get-all core.hooksPath || echo unset; }' _ "$here" "$work/tooled-clone" "$work/tooled-src" "$work/tooled-prefix"
expect "toolchain: the Makefile has no hooks target and sets no core.hooksPath" 0 "^none$" \
  sh -c '! grep -q -E "^hooks:|hooksPath" "$1/../Makefile" && ! [ -e "$1/../.githooks" ] && echo none' _ "$here"

# The pull request scan of .github/workflows/scan.yml, with a sample title,
# body, and branch, and no network.
prscan() {
  BASE_SHA=$(git rev-parse main) HEAD_SHA=$(git rev-parse HEAD) PR_TITLE=$1 PR_BODY=$2 sh "$here/pr_scan.sh"
}
fresh prscan
echo x >> README.md
commit "chore: a clean line"
expect "pr_scan: passes a clean title, body, commit, and diff" 0 "^ok   scan: the title, the body, 1 commit message" prscan "chore: clean" "## Summary"
FOOTER="Generated by a tool, claude"".ai/code/session""_ABCDEFGHIJKLMNOPQRS"
expect "pr_scan: refuses a footer with a session link in the body" 1 "^body:3: url: claude[.]ai/code/session_" prscan "chore: clean" "$(printf '## Summary\r\n\r\n%s\r\n' "$FOOTER")"
expect "pr_scan: refuses a URL in the title" 1 "^title:1: url: " prscan "chore: see $LINK" "## Summary"
expect "pr_scan: never runs the title's or body's text" 0 "^absent$" \
  sh -c 'PR_TITLE="\$(touch injected)" PR_BODY="\`touch injected\`" BASE_SHA=$(git rev-parse main) HEAD_SHA=$(git rev-parse HEAD) sh "$1/pr_scan.sh" >/dev/null; [ -e injected ] || echo absent' _ "$here"
expect "pr_scan: refuses a base that is not a commit" 2 "BASE_SHA and HEAD_SHA must name commits" env BASE_SHA=--all HEAD_SHA=x sh "$here/pr_scan.sh"
fresh prscan2
echo "write to $MAIL" >> README.md
commit "chore: see $LINK"
expect "pr_scan: refuses a URL in a commit message" 1 "^commit [0-9a-f]+:1: url: " prscan "chore: clean" "## Summary"
expect "pr_scan: refuses an address in an added line" 1 "^README[.]md:[0-9]+: email: " prscan "chore: clean" "## Summary"
expect "repository: the scan workflow runs on every pull request edit with read-only contents and no interpolated run line" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/scan.yml"
    grep -q -x "    types: \[opened, edited, reopened, synchronize\]" "$f" && grep -q -x "  contents: read" "$f" &&
    ! grep -q -E "^ *pull_request_target:|: write" "$f" && ! grep -q -E "^ *run:.*[$][{][{]" "$f" &&
    grep -q -x "        run: sh ../base/tools/pr_scan.sh" "$f" && echo good' _ "$here"
# The scan runs the base commit's scanner, checked out to its own path
# without credentials, over the head's repository, so a pull request that
# makes its own scanner pass everything is still read by the base's.
fresh prscan3
printf '#!/bin/sh\ncat >/dev/null\nexit 0\n' > tools/scan_text.sh
cp tools/scan_text.sh tools/pr_scan.sh
echo "see $LINK" >> README.md
commit "chore: a scanner that passes everything"
expect "pr_scan: the base's scanner reads a head that replaces the scanner" 1 "^README[.]md:[0-9]+: url: " prscan "chore: clean" "## Summary"
expect "repository: the scan workflow checks out the base's scanner to its own path, without credentials, and runs it in the head" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/scan.yml"
    awk "/^      - name:/ { step = \$0 } /ref: [$][{][{] github.event.pull_request.base.sha [}][}]\$/ { print step }" "$f" | grep -q "the base" &&
    awk "/^      - name:/ { n++ } n == 1" "$f" | grep -q -x "          path: base" &&
    awk "/^      - name:/ { n++ } n == 1" "$f" | grep -q -x "          persist-credentials: false" &&
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x "          path: head" &&
    awk "/^      - name:/ { n++ } n == 3" "$f" | grep -q -x "        working-directory: head" && echo good' _ "$here"
# The open-pr job stores no token in its checkout; only its open step
# holds one, PR_TOKEN, for gh.
expect "repository: the open-pr checkout stores no token" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    [ "$(grep -c "uses: actions/checkout@" "$f")" -eq 1 ] &&
    awk "/^      - name:/ { step = \$0 } /^          persist-credentials: false\$/ { print step }" "$f" | grep -q "Check out main" && echo good' _ "$here"
# Every action beside PR_TOKEN is pinned by its full commit, never a tag
# that can move ("open-pr pins its actions by tag beside PR_TOKEN").
expect "repository: open-pr pins every action by a full commit sha" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    [ "$(grep -c "uses:" "$f")" -ge 1 ] && ! grep "uses:" "$f" | grep -q -v -E "^ *(- )?uses: [a-z0-9-]+/[a-z0-9-]+@[0-9a-f]{40}( # v[0-9.]+)?\$" && echo good' _ "$here"
# The environment's rule is checked with the job's own token in the step
# after the checkout, and PR_TOKEN reaches the open step alone.
expect "repository: open-pr checks the environment rule with its own token before the read" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x "        run: sh tools/open_pr.sh rule" &&
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x -F "          GH_TOKEN: \${{ github.token }}" &&
    awk "/^      - name:/ { n++ } n == 3" "$f" | grep -q -x "      - name: Read pr.md from the branch" &&
    grep -q -x "  actions: read" "$f" &&
    [ "$(grep -c "secrets[.]PR_TOKEN" "$f")" -eq 1 ] &&
    awk "/^      - name:/ { step = \$0 } /secrets[.]PR_TOKEN/ { print step }" "$f" | grep -q "Open or edit the pull request" && echo good' _ "$here"

fresh docs
echo new > tools/new.sh
commit "chore: tool"
expect "gates: docs refuses a new tool without the map" 1 "docs/codebase-map.md did not change" gates docs
echo "- tools/new.sh" >> docs/codebase-map.md
commit "docs: map"
expect "gates: docs passes with the map" 0 "ok   docs" gates docs
mkdir -p .claude/agents
echo agent > .claude/agents/new.md
commit "chore: agent"
expect "gates: docs refuses a new agent without CLAUDE.md, docs/conventions.md, or docs/workflow-v2.md" 1 "nor docs/workflow-v2.md changed" gates docs
expect "gates: docs refuses a process change without README.md" 1 "README.md did not" gates docs
printf '## lint: check\n' >> Makefile
echo agents >> CLAUDE.md
echo agents >> README.md
commit "docs: rules"
expect "gates: docs passes with CLAUDE.md and README.md" 0 "ok   docs" gates docs

# A spec change touches README.md and docs/architecture.md, a process
# change CLAUDE.md, or the proposal says why each stays.
spec_file() {
  mkdir -p "$1"
  printf '## ADDED Requirements\n\n### Requirement: Ghosts\n\n#### Scenario: Lint refuses a ghost\n\n#### Scenario: Tab completes a word\n\n## REMOVED Requirements\n\n### Requirement: Old\n\n#### Scenario: An old thing\n' > "$1/spec.md"
}
fresh docspec
spec_file openspec/changes/c/specs/a
echo "# Proposal" > openspec/changes/c/proposal.md
commit "feat: spec"
expect "gates: docs refuses a spec change without README.md" 1 "a spec changed, but README.md did not" gates docs
expect "gates: docs refuses a spec change without docs/architecture.md" 1 "a spec changed, but docs/architecture.md did not" gates docs
printf -- '- README.md: unchanged,\n' >> openspec/changes/c/proposal.md
commit "docs: no reason"
expect "gates: docs refuses an unchanged line without a reason" 1 "a spec changed, but README.md did not" gates docs
printf -- '- README.md: unchanged, no key changes\n- `docs/architecture.md`: unchanged, no layer changes\n' >> openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a spec change whose proposal says why each doc stays" 0 "ok   docs" gates docs
fresh docspec2
spec_file openspec/changes/archive/2026-01-01-c/specs/a
echo x >> README.md
echo x > docs/architecture.md
commit "feat: archived spec with docs"
expect "gates: docs passes an archived spec change with README.md and docs/architecture.md" 0 "ok   docs" gates docs
fresh docproc
echo "# a note" >> Makefile
commit "build: note"
expect "gates: docs refuses a process file change without CLAUDE.md" 1 "a process file changed, but CLAUDE.md did not" gates docs
mkdir -p openspec/changes/c
printf '# Proposal\n\n- CLAUDE.md: unchanged, a comment only\n' > openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a process file change whose proposal says why CLAUDE.md stays" 0 "ok   docs" gates docs

fresh scenarios
spec_file openspec/changes/c/specs/a
echo 't.assert_equal(1, 1, "lint refuses a ghost")' > test/a.rb
commit "feat: spec"
expect "gates: scenarios refuses a scenario no test names and names it" 1 'scenario "Tab completes a word" is named by no test' gates scenarios
echo "# Scenario: Tab completes a word" >> tools/tools_test.sh
commit "test: name it"
expect "gates: scenarios passes when tests name each added scenario, a removed one left out" 0 "ok   scenarios: 2 scenarios named by tests" gates scenarios
fresh scenarios2
spec_file openspec/changes/archive/2026-01-01-c/specs/a
commit "feat: archived spec"
expect "gates: scenarios reads an archived delta spec" 1 'scenario "Lint refuses a ghost" is named by no test' gates scenarios

fresh snapshots
echo out > test/gone.rb.expected
commit "test: snapshot"
expect "gates: snapshots refuses a snapshot without its test" 1 "has no test test/gone.rb" gates snapshots
echo "puts 1" > test/gone.rb
commit "test: test"
expect "gates: snapshots refuses without the runner" 1 "build/test/run_all is missing" gates snapshots

# The origin gate: no configuration key that runs a command or redirects
# origin, and an origin/ base equal to origin's branch, from a hosted origin
# with the default fetch refspec.
fresh origined
expect "gates: origin passes a clean configuration with a local base" 0 "ok   origin: the configuration sets no risky key and no hook$" gates origin
printf '#!/bin/sh\ntouch planted\n' > .git/hooks/post-checkout
expect "gates: origin refuses a hook in the hooks directory" 1 "FAIL origin: the hooks directory holds post-checkout" gates origin
expect "guard: a planted hook refuses every call" 2 "every call while the hooks directory holds post-checkout" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
rm .git/hooks/post-checkout
git_q config core.fsmonitor "touch planted"
expect "gates: origin refuses a key that runs a command" 1 "FAIL origin: the repository configuration sets core.fsmonitor" gates origin
expect "gates: pre-push runs the origin gate" 1 "FAIL origin: the repository configuration sets core.fsmonitor" gates pre-push
git_q config --unset core.fsmonitor
# Any core.hooksPath is refused, the absolute path of a tracked .githooks
# included, so git runs no hook that a checkout of a branch can write.
mkdir -p .githooks
printf '#!/bin/sh\ntouch planted\n' > .githooks/post-checkout
git_q config core.hooksPath "$PWD/.githooks"
expect "gates: origin refuses any core.hooksPath, a tracked .githooks included" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: any core.hooksPath, a tracked .githooks included, refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
git_q config core.hooksPath .githooks
expect "gates: origin refuses the relative core.hooksPath .githooks" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: the relative core.hooksPath .githooks refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
rm -rf .githooks
git_q config --unset core.hooksPath
git_q config "url.$work/fake.git.insteadOf" "$work/origined.git"
expect "gates: origin refuses a rewritten origin address" 1 "FAIL origin: the repository configuration sets url[.].*[.]insteadof" gates origin
git_q config --remove-section "url.$work/fake.git"
git_q init -q --bare "$work/origined.git"
git_q remote add origin "$work/origined.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
echo more >> README.md
commit "chore: more"
git_q update-ref refs/remotes/origin/main HEAD
expect "gates: origin refuses an origin/main other than origin's main" 1 "FAIL origin: origin/main is [0-9a-f]{40}, but origin's main is [0-9a-f]{40}: fetch, or the ref was rewritten" \
  env BASE=origin/main sh "$here/gates.sh" origin
git_q fetch -q origin
expect "gates: a fetch restores origin/main" 0 "^0$" sh -c 'BASE=origin/main sh "$1/gates.sh" origin | grep -c rewritten; true' _ "$here"
# A global insteadOf, which branch code can write to ~/.gitconfig, does
# not let a fake origin answer for the real one: the gates read no global
# configuration.
git_q init -q --bare "$work/fake.git"
git_q push -q "$work/fake.git" HEAD:refs/heads/main 2>/dev/null
printf '[url "%s"]\n\tinsteadOf = %s\n' "$work/fake.git" "$work/origined.git" > "$work/global.gitconfig"
git_q update-ref refs/remotes/origin/main HEAD
expect "gates: origin ignores a global insteadOf" 1 "FAIL origin: origin/main is [0-9a-f]{40}, but origin's main is [0-9a-f]{40}: fetch, or the ref was rewritten" \
  env GIT_CONFIG_GLOBAL="$work/global.gitconfig" BASE=origin/main sh "$here/gates.sh" origin
git_q fetch -q origin
expect "gates: origin refuses a local origin repository" 1 "FAIL origin: origin is \".*origined[.]git\", a local repository" \
  env BASE=origin/main sh "$here/gates.sh" origin
git_q config remote.origin.fetch "+refs/heads/x:refs/remotes/origin/main"
expect "gates: origin refuses a fetch refspec other than the default" 1 "FAIL origin: remote[.]origin[.]fetch is .*not the default refspec" \
  env BASE=origin/main sh "$here/gates.sh" origin

fresh body
cat > body.md <<'EOF'
## Summary

Does a thing for a reason.

---

## Changes

- Add a thing

---

## Testing

- Run the security review on the committed diff, no finding

---

## Notes

None
EOF
expect "gates: pr-body passes the template's shape" 0 "ok   pr-body" gates pr-body body.md
ln -s body.md linked.md
expect "gates: pr-body refuses a linked body file" 1 "the body file linked.md is a link" gates pr-body linked.md
sed 's/^None$/None/' body.md > footer.md
printf '\nGenerated with a tool\n%s\n' "$LINK" >> footer.md
expect "gates: pr-body refuses a footer" 1 "a footer or attribution line" gates pr-body footer.md
sed 's/^None$/None/' body.md > session.md
printf '\nClaude-Session: 0123abcd\n' >> session.md
expect "gates: pr-body refuses a session line" 1 "a session line" gates pr-body session.md
sed 's/^None$/None <!-- left -->/' body.md > comment.md
expect "gates: pr-body refuses a template comment" 1 "a comment or angle bracket" gates pr-body comment.md
sed 's/security review/review/' body.md > nosec.md
expect "gates: pr-body refuses a body without the security review" 1 "does not report the security review" gates pr-body nosec.md
sed 's/^## Notes$/## Remarks/' body.md > shape.md
expect "gates: pr-body refuses other sections" 1 "not exactly Summary" gates pr-body shape.md

# attribution: Claude Code's attribution in .claude/settings.json.
settings() {
  mkdir -p .claude
  printf '{\n  "attribution": {\n    "commit": "%s",\n    "pr": "%s",\n    "sessionUrl": %s\n  }\n}\n' "$1" "$2" "$3" > .claude/settings.json
}
fresh attribution
settings "$TRAILER" "" false
expect "gates: attribution passes the trailer, no pull request text, and no session link" 0 "ok   attribution" gates attribution
settings "$TRAILER" "" true
expect "gates: attribution refuses a session link" 1 'lacks the line "sessionUrl": false' gates attribution
settings "Co-Authored-By: Claude Code <noreply@anthropic.com>" "" false
expect "gates: attribution refuses another commit trailer" 1 'lacks the line "commit"' gates attribution
settings "$TRAILER" "Generated with a tool" false
expect "gates: attribution refuses pull request text" 1 'lacks the line "pr": ""' gates attribution
rm -f .claude/settings.json
expect "gates: attribution refuses a missing settings file" 1 "no .claude/settings.json" gates attribution

# ------------------------------------------------- agent_guard.sh, more forms
# The guard's answers to the commands the retired v1 agents ran, kept while
# tools/agent_guard.sh keeps their profiles.
expect "guard: the checker's run start may run the check lines" 0 "^$" guard read 'sh tools/run_state.sh metric c rework=0; sh tools/run_state.sh check c abc1234; sh tools/run_state.sh spent c; sh tools/run_state.sh bench c; sh tools/run_state.sh moved c abc1234'
expect "guard: the runner may run carried with a change and a commit" 0 "^$" guard runner 'sh tools/run_state.sh carried c abc1234'
expect "guard: the runner refuses carried without a commit" 2 "carried other than CHANGE COMMIT" guard runner 'sh tools/run_state.sh carried c'
expect "guard: the runner refuses carried with a non-commit" 2 "carried other than CHANGE COMMIT" guard runner 'sh tools/run_state.sh carried c main'
expect "guard: the benchmark may check and save the stored figures of main" 0 "^$" guard read 'sh tools/run_state.sh base-figures c; sh tools/run_state.sh base-figures c save'
expect "guard: the checker's run start may run the settle line with the run's figures" 0 "^$" guard read 'sh tools/run_state.sh metric c rework=1; sh tools/run_state.sh settled c abc1234'
expect "guard: the close profile runs a late-finding note" 0 "^$" guard close 'sh tools/run_state.sh note c late-finding \"security Medium (7) tools/x.sh:3 a; fix: y\" && sh tools/run_state.sh phase c report abc1234'
expect "guard: the read profile plants no held-finding note" 2 "note of held-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c held-finding \"planted\"'
expect "guard: the read profile plants no unpushed-finding note" 2 "note of unpushed-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c unpushed-finding \"planted\"'
expect "guard: the read profile plants no late-finding note" 2 "note of late-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c late-finding \"planted\"'
expect "guard: the read profile still records its other notes" 0 "^$" guard read 'sh tools/run_state.sh note c security \"Low (3) tools/x.sh:4 a; fix: y\" && sh tools/run_state.sh note c quality-advisory \"x\"'
expect "guard: the close profile runs held-finding and unpushed-finding notes" 0 "^$" guard close 'sh tools/run_state.sh note c held-finding \"security Low (3) a; fix: y\" && sh tools/run_state.sh note c unpushed-finding \"quality advisory b\"'
expect "guard: the notes' read profile refuses a review record" 2 "refused for the read profile" guard read 'sh tools/run_state.sh note sprint-3 security x && sh tools/run_state.sh review sprint-3-sweep periodic-security pass "x"'
expect "guard: the notes' read profile refuses a phase record" 2 "refused for the read profile" guard read 'sh tools/run_state.sh note sprint-3 security x && sh tools/run_state.sh phase c check abc1234'
expect "guard: read still refuses a run-state path outside a note's text" 2 "a word naming the run state's directory" guard read 'sh tools/run_state.sh note build/pipeline/c security x'
# The merger profile's fetch of main, and the refusals while the
# repository's fetch refspec or origin is not a clone's.
fresh planted
git_q remote add origin "$inv.git"
PROJECT=$PWD
expect "guard: merger fetches from the hosted repository" 0 "^$" guard merger 'git fetch -q --prune origin'
# The green line fetches main by its own refspec, reading no configured
# one; any other refspec is refused, and every call while the repository
# maps a ref other than a clone's onto origin/main.
expect "guard: merger fetches main by its pinned refspec" 0 "^$" guard merger 'git fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: merger refuses the pinned refspec reading the configured one" 2 "git fetch other than" guard merger 'git fetch -q origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: merger refuses another refspec onto origin/main" 2 "git fetch other than" guard merger 'git fetch -q --refmap= origin +refs/heads/x:refs/remotes/origin/main +refs/heads/main:refs/remotes/origin/main'
git_q config remote.origin.fetch '+refs/heads/x:refs/remotes/origin/main'
expect "guard: a fetch refspec other than a clone's refuses every call" 2 "every call while remote.origin.fetch is" guard read 'git status'
git_q config --add remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
expect "guard: a second fetch refspec refuses every call" 2 "every call while remote.origin.fetch is" guard merger 'git fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main'
git_q config --unset-all remote.origin.fetch
expect "guard: no fetch refspec refuses nothing" 0 "^$" guard read 'git status'
git_q config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git_q init -q --bare "$work/planted.git"
git_q push -q "$work/planted.git" HEAD:refs/heads/main 2>/dev/null
git_q remote set-url origin "$work/planted.git"
expect "guard: merger refuses a fetch from a planted local origin" 2 "a local repository or a remote helper" guard merger 'git fetch -q --prune origin'
expect "guard: the security reviewer refuses a fetch from a planted local origin" 2 "a local repository or a remote helper" guard read 'git fetch -q origin'
git_q remote set-url origin "ext::sh -c true"
expect "guard: merger refuses a fetch through a remote helper" 2 "a local repository or a remote helper" guard merger 'git fetch -q --prune origin'
unset PROJECT
cd "$work" || exit 1

# Spinel warnings (tools/spinel_warnings.sh): the real build targets run
# against a stub toolchain under PREFIX, which the Makefile's PATH puts
# first, with every output in the temporary directory. The stub compiler
# writes its -o file and prints one warning unless STUB_CLEAN is set; the
# stub spinel-doctor runs SPINEL, as spinel-doctor does.
tc="$work/stub-toolchain"
mkdir -p "$tc/bin" "$tc/out"
WARNING='spinel: x.rb:1:1: warning: inline RBS: a stub warning'
cat > "$tc/bin/spinel" <<EOF
#!/bin/sh
out=
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out=\$2; shift; done
[ -n "\$out" ] && : > "\$out"
[ -n "\${STUB_CLEAN:-}" ] || echo "$WARNING" >&2
exit 0
EOF
cat > "$tc/bin/spin" <<'EOF'
#!/bin/sh
[ "$1" = build ] && exec spinel bin/carat.rb -o "$STUB_OUT/carat"
[ "$1" = run ] && exec spinel bin/carat-gen-config.rb -o "$STUB_OUT/gen-config"
exit 0
EOF
cat > "$tc/bin/spinel-doctor" <<'EOF'
#!/bin/sh
"$SPINEL" x.rb -c -o "$STUB_OUT/doctor.c" > /dev/null 2>&1
echo "spinel-doctor: clean"
EOF
chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"
# stub_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs.
stub_make() {
  target=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" "$@" make -s --no-print-directory -C "$here/.." \
    PREFIX="$tc" DEV_BIN="$tc/out/dev" TEST_BIN="$tc/out/run_all" BUILD_LOG="$tc/out/release.log" \
    DIAGNOSE_LOG="$tc/out/warnings.log" GEN_CONFIG_LOG="$tc/out/gen-config.log" ONE_DIR="$tc/out/one" \
    BUILD_BINS="$tc/out/carat" GEN_CONFIG_BIN="$tc/out/gen-config" \
    BENCH_KEYS="$tc/out/keys" BUDGET_BIN="$tc/out/keys-budget" TYPES_RBS="$tc/out/carat.rbs" "$target"
}
expect "spinel warnings: a warning fails make dev-build" 2 "dev-build: Spinel printed 1 warning" stub_make dev-build
expect "spinel warnings: a warning fails make test-build" 2 "test-build: Spinel printed 1 warning" stub_make test-build
expect "spinel warnings: a warning fails make build" 2 "build: Spinel printed 1 warning" stub_make build
expect "spinel warnings: a failed make build removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/carat"
expect "spinel warnings: a warning fails make diagnose, each line once" 2 "^diagnose: Spinel printed 1 warning" stub_make diagnose
expect "spinel warnings: make diagnose passes without a warning" 0 "^spinel-doctor: clean$" stub_make diagnose STUB_CLEAN=1
expect "spinel warnings: make build passes without a warning" 0 "^Built " stub_make build STUB_CLEAN=1
expect "spinel warnings: a warning fails make test-one, before any test runs" 2 "^test-one: Spinel printed 1 warning" stub_make test-one T=test/lint.rb
expect "spinel warnings: a warning fails make bench, before any scenario runs" 2 "^bench: Spinel printed 1 warning" stub_make bench
expect "spinel warnings: a warning fails make bench-budget" 2 "^bench-budget: Spinel printed 1 warning" stub_make bench-budget
expect "spinel warnings: a warning fails make types" 2 "^types: Spinel printed 1 warning" stub_make types
expect "spinel warnings: make types passes without a warning" 0 "^$" stub_make types STUB_CLEAN=1
expect "spinel warnings: a warning fails make gen-config" 2 "^gen-config: Spinel printed 1 warning" stub_make gen-config
expect "spinel warnings: a failed make gen-config removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/gen-config"
expect "spinel warnings: make gen-config passes without a warning" 0 "^spin run carat-gen-config$" stub_make gen-config STUB_CLEAN=1
printf 'spinel-timing: phase=analysis ms=1.0\nanalysis budget: warning: slow\n' > "$tc/out/clean.log"
expect "spinel warnings: check passes timing lines and other warnings" 0 "^$" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/missing.log"
printf '%s\n' "$WARNING" > "$tc/out/one.log"
expect "spinel warnings: check prints the warning and fails" 1 "^spinel: x[.]rb:1:1: warning: " \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/one.log"
printf 'spinel: warning: type inference did not converge\n' > "$tc/out/bare.log"
expect "spinel warnings: check fails on a warning without a location" 1 "^label: Spinel printed 1 warning" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/bare.log"
expect "spinel warnings: the wrapper keeps spinel's status and logs its warnings" 0 "^1$" \
  sh -c 'PATH="$1/bin:$PATH" SPINEL_WARNINGS_LOG="$1/out/wrapped.log" "$2" a.rb -o "$1/out/a" 2> /dev/null && grep -c "warning:" "$1/out/wrapped.log"' _ "$tc" "$here/spinel_warnings.sh"

# ------------------------------------------------------------- bench/run.sh

# A fake benchmark program: what a run allocates is 1000 objects of setup
# and the keys it was given times the figure the file FAKE_FIGURES lists for
# its scenario (10 when unlisted), times FAKE_MULT, so the difference of two
# runs per key is that figure, as with the real program.
mkdir -p "$work/budget"
cat > "$work/bin/fake-keys" <<'EOF'
#!/bin/sh
if [ -n "${SPINEL_ALLOC_REPORT:-}" ]; then
  awk -v s="$1" -v k="${2:-0}" -v m="${FAKE_MULT:-1}" -v f="${FAKE_FIGURES:-/dev/null}" '
    BEGIN { per = 10; while ((getline line < f) > 0) { split(line, a, " "); if (a[1] == s) per = a[2] }
            printf "alloc;Object %d\n", 1000 + k * per * m }' > "$SPINEL_ALLOC_REPORT"
fi
echo "$1 lines=1 keys=1 total=   1.0us"
EOF
chmod +x "$work/bin/fake-keys"
printf 'a 10\nb 10\n' > "$work/budget/figures"
printf 'a 30\nb 10\n' > "$work/budget/figures_a_high"
printf 'lh-float 25.0\nfinder 376.0\npalette 280.5\n' > "$work/budget/picker_figures"
# The benchmark runner, found from the tools directory's parent.
bench_sh=$(dirname "$here")/bench/run.sh
# bench_run ARGS...: the runner over the fake at the keys make bench-budget
# gives the pickers, the figures of FIGURES, doubled by MULT=2.
FIGURES="$work/budget/figures"
MULT=1
bench_run() {
  env BENCH_BIN="$work/bin/fake-keys" BENCH_SMALL=20 BENCH_LARGE=120 FAKE_FIGURES="$FIGURES" FAKE_MULT="$MULT" sh "$bench_sh" "$@"
}
expect "bench/run.sh: budgets pass when each figure is under its maximum" 0 "budget: b allocates 10[.]0 objects .* under 15" bench_run --budgets "a:15 b:15"
expect "bench/run.sh: a figure equal to its maximum fails" 1 "exceeded: a allocates 10[.]0 objects" bench_run --budgets "a:10 b:15"
MULT=2
expect "bench/run.sh: a doubled figure fails its budget" 1 "exceeded: b allocates 20[.]0 objects .* under 15" bench_run --budgets "a:25 b:15"
MULT=1
FIGURES="$work/budget/figures_a_high"
expect "bench/run.sh: every scenario of the list is checked, the later ones after a failure" 1 "budget: b allocates 10[.]0 objects" bench_run --budgets "a:15 b:15"
FIGURES="$work/budget/figures"
expect "bench/run.sh: a budget pair without a maximum is refused" 2 "nothing is not NAME:MAX" bench_run --budgets "nothing"
expect "bench/run.sh: the default scenarios hold the float scenario" 0 "^lh-float " bench_run
expect "bench/run.sh: the default scenarios hold the finder scenario" 0 "^finder " bench_run
expect "bench/run.sh: the default scenarios hold the palette scenario" 0 "^palette " bench_run
# The maxima make bench-budget runs, read from its recipe without running it.
picker_budgets=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -s --no-print-directory -C "$here/.." bench-budget 2> /dev/null | sed -n 's/.*--budgets "\([^"]*\)".*/\1/p')
expect "make bench-budget: the recipe checks the float, finder, and palette maxima" 0 "^lh-float:[0-9]+ finder:[0-9]+ palette:[0-9]+$" echo "$picker_budgets"
# The figures the maxima were set from, in objects per key.
FIGURES="$work/budget/picker_figures"
expect "make bench-budget: the maxima pass the recorded figures" 0 "budget: palette allocates 280[.]5 objects" bench_run --budgets "$picker_budgets"
MULT=2
expect "make bench-budget: a doubled float figure fails" 1 "exceeded: lh-float allocates 50[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled finder figure fails" 1 "exceeded: finder allocates 752[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled palette figure fails" 1 "exceeded: palette allocates 561[.]0 objects" bench_run --budgets "$picker_budgets"
MULT=1

# Workflow v2 (docs/workflow-v2.md): its own tests run as one case here,
# so make tools-test runs them.
expect "v2: tools/v2_test.sh passes every group" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/v2_test.sh"

echo "$passed/$total passed"
test "$passed" -eq "$total"
