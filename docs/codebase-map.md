# Codebase map

A table of contents: layers, in each layer its context groups, in each group the names of its files and classes. A layer is a `##` heading and a context group a `###` heading under it. A group states its boundary in four lines: `Belongs:` what is in it, `Stays out:` what is not, `Uses:` the groups its files require, and `Rules:` the headings of `docs/architecture.md` and the conventions that apply there. An entry lists code spans only, the file or files first and, after a colon, the class names, so no class is described here: its header comment is its documentation, and `docs/architecture.md` holds each layer's concept and hard rules. A class name that several files declare is qualified, as `Explorer::Plugin`.

Every file under `carat/`, `bin/`, `test/`, `bench/`, and `tools/`, and `carat.rb`, sits in a group, and a test's `.expected` snapshot goes with its test; `test/lint.rb` fails when a file is missing here or a path named here does not exist, and reads the layers, the groups, and the entries by the rules of `test/lint_map.rb`. A change that adds, moves, or removes a file updates its group in the same pull request; `make new-use-case`, `make new-action`, `make new-ex-command`, `make new-test`, and `make new-plugin` take the group's name and write the entry. Designs are archived OpenSpec changes under `openspec/changes/archive/`, named without their date prefix.

Layers: Entities, Plugin API, Ports, Use cases, Adapters, Drivers, Doubles and test support, Plugins, Composition, Tests, Tools and build, Documents. The last section, Delivered changes, lists the changes merged through `definitions` in order with what each left for later; the later ones are the directories of `openspec/changes/archive/` and the log of main.

---

## Entities

### Configuration records

Belongs: the parsed `.caratrc` lines and their values, the `Config` that the options, the keymap, and the plugins read, the options, the trusted project roots, and the source of the generated default mirror and plugin registry.

Stays out: reading a file or a path from disk (a port and an adapter) and any key binding written in Ruby.

Uses: Frame and display, Grammar and keymap, Plugin records, Syntax and themes, Windows and layout

Rules: `docs/architecture.md`, Configuration; docs/conventions.md Coding conventions; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/config.rb`: `Config`
- `carat/domain/default_config.rb`
- `carat/domain/options.rb`: `Options`
- `carat/domain/rc_line.rb`: `RcLine`
- `carat/domain/rc_parse.rb`: `RcParse`
- `carat/domain/rc_parser.rb`: `RcParser`
- `carat/domain/rc_value.rb`: `RcValue`
- `carat/domain/registry_source.rb`: `RegistrySource`
- `carat/domain/root_word.rb`: `RootWord`
- `carat/domain/trusted_roots.rb`: `TrustedRoots`
- `carat/domain/git_subcommand.rb`: `GitSubcommand`

### Editor state and messages

Belongs: the editor state the use cases share, the cursor with its positions and ranges, and the message list with its history and notices.

Stays out: any behavior that changes the state (use cases) and any drawing.

Uses: Async and JSON, Configuration records, Frame and display, Grammar and keymap, Selections, Windows and layout

Rules: `docs/architecture.md`, Entities; docs/conventions.md Coding conventions; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/cursor.rb`: `Cursor`
- `carat/domain/editor_state.rb`: `EditorState`
- `carat/domain/message_history.rb`: `MessageHistory`
- `carat/domain/messages.rb`: `Messages`
- `carat/domain/notices.rb`: `Notices`
- `carat/domain/position.rb`: `Position`
- `carat/domain/range.rb`: `Range`

### Grammar and keymap

Belongs: keys and their notation, the keymap with its per-mode lookup, the count-operator-motion grammar and the command it yields, the input state, and the palette and key hint records.

Stays out: the handlers an action runs (use cases) and decoding bytes from the terminal (an adapter).

Uses: Configuration records, Frame and display, Motions and search, Operators and registers

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Configuration; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/command.rb`: `Domain::Command`
- `carat/domain/command_grammar.rb`: `CommandGrammar`
- `carat/domain/input_state.rb`: `InputState`
- `carat/domain/key.rb`: `Key`
- `carat/domain/key_hints.rb`: `KeyHints`
- `carat/domain/key_notation.rb`: `Result`
- `carat/domain/keymap.rb`: `Keymap`
- `carat/domain/keymap_match.rb`: `KeymapMatch`
- `carat/domain/keymap_node.rb`: `KeymapNode`
- `carat/domain/mode.rb`: `Mode`
- `carat/domain/palette.rb`: `Palette`

### Motions and search

Belongs: every motion and text object as a pure function of text and count, the search state with its patterns and budget, the runs and walkers they share, and the find memory.

Stays out: moving the editor's cursor (use cases) and reading a file.

Uses: Buffer and edits, Configuration records, Editor state and messages, Ex grammar and substitution, Frame and display, Grammar and keymap, Operators and registers, Windows and layout

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/find.rb`: `Find`
- `carat/domain/history.rb`: `History`
- `carat/domain/last_find.rb`: `LastFind`
- `carat/domain/last_search.rb`: `LastSearch`
- `carat/domain/motion.rb`: `Motion`
- `carat/domain/motions.rb`: `Motions`
- `carat/domain/runs.rb`: `Runs`
- `carat/domain/search.rb`: `Search`
- `carat/domain/search_budget.rb`: `SearchBudget`
- `carat/domain/search_hit.rb`: `SearchHit`
- `carat/domain/search_match.rb`: `SearchMatch`
- `carat/domain/search_pattern.rb`: `SearchPattern`
- `carat/domain/search_prompt.rb`: `SearchPrompt`
- `carat/domain/sentence_starts.rb`: `SentenceStarts`
- `carat/domain/text_objects.rb`: `TextObjects`
- `carat/domain/vim_pattern.rb`: `VimPattern`
- `carat/domain/walker.rb`: `Walker`

### Operators and registers

Belongs: the operator kinds and the ranges they act on, comment toggling, and the registers with their entries.

Stays out: applying an operator to a buffer (use cases).

Uses: Buffer and edits, Editor state and messages, Frame and display, Selections

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/comments.rb`: `Comments`
- `carat/domain/operator_kind.rb`: `OperatorKind`
- `carat/domain/operators.rb`: `Operators`
- `carat/domain/register_entry.rb`: `RegisterEntry`
- `carat/domain/registers.rb`: `Registers`

### Buffer and edits

Belongs: the buffer with its five primitives, the line splice and the change records, transactions, the buffer list and its feed, the buffer words and notices, and the completion records and fuzzy matching insert mode reads.

Stays out: any input or output and any other writer of a buffer's line array.

Uses: Async and JSON, Configuration records, Editor state and messages, Ex grammar and substitution, Frame and display, Grammar and keymap, Language service records, Plugin contract, Plugin records, Syntax and themes, Undo history, Windows and layout

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Edit path; docs/conventions.md Coding conventions; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/buffer.rb`: `Buffer`
- `carat/domain/buffer_feed.rb`: `BufferFeed`
- `carat/domain/buffer_list.rb`: `BufferList`
- `carat/domain/buffer_notice.rb`: `BufferNotice`
- `carat/domain/buffer_words.rb`: `BufferWords`
- `carat/domain/change_record.rb`: `ChangeRecord`
- `carat/domain/completion_item.rb`: `CompletionItem`
- `carat/domain/completion_list.rb`: `CompletionList`
- `carat/domain/completion_menu.rb`: `CompletionMenu`
- `carat/domain/fuzzy_match.rb`: `FuzzyMatch`
- `carat/domain/file_uri.rb`: `FileUri`
- `carat/domain/line_delta.rb`: `LineDelta`
- `carat/domain/line_splice.rb`: `LineSplice`
- `carat/domain/text_lines.rb`: `TextLines`
- `carat/domain/transaction.rb`: `Transaction`

### Undo history

Belongs: the undo tree of a buffer with its branches and the last change the dot command repeats.

Stays out: applying an undo or a repeat (use cases).

Uses: Buffer and edits, Editor state and messages, Frame and display, Grammar and keymap, Selections

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Edit path; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/last_change.rb`: `LastChange`
- `carat/domain/undo_tree.rb`: `UndoTree`

### Selections

Belongs: charwise, linewise, and blockwise selections, the cuts taken from them, and block inserts.

Stays out: the visual-mode commands that extend or act on a selection (use cases).

Uses: Buffer and edits, Editor state and messages, Frame and display, Operators and registers

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/block.rb`: `Block`
- `carat/domain/block_insert.rb`: `BlockInsert`
- `carat/domain/selection.rb`: `Selection`
- `carat/domain/selection_cut.rb`: `SelectionCut`
- `carat/domain/span.rb`: `Span`

### Windows and layout

Belongs: windows, the split layout with its nodes, tab pages and their list, folds, slots, and the float windows with their layers, specs, and border styles.

Stays out: scrolling, focusing, or closing as an action (use cases) and painting a window (adapters).

Uses: Buffer and edits, Configuration records, Editor state and messages, Frame and display, Language service records, Selections

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/border_style.rb`: `BorderStyle`
- `carat/domain/float_layer.rb`: `FloatLayer`
- `carat/domain/float_spec.rb`: `FloatSpec`
- `carat/domain/float_window.rb`: `FloatWindow`
- `carat/domain/float_wrap.rb`: `FloatWrap`
- `carat/domain/folds.rb`: `Folds`
- `carat/domain/layout.rb`: `Layout`
- `carat/domain/layout_node.rb`: `LayoutNode`
- `carat/domain/slot.rb`: `Slot`
- `carat/domain/tab_list.rb`: `TabList`
- `carat/domain/tab_page.rb`: `TabPage`
- `carat/domain/window.rb`: `Window`

### Ex grammar and substitution

Belongs: the ex grammar with its names, ranges, and arguments, the command-line text and its completion menu, and the substitution and global-command records.

Stays out: running an ex command (use cases).

Uses: Buffer and edits, Editor state and messages, Frame and display, Grammar and keymap, Motions and search, Operators and registers, Selections

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/cmdline_menu.rb`: `CmdlineMenu`
- `carat/domain/command_line_text.rb`: `CommandLineText`
- `carat/domain/delimited_pattern.rb`: `DelimitedPattern`
- `carat/domain/ex_command.rb`: `ExCommand`
- `carat/domain/ex_count.rb`: `ExCount`
- `carat/domain/ex_grammar.rb`: `ExGrammar`
- `carat/domain/ex_name.rb`: `ExName`
- `carat/domain/ex_range.rb`: `ExRange`
- `carat/domain/global_args.rb`: `GlobalArgs`
- `carat/domain/global_marks.rb`: `GlobalMarks`
- `carat/domain/last_substitute.rb`: `LastSubstitute`
- `carat/domain/range_finder.rb`: `RangeFinder`
- `carat/domain/range_hit.rb`: `RangeHit`
- `carat/domain/register_count.rb`: `RegisterCount`
- `carat/domain/replacement.rb`: `Replacement`
- `carat/domain/substitute_args.rb`: `SubstituteArgs`
- `carat/domain/substituted_line.rb`: `SubstitutedLine`
- `carat/domain/substitution.rb`: `Substitution`

### Frame and display

Belongs: the frame view model of flat integer arrays, cells, display width and UTF-8 decoding, the line cache, the start screen, the status slots, and the terminal background answer.

Stays out: terminal escape output (an adapter and a driver) and any knowledge of the terminal.

Uses: Async and JSON, Language service records, Syntax and themes

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/cell.rb`: `Cell`
- `carat/domain/decoded_line.rb`: `DecodedLine`
- `carat/domain/display_width.rb`: `DisplayWidth`
- `carat/domain/frame.rb`: `Frame`
- `carat/domain/identity_table.rb`: `IdentityTable`
- `carat/domain/line_cache.rb`: `LineCache`
- `carat/domain/start_art.rb`: `StartArt`
- `carat/domain/start_gem.rb`: `StartGem`
- `carat/domain/start_screen.rb`: `StartScreen`
- `carat/domain/status_slots.rb`: `StatusSlots`
- `carat/domain/utf8.rb`: `Utf8`

### Syntax and themes

Belongs: filetypes, highlight groups, the syntax cache and tables, themes, and color depth.

Stays out: tokenizing a language (a plugin) and writing colors to the terminal.

Uses: Buffer and edits, Plugin contract

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Syntax path; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/color_depth.rb`: `ColorDepth`
- `carat/domain/filetype.rb`: `Filetype`
- `carat/domain/highlight.rb`: `Highlight`
- `carat/domain/syntax_cache.rb`: `SyntaxCache`
- `carat/domain/syntax_line.rb`: `SyntaxLine`
- `carat/domain/syntax_lines.rb`: `SyntaxLines`
- `carat/domain/syntax_table.rb`: `SyntaxTable`
- `carat/domain/terminal_background.rb`: `TerminalBackground`
- `carat/domain/theme.rb`: `Theme`
- `carat/domain/themes.rb`: `Themes`

### Plugin records

Belongs: the manifest check, the path information and policy a plugin request passes through, the plugin UI and sign layer records, the recent files text, and icons by name.

Stays out: the plugin host (use cases) and the code of any plugin.

Uses: Configuration records, Grammar and keymap, Plugin contract, Syntax and themes

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Plugins; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/icons.rb`: `Icons`
- `carat/domain/manifest_check.rb`: `ManifestCheck`
- `carat/domain/path_info.rb`: `PathInfo`
- `carat/domain/path_policy.rb`: `PathPolicy`
- `carat/domain/plugin_ui.rb`: `PluginUi`
- `carat/domain/recent_files_text.rb`: `RecentFilesText`
- `carat/domain/sign_layer.rb`: `SignLayer`

### Language service records

Belongs: the plain values of the language server exchange: requests, diagnostics, completion and hover text, the jump list, markdown and docs text, the JSON-RPC framer, and the server records.

Stays out: talking to a server (an adapter and a driver).

Uses: Async and JSON, Buffer and edits, Frame and display, Syntax and themes

Rules: `docs/architecture.md`, Entities; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/completion_docs.rb`: `CompletionDocs`
- `carat/domain/completion_request.rb`: `CompletionRequest`
- `carat/domain/definition_request.rb`: `DefinitionRequest`
- `carat/domain/diagnostic.rb`: `Diagnostic`
- `carat/domain/diagnostic_list.rb`: `DiagnosticList`
- `carat/domain/docs_surface.rb`: `DocsSurface`
- `carat/domain/docs_text.rb`: `DocsText`
- `carat/domain/hover_request.rb`: `HoverRequest`
- `carat/domain/jump_list.rb`: `JumpList`
- `carat/domain/language_server.rb`: `LanguageServer`
- `carat/domain/link_target.rb`: `LinkTarget`
- `carat/domain/markdown_text.rb`: `MarkdownText`
- `carat/domain/pacer.rb`: `Pacer`
- `carat/domain/reading_links.rb`: `ReadingLinks`
- `carat/domain/reading_state.rb`: `ReadingState`
- `carat/domain/rpc_framer.rb`: `RpcFramer`
- `carat/domain/service_message.rb`: `ServiceMessage`
- `carat/domain/signature_request.rb`: `SignatureRequest`
- `carat/domain/symbol_request.rb`: `SymbolRequest`

### Async and JSON

Belongs: the async and running task records, the job listener, the container value and its listener (which holds the classes of a container's logs and their per-buffer store), `Carat::Json`, and the cleaning of text that comes from outside.

Stays out: starting any work (the async port and the drivers).

Uses: Frame and display, Syntax and themes

Rules: `docs/architecture.md`, Entities; `docs/architecture.md`, Concurrency; docs/spinel-notes.md, What typing the domain layer taught.

- `carat/domain/async_task.rb`: `AsyncTask`
- `carat/domain/container.rb`: `Container`
- `carat/domain/container_listener.rb`: `ContainerListener`, `ContainerListener::LogWrap`, `ContainerListener::LogFilter`, `ContainerListener::LogPlace`, `ContainerListener::LogToken`, `ContainerListener::LogLevel`, `ContainerListener::LogHead`, `ContainerListener::PanelHead`, `ContainerListener::LogPage`, `ContainerListener::LogViews`
- `carat/domain/control_text.rb`: `ControlText`
- `carat/domain/job_listener.rb`: `JobListener`
- `carat/domain/json.rb`: `Error`, `Parser`, `Writer`
- `carat/domain/running_task.rb`: `RunningTask`

## Plugin API

### Plugin contract

Belongs: the one file every plugin requires: the plugin base class, the host, the manifest, the context, and the request records.

Stays out: a require of any other layer and any behavior of the editor.

Uses: none

Rules: `docs/architecture.md`, Plugins.

- `carat/plugin_api.rb`: `Manifest`, `Event`, `Context`, `PluginApi::Command`, `Edit`, `Response`, `WindowResponse`, `FloatOptions`, `FloatFrame`, `TextResponse`, `BufferView`, `FileInfo`, `Input`, `TaskResult`, `Paths`, `PluginApi::FileIcons`, `Host`, `PluginApi::Plugin`

## Ports

### Port interfaces

Belongs: the interfaces the core calls to reach the terminal, files, clock, configuration, signals, child processes, containers, the async runtime, the message queue, and language servers, each raising `NotImplementedError` in every method.

Stays out: a concrete device and any behavior.

Uses: Async and JSON, Buffer and edits, Configuration records, Editor state and messages, Language service records, Plugin records

Rules: `docs/architecture.md`, Ports.

- `carat/ports/async_port.rb`: `AsyncPort`
- `carat/ports/clock_port.rb`: `ClockPort`
- `carat/ports/completion_port.rb`: `CompletionPort`
- `carat/ports/config_port.rb`: `ConfigPort`
- `carat/ports/container_port.rb`: `ContainerPort`
- `carat/ports/file_port.rb`: `FilePort`
- `carat/ports/language_service_port.rb`: `LanguageServicePort`
- `carat/ports/message_queue_port.rb`: `MessageQueuePort`
- `carat/ports/process_port.rb`: `ProcessPort`
- `carat/ports/signal_port.rb`: `SignalPort`
- `carat/ports/terminal_port.rb`: `TerminalPort`

## Use cases

### Outcome and concerns

Belongs: the outcome every use case returns and the concerns use cases mix in: guarded calls, reporting, and undo syncing.

Stays out: the behavior of any feature.

Uses: Editor state and messages

Rules: `docs/architecture.md`, Use cases; docs/conventions.md Coding conventions.

- `carat/use_cases/concerns/guarded.rb`: `Guarded`
- `carat/use_cases/concerns/reporting.rb`: `Reporting`
- `carat/use_cases/concerns/undo_syncing.rb`: `UndoSyncing`
- `carat/use_cases/outcome.rb`: `Outcome`

### Dispatch and key handling

Belongs: handling a key, the dispatcher, the action handler base and table, the normal-mode handler, and the palette and key hint use cases.

Stays out: the handlers of a feature, which sit with it, and any adapter.

Uses: Buffer and edits, Definitions and docs, Editor state and messages, Ex commands and files, Ex grammar and substitution, Frame and display, Grammar and keymap, Inserting and completing, Language service records, Motions and search, Moving and searching, Outcome and concerns, Plugin host, Plugin records, Port interfaces, Selections, Syntax and themes, Undo history, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Use cases; docs/conventions.md Coding conventions.

- `carat/use_cases/actions/action_handler.rb`: `ActionHandler`
- `carat/use_cases/actions/action_table.rb`: `ActionTable`
- `carat/use_cases/actions/normal_mode_handler.rb`: `NormalModeHandler`
- `carat/use_cases/actions/palette_handler.rb`: `PaletteHandler`, `PaletteHandler::HintsHandler`
- `carat/use_cases/discovery/follow_palette.rb`: `FollowPalette`
- `carat/use_cases/discovery/hide_key_hints.rb`: `HideKeyHints`
- `carat/use_cases/discovery/open_palette.rb`: `OpenPalette`
- `carat/use_cases/discovery/show_key_hints.rb`: `ShowKeyHints`
- `carat/use_cases/dispatcher.rb`: `Dispatcher`
- `carat/use_cases/handle_key.rb`: `HandleKey`

### Moving and searching

Belongs: motions as cursor moves, search with its preview, jumping to a match, and the handlers of both.

Stays out: the definition of a motion or pattern (entities).

Uses: Async and JSON, Dispatch and key handling, Editor state and messages, Ex commands and files, Ex grammar and substitution, Frame and display, Grammar and keymap, Motions and search, Operators and registers, Outcome and concerns, Visual selection

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/motion_handler.rb`: `MotionHandler`
- `carat/use_cases/actions/search_handler.rb`: `SearchHandler`
- `carat/use_cases/actions/text_object_handler.rb`: `TextObjectHandler`
- `carat/use_cases/ex/nohlsearch_command_handler.rb`: `NohlsearchCommandHandler`
- `carat/use_cases/move.rb`: `Move`
- `carat/use_cases/search/find_match.rb`: `FindMatch`
- `carat/use_cases/search/jump_to_match.rb`: `JumpToMatch`
- `carat/use_cases/search/open_search_prompt.rb`: `OpenSearchPrompt`
- `carat/use_cases/search/preview_search.rb`: `PreviewSearch`

### Operating on text

Belongs: operators over motions and text objects, put, join, case toggling, replacing characters, comment selection, and the register command and their handlers.

Stays out: the operator and register records (entities) and visual selections.

Uses: Buffer and edits, Dispatch and key handling, Editor state and messages, Ex commands and files, Frame and display, Grammar and keymap, Motions and search, Moving and searching, Operators and registers, Outcome and concerns, Visual selection

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/edit_handler.rb`: `EditHandler`
- `carat/use_cases/actions/operator_handler.rb`: `OperatorHandler`
- `carat/use_cases/ex/register_command_handler.rb`: `RegisterCommandHandler`
- `carat/use_cases/join_lines.rb`: `JoinLines`
- `carat/use_cases/operate.rb`: `Operate`
- `carat/use_cases/put_register.rb`: `PutRegister`
- `carat/use_cases/replace_chars.rb`: `ReplaceChars`
- `carat/use_cases/toggle_case.rb`: `ToggleCase`
- `carat/use_cases/visual/comment_selection.rb`: `CommentSelection`

### Inserting and completing

Belongs: typing in insert mode, breaking lines, leaving insert, and the completion popup with its documentation.

Stays out: the buffer's primitives (entities) and the language server exchange.

Uses: Buffer and edits, Definitions and docs, Dispatch and key handling, Editor state and messages, Frame and display, Grammar and keymap, Language service records, Operators and registers, Outcome and concerns, Plugin records, Port interfaces, Selections, Syntax and themes, Undo history, Visual selection, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Use cases; `docs/architecture.md`, Edit path.

- `carat/use_cases/actions/completion_handler.rb`: `CompletionHandler`
- `carat/use_cases/actions/insert_mode_handler.rb`: `InsertModeHandler`
- `carat/use_cases/actions/insert_text_handler.rb`: `InsertTextHandler`
- `carat/use_cases/break_line.rb`: `BreakLine`
- `carat/use_cases/completion/accept_completion.rb`: `AcceptCompletion`
- `carat/use_cases/completion/close_completion.rb`: `CloseCompletion`
- `carat/use_cases/completion/complete_word.rb`: `CompleteWord`
- `carat/use_cases/completion/open_completion_popup.rb`: `OpenCompletionPopup`
- `carat/use_cases/completion/select_completion.rb`: `SelectCompletion`
- `carat/use_cases/completion/show_completion.rb`: `ShowCompletion`
- `carat/use_cases/completion/show_completion_docs.rb`: `ShowCompletionDocs`
- `carat/use_cases/erase_character.rb`: `EraseCharacter`
- `carat/use_cases/insert_tab.rb`: `InsertTab`
- `carat/use_cases/insert_text.rb`: `InsertText`
- `carat/use_cases/leave_insert.rb`: `LeaveInsert`
- `carat/use_cases/paste_text.rb`: `PasteText`

### Undoing and repeating

Belongs: undo, redo, time travel through the history, restoring a line, repeating the last change, and their handlers.

Stays out: the undo tree itself (entities).

Uses: Buffer and edits, Dispatch and key handling, Editor state and messages, Ex commands and files, Frame and display, Grammar and keymap, Inserting and completing, Outcome and concerns, Port interfaces, Undo history

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/history_handler.rb`: `HistoryHandler`
- `carat/use_cases/ex/history_command_handler.rb`: `HistoryCommandHandler`
- `carat/use_cases/history/list_undo.rb`: `ListUndo`
- `carat/use_cases/history/redo_step.rb`: `RedoStep`
- `carat/use_cases/history/restore_line.rb`: `RestoreLine`
- `carat/use_cases/history/travel_history.rb`: `TravelHistory`
- `carat/use_cases/history/undo_step.rb`: `UndoStep`
- `carat/use_cases/history/undo_to_state.rb`: `UndoToState`
- `carat/use_cases/history/walk_history.rb`: `WalkHistory`
- `carat/use_cases/repeat_last.rb`: `RepeatLast`

### Visual selection

Belongs: starting, extending, and swapping a selection, and the operators on it with their handlers.

Stays out: the selection records (entities).

Uses: Dispatch and key handling, Editor state and messages, Frame and display, Grammar and keymap, Motions and search, Operators and registers, Outcome and concerns, Selections

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/selection_handler.rb`: `SelectionHandler`
- `carat/use_cases/actions/visual_mode_handler.rb`: `VisualModeHandler`
- `carat/use_cases/visual/change_selection.rb`: `ChangeSelection`
- `carat/use_cases/visual/delete_selection.rb`: `DeleteSelection`
- `carat/use_cases/visual/extend_visual.rb`: `ExtendVisual`
- `carat/use_cases/visual/insert_at_selection.rb`: `InsertAtSelection`
- `carat/use_cases/visual/join_selection.rb`: `JoinSelection`
- `carat/use_cases/visual/put_over_selection.rb`: `PutOverSelection`
- `carat/use_cases/visual/recase_selection.rb`: `RecaseSelection`
- `carat/use_cases/visual/replace_selection.rb`: `ReplaceSelection`
- `carat/use_cases/visual/reselect_visual.rb`: `ReselectVisual`
- `carat/use_cases/visual/shift_selection.rb`: `ShiftSelection`
- `carat/use_cases/visual/start_visual.rb`: `StartVisual`
- `carat/use_cases/visual/swap_visual_ends.rb`: `SwapVisualEnds`
- `carat/use_cases/visual/yank_selection.rb`: `YankSelection`

### Windows tabs and buffers

Belongs: splitting, focusing, closing, and scrolling windows, tab pages, floats, folds, and the buffer list commands with their handlers and ex commands.

Stays out: the layout records (entities) and painting.

Uses: Async and JSON, Buffer and edits, Configuration records, Dispatch and key handling, Editor state and messages, Ex commands and files, Frame and display, Grammar and keymap, Motions and search, Operating on text, Operators and registers, Outcome and concerns, Windows and layout

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/buffer_handler.rb`: `BufferHandler`
- `carat/use_cases/actions/float_handler.rb`: `FloatHandler`
- `carat/use_cases/actions/fold_handler.rb`: `FoldHandler`
- `carat/use_cases/actions/layout_handler.rb`: `LayoutHandler`
- `carat/use_cases/actions/scroll_handler.rb`: `ScrollHandler`
- `carat/use_cases/actions/tab_handler.rb`: `TabHandler`
- `carat/use_cases/actions/window_handler.rb`: `WindowHandler`
- `carat/use_cases/arrange_view.rb`: `ArrangeView`
- `carat/use_cases/buffers/buffer_request.rb`: `BufferRequest`
- `carat/use_cases/buffers/delete_buffer.rb`: `DeleteBuffer`
- `carat/use_cases/buffers/list_buffers.rb`: `ListBuffers`
- `carat/use_cases/buffers/switch_buffer.rb`: `SwitchBuffer`
- `carat/use_cases/ex/buffer_command_handler.rb`: `BufferCommandHandler`
- `carat/use_cases/ex/tab_command_handler.rb`: `TabCommandHandler`
- `carat/use_cases/ex/window_command_handler.rb`: `WindowCommandHandler`
- `carat/use_cases/windows/change_folds.rb`: `ChangeFolds`
- `carat/use_cases/windows/close_float.rb`: `CloseFloat`
- `carat/use_cases/windows/close_other_tabs.rb`: `CloseOtherTabs`
- `carat/use_cases/windows/close_other_windows.rb`: `CloseOtherWindows`
- `carat/use_cases/windows/close_tab.rb`: `CloseTab`
- `carat/use_cases/windows/close_window.rb`: `CloseWindow`
- `carat/use_cases/windows/focus_request.rb`: `FocusRequest`
- `carat/use_cases/windows/focus_window.rb`: `FocusWindow`
- `carat/use_cases/windows/open_float.rb`: `OpenFloat`
- `carat/use_cases/windows/open_side_window.rb`: `OpenSideWindow`
- `carat/use_cases/windows/open_tab.rb`: `OpenTab`
- `carat/use_cases/windows/scroll_request.rb`: `ScrollRequest`
- `carat/use_cases/windows/scroll_window.rb`: `ScrollWindow`
- `carat/use_cases/windows/split_window.rb`: `SplitWindow`
- `carat/use_cases/windows/switch_tab.rb`: `SwitchTab`
- `carat/use_cases/windows/tab_request.rb`: `TabRequest`
- `carat/use_cases/windows/toggle_slot.rb`: `ToggleSlot`

### Ex commands and files

Belongs: command-line mode, the ex table and every ex handler (MessagesCommandHandler serves both listings with a clear, :messages and :tasks, one variant each), substitute and the global commands, and the file operations: open, save, quit, rename, delete, and the file tree listing.

Stays out: the ex grammar (entities) and the disk (the file port).

Uses: Async and JSON, Buffer and edits, Dispatch and key handling, Editor state and messages, Ex grammar and substitution, Frame and display, Grammar and keymap, Motions and search, Moving and searching, Operators and registers, Outcome and concerns, Plugin contract, Plugin host, Plugin records, Port interfaces, Syntax and themes, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Use cases; docs/conventions.md Coding conventions.

- `carat/use_cases/actions/command_line_complete_handler.rb`: `CommandLineCompleteHandler`
- `carat/use_cases/actions/command_line_edit_handler.rb`: `CommandLineEditHandler`
- `carat/use_cases/actions/command_line_handler.rb`: `CommandLineHandler`
- `carat/use_cases/actions/file_handler.rb`: `FileHandler`
- `carat/use_cases/actions/message_handler.rb`: `MessageHandler`
- `carat/use_cases/actions/substitute_handler.rb`: `SubstituteHandler`
- `carat/use_cases/cancel_command_line.rb`: `CancelCommandLine`
- `carat/use_cases/close_cmdline_menu.rb`: `CloseCmdlineMenu`
- `carat/use_cases/complete_command_line.rb`: `CompleteCommandLine`
- `carat/use_cases/delete_command_line_text.rb`: `DeleteCommandLineText`
- `carat/use_cases/delete_lines.rb`: `DeleteLines`
- `carat/use_cases/edit_command_line.rb`: `EditCommandLine`
- `carat/use_cases/enter_command_line.rb`: `EnterCommandLine`
- `carat/use_cases/erase_command_line.rb`: `EraseCommandLine`
- `carat/use_cases/ex/colorscheme_command_handler.rb`: `ColorschemeCommandHandler`
- `carat/use_cases/ex/command_runner.rb`: `CommandRunner`
- `carat/use_cases/ex/copy_command_handler.rb`: `CopyCommandHandler`
- `carat/use_cases/ex/delete_command_handler.rb`: `DeleteCommandHandler`
- `carat/use_cases/ex/ex_handler.rb`: `ExHandler`
- `carat/use_cases/ex/ex_table.rb`: `ExTable`
- `carat/use_cases/ex/execute_ex.rb`: `ExecuteEx`
- `carat/use_cases/ex/file_command_handler.rb`: `FileCommandHandler`
- `carat/use_cases/ex/global_command_handler.rb`: `GlobalCommandHandler`
- `carat/use_cases/ex/join_command_handler.rb`: `JoinCommandHandler`
- `carat/use_cases/ex/line_command_handler.rb`: `LineCommandHandler`
- `carat/use_cases/ex/lsp_restart_command_handler.rb`: `LspRestartCommandHandler`
- `carat/use_cases/ex/lsp_start_command_handler.rb`: `LspStartCommandHandler`
- `carat/use_cases/ex/messages_command_handler.rb`: `MessagesCommandHandler`
- `carat/use_cases/ex/move_command_handler.rb`: `MoveCommandHandler`
- `carat/use_cases/ex/normal_command_handler.rb`: `NormalCommandHandler`
- `carat/use_cases/ex/print_command_handler.rb`: `PrintCommandHandler`
- `carat/use_cases/ex/shift_command_handler.rb`: `ShiftCommandHandler`
- `carat/use_cases/ex/substitute_command_handler.rb`: `SubstituteCommandHandler`
- `carat/use_cases/execute_command_line.rb`: `ExecuteCommandLine`
- `carat/use_cases/files/delete_path.rb`: `DeletePath`
- `carat/use_cases/files/list_tree.rb`: `ListTree`
- `carat/use_cases/files/make_path.rb`: `MakePath`
- `carat/use_cases/files/open_file.rb`: `OpenFile`
- `carat/use_cases/files/probe_path.rb`: `ProbePath`
- `carat/use_cases/files/quit.rb`: `Quit`
- `carat/use_cases/files/quit_all.rb`: `QuitAll`
- `carat/use_cases/files/rename_path.rb`: `RenamePath`
- `carat/use_cases/files/resolve_inside.rb`: `ResolveInside`
- `carat/use_cases/files/save_all.rb`: `SaveAll`
- `carat/use_cases/files/save_file.rb`: `SaveFile`
- `carat/use_cases/files/write_quit_all.rb`: `WriteQuitAll`
- `carat/use_cases/move_command_line_cursor.rb`: `MoveCommandLineCursor`
- `carat/use_cases/recall_history.rb`: `RecallHistory`
- `carat/use_cases/search/global_command.rb`: `GlobalCommand`
- `carat/use_cases/search/substitute_lines.rb`: `SubstituteLines`

### Syntax and options

Belongs: the `:set` and `:syntax` handlers and the view that highlights a window through its plugin's syntax.

Stays out: tokenizing a language (a plugin) and the theme records (entities).

Uses: Buffer and edits, Configuration records, Editor state and messages, Ex commands and files, Ex grammar and substitution, Motions and search, Outcome and concerns, Plugin contract, Plugin host, Syntax and themes, Windows and layout

Rules: `docs/architecture.md`, Use cases; `docs/architecture.md`, Syntax path.

- `carat/use_cases/ex/set_command_handler.rb`: `SetCommandHandler`
- `carat/use_cases/ex/syntax_command_handler.rb`: `SyntaxCommandHandler`
- `carat/use_cases/plugins/plugin_syntax.rb`: `PluginSyntax`
- `carat/use_cases/syntax/highlight_view.rb`: `HighlightView`

### Plugin host

Belongs: registering plugins, routing actions, ex commands, and prompt answers to them, delivering events, and serving their requests, tasks, and program jobs.

Stays out: the code of any plugin and the plugin API's own file.

Uses: Async and JSON, Buffer and edits, Configuration records, Dispatch and key handling, Editor state and messages, Ex commands and files, Ex grammar and substitution, Frame and display, Grammar and keymap, Motions and search, Operators and registers, Outcome and concerns, Plugin contract, Plugin records, Port interfaces, Syntax and options, Syntax and themes, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Plugins; `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/plugin_action_handler.rb`: `PluginActionHandler`
- `carat/use_cases/ex/plugin_command_handler.rb`: `PluginCommandHandler`
- `carat/use_cases/plugins/boundary.rb`: `Boundary`
- `carat/use_cases/plugins/buffer_requests.rb`: `BufferRequests`
- `carat/use_cases/plugins/commit_listener.rb`: `CommitListener`
- `carat/use_cases/plugins/container_answer.rb`: `ContainerAnswer`
- `carat/use_cases/plugins/container_log_view.rb`: `ContainerLogView`, `ContainerLogView::ContainerText`, `ContainerLogView::ContainerNames`
- `carat/use_cases/plugins/container_requests.rb`: `ContainerRequests`, `ContainerRequests::LogRestart`, `ContainerRequests::ActHandler`, `ContainerRequests::LogHandler`, `ContainerRequests::OpenHandler`
- `carat/use_cases/plugins/file_requests.rb`: `FileRequests`
- `carat/use_cases/plugins/git_requests.rb`: `GitRequests`
- `carat/use_cases/plugins/pending_event.rb`: `PendingEvent`
- `carat/use_cases/plugins/plugin_entries.rb`: `PluginEntries`
- `carat/use_cases/plugins/plugin_entry.rb`: `PluginEntry`
- `carat/use_cases/plugins/plugin_events.rb`: `PluginEvents`
- `carat/use_cases/plugins/plugin_host.rb`: `PluginHost`
- `carat/use_cases/plugins/plugin_link.rb`: `PluginLink`
- `carat/use_cases/plugins/plugin_registry.rb`: `PluginRegistry`
- `carat/use_cases/plugins/plugin_router.rb`: `PluginRouter`
- `carat/use_cases/plugins/plugin_task.rb`: `PluginTask`
- `carat/use_cases/plugins/plugin_tasks.rb`: `PluginTasks`
- `carat/use_cases/plugins/program_job.rb`: `ProgramJob`
- `carat/use_cases/plugins/program_read.rb`: `ProgramRead`
- `carat/use_cases/plugins/task_requests.rb`: `TaskRequests`
- `carat/use_cases/plugins/ui_requests.rb`: `UiRequests`
- `carat/use_cases/plugins/window_requests.rb`: `WindowRequests`
- `carat/use_cases/plugins/plugin_work.rb`: `PluginWork`

### Definitions and docs

Belongs: go to definition with its pick list and peek, hover, signature help, and the reading mode, with their handlers.

Stays out: the wire exchange with a server (an adapter) and the language service records (entities).

Uses: Buffer and edits, Configuration records, Dispatch and key handling, Editor state and messages, Ex commands and files, Frame and display, Grammar and keymap, Language service records, Outcome and concerns, Plugin contract, Plugin records, Port interfaces, Syntax and options, Syntax and themes, Undo history, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Use cases.

- `carat/use_cases/actions/definition_handler.rb`: `DefinitionHandler`
- `carat/use_cases/actions/docs_handler.rb`: `DocsHandler`
- `carat/use_cases/actions/reading_link_handler.rb`: `ReadingLinkHandler`
- `carat/use_cases/actions/reading_nav_handler.rb`: `ReadingNavHandler`
- `carat/use_cases/definitions/choose_definition.rb`: `ChooseDefinition`
- `carat/use_cases/definitions/follow_definition.rb`: `FollowDefinition`
- `carat/use_cases/definitions/open_definition_float.rb`: `OpenDefinitionFloat`
- `carat/use_cases/definitions/request_definition.rb`: `RequestDefinition`
- `carat/use_cases/definitions/show_definition.rb`: `ShowDefinition`
- `carat/use_cases/definitions/visit_target.rb`: `VisitTarget`
- `carat/use_cases/definitions/walk_jumps.rb`: `WalkJumps`
- `carat/use_cases/docs/follow_hover.rb`: `FollowHover`
- `carat/use_cases/docs/follow_signature.rb`: `FollowSignature`
- `carat/use_cases/docs/format_docs.rb`: `FormatDocs`
- `carat/use_cases/docs/format_reading.rb`: `FormatReading`
- `carat/use_cases/docs/pin_hover.rb`: `PinHover`
- `carat/use_cases/docs/request_hover.rb`: `RequestHover`
- `carat/use_cases/docs/request_signature.rb`: `RequestSignature`
- `carat/use_cases/docs/show_hover.rb`: `ShowHover`
- `carat/use_cases/docs/show_signature.rb`: `ShowSignature`
- `carat/use_cases/docs/toggle_reading.rb`: `ToggleReading`
- `carat/use_cases/docs/edit_reading_source.rb`: `EditReadingSource`
- `carat/use_cases/docs/land_on_heading.rb`: `LandOnHeading`
- `carat/use_cases/docs/jump_heading.rb`: `JumpHeading`
- `carat/use_cases/docs/show_outline.rb`: `ShowOutline`
- `carat/use_cases/docs/step_link.rb`: `StepLink`
- `carat/use_cases/docs/follow_link.rb`: `FollowLink`

## Adapters

### Assembly

Belongs: the editor assembly that builds every record and collaborator once and wires them, and the ledger that records what was shared.

Stays out: behavior and the construction of a driver, which the entry point does alone.

Uses: Async and JSON, Buffer and edits, Configuration records, Definitions and docs, Dispatch and key handling, Editor state and messages, Ex commands and files, Ex grammar and substitution, Frame and display, Grammar and keymap, Input and idle, Inserting and completing, Language service adapters, Language service records, Motions and search, Moving and searching, Operating on text, Operators and registers, Outcome and concerns, Plugin host, Plugin records, Port interfaces, Presenters, Syntax and options, Syntax and themes, Undo history, Undoing and repeating, Visual selection, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Adapters; docs/conventions.md Coding conventions.

- `carat/adapters/editor_assembly.rb`: `EditorAssembly`
- `carat/adapters/wiring_ledger.rb`: `WiringLedger`

### Input and idle

Belongs: decoding terminal bytes into keys, the input controller, and the idle task that runs slices between keys.

Stays out: the keymap and the grammar (entities).

Uses: Async and JSON, Buffer and edits, Definitions and docs, Dispatch and key handling, Editor state and messages, Frame and display, Grammar and keymap, Inserting and completing, Language service records, Motions and search, Plugin host, Port interfaces, Windows and layout

Rules: `docs/architecture.md`, Adapters.

- `carat/adapters/idle_task.rb`: `IdleTask`
- `carat/adapters/input_controller.rb`: `InputController`
- `carat/adapters/key_decoder.rb`: `KeyDecoder`
- `carat/adapters/reading_pacer.rb`: `ReadingPacer`
- `carat/adapters/reading_rebuild.rb`: `ReadingRebuild`, `ReadingRebuild::LogTask`, `ReadingRebuild::LogRebuild`
- `carat/adapters/reading_task.rb`: `ReadingTask`

### Presenters

Belongs: painting the state into frames and rows: the screen, line, float, tab, status, and window bar presenters, the whitespace and indent marks, and the SGR table.

Stays out: changing the state and writing to the terminal (a driver).

Uses: Async and JSON, Buffer and edits, Configuration records, Editor state and messages, Frame and display, Grammar and keymap, Language service records, Motions and search, Plugin records, Port interfaces, Selections, Syntax and themes, Windows and layout

Rules: `docs/architecture.md`, Adapters; docs/design.md, the binding look.

- `carat/adapters/float_painter.rb`: `FloatPainter`
- `carat/adapters/frame_presenter.rb`: `FramePresenter`
- `carat/adapters/indent_guides.rb`: `IndentGuides`
- `carat/adapters/line_painter.rb`: `LinePainter`
- `carat/adapters/painted_rows.rb`: `PaintedRows`
- `carat/adapters/screen_presenter.rb`: `ScreenPresenter`
- `carat/adapters/sgr_table.rb`: `SgrTable`
- `carat/adapters/status_bar.rb`: `StatusBar`
- `carat/adapters/tab_bar.rb`: `TabBar`
- `carat/adapters/whitespace_marks.rb`: `WhitespaceMarks`
- `carat/adapters/winbar.rb`: `Winbar`

### Configuration gateway

Belongs: the implementation of the configuration port that reads `.caratrc` lines through the file port.

Stays out: parsing the lines (entities).

Uses: Configuration records, Port interfaces

Rules: `docs/architecture.md`, Adapters.

- `carat/adapters/rc_config_gateway.rb`: `RcConfigGateway`

### Language service adapters

Belongs: the JSON-RPC gateway to a language server, the completions it serves, and the symbol outline.

Stays out: starting the server process (a driver) and the request records (entities).

Uses: Async and JSON, Buffer and edits, Configuration records, Editor state and messages, Frame and display, Grammar and keymap, Language service records, Plugin contract, Plugin records, Port interfaces

Rules: `docs/architecture.md`, Adapters; `docs/architecture.md`, Concurrency.

- `carat/adapters/json_rpc_language_gateway.rb`: `JsonRpcLanguageGateway`
- `carat/adapters/language_session.rb`: `LanguageSession`
- `carat/adapters/completion_client.rb`: `CompletionClient`
- `carat/adapters/hover_client.rb`: `HoverClient`
- `carat/adapters/definition_client.rb`: `DefinitionClient`
- `carat/adapters/signature_client.rb`: `SignatureClient`
- `carat/adapters/symbol_client.rb`: `SymbolClient`
- `carat/adapters/server_completions.rb`: `ServerCompletions`
- `carat/adapters/symbol_outline.rb`: `SymbolOutline`

### Container adapters

Belongs: the one adapter of the container port, a Docker-compatible command line, and the task and the listener that read a list and the end of an action.

Stays out: which tool runs (the user's setting, read through the configuration port), the process itself (a driver), and any use case or plugin.

Uses: Async and JSON, Plugin host, Port interfaces

Rules: `docs/architecture.md`, Adapters; `docs/architecture.md`, Concurrency.

- `carat/adapters/command_containers.rb`: `CommandContainers`
- `carat/adapters/container_listing.rb`: `ContainerListing`
- `carat/adapters/container_outcome.rb`: `ContainerOutcome`

## Drivers

### Device drivers

Belongs: the terminal, the disk, the monotonic clock, signal handlers, and the socket channel.

Stays out: any policy and any construction outside the entry point.

Uses: Async runtime, Language service records, Plugin records, Port interfaces, Syntax and themes

Rules: `docs/architecture.md`, Drivers; `docs/architecture.md`, Spinel rules.

- `carat/drivers/ansi_terminal.rb`: `AnsiTerminal`
- `carat/drivers/disk_files.rb`: `DiskFiles`
- `carat/drivers/monotonic_clock.rb`: `MonotonicClock`
- `carat/drivers/signals.rb`: `Signals`
- `carat/drivers/socket_channel.rb`: `SocketChannel`

### Async runtime

Belongs: the fiber runner and its tasks, the main loop, the process runner with its threads, and the runtime message queue.

Stays out: starting work from anywhere but the async port.

Uses: Assembly, Async and JSON, Language service records, Port interfaces

Rules: `docs/architecture.md`, Drivers; `docs/architecture.md`, Concurrency; `docs/architecture.md`, Spinel rules.

- `carat/drivers/fiber_runner.rb`: `FiberRunner`
- `carat/drivers/fiber_task.rb`: `FiberTask`
- `carat/drivers/main_loop.rb`: `MainLoop`
- `carat/drivers/process_runner.rb`: `ProcessRunner`
- `carat/drivers/runtime_queue.rb`: `RuntimeQueue`

## Doubles and test support

### Port doubles

Belongs: the in-memory, manual, fake, and fixed stand-ins for the ports that tests run the editor on.

Stays out: the production require graph and any driver.

Uses: Async and JSON, Buffer and edits, Configuration records, Editor state and messages, Language service records, Plugin contract, Plugin records, Port interfaces, Syntax and themes

Rules: `docs/architecture.md`, Layers; docs/conventions.md Testing.

- `carat/doubles/fake_container_call.rb`: `FakeContainerCall`
- `carat/doubles/fake_containers.rb`: `FakeContainers`, `FakeContainers::LogLines`
- `carat/doubles/fake_language_services.rb`: `FakeLanguageServices`
- `carat/doubles/fake_processes.rb`: `FakeProcesses`
- `carat/doubles/fake_terminal.rb`: `FakeTerminal`
- `carat/doubles/fixed_completions.rb`: `FixedCompletions`
- `carat/doubles/fixed_config.rb`: `FixedConfig`
- `carat/doubles/manual_async.rb`: `ManualAsync`
- `carat/doubles/manual_clock.rb`: `ManualClock`
- `carat/doubles/manual_signals.rb`: `ManualSignals`
- `carat/doubles/memory_files.rb`: `MemoryFiles`
- `carat/doubles/memory_queue.rb`: `MemoryQueue`

### Editor harness

Belongs: the editor harness that drives the whole editor over the doubles, the test assertion library, and the file that requires the doubles.

Stays out: the production require graph.

Uses: Assembly, Entry points, Grammar and keymap, Input and idle, Port doubles

Rules: docs/conventions.md Coding conventions (test modules, typed table values); docs/conventions.md Testing.

- `carat/doubles/editor_harness.rb`: `EditorHarness`
- `carat/test_support.rb`
- `carat/testing.rb`: `Testing`

## Plugins

### Ruby plugin

Belongs: the Ruby highlighter: its tokenizer, keywords, groups, and line state.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins; `docs/architecture.md`, Syntax path.

- `carat/plugins/ruby/groups.rb`: `Groups`
- `carat/plugins/ruby/keywords.rb`: `Keywords`
- `carat/plugins/ruby/line_state.rb`: `LineState`
- `carat/plugins/ruby/plugin.rb`: `Ruby::Plugin`
- `carat/plugins/ruby/tokenizer.rb`: `Ruby::Tokenizer`

### Finder plugin

Belongs: the fuzzy file finder and grep with its matcher and safe text.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/finder/grep.rb`: `Grep`
- `carat/plugins/finder/matcher.rb`: `Matcher`
- `carat/plugins/finder/plugin.rb`: `Finder::Plugin`
- `carat/plugins/finder/safe_text.rb`: `SafeText`
- `carat/plugins/finder/wrap.rb`: `Wrap`

### Git signs plugin

Belongs: the sign column from a line diff against the committed file.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/git_signs/ask.rb`: `Ask`
- `carat/plugins/git_signs/line_diff.rb`: `LineDiff`
- `carat/plugins/git_signs/plugin.rb`: `GitSigns::Plugin`

### Explorer plugin

Belongs: the file tree in a side window with its nodes and file icons.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/explorer/file_icons.rb`: `Explorer::FileIcons`
- `carat/plugins/explorer/git_filters.rb`: `Explorer::GitFilters`
- `carat/plugins/explorer/git_state.rb`: `Explorer::GitState`
- `carat/plugins/explorer/git_words.rb`: `Explorer::GitWords`
- `carat/plugins/explorer/node.rb`: `Node`
- `carat/plugins/explorer/node_list.rb`: `NodeList`
- `carat/plugins/explorer/plugin.rb`: `Explorer::Plugin`
- `carat/plugins/explorer/tree.rb`: `Tree`

### Hello plugin

Belongs: the smallest complete plugin, the fixture `docs/plugins.md` teaches from.

Stays out: the generated registry, which does not contain it.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/hello/plugin.rb`: `Hello::Plugin`

### Git plugin

Belongs: the git tools: the changed files of the working tree read from git's status, and the commands built on them.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/git/argv.rb`: `Git::Argv`
- `carat/plugins/git/blame_reader.rb`: `Git::BlameReader`
- `carat/plugins/git/diff_tokens.rb`: `Git::DiffTokens`
- `carat/plugins/git/file_view.rb`: `Git::FileView`
- `carat/plugins/git/filter_check.rb`: `Git::FilterCheck`
- `carat/plugins/git/plugin.rb`: `Git::Plugin`
- `carat/plugins/git/safe_text.rb`: `Git::SafeText`
- `carat/plugins/git/status_entry.rb`: `StatusEntry`
- `carat/plugins/git/status_list.rb`: `StatusList`
- `carat/plugins/git/status_reader.rb`: `StatusReader`

### Containers plugin

Belongs: the containers panel: the containers of the machine listed through the host's container requests, and the keys on a row.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins.

- `carat/plugins/containers/plugin.rb`: `Containers::Plugin`
- `carat/plugins/containers/safe_text.rb`: `Containers::SafeText`

### Dockerfile plugin

Belongs: the Dockerfile and Containerfile highlighter: its tokenizer, instructions, and groups.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: `docs/architecture.md`, Plugins; `docs/architecture.md`, Syntax path.

- `carat/plugins/dockerfile/groups.rb`: `Groups`
- `carat/plugins/dockerfile/keywords.rb`: `Keywords`
- `carat/plugins/dockerfile/line_state.rb`: `LineState`
- `carat/plugins/dockerfile/plugin.rb`: `Dockerfile::Plugin`
- `carat/plugins/dockerfile/tokenizer.rb`: `Dockerfile::Tokenizer`

## Composition

### Entry points

Belongs: the production require graph, the version, the executables, the generated plugin registry, and the shipped configuration.

Stays out: any behavior beyond wiring and starting the editor.

Uses: Assembly, Async and JSON, Async runtime, Buffer and edits, Configuration gateway, Configuration records, Container adapters, Containers plugin, Definitions and docs, Device drivers, Dispatch and key handling, Dockerfile plugin, Editor state and messages, Ex commands and files, Ex grammar and substitution, Explorer plugin, Finder plugin, Frame and display, Git plugin, Git signs plugin, Grammar and keymap, Input and idle, Inserting and completing, Language service adapters, Language service records, Motions and search, Moving and searching, Operating on text, Operators and registers, Outcome and concerns, Plugin contract, Plugin host, Plugin records, Port interfaces, Presenters, Ruby plugin, Selections, Syntax and options, Syntax and themes, Undo history, Undoing and repeating, Visual selection, Windows and layout, Windows tabs and buffers

Rules: `docs/architecture.md`, Layers; `docs/architecture.md`, Configuration; docs/conventions.md Coding conventions (key bindings in the configuration only).

- `bin/carat-gen-config.rb`
- `bin/carat.rb`
- `carat.rb`
- `carat/plugins/registry.rb`: `Registry`
- `carat/version.rb`
- `config/default.caratrc`
- `config/plugins.caratrc`

## Tests

### Configuration and assembly tests

Belongs: tests of the configuration records, the gateway, and the assembly.

Stays out: production code.

Uses: Configuration records, Editor harness, Entry points, Grammar and keymap, Hello plugin, Port doubles

Rules: docs/conventions.md Testing.

- `test/adapters_assembly.rb`
- `test/adapters_config_gateway.rb`
- `test/adapters_editor_assembly_close.rb`
- `test/config_sync.rb`
- `test/domain_options_config.rb`
- `test/domain_rc_parser.rb`
- `test/domain_trusted_roots.rb`
- `test/editor_normal.rb`
- `test/docs_start_screen_review.rb`
- `test/docs_theme_groups_review.rb`
- `test/docs_finder_empty_review.rb`
- `test/docs_readme_progress_review.rb`
- `test/docs_pr_text_review.rb`
- `test/docs_pr_counts_review.rb`
- `test/docs_pr_review_list.rb`
- `test/config_icons_comment_review.rb`
- `test/domain_container_config.rb`
- `test/docs_action_kinds_review.rb`
- `test/docs_action_kinds_path_review.rb`
- `test/docs_keymap_scopes_review.rb`
- `test/docs_log_proposal_review.rb`
- `test/docs_log_grep_map_review.rb`
- `test/docs_log_grep_design_review.rb`
- `test/docs_log_grep_keys_review.rb`
- `test/docs_log_grep_plugins_review.rb`

### Grammar motion and operator tests

Belongs: tests of keys, the grammar, the keymap, motions, text objects, search, operators, and registers, with the escape and idle input tests.

Stays out: production code.

Uses: Async and JSON, Configuration records, Editor harness, Entry points, Ex grammar and substitution, Grammar and keymap, Hello plugin, Motions and search, Port doubles

Rules: docs/conventions.md Testing.

- `test/adapters_escape_remaining.rb`
- `test/adapters_escape_wait.rb`
- `test/adapters_idle_keys.rb`
- `test/adapters_idle_tasks.rb`
- `test/adapters_key_decoder.rb`
- `test/adapters_key_decoder_split.rb`
- `test/domain_grammar.rb`
- `test/domain_keymap.rb`
- `test/domain_keys.rb`
- `test/domain_registers.rb`
- `test/domain_search.rb`
- `test/domain_search_pad_rows.rb`
- `test/domain_vim_pattern.rb`
- `test/editor_case_operators.rb`
- `test/editor_comments.rb`
- `test/editor_grammar.rb`
- `test/editor_key_hints.rb`
- `test/editor_key_hints_window.rb`
- `test/editor_key_queue.rb`
- `test/editor_leader.rb`
- `test/editor_motions.rb`
- `test/editor_operators.rb`
- `test/editor_palette.rb`
- `test/editor_registers.rb`
- `test/editor_search.rb`
- `test/editor_text_objects.rb`
- `test/use_cases_actions.rb`
- `test/adapters_input_controller_background.rb`
- `test/adapters_task_failure_notice.rb`
- `test/adapters_task_failure_pertask.rb`
- `test/domain_keymap_scopes.rb`
- `test/domain_keymap_known.rb`
- `test/domain_keymap_values.rb`
- `test/domain_keymap_alt_lt.rb`
- `test/domain_keymap_leader.rb`
- `test/domain_keymap_walk.rb`
- `test/editor_key_hints_panel.rb`
- `test/domain_log_source_col.rb`

### Edit undo and visual tests

Belongs: tests of the buffer and its edits, transactions, insert mode, completion, undo, repeat, and visual mode.

Stays out: production code.

Uses: Async and JSON, Buffer and edits, Configuration records, Editor harness, Editor state and messages, Frame and display, Undo history, Windows and layout

Rules: docs/conventions.md Testing.

- `test/domain_buffer.rb`
- `test/domain_buffer_logged.rb`
- `test/domain_buffer_list.rb`
- `test/domain_edits.rb`
- `test/domain_fuzzy_match.rb`
- `test/domain_selection.rb`
- `test/domain_undo_tree.rb`
- `test/editor_completion.rb`
- `test/editor_completion_docs.rb`
- `test/editor_completion_detail.rb`
- `test/editor_completion_frame.rb`
- `test/editor_insert.rb`
- `test/editor_repeat.rb`
- `test/editor_transactions.rb`
- `test/editor_undo.rb`
- `test/editor_visual.rb`
- `test/editor_word_completion.rb`
- `test/domain_buffer_unsaved.rb`
- `test/domain_buffer_feed_void.rb`
- `test/domain_last_change_void.rb`

### Window tests

Belongs: tests of layouts, tabs, buffers, floats, folds, scrolling, and slots.

Stays out: production code.

Uses: Buffer and edits, Editor harness, Grammar and keymap, Motions and search, Plugin records, Port doubles, Windows and layout

Rules: docs/conventions.md Testing.

- `test/domain_float_layer.rb`
- `test/domain_float_window_pieces.rb`
- `test/domain_folds.rb`
- `test/domain_layout.rb`
- `test/domain_slot.rb`
- `test/domain_tab_list.rb`
- `test/editor_breadcrumbs.rb`
- `test/editor_buffers.rb`
- `test/editor_float_footer.rb`
- `test/editor_float_joint.rb`
- `test/editor_floats.rb`
- `test/editor_folds.rb`
- `test/editor_scroll.rb`
- `test/editor_slots.rb`
- `test/editor_tab_flows.rb`
- `test/editor_tabs.rb`
- `test/editor_windows.rb`
- `test/use_cases_arrange_view.rb`
- `test/editor_slots_close.rb`
- `test/domain_tab_page_lone.rb`

### Ex and command line tests

Belongs: tests of the ex grammar, command-line mode, the ex handlers, substitute, global, messages, and options.

Stays out: production code.

Uses: Async and JSON, Buffer and edits, Editor harness, Editor state and messages, Ex grammar and substitution, Port doubles

Rules: docs/conventions.md Testing.

- `test/domain_command_line_text.rb`
- `test/domain_ex_grammar.rb`
- `test/domain_ex_range.rb`
- `test/domain_global.rb`
- `test/domain_messages.rb`
- `test/domain_substitute.rb`
- `test/editor_cmdline.rb`
- `test/editor_cmdline_complete.rb`
- `test/editor_cmdline_edit.rb`
- `test/editor_ex_marks.rb`
- `test/editor_ex_offsets.rb`
- `test/editor_ex_patterns.rb`
- `test/editor_global.rb`
- `test/editor_line_commands.rb`
- `test/editor_messages.rb`
- `test/editor_recent_files.rb`
- `test/editor_set_options.rb`
- `test/editor_substitute.rb`
- `test/use_cases_ex.rb`
- `test/use_cases_ex_tasks.rb`
- `test/editor_cmdline_scratch.rb`
- `test/editor_recent_base.rb`

### Rendering and syntax tests

Belongs: tests of the frame, the presenters, the start screen, filetypes, themes, and the syntax cache.

Stays out: production code.

Uses: Async and JSON, Buffer and edits, Configuration records, Dockerfile plugin, Editor harness, Entry points, Frame and display, Language service records, Motions and search, Plugin contract, Plugin records, Port doubles, Presenters, Ruby plugin, Syntax and themes

Rules: docs/conventions.md Testing.

- `test/adapters_dirty_rows.rb`
- `test/adapters_float_boxes.rb`
- `test/adapters_float_dim.rb`
- `test/adapters_float_painter.rb`
- `test/adapters_frame_presenter.rb`
- `test/adapters_indent_guides.rb`
- `test/adapters_modal_backdrop.rb`
- `test/adapters_notice_wrap.rb`
- `test/adapters_notice_title.rb`
- `test/adapters_notice_frame.rb`
- `test/adapters_reading_ruler.rb`
- `test/adapters_screen_presenter.rb`
- `test/adapters_selected_row.rb`
- `test/adapters_status_bar.rb`
- `test/adapters_tab_bar.rb`
- `test/adapters_visual_calm.rb`
- `test/adapters_winbar_reading.rb`
- `test/adapters_cut_winbar.rb`
- `test/adapters_whitespace_marks.rb`
- `test/domain_display_width.rb`
- `test/domain_filetype.rb`
- `test/domain_frame.rb`
- `test/domain_line_cache.rb`
- `test/domain_syntax_cache.rb`
- `test/domain_theme.rb`
- `test/domain_utf8.rb`
- `test/editor_colorscheme.rb`
- `test/editor_screen.rb`
- `test/editor_start_screen.rb`
- `test/editor_syntax.rb`
- `test/plugins_ruby.rb`
- `test/use_cases_plugin_syntax.rb`
- `test/domain_start_gem.rb`
- `test/adapters_diagnostic_selection.rb`
- `test/domain_theme_background.rb`
- `test/domain_theme_blue.rb`
- `test/domain_theme_cursor_line.rb`
- `test/domain_theme_groups.rb`
- `test/domain_reading_band_ground.rb`
- `test/domain_reading_band_pads.rb`
- `test/domain_theme_roles.rb`
- `test/domain_icons_nerd_kinds.rb`
- `test/domain_theme_icons.rb`
- `test/adapters_status_fields.rb`
- `test/adapters_message_edge.rb`
- `test/adapters_hit_enter.rb`
- `test/editor_float_inset_palette.rb`
- `test/adapters_depth_step.rb`
- `test/adapters_popup_anchor.rb`
- `test/adapters_popup_flip.rb`
- `test/adapters_hint_group.rb`
- `test/adapters_row_fill_explorer.rb`
- `test/adapters_explorer_light_row.rb`
- `test/adapters_row_fill_git.rb`
- `test/adapters_row_fill_empty.rb`
- `test/editor_palette_columns.rb`
- `test/editor_palette_keys.rb`
- `test/editor_palette_id.rb`
- `test/editor_palette_keys_once.rb`
- `test/domain_filetype_dockerfile.rb`
- `test/plugins_dockerfile_tokens.rb`
- `test/plugins_dockerfile_state.rb`
- `test/editor_dockerfile.rb`
- `test/editor_palette_filter_allocs.rb`
- `test/editor_palette_filter_least.rb`

### Plugin tests

Belongs: tests of the plugin host, its tasks and hardening, and the finder, git signs, explorer, and Ruby plugins.

Stays out: production code.

Uses: Async runtime, Configuration records, Dockerfile plugin, Editor harness, Explorer plugin, Finder plugin, Frame and display, Git plugin, Git signs plugin, Hello plugin, Plugin contract, Plugin host, Plugin records, Port doubles, Ruby plugin

Rules: docs/conventions.md Testing.

- `test/domain_icons.rb`
- `test/domain_plugin_manifest.rb`
- `test/editor_empty_states.rb`
- `test/editor_explorer.rb`
- `test/editor_explorer_cursor_row.rb`
- `test/editor_explorer_current_name.rb`
- `test/editor_panel_width_explorer.rb`
- `test/editor_panel_width_git.rb`
- `test/editor_side_width.rb`
- `test/editor_finder.rb`
- `test/editor_finder_grep.rb`
- `test/editor_finder_grep_cancel.rb`
- `test/editor_finder_grep_dedent.rb`
- `test/editor_finder_grep_preview.rb`
- `test/editor_finder_grep_room.rb`
- `test/editor_finder_grep_stream.rb`
- `test/editor_finder_groups.rb`
- `test/editor_finder_left_cut.rb`
- `test/editor_finder_left_cut_wide.rb`
- `test/editor_finder_preview_cut.rb`
- `test/editor_finder_preview_wrap.rb`
- `test/editor_finder_rows.rb`
- `test/editor_finder_step_cells.rb`
- `test/editor_finder_thirds.rb`
- `test/editor_grep_cut.rb`
- `test/editor_grep_cut_allocs.rb`
- `test/editor_grep_number_code.rb`
- `test/editor_grep_path_column.rb`
- `test/editor_grep_row_cache.rb`
- `test/editor_cut_palette.rb`
- `test/editor_cut_finder.rb`
- `test/editor_cut_explorer.rb`
- `test/editor_cut_git.rb`
- `test/editor_git_signs.rb`
- `test/editor_git_signs_many.rb`
- `test/editor_git_signs_stale.rb`
- `test/editor_git_signs_tasks.rb`
- `test/editor_lazy_plugins.rb`
- `test/editor_plugins.rb`
- `test/plugins_explorer.rb`
- `test/plugins_finder_matcher.rb`
- `test/plugins_git_signs_diff.rb`
- `test/plugins_program_task.rb`
- `test/plugins_program_task_limit.rb`
- `test/plugins_tasks.rb`
- `test/plugins_tasks_cancel.rb`
- `test/plugins_tasks_crash.rb`
- `test/plugins_tasks_full.rb`
- `test/plugins_tasks_names.rb`
- `test/use_cases_plugin_files.rb`
- `test/use_cases_plugin_floats.rb`
- `test/use_cases_plugin_hardening.rb`
- `test/use_cases_plugins.rb`
- `test/use_cases_plugin_host_base.rb`
- `test/plugins_git_status.rb`
- `test/plugins_git_invisible.rb`
- `test/plugins_git_format_ranges.rb`
- `test/plugins_git_docs.rb`
- `test/plugins_git_diff_prefix.rb`
- `test/editor_git_panel.rb`
- `test/editor_git_panel_open.rb`
- `test/editor_git_panel_slow.rb`
- `test/editor_git_panel_groups.rb`
- `test/editor_git_panel_cursor.rb`
- `test/editor_git_panel_letters.rb`
- `test/editor_git_panel_title.rb`
- `test/editor_git_stage.rb`
- `test/editor_git_unstage.rb`
- `test/editor_git_root.rb`
- `test/editor_git_root_lines.rb`
- `test/editor_git_root_cr.rb`
- `test/editor_git_words.rb`
- `test/editor_git_bytes.rb`
- `test/use_cases_git_refusal.rb`
- `test/use_cases_git_dirs.rb`
- `test/use_cases_git_subcommand_dirs.rb`
- `test/plugins_explorer_git.rb`
- `test/plugins_explorer_git_narrow.rb`
- `test/plugins_explorer_git_conflict.rb`
- `test/editor_explorer_git.rb`
- `test/editor_explorer_git_reroot.rb`
- `test/editor_git_commit.rb`
- `test/use_cases_git_transport.rb`
- `test/use_cases_git_transport_env.rb`
- `test/editor_git_push_pull.rb`
- `test/editor_git_pull_buffers.rb`
- `test/editor_git_pull_filters.rb`
- `test/editor_git_pull_root.rb`
- `test/editor_git_push_root.rb`
- `test/editor_git_transport_busy.rb`
- `test/editor_git_diff.rb`
- `test/editor_git_diff_marker.rb`
- `test/editor_git_blame.rb`
- `test/editor_git_diff_refusals.rb`
- `test/editor_git_view_root.rb`
- `test/editor_git_filters.rb`
- `test/editor_float_inset_preview.rb`
- `test/editor_float_inset_empty.rb`
- `test/editor_float_inset_hover.rb`
- `test/editor_popup_blame.rb`
- `test/editor_popup_blame_border.rb`
- `test/editor_modal_finder_empty.rb`
- `test/editor_modal_palette_place.rb`
- `test/editor_modal_finder_place.rb`
- `test/editor_hint_borders.rb`
- `test/editor_hint_columns.rb`
- `test/editor_git_panel_notes.rb`
- `test/plugins_void_answers.rb`
- `test/plugins_host_read_buffer.rb`
- `test/plugins_syntax_activate.rb`
- `test/editor_finder_wide.rb`
- `test/editor_finder_page.rb`
- `test/editor_finder_page_keys.rb`
- `test/editor_float_wrap_menu.rb`
- `test/editor_grep_memo.rb`
- `test/editor_grep_memo_files.rb`
- `test/editor_paste_cmdline.rb`

### Language service tests

Belongs: tests of the language gateway, definitions, hover, signatures, the jump list, JSON, and the framing.

Stays out: production code.

Uses: Async and JSON, Buffer and edits, Editor harness, Language service records, Port doubles, Syntax and themes

Rules: docs/conventions.md Testing.

- `test/adapters_definitions.rb`
- `test/adapters_hover.rb`
- `test/adapters_language_gateway.rb`
- `test/adapters_language_links.rb`
- `test/adapters_pathless_language.rb`
- `test/adapters_server_completions.rb`
- `test/adapters_signature.rb`
- `test/domain_jump_list.rb`
- `test/domain_markdown_text.rb`
- `test/domain_rpc_framer.rb`
- `test/domain_running_task.rb`
- `test/domain_signature_request.rb`
- `test/domain_terminal_background.rb`
- `test/editor_jumps.rb`
- `test/editor_lsp.rb`
- `test/json.rb`
- `test/use_cases_toggle_reading.rb`
- `test/use_cases_docs_surface.rb`
- `test/domain_reading_headings.rb`
- `test/domain_reading_inline.rb`
- `test/domain_buffer_from_docs.rb`
- `test/domain_reading_lists.rb`
- `test/domain_reading_quotes.rb`
- `test/domain_reading_records.rb`
- `test/domain_reading_tables.rb`
- `test/domain_reading_table_fit.rb`
- `test/domain_reading_table_rhythm.rb`
- `test/domain_reading_blocks.rb`
- `test/domain_reading_edges.rb`
- `test/domain_reading_ordered.rb`
- `test/domain_reading_links.rb`
- `test/domain_table_cells.rb`
- `test/domain_reading_hang.rb`
- `test/domain_reading_code.rb`
- `test/use_cases_reading_colour.rb`
- `test/use_cases_reading_guard.rb`
- `test/use_cases_reading_keys.rb`
- `test/use_cases_reading_links.rb`
- `test/use_cases_reading_outline.rb`
- `test/use_cases_reading_position.rb`
- `test/use_cases_reading_rebuild.rb`
- `test/use_cases_reading_search.rb`
- `test/domain_reading_rules.rb`
- `test/domain_reading_footnotes.rb`
- `test/domain_reading_front_matter.rb`
- `test/domain_reading_diagram.rb`
- `test/domain_docs_text_shift.rb`
- `test/domain_reading_link_parens.rb`
- `test/domain_reading_link_angle.rb`
- `test/domain_link_target_close.rb`
- `test/use_cases_reading_kept.rb`
- `test/use_cases_reading_kept_cap.rb`
- `test/domain_reading_wrap.rb`
- `test/domain_reading_item_end.rb`
- `test/domain_reading_item_fence.rb`
- `test/adapters_gateway_sync.rb`
- `test/adapters_gateway_candidates.rb`
- `test/domain_file_uri.rb`
- `test/domain_line_delta.rb`
- `test/domain_completion_docs.rb`
- `test/adapters_message_type.rb`
- `test/adapters_float_count.rb`
- `test/adapters_percent_bound.rb`

### Driver and port tests

Belongs: tests of the drivers, the fiber and process runners, the program jobs, and the async port.

Stays out: production code.

Uses: Async and JSON, Containers plugin, Device drivers, Editor harness, Port doubles

Rules: docs/conventions.md Testing; `docs/architecture.md`, Concurrency.

- `test/drivers_ansi_terminal.rb`
- `test/drivers_ansi_terminal_reply.rb`
- `test/drivers_ansi_terminal_reply_grows.rb`
- `test/drivers_disk_files.rb`
- `test/drivers_disk_files_leak.rb`
- `test/drivers_disk_files_names.rb`
- `test/drivers_fiber_runner.rb`
- `test/drivers_fiber_runner_apply_raise.rb`
- `test/drivers_fiber_runner_cancel_applied.rb`
- `test/drivers_fiber_runner_cancel_raise.rb`
- `test/drivers_fiber_runner_crash.rb`
- `test/drivers_fiber_runner_crash_order.rb`
- `test/drivers_fiber_runner_git.rb`
- `test/drivers_fiber_runner_io.rb`
- `test/drivers_fiber_runner_names.rb`
- `test/drivers_fiber_runner_overrun.rb`
- `test/drivers_fiber_runner_redraw_raise.rb`
- `test/drivers_fiber_runner_results.rb`
- `test/drivers_fiber_runner_script_error.rb`
- `test/drivers_fiber_runner_self_cancel.rb`
- `test/drivers_fiber_runner_timers.rb`
- `test/drivers_main_loop.rb`
- `test/drivers_process_runner.rb`
- `test/drivers_program_job.rb`
- `test/drivers_program_job_cancel.rb`
- `test/drivers_program_job_continuation.rb`
- `test/drivers_program_job_long.rb`
- `test/drivers_program_task.rb`
- `test/drivers_program_task_cancel.rb`
- `test/drivers_reading_rebuild.rb`
- `test/drivers_socket_probe.rb`
- `test/ports_async.rb`
- `test/ports_async_abandon.rb`
- `test/ports_async_cancel_raise.rb`
- `test/domain_container.rb`
- `test/doubles_fake_containers.rb`
- `test/doubles_memory_files_override.rb`
- `test/adapters_command_containers.rb`
- `test/adapters_command_containers_missing.rb`
- `test/adapters_command_container_actions.rb`
- `test/adapters_container_listing_deadline.rb`
- `test/drivers_command_containers.rb`
- `test/editor_containers_port.rb`
- `test/plugins_containers_table.rb`
- `test/editor_containers_slow.rb`
- `test/editor_containers_cells.rb`
- `test/editor_containers_empty.rb`
- `test/editor_containers_actions.rb`
- `test/editor_containers_panel.rb`
- `test/plugins_container_requests.rb`
- `test/editor_containers_logs.rb`
- `test/plugins_container_requests_disable.rb`
- `test/plugins_container_log_place.rb`
- `test/editor_containers_log_tab.rb`
- `test/editor_containers_log_again.rb`
- `test/editor_containers_log_split.rb`
- `test/editor_containers_log_keys.rb`
- `test/editor_containers_log_head.rb`
- `test/editor_containers_log_cells.rb`
- `test/domain_log_wrap.rb`
- `test/editor_containers_log_wrap.rb`
- `test/editor_containers_log_rebuild.rb`
- `test/editor_containers_log_marks.rb`
- `test/editor_containers_log_follow.rb`
- `test/editor_containers_log_pause.rb`
- `test/editor_containers_log_paging.rb`
- `test/editor_containers_log_alloc.rb`
- `test/domain_log_level.rb`
- `test/domain_log_scan.rb`
- `test/editor_containers_log_levels.rb`
- `test/editor_containers_log_count.rb`
- `test/editor_containers_head.rb`
- `test/editor_containers_columns.rb`
- `test/editor_containers_doing.rb`
- `test/editor_containers_paging.rb`
- `test/drivers_ansi_terminal_clock.rb`
- `test/drivers_ansi_terminal_held_key.rb`
- `test/drivers_fiber_runner_writable.rb`
- `test/drivers_fiber_runner_failures.rb`
- `test/drivers_fiber_runner_told.rb`
- `test/drivers_fiber_runner_slowest.rb`
- `test/drivers_fiber_runner_report.rb`
- `test/drivers_fiber_runner_span.rb`
- `test/drivers_fiber_runner_span_ms.rb`
- `test/drivers_socket_channel_full.rb`
- `test/editor_containers_log_tally.rb`
- `test/editor_containers_log_titles.rb`
- `test/editor_containers_log_delete.rb`
- `test/editor_containers_log_forget.rb`
- `test/domain_log_filter.rb`
- `test/domain_log_records.rb`
- `test/plugins_container_log_filter.rb`
- `test/editor_containers_log_filter.rb`
- `test/editor_containers_log_filter_follow.rb`
- `test/editor_containers_log_prompt.rb`
- `test/editor_containers_log_prompt_count.rb`
- `test/editor_containers_log_readout.rb`
- `test/editor_containers_log_clear.rb`
- `test/editor_containers_log_filter_dock.rb`
- `test/editor_containers_log_filter_alloc.rb`
- `test/domain_log_jump.rb`
- `test/editor_containers_log_jumps.rb`
- `test/editor_containers_log_jumps_dock.rb`
- `test/domain_log_path.rb`
- `test/editor_containers_log_open.rb`
- `test/editor_containers_log_open_refused.rb`
- `test/editor_containers_log_open_dock.rb`
- `test/domain_log_token.rb`
- `test/editor_containers_log_token.rb`
- `test/editor_containers_log_token_dock.rb`
- `test/editor_containers_log_restart.rb`
- `test/editor_containers_log_refollow.rb`
- `test/editor_containers_log_yank.rb`
- `test/editor_containers_log_act_dock.rb`
- `test/domain_log_records_continued.rb`
- `test/editor_containers_log_prompt_wrapped.rb`
- `test/editor_containers_log_prompt_long.rb`
- `test/editor_containers_log_stopped_search.rb`
- `test/editor_containers_log_dropped_search.rb`
- `test/editor_containers_log_empty_view.rb`
- `test/domain_log_arrival_cost.rb`

### Lint smoke and runner

Belongs: the lint test and the programs that pin its rules, the smoke test that runs the built binary, and the runner: the shards that each run a quarter of the tests and the program that requires them all.

Stays out: tests of one feature.

Uses: Async and JSON, Configuration and assembly tests, Driver and port tests, Edit undo and visual tests, Editor harness, Ex and command line tests, Grammar motion and operator tests, Language service tests, Plugin tests, Rendering and syntax tests, Window tests

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands; snapshots only through `make snapshots`, diff reviewed.

- `test/lint.rb`
- `test/lint_architecture.rb`
- `test/lint_boundary.rb`
- `test/lint_class_methods.rb`
- `test/lint_groups.rb`
- `test/lint_headers.rb`
- `test/lint_headers_tree.rb`
- `test/lint_map.rb`
- `test/lint_map_tree.rb`
- `test/lint_records.rb`
- `test/lint_threads.rb`
- `test/lint_untyped_reasons.rb`
- `test/lint_uses.rb`
- `test/runner/run_all.rb`
- `test/runner/shard_1.rb`
- `test/runner/shard_2.rb`
- `test/runner/shard_3.rb`
- `test/runner/shard_4.rb`
- `test/smoke_editor.rb`
- `test/testing_nested_table.rb`
- `test/lint_abstract.rb`
- `test/lint_one_line_record.rb`
- `test/lint_record_comment.rb`
- `test/lint_class_methods_names.rb`
- `test/lint_class_methods_calls.rb`

## Tools and build

### Build and toolchain

Belongs: the Makefile, the toolchain, the build and test scripts, the analysis budget and the measurement, and the Spinel warnings gate.

Stays out: any Ruby interpreter and any rule gate.

Uses: none

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands; docs/conventions.md Stack.

- `.gitignore`
- `Makefile`
- `spin.toml`
- `tools/analysis_budget.sh`
- `tools/cache_prune.sh`
- `tools/load_budget.sh`
- `tools/job_pool.sh`
- `tools/tools_scope.sh`
- `tools/test_timing.sh`
- `tools/up_to_date.sh`
- `tools/tools_ci.sh`
- `tools/load_budget.txt`
- `tools/escape_budget.txt`
- `tools/build_baseline.sh`
- `tools/demo_copy.sh`
- `tools/demo_privacy.sh`
- `tools/metrics.sh`
- `tools/noruby/ruby`
- `tools/probes/clean.rb`
- `tools/probes/contradict.rb`
- `tools/probes/widen.rb`
- `tools/rbs_probes.sh`
- `tools/record_demo.sh`
- `tools/run_tests.sh`
- `tools/shards.sh`
- `tools/spinel/gen_respond_to_tables.rb`
- `tools/spinel/spinel_rt_responds_generated.h`
- `tools/spinel_checkout.sh`
- `tools/spinel_warnings.sh`
- `tools/untyped_reasons.sh`
- `tools/widen_origins.sh`

### Benchmarks

Belongs: the key benchmark scenarios and the scripts that run and profile them.

Stays out: tests, whose snapshots a benchmark never writes.

Uses: Editor harness

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands.

- `bench/keys.rb`
- `bench/profile.sh`
- `bench/run.sh`

### Rule gates

Belongs: the gates and scanners of forbidden text (the scanner reads bytes in the C locale, whatever the caller's locale), the documentation lint, the archive preview validation, the pull request scan, and the guard against a returning sprint directory.

Stays out: the workflow steps and the guards.

Uses: none

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands.

- `tools/docs_lint.sh`
- `tools/gates.sh`
- `tools/pr_scan.sh`
- `tools/rules.sh`
- `tools/scan_text.sh`
- `tools/sprints_guard.sh`
- `tools/spec_validate.sh`

### CI

Belongs: the scope of the checks, the pull request opener, and the GitHub workflows and template.

Stays out: any check that is not also a make target or a recorded reason.

Uses: none

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands.

- `.github/pull_request_template.md`
- `.github/workflows/branch-push.yml`
- `.github/workflows/ci.yml`
- `.github/workflows/main.yml`
- `.github/workflows/open-pr.yml`
- `.github/workflows/scan.yml`
- `tools/ci_scope.sh`
- `tools/open_pr.sh`

### Workflow and agents

Belongs: the deterministic steps of the delivery workflow, the guards of its agents, and the agents, commands, skills, and settings under `.claude/`.

Stays out: the product code and the rule gates.

Uses: none

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands; docs/workflow.md.

- `.claude/agents/`
- `.claude/commands/opsx/`
- `.claude/settings.json`
- `.claude/skills/`
- `.claude/workflows/deliver.js`
- `tools/agent_guard.sh`
- `tools/workflow.sh`
- `tools/workflow_guard.sh`

### Generators

Belongs: the scripts behind the `make new-*` targets, each writing the shape of its golden example.

Stays out: a kind that has no golden example in `docs/examples.md`.

Uses: none

Rules: a new generator writes the shape of its golden example and gets a test in `tools/tools_test.sh`.

- `tools/new.sh`
- `tools/generators_check.sh`

### Tools tests

Belongs: the tests of the shell tools and of the sprint and workflow documents, run by `make tools-test`.

Stays out: tests of the editor.

Uses: none

Rules: CLAUDE.md Hard rules and docs/conventions.md Commands.

- `tools/architecture_map_test.sh`
- `tools/async_port_test.sh`
- `tools/backlog_sweep_test.sh`
- `tools/backlog_sweeps_sprint_test.sh`
- `tools/balloon_fixes_test.sh`
- `tools/build_baseline_test.sh`
- `tools/build_repeats_test.sh`
- `tools/build_wiring_test.sh`
- `tools/cf_solve_notes_test.sh`
- `tools/code_band_docs_test.sh`
- `tools/commit_subject_guard_test.sh`
- `tools/compile_review_test.sh`
- `tools/compile_root_cause_test.sh`
- `tools/deferred_test.sh`
- `tools/git_tools_docs_test.sh`
- `tools/glass_warm_docs_test.sh`
- `tools/glass_warm_floats_test.sh`
- `tools/glass_warm_grid_test.sh`
- `tools/glass_warm_plan_test.sh`
- `tools/glass_warm_review_test.sh`
- `tools/grep_speed_test.sh`
- `tools/guard_lows_test.sh`
- `tools/job_pool_test.sh`
- `tools/narrow_loads_test.sh`
- `tools/plugins_out_test.sh`
- `tools/preview_thirds_review_test.sh`
- `tools/rbs_adapters_test.sh`
- `tools/rbs_domain_test.sh`
- `tools/rbs_escapes_test.sh`
- `tools/rbs_guard_test.sh`
- `tools/rbs_helpers_test.sh`
- `tools/rbs_plugins_test.sh`
- `tools/rbs_review_test.sh`
- `tools/rbs_strict_test.sh`
- `tools/rbs_tests_test.sh`
- `tools/rbs_use_cases_test.sh`
- `tools/reading_look_test.sh`
- `tools/readme_demo_test.sh`
- `tools/readme_rewrite_test.sh`
- `tools/runner_shards_test.sh`
- `tools/scan_locale_test.sh`
- `tools/seed_reruns_test.sh`
- `tools/spinel_pin_test.sh`
- `tools/suite_faster_test.sh`
- `tools/test_timing_test.sh`
- `tools/tools_backlog_test.sh`
- `tools/tools_speed_test.sh`
- `tools/tools_test.sh`
- `tools/toolchain_path_test.sh`
- `tools/untyped_reasons_test.sh`
- `tools/up_to_date_test.sh`
- `tools/upstream_requests_test.sh`
- `tools/verify_speed_test.sh`
- `tools/widen_origins_test.sh`
- `tools/workflow_steps_test.sh`
- `tools/workflow_test.sh`

## Documents

### Guides

Belongs: the README, CLAUDE.md, and the guides under `docs/` that agents read: the architecture, this map, the conventions, the design, the examples, the plugin guide, the Spinel notes, and the workflow.

Stays out: plans and records of work, which are the next group.

Uses: none

Rules: a spec change touches `docs/compatibility.md` and `docs/architecture.md`; a default configuration change touches `docs/compatibility.md` or `docs/examples.md`; a process change touches CLAUDE.md, `docs/conventions.md`, or `docs/workflow.md`.

- `CLAUDE.md`
- `README.md`
- `docs/actions.md`
- `docs/architecture.md`
- `docs/codebase-map.md`
- `docs/compatibility.md`
- `docs/conventions.md`
- `docs/design.md`
- `docs/examples.md`
- `docs/plugins.md`
- `docs/pull-requests.md`
- `docs/spinel-notes.md`
- `docs/workflow.md`

### Planning records

Belongs: the lane queues, the backlog files, the plans of the changes, the deferred list, and the OpenSpec specs and changes.

Stays out: guides that state a rule.

Uses: none

Rules: OpenSpec specs are the source of truth for behavior; the planner writes every plan into `openspec/changes/NAME/plan.md`.

- `docs/backlog/`
- `docs/deferred.md`
- `docs/queue-backlog.md`
- `docs/queue-feature.md`
- `openspec/`

## Delivered changes

In merge order, by pull request number, with the roadmap item of `docs/architecture.md`, Roadmap where there is one; from #7 on each is archived under `openspec/changes/archive/`. The list ends with `definitions`; the later ones are the directories of `openspec/changes/archive/` and the log of main.

- #1 to #6: the conventions, OpenSpec, the contributor agent, the architecture, the Makefile, and item 1, `project-skeleton` (manifest, require graph, `Carat::Json`, `Carat::Testing`, the config generator, the lint and config tests).
- #7, item 2, `editor-foundation`: one window; normal, insert, and command-line modes; `:w`, `:q`, `:wq`, `:x`, `:e` with bang and long forms; the editor harness over doubles; the smoke test.
- #8, `data-value-objects` and `struct-record-types`: the record kinds.
- #9, item 3, `command-grammar`: counts, the `"x` prefix, operator-pending mode, the motion set, text objects, `d c y > <` with doubled forms and `x s S C D Y J p P`, unnamed and named registers.
- #10 `toolchain-under-tmp`, #11 `escape-c1-control-codes`, #12 `ex-write-quit-all` (`:wa`, `:qa`, `:wqa`, `:xa`).
- #13, item 7, first half, `windows-and-splits`: layout per tab page, `<C-w>s v h j k l w W p c o = q`, `gt`, `gT`, `:sp`, `:vs`, `:new`, `:vnew`, `:close`, `:only`, the `:tab*` commands, the tab line, and the file commands over several windows. Left for `buffer-list`: `:ls`, `:bn`, `:bp`, `:bd`, `:b N`, and the `E162` line of `:qa`.
- #14, item 11, `plugin-host`: the plugin API, manifest rules, the host with actions, ex commands, events, and requests, scratch buffers in side windows with their own keymaps, the generated registry, the icon table, the `hello` fixture.
- #15, item 12, first half, `plugin-explorer`: the file tree, API 1.1 (working directory, window numbers, file requests inside a root, a prompt), `FilePort` `mkdir`, `rename`, `delete`, `cwd`. Left: `plugin-finder`, which can start on the host at any time.
- #16, item 5, `visual-modes`, taken ahead of item 4 at the user's request: the three kinds with every motion, count, register prefix, text object, and operator, block insert and append, the blockwise register kind, the `Visual` highlight. The `'<` and `'>` marks wait for marks.
- #17 to #21, the core-quality queue approved before more plugins: `edit-pipeline` (one splice, change records, transactions, derived modified flag, buffer ids), `plugin-host-hardening` (guarded calls, queued events, ids, validation, copies, cleanup, API 1.2, request families), `dependency-injection` (action and ex tables, kinds, `Outcome`, ex abbreviations, keyword constructors), `state-and-ports` (focused records, `CommandRunner`, `ConfigPort`, `SignalPort`, doubles out of the production graph), `render-core` (flat frames, the line cache, dirty rows, scroll regions, `ArrangeView`, the benchmarks).
- #22, `no-cruby-guard`: the `tools/noruby/ruby` stub first on every target's `PATH` and `make no-cruby`.
- #23, item 4, `undo-and-registers`, last of the queue: the undo tree and its keys and ex commands, the dot command, the numbered, small delete, black hole, and read-only registers, `:registers`, messages of several lines. Time arguments of `:earlier` and `:later` are in the backlog.
- #24 `analysis-speed` and #25 `test-build`, the time effort asked for before syntax highlighting: typed test table values and `make analysis-budget`; one test runner, `make test-one`, `make diagnose-one`, and CI caching the units of C.
- #26, item 8, `syntax-highlighting`: filetypes, highlight groups, the syntax cache, `HighlightView`, themes, plugin API 1.3, the `ruby` plugin, `:syntax`, `:set filetype` and `syntax`; the rest is in the backlog.
- #27, `ci-speed-2`, the third of the time effort: pull requests under two minutes on development builds; `main` builds and smoke tests the release binary.
- #28, `struct-keyword-init`: every record built with keyword arguments, checked by the lint test.
- #29, `caratrc-config`, item 9's files ahead of it: `.caratrc` lines, the user and project files, `none` to unbind, problems by file and line, plugin API 2.0, `config/plugins.caratrc`. Item 9 keeps the rest of `:set` and the local options.
- #30, `use-case-boundaries`: one public `call` per use case, the many-method use cases split into 37 classes, shared logic in the domain, the lint rules. The plugin host under `use_cases/plugins/` is left for a plugin-side change.
- `agents-and-map`: this map, its lint rule, the scout agent, the slim `CLAUDE.md`, and the contributor's instructions.
- `delivery-pipeline`: the workflow, its deliver and status commands, seven agents, run state, gates, one stage list (workflow v1, removed by `remove-workflow-v1`). Next: `planner-and-metrics`, `authoring-kit`.
- `planner-and-metrics`: the planner and the Plan phase, the per-lane metrics histories and the findings files groom folded into the backlog (both removed with workflow v1), `make metrics` and the comparison with `main` in CI, the retrospective, periodic reviews, the plan and review commands, archived briefs. Acting on what the retrospective and the reviews find is left to the queue.
- `authoring-kit`: the golden examples `docs/examples.md`, the generators `make new-use-case`, `new-action`, `new-ex-command`, `new-test`, and `new-plugin`, the Spinel notes `docs/spinel-notes.md`, the `docs-lint` stage with its budgets, and a slimmer `CLAUDE.md` (41,066 to about 30,600 bytes) and `docs/architecture.md`. A compile of the generators' output in `make check` is left in `docs/backlog/`.
- #35, `window-navigation-and-scroll`, a user-reported fix: a lone prefix in the grammar modes waits for its next key with no time limit, so `<C-w>` and its second key work however slowly they are typed, also between the file tree and the file windows; the scroll actions (`<C-f>`, `<C-b>`, `<PageDown>`, `<PageUp>`, `<C-d>`, `<C-u>`, `<C-e>`, `<C-y>`, `zt`, `zz`, `zb`) and the `scroll` option. Left: `z<CR>`, `z.`, `z-`, `:set scroll`, `<C-w>` outside normal mode, and a time limit for the prefixes of user bindings (`docs/backlog/`).
- #36, `utf8-input-safety`, the security fix from the periodic review after #35: files and names that are not UTF-8 open, list, and draw without raising, their bytes kept through edits and writes, `[ILLEGAL BYTE in line N]` on open, RFC 3629 decoding with one U+FFFD cell per illegal byte, and no code point outside Unicode written to the terminal. Left: `<xx>` markers and `Carat::Json` on such text (`docs/backlog/`).
- #37, `untrusted-config-limits`, the security fix from the periodic reviews at 66fd52b and 6ea61b1: configuration lines with an illegal byte reported and skipped and `Keymap.action_name?` reading bytes; a project `.caratrc` that is a link, not a regular file, or over 1 MiB refused with a report; `tabstop` and `shiftwidth` bounded to 9999; `:e` and every open refusing a directory, a FIFO or device, and a file over 64 MiB, read through a bounded non-blocking read; and a plugin create refused through a link that leaves the tree root. Left: rename and delete through such a link, an unbounded binding length, and quadratic problem sorting (`plugin-path-containment`).
- #38, `plugin-path-containment`, the security fix from the periodic review at 389c118: a plugin's rename or delete outside the tree root, with every link resolved, refused through the one use case `ResolveInside`; keymap lines longer than 64 keys reported and skipped; `Config#report` merging its sorted runs. The check-then-act race of the file operations is in the backlog.
- #39, `agent-authority`, the security fix from the periodic review at 389c118: the workflow alone records phases and reviews, from the results it received, and the merger's `records` gate compares them; `set` refuses `review.*`, `phase.*`, and `stage.*`; `tools/agent_guard.sh` guards every agent's shell and file tools; the contributor's explicit tools. Left: the `records` gate refusing a merge without `RECORDS` (`docs/backlog/`).
- `workflow-trim`, moved to the front by the user: at most three scouts for the edited areas and plan notes for the contributor; the CI watcher folded into the merger, which waits for CI without giving up and squashes with the contributor's body file; the benchmark agent only when the check's allocations or rounds differ from main's recorded figures (the run state's bench); test-only fix rounds carry all but the test stages; every figure stored in the run state as it happens and history rows built from them; `report` as a phase; four record flushes a run. The first run under it measures the effect.
- `planner-priorities`, the user's now-request: the rubric of the goals charter (tiers T0 to T6, value by size, token budgets, the size check, aging, a user feature in every three changes, problem-first briefs) applied by the planner; every queue item tagged with a tier and a size, checked by `tools/docs_lint.sh`; the history's `estimate` column and the run state's budget, with which the retrospective flags an overrun.
- `window-ctrl-keys`, the user's request and the every-three rule's feature: `<C-w><C-s> <C-v> <C-h> <C-j> <C-k> <C-l> <C-w> <C-p> <C-o> <C-q>` bound in `config/default.caratrc` to the actions of their plain forms, counts included, in file windows and the explorer tree; `<C-w><C-c>` left unbound because the `<C-c>` cancels, as in Vim; the every-three rule clarified in the goals charter and the planner. Left for later: the held-Ctrl forms of the window commands not yet implemented.
- `workflow-records`: each quality advisory kept as a `quality-advisory` note and handed to the package step for `docs/backlog/`; the merger's foreground wait until 30 minutes; two record starts a run, the package, CI, and merge phases recorded at the end and a resume reading `pushed`, `pr`, and `merged`; every figure in each metric line, which the merger and the retrospective run, so the run state's totals equal the workflow's; the plan's estimate stored as `metric.estimate`.
- `guard-hardening`: the agent guard matches a command with its quotes and backslashes removed, judges a file edit by its real path, and never lets the body file be or become a link, which `pr-body` refuses too; `REVIEW_AREAS` gains the entry point and the tooling and CI, and a keymap-only edit of `config/default.caratrc` is not config loading; the quality advisories of every round reach `docs/backlog/`, a CI fix's through its push; the merger's wait fails on a failed `sleep`. Left for later: the `/status` phase display and the merger's foreground sleep (`docs/backlog/`).
- #46, `buffer-search`, the every-three rule's feature and the search half of roadmap item 6: `/`, `?`, `n`, `N`, `*`, `#`, `g*`, and `g#` with counts, wrapping, operators, and the visual modes; Vim's magic pattern basics translated by `VimPattern` into constructs the engine matches without backtracking, under a size cap and a per-line work budget; the `/` register, the `:` and search histories on `<Up>` and `<Down>`, `ignorecase`, `smartcase`, `hlsearch`, `incsearch`, `:noh`, and the `Search` and `IncSearch` groups. Left for later: `:s`, `:g`, `:v`, and ex ranges (`buffer-substitute`), search offsets, and the match count.
- #48, `pipeline-speed`, part A of the user's decision that token and pipeline efficiency is goal 1 and security goal 2: each start's total tokens and wall minutes recorded by the deliver command and budgeted (small 500k and 25 minutes, medium 1.2M, large 2.5M); the three fix rounds counted across starts, one more after a restart the limit did not cause; the periodic review due after the agent guard and the gates, not other tooling; the planner only when `plan-needed` finds a decision.
- #49, `pipeline-speed-b`, part B: the quality and security reviews in parallel on one commit, both answered in one fix round; a fix round's quality review scoped to the fix by the run state's scope; stage records counted only at the check the workflow recorded, which the `stages` and `records` gates compare; the merge gates run from a worktree of `origin/main`; one note per repeated advisory.
- #51, `pipeline-speed-c`: `dev-build`, `test-build`, and `diagnose` skipped on the code they last passed with their outputs unchanged; `check` refuses a dirty tree and leaves `phase.check` to the workflow; the retrospective closes a run in one start, its last records, proposals, and the report, under the guard's `close` profile, the reporter gone; the budget line starts `under:` or `over:`.
- `buffer-list`, item 7, second half: file buffers stay listed until `:bd` with stable numbers and a remembered cursor, the startup buffer's number reused; `:ls`, `:bn`, `:bp`, `:bN`, `:b N`, `:bd`; `E162` naming and showing the buffer that refuses `:qa`, `:q`, `:wq`, and `:x`. Left: `:b name`, ranges and several numbers for `:bd`, the alternate buffer, `:badd`, `:bwipeout`, and the split forms.

- `definitions`, item 10, its last part: `gd` and the `<leader>dd` peek through `textDocument/definition`, the pick list, the read-only view of a target outside the project, and the jump list with Ctrl-O and Ctrl-I.

Next: the plans the planner writes from `docs/queue-feature.md`, `docs/queue-backlog.md`, and `docs/backlog/`.
