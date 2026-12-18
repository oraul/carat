refactor(use-cases): drop every attr_reader of the use cases

## Summary

Removes the last 87 attr_readers from the use cases under carat/use_cases/, so every use case keeps its collaborators in typed instance variables and lint refuses any attr_reader or attr_accessor there. The user asked for no public readers on use cases so that their variables are not exposed for others to depend on; this is part 4 of 4 of use-case-readers, after the commands, plugins, and language parts, and concerns stay out of scope as decided.

---

## Changes

- Refactor HandleKey and the 22 other top-level use cases to hold their parts in typed instance variables with no reader, 26 readers in HandleKey and 61 in the others
- Fix the :normal command so NormalCommandHandler takes the one input state by keyword and holds it, instead of reading it from HandleKey
- Change EditorAssembly to record each shared object of these holders in the wiring ledger right after the holder is built, and to keep PasteText, EraseCommandLine, and DeleteCommandLineText as instance variables with a reader each
- Change lint so READERLESS_DIRS is the one path carat/use_cases/ with carat/use_cases/concerns/ exempt, and a new file or subdirectory there is readerless with no list to edit
- Change the shared-instance guard in test/adapters_assembly.rb to read these holders with held, compared by identity, and to hold the one EraseCommandLine in the deleting of command line text
- Change test/lint_untyped_reasons.rb and the assembly so no reasoned untyped is added and PROGRAM_UNTYPED_REASONS is not raised
- Document in docs/conventions.md and docs/examples.md that a use case keeps typed instance variables and has no attr_reader or attr_accessor
- Archive the change with its design, tasks, and measurements

---

## Testing

- Run each task's own test first red then green through the workflow tdd check, all 7 pairs confirmed
- Run make check on the branch, lint, docs-lint, the stages, the tools tests, and the bench budgets all pass
- Compare make metrics and make bench-budget against main on Spinel 26bc71e3, allocations per key equal in every scenario and no budget raised
- Compare make analysis-budget for bin/carat.rb on both sides, about 27 seconds each with the ratio at 4.14 to 4.21 under the 4.4 guard
- Run the security review, no finding
- Run the code review in rounds, two findings (the identity check of the erase use case and the untyped budget) each closed by a ticked review task with its own test, and the last round had no finding

---

## Notes

None of this changes editor behavior, so the change has no delta spec. The release binary is 5,696 bytes smaller and the time per key moves only within the machine's spread, since the ledger is written once at start. The plan's allocation figures were counted before the Spinel bumps, so the design records the figures at the pin. Concerns and Guarded keep their readers by the user's decision.
