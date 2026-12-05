# Design: run the contributor on the middle tier again

## Tests

Each task names a group of its own in tools/workflow_test.sh, written to fail before its fix, and each group is in the default list, so `make check-stage S=tools-test` holds it. No row names a tier: tier_place reads TIERS of tools/rules.sh and prints a place, and the doc rows read phrases.

## The agent file (theme 1: sprint task 1)

In group contributor-tier the row "contributor-tier: the contributor runs on the top short tier alias, the last of TIERS" becomes "contributor-tier: the contributor runs on the middle short tier alias, the same as the reviewer", expecting `^place 2 of 3$` from `tier_place contributor`; it fails while the model: line reads the top alias. The other rows of the group stay: the model line matches MODEL_LINE_RE, effort high, the reviewer on the middle tier, the runner and the merger on the smallest. The fix changes only the model: line of `.claude/agents/contributor.md` to the alias reviewer.md reads; the user decided this edit under .claude/ in the sprint's Decisions.

## The docs (theme 2: sprint task 2)

The sprint puts the doc rows in group contributor-tier, but `workflow.sh tdd` refuses a command another task of the change also names, so task 2 gets a group of its own, contributor-tier-docs, named after the sprint task's heading. Its first row finds in step 2 of docs/workflow.md the sentence that the contributor runs on the same short tier alias as the reviewer, with the reason that the user measured the top tier delivering in about the same time at a much higher cost. Its second row finds no line saying the contributor runs on the top tier in docs/workflow.md, docs/codebase-map.md, .claude/agents/contributor.md, openspec/specs, README.md, and the shell files of tools/; its pattern is built from pieces so the test file never matches itself, and the sprint files and the archive are not read. The grep at the start of the delivery found no such sentence, so the second row passes before the fix and the first row makes the group red.

## The cases gate

The cases gate of tools/gates.sh asks a branch that changes code of tools/workflow_test.sh to add an expect case to tools/tools_test.sh. The fix of task 2.1 adds one line there that runs both groups, contributor-tier and contributor-tier-docs, beside the workflow lines that run named groups, so `make gates` passes once theme 2 lands; theme 1 alone leaves that gate red.
