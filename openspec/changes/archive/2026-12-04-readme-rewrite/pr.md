docs(readme): rewrite the README for people and lint it

## Summary

Rewrites README.md for people, with what carat is, a three-command quick start, what it does today, first steps, where the other documents live, and one flowchart of how it is built with AI. The old README was written for agents, at 47 KB with a 4,865 byte summary paragraph, so a visitor could not tell what carat is or how to start it. The details move word for word to the documents that own them before the rewrite, and the docs lint now holds the README to a budget.

---

## Changes

- Rewrite README.md in the order of the sprint file with one linkless Mermaid flowchart naming the planner, contributor, reviewer, and merger
- Move the build steps and make target table to docs/conventions.md, and the gates and document budget paragraphs to docs/workflow.md
- Move the configuration section to docs/examples.md, and the search, substitute, global, highlighting, file tree, icons, starting, keys, completion, and summary text to docs/compatibility.md
- Add README.md checks to tools/docs_lint.sh: a byte budget that leaves room for the diagram, a paragraph length limit, and exactly one mermaid block with no link
- Change the docs gate in tools/gates.sh so a default configuration change or a spec change requires the documents that now hold that text instead of README.md
- Fix the commit-scopes group of tools/guard_lows_test.sh to judge task scopes against the tasks of the branch's own change, and to fail when the branch names no change
- Close the obsolete entries of docs/backlog/README.md.md and move the others with their text to the backlog files of docs/compatibility.md and docs/conventions.md
- Document the README checks in the make docs-lint row and the budget paragraph, and point docs/plugins.md to the icon fonts section of docs/compatibility.md
- Add tools/readme_rewrite_test.sh with a group per task, and update the tools tests that read the old README text

---

## Testing

- Run each task test first and see it fail, then see it pass after the fix, and run the tdd step over the branch, which confirmed every task pair
- Run make check-stage S=tools-test, which passes on this branch
- Run the static gates with tools/gates.sh, all pass
- The security review reported no open finding on the final round
- The code review raised four findings over two rounds, each applied test first as tasks 4.1, 4.2, 4.3, and 5.1, and the final round had none

---

## Notes

No editor behavior changes, so the change has no delta spec and CLAUDE.md is unchanged. The three tests that name README only as a file name and the Makefile default of README.md stay as they are, since the file still exists.
