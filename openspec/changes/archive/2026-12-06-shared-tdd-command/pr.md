feat(workflow): let tdd confirm a command several tasks share

## Summary

The tdd step of the workflow now accepts several tasks that share one test command, as when their rows live in one test file. Before, tdd refused any task whose command another task also named, which stopped the Glass warm round 2 palette delivery; the user decided on 2026-12-06 that sharing is allowed, and since the workflow judges a branch with main's tools the rule must land on main first. A shared command must also pass at the parent of the task's red commit, so each red fails by its own rows and not by another task's pending ones.

---

## Changes

- Change the tdd step of tools/workflow.sh to count the tasks naming a command and, for a shared one, require that it passes at the parent of its red commit besides failing at the red and passing at the fix.
- Remove the refusal that a command is repeated from another task; a command one task names is checked as before.
- Document the shared command rule in the tdd sentence of docs/workflow.md and in the tdd entry of the header of tools/workflow.sh.
- Reword the code review line of .claude/agents/reviewer.md so a reused test command is a finding unless tdd confirms each sharing task.
- Reword the comment above the owners list in tools/workflow.sh, which no longer looks up an owner.
- Register the review groups in tools/tools_test.sh and add the groups tdd-shared, tdd-docs, tdd-header, tdd-comment, tdd-reviewer, tdd-proposal and tdd-registry to tools/workflow_test.sh.
- Add the OpenSpec change shared-tdd-command, archived with skip_specs because no editor behavior changes.

---

## Testing

- Run the test of every task test first, each red failing at its red commit and passing at its fix; tdd confirmed tasks 1.1, 2.1, 3.1, 3.2, 3.3 and 3.4 with exit 0.
- Run the security review of the diff by the reviewer agent: no finding on the guards, scanner or shell handling that the diff touches.
- Run the code review of the diff by the reviewer agent: round 1 gave four findings, closed by the review tasks 3.1 to 3.4 each with its own red test, and the last round gave none.

---

## Notes

None
