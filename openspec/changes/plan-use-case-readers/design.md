# Design

## Context

- main is at ab20f4ee. Plans live in `openspec/changes/NAME/plan.md` (#415, #417).
- Under carat/use_cases/ are 314 `attr_reader` and `attr_accessor` lines (312 readers, 2 accessors: PluginTask#task_id and CommitListener#job_id), all public, in 116 of the 212 files. The user's count of 2026-12-14 said 115 files. discovery/, windows/, and concerns/ hold none.
- By directory: the top level 87 in 23 files (HandleKey 26), plugins 56 in 13 (PluginHost 16), docs 37 in 14, files 27 in 12, completion 24 in 7, definitions 22 in 7, search 19 in 6, ex 16 in 13, actions 7 in 6, history 6 in 6, visual 6 in 5, buffers 5 in 3, syntax 2 in 1.
- Parts a and b (`openspec/changes/archive/2026-11-20-use-case-surface-a`, `-b`) set the model:
  - EditorAssembly records each holder's shared objects in the WiringLedger after the holder's construction;
  - test/adapters_assembly.rb reads them with `held` and compares them with `equal?`;
  - the holder's directory joins READERLESS_DIRS (`test/lint.rb:714`), whose `readerless?` compares prefixes, so a file path is a valid entry.

## Reads by other classes

In November, 5 readers were read by production code. At ab20f4ee, 18 readers are read by another class at 37 sites (35 in carat/, 2 in bench/):

- ShowDefinition#definition: `carat/adapters/idle_task.rb:124`.
- FileRequests#files: `plugin_host.rb:127` and `git_requests.rb:110`.
- ShowCompletion#close_completion: `handle_key.rb:218`.
- FindMatch#last_search: `jump_to_match.rb:35`.
- HandleKey#input: `normal_command_handler.rb:114`.
- ActionHandler#kind: `dispatcher.rb:81` and `:88`, and `action_table.rb:67`.
- ActionHandler#repeat: `dispatcher.rb:89`.
- ExHandler#name: `ex_table.rb:34` and `complete_command_line.rb:139`.
- PluginEvents#buffers: `git_requests.rb:114`.
- CommitListener#job_id: `git_requests.rb:79`, `:99`, `:136`, and `:146`.
- ContainerAnswer#job_id: `container_requests.rb:157` and `:264`.
- ContainerLogView#job_id: `container_requests.rb:100`, `:102`, `:166`, and `:240`.
- ProgramRead#failure: `plugin_task.rb:91`.
- PluginTask#plugin_name: `plugin_tasks.rb:28`, `:58`, and `:74`, and `task_requests.rb:74`.
- PluginTask#task_id: `plugin_tasks.rb:45`, `:58`, and `:79`, and `task_requests.rb:74`.
- PluginTask#failure: `task_requests.rb:74`.
- PluginHost#syntax: `editor_assembly.rb:513` and `:514`.
- HighlightView#tokenized: `bench/keys.rb:361` and `:385`.

Of November's 5, `show_hover.hover`, `follow_hover.hover`, and `show_completion.source` are no longer read. The tests read readers too: PluginHost's 120 times in 10 files (21 in the guard), HighlightView#tokenized in test/editor_syntax.rb, and ProgramRead#failure in test/plugins_program_task.rb.

## Decisions

- Four parts, not one change. 314 readers are about 15 times part a's 19 or part b's 20, and each part had a delivery of its own. The parts group the directories by the code they touch:
  - commands: actions, buffers, ex, files, history, search, and visual, 86 readers;
  - plugins: 56 readers;
  - language: completion, definitions, docs, and syntax, 85 readers;
  - core: the top level, 87 readers, and the rule over the whole layer.
- Plugins comes before language. Its first task removes the assembly's reads of `@plugins.syntax`, so language records HighlightView's and FormatDocs's syntax against the construction plugins leaves.
- Core comes last because its rule covers the whole layer.
- Each class read by another class gets a task of its own. Its red lists the class's file in READERLESS_DIRS, so `make lint` fails on its readers. Its fix changes each read, with the design naming the fix. A public method that only answers the variable is no fix: the user wants the variables unread.
- Each part ends with a task for its directories. That task lists the directories in place of the file paths. The commands part also makes `reader_problems` refuse a reader after `private`, since the user allowed no exception. The core part widens the rule to the whole layer, or replaces it with a simpler one.
- PluginSyntax's `attr_reader :registry` becomes a private `registry` method answering `@registry`, as PluginEvents and PluginRouter have it. This follows the user's decision. Guarded, the other concerns, and the concern rules stay unchanged.
- The order follows the user: after grep-speed, before containers-log-view, never beside a backlog sweep. It is recorded in each plan's Decisions line and here. The queues are left untouched, as grep-speed's plan left them.
- No plan edits tools/, the workflow, or the Makefile, the ground of plan-tools-test-speed. bench/keys.rb is touched only by the language part's HighlightView task.
- No security item is in the request, so none comes first.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- PluginHost builds its parts in its own initialize, so the assembly cannot record them as they are. The tests read them through the host 120 times. The plugins part's first task names how the guard and the tests reach them, for example by building the parts in EditorAssembly.
- The commands part has a related problem: seven handlers built by register functions are checked by the guard through `a.commands.find` and `a.actions.find`, and its last task names how the assembly records them.
- A class may read its own reader by its bare name, or a subclass its base's (ActionHandler, ExHandler). Such a read breaks when the reader goes, and the compile and the tests find it.
- The Where lines cite ab20f4ee. grep-speed, delivered first, touches handle_key.rb and bench/keys.rb, so the lines there move.
