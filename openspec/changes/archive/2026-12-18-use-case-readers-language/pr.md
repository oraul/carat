refactor(use-case-readers): remove readers of language use cases

## Summary

Removes every attr_reader from the use cases of completion, definitions, docs, and syntax, so each holder keeps its collaborators in typed instance variables instead of public readers. The user decided on 2026-12-14 that no use case keeps a reader, and this is part 3 of 4 of use-case-readers, following the commands (#429) and the plugins (#430); the core follows after it.

---

## Changes

- Refactor ShowDefinition so IdleTask no longer reads its request: InputController takes the one definition request by keyword and hands it to IdleTask, which reads whether an answer arrived as it does for the hover and signature requests.
- Refactor ShowCompletion so HandleKey no longer reads its close_completion: the assembly keeps the one CloseCompletion and hands it to HandleKey by keyword.
- Refactor HighlightView to count tokenized rows in a RowCount record that the assembly builds, keeps, and hands it, so the bench and test/editor_syntax.rb read the count from the assembly.
- Refactor the 85 readers of 29 files in completion, definitions, docs, and syntax into typed instance variables, with each shared object recorded in the wiring ledger after its construction.
- Change test/adapters_assembly.rb to check every holder of the four directories with held and equal?, as before, and keep the completion parts that were assembly locals as instance variables of the assembly so they stay checked.
- Change READERLESS_DIRS in test/lint.rb to add the four directories, so make lint refuses a reader there, public or after private.
- Document the design measurements against main, and archive the change with its plan.

---

## Testing

- Run the test-first pairs of all six tasks through the tdd step in a throwaway worktree, each red commit fails and each fix passes, exit 0.
- Compare main at 990cca2e with the branch on Spinel 26bc71e3 across make build, dev-build, test-build, bench-budget, metrics, and analysis-budget, with allocations per key equal in every scenario and every bench budget held, none raised.
- Measure the analysis time of bin/carat.rb at 26.1, 25.8, and 26.3 seconds on the branch against 26.8, 26.9, and 26.0 on main, with a ratio of 3.97 to 4.18 under the guard of 4.4, and a release binary 23,936 bytes larger.
- Run the security review of the worktree diff by the reviewer agent: no finding, so tasks.md holds no review task.
- Run the code review of the worktree diff by the reviewer agent: no finding, so tasks.md holds no review task.

---

## Notes

No editor behavior changes, so the change has no delta spec: a definition answer is still shown on the idle tick it arrives, a pasted newline in insert mode still closes an open completion menu, and the bench prints the same tokenized rows. The plan's allocation figures for lh, j, and insert were counted at ab20f4ee, before the Spinel bumps, and the design records the figures at the pin. The concerns, with Guarded and its registry reader, stay out of scope as the user decided, and the core (part 4) follows.
