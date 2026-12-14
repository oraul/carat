# Tasks

## 1. The recording script, README.md, and the documents

- [x] 1.1 The recording script refuses, recording nothing, without ruby-lsp, agg, or a built carat [sprint 1] (test: sh tools/readme_demo_test.sh refusals)
- [ ] 1.2 README.md shows the demo GIF by a relative path and says the language server in it is the user's own ruby-lsp [sprint 1] (test: sh tools/readme_demo_test.sh readme)
- [ ] 1.3 docs/codebase-map.md and docs/conventions.md list the recording script and its test, and no make target, stage, or CI job runs it [sprint 1] (test: sh tools/readme_demo_test.sh docs)

## 2. The recorded GIF

- [ ] 2.1 The demo GIF exists, is a GIF89a of more than one frame, and is at most 4,194,304 bytes [sprint 1] (test: sh tools/readme_demo_test.sh gif)
- [ ] 2.2 The demo GIF passes the content gate [sprint 1] (test: sh tools/readme_demo_test.sh gif-clean)
