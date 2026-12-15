# Proposal: use-case-readers-core, the plan of sprint 20261215T021411Z

## Why

On 2026-12-14 the user asked why the use cases use attr_reader ("I just don't want to be public this variables, so it will be less easy to do maintainance on them") and decided: "And remove all attr reader and set them as instance variable please", then "All in use cases". At main ab20f4ee, 314 attr_readers and attr_accessors remain in 116 of the 212 files under carat/use_cases/. Change plan-use-case-readers plans the work as four parts; this is part 4 of 4.

## What Changes

The plan is `openspec/changes/use-case-readers-core/plan.md`, 2 tasks, delivered on branch chore/use-case-readers-core: HandleKey loses its 26 readers with a fix for the :normal command's read, then the top-level use cases (87 readers in 23 files) lose theirs and lint refuses any attr_reader or attr_accessor anywhere under carat/use_cases/. Planning only: it changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.
