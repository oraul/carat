# Design: triage the tools backlog

## Tests

Tools tasks name their own script's test, one group per task, written to fail before its fix: the new script tools/tools_backlog_test.sh holds the groups, and tools/tools_test.sh runs each group as a case, so the tools check holds it. A task that closes an entry whose code is gone names a search that finds nothing, and one that repeats another's defect is a `dup-of` of it. Tasks 4 to 12 are one line each until the start that reaches their sprint task splits them into their fixes and closures, each entry of the sprint file named in this design.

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
| the header names RECORDS_RE and the records test is a double negation | gone from this file: the header says "documentation in tools/rules.sh", and the test is `documentation()` in tools/rules.sh (:111), whose `! ... \|\| return 0` stays for task 7.1, which reads that file | 5.10 |

The fixes, one group each of tools/tools_backlog_test.sh:

- Paths (5.1). `set -f` stops glob expansion of every word, and a `first_code` function reads its list with `while IFS= read -r path` from a here-document, so a path holding a space or a glob character is judged whole; both loops call it. git does not quote a space, so the line-wise read loses nothing, and git still quotes a line break, a quote, a backslash, and a byte above 0x7f, which `documentation()` judges as code (fail-safe), as the case "a path with a line break runs" holds. The entries' alternative, `git diff -z`, cannot be read by a POSIX `read`. The red cases are a path `docs/a.md LICENSE`, whose two words are documentation and whose whole is not, and a path `docs/notes.m[d]`, which expanded to the documentation file docs/notes.md, each on the merge commit's diff and on the diff since a green head.
- Renames (5.2). Both diffs pass `--no-renames`, so a move lists the old path as deleted too, and a code file moved to a Markdown path lists the code path.
- One call (5.3). The push branch reads `.[0] // empty | "\(.head.sha) \(.number)"` once and splits it into two words, each checked by `hex` and `digits`; an answer that is not two words, an error body included, leaves both unknown, as before. The stub of tools/tools_test.sh answers the one call.
- spin_passed (5.4). One function holds the check-runs query and its `digits` check; the push branch and the green-head loop call it.
- The sha test (5.5). The loop uses `case "$sha" in ""|*[!0-9a-f]*) continue ;; esac`, the pattern of `hex` without a process per sha; the entry's other fix, a predicate form of the filters, would add a function for one caller.
- The defaults (5.6). `$PR` and `$HEAD_SHA` stand bare after the guard of :104, which returns for an empty one.
- The comments (5.7, 5.8). The answer comment is wrapped within 76 columns and names the run=, reason=, tools=, and compile= lines; the Environment comment is reflowed.

The closures name their searches: 5.9 searches the callers for a direct run of the script (none), 5.10 searches the file for the records pattern, the two records files, and the double negation (none).
