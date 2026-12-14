# Sprint 20261204T221834Z

Decisions: the user's request of 2026-12-04, before sleeping (the user's words: "create more sprint plans to cleanup! Now per folder like you have said for the rest of the backlog ok? Get like at least 10 folders per sprint"), plans three folder sweep sprints, one sprint file each, written in this one run (change plan-backlog-folders), covering the rest of the backlog: sweep five, the use cases (docs/sprints/sprint.20261204T221834Z.md; change backlog-sweep-five, branch chore/backlog-sweep-five), sweep six, the core and its edges (docs/sprints/sprint.20261204T221835Z.md; change backlog-sweep-six, branch chore/backlog-sweep-six), and sweep seven, the tests, docs, specs, and CI (docs/sprints/sprint.20261204T221836Z.md; change backlog-sweep-seven, branch chore/backlog-sweep-seven); this sprint, sweep five, holds one task per folder, 15 folders in the user's order: carat/use_cases/ex, carat/use_cases (its top-level files), and, under carat/use_cases/, actions, windows, visual, plugins, files, search, completion, buffers, discovery, docs, definitions, history, and syntax: 142 entries of 74 backlog files; of this folder the file sweeps keep operate.rb, dispatcher.rb, complete_command_line.rb, arrange_view.rb, ex/tab_command_handler.rb, ex/normal_command_handler.rb, ex/history_command_handler.rb, search/find_match.rb, plugins/file_requests.rb, plugins/plugin_host.rb, definitions/visit_target.rb, docs/show_hover.rb, files/quit.rb, and files/open_file.rb, and the hold keeps plugins/window_requests.rb, plugins/ui_requests.rb, plugins/plugin_link.rb, discovery/follow_palette.rb, and discovery/show_key_hints.rb; the queue items naming entries of these files move with them: from docs/queue-backlog.md, Pool item 10's `domain-tidy` (sweep 13) and `use-case-dups` (24, 27, 61, 84) and Pool item 7's `plugin-host-tidy-b` (86), their lines narrowed; from docs/queue-feature.md, `insert-copy` (Pool item 12), whose two entries are plugin_events.rb's (task 6 here) and last_change.rb's (sweep six), leaves the queue; each entry is moved here whole and its backlog file removed, on the recipe of the sweep sprint (docs/sprints/sprint.20261204T002453Z.md): each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, so each Where line gives the files' lines at planning (2e10ebe) and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) is recorded in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed here; left out, their backlog files kept where they are: the 30 files of the three file sweeps the plan-backlog-sweeps run plans beside this one (sweeps two, three, and four; their sprint files were not on main when this plan started), and the 33 files on hold until Glass warm round 2 merges (the files round 2 re-skins: what facet-polish changes plus the theme, colour, glyph, icon, and explorer-row files, listed in the Decisions of docs/queue-backlog.md); the backlog files of docs/queue-backlog.md and docs/queue-feature.md belong to sweep three, not to these sweeps; ordering: the three go on track A in order, five, six, seven, after sweep four, and workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint, both recorded in the Decisions of docs/queue-feature.md; delivered under the overlap rule the user set on 2026-12-04: no code shared with a running delivery beyond docs/, openspec/, the Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh, and README.md; the Pool item numbers cited here are those at planning (2e10ebe), before bench-scenarios leaving renumbered docs/queue-backlog.md's Pool after its item 1; the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md, the backlog entries left on removed v1 code) no longer covers the files of these three sweeps, narrowed there, and each sweep closes its own v1 entries as gone; docs/sprints/deferred.md's one entry (rename and delete by descriptor) is no backlog entry and stays there.

## Task 1: The ex handlers' backlog is triaged and its live entries fixed

- Source: 11 backlog files, 22 entries: docs/backlog/carat/use_cases/ex/buffer_command_handler.rb.md (4); docs/backlog/carat/use_cases/ex/colorscheme_command_handler.rb.md (1); docs/backlog/carat/use_cases/ex/ex_table.rb.md (1); docs/backlog/carat/use_cases/ex/file_command_handler.rb.md (2); docs/backlog/carat/use_cases/ex/join_command_handler.rb.md (1); docs/backlog/carat/use_cases/ex/line_command_handler.rb.md (2); docs/backlog/carat/use_cases/ex/lsp_start_command_handler.rb.md (1); docs/backlog/carat/use_cases/ex/messages_command_handler.rb.md (1); docs/backlog/carat/use_cases/ex/register_command_handler.rb.md (3); docs/backlog/carat/use_cases/ex/set_command_handler.rb.md (5); docs/backlog/carat/use_cases/ex/window_command_handler.rb.md (1)
- Heading: ## BufferCommandHandler#digits? duplicates HistoryCommandHandler.digits?; ## A buffer number with leading zeros past nine bytes reads as the largest; ## Ex and visual code copy domain helpers; ### duplication: the ASCII digit-run predicate digits? is copied verbatim at carat/use_cases/ex/buffer_command_handler.rb:102 (sprint-26 sweep quality, note 25); ### validates the name with Themes.known? and assigns options.theme directly at carat/use_cases/ex/colorscheme_command_handler.rb:26 (sprint-26 sweep quality, note 36); ## ExTable keeps unread positions and an uncalled count; ## carat/use_cases/ex/file_command_handler.rb:98 the ex handler resolves the alternate buffer itself (jump-motions, quality advisory); ### inconsistency: :e refuses with E37 for any modified current at carat/use_cases/ex/file_command_handler.rb:110 (sprint-26 sweep quality, note 28); ### Doubled comma in the join handler's header comment; ### place_cursor clamps by the mode's max_col, not as in normal mode; ### place_cursor's clamp now depends on the mode, without a test; ## LspStart and LspRestart handlers are copies; ## Two ex handlers keep forwarding-only constructors; ## :registers cuts wide text by characters; ### RegisterCommandHandler compares entry kinds by hand; ### RegisterCommandHandler re-implements RegisterEntry#lines; ### :set leaves jumptab and gt at E518 while the other options are set; ### :set theme and :set background still answer Not implemented; ### dead parameter: value_part(word, op) never reads op at carat/use_cases/ex/set_command_handler.rb:234 (sprint-26 review quality, note 5); ### character and byte offsets mixed: operator, name_part (227), and at carat/use_cases/ex/set_command_handler.rb:209 (sprint-26 review quality, note 6); ### fragile parallel tables: SHORT_NAMES is matched to NAMES only at carat/use_cases/ex/set_command_handler.rb:43 (sprint-26 review quality, note 7); ### :new file and :vnew file drop their argument
- Where: carat/use_cases/ex/buffer_command_handler.rb:1 to :114 (114 lines at 2e10ebe), its entries citing :65, :92, :98, :101, :102 as of their writing; carat/use_cases/ex/colorscheme_command_handler.rb:1 to :38 (38 lines at 2e10ebe), its entries citing :26 as of their writing; carat/use_cases/ex/ex_table.rb:1 to :91 (91 lines at 2e10ebe), its entries citing :16 as of their writing; carat/use_cases/ex/file_command_handler.rb:1 to :121 (121 lines at 2e10ebe), its entries citing :98, :110 as of their writing; carat/use_cases/ex/join_command_handler.rb:1 to :78 (78 lines at 2e10ebe), its entries citing :18 as of their writing; carat/use_cases/ex/line_command_handler.rb:1 to :63 (63 lines at 2e10ebe), its entries citing :57, :496 as of their writing; carat/use_cases/ex/lsp_start_command_handler.rb:1 to :41 (41 lines at 2e10ebe), its entries citing :25, :65 as of their writing; carat/use_cases/ex/messages_command_handler.rb:1 to :39 (39 lines at 2e10ebe), its entries citing :14 as of their writing; carat/use_cases/ex/register_command_handler.rb:1 to :80 (80 lines at 2e10ebe), its entries citing :61, :70, :112 as of their writing; carat/use_cases/ex/set_command_handler.rb:1 to :312 (312 lines at 2e10ebe), its entries citing :43, :209, :234 as of their writing; carat/use_cases/ex/window_command_handler.rb:1 to :54 (54 lines at 2e10ebe), its entries citing :33 as of their writing
- Accepted when: each of the 22 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb or test/domain_ex_*.rb row on the ex command (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 11 backlog files (22):
  From docs/backlog/carat/use_cases/ex/buffer_command_handler.rb.md (4):

  ## BufferCommandHandler#digits? duplicates HistoryCommandHandler.digits?

  - Where: `digits?` in `carat/use_cases/ex/buffer_command_handler.rb` (line 98 at `buffer-list`) and `HistoryCommandHandler.digits?` in `carat/use_cases/ex/history_command_handler.rb` (line 65). Quality advisory of `buffer-list`.
  - Why it matters: two copies of one check drift apart.
  - Fix outline: keep one shared helper and call it from both handlers. Queued as `buffer-list-structure` in `docs/queue.md`.
  - Also: carat/use_cases/ex/history_command_handler.rb
  - Category: editor
  - Added: 2026-11-05

  ## A buffer number with leading zeros past nine bytes reads as the largest

  - Where: `number_in` in `carat/use_cases/ex/buffer_command_handler.rb` (line 92 at `buffer-list`). Quality advisory of `buffer-list`.
  - Why it matters: any argument over 9 bytes maps to `LARGEST`, so `:b 0000000001` reports E86 and `:bn 0000000002` steps a wrong count, unlike Neovim.
  - Fix outline: skip leading zeros before the length check, with a table row for each spelling. Queued as `buffer-list-tidy` in `docs/queue.md`.
  - Category: editor
  - Added: 2026-11-05

  ## Ex and visual code copy domain helpers

  - Where: `carat/use_cases/ex/buffer_command_handler.rb:101` (`digits?` repeats the public `HistoryCommandHandler.digits?` at `history_command_handler.rb:65`); `carat/use_cases/ex/register_command_handler.rb:61` (repeats `RegisterEntry#lines` at `register_entry.rb:42`); `carat/use_cases/visual/put_over_selection.rb:124` (repeats the linewise count loop of `Operators.put` at `operators.rb:42`). Periodic quality at 9a92265.
  - Why it matters: copies drift; the put copy also carries the uncapped count.
  - Fix outline: one domain helper each. Queue items `editing-counts` (the put copy) and backlog batches (copies).
  - Also: carat/use_cases/ex/register_command_handler.rb, carat/use_cases/visual/put_over_selection.rb
  - Category: editor
  - Added: 2026-11-10

  ### duplication: the ASCII digit-run predicate digits? is copied verbatim at carat/use_cases/ex/buffer_command_handler.rb:102 (sprint-26 sweep quality, note 25)

  - Location: carat/use_cases/ex/buffer_command_handler.rb:102
  - Why: duplication: the ASCII digit-run predicate digits? is copied verbatim in carat/use_cases/ex/tab_command_handler.rb:102 and carat/use_cases/ex/history_command_handler.rb:61 (public self.digits?, which the map lists)
  - Fix: one domain function (for example ExGrammar.digits?) called by all three handlers, the map updated
  - Also: carat/use_cases/ex/tab_command_handler.rb, carat/use_cases/ex/history_command_handler.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/ex/colorscheme_command_handler.rb.md (1):

  ### validates the name with Themes.known? and assigns options.theme directly at carat/use_cases/ex/colorscheme_command_handler.rb:26 (sprint-26 sweep quality, note 36)

  - Location: carat/use_cases/ex/colorscheme_command_handler.rb:26
  - Why: validates the name with Themes.known? and assigns options.theme directly, while :set theme validates through Options#problem (carat/use_cases/ex/set_command_handler.rb:155), two rules for one option that can drift
  - Fix: check the name with options.problem("theme", "theme", name) and keep E185 as the message
  - Also: carat/use_cases/ex/set_command_handler.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/ex/ex_table.rb.md (1):

  ## ExTable keeps unread positions and an uncalled count

  - Where: `carat/use_cases/ex/ex_table.rb` lines 16 and 56 (`@index` positions never read), 98 (`count`, no caller), 104 (`handler_at`, public only for `find`), at 7711421. Periodic quality. Queue item 41.
  - Why it matters: dead API, and the comment reads the index as a lookup though it only refuses duplicates.
  - Fix outline: delete `count`, make `handler_at` private, keep a set of taken names, and say so in the comment.
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/ex/file_command_handler.rb.md (2):

  ## carat/use_cases/ex/file_command_handler.rb:98 the ex handler resolves the alternate buffer itself (jump-motions, quality advisory)

  - Location: carat/use_cases/ex/file_command_handler.rb:98
  - Why: architecture section 5 has use cases orchestrate entities, but the ex handler now takes the BufferList and resolves the alternate buffer and its E194 and E499 refusals itself, beside SwitchBuffer's own alternate lookup.
  - Fix outline: let OpenFile, or a small domain helper on BufferList returning the alternate path or the error, resolve '#', keeping the handler a forwarder.
  - Category: editor
  - Added: 2026-11-12

  ### inconsistency: :e refuses with E37 for any modified current at carat/use_cases/ex/file_command_handler.rb:110 (sprint-26 sweep quality, note 28)

  - Location: carat/use_cases/ex/file_command_handler.rb:110
  - Why: inconsistency: :e refuses with E37 for any modified current buffer, a scratch plugin buffer included under option.hidden off, while SwitchBuffer (carat/use_cases/buffers/switch_buffer.rb:80) exempts scratch buffers
  - Fix: one Buffer predicate for unsaved work (modified? and not scratch?) used by both, with an editor_buffers row for :e from a modified scratch buffer under nohidden
  - Also: carat/use_cases/buffers/switch_buffer.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/ex/join_command_handler.rb.md (1):

  ### Doubled comma in the join handler's header comment
  - Location: carat/use_cases/ex/join_command_handler.rb:18
  - Why: the header comment reads 'what ExRange gives,, a bad count', a typo reported by two review passes (at bd2f7aad933d and 460a4404420f), merged here.
  - Fix: drop the extra comma.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/use_cases/ex/line_command_handler.rb.md (2):

  ### place_cursor clamps by the mode's max_col, not as in normal mode
  - Location: carat/use_cases/ex/line_command_handler.rb:57
  - Why: place_cursor now clamps through EditorState#max_col, which allows the column past the last character in insert and visual modes, where the old code always clamped as in normal mode (a line command run by a plugin's run_ex in insert mode or a : binding in visual mode); the new comment's '(the end of the line for a wanted column past it, -1)' is garbled.
  - Fix: keep the normal-mode clamp or state the mode dependence and reword the comment.
  - Category: editor
  - Added: 2026-11-18

  ### place_cursor's clamp now depends on the mode, without a test
  - Location: carat/use_cases/ex/line_command_handler.rb:496
  - Why: place_cursor now clamps through EditorState#max_col, which lets the column sit past the end in insert and visual modes, where the old code always clamped as normal mode does (a line command a plugin runs outside normal mode); no test covers the mode dependence.
  - Fix: keep the normal-mode clamp (length - 1), or state the mode dependence and test it.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/use_cases/ex/lsp_start_command_handler.rb.md (1):

  ## LspStart and LspRestart handlers are copies

  - Where: `carat/use_cases/ex/lsp_start_command_handler.rb` line 25 and `lsp_restart_command_handler.rb` line 65 at cd87445, differing only in `start` or `restart`. Periodic quality at cd87445; the restart half is the entry on `LanguageServer#words`.
  - Why it matters: a fix to one command misses the other.
  - Fix outline: one handler with a start and a restart variant registered twice, as CompletionHandler does. Queued in `lsp-client-tidy`.
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/carat/use_cases/ex/messages_command_handler.rb.md (1):

  ## Two ex handlers keep forwarding-only constructors

  - Where: `carat/use_cases/ex/messages_command_handler.rb` line 14 and `carat/use_cases/ex/syntax_command_handler.rb` line 14 at 3895e21. Periodic quality. Queue item `messages-tidy`.
  - Why it matters: dead code; each only forwards `spec` to `ExHandler#initialize`.
  - Fix outline: delete both constructors.
  - Also: carat/use_cases/ex/syntax_command_handler.rb
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/ex/register_command_handler.rb.md (3):

  ## :registers cuts wide text by characters

  - Where: `carat/use_cases/ex/register_command_handler.rb` line 70, at 5e4c140; `test/editor_registers.rb` has no wide-text row. Periodic quality. Queue item `buffer-list-tidy`.
  - Why it matters: a register of wide characters runs to twice the screen width, the mistake `palette-pad-crash` fixed in the palette.
  - Fix outline: cut with `Domain::DisplayWidth.cut` and count down by `DisplayWidth.text_width`, with a wide-register row.
  - Also: test/editor_registers.rb
  - Category: editor
  - Added: 2026-11-09

  ### RegisterCommandHandler compares entry kinds by hand
  - Location: carat/use_cases/ex/register_command_handler.rb:112
  - Why: compares kind with :linewise and :blockwise though RegisterEntry has linewise? and blockwise?. Folded into ex-handlers-tidy.
  - Fix: use the predicates.
  - Category: editor
  - Added: 2026-11-17

  ### RegisterCommandHandler re-implements RegisterEntry#lines

  - Location: carat/use_cases/ex/register_command_handler.rb:61, :58 (sweep, quality).
  - Why: TextLines.split with an empty fallback copies RegisterEntry#lines; :58 compares kind where linewise? and blockwise? exist.
  - Fix outline: parts = entry.lines and the predicates.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/ex/set_command_handler.rb.md (5):

  ### :set leaves jumptab and gt at E518 while the other options are set
  - Location: carat/use_cases/ex/set_command_handler.rb (NAMES), the queue entry's backlog heading ":set jumptab answers E518 while :set breadcrumbs answers Not implemented"
  - Why: set-options handles breadcrumbs by :set now, so the heading's inconsistency is half answered: jumptab and gt, Carat's own options outside PENDING, still answer E518 where every other option of the editor is set or answers Not implemented.
  - Fix: add jumptab and gt (and keyhints.delay, indentguides, indentguides.char, layout.*) to NAMES with their kinds; Options#problem and #assign already serve them, so only the table rows, the listing tests, and the compatibility rows are new.
  - Category: editor
  - Added: 2026-11-22

  ### :set theme and :set background still answer Not implemented
  - Location: carat/use_cases/ex/set_command_handler.rb (PENDING), the queue entry's backlog heading ":set handles only filetype, syntax, the search options, and cursorline"
  - Why: set-options answers the heading for every option but theme and background (bg), which the planner split into colorscheme-command, so the heading is only partly answered until that change lands.
  - Fix: colorscheme-command moves theme and background into NAMES, repainting every group when either changes, as its queue entry says.
  none
  - Category: editor
  - Added: 2026-11-22

  ### dead parameter: value_part(word, op) never reads op at carat/use_cases/ex/set_command_handler.rb:234 (sprint-26 review quality, note 5)

  - Location: carat/use_cases/ex/set_command_handler.rb:234
  - Why: dead parameter: value_part(word, op) never reads op
  - Fix: drop the parameter and its argument at the call site in set_word (line 137)
  - Category: editor
  - Added: 2026-11-22

  ### character and byte offsets mixed: operator, name_part (227), and at carat/use_cases/ex/set_command_handler.rb:209 (sprint-26 review quality, note 6)

  - Location: carat/use_cases/ex/set_command_handler.rb:209
  - Why: character and byte offsets mixed: operator, name_part (227), and value_part (235) each call word.index("="), a character index, then pass it to getbyte and byteslice, which take byte offsets, so an unknown name with a multi-byte character before = puts a split UTF-8 sequence into the E518 message (line 135), and the same index is computed three times
  - Fix: find the byte offset of = once with byteindex or a getbyte loop in set_word and pass it to the three helpers
  - Category: editor
  - Added: 2026-11-22

  ### fragile parallel tables: SHORT_NAMES is matched to NAMES only at carat/use_cases/ex/set_command_handler.rb:43 (sprint-26 review quality, note 7)

  - Location: carat/use_cases/ex/set_command_handler.rb:43
  - Why: fragile parallel tables: SHORT_NAMES is matched to NAMES only by position, with empty-string placeholders, so inserting an option into one array alone silently gives the wrong short names to every later option
  - Fix: keep one table of full and short name pairs, or a short-to-full Hash beside NAMES
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/ex/window_command_handler.rb.md (1):

  ### :new file and :vnew file drop their argument

  - Location: carat/use_cases/ex/window_command_handler.rb:33. Sprint-6 sweep, quality. Queue item `ex-handlers-tidy`.
  - Why: Vim edits the named file in the new window; carat opens an empty one silently.
  - Fix outline: pass the argument, fresh only when it is empty, or answer E488, with a test.
  - Category: editor
  - Added: 2026-11-15

## Task 2: The top-level use cases' backlog is triaged and its live entries fixed

- Source: 9 backlog files, 16 entries: docs/backlog/carat/use_cases/edit_command_line.rb.md (1); docs/backlog/carat/use_cases/execute_command_line.rb.md (2); docs/backlog/carat/use_cases/leave_insert.rb.md (3); docs/backlog/carat/use_cases/move.rb.md (1); docs/backlog/carat/use_cases/outcome.rb.md (1); docs/backlog/carat/use_cases/put_register.rb.md (1); docs/backlog/carat/use_cases/recall_history.rb.md (1); docs/backlog/carat/use_cases/repeat_last.rb.md (5); docs/backlog/carat/use_cases/toggle_case.rb.md (1); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 24, leave_insert.rb's entry, here; the line narrowed)
- Heading: ### The command-line edit and erase use cases repeat an end-of-line branch (sprint-25 review quality); ## The palette runs ex commands that need an argument bare; ## A plugin prompt opened over the command palette is answered by the palette; ## Eleven copies inline the tab width Options already answers; ### duplication: tabstop > 0 ? tabstop : 8 is at carat/use_cases/leave_insert.rb:71 (sprint-26 sweep quality, note 23); ### duplication: re-inlines the tabstop fallback (tabstop > 0 ? tabstop at carat/use_cases/leave_insert.rb:71 (sprint-32 sweep quality, note 24); ## A backlog entry names a loop that is gone; ### Outcome.success("") is still built at 23 sites (sprint-18 sweep quality); ### A linewise put on a closed fold puts the lines inside the fold; ## The palette's prompt recalls the command history; ### And carat/use_cases/repeat_last.rb (sprint-20 sweep quality, operate.rb:233); ### Duplication (sprint-20 sweep quality, repeat_last.rb:116); ### Duplication (sprint-20 sweep quality, repeat_last.rb:105); ### robustness: last.replaying = true is reset only on the at carat/use_cases/repeat_last.rb:49 (sprint-26 sweep quality, note 27); ### the private clamp (and the same clamp in carat/use_cases/repeat_last.rb:117) at carat/use_cases/operate.rb:262 (sprint-30 sweep quality, note 24); ### carat/use_cases/toggle_case.rb:19: rebuilds the row by hand (line[0, col] + Operators.recase(...) (sprint-22 sweep quality)
- Where: carat/use_cases/edit_command_line.rb:1 to :36 (36 lines at 2e10ebe), its entries citing :25 as of their writing; carat/use_cases/execute_command_line.rb:1 to :97 (97 lines at 2e10ebe), its entries citing :57, :64, :91 as of their writing; carat/use_cases/leave_insert.rb:1 to :89 (89 lines at 2e10ebe), its entries citing :69, :71 as of their writing; carat/use_cases/move.rb:1 to :43 (43 lines at 2e10ebe); carat/use_cases/outcome.rb:1 to :40 (40 lines at 2e10ebe), its entries citing :30 as of their writing; carat/use_cases/put_register.rb:1 to :54 (54 lines at 2e10ebe), its entries citing :32 as of their writing; carat/use_cases/recall_history.rb:1 to :47 (47 lines at 2e10ebe), its entries citing :34 as of their writing; carat/use_cases/repeat_last.rb:1 to :123 (123 lines at 2e10ebe), its entries citing :49, :105, :116, :117 as of their writing; carat/use_cases/toggle_case.rb:1 to :26 (26 lines at 2e10ebe), its entries citing :19 as of their writing; the security entry, first in the task: ## A plugin prompt opened over the command palette is answered by the palette
- Accepted when: each of the 16 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb or test/use_cases_*.rb row on the use case (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 9 backlog files (16):
  From docs/backlog/carat/use_cases/edit_command_line.rb.md (1):

  ### The command-line edit and erase use cases repeat an end-of-line branch (sprint-25 review quality)
  - Location: `carat/use_cases/edit_command_line.rb:25`, `carat/use_cases/erase_command_line.rb:28`
  - Why: the end-of-line branch (cmdline_after = 0) duplicates what the general splice and `cmdline_position=` already give at the end (after = length - position = 0), in 2 files.
  - Fix: drop the branch in both, always splice then set the position; accepted when the cmdline editing tests pass unchanged.
  - Category: quality

  From docs/backlog/carat/use_cases/execute_command_line.rb.md (2):

  ## The palette runs ex commands that need an argument bare

  - Where: `carat/use_cases/execute_command_line.rb` line 91 at d828abb. Quality advisory in `discoverability`.
  - Why it matters: picking `:edit`, `:buffer`, `:substitute`, or `:set` in the palette runs it without an argument and only reports an error.
  - Fix outline: for a command that takes an argument, leave `:name ` on the command line instead of running it, with a row in `test/editor_palette.rb`, or note the behavior in `docs/compatibility.md`.
  - Also: test/editor_palette.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-09

  ## A plugin prompt opened over the command palette is answered by the palette

  - Where: `carat/use_cases/execute_command_line.rb` line 57 and `UiRequests#prompt` in `carat/use_cases/plugins/ui_requests.rb` line 64, at 38628bb (periodic security Low (3)). Queued in `discoverability-tidy`.
  - Why it matters: with the palette active, Enter runs the palette's selected entry, an ex command or action matched by the prompt's text, instead of answering the prompt, and the prompt stays open in normal mode.
  - Fix outline: refuse a prompt while the palette is active or close the palette first, with a row in `test/editor_palette.rb`.
  - Also: carat/use_cases/plugins/ui_requests.rb, test/editor_palette.rb
  - Category: security
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/leave_insert.rb.md (3):

  ## Eleven copies inline the tab width Options already answers

  - Where: at the `pinned-main` change, `carat/use_cases/leave_insert.rb:69`, `carat/use_cases/insert_tab.rb:22`, `carat/use_cases/repeat_last.rb:104`, `carat/use_cases/arrange_view.rb:40`, `carat/use_cases/dispatcher.rb:112`, `carat/use_cases/visual/extend_visual.rb:54`, and `carat/adapters/frame_presenter.rb:178` (periodic quality at b0dd342, 5722559, cd87445, and b76b722), and in the domain `carat/domain/operators.rb:172`, `251`, and `272` and `carat/domain/display_width.rb:62` (pinned-main advisory, at 847851d).
  - Why it matters: `tabstop > 0 ? tabstop : 8` is copied eleven times beside `Options#tab_width` (`carat/domain/options.rb:92` at 847851d), so a rule change misses copies.
  - Fix outline: call `options.tab_width` in the eleven places (the domain ones through one shared domain function where no `Options` is at hand) and drop the inline copies.
  - Also: carat/use_cases/insert_tab.rb, carat/use_cases/repeat_last.rb, carat/use_cases/arrange_view.rb, carat/use_cases/dispatcher.rb, carat/use_cases/visual/extend_visual.rb, carat/adapters/frame_presenter.rb, carat/domain/operators.rb, carat/domain/display_width.rb, carat/domain/options.rb
  - Category: editor
  - Added: 2026-11-09

  ### duplication: tabstop > 0 ? tabstop : 8 is at carat/use_cases/leave_insert.rb:71 (sprint-26 sweep quality, note 23)

  - Location: carat/use_cases/leave_insert.rb:71
  - Why: duplication: tabstop > 0 ? tabstop : 8 is re-implemented here and in carat/use_cases/repeat_last.rb:105, carat/use_cases/insert_tab.rb:25, carat/use_cases/arrange_view.rb:50 (also dispatcher.rb:114, frame_presenter.rb:243) though Options#tab_width holds the rule
  - Fix: use state.options.tab_width everywhere
  - Also: carat/use_cases/repeat_last.rb, carat/use_cases/insert_tab.rb, carat/use_cases/arrange_view.rb
  - Category: editor
  - Added: 2026-11-22

  ### duplication: re-inlines the tabstop fallback (tabstop > 0 ? tabstop at carat/use_cases/leave_insert.rb:71 (sprint-32 sweep quality, note 24)
  - Location: carat/use_cases/leave_insert.rb:71
  - Why: duplication: re-inlines the tabstop fallback (tabstop > 0 ? tabstop : 8) that Options#tab_width (carat/domain/options.rb:173) already provides, as do repeat_last.rb:105, arrange_view.rb:50, insert_tab.rb:25 (and dispatcher.rb:114)
  - Fix: call state.options.tab_width at each site
  - Category: quality

  From docs/backlog/carat/use_cases/move.rb.md (1):

  ## A backlog entry names a loop that is gone

  - Where: `docs/backlog.md:55`, naming `carat/use_cases/move.rb`. Periodic quality.
  - Why it matters: the file has no loop now.
  - Fix outline: drop `move.rb` from the Where line. Queue item `backlog-compaction`.
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/outcome.rb.md (1):

  ### Outcome.success("") is still built at 23 sites (sprint-18 sweep quality)
  - Location: `carat/use_cases/outcome.rb:30`; `carat/use_cases/files/quit.rb`, `windows/split_window.rb`, `open_side_window.rb`, `plugins/plugin_router.rb`.
  - Why it matters: `Outcome.none` exists so a key allocates nothing.
  - Fix outline: return `Outcome.none`.
  - Also: carat/use_cases/files/quit.rb
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/use_cases/put_register.rb.md (1):

  ### A linewise put on a closed fold puts the lines inside the fold
  - Location: carat/use_cases/put_register.rb:32
  - Why: correctness, Neovim parity; a linewise p on a closed fold puts the lines inside the fold, hidden, where Neovim's do_put puts them below the fold's last line (P above its first).
  - Fix: for a linewise entry pass the position at folds.last_row(cursor.row) for p, with an editor_folds row proving it.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/recall_history.rb.md (1):

  ## The palette's prompt recalls the command history

  - Where: `carat/use_cases/recall_history.rb` line 34 at 847851d; `keymap.cmdline` binds `<Up>` and `<Down>` to `cmdline.history_older` and `cmdline.history_newer`. Periodic quality. Queue item `discoverability-tidy`.
  - Why it matters: at the palette's prompt they put `:` history into the filter text; the command-palette spec says nothing of history.
  - Fix outline: answer nothing or move the selection while the palette is active, with an `editor_palette` row for `<Up>`.
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/repeat_last.rb.md (5):

  ### And carat/use_cases/repeat_last.rb (sprint-20 sweep quality, operate.rb:233)

  - Location: `carat/use_cases/operate.rb:233`
  - Why: and carat/use_cases/repeat_last.rb:117 duplication: each private clamp(state, row, col) restates EditorState#clamp_col (carat/domain/editor_state.rb:100)
  - Fix: delete both helpers and call state.clamp_col(row, col), as PutOverSelection and GlobalCommand already do
  - Also: carat/use_cases/operate.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-19

  ### Duplication (sprint-20 sweep quality, repeat_last.rb:116)

  - Location: `carat/use_cases/repeat_last.rb:116`
  - Why: duplication: the private clamp repeats EditorState#clamp_col (editor_state.rb:100) line for line
  - Fix: call state.clamp_col(row, col) at :102, :107, :112 and drop clamp
  - Category: editor
  - Added: 2026-11-19

  ### Duplication (sprint-20 sweep quality, repeat_last.rb:105)

  - Location: `carat/use_cases/repeat_last.rb:105`
  - Why: duplication: re-derives the tab width (tabstop > 0 ? tabstop : 8) although Options#tab_width exists (options.rb:135), as do dispatcher.rb:114, leave_insert.rb:71, arrange_view.rb:50, insert_tab.rb:25
  - Fix: use state.options.tab_width in each
  - Merged: ### Carat/use_cases/arrange_view.rb (sprint-20 sweep quality, repeat_last.rb:105,)
  - Location: `carat/use_cases/repeat_last.rb:105,`
  - Why: carat/use_cases/arrange_view.rb:50, carat/use_cases/leave_insert.rb:71, carat/use_cases/insert_tab.rb:25, carat/use_cases/dispatcher.rb:114 duplication: each restates the fallback 'tabstop > 0 ? tabstop : 8', which Options#tab_width (carat/domain/options.rb:135) already provides and PutOverSelection uses
  - Fix: replace each with options.tab_width
  - Also: carat/use_cases/arrange_view.rb, carat/use_cases/leave_insert.rb, carat/use_cases/insert_tab.rb, carat/use_cases/dispatcher.rb, carat/domain/options.rb
  - Category: editor
  - Added: 2026-11-19

  ### robustness: last.replaying = true is reset only on the at carat/use_cases/repeat_last.rb:49 (sprint-26 sweep quality, note 27)

  - Location: carat/use_cases/repeat_last.rb:49
  - Why: robustness: last.replaying = true is reset only on the normal path (56), so a handler that raises leaves LastChange replaying and later changes unrecorded for the dot command
  - Fix: wrap the handler call and the insert replay in begin/ensure last.replaying = false
  - Category: editor
  - Added: 2026-11-22

  ### the private clamp (and the same clamp in carat/use_cases/repeat_last.rb:117) at carat/use_cases/operate.rb:262 (sprint-30 sweep quality, note 24)

  - Location: carat/use_cases/operate.rb:262
  - Why: the private clamp (and the same clamp in carat/use_cases/repeat_last.rb:117) duplicates EditorState#clamp_col (editor_state.rb:128), which WalkHistory already calls
  - Fix: call state.clamp_col(row, col) and delete both copies
  - Also: carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/use_cases/toggle_case.rb.md (1):

  ### carat/use_cases/toggle_case.rb:19: rebuilds the row by hand (line[0, col] + Operators.recase(...) (sprint-22 sweep quality)

  - Location: `carat/use_cases/toggle_case.rb:19`
  - Why: rebuilds the row by hand (line[0, col] + Operators.recase(...) + rest), duplicating Operators.recase_row added in c2fbbb4
  - Fix: fresh = Domain::Operators.recase_row(line, col, col + count, :toggle, "")
  - Category: editor
  - Added: 2026-11-20

## Task 3: The action handlers' backlog is triaged and its live entries fixed

- Source: 10 backlog files, 15 entries: docs/backlog/carat/use_cases/actions/action_table.rb.md (1); docs/backlog/carat/use_cases/actions/buffer_handler.rb.md (1); docs/backlog/carat/use_cases/actions/completion_handler.rb.md (2); docs/backlog/carat/use_cases/actions/docs_handler.rb.md (1); docs/backlog/carat/use_cases/actions/file_handler.rb.md (1); docs/backlog/carat/use_cases/actions/message_handler.rb.md (1); docs/backlog/carat/use_cases/actions/motion_handler.rb.md (4); docs/backlog/carat/use_cases/actions/operator_handler.rb.md (1); docs/backlog/carat/use_cases/actions/selection_handler.rb.md (1); docs/backlog/carat/use_cases/actions/tab_handler.rb.md (2); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 61, motion_handler.rb's entry, here; the line narrowed)
- Heading: ### ActionTable#register drops a duplicate silently; ### The ux-pass finding 11 entry names only the doc row; ## Completion code style advisories; ## Every completion handler variant holds CompleteWord; ### DocsHandler names its variant action; ## An unknown file action variant writes every buffer and quits; ### The Ctrl-C hint says abandon all changes when nothing is modified; ## The action registration loop is copied five times; ### Twenty handler files copy the NAMES and DESCRIPTIONS loop; ### MotionHandler's class comment is garbled; ### the loop that registers each name with its description is at carat/use_cases/actions/motion_handler.rb:35 (sprint-32 sweep quality, note 61); ### carat/use_cases/actions/operator_handler.rb:29: public attr_reader :recase_selection (and carat/use_cases/actions/selection_handler.rb:31) exists only for the (sprint-22 sweep quality); ### Misleading flag (sprint-20 sweep quality, selection_handler.rb:81); ## tab-keys quality advisory at carat/use_cases/actions/tab_handler.rb:514; ## Small code findings of the sprint-2 review and sweep at 8b9bf6a
- Where: carat/use_cases/actions/action_table.rb:1 to :101 (101 lines at 2e10ebe), its entries citing :34 as of their writing; carat/use_cases/actions/buffer_handler.rb:1 to :61 (61 lines at 2e10ebe), its entries citing :50 as of their writing; carat/use_cases/actions/completion_handler.rb:1 to :63 (63 lines at 2e10ebe), its entries citing :28, :45, :60, :81, :145, :466 as of their writing; carat/use_cases/actions/docs_handler.rb:1 to :47 (47 lines at 2e10ebe), its entries citing :20 as of their writing; carat/use_cases/actions/file_handler.rb:1 to :55 (55 lines at 2e10ebe), its entries citing :37 as of their writing; carat/use_cases/actions/message_handler.rb:1 to :35 (35 lines at 2e10ebe), its entries citing :10 as of their writing; carat/use_cases/actions/motion_handler.rb:1 to :48 (48 lines at 2e10ebe), its entries citing :10, :32, :34, :35, :48, :53, :61, :76, :274 as of their writing; carat/use_cases/actions/operator_handler.rb:1 to :77 (77 lines at 2e10ebe), its entries citing :29 as of their writing; carat/use_cases/actions/selection_handler.rb:1 to :86 (86 lines at 2e10ebe), its entries citing :81 as of their writing; carat/use_cases/actions/tab_handler.rb:1 to :53 (53 lines at 2e10ebe), its entries citing :47, :514 as of their writing
- Accepted when: each of the 15 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row on the action, or a test/lint.rb row for a structure rule (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 10 backlog files (15):
  From docs/backlog/carat/use_cases/actions/action_table.rb.md (1):

  ### ActionTable#register drops a duplicate silently

  - Location: carat/use_cases/actions/action_table.rb:34 (sprint-4 sweep, quality advisory).
  - Why: register returns false for a known name and all 68 callers ignore it, so a second registration vanishes.
  - Fix: raise or note a startup problem; a test in test/use_cases_actions.rb.
  - Also: test/use_cases_actions.rb
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/use_cases/actions/buffer_handler.rb.md (1):

  ### The ux-pass finding 11 entry names only the doc row

  - Location: `carat/use_cases/actions/buffer_handler.rb:50` (the handler), the finding 11 entry of `docs/backlog.md`, and `openspec/changes/archive/2026-11-15-ux-pass/design.md:71`.
  - Why: the entry's location names only the `docs/actions.md` row, not the handler that implements the action, so the fix starts with a search; quality advisory from ux-pass.
  - Fix: add `carat/use_cases/actions/buffer_handler.rb:50` to the finding 11 entry's location.
  - Also: openspec/changes/archive/2026-11-15-ux-pass/design.md, docs/actions.md
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/use_cases/actions/completion_handler.rb.md (2):

  ## Completion code style advisories

  - Where: `CompletionHandler.register` in `carat/use_cases/actions/completion_handler.rb` (line 45 at 334d899) repeats the five-keyword constructor five times; the `completion` keyword and reader of `HandleKey` in `carat/use_cases/handle_key.rb` (line 60) hold a `Domain::CompletionMenu` that the assembly and every use case call `completion_menu` or `menu`; `row_offset` in `carat/use_cases/completion/show_completion.rb` (line 145) subtracts an unexplained 2 from `screen_rows`; the `paint_float_row` comment in `carat/adapters/frame_presenter.rb` (line 466) still says the text is drawn in NormalFloat though a menu's rows are Pmenu and PmenuSel; the PageDown row of `test/editor_completion.rb` (line 81) asserts only the row and the closed popup. Quality advisories in `completion`.
  - Why it matters: the register and reader names differ from the style of their neighbours, the 2 and the comment mislead a reader of the layout and the paint path, and the PageDown row would pass with an empty word at column 0, so it does not show the not-typed branch ran.
  - Fix outline: loop over parallel names, variants, and descriptions arrays as `BufferHandler.register` does; rename the keyword and reader to `completion_menu`; name the reserved rows in a private constant or read the free rows from the layout area `ArrangeView` uses; say "its text in float_group's group"; assert the cursor column 2 and `h.completions.asked == 1` in the PageDown row as the cursor-binding row does.
  - Also: carat/use_cases/handle_key.rb, carat/use_cases/completion/show_completion.rb, carat/adapters/frame_presenter.rb, test/editor_completion.rb
  - Category: ide
  - Added: 2026-11-07

  ## Every completion handler variant holds CompleteWord

  - Where: `CompletionHandler` in `carat/use_cases/actions/completion_handler.rb` line 28 at eb0b1ae, whose every popup variant now takes `complete_word` though only the two `keymap.insert` variants (`completion.keyword_next`, `completion.keyword_previous`) use it. Quality advisory in `word-completion`.
  - Why it matters: the popup handlers carry a collaborator they never call, widening the handler the backlog already records as repeating its constructor.
  - Fix outline: a separate `KeywordCompletionHandler` holding only `CompleteWord` and registering the two keyword actions, wired in `EditorAssembly` with its `docs/actions.md` rows unchanged. Queued in `completion-tidy`.
  - Also: docs/actions.md
  - Category: ide
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/actions/docs_handler.rb.md (1):

  ### DocsHandler names its variant action
  - Location: carat/use_cases/actions/docs_handler.rb:20
  - Why: the handler's variant is named @action/action: where the sibling handlers (BufferHandler) name it @variant/variant:, and 'action' already means the dotted action name (quality advisory, markdown-reading-a)
  - Fix: rename it to variant
  - Category: editor
  - Added: 2026-11-16

  From docs/backlog/carat/use_cases/actions/file_handler.rb.md (1):

  ## An unknown file action variant writes every buffer and quits

  - Where: `carat/use_cases/actions/file_handler.rb` line 37: removing `file.find` turned the case's `else` into the `:write_all` branch. Periodic quality at 186ddfb, blocking, queued in `periodic-blockers-b`.
  - Why it matters: a new or misspelled variant registered in `self.register` silently writes every buffer and quits; a latent correctness defect.
  - Fix outline: restore `when :write_all then write_quit_all(state)` and let no variant fall through to it, with a row.
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/actions/message_handler.rb.md (1):

  ### The Ctrl-C hint says abandon all changes when nothing is modified

  - Location: `carat/use_cases/actions/message_handler.rb:10`.
  - Why: on a pristine `[No Name]` buffer the hint tells the user to `:q!` and abandon all changes, spells the name `Carat` where carat writes `carat` everywhere else, copies Neovim's sentence, and clears the start screen (ux-pass review finding 2). Reproduction: start with no file, `<C-c>`, `openspec/changes/archive/*-ux-pass/screens/first-quit-hint.txt`.
  - Fix: name `:q` when no buffer is modified and `:q!` only when one is, in carat's own words with a lowercase name, and keep the start screen under the message.
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/use_cases/actions/motion_handler.rb.md (4):

  ## The action registration loop is copied five times

  - Where: the `NAMES` and `DESCRIPTIONS` registration loop in `carat/use_cases/actions/motion_handler.rb` line 32 (twice), `search_handler.rb` (twice), and `text_object_handler.rb` (once), at 2f54bb5; `"Not implemented: "` is spelled in `dispatcher.rb` line 61, `find_match.rb` line 53, `selection_handler.rb` line 48, and `vim_pattern.rb` lines 274 and 460. Periodic quality at 2f54bb5. Queued in the backlog batches and `messages-tidy`. Raised again at be4b63a (now thirteen loops).
  - Why it matters: a change to registration or to the refusal wording reaches one copy and misses the others, which the E-number lint cannot see.
  - Fix outline: one `ActionTable` method registering a names list with its descriptions; one `Domain::Messages` function for the refusal prefix called from the four files.
  - Raised again as "Action registration loops are copied five times": Where: `carat/use_cases/actions/motion_handler.rb:34` and `:41`, `text_object_handler.rb:35`, `search_handler.rb:35` and `:42`. Periodic quality. Raised again at be4b63a (now thirteen loops). Why it matters: five copies of one loop. Fix outline: one `ActionTable` method registering names and descriptions. Backlog batches (editing and keymap copies).
  - Category: editor
  - Added: 2026-11-10

  ### Twenty handler files copy the NAMES and DESCRIPTIONS loop
  - Location: carat/use_cases/actions/motion_handler.rb:76, text_object_handler.rb, search_handler.rb, and about 20 more
  - Why: one registration loop copied per kind. Folded into editing-dedup-a.
  - Fix: ActionTable#register_all(names, handler, descriptions).
  - Category: editor
  - Added: 2026-11-17

  ### MotionHandler's class comment is garbled
  - Location: carat/use_cases/actions/motion_handler.rb:10
  - Why: "in a visual mode a motion moves the cursor end of the selection" misreads.
  - Fix: "in a visual mode a motion moves the cursor, the moving end of the selection".
  - Category: editor
  - Added: 2026-11-17

  ### the loop that registers each name with its description is at carat/use_cases/actions/motion_handler.rb:35 (sprint-32 sweep quality, note 61)
  - Location: carat/use_cases/actions/motion_handler.rb:35
  - Why: the loop that registers each name with its description is written five times (motion_handler.rb:35 and 42, search_handler.rb:36 and 43, text_object_handler.rb:36)
  - Fix: one ActionTable method register_each(names, handler, descriptions) that all five call
  - Category: quality

  From docs/backlog/carat/use_cases/actions/operator_handler.rb.md (1):

  ### carat/use_cases/actions/operator_handler.rb:29: public attr_reader :recase_selection (and carat/use_cases/actions/selection_handler.rb:31) exists only for the (sprint-22 sweep quality)

  - Location: `carat/use_cases/actions/operator_handler.rb:29`
  - Why: public attr_reader :recase_selection (and carat/use_cases/actions/selection_handler.rb:31) exists only for the shared-instance check in test/adapters_assembly.rb:146-147, widening the handlers past call where d7f5de8 moved such checks to the WiringLedger
  - Fix: record both holders' recase_selection in EditorAssembly's ledger, read it there in the assembly test, and drop the two readers
  - Also: carat/use_cases/actions/selection_handler.rb, test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/use_cases/actions/selection_handler.rb.md (1):

  ### Misleading flag (sprint-20 sweep quality, selection_handler.rb:81)

  - Location: `carat/use_cases/actions/selection_handler.rb:81`
  - Why: misleading flag: every variant is registered with repeat: true, including swap_ends, swap_corner, and yank_lines, which never change text; only the dispatcher's edit check (dispatcher.rb:142) keeps them out of the dot command, while action_handler.rb:15 documents repeat as a change the dot command repeats; also drop the historical 'as before' in the :66 comment
  - Fix: pass repeat per variant, false for the swaps and the yank
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/use_cases/actions/tab_handler.rb.md (2):

  ## tab-keys quality advisory at carat/use_cases/actions/tab_handler.rb:514

  - Why: cleverness: the tabline flag is derived from the array position (tabline: i > 2), which breaks silently when a name is added or reordered.
  - Fix: a parallel tablines array beside names and targets, or register the two tabline actions on their own lines.
  - Category: editor
  - Added: 2026-11-12

  ## Small code findings of the sprint-2 review and sweep at 8b9bf6a

  - Where: `carat/use_cases/actions/tab_handler.rb:47` ties the tabline flag to a name's position (`i > 2`); `carat/domain/tab_list.rb:86` next_tab returns a bool no caller reads (a BOOL_COMMANDS entry kept for it); `carat/plugins/finder/plugin.rb:153` no_paths misnamed and the OPEN literal repeated at 79 and 87; `carat/use_cases/discovery/follow_palette.rb:103` trims the colon twice; `carat/domain/command_grammar.rb:139` accept and accept_visual share a start; `carat/domain/runs.rb:18` names a parameter cls; `carat/domain/buffer.rb:387` repeats initialize's empty line; `carat/domain/transaction.rb:297` merged? changes state; comments past the wrap in `carat/use_cases/handle_key.rb:65`, `carat/use_cases/discovery/show_key_hints.rb:23`, `carat/use_cases/completion/show_completion.rb:25`, `carat/use_cases/completion/show_completion_docs.rb:146`.
  - Why it matters: copies, unclear names, and dead returns the naming and wrap rules forbid.
  - Fix outline: a tablines array, a void next_tab, the renames, one private helper per copy, and the rewraps, each in its domain's batch.
  - Also: carat/domain/tab_list.rb, carat/plugins/finder/plugin.rb, carat/use_cases/discovery/follow_palette.rb, carat/domain/command_grammar.rb, carat/domain/runs.rb, carat/domain/buffer.rb, carat/domain/transaction.rb, carat/use_cases/handle_key.rb, carat/use_cases/discovery/show_key_hints.rb, carat/use_cases/completion/show_completion.rb, carat/use_cases/completion/show_completion_docs.rb
  - Category: editor
  - Added: 2026-11-14

## Task 4: The window use cases' backlog is triaged and its live entries fixed

- Source: 8 backlog files, 14 entries: docs/backlog/carat/use_cases/windows/change_folds.rb.md (1); docs/backlog/carat/use_cases/windows/close_other_windows.rb.md (2); docs/backlog/carat/use_cases/windows/open_side_window.rb.md (1); docs/backlog/carat/use_cases/windows/open_tab.rb.md (2); docs/backlog/carat/use_cases/windows/scroll_window.rb.md (3); docs/backlog/carat/use_cases/windows/split_window.rb.md (3); docs/backlog/carat/use_cases/windows/tab_request.rb.md (1); docs/backlog/carat/use_cases/windows/toggle_slot.rb.md (1)
- Heading: ### ChangeFolds#place resets want_col where Neovim keeps it; ## CloseOtherWindows reaches the tabs through the buffer list; ## Folded windows-tabs-tidy close_window finding is in neither lane queue; ## A plugin opening a view in an occupied slot releases another plugin's scratch buffer; ## OpenTab copies a focused float's jumps and leaves it focused; ## :tabnew from a float copies the float's jump list; ## A comment block runs to 115 columns; ### Scrolls step into a closed fold's hidden rows (sprint-16 sweep quality); ### ScrollWindow counts buffer rows past a closed fold at carat/use_cases/windows/scroll_window.rb:85 (sprint-28 sweep quality, note 20); ## A refused split leaves the focused float; ### SplitWindow takes five positional values (sprint-16 sweep quality); ### carat/use_cases/windows/split_window.rb:31: call(state, vertical, size, path, fresh) takes five positional variant (sprint-22 sweep quality); ## Small findings of the periodic review at 186ddfb; ## ToggleSlot repeats the leaf close and the kept-slot placement
- Where: carat/use_cases/windows/change_folds.rb:1 to :62 (62 lines at 2e10ebe), its entries citing :44 as of their writing; carat/use_cases/windows/close_other_windows.rb:1 to :42 (42 lines at 2e10ebe), its entries citing :10, :62 as of their writing; carat/use_cases/windows/open_side_window.rb:1 to :78 (78 lines at 2e10ebe), its entries citing :69 as of their writing; carat/use_cases/windows/open_tab.rb:1 to :46 (46 lines at 2e10ebe), its entries citing :31, :220 as of their writing; carat/use_cases/windows/scroll_window.rb:1 to :109 (109 lines at 2e10ebe), its entries citing :18, :64, :85 as of their writing; carat/use_cases/windows/split_window.rb:1 to :63 (63 lines at 2e10ebe), its entries citing :31, :32 as of their writing; carat/use_cases/windows/tab_request.rb:1 to :11 (11 lines at 2e10ebe), its entries citing :13, :36, :55, :77, :91, :133, :173, :205, :277, :286, :314, :420, :579 as of their writing; carat/use_cases/windows/toggle_slot.rb:1 to :61 (61 lines at 2e10ebe), its entries citing :30, :35, :40, :47, :282 as of their writing; the security entry, first in the task: ## A plugin opening a view in an occupied slot releases another plugin's scratch buffer
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row (windows, tabs, folds, scrolling) or a test/domain_layout.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 8 backlog files (14):
  From docs/backlog/carat/use_cases/windows/change_folds.rb.md (1):

  ### ChangeFolds#place resets want_col where Neovim keeps it
  - Location: carat/use_cases/windows/change_folds.rb:44
  - Why: correctness; place repeats ArrangeView#to_fold_start (carat/use_cases/arrange_view.rb:137), which now runs after every key, and the two differ on want_col: move_to resets it, while to_fold_start keeps it as Neovim's foldAdjustCursor does.
  - Fix: keep one fold-start adjustment, for example a Window#to_fold_start(visual) in the domain that ArrangeView calls, and drop ChangeFolds#place (also drop the move in Operate#fold, carat/use_cases/operate.rb:162).
  - Also: carat/use_cases/arrange_view.rb, carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/windows/close_other_windows.rb.md (2):

  ## CloseOtherWindows reaches the tabs through the buffer list

  - Where: `carat/use_cases/windows/close_other_windows.rb:62` (`@buffers.tabs`). Periodic quality at ce6abdb, the part of its window-copies finding no other entry names; queue item `slots-tidy`.
  - Why it matters: a second path to the one tab list escapes `test/adapters_assembly.rb`.
  - Fix outline: inject `tabs:` and assert it in `test/adapters_assembly.rb`.
  - Also: test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-10

  ## Folded windows-tabs-tidy close_window finding is in neither lane queue

  - Location: docs/backlog.md:6647 (the folded windows-tabs-tidy finding); carat/use_cases/windows/close_other_windows.rb:10
  - Why: the close_window clear of tab.previous never shipped and the comment at close_other_windows.rb:10 is false, yet the finding is in neither lane queue while groom removed the old entry "CloseOtherWindows clears tab.previous a second time" as fixed by windows-tabs-tidy, so the gap can sit unseen.
  - Fix: have the planner add it to the windows-buffers-tidy item (close_other_windows.rb:10, buffer_list.rb:369) or queue it alone.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/windows/open_side_window.rb.md (1):

  ## A plugin opening a view in an occupied slot releases another plugin's scratch buffer

  - Where: `OpenSideWindow#reuse` in `carat/use_cases/windows/open_side_window.rb` line 69 at edaf2c2. Security Low (5) in `layout-slots`.
  - Why it matters: the new view takes the slot window and `@buffers.release(old)` takes the other plugin's scratch buffer out of the list when no other window shows it, so plugin A can make plugin B's view, and B's later `set_scratch_lines` and `close_scratch`, fail; this crosses the plugin isolation boundary (availability only, no data or code exposure).
  - Fix outline: release the old buffer only when it has the new one's owner; keep another plugin's buffer listed as a view of the slot (or refuse the request with a failure response), with an `editor_slots` test of two plugins sharing a slot.
  - Category: security
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/windows/open_tab.rb.md (2):

  ## OpenTab copies a focused float's jumps and leaves it focused

  - Where: `carat/use_cases/windows/open_tab.rb:31` (`state.window` is the focused float), unlike `SplitWindow`. Periodic quality at bd86828.
  - Why it matters: the new tab page starts with a float's jump list and the float stays focused.
  - Fix outline: leave the float first or copy from the layout window, with a row. Queue item `definition-tab`.
  - Category: editor
  - Added: 2026-11-11

  ## :tabnew from a float copies the float's jump list

  - Where: `carat/use_cases/windows/open_tab.rb:220` copies `state.window.jumps`. Periodic quality advisory at d0d783c.
  - Why it matters: while a float has the focus that list is empty, so the new tab page loses the layout window's jumps.
  - Fix outline: copy the layout window's jumps, with a `test/editor_jumps.rb` row opening a tab from an entered float. Queue item `definitions-tidy`.
  - Also: test/editor_jumps.rb
  - Category: editor
  - Added: 2026-11-11

  From docs/backlog/carat/use_cases/windows/scroll_window.rb.md (3):

  ## A comment block runs to 115 columns

  - Where: `carat/use_cases/windows/scroll_window.rb:18`.
  - Why it matters: the comment-wrap rule of the block (72 to 75).
  - Fix outline: rewrap. Backlog batch: comment wraps.
  - Category: editor
  - Added: 2026-11-10

  ### Scrolls step into a closed fold's hidden rows (sprint-16 sweep quality)

  - Location: carat/use_cases/windows/scroll_window.rb:64
  - Why: line, page, and half-page scrolls move Window#top by buffer rows and never consult the window's Folds, while ArrangeView counts a closed fold as one row, so <C-e>, <C-f>, and <C-d> over a closed fold step into its hidden rows; no test in editor_folds.rb or editor_scroll.rb covers it.
  - Fix outline: step the top as j and k do over folds, verified against Neovim, with fold rows in the scroll table test. Pool item `vim-folds-c`.
  - Category: editor
  - Added: 2026-11-18

  ### ScrollWindow counts buffer rows past a closed fold at carat/use_cases/windows/scroll_window.rb:85 (sprint-28 sweep quality, note 20)

  - Location: carat/use_cases/windows/scroll_window.rb:85; Window#scroll_top_to, max_top; test/editor_scroll.rb
  - Why: a closed fold shows as one row, as Window#scroll_folded and ArrangeView count it, but `<C-e>`, `<C-f>`, zz, and zb can put the first shown line inside the fold or past the fold-aware last top and move a visible cursor into it; no folded test case.
  - Fix: count screen rows through Folds in page, half, line, place, and keep_in_view, with folded rows in test/editor_scroll.rb.
  - Also: test/editor_scroll.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/windows/split_window.rb.md (3):

  ## A refused split leaves the focused float

  - Where: `SplitWindow` in `carat/use_cases/windows/split_window.rb` line 32, and `open_in_split`, which restores `tab.current` but not the float focus, at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: a split refused with E36 has already called `tab.floats.leave`, so the user loses the float's focus although nothing changed.
  - Fix outline: read `tab.layout_window` for the gutter width and call `tab.floats.leave` only after the split succeeds, with a test row for E36 from a float.
  - Category: editor
  - Added: 2026-11-07

  ### SplitWindow takes five positional values (sprint-16 sweep quality)

  - Location: carat/use_cases/windows/split_window.rb:31; callers window_handler.rb:44, pin_hover.rb:52, window_requests.rb:189.
  - Why: two bare booleans among five values break area 11's rule that variants with a count go through a Data request, as FocusWindow, ScrollWindow, and SwitchTab do.
  - Fix outline: a SplitRequest Data value (vertical, size, path, fresh) passed at the call sites.
  - Category: editor
  - Added: 2026-11-18

  ### carat/use_cases/windows/split_window.rb:31: call(state, vertical, size, path, fresh) takes five positional variant (sprint-22 sweep quality)

  - Location: `carat/use_cases/windows/split_window.rb:31`
  - Why: call(state, vertical, size, path, fresh) takes five positional variant values, a row count among them, where area 11's rule (docs/codebase-map.md:403) wants a Data request for variants carrying a count, as FocusRequest, ScrollRequest, and TabRequest do
  - Fix: a SplitRequest value (vertical, size, path, fresh) passed to call
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/use_cases/windows/tab_request.rb.md (1):

  ## Small findings of the periodic review at 186ddfb

  - Where: dead code `TabRequest#counted?` (`carat/use_cases/windows/tab_request.rb` line 13), `UndoTree#undo_seq` and `#redo_seq` (`carat/domain/undo_tree.rb` lines 173 and 179, with the stale comment at 185), the dead store `row = top` (`carat/domain/motions.rb` line 579), `DisplayWidth.of_char` (`display_width.rb` line 133), `DecodedLine#cells` (line 91), `Cell#same?` (line 286); `Config#binding?`'s comment (`carat/domain/config.rb` line 205) omits the leader lines and lines of other word counts it keeps; the finder's `open_path` and `report` (`carat/plugins/finder/plugin.rb` line 314) copy the explorer's (lines 277 and 534); the finder matcher's helpers (`matcher.rb` line 55) are public and `lower(b)` takes a one-letter name; `PluginRouter#answer` (line 77) hands the plugin `prompt_id` uncopied; the explorer's `@followed` (`carat/plugins/explorer/plugin.rb` line 420) stays on the old path after its parent directory is renamed; `Frame::REPLACEMENT` (`frame.rb` line 36) repeats `Utf8::REPLACEMENT`. Periodic quality at 186ddfb, queued in the backlog batches. Raised again at ce6abdb (periodic quality): the `UndoTree` readers and the stale comment at 185, queue item `editing-counts`.
  - Why it matters: dead surface and map mentions, a misleading comment, two open dispatches, a strings-copied breach, a mark on a path that no longer exists.
  - Fix outline: delete the dead code and its map mentions; fix the comment; one `PluginApi` opening helper or an entry per plugin; `private_class_method` where Spinel allows and `byte`; `id.dup`; `@followed = tree.marked` after `tree.moved` with a directory-rename case; `REPLACEMENT = Utf8::REPLACEMENT`.
  - Also: carat/domain/undo_tree.rb, carat/domain/motions.rb, carat/domain/config.rb, carat/plugins/finder/plugin.rb, carat/plugins/explorer/plugin.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/windows/toggle_slot.rb.md (1):

  ## ToggleSlot repeats the leaf close and the kept-slot placement

  - Where: the hide branch of `carat/use_cases/windows/toggle_slot.rb` lines 35 to 37, repeating `BufferList#close_window` (`carat/domain/buffer_list.rb` lines 282 to 284), and the kept-slot restore at lines 40 and 48 to 49, repeating `carat/use_cases/windows/open_side_window.rb` lines 35 to 38; the `current` lookup again after `place_slot` at lines 47 and 50, at edaf2c2. Quality advisories in `layout-slots`, raised three times. Raised again at ce6abdb (`toggle_slot.rb:30` against `buffer_list.rb:282` and `open_side_window.rb:27`; periodic quality), queue item `slots-tidy`: a `TabPage#remove_leaf(id)` and one re-show step.
  - Why it matters: two copies of closing a leaf (layout close, current to the taker's first leaf, previous forgotten) and of placing a kept slot (kept and listed, `place_slot` at its size, `hidden = false`) drift apart; the second `current` lookup is dead, since `attach` and `panel_target` never renumber existing leaves.
  - Fix outline: one `TabPage#close_leaf(id)` called by `ToggleSlot` and `BufferList#close_window`, one method that places a kept slot and answers the leaf or -1, called by both use cases, and drop the `current` local and its reassignment.
  - Also: carat/domain/buffer_list.rb, carat/use_cases/windows/open_side_window.rb
  - Category: editor
  - Added: 2026-11-09

## Task 5: The visual use cases' backlog is triaged and its live entries fixed

- Source: 5 backlog files, 13 entries: docs/backlog/carat/use_cases/visual/change_selection.rb.md (3); docs/backlog/carat/use_cases/visual/extend_visual.rb.md (4); docs/backlog/carat/use_cases/visual/put_over_selection.rb.md (4); docs/backlog/carat/use_cases/visual/recase_selection.rb.md (1); docs/backlog/carat/use_cases/visual/yank_selection.rb.md (1); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 27, change_selection.rb's entry, here; the line narrowed)
- Heading: ## The linewise change and its cursor are written in four places; ### Change selection repeats Operate's linewise change (sprint-16 sweep quality); ### duplication: the linewise change branch (register, autoindent indent, set_lines, insert at carat/use_cases/visual/change_selection.rb:40 (sprint-32 sweep quality, note 27); ## ExtendVisual keeps a private tabstop_of with no caller; ### Requires never named in their files; ### ExtendVisual moves the cursor to read a text object (sprint-16 sweep quality); ### Dead require (sprint-20 sweep quality, extend_visual.rb:6); ## Put and operator advisories; ## Visual operations compute what their selection kind never uses; ### PutOverSelection repeats Operators.put's count loop; ### carat/use_cases/visual/put_over_selection.rb:124: repeated(lines, count) repeats the count loop Operators.put already runs (sprint-22 sweep quality); ### A visual or doubled case key that changes nothing is not the last change; ### Untested behavior (sprint-20 sweep quality, yank_selection.rb:28)
- Where: carat/use_cases/visual/change_selection.rb:1 to :71 (71 lines at 2e10ebe), its entries citing :40, :43 as of their writing; carat/use_cases/visual/extend_visual.rb:1 to :201 (201 lines at 2e10ebe), its entries citing :6, :53, :55 as of their writing; carat/use_cases/visual/put_over_selection.rb:1 to :135 (135 lines at 2e10ebe), its entries citing :4, :38, :42, :50, :124 as of their writing; carat/use_cases/visual/recase_selection.rb:1 to :41 (41 lines at 2e10ebe), its entries citing :35 as of their writing; carat/use_cases/visual/yank_selection.rb:1 to :51 (51 lines at 2e10ebe), its entries citing :28 as of their writing
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row on the visual operation (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 5 backlog files (13):
  From docs/backlog/carat/use_cases/visual/change_selection.rb.md (3):

  ## The linewise change and its cursor are written in four places

  - Where: `carat/use_cases/visual/change_selection.rb:40`, `delete_lines.rb:24`, `selection_cut.rb:22`, and `carat/use_cases/operate.rb:143` and 157. Periodic quality at ce6abdb, the part of its editing-copies finding no other entry names; queue item `editing-counts`.
  - Why it matters: one rule spelled in four places drifts.
  - Fix outline: `Operators` helpers for the linewise change and its cursor, called by all four.
  - Also: carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-10

  ### Change selection repeats Operate's linewise change (sprint-16 sweep quality)

  - Location: carat/use_cases/visual/change_selection.rb:43, carat/use_cases/operate.rb:189.
  - Why: the autoindent, set_lines, cursor, and insert-mode steps of a linewise change are copied.
  - Fix outline: one domain function returning the indent column, called by both.
  - Also: carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-18

  ### duplication: the linewise change branch (register, autoindent indent, set_lines, insert at carat/use_cases/visual/change_selection.rb:40 (sprint-32 sweep quality, note 27)
  - Location: carat/use_cases/visual/change_selection.rb:40
  - Why: duplication: the linewise change branch (register, autoindent indent, set_lines, insert mode, cursor) repeats Operate#change's linewise branch (carat/use_cases/operate.rb:195)
  - Fix: move the linewise change into one shared domain function both call
  - Category: quality

  From docs/backlog/carat/use_cases/visual/extend_visual.rb.md (4):

  ## ExtendVisual keeps a private tabstop_of with no caller

  - Where: the private `tabstop_of` of `carat/use_cases/visual/extend_visual.rb` (line 53 at `start-screen`), uncalled since #30 split the visual use cases. Periodic quality at 5ac9674.
  - Why it matters: dead code a reader must check before trusting the class's tab handling, and a second place a tab rule could drift.
  - Fix outline: delete the method.
  - Category: editor
  - Added: 2026-11-05

  ### Requires never named in their files

  - Location: carat/use_cases/visual/extend_visual.rb:6 (display_width), carat/domain/last_change.rb (position, display_width), carat/domain/operators.rb (registers, selection). Sprint-6 sweep, quality advisory. Queue item `input-core-tidy`.
  - Why: dead requires hide the real dependency graph.
  - Fix outline: drop them and confirm with make test-build.
  - Also: carat/domain/last_change.rb, carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-15

  ### ExtendVisual moves the cursor to read a text object (sprint-16 sweep quality)

  - Location: carat/use_cases/visual/extend_visual.rb:55 (object_at), TextObjects.call at text_objects.rb:47.
  - Why: it saves, moves, and restores the cursor around TextObjects, so a raise inside leaves the cursor moved.
  - Fix outline: give TextObjects a position parameter and drop the save and restore.
  - Category: editor
  - Added: 2026-11-18

  ### Dead require (sprint-20 sweep quality, extend_visual.rb:6)

  - Location: `carat/use_cases/visual/extend_visual.rb:6`
  - Why: dead require: display_width is required but DisplayWidth is never named in the file
  - Fix: drop the require_relative line
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/use_cases/visual/put_over_selection.rb.md (4):

  ## Put and operator advisories

  - Where: `PutOverSelection#repeated` in `carat/use_cases/visual/put_over_selection.rb` line 124 copies the loop of `Operators.put` (`carat/domain/operators.rb` lines 42 to 47); `carat/use_cases/actions/edit_handler.rb` line 50 makes `put_before` the catch-all `else`; `carat/domain/operators.rb` line 4 requires `registers` and `selection`, using neither, and gets `Block` only through them; at 3895e21. Periodic quality. Queue item `editing-counts`.
  - Why it matters: two copies of one loop, an unlisted variant silently putting before the cursor, and requires that hide what the file names.
  - Fix outline: one repeated-lines function used by both; name `when :put_before` with no catch-all; require `register_entry` and `block`.
  - Also: carat/domain/operators.rb, carat/use_cases/actions/edit_handler.rb
  - Category: editor
  - Added: 2026-11-09

  ## Visual operations compute what their selection kind never uses

  - Where: `carat/use_cases/visual/put_over_selection.rb:38` (block, top column, and range for every kind); `carat/use_cases/visual/recase_selection.rb:23` (`Selection#span` rebuilds the block per row). Periodic quality at 9a92265.
  - Why it matters: line scans per row of a large selection.
  - Fix outline: compute each only for its kind, the block once per call. Queue item: backlog batches (dead code).
  - Also: carat/use_cases/visual/recase_selection.rb
  - Category: editor
  - Added: 2026-11-10

  ### PutOverSelection repeats Operators.put's count loop

  - Location: carat/use_cases/visual/put_over_selection.rb:124, carat/domain/operators.rb:42 (sweep, quality).
  - Why: repeated copies the linewise count loop.
  - Fix outline: one Operators.repeated(lines, count).
  - Also: carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-17

  ### carat/use_cases/visual/put_over_selection.rb:124: repeated(lines, count) repeats the count loop Operators.put already runs (sprint-22 sweep quality)

  - Location: `carat/use_cases/visual/put_over_selection.rb:124`
  - Why: repeated(lines, count) repeats the count loop Operators.put already runs for linewise entries (carat/domain/operators.rb:42-47)
  - Fix: one Operators helper for the repeated lines, used by both
  - Also: carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/use_cases/visual/recase_selection.rb.md (1):

  ### A visual or doubled case key that changes nothing is not the last change
  - Location: carat/use_cases/visual/recase_selection.rb:35, and normal-mode gUU through Operators.recase_range
  - Why: a visual ~, u, or U (and a normal gUU) that changes no text is not recorded as the last change, since Dispatcher#record needs transaction_edits to grow, so a later . repeats the change before it, where Neovim repeats the case key and the operators spec line says the dot command SHALL repeat each case operator.
  - Fix: let the dispatcher record a repeat-kind command that made no edit, or state the choice in the operators spec, with a test row such as xvlgUl. on aBC.
  - Merged: ### A visual case key that changes nothing is not the dot command's last change
  - Location: carat/use_cases/visual/recase_selection.rb (the set_lines guard) and Dispatcher#record, which needs transaction_edits to grow
  - Why: a visual ~, u, or U over text already in the target case makes no edit, so a later . repeats the change before it, where Neovim repeats the case key; normal-mode gUU over capitals already records through Operators.recase_range, so the two differ
  - Fix: let the dispatcher record a repeat-kind command that made no edit, or state the choice in the operators spec, with an editor row such as xvlgUl. on aBC
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/use_cases/visual/yank_selection.rb.md (1):

  ### Untested behavior (sprint-20 sweep quality, yank_selection.rb:28)

  - Location: `carat/use_cases/visual/yank_selection.rb:28`
  - Why: untested behavior: the E354 refusal of a visual yank into a read-only register, and of a visual change (change_selection.rb:32), has no test (test/editor_registers.rb:136-140 cover normal yank, visual delete, and normal change), nor has the Not implemented outcome of a visual.* key outside a visual mode (selection_handler.rb:96)
  - Fix: add table rows to test/editor_visual.rb or test/editor_registers.rb
  - Also: test/editor_registers.rb, test/editor_visual.rb
  - Category: editor
  - Added: 2026-11-19

## Task 6: The plugin use cases' backlog is triaged and its live entries fixed

- Source: 4 backlog files, 12 entries: docs/backlog/carat/use_cases/plugins/plugin_events.rb.md (2); docs/backlog/carat/use_cases/plugins/plugin_registry.rb.md (3); docs/backlog/carat/use_cases/plugins/plugin_router.rb.md (5); docs/backlog/carat/use_cases/plugins/plugin_syntax.rb.md (2); docs/queue-backlog.md Pool item 7, `plugin-host-tidy-b` (its sweep 86, plugin_registry.rb's entry, here; the line narrowed); docs/queue-feature.md Pool item 12, `insert-copy` (plugin_events.rb's entry here, last_change.rb's in sweep six; it leaves the queue, its line `insert-copy` (T4, estimated small))
- Heading: ## A plugin's resize event is built with no subscriber; ## A feed notice builds an event no plugin subscribes to; ### Registry locals still named e; ### the plugin-host-lows rename of the one-letter local e to at carat/use_cases/plugins/plugin_registry.rb:98 (sprint-30 sweep quality, note 33); ### wake_idle answers true when it tried to activate a plugin at carat/use_cases/plugins/plugin_registry.rb:285 (sprint-32 sweep quality, note 86); ### Plugin host strings, focus, and parameters; ### PluginRouter spells the registry's refusal texts again; ### PluginRouter#answer hands the prompt id uncopied (sprint-24 sweep quality); ### PluginRouter#action respells the registry's refusal (sprint-24 sweep quality); ### Plugin on_action is guarded after activate, and manifest_check shapes; ### A filetype plugin activated while highlighting is arranged and delivered only on the next key (plugin-lazy-activate quality); ### The span bound and clamp are written twice at carat/use_cases/plugins/plugin_syntax.rb:82 (sprint-30 review quality)
- Where: carat/use_cases/plugins/plugin_events.rb:1 to :260 (260 lines at 2e10ebe), its entries citing :142, :188, :200 as of their writing; carat/use_cases/plugins/plugin_registry.rb:1 to :561 (561 lines at 2e10ebe), its entries citing :98, :285 as of their writing; carat/use_cases/plugins/plugin_router.rb:1 to :115 (115 lines at 2e10ebe), its entries citing :40, :41, :44, :77, :81 as of their writing; carat/use_cases/plugins/plugin_syntax.rb:1 to :103 (103 lines at 2e10ebe), its entries citing :48, :82 as of their writing
- Accepted when: each of the 12 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb or plugin row on the request or event (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 4 backlog files (12):
  From docs/backlog/carat/use_cases/plugins/plugin_events.rb.md (2):

  ## A plugin's resize event is built with no subscriber

  - Where: `resized` in `carat/use_cases/plugins/plugin_events.rb` line 142 at 847851d; `queue` (line 200) skips unwanted events. Periodic quality. Queue item: backlog items, plugin host classes.
  - Why it matters: an event is built for nobody on every resize.
  - Fix outline: update the last size, then return unless a plugin wants `resize`.
  - Also listed in "Plugin, grammar, and generator findings at df4654c" (periodic quality): `carat/use_cases/plugins/plugin_events.rb` line 142 (a resize event built with no subscriber); fix: return unless `wanted?("resize")`.
  - Category: plugins
  - Added: 2026-11-09

  ## A feed notice builds an event no plugin subscribes to

  - Where: `carat/use_cases/plugins/plugin_events.rb:188` (`enqueue`).
  - Why it matters: every closed transaction builds an Event, a PendingEvent, and two string copies though no shipped plugin subscribes, against the comment's promise; `ddp` and `dot-ciw` pay it.
  - Fix outline: return early unless the event is wanted, keeping the open and close bookkeeping; confirm with `make bench`. Queue item `insert-copy`.
  - Category: plugins
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/plugins/plugin_registry.rb.md (3):

  ### Registry locals still named e
  - Location: carat/use_cases/plugins/plugin_registry.rb (register, activate, disable, and the binding merge name an entry e)
  - Why: the brief's locals-named-e rename listed the host, events, buffer, ui, and router files; the registry's own locals keep the short name.
  - Fix: rename each to entry in the same way, a mechanical change with no behavior.
  None.
  - Category: plugins
  - Added: 2026-11-23

  ### the plugin-host-lows rename of the one-letter local e to at carat/use_cases/plugins/plugin_registry.rb:98 (sprint-30 sweep quality, note 33)

  - Location: carat/use_cases/plugins/plugin_registry.rb:98
  - Why: the plugin-host-lows rename of the one-letter local e to entry or found stopped short: plugin_registry.rb keeps e at lines 98, 105, 112, 155, 206, 238, 289, 305 and in disable, refuse, first_problem, and merge_bindings parameters, and plugin_syntax.rb:47 keeps e, against the naming rule of no unclear abbreviations
  - Fix: rename them to entry as plugin_router.rb and plugin_events.rb now do
  - Category: plugins
  - Added: 2026-11-23

  ### wake_idle answers true when it tried to activate a plugin at carat/use_cases/plugins/plugin_registry.rb:285 (sprint-32 sweep quality, note 86)
  - Location: carat/use_cases/plugins/plugin_registry.rb:285
  - Why: wake_idle answers true when it tried to activate a plugin, even one whose activate raised and disabled it, while its comment says true when one was activated
  - Fix: set woke from activate's answer (woke = true if activate(e)) or reword the comment to tried
  - Category: quality

  From docs/backlog/carat/use_cases/plugins/plugin_router.rb.md (5):

  ### Plugin host strings, focus, and parameters

  - Location: carat/use_cases/plugins/plugin_router.rb:77, window_requests.rb:303, plugin_host.rb:189 (sprint-4 sweep, quality).
  - Why: answer passes prompt_id uncopied; in_window restores focus only after the block returns, so a raise leaves it moved; follow_prompt takes the state the host keeps.
  - Fix: id.dup; restore in ensure; drop the parameter.
  - Category: plugins
  - Added: 2026-11-14

  ### PluginRouter spells the registry's refusal texts again

  - Location: carat/use_cases/plugins/plugin_router.rb:40 against PluginRegistry#refusal (plugin_registry.rb:100). Sprint-6 sweep, quality advisory. Queue item `plugin-host-tidy`.
  - Why: duplication of the no-plugin and disabled texts.
  - Fix outline: use the registry's refusal and fail when it is not empty.
  - Category: plugins
  - Added: 2026-11-15

  ### PluginRouter#answer hands the prompt id uncopied (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/plugin_router.rb:81`, `:91`
  - Why: answer passes `ui.prompt_id` uncopied while follow_prompt copies it, against the strings-copied rule of the plugin boundary.
  - Fix: `id: id.dup`.
  - Category: plugins
  - Added: 2026-11-21

  ### PluginRouter#action respells the registry's refusal (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/plugin_router.rb:41`
  - Why: PluginRegistry#refusal already builds both messages.
  - Fix: return `Outcome.failure(@registry.refusal(plugin_name))` when it is not empty.
  - Category: plugins
  - Added: 2026-11-21

  ### Plugin on_action is guarded after activate, and manifest_check shapes
  - Location: carat/use_cases/plugins/plugin_router.rb:44 (the guarded on_action after activate) and carat/domain/manifest_check.rb:32 (check_shapes, shapes_ok?)
  - Why: the brief named only these two locations of the "Plugin, grammar, and generator findings at df4654c" entry, without the finding's text, and the delivery may not read the backlog; this change did not alter either, so the entry stays open.
  - Fix: read the entry's text in a later sprint's planning, then fix each location as it says, with a test per branch.
  - Also: carat/domain/manifest_check.rb
  - Category: plugins
  - Added: 2026-11-23

  From docs/backlog/carat/use_cases/plugins/plugin_syntax.rb.md (2):

  ### A filetype plugin activated while highlighting is arranged and delivered only on the next key (plugin-lazy-activate quality)
  - Location: carat/use_cases/plugins/plugin_syntax.rb:48, carat/use_cases/docs/format_docs.rb:56
  - Why: a filetype trigger activates the plugin from HighlightView inside EditorAssembly#render, after ArrangeView and outside any PluginHost flush, so windows, a segment, or events the plugin's activate causes are neither arranged nor delivered until the next key; FormatDocs also activates it from hover docs, a trigger the plugin-host spec ("a buffer of its filetype is highlighted") does not name.
  - Fix: activate filetype providers in PluginHost#resized, before arrange and then flush, for the visible buffers' syntaxes, and keep the provider a pure lookup.
  - Also: carat/use_cases/docs/format_docs.rb
  - Category: plugins
  - Added: 2026-11-18

  ### The span bound and clamp are written twice at carat/use_cases/plugins/plugin_syntax.rb:82 (sprint-30 review quality)

  - Location: carat/use_cases/plugins/plugin_syntax.rb:82, :84; carat/use_cases/plugins/window_requests.rb:422, :460
  - Why: plugin-host-lows bounded a span's start by Domain::SyntaxLine::LONGEST_SPAN and cut its length to it in both request paths by copying the same two expressions, so a change to the bound must land in four places.
  - Fix: one SyntaxLine helper (a start test and a cut length) both files call; accepted when the existing plugin syntax and style_float rows pass unchanged.
  - Also: carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-23

## Task 7: The file use cases' backlog is triaged and its live entries fixed

- Source: 6 backlog files, 9 entries: docs/backlog/carat/use_cases/files/delete_path.rb.md (1); docs/backlog/carat/use_cases/files/list_tree.rb.md (2); docs/backlog/carat/use_cases/files/make_path.rb.md (1); docs/backlog/carat/use_cases/files/resolve_inside.rb.md (2); docs/backlog/carat/use_cases/files/save_all.rb.md (2); docs/backlog/carat/use_cases/files/save_file.rb.md (1)
- Heading: ## A buffer a jump left unlisted turns modified yet stays hidden; ## Copies and placement found by the periodic review at 186ddfb; ### ListTree copies ProbePath and spells inside? another way; ## Creating a file follows a link that appears after the probe; ## The outside-the-root refusal is built four times; ### The outside-root message is built in four places; ## SaveAll branches twice for one assignment; ### SaveAll#call never reads its state parameter; ## A write to another path is reported to the language server as a save
- Where: carat/use_cases/files/delete_path.rb:1 to :84 (84 lines at 2e10ebe), its entries citing :64 as of their writing; carat/use_cases/files/list_tree.rb:1 to :103 (103 lines at 2e10ebe), its entries citing :13, :15, :47, :55, :65, :67, :74, :274, :299 as of their writing; carat/use_cases/files/make_path.rb:1 to :58 (58 lines at 2e10ebe), its entries citing :47 as of their writing; carat/use_cases/files/resolve_inside.rb:1 to :45 (45 lines at 2e10ebe), its entries citing :37, :39, :41, :42 as of their writing; carat/use_cases/files/save_all.rb:1 to :46 (46 lines at 2e10ebe), its entries citing :24, :164 as of their writing; carat/use_cases/files/save_file.rb:1 to :60 (60 lines at 2e10ebe), its entries citing :52 as of their writing; the security entry, first in the task: ## Creating a file follows a link that appears after the probe; docs/sprints/deferred.md's entry on rename and delete by descriptor (delete_path.rb, rename_path.rb, disk_files.rb) is no backlog entry and stays in the deferred list
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row with MemoryFiles, or a test/drivers_disk_files*.rb row for a path rule (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 6 backlog files (9):
  From docs/backlog/carat/use_cases/files/delete_path.rb.md (1):

  ## A buffer a jump left unlisted turns modified yet stays hidden

  - Where: `carat/use_cases/files/delete_path.rb:64` (`mark_deleted`), `carat/use_cases/plugins/buffer_requests.rb:127`, against `carat/use_cases/buffers/list_buffers.rb:66`. Periodic quality.
  - Why it matters: the buffer is hidden from the tab row, `:ls`, and `:ls +`, while `:wa` silently writes the deleted file back and `:q` refuses on a buffer the user cannot see.
  - Fix outline: a buffer is listed again when it becomes modified, as Neovim's text edits set `buflisted`, with an editor row. Queue item `periodic-blockers-b`.
  - Also: carat/use_cases/plugins/buffer_requests.rb, carat/use_cases/buffers/list_buffers.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/files/list_tree.rb.md (2):

  ## Copies and placement found by the periodic review at 186ddfb

  - Where: `ListTree#probe` (`carat/use_cases/files/list_tree.rb` line 65) repeats `ProbePath#call` and asks the port itself, against `docs/architecture.md` section 5, queued in `periodic-blockers-b`; `CompleteWord` (`carat/use_cases/completion/complete_word.rb` line 47) copies the word-before-cursor slice of `show_completion.rb` lines 74 to 77, queued in `completion-tidy`; `Layout#fixed_width?` (`carat/domain/layout.rb` line 299) is used only by its test, queued in `slots-tidy`; `JumpList#step` (`carat/domain/jump_list.rb` line 55) pushes before the range check, so Ctrl-O on an empty list adds an entry, queued in `definitions-tidy`; `Icons::NAMES` (`carat/domain/icons.rb` line 13) is read nowhere and `DecodedLine` and `Cell` (`decoded_line.rb` line 15, `cell.rb` line 274) are never-changed values declared as `Struct`, queued in `carat-palette`. Periodic quality at 186ddfb. Raised again at ce6abdb (periodic quality): `ListTree#probe` (`list_tree.rb:67`) as a blocker; the `CompleteWord` copy (`complete_word.rb:47`) and `Layout#fixed_width?` (`layout.rb:299`).
  - Why it matters: two probes and two slices drift; dead surface; a jump that answers nothing moved after adding an entry; records against the Data rule.
  - Fix outline: inject the one `probe_path:` into `ListTree` and use `Domain::PathPolicy.inside?`; one domain prefix helper; delete `fixed_width?`; return -1 before the push with a `test/domain_jump_list.rb` row; test `NAMES` against each set or drop it; `Data` subclasses or the Spinel reason in the comment.
  - Also: docs/architecture.md, carat/use_cases/completion/complete_word.rb, carat/domain/layout.rb, carat/domain/jump_list.rb, carat/domain/icons.rb, test/domain_jump_list.rb
  - Category: editor
  - Added: 2026-11-10

  ### ListTree copies ProbePath and spells inside? another way

  - Location: carat/use_cases/files/list_tree.rb:67 and :98 (sprint-4 sweep, quality).
  - Why: probe repeats ProbePath#call, the map's one place asking the port about a path; ListTree calls PluginApi::Paths.inside? where the others use Domain::PathPolicy.inside?.
  - Fix: inject probe_path; use one spelling.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/use_cases/files/make_path.rb.md (1):

  ## Creating a file follows a link that appears after the probe

  - Where: `carat/use_cases/files/make_path.rb` line 47 at 847851d: an existence probe, then `FilePort#write`. Periodic security Low (3). Queue item `file-access-tidy`.
  - Why it matters: a file or link appearing between the probe and the write is truncated or followed.
  - Fix outline: a create that fails on an existing path or link, used here, with a case.
  - Category: security
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/files/resolve_inside.rb.md (2):

  ## The outside-the-root refusal is built four times

  - Where: `carat/use_cases/files/resolve_inside.rb` line 41, `delete_path.rb` line 39, `make_path.rb` line 37, and `rename_path.rb` line 42, at 3895e21. Periodic quality. Queue item `file-access-tidy`. Raised again at ce6abdb (periodic quality): lint's repeated-message rule sees only E-numbered messages, so the four drift unseen.
  - Why it matters: the wording of one refusal lives in four places.
  - Fix outline: one domain function returning the message, called by the four.
  - Category: editor
  - Added: 2026-11-09

  ### The outside-root message is built in four places

  - Location: carat/use_cases/files/resolve_inside.rb:41, make_path.rb:37, rename_path.rb:42, delete_path.rb:39 (sprint-4 sweep, quality).
  - Why: four copies of 'Outside the tree root: ' can drift.
  - Fix: one PathPolicy method taking cwd and path.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/use_cases/files/save_all.rb.md (2):

  ## SaveAll branches twice for one assignment

  - Where: `carat/use_cases/files/save_all.rb` line 164 at c1b3a12 (periodic quality). Queued in `file-access-tidy`.
  - Why it matters: both branches assign the same result and differ only in the failed flag.
  - Fix outline: one assignment and one conditional flag.
  - Category: editor
  - Added: 2026-11-09

  ### SaveAll#call never reads its state parameter
  - Location: carat/use_cases/files/save_all.rb:24
  - Why: an unused parameter every caller must supply. Folded into ex-handlers-tidy.
  - Fix: drop it and update FileCommandHandler and the map.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/files/save_file.rb.md (1):

  ## A write to another path is reported to the language server as a save

  - Where: `SaveFile` in `carat/use_cases/files/save_file.rb` (line 52 at eb63fb4). Periodic quality at eb63fb4.
  - Why it matters: `:w other_path` reports the buffer saved, so `didSave` goes out for a document whose own file was not written.
  - Fix outline: report the save only when the written path is the buffer's own, with a row for `:w` to another path. Queued in `lsp-client-tidy`.
  - Category: editor
  - Added: 2026-11-07

## Task 8: The search use cases' backlog is triaged and its live entries fixed

- Source: 4 backlog files, 9 entries: docs/backlog/carat/use_cases/search/global_command.rb.md (5); docs/backlog/carat/use_cases/search/jump_to_match.rb.md (1); docs/backlog/carat/use_cases/search/preview_search.rb.md (2); docs/backlog/carat/use_cases/search/substitute_lines.rb.md (1); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 13, jump_to_match.rb's entry, here; the line narrowed)
- Heading: ## No test runs a global after one stopped by a failing command; ## GlobalCommand#remember repeats SubstituteLines#remember; ### GlobalCommand#remember repeats SubstituteLines; ### GlobalCommand and SubstituteLines repeat remember; ### Global :p copies every earlier printed line per match; ### the pattern echo is written to the message row with at carat/use_cases/search/jump_to_match.rb:32 (sprint-32 sweep quality, note 13); ## Incremental search spends the full search budget on every key; ## Search and prompt findings of the periodic review at 186ddfb; ### Substitute's count range repeats ExRange#counted (sprint-16 sweep quality)
- Where: carat/use_cases/search/global_command.rb:1 to :187 (187 lines at 2e10ebe), its entries citing :81, :113, :174, :176 as of their writing; carat/use_cases/search/jump_to_match.rb:1 to :36 (36 lines at 2e10ebe), its entries citing :32 as of their writing; carat/use_cases/search/preview_search.rb:1 to :66 (66 lines at 2e10ebe), its entries citing :23, :48, :57, :134, :186 as of their writing; carat/use_cases/search/substitute_lines.rb:1 to :202 (202 lines at 2e10ebe), its entries citing :65 as of their writing
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_search.rb, test/domain_global.rb, or test/domain_substitute.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 4 backlog files (9):
  From docs/backlog/carat/use_cases/search/global_command.rb.md (5):

  ## No test runs a global after one stopped by a failing command

  - Where: the `ensure` of `GlobalCommand#call` in `carat/use_cases/search/global_command.rb` (line 176 at 76fa78b), which resets `@busy` and clears the marks on the early return. Quality advisory of `buffer-global`.
  - Why it matters: if Spinel skipped the `ensure` on that return, every later global would answer `E147` as if it ran inside a global, and no test would notice.
  - Fix outline: add a row to `test/editor_global.rb` such as `:g/a/foo` followed by `:2g/a/d`, expecting the delete and not `E147`. Queued in `global-tidy`.
  - Also: test/editor_global.rb
  - Category: editor
  - Added: 2026-11-05

  ## GlobalCommand#remember repeats SubstituteLines#remember

  - Where: `carat/use_cases/search/global_command.rb` line 81 and `carat/use_cases/search/substitute_lines.rb` line 113, at 7711421. Periodic quality. Queue item `substitute-tidy`.
  - Why it matters: the same four writes of a used pattern, so a fix to one misses the other.
  - Fix outline: one domain function both call.
  - Also: carat/use_cases/search/substitute_lines.rb
  - Category: editor
  - Added: 2026-11-09

  ### GlobalCommand#remember repeats SubstituteLines
  - Location: carat/use_cases/search/global_command.rb:81; carat/use_cases/search/substitute_lines.rb:113
  - Why: the pattern into LastSubstitute and LastSearch, the / register, and the history written twice. Folded into editing-dedup-a.
  - Fix: one shared helper both call.
  - Also: carat/use_cases/search/substitute_lines.rb
  - Category: editor
  - Added: 2026-11-17

  ### GlobalCommand and SubstituteLines repeat remember

  - Location: carat/use_cases/search/global_command.rb:81, substitute_lines.rb:113 (sweep, quality).
  - Why: both make the same four writes: last substitute pattern, last search, the / register, the history.
  - Fix outline: one shared helper both call.
  - Category: editor
  - Added: 2026-11-17

  ### Global :p copies every earlier printed line per match
  - Location: carat/use_cases/search/global_command.rb:174
  - Why: each :p in a global copies every earlier printed line into a new string, quadratic in the lines printed (:g/./p on a large file).
  - Fix: append the printed lines to one mutable string or array and build the Outcome.from_print once after the loop.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/use_cases/search/jump_to_match.rb.md (1):

  ### the pattern echo is written to the message row with at carat/use_cases/search/jump_to_match.rb:32 (sprint-32 sweep quality, note 13)
  - Location: carat/use_cases/search/jump_to_match.rb:32
  - Why: the pattern echo is written to the message row with state.show_output inside a use case, beside the outcome, while concerns/reporting.rb says Reporting is the one place an outcome reaches the row
  - Fix: carry the echo as an Outcome that is not kept (as printed is a flag) and let Reporting choose show or show_output, or reword Reporting's comment
  - Category: quality

  From docs/backlog/carat/use_cases/search/preview_search.rb.md (2):

  ## Incremental search spends the full search budget on every key

  - Where: `PreviewSearch#call` in `carat/use_cases/search/preview_search.rb` (line 48), which resets the budget to `Domain::SearchBudget::SEARCH`. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88.
  - Why it matters: with `incsearch` on, a costly pattern spends about 1.5 seconds on each key typed at the prompt, so typing stalls key by key.
  - Fix outline: give the preview its own smaller `SearchBudget` constant and end the preview without a match when it stops, with a `use_cases_search` row. Queued in `search-tidy`.
  - Category: editor
  - Added: 2026-11-04

  ## Search and prompt findings of the periodic review at 186ddfb

  - Where: `carat/use_cases/search/preview_search.rb` line 57 sets the cursor column unclamped (a `$` match stands past the last character); `carat/domain/search_prompt.rb` line 186 `restore` clamps to the line length, not length - 1; `carat/domain/vim_pattern.rb` line 23 lists the escapes t, e, and r twice; `carat/use_cases/search/find_match.rb` line 134 `blank?` repeats `Motions.code_class(code, false) == 0`. Periodic quality at 186ddfb, queued in `search-tidy`.
  - Why it matters: two normal-mode cursors off the line, a doubled comment, a repeated class check.
  - Fix outline: clamp through `state.clamp_col`, clamp `restore` to length - 1 (0 on an empty line), each with an `editor_search` row; drop the second list; define `blank?` through `code_class`.
  - Also: carat/domain/search_prompt.rb, carat/domain/vim_pattern.rb, carat/use_cases/search/find_match.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/search/substitute_lines.rb.md (1):

  ### Substitute's count range repeats ExRange#counted (sprint-16 sweep quality)

  - Location: carat/use_cases/search/substitute_lines.rb:65, against ExRange#counted (ex_range.rb:112).
  - Why: the same Vim count rule is computed twice, the line commands using counted.
  - Fix outline: pass or build an ExRange and call counted.
  - Category: editor
  - Added: 2026-11-18

## Task 9: The completion use cases' backlog is triaged and its live entries fixed

- Source: 3 backlog files, 9 entries: docs/backlog/carat/use_cases/completion/complete_word.rb.md (1); docs/backlog/carat/use_cases/completion/show_completion.rb.md (3); docs/backlog/carat/use_cases/completion/show_completion_docs.rb.md (5)
- Heading: ## CompleteWord copies ShowCompletion's word-before-cursor step; ## Scratch floats of plain lines are built seven ways; ## Completion docs lag the word-completion change; ## Typing after Ctrl-P selects the farthest match; ## ShowCompletionDocs recomputes the cursor's screen row; ## The documentation float's keep test and close are copied; ## The docs float repeats the completion popup's row arithmetic; ## The docs float lands under a shifted completion popup; ## Two comments are unwrapped or incomplete
- Where: carat/use_cases/completion/complete_word.rb:1 to :87 (87 lines at 2e10ebe), its entries citing :47, :74 as of their writing; carat/use_cases/completion/show_completion.rb:1 to :125 (125 lines at 2e10ebe), its entries citing :25, :66, :86, :98, :106, :124, :137, :151, :167, :235 as of their writing; carat/use_cases/completion/show_completion_docs.rb:1 to :123 (123 lines at 2e10ebe), its entries citing :24, :25, :66, :88, :102, :107, :167 as of their writing
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_word_completion.rb or test/adapters_server_completions.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (9):
  From docs/backlog/carat/use_cases/completion/complete_word.rb.md (1):

  ## CompleteWord copies ShowCompletion's word-before-cursor step

  - Where: `carat/use_cases/completion/complete_word.rb` line 47 at eb0b1ae (head, word start, prefix, column) against `ShowCompletion#refresh` in `carat/use_cases/completion/show_completion.rb` lines 74 to 77. Quality advisory in `word-completion`. Raised again at ce6abdb (`show_completion.rb:74`, `complete_word.rb:47`; periodic quality): one domain prefix helper for both.
  - Why it matters: the two copies decide what the word before the cursor is; a fix to one (a multibyte boundary, a keyword character option) misses the other, and the keyword and server popups then disagree on the prefix.
  - Fix outline: one domain step answering a small `Data` record of the prefix, its byte start, and its column, called by both use cases, with their existing rows unchanged. Queued in `completion-tidy`.
  - Also: carat/use_cases/completion/show_completion.rb
  - Category: ide
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/completion/show_completion.rb.md (3):

  ## Scratch floats of plain lines are built seven ways

  - Where: `carat/use_cases/completion/show_completion.rb` line 151, `carat/use_cases/completion/show_completion_docs.rb` line 106, `carat/use_cases/docs/show_hover.rb` line 86, `carat/use_cases/docs/show_signature.rb` line 66, `carat/use_cases/plugins/window_requests.rb` line 235, at c1b3a12 (periodic quality), and `carat/use_cases/discovery/show_key_hints.rb` line 137 and `carat/use_cases/discovery/follow_palette.rb` line 124 at d828abb (quality advisories in `discoverability`). Queued in `hover-tidy`.
  - Why it matters: each builds the same buffer, owner, window, and float steps, so a change to an owned float must be made seven times.
  - Fix outline: one alternate constructor of a float from lines, owner, and spec, used by the seven.
  - Also: carat/use_cases/completion/show_completion_docs.rb, carat/use_cases/docs/show_hover.rb, carat/use_cases/docs/show_signature.rb, carat/use_cases/plugins/window_requests.rb, carat/use_cases/discovery/show_key_hints.rb, carat/use_cases/discovery/follow_palette.rb
  - Category: ide
  - Added: 2026-11-09

  ## Completion docs lag the word-completion change

  - Where: the class comment of `carat/use_cases/completion/show_completion.rb` line 25 at eb0b1ae runs past the file's wrap width; the section 5.1 completion list of `docs/architecture.md` line 167 names `CompleteWord` but not the shared `OpenCompletionPopup`. Quality advisories in `word-completion`.
  - Why it matters: the long line breaks the file's style, and a reader of section 5.1 cannot find the use case that opens the popup float both completion paths share.
  - Fix outline: rewrap the paragraph, and add `OpenCompletionPopup` to the 5.1 list as the popup float `ShowCompletion` and `CompleteWord` share. Queued in `completion-tidy`.
  - Also: docs/architecture.md
  - Category: ide
  - Added: 2026-11-10

  ## Typing after Ctrl-P selects the farthest match

  - Where: `carat/use_cases/completion/show_completion.rb` line 98 at 8f486e0, which refilters the reversed word list of a Ctrl-P menu and selects row 0. Quality advisory in `word-completion`.
  - Why it matters: the Ctrl-P popup selects the nearest match, but after one typed character the selection jumps to the farthest one.
  - Fix outline: keep the last row selected when the menu was filled backward, through a direction flag on the menu set by `CompleteWord`, with a row for Ctrl-P followed by a typed character. Queued in `completion-tidy`.
  - Category: ide
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/completion/show_completion_docs.rb.md (5):

  ## ShowCompletionDocs recomputes the cursor's screen row

  - Where: `carat/use_cases/completion/show_completion_docs.rb` line 88 at 925d759, which computes the row as `ShowCompletion#row_offset` does, and takes `below = popup.row > 0`, and line 102, which computes the column through `DisplayWidth.column` where `ArrangeView#place_floats` uses the line cache. Quality advisory in `completion-docs`, raised again at d46ecff. At c1b3a12 the cursor's screen row is recomputed at seven sites (periodic note at `carat/use_cases/completion/show_completion.rb` line 167), the hover and signature floats included.
  - Why it matters: the two copies and the sign convention couple the documentation float to the popup's layout, so a change to one silently misplaces the other.
  - Fix outline: derive the documentation float's vertical placement from the popup spec alone (row and height), or share one helper for the cursor's screen cell with `ArrangeView` and `ShowCompletion`. Queued in `completion-docs-tidy`.
  - Also: carat/use_cases/completion/show_completion.rb
  - Category: ide
  - Added: 2026-11-07

  ## The documentation float's keep test and close are copied

  - Where: the five-condition keep test in `carat/use_cases/completion/show_completion_docs.rb` line 66 reaching four `CompletionMenu` docs members, and `CloseCompletion#call` (`close_completion.rb` line 24) repeating `ShowCompletionDocs#close`, at b0dd342. Periodic quality. Queued in `completion-docs-tidy`.
  - Why it matters: a change to when the float is kept or closed must be made in two places.
  - Fix outline: one `CompletionMenu` question for the keep test and one owner of closing the docs float, the `floats.index_of` check kept at the call site.
  - Category: ide
  - Added: 2026-11-07

  ## The docs float repeats the completion popup's row arithmetic

  - Where: `carat/use_cases/completion/show_completion_docs.rb` line 88 and `ShowCompletion#row_offset` in `show_completion.rb` line 167 at 847851d. Periodic quality. Queue item `completion-docs-tidy`.
  - Why it matters: the unexplained 2 already in the backlog lives in two places.
  - Fix outline: one domain helper for the cursor's screen row and the rows free below it, the 2 named.
  - Category: ide
  - Added: 2026-11-09

  ## The docs float lands under a shifted completion popup

  - Where: `carat/use_cases/completion/show_completion_docs.rb:107`. Periodic quality.
  - Why it matters: with the cursor near the right edge the docs float is partly hidden beneath the popup.
  - Fix outline: clamp the popup box as `place` does before choosing the side, with a right-edge row in `test/editor_completion.rb`. Queue item `completion-docs-tidy`.
  - Also: test/editor_completion.rb
  - Category: ide
  - Added: 2026-11-10

  ## Two comments are unwrapped or incomplete

  - Where: `carat/use_cases/completion/show_completion_docs.rb:25` (119 columns); `carat/use_cases/files/save_all.rb:8` (omits E45 for a modified read-only buffer). Periodic quality.
  - Why it matters: comment wraps and currency.
  - Fix outline: rewrap the first, add the read-only case to the second. Backlog batches (comment wraps).
  - Also: carat/use_cases/files/save_all.rb
  - Category: ide
  - Added: 2026-11-10

## Task 10: The buffer use cases' backlog is triaged and its live entries fixed

- Source: 4 backlog files, 6 entries: docs/backlog/carat/use_cases/buffers/buffer_request.rb.md (1); docs/backlog/carat/use_cases/buffers/delete_buffer.rb.md (1); docs/backlog/carat/use_cases/buffers/list_buffers.rb.md (1); docs/backlog/carat/use_cases/buffers/switch_buffer.rb.md (3)
- Heading: ## BufferRequest's :current target exists only to return no outcome; ## :bd N deletes a buffer a jump left unlisted; ## Three comments edited by jump-replace-tab break the wrap width; ## No row reaches the E85 branch of :bfirst and :blast; ### Ctrl-^ shows a scratch alternate buffer that N Ctrl-^ and :b N refuse (`jump-motions` quality advisory); ## carat/use_cases/buffers/switch_buffer.rb:37 Ctrl-^ shows a scratch alternate that N Ctrl-^ and :b N refuse (jump-motions, quality advisory)
- Where: carat/use_cases/buffers/buffer_request.rb:1 to :22 (22 lines at 2e10ebe), its entries citing :5, :29, :66 as of their writing; carat/use_cases/buffers/delete_buffer.rb:1 to :65 (65 lines at 2e10ebe), its entries citing :16, :29 as of their writing; carat/use_cases/buffers/list_buffers.rb:1 to :110 (110 lines at 2e10ebe), its entries citing :12 as of their writing; carat/use_cases/buffers/switch_buffer.rb:1 to :86 (86 lines at 2e10ebe), its entries citing :37 as of their writing
- Accepted when: each of the 6 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row on the buffer command or a test/domain_buffer_list.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 4 backlog files (6):
  From docs/backlog/carat/use_cases/buffers/buffer_request.rb.md (1):

  ## BufferRequest's :current target exists only to return no outcome

  - Where: `carat/use_cases/buffers/buffer_request.rb` (line 5 at `buffer-list`), `SwitchBuffer` in `carat/use_cases/buffers/switch_buffer.rb` (line 29), and its one producer in `BufferCommandHandler` (line 66). Quality advisory of `buffer-list`.
  - Why it matters: a request target with no behavior widens the use case's input for one handler's empty-argument case.
  - Fix outline: return `Outcome.none` in `BufferCommandHandler#number` for `:b` without a number and drop `:current` from `BufferRequest` and `SwitchBuffer`. Queued as `buffer-list-tidy` in `docs/queue.md`.
  - Also: carat/use_cases/buffers/switch_buffer.rb
  - Category: editor
  - Added: 2026-11-05

  From docs/backlog/carat/use_cases/buffers/delete_buffer.rb.md (1):

  ## :bd N deletes a buffer a jump left unlisted

  - Where: `carat/use_cases/buffers/delete_buffer.rb:29`, against the class comment (line 16). Periodic quality advisory at d0d783c.
  - Why it matters: the comment promises E516 for a number of no listed file buffer, as Neovim answers.
  - Fix outline: refuse an unlisted target with E516 when a number is given, with a `test/editor_buffers.rb` row after a replace jump. Queue item `buffer-list-tidy`.
  - Also: test/editor_buffers.rb
  - Category: editor
  - Added: 2026-11-11

  From docs/backlog/carat/use_cases/buffers/list_buffers.rb.md (1):

  ## Three comments edited by jump-replace-tab break the wrap width

  - Where: `carat/use_cases/buffers/list_buffers.rb:12`, `carat/adapters/tab_bar.rb:15`, `carat/domain/buffer.rb:62`. Quality advisory of `jump-replace-tab`.
  - Why it matters: the edited lines run past the files' 72-column wrap.
  - Fix outline: rewrap the paragraphs. Backlog batches (comment wraps).
  - Also: carat/adapters/tab_bar.rb, carat/domain/buffer.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/use_cases/buffers/switch_buffer.rb.md (3):

  ## No row reaches the E85 branch of :bfirst and :blast

  - Where: `carat/use_cases/buffers/switch_buffer.rb:37`, against `docs/compatibility.md:292`. Quality advisory of `jump-list`.
  - Why it matters: the compatibility rows promise E85 for a list without file buffers, but no test runs that branch, so a regression there goes unseen.
  - Fix outline: a row in `test/editor_buffers.rb` running `:bfirst` and `:blast` with only a scratch buffer, and with no file buffer, listed. Queue item `buffer-list-tidy`.
  - Also: docs/compatibility.md, test/editor_buffers.rb
  - Category: editor
  - Added: 2026-11-10

  ### Ctrl-^ shows a scratch alternate buffer that N Ctrl-^ and :b N refuse (`jump-motions` quality advisory)

  - Location: `carat/use_cases/buffers/switch_buffer.rb:37`.
  - Why it matters: load records a scratch buffer's id as the alternate, so Ctrl-^ shows a scratch buffer while 'N Ctrl-^' and ':b N' refuse the same buffer with E86, an inconsistency between paths to one buffer.
  - Fix outline: skip scratch buffers when load sets the alternate, or refuse a scratch alternate in SwitchBuffer as :number does, with an editor_jumps case.
  - Category: editor
  - Added: 2026-11-12

  ## carat/use_cases/buffers/switch_buffer.rb:37 Ctrl-^ shows a scratch alternate that N Ctrl-^ and :b N refuse (jump-motions, quality advisory)

  - Location: carat/use_cases/buffers/switch_buffer.rb:37
  - Why: load records a scratch buffer's id as the alternate, so Ctrl-^ shows it, while 'N Ctrl-^' and ':b N' refuse a scratch buffer with E86, an inconsistent answer for the same buffer.
  - Fix outline: skip scratch buffers when load sets the alternate, or refuse a scratch alternate in SwitchBuffer as :number does.
  - Category: editor
  - Added: 2026-11-12

## Task 11: The discovery use cases' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 5 entries: docs/backlog/carat/use_cases/discovery/hide_key_hints.rb.md (2); docs/backlog/carat/use_cases/discovery/open_palette.rb.md (3)
- Heading: ## Three discovery comments are stale or break their wrap; ## menu-hints quality advisory at carat/use_cases/discovery/hide_key_hints.rb:7; ## The palette lists and replays unchecked plugin action names; ## OpenPalette re-parses plugin action names; ### Palette_add_plugin is a one-line private wrapper over @palette.add (sprint-20 sweep quality, open_palette.rb:72)
- Where: carat/use_cases/discovery/hide_key_hints.rb:1 to :29 (29 lines at 2e10ebe), its entries citing :7, :8, :23, :66 as of their writing; carat/use_cases/discovery/open_palette.rb:1 to :130 (130 lines at 2e10ebe), its entries citing :36, :72, :79, :85, :91, :269 as of their writing; the security entry, first in the task: ## The palette lists and replays unchecked plugin action names
- Accepted when: each of the 5 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_palette.rb or test/editor_key_hints.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (5):
  From docs/backlog/carat/use_cases/discovery/hide_key_hints.rb.md (2):

  ## Three discovery comments are stale or break their wrap

  - Where: the class comment of `carat/use_cases/discovery/hide_key_hints.rb` (line 8), the class comment of `carat/use_cases/discovery/show_key_hints.rb` (line 23, longer than its neighbors), and the comment at `carat/use_cases/handle_key.rb` line 66 (breaks after "While the"), at d828abb. Quality advisories in `discoverability`. Raised again at 38628bb (periodic quality). Queued in `menu-hints`.
  - Why it matters: the first says a binding resolved by `timeoutlen` closes the hints, but `timeout` never calls `HideKeyHints` and the hints never show over a `:pending` key; the others are style only.
  - Fix outline: drop the clause from the `HideKeyHints` comment and rewrap the other two to the width of the lines around them.
  - Also: carat/use_cases/discovery/show_key_hints.rb, carat/use_cases/handle_key.rb
  - Category: editor
  - Added: 2026-11-09

  ## menu-hints quality advisory at carat/use_cases/discovery/hide_key_hints.rb:7

  Location: `carat/use_cases/discovery/hide_key_hints.rb:7`. Why: docs currency; the class comment says `HandleKey` calls it only while the hints show, but `ShowKeyHints#call` now calls it unconditionally before every show. Fix outline: name both callers and say it does nothing while no hints show.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/use_cases/discovery/open_palette.rb.md (3):

  ## The palette lists and replays unchecked plugin action names

  - Where: `carat/use_cases/discovery/open_palette.rb` line 79, which lists every `plugin.<name>.<action>` of an enabled plugin's manifest, and `carat/use_cases/handle_key.rb` line 269, which replays a chosen name that is not an action name as keys, at d828abb. Security Low findings (confidence 3 and 5) in `discoverability`.
  - Why it matters: a compiled-in plugin whose manifest fails `ManifestCheck` can declare an action such as `plugin.explorer.:w ~/.bashrc<CR>`, which is listed because the plugin is enabled, and Enter on it types the keys. No new capability, since a plugin can already bind replays in its manifest defaults, but the palette should only ever dispatch actions.
  - Fix outline: build the plugin entries from a registry method returning the enabled plugins' checked action names (only those for which `Domain::Keymap.action_name?` holds), and in `HandleKey` dispatch the palette's chosen name only when `Domain::Keymap.action_name?` holds, never through replay, with a row in `test/editor_palette.rb` for a refused name.
  - Also: carat/use_cases/handle_key.rb, test/editor_palette.rb
  - Category: security
  - Added: 2026-11-09

  ## OpenPalette re-parses plugin action names

  - Where: `plugin_of` in `carat/use_cases/discovery/open_palette.rb` line 91 against `PluginRouter` line 36, and the one-line single-use `palette_add_plugin` at line 85, at d828abb. Quality advisories in `discoverability`. Raised again at 38628bb and b76b722 (periodic quality); a second entry for `palette_add_plugin` was folded in here at 186ddfb. Queued in `menu-hints`.
  - Why it matters: two parsers of `plugin.<name>.<action>` can drift, and the wrapper adds a hop for one call.
  - Fix outline: have `PluginRegistry` return the enabled plugins' action names (the same method the palette entry above needs) and inline `@palette.add` into `add_plugin_actions`.
  - Category: editor
  - Added: 2026-11-09

  ### Palette_add_plugin is a one-line private wrapper over @palette.add (sprint-20 sweep quality, open_palette.rb:72)

  - Location: `carat/use_cases/discovery/open_palette.rb:72`
  - Why: palette_add_plugin is a one-line private wrapper over @palette.add called from one place
  - Fix: inline it in add_plugin_actions
  - Category: editor
  - Added: 2026-11-19

## Task 12: The docs use cases' backlog is triaged and its live entries fixed

- Source: 4 backlog files, 4 entries: docs/backlog/carat/use_cases/docs/follow_signature.rb.md (1); docs/backlog/carat/use_cases/docs/format_docs.rb.md (1); docs/backlog/carat/use_cases/docs/request_signature.rb.md (1); docs/backlog/carat/use_cases/docs/show_signature.rb.md (1)
- Heading: ## Parameter info follows a call on one row only; ## Fenced code paths in the documentation formatter have no test; ## A signature request in a buffer without a path re-asks on every key; ## The signature float's placement below the cursor is untested
- Where: carat/use_cases/docs/follow_signature.rb:1 to :57 (57 lines at 2e10ebe); carat/use_cases/docs/format_docs.rb:1 to :87 (87 lines at 2e10ebe), its entries citing :40 as of their writing; carat/use_cases/docs/request_signature.rb:1 to :32 (32 lines at 2e10ebe), its entries citing :24 as of their writing; carat/use_cases/docs/show_signature.rb:1 to :79 (79 lines at 2e10ebe), its entries citing :66 as of their writing
- Accepted when: each of the 4 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_signature.rb, test/adapters_hover.rb, or test/editor_*.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 4 backlog files (4):
  From docs/backlog/carat/use_cases/docs/follow_signature.rb.md (1):

  ## Parameter info follows a call on one row only

  - Where: `FollowSignature` in `carat/use_cases/docs/follow_signature.rb` and `SignatureRequest.open_paren` in `carat/domain/signature_request.rb` (`parameter-info`): the call is the innermost `(` left open before the cursor on its row, scanned as plain bytes.
  - Why it matters: a call whose arguments span several rows closes the float at the first line break, and a `(` inside a string or comment can start a follow the server then answers empty.
  - Fix outline: keep following across rows while the server answers a signature (stop on an empty answer rather than on a row change), and skip strings and comments with the syntax cache's tokens when the buffer has them, with rows in `test/adapters_signature.rb`.
  - Also: carat/domain/signature_request.rb, test/adapters_signature.rb
  - Category: editor
  - Added: 2026-11-07

  From docs/backlog/carat/use_cases/docs/format_docs.rb.md (1):

  ## Fenced code paths in the documentation formatter have no test

  - Where: `carat/use_cases/docs/format_docs.rb` line 40, at the `quick-docs-styles` change: the path where the tokenizer raises (block left plain, plugin disabled), and the tokenizer state carried across a block's rows and reset per block. Quality advisory in `quick-docs-styles`.
  - Why it matters: a regression in either path would show wrong colors or keep a failing plugin enabled, unnoticed.
  - Fix outline: add `test/adapters_hover.rb` rows with a raising tokenizer double, and with a fenced Ruby string spanning two lines followed by a second block.
  - Also: test/adapters_hover.rb
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/docs/request_signature.rb.md (1):

  ## A signature request in a buffer without a path re-asks on every key

  - Where: `carat/use_cases/docs/request_signature.rb` line 24 at c1b3a12; the gateway's send drops a pathless buffer silently. Queued in `signature-tidy`.
  - Why it matters: FollowSignature keeps following a call that is never sent, asking again on every key, while RequestHover refuses such a buffer up front.
  - Fix outline: refuse a pathless buffer as RequestHover does, with a row typing ( in an unnamed ruby buffer expecting no active signature.
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/use_cases/docs/show_signature.rb.md (1):

  ## The signature float's placement below the cursor is untested

  - Where: `ShowSignature` in `carat/use_cases/docs/show_signature.rb` line 66 at c59a43d, which puts the float below the cursor (row 1) when the cursor's screen row is under 3; `test/adapters_signature.rb` has no row for it. Quality advisory in `parameter-info`.
  - Why it matters: a regression in the below-the-cursor branch, the one taken on a window's first rows, would pass every test.
  - Fix outline: add a row typing `(` on the window's first screen row and assert the bordered float drawn below the cursor.
  - Also: test/adapters_signature.rb
  - Category: editor
  - Added: 2026-11-07

## Task 13: The definition use cases' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 4 entries: docs/backlog/carat/use_cases/definitions/open_definition_float.rb.md (2); docs/backlog/carat/use_cases/definitions/walk_jumps.rb.md (2); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 84, open_definition_float.rb's entry, here; the line narrowed)
- Heading: ## Definition float and row clamp copy other use cases; ### duplication: ShowHover#open repeats OpenDefinitionFloat#call (carat/use_cases/definitions/open_definition_float.rb:30) line for line, the screen at carat/use_cases/docs/show_hover.rb:75 (sprint-32 sweep quality, note 84); ## The jump-tab hand-over is written twice; ### Ctrl-O, Ctrl-I, and a jump to another file still refuse a modified buffer under hidden
- Where: carat/use_cases/definitions/open_definition_float.rb:1 to :59 (59 lines at 2e10ebe), its entries citing :30, :51, :74, :180 as of their writing; carat/use_cases/definitions/walk_jumps.rb:1 to :68 (68 lines at 2e10ebe), its entries citing :49, :51 as of their writing
- Accepted when: each of the 4 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_definitions.rb or test/domain_jump_list.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (4):
  From docs/backlog/carat/use_cases/definitions/open_definition_float.rb.md (2):

  ## Definition float and row clamp copy other use cases

  - Where: `carat/use_cases/definitions/open_definition_float.rb` line 30 at fafe59c duplicates `ShowHover#open` (`carat/use_cases/docs/show_hover.rb` line 74): the below-or-above placement, height, width, and `FloatSpec`; `carat/use_cases/definitions/walk_jumps.rb` lines 51 to 53 repeat the row clamp of `VisitTarget#place` and `#clamp` (`visit_target.rb` lines 180 and 187). Quality advisories in `definitions`.
  - Why it matters: section 5 of `docs/architecture.md` moves logic several use cases share into the domain or one use case; two copies of the cursor-float placement drift apart.
  - Fix outline: have `ShowHover` open its float through the one use case (named for what it does, such as `OpenCursorFloat`) or move the placement into a domain helper both call; add `EditorState#clamp_row` beside `clamp_col` and call it from `WalkJumps` and `VisitTarget`.
  - Also: carat/use_cases/docs/show_hover.rb, carat/use_cases/definitions/walk_jumps.rb, docs/architecture.md
  - Category: editor
  - Added: 2026-11-10

  ### duplication: ShowHover#open repeats OpenDefinitionFloat#call (carat/use_cases/definitions/open_definition_float.rb:30) line for line, the screen at carat/use_cases/docs/show_hover.rb:75 (sprint-32 sweep quality, note 84)
  - Location: carat/use_cases/docs/show_hover.rb:75
  - Why: duplication: ShowHover#open repeats OpenDefinitionFloat#call (carat/use_cases/definitions/open_definition_float.rb:30) line for line, the screen row, the below and above room, the up choice, the height cap, the widest row, and the cursor-anchored bordered FloatSpec, but without OpenDefinitionFloat's cap of the width at FloatWindow.text_room, so the two placements can drift
  - Fix: one shared cursor-float placement (a domain function or OpenDefinitionFloat renamed OpenCursorFloat and given the rows' styles) that both call
  - Category: quality

  From docs/backlog/carat/use_cases/definitions/walk_jumps.rb.md (2):

  ## The jump-tab hand-over is written twice

  - Where: `carat/use_cases/definitions/walk_jumps.rb:51` and `carat/use_cases/definitions/visit_target.rb:82`. Periodic quality advisory at d0d783c.
  - Why it matters: both read `tabless?` before the open, open, then hand the tab when `option.jumptab` says so; two copies of one rule drift.
  - Fix outline: one shared place both use cases call, with the existing replace and keep rows unchanged. Queue item `definitions-tidy`.
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: editor
  - Added: 2026-11-11

  ### Ctrl-O, Ctrl-I, and a jump to another file still refuse a modified buffer under hidden
  - Location: `carat/use_cases/definitions/walk_jumps.rb:49` and `carat/use_cases/definitions/visit_target.rb:80`
  - Why: with `option.hidden` on, the default, `:e`, the buffer commands, Ctrl-^, and `gt` leave a modified buffer hidden, but a jump list walk and a jump to a definition or other target in another file still answer E37, where Neovim lets them through; the brief named `:e` and the six buffer commands only, so the Difference in `docs/compatibility.md` names the gap.
  - Fix: read `state.options.hidden` where each returns `Outcome.failure(Domain::Messages::E37)`, add the rows to the tables of `test/editor_jumps.rb` and `test/adapters_definitions.rb` with `:set nohidden` for the refusing ones, update the `jump-list` and `definitions` specs and drop the Difference's clause.
  none
  - Also: carat/use_cases/definitions/visit_target.rb, docs/compatibility.md, test/editor_jumps.rb, test/adapters_definitions.rb
  - Category: editor
  - Added: 2026-11-22

## Task 14: The history use case's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 3 entries: docs/backlog/carat/use_cases/history/walk_history.rb.md (3)
- Heading: ## WalkHistory keeps one walk's counts in instance variables; ### WalkHistory keeps per-call counters as instance state (sprint-16 sweep quality); ### Design (sprint-20 sweep quality, walk_history.rb:32)
- Where: carat/use_cases/history/walk_history.rb:1 to :179 (179 lines at 2e10ebe), its entries citing :20, :32 as of their writing
- Accepted when: each of the 3 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row on the history walk (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/history/walk_history.rb.md (3):
  ## WalkHistory keeps one walk's counts in instance variables

  - Where: `@gone`, `@back`, and `@empty_before` in `carat/use_cases/history/walk_history.rb` lines 32, 80, and 109 at b0dd342. Periodic quality. Queued in `editing-counts`. Raised again at ce6abdb (line 32; periodic quality): a returned tally value.
  - Why it matters: the use case is built once in `EditorAssembly`, so state carries between calls and a nested or interrupted walk reads stale counts, the side channel already listed for `Operate`'s notice.
  - Fix outline: return the counts from the step or hold them in a record made per call, passed to the finish.
  - Category: editor
  - Added: 2026-11-07

  ### WalkHistory keeps per-call counters as instance state (sprint-16 sweep quality)

  - Location: carat/use_cases/history/walk_history.rb:20 (@gone, @back, @empty_before).
  - Why: a use case built once and shared holds per-call state reset in start, which a re-entrant call would mix.
  - Fix outline: return the counts from step into locals of call, or a small Struct record, and drop the three variables.
  - Category: editor
  - Added: 2026-11-18

  ### Design (sprint-20 sweep quality, walk_history.rb:32)

  - Location: `carat/use_cases/history/walk_history.rb:32`
  - Why: design: per-call scratch counters @gone, @back, @empty_before live on the one shared WalkHistory instance, reset in start and read in finish, so a nested or reentrant walk would corrupt them
  - Fix: keep them in a small Struct record built in call and passed to step and finish
  - Category: editor
  - Added: 2026-11-19

## Task 15: The syntax use case's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/carat/use_cases/syntax/highlight_view.rb.md (1)
- Heading: ## G on a large file tokenizes every row above the end once
- Where: carat/use_cases/syntax/highlight_view.rb:1 to :124 (124 lines at 2e10ebe)
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_syntax_cache.rb or test/editor_*.rb row on the highlighted view (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/syntax/highlight_view.rb.md (1):
  ## G on a large file tokenizes every row above the end once

  - Where: `Carat::UseCases::HighlightView#advance` in `carat/use_cases/syntax/highlight_view.rb`.
  - Why it matters: the state of the last row depends on every row above it, so the first `G` on 100,000 lines of Ruby tokenizes all of them, about 68 ms in the benchmark (`make bench` scenario `G-ruby`); later jumps reuse the end states.
  - Fix outline: if it matters on larger files, start from a sync point as Vim's `syntax sync minlines` does (tokenize a few hundred rows above the window from state 0 and accept a wrong state in rare cases), or tokenize the rest of the file in the background between keys once the main loop has an idle tick.
  - Merged: ### G on a large file tokenizes every row above the end once
  - Location: `carat/use_cases/syntax/highlight_view.rb` (`advance`), `test/editor_syntax.rb` "G tokenizes every row above the end once"; split off from syntax-tidy.
  - Why: a jump to the end of a 100,000-line Ruby file tokenizes every row above it once, in one frame, to carry the exact state from the top; the specification "Only visible rows and the rows above them are tokenized" and the test that the last row keeps that state require it, so a faster jump is a behavior choice, not a bug fix.
  - Fix: ask the user to choose between a sync point a bounded number of rows above the window (Neovim's syntax sync, colors approximate until the frontier reaches it) and spreading the tokenizing over idle frames (exact colors, the far rows plain at first); then change the syntax-highlighting requirement, `HighlightView#advance`, and the G rows of `test/editor_syntax.rb` together.
  - Also: test/editor_syntax.rb
  - Category: editor
  - Added: 2026-11-03
