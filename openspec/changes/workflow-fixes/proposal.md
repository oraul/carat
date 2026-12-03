# Proposal: fix the merge and the workflow

## Why

The user asked on 2026-12-03 for the issues on the merge and in the workflow to be fixed first, before the other sprints. The delivery of the async port and its late review showed seven faults: the merger's squash merge was refused by the auto mode classifier because it chained `cd`, the message redirect, and the merge into one command that no allow rule matched; the review gate stopped the run on findings that were all closed or decided; a review start stopped after the security review alone and the script took it for the end; a resumed run replayed a cached tdd failure and a cached push refusal after both were fixed by hand; the packaging start wrote "security-review skill", which the pr-body gate refuses; verify spent about 68 runner starts and over an hour on one tdd call per task; and tdd accepted a red that failed only on a file the test needed and the fix then added.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes the process only, no editor behavior.

- The merger merges with `gh api` REST only (sprint task 1): its squash merge is its own Bash call, `gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge` with the squash method, the head sha, the title, and the message file an earlier call wrote; `tools/workflow_guard.sh` admits that call alone, for origin's repository, a listed workflow worktree's head, and the archived `pr.md`'s title and message, and a few read-only `gh api` forms for the merger's reads; `.claude/settings.json` holds the allow rule beside the kept deny of `gh pr merge`; the retired `mcp__github__` tools and the hook on them leave `merger.md`.
- The review gate counts as left only the findings still open (task 2): a `settled` list of the review schema holds the findings closed as a task with its reason or decided by the user, reported, never left.
- Every review round runs both skills to the end (task 3): a start that ran only one returns `stopped` saying so, and the script runs the review start again, within a bound.
- A reviewer agent does both reviews (task 3, amended 2026-12-03): the security-review skill's own git commands run in the main checkout, so every run saw an empty diff (all seven checked, async #350 included), and the forked code-review skill returns only "Skill execution completed". The script starts one `reviewer` agent per round, which does the security review and the code review of the worktree diff itself, changes nothing, and returns the security findings, the code findings, and the settled ones; the contributor adds each finding as a `[review]` task and applies it test first; the script loops reviewer then contributor until a round has no finding, at most 10 rounds. The user chose one reviewer for both reviews, not two agents (2026-12-03). This replaces the start-again bound of task 3.
- Every tree-dependent runner command carries the current HEAD in its command text (task 4), so a resume runs it live.
- The packaging start is told the exact words the pr-body gate checks and runs the gate on its body (task 5).
- Verify runs `tools/workflow.sh tdd CHANGE` once for all the done tasks (task 6).
- tdd refuses a red whose only failure is a missing file or a load error (task 7).
- The review loop of this change added seven tasks (8.1 to 8.7): `workflow.sh pr` refuses a title holding a single quote, which the merge call cannot carry, and the prompts say so; the runner profile of the guard names the gh api merge call as the merger's alone, the other profiles' refusals kept under test; deliver.js checks each settled finding by its title against the `[review]` tasks and the `## Decided by the user` entries of tasks.md; tdd refuses a red only when the missing file is one its command names, so a red that fails to load a file the fix adds counts; and docs/workflow.md describes verify's one tdd call, the refused red, and the review rounds.
- The second review loop added five tasks (9.1 to 9.5): deliver.js checks after each reviewer start that the worktree is clean and HEAD unmoved, since the reviewer's Bash can write; tdd's hollow check compares the command's path words with the missing path alone, not the Spinel location prefix, which names the test file; tasks 3.1 and 3.2, replaced by 3.3, become duplicates of it; the code map names five agents; and the branch's long commit subjects are reworded.
- The third review loop added six tasks (10.1 to 10.6): the settled check of deliver.js matches a title for equality with a ticked `[review]` task, its `(finding: ...)` text, or a Decided entry, and does it inside the runner command so the output cap cannot cut it; the allow rule of `.claude/settings.json` is narrowed to the merger's exact form, and the merger writes its message to that file and merges from the main checkout; settled-docs is restored to the default list for task 2.2; the settled-check mock gets a distinctive title and negative rows; and a dirty tree is checked after each contributor start, before the reviewer.
- The fourth review loop added four tasks (11.1 to 11.4): the late-review scope of deliver.js writes its `git log` and `git show --remerge-diff` with `git -C WORKTREE`, since the reviewer starts in the main checkout; README.md, docs/codebase-map.md, and openspec/config.yaml say the reviewer agent does both reviews each round and the contributor applies its findings; the tdd usage header of tools/workflow.sh lists the hollow-red refusal; and CLAUDE.md line 28 now says the contributor applies the reviewer's findings test first and archives (11.4).
- The fifth review loop added five tasks (12.1 to 12.5): a project hook that ran main's merger guard on any command holding `gh api` and `/merge` (12.1) was added and then removed with the sixth loop (13.1), the user choosing only to narrow the allow rule, never a project-wide hook; review-loop-claude finds the proposal open or archived; deliver.js checks after each contributor start that no commit subject on the branch is over 72 characters, and the long subjects of the unpushed branch are reworded; the settled check trusts only a ticked `[review]` task with a test proof (or one duplicating such a task) and the titles the orchestrating session passes in `args.decided`, not a Decided entry the contributor can write; and the fourth-loop bullet is corrected.
- The sixth review loop added two tasks (13.1, 13.2): the project hook of 12.1 is removed and 12.1 closed with the user's reason, and contributor.md and meta.whenToUse of deliver.js say what settles a finding as 12.4 does.
- The seventh review loop added four tasks (14.1 to 14.4): the apostrophe of the archive guidance in openspec/config.yaml is escaped so OpenSpec reads its config; the two commit subjects deliver.js builds no longer carry the change name, so none passes 72 characters; the code map no longer lists the removed hook; and the settled-check stop names a ticked `[review]` task with a test proof and `args.decided`, not a Decided entry.
- The eighth review loop added task 15.1: the settled check of deliver.js, printing the position of each missing title (`missing 3`) in place of its text, so a title longer than the runner's 4000-character output still stops the run; its advisory findings 15.2 and 15.3 name the reviewer in the code map and the guard header and record this loop here.

## Out of scope

- The two workflow items already in `docs/sprints/deferred.md` (the origin gate before the outcome commit, and the conflict on a main already merged).
- Any change to `tools/gates.sh`, `tools/scan_text.sh`, or `tools/agent_guard.sh`: no gate is weakened or changed.
- The architecture-and-map, facet, and git sprints, which follow.

## Docs left unchanged

- CLAUDE.md: line 28 is reworded, since the reviewer agent now does the review each round and the contributor applies its findings test first and archives; no hard rule or command changes.
- docs/conventions.md: unchanged, no make target is added or removed and the stack rules stay.
- docs/architecture.md: unchanged, the workflow is not in it.

## Impact

- `.claude/agents/merger.md`, `.claude/agents/contributor.md`, `.claude/agents/reviewer.md` (new), `.claude/workflows/deliver.js`, `.claude/settings.json`, `tools/workflow_guard.sh`, `tools/workflow.sh`, `tools/workflow_test.sh`.
- `docs/workflow.md`, `README.md`, `docs/codebase-map.md`, and `openspec/config.yaml`: changed, they describe the merger's REST merge, the review loop with its reviewer agent, and verify's one tdd run.
- No delta specs (`skip_specs: true`).
