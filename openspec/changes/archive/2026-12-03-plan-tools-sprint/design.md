# Design

## Context

The request names the 16 backlog files under docs/backlog/tools/, 236 entries, and the docs/queue-backlog.md Pool items whose entries are all in them. The user confirmed the scope on 2026-12-03: one sprint, one task per file with the small files grouped (about 8 to 10 tasks), each task closing as gone the entries whose code no longer exists, re-pointing the live ones at their current lines, and fixing the live ones test first. The architecture-and-map and README sprints touch tools/new.sh, tools/rules.sh, tools/workflow.sh, tools/docs_lint.sh, tools/gates.sh, and tools/tools_test.sh before this one delivers, so the triage happens at delivery.

## Decisions

- One sprint file, 10 tasks, no split, as the user asked. The files with security entries come first (agent_guard.sh 13, gates.sh 10, ci_scope.sh 4, open_pr.sh 4, rules.sh 2, spec_validate.sh 1); tools_test.sh comes last, since every other task adds rows to it.
- The small files are grouped by the code they touch: rules.sh with the two scanners that use its patterns (scan_text.sh, pr_scan.sh); the check-stage wrappers spec_validate.sh, run_tests.sh, and spinel_warnings.sh; metrics.sh with analysis_budget.sh, the two budget checks; the two generators new.sh and spinel/gen_respond_to_tables.rb.
- Each Where line gives the file's lines at planning (da5159e), its size before and after the v1 removal (2573b13, #343) and the trim-guard-rename-workflow change (915da83, #344), and the cited lines already past its end, so the delivery knows which entries to look at first; it re-points every live entry against main at delivery.
- Every entry moves whole into its task's Entry, so the 16 backlog files are left empty and are removed, and docs/backlog/tools/ goes with them. A script checked that every line of every file is in the sprint file before the removal.
- `sprint-29-lows` leaves the queue: its remaining headings are all in agent_guard.sh.md (task 1) and gates.sh.md (task 2), its two groom proof headings having left with the v1 removal; its queue line goes in task 2's Entry.
- `tools-lows-c` (sweep 51, 54), `ci-trust-lows` (ci_scope.sh:99), and `tools-bugs` (open_pr.sh:138, metrics.sh:110, spec_validate.sh:26) also name entries in docs/backlog/Makefile.md and docs/backlog/_github/; their tools entries move with their files and their lines are narrowed to what is left.
- `scan-scheme-host` and `ruby-guard` name tools files but hold no backlog entry, only their queue lines; the confirmed scope is the backlog files and the Pool items whose entries are in them, so they stay.
- The deferred sprint's task 1 named docs/backlog/tools/gates.sh.md and agent_guard.sh.md as its examples; it is narrowed to the files outside tools/, its Entry, the deferred text, unchanged.
- The rules.sh entry "## RISKY_CONFIG omits command-bearing keys" was cited, not moved, by the security sprint's risky-config-pager; it moves here with its file (task 5), which adds the submodule and trailer keys and leaves the pager keys to that task; the security sprint's citation now says so.
- tools/workflow_test.sh's v1-records row named docs/backlog/tools/gates.sh.md as a backlog file kept for the planner; it names docs/backlog/CLAUDE.md.md instead, and tools/tools_test.sh runs the group as its own case, as the cases gate asks of a changed tool script.

## Risks

- The sprint file is large (236 entries, about 185 KB). The contributor reads it from disk task by task, and the outcome step writes a deferred task's whole entry to docs/sprints/deferred.md, so nothing is lost if a task is left.
- The security sprint's Where lines cite tools/agent_guard.sh, tools/rules.sh, and tools/gates.sh lines that this sprint's edits will move; its delivery re-reads them, as each delivery explores the code its tasks touch.
