# Tasks

Each task names the module it touches and the test that proves it; each test is written first and fails before its fix (a `test(tID)` commit, then the fix commit with the same scope).

## 1. tools/v2.sh, the deterministic steps

- [x] 1.1 `sprint-check FILE` refuses a sprint file missing its title, its Decisions line, a task section, or a task field (test: sh tools/v2_test.sh sprint-check)
- [x] 1.2 `open TASKS` prints the number of open task lines of a tasks.md (test: sh tools/v2_test.sh open)
- [x] 1.3 `tdd CHANGE` confirms each task's red commit fails and its green commit passes, and refuses a missing red commit, a repeated command, and a grep-only command (test: sh tools/v2_test.sh tdd)
- [x] 1.4 `outcome CHANGE SPRINT` reports each sprint task done when all its tasks are confirmed, and appends each one not done, with its whole entry, to docs/sprints/deferred.md (test: sh tools/v2_test.sh outcome)
- [x] 1.5 `pr CHANGE TITLE` writes pr.md (title, blank line, body in the four sections) into the archived change and refuses a title that is not a conventional commit subject (test: sh tools/v2_test.sh pr)
- [x] 1.6 `message CHANGE` prints the squash body ending with exactly the co-author trailer (test: sh tools/v2_test.sh message)
- [x] 1.7 `preflight STEP` refuses a dirty worktree, a shallow clone, and a missing sprint file, and names what it found (test: sh tools/v2_test.sh preflight)

## 2. .claude/workflows/deliver-v2.js

- [x] 2.1 `nextLoop`, `nextReview`, and `runnerResult` decide another contributor start while tasks are open (a stop on a start that closed none and at the ceiling), another review round while either review has a finding (a stop after the fifth), and a runner answer's exit code (a contradiction when an exit 0 reports a failure) (test: sh tools/v2_test.sh loop review runner)
- [x] 2.2 the workflow runs the steps in order with the agents stubbed: preflight, the OpenSpec loop, both reviews, the archive, verify, the outcome, the body, the push, the merge; it loops on review findings and stops on a start that closed no task (test: sh tools/v2_test.sh wiring); written after deliver-v2.js landed with 2.1, so this test was never red, which `tdd` would refuse

## 3. The v2 agents

- [x] 3.1 `.claude/agents/v2-planner.md`, `v2-contributor.md`, `v2-reviewer.md`, `v2-runner.md`, `v2-merger.md`, each within the docs lint's 8 KiB, no URL or model identifier, the runner and reviewer without edit tools (test: sh tools/v2_test.sh agents)
- [x] 3.2 `wait SECONDS` sleeps in the foreground for 1 to 540 seconds, the merger's bounded wait for CI, and refuses any other number (test: sh tools/v2_test.sh wait)

## 4. Documents and wiring

- [x] 4.1 `docs/workflow-v2.md` describes the sprint file and tasks.md formats and the steps; `docs/sprints/` holds the sprint files (test: sh tools/v2_test.sh docs)
- [x] 4.2 `make tools-test` runs `tools/v2_test.sh`; `docs/codebase-map.md` names the new tools files; CLAUDE.md and README.md describe v2 (test: make docs-lint)

## 5. Review findings, round 1 (security review: 9, code review: 24, folded into these tasks)

- [x] 5.1 `tdd` reads its task list on its own descriptor so a test that reads stdin cannot swallow it, checks one task with `tdd CHANGE ID`, matches archives by their exact date prefix, accepts `gone` only on exit 1, `dup-of` only within one sprint task, refuses a grep anywhere in a command and a command repeated after normalizing `./`, finds the fix at the last same-scope commit (a `!` subject included), and keeps its throwaway worktree inside its own temporary directory (test: sh tools/v2_test.sh tdd2)
- [x] 5.2 `pr` refuses a title with a newline and accepts a dot inside one; `sprint-check` refuses a repeated task number; `outcome` appends a deferred task once however often it runs (test: sh tools/v2_test.sh checks2)
- [x] 5.3 `open` prints the open and the done task counts, so a start that adds a task while closing one counts as progress (test: sh tools/v2_test.sh open2)
- [x] 5.4 `stages CHANGE` prints the check stages a change needs: the build and the Ruby tests only when it touches carat code, else the docs lint, the gates, and the tools tests when tools changed (test: sh tools/v2_test.sh stages)
- [x] 5.5 the workflow validates its args, runs main's copy of tools/v2.sh, links the toolchain into the worktree tmp/.v2-CHANGE, verifies one stage and one task per runner call, reads the exit code the shell appends, reviews again before every push, loops the findings round, commits a merge of main with the trailer, runs the gates before the push, pushes HEAD to the branch, and names the worktree to the merger (test: sh tools/v2_test.sh wiring2)
- [x] 5.6 `tools/v2_guard.sh` limits the v2 agents' commands (the reviewer to reading, the runner to the workflow's commands, the merger to `wait`, `message`, and reading the head), wired as each agent's hook; the merger merges only the head it checked (test: sh tools/v2_test.sh guard)
- [x] 5.7 the docs match the code; CLAUDE.md keeps the planner's "never splitting or reordering against them"; the contributor may stop on a finding that weakens a gate (test: sh tools/v2_test.sh docs2)

Notes on this change's own proofs: 2.2's and 4.2's tests passed at their red commits (the workflow and the docs landed before them), which `tdd` refuses; they are kept as recorded here.

## 6. Reviews and archive

- [x] 6.2 the reviewer, contributor, and planner hooks run v1's agent_guard.sh (read, and contributor with the file tools); v2_guard.sh keeps the runner and the merger, sees a push behind any git option, anchors the runner's push, and checks the merger's merge call (squash, its head, the archived pr.md's message); the merger waits with a 600000 ms timeout; the reviewer is told it only reads (test: sh tools/v2_test.sh guard2)
- [x] 6.3 tdd runs test commands with the worktree's toolchain and refuses an id it did not check; stages runs tools-test with carat code; open takes a change name, open or archived; pr reads the title from $V2_STATE/title (test: sh tools/v2_test.sh checks3)
- [x] 6.4 the workflow runs main's tools from a copy fetched at Prepare, counts tasks by change name, verifies again after a late review's fixes, needs a clean tree before pr and stages only pr.md, gates pr.md again before a later push, and passes the title as a file (test: sh tools/v2_test.sh wiring3)
- [x] 6.5 a late verify that fails is fixed and verified again before the push, at most 3 times; the push needs HEAD at the reviewed head; the merge call's title must be pr.md's title and its number, and an option before the runner's push is refused (test: sh tools/v2_test.sh round3)
- [x] 6.6 the planner and the contributor are told only commands their guard runs, the contributor leaves the title in the title file, the runner runs from its starting directory, and the docs give pr and open as the code takes them (test: sh tools/v2_test.sh docs3)
- [x] 6.7 the merge guard reads pr.md from the merged commit of a listed worktree; a head that is not 40 hex digits stops the run; after a merge of main the reviewers are pointed at the branch's own commits; the first push runs again after a restart; the 5 rounds count per review cycle (test: sh tools/v2_test.sh round4)
- [x] 6.8 a re-review is narrowed to the branch's commits only when every merge brought in main's; verify empties the confirmed ids first; sprint and plan together, or a branch preflight push refuses, stop the run at once; the contributor commits its fixes after the reviews, never the body or the title (test: sh tools/v2_test.sh final)
- [x] 6.9 the v2 tests find this change's design open or archived; pr ends pr.md with a newline, so the squash message keeps its blank line; stages builds for the docs the Ruby tests read and runs tools-test for every path the tools tests read; the merge call's owner and repo are origin's (test: sh tools/v2_test.sh round7)
- [x] 6.10 a re-review is narrowed only while the reviewed head is still an ancestor of HEAD, so a rewritten history is reviewed whole (test: sh tools/v2_test.sh round8)
- [x] 6.11 the contributor reviews each round with the built-in security-review and code-review skills, without editing, and the v2-reviewer agent is removed (test: sh tools/v2_test.sh review2)
- [x] 6.12 the contributor runs the review loop itself before archiving: the security-review and code-review skills, every finding a task added with the OpenSpec update step and applied test first, then both again, at most 5 rounds; the workflow archives only on a clean loop with no open task (test: sh tools/v2_test.sh review3)
- [x] 6.1 Security review and code review of the diff again after round 1, every finding a task here with its red test, until both are clean (test: sh tools/v2_test.sh)
