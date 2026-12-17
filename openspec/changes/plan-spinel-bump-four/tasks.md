# Tasks

## 1. spinel-bump-four: the fourth Spinel bump

- [x] 1.1 write the plan of spinel-bump-four (test: sh tools/workflow.sh plan-check spinel-bump-four)

## 2. Review round 1

- [x] 2.1 proposal.md lists the tasks in a different order than plan.md numbers them (finding: proposal.md lists the tasks in a different order than plan.md numbers them) [review] (test: awk '/task 5/ { found = 1 } END { exit !found }' openspec/changes/spinel-bump-four/proposal.md)
