# Tasks

## 1. The guard refuses a commit subject over 72 characters (sprint task 1, commit-subject-guard)

- [x] 1.1 Refuse in the commit arm of git_form a git commit whose first -m message (-m VALUE, -mVALUE, --message=VALUE, --message VALUE, a cluster as in -qm) is over 72 characters, judged by the first -m alone, an amend included, a here-document still refused [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-m)
- [x] 1.2 Judge the first paragraph of the first -F file (-F FILE, -FFILE, --file=FILE, --file FILE) the same way, read in the project or the -C worktree [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-file)
- [x] 1.3 Name the limit in the header of tools/agent_guard.sh, say in contributor.md to count the subject and that the guard refuses a longer one, and name the guard's check in docs/workflow.md [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-docs)

## 2. The guard admits the GROUP make variable (sprint task 2)

- [x] 2.1 Put GROUP in MAKE_VARS in place of AREA, take GROUP="Ex commands and files" in the guard case and add a case of a GROUP value with spaces, and run guard-group by default with its expect row [sprint 2] (test: sh tools/architecture_map_test.sh guard-group)

## 3. The contributor agent says the group of each file (sprint task 3)

- [x] 3.1 Change the word area to group in the codebase-map line of contributor.md, and run agent-wording by default with its expect row [sprint 3] (test: sh tools/architecture_map_test.sh agent-wording)

## 4. Review round 1 (findings of the reviewer)

- [x] 4.1 A relative -F file is read against the project, not against a preceding cd (finding: A relative -F file is read against the project, not against a preceding cd) [review] (test: sh tools/commit_subject_guard_test.sh review-cd)
- [x] 4.2 A -m subject holding a semicolon is judged only up to it, with no test row (finding: A -m subject holding a semicolon is judged only up to it, with no test row) [review] (test: sh tools/commit_subject_guard_test.sh review-semicolon)

## 5. Review round 2 (findings of the reviewer)

- [x] 5.1 A -m message that starts with a line break passes the subject check with an empty subject (finding: A -m message that starts with a line break passes the subject check with an empty subject) [review] (test: sh tools/commit_subject_guard_test.sh review-leading-break)

## 6. Review round 3 (findings of the reviewer)

- [x] 6.1 The guard cuts the subject at its first line break, but the workflow counts the whole first paragraph (finding: The guard cuts the subject at its first line break, but the workflow counts the whole first paragraph) [review] (test: sh tools/commit_subject_guard_test.sh review-paragraph)

## 7. Review round 4 (findings of the reviewer)

- [x] 7.1 The reflowed header line of the make and openspec forms is 107 characters (finding: The reflowed header line of the make and openspec forms is 107 characters) [review] (test: sh tools/commit_subject_guard_test.sh review-header-width)

## 8. Review round 5 (findings of the reviewer)

- [x] 8.1 design.md still says the subject is the text up to the first line break (finding: design.md still says the subject is the text up to the first line break) [review] (test: sh tools/commit_subject_guard_test.sh review-design-subject)

## 9. Review round 6 (findings of the reviewer)

- [x] 9.1 A -F file written earlier on the same line is judged by its old content (finding: A -F file written earlier on the same line is judged by its old content) [review] (test: sh tools/commit_subject_guard_test.sh review-stale-file)

## 10. Review round 7 (findings of the reviewer)

- [x] 10.1 git mv, git rm, git restore earlier on the line are not counted as a write of a -F file (finding: git mv, git rm, git restore earlier on the line are not counted as a write of a -F file) [review] (test: sh tools/commit_subject_guard_test.sh review-git-write)

## 11. Review round 8 (findings of the reviewer)

- [x] 11.1 A -F file written by make, sh, openspec, npx, or git merge earlier on the line is not counted as a write (finding: A -F file written by make, sh, openspec, npx, or git merge earlier on the line is not counted as a write) [review] (test: sh tools/commit_subject_guard_test.sh review-script-write)

## 12. Review round 9 (findings of the reviewer)

- [x] 12.1 No tools_test.sh case runs the review-script-write group of task 11.1 (finding: No tools_test.sh case runs the review-script-write group of task 11.1) [review] (test: sh tools/commit_subject_guard_test.sh review-tools-case)
- [x] 12.2 Comment of subject_of_file has a run-on line of about 125 characters and ragged wrapping (finding: Comment of subject_of_file has a run-on line of about 125 characters and ragged wrapping) [review] (test: sh tools/commit_subject_guard_test.sh review-comment-width)

## 13. Review round 10 (findings of the reviewer)

- [x] 13.1 An empty or blank first -m passes, though git then takes the next -m as the subject (finding: An empty or blank first -m passes, though git then takes the next -m as the subject) [review] (test: sh tools/commit_subject_guard_test.sh review-blank-m)
- [x] 13.2 git worktree add earlier on the line is not counted as a write of a relative -F file (finding: git worktree add earlier on the line is not counted as a write of a relative -F file) [review] (test: sh tools/commit_subject_guard_test.sh review-worktree-write)

## 14. Review round 11 (findings of the reviewer)

- [x] 14.1 design.md still says a missing -F file passes though a write earlier on the line is refused (finding: design.md still says a missing -F file passes though a write earlier on the line is refused) [review] (test: sh tools/commit_subject_guard_test.sh review-design-missing-file)

## 15. CI failure on the pull request (the check run spin)

- [x] 15.1 The guard-group cases depend on the runner git config (finding: The guard-group cases depend on the runner git config) [review] (test: sh tools/commit_subject_guard_test.sh review-ci-config)
