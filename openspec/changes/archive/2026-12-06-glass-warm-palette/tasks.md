# Tasks

## 1. The background the terminal reports and carat-blue (sprint tasks 1 and 2)

- [x] 1.1 Pick carat-dark or carat-light from the background the terminal reports, in Themes.find [sprint 1] (test: make test-one T=test/domain_theme_background.rb)
- [x] 1.2 Repaint once when the terminal's answer arrives after the first frame, and show the name set [sprint 1] (test: make test-one T=test/editor_colorscheme.rb)
- [x] 2.1 Add carat-blue, today's two palettes under one name, its variant picked by the report, known on every path that names a theme [sprint 2] (test: make test-one T=test/domain_theme_blue.rb)

## 2. The final values and the seven new roles (sprint task 3)

- [x] 3.1 Add RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, BAND, and PILL to all eight palettes, ROLES 57 [sprint 3] (test: make test-one T=test/domain_theme_roles.rb)
- [x] 3.2 Give carat-dark and carat-light the Glass warm values, the pins rewritten once, MARK the accent [sprint 3] (test: make test-one T=test/domain_theme.rb)

## 3. The shared groups (sprint task 4)

- [x] 4.1 Retune FloatTitle, PmenuMatch, MarkupRaw, EndOfBuffer, and add StartSparkle and Shadow to GROUPS [sprint 4] (test: make test-one T=test/domain_theme_groups.rb)
- [x] 4.2 Draw the NORMAL pill quiet and the status bar's quiet segments in STATUS_DIM [sprint 4] (test: make test-one T=test/adapters_status_bar.rb)
- [x] 4.3 Draw the start screen's sparkle in MARK [sprint 4] (test: make test-one T=test/editor_start_screen.rb)
- [x] 4.4 Draw the reading view's code band on BAND with a FAINT label and no cursor-line tint [sprint 4] (test: make test-one T=test/domain_reading_band_ground.rb)

## 4. The icon set (sprint task 5)

- [x] 5.1 Draw seven unicode icon changes and the changed sign's own shape [sprint 5] (test: make test-one T=test/domain_icons.rb)
- [x] 5.2 Give the nerd method, function, and constructor kinds their own glyphs [sprint 5] (test: make test-one T=test/domain_icons_nerd_kinds.rb)
- [x] 5.3 Draw file icons in DIM and folders in FAINT [sprint 5] (test: make test-one T=test/domain_theme_icons.rb)

## 5. The git diff, the server state, and the visual selection (sprint tasks 6 to 8)

- [x] 6.1 Draw an added line in Added and a removed line in Removed, the hunk header in Folded [sprint 6] (test: make test-one T=test/editor_git_diff.rb)
- [x] 6.2 Hold the plus or minus prefix in column 1 of every diff line at every depth [sprint 6] (dup-of: 6.1)
  - The behavior already held on main: the diff text is drawn as git wrote it, so the prefix was in column 1 before this change. The guard test test/plugins_git_diff_prefix.rb passes at once, so it has no red commit of its own (its commit is test(t6-2)); tdd proves the task through 6.1, whose red test pins the diff's groups.
- [x] 7.1 Show the language server state by name and glyph, no coloured dot [sprint 7] (test: make test-one T=test/adapters_status_bar.rb)
  - Its rows are in test/adapters_status_bar.rb, the file task 4.2 names too: tdd confirms a command two tasks share when it also passes at the parent of each red commit. Its red commit is d2cfda68 and its fix 07d3369a.
- [x] 8.1 Draw no cursor line and no indent guide inside a visual selection [sprint 8] (test: make test-one T=test/adapters_visual_calm.rb)

## 6. Options and docs (sprint tasks 9 and 10)

- [x] 9.1 Draw only the cursor's block guide with option.indentguides scope, the default [sprint 9] (test: make test-one T=test/domain_options_config.rb)
- [x] 10.1 Rename the style to Glass warm in docs/design.md and open with who carat is for [sprint 10] (test: sh tools/glass_warm_docs_test.sh design)

## 7. Findings of review round 1

- [x] 12.1 plugin-version pin still says API 2.21 after the bump to 2.22 (finding: plugin-version pin still says API 2.21 after the bump to 2.22) [review] (test: sh tools/async_port_test.sh plugin-version)
- [x] 12.2 Docs still describe the sapphire pill, the one-dot server state, and the old blue values (finding: Docs still describe the sapphire pill, the one-dot server state, and the old blue values) [review] (test: sh tools/glass_warm_docs_test.sh compat)
- [x] 12.3 Task 7.1 names a test file that does not exist (finding: Task 7.1 names a test file that does not exist) [review] (test: sh tools/glass_warm_docs_test.sh tasks)
- [x] 12.4 Class header still says the server's state is one dot (finding: Class header still says the server's state is one dot) [review] (test: sh tools/glass_warm_docs_test.sh status-comment)
- [x] 12.5 syntax_group comment is run together and still says five groups are dropped (finding: syntax_group comment is run together and still says five groups are dropped) [review] (test: sh tools/glass_warm_docs_test.sh api-comment)

## 8. Findings of review round 2

- [x] 13.1 Code comments still call the PmenuMatch accent a sapphire bar (finding: Code comments still call the PmenuMatch accent a sapphire bar) [review] (test: sh tools/glass_warm_docs_test.sh accent-comments)
- [x] 13.2 The tasks group of glass_warm_docs_test.sh has no refusal row in tools_test.sh (finding: The tasks group of glass_warm_docs_test.sh has no refusal row in tools_test.sh) [review] (test: sh tools/tools_test.sh)

## 9. Findings of review round 3

- [x] 14.1 Diff lines in Added, Removed, and Folded are no longer dimmed behind a modal float (finding: Diff lines in Added, Removed, and Folded are no longer dimmed behind a modal float) [review] (test: make test-one T=test/adapters_float_dim.rb)
- [x] 14.2 A background reported after the first frame does not trigger a redraw in the real loop (finding: A background reported after the first frame does not trigger a redraw in the real loop) [review] (test: make test-one T=test/adapters_input_controller_background.rb)

## Fixes of verify

- [x] 15.1 Give the benchmark's NullTerminal the background it lacked, so make bench-budget runs (test: sh tools/glass_warm_docs_test.sh bench-terminal)
- [x] 15.2 Let tdd confirm a command several tasks share when it passes at the parent of each red commit (its rule reached main through the shared-tdd-command delivery (#378)) (test: sh tools/workflow_test.sh tdd-shared)

## Deferred by the delivery

Sprint task 11 (hover and completion docs tables drawn frameless at the float's measure) waits on reading-nav's fit (its task 7), which has not merged: origin/main holds no reading-nav change. This change builds none of it, and it goes with its whole entry to docs/sprints/deferred.md through the outcome step.
