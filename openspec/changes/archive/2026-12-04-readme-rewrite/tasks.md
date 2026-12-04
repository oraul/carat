# Tasks

## 1. Where the README's details land (sprint task 1, readme-rewrite)

- [x] 1.1 Move the build steps and the make target table of README.md to the Commands section of docs/conventions.md, word for word [sprint 1] (test: sh tools/readme_rewrite_test.sh targets)
- [x] 1.2 Move the gates and the document budget paragraphs of README.md to a section of docs/workflow.md, worded for the gates as they will read [sprint 1] (test: sh tools/readme_rewrite_test.sh workflow-docs)
- [x] 1.3 Move the configuration section of README.md to docs/examples.md [sprint 1] (test: sh tools/readme_rewrite_test.sh config-docs)
- [x] 1.4 Move the search, substitute, and global details of README.md to the Search, Substitute, and Global sections of docs/compatibility.md [sprint 1] (test: sh tools/readme_rewrite_test.sh ex-docs)
- [x] 1.5 Move the syntax highlighting, file tree, and icons details of README.md to docs/compatibility.md [sprint 1] (test: sh tools/readme_rewrite_test.sh view-docs)
- [x] 1.6 Move the starting, cursor, leader keys, completion, and command line text of README.md to docs/compatibility.md [sprint 1] (test: sh tools/readme_rewrite_test.sh key-docs)
- [x] 1.7 Move the summary of what carat implements to docs/compatibility.md, saying file finder in place of fuzzy file finder [sprint 1] (test: sh tools/readme_rewrite_test.sh summary-docs)

## 2. The README for people and the checks that hold it (sprint task 1, readme-rewrite)

- [x] 2.1 Rewrite README.md for people in the sprint's order with one Mermaid flowchart, and make the tests that read its old text read the documents that hold it now [sprint 1] (test: sh tools/readme_rewrite_test.sh readme)
- [x] 2.2 Give README.md a byte budget in tools/docs_lint.sh that leaves room for the diagram [sprint 1] (test: sh tools/readme_rewrite_test.sh budget)
- [x] 2.3 Refuse a README.md paragraph past the set length in tools/docs_lint.sh [sprint 1] (test: sh tools/readme_rewrite_test.sh paragraphs)
- [x] 2.4 Refuse in tools/docs_lint.sh a README.md that holds other than one mermaid block naming the planner, contributor, reviewer, and merger, or a link in it [sprint 1] (test: sh tools/readme_rewrite_test.sh mermaid)
- [x] 2.5 Make the README rows of tools/gates.sh, its header, and its tools_test.sh cases require the document that holds the moved text [sprint 1] (test: sh tools/readme_rewrite_test.sh gates)
- [x] 2.6 Make the commit-scopes group of tools/guard_lows_test.sh judge the task scopes of a branch against the tasks.md of the branch's own change in place of the archived security-guards tasks, so make check-stage S=tools-test passes on this branch [sprint 1] (test: sh tools/readme_rewrite_test.sh commit-scopes)

## 3. The backlog of README.md [sprint 1]

- [x] 3.1 Close the entries of docs/backlog/README.md.md the rewrite made obsolete, each as such [sprint 1] (test: sh tools/readme_rewrite_test.sh backlog-closed)
- [x] 3.2 Move the other entries of docs/backlog/README.md.md with their text to the backlog file of the document that holds their text now [sprint 1] (test: sh tools/readme_rewrite_test.sh backlog-moved)

## 4. Findings of review round 1

- [x] 4.1 The make docs-lint row and the workflow budget paragraph omit the README checks (finding: The make docs-lint row and the workflow budget paragraph omit the README checks) [review] (test: sh tools/readme_rewrite_test.sh review-docs-lint)
- [x] 4.2 commit-scopes judges nothing when the branch name does not match a change (finding: commit-scopes judges nothing when the branch name does not match a change) [review] (test: sh tools/readme_rewrite_test.sh review-scopes)
- [x] 4.3 The one backlog entry left in README.md.md names a README line that no longer exists (finding: The one backlog entry left in README.md.md names a README line that no longer exists) [review] (test: sh tools/readme_rewrite_test.sh review-backlog)

## 5. Findings of review round 2

- [x] 5.1 docs/plugins.md still sends the reader to the README for the icon fonts (finding: docs/plugins.md still sends the reader to the README for the icon fonts) [review] (test: sh tools/readme_rewrite_test.sh review-plugins)
