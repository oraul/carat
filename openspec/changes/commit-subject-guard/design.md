# Design: the commit subject guard

## Tests

Tools tasks name their own script's test, one group per task, written to fail before its fix, and tools/tools_test.sh runs each group as a case so the tools check holds it. Task 1 has the new script tools/commit_subject_guard_test.sh (groups subject-m, subject-file, subject-docs); tasks 2 and 3 use the guard-group and agent-wording groups that tools/architecture_map_test.sh already holds.

## The subject check (theme 1)

The guard fetched from origin's main reads each git command through git_form. The commit arm, which admitted any message, walks the words after the verb and finds the first message option: -m VALUE, -mVALUE, --message=VALUE, --message VALUE (also a prefix of --message), a short cluster ending in m such as -qm or -am, and for a file -F FILE, -FFILE, --file=FILE, --file VALUE (a prefix of --file from --fil on). Only the first message option is judged, so a short first -m with a long second -m (the body or the trailer) passes, and a long first -m is refused. A word after `--` is a path and ends the walk. `--amend` is a plain commit with the same message options; `--amend --no-edit` has none and passes.

The subject of a -m value is its text up to the first line break. The lexer reads a line break inside quotes as a `;` in the word, so the guard cuts the value at its first `;`: a body after a blank line never counts, and a subject holding a `;` is judged only up to it (the guard errs toward admitting; the workflow's checks after each start and at the push still catch it). The subject of a file is its first line that is not blank, read in the -C worktree when given, else the project. A file that does not exist yet, which a command earlier in the same line may write, a `-` (standard input), and an unreadable one pass, since git fails on a missing file itself. The length is awk's `length`, as tools/workflow.sh counts a branch's subjects.

A here-document message never reaches the check: the lexer refuses it first, and a row shows it stays refused.

The refusal reads "a commit subject of 73 characters, over the limit of 72: shorten it and commit again", through the guard's own refuse.

## The GROUP variable (theme 2)

MAKE_VARS lists GROUP in place of AREA, the like-for-like fix the deferred entry names; make_var already admits spaces in a value. The guard case of tools/tools_test.sh takes GROUP="Ex commands and files", a second case holds a GROUP value with spaces, and guard-group, which already fails, joins the default groups of tools/architecture_map_test.sh with its expect row in tools/tools_test.sh.

## The agent wording (theme 3)

One word of .claude/agents/contributor.md changes, area to group, nothing else in the file for this task; agent-wording joins the default groups and its header no longer names it deferred.
