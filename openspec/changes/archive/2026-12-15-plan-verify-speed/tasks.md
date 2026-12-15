# Tasks

## 1. verify-speed: a faster verify, CI, and push, with nothing checked less

- [x] 1.1 write the plan of verify-speed (test: sh tools/workflow.sh plan-check verify-speed)

## 2. review findings

- [x] 2.1 The row for the deferred pin fix comes after the fix, not before it (finding: The row for the deferred pin fix comes after the fix, not before it) [review] (test: sh tools/workflow_test.sh plan-deferred-move)
- [x] 2.2 Task 2.1 has no test(t2-1) and fix(t2-1) commits, so the tdd proof refuses it (finding: Task 2.1 has no test(t2-1) and fix(t2-1) commits, so the tdd proof refuses it) [review] (dup-of: 2.1)
