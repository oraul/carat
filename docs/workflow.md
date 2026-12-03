# The workflow

The workflow (`.claude/workflows/deliver.js`) is the delivery workflow. Agents do judgment work: planning, code, and reviews. Every mechanical step is a command of `tools/workflow.sh` or git, run by the `runner` agent, which returns only the exit code and the output; every command prints its own exit code last (`run-exit=N`) and the workflow decides from that line, a missing one failing.

## Sprints

The `planner` agent plans every sprint at once from the user's request and writes each to `docs/sprints/` as `sprint.YYYYMMDDTHHMMSSZ.md`. One plan over all of them puts each item in exactly one sprint. Planning moves each item: its entry leaves its backlog file, or its line leaves its queue, in the commit that writes the sprint file. The plan is an OpenSpec change of its own and merges into main before any sprint starts. A sprint file is not changed once written.

The format, checked by `sh tools/workflow.sh sprint-check FILE`:

```sprint
# Sprint 20261129T120000Z

Decisions: one delivery, no split

## Task 1: The parser drops a trailing comma

- Source: docs/backlog/carat/a.rb.md
- Heading: ### The parser drops a trailing comma
- Where: carat/a.rb:12
- Accepted when: the test/a.rb row for a trailing comma fails before the fix
- Entry: the entry's whole text, copied from its backlog file
```

Each task is one `## Task N: TITLE` section with its Source, Heading, Where, Accepted when, and Entry lines.

## A delivery

`deliver.js` takes `{ change, branch, sprint }` and delivers that one sprint file; `{ change, branch, plan }` runs the planner instead. The args are checked before any agent starts. Any number of deliveries run at once, each in its own hidden worktree `tmp/.deliver-CHANGE`, which links the main checkout's toolchain, and its own branch, with no queue lanes; each keeps its files in `build/workflow/CHANGE/`. Prepare copies main's `tools/` from a fresh fetch into `.git/workflow/CHANGE/tools`, beyond the branch's and the editors' reach, and every step runs that copy.

1. Prepare: the worktree, then `sh tools/workflow.sh preflight contributor SPRINT`, which needs a clean worktree, the history back to the base (fetching it for a shallow clone), and a sprint file that passes `sprint-check`.
2. Build, the OpenSpec loop, by the `contributor` agent: explore the code the tasks touch, propose the change with one task per sprint task in `tasks.md`, then apply one theme a start, test first. The workflow counts the open tasks with `sh tools/workflow.sh open CHANGE` after each start and starts the contributor again while any is open; it stops on a start that closes none, or at the ceiling of 10 starts.
3. Review, before the archive: the contributor runs the review loop itself in one start: the built-in `security-review` skill, then `code-review`, on the diff from origin/main; every finding, blocking or not, goes into the change's `tasks.md` with the OpenSpec update step as a task with its own red test and is applied test first; then both run again, at most 5 rounds; every round runs both skills to the end, and a start that ran only one is started again, at most 3 times; the findings a start closed as a task or the user decided go in `settled`, each checked against tasks.md by its title, and one with no `[review]` task and no `## Decided by the user` entry stops the run. The workflow archives only when the loop ends clean with no open task, and stops and asks the user when findings are left.
4. Verify: the contributor archives the change; `sh tools/workflow.sh stages` names the check steps the diff needs, each run alone (`make build`, or `make check-stage S=NAME`), and one call of `sh tools/workflow.sh tdd CHANGE` confirms every done task in one call. A failure goes to the contributor, at most 3 times. Commits made after the last clean review round are reviewed again before any push (only the branch's own commits while the reviewed head is still on the branch and every merge since brought in main's alone, else the whole diff), and a round's fixes are verified again; tdd empties the confirmed ids before it proves the tasks. The push needs a clean tree and stages only `pr.md`, written from the body and the title file the contributor leaves in `build/workflow/CHANGE/`; a later push writes `pr.md` again and stops if a commit changed it.
5. Ship: `sh tools/workflow.sh outcome CHANGE SPRINT` reports each sprint task done or deferred, the deferred ones going with their whole entries to `docs/sprints/deferred.md`; the contributor writes the body; `sh tools/workflow.sh pr CHANGE` gates it and the title file and writes `pr.md` into the archived change; `sh tools/workflow.sh preflight push` checks the branch, `tools/gates.sh origin` and `static` run, and HEAD is pushed to the branch; the push opens the pull request through the pull request Action. The `merger` agent reads GitHub with `gh api` REST only, waits for CI (`sh .git/workflow/CHANGE/tools/workflow.sh wait SECONDS` between reads), writes the squash message to build/workflow/CHANGE/message with `sh tools/workflow.sh message CHANGE` in a call of its own, and squash-merges in a Bash call of its own, gh api -X PUT on the pull request's merge path with the squash method, the head sha, the title, and that file as the message. A conflict is merged by script, committed as `chore: merge main into the branch` with the trailer, and handed to the contributor when it does not merge cleanly; a red CI goes to the contributor; both are verified and pushed again, at most 3 times.

## Test first

Each line of `tasks.md` is `- [ ] ID TITLE [sprint N] (test: COMMAND)`; a task added for a review finding says `[review]` in place of `[sprint N]`. The contributor commits each task's failing test alone with the subject `test(tID): ...` (ID's dots as hyphens), then the fix with the same scope and another type, then ticks the task.

`sh tools/workflow.sh tdd CHANGE` checks every pair in a throwaway worktree: the command fails at the red commit and passes at the fix. It refuses an open task, a missing red commit, a red that fails only on a missing file its command names (the test file, not a file the fix adds), a command another task also names, and a grep of the source. `(dup-of: ID)` stands on another task's proof and `(gone: COMMAND)` on a search that finds nothing. The confirmed tasks are what `outcome` counts as done.

## The agents

- `planner`: writes every sprint file at once and moves its items.
- `contributor`: the only editor; the OpenSpec loop, the reviews with the built-in `security-review` and `code-review` skills, the archive, and the body.
- `runner`: runs one command and returns its exit code and output.
- `merger`: waits for CI and merges the head it checked.

Each agent's hook runs a guard fetched from origin's main: the contributor and planner run the contributor profile of `tools/agent_guard.sh`, which also checks the file tools; the runner and the merger run `tools/workflow_guard.sh`, where the runner may run none of the network tools curl, wget, ssh, scp, nc, or gh, no git push but the workflow's own push to its branch, and no git remote, config, filter-branch, or update-ref, its fetch of main checked by main's gates, and the merger waits, reads GitHub with four fixed `gh api -X GET` forms in origin's repository, writes the squash message to the one file the merge reads, and squash-merges with one `gh api` call: the guard admits that call alone, for the head it checked, with exactly the title and message file of the pr.md in that commit, so no `cd`, redirect, or other command shares the call.

A review of the whole codebase, with the built-in `security-review` and `code-review` skills, runs only when the user asks for it.
