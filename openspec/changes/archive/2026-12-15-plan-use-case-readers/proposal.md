# Proposal: plan use-case-readers, no reader in the use cases

## Why

On 2026-12-14 the user asked: "Also do an analysis on use cases, why are they using attr reader? I just don't want to be public this variables, so it will be less easy to do maintainance on them", then placed the work "After grep-speed" and decided its scope: "And remove all attr reader and set them as instance variable please", then "All in use cases". It finishes use-case-surface, whose parts c and d left docs/queue-backlog.md in #298 (47acf22a) and were never requeued; parts a and b (#244, #248) made discovery/ and windows/ readerless with the WiringLedger. Concerns stay out, by the user's decision: "We need to think on concern... but for now only the uses cases change them...".

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add four planned changes, delivered one at a time in this order, after grep-speed and before containers-log-view, never beside a backlog sweep:
  - `openspec/changes/use-case-readers-commands/plan.md`, 4 tasks, branch chore/use-case-readers-commands: actions/, buffers/, ex/, files/, history/, search/, and visual/, 86 readers in 51 files;
  - `openspec/changes/use-case-readers-plugins/plan.md`, 10 tasks, branch chore/use-case-readers-plugins: plugins/, 56 readers in 13 files, PluginSyntax's registry a private method;
  - `openspec/changes/use-case-readers-language/plan.md`, 4 tasks, branch chore/use-case-readers-language: completion/, definitions/, docs/, and syntax/, 85 readers in 29 files;
  - `openspec/changes/use-case-readers-core/plan.md`, 2 tasks, branch chore/use-case-readers-core: the top-level use cases, 87 readers in 23 files, then lint refuses any attr_reader or attr_accessor under carat/use_cases/.
- Each plan has its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md.

## Out of scope

- Any delivery or code change. The plans do those.
- carat/use_cases/concerns/, the classes providing the Guarded reader other than PluginSyntax, and the concern rules of test/lint.rb, docs/architecture.md, and docs/conventions.md.
- The readers of the adapters (218, EditorAssembly's among them), plugins, drivers, and domain.
- tools/, the workflow, and the Makefile, which plan-tools-test-speed plans beside this.
- Backlog, queue, and deferred entries: none holds this work, so none moves.

## Impact

- Four new planned changes under `openspec/changes/`.
- No delta specs (`skip_specs: true`).
