# Tasks

- [ ] 1.1 v1's workflows, agents, and commands are gone, and the tests and docs that read them read v2's (test: sh tools/v2_test.sh v1-process)
- [ ] 1.2 tools/run_state.sh, tools/lane_facts.sh, tools/brief.sh, and tools/ci_wait.sh are gone with their tools test sections, and tools/open_pr.sh has no wait step (test: sh tools/v2_test.sh v1-tools)
- [ ] 1.3 tools/gates.sh keeps only the gates v2 and CI run, static without findings (test: sh tools/v2_test.sh v1-gates)
- [ ] 1.4 v1's records are gone: goals, the brief standard, the contributor notes, the findings, the sprints and metrics histories, the backlog files of removed files, and the queue items about v1 (test: sh tools/v2_test.sh v1-records)
- [ ] 1.5 the README, the code map, the conventions, the workflow doc, the Makefile, the docs lint, the rules, and the OpenSpec config name no removed file (test: sh tools/v2_test.sh v1-docs)
