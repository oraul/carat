# Design

## Context

- main is at f6c27188 and Spinel is pinned at d6d4a5f0.
- `tools/scan_text.sh --log` reads `git log -p ... --text` (`:94`), so every file's bytes reach its awk (`:100`) as lines. Nothing in the scanner sets the locale.
- CI's `scan` workflow runs the base commit's `tools/pr_scan.sh` (`.github/workflows/scan.yml:49`), which fails on any status of the scanner other than 0 and prints the forbidden-text line (`tools/pr_scan.sh:33` to `:55`).
- Reproduced while planning, in a throwaway repository with a fixture of invalid UTF-8 bytes: under `LC_ALL=C.UTF-8` gawk 5.2.1 prints the same warning as CI, and under `LC_ALL=C` it prints none. The scanner's answer also differs between the two locales even under mawk, because `grep -o` in a UTF-8 locale ends a match at an invalid byte.
- The scanner's later awk, grep, and sort steps (`:122`, `:136` to `:158`) run without a check of their status, so a crash there would drop hits silently.
- The gates (`tools/rules.sh:99`) and the pull request opener (`tools/open_pr.sh:67`) already read status 2 as a failed scanner.
- A change to `tools/scan_text.sh` needs CLAUDE.md, docs/conventions.md, or docs/workflow.md, or the proposal's "unchanged" line (`tools/gates.sh:31`).

## Decisions

- One sprint with one task, because the request is one item and the user asked for one sprint. It is not split.
- The item is the only one in the request, so no ordering of security items applies.
- The scanner exports `LC_ALL=C` before it runs any tool on the text, so every tool it runs reads bytes. `tools/pr_scan.sh` does the same for its own `tr`, `sort`, and `grep`.
- The scanner exits only 0, 1, or 2. Any failing step prints its own `scan_text:` message and exits 2. `tools/pr_scan.sh` reports any status other than 0 and 1 as a failure of the scanner, with its own message, and exits 2.
- The fixture is written at test time with printf octal escapes. No committed file of the change holds a byte above 0x7F, because the fix's own pull request is read by main's old scanner in the runner's UTF-8 locale.
- The gawk row uses a PATH whose awk is gawk when gawk is present, and its label says so when gawk or the C.UTF-8 locale is missing.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- The runner's crash ("malloc(): unaligned tcache chunk detected") did not happen locally, so the rows test the warning and the answer, not the crash. The end-to-end proof is readme-demo's CI run after its branch merges main.
- A machine without the C.UTF-8 locale cannot show the warning. The row says so rather than passing silently.
- docs/codebase-map.md and tools/tools_test.sh are also touched by compile-root-cause. Each sprint adds its own lines in separate places, so a rebase keeps both.
