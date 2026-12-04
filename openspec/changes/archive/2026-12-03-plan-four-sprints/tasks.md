# Tasks

## 1. The security and guards sprint

- [x] 1.1 write sprint 20261203T220600Z (test: sh tools/workflow.sh sprint-check docs/sprints/sprint.20261203T220600Z.md)

## 2. The features sprint

- [x] 2.1 write sprint 20261203T220601Z (test: sh tools/workflow.sh sprint-check docs/sprints/sprint.20261203T220601Z.md)

## 3. The deferred sprint

- [x] 3.1 write sprint 20261203T220602Z (test: sh tools/workflow.sh sprint-check docs/sprints/sprint.20261203T220602Z.md)

## 4. The containers sprint

- [x] 4.1 write sprint 20261203T220603Z (test: sh tools/workflow.sh sprint-check docs/sprints/sprint.20261203T220603Z.md)

## 5. Review findings

- [x] 5.1 [review] update the change for the finding "Task 2 says the rules.sh edit is alone in its commit, yet the equality test needs agent_guard.sh edited too" (finding: Task 2 of the security sprint must say the change edits the two RISKY_CONFIG lines, tools/rules.sh and tools/agent_guard.sh, together and no other guard line) (test: awk '/^## Task /{t=$3} t=="2:" && /^- Accepted when:/{a=$0} END{exit !(a != "" && index(a,"alone in its commit")==0 && index(a,"together")>0 && index(a,"tools/agent_guard.sh")>0)}' docs/sprints/sprint.20261203T220600Z.md)
