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

`deliver-v2.js` takes `{ change, branch, sprint }` (or `plan` in place of `sprint` for the planning run, and an optional `ceiling` of 1 to 10 starts), each checked before any agent starts. Any number run in parallel, each in its own hidden worktree `tmp/.v2-CHANGE` (the compiler reads every visible directory) holding links to the main checkout's toolchain, and its own branch; no queue lanes. Prepare copies main's `tools/` from a fresh fetch into `.git/v2/CHANGE/tools`, which the editors' guard refuses to write, and every step runs that copy, never the branch's or the main checkout's working tree. Its state lives in its own directory, `build/v2/CHANGE/`, so parallel runs share nothing but git.

Steps:

1. **Preflight** (`tools/v2.sh preflight contributor`): the worktree exists and is clean, the base is fetched and not shallow, the sprint file passes `sprint-check`.
2. **OpenSpec loop**: the contributor explores the code the tasks touch, proposes (one task per sprint task in `tasks.md`, grouped into themes), and applies. The workflow starts it again, one theme at a time, while `tools/v2.sh open` counts open tasks; it stops on a start that closes none, or at the ceiling of 10 starts.
3. **Reviews**: one `v2-contributor` start a round runs the built-in `security-review` and `code-review` skills on the diff from the base, editing nothing, and returns their findings; the user chose the built-in commands over a custom reviewer agent. Every finding, blocking or not, is handed to the contributor, which adds it to the open change with the OpenSpec update step as a task with its red test, and applies it. The review runs again on the new diff, at most 5 rounds a review cycle; after the fifth the run stops and asks the user.
4. **Archive**: once both reviews are clean, the contributor archives the change with `--skip-specs` where it has no delta spec.
5. **Verify**: `tools/v2.sh stages` names the check steps the diff needs (`build` and every fast stage when carat code or a doc the Ruby tests read changed, else `docs-lint`, `gates`, and `tools-test` when a path the tools tests read changed, CLAUDE.md included), each run as its own runner call (`make build` or `make check-stage S=NAME`), then `tools/v2.sh tdd CHANGE ID` confirms each task's red/green pair, one task a call. Before every push, commits made after the last clean review round (the archive, a verify fix, a CI fix, a merge of main) are reviewed again, narrowed to the branch's own commits only while the reviewed head is still an ancestor of HEAD and every merge since brought in main's commits alone.
6. **Package** (`tools/v2.sh outcome CHANGE SPRINT`, `tools/v2.sh pr CHANGE`, the title from the contributor's title file): each sprint task is reported done when all its tasks are confirmed; one not done goes, with its whole entry, to `docs/sprints/deferred.md`, so nothing planning moved out of the backlog is lost; `pr.md` is written into the archived change, the gates run, and the branch is pushed; the pull request Action opens the pull request from `pr.md`.
7. **Merge**: `v2-merger` waits for CI on the pushed head and merges with `tools/v2.sh message CHANGE`.

### Test first, enforced by `tools/v2.sh tdd`

- Each task line of `tasks.md` carries its id, the sprint task it serves, and its test command: `- [x] 1.1 TITLE [sprint N] (test: COMMAND)`; a task added for a review finding carries `[review]`.
- The red commit's subject is `test(tID): ...` and holds only the test; the green commit's subject uses the same scope with another type (`fix(tID): ...`, `feat(tID): ...`, `refactor(tID): ...`).
- `tdd` runs each task's command in a throwaway worktree at the red commit (it must fail) and at the green commit (it must pass), and refuses a task with no red commit before its green one, a command another task also names (a task marked `dup-of: ID` excepted), and a command that is only a `grep` of the source.
- An entry closed as gone names the search proving its code absent, in place of a command.

### The runner contract

The workflow cannot run a shell itself. `v2-runner` runs exactly the one command it is given and returns `{ exit, output }`; the command prints its own exit code last (`v2-exit=N`), and the workflow branches on that line alone.

### The guard

Each v2 agent's hook fetches its guard from origin's main exactly as the v1 hook does, so a branch cannot loosen it. The contributor and planner reuse v1's `tools/agent_guard.sh` contributor allowlist, with the file tools; a denylist of our own was easy to get past. The runner and the merger run `tools/v2_guard.sh`: the runner refuses the network, every push but the workflow's push of HEAD to its branch, and a change of the git configuration or hooks; the merger runs only its wait, message, and head reads, and its merge call must squash the head of its worktree with exactly the archived `pr.md`'s title, its number, and its message with the trailer.

### Deterministic fixers

- Main moved: `git merge` of origin/main in the worktree by script, committed as `chore: merge main into the branch` with the trailer, conflicts handed to the contributor, then verify and review again.
- A container restart: the workflow is resumed with its run id and the same args.
- The squash message: always `tools/v2.sh message`, ending with the exact co-author trailer.

## Risks

- Parallel runs merging into one main make the others merge main in and verify again; sprints planned on different files keep that rare.
- A runner model can still copy an exit code wrongly, so every command ends with `echo "v2-exit=$?"` and the workflow reads that line, never the runner's `exit`; a missing line fails, and a printed 0 with `FAIL`, `refused`, or a make error in the output runs once more.

## Rollout

v2 is tried on 2 or 3 sprint files beside v1; the user decides the switch.
