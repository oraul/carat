# Tasks

## 1. The 17 pending sprint files become plan.md

- [x] 1.1 The 17 pending sprint files are moved with git mv to openspec/changes/NAME/plan.md, each passing plan-check with its task count [sprint 1] (test: sh tools/workflow_test.sh plans-into-moved)
- [x] 1.2 Each of the 17 changes has a .openspec.yaml with skip_specs: true and a short proposal.md naming the change, its plan, and its branch [sprint 1] (test: sh tools/workflow_test.sh plans-into-proposals)
- [x] 1.3 Each plan.md equals its sprint file at c9bab128 once its citations of the pending files are mapped to plan.md paths and docs/sprints/deferred.md to docs/deferred.md [sprint 1] (test: sh tools/workflow_test.sh plans-into-mapped)

## 2. docs/sprints/ is deleted

- [x] 2.1 The two finished sprint files and docs/sprints/ are deleted, the group_docs row asserts the directory is absent, and group_plan_delete_files is gone [sprint 2] (test: sh tools/workflow_test.sh plans-into-gone)
- [x] 2.2 tools/plans_as_changes_sprint_test.sh is deleted with its tools_test.sh rows and its codebase-map.md line [sprint 2] (test: sh tools/workflow_test.sh plans-into-oneshot)
- [x] 2.3 Nothing in tools, test, .claude, or carat names the deleted sprint of D1 [sprint 2] (gone: grep -rq 20261214T071526Z tools test .claude carat)
- [x] 2.4 Nothing in tools, test, .claude, or carat names the deleted scan-text-locale sprint [sprint 2] (gone: grep -rq 20261214T075947Z tools test .claude carat)

## 3. The citations of docs/sprints/ and the guard

- [x] 3.1 The guard group sprints-guard, run by default, fails when docs/sprints exists or is tracked, a document holds a backticked docs/sprints path, or a script or test of tools/ or .claude/ holds a docs/sprints path, and its fixtures show each [sprint 3] (test: sh tools/workflow_test.sh sprints-guard)
- [x] 3.2 docs/queue-feature.md names the changes, not sprint files, within its budget [sprint 3] (test: sh tools/workflow_test.sh plans-into-queue-feature)
- [x] 3.3 docs/queue-backlog.md names the changes, not sprint files, within its budget [sprint 3] (test: sh tools/workflow_test.sh plans-into-queue-backlog)
- [x] 3.4 docs/deferred.md cites the pending spinel-bump-three as its plan.md [sprint 3] (test: sh tools/workflow_test.sh plans-into-deferred)
- [x] 3.5 backlog_sweep_test.sh and backlog_sweeps_sprint_test.sh read the plan.md of their sweeps [sprint 3] (test: sh tools/workflow_test.sh plans-into-sweeps)
- [x] 3.6 readme_rewrite_test.sh reads the plan.md of sweeps six to eight [sprint 3] (test: sh tools/workflow_test.sh plans-into-rewrite)
- [x] 3.7 The five groups of workflow_test.sh that grepped docs/sprints for an entry read docs/deferred.md or a plan.md [sprint 3] (test: sh tools/workflow_test.sh plans-into-groups)
- [x] 3.8 The rows and fixtures of workflow_test.sh that named docs/sprints write the pattern split [sprint 3] (test: sh tools/workflow_test.sh plans-into-rows)

## 4. Review findings

- [x] 4.1 The guard misses a path in a fenced code block or in a nested docs file (finding: The guard misses a path in a fenced code block or in a nested docs file) [review] (test: sh tools/workflow_test.sh sprints-guard-fence)
- [x] 4.2 The guard's fence toggle reads only backtick fences, not tilde fences (finding: The guard's fence toggle reads only backtick fences, not tilde fences) [review] (test: sh tools/workflow_test.sh sprints-guard-tilde)
- [x] 4.3 The fence toggle does not pair a fence with its own marker (finding: The fence toggle does not pair a fence with its own marker) [review] (test: sh tools/workflow_test.sh sprints-guard-mixed)
- [x] 4.4 The fence toggle closes a fence on any fence line, whatever its length (finding: The fence toggle closes a fence on any fence line, whatever its length) [review] (test: sh tools/workflow_test.sh sprints-guard-length)

## 5. CI repair

- [x] 5.1 Every by-name group of workflow_test.sh passes in a checkout of two commits, as CI's, which holds no main c9bab128 or 33cf1625 [sprint 3] (test: sh tools/workflow_test.sh plans-into-ci)
- [ ] 5.2 The depth probe of plans-into-ci holds in CI's merge checkout, whose first parent is main [sprint 3] (test: sh tools/workflow_test.sh plans-into-ci-merge)
