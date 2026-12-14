# Tasks

## 1. The recording script, README.md, and the documents

- [x] 1.1 The recording script refuses, recording nothing, without ruby-lsp, agg, or a built carat [sprint 1] (test: sh tools/readme_demo_test.sh refusals)
- [x] 1.2 README.md shows the demo GIF by a relative path and says the language server in it is the user's own ruby-lsp [sprint 1] (test: sh tools/readme_demo_test.sh readme)
- [x] 1.3 docs/codebase-map.md and docs/conventions.md list the recording script and its test, and no make target, stage, or CI job runs it [sprint 1] (test: sh tools/readme_demo_test.sh docs)

## 2. The recorded GIF

- [x] 2.1 The demo GIF exists, is a GIF89a of more than one frame, and is at most 4,194,304 bytes [sprint 1] (test: sh tools/readme_demo_test.sh gif)
- [x] 2.2 The demo GIF passes the content gate [sprint 1] (test: sh tools/readme_demo_test.sh gif-clean)

## 3. The first recording refused: the copy and the finder

The first recording stopped at its own check: a frame of the finder showed `.claude/agents/contributor.md`, whose front matter holds a model name. The cast also showed the hover works (a float from 28.0 to 34.2 s), and the finder landing on a test file, which carat's own code would improve.

- [x] 3.1 The demo copy of the repository leaves out its dot directories, so no frame shows .claude or .github, and is listed in the map [sprint 1] (test: sh tools/readme_demo_test.sh copy)

## 4. Review round 1

The reviewer found four things; each is a task with its own red test.

- [x] 4.1 The privacy check skips any user name or host name under 6 characters (finding: The privacy check skips any user name or host name under 6 characters) [review] (test: sh tools/readme_demo_test.sh privacy)
- [x] 4.2 The docs group fails every later branch that changes the Makefile (finding: The docs group fails every later branch that changes the Makefile) [review] (test: sh tools/readme_demo_test.sh docs-branch)
- [x] 4.3 The gif-clean group re-runs the whole-branch content gate on every branch (finding: The gif-clean group re-runs the whole-branch content gate on every branch) [review] (test: sh tools/readme_demo_test.sh gif-clean-own)
- [x] 4.4 Only top-level dot directories are removed, though the header and test promise none (finding: Only top-level dot directories are removed, though the header and test promise none) [review] (test: sh tools/readme_demo_test.sh copy-nested)

## 5. CI of the pull request

The checks job failed in tools-test: the gif-clean group fed the GIF's bytes to the scanner's awk under the runner's UTF-8 locale, where awk warned of invalid multibyte data and crashed.

- [x] 5.1 The gif-clean group reads the GIF under a UTF-8 locale without an awk warning or crash [sprint 1] (gone: grep -L -x 'LC_ALL=C' tools/scan_text.sh | grep .)

Main's scanner now pins the C locale itself (it reads the text as bytes whatever the caller's locale), so the unpinned scanner this task fixed is gone: its red passed under the machine's mawk, which has no multibyte rule to fail, and failed only under gawk, so the task stands on a search for that code. The `gif-clean-utf8` group stays as a regression row.

## 6. Review round 1.1

The reviewer found one advisory finding; it is a task with its own red test.

- [x] 6.1 pr.md Testing section omits the gif-clean-utf8 group added after it was written (finding: pr.md Testing section omits the gif-clean-utf8 group added after it was written) [review] (test: sh tools/readme_demo_test.sh pr-groups)

## 7. Review round 1.2

The reviewer found two advisory findings; each is a task with its own red test.

- [x] 7.1 pr.md says demo_privacy.sh refuses an email address or a URL, which it does not check (finding: pr.md says demo_privacy.sh refuses an email address or a URL, which it does not check) [review] (test: sh tools/readme_demo_test.sh pr-claims)
- [x] 7.2 design.md describes the gif-clean group as it was before tasks 4.3 and 5.1 (finding: design.md describes the gif-clean group as it was before tasks 4.3 and 5.1) [review] (test: sh tools/readme_demo_test.sh design-gif)

## 8. Review round 2.1

The reviewer found one advisory finding; it is a task with its own red test.

- [ ] 8.1 pr.md says task 5.1 was confirmed with a red test, but it now stands on a gone search (finding: pr.md says task 5.1 was confirmed with a red test, but it now stands on a gone search) [review] (test: sh tools/readme_demo_test.sh pr-tdd)
