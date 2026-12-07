# Design

## Context

The user's decision lists the conditions. The council's files hold the exact rules, columns, test rows, and measurements, but those files are temporary. So the sprint file copies in every value, formula, column number, and test row a task needs, and it names no council report. No backlog entry, queue line, or deferred entry holds these items. Each task's Source is the user's decision, and its Entry is the decision's text with the council's rules.

## Decisions

- One sprint file with five tasks, in the order the council's page gives: the cut mark, the grep dedent, the split, the left cut, then the step's cells. Each task has its own new test file, so the tdd check never runs a command that two tasks share:
  - `test/editor_finder_preview_cut.rb`;
  - `test/editor_finder_grep_dedent.rb`;
  - `test/editor_finder_thirds.rb`;
  - `test/editor_finder_left_cut.rb`;
  - `test/editor_finder_step_cells.rb`.
- Tasks 1 and 2 come before the split, so their rows are written at main's joint (59 at 120, 79 at 160). The columns that depend on the code width C are given for both splits, and task 3 restates them in its fix commit. The mark's columns are counted from r-2, which the split does not move.
- The split rule is wL = (R - 8)/3, with a floor of 36 so that P >= 34. The step's column stays in the formula, so the joint does not move when task 5 frees that column at 16 colours. The preview takes the freed cell.
- Grep's columns follow look three task 6, whose rule stands. The page's example (path 5-15, numbers 18-20, code 23-38) is for 3-digit line numbers. The sprint also gives the rows for task 6's own 2-digit fixture and for 4- and 5-digit numbers, where the path gives way and the code keeps 23-38. The page does not say how narrow the path may get. The planner wrote "keeping at least its `…` and one cell".
- The left cut keeps the longest tail that starts at a "/" and fits after the `…`. When no such tail fits, it keeps the path's last P - 1 cells. The fixture paths were computed for P 34, 42, and 71.
- The grep dedent must add no allocation per key. A byteslice per shown row on each rebuild counts as one, so the route is the painter's shift through a host call that takes integers. The decision names the grep preview only, so the finder's file preview is left unchanged.
- Task 5 covers the palette too. The palette is the one other float that reserves the step, and the Quiet frames sentence speaks of every float that has one.
- The feature queue had 7 bytes free under its 6976-byte budget. Two older bullets drop quotes that their sprint files keep, the Glass warm bullet and the sweeps two to four bullet, and nothing is lost.

## Risks

- The delivery starts after look three and the code band sprint merge, so the Where lines (at main de8f026f) may move by then. It triages them against main as it then stands.
- Tasks 3 and 4 must ship in one pull request, so that a narrow finder list never ships with a right cut. The sprint is delivered as one pull request.
