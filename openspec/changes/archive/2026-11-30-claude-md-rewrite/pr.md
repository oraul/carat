docs(claude): rewrite CLAUDE.md short for workflow v2

## Summary

Rewrites CLAUDE.md from 30,718 to about 2,600 bytes so it holds only what every session must obey: what carat is and what to read first, the hard rules and where they are checked, the git formats, workflow v2, and the commands. Most of the old file was the v1 delivery machinery and restatements of rules held elsewhere, and every session read it whole; the code rules and the pull request standard move word for word to their own documents.

---

## Changes

- Rewrite CLAUDE.md to five short sections, the hard rules stating they are checked before the pull request opens and before the merge, and hold it to a 4096-byte docs-lint budget
- Move the Stack, Commands, Layout, Coding conventions, and OpenSpec sections to docs/conventions.md, keeping the make-only and hooks rules, and point the code map, the architecture, the Spinel notes, and the v1 quality reviewer there
- Move the pull request rules and the description standard with its example to docs/pull-requests.md, which the docs lint's wrap check and the v2 contributor and workflow now read
- Give the v2 contributor a table of contents of the conventions and let the v2 planner read the deferred list
- Change the docs gate so a make target needs CLAUDE.md or docs/conventions.md, an agent, command, or workflow file CLAUDE.md or docs/workflow-v2.md, and a process change any of the three
- Run the tools tests when the docs the v2 tests read change, and run preflight push on every push of deliver-v2
- Remove the tools test cases that checked v1 text inside CLAUDE.md, and name v2 the delivery workflow in the README and docs/workflow-v2.md
- Record in docs/sprints/deferred.md the removal of the origin fingerprint pin once v2 is complete

---

## Testing

- Run sh tools/v2_test.sh, 276 of 276 pass
- Run sh tools/v2.sh tdd for all 15 tasks, each confirmed with its red commit failing and its fix passing
- Run the security review of the committed diff in four rounds with the built-in security-review command, no findings in any round
- Run the code review of the diff in three rounds with the built-in code-review command, every finding fixed with its own red test, the v1 citations left for the v1 removal
- Run make build and every fast stage (docs-lint, dev-build, test-build, test-run, diagnose, bench-budget, metrics, tools-test with 2514 of 2514 cases, gates), all pass

---

## Notes

The security review rule left CLAUDE.md by the user's decision: the contributor's review loop runs it. The v1 workflow's own files still cite CLAUDE.md sections that are gone; the user decided to remove v1 entirely in the next change, which also takes those citations. The main session built this change by hand at the user's request.
