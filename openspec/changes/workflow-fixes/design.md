# Design

## Context

The sprint file `docs/sprints/sprint.20261203T134754Z.md` has seven tasks in the user's order: `merge-standalone`, `review-settled`, `review-both-skills`, `resume-at-head`, `body-gate-words`, `verify-one-tdd`, `tdd-real-red`. All come from the user's request alone. Every task's test is a group of `tools/workflow_test.sh` that fails before its fix.

## Decisions

- Five themes, in the order of the code they touch: (1) the merge, task 1: `merger.md`, `deliver.js`'s merger prompt, `workflow_guard.sh`, `settings.json`, the docs; (2) the review, tasks 2 and 3: the review start in `deliver.js` and `contributor.md`; (3) verify, tasks 4 and 6: the runner commands of `deliver.js`; (4) the body, task 5; (5) tdd's red, task 7: `workflow.sh`. A start applies one theme.
- Each task is a group of `tools/workflow_test.sh`, named in its test command and added to the default list; no command repeats. The rows of other groups that name `mcp__github__`, the ids call, or the head numbering are rewritten in the red commit of the task that changes them.
- The merge call is one line with no `cd`, redirect, or other command, so the allow rule `Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge *)` matches: `gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA -f commit_title='TITLE (#NUMBER)' -F commit_message=@tmp/.deliver-NAME/build/workflow/NAME/message`. The title is single-quoted, so the guard refuses a title holding a single quote. The message file is written by an earlier call, `cd tmp/.deliver-NAME && sh ../../.git/workflow/NAME/tools/workflow.sh message NAME > build/workflow/NAME/message`, a form the guard admits for that one path; the merge call's guard compares the file byte for byte with the message of the archived `pr.md` at the head (its body without the title, then a blank line, then the trailer), so nothing else can be merged.
- The merger's reads move from the retired `mcp__github__` tools to `gh api -X GET` forms of four shapes (the open pull request of the branch in origin's owner, a pull request, the check runs of a head, a job's log), each in origin's repository and refused with any other word. The sprint says GitHub is reached with `gh api` REST only, and the merger could read nothing else once its tools are dropped; the guard still refuses `gh` to the runner and every other form to the merger.
- `settled` is a list of the same finding records as `security` and `code`; a review start lists there the findings it closed as a task with its reason, or that sit under the change's `## Decided by the user`, and only the findings still open stay in `security` and `code`. The gate stops on a nonempty `security` or `code` and reports `settled` in its report line.
- A review start that ran only one skill returns `stopped` with `skills` naming those it ran to the end and `question` saying so. The script starts the review again, labelled `contributor: review N again`, at most 3 times, then stops with the question; a stop whose `skills` hold both is a question for the user and stops at once.
- The script reads HEAD once before verify and before the push steps and writes it into each tree-dependent command as a leading `: head SHA &&`, a no-op that changes the command text, so a resume replays no cached result of an earlier head. The head read costs one runner call before verify.
- Verify's tdd call is `tools/workflow.sh tdd CHANGE`, which empties the confirmed file itself; a refused task's line stays in the output verify returns, the confirmed lines dropped.
- tdd keeps the output of a test it ran and refuses a red whose output holds a cannot-load, no-such-file, or cannot-open message and no `FAIL` line, since an assertion that failed prints its own row.

## Risks

- A whole-change tdd run is one runner call with the runner's 10 minute Bash timeout; a change of many slow `make test-one` proofs could pass it, and the run then fails closed with no exit line.
- The head read is a runner call: a resume still replays a cached head if the script's earlier calls are all unchanged, so the live run starts at the first call whose text changed. The command text now carries the head every later step reads.
