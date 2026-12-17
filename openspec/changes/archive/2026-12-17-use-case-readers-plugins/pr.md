refactor(plugins): drop the readers of the plugins use cases

## Summary

Removes every attr_reader and attr_accessor from carat/use_cases/plugins/, so a plugin use case keeps its collaborators in typed instance variables and no other class reads them. This is part 2 of 4 of use-case-readers, which the user asked for so that the use cases no longer expose their variables; it follows part 1 (#429) and changes no editor behavior.

---

## Changes

- Remove the 56 readers and accessors of the 13 files of carat/use_cases/plugins/, each variable now a typed instance variable with its rbs line, and add the directory to READERLESS_DIRS of test/lint.rb so the guard refuses a new one.
- Build the parts of PluginHost in EditorAssembly and hand them over by keyword, so the host holds only what it uses and PluginSyntax reaches HighlightView and FormatDocs from the assembly.
- Give each read by another class a fix that is not a reader by another name: FileRequests and GitRequests hold the files port and the buffer list themselves, and ProgramRead answers its text and failure in one value.
- Let the job holders answer questions in place of their ids: PluginTask answers owned_by?, matches?, numbered, cancelled_on, and report_to, and CommitListener, ContainerAnswer, and ContainerLogView answer runs? and cancel_on.
- Record the shared objects of the directory in the WiringLedger and read them in test/adapters_assembly.rb with held, so every holder the guard checked before is still checked.
- Rewrite the test reads of the removed readers in the same commit pairs, keeping every row, label, and assertion.
- Read the plugins plan from the archive once the change is archived in the tools group plan-readers-counts.

---

## Testing

- Run the tdd step over all 11 tasks of the change, each with a test that failed before its fix and passed after it, all confirmed.
- Run make build, dev-build, test-build, bench-budget, and metrics on main and on the branch at Spinel 22c7b3d3: allocations per key equal in all twelve scenarios, every budget of bench-budget held, and re-narrowing rounds equal at 1 and 1.
- Run make analysis-budget for bin/carat.rb three times on each side: 18.9 to 22.3 seconds on main and 19.2 to 23.3 on the branch, the ratio within the guard of 4.4 once repeated and never raised.
- Run the security review of the worktree diff: no finding, so tasks.md holds no review task.
- Run the code review of the worktree diff: no finding, so tasks.md holds no review task.

---

## Notes

Concerns stay out of scope as the user decided: carat/use_cases/concerns/, Guarded and its registry reader, and the concern rules of test/lint.rb are unchanged, so PluginSyntax answers the registry from a private method. The release binary grows by 13,632 bytes (0.14 percent) for the ledger records and the assembly's parts; no budget, ratio, or cap was raised. The language and core use cases follow as parts 3 and 4.
