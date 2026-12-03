# Tasks

## 1. The merger's merge as its own call (sprint task 1, merge-standalone)

- [x] 1.1 Drop the retired mcp__github__ tools and their hook from merger.md, write step 6 as two calls (the message file, then the one gh api merge call), and give the deliver.js merger prompt the same two calls [sprint 1] (test: sh tools/workflow_test.sh merge-agent)
- [x] 1.2 Admit in the merger profile of tools/workflow_guard.sh the one gh api merge call, for origin's repository, a listed workflow worktree's head, and the archived pr.md's title and message file, and the redirect call that writes that file, refusing it chained, redirected, or with another method, repository, sha, title, or message, and drop the mcp__github__ merge tool call [sprint 1] (test: sh tools/workflow_test.sh merge-guard)
- [x] 1.3 Admit in the merger profile the read-only gh api GET forms the merger's reads need, in origin's repository alone [sprint 1] (test: sh tools/workflow_test.sh merge-reads)
- [x] 1.4 Add the allow rule Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge *) to .claude/settings.json beside the deny of gh pr merge, narrowed by 10.2 to the one guarded form [sprint 1] (test: sh tools/workflow_test.sh merge-allow)
- [x] 1.5 Describe the merger's two calls and its guard in docs/workflow.md and README.md [sprint 1] (test: sh tools/workflow_test.sh merge-docs)

## 2. The review gate counts only the open findings (sprint task 2, review-settled)

- [x] 2.1 Add the settled field to the REVIEWED schema and report its findings as settled, never as left, while a finding still open stops the run [sprint 2] (test: sh tools/workflow_test.sh review-settled)
- [x] 2.2 Say in contributor.md which findings go in settled [sprint 2] (test: sh tools/workflow_test.sh settled-docs)

## 3. Every review round runs both skills (sprint task 3, review-both-skills)

- [x] 3.1 Say in the review prompt and contributor.md that every round runs both skills, replaced by 3.3, which dropped the skill prompt and starts one reviewer agent [sprint 3] (dup-of: 3.3)
- [x] 3.2 Run the review start again after one skill alone, replaced by 3.3, which dropped the start again with the skills [sprint 3] (dup-of: 3.3)
- [x] 3.3 Start one reviewer agent per round in deliver.js in place of the contributor's review loop, because the security-review skill's own git commands run in the main checkout, so every run saw an empty diff (all seven checked, async #350 included), and the forked code-review skill returns only "Skill execution completed": the reviewer does both the security review and the code review of the worktree diff itself (git -C WORKTREE diff origin/main...HEAD, its log, any file it needs), changes nothing, and returns the security findings, the code findings, and the settled ones in a fixed schema; the contributor then adds each finding as a "[review]" task with its own red test and applies it test first; the script loops reviewer then contributor until a round has no finding, at most MAX_REVIEWS rounds; the user chose one reviewer for both reviews, not two agents (2026-12-03); update docs/workflow.md and contributor.md to match [sprint 3] (test: sh tools/workflow_test.sh reviewer-agent)

## 4. A resumed run checks at its head (sprint task 4, resume-at-head)

- [x] 4.1 Carry the current HEAD in the command text of the stages, each check stage, tdd, the outcome, the push, the merge gates, and the push again [sprint 4] (test: sh tools/workflow_test.sh resume-head)

## 5. The body the gate passes (sprint task 5, body-gate-words)

- [x] 5.1 Give the packaging prompt and contributor.md the exact words the Testing section names, and tell the start to run tools/gates.sh pr-body on the body before it returns [sprint 5] (test: sh tools/workflow_test.sh body-words)

## 6. Verify in one tdd run (sprint task 6, verify-one-tdd)

- [x] 6.1 Start one runner call tools/workflow.sh tdd CHANGE for all the done tasks, no ids call and no call a task, and rewrite the label rows [sprint 6] (test: sh tools/workflow_test.sh verify-tdd)
- [x] 6.2 Fail verify with the refusal line of the task tdd refuses [sprint 6] (test: sh tools/workflow_test.sh verify-refusal)

## 7. A red that is real (sprint task 7, tdd-real-red)

- [x] 7.1 Refuse in tdd a task whose test fails at its red commit only on a missing file or a load error, and confirm one that fails on its own assertion [sprint 7] (test: sh tools/workflow_test.sh tdd-red)

## 8. Review findings (the review loop, round 1)

- [x] 8.1 Refuse in `workflow.sh pr` a title holding a single quote, and say so in the packaging prompt and contributor.md [review] (test: sh tools/workflow_test.sh title-quote)
- [x] 8.2 Name in the runner profile of workflow_guard.sh the gh api merge call as the merger's alone, and keep every other profile's refusal of it under test [review] (test: sh tools/workflow_test.sh put-refused)
- [x] 8.3 Check in deliver.js each settled finding against tasks.md: refuse one with no [review] task and no Decided by the user entry [review] (test: sh tools/workflow_test.sh settled-check)
- [x] 8.4 Refuse a red in tdd only when the missing file is one its own command names, so a red that fails to load a file the fix adds still counts [review] (test: sh tools/workflow_test.sh tdd-red-file)
- [x] 8.5 Describe verify's one tdd call in docs/workflow.md in place of one call a task [review] (test: sh tools/workflow_test.sh verify-docs)
- [x] 8.6 Name in docs/workflow.md and contributor.md the red that tdd refuses for a missing test file [review] (test: sh tools/workflow_test.sh tdd-docs)
- [x] 8.7 Describe in docs/workflow.md the review rounds and the settled findings, each checked against tasks.md by its title [review] (test: sh tools/workflow_test.sh review-docs)

## 9. Review findings (the review loop, round 2)

- [x] 9.1 Run in deliver.js, after each reviewer start and before the settled check, one runner call that fails unless the worktree is clean and HEAD is the head the review began at, stop the run when it fails, and correct docs/workflow.md to say the reviewer's Bash is held only by the contributor profile of the guard (finding: The reviewer runs under the contributor guard profile, so Bash lets it write and settle its own findings) [review] (test: sh tools/workflow_test.sh reviewer-clean)
- [x] 9.2 Compare in tdd's hollow check the path words of the command with the missing path alone, taken per message form and never the FILE:LINE: location, so a Spinel red naming the test file in its prefix still counts (finding: hollow() refuses a real Spinel red, because every diagnostic starts with the test file's own path) [review] (test: sh tools/workflow_test.sh tdd-red-path)
- [x] 9.3 Mark tasks 3.1 and 3.2 as duplicates of 3.3 with titles saying 3.3 replaced them, and retitle 8.7 to the settled-findings check its test covers (finding: Tasks 3.1 and 3.2 stay ticked and confirmed, though 3.3 removed their behavior and their test groups) [review] (test: sh tools/workflow_test.sh tasks-superseded)
- [x] 9.4 Correct docs/codebase-map.md to the five agents and to the settings.json allow of the gh api squash merge beside the denied gh pr merge (finding: The code map still says four agents and lists settings.json with only the denied merge) [review] (test: sh tools/workflow_test.sh map-agents)
- [x] 9.5 Refuse in workflow.sh pr a commit subject over 72 characters on the branch, then reword the 21 over-long subjects of this unpushed branch with git filter-branch --msg-filter, keeping each subject's type and scope and the single trailer (finding: 21 commit subjects on the branch are over CLAUDE.md's 72-character limit) [review] (test: sh tools/workflow_test.sh branch-subjects)

## 10. Review findings (the review loop, round 3)

- [x] 10.1 Match in deliver.js each settled finding's title for equality, normalized to lowercase words, with the title of one `- [x]` [review] task, its `(finding: ...)` text, or one `## Decided by the user` entry, never as a substring of the whole text, and refuse an unticked task, a title of fewer than 12 characters such as the bare word review or one letter, and a title that is only part of a task's; the settled-check mock runs the command on a fixture tasks.md and gets a distinctive title that only its task line holds, with a negative row for each refusal, and reviewer.md and docs/workflow.md say the title is given in full (finding: The settled check matches a title as a substring, so any open finding can pass as settled) [review] (test: sh tools/workflow_test.sh settled-exact)
- [x] 10.2 Narrow the allow rule of .claude/settings.json to the merger's exact form, Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge -f merge_method=squash -f sha=* -f commit_title=* -F commit_message=@tmp/.deliver-*/build/workflow/*/message), and make the merger write its message to that file and run the merge from the main checkout in that form, in merger.md and the deliver.js merger prompt (finding: The project allow rule pre-approves any gh api merge in sessions that run no merger guard) [review] (test: sh tools/workflow_test.sh allow-narrow)
- [x] 10.3 Do the settled match inside the runner command, the titles passed as hexadecimal digits that the awk program decodes, since a title worded like a network tool (gh api) would be refused by the runner guard, and print only the titles not found, so the 4000-character cap of the runner's output cannot cut a task line (finding: The settled check reads tasks.md through the runner's 4000-character output cap, so it refuses correct settled findings) [review] (test: sh tools/workflow_test.sh settled-runner)
- [x] 10.4 Restore a group_settled_docs whose rows match the current contributor.md and reviewer.md, and put settled-docs back in the default list, so task 2.2's proof passes at HEAD (finding: Task 2.2 stays ticked although its test group settled-docs was deleted) [review] (test: sh tools/workflow_test.sh settled-docs-kept)
- [x] 10.5 Give the settled-check mock a title only its task line holds, and add the negative rows, done by the test of 10.1 (finding: The settled-check test cannot fail on the title, since its title x matches the [x] checkbox) [review] (dup-of: 10.1)
- [x] 10.6 Check in deliver.js the tree after each contributor start, before the reviewer start, so a dirty tree is blamed on the contributor that left it and not on the reviewer (finding: The reviewer clean check blames the reviewer for a dirty tree the contributor left; the finding's detail reached the contributor cut off) [review] (test: sh tools/workflow_test.sh contributor-clean)

## 11. Review findings (the review loop, round 4)

- [x] 11.1 Write in the late-review scope of deliver.js both commands as `git -C ${tree} log --first-parent --no-merges ${reviewedHead}..HEAD` and `git -C ${tree} show --remerge-diff` for each merge since the reviewed head, and expect the -C form in the round4 row (finding: The narrowed late-review commands carry no -C WORKTREE, so the reviewer reads main's history, not the branch's) [review] (test: sh tools/workflow_test.sh late-review-tree)
- [x] 11.2 Reword the review-loop lines of README.md, docs/codebase-map.md, and openspec/config.yaml to say the reviewer agent does both reviews each round and the contributor applies its findings (finding: README, CLAUDE.md, the code map, and openspec/config.yaml still say the contributor runs the review loop with the built-in skills) [review] (test: sh tools/workflow_test.sh review-loop-docs)
- [x] 11.3 Add to the tdd entry of the tools/workflow.sh header the refusal of a red that fails only on a missing file or a load error its command names, with no FAIL row, and the red output kept in $WORKFLOW_STATE/red-output (finding: The tdd usage header does not list the new hollow-red refusal) [review] (test: sh tools/workflow_test.sh tdd-header)
- [x] 11.4 Reword line 28 of CLAUDE.md to say the contributor applies the reviewer's findings test first and archives, and add CLAUDE.md to the rows of 11.2, after the user allows the edit of that rules-card file, and correct the proposal's Docs left unchanged reason (finding: README, CLAUDE.md, the code map, and openspec/config.yaml still say the contributor runs the review loop with the built-in skills) [review] (test: sh tools/workflow_test.sh review-loop-claude)

## 12. Review findings (the review loop, round 5)

- [x] 12.1 Add a PreToolUse hook on Bash to .claude/settings.json that ran the merger guard on any command holding gh api and /merge, closed without it: the user chose only to narrow the allow rule, never a project-wide hook, so the hook was removed by 13.1 and the narrowed allow rule and the merger's own guard stay (finding: The narrowed allow rule's wildcards still pre-approve extra gh api flags, so it does not limit approval to the merger's exact form) [review] (gone: grep -q PreToolUse .claude/settings.json)
- [x] 12.2 Find the change's proposal in review-loop-claude the way task_line finds tasks.md, open or archived, and fail only when neither exists (finding: review-loop-claude reads the change's proposal at its unarchived path, so the default test run fails once the change is archived) [review] (test: sh tools/workflow_test.sh proposal-archived)
- [x] 12.3 Check in deliver.js, with the clean check after each contributor start, that no commit subject on the branch is over 72 characters, and reword the over-long subjects of this unpushed branch (finding: Two commit subjects on the branch are over 72 characters, so workflow.sh pr will refuse the push) [review] (test: sh tools/workflow_test.sh subjects-clean)
- [x] 12.4 Settle a finding in deliver.js only on a ticked [review] task with a test proof, or one that duplicates a task with a test proof, or on a title the orchestrating session passes in args.decided, never on a Decided entry of tasks.md the contributor can write, with a negative row for each of the three closures (finding: The settled check accepts closures the contributor makes alone: a Decided entry it writes itself, a (gone:) task, or a (dup-of:) task) [review] (test: sh tools/workflow_test.sh settled-trusted)
- [x] 12.5 Reword the proposal's fourth-loop bullet to say CLAUDE.md line 28 now says the contributor applies the reviewer's findings test first and archives (11.4) (finding: The proposal still says CLAUDE.md line 28 waits for the user and that task 11.4 is open) [review] (test: sh tools/workflow_test.sh proposal-line28)

## 13. Review findings (the review loop, round 6)

- [x] 13.1 Remove the project PreToolUse hook that 12.1 added to .claude/settings.json, with its allow-hook test group and its lines in docs/workflow.md, the design, and the proposal, and close 12.1 as a ticked [review] task giving the user's reason: the user chose only to narrow the allow rule, never a project-wide hook, so the narrowed allow rule and the merger's own guard stay (finding: The project hook refuses every agent's read command that mentions gh api and /merge) [review] (test: sh tools/workflow_test.sh no-hook)
- [x] 13.2 Reword contributor.md, the paragraph on what settles a finding and step 1, to match 12.4 (a ticked [review] task with a test proof, or a dup-of one; a Decided entry only when its title is passed in args.decided), and name decided in meta.whenToUse of deliver.js (finding: contributor.md still says a Decided by the user entry or a task closed with its reason settles a finding) [review] (test: sh tools/workflow_test.sh settled-trust-docs)

## 14. Review findings (the review loop, round 7)

- [x] 14.1 Escape the apostrophe of `reviewer's` in the archive guidance of openspec/config.yaml the YAML way, `reviewer''s`, so OpenSpec reads its config again, and test that no single-quoted item of the config holds a bare apostrophe (finding: The reworded archive guidance breaks the YAML of openspec/config.yaml, so OpenSpec can no longer read its config) [review] (test: sh tools/workflow_test.sh config-yaml)
- [x] 14.2 Drop the change name from the two subjects deliver.js builds, `docs(sprints): defer the unfinished tasks` and `docs: add the pull request text`, so no change name, however long, makes a script commit subject over 72 characters (finding: The new 72-character subject check refuses the workflow's own commits when a change name is long) [review] (test: sh tools/workflow_test.sh script-subjects)
- [x] 14.3 Drop the hook from the `.claude/settings.json` entry of docs/codebase-map.md, which 13.1 removed from the file, and add a no-hook row that greps the code map for the hook (finding: The code map still lists the project hook that task 13.1 removed from settings.json) [review] (test: sh tools/workflow_test.sh map-no-hook)
- [x] 14.4 Reword the settled-check stop of deliver.js to `settled finding(s) with no ticked [review] task proved by a test and no title in args.decided`, and update the stopped pattern of every settled group to match (finding: The settled-check stop still says a Decided by the user entry would have settled the finding) [review] (test: sh tools/workflow_test.sh settled-stop)

## 15. Review findings (the review loop, round 8)

- [x] 15.1 Have the settled-check awk program of deliver.js print the position of each title it did not find (`missing 3`) in place of the title's text, so a title longer than the runner's 4000-character output cannot be cut and pass, and add a settled-runner row with a 5000-character title that matches no task and expects the stop (finding: The settled check lets a missing title through when the title is longer than the runner's 4000-character output) [review] (test: sh tools/workflow_test.sh settled-long)
- [ ] 15.2 Name the reviewer beside the contributor and planner in the `tools/agent_guard.sh` and `tools/workflow_guard.sh` entries of docs/codebase-map.md and in the header of tools/workflow_guard.sh, and describe the merger of the `tools/workflow_guard.sh` entry as it now works: four fixed `gh api -X GET` reads, the message written to build/workflow/CHANGE/message, one `gh api -X PUT` merge call (finding: The code map and the workflow_guard.sh header still name only the contributor and planner as agent_guard.sh users) [review] (test: sh tools/workflow_test.sh map-reviewer)
- [ ] 15.3 Add a bullet to the proposal's What Changes saying the eighth review loop added task 15.1, the settled check printing the position of each missing title so that a title longer than the runner's 4000-character output still stops the run (finding: The proposal records review loops one to seven but not the eighth loop's task 15.1) [review] (test: sh tools/workflow_test.sh proposal-round8)

## Decided by the user

- 2026-12-03: add the seven code-review findings of round 1 as [review] tasks and fix them test first, edits to tools/workflow_guard.sh and files under .claude/ included; the gh api merge call is refused by every profile but the merger's, a title holding a single quote is refused by `workflow.sh pr`, deliver.js checks each settled finding against tasks.md, and the hollow-red check refuses only a missing file its own command names.
- 2026-12-03: a standing yes for the rest of this sprint to every edit under .claude/ that a review finding needs, test first, so a finding that edits settings.json, an agent file, or deliver.js is applied without asking again; for 10.2 the allow rule is narrowed to the merger's exact form, and the merger writes its message to that file and merges from the main checkout in that form.
- 2026-12-03: change line 28 of CLAUDE.md to say the contributor applies the reviewer's findings test first and archives, and correct the proposal's Docs left unchanged reason to match (task 11.4); answered yes to the question on that rules-card edit.
- 2026-12-03: remove the project PreToolUse hook that task 12.1 added to .claude/settings.json, with its tests and doc lines: the user chose only to narrow the allow rule, never a project-wide hook, so the narrowed allow rule and the merger's own guard stay; this settles the finding "The narrowed allow rule's wildcards still pre-approve extra gh api flags, so it does not limit approval to the merger's exact form" and the finding "The project hook refuses every agent's read command that mentions gh api and /merge".
