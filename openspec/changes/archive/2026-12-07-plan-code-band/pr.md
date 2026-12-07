docs(plan): plan the code band sprint, the padded band

## Summary

Plans the code band sprint, the padded band, as one sprint file of five tasks on track B, so the deliver workflow can later make the Markdown reading view's code bands look whole and aligned. The bands today show page-coloured holes behind highlighted tokens, a ragged right edge on wide blocks, and no inset or padding around the code, and the user decided on 2026-12-07 to apply the council's recommendation, candidate C. This change plans work only and changes no editor behavior.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261207T171431Z.md with five tasks in the user's order: the band-ground fix on its own, one band width with two-cell insets and a hanging-indent wrap, fill-only band rows above and below the code, a cursor-line index of its own at 256 colours, and the design rule text with delta specs
- Record the user's decision in its own words in the Decisions of docs/queue-feature.md, and shorten two older lines whose words their sprint files keep
- Add a note to the Decisions of the mermaid-diagrams sprint and the motion sprint that they follow this sprint and take its band rule, with their scope unchanged
- Add tools/code_band_plan_test.sh, which pins the corrected Where line of task 3 and the corrected cursor-line step wording of task 4, and wire it into tools/tools_test.sh
- Document the new test script in docs/codebase-map.md
- Fix two review findings in the sprint file: task 3 now names test/domain_reading_code.rb among the files it breaks, and task 4 now says 233 is darker than the page where 235 is lighter
- Archive the plan-code-band OpenSpec change with its proposal, design, and tasks

---

## Testing

- Run the sprint check on the new sprint file, which reports ok with 5 tasks
- Run sh tools/code_band_plan_test.sh, the where and step groups pass
- Run the gates origin check, which passes
- Run the security review of the diff by the reviewer agent, which found nothing to report
- Run the code review of the diff by the reviewer agent, which found two wording findings in round 1, both fixed test first, and none in the last round

---

## Notes

The sprint is delivered later by its own workflow run. The test script tools/code_band_plan_test.sh is dropped when the code band sprint is delivered, together with its tools_test cases and its docs/codebase-map.md line. The change has no delta spec because no editor behavior changes.
