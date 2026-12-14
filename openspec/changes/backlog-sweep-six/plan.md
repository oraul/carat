# Sprint 20261204T221835Z

Decisions: the user's request of 2026-12-04, before sleeping (the user's words: "create more sprint plans to cleanup! Now per folder like you have said for the rest of the backlog ok? Get like at least 10 folders per sprint"), plans three folder sweep sprints, one sprint file each, written in this one run (change plan-backlog-folders), covering the rest of the backlog: sweep five, the use cases (docs/sprints/sprint.20261204T221834Z.md; change backlog-sweep-five, branch chore/backlog-sweep-five), sweep six, the core and its edges (docs/sprints/sprint.20261204T221835Z.md; change backlog-sweep-six, branch chore/backlog-sweep-six), and sweep seven, the tests, docs, specs, and CI (docs/sprints/sprint.20261204T221836Z.md; change backlog-sweep-seven, branch chore/backlog-sweep-seven); this sprint, sweep six, holds 14 tasks in the user's order: carat/domain split by file name into three tasks (a to g, h to q, r to z), carat/doubles, carat/adapters (the files not held: rc_config_gateway.rb, server_completions.rb), carat/ports, carat/drivers, carat/plugins/ruby, carat/plugins/hello, config (plugins.caratrc), bin, bench, and the repository root's two files, carat.rb and README.md, one task each: 163 entries of 85 backlog files; of these folders the file sweeps keep motions.rb, config.rb, buffer.rb, text_objects.rb, walker.rb, tab_list.rb, operators.rb, editor_state.rb, key_decoder.rb, process_runner.rb, and carat/testing.rb, and the hold keeps command_grammar.rb, themes.rb, status_slots.rb, start_art.rb, highlight.rb, float_window.rb, diagnostic.rb, fake_terminal.rb, ten adapters, carat/plugin_api.rb, config/default.caratrc, and the git_signs, finder, and explorer plugins; the queue items naming entries of these files move with them: from docs/queue-backlog.md, Pool item 1's `assembly-tidy` (bin/carat.rb:43, sweep 17), Pool item 5's `comment-wrap-tidy` (6, 58, 62) and `messages-tidy-b` (5), Pool item 7's `plugin-host-tidy-b` (87), and Pool item 10's `domain-tidy` (22, 33, 42, 43, 56) and `domain-names-tidy` (57), their lines narrowed, and `bench-scenarios` (Pool item 2, its last part bench/profile.sh:27) and `lsp-gateway-split` (its last part, 44) leave the queue; from docs/queue-feature.md, `insert-copy` leaves with sweep five, and `bidi-controls`, which display_width.rb's security entry names, names no part on its line and stays; tools/readme_rewrite_test.sh's backlog-moved and review-backlog groups, which make tools-test runs, read the README's entry (task 14 here) and docs/conventions.md's two moved entries (sweep seven) in the sprint files now, its entry reader taking the two-space indent of a sprint's Entry, and their tools/tools_test.sh cases are renamed, as the cases gate asks of a changed tool script; each entry is moved here whole and its backlog file removed, on the recipe of the sweep sprint (docs/sprints/sprint.20261204T002453Z.md): each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, so each Where line gives the files' lines at planning (2e10ebe) and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) is recorded in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed here; left out, their backlog files kept where they are: the 30 files of the three file sweeps the plan-backlog-sweeps run plans beside this one (sweeps two, three, and four; their sprint files were not on main when this plan started), and the 33 files on hold until Glass warm round 2 merges (the files round 2 re-skins: what facet-polish changes plus the theme, colour, glyph, icon, and explorer-row files, listed in the Decisions of docs/queue-backlog.md); the backlog files of docs/queue-backlog.md and docs/queue-feature.md belong to sweep three, not to these sweeps; ordering: the three go on track A in order, five, six, seven, after sweep four, and workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint, both recorded in the Decisions of docs/queue-feature.md; delivered under the overlap rule the user set on 2026-12-04: no code shared with a running delivery beyond docs/, openspec/, the Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh, and README.md; the Pool item numbers cited here are those at planning (2e10ebe), before bench-scenarios leaving renumbered docs/queue-backlog.md's Pool after its item 1; the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md, the backlog entries left on removed v1 code) no longer covers the files of these three sweeps, narrowed there, and each sweep closes its own v1 entries as gone; docs/sprints/deferred.md's one entry (rename and delete by descriptor) is no backlog entry and stays there.

## Task 1: The domain's backlog, files a to g, is triaged and its live entries fixed

- Source: 24 backlog files, 44 entries: docs/backlog/carat/domain/buffer_words.rb.md (4); docs/backlog/carat/domain/cell.rb.md (1); docs/backlog/carat/domain/change_record.rb.md (1); docs/backlog/carat/domain/cmdline_menu.rb.md (1); docs/backlog/carat/domain/color_depth.rb.md (1); docs/backlog/carat/domain/command.rb.md (1); docs/backlog/carat/domain/comments.rb.md (1); docs/backlog/carat/domain/completion_list.rb.md (1); docs/backlog/carat/domain/completion_menu.rb.md (3); docs/backlog/carat/domain/control_text.rb.md (1); docs/backlog/carat/domain/decoded_line.rb.md (3); docs/backlog/carat/domain/definition_request.rb.md (1); docs/backlog/carat/domain/delimited_pattern.rb.md (1); docs/backlog/carat/domain/diagnostic_list.rb.md (1); docs/backlog/carat/domain/display_width.rb.md (4); docs/backlog/carat/domain/docs_text.rb.md (1); docs/backlog/carat/domain/ex_range.rb.md (3); docs/backlog/carat/domain/filetype.rb.md (4); docs/backlog/carat/domain/float_layer.rb.md (2); docs/backlog/carat/domain/float_spec.rb.md (2); docs/backlog/carat/domain/folds.rb.md (2); docs/backlog/carat/domain/frame.rb.md (1); docs/backlog/carat/domain/fuzzy_match.rb.md (3); docs/backlog/carat/domain/global_args.rb.md (1); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 43, filetype.rb's entry, here; the line narrowed); docs/queue-feature.md Pool item 12, `bidi-controls`, which display_width.rb's security entry names as its queue item, names no display_width part on its line and stays as it is
- Heading: ## BufferWords repeats the menu's cap and exposes more than it needs; ## BufferWords slices every match before the duplicate check; ## Keyword completion skips the word right after the cursor on an empty prefix; ## Ctrl-N and Ctrl-P scan unlisted buffers; ### Cell is a Struct though never changed; ## ChangeRecord#delta and UndoTree#redo_seq have no production caller; ### CmdlineMenu#initialize repeats every assignment of clear (sprint-25 review quality); ### TERM=xterm is detected as 256 colors; ## Command has methods but no member pins; ### Comments.toggle copies a row's indent up to four times; ## CompletionList#add returns a bool nobody reads; ## CompletionMenu cleans every candidate the gateway already cleaned; ## CompletionMenu#chosen repeats the chosen index; ## CompletionMenu's constructor repeats clear; ## ControlText.cleaned is public with a flag argument; ## Illegal bytes are drawn as U+FFFD, not as hexadecimal markers; ### Four display methods are dead code; ### DecodedLine and Cell are immutable Structs; ## DefinitionRequest's OWNER comment names a view it no longer makes; ### DelimitedPattern.typed is an alternate constructor not named from_x (sprint-15 review quality); ## DiagnosticList and CompletionList are plain classes; ## Bidi and zero-width format characters reach the terminal raw; ## DisplayWidth.bytes_within is public for one caller; ### Dead display helpers; ### Soft hyphen and other invisible code points stay raw; ## Documentation formatting scans every token quad per row; ## spinel-rebump quality advisory at carat/domain/ex_range.rb:46; ### A range alone past the last line gives E16; ### ExRange resolve answers E16 for an implicit offset Neovim reads (vim-line-commands-b quality); ### Filetype cuts names by hand and slices by character; ### Two file-name classifiers (architecture-review R2); ### config.ru in NAMES is dead, since the ru extension at carat/domain/filetype.rb:13 (sprint-30 sweep quality, note 81); ### NAMES entry config.ru is redundant with EXTENSIONS ru at carat/domain/filetype.rb:13 (sprint-32 sweep quality, note 43); ## FloatLayer is a plain class among the mutable records; ### FloatLayer#close drops a float without dropping its folds. A zf in a (sprint-20 sweep quality, float_layer.rb:76); ## offset_refusal reassigns bad and compares abs (float-placement, quality advisory); ### FloatSpec writes its offset bound test twice; ### The closed fold's text is not the design's chevron and count; ### The fold label's fill is not ASCII under option.icons ascii and NO_COLOR; ### Frame, status bar, and screen presenter repeats; ## Fuzzy completion matching reuses letters and matches a word of underscores; ### carat/domain/fuzzy_match.rb:48 positions duplicates the score walk; ### carat/domain/fuzzy_match.rb:69 positions matches multibyte queries by byte; ### GlobalArgs.parse keeps a blank-only check no caller can reach
- Where: carat/domain/buffer_words.rb:1 to :137 (137 lines at 2e10ebe), its entries citing :11, :24, :38, :45, :52, :64, :133 as of their writing; carat/domain/cell.rb:1 to :25 (25 lines at 2e10ebe), its entries citing :8 as of their writing; carat/domain/change_record.rb:1 to :23 (23 lines at 2e10ebe), its entries citing :18 as of their writing; carat/domain/cmdline_menu.rb:1 to :67 (67 lines at 2e10ebe), its entries citing :28 as of their writing; carat/domain/color_depth.rb:1 to :25 (25 lines at 2e10ebe); carat/domain/command.rb:1 to :32 (32 lines at 2e10ebe), its entries citing :12, :187 as of their writing; carat/domain/comments.rb:1 to :100 (100 lines at 2e10ebe); carat/domain/completion_list.rb:1 to :43 (43 lines at 2e10ebe), its entries citing :21, :222, :592, :595 as of their writing; carat/domain/completion_menu.rb:1 to :116 (116 lines at 2e10ebe), its entries citing :37, :57, :88, :521 as of their writing; carat/domain/control_text.rb:1 to :148 (148 lines at 2e10ebe), its entries citing :27, :28, :34 as of their writing; carat/domain/decoded_line.rb:1 to :122 (122 lines at 2e10ebe), its entries citing :15, :91 as of their writing; carat/domain/definition_request.rb:1 to :126 (126 lines at 2e10ebe), its entries citing :34 as of their writing; carat/domain/delimited_pattern.rb:1 to :63 (63 lines at 2e10ebe), its entries citing :42 as of their writing; carat/domain/diagnostic_list.rb:1 to :39 (39 lines at 2e10ebe), its entries citing :8, :260 as of their writing; carat/domain/display_width.rb:1 to :199 (199 lines at 2e10ebe), its entries citing :37, :66, :148 as of their writing; carat/domain/docs_text.rb:1 to :147 (147 lines at 2e10ebe), its entries citing :83, :111 as of their writing; carat/domain/ex_range.rb:1 to :231 (231 lines at 2e10ebe), its entries citing :46, :51, :151 as of their writing; carat/domain/filetype.rb:1 to :86 (86 lines at 2e10ebe), its entries citing :8, :13, :29 as of their writing; carat/domain/float_layer.rb:1 to :128 (128 lines at 2e10ebe), its entries citing :10, :76 as of their writing; carat/domain/float_spec.rb:1 to :79 (79 lines at 2e10ebe), its entries citing :57, :61 as of their writing; carat/domain/folds.rb:1 to :458 (458 lines at 2e10ebe), its entries citing :21, :316 as of their writing; carat/domain/frame.rb:1 to :405 (405 lines at 2e10ebe), its entries citing :36 as of their writing; carat/domain/fuzzy_match.rb:1 to :179 (179 lines at 2e10ebe), its entries citing :32, :48, :69 as of their writing; carat/domain/global_args.rb:1 to :38 (38 lines at 2e10ebe), its entries citing :33 as of their writing; the security entry, first in the task: ## Bidi and zero-width format characters reach the terminal raw
- Accepted when: each of the 44 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_*.rb row on the entity (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 24 backlog files (44):
  From docs/backlog/carat/domain/buffer_words.rb.md (4):

  ## BufferWords repeats the menu's cap and exposes more than it needs

  - Where: `carat/domain/buffer_words.rb` at eb0b1ae: `LIMIT = 200` (line 24) repeats `CompletionList::LIMIT`; `done?` (line 52) is public though only `BufferWords` calls it; `collect` (line 38) on a `Struct` subclass shadows `Enumerable#collect`, which `Struct` includes, with an unrelated signature. Quality advisories in `word-completion`.
  - Why it matters: the two caps can drift so the scan keeps more or fewer words than the menu shows; the public `done?` widens the surface the backlog already trims; a reader expecting `Enumerable#collect` meets a different method, and a later caller of the block form gets the wrong one.
  - Fix outline: use `CompletionList::LIMIT` in `done?` and `scan_line` and drop the constant; move `done?` under `private` and drop it from its map entry; rename `collect` (for example `gather` or `scan_from`) in `CompleteWord` and the map. Queued in `completion-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## BufferWords slices every match before the duplicate check

  - Where: `take` in `carat/domain/buffer_words.rb` line 133 at eb0b1ae. Quality advisory in `word-completion`.
  - Why it matters: the byteslice of every match is allocated before it is compared with the kept words, so an empty prefix over a large buffer allocates one string per word occurrence up to the byte bound, though few of them are new.
  - Fix outline: compare the candidate's bytes against the kept words before slicing, or bound the duplicate case, with a benchmark row for Ctrl-N on an empty prefix over a large buffer. Queued in `completion-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## Keyword completion skips the word right after the cursor on an empty prefix

  - Where: `carat/domain/buffer_words.rb` line 64 at 8f486e0, where the scan of the cursor's line starts at `start + 1` and the final `0...start` slice ends before `start`. Quality advisory in `word-completion`.
  - Why it matters: with no word before the cursor, the word starting at the cursor column is never offered from that spot, though the completion spec says every word matches with an empty prefix.
  - Fix outline: scan from `start` rather than `start + 1` when the prefix is empty (or narrow the spec wording to match Neovim), with a table row for a cursor placed before a word. Queued in `completion-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## Ctrl-N and Ctrl-P scan unlisted buffers

  - Where: `carat/domain/buffer_words.rb:45` skips only scratch buffers, against its class comment (line 11). Periodic quality advisory at d0d783c.
  - Why it matters: Neovim's 'complete' `b` scans only listed buffers; words from buffers a jump left unlisted leak into completion.
  - Fix outline: skip buffers that are not listed, with a `test/editor_word_completion.rb` row after a replace jump. Queue item `buffer-list-tidy`.
  - Also: test/editor_word_completion.rb
  - Category: editor
  - Added: 2026-11-11

  From docs/backlog/carat/domain/cell.rb.md (1):

  ### Cell is a Struct though never changed
  - Location: carat/domain/cell.rb:8
  - Why: an immutable value view, which CLAUDE.md makes a Data subclass. Folded into ui-code-tidy.
  - Fix: make it a Data subclass of code, width, hl.
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/change_record.rb.md (1):

  ## ChangeRecord#delta and UndoTree#redo_seq have no production caller

  - Where: `carat/domain/change_record.rb:18`, `carat/domain/undo_tree.rb:179` (periodic quality at 5722559).
  - Why it matters: dead code read only by `test/domain_edits.rb` and `test/domain_undo_tree.rb`, and the map lists `redo_seq` as API.
  - Fix outline: drop both, assert the record's removed and inserted lengths and the redo path in the tests, and remove `redo_seq` from area 9 of the map.
  - Also: carat/domain/undo_tree.rb, test/domain_edits.rb, test/domain_undo_tree.rb
  - Category: editor
  - Added: 2026-11-07

  From docs/backlog/carat/domain/cmdline_menu.rb.md (1):

  ### CmdlineMenu#initialize repeats every assignment of clear (sprint-25 review quality)
  - Location: `carat/domain/cmdline_menu.rb:28`
  - Why: the constructor and `clear` hold the same assignments, so a new member must be added twice.
  - Fix: call `clear` after `super()`; accepted when `make types` shows every member still pinned and the tests pass.
  - Category: quality

  From docs/backlog/carat/domain/color_depth.rb.md (1):

  ### TERM=xterm is detected as 256 colors
  - Location: `carat/domain/color_depth.rb` (`BASIC_TERMS`)
  - Why: the brief and `docs/design.md` speak of 16 colors under xterm's default colors, but only `xterm-color` and the other listed names reach 16 colors, so a plain `xterm` gets 256-color sequences; the smoke case checks `xterm-color` for 16 colors and `xterm` for 256
  - Fix: keep the list (a real xterm shows 256 colors) and say so in `docs/design.md`, or list `xterm` when its `COLORTERM` is empty
  - Also: docs/design.md
  - Category: editor
  - Added: 2026-11-24

  From docs/backlog/carat/domain/command.rb.md (1):

  ## Command has methods but no member pins

  - Where: `carat/domain/command.rb` line 12, worked around in `Operate#big?` at `carat/use_cases/operate.rb` lines 187 to 189, at 38628bb (periodic quality). In the backlog items of the queue.
  - Why it matters: the unpinned action forces a `.to_s` and a comment at its caller.
  - Fix outline: pin each member and drop the workaround.
  - Also: carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/domain/comments.rb.md (1):

  ### Comments.toggle copies a row's indent up to four times

  - Location: `carat/domain/comments.rb`, `toggle`, `blank?`, and `commented?`.
  - Why: each helper calls `Buffer#indent_of`, which copies the leading blanks, so a toggle allocates up to four strings per row; one toggle runs per command and is no hot path, so it was left in the comment-operator change (quality self-review).
  - Fix: compute the indent width once per row in `toggle` and pass it to `blank?`, `commented?`, and `uncommented`.
  - Category: editor
  - Added: 2026-11-21

  From docs/backlog/carat/domain/completion_list.rb.md (1):

  ## CompletionList#add returns a bool nobody reads

  - Where: `carat/domain/completion_list.rb` line 21 (`add`), the `add` exemption in `test/lint.rb` line 222, which `BOOL_COMMANDS` gives for `FloatLayer`, and the caller `carat/adapters/json_rpc_language_gateway.rb` line 595, which re-checks `LIMIT` at line 592, at 31919d9. Periodic quality at cd87445 and 847851d. Queue item `completion-tidy`.
  - Why it matters: an unread result invites a caller to rely on it and hides behind an exemption whose reason is about floats.
  - Fix outline: break on a false `add` and drop the gateway's check, or make `add` return nothing, and word the exemption for what remains.
  - Also: test/lint.rb, carat/adapters/json_rpc_language_gateway.rb
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/carat/domain/completion_menu.rb.md (3):

  ## CompletionMenu cleans every candidate the gateway already cleaned

  - Where: `carat/domain/completion_menu.rb` line 57 at cd87445 (`fill` runs `CompletionItem.from_source` over items `json_rpc_language_gateway.rb` line 521 built with it). Periodic quality at cd87445.
  - Why it matters: up to 200 items are cleaned twice per new word, two boundaries owning one rule.
  - Fix outline: clean at one boundary, the doubles doing the same. Queued in `completion-tidy`.
  - Category: ide
  - Added: 2026-11-07

  ## CompletionMenu#chosen repeats the chosen index

  - Where: `chosen` in `carat/domain/completion_menu.rb` line 88 at 925d759, which repeats `matches[selected]` beside the new `chosen_index`. Quality advisory in `completion-docs`.
  - Why it matters: two spellings of the same choice can drift.
  - Fix outline: answer `candidates.at(chosen_index)`. Queued in `completion-docs-tidy`.
  - Category: ide
  - Added: 2026-11-07

  ## CompletionMenu's constructor repeats clear

  - Where: `carat/domain/completion_menu.rb` lines 37 to 45 against 96 to 103 at b0dd342. Periodic quality. Queued in `completion-docs-tidy`.
  - Why it matters: a new member must be reset in two places.
  - Fix outline: set the two lists in the constructor, then call `clear`.
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/carat/domain/control_text.rb.md (1):

  ## ControlText.cleaned is public with a flag argument

  - Where: `ControlText.cleaned` in `carat/domain/control_text.rb` (line 28 at 38d8c47), used only by `strip` and `line`; also `RAW_LIMIT` declared between methods (line 27 at 5722559) and the helpers `sequence_end` and `string_end` left public (`without_sequences` is now called by `MarkdownText.rows`, line 34, so it stays public). Quality advisory at `diagnostics-display`, periodic quality at 5722559.
  - Why it matters: a public module function taking a bool flag invites callers outside the module to depend on a helper of its two entry points, and the other helpers and the constant's place read as API.
  - Fix outline: mark `cleaned`, `sequence_end`, and `string_end` `private_class_method`, and move `RAW_LIMIT` beside `REPLACEMENT` at the top.
  - Category: editor
  - Added: 2026-11-07

  From docs/backlog/carat/domain/decoded_line.rb.md (3):

  ## Illegal bytes are drawn as U+FFFD, not as hexadecimal markers

  - Where: `DecodedLine.decode` and `FramePresenter#paint_text` (`carat/domain/decoded_line.rb`, `carat/adapters/frame_presenter.rb`); `utf8-input-safety` draws each byte outside a well-formed UTF-8 sequence as one U+FFFD cell.
  - Why it matters: Neovim shows such a byte as a four-cell `<xx>` marker, so two lines that differ only in an illegal byte look alike here, and the byte cannot be read from the screen.
  - Fix outline: decode an illegal byte to a code that keeps the byte (for example a private marker range), draw it as `<xx>` the way the C1 markers are drawn, measure it as four cells in `DecodedLine`, `DisplayWidth`, and the cursor placement, and add rows to `test/domain_utf8.rb` and `test/adapters_frame_presenter.rb`.
  - Also: carat/adapters/frame_presenter.rb, test/domain_utf8.rb, test/adapters_frame_presenter.rb
  - Category: editor
  - Added: 2026-11-03

  ### Four display methods are dead code
  - Location: carat/domain/decoded_line.rb:91 (cells); carat/adapters/painted_rows.rb:107 (syntax_at); carat/domain/frame.rb:129 (clear); carat/plugins/explorer/tree.rb:38 (marked)
  - Why: nothing calls them. Folded into ui-code-tidy.
  - Fix: remove them.
  - Also: carat/adapters/painted_rows.rb, carat/domain/frame.rb, carat/plugins/explorer/tree.rb
  - Category: editor
  - Added: 2026-11-17

  ### DecodedLine and Cell are immutable Structs

  - Location: carat/domain/decoded_line.rb:15, carat/domain/cell.rb:8 (sweep, quality).
  - Why: documented as never changed after built, yet Structs, while CLAUDE.md makes immutable values Data subclasses.
  - Fix outline: make them Data, or record why the hot path needs a Struct.
  - Also: carat/domain/cell.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/definition_request.rb.md (1):

  ## DefinitionRequest's OWNER comment names a view it no longer makes

  - Where: `carat/domain/definition_request.rb` line 34, the comment on `OWNER`. Quality advisory in `gd-ghost-tab`.
  - Why it matters: it still says the owner holds the read-only views of files outside the project, but since `gd-ghost-tab` an outside target opens as a read-only file buffer, so a reader looks for scratch views that no longer exist.
  - Fix outline: say the owner holds the scratch buffers of the peek float and the pick list.
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/domain/delimited_pattern.rb.md (1):

  ### DelimitedPattern.typed is an alternate constructor not named from_x (sprint-15 review quality)

  - Location: carat/domain/delimited_pattern.rb:42; callers find_match.rb:73, preview_search.rb:40.
  - Why: the naming rule names an alternate constructor from_x.
  - Fix outline: rename it from_prompt(text, forward) at both callers; cut stays public.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/diagnostic_list.rb.md (1):

  ## DiagnosticList and CompletionList are plain classes

  - Where: `carat/domain/diagnostic_list.rb` line 260 and `carat/domain/completion_list.rb` line 8, at b76b722. Periodic quality. Queue item `diagnostics-tidy`.
  - Why it matters: CLAUDE.md makes mutable lists `Struct` records; the entry on `FloatLayer` is the same case.
  - Fix outline: make them `keyword_init` `Struct` records with a pinned items member, or record in `docs/architecture.md` why item lists are behavior classes.
  - Also: carat/domain/completion_list.rb, CLAUDE.md, docs/architecture.md
  - Category: ide
  - Added: 2026-11-09

  From docs/backlog/carat/domain/display_width.rb.md (4):

  ## Bidi and zero-width format characters reach the terminal raw

  - Where: `carat/domain/display_width.rb` line 66 (`control?` and `code_cells`), at 31919d9; reached from buffer text, server text, and names through `carat/adapters/frame_presenter.rb`. Periodic security Medium (5). Queue item `bidi-controls`.
  - Why it matters: U+200B to U+200F, U+202A to U+202E, U+2060 to U+2069, U+FEFF, and U+061C count as one cell and are written raw, so a hostile file can reorder the shown code on a bidi-rendering terminal (Trojan Source) or desync columns.
  - Fix outline: treat them as controls, shown as a visible placeholder in buffer text and dropped from control-stripped text, with `test/domain_utf8.rb` and `test/editor_screen.rb` rows per source.
  - Also: carat/adapters/frame_presenter.rb, test/domain_utf8.rb, test/editor_screen.rb
  - Category: security
  - Added: 2026-11-09

  ## DisplayWidth.bytes_within is public for one caller

  - Where: `DisplayWidth.bytes_within` in `carat/domain/display_width.rb` line 148, called only by `cut` and a test, at 6141633. Quality advisory of `palette-pad-crash`. Queue item: backlog items, needless public methods.
  - Why it matters: needless public surface, the same kind as the entry Seven more methods are public with no outside caller.
  - Fix outline: move the stray-byte rows of its test to `cut` and make `bytes_within` private to `DisplayWidth`.
  - Category: editor
  - Added: 2026-11-09

  ### Dead display helpers

  - Location: carat/domain/display_width.rb:37, carat/adapters/frame_presenter.rb:316 and :321, carat/domain/frame.rb:62 (sprint-4 sweep, quality).
  - Why: DisplayWidth.of_char has no caller; display_col and display_width serve one test; Frame#index serves one test while every method inlines it; the map lists them.
  - Fix: delete them, move the tests to DisplayWidth.column, update the map (code_cells in of_char's place).
  - Also: carat/adapters/frame_presenter.rb, carat/domain/frame.rb
  - Category: editor
  - Added: 2026-11-14

  ### Soft hyphen and other invisible code points stay raw
  - Location: `carat/domain/display_width.rb` `format_char?`
  - Why: U+00AD, U+180E, and U+034F take no cell or an uncertain one in some terminals; the set follows Vim's plus the finder's, so they are not marked
  - Fix: add them to `format_char?` after checking how Neovim draws each, with a row in the width table
  - Category: editor
  - Added: 2026-11-24

  From docs/backlog/carat/domain/docs_text.rb.md (1):

  ## Documentation formatting scans every token quad per row

  - Where: `tokens_of` in `carat/domain/docs_text.rb` line 111 (per row, from styles) and `copy_spans` at line 83 (per wrapped piece), at the `quick-docs-styles` change. Quality advisory in `quick-docs-styles`.
  - Why it matters: formatting costs rows times spans, up to 100 rows times thousands of token quads, on every completion selection change.
  - Fix outline: walk the quads once with a cursor, since `wrap` appends them in row order, or keep a per-row start index.
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/domain/ex_range.rb.md (3):

  ## spinel-rebump quality advisory at carat/domain/ex_range.rb:46

  Tests beside every behavior change: the new `Utf8.boundary` calls in `ExRange` and `MarkdownText` (`carat/domain/markdown_text.rb:53` and `:277`) have no test row, so dropping one brings the `IndexError` back unseen on text that is not UTF-8. Fix outline: add a row each, an ex range with a 0x80 after a comma and a markdown body with a 0x80 after a newline and after a `](`.
  - Also: carat/domain/markdown_text.rb
  - Category: editor
  - Added: 2026-11-14

  ### A range alone past the last line gives E16
  - Location: carat/domain/ex_range.rb:51
  - Why: :99 on five lines is refused, but Neovim and docs/compatibility.md move to the last line, E16 only before a command. Folded into core-correctness-b.
  - Fix: clamp the last address in ExecuteEx#go_to, with a row in test/editor_cmdline.rb.
  - Also: docs/compatibility.md, test/editor_cmdline.rb
  - Category: editor
  - Added: 2026-11-17

  ### ExRange resolve answers E16 for an implicit offset Neovim reads (vim-line-commands-b quality)
  - Location: carat/domain/ex_range.rb:151
  - Why: resolve now answers E16 for a range piece Neovim reads as an implicit offset (`.5`, `$ 1`, `. 5`), where it answered Not implemented before, since unread? counts only + - ; / ? ' and bare digit runs; a behavior change without its test.
  - Fix: treat an address base (. or $) followed by digits or blanks as unread too, and add a domain_ex_range row for `.5d`.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/domain/filetype.rb.md (4):

  ### Filetype cuts names by hand and slices by character

  - Location: carat/domain/filetype.rb:29 and :81 (sprint-4 sweep, quality).
  - Why: from_name repeats Paths.basename and FileIcons.file_type; program_type slices by character with a byte count.
  - Fix: Paths.basename and one extension helper; byteslice.
  - Category: editor
  - Added: 2026-11-14

  ### Two file-name classifiers (architecture-review R2)

  Location: `carat/domain/filetype.rb:8-11` (`EXTENSIONS`, `NAMES`) and `carat/plugin_api.rb:424-481` (`FileIcons::NAMES`, `file_type`). Why: both map a name or extension to a kind (`rb` to `ruby` in each), so a new language is added twice and the two can disagree. Fix outline: one table in `carat/plugin_api.rb` (rank 0) that `Filetype` reads, the icon-only names apart, or `FileIcons` taking the filetype the host already detected.
  - Also: carat/plugin_api.rb
  - Category: editor
  - Added: 2026-11-15

  ### config.ru in NAMES is dead, since the ru extension at carat/domain/filetype.rb:13 (sprint-30 sweep quality, note 81)

  - Location: carat/domain/filetype.rb:13
  - Why: config.ru in NAMES is dead, since the ru extension already maps to ruby; and the core table hard-codes Ruby extensions, names, and shebang programs while plugins declare filetypes, so a language plugin needs a core edit
  - Fix: drop config.ru, and record a backlog item to let a manifest declare its extensions
  - Category: editor
  - Added: 2026-11-23

  ### NAMES entry config.ru is redundant with EXTENSIONS ru at carat/domain/filetype.rb:13 (sprint-32 sweep quality, note 43)
  - Location: carat/domain/filetype.rb:13
  - Why: NAMES entry config.ru is redundant with EXTENSIONS ru
  - Fix: drop it
  - Category: quality

  From docs/backlog/carat/domain/float_layer.rb.md (2):

  ## FloatLayer is a plain class among the mutable records

  - Where: `carat/domain/float_layer.rb` line 10 at 803fe6e. Periodic quality advisory.
  - Why it matters: `CLAUDE.md` makes mutable records `Struct` subclasses with pinned members; `TabPage`, `TabList`, `LastFind`, and `StatusSlots` follow it, `FloatLayer` does not.
  - Fix outline: a `Struct` with `floats` and `focus` pinned, readers and `self.member =` writers, built with keywords in `TabPage`. Queued in `float-placement`.
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-07

  ### FloatLayer#close drops a float without dropping its folds. A zf in a (sprint-20 sweep quality, float_layer.rb:76)

  - Location: `carat/domain/float_layer.rb:76`
  - Why: FloatLayer#close drops a float without dropping its folds. A zf in a focused float (Operate#fold goes through state.window, which is the focused float) leaves a fold list the buffer keeps tracking and shifting after :q, float.close, or :tabclose. This breaks the windows spec rule that closing a window drops its folds
  - Fix: call window.drop_folds on the float's window before delete_at in close (BufferList#close_tab should do the same for the page's floats), and add an editor_folds row that runs zf in a float, closes it, and expects fold_lists to be empty
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/float_spec.rb.md (2):

  ## offset_refusal reassigns bad and compares abs (float-placement, quality advisory)

  - Where: `carat/domain/float_spec.rb:57`, `offset_refusal`.
  - Why it matters: simplicity: it picks the bad value by reassigning bad and compares row.abs, which is clever and overflows at the minimum integer.
  - Fix outline: check each bound directly (row < -OFFSET_MAX or row > OFFSET_MAX, then col) and return the message for the first out of range.
  - Category: editor
  - Added: 2026-11-14

  ### FloatSpec writes its offset bound test twice
  - Location: carat/domain/float_spec.rb:61
  - Why: duplication: the bound test 'x >= -OFFSET_MAX && x <= OFFSET_MAX' is written twice (lines 61-62), where the design names one outside?(value) helper.
  - Fix: add the class predicate outside?(value) and call it for row and bad.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/folds.rb.md (2):

  ### The closed fold's text is not the design's chevron and count
  - Location: carat/domain/folds.rb:316 to :326 (`label`, Neovim's `+--N lines: text` filled with FILL), against docs/design.md:75 and :76 (a faint `▸` for a fold's closed gap, a dim `⋯ 12 lines` count).
  - Why: folded-row paints the row in its own dim group, `Folded`, as the brief asks, but the text still differs from the binding look, and docs/design.md section 7 lists no Known drift row for it.
  - Fix: decide the fold text (keep Neovim's default or draw `▸ first line ⋯ N lines`), then change `Folds#label` and its scenarios in openspec/specs/folds/spec.md and the whitespace-marks test; or add the gap to the Known drift table with its closing item.
  - Also: docs/design.md, openspec/specs/folds/spec.md
  - Category: editor
  - Added: 2026-11-22

  ### The fold label's fill is not ASCII under option.icons ascii and NO_COLOR
  - Location: carat/domain/folds.rb:21 (`FILL = "·"`), used by `label` at :316; the frame presenter's ascii switch at carat/adapters/frame_presenter.rb:244 does not reach it.
  - Why: an ascii frame elsewhere holds no byte above 127 (test/adapters_frame_presenter.rb, the ascii frame check), but a closed fold's row still draws U+00B7 there, and under NO_COLOR, which asks for ASCII glyphs.
  - Fix: pass the ascii flag to the label (or a fill string) and fill with `-` as Neovim's `fillchars` fold default does; a test drawing a closed fold under `option.icons ascii` asserting no byte above 127.
  - Also: carat/adapters/frame_presenter.rb, test/adapters_frame_presenter.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/domain/frame.rb.md (1):

  ### Frame, status bar, and screen presenter repeats

  - Location: carat/domain/frame.rb:36, carat/adapters/status_bar.rb:1 and :47, carat/adapters/screen_presenter.rb:193 (sprint-4 sweep, quality).
  - Why: Frame::REPLACEMENT repeats Utf8::REPLACEMENT; an unused plugin_api require; NO_NAME defined in four files (also tab_bar.rb:22, winbar.rb:18, list_buffers.rb:20); two loops inline same_cell?.
  - Fix: one constant each, drop the require, call same_cell? unless a bench shows a cost.
  - Also: carat/adapters/status_bar.rb, carat/adapters/screen_presenter.rb
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/fuzzy_match.rb.md (3):

  ## Fuzzy completion matching reuses letters and matches a word of underscores

  - Where: `Carat::Domain::FuzzyMatch` in `carat/domain/fuzzy_match.rb` (line 32 at 334d899), where each part's anchor is searched only after the previous part's anchor. Quality advisory in `completion`.
  - Why it matters: a later part can reuse letters the previous part already matched, so `fa_a` matches `file_a` with one `a`, and a typed word of only underscores matches every candidate, which fills the popup with noise.
  - Fix outline: start the next part's anchor search after the previous part's last matched byte and answer -1 when the pattern has no letters, with a table row for each in `test/domain_fuzzy_match.rb`.
  - Also: test/domain_fuzzy_match.rb
  - Category: editor
  - Added: 2026-11-07

  ### carat/domain/fuzzy_match.rb:48 positions duplicates the score walk

  Duplication: positions repeats score's part loop and follow's inner walk byte for byte, so the two can drift apart. Fix: one private walk that fills an optional positions list and returns the runs, score and positions both calling it.
  - Category: editor
  - Added: 2026-11-14

  ### carat/domain/fuzzy_match.rb:69 positions matches multibyte queries by byte

  Correctness, pre-existing and outside this change's fix: positions compares bytes, so a multibyte query's continuation bytes can match inside another character and FollowPalette#mark then paints that character ("日" on "本語日" matches E6 in 本 and 97 A5 in 日, marking both). Fix: step the word by whole characters (Domain::Utf8.size_at) and compare each query character's bytes as a unit, with a FuzzyMatch test of such a word.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/global_args.rb.md (1):

  ### GlobalArgs.parse keeps a blank-only check no caller can reach
  - Location: carat/domain/global_args.rb:33
  - Why: the only caller passes ExCommand#literal, which already has its leading blanks removed, so a blank-only text never arrives and text.strip.empty? acts as text.empty?; the comment states a rule that no test covers. Left in place because removing it would change what a direct call of GlobalArgs.parse with " " returns.
  - Fix: keep text.empty? and drop the blank-only clause from the comment, or add a test/domain_global.rb row for a blank-only text.
  - Also: test/domain_global.rb
  - Category: editor
  - Added: 2026-11-18

## Task 2: The domain's backlog, files h to q, is triaged and its live entries fixed

- Source: 18 backlog files, 42 entries: docs/backlog/carat/domain/hover_request.rb.md (4); docs/backlog/carat/domain/json.rb.md (2); docs/backlog/carat/domain/jump_list.rb.md (1); docs/backlog/carat/domain/key.rb.md (1); docs/backlog/carat/domain/key_notation.rb.md (1); docs/backlog/carat/domain/keymap_node.rb.md (1); docs/backlog/carat/domain/language_server.rb.md (1); docs/backlog/carat/domain/last_change.rb.md (5); docs/backlog/carat/domain/last_search.rb.md (2); docs/backlog/carat/domain/layout.rb.md (5); docs/backlog/carat/domain/line_splice.rb.md (1); docs/backlog/carat/domain/markdown_text.rb.md (3); docs/backlog/carat/domain/message_history.rb.md (1); docs/backlog/carat/domain/messages.rb.md (2); docs/backlog/carat/domain/notices.rb.md (3); docs/backlog/carat/domain/options.rb.md (5); docs/backlog/carat/domain/palette.rb.md (2); docs/backlog/carat/domain/plugin_ui.rb.md (2); docs/queue-backlog.md Pool item 10, `lsp-gateway-split` (its sweep 44, hover_request.rb's entry, its last part; it leaves the queue, its line `lsp-gateway-split` (44, estimated large)), Pool item 5, `messages-tidy-b` (its sweep 5, message_history.rb's entry) and `comment-wrap-tidy` (its sweep 6, notices.rb's, and 58, options.rb's), here, the lines narrowed; docs/queue-feature.md Pool item 12, `insert-copy` (last_change.rb's entry here, plugin_events.rb's in sweep five; it leaves the queue)
- Heading: ## The request records copy waiting? and the language predicate; ### Language-service asks have no port (architecture-review H1); ### HoverRequest and DefinitionRequest repeat their members (sprint-16 sweep quality); ### the LSP request records (hover, definition, completion, signature, symbol) repeat at carat/domain/hover_request.rb:72 (sprint-32 sweep quality, note 44); ## Json.pretty_generate has no production caller; ### Json repeats the plain byte predicate (sprint-16 sweep quality); ## A backlog entry still names a fixed JumpList#step defect; ### Key::CTRL_H is unused; ## Key codes matched with case/when beside same-named String and Symbol constants; ## menu-hints quality advisory at carat/domain/keymap_node.rb:76; ## The language server client has loose ends; ## A long insert copies its typed text on every key; ## LastChange#resumed? changes state; ### Dead requires (sprint-20 sweep quality, last_change.rb:2); ### Naming (sprint-20 sweep quality, last_change.rb:175); ### requires display_width, which it never names; also unused: carat/domain/last_change.rb:2 at carat/use_cases/visual/extend_visual.rb:6 (sprint-30 sweep quality, note 30); ## Public helpers no other file calls; ## LastSearch keeps the pattern twice; ## A refused panel still regroups the root row; ## Layout#fixed_width? has no production caller; ## Layout's split and attach copy the inner-split block; ## The left and right window keys ignore the gutter and display columns; ### Layout#close frees a window without untracking its folds; ## Line edits on very large buffers move the rest of the line array; ### MarkdownText.parse finds a line end inline beside line_end; ### MarkdownText.parse runs the marker scan twice per line; ### Cut_point and carat/domain/markdown_text.rb (sprint-20 sweep quality, process_runner.rb:155); ### the levels INFO, WARNING, and ERROR stay on MessageHistory, which at carat/domain/message_history.rb:10 (sprint-32 sweep quality, note 5); ### messages.rb names ControlText without requiring it; ### Unsaved_buffer calls ControlText.caret with no require_relative of (sprint-20 sweep quality, messages.rb:21); ### the class comment says each notice is a one-line text at carat/domain/notices.rb:6 (sprint-32 sweep quality, note 6); ### The message history rule is spelled twice and differs for an error of several lines at carat/domain/notices.rb:38 (sprint-32 review quality); ### Comment lines the sprint's edits left past the wrap width at carat/domain/notices.rb:9 (sprint-32 review quality); ## The background option's values are bare literals; ### wrap and clipboard are still accepted and dropped by the configuration; ### KINDS, problem, assign, and value_of are four parallel lists at carat/domain/options.rb:98 (sprint-26 sweep quality, note 7); ### listchar_code scans to the comma by hand at carat/domain/options.rb:234 (sprint-28 sweep quality, note 9); ### the class comment grew by insertions and now breaks lines at carat/domain/options.rb:17 (sprint-32 sweep quality, note 58); ## Palette resets its members in two places; ### Palette#start repeats initialize's resets; ## PluginUi keeps each segment in three structures; ## Four comments of bars break their file's wrap width
- Where: carat/domain/hover_request.rb:1 to :84 (84 lines at 2e10ebe), its entries citing :3, :72, :79, :81, :94, :204 as of their writing; carat/domain/json.rb:1 to :495 (495 lines at 2e10ebe), its entries citing :36, :469 as of their writing; carat/domain/jump_list.rb:1 to :106 (106 lines at 2e10ebe), its entries citing :59, :3367 as of their writing; carat/domain/key.rb:1 to :95 (95 lines at 2e10ebe), its entries citing :14 as of their writing; carat/domain/key_notation.rb:1 to :196 (196 lines at 2e10ebe), its entries citing :143 as of their writing; carat/domain/keymap_node.rb:1 to :94 (94 lines at 2e10ebe), its entries citing :76 as of their writing; carat/domain/language_server.rb:1 to :82 (82 lines at 2e10ebe), its entries citing :11, :35, :82 as of their writing; carat/domain/last_change.rb:1 to :185 (185 lines at 2e10ebe), its entries citing :2, :117, :137, :175 as of their writing; carat/domain/last_search.rb:1 to :118 (118 lines at 2e10ebe), its entries citing :16, :96, :99, :111, :185 as of their writing; carat/domain/layout.rb:1 to :645 (645 lines at 2e10ebe), its entries citing :153, :229, :250, :265, :297, :299, :385 as of their writing; carat/domain/line_splice.rb:1 to :166 (166 lines at 2e10ebe); carat/domain/markdown_text.rb:1 to :1108 (1,108 lines at 2e10ebe), its entries citing :75, :114, :123, :133, :366 as of their writing; carat/domain/message_history.rb:1 to :56 (56 lines at 2e10ebe), its entries citing :10 as of their writing; carat/domain/messages.rb:1 to :65 (65 lines at 2e10ebe), its entries citing :18, :21 as of their writing; carat/domain/notices.rb:1 to :107 (107 lines at 2e10ebe), its entries citing :6, :9, :38 as of their writing; carat/domain/options.rb:1 to :520 (520 lines at 2e10ebe), its entries citing :17, :45, :98, :234 as of their writing; carat/domain/palette.rb:1 to :109 (109 lines at 2e10ebe), its entries citing :31, :58 as of their writing; carat/domain/plugin_ui.rb:1 to :123 (123 lines at 2e10ebe), its entries citing :6, :7, :12, :15, :61, :63 as of their writing
- Accepted when: each of the 42 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_*.rb row on the entity (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 18 backlog files (42):
  From docs/backlog/carat/domain/hover_request.rb.md (4):

  ## The request records copy waiting? and the language predicate

  - Where: `carat/domain/hover_request.rb` line 79, `completion_request.rb` line 94, `completion_docs.rb` line 81, and `signature_request.rb` line 204 under `carat/domain/`, at b76b722. Periodic quality. Queue item `lsp-client-tidy`.
  - Why it matters: four records repeat the same serial members, `waiting?`, and the languages predicate, and drift apart.
  - Fix outline: fold them into the one request record the entry on the gateway's two timeout paths plans, or a domain concern.
  - Category: ide
  - Added: 2026-11-09

  ### Language-service asks have no port (architecture-review H1)

  Location: `carat/domain/hover_request.rb`, `definition_request.rb`, `signature_request.rb`, `symbol_request.rb`, `completion_request.rb`; `carat/adapters/editor_assembly.rb` (the `hover`, `definition`, `symbols`, `signature` readers); `docs/architecture.md` section 5.3. Why: completion goes through `CompletionPort` while hover, definition, signature help, and document symbols go through mutable domain records the use cases and `JsonRpcLanguageGateway` both write, two mechanisms for one job; the records hold protocol bookkeeping (request in flight, deadline, serial), so the domain carries adapter state and a second backend or double must mimic the mutations. Fix outline: one `LanguageAskPort` (ask by kind and anchor, answer by kind, `waiting?`) or the `CompletionPort` shape per ask; domain records keep the anchor and answer, the gateway the ids and deadlines; one double for every ask.
  - Also: carat/adapters/editor_assembly.rb, docs/architecture.md
  - Category: ide
  - Added: 2026-11-15

  ### HoverRequest and DefinitionRequest repeat their members (sprint-16 sweep quality)

  - Location: carat/domain/hover_request.rb:3, carat/domain/definition_request.rb:3.
  - Why: the anchor, want, sent, sent_id, language, deadline, languages members and at?, waiting?, offers? predicates are copied.
  - Fix outline: a domain concern for the cursor-anchored ask, or one record both hold. Pool item `lsp-tidy`.
  - Also: carat/domain/definition_request.rb
  - Category: ide
  - Added: 2026-11-18

  ### the LSP request records (hover, definition, completion, signature, symbol) repeat at carat/domain/hover_request.rb:72 (sprint-32 sweep quality, note 44)
  - Location: carat/domain/hover_request.rb:72
  - Why: the LSP request records (hover, definition, completion, signature, symbol) repeat the want, sent, sent_id, languages bookkeeping, waiting? identical in four and the languages predicate under four names (hovers?, offers?, completes?, helps?)
  - Fix: a domain concern per architecture 5.4 with waiting? and one predicate name
  - Category: quality

  From docs/backlog/carat/domain/json.rb.md (2):

  ## Json.pretty_generate has no production caller

  - Where: `carat/domain/json.rb` line 36 at c1b3a12, called only by `test/json.rb` (periodic quality). Queued in item 46, dead methods.
  - Why it matters: dead code the map lists as part of the JSON-RPC library.
  - Fix outline: remove it and its test row, or record why the library keeps it.
  - Also: test/json.rb
  - Category: editor
  - Added: 2026-11-09

  ### Json repeats the plain byte predicate (sprint-16 sweep quality)

  - Location: carat/domain/json.rb:469 (Writer#plain?, Parser#ascii_text?, write_string inline).
  - Why: one predicate in three spellings.
  - Fix outline: one module-level Json.plain_byte? used by all.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/domain/jump_list.rb.md (1):

  ## A backlog entry still names a fixed JumpList#step defect

  - Where: the `docs/backlog.md` entry that says `JumpList#step` pushes before the range check (line 3367 at d0d783c); `carat/domain/jump_list.rb:59-60` now returns early and `test/domain_jump_list.rb:78` pins it. Periodic quality advisory at d0d783c.
  - Why it matters: a stale clause sends a later change after a fixed defect.
  - Fix outline: drop that clause from the entry's fix outline, in the periodic review's backlog step. Queue item `periodic-council`.
  - Also: test/domain_jump_list.rb
  - Category: editor
  - Added: 2026-11-11

  From docs/backlog/carat/domain/key.rb.md (1):

  ### Key::CTRL_H is unused
  - Location: carat/domain/key.rb:14
  - Why: dead code, referenced nowhere in carat/, bin/, or test/. Folded into input-core-tidy.
  - Fix: remove it.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/key_notation.rb.md (1):

  ## Key codes matched with case/when beside same-named String and Symbol constants

  - Where: `carat/domain/key_notation.rb:143` and `:150`, `carat/adapters/key_decoder.rb:60` and `:61` (`Key::DELETE`, `Key::INSERT`).
  - Why it matters: the shape `docs/spinel-notes.md` (Known miscompilations) says the pinned Spinel may fold to false; only the table tests in `test/domain_keys.rb` and `test/adapters_key_decoder.rb` keep it working. Periodic quality, blocking shape.
  - Fix outline: rewrite both lookups as `==` guard returns, as `Mode.visual_kind` does. Queue item `periodic-blockers-b`.
  - Also: carat/adapters/key_decoder.rb, docs/spinel-notes.md, test/domain_keys.rb, test/adapters_key_decoder.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/domain/keymap_node.rb.md (1):

  ## menu-hints quality advisory at carat/domain/keymap_node.rb:76

  Location: `carat/domain/keymap_node.rb:76`. Why: dead code; `ShowKeyHints` no longer shows `+N`, so `KeymapNode#binding_count` has no production caller left (only `test/domain_keymap.rb:262` and the map entry at `docs/codebase-map.md:149`). Fix outline: remove the method, its assertion, and its map mention.
  - Also: test/domain_keymap.rb, docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/language_server.rb.md (1):

  ## The language server client has loose ends

  - Where: at `lsp-diagnostics`: `LanguageServer#words` (`carat/domain/language_server.rb` line 11) is stored and never read; `LspRestartCommandHandler.register(table, services)` (`carat/use_cases/ex/lsp_restart_command_handler.rb` line 35) takes its collaborator positionally; `RpcFramer#refuse` (`carat/domain/rpc_framer.rb` line 82) answers false only for `return refuse`, which needs a `BOOL_COMMANDS` entry in `test/lint.rb`; `json_rpc_language_gateway.rb`, `editor_assembly.rb`, `input_controller.rb`, `lsp_restart_command_handler.rb`, and `process_runner.rb` omit `require_relative` lines for files they name. Quality advisories of `lsp-diagnostics`.
  - Why it matters: dead code, an odd signature, and a lint exemption that exists for an idiom each mislead the next reader; sibling files require what they name.
  - Fix outline: drop `words` or use it for the restart message; `register(table, services:)` with `services: @services` in `EditorAssembly`; make `refuse` void, return false after it, and drop the lint entry; add the missing `require_relative` lines. Queued in `lsp-client-tidy`.
  - Also: carat/use_cases/ex/lsp_restart_command_handler.rb, carat/domain/rpc_framer.rb, test/lint.rb
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/carat/domain/last_change.rb.md (5):

  ## A long insert copies its typed text on every key

  - Where: `carat/domain/last_change.rb` line 117 (add_text) and line 137 (add_action) at c1b3a12 (periodic quality). Queued in `insert-copy`.
  - Why it matters: each typed key rebuilds the session's typed string, so a long insert costs quadratic bytes on the typing hot path.
  - Fix outline: append to a fresh string started per session and hand the '.' register a copy, with a long-insert case and `insert` held at 35.0.
  - Category: editor
  - Added: 2026-11-09

  ## LastChange#resumed? changes state

  - Where: `carat/domain/last_change.rb` line 175 at 38628bb (periodic quality). In the backlog items of the queue.
  - Why it matters: the predicate resets `next_visual`, starts a recording, and sets `recording`, against the rule that a predicate answers a question.
  - Fix outline: a resume step called by `add_text` and `add_action`, and a plain recording check.
  - Category: editor
  - Added: 2026-11-09

  ### Dead requires (sprint-20 sweep quality, last_change.rb:2)

  - Location: `carat/domain/last_change.rb:2`
  - Why: dead requires: position (:2) and display_width (:5) are required but no Position or DisplayWidth is named in the file
  - Fix: drop both require_relative lines
  - Category: editor
  - Added: 2026-11-19

  ### Naming (sprint-20 sweep quality, last_change.rb:175)

  - Location: `carat/domain/last_change.rb:175`
  - Why: naming: the predicate resumed? has side effects (clears next_visual, starts a new mode.insert change, sets recording)
  - Fix: split it into a command that resumes after an arrow key and a plain predicate, or rename it to a command listed in BOOL_COMMANDS
  - Category: editor
  - Added: 2026-11-19

  ### requires display_width, which it never names; also unused: carat/domain/last_change.rb:2 at carat/use_cases/visual/extend_visual.rb:6 (sprint-30 sweep quality, note 30)

  - Location: carat/use_cases/visual/extend_visual.rb:6
  - Why: requires display_width, which it never names; also unused: carat/domain/last_change.rb:2 position and :5 display_width, carat/use_cases/history/walk_history.rb:3 undo_tree, carat/use_cases/completion/show_completion.rb:4 completion_request, carat/use_cases/visual/reselect_visual.rb:4 selection, carat/use_cases/windows/toggle_slot.rb:2 slot, carat/use_cases/actions/completion_handler.rb:3 outcome; and carat/domain/operators.rb requires registers and selection only to reach RegisterEntry and Block
  - Fix: drop the unused requires and require register_entry and block directly
  - Also: carat/use_cases/visual/extend_visual.rb, carat/use_cases/history/walk_history.rb, carat/use_cases/completion/show_completion.rb, carat/use_cases/visual/reselect_visual.rb, carat/use_cases/windows/toggle_slot.rb, carat/use_cases/actions/completion_handler.rb, carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/domain/last_search.rb.md (2):

  ## Public helpers no other file calls

  - Where: `carat/domain/last_search.rb` line 111 (touch), `carat/use_cases/actions/action_table.rb` line 96 (handler_at), `carat/domain/buffer.rb` line 185 (detect_filetype, named on the map's buffer line), at c1b3a12 (periodic quality). Queued in item 46. At 38628bb also `ExTable#count` and the public `handler_at` (`carat/use_cases/ex/ex_table.rb` lines 99 and 104, periodic quality).
  - Why it matters: dead public surface invites callers that bypass the owner.
  - Fix outline: move the three under private and drop detect_filetype from the map line.
  - Also: carat/use_cases/actions/action_table.rb, carat/domain/buffer.rb, carat/use_cases/ex/ex_table.rb
  - Category: editor
  - Added: 2026-11-09

  ## LastSearch keeps the pattern twice

  - Where: `carat/domain/last_search.rb` line 16, at b76b722. Periodic quality. Queue item `search-tidy`.
  - Why it matters: `pattern` always equals `compiled.source`, one fact kept twice.
  - Fix outline: drop the member and read `compiled.source` in `any?` and `recompile`.
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/domain/layout.rb.md (5):

  ## A refused panel still regroups the root row

  - Where: `panel_target` in `carat/domain/layout.rb` line 385 at edaf2c2. Quality advisory in `layout-slots`.
  - Why it matters: the root row's middle children are grouped into a new row before `attach` checks the room, so a panel refused with E36 still leaves the layout restructured with a nested row.
  - Fix outline: check the content's height against the size plus its minimum before grouping, or group only once `attach` would succeed.
  - Category: editor
  - Added: 2026-11-09

  ## Layout#fixed_width? has no production caller

  - Where: `carat/domain/layout.rb` line 297, called only by `test/domain_layout.rb` line 265 and named in `docs/codebase-map.md`, at edaf2c2. Quality advisory in `layout-slots`, raised twice. Raised again at ce6abdb (line 299; periodic quality), queue item `slots-tidy`.
  - Why it matters: close, equalize, and fit use `fixed?`, so the wrapper of `fixed?(id, true)` is dead code kept alive by its test.
  - Fix outline: drop it, test `fixed?(id, true)` instead, and update the layout line of the map.
  - Also: test/domain_layout.rb, docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-09

  ## Layout's split and attach copy the inner-split block

  - Where: `carat/domain/layout.rb` lines 153 to 168 (`split`) and 351 to 368 (`attach`), at 7711421. Periodic quality. Queue item `top-rows`.
  - Why it matters: allocating the split, copying size and rectangle, replacing the target, and reparenting are written twice.
  - Fix outline: one private helper returning the inner id, called by both.
  - Category: editor
  - Added: 2026-11-09

  ## The left and right window keys ignore the gutter and display columns

  - Where: `neighbour` in `carat/domain/layout.rb` line 250 takes the cursor column as `window.col + cursor.col - window.left`. Periodic quality at e49f63d.
  - Why it matters: it mixes a code point index with the display-column scroll and leaves out the gutter, so `<C-w>j` and `<C-w>k` beside vertical splits pick the wrong window with numbers, signs, tabs, or wide characters, unlike Neovim.
  - Fix outline: pass the gutter width and the cursor's display column into the neighbour search, with a row over a numbered window. Queue item: `slots-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ### Layout#close frees a window without untracking its folds
  - Location: carat/domain/layout.rb:229
  - Why: performance; every later edit of the buffer shifts the dead fold record of the closed window (the design accepts the leak).
  - Fix: drop the window's folds where a window is closed, as Window#show does.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/line_splice.rb.md (1):

  ## Line edits on very large buffers move the rest of the line array

  - Where: `Carat::Domain::LineSplice` in `carat/domain/line_splice.rb` and the `lines` array of `Buffer` in `carat/domain/buffer.rb`; a line inserted or deleted goes through Spinel's `insert` or `delete_at`, C loops that move every element after the row.
  - Why it matters: at row 50,000 of 100,000 that move is about 400 KB, about 7 us in a tight loop and more when the cache is cold after a frame render, so `ddP` takes 33 to 36 us per key on 100,000 lines (against a 30 us target) and about 150 to 190 us on 1,000,000 lines, of which the per-key baseline is about 17 us.
  - Fix outline: keep the lines in a gap buffer (a gap at the last edited row, so repeated edits nearby move nothing) or in chunks of a few thousand lines (an edit moves one chunk), behind the same primitives and `line(row)`, with `lines` materialized only for the few callers that need the whole array; to be considered now that `render-core` removed the per-key rendering cost.
  - Also: carat/domain/buffer.rb
  - Category: editor
  - Added: 2026-10-31

  From docs/backlog/carat/domain/markdown_text.rb.md (3):

  ### MarkdownText.parse finds a line end inline beside line_end
  - Location: carat/domain/markdown_text.rb:75 and :192
  - Why: two copies of one byteindex lookup.
  - Fix: call line_end in parse.
  - Category: editor
  - Added: 2026-11-17

  ### MarkdownText.parse runs the marker scan twice per line
  - Location: carat/domain/markdown_text.rb:114 (parse calling flow_key, then marker_end at line 123 or block at line 133)
  - Why: each line's quote markers are scanned once in flow_key and again in marker_end or block, a repeated byte walk per row on reading views of up to 262,144 bytes, though the shared scanner was meant to read a line once.
  - Fix: compute markers(line) once in parse and pass the packed scan to flow_key and block, marker_end becoming marker_stop(scan).
  - Category: editor
  - Added: 2026-11-17

  ### Cut_point and carat/domain/markdown_text.rb (sprint-20 sweep quality, process_runner.rb:155)

  - Location: `carat/drivers/process_runner.rb:155`
  - Why: cut_point and carat/domain/markdown_text.rb:366 (gather) each walk back over UTF-8 continuation bytes to cut text before a character, while Domain::Utf8 holds only the forward boundary
  - Fix: add one Utf8 helper (the largest offset at or below a limit that splits no character, at most three bytes back) and use it in both
  - Also: carat/drivers/process_runner.rb
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/message_history.rb.md (1):

  ### the levels INFO, WARNING, and ERROR stay on MessageHistory, which at carat/domain/message_history.rb:10 (sprint-32 sweep quality, note 5)
  - Location: carat/domain/message_history.rb:10
  - Why: the levels INFO, WARNING, and ERROR stay on MessageHistory, which no longer keeps a level since #332, and Notices, FloatPainter (float_painter.rb:237), and JsonRpcLanguageGateway (json_rpc_language_gateway.rb:1207) name them there
  - Fix: move the three constants to Notices, which stores levels, and update the callers
  - Category: quality

  From docs/backlog/carat/domain/messages.rb.md (2):

  ### messages.rb names ControlText without requiring it

  - Location: carat/domain/messages.rb:18 (sprint-12 review and sweep, quality).
  - Why: unsaved_buffer calls ControlText.caret with no require_relative of control_text, the only file under carat/ doing so; it compiles only through the order of carat.rb.
  - Fix outline: add require_relative "control_text" at the top of messages.rb.
  - Also: carat.rb
  - Category: editor
  - Added: 2026-11-17

  ### Unsaved_buffer calls ControlText.caret with no require_relative of (sprint-20 sweep quality, messages.rb:21)

  - Location: `carat/domain/messages.rb:21`
  - Why: unsaved_buffer calls ControlText.caret with no require_relative of control_text, so it compiles only through carat.rb's order, unlike every other domain file, which requires what it names
  - Fix: add require_relative "control_text"
  - Also: carat.rb
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/notices.rb.md (3):

  ### the class comment says each notice is a one-line text at carat/domain/notices.rb:6 (sprint-32 sweep quality, note 6)
  - Location: carat/domain/notices.rb:6
  - Why: the class comment says each notice is a one-line text, but add shows a text of several lines and only keeps it out of the message history
  - Fix: reword to say a notice may have several lines and only one of one line is kept in the history
  - Category: quality

  ### The message history rule is spelled twice and differs for an error of several lines at carat/domain/notices.rb:38 (sprint-32 review quality)
  - Location: carat/domain/notices.rb:38 (add keeps only a one-line text), carat/domain/editor_state.rb:167 (show keeps an error of several lines), docs/codebase-map.md:125
  - Why: an error notice of several lines (a language server failure) is left out of :messages while the same text shown on the message row is kept; the map credits MessageHistory with the rule, which lives in two callers.
  - Fix: one MessageHistory method taking the text and whether it is an error that both callers use, a domain_messages row for a two-line error notice, and the map entry corrected.
  - Category: quality

  ### Comment lines the sprint's edits left past the wrap width at carat/domain/notices.rb:9 (sprint-32 review quality)
  - Location: carat/domain/notices.rb:9 and :34, carat/domain/buffer.rb:52, carat/domain/editor_state.rb:13, carat/adapters/tab_bar.rb:14
  - Why: each edited line runs past the 72 columns of the text around it, as sprint-32 sweep notes 39 and 64 found for plugin_api.rb:422.
  - Fix: rewrap the paragraphs.
  - Category: quality

  From docs/backlog/carat/domain/options.rb.md (5):

  ## The background option's values are bare literals

  - Where: `Options#initialize` in `carat/domain/options.rb` (line 45 at `theme-tokens`), `Themes.find` (`"theme"`), and `BACKGROUNDS` in `carat/domain/themes.rb`, while the theme's default is `Themes::DEFAULT`.
  - Why it matters: the default and the painted value are spelled in three places, so renaming or adding a value can leave one behind.
  - Fix outline: add `Themes::DEFAULT_BACKGROUND` and a `PAINTED` constant and use them in `Options#initialize` and `Themes.find`.
  - Also: carat/domain/themes.rb
  - Category: editor
  - Added: 2026-11-05

  ### wrap and clipboard are still accepted and dropped by the configuration
  - Location: carat/domain/options.rb (KINDS, assign), the queue entry's backlog heading "Two shipped options are accepted and dropped, and Config settings are untyped"
  - Why: set-options split apply into problem and assign but left wrap and clipboard as kinds with no member, so a line setting them is checked and dropped silently, and :set answers E518 for them; the heading's problem is unchanged.
  - Fix: either drop the two names from KINDS (a line then reports unknown option) or give them members when a change reads them; config-guards-b in the backlog lane names them.
  - Category: editor
  - Added: 2026-11-22

  ### KINDS, problem, assign, and value_of are four parallel lists at carat/domain/options.rb:98 (sprint-26 sweep quality, note 7)

  - Location: carat/domain/options.rb:98
  - Why: KINDS, problem, assign, and value_of are four parallel lists keyed by option name, so a new option needs four edits that nothing checks against each other (a member missing from value_of answers an empty value to :set)
  - Fix: a test that every KINDS name that is a member round-trips through assign and value_of, and rewrap the class comment, whose line 17 breaks mid-paragraph
  - Category: editor
  - Added: 2026-11-22

  ### listchar_code scans to the comma by hand at carat/domain/options.rb:234 (sprint-28 sweep quality, note 9)

  - Location: carat/domain/options.rb:234, :492
  - Why: item_stop already finds byte 44.
  - Fix: stop = item_stop(text, at) and loop while at < stop.
  - Category: editor
  - Added: 2026-11-22

  ### the class comment grew by insertions and now breaks lines at carat/domain/options.rb:17 (sprint-32 sweep quality, note 58)
  - Location: carat/domain/options.rb:17
  - Why: the class comment grew by insertions and now breaks lines mid-sentence (line 17 ends in the middle of the undolevels sentence, line 33 ends with winborder is the)
  - Fix: rewrap the paragraph
  - Category: quality

  From docs/backlog/carat/domain/palette.rb.md (2):

  ## Palette resets its members in two places

  - Where: `carat/domain/palette.rb` lines 31 and 55 at 38628bb (periodic quality). Queued in `menu-hints`.
  - Why it matters: `initialize` and `start` reset the same members, so a new member must be reset twice.
  - Fix outline: one private reset called by both.
  - Category: editor
  - Added: 2026-11-09

  ### Palette#start repeats initialize's resets

  - Location: carat/domain/palette.rb:58; CommandGrammar#initialize and #reset at command_grammar.rb:37 to :53 alike. Sprint-6 sweep, quality advisory. Queue item `input-core-tidy`.
  - Why: a new member has to be reset in two places.
  - Fix outline: initialize calls start, then sets the two members start keeps.
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/domain/plugin_ui.rb.md (2):

  ## PluginUi keeps each segment in three structures

  - Where: the `segments` Hash of `carat/domain/plugin_ui.rb` (lines 12 to 25 and `text_at`, line 61 at `bars`), keyed by the names `owners` already holds in order, beside `priorities`. Quality advisory of `bars`, raised twice.
  - Why it matters: the text is read only as `segments[owners[i]]`, so `remove_segment` has to keep three structures in step for one ordered list.
  - Fix outline: keep the texts in an array parallel to `owners` and `priorities`, drop the Hash, and update the tests that compare `segments`.
  - Category: plugins
  - Added: 2026-11-05

  ## Four comments of bars break their file's wrap width

  - Where: `carat/domain/plugin_ui.rb` (line 7, 92 characters) and `carat/use_cases/plugins/ui_requests.rb` (line 15, 91 characters) run past the width; `carat/adapters/frame_presenter.rb` (line 63) and `carat/domain/highlight.rb` (line 6) end ragged. Quality advisory of `bars`.
  - Why it matters: style only; the rest of each file wraps comments at the surrounding width.
  - Fix outline: rewrap the four comments to the width of the lines around them, together with the nine-comment entry above.
  - Also: carat/use_cases/plugins/ui_requests.rb, carat/adapters/frame_presenter.rb, carat/domain/highlight.rb
  - Category: plugins
  - Added: 2026-11-05

## Task 3: The domain's backlog, files r to z, is triaged and its live entries fixed

- Source: 23 backlog files, 41 entries: docs/backlog/carat/domain/range.rb.md (2); docs/backlog/carat/domain/rc_line.rb.md (2); docs/backlog/carat/domain/recent_files_text.rb.md (1); docs/backlog/carat/domain/register_count.rb.md (2); docs/backlog/carat/domain/registers.rb.md (2); docs/backlog/carat/domain/registry_source.rb.md (2); docs/backlog/carat/domain/replacement.rb.md (1); docs/backlog/carat/domain/rpc_framer.rb.md (1); docs/backlog/carat/domain/search.rb.md (3); docs/backlog/carat/domain/search_pattern.rb.md (1); docs/backlog/carat/domain/selection.rb.md (1); docs/backlog/carat/domain/selection_cut.rb.md (2); docs/backlog/carat/domain/signature_request.rb.md (1); docs/backlog/carat/domain/slot.rb.md (2); docs/backlog/carat/domain/syntax_cache.rb.md (4); docs/backlog/carat/domain/syntax_table.rb.md (1); docs/backlog/carat/domain/tab_page.rb.md (2); docs/backlog/carat/domain/terminal_background.rb.md (1); docs/backlog/carat/domain/trusted_roots.rb.md (1); docs/backlog/carat/domain/undo_tree.rb.md (2); docs/backlog/carat/domain/utf8.rb.md (2); docs/backlog/carat/domain/vim_pattern.rb.md (3); docs/backlog/carat/domain/window.rb.md (2); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 33, registers.rb's, 42, syntax_cache.rb's, and 56, registry_source.rb's entries) and `domain-names-tidy` (its sweep 57, rc_line.rb's), Pool item 5, `comment-wrap-tidy` (its sweep 62, vim_pattern.rb's), here, the lines narrowed
- Heading: ## Comments that read as changelogs or break the wrap width; ### Range's comment is stale and its RBS block is missing; ### RcLine splits the key at a literal byte; ### compares with the literal byte 46 although RcParser::DOT names it at carat/domain/rc_line.rb:250 (sprint-32 sweep quality, note 57); ### RecentFilesText restates the finder's control character rule at carat/domain/recent_files_text.rb:32 (sprint-30 review quality); ## The ASCII digit test is copied in 12 files; ### Bounded count parsing and digits? are copied in six places (sprint-16 sweep quality); ### An uppercase register append leaves unnamed holding only the piece at carat/domain/registers.rb:83 (sprint-28 sweep quality, note 21); ### Vim compatibility to verify: after an uppercase append the unnamed at carat/domain/registers.rb:83 (sprint-32 sweep quality, note 33); ### RegistrySource walks the plugin entry lines twice; ### the generated headers (here and in carat/domain/registry_source.rb:199, and so in at bin/carat-gen-config.rb:32 (sprint-32 sweep quality, note 56); ### Replacement.size restates the item walk of Replacement.expand; ## spinel-rebump quality advisory at carat/domain/rpc_framer.rb:68; ## The search budget charges a line's length on ASCII lines too; ## The overridden-method RBS form is used for Regexp and MatchData methods; ### Match_at turns a RegexpError or ArgumentError from the engine into (sprint-20 sweep quality, search.rb:116); ## Records and values miss pins or say why not; ### Selection#as is unclear and the map omits three methods; ## A block's top-left column is computed in six places; ### Duplication (sprint-20 sweep quality, selection_cut.rb:30); ## Signature help reads the cursor column as a byte index; ### Slot#clear forgets a kept hidden view window without dropping its folds; ### The right sidebar and the panel keep their title rows, and the tab row still spans a right sidebar; ## No semantic highlighting from the language server; ### SyntaxCache#lookup recomputes start_of; ### lookup repeats start_of's expression at carat/domain/syntax_cache.rb:159 (sprint-30 sweep quality, note 78); ### lookup repeats start_of's expression at carat/domain/syntax_cache.rb:159 (sprint-32 sweep quality, note 42); ### entry_at is public though only find uses it at carat/domain/syntax_table.rb:27 (sprint-30 sweep quality, note 79); ## TabPage#previous? reads the node array directly; ## winbar_with? on TabPage reads no tab state; ### carat/domain/terminal_background.rb:116: hex_value repeats carat/adapters/json_rpc_language_gateway.rb:861 hex_value and the digit decoding inside (sprint-22 sweep quality); ### TrustedRoots#cover? repeats under?'s absolute check; ### UndoTree#undo_seq and #redo_seq have no production caller; ### Dead code (sprint-20 sweep quality, undo_tree.rb:173); ## spinel-rebump quality advisory at carat/domain/utf8.rb:54; ### carat/domain/utf8.rb:49: the byteindex guard comment cites the wrong Spinel commit; ## A # search history entry is cut at its ?; ## VimPattern and Search repeat a list and a test; ### the class comment lists the escapes \t \e \r twice at carat/domain/vim_pattern.rb:22 (sprint-32 sweep quality, note 62); ## Every window allocates a jump list, floats and splits included; ## Window#winbar reads as the Winbar adapter rather than a flag
- Where: carat/domain/range.rb:1 to :28 (28 lines at 2e10ebe), its entries citing :3, :4, :5, :13, :20, :65 as of their writing; carat/domain/rc_line.rb:1 to :60 (60 lines at 2e10ebe), its entries citing :224, :250 as of their writing; carat/domain/recent_files_text.rb:1 to :76 (76 lines at 2e10ebe), its entries citing :32 as of their writing; carat/domain/register_count.rb:1 to :71 (71 lines at 2e10ebe), its entries citing :38, :66 as of their writing; carat/domain/registers.rb:1 to :162 (162 lines at 2e10ebe), its entries citing :83 as of their writing; carat/domain/registry_source.rb:1 to :81 (81 lines at 2e10ebe), its entries citing :27, :199 as of their writing; carat/domain/replacement.rb:1 to :228 (228 lines at 2e10ebe); carat/domain/rpc_framer.rb:1 to :158 (158 lines at 2e10ebe), its entries citing :68 as of their writing; carat/domain/search.rb:1 to :242 (242 lines at 2e10ebe), its entries citing :50, :101, :106, :116 as of their writing; carat/domain/search_pattern.rb:1 to :35 (35 lines at 2e10ebe), its entries citing :4, :10, :23, :297 as of their writing; carat/domain/selection.rb:1 to :154 (154 lines at 2e10ebe), its entries citing :84 as of their writing; carat/domain/selection_cut.rb:1 to :45 (45 lines at 2e10ebe), its entries citing :17, :25, :30, :32, :39, :40, :44 as of their writing; carat/domain/signature_request.rb:1 to :176 (176 lines at 2e10ebe), its entries citing :41, :147 as of their writing; carat/domain/slot.rb:1 to :120 (120 lines at 2e10ebe), its entries citing :102 as of their writing; carat/domain/syntax_cache.rb:1 to :179 (179 lines at 2e10ebe), its entries citing :159 as of their writing; carat/domain/syntax_table.rb:1 to :103 (103 lines at 2e10ebe), its entries citing :27 as of their writing; carat/domain/tab_page.rb:1 to :147 (147 lines at 2e10ebe), its entries citing :68, :103 as of their writing; carat/domain/terminal_background.rb:1 to :129 (129 lines at 2e10ebe), its entries citing :116 as of their writing; carat/domain/trusted_roots.rb:1 to :60 (60 lines at 2e10ebe), its entries citing :19 as of their writing; carat/domain/undo_tree.rb:1 to :466 (466 lines at 2e10ebe), its entries citing :173 as of their writing; carat/domain/utf8.rb:1 to :161 (161 lines at 2e10ebe), its entries citing :49, :54 as of their writing; carat/domain/vim_pattern.rb:1 to :698 (698 lines at 2e10ebe), its entries citing :22, :42, :111, :119 as of their writing; carat/domain/window.rb:1 to :230 (230 lines at 2e10ebe), its entries citing :23, :39 as of their writing
- Accepted when: each of the 41 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_*.rb row on the entity (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 23 backlog files (41):
  From docs/backlog/carat/domain/range.rb.md (2):

  ## Comments that read as changelogs or break the wrap width

  - Where: `carat/domain/range.rb` line 3; `carat/use_cases/handle_key.rb` lines 65 and 71 to 72; `carat/domain/editor_state.rb` lines 13 and 15; `carat/domain/highlight.rb` lines 5 to 13; `carat/use_cases/files/open_file.rb` line 20. Periodic quality at e49f63d. Raised again at be4b63a, also handle_key.rb:71, :315, :379.
  - Why it matters: ragged or historical comments mislead a reader.
  - Fix outline: describe what the class holds now and rewrap each block to its file's width. Queue item: Backlog batches.
  - Also: carat/use_cases/handle_key.rb, carat/domain/editor_state.rb, carat/domain/highlight.rb, carat/use_cases/files/open_file.rb
  - Category: editor
  - Added: 2026-11-10

  ### Range's comment is stale and its RBS block is missing

  - Location: carat/domain/range.rb:4. Sprint-6 sweep, quality. Queue item `input-core-tidy`.
  - Why: the comment says only the exclusive charwise kind is used while text objects and Selection build linewise, blockwise, and inclusive ranges, and the record lacks the `# @rbs` instance variable block every other Data record carries.
  - Fix outline: rewrite the comment and add the block.
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/domain/rc_line.rb.md (2):

  ### RcLine splits the key at a literal byte

  - Location: carat/domain/rc_line.rb:224. Sprint-6 sweep, quality advisory. Queue item `input-core-tidy`.
  - Why: magic number 46 where `RcParser::DOT` names it.
  - Fix outline: require rc_parser and use the constant.
  - Category: editor
  - Added: 2026-11-15

  ### compares with the literal byte 46 although RcParser::DOT names it at carat/domain/rc_line.rb:250 (sprint-32 sweep quality, note 57)
  - Location: carat/domain/rc_line.rb:250
  - Why: compares with the literal byte 46 although RcParser::DOT names it; options.rb:234, 495, and 504 use 44 and 58 for comma and colon, and rc_value.rb:10 defines ZERO and NINE again beside RcParser's
  - Fix: name each byte once (RcParser::DOT, and COMMA and COLON constants) and use those names
  - Category: quality

  From docs/backlog/carat/domain/recent_files_text.rb.md (1):

  ### RecentFilesText restates the finder's control character rule at carat/domain/recent_files_text.rb:32 (sprint-30 review quality)

  - Location: carat/domain/recent_files_text.rb:32 (usable?), carat/plugins/finder/safe_text.rb:17 (SafeText.of)
  - Why: both test C0, DEL, and C1 bytes of a path by hand with different rules: a persisted path may hold the bidirectional and zero-width format characters SafeText blanks, so one path is kept by one rule and masked by the other, and a fix to one misses the other.
  - Fix: one byte rule in the plugin API (the innermost ring both may require) for control and format characters, used by both; accepted when one rule decides both, with a recent-files row and a finder row for a path holding U+202E.
  - Also: carat/plugins/finder/safe_text.rb
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/domain/register_count.rb.md (2):

  ## The ASCII digit test is copied in 12 files

  - Where: `carat/domain/register_count.rb` (line 66 at fb09c6b) and the inline `b >= 48 && b <= 57` or private `digit?` of `ex_grammar`, `filetype`, `motions`, `vim_pattern`, `substitute_args`, `json`, `replacement`, `rpc_framer`, `registers`, the language gateway, and the Ruby tokenizer. Periodic quality at fb09c6b; the entry on `RegisterCount` and `SubstituteArgs` covers only two of them.
  - Why it matters: twelve copies of one test drift independently, and each reader of a count or number must find its own.
  - Fix outline: one domain module function used by the domain and adapter copies, the plugin keeping its own as the plugin rule requires, with `make bench` held on the hot paths. Queued in the backlog item of `docs/queue.md` (`clamp` copies and ASCII digit tests).
  - Category: editor
  - Added: 2026-11-07

  ### Bounded count parsing and digits? are copied in six places (sprint-16 sweep quality)

  - Location: carat/domain/register_count.rb:38, substitute_args.rb:80 (MAX_COUNT :27), ex_range.rb:134 (MAX_NUMBER); digits? in buffer_command_handler.rb:102, tab_command_handler.rb:102, history_command_handler.rb:67.
  - Why: 3 bounded decimal loops with their own limits and 3 all-digits predicates, one a regex, drift apart.
  - Fix outline: one domain bounded number reader and digits? predicate called by the three parsers and three handlers.
  - Category: editor
  - Added: 2026-11-18

  From docs/backlog/carat/domain/registers.rb.md (2):

  ### An uppercase register append leaves unnamed holding only the piece at carat/domain/registers.rb:83 (sprint-28 sweep quality, note 21)

  - Location: carat/domain/registers.rb:83, :104; test/editor_registers.rb:33
  - Why: Vim and Neovim point unnamed at the register written, so `"Ayy` then `p` puts the whole of register a; carat puts the appended line, and the test asserts it.
  - Fix: after an uppercase append set unnamed to the joined entry; the test row expects the whole register.
  - Also: test/editor_registers.rb
  - Category: editor
  - Added: 2026-11-22

  ### Vim compatibility to verify: after an uppercase append the unnamed at carat/domain/registers.rb:83 (sprint-32 sweep quality, note 33)
  - Location: carat/domain/registers.rb:83
  - Why: Vim compatibility to verify: after an uppercase append the unnamed register holds only the appended piece (asserted in test/editor_registers.rb:33), while Vim's get_yank_register points the unnamed register at the written register, so p pastes the whole appended register
  - Fix: confirm against Neovim and, if it differs, store the joined entry as unnamed and update the test
  - Category: quality

  From docs/backlog/carat/domain/registry_source.rb.md (2):

  ### RegistrySource walks the plugin entry lines twice

  - Location: carat/domain/registry_source.rb:27 and :40. Sprint-6 sweep, quality advisory. Queue item `plugin-host-tidy`.
  - Why: duplication: `column` and `names` repeat the same walk.
  - Fix outline: one private entries reader both map.
  - Category: editor
  - Added: 2026-11-15

  ### the generated headers (here and in carat/domain/registry_source.rb:199, and so in at bin/carat-gen-config.rb:32 (sprint-32 sweep quality, note 56)
  - Location: bin/carat-gen-config.rb:32
  - Why: the generated headers (here and in carat/domain/registry_source.rb:199, and so in default_config.rb and plugins/registry.rb) say run: spin run carat-gen-config, but CLAUDE.md requires make gen-config, which also checks the Spinel warnings
  - Fix: write run: make gen-config in both and regenerate
  - Category: quality

  From docs/backlog/carat/domain/replacement.rb.md (1):

  ### Replacement.size restates the item walk of Replacement.expand
  - Location: carat/domain/replacement.rb, `Replacement.size` beside `Replacement.expand` (files-ex-lows quality review).
  - Why: the two walk the replacement's items the same way, one counting and one building, so a new item added to one and not the other would charge the budget for a size that is not built; test/domain_substitute.rb compares them over every item kind, which catches the drift but does not prevent it. Kept in files-ex-lows because a shared walk yielding items would cost a block or an item record per character on the substitute's hot path, under Spinel's rules for blocks and records.
  - Fix: one item reader, `Replacement.item_at(text, i, n)` answering the item's kind and width as two typed readers, which `size` and `expand` both loop over; or `expand` taking a byte limit and answering "" past it, so `size` goes away.
  - Also: test/domain_substitute.rb
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/carat/domain/rpc_framer.rb.md (1):

  ## spinel-rebump quality advisory at carat/domain/rpc_framer.rb:68

  Tests beside every behavior change: only the header-line loop (line 106) is tested; the `read_header` search from `@start` on a continuation byte, the one in the language-server reader thread, has no row, so a regression there would raise in the reader thread unseen. Fix outline: add a framer row whose second frame's header starts with 0x80 right after the first body.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/search.rb.md (3):

  ## The search budget charges a line's length on ASCII lines too

  - Where: `Carat::Domain::Search.match_at` in `carat/domain/search.rb` (line 101), which charges every match tried its line's length as a fixed cost; the risk note at line 50 of the archived design of `buffer-search` and the Search rows of `docs/compatibility.md`. Quality advisory of `buffer-search` at a36858a2bc88.
  - Why it matters: `docs/spinel-notes.md` implies the engine finds a code-point position without a scan on ASCII-only text, so the charge is needed only on other lines; as it is, `N` or `?` on a long ASCII line (minified code) with more than about 400 million divided by its length matches before the cursor stops with `E363`, a frame highlights only about 20 million divided by the length matches of such a line, and the design says only non-ASCII lines stop.
  - Fix outline: compute `text.ascii_only?` once per line beside its length and charge the fixed cost only when it is false, with a `domain_search` row of a long ASCII line of many matches searched backward; or correct the risk note in the design and `docs/compatibility.md`. Queued in `search-tidy`.
  - Also: docs/compatibility.md, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-04

  ## The overridden-method RBS form is used for Regexp and MatchData methods

  - Where: `carat/domain/search.rb:106` and `carat/domain/replacement.rb:87,152`, which use `# @rbs` parameter lines with the return in prose on methods that override nothing, because `MatchData` cannot be pinned; `CLAUDE.md` (inline RBS) and `docs/spinel-notes.md:39` reserve that form for overrides. Quality advisory at spinel-bump. Raised again at be4b63a.
  - Why it matters: the documented rule and the code disagree, so the next reader either "fixes" the signature into one Spinel cannot analyze or copies the form where it is not needed.
  - Fix outline: extend `docs/spinel-notes.md` line 22 or 39 to say a method taking or returning `Regexp` or `MatchData` gets parameter lines and its return in prose.
  - Also: carat/domain/replacement.rb, CLAUDE.md, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-10

  ### Match_at turns a RegexpError or ArgumentError from the engine into (sprint-20 sweep quality, search.rb:116)

  - Location: `carat/domain/search.rb:116`
  - Why: match_at turns a RegexpError or ArgumentError from the engine into budget.stop, so a pattern the engine rejects is reported as a search stopped by the budget
  - Fix: record the error on the hit (SearchHit.refused with the engine's message) instead of stopping the budget
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/search_pattern.rb.md (1):

  ## Records and values miss pins or say why not

  - Where: `carat/domain/search_pattern.rb` line 10 (the regexp pin dropped with no comment); `carat/domain/find.rb` line 4 and `command.rb`, `ex_command.rb`, `key_notation.rb`, `keymap_match.rb`, `position.rb`, `range.rb` (no member pins); `carat/domain/history.rb` line 23 (`super()` without keywords, uncommented); `carat/domain/transaction.rb` line 297 (`merged?` rewrites the last record, a command named as a predicate). Periodic quality at e49f63d.
  - Why it matters: against the inline RBS and naming rules of CLAUDE.md, and a reader cannot tell an omission from a Spinel workaround.
  - Fix outline: add the pins or a one-line comment citing `docs/spinel-notes.md`, and rename `merged?` or list it in `BOOL_COMMANDS`. Queue item: Backlog batches.
  - Also: carat/domain/find.rb, carat/domain/history.rb, carat/domain/transaction.rb, CLAUDE.md, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/domain/selection.rb.md (1):

  ### Selection#as is unclear and the map omits three methods

  - Location: carat/domain/selection.rb:84, docs/codebase-map.md:333 (sweep, quality).
  - Why: as names a copy with another kind; the entry omits numbered_delete?, as, and line_start.
  - Fix outline: rename it with_kind and list the three.
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/selection_cut.rb.md (2):

  ## A block's top-left column is computed in six places

  - Where: `carat/domain/selection_cut.rb` line 25 and `carat/use_cases/visual/` `yank_selection.rb` line 32, `shift_selection.rb` line 17, `change_selection.rb` line 44, `put_over_selection.rb` line 39, `insert_at_selection.rb` line 40 at 9a92265. Periodic quality. Queue item: backlog items, copies.
  - Why it matters: architecture section 5 moves logic several use cases share into the domain.
  - Fix outline: one `Block` method beside `reaching_rows`, called from the six places.
  - Category: editor
  - Added: 2026-11-09

  ### Duplication (sprint-20 sweep quality, selection_cut.rb:30)

  - Location: `carat/domain/selection_cut.rb:30`
  - Why: duplication: the block's top-left column, block.span(buffer.line(block.top), tabstop).from followed by a clamped move, is computed again in yank_selection.rb:39, shift_selection.rb:22, change_selection.rb:53, and put_over_selection.rb:39
  - Fix: one Block method (e.g. left_col(buffer, tabstop)) used by all five
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/signature_request.rb.md (1):

  ## Signature help reads the cursor column as a byte index

  - Where: `open_paren` in `carat/domain/signature_request.rb` line 147, and the row at `test/domain_signature_request.rb` line 41, at 38628bb (periodic quality blocking). Queued in `signature-tidy`.
  - Why it matters: the column is a character index, so with multibyte text before the `(` the scan starts left of the cursor and signature help never starts; the test row passes a byte column the editor never gives.
  - Fix outline: convert the column to its byte offset before scanning, keep one unit, and add rows with multibyte text before the `(` at the character column.
  - Also: test/domain_signature_request.rb
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/domain/slot.rb.md (2):

  ### Slot#clear forgets a kept hidden view window without dropping its folds
  - Location: carat/domain/slot.rb:102
  - Why: Slot#clear, also run by attach, forgets a kept hidden view window without drop_folds, so a plugin closing or replacing a hidden side window leaves its fold list tracked by the buffer (spec currency: windows, closing a window drops its folds; quality advisory).
  - Fix: drop the kept window's folds before clear forgets it (in BufferList or the caller), with a test like the :tabclose slot assertion.
  - Category: editor
  - Added: 2026-11-19

  ### The right sidebar and the panel keep their title rows, and the tab row still spans a right sidebar
  - Location: `carat/domain/slot.rb`, `headed?`; `carat/adapters/frame_presenter.rb`, `paint_tab_head`
  - Why: the brief's head and one-view rule are the left sidebar's; with the explorer on the right (`plugin.explorer.side right`) the tab row starts at column 0 and runs over the sidebar's width, and the sidebar keeps its `explorer` title row.
  - Fix: decide the right sidebar's look in a design item (head, or the tab row ending at its edge), then extend `headed?` and `paint_tab_head` to it with a test.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/domain/syntax_cache.rb.md (4):

  ## No semantic highlighting from the language server

  - Where: the syntax cache in `carat/domain/syntax_cache.rb` holds only a tokenizer's tokens; roadmap item 10, `language-services`, brings `ruby-lsp`.
  - Why it matters: a language server knows which names are locals, parameters, methods, and constants, which a line tokenizer can only guess (vim-ruby's heuristics for `/`, `%`, `?`, and `<<` misjudge unusual code).
  - Fix outline: once the language gateway exists, request `textDocument/semanticTokens/range` for the visible rows and paint them as a layer over the tokenizer's, invalidated by the same change records.
  - Category: editor
  - Added: 2026-11-03

  ### SyntaxCache#lookup recomputes start_of

  - Location: carat/domain/syntax_cache.rb:159, :83 (sweep, quality).
  - Why: row == 0 ? 0 : ends[row - 1] copies start_of.
  - Fix outline: start = start_of(row).
  - Category: editor
  - Added: 2026-11-17

  ### lookup repeats start_of's expression at carat/domain/syntax_cache.rb:159 (sprint-30 sweep quality, note 78)

  - Location: carat/domain/syntax_cache.rb:159
  - Why: lookup repeats start_of's expression
  - Fix: call start_of(row)
  - Category: editor
  - Added: 2026-11-23

  ### lookup repeats start_of's expression at carat/domain/syntax_cache.rb:159 (sprint-32 sweep quality, note 42)
  - Location: carat/domain/syntax_cache.rb:159
  - Why: lookup repeats start_of's expression
  - Fix: start = start_of(row)
  - Category: quality

  From docs/backlog/carat/domain/syntax_table.rb.md (1):

  ### entry_at is public though only find uses it at carat/domain/syntax_table.rb:27 (sprint-30 sweep quality, note 79)

  - Location: carat/domain/syntax_table.rb:27
  - Why: entry_at is public though only find uses it
  - Fix: move it under private (the typed accessor still pins the entry type)
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/domain/tab_page.rb.md (2):

  ## TabPage#previous? reads the node array directly

  - Where: `carat/domain/tab_page.rb` line 103, at 7711421. Periodic quality. Queue item `top-rows`.
  - Why it matters: every other walker uses `layout.node_count`.
  - Fix outline: use `node_count`.
  - Category: editor
  - Added: 2026-11-09

  ## winbar_with? on TabPage reads no tab state

  - Location: carat/domain/tab_page.rb:68
  - Source: quality advisory, winbar-outline
  - Why: winbar_with? reads no TabPage state, the breadcrumbs rule being a function of the mode and a count only, so SplitWindow fetches a tab just to ask it.
  - Fix outline: move the rule beside the mode it compares (Options, for example Options#winbars_with?(count)) and keep TabPage#winbar? as the caller passing file_window_count.
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/domain/terminal_background.rb.md (1):

  ### carat/domain/terminal_background.rb:116: hex_value repeats carat/adapters/json_rpc_language_gateway.rb:861 hex_value and the digit decoding inside (sprint-22 sweep quality)

  - Location: `carat/domain/terminal_background.rb:116`
  - Why: hex_value repeats carat/adapters/json_rpc_language_gateway.rb:861 hex_value and the digit decoding inside carat/domain/json.rb:309 read_hex4: three copies of one hex-digit decoder
  - Fix: keep one public domain helper and call it from all three
  - Also: carat/adapters/json_rpc_language_gateway.rb, carat/domain/json.rb
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/domain/trusted_roots.rb.md (1):

  ### TrustedRoots#cover? repeats under?'s absolute check

  - Location: carat/domain/trusted_roots.rb:19, :35 (sweep, quality).
  - Why: cover? checks cwd is absolute while under? already checks every word.
  - Fix outline: drop the check from cover?.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/domain/undo_tree.rb.md (2):

  ### UndoTree#undo_seq and #redo_seq have no production caller
  - Location: carat/domain/undo_tree.rb:173, :179
  - Why: only tests call them and the map lists them as API (area 8). Folded into architecture-docs.
  - Fix: drop them and assert through undo_path and redo_path, updating the map.
  - Category: editor
  - Added: 2026-11-17

  ### Dead code (sprint-20 sweep quality, undo_tree.rb:173)

  - Location: `carat/domain/undo_tree.rb:173`
  - Why: dead code: undo_seq has no caller anywhere (the comment at :185 says callers check it, but they use undo_path), and redo_seq (:179) is used only by test/domain_undo_tree.rb
  - Fix: remove undo_seq, reword the :185 comment, and drop it from the area 9 map line (or test redo_seq through head_of(current))
  - Also: test/domain_undo_tree.rb
  - Category: editor
  - Added: 2026-11-19

  From docs/backlog/carat/domain/utf8.rb.md (2):

  ## spinel-rebump quality advisory at carat/domain/utf8.rb:54

  One clear way to do each thing: the boundary rule is applied by hand at seven `byteindex` call sites and only `docs/spinel-notes.md` states it, so the next `byteindex` with an offset can bring the `IndexError` back. Fix outline: a `test/lint.rb` rule refusing a `byteindex` or `byterindex` call with an offset argument not wrapped in `Utf8.boundary` (exempting the inlined copy in `PluginApi::Paths.segments`).

  - quality advisory (carat-palette) test/adapters_screen_presenter.rb:337 spec drift: the unmodified scenario 'The theme paints' (openspec/specs/color-themes/spec.md:105) names one_dark and \e[0;38;5;249;48;5;236m, but its test now draws the default carat-dark and asserts 252;234, so after archive the scenario is proved by no test. Fix: add 'option.theme one_dark' to the harness config and keep the one_dark sequence, or modify the scenario to carat-dark in a delta.
  - quality advisory (carat-palette) test/adapters_screen_presenter.rb:358 spec drift: the 'Status line' scenario (openspec/specs/color-themes/spec.md:68) names carat-dark, which was one_dark's alias and is now its own palette, while its test row still draws one_dark. Fix: draw the row with carat-dark and its StatusLine colors, or modify the scenario to one_dark in a delta.
  - quality advisory (carat-palette) docs/compatibility.md:517 docs accuracy: the corrected sentence lists the thirty syntax, thirteen file-icon, and six markup groups after '56 UI groups:', as if they were among the 56, which are Neovim's 41, the status bar's eight, the two indent guides, FloatTitle, and four popup menu groups. Fix: say '56 UI groups (Neovim's 41, then ...), plus thirty syntax, thirteen file-icon, and six markup groups'.
  - quality advisory (carat-palette) carat/domain/themes.rb:460 duplication: with the alias table gone, canonical repeats known?'s NAMES.include? test. Fix: write it as 'known?(name) ? name : DEFAULT' or fold it into find.
  - Also: docs/spinel-notes.md, test/lint.rb, test/adapters_screen_presenter.rb, openspec/specs/color-themes/spec.md, docs/compatibility.md, carat/domain/themes.rb
  - Category: editor
  - Added: 2026-11-14

  ### carat/domain/utf8.rb:49: the byteindex guard comment cites the wrong Spinel commit

  - Location: carat/domain/utf8.rb:49, carat/plugin_api.rb:345, docs/spinel-notes.md:21 (spinel-rebump and spinel-compile-time quality advisories, merged by the sprint-4 grooming).
  - Why: the comments date the `byteindex` refusal of a continuation offset to 6b43fe94 and describe it as current, while 84aa303b1 introduced it and the pinned 6af548c9 does not raise, so a reader bisecting starts wrong or takes the guard for dead code.
  - Fix: say Spinel refuses it from 84aa303b1, after the pin, and the guard is kept for that bump, in all three places.
  - Also: carat/plugin_api.rb, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/vim_pattern.rb.md (3):

  ## A # search history entry is cut at its ?

  - Where: `VimPattern.escape` in `carat/domain/vim_pattern.rb` line 111, fed by `FindMatch#word` at `carat/use_cases/search/find_match.rb` line 119, at 38628bb (periodic quality). Queued in `search-tidy`.
  - Why it matters: the non-keyword text of `#` or `g#` enters the history with `?` unescaped and, recalled at a `?` prompt, is cut there.
  - Fix outline: escape the delimiter of the direction, with an `editor_search` row.
  - Also: carat/use_cases/search/find_match.rb
  - Category: editor
  - Added: 2026-11-09

  ## VimPattern and Search repeat a list and a test

  - Where: `carat/domain/vim_pattern.rb` line 22 (the escapes listed twice) and `Search.action?` in `carat/domain/search.rb` line 42 (a prefix test every listed name passes), at 38628bb (periodic quality). Queued in `search-tidy`.
  - Why it matters: each restates what the next line already says.
  - Fix outline: drop the repeated list and one of the two tests.
  - Also: carat/domain/search.rb
  - Category: editor
  - Added: 2026-11-09

  ### the class comment lists the escapes \t \e \r twice at carat/domain/vim_pattern.rb:22 (sprint-32 sweep quality, note 62)
  - Location: carat/domain/vim_pattern.rb:22
  - Why: the class comment lists the escapes \t \e \r twice (as escapes on line 21 and again after the class escapes on line 23)
  - Fix: drop the second mention
  - Category: quality

  From docs/backlog/carat/domain/window.rb.md (2):

  ## Every window allocates a jump list, floats and splits included

  - Where: `carat/domain/window.rb:39`; the float windows of the completion popup, hover, signature, key hints, and palette, built per show; the split's `Window.new` followed by `copy_from`. Quality advisory of `jump-list`.
  - Why it matters: each window now allocates a `JumpList` and three arrays, so every float shown and every split allocates them, and a split builds them in `Window.new` and then dups them again in `copy_from`.
  - Fix outline: check the figures with `make bench` and `make metrics-compare`; if they grow, give float windows no list of their own or copy the list in the split's constructor. Queue item `run-budgets-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## Window#winbar reads as the Winbar adapter rather than a flag

  - Location: carat/domain/window.rb:23
  - Source: quality advisory, winbar-outline
  - Why: the bool member winbar reads as the Winbar adapter rather than a flag (Window#winbar beside FramePresenter#winbar, which is the adapter).
  - Fix outline: name it after what it records, for example winbar_shown, in the record, ArrangeView, FramePresenter, the test, and the map.
  - Category: editor
  - Added: 2026-11-15

## Task 4: The test doubles' backlog is triaged and its live entries fixed

- Source: 3 backlog files, 9 entries: docs/backlog/carat/doubles/editor_harness.rb.md (3); docs/backlog/carat/doubles/fake_processes.rb.md (1); docs/backlog/carat/doubles/memory_files.rb.md (5); docs/queue-backlog.md Pool item 7, `plugin-host-tidy-b` (its sweep 87, editor_harness.rb's entry, here; the line narrowed)
- Heading: ## Test helpers return tuples and misname table rows; ### EditorHarness#windows returns tuples; ### redraw is a public twin of the private render with at carat/doubles/editor_harness.rb:91 (sprint-32 sweep quality, note 87); ### carat/doubles/fake_processes.rb:69 methods_sent reads the method field twice; ### MemoryFiles#write checks the unwritable path unnormalized (sprint-24 sweep quality); ### MemoryFiles ignores dangling links and padding in rename, delete, mkdir, put at carat/doubles/memory_files.rb:237 (sprint-28 review quality note 1, sweep note 31); ### mkdir and mkdir_private make a directory over a path at carat/doubles/memory_files.rb:248 (sprint-30 sweep quality, note 40); ### rename moves files, dirs, links, specials, and owner_only but at carat/doubles/memory_files.rb:264 (sprint-30 sweep quality, note 66); ### write and create_private (172) compare the raw path with at carat/doubles/memory_files.rb:148 (sprint-30 sweep quality, note 67)
- Where: carat/doubles/editor_harness.rb:1 to :243 (243 lines at 2e10ebe), its entries citing :39, :57, :91, :189, :190, :194 as of their writing; carat/doubles/fake_processes.rb:1 to :320 (320 lines at 2e10ebe), its entries citing :69 as of their writing; carat/doubles/memory_files.rb:1 to :382 (382 lines at 2e10ebe), its entries citing :65, :121, :148, :237, :248, :264 as of their writing
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test row that uses the double, or a test/lint.rb row for a structure rule (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (9):
  From docs/backlog/carat/doubles/editor_harness.rb.md (3):

  ## Test helpers return tuples and misname table rows

  - Where: `windows` in `carat/doubles/editor_harness.rb` line 189 returns seven-field arrays that 13 test call sites index by position (`test/editor_cmdline.rb` line 194, `test/editor_leader.rb` line 57); the table blocks of `test/plugins_finder_matcher.rb` lines 39 and 51 name their parameter `row` though `Testing#table` yields its input. Periodic quality at 2f54bb5. Queued in the bench and test hygiene batch.
  - Why it matters: positional indexes break the rule that a helper returning several values returns an object with typed readers, and the wrong name misleads the reader.
  - Fix outline: a small `Data` value with named readers read by name in the tests; rename the parameter `input`.
  - Also: test/editor_cmdline.rb, test/editor_leader.rb, test/plugins_finder_matcher.rb
  - Category: editor
  - Added: 2026-11-10

  ### EditorHarness#windows returns tuples

  - Location: carat/doubles/editor_harness.rb:190, 13 call sites such as test/editor_leader.rb:57 and test/editor_tabs.rb:247 (sprint-4 sweep, quality).
  - Why: a seven-element array indexed by position, against the typed-readers rule.
  - Fix: a small Data value with named readers.
  - Also: test/editor_leader.rb, test/editor_tabs.rb
  - Category: editor
  - Added: 2026-11-14

  ### redraw is a public twin of the private render with at carat/doubles/editor_harness.rb:91 (sprint-32 sweep quality, note 87)
  - Location: carat/doubles/editor_harness.rb:91
  - Why: redraw is a public twin of the private render with the same body, two names for one frame
  - Fix: make render public under one name (redraw) and call it from type, raw, wait, and resize
  - Category: quality

  From docs/backlog/carat/doubles/fake_processes.rb.md (1):

  ### carat/doubles/fake_processes.rb:69 methods_sent reads the method field twice

  - Quality advisory, duplication: methods_sent reads Json.field(value, "method") twice in one expression.
  - Fix: name = Json.field(value, "method"), then name.is_a?(String) ? name.to_s : "result".
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/doubles/memory_files.rb.md (5):

  ### MemoryFiles#write checks the unwritable path unnormalized (sprint-24 sweep quality)

  - Location: `carat/doubles/memory_files.rb:121`
  - Why: every other method normalizes with `key(path)`, so two spellings of one file behave differently.
  - Fix: compare normalized paths.
  - Category: editor
  - Added: 2026-11-21

  ### MemoryFiles ignores dangling links and padding in rename, delete, mkdir, put at carat/doubles/memory_files.rb:237 (sprint-28 review quality note 1, sweep note 31)

  - Location: carat/doubles/memory_files.rb:65, :151, :228, :237, :248
  - Why: a renamed padded file loses its padding and the old path keeps it, put keeps a stale padding write drops, deleting a dangling link raises where DiskFiles removes it, mkdir over one succeeds; the double drifts from the driver.
  - Fix: treat a dangling link as an entry there; move the @dangling and @padding keys in rename (an Integer-typed move_keys), clear them in delete and put.
  - Category: editor
  - Added: 2026-11-22

  ### mkdir and mkdir_private make a directory over a path at carat/doubles/memory_files.rb:248 (sprint-30 sweep quality, note 40)

  - Location: carat/doubles/memory_files.rb:248
  - Why: mkdir and mkdir_private make a directory over a path that holds a link, which Dir.mkdir refuses with EEXIST and MemoryFiles#create refuses (line 162), so a test of the recent files' mkdir_private over a planted link passes on the double and fails on disk
  - Fix: add @links.key?(k) to mkdir's exists check
  - Category: editor
  - Added: 2026-11-23

  ### rename moves files, dirs, links, specials, and owner_only but at carat/doubles/memory_files.rb:264 (sprint-30 sweep quality, note 66)

  - Location: carat/doubles/memory_files.rb:264
  - Why: rename moves files, dirs, links, specials, and owner_only but not @padding or @dangling, and delete (282) leaves @padding, so a padded file renamed loses its size and a new file put at a deleted padded path inherits it, unlike DiskFiles
  - Fix: move and drop @padding and @dangling with the other tables (a move_keys for Hash[String, Integer]) and add a drivers-parity test
  - Category: editor
  - Added: 2026-11-23

  ### write and create_private (172) compare the raw path with at carat/doubles/memory_files.rb:148 (sprint-30 sweep quality, note 67)

  - Location: carat/doubles/memory_files.rb:148
  - Why: write and create_private (172) compare the raw path with unwritable, while every other method keys by the absolute path, so a relative and an absolute spelling of one file differ
  - Fix: compare key(path) against the keyed unwritable entries
  - Category: editor
  - Added: 2026-11-23

## Task 5: The kept adapters' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 3 entries: docs/backlog/carat/adapters/rc_config_gateway.rb.md (2); docs/backlog/carat/adapters/server_completions.rb.md (1); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 22, merged into rc_config_gateway.rb's entry, here; the line narrowed)
- Heading: ## Two classes declare a collaborator twice or by hand; ### USER (line 22, ~/.config/carat/caratrc) and USER_PATH (/.config/carat/caratrc) spell the same at carat/adapters/rc_config_gateway.rb:21 (sprint-32 sweep quality, note 23); ## ServerCompletions#documentation records the pick inside a query
- Where: carat/adapters/rc_config_gateway.rb:1 to :87 (87 lines at 2e10ebe), its entries citing :14, :21, :33, :96 as of their writing; carat/adapters/server_completions.rb:1 to :65 (65 lines at 2e10ebe), its entries citing :50 as of their writing
- Accepted when: each of the 3 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_config_gateway.rb or test/adapters_server_completions.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (3):
  From docs/backlog/carat/adapters/rc_config_gateway.rb.md (2):

  ## Two classes declare a collaborator twice or by hand

  - Where: `carat/adapters/rc_config_gateway.rb` line 33 (an `attr_reader` with its type beside a `# @rbs @files` line) and `carat/adapters/input_controller.rb` line 96 (a hand-written `decoder` reader) at b0dd342. Periodic quality. Queued in the backlog item batch.
  - Why it matters: the pair #77 removed elsewhere; two declarations can drift.
  - Fix outline: drop the `@rbs` line and use `attr_reader :decoder`.
  - Also: carat/adapters/input_controller.rb
  - Category: editor
  - Added: 2026-11-07

  ### USER (line 22, ~/.config/carat/caratrc) and USER_PATH (/.config/carat/caratrc) spell the same at carat/adapters/rc_config_gateway.rb:21 (sprint-32 sweep quality, note 23)
  - Location: carat/adapters/rc_config_gateway.rb:21
  - Why: USER (line 22, ~/.config/carat/caratrc) and USER_PATH (/.config/carat/caratrc) spell the same path twice (this corrects the line of the earlier note at rc_config_gateway.rb:14)
  - Fix: USER = "~" + USER_PATH, or derive the label from the path
  - Merged: sprint-32 sweep note 22, the same finding
  - Category: quality

  From docs/backlog/carat/adapters/server_completions.rb.md (1):

  ## ServerCompletions#documentation records the pick inside a query

  - Where: `documentation` in `carat/adapters/server_completions.rb` line 50 at 925d759, which sets `docs.pick` and which `ShowCompletionDocs` calls on every key. Quality advisory in `completion-docs`.
  - Why it matters: a command hidden in a reader makes the port's contract misleading and the call order load-bearing.
  - Fix outline: split it into a `pick(list, index)` command and a `documentation` query, or name it for both, and update `CompletionPort` and `FixedCompletions`. Queued in `completion-docs-tidy`.
  - Category: ide
  - Added: 2026-11-07

## Task 6: The ports' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 2 entries: docs/backlog/carat/ports/completion_port.rb.md (1); docs/backlog/carat/ports/terminal_port.rb.md (1)
- Heading: ## CompletionPort carries the server source's request record; ## NO_COLOR leaves syntax, bars, and messages colored
- Where: carat/ports/completion_port.rb:1 to :45 (45 lines at 2e10ebe), its entries citing :23, :29, :50 as of their writing; carat/ports/terminal_port.rb:1 to :63 (63 lines at 2e10ebe), its entries citing :489 as of their writing
- Accepted when: each of the 2 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/lint.rb row for a port rule, or a row on the port's double (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (2):
  From docs/backlog/carat/ports/completion_port.rb.md (1):

  ## CompletionPort carries the server source's request record

  - Where: `carat/ports/completion_port.rb` line 29 at cd87445 (`request`), `carat/doubles/fixed_completions.rb` line 50, and `carat/adapters/server_completions.rb` line 23, which builds the shared `Domain::CompletionRequest`. Periodic quality at cd87445; related to the entry on the input controller reaching through ShowCompletion.
  - Why it matters: the double carries a record nobody fills, and the one shared record is built inside an adapter instead of once beside the other shared objects.
  - Fix outline: build the record once at the composition root, keep it in an assembly reader for its users, and drop it from the port; `completion-docs` deepened it, since `ShowCompletion` (`carat/use_cases/completion/show_completion.rb` line 72 at 925d759) and `InputController` now read `request.docs`, so move the documentation state out of the server record with it. Queued in `completion-tidy`.
  - Also: carat/doubles/fixed_completions.rb, carat/adapters/server_completions.rb, carat/use_cases/completion/show_completion.rb
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/carat/ports/terminal_port.rb.md (1):

  ## NO_COLOR leaves syntax, bars, and messages colored

  - Where: `TerminalPort#no_color?` (`carat/ports/terminal_port.rb`), read by `EditorAssembly#open` for the start screen's glyphs (`start-screen`) and, through `FramePresenter#plain=` (`carat/adapters/editor_assembly.rb` line 489 at 5e4c140), for the ASCII notification boxes and progress, the plain status bar, and the uncolored documentation floats and pinned split (`quick-docs-styles`); `SgrTable.from_theme` and `ScreenPresenter` color every other cell from the theme.
  - Why it matters: the `NO_COLOR` convention asks a program to add no ANSI color at all, so a user who sets it still gets syntax, status line, and message colors.
  - Fix outline: a color depth of none in `Domain::ColorDepth` chosen by `AnsiTerminal` when `NO_COLOR` is set, for which `SgrTable.sequence` emits attributes only (bold, reverse, underline), with rows in `test/adapters_screen_presenter.rb` and `docs/compatibility.md`.
  - Merged: ### NO_COLOR leaves syntax, bars, and messages colored
  - Location: carat/adapters/editor_assembly.rb:591 and :593 (the only readers of `no_color?`), carat/adapters/frame_presenter.rb:353 (`plain=`)
  - Why: under NO_COLOR only the border, the status bar's glyphs, the start art, and the hover float go plain, while the syntax highlight, the bars' colors, and the message row keep their colors; split from lsp-tidy by the plan and queued as `lsp-tidy-c`
  - Fix: have the frame presenter drop every color attribute when plain (keeping bold, reverse, and underline), with a frame test per surface under NO_COLOR that fails before the fix
  - Also: carat/adapters/editor_assembly.rb, test/adapters_screen_presenter.rb, docs/compatibility.md, carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-09

## Task 7: The kept drivers' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 2 entries: docs/backlog/carat/drivers/ansi_terminal.rb.md (1); docs/backlog/carat/drivers/disk_files.rb.md (1)
- Heading: ## The main loop spins at end of input; ### stat reads four more path stats outside the rescue at carat/drivers/disk_files.rb:82 (sprint-27 review quality, note 4)
- Where: carat/drivers/ansi_terminal.rb:1 to :190 (190 lines at 2e10ebe), its entries citing :54, :86 as of their writing; carat/drivers/disk_files.rb:1 to :224 (224 lines at 2e10ebe), its entries citing :82 as of their writing
- Accepted when: each of the 2 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/drivers_ansi_terminal*.rb or test/drivers_disk_files*.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (2):
  From docs/backlog/carat/drivers/ansi_terminal.rb.md (1):

  ## The main loop spins at end of input

  - Where: `read_key` in `carat/drivers/ansi_terminal.rb` line 54 and `InputController#pump` in `carat/adapters/input_controller.rb` line 86, at 3895e21. Periodic quality. Queue item 39 (backlog items).
  - Why it matters: end of input reads as nil like a timeout, so with stdin closed and no SIGHUP the select returns at once on every pass and the editor spins at full CPU forever.
  - Fix outline: record end of input behind a `TerminalPort` predicate (architecture section 6) that `MainLoop#run` stops on, with a `test/drivers_main_loop.rb` row over `FakeTerminal`.
  - Also: carat/adapters/input_controller.rb, test/drivers_main_loop.rb
  - Category: editor
  - Added: 2026-11-09

  From docs/backlog/carat/drivers/disk_files.rb.md (1):

  ### stat reads four more path stats outside the rescue at carat/drivers/disk_files.rb:82 (sprint-27 review quality, note 4)

  - Location: carat/drivers/disk_files.rb:82
  - Why: the comment says one File.stat, but docs/spinel-notes.md says a Spinel File::Stat keeps its path and each reader (size, mtime, directory?, file?) runs stat(2) again, so a path removed between them escapes the FilePort promise of PathInfo.missing.
  - Fix: correct the comment and read size, mtime, directory? and file? inside the begin/rescue so a vanished path gives PathInfo.missing; a test with a path removed after the first stat.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-22

## Task 8: The Ruby plugin's backlog is triaged and its live entries fixed

- Source: 3 backlog files, 3 entries: docs/backlog/carat/plugins/ruby/line_state.rb.md (1); docs/backlog/carat/plugins/ruby/plugin.rb.md (1); docs/backlog/carat/plugins/ruby/tokenizer.rb.md (1)
- Heading: ### The groom removed the Ruby nesting limit entry though the limits still stand; ### The ruby plugin copies Filetype's tables and misses shebang files; ### The ruby tokenizer declares constants among private methods
- Where: carat/plugins/ruby/line_state.rb:1 to :132 (132 lines at 2e10ebe), its entries citing :19 as of their writing; carat/plugins/ruby/plugin.rb:1 to :55 (55 lines at 2e10ebe), its entries citing :24 as of their writing; carat/plugins/ruby/tokenizer.rb:1 to :997 (997 lines at 2e10ebe), its entries citing :805 as of their writing
- Accepted when: each of the 3 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a Ruby syntax row in the plugin's tests (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (3):
  From docs/backlog/carat/plugins/ruby/line_state.rb.md (1):

  ### The groom removed the Ruby nesting limit entry though the limits still stand
  - Location: docs/backlog.md:101 (the removed heading 'Ruby constructs nested deeper than the state encodes'); carat/plugins/ruby/line_state.rb:19 and :28-30
  - Why: line_state.rb still keeps MAX_HEREDOCS = 2, MAX_FRAMES = 2, MAX_TERMINATORS = 255 and its header still says a third frame or heredoc is dropped, so a still-open limit is dropped against none dropped.
  - Fix: re-add the entry narrowed to the third string frame, the third heredoc, and the 256th terminator, in the next records change.
  - Category: plugins
  - Added: 2026-11-21

  From docs/backlog/carat/plugins/ruby/plugin.rb.md (1):

  ### The ruby plugin copies Filetype's tables and misses shebang files

  - Location: carat/plugins/ruby/plugin.rb:24, carat/domain/filetype.rb:8 (sweep, quality).
  - Why: EXTENSIONS and NAMES copy the domain's; a Ruby script found by its shebang or :set ft=ruby never gets the structure check's sign.
  - Fix outline: carry the buffer's filetype in PluginApi::Event (minor API bump), drop the copies, add a shebang case.
  - Also: carat/domain/filetype.rb
  - Category: plugins
  - Added: 2026-11-17

  From docs/backlog/carat/plugins/ruby/tokenizer.rb.md (1):

  ### The ruby tokenizer declares constants among private methods

  - Location: carat/plugins/ruby/tokenizer.rb:805, :877 (sweep, quality).
  - Why: JUMPS and OPERATOR_NAMES sit apart from the constant block at :25 to :31.
  - Fix outline: move both to the top block.
  - Category: plugins
  - Added: 2026-11-17

## Task 9: The hello plugin's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/carat/plugins/hello/plugin.rb.md (1)
- Heading: ### The hello plugin's opened count is always 1 at activate and misses earlier buffers (plugin-lazy-activate quality)
- Where: carat/plugins/hello/plugin.rb:1 to :86 (86 lines at 2e10ebe), its entries citing :49 as of their writing
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a plugin row in the editor tests (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/carat/plugins/hello/plugin.rb.md (1):
  ### The hello plugin's opened count is always 1 at activate and misses earlier buffers (plugin-lazy-activate quality)
  - Location: carat/plugins/hello/plugin.rb:49
  - Why: read_buffer(0) resolves the current buffer, which always exists, so the ternary is a dead branch always giving 1, and buffers opened before the first greeting other than the current one are not counted (":e b.txt" then hh from a.txt reads "1 buffer opened").
  - Fix: write "@opened = 1" with a comment saying it counts the current buffer, or count the listed buffers at activate if a host request offers them.
  - Category: plugins
  - Added: 2026-11-18

## Task 10: The plugins rc file's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/config/plugins.caratrc.md (1)
- Heading: ## Only Ruby has a tokenizer
- Where: config/plugins.caratrc:1 to :9 (9 lines at 2e10ebe)
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/config_sync.rb or test/adapters_config_gateway.rb row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/config/plugins.caratrc.md (1):
  ## Only Ruby has a tokenizer

  - Where: `config/plugins.caratrc` lists one tokenizer plugin, `carat/plugins/ruby/`, and `Carat::Domain::Filetype` in `carat/domain/filetype.rb` detects only `ruby`.
  - Why it matters: section 8.2 of `docs/architecture.md` names Markdown, JSON, and YAML too; every other file is drawn plain.
  - Fix outline: one compiled plugin per language under `carat/plugins/<language>/` with its own tokenizer and state encoding, its extensions added to the `Filetype` tables, listed in `config/plugins.caratrc` and `config/default.caratrc`; the tokenizer test table of `test/plugins_ruby.rb` is the model.
  - Also: carat/domain/filetype.rb, docs/architecture.md, config/default.caratrc, test/plugins_ruby.rb
  - Category: plugins
  - Added: 2026-11-03

## Task 11: The entry points' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 5 entries: docs/backlog/bin/carat-gen-config.rb.md (3); docs/backlog/bin/carat.rb.md (2); docs/queue-backlog.md Pool item 1, `assembly-tidy` (its `bin/carat.rb:43` close before stop, sweep 17, here; the line narrowed)
- Heading: ## The generated config header names spin run, and the write step is copied; ### The generated header of default_config.rb (sprint-20 sweep quality, carat-gen-config.rb:32); ### the generated header tells the reader to run spin at bin/carat-gen-config.rb:30 (sprint-26 sweep quality, note 9); ## A raise while leaving the screen skips stopping the language servers; ### in the ensure, assembly.close (writing the state file) runs before at bin/carat.rb:43 (sprint-32 sweep quality, note 17)
- Where: bin/carat-gen-config.rb:1 to :58 (58 lines at 2e10ebe), its entries citing :2, :30, :32, :39, :48, :57, :87, :118 as of their writing; bin/carat.rb:1 to :47 (47 lines at 2e10ebe), its entries citing :41, :43 as of their writing
- Accepted when: each of the 5 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_assembly.rb row, or a tools/tools_test.sh row for the generator (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (5):
  From docs/backlog/bin/carat-gen-config.rb.md (3):

  ## The generated config header names spin run, and the write step is copied

  - Where: `bin/carat-gen-config.rb` line 39 (the header written into `carat/domain/default_config.rb` line 2) and line 48, copied for the registry at line 57, at c1b3a12 (periodic quality). Queued in item 46, generators.
  - Why it matters: the header sends readers to a command CLAUDE.md forbids, and the write-only-when-changed block has two copies.
  - Fix outline: name make gen-config and regenerate; one write-if-changed helper for both targets.
  - Merged: ### gen-config repeats its write-if-changed block
  - Location: bin/carat-gen-config.rb:87 and :96 (sprint-4 sweep, quality advisory).
  - Why: the block is written twice.
  - Fix: one write_if_changed(path, text, summary).
  - Merged: ### Generated config headers tell the reader to run spin directly
  - Location: bin/carat-gen-config.rb:32; the headers of carat/domain/default_config.rb:2 and carat/plugins/registry.rb:2 (through carat/domain/registry_source.rb:57); docs/architecture.md:222. Sprint-6 sweep, quality. Queue item `tools-docs-tidy`.
  - Why: `make gen-config` is the one documented way, with tools/noruby first on the PATH.
  - Fix outline: say make gen-config in both renderers and the architecture, then regenerate.
  - Also: carat/domain/default_config.rb, CLAUDE.md, carat/plugins/registry.rb, carat/domain/registry_source.rb, docs/architecture.md
  - Category: editor
  - Added: 2026-11-09
  - Merged: ### The generated config header says spin run carat-gen-config
  - Location: bin/carat-gen-config.rb:118, carat/domain/default_config.rb:2, docs/architecture.md:222 (sweep, quality).
  - Why: spin run skips the Spinel-warnings check make gen-config adds, against the CLAUDE.md Commands rule.
  - Fix outline: say make gen-config in all three.
  - Also: carat/domain/default_config.rb, docs/architecture.md, CLAUDE.md
  - Merged: ### carat-gen-config writes a spin run header (sprint-16 sweep quality)
  - Location: bin/carat-gen-config.rb:32, the header of carat/domain/default_config.rb.
  - Why: it says to run spin run carat-gen-config where CLAUDE.md allows only make gen-config.
  - Fix outline: write make gen-config in the header and regenerate.
  - Also: carat/domain/default_config.rb, CLAUDE.md

  ### The generated header of default_config.rb (sprint-20 sweep quality, carat-gen-config.rb:32)

  - Location: `bin/carat-gen-config.rb:32`
  - Why: the generated header of default_config.rb (and registry_source.rb:57 for registry.rb) says to run spin run carat-gen-config, while CLAUDE.md and the map name make gen-config, the one way
  - Fix: write make gen-config in both headers and regenerate
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-19

  ### the generated header tells the reader to run spin at bin/carat-gen-config.rb:30 (sprint-26 sweep quality, note 9)

  - Location: bin/carat-gen-config.rb:30
  - Why: the generated header tells the reader to run spin run carat-gen-config, while CLAUDE.md Commands makes make gen-config the one way (the target logs and checks the run), and the write-only-when-changed block is written twice (lines 42 and 51)
  - Fix: name make gen-config in the header and regenerate, and fold the two writes into one helper
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-22

  From docs/backlog/bin/carat.rb.md (2):

  ## A raise while leaving the screen skips stopping the language servers

  - Where: the `ensure` in `bin/carat.rb` line 41 runs `screen_presenter.leave` then `services.stop`. Periodic quality at e49f63d.
  - Why it matters: a raise in `leave` leaves server processes running after the editor exits.
  - Fix outline: stop the services even when leaving raises, with a case. Queue item: `lsp-client-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ### in the ensure, assembly.close (writing the state file) runs before at bin/carat.rb:43 (sprint-32 sweep quality, note 17)
  - Location: bin/carat.rb:43
  - Why: in the ensure, assembly.close (writing the state file) runs before assembly.services.stop, so a raise from close leaves the language servers running
  - Fix: stop the services first or nest the close in its own begin/ensure
  - Category: quality

## Task 12: The benchmarks' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 4 entries: docs/backlog/bench/keys.rb.md (3); docs/backlog/bench/profile.sh.md (1); docs/queue-backlog.md Pool item 2, `bench-scenarios` (its last part, `bench/profile.sh:27`, sweep 88, here; it leaves the queue, its line `bench-scenarios` (T1 pipeline defect, estimated small): `bench/profile.sh:27` (88); its bench/run.sh parts (sweep 34, 75, 47, 76) planned into docs/sprints/sprint.20261204T002453Z.md.)
- Heading: ## Opening 100,000 plain lines is slower than opening them highlighted; ## The benchmark's plugins column holds an option toggle; ### bench NullTerminal breaks the double naming rule; ### exit status hidden: perf report runs with its errors sent at bench/profile.sh:27 (sprint-32 sweep quality, note 88)
- Where: bench/keys.rb:1 to :380 (380 lines at 2e10ebe), its entries citing :30, :255 as of their writing; bench/profile.sh:1 to :43 (43 lines at 2e10ebe), its entries citing :27 as of their writing
- Accepted when: each of the 4 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row on the benchmark script with a stub binary (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (4):
  From docs/backlog/bench/keys.rb.md (3):

  ## Opening 100,000 plain lines is slower than opening them highlighted

  - Where: the `open-plain` and `open-ruby` scenarios of `bench/keys.rb`, which open the same generated 100,000-line Ruby source without and with the ruby plugin.
  - Why it matters: in the `syntax-highlighting` measurements the plain open took a median of about 119 ms over eight runs and the highlighted one about 19 ms, while 10,000 lines open in about 2.5 ms either way; the plain time grows faster than the line count, which points at a collection or a growth step during the open that the plugin's startup allocations happen to move out of it, so the open time of large files depends on where the collector runs.
  - Fix outline: report the collections and their time during the open in the benchmark (`GC.stat("cycle")` and `GC.total_time` around `assembly.open`), find the allocation that triggers them while splitting the file into lines, and size or reuse that storage so the open stays linear.
  - Category: code-quality
  - Added: 2026-11-03

  ## The benchmark's plugins column holds an option toggle

  - Where: `bench/keys.rb:255` (`noguides` in the plugins column). Periodic quality at ce6abdb; queue item: the backlog batches.
  - Why it matters: the plugins column mixes an option toggle with plugin sets, so a reader of the results misreads it.
  - Fix outline: a setup or options column.
  - Category: code-quality
  - Added: 2026-11-10

  ### bench NullTerminal breaks the double naming rule

  - Location: bench/keys.rb:30 (sweep, quality).
  - Why: a double not starting with Fake, Memory, Manual, or Fixed.
  - Fix outline: rename it FakeCountingTerminal.
  - Category: code-quality
  - Added: 2026-11-17

  From docs/backlog/bench/profile.sh.md (1):

  ### exit status hidden: perf report runs with its errors sent at bench/profile.sh:27 (sprint-32 sweep quality, note 88)
  - Location: bench/profile.sh:27
  - Why: exit status hidden: perf report runs with its errors sent to /dev/null and piped into awk, so under set -eu a failing report (a bad data file, a missing symbol map) prints an empty top list and the script exits 0
  - Fix: write the report to a file first and fail on its status, then run awk over it
  - Category: quality

## Task 13: The carat.rb backlog is triaged and its live entries fixed

- Source: 1 backlog file, 5 entries: docs/backlog/carat.rb.md (5)
- Heading: ## carat.rb misses two production files; ### carat.rb misses three files; ### Requires leaned on carat.rb order (sprint-18 sweep quality); ### drift: the comment says every file is pulled in at carat.rb:2 (sprint-26 sweep quality, note 41); ### methods_sent calls Json.parse without requiring carat/domain/json, relying on carat.rb's at carat/doubles/fake_processes.rb:140 (sprint-30 sweep quality, note 73)
- Where: carat.rb:1 to :387 (387 lines at 2e10ebe), its entries citing :2 as of their writing
- Accepted when: each of the 5 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/lint.rb row on the require list (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/carat.rb.md (5):
  ## carat.rb misses two production files

  - Where: `carat.rb:2`; `carat/domain/border_style.rb`, `carat/use_cases/actions/search_handler.rb`. Periodic quality. Raised again at 9a92265 (#99): `carat/adapters/indent_guides.rb` is missing too, making three.
  - Why it matters: the header promises every file once; both are reached only transitively.
  - Fix outline: add both in layer order; `test/lint.rb` checks every production file is required. Queue item `docs-index`.
  - Also: carat/domain/border_style.rb, carat/use_cases/actions/search_handler.rb, carat/adapters/indent_guides.rb, test/lint.rb
  - Category: editor
  - Added: 2026-11-10

  ### carat.rb misses three files

  - Location: carat.rb:2 (sweep, quality).
  - Why: indent_guides.rb, border_style.rb, and search_handler.rb are reached only through other files, though the header says every file is pulled in here.
  - Fix outline: add each to its layer section.
  - Category: editor
  - Added: 2026-11-17

  ### Requires leaned on carat.rb order (sprint-18 sweep quality)
  - Location: `carat/use_cases/plugins/buffer_requests.rb:110`, `:49`; `carat/domain/messages.rb:22`; `carat/domain/walker.rb:63`; `carat/use_cases/search/find_match.rb:140`.
  - Why it matters: Highlight, ControlText, and `Motions.code_class` are named without a require, Walker and Motions form a hidden cycle, `blank?` repeats `code_class`, and one comment line is mis-indented.
  - Fix outline: add the requires, move `code_class` and `blank?` where both require it, use `code_class`, reindent.
  - Also: carat/use_cases/plugins/buffer_requests.rb, carat/domain/messages.rb, carat/domain/walker.rb, carat/use_cases/search/find_match.rb
  - Category: editor
  - Added: 2026-11-18

  ### drift: the comment says every file is pulled in at carat.rb:2 (sprint-26 sweep quality, note 41)

  - Location: carat.rb:2
  - Why: drift: the comment says every file is pulled in here once and CLAUDE.md calls carat.rb the production require graph, but six production files are not named: carat/domain/border_style.rb, carat/domain/folds.rb, carat/adapters/indent_guides.rb, carat/adapters/whitespace_marks.rb, carat/use_cases/actions/search_handler.rb, carat/use_cases/concerns/undo_syncing.rb, reached only through other files
  - Fix: add each in its layer block, or reword the comment
  - Also: CLAUDE.md, carat/domain/border_style.rb, carat/domain/folds.rb, carat/adapters/indent_guides.rb, carat/adapters/whitespace_marks.rb, carat/use_cases/actions/search_handler.rb, carat/use_cases/concerns/undo_syncing.rb
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### carat.rb:2: the comment says every file is pulled in here (sprint-22 sweep quality)
  - Location: `carat.rb:2`
  - Why: the comment says every file is pulled in here once, but carat/adapters/indent_guides.rb, carat/domain/border_style.rb, carat/domain/folds.rb, carat/use_cases/actions/search_handler.rb, and carat/use_cases/concerns/undo_syncing.rb are reached only through other files require_relative lines
  - Fix: add them to carat.rb in layer order, or reword the comment
  - Also: carat/adapters/indent_guides.rb, carat/domain/border_style.rb, carat/domain/folds.rb, carat/use_cases/actions/search_handler.rb, carat/use_cases/concerns/undo_syncing.rb

  ### methods_sent calls Json.parse without requiring carat/domain/json, relying on carat.rb's at carat/doubles/fake_processes.rb:140 (sprint-30 sweep quality, note 73)

  - Location: carat/doubles/fake_processes.rb:140
  - Why: methods_sent calls Json.parse without requiring carat/domain/json, relying on carat.rb's load order
  - Fix: add require_relative ../domain/json
  - Also: carat/doubles/fake_processes.rb
  - Category: editor
  - Added: 2026-11-23

## Task 14: The README's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/README.md.md (1)
- Heading: ### Spinel's MIT notice does not travel with the vendored generated header
- Where: README.md:1 to :68 (68 lines at 2e10ebe); tools/readme_rewrite_test.sh's backlog-moved and review-backlog groups, which make tools-test runs, read this entry and docs/conventions.md's two moved entries in the sweep sprints now (this file and docs/sprints/sprint.20261204T221836Z.md), the plan having changed them
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/docs_lint.sh row in tools/tools_test.sh or a tools/readme_rewrite_test.sh group (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/README.md.md (1):
  ### Spinel's MIT notice does not travel with the vendored generated header

  - Location: README.md, the credit line, and tools/spinel/spinel_rt_responds_generated.h.
  - Why: the MIT condition asks that Spinel's copyright and permission notice go with copies of substantial portions; the credit line names the license without carrying that notice for the vendored header. Found by the quality review of mit-license (advisory).
  - Fix outline: in a later item, put Spinel's copyright line and MIT notice in a comment at the top of the tools/spinel/ files, or record in the design why the generated method-name tables need none.
  - Also: tools/spinel/spinel_rt_responds_generated.h
  - Category: design
  - Added: 2026-11-15
