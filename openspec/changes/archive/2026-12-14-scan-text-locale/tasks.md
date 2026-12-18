# Tasks

## 1. The scanner

- [x] 1.1 A range adding invalid UTF-8 bytes scans with no multibyte warning and the answer of the C locale [sprint 1] (test: sh tools/scan_locale_test.sh bytes)
- [x] 1.2 A step of the scanner that fails ends it with its own scan_text message and exit 2, never 0 or 1 [sprint 1] (test: sh tools/scan_locale_test.sh steps)

## 2. The pull request scan

- [x] 2.1 A failure of the scanner is reported by pr_scan as its own FAIL line with exit 2, never as forbidden text [sprint 1] (test: sh tools/scan_locale_test.sh pr-failure)
- [x] 2.2 pr_scan runs its tr, sort, and grep in the C locale [sprint 1] (test: sh tools/scan_locale_test.sh pr-locale)

## 3. The documents

- [x] 3.1 The scanner's header, docs/codebase-map.md, and docs/conventions.md say the scanner reads bytes in the C locale [sprint 1] (test: sh tools/scan_locale_test.sh docs)

## 4. The verify failure

- [x] 4.1 The backlog groups that read the scanner's usage text expect its new Exits sentence [sprint 1] (test: sh tools/scan_locale_test.sh backlog)
