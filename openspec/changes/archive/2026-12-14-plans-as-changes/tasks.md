# Tasks

## 1. tools/workflow.sh reads a plan.md

- [x] 1.1 plan-check CHANGE checks openspec/changes/CHANGE/plan.md in the sprint format and refuses what sprint-check refused [sprint 1] (test: sh tools/workflow_test.sh plan-check)
- [x] 1.2 outcome CHANGE reads the plan.md and appends each deferred task, with its From line, to docs/deferred.md once [sprint 1] (test: sh tools/workflow_test.sh plan-outcome)
- [x] 1.3 preflight contributor CHANGE refuses a change with no plan.md or a plan.md that fails plan-check [sprint 1] (test: sh tools/workflow_test.sh plan-preflight)
- [x] 1.4 sprint-check is no longer a command, and the header names plan-check, outcome CHANGE, and preflight STEP [CHANGE] [sprint 1] (test: sh tools/workflow_test.sh plan-usage)

## 2. deliver.js takes { change, branch }

- [x] 2.1 A run with { change, branch } and a plan.md delivers, its preflight and contributor prompt naming the plan [sprint 2] (test: sh tools/workflow_test.sh plan-deliver)
- [x] 2.2 A run whose change has no plan.md stops before any agent, and a run given a sprint arg is refused as invalid args [sprint 2] (test: sh tools/workflow_test.sh plan-args)
- [x] 2.3 Plan mode names openspec/changes/NAME/plan.md, and the plan verify loops plan-check over openspec/changes/*/plan.md [sprint 2] (test: sh tools/workflow_test.sh plan-planner)
- [x] 2.4 The Ship step runs outcome CHANGE and commits docs/deferred.md as "docs(deferred): defer the unfinished tasks" [sprint 2] (test: sh tools/workflow_test.sh plan-ship)
- [x] 2.5 The description and whenToUse of deliver.js name { change, branch } and no sprint file [sprint 2] (test: sh tools/workflow_test.sh plan-meta)

## 3. The planner lane and the freeze

- [x] 3.1 A branch that adds openspec/changes/NAME/plan.md is the planner's lane, and an archive move of a plan.md is not [sprint 3] (test: sh tools/workflow_test.sh plan-lane)
- [x] 3.2 A branch other than a planner's that modifies or deletes a plan.md fails docs_lint, and its own change's archive move passes [sprint 3] (test: sh tools/workflow_test.sh plan-freeze)
- [x] 3.3 A planned change's proposal.md does not satisfy the unchanged-REASON check of gates.sh for a process change, the delivering change's own does [sprint 3] (test: sh tools/workflow_test.sh plan-stays)
- [x] 3.4 The tidy4 row of the staged lane stages a plan.md, the planner's lane since 3.1, where it staged a sprint file [sprint 3] (test: sh tools/workflow_test.sh tidy4)
- [x] 3.5 tools/tools_test.sh adds an expect case for the changed scripts, which the cases gate of gates.sh asks [sprint 3] (test: sh tools/workflow_test.sh plan-cases)

## 4. docs/deferred.md

- [x] 4.1 docs/sprints/deferred.md moves to docs/deferred.md with its 30 entries unchanged [sprint 4] (test: sh tools/workflow_test.sh plan-deferred-move)
- [x] 4.2 TOOLS_RE, outcome, and the ci_scope case read docs/deferred.md [sprint 4] (test: sh tools/workflow_test.sh plan-deferred-rules)
- [x] 4.3 The two use-case comments and the guard_lows deferred-links group read docs/deferred.md [sprint 4] (test: sh tools/workflow_test.sh plan-deferred-comments)
- [x] 4.4 Every test that read the old deferred path reads docs/deferred.md [sprint 4] (test: sh tools/workflow_test.sh plan-deferred-readers)
- [x] 4.5 No file outside the archive and docs/sprints/ names docs/sprints/deferred [sprint 4] (gone: grep -rq 'docs/sprints/deferred' README.md CLAUDE.md docs tools carat test .claude --exclude-dir=sprints)

## 5. The finished sprint files

- [x] 5.1 The 35 finished sprint files are deleted, and the 17 pending ones and this change's own stay [sprint 5] (test: sh tools/workflow_test.sh plan-delete-files)
- [x] 5.2 The five one-shot tests, the sprint-tags groups, and the accounted groups are deleted with their rows and map lines [sprint 5] (test: sh tools/workflow_test.sh plan-delete-tests)
- [x] 5.3 spinel_pin_test.sh and glass_warm_plan_test.sh no longer read a deleted sprint file [sprint 5] (test: sh tools/workflow_test.sh plan-delete-reads)
- [x] 5.4 Nothing in tools, test, .claude, or carat names the deleted sprint 20261202T093540Z [sprint 5] (gone: grep -rq 20261202T093540Z tools test .claude carat)
- [x] 5.5 Nothing in tools, test, .claude, or carat names the deleted sprint 20261202T094742Z [sprint 5] (gone: grep -rq 20261202T094742Z tools test .claude carat)
- [x] 5.6 Nothing in tools, test, .claude, or carat names the deleted sprint 20261202T105008Z [sprint 5] (gone: grep -rq 20261202T105008Z tools test .claude carat)
- [x] 5.7 Nothing in tools, test, .claude, or carat names the deleted sprint 20261202T134859Z [sprint 5] (gone: grep -rq 20261202T134859Z tools test .claude carat)
- [x] 5.8 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T120216Z [sprint 5] (gone: grep -rq 20261203T120216Z tools test .claude carat)
- [x] 5.9 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T134754Z [sprint 5] (gone: grep -rq 20261203T134754Z tools test .claude carat)
- [x] 5.10 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T220600Z [sprint 5] (gone: grep -rq 20261203T220600Z tools test .claude carat)
- [x] 5.11 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T220603Z [sprint 5] (gone: grep -rq 20261203T220603Z tools test .claude carat)
- [x] 5.12 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T223853Z [sprint 5] (gone: grep -rq 20261203T223853Z tools test .claude carat)
- [x] 5.13 Nothing in tools, test, .claude, or carat names the deleted sprint 20261203T225535Z [sprint 5] (gone: grep -rq 20261203T225535Z tools test .claude carat)
- [x] 5.14 Nothing in tools, test, .claude, or carat names the deleted sprint 20261204T002453Z [sprint 5] (gone: grep -rq 20261204T002453Z tools test .claude carat)
- [x] 5.15 Nothing in tools, test, .claude, or carat names the deleted sprint 20261204T092013Z [sprint 5] (gone: grep -rq 20261204T092013Z tools test .claude carat)
- [x] 5.16 Nothing in tools, test, .claude, or carat names the deleted sprint 20261204T152748Z [sprint 5] (gone: grep -rq 20261204T152748Z tools test .claude carat)
- [x] 5.17 Nothing in tools, test, .claude, or carat names the deleted sprint 20261204T152749Z [sprint 5] (gone: grep -rq 20261204T152749Z tools test .claude carat)
- [x] 5.18 Nothing in tools, test, .claude, or carat names the deleted sprint 20261204T180731Z [sprint 5] (gone: grep -rq 20261204T180731Z tools test .claude carat)
- [x] 5.19 Nothing in tools, test, .claude, or carat names the deleted sprint 20261205T113100Z [sprint 5] (gone: grep -rq 20261205T113100Z tools test .claude carat)
- [x] 5.20 Nothing in tools, test, .claude, or carat names the deleted sprint 20261205T113101Z [sprint 5] (gone: grep -rq 20261205T113101Z tools test .claude carat)
- [x] 5.21 Nothing in tools, test, .claude, or carat names the deleted sprint 20261205T113102Z [sprint 5] (gone: grep -rq 20261205T113102Z tools test .claude carat)
- [x] 5.22 Nothing in tools, test, .claude, or carat names the deleted sprint 20261205T113103Z [sprint 5] (gone: grep -rq 20261205T113103Z tools test .claude carat)
- [x] 5.23 Nothing in tools, test, .claude, or carat names the deleted sprint 20261205T125125Z [sprint 5] (gone: grep -rq 20261205T125125Z tools test .claude carat)
- [x] 5.24 Nothing in tools, test, .claude, or carat names the deleted sprint 20261206T085212Z [sprint 5] (gone: grep -rq 20261206T085212Z tools test .claude carat)
- [x] 5.25 Nothing in tools, test, .claude, or carat names the deleted sprint 20261207T171431Z [sprint 5] (gone: grep -rq 20261207T171431Z tools test .claude carat)
- [x] 5.26 Nothing in tools, test, .claude, or carat names the deleted sprint 20261207T185512Z [sprint 5] (gone: grep -rq 20261207T185512Z tools test .claude carat)
- [x] 5.27 Nothing in tools, test, .claude, or carat names the deleted sprint 20261209T075308Z [sprint 5] (gone: grep -rq 20261209T075308Z tools test .claude carat)
- [x] 5.28 Nothing in tools, test, .claude, or carat names the deleted sprint 20261209T091142Z [sprint 5] (gone: grep -rq 20261209T091142Z tools test .claude carat)
- [x] 5.29 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110410Z [sprint 5] (gone: grep -rq 20261211T110410Z tools test .claude carat)
- [x] 5.30 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110411Z [sprint 5] (gone: grep -rq 20261211T110411Z tools test .claude carat)
- [x] 5.31 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110412Z [sprint 5] (gone: grep -rq 20261211T110412Z tools test .claude carat)
- [x] 5.32 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110413Z [sprint 5] (gone: grep -rq 20261211T110413Z tools test .claude carat)
- [x] 5.33 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110414Z [sprint 5] (gone: grep -rq 20261211T110414Z tools test .claude carat)
- [x] 5.34 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110415Z [sprint 5] (gone: grep -rq 20261211T110415Z tools test .claude carat)
- [x] 5.35 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110416Z [sprint 5] (gone: grep -rq 20261211T110416Z tools test .claude carat)
- [x] 5.36 Nothing in tools, test, .claude, or carat names the deleted sprint 20261211T110417Z [sprint 5] (gone: grep -rq 20261211T110417Z tools test .claude carat)
- [x] 5.37 Nothing in tools, test, .claude, or carat names the deleted sprint 20261213T160208Z [sprint 5] (gone: grep -rq 20261213T160208Z tools test .claude carat)
- [x] 5.38 Nothing in tools, test, .claude, or carat names the deleted sprint 20261214T062324Z [sprint 5] (gone: grep -rq 20261214T062324Z tools test .claude carat)
- [x] 5.39 The citations of the deleted sprint files in docs/deferred.md and docs/spinel-notes.md are plain text, not backticked paths [sprint 5] (test: sh tools/workflow_test.sh plan-citations)

## 6. The prose

- [x] 6.1 CLAUDE.md differs from main by exactly the three approved lines [sprint 6] (test: sh tools/workflow_test.sh plan-claude)
- [x] 6.2 docs/workflow.md describes the plan as a change's plan.md, and its format example passes plan-check [sprint 6] (test: sh tools/workflow_test.sh plan-workflow-doc)
- [x] 6.3 planner.md, contributor.md, and reviewer.md read the change's plan.md where they read the sprint file [sprint 6] (test: sh tools/workflow_test.sh plan-agents)
- [x] 6.4 docs/conventions.md and docs/codebase-map.md name plans as changes and list docs/deferred.md [sprint 6] (test: sh tools/workflow_test.sh plan-map)
- [x] 6.5 README.md says the planner writes plans and the deferred node reads docs/deferred.md, within its budget [sprint 6] (test: sh tools/workflow_test.sh plan-readme)

## 7. The review findings

- [x] 7.1 Any branch can lift the plan.md freeze by adding a plan.md of its own (finding: Any branch can lift the plan.md freeze by adding a plan.md of its own) [review] (test: sh tools/workflow_test.sh plan-freeze-lane)
- [x] 7.2 outcome CHANGE refuses at Ship because the archive has already moved plan.md (finding: outcome CHANGE refuses at Ship because the archive has already moved plan.md) [review] (test: sh tools/workflow_test.sh plan-file)
- [x] 7.3 The plan.md freeze lets a type change of a plan.md pass (finding: The plan.md freeze lets a type change of a plan.md pass) [review] (test: sh tools/workflow_test.sh plan-freeze-type)
- [x] 7.4 The freeze reads only non-merge first-parent commits, so a merge commit can edit a plan.md unseen (finding: The freeze reads only non-merge first-parent commits, so a merge commit can edit a plan.md unseen) [review] (test: sh tools/workflow_test.sh plan-freeze-merge)
- [x] 7.5 The freeze does not cover an archived plan.md, so a branch can edit one (finding: The freeze does not cover an archived plan.md, so a branch can edit one) [review] (test: sh tools/workflow_test.sh plan-freeze-archived)
- [x] 7.6 The archive-move exemption of the freeze keys on the branch name, not the change (finding: The archive-move exemption of the freeze keys on the branch name, not the change) [review] (test: sh tools/workflow_test.sh plan-freeze-branch)

## 8. The CI repairs

- [x] 8.1 The Ship step's deferred commit has the git identity the test never gave it, so plan-file passes on a runner with none [sprint 2] (test: sh tools/workflow_test.sh plan-ci-identity)
- [x] 8.2 The history row of plan-deferred-move passes in a checkout cut at HEAD, as CI's is, and asks the whole history where there is one [sprint 4] (test: sh tools/workflow_test.sh plan-ci-history)
- [x] 8.3 The cases row of plan-cases reads the first parent of the merge commit where origin/main is absent, as in CI [sprint 3] (test: sh tools/workflow_test.sh plan-ci-base)

## 9. Review round 3

- [x] 9.1 The pull request text counts 70 tasks and does not mention the CI repairs (finding: The pull request text counts 70 tasks and does not mention the CI repairs) [review] (test: sh tools/workflow_test.sh plan-pr-text)
- [x] 9.2 The pull request text says six findings over three rounds, all about the plan.md freeze, but task 9.1 is a seventh and is about pr.md (finding: The pull request text says six findings over three rounds, all about the plan.md freeze, but task 9.1 is a seventh and is about pr.md) [review] (test: sh tools/workflow_test.sh plan-pr-review)
- [x] 9.3 The history row of plan-deferred-move passes without asking anything in any shallow checkout (finding: The history row of plan-deferred-move passes without asking anything in any shallow checkout) [review] (test: sh tools/workflow_test.sh plan-ci-shallow)
- [x] 9.4 Tasks 8.1 to 8.3 are tagged [sprint 3], but sprint 3 of the plan is the docs_lint freeze (finding: Tasks 8.1 to 8.3 are tagged [sprint 3], but sprint 3 of the plan is the docs_lint freeze) [review] (test: sh tools/workflow_test.sh plan-ci-tags)
- [x] 9.5 A blank line splits the design's bullet list before the new pull request text bullet (finding: A blank line splits the design's bullet list before the new pull request text bullet) [review] (test: sh tools/workflow_test.sh plan-design-list)
- [x] 9.6 pr.md counts 18 From citations repointed in docs/deferred.md, but 17 were changed (finding: pr.md counts 18 From citations repointed in docs/deferred.md, but 17 were changed) [review] (test: sh tools/workflow_test.sh plan-pr-citations)
- [x] 9.7 The proposal's What Changes names tasks 9.2 to 9.5 and leaves out tasks 9.1 and 9.6 (finding: The proposal's What Changes names tasks 9.2 to 9.5 and leaves out tasks 9.1 and 9.6) [review] (test: sh tools/workflow_test.sh plan-proposal-range)
