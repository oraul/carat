# Proposal: use-case-readers-language, the plan of sprint 20261215T021410Z

## Why

On 2026-12-14 the user asked why the use cases use attr_reader ("I just don't want to be public this variables, so it will be less easy to do maintainance on them") and decided: "And remove all attr reader and set them as instance variable please", then "All in use cases". At main ab20f4ee, 314 attr_readers and attr_accessors remain in 116 of the 212 files under carat/use_cases/. Change plan-use-case-readers plans the work as four parts; this is part 3 of 4.

## What Changes

The plan is `openspec/changes/use-case-readers-language/plan.md`, 4 tasks, delivered on branch chore/use-case-readers-language: ShowDefinition, ShowCompletion, and HighlightView lose their readers with a fix for each read by another class, then completion/, definitions/, docs/, and syntax/ (85 readers in 29 files) join READERLESS_DIRS. Planning only: it changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.
