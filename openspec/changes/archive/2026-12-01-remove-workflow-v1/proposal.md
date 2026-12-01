# Proposal: remove workflow v1

## Why

Workflow v2 (`docs/workflow-v2.md`) is the delivery workflow, and its rewrite of CLAUDE.md dropped v1's rules. The v1 delivery still stands beside it: three workflows, nine agents, five commands, the run state and its helper tools, the merge and pre-push gates that read the run state, the planning records only v1 writes, and the docs that describe it. The user asked to remove all of it, so every session reads one workflow and the tools test no longer spends minutes on machinery nothing runs.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes the process only, no editor behavior.

- Remove v1's workflows (`deliver-change.js`, `sprint-planning.js`, `periodic-review.js`), its agents (contributor, planner, checker, security-reviewer, quality-reviewer, benchmark, merger, runner, retrospective), and its commands (deliver, plan, review, sprint, status); `.claude/commands/opsx/` stays.
- Remove `tools/run_state.sh`, `tools/lane_facts.sh`, `tools/brief.sh`, and `tools/ci_wait.sh` with their tools test sections, and the `wait` step of `tools/open_pr.sh`, which read the run state.
- Trim `tools/gates.sh` to the gates v2 and CI run: drop `security`, `stages`, `pushes`, `passed`, `records`, `findings`, and the groups `pre-push` and `merge`, with the run state reads, the groom proof, and the sprint row helpers; `static` loses `findings`.
- Remove v1's records: `docs/goals.md`, `docs/brief-standard.md`, `docs/contributor-notes.md`, `docs/findings/`, `docs/sprints.tsv`, the two lane metrics histories, the backlog files of removed files, and the queue items about v1's machinery. Every other backlog file and queue item stays for the v2 planner.
- Update the README, the code map, `docs/conventions.md`, `docs/workflow-v2.md`, the Makefile's comments and help, `tools/docs_lint.sh` (no histories check, no v1 budget), `tools/rules.sh` (no v1 records), and `openspec/config.yaml` so no kept file names a removed one.
- `tools/agent_guard.sh` keeps every form, since v2's contributor and planner hooks fetch it from main, and only its refusal text changes, to name v2's runner and the removed run state; the origin fingerprint pin stays in every hook.

## Out of scope

- The trim of `tools/agent_guard.sh`'s v1 forms and `tools/open_pr.sh`'s `write` and `message`, the removal of the origin fingerprint pin, and the rename of v2 without its prefix: one later change, as `docs/sprints/deferred.md` records.
- The runner's git reading global configuration, deferred there too.

## Impact

- README.md: the v1 pipeline description gives way to a short description of workflow v2, and the make target help drops the lane histories.
- docs/architecture.md: unchanged, section 10 names no removed machinery and no behavior or layer changes.
- CLAUDE.md: the hard rules name the origin gate the push now runs before the static gates.
