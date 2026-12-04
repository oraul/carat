# Tasks

## 1. The guard refuses a commit subject over 72 characters (sprint task 1, commit-subject-guard)

- [ ] 1.1 Refuse in the commit arm of git_form a git commit whose first -m message (-m VALUE, -mVALUE, --message=VALUE, --message VALUE, a cluster as in -qm) is over 72 characters, judged by the first -m alone, an amend included, a here-document still refused [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-m)
- [ ] 1.2 Judge the first line of the first -F file (-F FILE, -FFILE, --file=FILE, --file FILE) the same way, read in the project or the -C worktree [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-file)
- [ ] 1.3 Name the limit in the header of tools/agent_guard.sh, say in contributor.md to count the subject and that the guard refuses a longer one, and name the guard's check in docs/workflow.md [sprint 1] (test: sh tools/commit_subject_guard_test.sh subject-docs)

## 2. The guard admits the GROUP make variable (sprint task 2)

- [ ] 2.1 Put GROUP in MAKE_VARS in place of AREA, take GROUP="Ex commands and files" in the guard case and add a case of a GROUP value with spaces, and run guard-group by default with its expect row [sprint 2] (test: sh tools/architecture_map_test.sh guard-group)

## 3. The contributor agent says the group of each file (sprint task 3)

- [ ] 3.1 Change the word area to group in the codebase-map line of contributor.md, and run agent-wording by default with its expect row [sprint 3] (test: sh tools/architecture_map_test.sh agent-wording)
