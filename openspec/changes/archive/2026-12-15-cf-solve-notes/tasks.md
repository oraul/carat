# Tasks

## 1. The note on the class-flow solve

- [x] 1.1 The section "Analysis, tests, and the runner" holds one note that names cf_solve and cf_call, the pin d6d4a5f0, and "local scratch experiment" [sprint 1] (test: sh tools/cf_solve_notes_test.sh note)
- [x] 1.2 The note gives the four ideas, each with what it changes, its figures or "not measured", and what is unknown [sprint 1] (test: sh tools/cf_solve_notes_test.sh ideas)
- [x] 1.3 The note says it is local only and never sent, that carat never pins a patched or forked Spinel, names S5 for idea 1 and the narrow loading as carat's lever, and leaves the baseline table alone [sprint 1] (test: sh tools/cf_solve_notes_test.sh links)
- [x] 1.4 The test script is in the code map and tools/tools_test.sh runs each group of it [sprint 1] (test: sh tools/cf_solve_notes_test.sh wired)

## 2. Review findings

- [x] 2.1 Note points at compile-root-cause task 2 for the narrow loading, but the change's narrow loads are task 3 (finding: Note points at compile-root-cause task 2 for the narrow loading, but the change's narrow loads are task 3) [review] (test: sh tools/cf_solve_notes_test.sh pointer)
- [x] 2.2 pr.md still describes the 41-line queue pin that task 3.3 reverted (finding: pr.md still describes the 41-line queue pin that task 3.3 reverted) [review] (test: sh tools/cf_solve_notes_test.sh prtext)

## 3. Test fixes the verify step needed

- [x] 3.1 The plans-into moved, proposals, and mapped rows also accept the archived directory of a change (test: sh tools/workflow_test.sh plans-into-archived)
- [x] 3.2 The queue pin of docs/queue-feature.md is the file at main 79412b66 (test: sh tools/workflow_test.sh plans-into-queue-feature)
- [x] 3.3 The queue pin of docs/queue-feature.md is main's 40 lines, read without the Tools test speed bullet main already filters (test: sh tools/workflow_test.sh plans-into-queue-pin)
