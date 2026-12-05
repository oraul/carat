# Tasks

## 1. The runner's answers (sprint tasks 1, 2, and 8)

- [x] 1.1 Read the run-exit line before a trailing exited-with-code line of the runner [sprint 1] (test: sh tools/workflow_test.sh runner-exit-line)
- [x] 1.2 Run a command once more when its answer holds no run-exit line, failing closed on a second [sprint 1] (test: sh tools/workflow_test.sh runner-exit-retry)
- [x] 1.3 Run tdd detached into a log under the state directory, each runner start waiting on it at most 540 seconds [sprint 1] (test: sh tools/workflow_test.sh tdd-detached)
- [x] 1.4 Count a tdd wait whose output ends in still running as still running whatever its exit [sprint 1] (test: sh tools/workflow_test.sh tdd-still-running)
- [x] 1.5 Run the second attempt in the subshell form, for a runner that drops the brace [sprint 2] (test: sh tools/workflow_test.sh runner-brace-retry)
- [x] 1.6 Give the runner the subshell form to run in the same start, and replay a resume after a retried call [sprint 8] (test: sh tools/workflow_test.sh resume-positional)

## 2. The agent starts (sprint task 3)

- [x] 2.1 Start the contributor once more when it ends without StructuredOutput, a second miss a partial start [sprint 3] (test: sh tools/workflow_test.sh agent-output-retry)
- [x] 2.2 Stop the run naming the agent when another agent misses StructuredOutput twice [sprint 3] (test: sh tools/workflow_test.sh agent-output-stop)

## 3. The ship steps (sprint tasks 4 to 7)

- [x] 3.1 Give verify after a merge of main up to 2 contributor fixes [sprint 4] (test: sh tools/workflow_test.sh merge-verify-loop)
- [x] 3.2 Read the reviewed head when the push runs, not when the push text was built [sprint 5] (test: sh tools/workflow_test.sh push-reviewed-head)
- [x] 3.3 Hand the push's FAIL lines to the contributor, then review, verify, and push again, up to 2 times [sprint 5] (test: sh tools/workflow_test.sh push-gate-fix-loop)
- [x] 3.4 Refresh the gates copy from origin/main before every gate group [sprint 6] (test: sh tools/workflow_test.sh gates-copy-refresh)
- [x] 3.5 Copy the committed pr.md back into body.md and the title file before the push writes pr.md [sprint 7] (test: sh tools/workflow_test.sh pr-body-stale)

## 4. The tdd owner (sprint task 9)

- [x] 4.1 Tell the contributor never to start tools/workflow.sh tdd [sprint 9] (test: sh tools/workflow_test.sh tdd-owner-doc)
- [x] 4.2 Refuse workflow.sh tdd for the contributor profile of the guard [sprint 9] (test: sh tools/workflow_test.sh tdd-owner-guard)
- [x] 4.3 End an earlier detached tdd run of the same change before a new tdd start [sprint 9] (test: sh tools/workflow_test.sh tdd-owner-start)

## 5. The args and the agent files (sprint tasks 10 to 12)

- [x] 5.1 Raise the review limit for one run with args.reviews, recorded in the report [sprint 10] (test: sh tools/workflow_test.sh reviews-arg)
- [x] 5.2 State in contributor.md the one shape of a review task line the settled check reads [sprint 11] (test: sh tools/workflow_test.sh review-task-shape)
- [x] 5.3 Run the contributor on the top short tier alias [sprint 12] (test: sh tools/workflow_test.sh contributor-tier)

## 6. Review round 1.1

- [x] 6.1 A failed tdd proof with empty output is read as a passed verify (finding: A failed tdd proof with empty output is read as a passed verify) [review] (test: sh tools/workflow_test.sh tdd-empty-fail)
- [x] 6.2 A runner start that misses twice is turned into a failed command, so verify and the ship steps hand it to a contributor (finding: A runner start that misses twice is turned into a failed command, so verify and the ship steps hand it to a contributor) [review] (test: sh tools/workflow_test.sh runner-miss-stop)
- [x] 6.3 The runner fallback trigger fires on the trailing exited line that task 1.1 says the runner's tool appends (finding: The runner fallback trigger fires on the trailing exited line that task 1.1 says the runner's tool appends) [review] (test: sh tools/workflow_test.sh runner-fallback-trigger)

## 7. Review round 1.2

- [x] 7.1 start() reports every thrown error as a missed StructuredOutput and drops the error text (finding: start() reports every thrown error as a missed StructuredOutput and drops the error text) [review] (test: sh tools/workflow_test.sh agent-output-error)

## 8. Review round 1.3

- [x] 8.1 pushFixTask tells the contributor to run workflow.sh pr, which its guard refuses (finding: pushFixTask tells the contributor to run workflow.sh pr, which its guard refuses) [review] (test: sh tools/workflow_test.sh push-fix-no-pr)
- [ ] 8.2 A tdd run killed before its run-exit line leaves every wait polling for two hours (finding: A tdd run killed before its run-exit line leaves every wait polling for two hours) [review] (test: sh tools/workflow_test.sh tdd-wait-dead)
