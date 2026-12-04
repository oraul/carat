# Proposal: plan the three folder sweep sprints

## Why

The user asked on 2026-12-04, before sleeping, for more cleanup sprints planned per folder for the rest of the backlog, at least 10 folders per sprint. The backlog still holds 298 files; the plan-backlog-sweeps run plans three file sweeps of 30 of them beside this one, and 33 more are on hold until Glass warm round 2 merges, since round 2 re-skins those files. The 235 files left, 439 entries, were written against older code, so many name code that no longer exists and the live ones cite stale lines.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261204T221834Z.md` (sweep five, the use cases), 15 tasks, one per folder of carat/use_cases, 142 entries of 74 backlog files.
- Add `docs/sprints/sprint.20261204T221835Z.md` (sweep six, the core and its edges), 14 tasks: carat/domain in three by file name, doubles, the two kept adapters, ports, drivers, the ruby and hello plugins, config, bin, bench, carat.rb, and README.md, 163 entries of 85 backlog files.
- Add `docs/sprints/sprint.20261204T221836Z.md` (sweep seven, the tests, docs, specs, and CI), 8 tasks over 30 folders: test in two by file name, test/runner, docs, .github/workflows, .claude, openspec/specs, and openspec/changes/archive, 134 entries of 76 backlog files.
- Move every entry of the 235 backlog files into its task whole, and remove the emptied files.
- In `docs/queue-backlog.md`: remove `bench-scenarios`, `map-currency`, and `lsp-gateway-split`, whose last parts moved, and renumber the Pool; narrow `assembly-tidy`, `comment-wrap-tidy`, `messages-tidy-b`, `plugin-host-tidy-b`, `ci-trust-lows`, `domain-names-tidy`, `use-case-dups`, `testing-tidy`, and `domain-tidy`; record the plan and the hold, with its 33 files, in the Decisions.
- In `docs/queue-feature.md`: remove `insert-copy`, whose two entries moved; record the folder sweeps on track A after sweep four, workflow hardening keeping its priority, and the overlap rule; condense the order bullet to stay within the lane's budget.
- Narrow the deferred sprint's first task (`docs/sprints/sprint.20261203T220602Z.md`) to the backlog files outside the folder sweeps.
- Point the backlog-moved and review-backlog groups of `tools/readme_rewrite_test.sh` at the sweep sprints that now hold the README's and docs/conventions.md's entries, renaming their `tools/tools_test.sh` cases.

## Out of scope

- Any delivery: the triage happens at delivery, against main then.
- The 30 files of the file sweeps planned beside this run, and the 33 held files, whose backlog files stay.
- docs/sprints/deferred.md's one entry, which is no backlog entry.
- Feature Pool item 12's `bidi-controls`, whose line names no display_width part.

## Impact

- Three new sprint files, `docs/queue-feature.md`, `docs/queue-backlog.md`, the deferred sprint file, 235 backlog files removed, and `tools/readme_rewrite_test.sh` with two cases of `tools/tools_test.sh`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
