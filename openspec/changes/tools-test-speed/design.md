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

