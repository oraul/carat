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

## 5. Reviews and archive

- [ ] 5.1 Security review and code review of the diff, every finding a task here with its red test, until both are clean (test: make stages)
