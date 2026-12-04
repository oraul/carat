# Design: the commit subject guard

## Tests

Tools tasks name their own script's test, one group per task, written to fail before its fix, and tools/tools_test.sh runs each group as a case so the tools check holds it. Task 1 has the new script tools/commit_subject_guard_test.sh (groups subject-m, subject-file, subject-docs); tasks 2 and 3 use the guard-group and agent-wording groups that tools/architecture_map_test.sh already holds.

## The subject check (theme 1)

The guard fetched from origin's main reads each git command through git_form. The commit arm, which admitted any message, walks the words after the verb and finds the first message option: -m VALUE, -mVALUE, --message=VALUE, --message VALUE (also a prefix of --message), a short cluster ending in m such as -qm or -am, and for a file -F FILE, -FFILE, --file=FILE, --file VALUE (a prefix of --file from --fil on). Only the first message option is judged, so a short first -m with a long second -m (the body or the trailer) passes, and a long first -m is refused. A word after `--` is a path and ends the walk. `--amend` is a plain commit with the same message options; `--amend --no-edit` has none and passes.

The subject of a -m value is its first paragraph, the way git log --format=%s reads it (rounds 3 and 5 replaced the first line break of the first version): the leading blank lines are dropped, then the lines up to the first blank line are joined with single spaces. The lexer keeps a line break inside quotes as the character \001 in the word, so the guard splits the value at its \001: a body after a blank line never counts, and a subject holding a `;` is judged whole (task 4.2 changed this from a cut at the first `;`). The subject of a -F file is its first paragraph in the same way, the lines up to its first whitespace-only line joined by spaces after the leading blank lines, read in the -C worktree when given, else the project. A file that does not exist passes only when no write precedes the commit on the line: after a write of the line (a redirect, cp, mv, touch, rm, git mv, rm, restore, merge, checkout, worktree add, make, sh, openspec, npx), a -F file is refused, existing or not, before the check that it exists (rounds 6 to 10, tasks 9.1, 10.1, 11.1, 13.2). A `-` (standard input) and an unreadable file pass, and git fails on a missing file itself. The length is awk's `length`, as tools/workflow.sh counts a branch's subjects.

A here-document message never reaches the check: the lexer refuses it first, and a row shows it stays refused.

The refusal reads "a commit subject of 73 characters, over the limit of 72: shorten it and commit again", through the guard's own refuse.

## The GROUP variable (theme 2)

MAKE_VARS lists GROUP in place of AREA, the like-for-like fix the deferred entry names; make_var already admits spaces in a value. The guard case of tools/tools_test.sh takes GROUP="Ex commands and files", a second case holds a GROUP value with spaces, and guard-group, which already fails, joins the default groups of tools/architecture_map_test.sh with its expect row in tools/tools_test.sh.

## The agent wording (theme 3)

One word of .claude/agents/contributor.md changes, area to group, nothing else in the file for this task; agent-wording joins the default groups and its header no longer names it deferred.

## Review round 1 (theme 4)

Update of the change after the first review (the OpenSpec update step); both findings stay inside the guard's commit arm.

A relative -F file is read against the project, not against a preceding cd (task 4.1). The guard allows `cd tmp/.NAME && git commit -F msg.txt`, where git reads tmp/.NAME/msg.txt, while subject_of_file looks in the project or the -C worktree. The guard now remembers a cd of the same line (judge sets `moved`, in the one shell that walks every command, whatever the operator before it) and refuses a git commit whose first message option is a -F file with a relative path after it, naming the absolute path or git -C as the way out. A refusal is chosen over tracking the directory because an operator such as a pipe or `||` can leave the real directory unchanged, so a tracked one could still name the wrong file. An absolute path and a -m message are not affected.

A -m subject holding a semicolon is judged only up to it, with no test row (task 4.2). The cut at the first ";" came from the lexer reading a line break inside quotes as a ";", which a literal ";" of the subject cannot be told from, so a subject of 73 characters or more holding a ";" passed. The lexer now keeps a line break inside quotes as the character \001 in the word, and subject_of_message cuts at the first \001: a body after a line break never counts, and a ";" belongs to the subject, judged whole. The rows of the review-semicolon group pin it: a subject with a ";" over 72 characters in all is refused, one of 72 passes, and a line break still ends the subject.

## Review round 2 (theme 5)

Update of the change after the second review (the OpenSpec update step); the finding stays inside the guard's commit arm.

A -m message that starts with a line break passes the subject check with an empty subject (task 5.1). subject_of_message cut the message at its first \001, so a message opening with a line break left an empty string, which passed, while git strips leading empty lines and takes the first non-blank line as the subject, as subject_of_file already does. subject_of_message now drops the leading blank lines, meaning \001, spaces and tabs, before it cuts at the first \001. The rows of the review-leading-break group pin it: a message opening with one or several line breaks, or with blank lines holding spaces or tabs, then a subject over 72 characters is refused, one of 72 passes, and a body after the subject still never counts.

## Review round 3 (theme 6)

Update of the change after the third review (the OpenSpec update step); the finding stays inside the guard's commit arm.

The guard cuts the subject at its first line break, but the workflow counts the whole first paragraph (task 6.1). tools/workflow.sh counts subjects with git log --format=%s, which joins the lines of the first paragraph with single spaces, each line stripped of its trailing whitespace and the leading blank lines dropped. The guard judged only the first line, so a -m message or a -F file of two 40-character lines with no blank line between them passed the guard and was refused later by the workflow, the reword the guard was added to avoid. The guard now judges the first paragraph the way %s does: subject_of_message joins the \001-separated lines up to the first blank line (spaces and tabs, then \001 or the end of the message), and subject_of_file does the same for a file with awk, ending at the first whitespace-only line. The header of the guard and docs/workflow.md say so. The earlier rows that relied on a single line break ending the subject now put a blank line before the body, as git does. The rows of the review-paragraph group pin it: two lines joined to 81 or 73 characters are refused, 36 and 35 joined to 72 pass, a blank line (empty or spaces and tabs) ends the subject, trailing spaces are dropped and leading ones counted, for a -m message and for a -F file alike.

## Review round 5 (theme 8)

Update of the change after the fifth review (the OpenSpec update step); the finding is in this document only, no code changes.

design.md still says the subject is the text up to the first line break (task 8.1). The section on the subject check kept the rule of the first version, the first line break for a -m value and the first non-blank line for a file, which rounds 3 and 5 replaced: the guard judges the first paragraph with its lines joined by spaces and drops the leading blank lines. The section now states the first-paragraph rule for both, and the test reads that section only.

## Review round 6 (theme 9)

Update of the change after the sixth review (the OpenSpec update step); the finding stays inside the guard's commit arm and its header.

A -F file written earlier on the same line is judged by its old content (task 9.1). subject_of_file reads the file when the guard runs, before any command of the line has run, so a file that already exists and is rewritten by an earlier command of the same line (`printf ... > tmp/message.txt && git commit -F tmp/message.txt`) was judged by its stale content: a stale short file passed a long new subject, which the workflow's check refused later, and a stale long file refused a call that rewrote it short. The guard now remembers a write of the line the way it remembers a cd (judge sets `wrote`, in the one shell that walks every command): a redirection to anything but /dev/null, or a path argument of cp, mv, touch, or rm, sets it, and a git commit whose first message option is a -F file, absolute or relative, is refused after it, naming a write of the file in an earlier call as the way out. A refusal is chosen over comparing paths because two spellings of one path (a link, a leading ./, an absolute form) could still hide the write. The not-yet-written case stays as it was: a file that does not exist and is written by no command of the line passes, since git fails on a missing file itself. A -m message, standard input (-F -), and a line with no write are not affected. The header of the guard says so. The rows of the review-stale-file group pin it: a redirect, cp, mv, touch, or rm before -F FILE is refused, for a stale short file and a stale long one, with -F, -FFILE, and --file=FILE; a redirect to /dev/null, a -m message, and -F - pass as before.

## Review round 7 (theme 10)

Update of the change after the seventh review (the OpenSpec update step); the finding stays inside the guard's git arm and its header.

git mv, git rm, git restore earlier on the line are not counted as a write of a -F file (task 10.1). The stale-file check of task 9.1 set `wrote` only for a redirection or for cp, mv, touch, rm, but the git verbs mv, rm, and restore, which the profile also admits, create, remove, or rewrite files too: `git mv tmp/a tmp/b && git commit -q -F tmp/b` was judged on a tmp/b that did not exist yet and passed, the long subject reaching the workflow's later check. git_form now sets `wrote_now` for those three verbs, so the commit that follows is refused with the same message. git add stays out of it, since it does not change a file's content. The rows of the review-git-write group pin it: git mv, git rm, and git restore before -F FILE are refused (also behind git -C), and git add before -F FILE passes.

## Review round 8 (theme 11)

Update of the change after the eighth review (the OpenSpec update step); the finding stays inside the guard's command arms and its header.

A -F file written by make, sh, openspec, npx, or git merge earlier on the line is not counted as a write (task 11.1). The stale-file check of tasks 9.1 and 10.1 set `wrote_now` for a redirection, cp, mv, touch, rm, and git mv, rm, restore, but the profile also admits make, sh tools/..., openspec, npx, git merge origin/main, and git checkout, any of which can create or rewrite a file: a make target that writes tmp/m, then `git commit -F tmp/m` on one line, was judged on the file as it was before the line ran, so a missing file passed and a stale one was judged by its old content. judge now sets `wrote_now` for make, sh, openspec, and npx, and git_form for merge and checkout, so the commit that follows is refused with the same message; the guard cannot know what a target or a script writes, so it counts the call itself as a write. The header names them all. The rows of the review-script-write group pin it: each of them before -F FILE is refused, behind git -C too for the git verbs, and the same call before a -m message, and after the commit, passes.

## Review round 10 (theme 13)

Update of the change after the tenth review (the OpenSpec update step); both findings stay inside commit_form and git_form of the guard.

An empty or blank first -m passes, though git then takes the next -m as the subject (task 13.1). commit_form judged the first -m it met, but git joins every -m as a paragraph and its cleanup drops a blank one, so in `git commit -m '' -m LONG` the subject is LONG while the guard judged the empty first message and let a subject over 72 pass. commit_form now skips a -m value made only of spaces, tabs, and line breaks (the lexer's \001), in every form (-m VALUE, -mVALUE, --message=VALUE, --message VALUE, a cluster as in -qm), and keeps walking to the next message option, so the first non-blank -m is judged. When every -m is blank nothing is judged, as git refuses an empty message itself. A -F option still decides at once. The rows of the review-blank-m group pin it: `-m '' -m LONG` and `-m ' ' -m LONG` are refused, `-m '' -m SHORT` and a lone blank -m pass, and a blank first -m before a -F file leaves the file judged.

git worktree add earlier on the line is not counted as a write of a relative -F file (task 13.2). `git worktree add tmp/.zz && git -C tmp/.zz commit -F m.txt` passed because the worktree did not exist when the guard read tmp/.zz/m.txt, so the file was taken as missing, while worktree add then checks out a tracked m.txt that may have a long first paragraph. git_form now sets `wrote_now` for worktree add, as it does for checkout and merge, so the commit that follows is refused with the stale-file message. worktree remove, list, and prune stay out of it. The rows of the review-worktree-write group pin it: worktree add before -F FILE is refused, also with --file=FILE, and passes before a -m message, before -F -, and after the commit.

## Review round 11 (theme 14)

Update of the change after the eleventh review (the OpenSpec update step); the finding is in this document only, no code changes.

design.md still says a missing -F file passes though a write earlier on the line is refused (task 14.1). The subject-check section said a -F file that does not exist yet, which a command earlier in the same line may write, passes. Tasks 9.1, 10.1, 11.1 and 13.2 changed this: subject_of_file refuses any -F file, existing or not, after a write of the line, before it checks that the file exists. The sentence now says a missing file passes only when no write precedes the commit on the line, and points to the round 6 to 10 sections.
