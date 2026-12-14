# Tasks

## 1. The recording script

- [ ] 1.1 The recording script refuses, recording nothing, without ruby-lsp, agg, or a built carat [sprint 1] (test: sh tools/readme_demo_test.sh refusals)
- [ ] 1.2 No make target, stage, test, or CI job runs the recording, and the Makefile is unchanged [sprint 1] (test: sh tools/readme_demo_test.sh unwired)

## 2. README.md and the documents

- [ ] 2.1 README.md shows the demo GIF by a relative path and says the language server in it is the user's own ruby-lsp [sprint 1] (test: sh tools/readme_demo_test.sh readme)
- [ ] 2.2 docs/codebase-map.md and docs/conventions.md list the recording script and its test [sprint 1] (test: sh tools/readme_demo_test.sh docs)

## 3. The recorded GIF

- [ ] 3.1 The demo GIF exists, is a GIF89a of more than one frame, and is at most 4,194,304 bytes [sprint 1] (test: sh tools/readme_demo_test.sh gif)
- [ ] 3.2 The demo GIF passes the content gate [sprint 1] (test: sh tools/readme_demo_test.sh gif-clean)
