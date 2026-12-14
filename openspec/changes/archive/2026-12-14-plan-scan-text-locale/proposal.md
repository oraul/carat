# Proposal: plan scan-text-locale, the scanner in the C locale

## Why

On 2026-12-14 pull request #411 (readme-demo, branch chore/readme-demo, head 5ff4babe), which adds the binary file docs/media/demo.gif, failed CI's text check with no hit printed. The runner's gawk, in a UTF-8 locale, warned "Invalid multibyte data detected" while reading the log `tools/scan_text.sh --log` makes with `git log -p --text`, then aborted. `tools/pr_scan.sh` reported the abort as "the pull request holds text CLAUDE.md forbids". The check runs the base commit's scanner, so only a fix on main can help. The user asked "Issue on pr scan" and decided, verbatim: "Hotfix main first".

The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261214T075947Z.md`, scan-text-locale (1 task, change scan-text-locale, branch bugfix/scan-text-locale):
  - task 1, `scan-text-locale`: `tools/scan_text.sh` and `tools/pr_scan.sh` run their text tools in the C locale, reading bytes; a failure of the scanner is reported as one (its own message, exit 2), never as forbidden text; tools test rows written first, with a fixture of invalid UTF-8 bytes made at test time; the scanner's header and docs/codebase-map.md say the locale.
- The sprint is delivered next, beside compile-root-cause and before D1 (plans-as-changes), and touches no Makefile line.

## Out of scope

- Any delivery or code change. The sprint does those.
- Every other planned sprint file, which stays as written.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- .github/workflows/scan.yml, the Makefile, and CLAUDE.md.
- Anything sent to Spinel or its maintainers.

## Impact

- One new sprint file under `docs/sprints/`.
- No delta specs (`skip_specs: true`).
