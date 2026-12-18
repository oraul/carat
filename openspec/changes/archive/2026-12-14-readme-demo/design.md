# Design

## Context

The sprint file has one task. Its tests are rows of `tools/tools_test.sh` calling groups of `tools/readme_demo_test.sh`; each group is one task of `tasks.md`, so each has its own command. The groups that read the README, the docs, and the GIF fail before their change by reading the tree; the refusal group runs the script in a temporary directory with a PATH of stubs.

## Decisions

- The user's decisions hold and are not asked again: GIF in the repository, shown by a relative path; the real ruby-lsp, for the recording only, started by carat as its configured Ruby language server (`language.ruby.lsp ruby-lsp`); delivered now, with no change to the Makefile.
- Capture by tmux, not by script(1): the pane is taken as text with its colors every 0.2 seconds (`capture-pane -p -e`), and each change is one event of an asciicast whose time the script counts, so the pauses are fixed whatever the machine does, and no byte of the terminal's stream is cut inside a character. The renderer is agg, which draws the cast; ffmpeg only shrinks a GIF over its budget of 4,194,304 bytes. No interpreter is run by name: the cast is written by sh, sed, and awk.
- The wait for ruby-lsp to index the copy is cut from the recording (`settle`), so the popups show at once; the wait is `DEMO_LSP_WAIT` seconds.
- The copy is HEAD through `git archive`, committed on a branch named main, in a directory named carat of a home made for the recording, with a user file that trusts that directory (`language.trusted_roots ~/carat`), since a server starts on its own only under a trusted root. No frame shows a user name, a host name, or a path but the repository's own; the script refuses to write a GIF whose cast shows the home, the root, the temporary directory, the user name, or the host name, or holds text `tools/scan_text.sh` forbids.
- The tests never run ruby-lsp, agg, or carat: the refusal rows give the script a PATH of stubs that write a marker when run, and fail when the marker exists.
- Only the refusals run in `make tools-test`; the recording is by hand, at the user's direction, and the GIF is checked by the groups that read its bytes (the magic, the frame count, the size, the content gate).

## Risks

- The keys are scripted against a tree the script does not see; a first recording may need a pause or a key changed, and the frames are read before the GIF is committed.
- agg's flags and the theme string are those of its documentation as remembered; a refusal of agg is printed whole.

## The first recording

- The copy moves into `tools/demo_copy.sh SRC DEST` so a test can run it on a small repository without any recording: HEAD only, no directory whose name starts with a dot (`.claude`, `.github`, which hold agent files the demo does not need and a model name the rules forbid in a frame), committed on a branch named main. The recording script calls it.
- The hover was not missing: the cast shows the float from 28.0 to 34.2 s, so the keys stay. The finder query becomes `explorer/plugin`, one substring that only `carat/plugins/explorer/plugin.rb` holds, so the demo ends on carat's own code; the completion is typed as `RootW`, which leaves the popup fewer rows than `Root` did.
- These two script edits (the query and the completion) show only in a recording, so no test reads them; the recording is read again before the GIF is committed.

## The second recording

- The second recording read as wanted: the hover float shows from 28.0 to 34.2 s, the completion narrows to the one row `Carat::Domain::RootWord`, the finder opens on 4207 files with no `.claude` or `.github` path, and it ends on `carat/plugins/explorer/plugin.rb` open in a second tab. The GIF is 977283 bytes, so it was not shrunk.
- One thing shows that the copy does not hold: the finder's first list names `.ruby-lsp/.gitignore`, `.ruby-lsp/Gemfile`, and `.ruby-lsp/Gemfile.lock`, which ruby-lsp writes into the copy while it runs. Only the names show, with no content and no path of the machine, and the content gate passes, so the GIF is kept as it is; the files are the language server's own work, which the demo is about.

## The first review round

- The privacy check moves out of `tools/record_demo.sh` into `tools/demo_privacy.sh CAST [PATHWORD...]`, so a test can run it on a cast of its own without any recording. A path word (the home, the root, the work directory) shorter than 6 characters is still skipped, since it would match any frame; the user name and the host name are matched as whole words (`grep -w`) at any length, so a user `ann` or a host `box` is found in a path and `annual` is not. The recording script calls it.
- The `docs` group no longer compares the Makefile with the merge base: it ran on every later branch and failed any that edited the Makefile. The search for `record_demo` in the Makefile, the workflows, and the test rows already holds that nothing runs the script. The new group `docs-branch` runs the real group in a throwaway repository whose branch changes the Makefile, and it passes.
- The `gif-clean` group reads the demo's own bytes as a text diff (`git diff --no-index --text`, read under `LC_ALL=C`, so the scanner's awk sees bytes whatever the locale; task 5.1 added the group `gif-clean-utf8` to hold that under a UTF-8 locale) through `tools/scan_text.sh --diff`, not the content gate of the whole branch, so a violation on an unrelated commit does not fail it. The new group `gif-clean-own` runs the real group in a throwaway repository with a bad commit elsewhere (it passes) and with a bad GIF (it fails).
- `tools/demo_copy.sh` removes every directory whose name starts with a dot, at any depth, with `find -prune`; the new group `copy-nested` commits one under `tools` and one under `test/fixtures`, and finds none in the copy.
- `pr.md` was written before task 5.1 and listed the groups by hand, so it left out `gif-clean-utf8` and the CI fix. The new group `pr-groups` reads the Testing bullet of `pr.md` and requires every group of the default list by name, itself included, so a group added later and not listed fails it.

## The second review round

- `pr.md` said `tools/demo_privacy.sh` refuses an email address or a URL, but the script checks only the user name, the host name, and the path words; the email and URL check is `tools/scan_text.sh`, which `tools/record_demo.sh` runs on the cast after it. The new group `pr-claims` reads the `tools/demo_privacy.sh` bullet of `pr.md` and fails when it names an email address or a URL without saying the scanner does that check.
- The first-review-round bullet on the `gif-clean` group was written before tasks 4.3 and 5.1: the group now feeds the GIF's bytes as a text diff (`git diff --no-index --text`, read under `LC_ALL=C`) to `tools/scan_text.sh --diff`, with no splitting of runs, and task 5.1 added the group `gif-clean-utf8` for the UTF-8 locale of CI. The new group `design-gif` requires that bullet to name the diff read and the C locale and not the old splitting.
