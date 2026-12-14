# The shared rules of the tools: the forbidden content of CLAUDE.md's hard
# rules as patterns, secrets included (URL_RE and the others), read by
# tools/scan_text.sh, the one scanner, which tools/gates.sh (the content and
# pr-body gates), tools/docs_lint.sh, and tools/pr_scan.sh run; TRAILER and
# BRANCH_RE, the commit trailer and the branch name; bad, ok, report, and
# scanned, the checks' lines and the scanner's output through them;
# RISKY_CONFIG and HOSTED_ORIGIN_RE, the repository configuration and the
# origin the origin gate refuses; DEFAULT_FETCH, the fetch refspec it
# requires; and RECORDS_RE, documentation, and TOOLS_RE, which paths
# tools/ci_scope.sh runs the tests and the tools tests for.

# The co-author trailer every commit ends with (CLAUDE.md), whose address is
# the one email the scanner allows, and the branch name (a type and a
# kebab-case name). tools/workflow_guard.sh holds a copy of each pattern, a
# hook running alone from main, kept equal by cases of
# tools/tools_backlog_test.sh; tools/gates.sh, tools/open_pr.sh,
# tools/workflow.sh, and tools/scan_text.sh use these.
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
BRANCH_RE='^(feature|bugfix|hotfix|release|chore)/[a-z0-9]+(-[a-z0-9]+)*$'

# The patterns are written so that this file does not match them. A URL is
# a scheme followed by :// and a host character (any but a blank, a colon,
# or a bar, so a token such as a sed substitution with colon or bar
# delimiters is no link, while an empty userinfo, a percent-encoded host,
# and a host starting with an underscore, a dash, or a dot are hits), a
# scheme followed by :// and a colon, then anything but a slash or a blank,
# then an at sign (an empty user with a password), a host starting with www
# and a dot, or a bare host and path: a name ending in a common top-level
# domain, followed by a slash.
URL_RE='[a-z][a-z0-9+.-]*://[^[:space:]:|]|[a-z][a-z0-9+.-]*://:[^/[:space:]]*@|www[.]|([a-z0-9-]+[.])+(com|org|net|io|ai|dev|app|gov|edu|co|me|info|xyz)/'
EMAIL_RE='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
SESSION_RE='session_[A-Za-z0-9]{16,}'
TIERS="hai""ku|son""net|op""us"
MODEL_RE="(^|[^a-z])($TIERS)([^a-z]|$)|clau""de-[0-9a-z.-]*[0-9]|gp""t-[0-9]|gem""ini"
# The one place a model name may appear: an agent's frontmatter line naming
# a short tier alias.
MODEL_PATH_RE='^\.claude/agents/[^/]*\.md$'
MODEL_LINE_RE="^model: ($TIERS|inherit)\$"
# Secrets: a private key block, the token shapes of common clouds and
# platforms (an AWS access key id, GitHub, GitLab, Slack, Google API, an
# sk- key, Stripe live, npm), matched with their case; and a name ending in
# password, passwd, secret, token, or api_key assigned a quoted literal of
# eight characters or more, matched without case. In a configuration file
# (CONFIG_PATH_RE: YAML, TOML, shell, JSON, INI, conf, cfg, and properties
# files, .env files, and caratrc), where an unquoted value is a literal and
# not a name as in code, BARE_ASSIGN_RE also refuses such a name (not one
# that follows a dollar sign and a brace, so a shell test comparing a
# variable passes, but one after a brace that stands alone, as in a flow
# mapping) assigned with =, :, or => an unquoted literal of eight characters
# or more starting with a letter or digit, holding no quote, dollar sign,
# backquote, or parenthesis (so a variable, a substitution, or a call
# passes), and ending at a space or the line's end; or a whole caratrc line
# "scope.name value" whose dotted name ends in one of those words.
KEY_RE='-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY( BLOCK)?-----'
TOKEN_RE='(^|[^A-Za-z0-9])((AKIA|ASIA)[A-Z0-9]{16}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{22,}|glpat-[A-Za-z0-9_-]{20,}|xox[abeprs]-[A-Za-z0-9-]{10,}|AIza[A-Za-z0-9_-]{35}|sk-[A-Za-z0-9_-]{20,}|[rs]k_live_[A-Za-z0-9]{16,}|npm_[A-Za-z0-9]{36})'
QUOTE="[\"']"
ASSIGN_RE="(password|passwd|secret|token|api_?key)$QUOTE?[[:space:]]*(=|:|=>)[[:space:]]*$QUOTE[^\"'[:space:]]{8,}$QUOTE"
CONFIG_PATH_RE='(^|/)[^/]*caratrc$|\.(ya?ml|toml|sh|bash|json|ini|conf|cfg|properties)$|(^|/)\.env(\.[^/]*)?$'
BARE_ASSIGN_RE="(^|^\{|[^\$A-Za-z0-9_{]|[^\$]\{)[A-Za-z0-9_-]*(password|passwd|secret|token|api_?key)$QUOTE?[[:space:]]*(=|:|=>)[[:space:]]*[A-Za-z0-9][^\"'\$\`()[:space:]]{7,}([[:space:]]|\$)|^[[:space:]]*[A-Za-z0-9_.-]*\.[A-Za-z0-9_-]*(password|passwd|secret|token|api_?key)[[:space:]]+[A-Za-z0-9][^\"'\$\`()[:space:]]{7,}[[:space:]]*\$"

# bad WHY and ok [WHAT], the checks' two lines: bad prints "FAIL GATE: WHY"
# and counts the failure in failed, ok prints "ok   GATE: WHAT"; the
# sourcing script sets gate and failed (to 0), and compares failed with its
# value at the start of a check to print ok only for a check that did not
# fail.
bad() {
  echo "FAIL $gate: $*"
  failed=$((failed + 1))
}

ok() {
  echo "ok   $gate${1:+: $1}"
}

# report OUTPUT: each hit line of tools/scan_text.sh's OUTPUT through bad(),
# each note printed. A here-document, not a pipeline, so bad() runs in this
# shell and its failure reaches the exit status.
report() {
  while IFS= read -r line; do
    case "$line" in
      "") ;;
      "note: "*) echo "     $line" ;;
      *) bad "$line" ;;
    esac
  done <<EOF
$1
EOF
}

# scanned TEXT ARG...: runs tools/scan_text.sh with ARG... on TEXT as its
# standard input, reports its hits sorted once through report, and calls
# bad() when it exits 2, since a scanner that errs read nothing and must not
# leave its check printing ok. Not a pipeline, so bad() runs in this shell.
# A caller with files passes an empty TEXT.
scanned() {
  text=$1
  shift
  hits=$(printf '%s\n' "$text" | sh "$here/scan_text.sh" "$@")
  [ $? -ne 2 ] || bad "tools/scan_text.sh failed, so nothing was read"
  report "$(printf '%s\n' "$hits" | sort -u)"
}

# Repository configuration keys that run a command or redirect origin or
# the files git reads, matched without case against the names of
# git config --local --name-only --list: the origin gate refuses them, and
# tools/agent_guard.sh holds a copy (a tools/tools_test.sh case keeps the
# two equal), since branch code run by the checks can write .git/config.
RISKY_CONFIG='^(core\.(fsmonitor|hookspath|sshcommand|gitproxy|pager|editor|askpass|alternaterefscommand|worktree)|diff\.external|pager\..+|diff\..+\.(textconv|command)|filter\..+|merge\..+\.driver|sequence\.editor|credential\..+|gpg\..+|uploadpack\..+|url\..+\.(insteadof|pushinsteadof)|remote\.origin\.(pushurl|uploadpack|receivepack|proxy|vcs)|http\..+|protocol\..+|include\..+|includeif\..+|extensions\.worktreeconfig|submodule\..+\.update|submodule\.recurse|trailer\..+\.(cmd|command))$'

# The addresses of a hosted origin: a scheme http, https, ssh, or git with a
# host, or user@host:path. Anything else, a path, file:, a remote helper's
# X::, or a bare name, is not hosted: branch code run by the checks can
# point remote.origin.url at a repository it built. The origin gate matches
# it, and tools/agent_guard.sh holds a copy (a tools/tools_backlog_test.sh
# case keeps the two equal), as for RISKY_CONFIG.
HOSTED_ORIGIN_RE='^((https?|ssh|git)://[^/]|[A-Za-z0-9._-]+@[A-Za-z0-9.-]+:[^/])'

# The fetch refspec a clone sets, the one under which origin/main is
# origin's main: the origin gate refuses another, which could have a fetch
# write a local branch or a fake origin/main. tools/agent_guard.sh holds a
# copy (a tools/tools_test.sh case keeps the two equal), as for
# RISKY_CONFIG.
DEFAULT_FETCH='+refs/heads/*:refs/remotes/origin/*'

# The records-only paths, an extended regular expression without anchors:
# the OpenSpec records, the backlog (the Markdown files of docs/backlog/),
# and the queues, which no check but docs-lint reads. Read by
# documentation() below.
RECORDS_RE='openspec/|docs/(queue-feature|queue-backlog)\.md$|docs/backlog/.+\.md$'

# documentation PATH: true when PATH is documentation the compile, test, and
# bench stages need not run for, so CI (tools/ci_scope.sh) skips them: a
# records-only path (RECORDS_RE), a LICENSE file, a Markdown file other than
# docs/actions.md and docs/compatibility.md, which the action and ex tests
# compare with the code, docs/codebase-map.md, whose coverage the lint test
# checks, and docs/architecture.md, whose Ports table the lint test checks,
# or a file under .claude/ other than the agents, the workflows, and
# .claude/settings.json. The tools stage is decided by TOOLS_RE alone: a
# path it matches, such as .claude/commands/ or CLAUDE.md, runs make
# tools-test whatever this says.
documentation() {
  if printf '%s\n' "$1" | grep -q -E "^($RECORDS_RE)"; then
    return 0
  fi
  case "$1" in
    docs/actions.md|docs/compatibility.md|docs/codebase-map.md|docs/architecture.md) return 1 ;;
    .claude/agents/*|.claude/workflows/*|.claude/settings.json) return 1 ;;
    .claude/*|*.md|LICENSE|*/LICENSE) return 0 ;;
    *) return 1 ;;
  esac
}

# The paths make tools-test (tools/tools_test.sh) reads from this
# repository: the tools, the agents, workflows, commands, and settings,
# .github/, the Makefile, bench/run.sh (which tools-test runs over a fake
# program), CLAUDE.md (its workflow rules), the docs the
# workflow tests read (conventions, pull-requests, workflow, the deferred
# list, and the architecture, which the async port and Spinel pin tests
# read), the test runner and its shards (the coverage check of
# tools/shards.sh reads them), and the files the generator cases copy (kit).
# tools-test runs, in CI, only when a changed path matches (a path git quotes
# keeps its leading quote); a tools_test.sh case fails on a path it reads that
# this misses.
TOOLS_RE='^"?(tools/|[.]claude/(agents|workflows|commands)/|[.]claude/settings[.]json$|[.]github/|Makefile$|carat[.]rb$|carat/adapters/editor_assembly[.]rb$|carat/testing[.]rb$|bench/run[.]sh$|CLAUDE[.]md$|docs/(codebase-map|actions|compatibility|architecture)[.]md$|test/runner/(run_all|shard_[0-9]+)[.]rb$|test/lint[.]rb$|config/(plugins|default)[.]caratrc$|docs/(conventions|pull-requests|workflow)[.]md$|docs/sprints/deferred[.]md$)'
