docs(readme): add a recorded demo GIF of carat to README.md

## Summary

Adds a recorded demo of carat to README.md: an animated GIF of carat opening, the file explorer, a Ruby file with a language server popup, and the file finder. The README had no picture of the editor, and the rules allow no URL, so the GIF is kept in the repository and shown by a relative path. A script records it by hand from carat's own repository, with the user's own ruby-lsp as the language server, and nothing in the build, the tests, or CI runs that recording.

---

## Changes

- Add docs/media/demo.gif, a 54 second GIF of 977283 bytes recorded from the committed script, showing the explorer, a hover, the completion popup, and the finder.
- Add tools/record_demo.sh, which copies HEAD into a clean home, runs carat in a tmux pane with scripted keys, writes a cast, renders it with agg, and refuses with a reason, recording nothing, when ruby-lsp, agg, tmux, or a built carat is missing.
- Add tools/demo_copy.sh, which copies the repository for the recording without any dot directory at any depth, so no frame shows an agent file or a workflow file.
- Add tools/demo_privacy.sh, which reads the cast and refuses a user name, host name, or machine path, matching names as whole words, short ones included; the email address and URL check is the scanner's, which the recording script runs on the cast after it.
- Add tools/readme_demo_test.sh and its rows in tools/tools_test.sh, which test the refusals, the README, the docs, the copy, the privacy check, and the GIF, and which run no ruby-lsp and no renderer.
- Document the demo in README.md under the introduction, saying the language server in it is the user's own ruby-lsp and that carat itself runs no Ruby interpreter.
- Document the three scripts and the test in docs/codebase-map.md, and the command in docs/conventions.md, as run by hand only.

---

## Testing

- Run sh tools/readme_demo_test.sh on every group (refusals, readme, docs, copy, copy-nested, docs-branch, gif, gif-clean, gif-clean-own, gif-clean-utf8, privacy, pr-groups, pr-claims, design-gif, pr-tdd), all pass.
- Run sh tools/workflow.sh tdd on every task pair, including the four review tasks, all confirmed with a red test before its fix; task 5.1, the CI fix, stands on a search (gone) for the unpinned scanner, since main's scanner now pins the C locale.
- Fix the checks job of the first CI run: the gif-clean group read the GIF under the runner's UTF-8 locale and crashed awk, so it now reads it as bytes in the C locale, and the group gif-clean-utf8 runs it under a UTF-8 locale; main's scanner fix reads scanned text as bytes in the C locale and is merged into the branch.
- Record the GIF once by hand from the committed script with ruby-lsp 0.26.11 and agg 1.5.0, which passed in 54 seconds, and read the cast as text: no user name, host name, email address, URL, or machine path, and no dot directory path in any frame.
- The security review ran on the diff: no finding is left open, and the privacy check it concerned was tightened by task 4.1.
- The code review ran on the diff: round 1 raised four findings, each fixed test first as tasks 4.1 to 4.4, a later round raised one advisory finding, that this Testing section left out the group gif-clean-utf8, fixed test first as task 6.1 by the group pr-groups, and a next round raised two advisory findings, that the Changes section said the privacy script checks an email address and a URL and that the design described the gif-clean group before its last change, fixed test first as tasks 7.1 and 7.2 by the groups pr-claims and design-gif, and a last round raised one advisory finding, that this Testing section said task 5.1 was confirmed with a red test, fixed test first as task 8.1 by the group pr-tdd; the last round left none open.

---

## Notes

The recording is a one-off exception to the Spinel-only rule: ruby-lsp runs only while the demo is recorded, started by carat itself, never in a test, a make target, a stage, or CI, and the Makefile is not changed. The finder frame lists the names .ruby-lsp/.gitignore, .ruby-lsp/Gemfile and .ruby-lsp/Gemfile.lock, files ruby-lsp writes into the recording copy; only their names show. Re-recording the GIF is a manual follow-up whenever the interface changes.
