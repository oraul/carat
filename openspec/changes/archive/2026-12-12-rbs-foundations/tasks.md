# Tasks

## 1. The baseline target

- [x] 1.1 tools/build_baseline.sh prints a table row from one compile's phase report, its wall seconds, C bytes, and widened count, in the columns of the bump's table [sprint 1] (test: sh tools/build_baseline_test.sh rows)
- [x] 1.2 tools/build_baseline.sh runs one test and the runner cold, warm, and after a one-line edit, in a copy of the tree with an empty cache directory of its own per root, never touching the worktree [sprint 1] (test: sh tools/build_baseline_test.sh compiles)
- [x] 1.3 make build-baseline runs it with the flags of make test-one and make test-build, is listed by make help and in the command table of docs/conventions.md, and docs/spinel-notes.md points to it [sprint 1] (test: sh tools/build_baseline_test.sh target)
- [x] 1.4 The design records the rows of make build-baseline at d6d4a5f0 and at 5d4a2888 [sprint 1] (test: sh tools/build_baseline_test.sh design)

## 2. The widening origins

- [x] 2.1 tools/widen_origins.sh counts the widened slots of a --warn-widen output per file and per origin, split into test and its helpers against carat's own code [sprint 2] (test: sh tools/widen_origins_test.sh count)
- [x] 2.2 make widen-origins compiles a root to C with --warn-widen and prints the counts [sprint 2] (test: sh tools/widen_origins_test.sh target)
- [x] 2.3 The design records the counts, the strict-rbs errors, the untyped slots of make types, the dropped pins, and the elaboration builds at both pins for bin/carat.rb, the runner, and a sample of test programs [sprint 2] (test: sh tools/widen_origins_test.sh design)
- [x] 2.4 docs/queue-feature.md's order line names the order of the remaining RBS sprints the counts give [sprint 2] (test: sh tools/widen_origins_test.sh queue)

## 3. The scoped guard

- [x] 3.1 tools/spinel_warnings.sh fails a build on a widened slot located in a path of the widening scope, and counts and prints one outside it [sprint 3] (test: sh tools/rbs_guard_test.sh widen)
- [x] 3.2 It fails a build on a --strict-rbs error located in a path of the strict scope [sprint 3] (test: sh tools/rbs_guard_test.sh strict)
- [x] 3.3 Every Spinel compile of the Makefile passes --warn-widen and --strict-rbs and the guard's scopes, and CI's compiles go through them [sprint 3] (test: sh tools/rbs_guard_test.sh targets)
- [x] 3.4 The design records the form --strict-rbs takes at both pins and the seconds the two flags add to one test and to the runner [sprint 3] (test: sh tools/rbs_guard_test.sh design)

## 4. The reasons on untyped

- [x] 4.1 Lint fails an untyped in a signature under carat/ whose line carries no reason, with a known good and a known bad row [sprint 4] (test: make test-one T=test/lint_untyped_reasons.rb)
- [x] 4.2 Lint holds the number of reasoned untyped in one place and fails when the tree has more [sprint 4] (test: sh tools/untyped_reasons_test.sh count)
- [x] 4.3 Every untyped signature under carat/ is typed or given its reason [sprint 4] (test: sh tools/untyped_reasons_test.sh sweep)
- [x] 4.4 docs/conventions.md and docs/spinel-notes.md say the rule and where the count lives [sprint 4] (test: sh tools/untyped_reasons_test.sh docs)
- [x] 4.5 The registry generator writes the reason its committed output carries, so the generated registry matches its source again [sprint 4] (test: make test-one T=test/config_sync.rb)

## 5. The typed test helpers

- [x] 5.1 The guard counts a widened slot where its chain starts, the file of its last located note: it fails one that starts in the widening scope wherever the slot is located, and counts and prints one that starts outside it even when it is located inside [sprint 5] (test: sh tools/rbs_guard_test.sh origin)
- [x] 5.2 The guard leaves out the slots Spinel makes itself (the splat parameters `__condr` and `__condk`, a chain of unlocated notes only, a value with no typed form) by a rule that names them, counted and printed apart, never failed [sprint 5] (test: sh tools/rbs_guard_test.sh unplaced)
- [x] 5.3 Both scopes name carat/testing.rb, carat/test_support.rb, and carat/doubles/ [sprint 5] (test: sh tools/rbs_helpers_test.sh scopes)
- [x] 5.4 No widened slot starts in carat/testing.rb that carat's code controls and no strict-rbs error is located there, for the runner and the measured test programs [sprint 5] (test: sh tools/rbs_helpers_test.sh testing)
- [x] 5.5 The same for carat/test_support.rb, which holds no method: its scope entry of 5.3 is the whole of it [sprint 5] (dup-of: 5.3)
- [x] 5.6 The same for carat/doubles/ [sprint 5] (test: sh tools/rbs_helpers_test.sh doubles)
- [x] 5.7 One entry of docs/sprints/deferred.md records the slots Spinel makes and the ones an untyped caller elsewhere starts, with their counts per root and pin and the callers [sprint 5] (test: sh tools/rbs_helpers_test.sh deferred)
- [x] 5.8 main is merged in, the toolchain is the pin main names, and the design and docs/spinel-notes.md record the rows and the counts before and after at that pin [sprint 5] (test: sh tools/rbs_helpers_test.sh figures)

## 6. The findings of the review, round 1.1

- [x] 6.1 Guard groups origin and unplaced and the whole of rbs_helpers_test.sh are run by no check (finding: Guard groups origin and unplaced and the whole of rbs_helpers_test.sh are run by no check) [review] (test: sh tools/rbs_review_test.sh wired)
- [x] 6.2 Testing#table and #cases keep the row in @table_row, so a nested table clobbers the outer row (finding: Testing#table and #cases keep the row in @table_row, so a nested table clobbers the outer row) [review] (test: make test-one T=test/testing_nested_table.rb)
- [x] 6.3 make install and make pack compile through spin with no RBS_FLAGS (finding: make install and make pack compile through spin with no RBS_FLAGS) [review] (test: sh tools/rbs_review_test.sh release)
- [x] 6.4 The comment of copy_tree is garbled (finding: The comment of copy_tree is garbled) [review] (test: sh tools/rbs_review_test.sh copy-comment)
- [x] 6.5 The comment of cat_all promises standard input that it never reads (finding: The comment of cat_all promises standard input that it never reads) [review] (test: sh tools/rbs_review_test.sh cat-comment)
- [x] 6.6 The groups target and design of tools/build_baseline_test.sh fail since task 5.8 repeats the command and the table of the baseline [sprint 5] (test: sh tools/rbs_review_test.sh baseline)
- [x] 6.7 Three reasons on the ivar pins of the gateway, its session, and the completion client run a comment line past 80 columns [sprint 4] (test: sh tools/rbs_review_test.sh gateway-pins)
- [x] 6.8 Five comment lines of the guard's classify run past 76 columns [sprint 3] (test: sh tools/rbs_review_test.sh guard-wrap)

## 7. The findings of the review, round 1.2

- [x] 7.1 build-baseline runs rm -rf on BASELINE_DIR unchecked, so an empty or wide value deletes the checkout (finding: build-baseline runs rm -rf on BASELINE_DIR unchecked, so an empty or wide value deletes the checkout) [review] (test: sh tools/build_baseline_test.sh refusals)

## 8. The findings of the review, round 1.3

- [x] 8.1 build-baseline accepts DIR=build, DIR=tmp, or DIR=tmp/.toolchain and removes it (finding: build-baseline accepts DIR=build, DIR=tmp, or DIR=tmp/.toolchain and removes it) [review] (test: sh tools/build_baseline_test.sh bare-dirs)
- [x] 8.2 spinel-notes says Testing#table holds the row in @row, the code holds it in @table_row (finding: spinel-notes says Testing#table holds the row in @row, the code holds it in @table_row) [review] (test: sh tools/rbs_review_test.sh notes-row)

## 9. The findings of the review, round 1.4

- [x] 9.1 build-baseline runs rm -rf on an absolute DIR outside the tree, such as /etc or /usr (finding: build-baseline runs rm -rf on an absolute DIR outside the tree, such as /etc or /usr) [review] (test: sh tools/build_baseline_test.sh outside-dirs)

## 10. The findings of the review, round 1.5

- [x] 10.1 check_values resolves DIR only when it exists, so a symlinked ancestor under build/ or tmp/ escapes the check (finding: check_values resolves DIR only when it exists, so a symlinked ancestor under build/ or tmp/ escapes the check) [review] (test: sh tools/build_baseline_test.sh symlink-dirs)
- [x] 10.2 Group outside-dirs of build_baseline_test.sh, the regression test of task 9.1, is run by no check (finding: Group outside-dirs of build_baseline_test.sh, the regression test of task 9.1, is run by no check) [review] (test: sh tools/rbs_review_test.sh wired-more)
- [x] 10.3 The comment of check_values runs a line to 103 columns, and its sentences are cut mid-clause (finding: The comment of check_values runs a line to 103 columns, and its sentences are cut mid-clause) [review] (test: sh tools/rbs_review_test.sh baseline-wrap)

## 11. The findings of the review, round 1.6

- [x] 11.1 run writes the one-line edit through a symlink at EDIT in the copy (finding: run writes the one-line edit through a symlink at EDIT in the copy) [review] (test: sh tools/build_baseline_test.sh symlink-edit)
- [x] 11.2 Groups testing and doubles of rbs_helpers_test.sh are run by no check, though the comment says make check runs them (finding: Groups testing and doubles of rbs_helpers_test.sh are run by no check, though the comment says make check runs them) [review] (test: sh tools/rbs_review_test.sh helpers-comment)

## 12. The findings of the review, round 1.7

- [x] 12.1 An EDIT inside build/, tmp/, dist/ or .git passes check_values but is not in the copy, so the edit rows are plain recompiles (finding: An EDIT inside build/, tmp/, dist/ or .git passes check_values but is not in the copy, so the edit rows are plain recompiles) [review] (test: sh tools/build_baseline_test.sh edit-left-out)
- [x] 12.2 check_values packs the tree path into a space-separated pair, so a tree path with a space is always refused with a wrong reason (finding: check_values packs the tree path into a space-separated pair, so a tree path with a space is always refused with a wrong reason) [review] (test: sh tools/build_baseline_test.sh space-tree)

## 13. The findings of the review, round 1.8

- [x] 13.1 A comment line added to Testing#table runs to 82 columns (finding: A comment line added to Testing#table runs to 82 columns) [review] (test: sh tools/rbs_review_test.sh testing-wrap)

## 14. The findings of the review, round 1.9

- [x] 14.1 Section 13 repeats the round number 1.4 of section 9 (finding: Section 13 repeats the round number 1.4 of section 9) [review] (test: sh tools/rbs_review_test.sh round-heads)

## 15. The fix of the verify failure

- [ ] 15.1 MemoryFiles#read_no_link reads through read, so a double that overrides read is reached, and the file ports type read_no_link as a String [sprint 5] (test: make test-one T=test/doubles_memory_files_override.rb)
