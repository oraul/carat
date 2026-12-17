# Tasks

## 1. The memo of the grep search

- [x] 1.1 design.md records at 22c7b3d3 where a key of the grep scenario goes (typing apart from backspaces, the scan, rank, rows, and render) and its milliseconds and allocations per key before [sprint 1] (test: sh tools/grep_speed_test.sh grep-before)
- [x] 1.2 A backspace to a query a narrowing left takes its results back and checks no line, and typing, backspace, and a search from nothing show the same rows in the same order [sprint 1] (test: make test-one T=test/editor_grep_memo.rb)
- [x] 1.3 A file added or a new listing drops the kept results, so a backspace never serves the rows of a file set that changed [sprint 1] (test: make test-one T=test/editor_grep_memo_files.rb)
- [x] 1.4 design.md records the milliseconds and allocations per key of the grep scenario after, and grep's budget in SCENARIO_BUDGETS is lowered to the measured figure [sprint 1] (test: sh tools/grep_speed_test.sh grep-after)

## 2. A paste into the command line is one search and one prompt update

- [x] 2.1 A bracketed paste of N characters into the command line runs one search and one prompt update and ends with the text, cursor, highlight, and results typing the same characters gives [sprint 2] (test: make test-one T=test/editor_paste_cmdline.rb)

## 3. The paste scenario of the benchmark

- [x] 3.1 bench/keys.rb has a scenario that pastes a string into the grep picker as one bracketed chunk [sprint 2] (test: sh tools/grep_speed_test.sh paste-scenario)
- [x] 3.2 design.md records the milliseconds and allocations per key of the paste scenario after, and SCENARIO_BUDGETS holds its allocation budget one above the measured figure [sprint 2] (test: sh tools/grep_speed_test.sh paste-after)

## 4. Review round 1.1

- [x] 4.1 The new load_budget rows break the sorted order of the file (finding: The new load_budget rows break the sorted order of the file) [review] (test: sh tools/grep_speed_test.sh budget-order)
- [x] 4.2 The usage comment lists the groups paste-scenario and paste-after twice (finding: The usage comment lists the groups paste-scenario and paste-after twice) [review] (test: sh tools/grep_speed_test.sh usage-groups)

## 5. Review round 1.2

- [x] 5.1 The budget-order and usage-groups groups of grep_speed_test.sh are not run by tools_test.sh (finding: The budget-order and usage-groups groups of grep_speed_test.sh are not run by tools_test.sh) [review] (test: sh tools/grep_speed_test.sh rows-run)

## 6. Review round 1.3

- [x] 6.1 The SCENARIO_BUDGETS comment still lists grep at 684.0 and omits grep-paste from its scenario list (finding: The SCENARIO_BUDGETS comment still lists grep at 684.0 and omits grep-paste from its scenario list) [review] (test: sh tools/grep_speed_test.sh budgets-comment)
- [x] 6.2 conventions.md names the scenarios whose budgets CI enforces without the grep-paste scenario (finding: conventions.md names the scenarios whose budgets CI enforces without the grep-paste scenario) [review] (test: sh tools/grep_speed_test.sh conventions-paste)

## 7. Review round 1.4

- [x] 7.1 A deferred entry still names grep's allocation budget as 1100 (finding: A deferred entry still names grep's allocation budget as 1100) [review] (test: sh tools/grep_speed_test.sh deferred-budget)

## 8. Review round 1.5

- [x] 8.1 The deferred-budget group fails once the deferred entry it reads is delivered (finding: The deferred-budget group fails once the deferred entry it reads is delivered) [review] (test: sh tools/grep_speed_test.sh closed-change)

## 9. Review round 1.6

- [ ] 9.1 closed-change group hard-codes the current grep-paste budget and figure (finding: closed-change group hard-codes the current grep-paste budget and figure) [review] (test: sh tools/grep_speed_test.sh retuned-budget)
