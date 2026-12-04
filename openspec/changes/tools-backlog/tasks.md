# Tasks

## 1. The guard's security entries (sprint task 1)

- [x] 1.1 Refuse an input redirection from /dev/tcp/ or /dev/udp/ [sprint 1] (test: sh tools/tools_backlog_test.sh redirect-read)
- [x] 1.2 Refuse a cp or mv cluster that holds t, T, or S, which names a target directory or a suffix [sprint 1] (test: sh tools/tools_backlog_test.sh cp-target)
- [x] 1.3 Refuse the bare openspec command, which resolves through PATH outside the pin [sprint 1] (test: sh tools/tools_backlog_test.sh openspec-pin)
- [x] 1.4 Refuse every call while a submodule's configuration or hooks under the common directory's modules folder run a command, in the guard and the origin gate [sprint 1] (test: sh tools/tools_backlog_test.sh modules)
- [x] 1.5 Refuse a git call whose hook working directory is neither the project nor a worktree tmp/.NAME [sprint 1] (test: sh tools/tools_backlog_test.sh hook-cwd)

## 2. The guard's lexer and forms (sprint task 1)

- [x] 2.1 Decode the JSON escapes \b and \f to ? as \u0008 and \u000c are [sprint 1] (test: sh tools/tools_backlog_test.sh json-escapes)
- [x] 2.2 Refuse an unquoted tilde right after = or : in an assignment-like word [sprint 1] (test: sh tools/tools_backlog_test.sh tilde)
- [x] 2.3 Skip the value word of uniq -f, -s, and -w [sprint 1] (test: sh tools/tools_backlog_test.sh uniq-value)
- [x] 2.4 Refuse a relative write target after a cd away from the project [sprint 1] (test: sh tools/tools_backlog_test.sh cd-relative)
- [x] 2.5 Say in the header's forms that printf takes no leading option [sprint 1] (test: sh tools/tools_backlog_test.sh printf-header)
- [x] 2.6 Name the write and the cause when a dangling .claude link refuses it [sprint 1] (test: sh tools/tools_backlog_test.sh dangling-link)
- [x] 2.7 Resolve the common git directory once for every worktree check of a call [sprint 1] (test: sh tools/tools_backlog_test.sh worktree-once)
- [x] 2.8 Refuse CRuby and its tools by name, naming the Spinel rule and make [sprint 1] (test: sh tools/tools_backlog_test.sh ruby-guard)
- [x] 2.9 Keep the squash trailer of tools/workflow_guard.sh equal to the gates' trailer with a case [sprint 1] (test: sh tools/tools_backlog_test.sh trailer-copies)
- [x] 2.10 Find the change of a branch named PREFIX-CHANGE by the one active change its name ends with, for the commit-scopes group of tools/guard_lows_test.sh [sprint 1] (test: sh tools/tools_backlog_test.sh change-lookup)

## 3. The guard's entries whose code is gone (sprint task 1)

- [x] 3.1 Close "The guard admits date with any argument": date_form admits read options only [sprint 1] (gone: grep -n -E '[|]date[|]|[|]date\)' tools/agent_guard.sh)
- [x] 3.2 Close "The guard reads the shown profile name from the environment": the close profile and shown went with #344 [sprint 1] (gone: grep -n -E '\$\{shown|shown=' tools/agent_guard.sh)
- [x] 3.3 Close "The close profile records a phase for any change and commit": the close profile and run_state.sh went with #343 and #344 [sprint 1] (gone: grep -n -E 'run_state|close\)' tools/agent_guard.sh)
- [x] 3.4 Close "The pinned fetch is matched on the joined arguments": the fetch case compares separate words now [sprint 1] (gone: grep -n -E 'MAIN_REFSPEC|--refmap' tools/agent_guard.sh)
- [x] 3.5 Close "The merger profile may set BASE before the merge gates": the merger profile went with #344 [sprint 1] (gone: grep -n -E 'MERGE_GATES|merge group|merge_gate' tools/agent_guard.sh)
- [x] 3.6 Close "The merge hook leaves the squash title and message unchecked": tools/workflow_guard.sh merge_call checks both [sprint 1] (gone: grep -n -E 'merge_tool|squash_message|commit_message' tools/agent_guard.sh)
- [x] 3.7 Close "pr-by-tag quality advisory at tools/agent_guard.sh:588": contributor:pr and run_state.sh went with #343 [sprint 1] (gone: grep -n -E 'contributor:pr|set CHANGE pr' tools/agent_guard.sh)
- [x] 3.8 Close "Contributor keeps a pull request number permission": run_state.sh went with #343 [sprint 1] (gone: test -e tools/run_state.sh)
- [x] 3.9 Close "moved writes the run state yet stays a read-profile verb for agents": moved went with #343 [sprint 1] (gone: grep -n -E 'drop_key|write_key|read:moved' tools/agent_guard.sh)
- [x] 3.10 Close "Two JSON string decoders in the guard": json_text went with the merge hook [sprint 1] (gone: grep -n 'json_text' tools/agent_guard.sh)
- [x] 3.11 Close "Two lookups of the archived pr.md": the guard's lookup went, and tools/workflow_guard.sh and tools/open_pr.sh both list the archive with ls-tree -r [sprint 1] (gone: grep -n -E 'openspec/changes/archive|ls-tree -r' tools/agent_guard.sh)
- [x] 3.12 Close "The squash-merge hook leaves the commit title unchecked" as a duplicate of 3.6 [sprint 1] (dup-of: 3.6)
- [x] 3.13 Close "The planner's guard refuses backlog-pick, which its sprint mode runs": backlog-pick went with #343 [sprint 1] (gone: grep -n 'backlog-pick' tools/agent_guard.sh)
- [x] 3.14 Close "The merger profile can run a lane worktree's copies of run_state.sh and ci_wait.sh": the merger profile and the lanes went [sprint 1] (gone: grep -n -E 'ci_wait|cd_worktree' tools/agent_guard.sh)
- [x] 3.15 Close "The runner profile records any phase or review": the runner profile went with #344 [sprint 1] (gone: grep -n -E 'runner:|ci-stages' tools/agent_guard.sh)
- [x] 3.16 Close "runner:note repeats read:note's refusal": both profiles went [sprint 1] (gone: grep -n -E 'read:note|runner:note|data_at' tools/agent_guard.sh)
- [x] 3.17 Close "base-figures save is allowed to every read-profile agent": base-figures went with #343 [sprint 1] (gone: grep -n 'base-figures' tools/agent_guard.sh)
- [x] 3.18 Close "the runner profile admits run_state.sh review and phase" at :707 as a duplicate of 3.15 [sprint 1] (dup-of: 3.15)
- [x] 3.19 Close "and 100 the profile header lines run past the": no header line is over 76 columns, which the review-header-width group holds [sprint 1] (gone: awk 'NR <= 92 && length > 76 { found = 1 } END { exit !found }' tools/agent_guard.sh)
- [x] 3.20 Close "merger:lane-close reads pushed from the run state with sed": lane-close went with #343 [sprint 1] (gone: grep -n -E 'lane-close|pushed' tools/agent_guard.sh)
- [x] 3.21 Close "The merge hook does not check the pull request number or the commit title" as a duplicate of 3.6 [sprint 1] (dup-of: 3.6)

## 4. The gates (sprint task 2)

- [ ] 4.1 Triage the 49 entries of tools/gates.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 2] (test: sh tools/tools_backlog_test.sh gates)

## 5. The CI scope (sprint task 3)

- [ ] 5.1 Triage the 24 entries of tools/ci_scope.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 3] (test: sh tools/tools_backlog_test.sh ci-scope)

## 6. The pull request tool (sprint task 4)

- [ ] 6.1 Triage the 24 entries of tools/open_pr.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 4] (test: sh tools/tools_backlog_test.sh open-pr)

## 7. The rules and the two scanners (sprint task 5)

- [ ] 7.1 Triage the entries of tools/rules.sh, tools/scan_text.sh, and tools/pr_scan.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 5] (test: sh tools/tools_backlog_test.sh rules)

## 8. The spec preview, the test runner, and the warnings wrapper (sprint task 6)

- [ ] 8.1 Triage the entries of tools/spec_validate.sh, tools/run_tests.sh, and tools/spinel_warnings.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 6] (test: sh tools/tools_backlog_test.sh spec-preview)

## 9. The docs lint (sprint task 7)

- [ ] 9.1 Triage the 14 entries of tools/docs_lint.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 7] (test: sh tools/tools_backlog_test.sh docs-lint)

## 10. The metrics and the analysis budget (sprint task 8)

- [ ] 10.1 Triage the entries of tools/metrics.sh and tools/analysis_budget.sh, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 8] (test: sh tools/tools_backlog_test.sh metrics)

## 11. The generators (sprint task 9)

- [ ] 11.1 Triage the entries of tools/new.sh and tools/spinel/gen_respond_to_tables.rb, close those whose code is gone, and fix the live ones, split at the start that reaches it [sprint 9] (test: sh tools/tools_backlog_test.sh generators)

## 12. The tools test (sprint task 10)

- [ ] 12.1 Triage the 46 entries of tools/tools_test.sh, close those whose cases are gone, and fix the live ones, split at the start that reaches it [sprint 10] (test: sh tools/tools_backlog_test.sh tools-test)
