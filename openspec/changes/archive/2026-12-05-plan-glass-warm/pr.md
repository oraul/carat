docs(plan): plan glass warm round 2 and the reading-nav follow-ups

## Summary

Plans Glass warm round 2 as five new sprint files on track B, adds three follow-up tasks to the reading-nav sprint on track D, and sets six code bugs found along the way aside in the deferred list. The user decided the Glass warm council and the design refinement council on 2026-12-05, and the deliver workflow delivers only sprint files, so those decisions need sprints before any of them can land. No editor behavior changes in this pull request.

---

## Changes

- Add the palette sprint (sprint.20261205T113100Z) with 11 tasks, from background detection first and carat-blue to the final dark and light values with seven new roles, the renamed Glass warm design doc, and the floats as frameless tables
- Add look one, look two, and look three (sprint.20261205T113101Z to 113103Z), seven tasks each, covering the grid, gutter, chrome, status bar, float inset and placement, popups, side panels, and list rows
- Add the motion sprint (sprint.20261205T113104Z) with seven tasks, from the step tables and option.motion to the bench scenario and the Motion section, with no eased scrolling as the user asked
- Add tasks 7 to 9 and R7 to the reading-nav sprint for the table rhythm, the reading blocks, and the row ruler, keeping tasks 1 to 6 as they were
- Add six entries to docs/sprints/deferred.md: L11, L15, L16, N3, N8, and N9
- Record the user decisions, the new track B order, and the reading-nav change in the Decisions of docs/queue-feature.md, trimmed to fit its budget
- Add tools/glass_warm_plan_test.sh, which pins the wording the code review corrected, with its refusal cases in tools/tools_test.sh and its line in docs/codebase-map.md
- Add the archived OpenSpec change plan-glass-warm, with no delta specs

---

## Testing

- Run sh tools/workflow.sh sprint-check on the five new sprint files and the reading-nav sprint, all six pass
- Run sh tools/glass_warm_plan_test.sh, groups planned, lines, and title all pass
- Run sh tools/tools_test.sh, 907 of 907 pass
- Run BASE=origin/main sh tools/gates.sh static, every gate passes
- Run the security review on the branch diff, no finding
- Run the code review on the branch diff: its first round found three wording findings, each fixed test first as tasks 7.1 to 7.3, and the following round found no open finding

---

## Notes

The new sprints are planned only, none is delivered here. reading-look stays out since it is in delivery, and the backlog files held for round 2 in docs/queue-backlog.md stay held until round 2 last sprint merges. The eased glide, the landing cue, and synchronized output are left out by decision. tools/glass_warm_plan_test.sh is meant to be dropped once the palette sprint is delivered, together with its tools_test cases and its code map line.
