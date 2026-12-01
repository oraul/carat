# Proposal: drop the origin pin, trim the guard, and rename workflow v2

## Why

Workflow v1 is gone (remove-workflow-v1), but three of its traces stayed on purpose for one later change: `tools/agent_guard.sh` still carries the four profiles and the forms only v1's agents used, `tools/open_pr.sh` keeps v1's `write` and `message` steps, and every agent hook pins origin by a digest the user decided to drop once v2 was complete. With v1 gone, the "v2" in the workflow's names only marks a difference that no longer exists.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes the process only, no editor behavior.

- `tools/agent_guard.sh` keeps only the contributor profile, which v2's contributor and planner run, and drops the read, close, merger, and runner profiles and every form of a removed v1 tool, with their cases in `tools/tools_test.sh`.
- `tools/open_pr.sh` drops `write` and `message`; the open-pr Action's `rule`, `read`, `gate`, and `open` stay.
- Every agent hook drops the pinned digest of origin's address and refuses an origin whose scheme is not https, so a local or planted repository still never serves the guard.
- Rename the workflow without its v2 prefix: `.claude/workflows/deliver-v2.js` to `deliver.js`, the agents `v2-contributor`, `v2-planner`, `v2-runner`, and `v2-merger` to `contributor`, `planner`, `runner`, and `merger`, `tools/v2.sh` to `tools/workflow.sh`, `tools/v2_guard.sh` to `tools/workflow_guard.sh`, `tools/v2_test.sh` to `tools/workflow_test.sh`, `docs/workflow-v2.md` to `docs/workflow.md`, and the workflow's state, copy, and worktree paths with them.
- CLAUDE.md, the README, the code map, the conventions, the pull request standard, the Makefile, CI's comments, and the OpenSpec config name the new paths.

## Out of scope

- The backlog entries left on removed v1 code, which the planner closes when it next plans, and the other entries of `docs/sprints/deferred.md`.
- The archived OpenSpec changes, which keep the names they were written with.

## Impact

- `.claude/agents/`, `.claude/workflows/`, `tools/`, `docs/`, CLAUDE.md, README.md, the Makefile, `.github/workflows/` comments, and `openspec/config.yaml`.
- CLAUDE.md: changed, it names the renamed workflow, script, and doc.
