chore(plans): plan plans-into-changes, the first plan.md

## Summary

Plans D2, plans-into-changes, as the first plan.md the planner writes under the plans-as-changes layout, with no code change. D1 moved every plan into its change, and the 17 pending sprint files, two finished ones, and every citation of docs/sprints/ still need to follow, so this plan lists that work as three tasks for a later delivery.

---

## Changes

- Add openspec/changes/plans-into-changes/plan.md, three tasks in the order of the request: move the 17 pending sprint files into their changes, delete the two finished sprint files and docs/sprints/, then rewrite every citation of docs/sprints/ with a guard row
- Add the change's .openspec.yaml with skip_specs set to true and a short proposal.md naming the plan and its branch chore/plans-into-changes
- Add the archived change 2026-12-14-plan-plans-into-changes with its proposal, design, and tasks, whose one task is the plan itself, checked by plan-check

---

## Testing

- Run sh tools/workflow.sh plan-check plans-into-changes, which prints plan: ok, 3 tasks
- Run the security review of the diff, which reported no finding
- Run the code review of the diff, which reported no finding
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, which passes

---

## Notes

The plan changes no editor behavior and no code, so it has no delta spec. The 17 sprint files, docs/sprints/, and the citations move only when the plan is delivered. CLAUDE.md stays unchanged, since D1 already made its edits.
