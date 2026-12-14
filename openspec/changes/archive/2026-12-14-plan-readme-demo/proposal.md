# Proposal: plan readme-demo, a recorded GIF of carat in README.md

## Why

On 2026-12-14 the user asked: "I want also you to add a video showing the carat in README.md -> you show opening, show the explorer and a file, also the popup for Ruby lsp and also opening a file finder". The same day the user made three decisions:

- "GIF in repo": the demo is an animated GIF kept in the repository and shown by README.md through a relative path, because no URL is allowed.
- "Real ruby-lsp, recording only": a one-off exception to the rule against CRuby. The user's own ruby-lsp runs only while the demo is recorded, started by carat as its configured Ruby language server, and never in a test, a make target, a stage, CI, or a generated file.
- "Plan and deliver now": the sprint is delivered right after this plan merges, beside compile-root-cause, so it never changes the Makefile.

The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261214T062324Z.md`, readme-demo (1 task, change readme-demo, branch chore/readme-demo):
  - task 1, `readme-demo`: a recording script under tools/, run directly with sh, that refuses when ruby-lsp, the renderer, or the release binary is missing; the GIF `docs/media/demo.gif` recorded by it, showing carat opening, the explorer and a Ruby file, a ruby-lsp popup, and the file finder; README.md showing it inline; tools test rows written first; docs/codebase-map.md listing the new files.
- The sprint is delivered right after this plan merges, beside compile-root-cause, and touches no Makefile line.

## Out of scope

- Any delivery, recording, or code change. The sprint does those.
- Every other planned sprint file, which stays as written.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- Any change to tools/agent_guard.sh, which is never bypassed or changed.
- Anything sent to Spinel or its maintainers.

## Impact

- One new sprint file under `docs/sprints/`.
- No delta specs (`skip_specs: true`).
