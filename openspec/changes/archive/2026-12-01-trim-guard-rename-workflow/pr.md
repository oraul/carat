chore: trim the guard and rename the workflow without v2

## Summary

Trims the contributor guard to the one profile the workflow still runs and renames the workflow, its agents, its tools, and its doc without the v2 prefix. Workflow v1 is gone, so the guard's other four profiles and v1's open_pr steps were dead code, and the v2 prefix marked a difference that no longer exists.

---

## Changes

- Change tools/agent_guard.sh to keep only the contributor profile, dropping the read, close, merger, and runner profiles and every form of a removed v1 tool, with their cases in tools/tools_test.sh
- Remove the write and message steps of tools/open_pr.sh, keeping the Action's rule, read, gate, and open
- Rename deliver-v2.js to deliver.js, the v2 agents to contributor, planner, runner, and merger, tools/v2.sh to tools/workflow.sh, tools/v2_guard.sh to tools/workflow_guard.sh, tools/v2_test.sh to tools/workflow_test.sh, and docs/workflow-v2.md to docs/workflow.md
- Rename the workflow's state, copy, worktree, and temporary paths to build/workflow, .git/workflow, tmp/.deliver-NAME, and workflow-* names
- Keep the origin digest pin in every agent hook, which the change first dropped and then restored by the user's decision
- Keep the guard's refusal of a write to the build directory itself, which holds the toolchain cache every worktree links
- Update CLAUDE.md, the README, the code map, the conventions, the pull request standard, the Makefile, CI's comments, the docs lint, and the OpenSpec config to the new names
- Remove the five one-time v1 migration test groups that the reused agent names break, and record the backlog entries left on removed code in docs/sprints/deferred.md

---

## Testing

- Run make stages (build, docs-lint, dev-build, test-build, test-run, diagnose, bench-budget, metrics, tools-test, gates), all pass
- Run the tools tests, 615 of 615 pass, and the workflow tests, 414 of 414 pass
- Run sh tools/workflow.sh tdd for every task, each confirmed red then green
- Run the security review in 5 rounds; round 1 found that a scheme check standing in for the pin let a bare https, https:PATH, and https::X serve the guard, which the restored pin closes, and rounds 2 to 5 found nothing
- Run the code review in 5 rounds, fixing each real finding test first

---

## Notes

Finish or drop every delivery before merging: a delivery in progress keeps its worktree at tmp/.v2-NAME and state at build/v2/NAME, which the renamed workflow does not find, and its old agents fetch a guard main will no longer hold. This change is pushed from the main session because it renames the workflow and the guard its hooks fetch from main. The commit test(t4-1) has a 74-character subject and stays as pushed; this squash message carries the change onto main.
