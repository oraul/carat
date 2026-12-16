chore(spinel): bump the Spinel pin to 22c7b3d3 and fix what it breaks

## Summary

Moves the Spinel pin from d6d4a5f0 to 22c7b3d3 (the newest commit of Spinel's default branch when the toolchain was built, 2026-12-16) and fixes in carat's code what the new commit breaks. The amended plan gates the bump on the analysis and verify budgets, so the pin moves only because the analysis-budget and metrics-compare checks pass at the new commit with their bounds as they stand and every verify step needs 600 s or less. The notes, the concurrency facts, the workarounds, and the new Spinel support are judged again at the new pin, never carried over from the earlier run at 5d4a2888.

---

## Changes

- Bump SPINEL_REF to 22c7b3d31bb98d5a77fa637f91d336e591135688 after the gate holds, with the pin test and its tools_test rows moved to the new and old pins, and the vendored respond-to header kept as it is since the generator of Spinel is unchanged (the ported generator is typed for strict RBS).
- Fix the C compile of the editor and of every shard at the new pin by requiring Motions after the class Walker, which breaks the require cycle that made Spinel emit a versioned initializer entry for Walker.
- Drop the alias H = D::MessageHistory in test/domain_messages.rb and write D::MessageHistory, its assertions unchanged, which removes the miscompile of the message history entry in the shard compile.
- Fix the two refusals of the new Spinel in carat's code: the private submit_job hand-off to AsyncPort#submit in PluginTasks and GitRequests, and the boxed Array[ContainerListener] of FakeContainers.
- Remove the workarounds the new pin makes unneeded: Position.sure (now refused by lint, with rows for its call forms), the returned arrays of ListTree#walk and ListTree#visit, and the base answer of CompletionPort.
- Adopt Array#join in Keymap#group_key, the one place where a new Spinel support makes the code plainly simpler; every other candidate is left with its reason in the design.
- Lower the rows of tools/escape_budget.txt to the figures at the new pin (116 widened slots in the compile of bin/carat.rb against 1090), and keep the figures tests of the archived typing changes at the pin their designs recorded.
- Document the pin: the dated facts and open notes of docs/spinel-notes.md, the concurrency facts of docs/architecture.md, the upstream probes of docs/deferred.md (Site lines and bands at the new pin), and the build-time baseline and gate figures in the design of the change.

---

## Testing

- Measure the gate at 22c7b3d3 in a scratch copy with the pin's own toolchain: analysis-budget passes (bin/carat.rb ratio 3.99 against its bound 4.4, the runner 4.95 against 6.2), metrics-compare passes against main with no allocation or round regression, and every verify step takes at most 457 s (tools-test), with the other steps between 4 s and 168 s.
- Run the test-first check of every task through the workflow: 55 tasks confirmed (the red commit fails, the fix commit passes), including the dup-of and gone tasks, with exit code 0.
- Run make gates and make docs-lint on the branch head, both pass.
- Run the security review of the diff over its rounds: no finding is open at the last round.
- Run the code review of the diff over three rounds that reported seven findings (the Position.sure lint match and call forms, the pr-text group, the live pin row, the compile-root-cause note group, the blank line, and the deferred.md pins), each applied as a test-first review task; the last round has no open finding.

---

## Notes

The earlier run of this change at 5d4a2888 measured the analysis four to five times slower and test-build over 600 s, so it was superseded; its commits (scopes t1-1 to t5-5) stay in the history and tasks.md records each as a dup-of or gone task. The Spinel notes record that the nullable-local pitfall is gone and that the comparable, plugin-link, desugar, and runner-links investigations are closed at the pin, and docs/deferred.md keeps the upstream probes that still hold. No budget, ratio, cap, or guard is raised, no test is skipped, and nothing is sent to Spinel. CLAUDE.md is unchanged since the Makefile pin line is the only process file that moves.
