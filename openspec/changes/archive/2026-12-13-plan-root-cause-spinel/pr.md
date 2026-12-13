docs(sprints): fold the root cause council into compile-root-cause

## Summary

Folds the root cause council of the compile into the compile-root-cause sprint, which grows from 5 tasks to 9, and into the Spinel bump sprint, which gains the alias task C4. The compile is slow because Spinel types every loaded node on every fixpoint sweep and carat loads its whole library into 401 of 416 tests, so the sprints now plan the narrowing of requires, the typed key_of inputs, and the Host#read_buffer signature that follow from the council's measurements.

---

## Changes

- Amend docs/sprints/sprint.20261211T110417Z.md to nine tasks in delivery order: the root cause, narrow requires, typed key_of inputs, Host#read_buffer, the balloon fixes, the build wiring, the upstream list, the shards, and the plugins out of carat.rb.
- Amend docs/sprints/sprint.20261210T134632Z.md so the bump delivers task 5, dropping the alias at test/domain_messages.rb:9 that the newest pin miscompiles.
- Add tools/compile_root_cause_sprint_test.sh, a wording test for the sprint, and wire it into tools/tools_test.sh and docs/codebase-map.md.
- Add the archived OpenSpec change plan-root-cause-spinel with its proposal, design, and tasks, with no delta spec because no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh sprint-check on both amended sprint files, both pass with 9 and 5 tasks.
- Run sh tools/compile_root_cause_sprint_test.sh keyof, passes; it failed before the line number fix of task 3.
- Run the security review of the worktree diff, no finding.
- Run the code review of the worktree diff, one finding, that task 3 names line 62 where the key_of input is at line 61, fixed test first in task 3.1 and then settled.
- Run the BASE=origin/main sh tools/gates.sh pr-body check on this body, passes.

---

## Notes

None of the sprint tasks is delivered here: this change only plans, and touches docs/sprints and openspec, so it does not overlap rbs-tests, which touches test, bench, and bin. The council measured in scratch files and committed nothing; Spinel patches S1 to S5 are written to be offered upstream and never pinned from a fork.
