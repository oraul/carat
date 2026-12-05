fix(tools): triage the tools backlog and fix its live entries

## Summary

Triages the 236 backlog entries of the files under tools/, closing those whose code the v1 removal and the trim-guard-rename-workflow change cut away and fixing the live ones test first. The entries were mostly written against the v1 workflow, so many described code that is gone and the live ones cited lines that moved, which left the guard, the gates, and their tests with known unfixed defects. Each sprint task closes its entries as gone or as duplicates, or fixes them with a red test and a fix, and the review rounds added further fixes of the same files.

---

## Changes

- Fix the agent guard: input redirections, cp and mv target directories, the bare openspec command, a submodule's core.worktree, the hook's working directory for a relative write, the JSON escapes b and f, a tilde after an equals sign or a colon, uniq's valued options, the dangling-link message, a named refusal of CRuby, and the trailer copies.
- Fix the gates and the two scanners: read binary files in the content gate and the pull request scan, read the changed paths one per line, judge the origin url as git reads it, refuse more scheme and userinfo forms, read a secret in a YAML flow mapping, and fix the attribution block, the failure count, and the scanner's exit status.
- Fix the CI scope and the pull request tool: judge changed paths whole with no glob expansion and no rename detection, make one pull request call, share the spin_passed and equality helpers, refuse a branch the tool does not take, and make one view call.
- Fix the helper scripts: keep the spec preview of a failed run, read the OpenSpec package from the Makefile and refuse an odd value, fix the docs lint comments and sprint read, fail metrics compare on a missing base name, refuse a GREP_RUNS that is not a positive number, and fix the runner's usage and the wrapper's trap.
- Add a generators-check stage that compiles the output of the generators and checks the header generator, and a docs-lint placeholder check, with the generators' comments and rows fixed.
- Fix the tools test: the ci_scope fallbacks and filters, the open_pr refusals, the forged .git copy, the hook count and TMPDIR runs, the bare assignment boundary, the records cases, and the toolchain stand-in, and remove the cases of code the v1 removal took away.
- Add tools/tools_backlog_test.sh, with one group per fixed entry and per review finding, each failing before its fix, and a default-groups group that keeps its group list and header complete.
- Rewrap the comments this change adds at 76 columns, restore the file modes of tools/agent_guard.sh and tools/spec_validate.sh as on main, and remove a stray empty file under test.
- Document the triage in the archived tools-backlog change, whose tasks.md accounts for every entry as a fix, a closure with a failing search, or a duplicate.

---

## Testing

- Run make gates, all gates pass.
- Run sh tools/tools_backlog_test.sh with every group, all pass.
- Run sh tools/workflow.sh tdd for the change, which proves each done task with its red commit failing and its fix passing, exit 0.
- The security review: the reviewer agent reviewed the diff over several rounds, its findings on the origin url, the userinfo of a scheme, the hook's working directory, and a submodule's core.worktree each became a review task with its own red test and were fixed, and the last round returned no open finding.
- The code review: the reviewer agent reviewed the diff over the same rounds, its findings on the wrap limit, the group list, the file modes, the stray file, and the scopes comment each became a review task with its own red test and were fixed, and the last round returned no open finding.

---

## Notes

No editor behavior changes, so the change has no delta spec. The entry about agent files that later starts load is put to the user and not decided here. The tools sprint left the backlog files outside tools/ and the security sprint's tools items out of scope.
