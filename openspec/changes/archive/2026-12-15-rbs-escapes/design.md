# Design: rbs-escapes

## Context

The user asked on 2026-12-14: "Do also a check if nothing escaped from adding rbs". The plan (`plan.md`, five tasks, the five items of the request in its order) is delivered as one change, task 1 to 5 in themes of their own. Its rule for every task: test first, nothing skipped, no assertion lost, no budget or guard loosened.

Order. The plan asked to run after use-case-readers. The user set the order on 2026-12-15: "After make test put rbs escape", so this delivery comes right after make-test-workflow (#424, main c9550636) and before verify-speed, the Spinel bump, grep-speed, and use-case-readers; that overrides the plan's own Decisions line, and this delivery does not wait for use-case-readers. Use-case-readers will re-read whatever signatures this change leaves; the section "What use-case-readers re-reads" names the slots and readers it touches.

Toolchain. Everything is measured on the toolchain of the worktree, Spinel d6d4a5f0 (`spinel --version`: unreleased, d6d4a5f06d), at main c9550636, with `make widen-origins` (one compile of a root to C with `--warn-widen --strict-rbs`; bin/carat.rb takes 27 seconds). The plan was written at main ab20f4ee; tools-test-speed (#422) and make-test-workflow (#424) changed `tools/tools_test.sh`, `tools/workflow.sh`, the Makefile, and the test workflow, none of the code the tasks read: the Where lines of tasks 1 to 5 hold at main c9550636, and the figures below are measured again.

## The classifier (task 1)

Where. `tools/spinel_warnings.sh classes [--top N] LABEL FILE...`, a mode of the guard itself: the guard already decides, in `classify`, which slots are counted apart, so a second reader of the log would have to repeat its rule and could drift from it (the plan's own condition: the classes sum to the guard's "made by Spinel" plus "declared untyped" of the same log). `classify` prints one `@slot CLASS FILE LINE KIND METHOD` line for each slot it counts apart only when `WANT_SLOTS=yes`, which only `classes` sets, so the guard's verdict, its failing lines, and its summary line are the bytes they were (`say` drops `@slot` lines as it drops `@counts`). `make widen-origins` prints the table after its counts (`tools/widen_origins.sh run`). Task 4 reads the same classes to hold the carat-side counts per root.

The classes, in the order of the table, by side:

- Spinel's own: `splat` (the parameters `__condr` and `__condk`), `construction` (a chain with no location that says by construction), `no-form` (a chain that ends at a value Spinel gives no typed form).
- Declared: `declared` (the signature of the method the slot is at says `untyped` for it with a reason, by the one note that passes it on, or by the slot itself: a `#:` signature or a `# @rbs NAME:` pin with a reason; lint holds those).
- Toolchain: `toolchain` (a chain born under lib/spinel/).
- Carat's: `untraced-whole`, `untraced-pins`, `untraced-skip`, `untraced-other` (a chain that only says untraced, at a method whose signature is a whole `#:` line, parameter pins only, `# @rbs skip`, or at a line that is no def), `never-bound` (no call site gives the parameter a type), `synth-return` (the return of a synthesized node), `skip-return` (that, of a `# @rbs skip` method), `abstract-return` (a base method that only raises NotImplementedError and has no whole signature, its return in prose; an untraced or a synthesized return), and `representation` (typed Array[untyped] or Hash[String, untyped] by Spinel's representation of an empty literal).

A slot takes the first class that fits in this order of checks: splat, toolchain, no-form, construction, declared, never-bound, representation, abstract-return, skip-return and synth-return, then the untraced forms. The guard's "declared untyped" count holds both the slots a reasoned signature declares (`declared`) and every chain that only says untraced, which names no reason: the tables show how much of it each is.

## Counted-apart slots by cause

Pin: Spinel d6d4a5f0.

Measured at main c9550636 with `make widen-origins T=ROOT` for bin/carat.rb, the runner (test/runner/run_all.rb), and its four shards (test/runner/shard_1.rb to shard_4.rb, which `make test-build` compiles side by side); the guard's line for each is recorded beside its table and the rows sum to it. The top files and methods are the three largest of each class, `FILE#METHOD`.

The session's 1,172 slots of bin/carat.rb (every warning, the same warning printed with the same chain again counted each time) and the guard's 985 + 162 = 1,147 differ by 25 repeats: the guard counts a slot once by its head and its chain, as the classifier does. The session's "158 untraced" are 70 of `declared` (a reasoned signature), 51 `untraced-whole`, 4 `untraced-pins`, 1 `untraced-skip`, and 32 of `abstract-return`: 158 chains, of which the guard counts all as declared untyped though 88 name no reason. Its "142 synthesized returns" counted the repeats; once, the 118 untyped ones are `synth-return` 101, `skip-return` 9, `abstract-return` 8 of its 40, `representation` 8. The 734 splat parameters, the 122 never bound, and the toolchain's are the session's counts.

### bin/carat.rb

The guard says: 985 widened slot(s) made by Spinel and 162 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 734 | `carat/drivers/disk_files.rb` 14, `carat/plugins/git/file_view.rb` 14, `carat/adapters/json_rpc_language_gateway.rb` 12 | `carat/adapters/command_containers.rb#restart` 2, `carat/adapters/command_containers.rb#start` 2, `carat/adapters/command_containers.rb#stop` 2 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 2 | `carat/drivers/fiber_runner.rb` 2 | `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 73 | `carat/domain/json.rb` 18, `carat/adapters/completion_client.rb` 9, `carat/adapters/json_rpc_language_gateway.rb` 8 | `carat/domain/json.rb#parse` 3, `carat/adapters/completion_client.rb#edit_text` 2, `carat/adapters/completion_client.rb#settled?` 2 |
| toolchain | toolchain | 2 | `lib/spinel/builtins/enumerable.rb` 1, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/builtins/enumerable.rb#__enum_all?__0` 1, `lib/spinel/builtins/process_detach.rb#pid` 1 |
| untraced-whole | carat | 51 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `carat/domain/json.rb` 5 | `carat/adapters/editor_assembly.rb#initialize` 1, `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1 |
| untraced-pins | carat | 4 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2 | `carat/domain/container_listener.rb#done` 1, `carat/domain/container_listener.rb#found` 1, `carat/domain/job_listener.rb#ended` 1 |
| untraced-skip | carat | 1 | `carat/use_cases/concerns/undo_syncing.rb` 1 | `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 122 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 101 | `carat/drivers/disk_files.rb` 12, `carat/drivers/process_runner.rb` 8, `carat/plugins/explorer/plugin.rb` 8 | `carat/adapters/container_listing.rb#abandon` 1, `carat/adapters/container_listing.rb#apply` 1, `carat/adapters/container_outcome.rb#ended` 1 |
| skip-return | carat | 9 | `carat/drivers/disk_files.rb` 2, `carat/adapters/json_rpc_language_gateway.rb` 1, `carat/adapters/rc_config_gateway.rb` 1 | `carat/adapters/json_rpc_language_gateway.rb#waiting?` 1, `carat/adapters/rc_config_gateway.rb#load` 1, `carat/adapters/reading_pacer.rb#lap` 1 |
| abstract-return | carat | 40 | `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7, `carat/plugin_api.rb` 6 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 8 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 1147 | | |

### test/runner/run_all.rb

The guard says: 1637 widened slot(s) made by Spinel and 750 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 1100 | `carat/doubles/memory_files.rb` 28, `test/editor_finder_groups.rb` 26, `carat/plugins/git/file_view.rb` 16 | `test/drivers_fiber_runner_results.rb#apply` 6, `test/drivers_fiber_runner_results.rb#run` 6, `test/drivers_fiber_runner_crash_order.rb#apply` 4 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 4 | `carat/doubles/manual_async.rb` 2, `carat/drivers/fiber_runner.rb` 2 | `carat/doubles/manual_async.rb#running` 2, `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 486 | `carat/domain/json.rb` 18, `test/domain_utf8.rb` 15, `test/lint.rb` 15 | `test/adapters_status_bar.rb#progress` 6, `test/domain_search.rb#search` 6, `test/domain_substitute.rb#line` 6 |
| toolchain | toolchain | 13 | `lib/spinel/packages/pty/pty.rb` 9, `lib/spinel/builtins/enumerable.rb` 3, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/packages/pty/pty.rb#spawn` 3, `lib/spinel/packages/pty/pty.rb#spawn#pf` 3, `lib/spinel/packages/pty/pty.rb#spawn_child` 3 |
| untraced-whole | carat | 193 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `test/adapters_server_completions.rb` 6 | `test/adapters_assembly.rb#strangers` 2, `test/adapters_hover.rb#rig_with` 2, `test/lint.rb#port_problems` 2 |
| untraced-pins | carat | 20 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2, `test/drivers_fiber_runner_names.rb` 2 | `test/drivers_fiber_runner_names.rb#apply` 2, `test/drivers_fiber_runner_results.rb#apply` 2, `test/ports_async_cancel_raise.rb#apply` 2 |
| untraced-skip | carat | 6 | `test/drivers_fiber_runner_crash_order.rb` 2, `carat/use_cases/concerns/undo_syncing.rb` 1, `test/drivers_fiber_runner_crash.rb` 1 | `test/drivers_fiber_runner_crash_order.rb#run` 2, `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1, `test/drivers_fiber_runner_crash.rb#run` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 144 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 312 | `carat/doubles/memory_files.rb` 12, `carat/drivers/disk_files.rb` 12, `test/editor_finder_groups.rb` 9 | `test/drivers_fiber_runner_results.rb#apply` 3, `test/drivers_disk_files.rb#real_path` 2, `test/drivers_fiber_runner_crash_order.rb#abandon` 2 |
| skip-return | carat | 43 | `test/ports_async_cancel_raise.rb` 4, `test/drivers_fiber_runner_results.rb` 3, `carat/doubles/manual_signals.rb` 2 | `test/drivers_fiber_runner_results.rb#run` 3, `test/drivers_fiber_runner_crash_order.rb#run` 2, `test/drivers_fiber_runner_names.rb#run` 2 |
| abstract-return | carat | 57 | `carat/plugin_api.rb` 15, `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 9 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 2387 | | |

### test/runner/shard_1.rb

The guard says: 1277 widened slot(s) made by Spinel and 339 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 890 | `carat/doubles/memory_files.rb` 28, `test/editor_finder_groups.rb` 26, `carat/drivers/disk_files.rb` 14 | `carat/adapters/command_containers.rb#restart` 2, `carat/adapters/command_containers.rb#start` 2, `carat/adapters/command_containers.rb#stop` 2 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 4 | `carat/doubles/manual_async.rb` 2, `carat/drivers/fiber_runner.rb` 2 | `carat/doubles/manual_async.rb#running` 2, `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 197 | `carat/domain/json.rb` 18, `test/domain_utf8.rb` 15, `test/lint.rb` 15 | `test/editor_finder_grep_dedent.rb#blank?` 4, `carat/domain/json.rb#parse` 3, `test/editor_global.rb#editor` 3 |
| toolchain | toolchain | 10 | `lib/spinel/packages/pty/pty.rb` 6, `lib/spinel/builtins/enumerable.rb` 3, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/packages/pty/pty.rb#spawn` 3, `lib/spinel/packages/pty/pty.rb#spawn_child` 3, `lib/spinel/builtins/enumerable.rb#__enum_find__12` 2 |
| untraced-whole | carat | 91 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `test/lint.rb` 6 | `test/adapters_assembly.rb#strangers` 2, `test/lint.rb#port_problems` 2, `carat/adapters/editor_assembly.rb#initialize` 1 |
| untraced-pins | carat | 4 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2 | `carat/domain/container_listener.rb#done` 1, `carat/domain/container_listener.rb#found` 1, `carat/domain/job_listener.rb#ended` 1 |
| untraced-skip | carat | 1 | `carat/use_cases/concerns/undo_syncing.rb` 1 | `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 133 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 198 | `carat/doubles/memory_files.rb` 12, `carat/drivers/disk_files.rb` 12, `test/editor_finder_groups.rb` 9 | `test/editor_plugins.rb#on_action` 2, `carat/adapters/container_listing.rb#abandon` 1, `carat/adapters/container_listing.rb#apply` 1 |
| skip-return | carat | 24 | `carat/doubles/manual_signals.rb` 2, `carat/doubles/memory_files.rb` 2, `carat/drivers/disk_files.rb` 2 | `carat/adapters/json_rpc_language_gateway.rb#waiting?` 1, `carat/adapters/rc_config_gateway.rb#load` 1, `carat/adapters/reading_pacer.rb#lap` 1 |
| abstract-return | carat | 55 | `carat/plugin_api.rb` 15, `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 9 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 1616 | | |

### test/runner/shard_2.rb

The guard says: 1257 widened slot(s) made by Spinel and 333 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 888 | `carat/doubles/memory_files.rb` 28, `carat/plugins/git/file_view.rb` 16, `carat/drivers/disk_files.rb` 14 | `test/drivers_fiber_runner_crash_order.rb#apply` 4, `test/use_cases_actions.rb#call` 4, `carat/adapters/command_containers.rb#restart` 2 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 4 | `carat/doubles/manual_async.rb` 2, `carat/drivers/fiber_runner.rb` 2 | `carat/doubles/manual_async.rb#running` 2, `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 191 | `carat/domain/json.rb` 18, `test/lint.rb` 15, `test/adapters_status_bar.rb` 11 | `test/adapters_status_bar.rb#progress` 6, `test/domain_ex_range.rb#resolve` 5, `test/domain_plugin_manifest.rb#manifest` 5 |
| toolchain | toolchain | 2 | `lib/spinel/builtins/enumerable.rb` 1, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/builtins/enumerable.rb#__enum_all?__4` 1, `lib/spinel/builtins/process_detach.rb#pid` 1 |
| untraced-whole | carat | 96 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `test/lint.rb` 6 | `test/lint.rb#port_problems` 2, `carat/adapters/editor_assembly.rb#initialize` 1, `carat/adapters/editor_assembly.rb#known_actions` 1 |
| untraced-pins | carat | 6 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2, `test/drivers_fiber_runner_apply_raise.rb` 1 | `carat/domain/container_listener.rb#done` 1, `carat/domain/container_listener.rb#found` 1, `carat/domain/job_listener.rb#ended` 1 |
| untraced-skip | carat | 3 | `test/drivers_fiber_runner_crash_order.rb` 2, `carat/use_cases/concerns/undo_syncing.rb` 1 | `test/drivers_fiber_runner_crash_order.rb#run` 2, `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 137 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 186 | `carat/doubles/memory_files.rb` 12, `carat/drivers/disk_files.rb` 12, `carat/doubles/fake_processes.rb` 8 | `test/drivers_disk_files.rb#real_path` 2, `test/drivers_fiber_runner_crash_order.rb#abandon` 2, `test/drivers_fiber_runner_crash_order.rb#apply` 2 |
| skip-return | carat | 23 | `carat/doubles/manual_signals.rb` 2, `carat/doubles/memory_files.rb` 2, `carat/drivers/disk_files.rb` 2 | `test/drivers_fiber_runner_crash_order.rb#run` 2, `carat/adapters/json_rpc_language_gateway.rb#waiting?` 1, `carat/adapters/rc_config_gateway.rb#load` 1 |
| abstract-return | carat | 45 | `carat/plugin_api.rb` 7, `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 9 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 1590 | | |

### test/runner/shard_3.rb

The guard says: 1259 widened slot(s) made by Spinel and 339 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 884 | `carat/doubles/memory_files.rb` 26, `carat/drivers/disk_files.rb` 14, `carat/plugins/git/file_view.rb` 14 | `test/drivers_fiber_runner_names.rb#apply` 4, `test/ports_async_cancel_raise.rb#apply` 4, `carat/adapters/command_containers.rb#restart` 2 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 4 | `carat/doubles/manual_async.rb` 2, `carat/drivers/fiber_runner.rb` 2 | `carat/doubles/manual_async.rb#running` 2, `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 187 | `carat/domain/json.rb` 18, `test/lint.rb` 15, `test/editor_key_hints.rb` 10 | `test/domain_search.rb#search` 6, `test/domain_table_cells.rb#cut` 6, `test/editor_key_hints.rb#session` 4 |
| toolchain | toolchain | 2 | `lib/spinel/builtins/enumerable.rb` 1, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/builtins/enumerable.rb#__enum_all?__3` 1, `lib/spinel/builtins/process_detach.rb#pid` 1 |
| untraced-whole | carat | 102 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `test/lint.rb` 6 | `test/adapters_hover.rb#rig_with` 2, `test/lint.rb#port_problems` 2, `carat/adapters/editor_assembly.rb#initialize` 1 |
| untraced-pins | carat | 11 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2, `test/drivers_fiber_runner_names.rb` 2 | `test/drivers_fiber_runner_names.rb#apply` 2, `test/ports_async_cancel_raise.rb#apply` 2, `carat/domain/container_listener.rb#done` 1 |
| untraced-skip | carat | 3 | `carat/use_cases/concerns/undo_syncing.rb` 1, `test/drivers_fiber_runner_crash.rb` 1, `test/ports_async_cancel_raise.rb` 1 | `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1, `test/drivers_fiber_runner_crash.rb#run` 1, `test/ports_async_cancel_raise.rb#abandon` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 136 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 187 | `carat/doubles/memory_files.rb` 12, `carat/drivers/disk_files.rb` 12, `carat/doubles/fake_processes.rb` 8 | `test/drivers_fiber_runner_names.rb#apply` 2, `test/plugins_tasks_cancel.rb#activate` 2, `test/plugins_tasks_cancel.rb#on_action` 2 |
| skip-return | carat | 26 | `test/ports_async_cancel_raise.rb` 4, `carat/doubles/manual_signals.rb` 2, `carat/doubles/memory_files.rb` 2 | `test/drivers_fiber_runner_names.rb#run` 2, `test/ports_async_cancel_raise.rb#abandon` 2, `test/ports_async_cancel_raise.rb#run` 2 |
| abstract-return | carat | 47 | `carat/plugin_api.rb` 7, `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 9 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 1598 | | |

### test/runner/shard_4.rb

The guard says: 1235 widened slot(s) made by Spinel and 339 declared untyped: counted apart, not failed.

| class | side | slots | top files | top methods |
| --- | --- | --- | --- | --- |
| splat | spinel | 864 | `carat/doubles/memory_files.rb` 28, `carat/drivers/disk_files.rb` 14, `carat/plugins/git/file_view.rb` 14 | `test/drivers_fiber_runner_results.rb#apply` 6, `carat/adapters/command_containers.rb#restart` 2, `carat/adapters/command_containers.rb#start` 2 |
| construction | spinel | 0 | none | none |
| no-form | spinel | 4 | `carat/doubles/manual_async.rb` 2, `carat/drivers/fiber_runner.rb` 2 | `carat/doubles/manual_async.rb#running` 2, `carat/drivers/fiber_runner.rb#running` 2 |
| declared | declared | 194 | `carat/domain/json.rb` 18, `test/lint.rb` 15, `test/domain_markdown_text.rb` 10 | `test/domain_substitute.rb#line` 6, `carat/domain/json.rb#parse` 3, `test/adapters_tab_bar.rb#setup` 3 |
| toolchain | toolchain | 2 | `lib/spinel/builtins/enumerable.rb` 1, `lib/spinel/builtins/process_detach.rb` 1 | `lib/spinel/builtins/enumerable.rb#__enum_all?__3` 1, `lib/spinel/builtins/process_detach.rb#pid` 1 |
| untraced-whole | carat | 96 | `carat/plugin_api.rb` 8, `carat/ports/file_port.rb` 7, `test/adapters_server_completions.rb` 6 | `test/lint.rb#port_problems` 2, `carat/adapters/editor_assembly.rb#initialize` 1, `carat/adapters/editor_assembly.rb#known_actions` 1 |
| untraced-pins | carat | 11 | `carat/domain/container_listener.rb` 2, `carat/domain/job_listener.rb` 2, `test/drivers_fiber_runner_results.rb` 2 | `test/drivers_fiber_runner_results.rb#apply` 2, `carat/domain/container_listener.rb#done` 1, `carat/domain/container_listener.rb#found` 1 |
| untraced-skip | carat | 2 | `carat/use_cases/concerns/undo_syncing.rb` 1, `test/drivers_fiber_runner_results.rb` 1 | `carat/use_cases/concerns/undo_syncing.rb#synced_walk` 1, `test/drivers_fiber_runner_results.rb#run` 1 |
| untraced-other | carat | 0 | none | none |
| never-bound | carat | 133 | `carat/adapters/whitespace_marks.rb` 6, `carat/adapters/painted_rows.rb` 5, `carat/plugins/git/diff_tokens.rb` 4 | `carat/adapters/whitespace_marks.rb#paint` 6, `carat/plugins/git/diff_tokens.rb#tokenize` 4, `carat/adapters/painted_rows.rb#place` 3 |
| synth-return | carat | 188 | `carat/doubles/memory_files.rb` 12, `carat/drivers/disk_files.rb` 12, `carat/doubles/fake_processes.rb` 8 | `test/drivers_fiber_runner_results.rb#apply` 3, `test/use_cases_plugin_syntax.rb#activate` 2, `carat/adapters/container_listing.rb#abandon` 1 |
| skip-return | carat | 27 | `test/drivers_fiber_runner_results.rb` 3, `carat/doubles/manual_signals.rb` 2, `carat/doubles/memory_files.rb` 2 | `test/drivers_fiber_runner_results.rb#run` 3, `carat/adapters/json_rpc_language_gateway.rb#waiting?` 1, `carat/adapters/rc_config_gateway.rb#load` 1 |
| abstract-return | carat | 44 | `carat/ports/file_port.rb` 7, `carat/ports/process_port.rb` 7, `carat/plugin_api.rb` 6 | `carat/ports/clock_port.rb#now` 2, `carat/ports/language_service_port.rb#start` 2, `carat/ports/message_queue_port.rb#pop` 2 |
| representation | carat | 9 | `carat/adapters/json_rpc_language_gateway.rb` 2, `carat/domain/json.rb` 2, `carat/adapters/editor_assembly.rb` 1 | `carat/adapters/editor_assembly.rb#known_actions` 1, `carat/adapters/json_rpc_language_gateway.rb#content_changes` 1, `carat/adapters/json_rpc_language_gateway.rb#initialize_params` 1 |
| total | | 1574 | | |

What the tables show. The guard's "declared untyped" is the smaller half of what it says on the editor root, 73 of 162, and on a shard 187 to 197 of 333 to 339: the rest are untraced chains of carat's methods, which the guard counts apart because Spinel says only "untraced", not because a signature says untyped. The carat-side classes are 336 slots of the editor root's 1,147 (29 percent), the splats 734 (64 percent), and the toolchain's 2. The 122 never-bound parameters are the methods the editor never calls (`WhitespaceMarks#paint`, `PaintedRows#place`, the git diff tokens) and the 40 abstract returns are the ports' base methods (carat/ports/, 7 each in the file and process ports) and the base methods of `PluginApi::Host` (6 in carat/plugin_api.rb, of its 49 that only raise). The runner's toolchain slots vary (10 in shard 1, 2 in the others) with what the shard loads.

## Records, signatures, ratchet, and what only Spinel can change (tasks 2 to 5)

Measured and decided in the themes that apply them, in this file, each under its own heading: "Record members" (task 2: the members found unpinned at main c9550636, the type each is pinned to, and the reasoned untyped offsets, UNTYPED_REASONS 121 held through the offsets and then lowered to 119, PROGRAM_UNTYPED_REASONS 361 held), "Closing the carat-side classes" (task 3: per root and class the counts and the analysis before and after), "The ratchet" (task 4: where the held counts live, defined once, and their figures), and "What only Spinel can change" (task 5: the entries of docs/deferred.md and the rows added to the table of the entry that holds a class).

## Record members (task 2)

Pin: Spinel d6d4a5f0, main c9550636 re-read: the fifteen records and the 49 members of the plan are the ones found, 35 in ten carat records and 14 in five test records, and no other record of carat/, test/, bench/, or bin/ lacks a pin.

The rule. `inline_rbs_problems` of `test/lint.rb` reads, for each line that starts with `class` and declares `< Data.define(` or `< Struct.new(`, the members named by its symbols and fails each one that no `# @rbs @member:` line of the class body (down to the `end` at the indent of the class line) pins, as `path:LINE: the record NAME has no # @rbs @member: pin for its member member`. It reads the same four roots as the rest of the rule. A record inside a string literal (`test/lint_map.rb`, `test/lint_headers.rb`) is no line that starts with `class`, so it is not read. A member pinned `untyped` with a reason is counted by the budgets as any reasoned untyped: `UNTYPED_REASONS` under carat/, `PROGRAM_UNTYPED_REASONS` under test/, bench/, and bin/; one with no reason fails as before.

The pins. Every member takes the type `make types` shows for it, or the same one read from its constructions:

| record | members and types |
| --- | --- |
| Command | register String, count Integer, operator String, action String, char String, linewise bool, keys Array[Integer] |
| ExCommand | range String, name String, bang bool, args String, literal String |
| Find | char String, forward bool, till bool |
| KeymapMatch | kind Symbol, value String, builtin bool |
| Motion | target Position, linewise bool, inclusive bool, want Symbol |
| Position | row Integer, col Integer |
| Range | from Position, to Position, kind Symbol, inclusive bool |
| SearchPattern | regexp untyped (the rest were pinned) |
| TabRequest | target Symbol, count Integer |
| Manifest | actions, commands, options, option_types untyped |
| Lists, World, HostileRun, BarRun, PlainRun (tests) | the types of their constructions, none untyped |

What Spinel refused, measured at the pin. A `Regexp` pin is not applied (docs/spinel-notes.md, Regexp: a warning that fails a build), so `SearchPattern#regexp` is `untyped` with that reason. The four Manifest members are `untyped` with a reason, as `bindings` is: pinned `Hash[String, String]` on the commands, the build of the release binary fails in C where a plugin's `{}` meets another table (`initialization of sp_StrStrHash * from sp_StrPolyHash *`), and the rows of `test/domain_plugin_manifest.rb` and `test/use_cases_plugin_hardening.rb` build a manifest of the wrong shape (actions that are a string, options that are a hash, option types that are symbols), which `--strict-rbs` reports as an annotation contradicted when the member is pinned; those rows keep every assertion.

The offsets. Five members are pinned untyped with a reason in carat/, so five reasoned untyped of the same budget are typed in the same commit, and `UNTYPED_REASONS` stays 121 through them (`PROGRAM_UNTYPED_REASONS` stays 361, no bare untyped); the explorer's two lists, below, then take it to 119:

- `Testing#assert_true` takes `bool`, not untyped: its 292 calls all pass a bool (the compile of every root says so).
- `FakeContainers`: `@waiting` is `Array[FakeContainerCall]` and `@open_listeners` is `Array[Domain::ContainerListener]`.
- `MemoryQueue`: `@items` is `Array[Domain::ServiceMessage]`.
- `DiagnosticList`: `@items` is `Array[Diagnostic]`.

- `Explorer::NodeList`: `@items` is `Array[Node]`, and `Explorer::Tree`: `@nodes` is `Array[Node]`. Their reason, a list of program objects behind a typed reader, was no refusal: Spinel applies the pin, and `make widen-origins` on bin/carat.rb prints 985 and 162, 0 pins dropped or not applied, and no `--strict-rbs` error. These two are the user's answer of 2026-12-15 to the question on the four Manifest members, and they take the budget under the 121: `sh tools/untyped_reasons.sh count carat` prints 119, `UNTYPED_REASONS` is lowered to 119 (a tree with fewer fails the tool until the number is lowered), and no budget is raised.

The plugin layer. The layer's reasoned untyped (`sh tools/untyped_reasons.sh count carat/plugins carat/plugin_api.rb carat.rb carat/version.rb`) was 8 at the end of rbs-plugins and is 10 now: the four Manifest members pinned `untyped` with a reason, as `bindings` is, make 12, and the two explorer lists typed make 10. The figure is moved in the design of rbs-plugins (the line "Reasoned untyped in the layer after rbs-escapes: 8 before, 10 after", archived with it), and the rows of `tools/rbs_plugins_test.sh` that read it (the groups `untyped` and `figures`) read that line: the layer's count is its after, the first move (9 before, 8 after) is read as before. Why it is no loosening: the four members were untyped before with no pin, so no code gets looser; the count now names escapes that already existed, which the rule of this change makes visible. The layer comes back to 6 when `ManifestCheck`, whose wrong-shape rows build a `Manifest`, stops building one, so the four members can be typed; docs/deferred.md holds that refactor as an entry of its own, and it is not done here. Every row and assertion of `test/domain_plugin_manifest.rb` and `test/use_cases_plugin_hardening.rb` is kept.

- Bound on the growth of the layer's reasoned untyped: 4.

The bound is the four Manifest members, the user's answer of 2026-12-15 (recorded in tasks.md under "Decided by the user"). The rows of `tools/rbs_plugins_test.sh` (the group `untyped`) read it: the later move grows the layer by at most 4 (8 before, 10 after), and the layer holds at most the start (9) plus 4, so no row that bounded the layer's count is lost and a fifth reasoned untyped in the layer fails them.

Tried and kept untyped: `RuntimeQueue#@queue` (a `Queue` pin is not applied) and `ProcessRunner#child_environment` (`Hash[String, String?]` still shows widened to untyped in `make types`).

The counted-apart counts at the pin, after, against the tables above: bin/carat.rb 985 and 162 (the same), shard_1 1277 and 338 (339), shard_2 1257 and 332 (333), shard_3 1259 and 338 (339), shard_4 1235 and 338 (339); the made-by-Spinel counts and the analysis rounds (9 fixpoint rounds, 1 re-narrowing round per shard) are unchanged, and no `--strict-rbs` error or dropped pin is printed. `make test-build` and `make lint` pass.

## Closing the carat-side classes (task 3)

Pin: Spinel d6d4a5f0.

Measured at main c9550636 (before) and at this branch after tasks 3.1 and 3.2 (after) with `make widen-origins T=ROOT` for the six roots of the table of task 1, one compile after another on one machine; the before is the table of task 1, and the after sums to the guard's line recorded beside it. Every compile passes the guard: no failing slot, no `--strict-rbs` error, no pin not applied or dropped.

What was signed. A base method that only raises NotImplementedError took its return with its whole family in one commit (task 3.1; `lint` fails a base without one, with `AsyncPort#running` held in `ABSTRACT_UNSIGNED`): the 49 base methods of `PluginApi::Host` with `PluginLink`, the ports, `AsyncTask` with its tasks and doubles, and the runner. The returns a `# @rbs skip` left synthesized took a `#:` signature (this task): the owner, label, redraw?, bang?, ranged?, installed?, timed_out?, shared_request, and working_directory overrides of carat/ and the doubles of test/ that override them, `IdleTask#take_served`, `ReadingPacer#lap`, `WindowRequests#in_window` (`#: (Integer, Integer) { () -> Outcome } -> Outcome`), and the `abandon` doubles of two test programs. Only comment lines changed: no assertion of a double or a port test moved.

What the numbers say. The abstract-return class falls from 40 to 1 on the editor root (`AsyncPort#running`, held), the skip-return class from 9 to 0, and the synthesized returns from 101 to 74; the total of the carat-side classes falls with them, 1,147 to 1,075 on the editor root and 2,387 to 2,207 on the runner. The untraced-whole class gains 3 on the editor root and 4 to 14 on the runner: a slot that was an abstract return (a base signed in prose only) is, once its whole signature stands, an untraced chain at a method with a whole signature, the same slot counted in the class that now fits it, so the total, not that class, is what a signature closes. The slots of Spinel's own (the splat parameters, the no-form, the toolchain's), the never-bound parameters, and the representation returns do not move: no signature names them. No counted-apart slot is new, and the guard's verdict is the same on every compile.

### After: bin/carat.rb

The guard says after: 946 widened slot(s) made by Spinel and 129 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 734 | 734 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 2 | 2 |
| declared | declared | 73 | 73 |
| toolchain | toolchain | 2 | 2 |
| untraced-whole | carat | 51 | 54 |
| untraced-pins | carat | 4 | 4 |
| untraced-skip | carat | 1 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 122 | 122 |
| synth-return | carat | 101 | 74 |
| skip-return | carat | 9 | 0 |
| abstract-return | carat | 40 | 1 |
| representation | carat | 8 | 8 |
| total | | 1147 | 1075 |

### After: test/runner/run_all.rb

The guard says after: 1513 widened slot(s) made by Spinel and 694 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 1100 | 1100 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 4 | 4 |
| declared | declared | 486 | 485 |
| toolchain | toolchain | 13 | 13 |
| untraced-whole | carat | 193 | 207 |
| untraced-pins | carat | 20 | 6 |
| untraced-skip | carat | 6 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 144 | 144 |
| synth-return | carat | 312 | 237 |
| skip-return | carat | 43 | 0 |
| abstract-return | carat | 57 | 1 |
| representation | carat | 9 | 9 |
| total | | 2387 | 2207 |

### After: test/runner/shard_1.rb

The guard says after: 1190 widened slot(s) made by Spinel and 292 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 890 | 890 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 4 | 4 |
| declared | declared | 197 | 196 |
| toolchain | toolchain | 10 | 10 |
| untraced-whole | carat | 91 | 95 |
| untraced-pins | carat | 4 | 4 |
| untraced-skip | carat | 1 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 133 | 133 |
| synth-return | carat | 198 | 139 |
| skip-return | carat | 24 | 0 |
| abstract-return | carat | 55 | 1 |
| representation | carat | 9 | 9 |
| total | | 1616 | 1482 |

### After: test/runner/shard_2.rb

The guard says after: 1178 widened slot(s) made by Spinel and 292 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 888 | 888 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 4 | 4 |
| declared | declared | 191 | 190 |
| toolchain | toolchain | 2 | 2 |
| untraced-whole | carat | 96 | 101 |
| untraced-pins | carat | 6 | 4 |
| untraced-skip | carat | 3 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 137 | 137 |
| synth-return | carat | 186 | 133 |
| skip-return | carat | 23 | 0 |
| abstract-return | carat | 45 | 1 |
| representation | carat | 9 | 9 |
| total | | 1590 | 1470 |

### After: test/runner/shard_3.rb

The guard says after: 1178 widened slot(s) made by Spinel and 298 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 884 | 884 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 4 | 4 |
| declared | declared | 187 | 186 |
| toolchain | toolchain | 2 | 2 |
| untraced-whole | carat | 102 | 111 |
| untraced-pins | carat | 11 | 5 |
| untraced-skip | carat | 3 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 136 | 136 |
| synth-return | carat | 187 | 137 |
| skip-return | carat | 26 | 0 |
| abstract-return | carat | 47 | 1 |
| representation | carat | 9 | 9 |
| total | | 1598 | 1476 |

### After: test/runner/shard_4.rb

The guard says after: 1154 widened slot(s) made by Spinel and 299 declared untyped: counted apart, not failed.

| class | side | before | after |
| --- | --- | --- | --- |
| splat | spinel | 864 | 864 |
| construction | spinel | 0 | 0 |
| no-form | spinel | 4 | 4 |
| declared | declared | 194 | 193 |
| toolchain | toolchain | 2 | 2 |
| untraced-whole | carat | 96 | 104 |
| untraced-pins | carat | 11 | 5 |
| untraced-skip | carat | 2 | 1 |
| untraced-other | carat | 0 | 0 |
| never-bound | carat | 133 | 133 |
| synth-return | carat | 188 | 137 |
| skip-return | carat | 27 | 0 |
| abstract-return | carat | 44 | 1 |
| representation | carat | 9 | 9 |
| total | | 1574 | 1453 |

### Analysis before and after

The analysis is the one of `tools/analysis_budget.sh`, read from the timing report each compile wrote: the rounds of the fixpoint and of the re-narrowing, the slots the pass an_settle_seed_boxes changed, the sweeps of infer_write_types, and the milliseconds of the analysis, which move with the load of the machine and are no budget; `ANALYSIS_ROUNDS` (1) and every allocation budget hold, and the rounds, the settles, and the sweeps are the same before and after on every root.

| root | fixpoint rounds before | after | re-narrowing rounds before | after | seed settles before | after | write sweeps before | after | analysis ms before | after |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| bin/carat.rb | 7 | 7 | 1 | 1 | 0 | 0 | 14 | 14 | 27366.5 | 28140.6 |
| test/runner/run_all.rb | 9 | 9 | 1 | 1 | 0 | 0 | 16 | 16 | 91610.5 | 78529.8 |
| test/runner/shard_1.rb | 9 | 9 | 1 | 1 | 0 | 0 | 16 | 16 | 41694.9 | 42999.8 |
| test/runner/shard_2.rb | 9 | 9 | 1 | 1 | 0 | 0 | 16 | 16 | 44017.7 | 43977.4 |
| test/runner/shard_3.rb | 9 | 9 | 1 | 1 | 0 | 0 | 16 | 16 | 43272.1 | 43493.2 |
| test/runner/shard_4.rb | 9 | 9 | 1 | 1 | 0 | 0 | 16 | 16 | 44018.6 | 44364.3 |

The milliseconds per phase, the same two compiles:

| root | an_cls_facts ms before | after | fixpoint ms before | after | re-narrowing ms before | after |
| --- | --- | --- | --- | --- | --- | --- |
| bin/carat.rb | 6884.4 | 7489.3 | 11019.0 | 10543.3 | 824.1 | 704.7 |
| test/runner/run_all.rb | 20532.6 | 17486.9 | 37339.1 | 33016.3 | 2225.9 | 1942.9 |
| test/runner/shard_1.rb | 9640.6 | 10479.8 | 17332.8 | 17709.9 | 1090.5 | 1169.5 |
| test/runner/shard_2.rb | 9853.9 | 10197.0 | 17370.1 | 18390.6 | 1320.2 | 1173.8 |
| test/runner/shard_3.rb | 10166.4 | 9088.4 | 18221.3 | 19102.1 | 1276.5 | 1232.8 |
| test/runner/shard_4.rb | 10384.5 | 10076.3 | 17942.2 | 18709.1 | 1243.8 | 1098.1 |

### What stays `# @rbs skip`

92 `# @rbs skip` of carat/ and bin/ before, 8 after.

Each stays for the reason measured at the pin, and goes to task 5:

- `carat/use_cases/concerns/guarded.rb#guarded`: a concern's method, a signature on a mixed-in method is not applied and `lint` requires the skip.
- `carat/use_cases/concerns/reporting.rb#report`: a concern's method, as above.
- `carat/use_cases/concerns/undo_syncing.rb#synced_walk`: a concern's method, as above; its untraced slot is the one untraced-skip of the editor root.
- `carat/ports/async_port.rb#running`: a list of program objects (`Domain::RunningTask`) has no typed form, so the base keeps its return in prose and the one abstract-return slot of every root.
- `carat/drivers/fiber_runner.rb#running`: an override of the method above, the same list, and the no-form slot it makes.
- `carat/doubles/manual_async.rb#running`: an override of the method above, the same list.
- `carat/drivers/process_runner.rb#write_input`: its parameter is a `Queue`, whose pin Spinel does not apply, and its return is a `Thread`.
- `carat/drivers/process_runner.rb#drain`: its parameter is the same `Queue`.

## The ratchet (task 4)

Pin: Spinel d6d4a5f0.

Where. `tools/escape_budget.txt` holds the counts, one row `ROOT CLASS COUNT` for each of the nine classes of carat's own code (the three untraced ones with untraced-other, never-bound, synth-return, skip-return, abstract-return, and representation) of each of six roots: bin/carat.rb, the test runner (test/runner/run_all.rb), and its four shards. The figures are the after counts of the tables of task 3, 54 rows, set at what was measured and only ever lowered; the file is the one place that defines them (as `UNTYPED_REASONS` is for lint), and its rows are read by `tools/spinel_warnings.sh` in its run mode, and by nothing else.

How. `run` takes the root of a compile from its command, the first argument after the program that is a .rb file and no flag, so no target of the Makefile passes it and the delivery changes no Makefile. When the file holds rows of that root, `run` asks the classifier for the slots (`WANT_SLOTS=yes`, which only `classes` and a held root set) and compares each class with its row: a class over fails the compile with `LABEL: ROOT: the class CLASS has N slot(s), over the M held in tools/escape_budget.txt` and a line `  FILE:LINE KIND METHOD` for each slot of that class, so a new escape is caught where it is written; a class under passes and says `lower its row in tools/escape_budget.txt to N`; a class at its row says nothing. The guard's verdict, its failing lines, its summary line, and its counted-apart line are the bytes they were: the ratchet adds a verdict and never hides one, a failing slot still fails, and `check` never reads the rows. Nothing reads `RBS_WIDEN_SCOPE` outside `check --count-scope`. The classes of Spinel's own (splat, construction, no-form), the toolchain's, and the declared (which lint counts with its budgets) are never held.

Where it runs. `make dev-build` and `make types` (bin/carat.rb), `make test-build` (each shard), `make analysis-budget` (bin/carat.rb and the runner), and the second compile of the ratio check (the same roots) are ratcheted. Roots left out, each because it has no row:

- `test/NAME.rb`: `make test-one` compiles a test program alone when its shard is not up to date, and the count of a program follows the test and the files it loads, so there is no one figure to hold; the shards that hold it are held.
- `bench/keys.rb`: the benchmark and profile roots hold no carat class of the editor's, and their counts are not a ratchet's to hold.
- the release build and `gen-config` (`spin build`, no .rb in the command): the same sources as bin/carat.rb, held by dev-build.
- `tools/spinel/gen_respond_to_tables.rb` and the probes of `make rbs-probes`: generator and probe sources, not code of the editor.

The held counts at the pin, bin/carat.rb: untraced-whole 54, untraced-pins 4, untraced-skip 1, untraced-other 0, never-bound 122, synth-return 74, skip-return 0, abstract-return 1, representation 8; the rows of the runner and the shards are those of the tables of task 3. A compile at them passes; `make dev-build` and `make test-build` print no ratchet line at the pin.

## What only Spinel can change (task 5)

Pin: Spinel d6d4a5f0.

Held in docs/deferred.md, by two edits and no second entry for a class already held. The toolchain's class already has an entry ("The slots born in the toolchain's bundled files"), so its figures are five new rows at the pin, the runner and the four shards, measured at main c9550636 with this change's signatures: 13, 10, 2, 2, and 2 slots, by file. The other classes only Spinel can change are held by one new entry, "What only Spinel can change in the counted-apart slots of each root", whose table has a row per root at the pin with the figures of the tables of task 3: `splat` (734 on the editor root), `construction` (0), `no-form` (2), `synth-return` (74), and `abstract-return` (1, `AsyncPort#running`), and whose list names the eight `# @rbs skip` that stay with the reason each was measured to stay: three concerns (a signature on a mixed-in method is not applied), the three `running` methods (a list of program objects has no typed form), and the two methods that take a `Queue` (its pin is not applied). The layer entries that hold the splat and the synthesized returns by layer stay as they are; the new entry holds them whole per root, and says so.

What is not in it. The classes of carat's own code that a signature or a typed caller can still change (the untraced chains, the never-bound parameters, the representation returns) are held by the rows of `tools/escape_budget.txt`, which only go down, so no entry holds them. No `--strict-rbs` error and no pin dropped or not applied was printed on any of the six roots at the pin, so no slot is held for a refusal Spinel printed; each stay is a pin Spinel does not apply or a type it has no form for: a signature on the two `Queue` methods makes Spinel print that it is not applied, which fails a build (measured with `make widen-origins T=bin/carat.rb`), and `lint` holds the concerns and the three `running` methods. Nothing was sent to Spinel or its maintainers, and no entry says it was.

## What use-case-readers re-reads

This change signs `carat/use_cases/windows/tab_request.rb` (TabRequest, 2 members) and the override family of `PluginApi::Host#message` and its siblings (`carat/plugin_api.rb`, `carat/use_cases/plugins/plugin_link.rb`, the 49 base methods that raise). Use-case-readers (the four changes use-case-readers-commands, -core, -language, -plugins) later removes the `attr_reader` of use cases and moves callers to ask: it re-reads the readers of `PluginLink` (task 6 of its plugins change names `plugin_link.rb` neighbours `PluginTask` and `CommitListener`) and the signature lines this change leaves above them; neither change edits the other's lines. Task 3 also signed, with their families, `carat/use_cases/plugins/plugin_task.rb` (`owner`, `label`), `program_job.rb` (`owner`, `label`), `plugin_link.rb` (`working_directory`), `window_requests.rb` (`in_window`), the action handlers (`breaks_insert?`) and the ex handlers (`ranged?`, `bang?`) of carat/use_cases/actions/ and carat/use_cases/ex/; they are signature lines only, so a reader use-case-readers removes takes its line with it and none of them needs this change again. This change adds no reader, accessor, or holder of any use case.

## Review round 1.1 (task 6)

Pin: Spinel d6d4a5f0.

- The ratchet's file of held counts is read from ESCAPE_BUDGET only when CARAT_TOOLS_TEST is set, which the tools test scripts that run the guard over a stub toolchain set beside it, and the Makefile refuses a run that sets ESCAPE_BUDGET with no marker, as it refuses RBS_WIDEN_SCOPE and RBS_STRICT_SCOPE, so an exported variable no longer turns the ratchet of every compile off. The row of the ratchet group that lists the files naming ESCAPE_BUDGET now lists the guard and the Makefile; the group `budget_env` of `tools/rbs_escapes_test.sh` shows both refusals.
- The plugin layer's untyped is bounded again: the line "Bound on the growth of the layer's reasoned untyped: 4" of the section "Record members" names the four Manifest members, and the group `untyped` of `tools/rbs_plugins_test.sh` fails a layer that holds more than the start plus 4, or a later move that grows it by more than 4; the user's decision is in tasks.md under "Decided by the user".
- A record that ends on its own line (`class P < Data.define(:a); end`) has no body for the member rule to read, so it is no longer given the pin of a class after it; `test/lint_one_line_record.rb` holds the rows.

## The generators' copy (task 8)

Pin: Spinel d6d4a5f0.

`make generators-check` copies the tree, writes the five scaffolds in (a use case, an action, an ex command, a test, a plugin), and runs `make test-build` there, which compiles the four shards through the guard and so under the ratchet of task 4. The scaffolds add slots of two classes to every shard, so the copy's compile failed against the real rows (never-bound 139 over 137 and synth-return 136 over 133 on shard 2, and the same two classes on the other three).

The choice, by the user's standing rule: the real `tools/escape_budget.txt` stays as it is and no held count rises, the ratchet stays on for the copy, and the copy compiles against a held budget of its own. `tools/generators_check.sh` writes it into the copy at run time (`budget` prints it): the real rows, read from the root's file when the check runs, and for each of the four shards the exact slots the scaffolds add, held as a fixed figure per class. A later lowering of a real row lowers the copy's row with it; a scaffold that adds one slot more than the held figure, or a real row that rises, still fails the copy's compile with the guard's own line. Nothing sets the file of another budget or turns the ratchet off for the copy, and no root but the four shards, and no class but these two, gets a delta.

Measured at the pin, the same on each of the four shards and on a second run:

| class | delta | cause |
| --- | --- | --- |
| never-bound | 2 | the two slots of the param of the generated use case's `call`, which no call site gives a type (`carat/use_cases/probe_use_case.rb`) |
| synth-return | 3 | the synthesized returns of the generated plugin's `activate`, `deactivate`, and `on_action` (`carat/plugins/probe_plugin/plugin.rb`) |

The deltas are held at Spinel d6d4a5f0 and are read at the compile: a bump of the pin that moves them is a compile over (or under) the copy's budget and is held again with its figures then, as the rows of the real file are. The scaffolds are no code of the editor, so the real rows hold no slot of them.

## Review round 1.4 (task 9)

Pin: Spinel d6d4a5f0.

The binding docs did not say what the ratchet of task 4 does. `docs/spinel-notes.md` (the guard bullet of the Spinel compiles and the bullet of the counted-apart classes) and the RBS_FLAGS row of `docs/conventions.md` now say that the carat-side classes are held per root in `tools/escape_budget.txt`, that a compile over the held count of a class fails (naming the root, the class, the counts, and the slots) and one under its row passes and says to lower the row, and that only the tools tests name `ESCAPE_BUDGET` (`make` refuses it without `CARAT_TOOLS_TEST`). The never-failed list of the guard bullet no longer names a synthesized node, since the synthesized returns of carat's own code are held. The group `docs` of `tools/rbs_escapes_test.sh` reads both docs, and the row of the ratchet group that lists the files naming `ESCAPE_BUDGET` lists the two docs beside the guard and the Makefile; no figure, budget, or guard moves.
