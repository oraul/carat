# Design

## Context

The user's decision gives the conditions. The council's files hold the exact rules, columns, and measurements. Those files are temporary, so the sprint file copies in every value, rule, formula, column number, and test row a task needs, and it names no council report. The edge-case document the rows are built from is also copied into the sprint file, under task 2. No backlog entry, queue line, or deferred entry holds the item. Its Source is the user's decision, and its Entry is the decision's text with the council's rules.

## Decisions

- One sprint file and five tasks, in the decision's order:
  - Task 1, the band-ground fix, is on its own as the decision asks. It changes no rule text.
  - Tasks 2 to 4 are conditions 2 to 4.
  - Task 5 is the rule text. It is last, but the whole sprint merges as one pull request, so the code and the text that describes it land together.
- Each task has its own test file, so the tdd check never runs a command that two tasks share:
  - `test/domain_reading_band_ground.rb`;
  - `test/domain_reading_code.rb`;
  - a new `test/domain_reading_band_pads.rb`;
  - a new `test/domain_theme_cursor_line.rb`;
  - a new `tools/code_band_docs_test.sh`.
- Below 80 columns the band and code follow candidate C's formula as written ("the code from band+2 to band end-2"). At 60 columns the code is at 4..55. At 80 columns and wider that is m..e, the decision's columns.
- The council named no 256 index for the cursor line, so the planner computed one by a rule that task 4 writes out. The index must:
  - differ from BG's and BAND's index;
  - be neutral or warm;
  - keep color-themes' cursor-line contrast at 256 colours.

  The rule gives 233 in carat-dark and 230 in carat-light. 236 and 254 fail the contrast rule, and they are RAISE's indexes. The task names the cost: in carat-light the cursor line is barely visible on the page at 256 colours. The delivery recomputes the index over every group, and it follows the rule if the rule gives another index.
- Placement is track B, after look three and before the motion, features, and containers sprints. The mermaid-diagrams sprint on track D also waits for this sprint, because its `diagram · not drawn` band and its drawing D take the new band.
- Two sprint files that are already written each gain one note in their Decisions line, as earlier plans have done. Their tasks are not changed.
- The feature queue's lane budget (6976 bytes) had 30 bytes free. Two older lines are shortened, and nothing is lost:
  - the Glass warm bullet now points to the palette sprint's Decisions for the user's words about who carat is for;
  - the synchronized output bullet now points to look one for its words.

## Risks

- The delivery starts after look three merges, so its Where lines (at main 1298ce2a) may move by then. It triages them against main as it then stands.
- Pad rows cost 2 rows per block. The user accepted this with the recommendation.
