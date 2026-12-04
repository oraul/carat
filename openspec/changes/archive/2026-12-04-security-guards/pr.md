fix(security-guards): guard Skill, pagers, ex ranges, and pastes

## Summary

Closes five security and robustness gaps in the agent guard, the file operations, the ex ranges, the paste path, and the OpenSpec command, and adds the missing ex range forms. The agents' Skill tool was in no hook matcher, a pager key in the git config could run a shell command, a file create checked containment and acted in separate calls, a paste could end itself on a terminal that passes the end mark through, and the OpenSpec command and decoded paths accepted more than they should.

---

## Changes

- Add Skill to the PreToolUse matchers of the contributor and planner agents, and judge it in the contributor profile of tools/agent_guard.sh so only the six openspec skills are admitted
- Add the pager.CMD keys to RISKY_CONFIG in the guard and the origin gate, kept equal on both lines
- Add the ex range forms +N, -N, ;, /pat/, ?pat?, and the marks a to z, and a count before the colon, resolved under a budget as Vim does
- Share one capped number reader, one letter test, one count reader, and one count range between the ex, substitute, and register parsers, and drop the dead members and prose
- Fix create_within in the file ports to refuse a name that is not one name and to create under a parent held by its descriptor, so a parent swapped for a link is caught, with no descriptor left open on a failure
- Fix the key decoder to drop the keys of the same read after a paste end mark, break the line of a pasted newline without the keymaps, and time out a lone prefix of a user binding
- Refactor the key path to decide the mode once after a prompt, call handle once in pump, share one WriteQuitAll, inject the completion and hover requests from the assembly, and allocate less per key
- Fix the gateway path_of to answer no path for a URI that decodes to a control character, and honour OPENSPEC_CMD in tools/spec_validate.sh only for the tools test stub
- Document the new behavior in README.md, docs/compatibility.md, docs/workflow.md, and the code map, and record the swap gap of rename and delete in docs/sprints/deferred.md
- Add the change under openspec/changes/archive with its delta specs, and tests for every task, among them tools/guard_lows_test.sh

---

## Testing

- Run tools/workflow.sh tdd on the change, all 42 tasks confirmed with a failing test commit before each fix and a passing test after it
- Run the security review of the worktree diff in rounds, each finding applied test first as a review task, none left open at the end
- Run the code review of the worktree diff in the same rounds, each finding applied test first as a review task, none left open at the end
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, passes

---

## Notes

The sprint was planned from five Pool items of docs/queue-backlog.md, and the council items, the debugger items, and the lane-guard parts that went with workflow v1 are left out. A rename or delete still has a window between the containment check and the action, since a descriptor form is not known to work in Spinel, and the deferred entry records it.
