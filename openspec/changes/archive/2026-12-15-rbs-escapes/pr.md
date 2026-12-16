feat(rbs): pin record members, sign bases, ratchet the escapes

## Summary

Checks what escaped from adding RBS: lint now fails a record member with no pin and an abstract base method with no return signature, the guard classifies every counted-apart slot by cause, and a ratchet holds the carat-side counts per root. The user asked on 2026-12-14 to check that nothing escaped from adding RBS, and an audit found record members that needed no pin and carat-side slots that nothing held. Everything is measured at Spinel d6d4a5f0 and main c9550636, and what only Spinel can change is held in docs/deferred.md with its figures.

---

## Changes

- Add the mode classes to tools/spinel_warnings.sh, which sorts every counted-apart slot of a log into a class by cause and sums to the guard's own line, and record the tables of the six roots (bin/carat.rb, the runner, and its four shards) in the design.
- Add a ratchet to the guard: tools/escape_budget.txt holds nine carat-side classes for each of the six roots, a compile over a held count fails naming the root, the class, the counts and the slots, and a count under its row says to lower it.
- Make lint fail a Data or Struct member with no pin, and pin the 49 members of the fifteen records of carat and the tests, the four Manifest members and SearchPattern regexp untyped with a reason.
- Make lint fail a base method that raises NotImplementedError with no return signature, and sign the Host family, the ports, the task and the runner with their families, which takes the 92 skipped signatures of carat and bin to 8.
- Type the explorer lists and Testing assert_true, and move the plugin layer's reasoned untyped from 8 to 10 as the user decided, with UNTYPED_REASONS lowered from 121 to 119 and PROGRAM_UNTYPED_REASONS held at 361.
- Change make generators-check so the copy compiles against a budget of its own, the real rows plus the exact slots the five scaffolds add (never-bound 2, synth-return 3 per shard), derived at run time with the ratchet left on.
- Type the ticked task as present in the tick of the manual async double of carat/doubles/manual_async.rb, so the benchmark program of make bench-budget compiles with no pointer type mismatch under the C compiler CI has, and add the bench_compile group that proves it.
- Read ESCAPE_BUDGET only when CARAT_TOOLS_TEST is set, and make the Makefile refuse it otherwise, so an exported variable cannot turn the ratchet off.
- Fix a record read in lint that scanned past a one-line record or took a trailing comment ending in end for a one-line record.
- Document the ratchet in spinel-notes and conventions, hold the classes only Spinel can change in docs/deferred.md with their figures per root, and add a deferred entry to refactor ManifestCheck so the layer can come back to 6.

---

## Testing

- Run the tdd check of the workflow on every task pair of tasks 1.1 to 13.1, each red commit fails and each fix passes, run-exit 0.
- Run make lint, all pass.
- Run make tools-test-changed, 1410 of 1410 pass.
- Run the code review of the worktree diff, whose findings are closed by the 12 review tasks marked [review] in tasks.md, each with its own test, and the last round left no open finding.
- Run the security review of the worktree diff, which left no open finding on the last round.

---

## Notes

No editor behavior changes, so the change has no delta spec. The user ordered this delivery right after make-test-workflow and before verify-speed, the Spinel bump, grep-speed and use-case-readers, which overrides the plan's own order; the design names the slots and readers that use-case-readers re-reads. No budget, ratio or guard is raised: the plugin layer's figure moves from 8 to 10 only because the four Manifest members were untyped before with no pin, so no code gets looser and the count now names escapes that already existed. Refactoring ManifestCheck so those four members can be typed is left for a follow-up and held in docs/deferred.md.
