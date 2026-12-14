# Proposal: a recorded demo in README.md

## Why

The user asked on 2026-12-14 for a video of carat in README.md: carat opening, the explorer and a file, the popup of the Ruby language server, and the file finder. The sprint file is `docs/sprints/sprint.20261214T062324Z.md`, task 1. The user decided, asked and answered: the demo is an animated GIF kept in the repository and shown inline by a relative path, since the rules allow no URL; the language server in it is the user's own ruby-lsp, a one-off exception to the Spinel-only rule, limited to the recording; and the sprint is delivered now, beside compile-root-cause, so it changes no Makefile. This change adds no editor behavior.

## What Changes

- A recording script, `tools/record_demo.sh`, run by hand with sh: it copies HEAD to a directory named carat on a branch named main in a home of its own, runs carat in a tmux pane of 110 by 32 with scripted keys and fixed pauses, writes an asciicast, and renders the GIF with agg. It refuses, with `refused:` and a reason, recording nothing, when ruby-lsp or agg is not on the PATH or `build/bin/carat` is not built (tasks 1.1, 1.2).
- README.md shows the GIF under the intro by a relative path and says the language server in the demo is the user's own ruby-lsp, keeping its sentence that carat needs no Ruby interpreter to build or to run (task 1.3).
- `docs/codebase-map.md` lists the script and its test; `docs/conventions.md` lists the command (task 1.4).
- The recorded GIF, `docs/media/demo.gif`, is made from the committed script at the user's direction, and passes the content gate (tasks 1.5, 1.6).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The Makefile, any make target, stage, or CI job that runs the recording: ruby-lsp runs only while the demo is recorded.
- A video format, a hosted file, or a link to a site.
- Any Spinel change; nothing is sent to Spinel or its maintainers.
