# Proposal: the scanner reads bytes

## Why

The user decided on 2026-12-14 ("Hotfix main first") that this fix is delivered now, beside compile-root-cause, because the pull request of readme-demo adds a binary file, a GIF, and CI's text check failed on it with no hit printed: the scanner's awk, gawk in a UTF-8 locale on the runner, warned of invalid multibyte data on the bytes of the GIF that `git log -p --text` hands it as lines, then crashed, and `tools/pr_scan.sh` read the crash as a hit and printed that the pull request holds forbidden text. CI runs the base commit's `tools/pr_scan.sh`, so only a fix on main helps that pull request. The sprint file is `docs/sprints/sprint.20261214T075947Z.md`. This change adds no editor behavior.

## What Changes

- `tools/scan_text.sh` exports `LC_ALL=C` before it runs any tool on the text, so awk, grep, sed, sort, cut, tr, and wc read bytes and no file's bytes are decoded: a range adding invalid UTF-8 bytes scans with no multibyte warning, and gives the same answer in whatever locale the caller runs it (task 1.1).
- A step the scanner runs that fails (its awk, grep, sort, cut, sed, tr, wc, cat, or git) ends it with its own `scan_text:` message on the standard error and exit 2, never exit 0 with hits dropped nor exit 1 (task 1.2).
- `tools/pr_scan.sh` exports `LC_ALL=C` for its own tr, sort, and grep, and reads any status of the scanner other than 0 (clean) and 1 (hits) as a failure of the scanner: its own "FAIL scan:" line saying tools/scan_text.sh failed and what was not read, exit 2, never the line that the pull request holds forbidden text (tasks 2.1 and 2.2).
- The scanner's header, `docs/codebase-map.md`, and `docs/conventions.md` say the scanner reads bytes in the C locale (task 3.1).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Constraints

- Nothing of the change holds a byte above 0x7F: its own pull request is read by main's old scanner in the runner's UTF-8 locale. The invalid UTF-8 fixture of the tests is made at test time with printf octal escapes.
- The patterns of `tools/scan_text.sh` and `tools/rules.sh` stay all ASCII; `.github/workflows/scan.yml`, the Makefile, and CLAUDE.md are unchanged. The scanner still exits only 0, 1, or 2, which is how `tools/rules.sh` and `tools/open_pr.sh` read it.
- Every existing scan row keeps its answer.

## Out of scope

- The files of compile-root-cause and readme-demo (their sprint files, worktrees, and branches); once this merges, readme-demo's branch merges main and its CI re-runs, the end-to-end proof.
- Nothing is sent to Spinel or its maintainers.
