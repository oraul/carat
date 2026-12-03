# Proposal: plan the tools sprint

## Why

The user asked on 2026-12-03 to put the backlog of every file under tools/ in one sprint, delivered right after the README sprint and before the facet sprint. tools/gates.sh and tools/tools_test.sh were cut down by the v1 removal (#343, 761 to 358 and 7572 to 1932 lines) and are still used by the workflow, so many of their entries describe deleted code and the live ones cite stale line numbers; the other tools files are likely the same. The user chose to triage the entries and fix the live ones. The deliver workflow delivers sprint files, so the plan writes the one sprint file and moves every entry into it.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261203T225535Z.md` (tools), 10 tasks, one per file with the small files grouped: agent_guard.sh, gates.sh, ci_scope.sh, open_pr.sh, rules.sh with scan_text.sh and pr_scan.sh, spec_validate.sh with run_tests.sh and spinel_warnings.sh, docs_lint.sh, metrics.sh with analysis_budget.sh, new.sh with spinel/gen_respond_to_tables.rb, tools_test.sh.
- Move the 236 entries of the 16 backlog files under `docs/backlog/tools/` into the sprint file whole, and remove the emptied files.
- Remove `sprint-29-lows` from Pool item 6 of `docs/queue-backlog.md`, since all its entries are in those files; narrow `tools-lows-c`, `ci-trust-lows`, and `tools-bugs` to their parts outside tools/; record the plan in its Decisions.
- Record the delivery order in the Decisions of `docs/queue-feature.md`: architecture and map, README, tools, facet, git, security, features, deferred, containers.
- Narrow the deferred sprint's first task (`docs/sprints/sprint.20261203T220602Z.md`) to the backlog files outside tools/, since this sprint does the tools part.
- Point the security sprint's citation of the rules.sh entry on command-bearing keys at its new place in this sprint.
- Point the v1-records row of `tools/workflow_test.sh` at a backlog file that stays, with a `tools/tools_test.sh` case running that group.

## Out of scope

- Any delivery: the triage happens at delivery, against the code then on main.
- The security sprint's tools items (skill-guard, risky-config-pager, lane-guard-lows-c), which stay where they are.
- `scan-scheme-host` and `ruby-guard`, queue items with no backlog entry, which stay in the queue.

## Impact

- The new sprint file, `docs/queue-feature.md`, `docs/queue-backlog.md`, two other sprint files, 16 backlog files removed, and one row each in `tools/workflow_test.sh` and `tools/tools_test.sh`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
