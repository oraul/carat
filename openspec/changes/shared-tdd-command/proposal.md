# Proposal: let tdd confirm a command several tasks share

## Why

On 2026-12-06 the user decided that several tasks may share one test file and its command, each task with its own red and fix commits. Today `tools/workflow.sh`'s tdd refuses any task whose normalized command another task already names ("repeats the test of X"), and the Glass warm round 2 palette delivery is stopped on exactly this. The workflow judges a branch with main's tools, copied at Prepare, so the rule must reach main first, in its own delivery; the palette then resumes with a fresh copy.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes the workflow's tools and docs, no editor behavior.

- Task 1: tdd stops refusing a command another task also names. A shared command must also pass at the parent of the task's red commit, so the red failure is that commit's own; a command one task names is checked as before. The rows go first in group `tdd-shared` of `tools/workflow_test.sh`, then the code hunk of `tools/workflow.sh`, both ported from the reviewed commits 5c40fab2 and ab1d20fb of the palette branch.
- Task 2: the tdd sentence of `docs/workflow.md` and the tdd entry of the header of `tools/workflow.sh` say the rule, behind rows written first in the groups `tdd-docs` and `tdd-header`, then the two hunks of ab1d20fb ported word for word.
- Round 1 of the review: review task 3.2 rewords the code review line of `.claude/agents/reviewer.md`: a test reusing another task's command is still a finding, unless tdd confirms each sharing task. The user decided on 2026-12-06 that it is fixed in this change. It rewords no other line.

Together the two tasks leave `tools/workflow.sh` and `docs/workflow.md` as on the palette branch, so the palette merges main without a conflict.

## Out of scope

- Any other guard, and any wrapper or alias of a command.
- Every other line of `.claude/agents/reviewer.md`: only its code review line changes, by task 3.2 of round 1.
- Anything under `carat/`.

## Impact

- No delta spec (`skip_specs: true`): a grep of `openspec/specs` found no spec stating the tdd duplicate rule.
- docs/workflow.md: changed by task 2 (the tdd sentence).
- CLAUDE.md: unchanged, no hard rule, command, or make target changes.
- README.md: unchanged, it does not state the tdd duplicate rule.
- docs/conventions.md: unchanged, same reason.
