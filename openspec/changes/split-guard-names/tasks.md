# Tasks

## 1. The guard

- [x] 1.1 Strip backticked spans, double-quoted spans, and code names in `splitAgainstUser` of `.claude/workflows/deliver-change.js` before the split test, keeping the exemptions

## 2. Tests

- [x] 1.2 Note the narrowed guard in the planner step of `README.md`
- [x] 2.1 tools-test case in `tools/tools_test.sh` failing before: a decision naming `split.raised` as gone, one quoting the heading "A run_state.sh paragraph splits its Usage list", and one with `text.split(` and a backticked word are not read as a split, and a note that splits the change after a quoted heading still is; the existing cases keep their results
- [x] 2.2 Fix the review finding: a split worded as a directive inside quotes or backticks still stops the run (`directive` in `splitAgainstUser`), with tools-test cases for `"split into two changes"` and a backticked `split` before the brief

## 3. Quality review

- [x] 3.1 Review the diff by the quality reviewer's steps and settle each finding
