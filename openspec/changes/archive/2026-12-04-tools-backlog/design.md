# Design: triage the tools backlog

## Tests

Tools tasks name their own script's test, one group per task, written to fail before its fix: the new script tools/tools_backlog_test.sh holds the groups, and tools/tools_test.sh runs each group as a case, so the tools check holds it. A task that closes an entry whose code is gone names a search that finds nothing, and one that repeats another's defect is a `dup-of` of it. Every sprint task is split into its fixes and closures, each entry of the sprint file named in this design.

## The guard (sprint task 1, tasks 1 to 3)

The guard is one profile since #344 removed the read, close, merger, and runner profiles; tools/agent_guard.sh is 964 lines at the base. Each of the 35 entries and the `ruby-guard` queue line is read against it:

| Entry | Now | Task |
| --- | --- | --- |
| input redirections | live: `redirect` (:862) takes `r) ;;` | 1.1 |
| cp's target directory cluster | live: `files_form` (:712) skips any letters-only cluster | 1.2 |
| bare openspec command | live: `judge` (:848) | 1.3 |
| a submodule's own git config | live: :885 and :897 read the superproject only, so does `gate_origin` of tools/gates.sh (:97 to :102) | 1.4 |
| a git fetch in the shared toolchain clone | live: the hook's `cwd` is never read (:911 to :934) | 1.5 |
| JSON escapes \b and \f | live: `field` (:131) keeps the escaped letter | 2.1 |
| a tilde after = or : | live: `lex` (:202) refuses only a leading tilde | 2.2 |
| uniq -f 1 FILE | live: `uniq_form` (:764) | 2.3 |
| relative words after a cd | live: `judge` cd (:841), `write_target` (:321) | 2.4 |
| the printf header | live: header line 37 | 2.5 |
| a dangling .claude link | live, the message only: `write_target` (:335 to :341), `real_path` (:261) | 2.6 |
| the worktree check's common directory | live: `worktree` (:374) runs git rev-parse on every call | 2.7 |
| ruby-guard | live: `judge` catch-all (:854), header (:35 to :69) | 2.8 |
| the squash trailer repeats the gates' | live in a new place: tools/workflow_guard.sh:45 and tools/gates.sh:60 | 2.9 |
| the agent files later starts load | live, put to the user (below) | none yet |
| date with any argument | gone, `date_form` (:781) admits read options only | 3.1 |
| the shown profile name | gone with the close profile, #344 | 3.2 |
| the close profile records a phase | gone with the close profile and run_state.sh, #343 and #344 | 3.3 |
| the pinned fetch's joined arguments | gone: `options_in` (:589) compares separate words, a quoted regrouping is one word it does not list | 3.4 |
| the merger profile sets BASE | gone with the merger profile, #344 | 3.5 |
| the merge hook leaves title and message unchecked | gone from the guard, now tools/workflow_guard.sh:83 to :87 (message against the archived pr.md body and the trailer, title against pr.md's title and the number) | 3.6 |
| pr-by-tag at :588, the contributor's pr permission, moved | gone with run_state.sh, #343 | 3.7, 3.8, 3.9 |
| two JSON decoders | gone, `json_text` went with the merge hook | 3.10 |
| two lookups of pr.md | gone from the guard; tools/workflow_guard.sh:78 and tools/open_pr.sh:97 both use `ls-tree -r --name-only` and an exact name | 3.11 |
| the squash-merge title (sprint-17), the pull request number and title | duplicates of the merge hook entry, fixed once, the check at tools/workflow_guard.sh:83 to :87 | 3.12, 3.21 |
| backlog-pick, base-figures, lane-close, the merger's lane copies | gone with run_state.sh and the lanes, #343 | 3.13, 3.14, 3.17, 3.20 |
| the runner profile's phase and review, runner:note | gone with the runner profile, #344 | 3.15, 3.16, 3.18 |
| header lines past the wrap width | gone: no header line is over 76 columns, which the review-header-width group of tools/commit_subject_guard_test.sh holds | 3.19 |

The fixes, one group each of tools/tools_backlog_test.sh:

- Input redirections (1.1). `redirect` refuses a read target under `/dev/tcp/` or `/dev/udp/`, the two paths bash opens as sockets, and still admits a read of any other file.
- cp and mv (1.2). A short cluster holding `t`, `T`, or `S` is refused for `cp` and `mv`, since the attached or next word names a target directory or a suffix the guard would not judge as a write target.
- The bare openspec command (1.3). `openspec` is refused with a reason naming the pinned npx form; the contributor already runs `npx @fission-ai/openspec@2.1.1`, which CLAUDE.md names, and the case of tools/tools_test.sh that ran a bare `openspec status` runs the pinned form.
- A submodule (1.4). Both the guard (after its `RISKY_CONFIG` read of .git/config) and `gate_origin` read every `config` file under the common directory's modules folder, nested ones included, with the same pattern, and list every hook there but a sample, as they already do for the hooks folder.
- The hook's directory (1.5). When the hook JSON names a `cwd`, a git call is refused unless it is the project or a worktree tmp/.NAME, so a fetch made from the toolchain clone never runs. An absent `cwd` is admitted, as the tools test's calls carry none.
- The JSON escapes (2.1). `\b` and `\f` become `?`, which the lexer refuses outside quotes, as `\u0008` and `\u000c` do.
- The tilde (2.2). An unquoted tilde right after `=` or `:` in a word that starts with an identifier and `=` is refused, as bash expands it there.
- uniq (2.3). The word after `-f`, `-s`, or `-w`, also at the end of a short cluster, is the option's value, not an operand.
- A cd (2.4). After a cd to a worktree, a relative write target is refused, since the shell writes it under the worktree and the guard judges it against the project.
- The header (2.5). The forms say `printf` takes no leading option.
- A dangling link (2.6). The entry's fix, resolving the local settings paths once and skipping a dangling one, would let one call create the link's target and then write the settings file through it, so every write stays refused while .claude is dangling; only the message changes, to name the write and the cause.
- The worktree check (2.7). `worktree` reuses the common directory the guard resolves once at its start for the hooks check, so a call with several worktree paths spawns one `git rev-parse --git-common-dir`.
- ruby-guard (2.8). `judge` refuses `ruby`, `irb`, `gem`, `bundle`, `rake`, and `python3` before the catch-all, naming CLAUDE.md's rule, Spinel, and make, and the header's forms say so; the rows of tools/tools_test.sh are named "guard: contributor refuses CRuby naming the Spinel rule".
- The trailer (2.9). A case compares the TRAILER line of tools/workflow_guard.sh with the gates', as the risky keys case does for RISKY_CONFIG; its red commit breaks the guard's copy, since the lines are equal today.

## The agent files later starts load (put to the user)

The contributor's write of `.claude/agents`, `.claude/workflows`, and `.claude/settings.json` is allowed, and later starts load those files from the branch's working tree, so a misled contributor could drop a later agent's hook line. The entry's two fixes both need a choice: refusing the writes outright blocks the sprints that change those files (every sprint of the queue that names .claude/ does), and "unless the plan names the file" has no way for a guard fetched from main to read the plan. No task is written until the user answers.

## The change of a branch (task 2.10)

The commit-scopes group of tools/guard_lows_test.sh reads the change from the branch name after its type, so the assigned branch chore/triage-tools-backlog of the change tools-backlog fails it with "no tasks.md for the change named by the branch", and the tools check with it. `own_tasks_md` keeps that lookup first and falls back to the one active change under openspec/changes whose name the branch name ends with after a hyphen (triage-tools-backlog ends with -tools-backlog); a branch named foo-2 for the change foo, or with none or several such changes, still fails, so a renamed branch never passes unjudged, as the review-scopes group of tools/readme_rewrite_test.sh holds. The task is outside the sprint file's entries and is named in the summary: it keeps this delivery's own `make tools-test` green.

## The gates (sprint task 2, tasks 4.1 to 4.63)

tools/gates.sh is 378 lines at the base, cut from 761 by the v1 removal (#343), which took the records, findings, stages, pushes, passed, security, pre-push, and merge gates, groom_row, carrier_unproven, and every run-state read. What stands: gate_origin (:95), gate_trailer (:153), gate_content (:176), gate_snapshots (:192), gate_docs (:217), gate_scenarios (:274), gate_cases (:300), gate_attribution (:319), gate_pr_body (:330), the static group (:375). Each of the 49 entries is read against it:

| Entry | Now | Task |
| --- | --- | --- |
| the content gate skips binary files | live: `git log -p` (:179) prints no lines for a file with a NUL byte or a `-diff` attribute, and tools/pr_scan.sh:49 has the same call | 4.1 |
| no case for a merge resolution | live: every secret case is a linear commit | 4.4 |
| paths split on spaces and globs | live: `for f in $changed` (:198), `for p in $proposals` (:251), `for spec in $deltas` (:279) | 4.2 |
| origin/main through replace refs | live: no `GIT_NO_REPLACE_OBJECTS`, no refs/replace check in `gate_origin` | 4.3 |
| a gate after a failed one prints ok | live: `bad` sets `failed=1`, each gate compares it with its start (:155, :178) | 4.5 |
| the scanner's exit status | live: `report "$(... \| scan_text.sh ... \| sort -u)"` (:179, :187, :357) and tools/docs_lint.sh:177 | 4.6 |
| the attribution values anywhere | live: `gate_attribution` (:324) greps the whole file | 4.7 |
| a scenario named anywhere | live: `git grep -i -F` over all of test/ and tools/tools_test.sh (:287) | 4.8 |
| two rules for one agent-file case, stays nested | live: :237 and :265 both refuse an added agent file, two FAIL lines; `stays` (:250) is defined in the body | 4.9 |
| the session line pattern | live: :350 matches the word anywhere in a line | 4.10 |
| shell helpers copied | live: `bad` and `ok` in tools/gates.sh (:69, :74) and tools/docs_lint.sh (:56, :61); the log pipeline in tools/pr_scan.sh (:49) and tools/gates.sh (:179); the hex copy of the gates is gone | 4.11, 4.1 |
| header and comments | live: the doubled close (:12 to :13), the cases comment (:296 to :299, "per script"), the origin header's wrap (:44 to :49) | 4.12 |
| TAB unused | gone from tools/gates.sh; live in tools/docs_lint.sh:49 | 4.13 |
| the hosted origin judged by a denylist | live: `gate_origin` (:136 to :139) against `local_origin` of tools/agent_guard.sh (:377), an allowlist | 4.14 |
| every other entry | gone with the v1 removal (#343), or a duplicate of a task above | 4.15 to 4.63 |

The fixes, one group each of tools/tools_backlog_test.sh:

- Binary files (4.1). tools/scan_text.sh gains `--log RANGE`, which runs the one log scan (`git log -p -m -U0 --no-color --no-renames --no-ext-diff --no-textconv --text --format=`) and scans its added lines, so the gates' content gate and tools/pr_scan.sh call it instead of holding two copies; `--text` makes git print the lines of a file with a NUL byte or a `-diff` or `binary` attribute, so a secret there is refused. The case "content notes a binary file and does not read it" now expects the refusal of the address in the file.
- Paths (4.2). The gates read the changed paths with `-z` into loops of `read -r`, each quoted, and the snapshot runner call takes its files as arguments, so a path with a space or a glob character is read as itself.
- Replace refs (4.3). The gates export `GIT_NO_REPLACE_OBJECTS=1`, and `gate_origin` refuses a ref under refs/replace. The guard's own git calls already pass `--no-replace-objects` (:583), and it reads no ref of origin/main for a judgment, so its half of the entry holds.
- The merge resolution (4.4). A case with a secret only in a merge's resolution; the code scans with `-m` today, so its red commit drops `-m` from the log scan, as 2.9's does for the trailer, and the fix restores it.
- Failures (4.5). `bad` counts, each gate compares the count with its start, and the script exits 1 when the count is not 0.
- The scanner's status (4.6). `scanned` of tools/rules.sh runs the scanner, calls `bad` when it exits 2, and reports its hits; the content, pr-body, and docs-lint checks use it.
- The attribution block (4.7). The four lines are matched inside the lines from `"attribution": {` to its closing brace.
- Scenario names (4.8). A name is matched as a whole word in a `.rb` file under test/ or in tools/tools_test.sh, not in a snapshot or any other file.
- The docs gate (4.9). The added or removed agent, command, or workflow file check keeps its stricter rule, no proposal excuse, and the later process check skips what it already refused, so one cause prints one line; the entry's own fix, dropping the stricter rule, would let a proposal excuse an added agent file, a weaker gate that is not made here. `stays` is a top-level function reading the proposals it is given.
- The session line (4.10). The pattern starts at a line start after bullet marks and spaces.
- The helpers (4.11). `bad` and `ok` live in tools/rules.sh beside `report`, which already calls `bad`, and tools/gates.sh and tools/docs_lint.sh source them.
- The header (4.12). The cases gate says what it checks: a changed code line of a script under tools/ needs an added expect case in tools/tools_test.sh, not one per script, since the cases call scripts by subcommand and by function; the entry's alternative, an expect line naming each script, would refuse the cases written through a helper such as `gates`.
- TAB (4.13). The assignment is deleted from tools/docs_lint.sh; the test finds a top-level variable assigned and never read.
- The hosted origin (4.14). tools/rules.sh holds `HOSTED_ORIGIN_RE`, `gate_origin` refuses an origin address that does not match it, and tools/agent_guard.sh keeps a copy held equal by a case, as `RISKY_CONFIG` is.

The entries' clauses on other files: "Small tidy-ups found at bd86828" names carat/ code in six clauses (options.rb, ex_table.rb, ui_requests.rb, walk_history.rb, repeat_last.rb, plugin_host.rb, plugin_events.rb, syntax_cache.rb), which lie outside tools/ and stay with the backlog files of their code, `KEYHINTS_DELAY` and `@index` being read now; its spec_validate.sh clause names a line that is gone. "Tools gates fail open on edge inputs" names tools/open_pr.sh:123 (task 6.1) and tools/metrics.sh:71 (task 10.1).

## The CI scope (sprint task 3, tasks 5.1 to 5.24)

tools/ci_scope.sh is 126 lines at the base, unchanged by the v1 removal (#343), and every one of its 24 entries still describes code that stands, except two that are closed below. Each is read against the file as it is (the entries' lines moved): the answer comment (:38 and :42), the Environment comment (:29 to :35), `digits` (:62) and `hex` (:65), the push branch's two lookups (:80, :81), its check-runs query (:84), the changed paths (:93 and the loop at :99), the guard that names PR and HEAD_SHA (:104), the commits loop (:110 to :114) and its check-runs query (:117), and the paths since the green head (:122, :123).

| Entry | Now | Task |
| --- | --- | --- |
| the changed paths are word-split and glob-expanded (nine headings, two security) | live: `for path in $changed` (:99) and `for path in $since` (:123) | 5.1 |
| a moved code file read by its new path | live: `git diff --name-only` (:93, :122) follows renames, so a move to a Markdown path lists only the new one | 5.2 |
| one commit's pull request asked twice (nine headings) | live: :80 and :81 | 5.3 |
| the spin check-runs query repeated | live: :84 and :117 | 5.4 |
| the sha test by a command substitution | live: `[ -n "$(hex "$sha")" ]` (:113) | 5.5 |
| redundant `${PR:-}` and `${HEAD_SHA:-}` | live: :110 and :114, after the guard of :104 | 5.6 |
| the answer comment overruns its wrap and omits the tools line (two headings) | live: :38 is 110 columns and names one run= and one reason= line, though four are written | 5.7 |
| an orphan line in the Environment comment | live: `# a pull request` (:31) stands alone | 5.8 |
| the executable bit | decided, not a fix: every caller runs the script as `sh tools/ci_scope.sh` or `sh "$RUNNER_TEMP/base-tools/ci_scope.sh"` (ci.yml:61, main.yml:67), the way tools/gates.sh and tools/workflow.sh are run, so the mode is never read; the base's script is fetched with `git show`, which carries no mode | 5.9 |
| the header names RECORDS_RE and the records test is a double negation | gone from this file: the header says "documentation in tools/rules.sh", and the test is `documentation()` in tools/rules.sh (:111), whose `! ... \|\| return 0` stays for task 7.8, which reads that file | 5.10 |

The fixes, one group each of tools/tools_backlog_test.sh:

- Paths (5.1). `set -f` stops glob expansion of every word, and a `first_code` function reads its list with `while IFS= read -r path` from a here-document, so a path holding a space or a glob character is judged whole; both loops call it. git does not quote a space, so the line-wise read loses nothing, and git still quotes a line break, a quote, a backslash, and a byte above 0x7f, which `documentation()` judges as code (fail-safe), as the case "a path with a line break runs" holds. The entries' alternative, `git diff -z`, cannot be read by a POSIX `read`. The red cases are a path `docs/a.md LICENSE`, whose two words are documentation and whose whole is not, and a path `docs/notes.m[d]`, which expanded to the documentation file docs/notes.md, each on the merge commit's diff and on the diff since a green head.
- Renames (5.2). Both diffs pass `--no-renames`, so a move lists the old path as deleted too, and a code file moved to a Markdown path lists the code path.
- One call (5.3). The push branch reads `.[0] // empty | "\(.head.sha) \(.number)"` once and splits it into two words, each checked by `hex` and `digits`; an answer that is not two words, an error body included, leaves both unknown, as before. The stub of tools/tools_test.sh answers the one call.
- spin_passed (5.4). One function holds the check-runs query and its `digits` check; the push branch and the green-head loop call it.
- The sha test (5.5). The loop uses `case "$sha" in ""|*[!0-9a-f]*) continue ;; esac`, the pattern of `hex` without a process per sha; the entry's other fix, a predicate form of the filters, would add a function for one caller.
- The defaults (5.6). `$PR` and `$HEAD_SHA` stand bare after the guard of :104, which returns for an empty one.
- The comments (5.7, 5.8). The answer comment is wrapped within 76 columns and names the run=, reason=, tools=, and compile= lines; the Environment comment is reflowed.

The closures name their searches: 5.9 searches the callers for a direct run of the script (none), 5.10 searches the file for the records pattern, the two records files, and the double negation (none).

## The pull request tool (sprint task 4, tasks 6.1 to 6.24)

tools/open_pr.sh is 188 lines at the base, cut from 243 by the trim-guard-rename-workflow change (915da83, #344), which removed its write, message, and wait steps, and from 295 by the v1 removal (2573b13, #343). What stands: `read` (:84), `gate` (:116), `rule` (:120), and `open` (:143), with BRANCH_RE (:40), `matches` (:53), `gate_text` (:59), `live_text` (:70), and `chomped` (:76). Each of the 24 entries is read against it:

| Entry | Now | Task |
| --- | --- | --- |
| BRANCH_RE takes no dot, so a pushed release/1.2.0 turns open-pr red (:43) | live: `read` (:88) refuses a branch that the filter of branch-push.yml fires on | 6.1 |
| the branch types are written in three places | live in four: BRANCH_RE (:40), tools/workflow.sh:370, tools/workflow_guard.sh (:104, :129), .github/workflows/branch-push.yml:10; the name part differs: BRANCH_RE takes `chore/a--b` and `chore/a-`, tools/workflow.sh does not | 6.2 |
| the title and body equality written twice | live: the early exit (:166) and the loop (:183) of `open` | 6.3 |
| two gh pr view calls read title and body, with a wait step and a branch pattern | live: `live_text` (:70); its branch pattern clause is 6.2, its WAIT_STEP clause 6.7 | 6.4 |
| scanner errors pass the text gates | live in this file: `gate_text` (:63) drops the scanner's status; the gates.sh clause is 4.6, the docs_lint.sh clause is task 9's, the scan_text.sh clause is task 7's | 6.5 |
| `matches` is a whole-line match here and unanchored in tools/agent_guard.sh | live: :53 and agent_guard.sh:291; CHANGE_RE is gone from both | 6.6 |
| WAIT_STEP accepts 0 (five headings: :112, :132, :138, :137, :138) | gone: the wait step, WAIT_STEP, and its loop went with #344 | 6.7, 6.15, 6.18, 6.20, 6.24 |
| wait counts only its sleeps toward the poll's deadline | gone with the wait step, #344 | 6.8 |
| the read-back looks the pull request up by branch name (:180) | gone: `live_text` views by number, which `open` takes from its list or its create | 6.9 |
| wait replaces a recorded pull request number | gone with the wait step and the run state, #343 and #344 | 6.10 |
| finding counts hand-written in the body (two headings) | gone: the run state, its reviews, and the prtext phase went with #343; the pr-body gate reads no count | 6.11, 6.12 |
| gh pr list, view, and edit by `--head` match a fork's pull request (:196) | fixed already: `open` lists with `isCrossRepository`, counts only same-repository numbers, and views and edits by number; the rows of tools/tools_test.sh:467 to :483 hold it | 6.13 |
| a benchmark figure comparing different builds | gone: us_per_key went with the run state, #343, and the Testing section is the contributor's text | 6.14 |
| a fork's pull request delays a first push's wait | gone with the wait step, #344 | 6.16 |
| the claim check blocks a first pass | gone: the claim check and the prtext phase went with #343; `gate_text` runs the pr-body gate and the title scan | 6.17 |
| message skips the blank-line check | gone: the message step went with #344; `read` (:110) checks line 2 | 6.19 |
| wait records a fork's lone pull request (two headings) | gone with the wait step, #344 | 6.21, 6.22 |
| the merge hook does not check pullNumber or commit_title | gone from the guard, now tools/workflow_guard.sh:85 to :87: the number is in the call's path, and the title must be the archived pr.md title, a space, and `(#NUMBER)` | 6.23 |

The fixes, one group each of tools/tools_backlog_test.sh:

- A branch the tool does not take (6.1). `read` prints that the branch is not a Conventional Branch of an allowed type and that there is nothing to open, and exits 0 with DIR left empty, before any git call, so a push of release/1.2.0 or wip/x no longer turns open-pr red, and no pull request opens for it. `open`, reached only after `read` found a title, still refuses such a name. The two rows of tools/tools_test.sh that expected a refusal from `read` expect the exit 0 and the message. The entry's other fix, a narrower filter in branch-push.yml, cannot say the kebab-case rule in a glob.
- One pattern (6.2). BRANCH_RE takes tools/workflow.sh's name part, `[a-z0-9]+(-[a-z0-9]+)*`, so `chore/a--b` and `chore/a-` are refused by both; rows compare the two patterns and the type lists of open_pr.sh, workflow.sh, workflow_guard.sh, and branch-push.yml. tools/workflow_guard.sh is not edited: its `NAME` is looser, and the file is one the rules card keeps for the user.
- The equality helper (6.3). `same_part DIR PART` compares the chomped PART file with its `.live` copy; the early exit and the read-back loop call it, the loop keeping its per-part message.
- One view call (6.4). `live_text` runs `gh pr view NUMBER --json title,body --jq '.title, .body'` once into DIR/view.live and splits it at the first line: the title is one line, which `gate_text` checked, so the first line is the title and the rest the body; a live title holding a line break splits wrongly and then differs from pr.md's, so the read-back still refuses it.
- The scanner's status (6.5). `gate_text` refuses when tools/scan_text.sh exits 2, as `scanned` of tools/rules.sh does, instead of reading an empty output as clean.
- The helper's name (6.6). `matches` becomes `whole_match`, so the name says the match is of the whole line and no longer means two things across the two scripts.

The closures name their searches of tools/open_pr.sh: 6.7 WAIT_STEP, 6.8 the deadline, 6.9 a view by branch name, 6.10 the run state, 6.11 the run state and findings, 6.13 a view or edit with --head, 6.14 the benchmark, 6.16 the pushed head, 6.17 the claim check, 6.19 the message step, 6.21 the wait step, 6.23 the merge hook's names in the guard and this file; the duplicates (6.12, 6.15, 6.18, 6.20, 6.22, 6.24) name the task that closes the defect once.

## The rules and the two scanners (sprint task 5, tasks 7.1 to 7.13)

tools/rules.sh is 131 lines at the base, tools/scan_text.sh 161, tools/pr_scan.sh 57. Since the entries were written the v1 removal (#343) took the groom dispatch of run_state.sh, the security sprint (#360) added the pager keys to RISKY_CONFIG, and the gates task of this change (4.1, 4.6, 4.11, 4.14) added `--log` to the scanner and `bad`, `ok`, `scanned`, and HOSTED_ORIGIN_RE to the rules. Each of the 12 entries and the `scan-scheme-host` queue line is read against them (rules.sh:12 URL_RE, :37 CONFIG_PATH_RE, :38 BARE_ASSIGN_RE, :86 RISKY_CONFIG, :99 RECORDS_RE, :111 documentation, :131 TOOLS_RE; scan_text.sh:88 to :97, the --diff read):

| Entry | Now | Task |
| --- | --- | --- |
| RISKY_CONFIG omits command-bearing keys | live: no submodule or trailer key at :86 and its copy at tools/agent_guard.sh:918; the pager keys (`pager\..+`, `core.pager`) stand since #360, so that clause is fixed already | 7.1 |
| the configuration-file pattern leaves out formats | live: CONFIG_PATH_RE (:37) holds caratrc, yaml, toml, sh, bash | 7.2 |
| a missing file scans clean under --diff; the docs gate's process files | live in scan_text.sh: `cat "$@" \| awk` keeps awk's status (:97); the docs gate clause is not made: gate_docs's process list (:236 of tools/gates.sh) has been the agents, commands, and workflows of .claude/ since before the v1 removal, a tool or workflow file added or removed already needs docs/codebase-map.md, and asking CLAUDE.md or docs/workflow.md for every added scanner would make a new script a process change | 7.3 |
| a sed token with a scheme and no host is refused as a link (`scan-scheme-host`) | live: URL_RE's first form (:12) asks for nothing after the two slashes | 7.4 |
| the bare assignment pattern refuses a shell test comparison | live: BARE_ASSIGN_RE (:38) lets a closing quote stand before = | 7.5 |
| the range scan has two copies | live in a new place: the content gate and pr_scan.sh both call `scan_text.sh --log` since 4.1, but the scanner holds its own log read twice (:89 to :96), an artifact of 4.1 and 4.4 | 7.6 |
| the branch pattern and the trailer spelled three times each | live: BRANCH_RE in tools/open_pr.sh and tools/workflow.sh, TRAILER in tools/gates.sh, tools/workflow.sh, and tools/workflow_guard.sh, ADDRESS in tools/scan_text.sh; the guard's copies must stand, since a hook runs alone from main | 7.7 |
| the rules header omits RECORDS_RE; the double negative | live: the header (:1 to :6) names neither RECORDS_RE, documentation, nor TOOLS_RE, and :112 reads `! ... \|\| return 0`; the ci_scope.sh and run_state.sh clauses are gone (5.10, #343) | 7.8 |
| the documentation() comment misstates tools-test scope (three headings) | live: the comment (:101 to :110) says documentation() is what no tool case reads, but `.claude/commands/` returns 0 while TOOLS_RE (:131) runs tools-test on it; the same words stand in tools/ci_scope.sh:6 to :9 | 7.9 to 7.11 |
| a docs/architecture.md-only change skips the tests | fixed already: `documentation` returns 1 for it (:114), the tools tests read it, and scope_case and tools_case of tools/tools_test.sh hold it | 7.12 |
| RECORDS_RE still names docs/backlog.md | fixed already: :99 holds `docs/backlog/.+\.md$` alone, and `records_case no docs/backlog.md` holds it | 7.13 |

The fixes, one group each of tools/tools_backlog_test.sh:

- RISKY_CONFIG (7.1). Both copies gain `submodule\..+\.update`, `submodule\.recurse`, and `trailer\..+\.(cmd|command)`, edited together; the case that holds the copies equal stays, and the group sets each key in a repository and expects the guard and the origin gate to refuse it.
- Formats (7.2). CONFIG_PATH_RE gains `.json`, `.ini`, `.conf`, `.cfg`, `.properties`, and `(^|/)\.env(\.[^/]*)?$`, so an unquoted credential in one is refused as in a YAML file; the comment above the secret patterns lists them.
- A missing file (7.3). `--diff` checks each FILE is a file before the read, as the text mode does, and exits 2 with the same message; the header's Exits line says so.
- A hostless scheme (7.4). The scheme form of URL_RE becomes `[a-z][a-z0-9+.-]*://[a-z0-9[/]`, a host character (a letter, a digit, or the bracket of an address literal) right after the slashes, or a third slash, so a file link with no host is still refused (the entry's token has a colon there); a token such as the sed substitution with colon delimiters passes, a scheme with a host is refused as before, and a form split where a line wraps is still joined, since the join row asks the same pattern of the whole. The comments of tools/rules.sh and tools/scan_text.sh say so.
- The shell comparison (7.5). The first form of BARE_ASSIGN_RE asks the secret word's name not to follow a dollar sign or a brace: `(^|[^$A-Za-z0-9_{])[A-Za-z0-9_-]*` before the word, so `"$token" = expected_value` passes and `token = expected_value` and `export MY_TOKEN=expected_value` are refused as before.
- One log read (7.6). The second, identical `if [ -n "$range" ]` block of tools/scan_text.sh goes, so the scanner holds one `git log -p` and the content gate and pr_scan.sh, which both call it, hold none.
- One pattern each (7.7). tools/rules.sh holds `BRANCH_RE` and `TRAILER`; tools/gates.sh, tools/open_pr.sh (which sources rules.sh beside it), and tools/workflow.sh (in `message` and `preflight`) use them, and tools/scan_text.sh takes ADDRESS from TRAILER; tools/workflow_guard.sh keeps its TRAILER and its branch pattern, a hook running alone from main, held equal to rules.sh by the cases of the trailer-copies and open-pr-branch-types groups, which now read rules.sh for the one definition.
- The header and the tests (7.8). The header names `documentation`, `RECORDS_RE`, and `TOOLS_RE`, and `documentation` is written with `if` tests, no `! cmd || return`.
- The comments (7.9). The comment of `documentation` says it decides the compile, test, and bench stages, and that `.claude/commands/`, CLAUDE.md, and the tools tests' other inputs are read by make tools-test, decided by TOOLS_RE alone; tools/ci_scope.sh's header says the same.

The closures name their searches: 7.12 runs `documentation docs/architecture.md` (status 1, so not documentation), 7.13 searches rules.sh for the backlog alternative and the retired file. The duplicates are 7.10 and 7.11, whose defect, one wrong comment, is fixed once in 7.9.

## The spec preview, the test runner, and the warnings wrapper (sprint task 6, tasks 8.1 to 8.9)

tools/spec_validate.sh is 60 lines at the base, tools/run_tests.sh 50, tools/spinel_warnings.sh 50, all as at planning except that the security sprint (#360) added the symbolic-link refusal (:37) and the OPENSPEC_CMD marker (:27 to :34) to the first. Each of the 9 entries is read against them:

| Entry | Now | Task |
| --- | --- | --- |
| the spec preview of a failed change is deleted by the next change's (with its two raised-again lines) | live: `rm -rf "$preview"` (:46) runs for every active change, so with two active changes the first failed preview is gone, and the message names the directory of the wrong change | 8.1 |
| spec_validate removes a failed preview; deletes the failed preview it promises to keep; each active change's iteration runs rm -rf; correctness of the report (with its merged heading) | the same defect four more times | 8.6 to 8.9 |
| the preview copies symbolic links under openspec/ | fixed already: `find openspec -type l` (:37) refuses before the copy (:48), held by the rows of tools/tools_test.sh:1268 to :1274 | 8.5 |
| spec_validate hard-codes the OpenSpec version | live: the literal at :26 is a fourth copy of the Makefile's OPENSPEC_PACKAGE, held equal only by the `one_pin` row of tools/tools_test.sh:1296; its OPENSPEC_CMD part stays the security sprint's lane-guard-lows-c, which keeps the marker | 8.2 |
| runner=$1 under set -u fails with the shell's message | live: tools/run_tests.sh:18 | 8.3 |
| the wrapper's temporary file has no trap | live: tools/spinel_warnings.sh:44 and :49 remove it only when the wrapper runs to its end | 8.4 |

The fixes, one group each of tools/tools_backlog_test.sh:

- A kept preview (8.1). Each change is previewed in `build/spec-preview/NAME`, and build/spec-preview is emptied once before the first, so every failed preview of the run is kept and the message names the directory of the change it reports. The entries' other fix, stopping at the first failure, would hide the later changes' failures. The header says one directory per change.
- One pin (8.2). The script reads the package from the `OPENSPEC_PACKAGE :=` line of the Makefile in the directory it runs from (the top of the work tree, as its usage says) and refuses with a word when that line is missing, so the literal goes; the entry's alternative, passing OPENSPEC_CMD from the target, would widen the variable the security sprint narrowed. The `pins` function of tools/tools_test.sh counts three copies, and the stub run gets a Makefile.
- The runner's usage (8.3). With no argument the script prints `usage: sh tools/run_tests.sh RUNNER [test/NAME.rb ...]` to standard error and exits 1, before `set -u` can speak.
- The temporary file (8.4). The wrapper removes its file in an EXIT trap, and INT and TERM exit through it with 130 and 143, since a trap on a signal alone would let the script run on.

The closure names its search: 8.5 runs the script over a tree holding a symbolic link and takes its refusal (exit 1) as the answer. The four duplicates (8.6 to 8.9) name 8.1.

## The docs lint (sprint task 7, tasks 9.1 to 9.14)

tools/docs_lint.sh is 393 lines at the base (301 at planning, the README sprint (#361) having added the paragraph, mermaid, and refs checks and the lane queues' own budgets). Its header (:1 to :46) lists each check, BUDGETS is at :58, the queue budgets at :68 and :69, own_change at :203, own_items at :211, check_paths at :218, own_lane at :292, check_queue at :323, and check_lane at :352; the cases are tools/tools_test.sh:974 to :1155. Each of the 14 entries is read against them:

| Entry | Now | Task |
| --- | --- | --- |
| the budget comment has a sentence with no subject | live: the comment above the queue budgets (:62 to :67) reads "Each lane queue's own budget, what the planner rewrites and every agent may read", the budget no longer bounding anything in the sentence | 9.1 |
| the architecture and the queue sit at their byte budgets | fixed already: docs/architecture.md is 28,886 of 30,000 bytes, the contributor 6,852 of 8,192, the queues 5,612 of 6,976 and 5,675 of 10,993 | 9.8 |
| the backlog has no byte budget | gone: docs/backlog.md is replaced by docs/backlog/, one file per source file | 9.9 |
| the header gives the old sprint size (1 to 5) | gone: the header says nothing of 1 to 5 | 9.10 |
| the contributor budget is enforced twice | gone: tools/tools_test.sh holds no 7000 limit and no grep of BUDGETS; the agents' 8192 stands in BUDGETS, tools/workflow_test.sh:278 and :1154 asking each agent file for its own fit | 9.11 |
| docs-lint scans the sprint section twice | live: check_lane reads the section in the awk of :364 and again in the awk of the marker (:370) | 9.2 |
| docs-lint counts beyond-the-sprint items in the sprint cap | gone: the mark went with run_state.sh (#343), no queue, tool, or workflow text names it | 9.12 |
| the path check fails a delivery that removes a file its own queue entry names | fixed already: own_items (:211) skips the path of the checked change's own queue item, held by the rows at tools/tools_test.sh:1143 to :1146 | 9.13 |
| the own queue item skip needs a symbolic branch | live: own_change (:203) reads only a symbolic branch, and its comment says nothing of a detached head | 9.3 |
| the backlog-lane sprint size entry repeats the drift entry | gone: both lines were in docs/backlog.md | 9.7 |
| the header says the backlog lane Sprint holds 0 (to 2); docs_lint and the map say 0 to 2; the drift entry | live, one defect three times: the header (:34 to :36) says 0 to 2 in the backlog lane while check_queue passes a share of 3 to both lanes (:333); docs/codebase-map.md says nothing of the size, so only the header is wrong | 9.4 to 9.6 |
| a plan's queue cut that greens a red main docs-lint | gone: plan-apply and the one QUEUE_BUDGET went with the v1 removal (#343) and the lane budgets | 9.14 |

The fixes, one group each of tools/tools_backlog_test.sh:

- The budget comment (9.1). It reads "Each lane queue's own budget bounds what the planner rewrites and every agent may read at a start", so the sentence has its subject and its verb.
- One section read (9.2). A `sprint_section FILE` function prints the lines of the sprint section, up to the next "## " heading; check_lane takes its items (the lines that start with a number and a period) and its exception lines from it, so the section is scanned once. The group runs a lane queue holding a sprint, with and without an exception line, as a regression.
- The detached head (9.3). The comment of own_change says a detached head, as CI's merge ref, names no change and so skips no queue item; the entry's other fix, a fallback to the head ref of the pull request, would let a pull request branch name its way past the path check, so it is not made.
- The lanes' size (9.4). The header says the items under a "## Sprint" heading are 0 to 3 in each lane, as check_queue passes, the two lanes' shares being 3 and 3. The duplicates (9.5, 9.6) name 9.4.

The closures name their searches: 9.7 and 9.9 test for docs/backlog.md, 9.8 compares the sizes with the budgets, 9.10 searches the header for 1 to 5, 9.11 searches tools/tools_test.sh for 7000, 9.12 searches for the mark, 9.13 runs the lint over a tree whose one document names a missing path on its own queue item and takes a pass (no FAIL paths line) as the answer, and 9.14 searches for plan-apply and the one budget.

## The metrics and the analysis budget (sprint task 8, tasks 10.1 to 10.14)

tools/metrics.sh is 135 lines at the base, unchanged by the v1 removal (#343): DEFAULT_SCENARIOS is at :34, measure at :45 (its field reads at :74 and :76, its bench calls at :64 and :68), compare at :95 and its awk walk over the current names at :104 to :123. tools/analysis_budget.sh is 98 lines (the entry cites :202 past its end): check is at :53 and its rounds comparison at :67. The cases are tools/tools_test.sh:325 to :366. Every entry is live, so this task closes none as gone; the 14 entries are read against these lines:

| Entry | Now | Task |
| --- | --- | --- |
| compare passes a strict metric missing from the run (and eight more headings: a base key, a base name never measured, the sprint-24, -26, -28, -30, and -32 sweeps) | live, one defect nine times: the awk walks only the current file (:105 to :123), so a base allocs.* or rounds.* name the run lacks passes, against the usage (:18 to :19) | 10.1; 10.7 to 10.13 name it |
| compare ignores a missing figure | live, two defects: its compare half is 10.1, and measure's `set -- $(...)` (:74, :76) expands a "?" field against the files of the directory | 10.3 |
| ignores a failed field read | live: a failed `analysis_budget.sh --fields` leaves `set --` empty, "$2" stops on set -u with no message and the temporary file stays | 10.2 |
| Tools pass what their usage says fails (sprint-18) | live in its metrics.sh clause only: has() is fixed (4.42), run_state.sh is gone (#343), the spec preview is 8.1, the push path's second call is 5.3 | 10.14, a duplicate of 10.1 |
| float, finder, and palette allocations | live: DEFAULT_SCENARIOS holds none of the three, the budgets of make bench-budget (PICKER_BUDGETS) letting each grow about 60 percent | 10.4 |
| allocs.grep measured 685.3 once | live: measure runs the grep scenario once; a load-dependent count cannot be reproduced without a Spinel build here, so the entry's second fix is made | 10.5 |
| analysis_budget.sh rounds comparison inside an if | live at :67: `[ "$rounds" -gt "$max_rounds" ]` errors on a non-number, which an if reads as false | 10.6 |

The fixes, one group each of tools/tools_backlog_test.sh:

- Compare (10.1). The awk marks each name of the current file it reads and, in END, prints a FAIL line "not measured" for each allocs.* or rounds.* name of the base never seen, and fails; a current value that is empty counts as "?", as an empty base value does. A time name of the base the run lacks stays silent. The group compares a base holding a name the current file lacks, and an empty value, taking exit 1, and one holding only a lacking us.* name, taking a pass.
- The field read (10.2, 10.3). measure reads each report into a variable with `|| die`, and the two fields come out of it by parameter expansion, so nothing expands against the directory; the brace group's temporary file is removed when a read dies, through the same die path that exits. The group copies metrics.sh beside a stub analysis_budget.sh that fails, and another that prints "? ?" in a directory holding a file named x.
- The pickers (10.4). lh-float, finder, and palette run in one bench call at 20 and 120 keys, as the `--budgets` call of make bench-budget runs them; the grep scenario keeps its own call. The group runs measure with the fake bench and takes allocs.lh-float, allocs.finder, and allocs.palette at 20.120.
- The grep runs (10.5). The grep call runs GREP_RUNS times (3) and the awk keeps the line whose allocs= field is the smallest, so a count that varies with load reads its floor. The group's fake bench counts its calls and prints a larger count on the first.
- The rounds (10.6). check refuses a rounds value that is not made of digits, as a report with no value: it prints the report and returns 1. The group runs --check over a report with `rounds=x`.

The duplicates (10.7 to 10.14) name 10.1.

## The generators (sprint task 9, tasks 11.1 to 11.9)

tools/new.sh is 486 lines at the base (439 at planning): fill is at :135 (its comment at :134), use_case at :145, action at :181, ex_command at :237, test_program at :295, plugin at :373; the placeholders it writes are at :163, :205, :221, :231, :261, :280, :289, :323, :400, :417, :453, and :460. tools/spinel/gen_respond_to_tables.rb is 317 lines: generate is at :126, the family loop at :153 to :160, rows_of at :205, family_names at :232, check at :250. The cases are tools/tools_test.sh:1157 onward and tools/spinel_pin_test.sh. Every entry is live, so this task closes none as gone; the 9 entries are read against these lines:

| Entry | Now | Task |
| --- | --- | --- |
| Nothing compiles the generators' output on every check | live: no stage compiles what the five generators write; the second clause (the header generator is never compiled) is 11.2 | 11.1 |
| The generated action description passes the length check | live: :221 writes "TODO: short description", 23 characters | 11.4, a duplicate of 11.3 |
| tools/new.sh:280 generated TODO description placeholder passes the description check | live: :221 and :280 write it, and test/use_cases_actions.rb:225 and :240 accept it | 11.5, a duplicate of 11.3 |
| tools/new.sh:275 hand-reflowed template comment | live at :274 to :277: the third line, "handler that runs a use case takes it as a", is short before a wrapped remainder | 11.6 |
| A placeholder comment in the generator matches the bare assignment pattern | live: the content scan reports tools/new.sh:134, "# fill TOKEN=VALUE...:", because the shell file is a configuration file to it | 11.7 |
| Generator TODO placeholders can reach a merge | live: the generators write "TODO: " into docs/actions.md, docs/compatibility.md, docs/codebase-map.md, and Ruby, and no check refuses one | 11.3 |
| gen_respond_to_tables.rb repeats work and types its rows loosely | live: three ifs at :154 to :156 map array names to arrays, a second uniq at :159 follows family_names' own (:238), and rows_of, family_names, and check type their rows Array[untyped] (:204, :231, :249) | 11.9 and 11.8 |
| gen_respond_to_tables types Row arrays as untyped | live at :204, :231, :249, where the entry cites :114, :141, :159 | 11.8 |
| Nothing checks the vendored Spinel header against its generator | live: the header is regenerated only by make spinel-header at a bump | 11.2 |

The fixes, one group each of tools/tools_backlog_test.sh:

- The compile (11.1). tools/generators_check.sh [ROOT] copies the tree (without .git, tmp, and build) to a temporary directory, runs the five generators there (NEW_ROOT, one name each, probe_use_case, probe_action, probe, probe_test, probe_plugin), then runs `$MAKE gen-config`, `lint`, `test-build`, and `test-run` in the copy with PREFIX naming the toolchain of ROOT, as the entry's fix outline says, each failure named and exiting 1, and removes the copy. The Makefile gets the target generators-check and CHECK_STAGES the stage of that name, after test-run; it stays out of FAST_STAGES, whose list the workflow, its tests, and its stages command hold, so a push runs it with make check and CI runs it as a step after the tests, which is how the entry asks for it to run on every check. The copy runs the editor binary of ROOT for the smoke test (CARAT_BIN, build/dev/carat read from ROOT when relative), and docs/conventions.md and docs/codebase-map.md name the target and the script. The group runs the script over a kit of the files the generators write with a stub MAKE that logs where it ran and what it saw: the generated files present, the four targets in order, a failing target failing the script, the kit untouched, the copy removed.
- The header (11.2). After the generators, the script compiles tools/spinel/gen_respond_to_tables.rb with `spinel FILE -o BINARY`, and when SPINEL_SRC is a checkout at SPINEL_REF (the state make toolchain leaves, not CI's restored toolchain) runs the binary on it and fails when the output differs from tools/spinel/spinel_rt_responds_generated.h, naming make spinel-header; with no such checkout it says so and passes that part. The group puts a stub spinel on the PATH that writes a binary printing a fixed header, over a SPINEL_SRC that is a git repository: equal output passes, a changed header fails, a checkout at another commit is skipped.
- The placeholders (11.3 to 11.5). tools/docs_lint.sh gains the check `placeholders`: no line of docs/actions.md, docs/compatibility.md, or docs/codebase-map.md, and no line of a file under carat/ or config/, holds "TODO: ", and no comment line of a file under test/ holds it (test/plugins_ruby.rb keeps one inside a string). That refuses the description a registration still holds, which is what the two description entries ask the Ruby tests to reject; test/use_cases_actions.rb is left as it is, since its checks run only in a Spinel build and the lint fails the delivery before one. The group runs the lint over a tree holding each placeholder in turn and takes the file and line in the FAIL line.
- The comment (11.6). The register comment of the ex command template is rewrapped to the width of its neighbors, a line broken only where the next word would pass the 72th column, and the group generates an ex command and checks that no line of the comment is shorter than the next word allows.
- The fill comment (11.7). The comment reads "fill NAME=VALUE...", and the group runs tools/scan_text.sh over tools/new.sh and takes a pass.
- The rows (11.8, 11.9). The rows are `Array[Row]` in the three signatures; the family loop reads the arrays from one hash built before it, `{"uni" => uni, "enumm" => enumm, "numm" => numm}`, and the second uniq goes. No Ruby runs here, so the group reads the file for the signatures, the hash, and the single uniq; the output being the same is what 11.2's check proves in a Spinel build. docs/spinel-notes.md says Array[T] pins only with builtin element types, so Spinel keeps reading the rows as before; the signatures are the entries' documentation and a wrong row's type the analysis may use later.

## The tools test (sprint task 10, tasks 12.1 to 12.19 and 13.1 to 13.33)

tools/tools_test.sh is 2,149 lines at this start (1,878 at the trim-guard-rename-workflow change (915da83, #344), plus the cases of this change's groups at its end, :2070 on); its sections are :81 (ci_scope.sh), :325 (metrics.sh), :368 (open_pr.sh), :513 (agent_guard.sh), :974 (docs_lint.sh), :1157 (new.sh), :1237 (spec_validate.sh), :1303 (gates.sh), :1425 (scan_text.sh), :1488 (make toolchain, pr_scan.sh), and :1872 (bench/run.sh). The whole file takes about two and a half minutes, so a group that must see a case fail against the code it guards cannot run the file; it runs a slice, the prelude of the file (its helpers, to the first banner) and the lines of one section, in a copy of the tree (`slice_run` of tools/tools_backlog_test.sh), once on the checkout and once on a copy whose tool carries the defect the case guards (a sed of the copy), and takes the case's name as an `ok` line in the first and a `FAIL` line in the second. A task that only rewords, renames, or drops lines of the test reads the lines (the entry's own fix is the text). The 46 entries are read against the file as it stands, 17 live in whole or in part (19 tasks, 12.12 a duplicate), the rest closed as gone:

| Entry | Now | Task |
| --- | --- | --- |
| The queue budget test writes its filler twice | gone: the case pads with `pad` (:1035), one awk | 13.1 |
| The workflow's verdict parsing has no test case | gone: checkVerdict and RERUN_WORDS went with the v1 removal (2573b13, #343) | 13.2 |
| The backup's kept base and a failed backup deletion have no case | gone: branch_base and drop_backup went with it | 13.3 |
| A tools test case repeats the spent-over case | gone: the run budgets went with it | 13.4 |
| tools_test cases grep the workflow source instead of testing behavior | gone: no case reads deliver-change.js or periodic-review.js | 13.5 |
| The tools test's wait for the runner's stage fails silently | gone: stage.slow and the runner went with it | 13.6 |
| A tools test rebuilds the forged .git file by a round trip | live: :749 to :751, a printf of the base's gitdir line into .gitfile, a rm of .git, and a mv | 12.6 |
| Tooling header, refspec, and compare message drift | three clauses: the header's tool-call caps and js cases are gone (13.8); the refspec is live, a literal at tools/gates.sh:128 and DEFAULT_FETCH at tools/agent_guard.sh:124 (12.18); the compare message is live, tools/metrics.sh:170 says only "grew" (12.19) | 13.8, 12.18, 12.19 |
| The tools test leaves the MODIFIED scenario and archived attestation paths untested | live: spec_file (:1606) has no MODIFIED section, and no case puts a stays line in an archived proposal (gates.sh:271 reads openspec/changes/archive too) | 12.9 |
| Leftovers of the commit hooks in the tools tests and the map | four clauses: the pr_scan case (:1547) runs the scanner beside pr_scan.sh, so its name says more than it proves (12.16); review-due is gone (13.9); the fakespinel and tooled setup (:1493 to :1510) is live (12.17); the map no longer names core.hooksPath (13.10) | 12.16, 12.17, 13.9, 13.10 |
| delivery-speed quality advisory at tools/tools_test.sh:1992 | live: :1747 and :1750 copy body.md through a sed that changes nothing (:1753 changes it, and stays) | 12.15 |
| pr-on-push quality advisory at tools/tools_test.sh:558 | two clauses live, one gone: tools/open_pr.sh refuses two new pr.md files (:124) and a title with forbidden text (:68) and no case says so (12.5); WAIT_STEP went with #344 (13.7) | 12.5, 13.7 |
| ci_scope.sh fallbacks have no tools test | live: ci_scope.sh:127, :139, and :146 to :147 are held by no named case | 12.1 |
| records-once quality advisory at tools/tools_test.sh:1564 | live at :970, one sh -c line holding two greps, a sed, and a printf | 12.11 |
| Drop the duplicated contributor size test | gone: no case reads the contributor's size | 13.11 |
| Exercise the head tree and check-run filters | live: err_scope (:251) is run with pulls and with every query only | 12.2 |
| Make each ci_scope expectation stand alone | live: well_formed (:257) reads the file err_scope left, at :260 to :265 | 12.3 |
| Drop the extra blank line in tools/tools_test.sh:188 | live, moved: two blank lines at :279 and :280, before the green_pr comment | 12.4 |
| Define merge_hook once in the guard hook tests | gone: the merge hook went with #344 | 13.12 |
| Stop hardcoding the hook count in the main-resolution check | live: :787 expects "3 1" | 12.7 |
| Check the hook runs before the empty TMPDIR assertion | live: :851 and :852 discard their status and output before :853 | 12.8 |
| the wrapper status case never sees a failing status | live: :1869, the stub spinel always exits 0 | 12.14 |
| The docs-lint line-start marker case does not prove the line-start rule | live: :1093 rewrites the marker to "An exception" | 12.13 |
| Static grep counts in tools_test prove text, not behavior | gone: no case counts args or agentType | 13.13 |
| Records-only case labels ci_scope under RECORDS_RE | live at :970, one defect with 12.11, whose rewrite names ci_scope by its call | 12.12, a duplicate of 12.11 |
| Scout tools_test cases grep the workflow source text | gone with the scout | 13.14 |
| Pack-currency tools_test cases match prose by regex | gone with the scout | 13.15 |
| Sprint-8 tools_test cases grep scout and workflow prose | gone with the scout and the v1 workflow | 13.16 |
| No plan-needed case heads the feature lane | gone: plan-needed went with the v1 removal | 13.17 |
| Lane and merge-main refusals have no tools-test case | gone: run_state.sh went with it | 13.18 |
| The not-due parseDue case uses review-due's old text | gone | 13.19 |
| the unstamped forged late-finding note | gone: the run state's notes | 13.20 |
| tools_test pins whole prose sentences | gone: no case greps a sentence of planner.md or CLAUDE.md | 13.21 |
| A lost runner's stage jobs keep running | gone: check_lost and the sleep | 13.22 |
| The sprint and parallel-check tests grep source lines | gone: the sprint and parallel-check runs | 13.23 |
| The planted-object case pins fsck's exact exit status | gone: the cases (:842 to :846) expect the guard's status 2 and its refusal text | 13.24 |
| The unpinned-git case proves the add | gone: no such case | 13.25 |
| No case for a merged sha git cannot resolve | gone: the merge phase | 13.26 |
| No case refuses a carried review | gone: moved and the carried review | 13.27 |
| No case pins the eight-character boundary of the bare assignment check | live: rules.sh:55 reads {7,} after one character, and the scan_text cases (:1470 to :1471) use values of 14 and 16 characters | 12.10 |
| Fix-in-place round test checks only a hand-built state | gone | 13.28 |
| 'workflow: a blocking round never settles' repeats other settle cases | gone | 13.29 |
| Quality handler note test only greps the literal text | gone | 13.30 |
| firstPassMiss cases duplicate each other | gone | 13.31 |
| Sprint-row fixtures still write docs/backlog.md | gone: no fixture writes it | 13.32 |
| The check round's carry has no end-to-end workflow test | gone | 13.33 |

The fixes, one group each of tools/tools_backlog_test.sh (slice sections are named by their banner or opening comment):

- The scope fallbacks (12.1). Three cases in the ci_scope section, each asserting the reason: a pull request with no PR names "no pull request was named"; a green head the repository lacks and no origin can fetch names "could not be fetched"; a head with eleven earlier heads whose only green one is the eleventh back takes "no earlier head of the pull request passed". The group's copy of ci_scope.sh drops the PR check, then the fetch fallback, then raises GREEN_LOOKUPS to 100, and each copy fails its case.
- The filters (12.2). `err_scope tree.sha` and `err_scope check-runs`, each expecting the one line "run=true: ..." with nothing else printed. The copies read an unknown head tree as equal and an unknown check count as passed, and fail them.
- Standing alone (12.3). `scope_wellformed PATTERN` runs err_scope and then well_formed in one function, and each expectation calls it. The group deletes every expectation that runs err_scope bare from a copy of the file and takes the well-formed cases still passing.
- The blank line (12.4). No two blank lines in a row stay in tools/tools_test.sh; the group reads the file.
- The open_pr refusals (12.5). A branch of origin holding two new pr.md files takes "holds more than one new pr.md"; a title holding a link takes "the title holds forbidden text". The copies change the count test to at least one and the scan's refusal to a pass.
- The forged .git (12.6). The case copies the base's .git file with one cp; the group reads the case for the cp and no .gitfile.
- The hook count (12.7). The case asserts one unique prefix and as many lines as there are command: lines under .claude/agents; the group adds an agent file to a copy and takes the case still passing (the old "3 1" fails).
- The TMPDIR runs (12.8). The two runs are expectations of status 0 and 2; the copy's planner hook line fails at mktemp and the case fails, where the old one passed.
- The spec cases (12.9). spec_file gains a MODIFIED section and a scenario that a test must name; one case attests the stays lines in openspec/changes/archive/DATE-c/proposal.md. The copies of gates.sh read only ADDED sections and only the live proposal path, each failing its case.
- The boundary (12.10). In config/app.yml a value of seven characters passes and one of eight is refused, the lines assembled from pieces so this file passes its own content gate. The copies of rules.sh read {6,} and {8,}.
- The records (12.11, 12.12). One expectation lists, with grep -l, the files of tools/ holding the literal list beside RECORDS_RE's name, and expects tools/rules.sh alone (this file and the backlog test excluded); another expects ci_scope.sh to call documentation. The copies add the literal list to another tool and remove the call.
- The marker (12.13). The marker sits mid-line ("Note: The user-approved exception (Guide): ...") and the lint takes the failure; the copy of docs_lint.sh matches the marker anywhere.
- The wrapper (12.14). The stub spinel exits with STUB_STATUS (default 0) and prints the timing lines of a report when SP_TIMING is set, so dev-build can pass; a case expects the wrapper to exit with 3 when STUB_STATUS is 3, and dev-build and diagnose-one pass without a warning. The copy of spinel_warnings.sh exits 0.
- The copies (12.15). The two substitutions become cp; the group reads the file.
- The pr_scan name (12.16). The case reads "pr_scan: reads the scanner beside itself, never the checkout's"; the group reads the file.
- The toolchain case (12.17). The fakespinel and tooled lines and the case after them go; the case of the Makefile's lacking hooks stays; the group reads the file.
- The refspec (12.18). tools/rules.sh holds DEFAULT_FETCH, which tools/gates.sh uses in its comparison; the guard's copy stays, and the group's case compares the two lines as the risky-config case does.
- The compare message (12.19). The final line of compare reads "metrics: allocations or analysis rounds grew or were not measured; see the FAIL lines". The group runs the slice of the metrics and ci_scope sections, whose two new cases take the line after a figure that grew and after one not measured; the copy of metrics.sh says only "grew".
- The count_in shadow (12.20). The file counter that the groups of 12.6 and 12.15 to 12.18 use takes the name file_count, since the second definition of count_in replaced the gates-output counter of the fail-count group; the group counts one definition and runs fail-count.

The closures name their searches in tasks.md.

## The review of round 1.1 (tasks 14.1 to 14.7)

The seven findings of the first review round, each one group of tools/tools_backlog_test.sh and a case in tools/tools_test.sh:

- The origin url (14.1). The gate reads the url as the guard does, with its lines joined (git config ... | tr -d of the line breaks), so a url holding a line break is judged whole; a case sets remote.origin.url to a two-line value whose second line looks hosted and expects the refusal.
- The URL host (14.2). URL_RE refuses a host starting with a space, a colon, or a bar only, not by the characters a host may hold, so a scheme and two slashes followed by an at sign, a percent sign, an underscore, a dash, or a dot are hits, and the sed substitutions with colon or bar delimiters still pass; this replaces the host-character form of 7.4.
- The flow mapping (14.3). BARE_ASSIGN_RE reads a name after a brace unless the brace follows a dollar sign, so "x: {token: VALUE}" in a YAML file is a hit and "${token}" is not.
- The scanner header (14.4). The two long header lines of tools/scan_text.sh are rewrapped, the Exits line with its continuation inside the sed range that usage() prints.
- The gates header (14.5). The docs entry of the header of tools/gates.sh and the comment above field() in tools/agent_guard.sh are rewrapped.
- The check help (14.6). The help line of make check lists generators-check after test-run, the order of CHECK_STAGES.
- The package pin (14.7). tools/spec_validate.sh refuses a package holding a character beyond letters, digits, and @ / . -, and a version holding anything beyond digits and dots, so no word of the Makefile's value becomes an npx argument.

## The review of round 1.2 (tasks 15.1 and 15.2)

- The empty userinfo with a password colon (15.1). The host class of URL_RE keeps its colon and bar exclusion, so a sed substitution with those delimiters is no link, and URL_RE gains an alternative of a scheme, two slashes, a colon, any characters but a slash or a blank, and an at sign, so a scheme followed by an empty user, a password, and an at sign is a hit.
- The wrap limit (15.2). The helpers long_in and long_before of tools/tools_backlog_test.sh hold 76 columns, the wrap of tasks 14.4 and 14.5; the lines past 76 in the header of tools/scan_text.sh (the Usage line gets a continuation line, inside the range usage() prints), the header of tools/gates.sh, and the comment above SKILLS in tools/agent_guard.sh are rewrapped.

## The review of round 1.3 (tasks 16.1 and 16.2)

- The default group list (16.1). The groups= default of tools/tools_backlog_test.sh and the groups line of its header gain the eight names of the review rounds 1.1 and 1.2 (url-userinfo, url-userinfo-colon, bare-assign-flow, scan-header-wrap, gates-header-wrap, check-help-stage, spec-package-words, header-wrap-76), in the dispatcher's order, plus the new default-groups. The default-groups group reads the case labels of the dispatcher and names each one the default list or the header lacks, so a group added later without its place in both lists fails.
- The GREP_RUNS value (16.2). tools/metrics.sh refuses a GREP_RUNS that is not digits with die(), before the first benchmark run, as tools/analysis_budget.sh refuses a rounds value that is not a number; the file is not written.

## The review of round 1.4 (tasks 17.1 and 17.2)

- The one-line attribution object (17.1). A sed range does not test its end on the line that starts it, so gate_attribution reads the object's own span instead: when the opening line also holds a closing brace the object is on one line and the gate fails with a message saying the object must span lines, rather than reading on to the next closing brace. A new case in the attribution-block family covers the one-line form.
- The zero count (17.2). tools/metrics.sh refuses a GREP_RUNS of zero as it refuses a word, with the same die() before the first run: the case pattern also matches a value of zeros only, so the grep scenario is never silently left unmeasured.

## The review of round 1.5 (task 18.1)

- The first origin url (18.1). gate_origin reads the address with git remote get-url origin, as the agent guard's local_origin does, instead of config --get, which returns the last of two remote.origin.url values while git and ls-remote use the first. The address the hosted test judges is then the one ls-remote asks. A new origin-url-first group covers a local first url with a hosted second one.

## The review of round 1.6 (tasks 19.1 to 19.3)

- The reported directory (19.1). Claude Code keeps the shell's directory between calls, so a call may start in a worktree after an earlier call's cd; the guard now sets the away flag of 2.4 as soon as the reported directory is set and is neither the project nor its real path, so a relative write target is refused the way it is after a cd in the same call, and so is one from tmp/.spinel, where the git check lets an agent start. Absolute targets and git -C and make -C stay admitted.
- The submodule's core.worktree (19.2). git submodule add writes core.worktree into the module's configuration, pointing back at the checkout inside the project. The modules scan of the guard and of the origin gate therefore reads core.worktree apart from the other keys: it is admitted when it resolves, from the module's directory, to a place inside the project, and refused when it points elsewhere or does not resolve. Every other RISKY_CONFIG key is refused there as before.
- The wrap (19.3). The comment lines of tools/rules.sh and tools/generators_check.sh are rewrapped to 76 columns, the usage range of tools/generators_check.sh on two lines; a new group keeps both files wrapped.

## The review of round 1.7 (tasks 20.1 to 20.3)

- The stray file (20.1). The empty test/editor_float_footer.rb.new is removed; no task names it and origin/main has none.
- The modes (20.2). tools/agent_guard.sh keeps its executable bit and tools/spec_validate.sh stays without one, as on origin/main; no task changes a mode, and every caller runs both through sh.
- The wrap (20.3). The comment lines this change adds to tools/gates.sh, tools/docs_lint.sh, tools/metrics.sh, and tools/spinel_warnings.sh are rewrapped at 76 columns; a new group reads the added lines against the merge base, so a long comment line that origin/main already holds is left alone.

## The review of round 2.1 (task 21.1)

- The scopes comment (21.1). The comment above group_commit_scopes in tools/readme_rewrite_test.sh now says that the tasks.md of each change the branch adds is read first and the branch's own change by name is the fallback; a new group reads that comment.
