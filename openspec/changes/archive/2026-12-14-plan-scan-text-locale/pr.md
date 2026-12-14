chore(sprints): plan scan-text-locale for the pull request scan

## Summary

Plans one sprint, scan-text-locale, that makes the text scanner read bytes in the C locale and report a failure of the scanner as one, never as forbidden text. Pull request 411 failed CI's text check with no hit printed: the runner's gawk, in a UTF-8 locale, decoded the bytes of a GIF from the scanner's log, warned, and aborted, and the pull request scan reported that abort as text CLAUDE.md forbids. The check runs the base commit's scanner, so only a fix on main can help, and the user decided to fix main first.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261214T075947Z.md with one task, scan-text-locale, to be delivered on branch bugfix/scan-text-locale.
- Describe in that task the fix: tools/scan_text.sh and tools/pr_scan.sh run their text tools in the C locale, and a failed scanner step prints its own message and exits 2.
- Describe in that task the tests written first: a fixture of invalid UTF-8 bytes made at test time, scanned under C.UTF-8 with gawk and compared with the C locale, and a row that a scanner failure is not reported as forbidden text.
- Archive the OpenSpec change plan-scan-text-locale, with its proposal, design, and tasks, and no delta spec.

---

## Testing

- Run sh tools/workflow.sh sprint-check on the sprint file, which reports ok with 1 task.
- Run make check-stage S=docs-lint, all checks pass.
- Run make check-stage S=gates, all checks pass.
- Run the security review of the diff, which ended with no open finding.
- Run the code review of the diff, which ended with no open finding.

---

## Notes

This change plans work and changes no code, so nothing of the scanner is tested here. The sprint is delivered next, beside compile-root-cause and before plans-as-changes, and touches no Makefile line. Once it merges, the branch of pull request 411 merges main and its CI runs again, which is the end-to-end proof. Pull request 411 and the sprint files, worktrees, and branches of compile-root-cause and readme-demo are not touched.
