# Design

## Context

Workflow v2 merged beside v1 (`chore(workflow): add workflow v2 beside v1`), and CLAUDE.md was rewritten for v2 alone. v1's files still stand and still cost: `tools/tools_test.sh` spends most of its cases on the run state, and the code map, the README, and the conventions describe a pipeline no one runs.

## Decisions

- One OpenSpec change with one task per theme: the process files, the tools, the gates, the records, and the docs. Each task's test is a group of `tools/v2_test.sh` that fails while the v1 file or text stands.
- `tools/agent_guard.sh` keeps every form: v2's contributor and planner hooks fetch it from main and run its contributor profile; only its refusal text changes, to name v2's runner and the removed run state. Its tools test cases stay; the ones that set up a run state now write the two lines the merge hook reads (`pushed`, `gated`) themselves, and the ones that read a v1 agent's hook read a v2 agent's, or go when they test only a v1 agent's hook.
- `tools/open_pr.sh` keeps `write`, `message`, `read`, `gate`, `rule`, and `open`; the open-pr Action runs `rule`, `read`, `gate`, and `open`. Only `wait`, which read and wrote the run state, goes.
- `tools/gates.sh` keeps `trailer`, `content`, `snapshots`, `docs`, `scenarios`, `cases`, `attribution`, `pr-body`, `origin`, and `static`; v2 runs `origin` before and after each fetch of main, then `static`, and `pr-body`, and the open-pr Action `pr-body` through `open_pr.sh gate`.
- The docs lint keeps the queue check, since the queues stay as the v2 planner's input, but no longer widens it on a change to `docs/sprints.tsv`; the histories check goes with the histories.
- `tools/rules.sh` drops the removed records from `RECORDS_RE`, so a file of that name would count as code again.
- The backlog files and the archived OpenSpec changes are history and stay as written, apart from the backlog files whose subject file is removed.

## Risks

- A v1 session still running when this merges loses its tools; none runs, since v2 is the workflow.
- `tools/agent_guard.sh` keeps v1's profiles (read, merger, close, runner) as dead text until a later change trims it with the origin fingerprint pin.

## How this change is pushed

This change is pushed from the main session, not through deliver-v2: deliver-v2 gates its push with main's copy of `tools/gates.sh`, whose `static` still runs the findings gate this change removes along with `docs/findings/`. CI runs no gates, since a pull request's checkout lacks the history they read; the main session runs the branch's own `make stages`, its gates among them, before each push. A gate that kept backlog entries in place was tried in review and dropped again: each round found a new way around it, and the user asked for v2 to stay simple; the conventions say only the planner moves entries and the review loop sees any removal in the diff.

## Decisions the reviews keep raising

- The main-session push above is the user's direction for this change, as for the two before it.
- Unenforced backlog removals are an accepted risk: no gate keeps backlog entries in place; the review loop sees any removal in the diff (the user's rule to keep v2 simple).
- The lane isolation of the docs lint is kept on purpose: a branch's local docs lint checks its own lane's queue, both lanes only on main, on a detached head (CI), and on a planner branch, one whose own commits add a sprint file still there or that stages one; an untracked sprint file does not count, so a stray local file cannot widen the check; a stale local origin/main can widen it, never narrow it; and CI catches an edit to the other lane's queue.
- The docs gate's process list names the scripts that define the workflow and its guards; `tools/docs_lint.sh` and `tools/ci_scope.sh` stay off it, since each documents its own rules in its header and the planner tunes the lint's budgets.
- Commits pushed early without a body keep it so: rewording them would rewrite the pushed branch, and the squash message carries the why onto main.
- agent_guard.sh's v1 forms and open_pr.sh's write and message steps wait for the deferred trim, with the rename of v2; only the guard's refusal text changes here.
- A failed merge-gates step stops the run: its fetch and origin gate already retry once inside the step, and a refused key, hook, or origin cannot change by asking the merger again.
