# Proposal: triage the tools backlog

## Why

The user's request of 2026-12-03 planned this sprint (docs/sprints/sprint.20261203T225535Z.md): the 236 backlog entries of the files under tools/ are mostly written against the v1 workflow, which the v1 removal (2573b13, #343) and the trim-guard-rename-workflow change (915da83, #344) cut away, so many describe code that is gone and the live ones cite lines that moved. Each task of the sprint closes the entries whose code is gone, re-points the live ones at today's lines in the design, and fixes the live ones test first.

## What Changes

- The guard (sprint task 1): the 35 entries of tools/agent_guard.sh and the `ruby-guard` queue line are accounted for: 14 fixes (input redirections, cp and mv's target directory, the bare openspec command, a submodule's configuration, the hook's working directory, the JSON escapes \b and \f, a tilde after = or :, uniq's valued options, a relative write after a cd, the printf header, the dangling-link message, one worktree lookup, a named refusal of CRuby, the trailer copies), the rest closed as gone or as duplicates, and one entry (the agent files later starts load) put to the user.
- The gates (sprint task 2): the 49 entries of tools/gates.sh are accounted for: 14 fixes (the content gate and the pull request scan reading binary files, the changed paths read one per line, replace refs, a merge resolution case, the failure count, the scanner's exit status, the attribution block, scenario names, one FAIL line for an added agent file, the session line, the shared bad and ok, the header and comments, the unused TAB, one hosted-origin allowlist), the rest closed as gone or as duplicates.
- The CI scope (sprint task 3): the 24 entries of tools/ci_scope.sh are accounted for: 8 fixes (the changed paths judged whole with no glob expansion, no rename detection, one pull request call, one spin_passed helper, the sha case pattern, the bare PR and HEAD_SHA, the answer comment, the Environment comment), 2 closures (the executable bit, the records header), the rest duplicates.
- The pull request tool (sprint task 4): the 24 entries of tools/open_pr.sh are accounted for: 6 fixes (a branch the tool does not take, one branch pattern, one equality helper, one view call, the scanner status, the whole_match name), the rest closed as gone, as fixed already, or as duplicates.
- The rules and the two scanners (sprint task 5): the 12 entries of tools/rules.sh, tools/scan_text.sh, and tools/pr_scan.sh and the `scan-scheme-host` queue line are accounted for: 9 fixes (RISKY_CONFIG's submodule and trailer keys, the configuration-file formats, the scanner's status on a missing file, the hostless scheme token, the shell test comparison, one log scan, one BRANCH_RE and one TRAILER, the rules header and plain tests, the documentation() comments), 2 closures (the architecture.md-only change, RECORDS_RE's docs/backlog.md), the rest duplicates.
- The spec preview, the test runner, and the warnings wrapper (sprint task 6): the 9 entries of tools/spec_validate.sh, tools/run_tests.sh, and tools/spinel_warnings.sh are accounted for: 4 fixes (one preview directory per change, the OpenSpec package read from the Makefile, the runner's usage, the wrapper's trap), 1 closure (the symbolic links, fixed already), the rest duplicates.
- The docs lint (sprint task 7): the 14 entries of tools/docs_lint.sh are accounted for: 4 fixes (the budget comment's subject, one read of the sprint section, the own-change comment on a detached head, the lanes' sprint size in the header), 2 duplicates of the header fix, the rest closed as gone.
- The metrics and the analysis budget (sprint task 8): the 14 entries of tools/metrics.sh and tools/analysis_budget.sh are accounted for: 6 fixes (compare failing a base name the run lacks, the field read's failure and glob, the picker allocations, the grep floor, the rounds digits), the other 8 duplicates of the compare fix.
- The generators (sprint task 9): the 9 entries of tools/new.sh and tools/spinel/gen_respond_to_tables.rb are accounted for: 7 fixes (the generators' output compiled and the header generator checked by a generators-check stage, a docs-lint placeholder check, the template comment's wrap, the fill comment, the rows' type, the one lookup), 2 duplicates of the placeholder check, none gone.
- The tools test (sprint task 10): the 46 entries of tools/tools_test.sh are accounted for: 18 fixes (the ci_scope fallbacks, filters, stand-alone expectations, and blank line; the open_pr refusals; the forged .git copy; the hook count and TMPDIR runs; the MODIFIED scenario and archived attestation; the bare assignment boundary; the records cases and the line-start marker; the wrapper status; the no-op copies; the pr_scan name and the toolchain stand-in; the refspec defined once; the compare message), 1 duplicate (the records label), the rest closed as gone with the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344). A group that must see a case fail runs one section of the test against a copy of the tree carrying the defect.

No editor behavior changes, so the change has no delta spec.

## Documents

- CLAUDE.md: unchanged, no hard rule and no command changes; the guard and the gates only refuse more of what the rules already forbid
- docs/workflow.md: unchanged, the agents and the steps are the same

## Out of scope

The security sprint's tools items (skill-guard, risky-config-pager, lane-guard-lows-c), which are delivered, and any entry of a backlog file outside tools/.
