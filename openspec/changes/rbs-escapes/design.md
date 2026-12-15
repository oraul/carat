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

Tried and kept untyped: `RuntimeQueue#@queue` (a `Queue` pin is not applied) and `ProcessRunner#child_environment` (`Hash[String, String?]` still shows widened to untyped in `make types`).

The counted-apart counts at the pin, after, against the tables above: bin/carat.rb 985 and 162 (the same), shard_1 1277 and 338 (339), shard_2 1257 and 332 (333), shard_3 1259 and 338 (339), shard_4 1235 and 338 (339); the made-by-Spinel counts and the analysis rounds (9 fixpoint rounds, 1 re-narrowing round per shard) are unchanged, and no `--strict-rbs` error or dropped pin is printed. `make test-build` and `make lint` pass.

## What use-case-readers re-reads

This change signs `carat/use_cases/windows/tab_request.rb` (TabRequest, 2 members) and the override family of `PluginApi::Host#message` and its siblings (`carat/plugin_api.rb`, `carat/use_cases/plugins/plugin_link.rb`, the 49 base methods that raise). Use-case-readers (the four changes use-case-readers-commands, -core, -language, -plugins) later removes the `attr_reader` of use cases and moves callers to ask: it re-reads the readers of `PluginLink` (task 6 of its plugins change names `plugin_link.rb` neighbours `PluginTask` and `CommitListener`) and the signature lines this change leaves above them; neither change edits the other's lines. This change adds no reader, accessor, or holder of any use case.
