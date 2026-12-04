# Queue: backlog

Every fix is accepted with `lh` 26.0, `j` 27.0, `insert` 26.0 held.

## Sprint 33

Drained: both its items were sweeps of workflow v1's own files, removed with it (Decisions).

## Pool

1. `ex-files-lows` (T6 security Low (5), estimated medium, Ex commands and files, critical a carat/use_cases/files/make_path.rb): `make_path.rb:33` a parent swapped for a link after ResolveInside; `substitute_args.rb:42` dead branch and count reader; `register_count.rb:28`; 5 headings.
2. `assembly-tidy` (T6, estimated medium, Assembly): `editor_assembly.rb:725` make_state_directories skips a file; `bin/carat.rb:43` close before stop (sweep 17); completion close local, gateway require, config value name, 2 labels; 6 headings.
3. `bench-scenarios` (T1 pipeline defect, estimated small): `bench/run.sh:88` omits lh-winbar, n, cmdline-tab, grep (sweep 34, 75); `:25` no trap (47, 76); `bench/profile.sh:27` (88).
4. `tools-lows-c` (T1 pipeline defects, estimated medium): sweep 4 (`Makefile:213` toolchain-clean removes every worktree under tmp/), 16, 49, 51, 54.
5. `lane-guard-lows-c` (T1 security Lows (3), estimated medium): `tools/spec_validate.sh:20`, gateway path_of.
6. `render-tidy-c` (T6, estimated medium, Presenters): StartArt's 4 headings; illegal bytes as hex markers.
7. `key-input-lows` (T6 security Low (4), estimated medium, Input and idle, critical a carat/adapters/key_decoder.rb): `key_decoder.rb:186`, `handle_key.rb:186`, 24 allocations per key; 11 headings.
8. `ex-range-tidy` (T6, estimated medium, Ex commands and files): `:.,+3s`, `:/foo/d`, `:'a,'bd`, ExRange's unread member, GlobalArgs, GlobalMarks#active?, :d and :s count ranges.
9. `comment-wrap-tidy`, `messages-tidy-b` (T6, estimated small each): batch 3's rest, sweep 6, 39, 58, 62, 77; sweep 5, 40, the history rule in two callers.
10. `risky-config-pager` (T1 security Low (3), estimated small, critical b tools/rules.sh): `tools/rules.sh:60`, alone, first.
11. `sprint-29-lows` (T1 security Lows (6), (5), (4), estimated medium, critical a tools/gates.sh); `design-drift-sync` (T2 user request, docs, estimated small): `docs/design.md` sections 3 and 7, `docs/compatibility.md:527`.
12. `paste-tidy` (T6, estimated medium, Input and idle); `config-trust-tidy` (T3 security Low (4), estimated large, pushed back 5, reason: the user's UI track, critical d carat/domain/config.rb); `plugin-host-tidy-b` (sweep 35 to 38, 86, 87), `render-tidy-b`, `recent-files-tidy` (T6, estimated medium each).
13. T1 defects (estimated small each): `main-docs-lint`, `scan-scheme-host` (critical b tools/scan_text.sh), `ruby-guard`.
14. `ci-trust-lows` (sweep Lows 1 to 3), `tools-bugs` (T1, estimated medium each, critical b, reason: one guard edit at a time).
15. `skill-guard` (T1, Medium (6), estimated small, pushed back 11, reason: one guard edit at a time, critical a tools/agent_guard.sh).
16. Sweep-32 groups (T6, estimated medium each): `domain-names-tidy` (7, 8, 11, 57, 59), `keymap-grammar-tidy` (9, 10), `use-case-dups` (24 to 27, 61, 68, 69, 84), `map-currency` (18, 19, 30 to 32, 63, 65, 83, 85), `testing-tidy` (66, 67, 77 to 80), `domain-tidy` (12, 13, 20, 22, 28, 29, 33, 41 to 43, 56, 74, 81, 82); `lsp-gateway-split` (44, 45, 70 to 73, estimated large).
17. `drivers-lsp-lows-b` (T3 Lows, estimated large, pushed back 9, reason: Device drivers not picked, critical a carat/drivers/disk_files.rb); `config-guards-c`, `-e`, `-f`, `sweep-bugs`, `editing-tidy`, `explorer-sweep`, `cmdline-tidy`, `docs-currency` (T6, estimated medium each); `plugin-api-requests` (T5, estimated large); `plugin-host-move` (T6, estimated large).

## Decisions

- Removed (T2 user request, 2026-11-30, "Remove all v1 things please"): workflow v1 went with its files, and with it Sprint 33's two sweeps of them and the Pool items about its workflows, run state, lanes, briefs, and records: review-record-lows, hand-merge-record, moved-main-resume, lane-guard-lows-d, cache-reuse-b, merge-path-tidy, build-tools-lows, the v1 parts of tools-lows-c and lane-guard-lows-c, the v1 defects of the T1 lists, and the efficiency list. The planner plans from what is left.
- Security first (T0): none; no High or Medium at confidence 8 or above is unfixed.
