# Design

## Context

- main is at c8c64e2f and Spinel is pinned at d6d4a5f0.
- compile-root-cause (`docs/sprints/sprint.20261211T110417Z.md`) is being delivered and changes the Makefile. Two deliveries never change the Makefile at once.
- README.md is 3,209 bytes against its budget of 6144 (`tools/docs_lint.sh:66`), and no paragraph may be over 600 bytes (`:126`). The readme group of `tools/readme_rewrite_test.sh` (`:338`) holds a fixed list of headings.
- carat starts `ruby-lsp` as its Ruby language server (`carat/domain/default_config.rb:865`). The sidebar head reads `carat · main`, the project directory and the branch (`docs/design.md:132`).
- The content gate scans binary files too (`tools/gates.sh:14`), so the GIF's bytes go through `tools/scan_text.sh`.
- The contributor's guard profile runs `sh` only for `tools/gates.sh` (`tools/agent_guard.sh:740`), refuses any command outside its profile, and refuses ruby, irb, gem, bundle, bundler, rake, python, and python3 by name (`:904`).

## Decisions

- One sprint with one task, because the request is one item and the user asked for one sprint. It is not split.
- No security item is in the request, so none comes first.
- The GIF sits under no heading of its own, between the intro and `## Quick start`. That way the readme group's heading list holds and README.md stays within its budget.
- The recording script lives under tools/ and is run directly with sh. It has no make target, because the Makefile is not touched while compile-root-cause is delivered and ruby-lsp never runs in a make target.
- The tools test rows test the GIF and README.md on disk and the script's refusals. They give the script a PATH of stubs without ruby-lsp. They never run a ruby-lsp, real or stub, and never record anything.
- The recording runs on a copy of the repository in a directory named carat on a branch named main, with a HOME of its own and the default theme. That way the frames show the neutral head `carat · main` and no personal path.
- The size budget is 4,194,304 bytes. The frame count is read from the GIF's graphic control extensions by the shell.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- The contributor's guard profile is expected to refuse the recording: `sh` of a script other than tools/gates.sh, and the capture and render tools (script, agg, ffmpeg, cargo). By the user's decision the contributor then stops and asks, never bypassing or changing the guard. Until a recording is made, the GIF rows fail.
- A GIF's compressed bytes could happen to match a forbidden pattern of the scanner. The sprint requires the GIF to pass `sh tools/gates.sh content`.
- docs/codebase-map.md, docs/conventions.md, and tools/tools_test.sh are also touched by compile-root-cause. Each sprint adds its own lines in separate places, so a rebase keeps both.
- If ruby-lsp is slow to start, the recording could catch no popup. The script waits a fixed pause before the hover, and refuses up front when ruby-lsp is missing.
