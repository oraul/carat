# Design

## Context

- main is at 79412b66 and Spinel is pinned at d6d4a5f0, the toolchain of the worktree; every figure below names that pin and was measured on this machine.
- The plan is `openspec/changes/tools-test-speed/plan.md`, eight tasks, delivered as three themes by the code they touch: the tools tests (tasks 8, 7, 1), the workflow (tasks 4, 6, 2, 3), and the local CI-shaped check (task 5). Each theme is test first and its tasks have one test command each.
- The tests of theme 1 and 3 live in one new script, tools/tools_speed_test.sh, a group a task, run as rows of tools/tools_test.sh; the tests of theme 2 are groups of tools/workflow_test.sh, by name (a name no default list holds reads the group's rows only), so the 4,195-line script the plan wants faster does not grow its default run.
- At the start of the delivery the default run of tools/workflow_test.sh already fails two by-name migration groups at the head (plans-into-queue-feature, whose line-count row compares docs/queue-feature.md with the file of ab20f4ee, and plans-into-ci, which runs it), and round3b, which runs every one-time group, fails with them; docs/queue-feature.md changed after ab20f4ee in 79412b66 (the planner's Decisions). This change does not touch them: they lie outside the plan's tasks, so the user decides.

## Decisions

- A group of tools/tools_test.sh is the tools test script a row runs (NAME_test for tools/NAME_test.sh, found in the row's command) or, for a row that runs none, the section it sits in (a `section NAME` line at each banner: ci_scope, metrics, open_pr, agent_guard, docs_lint, new, spec_validate, gates, scan_text, pr_scan, bench_run). group_of keeps its job (the codebase-map heading of the new.sh rows). The groups of tools/workflow_test.sh are named `workflow_test:GROUP`; plain `workflow_test` runs its default list.
- TOOLS_TEST_ONLY is a list of groups, spaces or commas between them. A row of another group is not run and not counted in the total; the end prints the groups that ran and how many rows were left out. Setup code between rows runs always, so a group's rows see what they saw in a full run. An unknown group is refused with exit 2 before any row.
- tools/tools_scope.sh holds the path-to-group map in the style of tools/ci_scope.sh: a tools test script to its own group; a tools script to the section of that name and to every tools test script that names it; docs/, the Makefile, .claude/, tools/job_pool.sh, tools/rules.sh, tools/workflow.sh, tools/tools_test.sh, and every path the map does not know to every group. make tools-test-changed runs the groups of the diff from BASE (default origin/main) with TOOLS_TEST_ONLY; the tools-test stage of verify and CI run make tools-test, which passes none.
- TOOLS_TEST_TIMES=FILE writes the seconds and the name of each case, so the figures of this design can be read again.
- The stub_make of the three scripts passes BUILD_STAMP in their stub directory; tools/tools_speed_test.sh stamp runs their build groups with the real stamp recorded before and compared after (present or absent, bytes, modification time), and puts the stamp back whatever the run did, so a red run leaves a developer's stamp as it found it.
- A row of tools/tools_speed_test.sh named `rows` fails when any script has fewer assertion calls than the list below, so no row of a script is lost by an edit of this change.

## Figures at the start

All at Spinel d6d4a5f0 on this machine, the full default run, TOOLS_TEST_JOBS 4, four cores.


## Row counts at the start

The assertion calls of each tools test script at 79412b66, as tools_speed_test.sh counts them (a line that sets fail=1 or calls expect, same, matches, check, has, lacks, says, unsays, holds, refuse, need_in, or verdict); the rows group fails when a script holds fewer. tools_test.sh ran 1,302 rows at the start (1,089 expect lines, the loops expanded) and lists at least that many.

- tools/architecture_map_test.sh: 71
- tools/async_port_test.sh: 31
- tools/backlog_sweep_test.sh: 298
- tools/backlog_sweeps_sprint_test.sh: 3
- tools/balloon_fixes_test.sh: 27
- tools/build_baseline_test.sh: 111
- tools/build_repeats_test.sh: 191
- tools/build_wiring_test.sh: 53
- tools/code_band_docs_test.sh: 16
- tools/commit_subject_guard_test.sh: 169
- tools/compile_review_test.sh: 47
- tools/compile_root_cause_test.sh: 35
- tools/git_tools_docs_test.sh: 18
- tools/glass_warm_docs_test.sh: 60
- tools/glass_warm_floats_test.sh: 9
- tools/glass_warm_grid_test.sh: 50
- tools/glass_warm_plan_test.sh: 4
- tools/glass_warm_review_test.sh: 26
- tools/guard_lows_test.sh: 79
- tools/job_pool_test.sh: 12
- tools/narrow_loads_test.sh: 41
- tools/plugins_out_test.sh: 17
- tools/preview_thirds_review_test.sh: 6
- tools/rbs_adapters_test.sh: 76
- tools/rbs_domain_test.sh: 59
- tools/rbs_guard_test.sh: 136
- tools/rbs_helpers_test.sh: 28
- tools/rbs_plugins_test.sh: 74
- tools/rbs_review_test.sh: 27
- tools/rbs_strict_test.sh: 200
- tools/rbs_tests_test.sh: 62
- tools/rbs_use_cases_test.sh: 49
- tools/reading_look_test.sh: 23
- tools/readme_demo_test.sh: 59
- tools/readme_rewrite_test.sh: 50
- tools/runner_shards_test.sh: 62
- tools/scan_locale_test.sh: 41
- tools/seed_reruns_test.sh: 40
- tools/spinel_pin_test.sh: 49
- tools/toolchain_path_test.sh: 6
- tools/tools_backlog_test.sh: 543
- tools/tools_test.sh: 1202
- tools/untyped_reasons_test.sh: 49
- tools/upstream_requests_test.sh: 27
- tools/widen_origins_test.sh: 48
- tools/workflow_test.sh: 1170
