# Tasks

## 1. tdd lets tasks share one test command

- [x] 1.1 Confirm a command several tasks share by the parent of each red commit [sprint 1] (test: sh tools/workflow_test.sh tdd-shared)

## 2. The docs say the shared rule

- [x] 2.1 Say the shared command rule in the tdd sentence of docs/workflow.md and the tdd header of tools/workflow.sh [sprint 2] (test: sh tools/workflow_test.sh tdd-docs tdd-header)

## 3. Review round 1

- [x] 3.1 Stale comment: the owner lookup no longer exists (finding: Stale comment: the owner lookup no longer exists) [review] (test: sh tools/workflow_test.sh tdd-comment)
- [x] 3.2 reviewer.md still lists a reused test command as a code review finding (finding: reviewer.md still lists a reused test command as a code review finding) [review] (test: sh tools/workflow_test.sh tdd-reviewer)
- [x] 3.3 proposal.md Out of scope still says reviewer.md is not changed (finding: proposal.md Out of scope still says reviewer.md is not changed) [review] (test: sh tools/workflow_test.sh tdd-proposal)
- [x] 3.4 tools_test.sh registers tdd-shared, tdd-docs and tdd-header but not the review groups tdd-comment and tdd-reviewer (finding: tools_test.sh registers tdd-shared, tdd-docs and tdd-header but not the review groups tdd-comment and tdd-reviewer) [review] (test: sh tools/workflow_test.sh tdd-registry)
