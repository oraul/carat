# Design

## Context

The palette branch (feature/glass-warm-palette) holds a reviewed implementation of the rule: commits 5c40fab2 (test) and ab1d20fb (fix), readable with git show. Its diff applies to main's tip, since the palette branched from it.

## Decisions

- Two tasks, in the user's order. Task 1 ports the test commit whole and the code hunk of `tools/workflow.sh`; task 2 ports the docs sentence and the header comment of ab1d20fb behind its own rows. Ported in one fix, the docs would already hold at task 2's red commit and tdd would refuse a red that passes.
- The owner lookup of tdd becomes a count of the tasks naming the normalized command (after dropping "./"). A count above 1 makes the command shared: it must pass at `RED^` before the red and fix checks run, else the task is refused with "its shared test fails at the parent of its red commit".
- This delivery is judged by main's tdd of today, which still refuses a repeated command, so the tasks name two different commands: `sh tools/workflow_test.sh tdd-shared` and `sh tools/workflow_test.sh tdd-docs tdd-header`.
- Task 2's rows go into the existing groups tdd-docs and tdd-header, lines the palette branch does not touch, so the palette merges main without a conflict.
- The fixture tasks 1.4 of tdd_repo and 1.8 of tdd2_repo, and their two rows expecting "repeats the test of", are removed: the rule they pinned is gone.

## Risks

- `.claude/agents/reviewer.md` lists a test that reuses another task's command among the code review's findings; review task 3.2 rewords it to flag a reused command unless tdd confirms each sharing task, so the reviewer's scope keeps every case tdd would refuse.
