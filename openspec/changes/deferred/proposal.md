# Proposal: deferred, the plan of sprint 20261203T220602Z

## Why

This plan was a sprint file until the user dropped that directory on 2026-12-14; plans-into-changes moved it here, its text as it was, so the change that delivers it holds it. It holds the work earlier deliveries set aside: the runner's git and the settled check in the workflow, the held reply of the terminal, a socket write that spins, a guard gap, the runner's counters the editor never shows, and a proposal that states old rules.

## What Changes

The plan is `openspec/changes/deferred/plan.md`, 7 tasks, delivered on branch chore/deferred-sweep in the plan's order:

- Task 1 finds nothing to close: the backlog sweeps since the plan was written closed every entry left on removed v1 code, so its proof is a search that finds nothing.
- Task 2 keeps the runner's git off global configuration, stops a conflict reported on a main already merged, and counts the missing titles in the settled check's end line (all in `.claude/workflows/deliver.js`, tested by new groups of `tools/workflow_test.sh`).
- Task 3 gives `AnsiTerminal` a `ClockPort` and lets a key typed while the start of the terminal's reply is held reach the editor at once.
- Task 4 adds `wait_writable` to the async port, the runner, and its double, and has `SocketChannel` park a write on a full socket.
- Task 5 makes the contributor profile of `tools/agent_guard.sh` refuse a write target that is `build`, `build/workflow`, or `build/workflow/NAME`, as the plan decided; it only strengthens the guard.
- Task 6 follows the user's answer of 2026-12-09 (option A, "Notice once, then :tasks"): a failed background task raises one error notification, `:tasks` lists the failures, the running tasks, and the slowest step, the overrun count and the status of running tasks are never shown live, and the port gains `take_failure` and `report`.
- Task 7 aligns the archived workflow-fixes proposal with the final rules.

Task 6 and the held key change editor behavior, so the change carries delta specs (`async-tasks`, `color-themes`) and its `.openspec.yaml` no longer holds `skip_specs`.

## Out of scope

- `carat/use_cases/plugins/`, the reader rules and `READERLESS_DIRS` of `test/lint.rb`, and the Makefile: the parallel change use-case-readers-plugins holds them.
- Any change to `tools/gates.sh`, `tools/scan_text.sh`, or `tools/workflow_guard.sh` beyond what task 2's accepted rows name; the settled check keeps its rules (see the design's entry for the whole-text form).
- The features change (`openspec/changes/features/plan.md`), not delivered yet.

## Docs left unchanged

- CLAUDE.md: unchanged, no hard rule, command, or make target changes.
- docs/conventions.md: unchanged, the stack and the code rules stay.
