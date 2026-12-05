# Proposal: harden the workflow's resume and recovery

## Why

The user's request of 2026-12-04 planned this sprint (docs/sprints/sprint.20261204T180731Z.md) first in line: the orchestrating session met twelve defects of `.claude/workflows/deliver.js` while running deliveries on 2026-12-04 and patched each in a temporary session copy. Every one of them stopped a run, re-ran an hour of work on a resume, or undid committed work: a runner answer without its run-exit line failed closed, a dropped brace gave a syntax error on every attempt, an agent that ended without StructuredOutput threw and ended the run, the merge path had no verify fix loop, a push gate main gained after the review stopped the push, the gates copy was never refreshed on a resume, a resume rebuilt pr.md from an older body.md, a retry shifted the positional resume, a contributor started tdd itself and clobbered the workflow's run, the review limit was raised by editing the script with a change's name, the one shape of a `[review]` task line lived only in a prompt, and the contributor ran on the middle tier. The general fixes are ported, the one-off lines are not.

## What Changes

- The runner's answers (sprint tasks 1, 2, 8): the run-exit line is read before a trailing "[exited with code N]" line the runner's tool appends; a command whose answer holds no run-exit line runs once more, its second attempt in the subshell form `( CMD; ); echo "run-exit=$?"`, and a second such answer fails closed; the runner is given that subshell form to run itself in the same start when the first form prints no run-exit line, so the common slip costs no extra agent call; tdd runs detached into a log under the change's state directory, each later runner start waiting on that log at most 540 seconds, up to 14 waits, and a wait whose output ends in "still running" counts as still running whatever its exit.
- The agent starts (sprint task 3): an agent that ends without StructuredOutput is started once more with the same prompt; a second miss of the contributor counts as a partial start, and a second miss of any other agent stops the run with a reason naming it.
- The ship steps (sprint tasks 4 to 7): verify after a merge of main gets up to 2 contributor fixes; FAIL lines of a push go to the contributor, then the late review, verify, and the push run again, up to 2 times, at the first push and after a merge of main, the push's head check reading the reviewed head when it runs; main's tools are archived into `.git/workflow/CHANGE` again before every gate group; the push copies the committed pr.md back into body.md and the title file before it writes pr.md, so a resume never undoes a pr.md fix.
- The tdd owner (sprint task 9): `.claude/agents/contributor.md` says never to start `tools/workflow.sh tdd`, the contributor profile of `tools/agent_guard.sh` refuses it, and the detached tdd start ends an earlier detached run of the same change, never its own process group.
- The args and the agent files (sprint tasks 10 to 12): an args field `reviews` raises the review limit for one run, recorded in the report; contributor.md states the one shape of a `[review]` task line the settled check reads; the contributor's model line reads the top short tier alias.

No editor behavior changes, so the change has no delta spec.

## Documents

- docs/workflow.md: updated with each task that changes a step it describes
- CLAUDE.md: unchanged, no hard rule, command, or make target changes; the workflow's steps keep their names and order
- README.md: unchanged, it names the agents and the review limit of 10 rounds, which stays the default; args.reviews is a per-run grant the user gives the orchestrating session, described in docs/workflow.md
- docs/codebase-map.md: unchanged, no file is added, moved, or removed

## Out of scope

The one-off lines of the session copy: the review limit raised for one change by name, the scopeNote text about one change's guard test, the reword of long commit subjects added for one branch, the fixed log path of one change's tdd run, the counter that re-ran one change's third count, the tier chosen per change in the script, and the raised ship count. Nothing under carat/ changes.
