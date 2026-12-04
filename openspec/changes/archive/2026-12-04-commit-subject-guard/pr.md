feat(guard): refuse a git commit subject over 72 characters

## Summary

The agent guard now refuses a git commit whose subject is over 72 characters, so the contributor rewrites it on the spot. The workflow caught such subjects only after a start or at the push, which cost reword starts, and the same sprint closes two small guard and wording items that waited in the deferred list.

---

## Changes

- Add a subject check to the commit arm of git_form in tools/agent_guard.sh that refuses a subject over 72 characters, judged on the first paragraph of the first -m message or -F file with its lines joined as the commit does, with a reason naming the length and the limit
- Judge a -F file read in the project or the -C worktree, and refuse one written earlier on the same line by git mv, rm, restore, merge, checkout, worktree add, make, sh, openspec, or npx, since its old content would be stale
- Skip a blank first -m, as git takes the next -m as the subject, and judge a subject holding a semicolon whole
- Admit the GROUP make variable in place of AREA in the guard, with a case for a value holding spaces
- Document the limit in the guard header, in contributor.md (count the subject before committing), in docs/workflow.md, and in the design notes of the change
- Change the word area to group in the codebase-map line of contributor.md
- Add tools/commit_subject_guard_test.sh with a group per rule, list it in the codebase map, and run its groups from tools/tools_test.sh
- Run the guard-group and agent-wording groups of tools/architecture_map_test.sh by default

---

## Testing

- Run the test of every task with its own command through the tdd step, each red before its fix and green after, all confirmed
- Run the security review, a reviewer agent pass over the diff from origin/main, which ended with no open finding after the findings of eleven earlier rounds were each applied as a test-first review task
- Run the code review, a reviewer agent pass over the same diff, which ended with no open finding after the same rounds
- Run the pr-body gate on this body, which passes

---

## Notes

No editor behavior changes, so the change has no delta spec. The user decided before the run that this sprint edits tools/agent_guard.sh and .claude/agents/contributor.md. The deferred entry on rename and delete following a directory swapped for a link stays out of scope.
