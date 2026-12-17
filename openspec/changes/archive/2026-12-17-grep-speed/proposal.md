# Proposal: grep-speed, the plan of sprint 20261214T043844Z

## Why

This plan was a sprint file until the user dropped that directory on 2026-12-14; plans-into-changes moved it here, its text as it was, so the change that delivers it holds it.

## What Changes

The plan is `openspec/changes/grep-speed/plan.md`, 2 tasks, delivered on branch feature/grep-speed. Planning only: it changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.

## Delivery

- The grep picker keeps the results a narrowing replaced, so a backspace takes them back with no line checked, and shows what a search from nothing shows; the paste into the command line is one search and one prompt update. Both change how fast the editor answers and nothing it shows, so the change holds no delta spec and the spec scenario that a backspace starts the search again, with the counts marked, stays true as written.
- CLAUDE.md: unchanged, the Makefile changed only the value of the grep allocation budget and the comments that cite it, no target, command, or rule.
