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

- [ ] 4.1 The privacy check skips any user name or host name under 6 characters (finding: The privacy check skips any user name or host name under 6 characters) [review] (test: sh tools/readme_demo_test.sh privacy)
- [ ] 4.2 The docs group fails every later branch that changes the Makefile (finding: The docs group fails every later branch that changes the Makefile) [review] (test: sh tools/readme_demo_test.sh docs-branch)
- [ ] 4.3 The gif-clean group re-runs the whole-branch content gate on every branch (finding: The gif-clean group re-runs the whole-branch content gate on every branch) [review] (test: sh tools/readme_demo_test.sh gif-clean-own)
- [ ] 4.4 Only top-level dot directories are removed, though the header and test promise none (finding: Only top-level dot directories are removed, though the header and test promise none) [review] (test: sh tools/readme_demo_test.sh copy-nested)
