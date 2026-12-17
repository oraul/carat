refactor(use-cases): remove readers from the command use cases

## Summary

Removes every attr_reader and attr_accessor from the actions, buffers, ex, files, history, search, and visual use case directories, and makes the lint rule refuse a reader after private too. The owner asked for use cases that keep their variables as typed instance variables, not public readers, and this is part 1 of 4 of that work.

---

## Changes

- Remove 86 readers in 51 files of the seven command directories, each now a typed instance variable line, and add the seven directories to the readerless list of the lint.
- Change FindMatch, ActionHandler, and ExHandler so no other class reads their variables: JumpToMatch holds the last search itself, ActionHandler answers reads_as? and repeats?, and ExHandler enters its names into the table's index.
- Change ActionTable to enter the grammar kind of a handler once at registration, so the per-key path makes fewer calls.
- Add a full_name lookup to ExTable, which CompleteCommandLine asks in place of the handler name.
- Change EditorAssembly to record every shared object of the seven directories in the wiring ledger, build the three path use cases a plugin host holds, and hand them to PluginHost by keyword.
- Change test/adapters_assembly.rb and lint to read each holder through the ledger, so every holder checked before is still checked, including the handlers a register function builds.
- Change reader_problems in test/lint.rb to refuse an attr_reader or attr_accessor after private as well, with the same message.
- Fix the design to name the seventh grammar kind, search, and fix the review test to find the archived design by its directory name.
- Fix the cache prune in tools so a compile that has ended and is not yet reaped no longer refuses it, and correct the prune header to say so.

---

## Testing

- Run each task test first and see it fail, then pass, with make test-one for the carat tests and the tools test scripts for the prune fixes; the tdd check confirmed every red and green pair.
- Run the whole suite with make test, the lint, and the tools tests, all pass.
- Measure on Spinel 22c7b3d3 against main at c5471357: allocations per key equal in all twelve scenarios, every bench budget held, analysis ratio 3.96 to 4.38 under the guard of 4.4, and the release binary 0.14 percent larger.
- Run the security review of the diff, no finding is open.
- Run the code review of the diff in rounds, and every finding it raised is closed by a ticked review task with its own red test, tasks 4.1 to 4.4 and 5.2, none open.

---

## Notes

Concerns stay out of scope as decided: carat/use_cases/concerns, Guarded, and its registry reader keep theirs, and docs/architecture.md and docs/conventions.md are unchanged. The plugins, language, and core use cases follow as parts 2 to 4, one at a time. No editor behavior changes, so the change has no delta spec. The plan's allocation figures were taken before the Spinel bump, and at the new pin main and the branch both allocate lh 21.0, j 22.0, and insert 24.0 per key.
