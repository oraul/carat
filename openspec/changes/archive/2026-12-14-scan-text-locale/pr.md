fix(tools): read scanned text as bytes in the C locale

## Summary

The text scanner now reads every scanned byte in the C locale and reports a failed step of its own as exit 2, so a binary file in a pull request no longer makes CI claim the pull request holds forbidden text. A GIF added by another pull request made the scanner awk warn of invalid multibyte data and crash in the runner UTF-8 locale, and the pull request scan read that crash as a hit with no line printed. The scanner exports LC_ALL=C before any tool runs on the text, and the pull request scan tells a scanner failure apart from a hit.

---

## Changes

- Change tools/scan_text.sh to export LC_ALL=C before any tool reads the text, so a range adding invalid UTF-8 bytes scans with no multibyte warning and the same answer in any locale.
- Change tools/scan_text.sh so a failing awk, grep, sort, cut, sed, tr, wc, cat, or git step ends the scan with its own scan_text message on the standard error and exit 2, never exit 0 with hits dropped.
- Change tools/pr_scan.sh to report any scanner status other than 0 and 1 as its own FAIL scan line with exit 2, never as forbidden text in the pull request.
- Change tools/pr_scan.sh to run its own tr, sort, and grep in the C locale.
- Document in the scanner header, docs/codebase-map.md, and docs/conventions.md that the scanner reads bytes in the C locale.
- Add tools/scan_locale_test.sh with one group per task, which makes its invalid UTF-8 fixture at test time so no committed file holds a byte above 0x7F, and wire it into tools/tools_test.sh.
- Change the backlog groups of tools/tools_backlog_test.sh to expect the scanner usage text with its new Exits sentence.
- Add the OpenSpec change scan-text-locale, archived with no delta spec because no editor behavior changes.

---

## Testing

- Run the six groups of sh tools/scan_locale_test.sh (bytes, steps, pr-failure, pr-locale, docs, backlog), all pass.
- Run the tdd check of the workflow on the six test and fix pairs, each test fails before its fix and passes after, all six confirmed.
- Run the security review of the diff by the reviewer agent: the security review reported no finding.
- Run the code review of the diff by the reviewer agent: the code review reported no finding.

---

## Notes

The user decided on 2026-12-14 to deliver this fix first, because the pull request of readme-demo is blocked by CI text check crashing on its GIF, and CI runs the base commit scanner, so only a fix on main helps it. Once this merges, the readme-demo branch merges main and its CI re-runs. The scanner still exits only 0, 1, or 2, patterns stay all ASCII, and the Makefile and CI workflow are unchanged.
