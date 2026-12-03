fix(workflow): merge by one guarded call and review by one agent

## Summary

Fixes the merge and the deliver workflow so the merger merges through one guarded REST call, the review gate counts only open findings, and verify runs tdd once. The delivery of the async port showed seven faults: a merge the auto mode classifier refused, a review gate that stopped on settled findings, a review start taken for the end after one skill, cached failures replayed on resume, a body the pr-body gate refused, over an hour of verify spent on one tdd call per task, and a tdd that accepted a red failing only on a missing file. A reviewer agent now does both reviews of the worktree diff each round, since the security-review skill read the main checkout and the code-review skill returned no findings.

---

## Changes

- Add a merger that merges with one gh api squash call, admitted alone by tools/workflow_guard.sh for origin's repository, a listed worktree head, and the archived pr.md title and message file, with a narrowed allow rule in .claude/settings.json beside the denied gh pr merge.
- Add a reviewer agent that does the security review and the code review of the worktree diff each round, changes nothing, and returns findings and settled ones; the contributor applies each finding as a review task test first, for at most 10 rounds.
- Count only open findings at the review gate, and settle a finding only on a ticked review task with a test proof or a title the orchestrating session passes in args.decided, matched by its full title inside the runner command.
- Check in deliver.js that the worktree is clean, HEAD unmoved, and no commit subject over 72 characters after each contributor and reviewer start.
- Carry the current HEAD in the command text of every tree-dependent runner command so a resume runs it live.
- Run tools/workflow.sh tdd once for all done tasks in verify, and refuse a red whose only failure is a missing file or load error that its command names.
- Tell the packaging start the exact words the pr-body gate checks, and refuse in workflow.sh pr a title with a single quote or a branch commit subject over 72 characters.
- Refuse in the contributor profile of tools/agent_guard.sh every write of the merger's message file, which only strengthens that gate.
- Print a passing case of tools/tools_test.sh only when TOOLS_TEST_VERBOSE=1, so a green run fits the runner's output cap.
- Document the merger's calls, the review rounds, verify's single tdd run, and the settled rule in docs/workflow.md, README.md, CLAUDE.md line 28, docs/codebase-map.md, and openspec/config.yaml.

---

## Testing

- Run sh tools/workflow_test.sh, 736 of 736 pass.
- Run sh tools/tools_test.sh, 647 of 647 pass.
- Run the security review, done by the reviewer agent over nine rounds on the worktree diff, each finding added as a review task with its own red test and fixed test first.
- Run the code review, done by the reviewer agent in the same nine rounds, its findings closed the same way; the findings left after the last round are deferred, not fixed.
- Not run here: make stages and the verify step, which the deliver workflow runs after this body.

---

## Notes

The user decided on 2026-12-03 to edit files under .claude/, tools/workflow_guard.sh, tools/agent_guard.sh, and CLAUDE.md line 28 for the review findings, to narrow the allow rule only and never add a project-wide hook, and to raise the review limit to 10 rounds; each is recorded in the change's tasks. Three findings are deferred in docs/sprints/deferred.md: the count of missing titles in the settled check's end line, the removal of a message file's parent directory, and the alignment of the workflow-fixes proposal with the final rules. No gate is weakened and tools/gates.sh and tools/scan_text.sh are unchanged.
