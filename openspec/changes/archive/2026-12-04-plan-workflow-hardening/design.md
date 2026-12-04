# Design

## Context

The request names one sprint with twelve tasks in a fixed order. They are the defects met while running deliveries on 2026-12-04. The fixes the session made live in a temporary session copy of deliver.js outside the repository. No backlog entry, queue line, or deferred entry holds them, so the user's request is each task's Source. Its task text is each task's Entry.

## Decisions

- One sprint file, as the user asked. It does not split, because every task touches deliver.js or its tests, and parallel deliveries of parts would meet in the same file.
- Each Entry carries the user's task text whole. Where the session copy fixed a defect, the Entry describes the fix's shape in words, so no file names the temporary copy. The one-off lines are named as not ported.
- Task 1 also ports the session copy's detached tdd run. Main still runs tdd inside one runner start, and tasks 1 and 9 fix that run's wait and its start.
- The Decisions line records the user's decision that this sprint edits deliver.js, contributor.md, runner.md, and tools/agent_guard.sh. Without it, contributor.md's stop rule on edits under .claude/ and to the guards would stop the delivery to ask.
- Task 12's tier: the scanner allows a tier name only on an agent's model: line. So the sprint file, the queue, and this change name the tier by its place in TIERS of tools/rules.sh (the top one, listed last), never by its name. The task's row is told to build the name the way tools/rules.sh does.
- The Where lines cite main at planning (2604798).

## Risks

- Task 8 (positional resume) and tasks 1 and 2 (the retries) shape the same retry code. The order the user set puts the retries first, and task 8 then moves them into one runner start or otherwise keeps them out of the positional sequence.
- Guard changes (task 9) take effect only after the merge, since the agents' hooks fetch main's guard.
