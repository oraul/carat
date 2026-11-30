# Proposal

## Why

The v1 delivery (`.claude/workflows/deliver-change.js`, 2,049 lines, with `tools/run_state.sh`, 5,115 lines) stopped many runs on its own machinery rather than on code: a cheap runner misreading a command's result, a split guard reading words, a `gh` check in `wait`, a false escape, sprint records riding in an unrelated pull request. It also could not finish a large work list: run-state-backlog (#337) stopped at its call cap at 102 of 200 entries and run-state-backlog-b (#338) was split by the planner, leaving 102 entries undone. The user decided (2026-11-29) to build a smaller workflow next to v1, written fresh.

## What Changes

- Add `.claude/workflows/deliver-v2.js`, a delivery of one sprint file: the OpenSpec loop (explore, propose, apply), a security review and a code review of the diff whose every finding loops back as a task, at most 5 review rounds, the archive, a verify step, packaging, and the merge.
- Add `tools/v2.sh`, the deterministic steps the workflow runs through a runner agent that returns only the exit code and output: `preflight`, `sprint-check`, `open`, `tdd`, `outcome`, `pr`, and `message`.
- Add the v2 agents under `.claude/agents/`: `v2-planner` (writes every sprint file at once), `v2-contributor` (the only editor, which also reviews each round with the built-in `security-review` and `code-review` skills), `v2-runner` (runs one command and returns its exit code and output), and `v2-merger` (waits for CI and merges).
- Add `docs/sprints/`, where each sprint is `sprint.TIMESTAMP.md`, and `docs/workflow-v2.md`, the format and the rules.
- Add `tools/v2_test.sh`, the tests of `tools/v2.sh` and of the workflow's pure functions, run by `make tools-test`.
- Document v2 in `CLAUDE.md`, `README.md`, and `docs/codebase-map.md`.

## Capabilities

### New Capabilities

None: the delivery pipeline has no spec in `openspec/specs/`; this change sets `skip_specs: true` and is archived with `--skip-specs`.

### Modified Capabilities

None.

## Impact

- `.claude/workflows/deliver-v2.js`, `.claude/agents/v2-*.md`, `tools/v2.sh`, `tools/v2_test.sh`, `docs/workflow-v2.md`, `docs/sprints/`, the `tools-test` target of the `Makefile`.
- v1 (`deliver-change.js`, `sprint-planning.js`, `tools/run_state.sh`, the v1 agents) is not changed; v2 runs next to it until the user switches.
- CLAUDE.md: changed (the v2 workflow, its agents, and the main session's use of it).
- README.md: changed (the pipeline section names v2).
- docs/architecture.md: unchanged, no spec and no editor behavior changes; the pipeline is described in CLAUDE.md, README.md, and docs/workflow-v2.md.

Roadmap: outside the roadmap of `docs/architecture.md` section 12, a change to the delivery process the user asked for.

## Out of scope

- Changing or removing v1; the switch from v1 to v2 is a later decision of the user.
- The full codebase review, which runs only when the user asks (`/review`).
- Clearing the existing backlog; that is the first sprint files' work.
- A sprint size option, early close, or on-demand edits of a sprint file: a sprint file is fixed once written.
