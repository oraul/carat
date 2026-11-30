# Tasks

## 1. CLAUDE.md

- [x] 1.1 CLAUDE.md is the short version: the project, the hard rules and where they are checked, git, workflow v2, and the commands, within a 4096-byte budget (test: sh tools/v2_test.sh claude)
- [x] 1.2 [review] the Makefile's docs-lint help gives CLAUDE.md's 4 KiB budget (test: sh tools/v2_test.sh makehelp)
- [x] 1.3 [review] CLAUDE.md keeps the tier-alias model rule, the commit types and the breaking-change mark, and the branch-name limits; the README and docs/workflow-v2.md name v2 as the workflow (test: sh tools/v2_test.sh claude2)
- [x] 1.4 [review] CLAUDE.md keeps the rules on asking before a pull request and on the fast stages before a push, and the proposal names the README among the changed files (test: sh tools/v2_test.sh claude3)
- [ ] 1.5 [review] every push of deliver-v2, the one after a CI fix or a merge of main included, runs preflight push, as CLAUDE.md says (test: sh tools/v2_test.sh claude4)

## 2. The moved text

- [x] 2.1 docs/conventions.md holds the Stack, Layout, Commands, and Coding conventions sections, the code map's Rules lines point to it, and the v2 contributor has its table of contents (test: sh tools/v2_test.sh conventions)
- [x] 2.2 docs/pull-requests.md holds the Pull request description standard, the docs lint reads its example, and v2 points to it (test: sh tools/v2_test.sh prdoc)
- [x] 2.3 [review] the moved docs are whole and stand alone: the pull request example with its closing fence, the OpenSpec rules in docs/conventions.md, no reference to context left behind, and tests that read no old commit (test: sh tools/v2_test.sh moved2)
- [x] 2.4 [review] the files that cited CLAUDE.md's moved sections point at docs/conventions.md, and no doc cites a CLAUDE.md section that is gone (test: sh tools/v2_test.sh refs)
- [x] 2.5 [review] the code map cites no moved CLAUDE.md section, the moved sync rule names its files, docs/conventions.md holds no fifth copy of the OpenSpec pin, and its command list claims no completeness (test: sh tools/v2_test.sh refs2)
- [x] 2.6 [review] the docs gate takes docs/conventions.md for a make target change and docs/workflow-v2.md for a process change, besides CLAUDE.md (test: sh tools/v2_test.sh gates2)
- [ ] 2.7 [review] the v2 tests read no path the archive moves and no doc a docs-only change can break unseen: the docs they read are in TOOLS_RE (test: sh tools/v2_test.sh scope2)
- [ ] 2.8 [review] the docs gate takes CLAUDE.md or docs/conventions.md for a make target and CLAUDE.md or docs/workflow-v2.md for an agent, command, or workflow file, and its texts and the README say so (test: sh tools/v2_test.sh gates3)
- [ ] 2.9 [review] docs/conventions.md keeps the make-only and hooks rules CLAUDE.md dropped, the deferred entry has a sprint task's fields, and the planner reads the deferred list (test: sh tools/v2_test.sh moved3)

## 3. Records

- [x] 3.1 docs/sprints/deferred.md records the removal of the origin fingerprint pin once v2 is complete (test: sh tools/v2_test.sh deferred)
