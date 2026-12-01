# Tasks

- [x] 1.1 v1's workflows, agents, and commands are gone, and the tests and docs that read them read v2's (test: sh tools/v2_test.sh v1-process)
- [x] 1.2 tools/run_state.sh, tools/lane_facts.sh, tools/brief.sh, and tools/ci_wait.sh are gone with their tools test sections, and tools/open_pr.sh has no wait step (test: sh tools/v2_test.sh v1-tools)
- [x] 1.3 tools/gates.sh keeps only the gates v2 and CI run, static without findings (test: sh tools/v2_test.sh v1-gates)
- [x] 1.4 v1's records are gone: goals, the brief standard, the contributor notes, the findings, the sprints and metrics histories, the backlog files of removed files, and the queue items about v1 (test: sh tools/v2_test.sh v1-records)
- [x] 1.5 the README, the code map, the conventions, the workflow doc, the Makefile, the docs lint, the rules, and the OpenSpec config name no removed file (test: sh tools/v2_test.sh v1-docs)

## 2. Review round 1

- [x] 2.1 [review] every push of deliver-v2 runs the origin gate, and the docs gate counts tools/v2.sh and tools/v2_guard.sh as process files (test: sh tools/v2_test.sh origin2)
- [x] 2.2 [review] the code map and conventions name no removed open_pr step and v2.sh pr for pr.md, the docs lint checks both lanes when both queues change, and the deferred list records the guard's stale v1 forms (test: sh tools/v2_test.sh v1docs2)

## 3. Review round 2

- [x] 3.1 [review] the push fetches main before the origin gate, and the docs gate counts open_pr.sh and scan_text.sh as process files (test: sh tools/v2_test.sh origin3)
- [x] 3.2 [review] the docs lint checks both lanes only for a branch that adds a sprint file, so a lane's check never fails on the other lane's queue (test: sh tools/v2_test.sh lanes2)
- [x] 3.3 [review] the open findings and backlog entries the removal deleted that name a kept file are filed under that file's backlog, and the deferred entry, the code map, and a code comment name nothing removed (test: sh tools/v2_test.sh refile)

## 4. Review round 3

- [x] 4.1 [review] the origin gate stops before ls-remote once it flagged a risky key, a hook (a local origin still compares, which stays local), and the push checks the configuration and hooks before its fetch (test: sh tools/v2_test.sh origin4)
- [x] 4.2 [review] the code map and the open-pr Action's comment describe the push and the lanes as the code does, the unused test helpers go, and the deferred list records the backlog entries left on removed code (test: sh tools/v2_test.sh tidy3)

## 5. Review round 4

- [x] 5.1 [review] the one-time migration checks that read files outside TOOLS_RE or pin content the planner moves run only by name, not in the default run; the docs gate counts tools/rules.sh as a process file; the proposal names the CLAUDE.md change (test: sh tools/v2_test.sh migration)
- [x] 5.2 [review] both push commands run the origin gate's configuration and hook check first, before git status, the commit, or preflight (test: sh tools/v2_test.sh origin5)

## 6. Review round 5

- [x] 6.1 [review] a backlog gate in static refuses a removed backlog entry, but on a planner branch that adds a sprint file or for an entry whose backlog file's path is gone, removed again by 8.1 (gone: grep -q gate_backlog tools/gates.sh)
- [x] 6.2 [review] the lasting checks of moved3 run by default, the proposal check that cannot fail goes, and the planner check sees an uncommitted sprint file (test: sh tools/v2_test.sh tidy4)

## 7. Review round 6 (security)

- [x] 7.1 [review] the backlog gate sees a renamed backlog file's removed entries and judges a subject path gone at HEAD, not in the working tree, removed again by 8.1 (gone: grep -q -F 'every entry heading at HEAD' tools/gates.sh)

## 8. Review round 6 (code)

- [x] 8.1 [review] the backlog gate of 6.1 and 7.1 goes again, by the user's rule to keep v2 simple: the conventions say the review loop sees any removal in the diff; the design records that this change is pushed from the main session, not deliver-v2; open_pr.sh marks its v1 steps as deferred; the gates header and the OpenSpec config name every process script (test: sh tools/v2_test.sh simplify)

## 9. Review round 7

- [x] 9.1 [review] the push's fetch and origin gate run again once when main moves between them, the merge of main checks configuration and hooks first, and the README and a tools test comment name what v2 runs (test: sh tools/v2_test.sh origin6)

## 10. Review round 8

- [x] 10.1 [review] the merge of main runs the full origin gate after its fetch and before the merge, tasks 6.1 and 7.1 name the removal 8.1 made as their proof, and the docs lint counts only a committed or staged sprint file (test: sh tools/v2_test.sh origin7)

## 11. Review round 9

- [x] 11.1 [review] the merge of main runs its gates and fetch as a step that stops the run, not one the contributor is told to resolve as a conflict; the planner check counts only the branch's own commits; the workflow doc says what the runner reaches; the round headings count each round once; task 4.1 says what the gate stops on (test: sh tools/v2_test.sh origin8)

## 12. Review round 10

- [x] 12.1 [review] a failed merge-gates step tries again within the ship loop; the guard's refusal names no removed tool; the design records the decisions the reviews keep raising (the main-session push, unenforced backlog removals, lane isolation); the code map and CI's comment say what v2 runs (test: sh tools/v2_test.sh round10)

## 13. Review round 11

- [x] 13.1 [review] no default test group reads the README; a failed merge-gates step stops the run again, its fetch retried inside; the guard's other refusal names no removed tool; the planner check counts only a sprint file still there; the docs lint header names the planner case; the cases gate ignores a deleted script (test: sh tools/v2_test.sh round11)

## 14. Review round 12

- [x] 14.1 [review] the origin check before the fetch refuses a refspec that writes a local branch; a test keeps tools/v2.sh stages equal to build and FAST_STAGES; the workflow doc says what the runner's guard refuses, not more (test: sh tools/v2_test.sh round12)

## 15. Review round 13

- [x] 15.1 [review] the gates header, the origin gate's comment, and the code map say the refspec is checked for every base; the runner's git reading global configuration waits as a deferred entry (test: sh tools/v2_test.sh round13)

## 16. Review round 14

- [x] 16.1 [review] no default test group reads this change's records, which sit outside the paths that make CI run the tools tests; those checks run by name (test: sh tools/v2_test.sh round14)

## 17. Review round 15

- [x] 17.1 [review] no default test group reads the OpenSpec config or pins a deferred entry the planner may move; the design says CI runs no gates; the proposal says only agent_guard.sh's refusal text changes (test: sh tools/v2_test.sh round15)

## 18. Review round 16

- [x] 18.1 [review] the origin gate takes any refspec that writes only under refs/remotes/origin/, so a single-branch clone passes; the workflow doc names the built-in review skills for a whole-codebase review; the refiled backlog entry gives a fix outline (test: sh tools/v2_test.sh round16)

## 19. Review round 17

- [x] 19.1 [review] the docs gate takes a proposal that keeps any of the three process docs unchanged with a reason; the origin gate takes exactly the two refspecs the agent guard takes; the planner check follows the branch's first parents, so a stale origin/main after a merge of main makes no planner branch; the code map gives both lanes a sprint of 0 to 3 (test: sh tools/v2_test.sh round17)

## 20. Review round 18

- [x] 20.1 [review] the origin gate takes only the default refspec, the one the agent guard takes, for every base; the conventions name open_pr.sh's deferred steps; the deferred entry says only write reads the removed run state's body file; the design notes that a stale local origin/main can only widen the local lint (test: sh tools/v2_test.sh round18)

## 21. Review round 19

- [x] 21.1 [review] the spec_validate.sh backlog entry points at the kept queue item lane-guard-lows-c, not the removed review-trust-lows-c; the deferred trim names agent_guard.sh's merger profile and merge_tool check, whose cases this change removed (test: sh tools/v2_test.sh round19)

## 22. Review round 20

- [x] 22.1 [review] the docs gate compares make targets at the merge base, so a branch behind a main that added a target passes; the planner check reads sprint files without rename pairing; a merge of main already merged commits nothing and goes on; the guard's header names no removed workflow (test: sh tools/v2_test.sh round20)

## 23. Review round 21

- [x] 23.1 [review] the workflow doc names the network tools the runner's guard refuses, not more; the docs lint takes a retired findings path with a trailing slash; the guard cases name no removed push; the proposal says it is outside the roadmap and lists what is out of scope (test: sh tools/v2_test.sh round21)

## 24. Review round 22

- [x] 24.1 [review] the first fetch and origin gate of the push and the merge gates print nothing, so a retry that passes leaves no FAIL line beside exit 0; the design says agent_guard.sh's refusal text changes and v2 runs origin before static; the deferred runner-git entry also covers a hook planted before the outcome commit (test: sh tools/v2_test.sh round22)

## 25. Review round 23

- [x] 25.1 [review] the docs gate's hint and header name the kept-doc forms it takes; the gate compares make targets of committed files only; the design says why docs_lint.sh and ci_scope.sh stay off the process list (test: sh tools/v2_test.sh round23)

## 26. Review round 24

- [x] 26.1 [review] the whole first fetch and origin gate print nothing, a failed fetch included; open_pr.sh write leaves the push to the runner; the guard's header marks its v1 forms inactive until the deferred trim (test: sh tools/v2_test.sh round24)

## 27. Review round 25

- [x] 27.1 [review] the retry of the fetch and origin gate checks configuration and hooks again before its fetch, so a hook the silent first gate found never runs; the docs gate's kept-doc forms have behavioral tests (test: sh tools/v2_test.sh round25)

## 28. Review round 26

- [x] 28.1 [review] a merge of main with nothing to commit fails to the contributor as before, never pushing the same head into the same conflict until the ship limit; the case of a conflict reported for a main already merged waits as a deferred entry (test: sh tools/v2_test.sh round26)

## 29. Review round 27

- [x] 29.1 [review] the stages help says v2 runs the stages tools/v2.sh stages names; RECORDS_RE leaves the retired docs/backlog.md out; the deferred guard trim names the CHANGE and RECORDS assignments and the removed gates (test: sh tools/v2_test.sh round27)

## 30. Review round 28

- [x] 30.1 [review] open_pr.sh write names itself a deferred v1 step and points at tools/v2.sh pr (test: sh tools/v2_test.sh round28)

## 31. Review round 29

- [ ] 31.1 [review] the docs gate reads a required doc's path as text, not a pattern; the removed-gates cases name only gates that were removed (test: sh tools/v2_test.sh round29)
