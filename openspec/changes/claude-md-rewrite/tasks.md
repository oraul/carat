# Tasks

## 1. CLAUDE.md

- [x] 1.1 CLAUDE.md is the short version: the project, the hard rules and where they are checked, git, workflow v2, and the commands, within a 4096-byte budget (test: sh tools/v2_test.sh claude)
- [x] 1.2 [review] the Makefile's docs-lint help gives CLAUDE.md's 4 KiB budget (test: sh tools/v2_test.sh makehelp)
- [ ] 1.3 [review] CLAUDE.md keeps the tier-alias model rule, the commit types and the breaking-change mark, and the branch-name limits; the README and docs/workflow-v2.md name v2 as the workflow (test: sh tools/v2_test.sh claude2)

## 2. The moved text

- [x] 2.1 docs/conventions.md holds the Stack, Layout, Commands, and Coding conventions sections, the code map's Rules lines point to it, and the v2 contributor has its table of contents (test: sh tools/v2_test.sh conventions)
- [x] 2.2 docs/pull-requests.md holds the Pull request description standard, the docs lint reads its example, and v2 points to it (test: sh tools/v2_test.sh prdoc)
- [ ] 2.3 [review] the moved docs are whole and stand alone: the pull request example with its closing fence, the OpenSpec rules in docs/conventions.md, no reference to context left behind, and tests that read no old commit (test: sh tools/v2_test.sh moved2)
- [ ] 2.4 [review] the files that cited CLAUDE.md's moved sections point at docs/conventions.md, and no doc cites a CLAUDE.md section that is gone (test: sh tools/v2_test.sh refs)

## 3. Records

- [x] 3.1 docs/sprints/deferred.md records the removal of the origin fingerprint pin once v2 is complete (test: sh tools/v2_test.sh deferred)
