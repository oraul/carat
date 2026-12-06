# Design

## Context

The request is one small sprint of two tasks, first in line for the next delivery, before every waiting sprint: the palette sprint (`docs/sprints/sprint.20261205T113100Z.md`) resumes right after it merges, then reading-nav and the rest as queued. No backlog entry or queue line holds these items, so the user's request is their Source and each Entry quotes the user's task.

## Decisions

- One sprint file, two tasks, in the user's order: the tdd rule with its rows first, then the docs.
- The palette branch already holds a reviewed implementation: commits 5c40fab2 (test) and ab1d20fb (fix), whose diff applies cleanly to main today, since the palette branched from main's tip. Task 1 ports the test commit whole and the code hunk of `tools/workflow.sh`; task 2 ports the rest of ab1d20fb, the `docs/workflow.md` sentence and the header comment. Ported in one fix, the docs would already be in place at task 2's red commit, and tdd would refuse a red that passes.
- Task 2's doc rows go into the existing groups tdd-docs and tdd-header of `tools/workflow_test.sh`, lines the palette branch does not touch, so `tools/workflow.sh` and `docs/workflow.md` end as on the palette branch and the palette merges main without a conflict.
- This delivery is judged by main's tdd of today, which still refuses a repeated command, so the two tasks name two different commands: `sh tools/workflow_test.sh tdd-shared` and `sh tools/workflow_test.sh tdd-docs tdd-header`.
- A grep of `openspec/specs` found no spec stating the tdd duplicate rule, so no delta spec is planned; the delivery adds one only if it finds such a spec.
- The feature queue had 52 bytes left of its 6,976. The decision line is added and room is made by marking the contributor tier line merged (#376); no open decision loses a fact.

## Risks

- `.claude/agents/reviewer.md` still lists a test that "reuses another task's command" among the code review's findings. The request names no change to it, so the sprint leaves it and its Decisions line says so; a reviewer could still raise a shared command as a finding until the user decides otherwise.
