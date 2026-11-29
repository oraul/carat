# Design

## Context

v1 grew to a 2,049-line workflow, a 5,115-line run state script, and about ten agent kinds. Most stops of the last runs came from that machinery. v2 is written fresh and runs next to v1. Its rule: agents do judgment work (planning, code, reviews); scripts do everything mechanical, and the workflow decides from exit codes, never from an agent's account of a command.

## Decisions

### Sprint files

- `v2-planner` plans every sprint in one start and writes each to `docs/sprints/sprint.YYYYMMDDTHHMMSSZ.md`. One start over all of them means no entry lands in two sprints.
- Planning moves the items: each entry it takes leaves its `docs/backlog/` file, each feature line leaves its queue, and the text is copied whole into the sprint file. Planning is a change of its own through the OpenSpec loop and merges into main before any sprint starts.
- A sprint file is not changed once written.
- Format (checked by `tools/v2.sh sprint-check`): a `# Sprint TIMESTAMP` title, a `Decisions:` line, then one `## Task N: TITLE` section per task, each with `- Source:`, `- Heading:` (the exact backlog heading, or the queue item), `- Where:` (path:line), `- Accepted when:` (the test that fails before), and the entry's full text under `- Entry:`.

### One delivery per sprint file

`deliver-v2.js` takes `{ sprint, branch }`. Any number run in parallel, each in its own worktree `tmp/v2-CHANGE` and branch; no queue lanes. Its state lives in its own directory, `build/v2/CHANGE/`, so parallel runs share nothing but git.

Steps:

1. **Preflight** (`tools/v2.sh preflight contributor`): the worktree exists and is clean, the base is fetched and not shallow, the sprint file passes `sprint-check`.
2. **OpenSpec loop**: the contributor explores the code the tasks touch, proposes (one task per sprint task in `tasks.md`, grouped into themes), and applies. The workflow starts it again, one theme at a time, while `tools/v2.sh open` counts open tasks; it stops on a start that closes none, or at the ceiling of 10 starts.
3. **Reviews**: two `v2-reviewer` starts, `security` and `code`, read the diff from the base. Every finding, blocking or not, is handed to the contributor, which adds it to the open change with the OpenSpec update step as a task with its red test, and applies it. Both reviews run again on the new diff, at most 5 rounds; after the fifth the run stops and asks the user.
4. **Archive**: once both reviews are clean, the contributor archives the change with `--skip-specs` where it has no delta spec.
5. **Verify** (`tools/v2.sh preflight check`, then `make stages`, then `tools/v2.sh tdd CHANGE`): the check passes and every task's red/green pair is confirmed.
6. **Package** (`tools/v2.sh outcome CHANGE SPRINT`, `tools/v2.sh pr CHANGE TITLE`): each sprint task is reported done when all its tasks are confirmed; one not done goes, with its whole entry, to `docs/sprints/deferred.md`, so nothing planning moved out of the backlog is lost; `pr.md` is written into the archived change, the gates run, and the branch is pushed; the pull request Action opens the pull request from `pr.md`.
7. **Merge**: `v2-merger` waits for CI on the pushed head and merges with `tools/v2.sh message CHANGE`.

### Test first, enforced by `tools/v2.sh tdd`

- Each task line of `tasks.md` carries its id, the sprint task it serves, and its test command: `- [x] 1.1 TITLE [sprint N] (test: COMMAND)`; a task added for a review finding carries `[review]`.
- The red commit's subject is `test(tID): ...` and holds only the test; the green commit's subject uses the same scope with another type (`fix(tID): ...`, `feat(tID): ...`, `refactor(tID): ...`).
- `tdd` runs each task's command in a throwaway worktree at the red commit (it must fail) and at the green commit (it must pass), and refuses a task with no red commit before its green one, a command another task also names (a task marked `dup-of: ID` excepted), and a command that is only a `grep` of the source.
- An entry closed as gone names the search proving its code absent, in place of a command.

### The runner contract

The workflow cannot run a shell itself. `v2-runner` runs exactly the one command it is given and returns `{ exit, output }`, the exit code as an integer copied from the command, and the workflow branches on `exit` alone.

### Deterministic fixers

- Main moved: `git merge` of origin/main in the worktree by script, conflicts handed to the contributor, then verify again.
- A known false escape or a flaky test: one rerun of that check or test, the second failure real.
- A container restart: the workflow is resumed with its run id and the same args.
- The squash message: always `tools/v2.sh message`, ending with the exact co-author trailer.

## Risks

- Parallel runs merging into one main make the others merge main in and verify again; sprints planned on different files keep that rare.
- A runner model can still copy an exit code wrongly; the schema takes an integer and the workflow reruns a step whose output contradicts its code (`exit 0` with `FAIL` in the output) once.

## Rollout

v2 is tried on 2 or 3 sprint files beside v1; the user decides the switch.
