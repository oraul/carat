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
