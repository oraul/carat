# Sprint 20261204T215002Z

Decisions: the user's requests of 2026-12-04 ("Create a new plan to sweep more backlog stuff what's the top 10 files with most stuff to fix?", then "So we can plan three times the same idea, each plan will get the others top 10", then "For the ones that will affect the glass warmer, set on hold and add other files") plan three sweep sprints, one sprint file each, written in one run: docs/sprints/sprint.20261204T215000Z.md (sweep two), docs/sprints/sprint.20261204T215001Z.md (sweep three), and docs/sprints/sprint.20261204T215002Z.md (sweep four), each holding ten backlog files, the files with the most entries on main (2e10ebe, counting every ## and ### entry) among those Glass warm round 2 will not touch, no split, on the recipe of the first sweep (docs/sprints/sprint.20261204T002453Z.md) and the tools sprint (docs/sprints/sprint.20261203T225535Z.md): one task per backlog file, in the order given; this file is sweep four (change backlog-sweep-four, branch chore/backlog-sweep-four): docs/backlog/carat/use_cases/ex/normal_command_handler.rb.md (7), docs/backlog/carat/use_cases/ex/history_command_handler.rb.md (7), docs/backlog/carat/use_cases/docs/show_hover.rb.md (7), docs/backlog/carat/domain/tab_list.rb.md (7), docs/backlog/carat/domain/operators.rb.md (7), docs/backlog/carat/use_cases/files/quit.rb.md (6), docs/backlog/carat/use_cases/files/open_file.rb.md (6), docs/backlog/carat/use_cases/arrange_view.rb.md (6), docs/backlog/carat/domain/editor_state.rb.md (6), docs/backlog/test/use_cases_plugins.rb.md (6): 65 entries, each moved here whole and its backlog file removed; each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, since facet-polish, tools-backlog, the first sweep, features, containers and Glass warm round 2 may land first, so each Where line gives the file's lines at planning and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules), or whose fix needs a file held for round 2 while round 2 has not merged (the planner's reading of the user's hold), is recorded in docs/sprints/deferred.md for after round 2 instead of fixed here; on hold until Glass warm round 2 merges (the user's decision, recorded in docs/queue-feature.md's Decisions and at the top of docs/queue-backlog.md), their backlog files left where they are: docs/backlog/carat/adapters/frame_presenter.rb.md (41), docs/backlog/docs/compatibility.md.md (16), docs/backlog/carat/use_cases/plugins/window_requests.rb.md (16), docs/backlog/carat/plugins/git_signs/plugin.rb.md (16), docs/backlog/carat/domain/command_grammar.rb.md (13), docs/backlog/carat/plugins/finder/plugin.rb.md (12), docs/backlog/carat/plugins/explorer/plugin.rb.md (12), docs/backlog/carat/use_cases/discovery/follow_palette.rb.md (10), docs/backlog/carat/adapters/tab_bar.rb.md (10), docs/backlog/carat/adapters/status_bar.rb.md (10), docs/backlog/carat/adapters/editor_assembly.rb.md (10), docs/backlog/carat/plugin_api.rb.md (9), docs/backlog/carat/plugins/explorer/tree.rb.md (7), docs/backlog/carat/adapters/input_controller.rb.md (7), docs/backlog/carat/domain/themes.rb.md (6), docs/backlog/carat/domain/status_slots.rb.md (6), the code facet-polish changes (round 2 re-skins the same surfaces) plus the theme, icon, colour, and explorer-row files, the next sweep's candidates after round 2 merges; ties broken by the orchestrating session, as the user allowed it to decide (core code before tests and workflows; at 6, test/adapters_hover.rb and .github/workflows/main.yml stay in the backlog); ordering: the three go on track A in order (two, three, four) after the first sweep (docs/sprints/sprint.20261204T002453Z.md) and deferred (docs/sprints/sprint.20261203T220602Z.md); workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint; recorded in docs/queue-feature.md's Decisions; delivered under the overlap rule the user set on 2026-12-04 (no code shared with a running delivery beyond docs/, openspec/, Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh and README.md); from docs/queue-backlog.md, the items naming entries both here and elsewhere are narrowed to what is left: `drivers-lsp-lows-b` (its ShowHover heading, task 3) and `comment-wrap-tidy` (its batch 3 EditorState comment and end_visual parts, task 9); feature Pool item 6's `search-count`, which owns the match-count part of task 9's "### Nothing produces a warning or information level, a -- More -- pager, or a match count", stays as it is, that entry going to docs/sprints/deferred.md as a change to the look; the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md) is narrowed to leave out the thirty backlog files of the three sweeps, which close their own v1 entries; tools/workflow_test.sh's v1-records row, which named docs/backlog/carat/drivers/process_runner.rb.md as a kept backlog file, names two held backlog files instead, and the tools/tools_test.sh case running that group is renamed, as the cases gate asks of a changed tool script.

## Task 1: The :normal handler's backlog is triaged, its nesting security entry first, and its live entries fixed

- Source: docs/backlog/carat/use_cases/ex/normal_command_handler.rb.md (7 entries)
- Heading: ### :normal runs HandleKey's follow for every key it feeds; ### The :normal handler requires HandleKey, breaking the innermost-first require order; ### Header comments run past the wrap width; ## Findings of vim-line-commands-c after its package step; ### :normal commits the first buffer with another buffer's cursor (sprint-17 review quality); ### :normal leaves the caller's mode, depth, and command order wrong (vim-line-commands-c late findings); ### The :normal E192 stop lives on the handler while its nesting lives in EditorState
- Where: carat/use_cases/ex/normal_command_handler.rb:1 to :124 (124 lines at planning, 2e10ebe), :9 (Carat), :10 (UseCases), :28 (NormalCommandHandler), :56 (call), :107 (run); the entries cite :5 to :104 as of their writing; carat/use_cases/handle_key.rb (follow, the first sweep's task 6); carat/domain/editor_state.rb (the :normal nesting, task 9); the findings entry also names line_command_handler.rb, print_command_handler.rb, global_command.rb, join_command_handler.rb, history_handler.rb, editor_assembly.rb, and test/adapters_assembly.rb; test/editor_normal.rb, test/editor_line_commands.rb
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the security entry first (the findings entry's security Low: a hostile project .caratrc remap making :normal nest over ranges and hang the editor, bounded with a test/editor_normal.rb row, make test-one T=test/editor_normal.rb, that fails before its fix; MAX_DEPTH kept below Spinel's frame budget), then each live advisory of that entry and the other headings (follow per fed key, the first buffer committed with another buffer's cursor, the caller's mode, depth, and command order, the E192 stop beside the nesting) fixed with a row that fails before its fix or closed as gone; the require order fixed with a test/lint.rb row; the header wraps fixed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/ex/normal_command_handler.rb.md (7):
  ### :normal runs HandleKey's follow for every key it feeds
  - Location: carat/use_cases/ex/normal_command_handler.rb:99
  - Why: each key :normal feeds goes through HandleKey#call, whose follow runs the completion, float, palette, and plugin observers and ArrangeView per key, so :%normal on a large buffer pays them for every key of every line.
  - Fix: note it as a known cost or give HandleKey a path that defers follow to the end of the :normal.
  - Category: editor
  - Added: 2026-11-18

  ### The :normal handler requires HandleKey, breaking the innermost-first require order
  - Location: carat/use_cases/ex/normal_command_handler.rb:5 and carat.rb:240
  - Why: an ex handler now requires ../handle_key, the outer key orchestrator, so carat.rb loads HandleKey and the dispatcher's graph through it ahead of their own lines (329 and 332), and the production require graph is no longer innermost first.
  - Fix: list the :normal and :p requires in carat.rb after handle_key, or give the handler a narrow key-feeding collaborator.
  - Also: carat.rb
  - Category: editor
  - Added: 2026-11-18

  ### Header comments run past the wrap width
  - Location: carat/use_cases/ex/normal_command_handler.rb:17 and carat/domain/editor_state.rb:16
  - Why: the header comment's second line in normal_command_handler.rb and the comment at editor_state.rb:16 run far past the wrap width of the comment around them, which makes them harder to read.
  - Fix: rewrap both comments.
  - Also: carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-18

  ## Findings of vim-line-commands-c after its package step

  - quality advisory carat/use_cases/ex/normal_command_handler.rb:24 MAX_DEPTH 100 exceeds Spinel's 64 exception frames when the recursion goes through a plugin action, each level holding a Guarded rescue, so SystemStackError may come before E192; fix: lower the limit below the frame budget or test the plugin path
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:104 the Esc loop runs until the mode is normal whatever mode :normal started in, so a plugin's run_ex of :normal from visual or insert mode ends the user's selection or insert session (LeaveInsert then skips its commit); fix: end only what the keys left unfinished, comparing with the mode at entry
  - quality advisory carat/use_cases/ex/line_command_handler.rb:57 place_cursor now clamps by the mode (EditorState#max_col), so :m, :co, :j, : , : and :p run from insert or visual mode (plugin run_ex) leave the cursor at the line length where the old code put it on the last character, untested; fix: keep the normal-mode clamp or add a test of the intended column
  - quality advisory carat/use_cases/ex/print_command_handler.rb:34 E749 is given for a buffer of one empty line, where Neovim gives it only for a truly empty buffer and prints a file holding one empty line; fix: list it under Differences from Neovim in docs/compatibility.md
  - quality advisory carat/use_cases/search/global_command.rb:174 the :p lines are joined by rebuilding the whole message and a new Outcome per matched line, quadratic on large globals; fix: append to one mutable string and build Outcome.from_print once at the end
  - quality advisory carat/use_cases/handle_key.rb:149 each key :normal feeds runs arrange_view, follow, and plugins.observe, O(keys x lines) on ':%normal' or ':g/x/normal'; fix: skip follow while normal_depth 0 and run it once after the handler
  - quality advisory carat/use_cases/ex/join_command_handler.rb:18 stray double comma ('what ExRange gives,, a bad count'), and the LineCommandHandler class comment still lists only :d, :m, :co, :t, :j, : , : as its subclasses; fix: drop the comma and add :normal and :p
  - quality advisory carat/adapters/editor_assembly.rb:191 the rewrapped comment reads awkwardly ('after HandleKey, which :normal receives, the core ex commands before the'); fix: reflow the sentence
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:35 NormalCommandHandler keeps HandleKey in a public reader but test/adapters_assembly.rb gains no check that it holds the one instance; fix: add the holder check there or drop the reader
  - quality advisory carat/use_cases/actions/history_handler.rb:44 the undo sync under :normal lives in HistoryHandler, so :undo, :redo, :earlier, :later (HistoryCommandHandler) need a second copy (already recorded in docs/findings); fix: do the close-and-reopen once in WalkHistory (start/finish, keyed on normal_depth), which every walk goes through, and drop it from HistoryHandler
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:12 the edited header comment line runs past the file's wrap width; fix: rewrap the paragraph
  - quality advisory carat/use_cases/search/global_command.rb:174 each :p in a global copies every earlier printed line into a new string, quadratic in the lines printed; fix: append to one mutable string and build Outcome.from_print once after the loop
  - quality advisory carat/use_cases/ex/line_command_handler.rb:455 place_cursor now clamps through EditorState#max_col, which allows the column past the end in insert and visual modes where the old code always clamped as in normal mode (a line command a plugin runs outside normal mode); fix: keep the normal-mode clamp or state the mode dependence in the comment
  - quality advisory carat/use_cases/ex/join_command_handler.rb:18 typo: 'what ExRange gives,, a bad count'; fix: drop the extra comma
  - quality advisory carat/adapters/editor_assembly.rb:191 the wiring comment's edit leaves a ragged wrap with stacked clauses ('afterwards, after HandleKey, which :normal receives, the core ex commands before the'); fix: rewrap and say HandleKey is built before the ex handlers because :normal receives it
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:12 the header comment's second line runs past the file's wrap width; fix: rewrap the paragraph
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:33 the new handle_key reader is checked nowhere: test/adapters_assembly.rb does not assert the :normal handler holds the one HandleKey (CLAUDE.md, keyword constructors: readers let the assembly test check every holder); fix: add that assertion or drop the reader
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:59 normal_depth is raised and lowered without ensure (Spinel frames), so a raise escaping the fed keys leaves it above 0 and every later key joins one open transaction that LeaveInsert never closes; fix: reset normal_depth to 0 where the key loop recovers from a raise, or record the limit in docs/spinel-notes.md
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:99 each fed key runs HandleKey#follow (completion, floats, palette, plugin observers, ArrangeView), so :%normal on a large buffer pays them per key per line; fix: note the cost or defer follow to the end of the :normal
  - quality advisory docs/compatibility.md:325 the :p row gives its bang refusal as a bare E477 while its other errors give the full text; fix: write E477: No allowed
  - quality advisory carat/domain/global_args.rb:33 dead branch: the only caller of GlobalArgs.parse passes ExCommand#literal, already lstripped, so a blank-only text never arrives and text.strip.empty? equals text.empty?, and the new comment states a rule no test covers; fix: keep text.empty? and drop the blank-only clause from the comment, or add a test/domain_global.rb row for a blank-only text
  - security Low (6) carat/use_cases/ex/normal_command_handler.rb:62 A hostile project .caratrc remap can make :normal nest over ranges and hang the editor: for example keymap.normal j :%normal Space j CR runs each line's j again at the next depth. That is about line_count to the power MAX_DEPTH (100) key runs, because HandleKey now saves and restores the remap count for each nested call, the bang sti
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:5 layer order: an ex handler now requires ../handle_key, the outer key orchestrator, so carat.rb (line 240) loads HandleKey and the dispatcher's graph through it ahead of their own lines 329 and 332 and the require graph is no longer innermost first; fix: list the :normal and :p requires in carat.rb after handle_key, or give the handler
  - quality advisory carat/use_cases/ex/line_command_handler.rb:496 behavior change without its test: place_cursor now clamps through EditorState#max_col, which allows the column past the end in insert and visual modes, where the old code always clamped as in normal mode; fix: keep the normal-mode clamp (length - 1) or state and test the mode dependence
  - quality advisory carat/use_cases/ex/join_command_handler.rb:18 typo: the header comment reads 'what ExRange gives,, a bad count'; fix: drop the extra comma
  - quality advisory carat/adapters/editor_assembly.rb:191 docs: the wiring comment reads 'registered afterwards, after HandleKey, which :normal receives, the core ex commands before the' with a ragged short line; fix: rewrap and say HandleKey is built before the ex handlers because :normal receives it
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:17 style: the header comment's second line and editor_state.rb:16 run far past the wrap width of the surrounding comment; fix: rewrap both comments
  - quality advisory carat/use_cases/search/global_command.rb:174 efficiency: each :p in a global copies every earlier printed line into a new string, quadratic in lines printed (:g/./p on a large file); fix: collect the printed lines in one mutable string and build Outcome.from_print once after the loop
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:99 efficiency: every key :normal feeds goes through HandleKey#call, whose follow runs the observers and ArrangeView per key, so :%normal on a large buffer pays them per key per line; fix: note it as a known cost or defer follow to the end of the :normal
  - quality advisory docs/compatibility.md:1 docs: the :p row gives its bang refusal as a bare E477 while its other errors and the :normal row give full text; fix: write E477: No allowed
  - quality advisory the removed findings file of vim-line-commands-c duplication: the fix round appends entries that repeat earlier ones in the same file (':undo, :redo, :earlier, :later inside :normal' repeats line 51, 'place_cursor's clamp now depends on the mode' repeats line 6), so groom folds the same finding twice; fix: merge each pair into one entry
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:69 keys that switch to another buffer and then enter insert mode (:normal bix) leave that buffer transaction open after :normal ends, since LeaveInsert skips its commit under normal_depth and the handler commits only the buffer it opened on, so the undo state closes late with the next key cursor; fix: after the loop, commit the open tra
  - quality advisory test/adapters_assembly.rb:126 the one-instance check of the key handler names only the controller, not NormalCommandHandler, which now holds HandleKey in a reader (CLAUDE.md: every holder checked to get the one instance); fix: add the handle_key of the :normal handler (commands.find( normal )) to that strangers list
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:51 E471 is checked after the range, so :9normal on a 5-line buffer answers E16 where Neovim (EX_NEEDARG) answers E471 first; fix: check command.args.empty? before lines_of, or name the order in docs/compatibility.md
  - quality advisory carat/use_cases/dispatcher.rb:75 transaction_edits is read for every dispatched key though only record uses it, on the hot path; fix: read it inside the if change branch and pass 0 otherwise
  - quality advisory carat/use_cases/ex/normal_command_handler.rb:11 the header comment has one line wrapped far past the file width (read literally with its trailing blanks (ExCommand#literal), as keys typed ...), as does carat/domain/editor_state.rb:16; fix: rewrap both paragraphs to the file width
  - quality advisory docs/architecture.md:200 docs currency: section 6 still names the Outcome output port as (ok and message), while Outcome now also carries printed, which GlobalCommand#visit reads; fix: name printed and Outcome.from_print in that sentence
  - quality advisory the removed findings file of vim-line-commands-c docs currency: the entries 'An undo ex command among the keys :normal feeds does not sync the undo first' (line 51) and ':undo, :redo, :earlier, :later inside :normal do not sync the open transaction' (line 56) describe what 3ad68de now fixes through UndoSyncing, so the findings file hands the backlog fixed items; fix: drop both entries
  - quality advisory test/editor_line_commands.rb:171 the two new undo-command rows sit between the comment naming the scenario A remap per line of a long range and its row, detaching that comment from the row it labels; fix: move the two rows and their comment above the remap comment at line 171
  - quality advisory test/editor_line_commands.rb:176 tests beside behavior: only :undo is tested among the undo ex commands that now sync under :normal, while docs/compatibility.md promises it for :redo, :earlier, and :later too; fix: add a row for :redo (or :earlier) among the keys :normal feeds
  - quality advisory carat/use_cases/ex/history_command_handler.rb:43 an :undo with a bad argument (E474) under :normal still closes and reopens the open transaction, splitting the keys into two undo states though nothing was undone, unlike Vim, which refuses before syncing; fix: check digits? before synced_walk, or sync only for a valid walk
  - Also: carat/use_cases/ex/line_command_handler.rb, carat/use_cases/ex/print_command_handler.rb, docs/compatibility.md, carat/use_cases/search/global_command.rb, carat/use_cases/handle_key.rb, carat/use_cases/ex/join_command_handler.rb, carat/adapters/editor_assembly.rb, test/adapters_assembly.rb, carat/use_cases/actions/history_handler.rb, CLAUDE.md, docs/spinel-notes.md, carat/domain/global_args.rb, test/domain_global.rb, carat.rb, carat/use_cases/dispatcher.rb, carat/domain/editor_state.rb, docs/architecture.md, test/editor_line_commands.rb, carat/use_cases/ex/history_command_handler.rb
  - Category: security
  - Added: 2026-11-18

  ### :normal commits the first buffer with another buffer's cursor (sprint-17 review quality)

  - Where: `carat/use_cases/ex/normal_command_handler.rb:71` at 522a0e1.
  - Why it matters: when the fed keys switch buffers (Ctrl-^), the original buffer's transaction commits with the other buffer's cursor as its after-cursor, unlike `GlobalCommand#run`, so undo puts the cursor at a position from another file; and keys that switch then enter insert mode (`:normal bix`) leave that buffer's transaction open past the command (`:69`).
  - Fix outline: commit with the position from before the loop when the buffer changed, and commit or close whatever transaction the keys left open, with rows for both. Queued in `normal-command-fixes`.
  - Category: editor
  - Added: 2026-11-18

  ### :normal leaves the caller's mode, depth, and command order wrong (vim-line-commands-c late findings)

  - Where: `carat/use_cases/ex/normal_command_handler.rb:104` (the Esc loop), `:59` (normal_depth), `:51` (E471), `carat/use_cases/ex/history_command_handler.rb:43`, at 522a0e1.
  - Why it matters: a plugin's `run_ex` of `:normal` from visual or insert mode ends the user's selection or insert session; a raise escaping the fed keys leaves normal_depth above 0, so every later key joins one transaction never closed; `:9normal` on 5 lines answers E16 where Neovim answers E471; `:undo x` (E474) under `:normal` still splits the undo state.
  - Fix outline: end only what the keys left unfinished, reset the depth where the key loop recovers, check the argument before the range, sync only for a valid walk; rows for each. Queued in `normal-command-fixes`.
  - Also: carat/use_cases/ex/history_command_handler.rb
  - Category: editor
  - Added: 2026-11-18

  ### The :normal E192 stop lives on the handler while its nesting lives in EditorState
  - Location: carat/use_cases/ex/normal_command_handler.rb:39
  - Why: the E192 stop is held as @stopping on the one handler instance while the nesting it pairs with is EditorState#normal_depth, so one nesting state lives in two homes and a behavior class gains mutable state.
  - Fix: pin a normal_stopped bool member beside normal_depth in EditorState and read and clear it there.
  - Category: editor
  - Added: 2026-11-20

## Task 2: The history ex commands' backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/ex/history_command_handler.rb.md (7 entries)
- Heading: ## :earlier and :later take no time or write count; ## The ex digit readers are four, and one is uncapped; ### History counts are unbounded and digits? is written four times; ### Not implemented is a success in one handler and a failure in another; ### Duplication (sprint-20 sweep quality, history_command_handler.rb:61); ### Consistency (sprint-20 sweep quality, history_command_handler.rb:74); ### duplication: the literal "E474: Invalid argument" is spelled here at carat/use_cases/ex/history_command_handler.rb:74 (sprint-26 sweep quality, note 26)
- Where: carat/use_cases/ex/history_command_handler.rb:1 to :92 (92 lines at planning, 2e10ebe), :12 (Carat), :13 (UseCases), :18 (HistoryCommandHandler), :41 (call), :61 (digits?), :70 (walk), :84 (travel); the entries cite :43 to :78 as of their writing; carat/use_cases/ex/tab_command_handler.rb (digits?, sweep three's task 4, docs/sprints/sprint.20261204T215001Z.md); carat/domain/messages.rb (E474); test/use_cases_ex.rb, test/editor_undo.rb
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, history counts capped, a test/use_cases_ex.rb row (make test-one T=test/use_cases_ex.rb) that fails before its fix; :earlier and :later given a time and a write count as Neovim does with a test/editor_undo.rb row, or, if too large for a sweep, recorded in docs/sprints/deferred.md; Not implemented reported one way across the handlers; E474 taken from Messages; digits? shared, closed citing sweep three's task 4 if fixed there; the duplicates closed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/ex/history_command_handler.rb.md (7):
  ## :earlier and :later take no time or write count

  - Where: `Carat::UseCases::HistoryCommandHandler#travel` in `carat/use_cases/ex/history_command_handler.rb`, which answers `Not implemented: :earlier 10s` for an argument ending in `s`, `m`, `h`, `d`, or `f`, and `Carat::Domain::UndoTree` in `carat/domain/undo_tree.rb`, which keeps each state's time and write number but no search over them.
  - Why it matters: Neovim's `:earlier 10m` and `:later 1f` move through the undo tree by time and by file writes, the quickest way back to the text of an earlier session of work; the `undo-and-registers` change implemented counts of changes only.
  - Fix outline: give `UndoTree` a `seq_at_time(time, older)` that returns the last state made at or before (or the first after) a time, and a `seq_at_save(n, older)` over the write numbers, both over the flat arrays the tree already keeps; have the handler convert `Ns`, `Nm`, `Nh`, and `Nd` to seconds from the clock port and call `Undo#to` with the state found, and `Nf` count writes as Neovim does (`:earlier 1f` goes to the last write, or before the first change when there is none); move the tests in `test/editor_undo.rb` from the "Not implemented" message to the states reached.
  - Also: carat/domain/undo_tree.rb, test/editor_undo.rb
  - Category: editor
  - Added: 2026-11-01

  ## The ex digit readers are four, and one is uncapped

  - Where: `carat/use_cases/ex/history_command_handler.rb:43` and :75 (`:undo N`, `:earlier N`, `:later N` feed `args.to_i` unbounded), beside `ExRange.line_number`, `RegisterCount`, and `BufferCommandHandler#number_in`/`digits?` (buffer_command_handler.rb:101). Periodic quality at bd86828.
  - Why it matters: a 20-digit count reaches the history walk, the overflow `number_in` exists to prevent.
  - Fix outline: one bounded digit reader for all four, with rows for a 20-digit `:undo` and `:earlier`. Queue item `editing-counts`.
  - Category: editor
  - Added: 2026-11-11

  ### History counts are unbounded and digits? is written four times

  - Location: carat/use_cases/ex/history_command_handler.rb:44 and :77; `digits?` at buffer_command_handler.rb:102, tab_command_handler.rb:102, history_command_handler.rb:67, carat/domain/json.rb:72. Sprint-6 sweep, quality. Queue item `ex-handlers-tidy`.
  - Why: `:undo N`, `:earlier N`, and `:later N` convert an unbounded run of digits while the buffer and tab handlers hold theirs to 9 bytes for Spinel's Integer.
  - Fix outline: one domain predicate with the 9-digit bound the three handlers share, with a test for a long count.
  - Also: carat/domain/json.rb
  - Category: editor
  - Added: 2026-11-15

  ### Not implemented is a success in one handler and a failure in another

  - Location: carat/use_cases/ex/history_command_handler.rb:78 against buffer_command_handler.rb:69 and :88. Sprint-6 sweep, quality advisory. Queue item `ex-handlers-tidy`.
  - Why: the same answer is shown with two outcomes.
  - Fix outline: one form for every unimplemented argument.
  - Category: editor
  - Added: 2026-11-15

  ### Duplication (sprint-20 sweep quality, history_command_handler.rb:61)

  - Location: `carat/use_cases/ex/history_command_handler.rb:61`
  - Why: duplication: digits? is defined again privately in buffer_command_handler.rb:102 and tab_command_handler.rb:102, and this public class method is used only in its own file
  - Fix: one shared helper (a protected ExHandler method or an ex concern) and remove the three copies
  - Category: editor
  - Added: 2026-11-19

  ### Consistency (sprint-20 sweep quality, history_command_handler.rb:74)

  - Location: `carat/use_cases/ex/history_command_handler.rb:74`
  - Why: consistency: the literal E474 message sits beside Domain::Messages.invalid_argument at :88 and repeats messages_command_handler.rb:27
  - Fix: add one E474 message to Domain::Messages and use it in both handlers
  - Category: editor
  - Added: 2026-11-19

  ### duplication: the literal "E474: Invalid argument" is spelled here at carat/use_cases/ex/history_command_handler.rb:74 (sprint-26 sweep quality, note 26)

  - Location: carat/use_cases/ex/history_command_handler.rb:74
  - Why: duplication: the literal "E474: Invalid argument" is spelled here and in carat/use_cases/ex/messages_command_handler.rb:27 (with an argument three times in set_command_handler.rb) while Domain::Messages holds the shared messages
  - Fix: a Messages::E474 constant and an invalid_value(text) helper used by all
  - Also: carat/use_cases/ex/messages_command_handler.rb
  - Category: editor
  - Added: 2026-11-22

## Task 3: ShowHover's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/docs/show_hover.rb.md (7 entries); docs/queue-backlog.md Pool item 11, `drivers-lsp-lows-b` (its heading "### ShowHover repeats the definition float's placement", in this file; the line narrowed)
- Heading: ## The documentation floats copy the widest-row loop; ## The hover-docs spec and the code place the float differently; ## The hover placement counts rows with bare numbers; ## The hover float above the cursor and a refused pin have no test; ### ShowHover repeats the definition float's placement; ### ShowHover repeats the definition float's placement (sprint-16 sweep quality); ### Duplication (sprint-20 sweep quality, show_hover.rb:76)
- Where: carat/use_cases/docs/show_hover.rb:1 to :101 (101 lines at planning, 2e10ebe), :15 (Carat), :16 (UseCases), :27 (ShowHover), :48 (call), :75 (open); the entries cite :72 to :84 as of their writing; carat/use_cases/definitions/open_definition_float.rb (the placement it repeats); the reading-view look sprint (docs/sprints/sprint.20261204T152748Z.md) also names it; test/adapters_hover.rb
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the placement shared with the definition float (three headings) and the widest-row loop shared, the others closed as duplicates, the float's position unchanged; the hover float above the cursor and a refused pin each given a test/adapters_hover.rb row (make test-one T=test/adapters_hover.rb); the row counts named; the spec and the code agreeing on the placement, a row that fails before its fix, and a change that moves the float recorded in docs/sprints/deferred.md for after Glass warm round 2; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/docs/show_hover.rb.md (7):
  ## The documentation floats copy the widest-row loop

  - Where: `carat/use_cases/docs/show_hover.rb` line 84 at 78078ad, a copy of `carat/use_cases/completion/show_completion_docs.rb` line 98 and of `carat/domain/operators.rb` line 139. Quality advisory in `quick-docs`.
  - Why it matters: the float width is computed three ways, so a fix for wide or combining characters lands in one float only.
  - Fix outline: a `DisplayWidth.widest(rows)` helper used by both floats and the operator, with the hover and completion-docs rows unchanged.
  - Also: carat/use_cases/completion/show_completion_docs.rb, carat/domain/operators.rb
  - Category: ide
  - Added: 2026-11-07

  ## The hover-docs spec and the code place the float differently

  - Where: the placement in `carat/use_cases/docs/show_hover.rb` line 76 at 78078ad, and the placement requirement of `openspec/specs/hover-docs/spec.md`. Quality advisory in `quick-docs`.
  - Why it matters: the code puts the float above when below lacks the rows and above has more, while the spec says above only when only above has the room; the spec no longer tells a reader what the editor does.
  - Fix outline: align the spec wording with the code through a proposal, with a row for each placement.
  - Also: openspec/specs/hover-docs/spec.md
  - Category: ide
  - Added: 2026-11-07

  ## The hover placement counts rows with bare numbers

  - Where: `below = state.screen_rows - 4 - screen_row` and `above = screen_row - 2` in `ShowHover#open`, `carat/use_cases/docs/show_hover.rb` line 72 at 41297d6. Quality advisory in `quick-docs`.
  - Why it matters: the 4 and the 2 are the float's two border rows and the status and command lines, which a reader has to reconstruct, and a change to the bars or the border would miss them.
  - Fix outline: name them (a `BORDER` of 2 and the rows the bars take) in private constants, or say so in a comment.
  - Category: ide
  - Added: 2026-11-07

  ## The hover float above the cursor and a refused pin have no test

  - Where: `ShowHover#open`'s `up` branch in `carat/use_cases/docs/show_hover.rb` and `PinHover` in `carat/use_cases/docs/pin_hover.rb`; the tests are `test/adapters_hover.rb` line 176 at 41297d6. Quality advisory in `quick-docs`; the crash with a hover in flight is the entry Hover paths in the spec or the code have no test.
  - Why it matters: the float placed above the cursor and a split refused for lack of room, which must keep the float, can regress without a test failing.
  - Fix outline: add a case with the cursor on the last screen rows and one pressing the pin key in a window too small to split.
  - Also: carat/use_cases/docs/pin_hover.rb, test/adapters_hover.rb
  - Category: ide
  - Added: 2026-11-07

  ### ShowHover repeats the definition float's placement

  - Location: carat/use_cases/docs/show_hover.rb:74, carat/use_cases/definitions/open_definition_float.rb:29 (sprint-8 sweep, quality, found twice); queued in `hover-tidy`.
  - Why: the below-or-above room, height clamp, width loop, and bordered FloatSpec are copied line for line.
  - Fix: one cursor-float use case taking the built buffer, both callers using it.
  - Also: carat/use_cases/definitions/open_definition_float.rb
  - Category: ide
  - Added: 2026-11-16

  ### ShowHover repeats the definition float's placement (sprint-16 sweep quality)

  - Location: carat/use_cases/docs/show_hover.rb:75, OpenDefinitionFloat#call.
  - Why: the below, above, height clamp, and widest-row placement is copied almost line for line.
  - Fix outline: open through OpenDefinitionFloat or a shared placement helper with a row cap. Pool item `lsp-tidy`.
  - Category: ide
  - Added: 2026-11-18

  ### Duplication (sprint-20 sweep quality, show_hover.rb:76)

  - Location: `carat/use_cases/docs/show_hover.rb:76`
  - Why: duplication: the cursor-float placement (screen row, room below and above, up when below lacks rows, height clamp, FloatSpec row -(height+2) or 1) is copied line for line in carat/use_cases/definitions/open_definition_float.rb:32
  - Fix: let ShowHover open its float through the one placement (OpenDefinitionFloat renamed OpenCursorFloat, or a Domain::FloatWindow helper returning the spec) and drop the copy
  - Also: carat/use_cases/definitions/open_definition_float.rb
  - Category: ide
  - Added: 2026-11-19

## Task 4: The tab list's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/tab_list.rb.md (7 entries)
- Heading: ## Five methods walk every window of every tab page; ## A buffer shown only in a float counts as hidden; ## A hidden slot's window keeps its cursor past a shrunk buffer; ## tab-keys quality advisory at carat/domain/tab_list.rb:213; ### clamp_cursors skips a hidden slot's kept window; ### A hidden slot's window comes back with its cursor past the last line (sprint-18 sweep quality); ### clamp_cursors walks the layout leaves and the floats but at carat/domain/tab_list.rb:275 (sprint-30 sweep quality, note 22)
- Where: carat/domain/tab_list.rb:1 to :331 (331 lines at planning, 2e10ebe), :4 (Carat), :5 (Domain), :14 (TabList), :36 (tab), :41 (window), :106 (visit), :168 (shown?), :209 (windows_showing), :228 (focus_buffer), :251 (modified_in_windows), :275 (clamp_cursors), :301 (clamp_if_shown), :307 (modified_in_page); the entries cite :140 to :275 as of their writing; carat/domain/layout.rb and carat/domain/float_layer.rb (the walks); test/domain_tab_list.rb, test/editor_tabs.rb
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a buffer shown only in a float counted as shown, and a hidden slot's window clamped to a shrunk buffer (three headings fixed once), each a test/domain_tab_list.rb row (make test-one T=test/domain_tab_list.rb) that fails before its fix; the five walks over every window shared once; the tab-keys advisory re-pointed and fixed; the duplicates closed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/tab_list.rb.md (7):
  ## Five methods walk every window of every tab page

  - Where: `shown?` (line 128 at 68eb750), `windows_showing` (line 145), `focus_buffer` (line 164), and the private `modified_in_page` (line 229) in `carat/domain/tab_list.rb`, and `BufferList#close_windows_of` in `carat/domain/buffer_list.rb` (line 308). Periodic quality advisory at 68eb750.
  - Why it matters: a change to how windows are enumerated has to land five times.
  - Fix outline: answer each question through one walk, for example `shown?` from `windows_showing`, with the `test/` rows unchanged. Queued as `buffer-list-structure` in `docs/queue.md`.
  - Also: carat/domain/buffer_list.rb
  - Category: editor
  - Added: 2026-11-05

  ## A buffer shown only in a float counts as hidden

  - Where: `shown?`, `windows_showing`, and `modified_in_windows` in `carat/domain/tab_list.rb` line 140 at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: they walk only the layout's windows, so after `:e` in a float a file buffer shown only there counts as hidden, which changes what `:q`, `:bd`, and the modified checks answer.
  - Fix outline: include each page's float windows in the three walks, or refuse `:e` and `:b` in a float, with a test row either way.
  - Category: editor
  - Added: 2026-11-07

  ## A hidden slot's window keeps its cursor past a shrunk buffer

  - Where: `clamp_cursors` in `carat/domain/tab_list.rb` line 225 at 847851d; reached by `set_scratch_lines` and the explorer's follow while its sidebar is hidden, shown again by `ToggleSlot` or `OpenSideWindow`. Periodic quality at 847851d (the review's one blocking finding, as read by the planner). Queue item `slots-tidy`.
  - Why it matters: the window shows again with its cursor and top past the buffer's end, against the invariant area 8's Flow promises.
  - Fix outline: clamp the windows kept by hidden slots too, with an `editor_slots` row shrinking a hidden explorer and toggling it back.
  - Category: editor
  - Added: 2026-11-09

  ## tab-keys quality advisory at carat/domain/tab_list.rb:213

  - Why: test gap: focus_buffer now records a visit (the :q and :qa refusal moving to another tab page), but no test shows g<Tab> going back after it.
  - Fix: add an editor_tabs row such as :tabe b.txt<CR>x<C-PageDown>:qa<CR>g<Tab> checking the tab page returned to.
  - Category: editor
  - Added: 2026-11-12

  ### clamp_cursors skips a hidden slot's kept window
  - Location: carat/domain/tab_list.rb:252
  - Why: a plugin view buffer shortened while its slot is hidden keeps a cursor past its last line until shown again. Folded into core-correctness-b.
  - Fix: also walk each page's kept slot windows, with a case in test/editor_slots.rb.
  - Also: test/editor_slots.rb
  - Category: editor
  - Added: 2026-11-17

  ### A hidden slot's window comes back with its cursor past the last line (sprint-18 sweep quality)
  - Location: `carat/domain/tab_list.rb:252`; `carat/use_cases/windows/toggle_slot.rb:45`, `open_side_window.rb:36`.
  - Why it matters: `clamp_cursors` skips windows kept in hidden slots, so a plugin view whose buffer shrank while hidden returns past its end.
  - Fix outline: clamp kept slot windows too, or on show, with a `test/editor_slots.rb` row.
  - Also: carat/use_cases/windows/toggle_slot.rb, test/editor_slots.rb
  - Category: editor
  - Added: 2026-11-18

  ### clamp_cursors walks the layout leaves and the floats but at carat/domain/tab_list.rb:275 (sprint-30 sweep quality, note 22)

  - Location: carat/domain/tab_list.rb:275
  - Why: clamp_cursors walks the layout leaves and the floats but not the kept (hidden) slot windows, which shown? (line 178) counts as showing the buffer, so a view buffer rewritten while its sidebar is hidden keeps a cursor past its end until ToggleSlot shows it again
  - Fix: also clamp_if_shown each kept slot view_window, with a test
  - Category: editor
  - Added: 2026-11-23

## Task 5: The operators' backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/operators.rb.md (7 entries)
- Heading: ## Visual r over an illegal byte has no test row; ## Seven more methods are public with no outside caller; ## Requires out of step with the constants a file names; ### The tabstop fallback is re-spelled beside Options#tab_width; ### Operators repeats the indent step fallback; ### The shift width is written twice at carat/domain/operators.rb:172 (sprint-28 sweep quality, note 26); ### ascii_recase, indent_width (340), make_indent (353), recase_row (254), unindent (199) at carat/domain/operators.rb:308 (sprint-30 sweep quality, note 31)
- Where: carat/domain/operators.rb:1 to :359 (359 lines at planning, 2e10ebe), :8 (Carat), :9 (Domain), :14 (Operators), :171 (shift_block), :199 (unindent), :254 (recase_row), :308 (ascii_recase), :319 (shift), :340 (indent_width), :353 (make_indent); the entries cite :6 to :308 as of their writing; carat/domain/options.rb (the tab width and shift width); carat/use_cases/dispatcher.rb (sweep three's task 9, docs/sprints/sprint.20261204T215001Z.md, the tab width sites); test/editor_case_operators.rb, test/editor_operators.rb
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, visual r over an illegal byte given a test/editor_operators.rb row (make test-one T=test/editor_operators.rb), fixed if it fails; the seven public methods with no outside caller made private, with a test/lint.rb row; the shift width and tabstop fallbacks written once (four headings), closed citing sweep three's task 9 if fixed there; the requires matched to the constants each file names; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/operators.rb.md (7):
  ## Visual r over an illegal byte has no test row

  - Where: the `:replace` branch of `ascii_recase` in `carat/domain/operators.rb` (line 243, `char * text.length` over text that is not UTF-8), while `~`, `U`, and `u` have rows in `test/editor_registers.rb` (lines 49 to 51). Advisory of the periodic quality review at 6ea61b1.
  - Why it matters: an untested branch on hostile text is where the next crash on an illegal byte would hide.
  - Fix outline: add a `v$r` row over a line with an illegal byte.
  - Also: test/editor_registers.rb
  - Category: editor
  - Added: 2026-11-03

  ## Seven more methods are public with no outside caller

  - Where: `Operators.ascii_recase` and `indent_width` (`carat/domain/operators.rb` lines 239 and 271), `Registers#unnamed?` (`carat/domain/registers.rb` line 65), `Buffer#layer_at` (`carat/domain/buffer.rb` line 232), `UndoTree#transaction_at`, `parent_of`, `head_of` (`carat/domain/undo_tree.rb` lines 99, 105, 111), at 31919d9. Periodic quality. Queue item: backlog items, needless public methods. Raised again at ce6abdb (periodic quality): `UndoTree#parent_of` and `transaction_at` have no production caller, queue item `editing-counts`.
  - Why it matters: needless public surface, called only by tests.
  - Fix outline: make them private and test them through their public callers.
  - Also: carat/domain/registers.rb, carat/domain/buffer.rb, carat/domain/undo_tree.rb
  - Category: editor
  - Added: 2026-11-09

  ## Requires out of step with the constants a file names

  - Where: `carat/domain/operators.rb` line 6 (requires `selection`, unused; `registers` where it uses `RegisterEntry`); `last_change.rb`, `reselect_visual.rb`, `toggle_slot.rb`, `completion_handler.rb`, `show_completion.rb` (unused requires); `carat/domain/layout.rb`, `window.rb`, `slot.rb`, `tab_page.rb`, `layout_node.rb` (build constants they never require). Periodic quality at e49f63d.
  - Why it matters: they compile only by the load order of `carat.rb`.
  - Fix outline: require what each file names and drop the rest, `make diagnose` confirming. Queue item: Backlog batches.
  - Also: carat/domain/layout.rb, carat.rb
  - Category: editor
  - Added: 2026-11-10

  ### The tabstop fallback is re-spelled beside Options#tab_width

  - Location: dispatcher.rb:112, leave_insert.rb:69, repeat_last.rb:104, visual/extend_visual.rb:54, arrange_view.rb:43, insert_tab.rb:22 under carat/use_cases/, and carat/domain/operators.rb:172, 251, 272 (sprint-4 sweep, quality advisory).
  - Why: `tabstop > 0 ? tabstop : 8` repeats Options#tab_width (options.rb:130), and Options already refuses a tabstop below 1, so the fallback is dead.
  - Fix: call options.tab_width, and one shift width helper for the operators.
  - Category: editor
  - Added: 2026-11-14

  ### Operators repeats the indent step fallback

  - Location: carat/domain/operators.rb:172, :251, :272 (sweep, quality).
  - Why: shift_block and shift repeat the shiftwidth-else-tabstop-else-8 step and indent_width the tab fallback.
  - Fix outline: one private step_width(shiftwidth, tabstop), or an Options reader passed in.
  - Category: editor
  - Added: 2026-11-17

  ### The shift width is written twice at carat/domain/operators.rb:172 (sprint-28 sweep quality, note 26)

  - Location: carat/domain/operators.rb:172, :320, :337
  - Why: the shiftwidth fallback is in shift_block and shift; indent_width recomputes DisplayWidth.column.
  - Fix: one private shift_width helper and DisplayWidth.column(indent, indent.length, tabstop).
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### duplication: the shiftwidth fallback shiftwidth > 0 ? shiftwidth at carat/domain/operators.rb:172 (sprint-26 sweep quality, note 24)
  - Location: carat/domain/operators.rb:172
  - Why: duplication: the shiftwidth fallback shiftwidth > 0 ? shiftwidth : (tabstop > 0 ? tabstop : 8) is spelled in shift_block and again in shift (320), and indent_width (341) repeats the tab fallback
  - Fix: one private Operators.step_width(shiftwidth, tabstop) and the tab fallback taken from callers passing Options#tab_width

  ### ascii_recase, indent_width (340), make_indent (353), recase_row (254), unindent (199) at carat/domain/operators.rb:308 (sprint-30 sweep quality, note 31)

  - Location: carat/domain/operators.rb:308
  - Why: ascii_recase, indent_width (340), make_indent (353), recase_row (254), unindent (199), ExGrammar.range_end, address_char?, letter? (ex_grammar.rb:36-59), RegisterCount.writable? (register_count.rb:79), Registers#numbered_at (registers.rb:70), UndoTree#note_line (undo_tree.rb:328), and Window#scroll_folded are public but called only inside their own file
  - Fix: make them private (private_class_method for the module functions) and drop them from the method lists of docs/codebase-map.md areas 7, 9, 11, and 12
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-23

## Task 6: Quit's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/files/quit.rb.md (6 entries)
- Heading: ## Quit copies the close-other-windows loop; ## Quit walks the leaves to count file windows; ### Two definitions of a side window coexist after tab-close-c; ### Quit walks the layout for a question BufferList answers (sprint-16 sweep quality); ### Duplication (sprint-20 sweep quality, quit.rb:87); ### beside_side_windows? re-walks the leaves for the rule BufferList#lone_file_window? and at carat/use_cases/files/quit.rb:87 (sprint-30 sweep quality, note 29)
- Where: carat/use_cases/files/quit.rb:1 to :117 (117 lines at planning, 2e10ebe), :7 (Carat), :8 (UseCases), :29 (Quit), :40 (call), :87 (beside_side_windows?), :103 (close_page); the entries cite :66 to :87 as of their writing; carat/domain/buffer_list.rb (lone_file_window?, the first sweep's task 9); carat/use_cases/windows/close_other_windows.rb (the loop it copies); test/use_cases_ex.rb, test/editor_buffers.rb
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the side-window rule asked of BufferList once (four headings) and the close-other-windows loop shared, with test/editor_buffers.rb rows (make test-one T=test/editor_buffers.rb) pinning the quit behavior before the change, and a row that fails before any behavior fix (the two side-window definitions after tab-close-c); the duplicates closed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/files/quit.rb.md (6):
  ## Quit copies the close-other-windows loop

  - Where: `carat/use_cases/files/quit.rb` line 82 (close_page) against `carat/use_cases/windows/close_other_windows.rb` line 27, at c1b3a12 (periodic quality). Queued in `buffer-list-tidy`.
  - Why it matters: two copies of closing every window of a tab page but one.
  - Fix outline: one BufferList method both call.
  - Also: carat/use_cases/windows/close_other_windows.rb
  - Category: editor
  - Added: 2026-11-09

  ## Quit walks the leaves to count file windows

  - Where: `beside_side_windows?` in `carat/use_cases/files/quit.rb` line 66, at 7711421. Periodic quality. Queue item `top-rows`.
  - Why it matters: it repeats `TabPage#file_window_count`.
  - Fix outline: call `file_window_count`.
  - Category: editor
  - Added: 2026-11-09

  ### Two definitions of a side window coexist after tab-close-c
  - Location: carat/use_cases/files/quit.rb:87
  - Why: TabPage#side_window? (a shown slot's window, the one place per the design) now sits beside Quit#beside_side_windows?, TabPage#editing_leaf, and file_window_count, which treat any scratch-buffer window as a side window, so :q counts a reading view or a pinned documentation split as a side window while buffer switches do not.
  - Fix: route Quit#beside_side_windows? through TabPage#side_window?, or name the scratch-based notion apart (file window versus side window) in code and docs.
  - Category: editor
  - Added: 2026-11-17

  ### Quit walks the layout for a question BufferList answers (sprint-16 sweep quality)

  - Location: carat/use_cases/files/quit.rb:87 (beside_side_windows?), BufferList#lone_file_window? at buffer_list.rb:475.
  - Why: a private walk duplicates the predicate DeleteBuffer uses.
  - Fix outline: use !state.buffer.scratch? && @buffers.lone_file_window?(state.tab) and delete the walk.
  - Category: editor
  - Added: 2026-11-18

  ### Duplication (sprint-20 sweep quality, quit.rb:87)

  - Location: `carat/use_cases/files/quit.rb:87`
  - Why: duplication: beside_side_windows? restates BufferList#lone_file_window? (carat/domain/buffer_list.rb:491) plus a scratch check, and lone_file_window? reads only the TabPage it is given
  - Fix: move it to TabPage#lone_file_window? and use it from Quit (with !state.buffer.scratch?), DeleteBuffer, and BufferList#close_windows_of
  - Also: carat/domain/buffer_list.rb
  - Category: editor
  - Added: 2026-11-19

  ### beside_side_windows? re-walks the leaves for the rule BufferList#lone_file_window? and at carat/use_cases/files/quit.rb:87 (sprint-30 sweep quality, note 29)

  - Location: carat/use_cases/files/quit.rb:87
  - Why: beside_side_windows? re-walks the leaves for the rule BufferList#lone_file_window? and TabPage#file_window_count already state (one non-scratch window among several leaves)
  - Fix: return !state.buffer.scratch? && @buffers.lone_file_window?(state.tab) and delete the loop
  - Category: editor
  - Added: 2026-11-23

## Task 7: OpenFile's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/files/open_file.rb.md (6 entries)
- Heading: ## :e! on the current buffer moves the cursor to the top; ## Two comments left unwrapped by the definitions change; ## The read-only marker shows only on the first gd; ## A path written two ways opens a second buffer of one file; ### Reloading the current buffer resets the cursor; ### The :e and :w messages still print a newline in a file name as a line break
- Where: carat/use_cases/files/open_file.rb:1 to :102 (102 lines at planning, 2e10ebe), :8 (Carat), :9 (UseCases), :32 (OpenFile), :45 (call); the entries cite :20 to :62 as of their writing; carat/domain/buffer_list.rb; the reading-view navigation sprint and the first sweep also name open_file.rb; the read-only marker shows through carat/adapters/status_bar.rb, held for Glass warm round 2; test/use_cases_ex.rb, test/editor_buffers.rb, test/adapters_definitions.rb
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, each a row (make test-one T=test/use_cases_ex.rb) that fails before its fix: :e! on the current buffer keeping the cursor (two headings fixed once), a path written two ways opening the one buffer, the read-only marker set on every gd, a newline in a file name escaped in the :e and :w messages; a marker fix needing carat/adapters/status_bar.rb before Glass warm round 2 merges recorded in docs/sprints/deferred.md; the comment wraps fixed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/files/open_file.rb.md (6):
  ## :e! on the current buffer moves the cursor to the top

  - Where: `carat/use_cases/files/open_file.rb` line 62, at b76b722. Periodic quality. Queue item `file-access-tidy`.
  - Why it matters: `Window#show` puts the cursor at 1,1 and the scroll at the top, where Vim keeps the cursor line when it edits the same file again; no test checks it and `docs/compatibility.md` lists no difference.
  - Fix outline: keep the cursor, clamped by the reload, when the listed buffer is the current one, with an `editor_cmdline` row, or document the difference.
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-09

  ## Two comments left unwrapped by the definitions change

  - Where: `carat/use_cases/files/open_file.rb` line 20 (127 columns) and `carat/use_cases/handle_key.rb` line 63 at fafe59c. Quality advisories in `definitions`.
  - Why it matters: the rest of each comment wraps near 72 columns, so the lines read as broken.
  - Fix outline: rewrap both paragraphs at the file's width.
  - Also: carat/use_cases/handle_key.rb
  - Category: editor
  - Added: 2026-11-10

  ## The read-only marker shows only on the first gd

  - Where: `carat/use_cases/files/open_file.rb:40` and `:62` against `carat/use_cases/definitions/visit_target.rb:98` and `:109`; `docs/compatibility.md:264` and `:317` omit E382 and E45 for `:w`, `:wq`, `:x`, `:wa`.
  - Why it matters: `:e` and `:e!` of a read-only buffer drop Vim's `[readonly]`; the write refusals differ from Vim unsaid.
  - Fix outline: append the marker in both messages with rows in `adapters_definitions`; add E382 and E45 to the rows and one sentence to the differences. Queue item `definitions-tidy`.
  - Also: carat/use_cases/definitions/visit_target.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-10

  ## A path written two ways opens a second buffer of one file

  - Where: `carat/use_cases/files/open_file.rb:39` (`BufferList#for_path` by the literal path, `BufferList#add` dedupes by identity), against `VisitTarget#listed_for`, `WindowRequests#same_path?`, and `DeletePath`, which compare normalized absolute paths. Periodic quality blocking at bd86828.
  - Why it matters: `:e ./a.txt` or `:e` of the absolute path beside a listed `a.txt` makes a second writable buffer of one file, where Neovim reuses one; `:wa` then writes one over the other.
  - Fix outline: one lookup rule for every caller, with editor rows for `:e ./a.txt` and the absolute path. Queue item `periodic-blockers-b`.
  - Category: editor
  - Added: 2026-11-11

  ### Reloading the current buffer resets the cursor

  - Location: carat/use_cases/files/open_file.rb:62, the class comment at :20. Sprint-6 sweep, quality. Queue item `file-access-tidy`.
  - Why: `:e` and `:e!` on the current buffer call `window.show`, putting the cursor at the top and forgetting the last selection, though the comment says the cursors are kept and Vim keeps the cursor line.
  - Fix outline: skip show for the current buffer and clamp the cursor, or state the reset in the spec; rewrap the comment.
  - Category: editor
  - Added: 2026-11-15

  ### The :e and :w messages still print a newline in a file name as a line break
  - Location: carat/use_cases/files/open_file.rb:42, :63, :64; carat/use_cases/files/save_file.rb:56
  - Why: these messages still put a raw path in quotes, so a file name holding a newline forges message lines the way `:ls` and E162 did before windows-buffers-tidy; no entry tracked them once the proposal left them out of scope.
  - Fix: pass the path through Domain::ControlText.caret in those messages, with an editor test of a newline name for each.
  - Also: carat/use_cases/files/save_file.rb
  - Category: editor
  - Added: 2026-11-17

## Task 8: ArrangeView's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/arrange_view.rb.md (6 entries)
- Heading: ## The view reserves its top rows twice; ### The cursor's screen row is spelled in eight places; ### Cursor display column inside a closed fold drifts from the drawn one; ### Visual modes do not take in closed folds; ### Replace mode cannot be entered, so its fold opening has no test; ### Replace mode opening closed folds has no test row
- Where: carat/use_cases/arrange_view.rb:1 to :171 (171 lines at planning, 2e10ebe), :9 (Carat), :10 (UseCases), :34 (ArrangeView), :45 (call), :83 (reserve_headers), :105 (reserve_winbars), :160 (scroll); the entries cite :46 to :138 as of their writing; carat/domain/folds.rb; test/use_cases_arrange_view.rb
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, each a test/use_cases_arrange_view.rb row (make test-one T=test/use_cases_arrange_view.rb) that fails before its fix: the cursor's display column in a closed fold equal to the drawn one, visual modes taking in closed folds, replace mode opening closed folds (two headings fixed once); the top rows reserved once and the cursor's screen row spelled once (eight places), the view unchanged; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/arrange_view.rb.md (6):
  ## The view reserves its top rows twice

  - Where: `carat/use_cases/arrange_view.rb:46` and 63 (`reserve_headers`, `reserve_winbars`). Periodic quality at ce6abdb; queue item `bars-tidy`.
  - Why it matters: one give-the-first-row step written twice.
  - Fix outline: one `Window` method both call.
  - Category: editor
  - Added: 2026-11-10

  ### The cursor's screen row is spelled in eight places

  - Location: carat/use_cases/arrange_view.rb:108, :109, show_completion_docs.rb:92, :106, open_completion_popup.rb:75, carat/domain/layout.rb:247, show_signature.rb:66, show_hover.rb:77, open_definition_float.rb:32, frame_presenter.rb:735 (sweep, quality).
  - Why: window.row + cursor.row - window.top is written out eight times, the column twice.
  - Fix outline: Window#cursor_screen_row and a cursor_screen_col reader used by every site.
  - Also: carat/domain/layout.rb
  - Category: editor
  - Added: 2026-11-17

  ### Cursor display column inside a closed fold drifts from the drawn one
  - Location: carat/use_cases/arrange_view.rb:107
  - Why: correctness; ArrangeView takes the cursor's display column from the line's column even inside a closed fold, while FramePresenter (carat/adapters/frame_presenter.rb:734) uses window.left there, so the scroll and the drawn cursor can disagree.
  - Fix: one Window or presenter helper for the cursor's shown column, used by both.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-17

  ### Visual modes do not take in closed folds
  - Location: carat/use_cases/arrange_view.rb:138
  - Why: correctness; as Neovim's foldAdjustVisual does not happen here, Vd on a closed fold over rows 0 and 1 deletes only row 0 and leaves a one-line fold, and carat/adapters/frame_presenter.rb:829 marks no selection on a fold row, while docs/compatibility.md says a linewise operator starting on a fold acts on all its lines.
  - Fix: in a visual mode extend the anchor and cursor rows to the fold edges (first_row of the upper, last_row of the lower), paint the selection on the fold row, and add editor_folds rows such as zfjVd.
  - Also: carat/adapters/frame_presenter.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-17

  ### Replace mode cannot be entered, so its fold opening has no test
  - Location: carat/use_cases/arrange_view.rb (typing), carat/domain/mode.rb REPLACE
  - Why: no key or handler enters Mode::REPLACE (R is unbound), so the replace branch that opens closed folds cannot be proved by a table row; the quality advisory asked for zfjRX<Esc>.
  - Fix: when R is implemented, add the row zfjRX<Esc> expecting [[0, 1, false]] and the lines X b c d e.
  - Also: carat/domain/mode.rb
  - Category: editor
  - Added: 2026-11-19

  ### Replace mode opening closed folds has no test row
  - Location: carat/use_cases/arrange_view.rb:58
  - Why: replace mode now opens the closed folds holding the cursor, but only insert mode has a test row; R is unbound in normal mode and Mode::REPLACE cannot be entered, so it cannot be tested yet (quality advisory, tests beside behavior).
  - Fix: add the table row `zfjRX<Esc>` expecting [[0, 1, false]] and the lines `X b c d e` once R is implemented.
  - Category: editor
  - Added: 2026-11-19

## Task 9: EditorState's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/editor_state.rb.md (6 entries); docs/queue-backlog.md Pool item 5, `comment-wrap-tidy` (its batch 3 EditorState comment and end_visual parts, in this file; the line narrowed); feature Pool item 6's `search-count`, the owner of a part of "### Nothing produces a warning or information level, a -- More -- pager, or a match count", stays as it is
- Heading: ## EditorState's class comment is wrapped unevenly; ### end_visual rewrites clamp_col; ### Nothing produces a warning or information level, a -- More -- pager, or a match count; ### carat/domain/editor_state.rb:124: duplication: end_visual re-implements clamp_col (:100) with max_col and a (sprint-22 sweep quality); ### A direct write of the command line text keeps the old cursor count; ### the class comment lines 13 and 16 run far at carat/domain/editor_state.rb:13 (sprint-26 sweep quality, note 8)
- Where: carat/domain/editor_state.rb:1 to :191 (191 lines at planning, 2e10ebe), :8 (Carat), :9 (Domain), :21 (EditorState), :57 (replace_cmdline), :67 (cmdline_position), :105 (cursor), :119 (max_col), :128 (clamp_col), :148 (end_visual), :164 (show); the entries cite :13 to :153 as of their writing; carat/adapters/frame_presenter.rb (paint_message_text), held for Glass warm round 2; carat/use_cases/operate.rb and carat/use_cases/repeat_last.rb (the clamp copies, sweep two's task 2, docs/sprints/sprint.20261204T215000Z.md); test/editor_messages.rb, test/editor_cmdline.rb
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, end_visual calling clamp_col (two headings fixed once); a direct write of the command line text resetting its cursor count, a test/editor_cmdline.rb row (make test-one T=test/editor_cmdline.rb) that fails before its fix; the class comment wrapped (two headings); the message levels, the -- More -- pager, and the match count, a change to the look painted by frame_presenter.rb, recorded in docs/sprints/deferred.md for after Glass warm round 2, its match count left to `search-count`; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/editor_state.rb.md (6):
  ## EditorState's class comment is wrapped unevenly

  - Where: `carat/domain/editor_state.rb` line 13 (101 columns, lines 14 to 16 short and long in turn). Periodic quality at 186ddfb, blocking, queued in `periodic-blockers-b`.
  - Why it matters: the layer's comments wrap at 72 columns.
  - Fix outline: rewrap the class comment.
  - Category: editor
  - Added: 2026-11-10

  ### end_visual rewrites clamp_col

  - Location: carat/domain/editor_state.rb:122, :97, comment lines 13 and 15 (sweep, quality).
  - Why: end_visual writes clamp_col out again, and two comment lines pass the wrap.
  - Fix outline: c.col = clamp_col(c.row, c.col) and rewrap.
  - Category: editor
  - Added: 2026-11-17

  ### Nothing produces a warning or information level, a -- More -- pager, or a match count
  - Location: carat/domain/editor_state.rb, `show` (one bool, `message_error`); carat/adapters/frame_presenter.rb, `paint_message_text`
  - Why: the Facet message styling names a yellow warning icon, a bold blue `-- More --`, and a dim match count; message-styling themes `WarningMsg` and `MoreMsg` but no code paints them, and every non-error message is drawn as information.
  - Fix: give `EditorState#show` a level (error, warning, information) with a producer for the warning icon, add a pager that draws `-- More --` in `MoreMsg` for a listing taller than the screen, and paint the `search-count` text in `MsgDim` at the right edge of the row.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-20

  ### carat/domain/editor_state.rb:124: duplication: end_visual re-implements clamp_col (:100) with max_col and a (sprint-22 sweep quality)

  - Location: `carat/domain/editor_state.rb:124`
  - Why: duplication: end_visual re-implements clamp_col (:100) with max_col and a comparison
  - Fix: c.col = clamp_col(c.row, c.col)
  - Category: editor
  - Added: 2026-11-20

  ### A direct write of the command line text keeps the old cursor count
  - Location: carat/domain/editor_state.rb (`cmdline_after`, `replace_cmdline`)
  - Why: the cursor is the count of characters after it, so a text assigned with `state.cmdline =` after a cursor move keeps that count and the cursor lands inside the new text; every shipped writer uses `replace_cmdline`, but nothing forbids a later one
  - Fix: have test/lint.rb refuse `.cmdline =` outside `carat/domain/editor_state.rb`, or make the writer reset the count
  - Also: test/lint.rb
  - Category: editor
  - Added: 2026-11-21

  ### the class comment lines 13 and 16 run far at carat/domain/editor_state.rb:13 (sprint-26 sweep quality, note 8)

  - Location: carat/domain/editor_state.rb:13
  - Why: the class comment lines 13 and 16 run far past the wrap of the rest, end_visual (editor_state.rb:153) repeats clamp_col, and the map line of area 4 omits replace_cmdline and cmdline_position
  - Fix: rewrap, set c.col = clamp_col(c.row, c.col), and add the two methods to the EditorState line of docs/codebase-map.md
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-22

## Task 10: The plugin use case tests' backlog is triaged and its live entries fixed

- Source: docs/backlog/test/use_cases_plugins.rb.md (6 entries)
- Heading: ## The version refusal tests hard-code the host version; ### run_program path test rewrites the message before comparing; ### focus_window refusal of the completion popup is untested; ### make test-one does not compile test/use_cases_plugins.rb; ### test/use_cases_plugins.rb did not compile alone at 95bf2e04c258; ### make test-one does not compile test/use_cases_plugins.rb at 95bf2e04c258 (git-signs-transport retro)
- Where: test/use_cases_plugins.rb:1 to :618 (618 lines at planning, 2e10ebe), :7 (UseCasesPluginsTest), :14 (Probe), :80 (host), :98 (Rig), :180 (main); the entries cite :389 to :411 as of their writing; carat/plugin_api.rb (the host version, held for Glass warm round 2 and only read here); carat/use_cases/plugins/file_requests.rb (run_program, sweep two's task 9); Makefile (test-one)
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, make test-one T=test/use_cases_plugins.rb compiling and passing (three headings, fixed once, or closed if it passes at the delivery's base), the version refusal tests reading the host version instead of a literal, the run_program path test comparing the message as given, and focus_window's refusal of the completion popup given a row, each failing before its fix; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/test/use_cases_plugins.rb.md (6):
  ## The version refusal tests hard-code the host version

  - Where: `test/use_cases_plugins.rb` lines 178, 179, 185, and 189, at b76b722. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: four strings name 2.4 and must be edited at every minor bump.
  - Fix outline: interpolate `Carat::PluginApi::VERSION` into the expected messages.
  - Category: plugins
  - Added: 2026-11-09

  ### run_program path test rewrites the message before comparing
  - Location: test/use_cases_plugins.rb:389
  - Why: the assertion rewrites the message with .sub("/usr/bin/git", "./git") before comparing, which hides what is asserted.
  - Fix: assert the literal "/usr/bin/git: the program must be a name on the PATH".
  - Category: plugins
  - Added: 2026-11-16

  ### focus_window refusal of the completion popup is untested
  - Location: test/use_cases_plugins.rb:411 (the plugin-windows requirement on focus_window, openspec/specs/plugin-windows/spec.md)
  - Why: the requirement names the completion popup among the floats focus_window refuses, but only another plugin's float is tested, so a regression letting a plugin focus the popup would pass the suite.
  - Fix: open the completion popup in the test rig and assert focus_window on its float id answers No window N.
  - Also: openspec/specs/plugin-windows/spec.md
  - Category: plugins
  - Added: 2026-11-18

  ### make test-one does not compile test/use_cases_plugins.rb
  - Location: test/use_cases_plugins.rb through carat/use_cases/history/list_undo.rb:27 and carat/use_cases/history/walk_history.rb:168
  - Why: `make test-one T=test/use_cases_plugins.rb` still fails at 25604e0ec359 with "void value not ignored as it ought to be" in the generated C, so the plugin host's main test runs only inside the full runner; a contributor iterating on the plugin host waits about three minutes per change instead of one.
  - Fix: make `ListUndo#call` and `WalkHistory#finish` return a typed value on every path (or not use the void result), then confirm test-one compiles the file on its own.
  - Also: carat/use_cases/history/list_undo.rb, carat/use_cases/history/walk_history.rb
  - Category: plugins
  - Added: 2026-11-18

  ### test/use_cases_plugins.rb did not compile alone at 95bf2e04c258
  - Location: `test/use_cases_plugins.rb`, `make test-one T=test/use_cases_plugins.rb` (git-signs-transport retro note 7).
  - Why: the plugin host's own test file could not be run alone on the base, so a plugin host change is checked only through the whole runner; the contributor reported it and nothing recorded it.
  - Fix: make the file compile alone in `make test-one`; accepted when `make test-one T=test/use_cases_plugins.rb` passes on main.
  - Category: plugins
  - Added: 2026-11-18

  ### make test-one does not compile test/use_cases_plugins.rb at 95bf2e04c258 (git-signs-transport retro)
  - Location: `test/use_cases_plugins.rb`, `make test-one`
  - Why: git-signs-transport's contributor found `make test-one T=test/use_cases_plugins.rb` failing to compile at main 95bf2e04c258 while the full runner passes, so the one-file path a contributor uses to iterate is broken for the plugin host's largest test (retro note 7).
  - Fix: find what the file relies on that only the whole runner supplies and make it self-contained; accepted when `make test-one T=test/use_cases_plugins.rb` passes at main.
  - Category: plugins
  - Added: 2026-11-18
