# Proposal: run the contributor on the middle tier again

## Why

On 2026-12-05 the user asked to run the contributor agent on the middle tier again, not the top tier: the user measured the top tier delivering in about the same time at a much higher cost. The user's words, each tier name written as its place in TIERS of `tools/rules.sh`: "And let's decrease the contributor again as [the middle tier] please, I'm seeing it's developing almost the same time as [the top tier] and [the top tier] is expensive". The sprint file docs/sprints/sprint.20261205T125125Z.md plans it; it reverses task 12 of the workflow hardening sprint (#371).

## What Changes

- The agent file (sprint task 1): the model: line of `.claude/agents/contributor.md` reads the middle short tier alias, the one `.claude/agents/reviewer.md` reads, and keeps `effort: high`; the row of group contributor-tier in `tools/workflow_test.sh` expects place 2 of 3 of TIERS, written first.
- The docs (sprint task 2): step 2 of `docs/workflow.md` says the contributor runs on the same short tier alias as the reviewer, with the user's reason; a grep at the start found no other sentence saying the contributor runs on the top tier in docs/workflow.md, docs/codebase-map.md, the agent file's body, openspec/specs, README.md, or the comments of tools/; a new group contributor-tier-docs checks both, written first.

No editor behavior changes and no openspec spec states the contributor's tier, so the change has no delta spec.

## Documents

- docs/workflow.md: step 2 names the contributor's tier by its place and the reason
- CLAUDE.md: unchanged, no hard rule, command, or make target changes
- README.md: unchanged, it names the agents but no tier
- docs/codebase-map.md: unchanged, no file is added, moved, or removed, and its lines on the agents and tools/workflow_test.sh name no tier

## Out of scope

The reviewer, runner, and merger keep their model: lines; the contributor's body is not changed; the delivered sprint docs/sprints/sprint.20261204T180731Z.md and the archived change openspec/changes/archive/2026-12-05-workflow-hardening are records and stay as written; reading-look, in delivery, is not touched; nothing under carat/ changes.
