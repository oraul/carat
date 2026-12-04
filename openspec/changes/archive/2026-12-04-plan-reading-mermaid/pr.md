docs(plan): plan the reading view and mermaid sprints on track d

## Summary

Plans three sprint files on a new track D, the Markdown reading view's look, its navigation, and Mermaid diagrams, and moves the queue items and backlog entries they take. The user decided two design councils on 2026-12-04 and asked for the three sprints in that order, with the async port kept in mind for every piece of work longer than a frame. This change plans work only and changes no editor behavior.

---

## Changes

- Add the reading view look sprint with 13 tasks: a calm page with a centred measure, tone instead of boxes, and the place kept
- Add the reading view navigation sprint with 6 tasks: heading jumps, links, and search of the drawn text
- Add the Mermaid diagrams sprint with 15 tasks: an engine in core behind a format-neutral reader seam, drawn through the async port in slices
- Move the queue items markdown-reading-e, mermaid-spike, mermaid-flowchart, and mermaid-sequence of docs/queue-feature.md into the sprints, and record track D and its order there
- Remove the backlog entries of docs_text.rb, markdown_text.rb, format_docs.rb, and toggle_reading.rb that the sprints now carry
- Add tools/reading_mermaid_sprint_test.sh, which checks that look task 6 names the rows part of the periodic findings entry, wired into tools/tools_test.sh and docs/codebase-map.md
- Archive the plan-reading-mermaid OpenSpec change, which has no delta spec

---

## Testing

- Run sh tools/workflow.sh sprint-check on each of the three sprint files, all pass with 13, 6, and 15 tasks
- Run sh tools/reading_mermaid_sprint_test.sh rows, passes
- Run the tools test suite (sh tools/tools_test.sh), 742 of 742 checks pass
- Run the security review of the worktree diff, the final round has no finding
- Run the code review of the worktree diff, one finding in the first round (look task 6 omitted the rows part in its Accepted when), fixed test first as task 4.1, and the final round has no finding

---

## Notes

None
