# Sprint 20261204T221836Z

Decisions: the user's request of 2026-12-04, before sleeping (the user's words: "create more sprint plans to cleanup! Now per folder like you have said for the rest of the backlog ok? Get like at least 10 folders per sprint"), plans three folder sweep sprints, one sprint file each, written in this one run (change plan-backlog-folders), covering the rest of the backlog: sweep five, the use cases (docs/sprints/sprint.20261204T221834Z.md; change backlog-sweep-five, branch chore/backlog-sweep-five), sweep six, the core and its edges (docs/sprints/sprint.20261204T221835Z.md; change backlog-sweep-six, branch chore/backlog-sweep-six), and sweep seven, the tests, docs, specs, and CI (docs/sprints/sprint.20261204T221836Z.md; change backlog-sweep-seven, branch chore/backlog-sweep-seven); this sprint, sweep seven, holds 8 tasks over 30 folders in the user's order: test split by file name into two tasks (a to d: adapters_, domain_, drivers_; e to z: editor_, plugins_, smoke_, use_cases_), test/runner, docs, .github/workflows, .claude, openspec/specs (8 spec folders), and openspec/changes/archive (17 archived change folders): 134 entries of 76 backlog files; of these folders the file sweeps keep test/lint.rb, test/use_cases_plugins.rb, .github/workflows/ci.yml, and the two queues' backlog files, and the hold keeps docs/compatibility.md; an archived change is a record and never rewritten, so the archive task closes its entries as gone or as moved to the kept file the defect lives on in; the queue items naming entries of these files move with them: from docs/queue-backlog.md, Pool item 9's `ci-trust-lows` (its Low 1, scan.yml:25) and Pool item 10's `testing-tidy` (66, 67), their lines narrowed, and `map-currency` (its last part, 65) leaves the queue; each entry is moved here whole and its backlog file removed, on the recipe of the sweep sprint (docs/sprints/sprint.20261204T002453Z.md): each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, so each Where line gives the files' lines at planning (2e10ebe) and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) is recorded in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed here; left out, their backlog files kept where they are: the 30 files of the three file sweeps the plan-backlog-sweeps run plans beside this one (sweeps two, three, and four; their sprint files were not on main when this plan started), and the 33 files on hold until Glass warm round 2 merges (the files round 2 re-skins: what facet-polish changes plus the theme, colour, glyph, icon, and explorer-row files, listed in the Decisions of docs/queue-backlog.md); the backlog files of docs/queue-backlog.md and docs/queue-feature.md belong to sweep three, not to these sweeps; ordering: the three go on track A in order, five, six, seven, after sweep four, and workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint, both recorded in the Decisions of docs/queue-feature.md; delivered under the overlap rule the user set on 2026-12-04: no code shared with a running delivery beyond docs/, openspec/, the Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh, and README.md; the Pool item numbers cited here are those at planning (2e10ebe), before bench-scenarios leaving renumbered docs/queue-backlog.md's Pool after its item 1; the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md, the backlog entries left on removed v1 code) no longer covers the files of these three sweeps, narrowed there, and each sweep closes its own v1 entries as gone; docs/sprints/deferred.md's one entry (rename and delete by descriptor) is no backlog entry and stays there.

## Task 1: The tests' backlog, files a to d, is triaged and its live entries fixed

- Source: 18 backlog files, 38 entries: docs/backlog/test/adapters_assembly.rb.md (2); docs/backlog/test/adapters_definitions.rb.md (5); docs/backlog/test/adapters_frame_presenter.rb.md (3); docs/backlog/test/adapters_hover.rb.md (6); docs/backlog/test/adapters_language_gateway.rb.md (2); docs/backlog/test/adapters_pathless_language.rb.md (1); docs/backlog/test/adapters_screen_presenter.rb.md (1); docs/backlog/test/adapters_server_completions.rb.md (2); docs/backlog/test/adapters_tab_bar.rb.md (4); docs/backlog/test/domain_edits.rb.md (1); docs/backlog/test/domain_fuzzy_match.rb.md (1); docs/backlog/test/domain_global.rb.md (1); docs/backlog/test/domain_grammar.rb.md (1); docs/backlog/test/domain_jump_list.rb.md (1); docs/backlog/test/domain_selection.rb.md (1); docs/backlog/test/domain_substitute.rb.md (1); docs/backlog/test/domain_theme.rb.md (3); docs/backlog/test/drivers_process_runner.rb.md (2)
- Heading: ## Two assembly test labels name too few holders; ### :normal and :p tests and docs miss what the code promises (vim-line-commands-c late findings); ## Definition commands lack a table-driven test; ## An edited read-only gd target's unsaved-work errors have no test; ## Nothing proves the read-only gd target is synced with the language server; ## The replace-jump tests leave three paths unchecked; ### Quality advisory: unused resize helper in definitions and signature rigs (test/adapters_definitions.rb:39); ### Two tests scan the palette rows by hand (sprint-18 review quality); ### The group-only repaint check draws into a freshly allocated frame; ### The bracket pair table has no multibyte or scrolled row (sprint-19 review quality); ## The K tests are one scripted sequence; ## Hover paths in the spec or the code have no test; ### Quality advisory: drawn helper and resizable Rig copied across float tests (test/adapters_hover.rb:216); ### Quality advisory: unguarded hover float lookup (test/adapters_hover.rb:383); ### Quality advisory: drawn helper duplicated in three tests (test/adapters_hover.rb:215); ### No hover test shows a flowed paragraph, and the README names the flow only for the reading view; ### No replayed incremental sync row over a CRLF buffer; ### The gateway test's synced helper repeats in_dir and ready_with; ## The pathless sync row starts its window after the file type is set; ## The screen presenter's first painted row test accepts two outputs; ## The server completions test copies EditorHarness; ## The resolve cases repeat their setup three times; ## The tab-bar test's unlisted fixture reads ambiguously; ### Quality: the modified-mark width table does not prove the change, test/adapters_tab_bar.rb:105; ### The MODIFIED scenario title still says gem; ### Buffer-tabs scenario title still says gem after the gem was removed; ### A revert test pins folds misaligned with their reverted lines; ## The completion ranking table checks a copy of the ranking; ### test-one cannot compile test/domain_global.rb alone; ### test/domain_grammar.rb:15 two forms of reading a table element; ## Jump list tidy at 9a92265; ### Test tables pass unconverted values; ### The never-built substitute check fails its reverted fix only by exhausting memory; ### The theme test's BG and FG 256-color row proves nothing new; ### The theme palette lookup row misses a reordered PALETTES; ### The panel color cases check the role the sprint did not change (sprint-18 review quality); ### Process runner deadline test waits the full two seconds; ### The stalled server test does not prove the blocked write path and sleeps 0.7 s
- Where: test/adapters_assembly.rb:1 to :245 (245 lines at 2e10ebe), its entries citing :103, :126 as of their writing; test/adapters_definitions.rb:1 to :604 (604 lines at 2e10ebe), its entries citing :39, :184, :406, :433, :516 as of their writing; test/adapters_frame_presenter.rb:1 to :1227 (1,227 lines at 2e10ebe), its entries citing :167, :183, :270 as of their writing; test/adapters_hover.rb:1 to :400 (400 lines at 2e10ebe), its entries citing :176, :215, :216, :232, :383 as of their writing; test/adapters_language_gateway.rb:1 to :566 (566 lines at 2e10ebe), its entries citing :67, :112 as of their writing; test/adapters_pathless_language.rb:1 to :130 (130 lines at 2e10ebe), its entries citing :88 as of their writing; test/adapters_screen_presenter.rb:1 to :425 (425 lines at 2e10ebe), its entries citing :318 as of their writing; test/adapters_server_completions.rb:1 to :450 (450 lines at 2e10ebe), its entries citing :17, :24, :38, :154, :384 as of their writing; test/adapters_tab_bar.rb:1 to :282 (282 lines at 2e10ebe), its entries citing :31, :105, :125 as of their writing; test/domain_edits.rb:1 to :257 (257 lines at 2e10ebe), its entries citing :221 as of their writing; test/domain_fuzzy_match.rb:1 to :124 (124 lines at 2e10ebe), its entries citing :17 as of their writing; test/domain_global.rb:1 to :186 (186 lines at 2e10ebe); test/domain_grammar.rb:1 to :181 (181 lines at 2e10ebe), its entries citing :15 as of their writing; test/domain_jump_list.rb:1 to :98 (98 lines at 2e10ebe), its entries citing :78 as of their writing; test/domain_selection.rb:1 to :138 (138 lines at 2e10ebe), its entries citing :47 as of their writing; test/domain_substitute.rb:1 to :239 (239 lines at 2e10ebe); test/domain_theme.rb:1 to :795 (795 lines at 2e10ebe), its entries citing :376, :453, :551 as of their writing; test/drivers_process_runner.rb:1 to :166 (166 lines at 2e10ebe), its entries citing :60, :91 as of their writing; drivers_process_runner.rb sorts under d, so it is here; test/lint.rb's and test/use_cases_plugins.rb's backlog files are in the plan-backlog-sweeps run's file sweeps
- Accepted when: each of the 38 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the test file's own row, made to fail first against the code it checks (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 18 backlog files (38):
  From docs/backlog/test/adapters_assembly.rb.md (2):

  ## Two assembly test labels name too few holders

  - Where: the labels `the last search, in the searches and the substitute` and `the search history, in the searches and the substitute` in `test/adapters_assembly.rb` lines 103 and 104 at 4f653d2. Two quality advisories in `implement-contracts`.
  - Why it matters: the rows now also check the command line, the prompt, and the frame presenter, so the labels mislead a reader of a failure.
  - Fix outline: shorten them to `the last search` and `the search history` and rewrite the snapshot with `make snapshots`.
  - Category: code-quality
  - Added: 2026-11-07

  ### :normal and :p tests and docs miss what the code promises (vim-line-commands-c late findings)

  - Where: `test/adapters_assembly.rb:126`, `test/editor_line_commands.rb:171`, `:176`, `carat/use_cases/ex/print_command_handler.rb:34`, `docs/architecture.md:200`, `carat/use_cases/dispatcher.rb:75`, at 522a0e1.
  - Why it matters: the one-instance check names only the controller though `NormalCommandHandler` holds `HandleKey` in a reader; a scenario comment sits above the wrong rows (sprint-17 review); only `:undo` is tested of the four undo commands `docs/compatibility.md` promises sync under `:normal`; E749 is given for one empty line where Neovim prints it, not listed as a difference; section 6 names `Outcome` as ok and message, without printed; `transaction_edits` is read for every dispatched key though only record uses it.
  - Fix outline: add the holder to the strangers list, move the comment, add a `:redo` row, list E749 under Differences, name `printed` and `Outcome.from_print`, read the edits inside the change branch. Queued in `normal-command-fixes`.
  - Also: test/editor_line_commands.rb, carat/use_cases/ex/print_command_handler.rb, docs/architecture.md, carat/use_cases/dispatcher.rb, docs/compatibility.md
  - Category: code-quality
  - Added: 2026-11-18

  From docs/backlog/test/adapters_definitions.rb.md (5):

  ## Definition commands lack a table-driven test

  - Where: `test/adapters_definitions.rb` line 184 at fafe59c, which the `gd`, Ctrl-O, and Ctrl-I rows of `docs/compatibility.md` point at, a sequence of asserts. Quality advisory in `definitions`.
  - Why it matters: CLAUDE.md asks a table-driven test of each Neovim command; the answer shapes (Location, list, LocationLink, escapes, relative, NUL, negative, non-file) fit a table and would be easier to extend.
  - Fix outline: a `t.table` of answers to the position or message reached.
  - Also: docs/compatibility.md, CLAUDE.md
  - Category: code-quality
  - Added: 2026-11-10

  ## An edited read-only gd target's unsaved-work errors have no test

  - Where: `test/adapters_definitions.rb` line 406, the read-only target rows. Quality advisory in `gd-ghost-tab`.
  - Why it matters: since `gd-ghost-tab` an edited read-only buffer counts as unsaved work (E37 on `gd`, Ctrl-O, `:e`, and `:b` away from it, E162 on quit), which the old scratch view never raised, so a regression in that behavior would pass the suite.
  - Fix outline: after `x` in the read-only buffer, assert that `:bp` reports E37, `:q` reports E162, and `:e!` clears the modified flag.
  - Category: code-quality
  - Added: 2026-11-10

  ## Nothing proves the read-only gd target is synced with the language server

  - Where: `test/adapters_definitions.rb` line 433. Quality advisory in `gd-ghost-tab`.
  - Why it matters: the `gd-ghost-tab` proposal opens the read-only buffer to the server (didOpen) so `gd` follows on from it, but no test asserts the didOpen or a `gd` from inside it, so losing the sync would pass the suite.
  - Fix outline: assert the fake server received didOpen for `/gems/c.rb` and that `gd` from that buffer visits a target.
  - Category: code-quality
  - Added: 2026-11-10

  ## The replace-jump tests leave three paths unchecked

  - Where: `test/adapters_definitions.rb:516` and `:519`, `test/adapters_tab_bar.rb:96`, against `docs/compatibility.md:288` and `carat/adapters/tab_bar.rb:76`. Quality advisory of `jump-replace-tab`. Raised again at be4b63a (owner moved from `jump-list` to `buffer-list-tidy`).
  - Why it matters: no row runs `:bd` after a replace jump to prove `BufferList#replacement_for` skips the unlisted buffer; no tab-bar row has an unlisted current buffer (the `anchor = first if anchor < 0 || current.tabless?` fallback) or unlisted buffers beside tab-page numbers; and the other `jump_case` rows read tabs through `tab_names`, which re-applies `Buffer#tabless?` instead of reading the painted row, while one block repeats the setup of the back-and-forth row to read it.
  - Fix outline: a `jump_case` row running `:bd` with a second tabbed buffer; rows with current 0 and with pages 2 in the unlisted table; `r.frame.row_text(0)` in `jump_case`'s output and the separate block dropped. Queue item `buffer-list-tidy`.
  - Also: test/adapters_tab_bar.rb, docs/compatibility.md, carat/adapters/tab_bar.rb
  - Category: code-quality
  - Added: 2026-11-10

  ### Quality advisory: unused resize helper in definitions and signature rigs (test/adapters_definitions.rb:39)

  - Location: test/adapters_definitions.rb:39 and test/adapters_signature.rb:39
  - Why: dead code; the resize helper and the @rows/@cols state are unused there, only adapters_hover calls resize.
  - Fix: drop them from those two rigs.
  - Also: test/adapters_signature.rb
  - Category: code-quality
  - Added: 2026-11-14

  From docs/backlog/test/adapters_frame_presenter.rb.md (3):

  ### Two tests scan the palette rows by hand (sprint-18 review quality)
  - Location: `test/adapters_frame_presenter.rb:183` (`palette_rgb`), `test/domain_theme.rb` (`role_row`).
  - Why it matters: the same lookup is written twice over the 4-value palette rows.
  - Fix outline: one `Domain::Themes` reader of a role's 24-bit color, or one shared test helper, used by both.
  - Also: test/domain_theme.rb
  - Category: code-quality
  - Added: 2026-11-18

  ### The group-only repaint check draws into a freshly allocated frame

  - Location: test/adapters_frame_presenter.rb:270
  - Why: the resize to 7 rows at :259 allocates both frames anew, so the repaint check draws into a fresh second frame that repaints every row whatever the record holds, and does not prove task 1.3's claim that a group-only change repaints.
  - Fix: draw once more at 7 rows before placing the warning-group sign, so the checked frame already holds the same glyph in the error group.
  - Category: code-quality
  - Added: 2026-11-19

  ### The bracket pair table has no multibyte or scrolled row (sprint-19 review quality)

  - Location: `test/adapters_frame_presenter.rb:167`
  - Why: pair_case has no row with multibyte text before the bracket or a window scrolled sideways (left > 0), where code-point indexing and fill_columns clipping could go wrong.
  - Fix: add a row with a non-ASCII character before ( and one scrolled left so only one bracket is visible. Queued in `render-tidy`.
  - Category: code-quality
  - Added: 2026-11-19

  From docs/backlog/test/adapters_hover.rb.md (6):

  ## The K tests are one scripted sequence

  - Where: `test/adapters_hover.rb` line 176 at 78078ad. Quality advisory in `quick-docs`.
  - Why it matters: CLAUDE.md asks a Neovim command for a table-driven test; the hover contents shapes are covered only along one script, so a new shape or a regression in one is hard to add or see.
  - Fix outline: drive the contents shapes (string, markup, language pair, list, null, error) and their expected rows from a table converted with typed helpers.
  - Also: CLAUDE.md
  - Category: ide
  - Added: 2026-11-07

  ## Hover paths in the spec or the code have no test

  - Where: `test/adapters_hover.rb` line 232 at 78078ad, the cancellation block; `forget_server` (the hover ask) and the `hoverProvider` check in `carat/adapters/json_rpc_language_gateway.rb`, and the float's close in `carat/use_cases/docs/show_hover.rb`. Quality advisory in `quick-docs`.
  - Why it matters: `forget_server` (the hover ask) on a crash or stop with a hover in flight, `hoverProvider` given as an object, and the float closing on `:q`, a window switch, or a buffer change can regress without a test failing.
  - Fix outline: add those cases beside the cancellation block.
  - Also: carat/adapters/json_rpc_language_gateway.rb, carat/use_cases/docs/show_hover.rb
  - Category: ide
  - Added: 2026-11-07

  ### Quality advisory: drawn helper and resizable Rig copied across float tests (test/adapters_hover.rb:216)

  - Location: test/adapters_hover.rb:216, copies in test/adapters_signature.rb:197 and test/adapters_definitions.rb:285
  - Why: duplication and test conventions; the drawn helper and the resizable Rig (@rows, @cols, resize) are copied verbatim, and drawn returns a mixed Array[untyped] instead of an object with typed readers.
  - Fix: move one drawn helper returning a small record with typed readers into the shared test support and reuse it.
  - Also: test/adapters_signature.rb, test/adapters_definitions.rb
  - Category: ide
  - Added: 2026-11-14

  ### Quality advisory: unguarded hover float lookup (test/adapters_hover.rb:383)

  - Location: test/adapters_hover.rb:383
  - Why: floats.at(floats.index_of(...)) has no guard for a missing float, unlike test/adapters_definitions.rb:592, so a missing hover float indexes -1 instead of failing clearly.
  - Fix: guard with at < 0 ? [] : drawn(...) as the definitions test does.
  - Also: test/adapters_definitions.rb
  - Category: ide
  - Added: 2026-11-14

  ### Quality advisory: drawn helper duplicated in three tests (test/adapters_hover.rb:215)

  - Location: test/adapters_hover.rb:215, copies in test/adapters_definitions.rb:284 and test/adapters_signature.rb:196
  - Why: duplication; the same drawn helper is copied into three test files.
  - Fix: keep one shared helper in the test support or the rig the three share.
  - Also: test/adapters_definitions.rb, test/adapters_signature.rb
  - Category: ide
  - Added: 2026-11-14

  ### No hover test shows a flowed paragraph, and the README names the flow only for the reading view
  - Location: test/adapters_hover.rb, README.md:69
  - Why: MarkdownText.parse is shared, so the paragraph and quote flow and the hanging prefix also reach the hover and completion floats, but no test proves it there and the README states it only for the reading view.
  - Fix: add a two-line paragraph case to test/adapters_hover.rb and say in the README's floats sentence that paragraphs and quotes flow there too.
  - Also: README.md
  - Category: ide
  - Added: 2026-11-17

  From docs/backlog/test/adapters_language_gateway.rb.md (2):

  ### No replayed incremental sync row over a CRLF buffer
  - Location: test/adapters_language_gateway.rb:112
  - Why: no replayed row covers a CRLF buffer under sync kind 2, though the design relies on ranges joined with the buffer's own ending staying right.
  - Fix: add a replayed row over a CRLF file to the sync kind 2 table.
  - Category: ide
  - Added: 2026-11-17

  ### The gateway test's synced helper repeats in_dir and ready_with
  - Location: test/adapters_language_gateway.rb:67 and :23
  - Why: synced repeats in_dir with another file text, then ready_with's open and initialize steps.
  - Fix: give in_dir a text parameter and build synced from it plus ready_with's steps.
  - Category: ide
  - Added: 2026-11-17

  From docs/backlog/test/adapters_pathless_language.rb.md (1):

  ## The pathless sync row starts its window after the file type is set

  - Where: `test/adapters_pathless_language.rb` line 88 at 2ccf124: the sync row counts the sent methods only from after `:set filetype=ruby` and two idle ticks. Quality advisory in `docs-nil-path`.
  - Why it matters: a didOpen sent for the pathless buffer at the first sync after the file type is set falls outside the window, so the row does not prove on its own that the buffer is never opened (a later didChange would still show it).
  - Fix outline: take `from = r.processes.bodies.length` before typing `:new<CR>`, so the window covers every sync of the pathless buffer.
  - Category: ide
  - Added: 2026-11-09

  From docs/backlog/test/adapters_screen_presenter.rb.md (1):

  ## The screen presenter's first painted row test accepts two outputs

  - Where: `test/adapters_screen_presenter.rb` (line 318 at `theme-tokens`), whose assertion joins two expected sequences with `||`.
  - Why it matters: the test does not pin what the presenter writes for the first painted row, so a regression to the other sequence passes.
  - Fix outline: assert the one exact sequence the snapshot shows.
  - Category: code-quality
  - Added: 2026-11-05

  From docs/backlog/test/adapters_server_completions.rb.md (2):

  ## The server completions test copies EditorHarness

  - Where: `test/adapters_server_completions.rb` line 17 at cd87445 (the `Rig` class copies `type`, `wait`, and `pump` because `carat/doubles/editor_harness.rb` line 38 hard-wires `FixedCompletions`), and its `CompletionRequest` record table (lines 154 to 173). Periodic quality at cd87445. At c1b3a12 there are three rig copies: `test/adapters_signature.rb` line 17, `test/adapters_hover.rb`, and `test/adapters_server_completions.rb` (periodic quality); at 7711421 four, with `test/editor_breadcrumbs.rb` line 24 (note 34). At 2ccf124 seven test files declare `class Rig`, `test/adapters_pathless_language.rb` line 17 among them (quality advisory in `docs-nil-path`).
  - Why it matters: two harnesses drift, and a domain record is tested in an adapter test.
  - Fix outline: let the harness take any completion port and drive the test through it; move the record table to a domain test. Queued in `completion-tidy`.
  - Also: carat/doubles/editor_harness.rb, test/adapters_signature.rb, test/adapters_hover.rb, test/editor_breadcrumbs.rb, test/adapters_pathless_language.rb
  - Category: ide
  - Added: 2026-11-07

  ## The resolve cases repeat their setup three times

  - Where: `test/adapters_server_completions.rb` line 384 at e1a647c: the two cancellation cases repeat the resolve case's setup (a rig with `resolveProvider`, type `ifi`, answer three described items, `<C-n><C-n>`, wait for `completionItem/resolve`). Quality advisory in `completion-docs`.
  - Why it matters: a change to the resolve flow has to be made three times in the test.
  - Fix outline: extract a helper such as `resolving(r)` returning the rig with a resolve in flight, beside `completing`. Queued in `completion-docs-tidy`.
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/test/adapters_tab_bar.rb.md (4):

  ## The tab-bar test's unlisted fixture reads ambiguously

  - Where: `test/adapters_tab_bar.rb:31` and `:65`. Quality advisory of `jump-replace-tab`.
  - Why it matters: the setup strips `*` then `~` but tests both flags with `start_with?` on the raw name, so `~*a.txt` or `*~a.txt` would build a buffer other than the one written; the `unlisted` comment reads as if three paths were listed twice.
  - Fix outline: read each prefix once into a flag, or document the one allowed order; reword the comment to "The paths f0.txt to f9.txt with f0.txt, f3.txt, and f9.txt left unlisted by a jump: seven tabs." Backlog batches (test hygiene).
  - Category: code-quality
  - Added: 2026-11-10

  ### Quality: the modified-mark width table does not prove the change, test/adapters_tab_bar.rb:105

  - Why: the table passes unchanged on main's code because every shipped mark is already one cell, it compares `String#index` character offsets rather than cell columns, and its labels nerd, unicode, and ascii do not name the scenario in the snapshot.
  - Fix: label the rows `<set>: the modified mark keeps the tab's width` and compare the cell column of b.txt's first cell.
  - Category: code-quality
  - Added: 2026-11-14

  ### The MODIFIED scenario title still says gem
  - Location: openspec/changes/tabs-only-dot/specs/buffer-tabs/spec.md:14, test/adapters_tab_bar.rb:125, tasks.md 1.1
  - Why: the scenario "The ascii icons give the ascii gem and separator" asserts no gem; a MODIFIED block must keep its title to match the main spec.
  - Fix: a later change renames it to "The ascii icons give the ascii separator and no gem" in the main spec, the test label, and its tasks.
  - Category: code-quality
  - Added: 2026-11-21

  ### Buffer-tabs scenario title still says gem after the gem was removed
  - Location: the buffer-tabs spec scenario 'The ascii icons give the ascii gem and separator', test/adapters_tab_bar.rb:125 comment, the archived tabs-only-dot tasks.md 1.1
  - Why: the scenario now asserts no gem, but a MODIFIED block must keep the title, so the name no longer fits.
  - Fix: a later change renames it 'The ascii icons give the ascii separator and no gem' in the spec (as a RENAMED requirement), the test comment, and the task.
  - Category: code-quality
  - Added: 2026-11-21

  From docs/backlog/test/domain_edits.rb.md (1):

  ### A revert test pins folds misaligned with their reverted lines
  - Location: test/domain_edits.rb:221
  - Why: the assertion 'a revert with no fresh mark puts back no old copy' pins folds [2,3],[4,5] against lines already reverted to six rows, enshrining folds misaligned with their lines as expected.
  - Fix: assert only that no stale copy comes back (a fold count or a fold the stale copy would differ in), or shift the folds back in revert_to as the signs are.
  - Category: code-quality
  - Added: 2026-11-18

  From docs/backlog/test/domain_fuzzy_match.rb.md (1):

  ## The completion ranking table checks a copy of the ranking

  - Where: `ranked` in `test/domain_fuzzy_match.rb` (line 17 at 334d899) copies the insertion sort of `ShowCompletion#ranked` in `carat/use_cases/completion/show_completion.rb`. Quality advisory in `completion`.
  - Why it matters: the ranking table checks the test's copy, not the production order, so a change to `ShowCompletion`'s ranking passes the test unseen.
  - Fix outline: move the ranking into the domain (`FuzzyMatch.rank` or `CompletionMenu#rank`), call it from `ShowCompletion`, and point the table at it.
  - Also: carat/use_cases/completion/show_completion.rb
  - Category: code-quality
  - Added: 2026-11-07

  From docs/backlog/test/domain_global.rb.md (1):

  ### test-one cannot compile test/domain_global.rb alone

  - Location: test/domain_global.rb, its standalone compile failing at carat/use_cases/history/list_undo.rb:27 and carat/use_cases/history/walk_history.rb:168 (a finding the core-correctness contributor handed over that never reached the backlog; its retrospective).
  - Why: make test-one T=test/domain_global.rb does not compile though the whole runner passes, so the global command's tests cannot be checked alone; 1 of 4 handed findings of core-correctness was lost.
  - Fix outline: reproduce with make test-one, name the typing the standalone program loses at those two lines, and type it or record the pitfall in docs/spinel-notes.md, accepted when the standalone compile passes. Queue item `tools-docs-tidy`.
  - Also: carat/use_cases/history/list_undo.rb, carat/use_cases/history/walk_history.rb, docs/spinel-notes.md
  - Category: code-quality
  - Added: 2026-11-15

  From docs/backlog/test/domain_grammar.rb.md (1):

  ### test/domain_grammar.rb:15 two forms of reading a table element

  - Quality advisory, one clear way: DomainGrammarTest wraps Carat::Json.element as at while about thirty other test files call Carat::Json.element inline, and the tests use a JSON reader as a general untyped-array reader.
  - Fix: pick one form, either a named element reader in Carat::Testing used by every test or the inline call everywhere with at dropped.
  - Category: code-quality
  - Added: 2026-11-15

  From docs/backlog/test/domain_jump_list.rb.md (1):

  ## Jump list tidy at 9a92265

  - Where: `test/domain_jump_list.rb:78` (a Ctrl-I row labeled Ctrl-O); `carat/domain/jump_list.rb:37` (`push` loops though one entry per line exists, and `length_after_push` at :95 repeats the scan); `carat/domain/jump_list.rb:4` (comment wrapped at 37 against 72 columns); `carat/use_cases/definitions/walk_jumps.rb:42` (a gone buffer's entry is dropped and the key does nothing, where Neovim steps on, unstated in `docs/compatibility.md:70`). Periodic quality.
  - Why it matters: a mislabeled row and a behavior gap with no compatibility note.
  - Fix outline: relabel, one line-index helper, rewrap, and step past dropped entries or record the difference. Queue item `definitions-tidy`.
  - Also: carat/domain/jump_list.rb, carat/use_cases/definitions/walk_jumps.rb, docs/compatibility.md
  - Category: code-quality
  - Added: 2026-11-10

  From docs/backlog/test/domain_selection.rb.md (1):

  ### Test tables pass unconverted values

  - Location: test/domain_selection.rb:47 and 49, test/editor_operators.rb:145-147, test/editor_insert.rb:40-42, test/editor_completion.rb:71 (sprint-4 sweep, quality).
  - Why: table inputs reach the library unconverted, against the typed-helper rule.
  - Fix: convert with .to_s, .to_i, or ints first.
  - Also: test/editor_operators.rb, test/editor_insert.rb, test/editor_completion.rb
  - Category: code-quality
  - Added: 2026-11-14

  From docs/backlog/test/domain_substitute.rb.md (1):

  ### The never-built substitute check fails its reverted fix only by exhausting memory
  - Location: test/domain_substitute.rb, "a replacement past the budget is never built" (files-ex-lows quality review).
  - Why: with the charge moved back after the build, the check builds a 16 GiB string, so a regression shows as a runner killed or stalled for want of memory rather than as one FAIL line; the outcome of the fixed code (stopped, unchanged) is the same as the old code's once it had built the string, so no smaller observable tells the two apart.
  - Fix: count the bytes `Replacement.expand` builds through a counter the test can read (a `SearchBudget` member of bytes built, or a test double of the budget that records the charges in order), and assert the charge came before any byte was built, with a small string.
  none
  - Category: code-quality
  - Added: 2026-11-22

  From docs/backlog/test/domain_theme.rb.md (3):

  ### The theme test's BG and FG 256-color row proves nothing new
  - Location: test/domain_theme.rb:453
  - Why: every shipped palette already gives -1 as the BG and FG 256-color index, so this row passed before the change and no test fails if the indexes256[BG]/[FG] clearing at carat/domain/themes.rb:510-511 is removed; quality advisory from carat-palette-b.
  - Fix: add a row that calls D::Themes.from_palette with a small palette giving FG and BG a 256 index and asserts fg256/bg256(H::NORMAL) are -1 when not painted.
  - Also: carat/domain/themes.rb
  - Category: code-quality
  - Added: 2026-11-15

  ### The theme palette lookup row misses a reordered PALETTES
  - Location: test/domain_theme.rb:376
  - Why: the lookup row checks only that the lengths match and no two palettes are equal, so a reordered PALETTES (ONE_DARK and ONE_LIGHT swapped, say) still passes and draws another palette for a name, which the proposal says this row prevents; quality advisory from carat-palette-b.
  - Fix: assert each name's find(name, "theme").bg(H::NORMAL) against a table of each palette's BG color.
  - Category: code-quality
  - Added: 2026-11-15

  ### The panel color cases check the role the sprint did not change (sprint-18 review quality)
  - Location: `test/domain_theme.rb:551`.
  - Why it matters: the cases check `bg(H::STATUS)` (0x2e3346, 0xe3e6ef) while the label names the PANEL_NC and FLOAT change.
  - Fix outline: drop the block or check TAB_LINE, STATUS_NC, and NORMAL_FLOAT.
  - Category: code-quality
  - Added: 2026-11-18

  From docs/backlog/test/drivers_process_runner.rb.md (2):

  ### Process runner deadline test waits the full two seconds
  - Location: test/drivers_process_runner.rb:60
  - Why: the deadline test waits the full 2-second CAPTURE_SECONDS on every make test run.
  - Fix: accept it knowingly, or let the driver take the deadline as a constructor keyword so the test passes a short one.
  - Category: code-quality
  - Added: 2026-11-16

  ### The stalled server test does not prove the blocked write path and sleeps 0.7 s
  - Location: test/drivers_process_runner.rb:91
  - Why: the stalled case relies on `sleep 0.2` for the writer thread to block in `write` before `stop`; when it has not, the write fails at once on the closed pipe and the case still passes without exercising the blocked write, and its three sleeps add 0.7 s to every test run.
  - Fix: stop only after a second write returns while the first is pending (or poll until the outbox is drained into the pipe), and drop the sleep before `stop_cat`, which the next spawn does not need.
  - Category: code-quality
  - Added: 2026-11-17

## Task 2: The tests' backlog, files e to z, is triaged and its live entries fixed

- Source: 19 backlog files, 30 entries: docs/backlog/test/editor_breadcrumbs.rb.md (2); docs/backlog/test/editor_case_operators.rb.md (2); docs/backlog/test/editor_cmdline_complete.rb.md (1); docs/backlog/test/editor_colorscheme.rb.md (1); docs/backlog/test/editor_explorer.rb.md (2); docs/backlog/test/editor_floats.rb.md (2); docs/backlog/test/editor_folds.rb.md (1); docs/backlog/test/editor_git_signs.rb.md (2); docs/backlog/test/editor_grammar.rb.md (1); docs/backlog/test/editor_key_hints.rb.md (2); docs/backlog/test/editor_lsp.rb.md (1); docs/backlog/test/editor_motions.rb.md (1); docs/backlog/test/editor_palette.rb.md (2); docs/backlog/test/editor_search.rb.md (1); docs/backlog/test/editor_tab_flows.rb.md (2); docs/backlog/test/editor_word_completion.rb.md (1); docs/backlog/test/plugins_explorer.rb.md (1); docs/backlog/test/smoke_editor.rb.md (3); docs/backlog/test/use_cases_toggle_reading.rb.md (2); docs/queue-backlog.md Pool item 10, `testing-tidy` (its sweep 66 and 67, smoke_editor.rb's entries, here; the line narrowed)
- Heading: ## Scratch split under breadcrumbs auto is untested; ### The winbar has no direct unit test of its own; ### Case operator test header comment runs past the wrap width; ### test/editor_case_operators.rb:151: passes untyped table values (input[0], input[2], Carat::Json.element(input[1], n)) to (sprint-22 sweep quality); ### The cmdline completion test comment says labels are joined by a space (sprint-25 review quality); ### hard-codes carat-dark's 256-color Normal sequence as a literal although at test/editor_colorscheme.rb:95 (sprint-26 sweep quality, note 38); ## Three explorer test rows spell out the DOCS tree inline; ## Explorer and icon tests pass raw table cells; ## :close in a float is not tested; ## Test helpers are copied across files; ### A fold test label repeats keys instead of naming the behavior; ### git_signs activation test does not assert the startup activation; ### git_signs split assertion cannot tell whether the split refreshed; ### test/editor_grammar.rb:47 untyped table values reach Cursor#move_to; ## The discovery tests copy their session helper; ### Quality advisory: sized_session repeats session (test/editor_key_hints.rb:65); ## The published helper's comment in the LSP test is wrapped unevenly; ### Area 6 tests and docs drift (sprint-14 sweep quality); ## cells_of in the palette test returns an array no caller reads whole; ### test/editor_palette.rb:131 wide_session duplicates plugin_session; ## A test helper's comment sits above the wrong method; ### No flow covers a buffer switch from a pinned documentation split; ### The tab-flow row blanks every separator character, a name with a pipe would lose it; ## No test pins that typing with no popup costs nothing more; ## Explorer test helpers and icon tables; ## test/smoke_editor.rb: intermittent snapshot mismatch under the check's parallel load; ### the NO_COLOR bar case asserts only that name and type at test/smoke_editor.rb:409 (sprint-32 sweep quality, note 66); ### sequence_before walks back to any ESC and then to the at test/smoke_editor.rb:87 (sprint-32 sweep quality, note 67); ### The markdown-reading spec has no scenario for a closed source; ### Brittle snapshot (sprint-20 review quality, use_cases_toggle_reading.rb:88)
- Where: test/editor_breadcrumbs.rb:1 to :377 (377 lines at 2e10ebe), its entries citing :209 as of their writing; test/editor_case_operators.rb:1 to :180 (180 lines at 2e10ebe), its entries citing :12, :151 as of their writing; test/editor_cmdline_complete.rb:1 to :143 (143 lines at 2e10ebe), its entries citing :30 as of their writing; test/editor_colorscheme.rb:1 to :101 (101 lines at 2e10ebe), its entries citing :95 as of their writing; test/editor_explorer.rb:1 to :494 (494 lines at 2e10ebe), its entries citing :53, :88, :114, :152, :199 as of their writing; test/editor_floats.rb:1 to :594 (594 lines at 2e10ebe), its entries citing :30, :116 as of their writing; test/editor_folds.rb:1 to :286 (286 lines at 2e10ebe), its entries citing :127 as of their writing; test/editor_git_signs.rb:1 to :316 (316 lines at 2e10ebe), its entries citing :61, :70 as of their writing; test/editor_grammar.rb:1 to :113 (113 lines at 2e10ebe), its entries citing :47 as of their writing; test/editor_key_hints.rb:1 to :271 (271 lines at 2e10ebe), its entries citing :21, :27, :65, :96 as of their writing; test/editor_lsp.rb:1 to :187 (187 lines at 2e10ebe), its entries citing :36 as of their writing; test/editor_motions.rb:1 to :157 (157 lines at 2e10ebe), its entries citing :105 as of their writing; test/editor_palette.rb:1 to :447 (447 lines at 2e10ebe), its entries citing :66, :131 as of their writing; test/editor_search.rb:1 to :223 (223 lines at 2e10ebe), its entries citing :8, :16 as of their writing; test/editor_tab_flows.rb:1 to :355 (355 lines at 2e10ebe), its entries citing :189 as of their writing; test/editor_word_completion.rb:1 to :128 (128 lines at 2e10ebe); test/plugins_explorer.rb:1 to :175 (175 lines at 2e10ebe), its entries citing :64, :78, :132 as of their writing; test/smoke_editor.rb:1 to :486 (486 lines at 2e10ebe), its entries citing :87, :409 as of their writing; test/use_cases_toggle_reading.rb:1 to :184 (184 lines at 2e10ebe), its entries citing :83, :88 as of their writing; test/lint.rb's and test/use_cases_plugins.rb's backlog files are in the plan-backlog-sweeps run's file sweeps, not here
- Accepted when: each of the 30 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the test file's own row, made to fail first against the code it checks (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 19 backlog files (30):
  From docs/backlog/test/editor_breadcrumbs.rb.md (2):

  ## Scratch split under breadcrumbs auto is untested

  - Location: test/editor_breadcrumbs.rb:209
  - Source: quality advisory, winbar-outline
  - Why: the requirement says a scratch split gets exactly the counted rows under every breadcrumbs mode and the design names the auto case beside two file windows as fixed, but only always is tested.
  - Fix outline: add a row with option.breadcrumbs auto and two file windows splitting 5<C-w>s from the scratch window, expecting 5 text rows and no winbar.
  - Category: code-quality
  - Added: 2026-11-15

  ### The winbar has no direct unit test of its own
  - Location: test/editor_breadcrumbs.rb
  - Why: the winbar's groups and the no-name word are proved only through the whole editor rig; a frame-level test with a held SymbolRequest would pin the unnamed-buffer row and the ascii separator without a language server double.
  - Fix: add test/adapters_winbar.rb (make new-test) with a Window, a SymbolRequest holding names, and rows for the unnamed buffer, the ascii separator, and the accent group.
  - Category: code-quality
  - Added: 2026-11-21

  From docs/backlog/test/editor_case_operators.rb.md (2):

  ### Case operator test header comment runs past the wrap width
  - Location: test/editor_case_operators.rb:12
  - Why: the extended header comment runs to 79 columns, past the wrap width of the comment around it, the same kind of point the operator_handler.rb rewrap closed.
  - Fix: rewrap the header comment.
  - Category: code-quality
  - Added: 2026-11-20

  ### test/editor_case_operators.rb:151: passes untyped table values (input[0], input[2], Carat::Json.element(input[1], n)) to (sprint-22 sweep quality)

  - Location: `test/editor_case_operators.rb:151`
  - Why: passes untyped table values (input[0], input[2], Carat::Json.element(input[1], n)) to the harness unconverted, against the typed table values rule, copied from test/editor_operators.rb:145-147
  - Fix: .to_s on the strings and .to_i on the elements (or the ints helper) in both files
  - Also: test/editor_operators.rb
  - Category: code-quality
  - Added: 2026-11-20

  From docs/backlog/test/editor_cmdline_complete.rb.md (1):

  ### The cmdline completion test comment says labels are joined by a space (sprint-25 review quality)
  - Location: `test/editor_cmdline_complete.rb:30`
  - Why: the comment of `typed` says the popup's labels are joined by a space, but `popup` (line 50) joins them with `,`.
  - Fix: say `,`.
  - Category: docs

  From docs/backlog/test/editor_colorscheme.rb.md (1):

  ### hard-codes carat-dark's 256-color Normal sequence as a literal although at test/editor_colorscheme.rb:95 (sprint-26 sweep quality, note 38)

  - Location: test/editor_colorscheme.rb:95
  - Why: hard-codes carat-dark's 256-color Normal sequence as a literal although the file builds sequences through SgrTable, so a palette tweak fails the test without a behavior change
  - Fix: compute it with SgrTable.sequence(Themes.find("carat-dark", "theme"), Highlight::NORMAL, C256) as test/editor_screen.rb:25 does
  - Also: test/editor_screen.rb
  - Category: code-quality
  - Added: 2026-11-22

  From docs/backlog/test/editor_explorer.rb.md (2):

  ## Three explorer test rows spell out the DOCS tree inline

  - Where: the rows 'Enter expands a directory', 'l expands it too', and 'h on a file goes to its parent' of `test/editor_explorer.rb` (lines 199, 200, and 224 at 136cc84) repeat the literal of the `DOCS` constant (line 88). Quality advisory of `explorer-folder-toggle`.
  - Why it matters: a change to the tree's rendering must be made in four places instead of one, and a missed copy reads as a different expected tree.
  - Fix outline: use `DOCS` in the three rows; the snapshot does not change.
  - Category: code-quality
  - Added: 2026-11-05

  ## Explorer and icon tests pass raw table cells

  - Where: `test/editor_explorer.rb` lines 114, 188, 235, 257, 297; `test/plugins_explorer.rb` lines 152 and 162; `test/domain_icons.rb` lines 53 and 89, at 5e4c140. Periodic quality. Queue item 38 (test hygiene).
  - Why it matters: the CLAUDE.md typed-table rule; line 137 of the first file already converts.
  - Fix outline: convert each cell with `.to_s`, `.to_i`, or `== true` before it reaches the library.
  - Also: test/plugins_explorer.rb, test/domain_icons.rb, CLAUDE.md
  - Category: code-quality
  - Added: 2026-11-09

  From docs/backlog/test/editor_floats.rb.md (2):

  ## :close in a float is not tested

  - Where: `test/editor_floats.rb` line 116 at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: the spec requires `:close` in a float to close only the float, but only `:q` and Ctrl-W c are tested, so a regression of `:close` would pass.
  - Fix outline: add a `:close` case beside the `:q` and Ctrl-W c cases.
  - Category: code-quality
  - Added: 2026-11-07

  ## Test helpers are copied across files

  - Where: `test/editor_floats.rb:30`; the `strings` helper in `test/domain_buffer.rb`, `test/domain_edits.rb`, `test/domain_global.rb`, `test/editor_floats.rb`. Periodic quality.
  - Why it matters: two bodies for one helper.
  - Fix outline: build the editor from `configured`, one `strings` helper in `Carat::Testing`. Backlog batches (test hygiene).
  - Also: test/domain_buffer.rb, test/domain_edits.rb, test/domain_global.rb
  - Category: code-quality
  - Added: 2026-11-10

  From docs/backlog/test/editor_folds.rb.md (1):

  ### A fold test label repeats keys instead of naming the behavior
  - Location: test/editor_folds.rb:127
  - Why: the label 'zf3jzozfj nests a fold at the outer fold's first row' repeats the keys of the drawing row at line 88 instead of naming the behavior it proves.
  - Fix: label it by the state it proves, for example 'zf at an open fold's first row adds a closed fold nested in it'.
  - Category: code-quality
  - Added: 2026-11-18

  From docs/backlog/test/editor_git_signs.rb.md (2):

  ### git_signs activation test does not assert the startup activation
  - Location: test/editor_git_signs.rb:70
  - Why: the scenario calls plugins.activate_all a second time on an editor the harness already activated before git was installed, a state bin/carat never reaches, so the startup activation itself is not asserted.
  - Fix: let EditorHarness take a processes double prepared before construction (or a with_plugins variant) and assert the first activation.
  - Category: code-quality
  - Added: 2026-11-16

  ### git_signs split assertion cannot tell whether the split refreshed
  - Location: test/editor_git_signs.rb:61
  - Why: the assertion 'a split keeps the branch' runs while git still answers main, so it cannot tell whether the split refreshed.
  - Fix: drop it, or script another branch before the window split if the split's refresh matters.
  - Category: code-quality
  - Added: 2026-11-16

  From docs/backlog/test/editor_grammar.rb.md (1):

  ### test/editor_grammar.rb:47 untyped table values reach Cursor#move_to

  - Quality advisory, typed table values and duplication (corrects the earlier note, which named editor_operators): the same move_to(Carat::Json.element(input[1], 0), Carat::Json.element(input[1], 1)) line, rewritten in 15 test files, still hands untyped table values to Cursor#move_to.
  - Fix: convert with .to_i as the typed-table rule says (test/editor_registers.rb already does), ideally through one shared helper.
  - Also: test/editor_registers.rb
  - Category: code-quality
  - Added: 2026-11-15

  From docs/backlog/test/editor_key_hints.rb.md (2):

  ## The discovery tests copy their session helper

  - Where: `plugin_session` in `test/editor_key_hints.rb` line 27 and in `test/editor_palette.rb` line 21, each repeating its file's `session` but for the plugin list, and the magic slice `row_of(...)[0, 55]` in `test/editor_palette.rb` line 96, at d828abb. Quality advisories in `discoverability`.
  - Why it matters: two copies of the same setup drift, and a slice at a counted width breaks silently when a description changes.
  - Fix outline: give each `session` a `plugins` argument (`plugins: []` at the existing rows) and drop `plugin_session`; assert `start_with?` on the expected prefix, or compare the whole rstripped row.
  - Also: test/editor_palette.rb
  - Category: code-quality
  - Added: 2026-11-09

  ### Quality advisory: sized_session repeats session (test/editor_key_hints.rb:65)

  - Location: test/editor_key_hints.rb:65
  - Why: duplication; sized_session repeats session (line 11) but for the cols and the wait count.
  - Fix: give session a cols parameter (the existing callers passing 80) and drop sized_session.
  - Category: code-quality
  - Added: 2026-11-14

  From docs/backlog/test/editor_lsp.rb.md (1):

  ## The published helper's comment in the LSP test is wrapped unevenly

  - Where: the comment above `published` in `test/editor_lsp.rb` (line 36 at 38d8c47). Quality advisory at `diagnostics-display`.
  - Why it matters: one line runs past 90 columns and the next holds a single word, unlike the rest of the file.
  - Fix outline: rewrap it to the file's width.
  - Category: ide
  - Added: 2026-11-07

  From docs/backlog/test/editor_motions.rb.md (1):

  ### Area 6 tests and docs drift (sprint-14 sweep quality)

  - Location: test/editor_motions.rb:105, :125 to :127, test/editor_text_objects.rb:67 to :69 (untyped table values); carat/domain/vim_pattern.rb:641 (collection_end comment), :674 (POSIX after private); docs/codebase-map.md:205 (LastSearch, SearchPrompt, VimPattern methods unnamed; code_class tested only in test/domain_line_cache.rb:115).
  - Why: the typed-table rule of CLAUDE.md, a comment that misstates the return, and map drift.
  - Fix outline: convert with to_s and to_i, reword and move the constant, name the methods and move the assertions. Queued in `motions-search-tidy`.
  - Also: test/editor_text_objects.rb, carat/domain/vim_pattern.rb, docs/codebase-map.md, test/domain_line_cache.rb, CLAUDE.md
  - Category: code-quality
  - Added: 2026-11-17

  From docs/backlog/test/editor_palette.rb.md (2):

  ## cells_of in the palette test returns an array no caller reads whole

  - Where: `cells_of` in `test/editor_palette.rb` line 66, at 6141633. Quality advisory of `palette-pad-crash`. Queue item `menu-hints`.
  - Why it matters: it computes the row's total cells that no caller reads (only the second value is used) and returns several values in an array, against the test-helper rule of `CLAUDE.md`.
  - Fix outline: return only the description's start cell as an Integer and drop the total.
  - Also: CLAUDE.md
  - Category: code-quality
  - Added: 2026-11-09

  ### test/editor_palette.rb:131 wide_session duplicates plugin_session

  Duplication: wide_session repeats plugin_session line for line except the plugin it passes. Fix: give plugin_session the plugin as a parameter and call it with Wide.new and Carat::Plugins::Hello::Plugin.new.
  - Category: code-quality
  - Added: 2026-11-14

  From docs/backlog/test/editor_search.rb.md (1):

  ## A test helper's comment sits above the wrong method

  - Where: `test/editor_search.rb`, the comment of the `editor` helper (lines 8 and 9 at d5036f4) now sits above the `group` helper `cursor-shapes` added, with `def self.editor` at line 16. Advisory of the periodic quality review at d5036f4.
  - Why it matters: the two comments read as one comment for `group`, and `editor` has none.
  - Fix outline: move the `editor` comment above `def self.editor`. Queued in the backlog item of `docs/queue.md` with the comment-wrap entry.
  - Category: code-quality
  - Added: 2026-11-05

  From docs/backlog/test/editor_tab_flows.rb.md (2):

  ### No flow covers a buffer switch from a pinned documentation split
  - Location: test/editor_tab_flows.rb:189
  - Why: the design states a behavior change for a PinHover split, which now switches itself instead of the file window, yet only the reading view has flows, so a regression of the pinned split would pass.
  - Fix: add one flow row that pins a hover split and runs :bn there, expecting the split to switch and the file window to keep its buffer.
  - Category: code-quality
  - Added: 2026-11-17

  ### The tab-flow row blanks every separator character, a name with a pipe would lose it
  - Location: test/editor_tab_flows.rb, blank_separators
  - Why: row 0 of a tab row has its `|` and `│` blanked to compare names, so a file named with a pipe would read differently; no flow names one.
  - Fix: read the tab names from the buffer list and compare them with the row cells by column from the tab widths, or add a flow with such a name once the helper reads columns.
  - Category: code-quality
  - Added: 2026-11-21

  From docs/backlog/test/editor_word_completion.rb.md (1):

  ## No test pins that typing with no popup costs nothing more

  - Where: `test/editor_word_completion.rb` at 8f486e0 has no row for the spec scenario Typing costs nothing more (no buffer scan and no extra allocation per key with no popup). Quality advisory in `word-completion`.
  - Why it matters: a change that scans the buffer on every insert-mode key would pass the suite unseen.
  - Fix outline: assert that typing in insert mode with no popup leaves the menu unfilled, or add a bench scenario row that pins the allocations. Queued in `completion-tidy`.
  - Category: ide
  - Added: 2026-11-10

  From docs/backlog/test/plugins_explorer.rb.md (1):

  ## Explorer test helpers and icon tables

  - Where: `tree_over` in `test/plugins_explorer.rb` line 64 (unused parameter; an assignment inside an argument at 127; a ternary assert at 85); `Icons.table` and `NAMES` in `carat/domain/icons.rb` lines 132 and 13; DisplayWidth rows in `test/domain_icons.rb` lines 78 to 92, at 5e4c140. Periodic quality. Queue item 38.
  - Why it matters: a key added to a table without `NAMES` goes untested; tests of one module sit in another's file.
  - Fix outline: drop the parameter and split the statements; make `table` private and derive names from the tables; move the rows to `test/domain_display_width.rb`.
  - Also: carat/domain/icons.rb, test/domain_icons.rb, test/domain_display_width.rb
  - Category: plugins
  - Added: 2026-11-09

  From docs/backlog/test/smoke_editor.rb.md (3):

  ## test/smoke_editor.rb: intermittent snapshot mismatch under the check's parallel load

  - Location: `test/smoke_editor.rb`, the PTY sessions that wait with `settle` for a fixed time before asserting on the drawn bytes (the tree check among them).
  - Why it matters: one check run failed `smoke_editor.rb` (first exit 1, then exit 0 with differing output) while the same test passed alone, with the dev binary, under eight busy loops, and in the next full check at the same commit; a timing-dependent assertion can fail a merge for no change in behavior. The failing output was not kept, since the check's clone removes it, so the failing line is unknown.
  - Fix outline: make `settle` wait until the output stops growing or a deadline passes, rather than a fixed time, and have `run_tests.sh` print `diff -a` so a binary-looking snapshot difference shows its lines.
  - Category: code-quality
  - Added: 2026-11-24

  ### the NO_COLOR bar case asserts only that name and type at test/smoke_editor.rb:409 (sprint-32 sweep quality, note 66)
  - Location: test/smoke_editor.rb:409
  - Why: the NO_COLOR bar case asserts only that name and type differ and the bold pattern, never that no color sequence (38; or 48;) is written, so it passes if NO_COLOR were ignored, and the comment at 393 (its sequences are the 256 colors' ones) reads as if colors were expected
  - Fix: assert plain.name, plain.quiet, and plain.indicator hold no 38; or 48; and reword the comment
  - Category: quality

  ### sequence_before walks back to any ESC and then to the at test/smoke_editor.rb:87 (sprint-32 sweep quality, note 67)
  - Location: test/smoke_editor.rb:87
  - Why: sequence_before walks back to any ESC and then to the next m, so a cursor move written between the SGR and the word (ESC[r;cH) yields a slice running past the move into later text
  - Fix: walk back to the last ESC[ whose sequence ends in m before the word, or skip non-SGR sequences
  - Category: quality

  From docs/backlog/test/use_cases_toggle_reading.rb.md (2):

  ### The markdown-reading spec has no scenario for a closed source
  - Location: test/use_cases_toggle_reading.rb:83
  - Why: tests beside behavior: the new test cites scenario 'Toggling back to the source', but the delta spec has no scenario for the closed-source refusal (quality advisory, markdown-reading-a)
  - Fix: add a scenario 'The source file was closed' (THEN the message 'The Markdown file is closed' shows and the view stays) to openspec/specs/markdown-reading/spec.md through a proposal and cite it in the test comment
  - Also: openspec/specs/markdown-reading/spec.md
  - Category: code-quality
  - Added: 2026-11-16

  ### Brittle snapshot (sprint-20 review quality, use_cases_toggle_reading.rb:88)

  - Location: `test/use_cases_toggle_reading.rb:88`
  - Why: brittle snapshot: the label interpolates raw highlight ids (test/use_cases_toggle_reading.rb.expected:4 prints [2, 5, 112]), so adding a highlight group churns an unrelated snapshot
  - Fix: print the span's group through Highlight.name_of instead of its numeric id
  - Also: test/use_cases_toggle_reading.rb.expected
  - Category: code-quality
  - Added: 2026-11-19

## Task 3: The test runner's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/test/runner/run_all.rb.md (1)
- Heading: ## Two style slips of 31919d9
- Where: test/runner/run_all.rb:1 to :465 (465 lines at 2e10ebe), its entries citing :4, :81, :178 as of their writing
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a make test-run check or a tools/tools_test.sh row on the runner (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/test/runner/run_all.rb.md (1):
  ## Two style slips of 31919d9

  - Where: `test/runner/run_all.rb` line 81 and its dispatch at line 178 (`editor_breadcrumbs` out of alphabetical order); `carat.rb` line 4 (a 90-character header line), at 31919d9. Periodic quality. Queue item: backlog items, the runner's test order and comments off their wrap; fold the second into Nine comments break their file's wrap width.
  - Why it matters: every other test keeps alphabetical order; the header breaks its wrap width.
  - Fix outline: move both lines to their place; rewrap lines 2 to 6.
  - Also: carat.rb
  - Category: code-quality
  - Added: 2026-11-09

## Task 4: The docs' backlog is triaged and its live entries fixed

- Source: 5 backlog files, 17 entries: docs/backlog/docs/actions.md.md (1); docs/backlog/docs/conventions.md.md (2); docs/backlog/docs/examples.md.md (4); docs/backlog/docs/plugins.md.md (5); docs/backlog/docs/spinel-notes.md.md (5); docs/queue-backlog.md Pool item 10, `map-currency` (its last part, sweep 65, docs/plugins.md's entry, here; it leaves the queue, its line `map-currency` (65; its 19 in docs/sprints/sprint.20261203T225535Z.md))
- Heading: ### The leader buffer list prints Vim's :ls line; ## The README's commands table omits six make targets; ### The README omits gt and node (sprint-18 sweep quality); ## The action handler wiring omits the description; ### Split the golden table-test sentence in docs/examples.md:55; ### docs/examples.md:31 golden ex-command paragraph omits the palette description (quality, docs currency); ### The examples' action kinds omit :search; ### Plugin docs, SyntaxCache, and comment layout; ### plugins.md names the wrong run_program message for non-UTF-8 output; ### the api_version history stops at 2.15 while Carat::PluginApi::VERSION is at docs/plugins.md:23 (sprint-30 sweep quality, note 35); ### the grep picker paragraph says each preview line and at docs/plugins.md:134 (sprint-30 sweep quality, note 36); ### version history skips 2.16 (float_prompt, which the request table at at docs/plugins.md:23 (sprint-32 sweep quality, note 65); ## A blank line splits the Known miscompilations list in the Spinel notes; ### docs/spinel-notes.md:47: the compile-time check of a Spinel bump has no place in the bump procedure; ### docs/spinel-notes.md:55: the open notes were not rechecked at the new pin 6af548c9; ### docs/spinel-notes.md:21: the byteindex IndexError rule describes a commit after the pin without a recheck marker; ### Spinel now enforces private_constant, so its backlog entry is fixed by the pin
- Where: docs/actions.md:1 to :267 (267 lines at 2e10ebe), its entries citing :168 as of their writing; docs/conventions.md:1 to :131 (131 lines at 2e10ebe), its entries citing :12, :14 as of their writing; docs/examples.md:1 to :82 (82 lines at 2e10ebe), its entries citing :25, :27, :31, :33, :55 as of their writing; docs/plugins.md:1 to :169 (169 lines at 2e10ebe), its entries citing :23, :70, :79, :134 as of their writing; docs/spinel-notes.md:1 to :76 (76 lines at 2e10ebe), its entries citing :21, :47, :55, :482 as of their writing; tools/readme_rewrite_test.sh's backlog-moved group reads docs/conventions.md's two moved entries here now; docs/compatibility.md's backlog file is held until Glass warm round 2 merges and docs/queue-backlog.md's and docs/queue-feature.md's belong to sweep three, so this task holds actions.md, conventions.md, examples.md, plugins.md, and spinel-notes.md; tools/spinel_pin_test.sh's pin-cites group reads docs/backlog/docs/spinel-notes.md.md when present and passes without it
- Accepted when: each of the 17 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/docs_lint.sh row in tools/tools_test.sh or a test/lint.rb docs rule row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 5 backlog files (17):
  From docs/backlog/docs/actions.md.md (1):

  ### The leader buffer list prints Vim's :ls line

  - Location: the `buffer.list` action, `docs/actions.md:168` (`List the buffers as :ls does`).
  - Why: `<Space>bb` prints `1 %a   "greet.rb"   line 3` on the message row, Vim's format with nothing to pick, while the buffer list is first in the user's UI order of `docs/goals.md` (ux-pass review finding 11). Reproduction: start on a file, `<Space>bb`, `openspec/changes/archive/*-ux-pass/screens/float-buffers.txt`.
  - Fix: bind `<leader>bb` to a buffer picker float in the finder's style, `:ls` keeping Vim's output; a behavior change for planning to decide.
  - Also: docs/goals.md
  - Category: design
  - Added: 2026-11-15

  From docs/backlog/docs/conventions.md.md (2):

  ## The README's commands table omits six make targets

  - Where: `docs/conventions.md`, moved from `README.md` by `readme-rewrite`: `README.md` line 14, the commands table, which has no row for `make clean`, `make pack`, `make spinel-rev`, or `make help` (line 12 now names `make install`), periodic quality advisory at df5a203, nor for `make metrics` or `make metrics-compare`, periodic quality at 3895e21.
  - Why it matters: the map's Build and CI rule gives every command a README line, and goal 12 keeps the README current.
  - Fix outline: add one row naming the missing targets, or one row per target, checked against `make help`.
  - Category: design
  - Added: 2026-11-09
  - Merged: ### the commands table omits make pack, clean, spinel-rev, and at README.md:21 (sprint-26 sweep quality, note 48)
  - Location: README.md:21
  - Why: the commands table omits make pack, clean, spinel-rev, and help, while the rule of map area 1 gives every command a target, a Commands line, and a README line
  - Fix: add the four rows

  ### The README omits gt and node (sprint-18 sweep quality)
  - Location: `docs/conventions.md`, moved from `README.md` by `readme-rewrite`: `README.md:91`, `README.md:9`; `Makefile:218`.
  - Why it matters: the option list lacks gt; the prerequisites lack node, which `make doctor` requires and the js tools cases run.
  - Fix outline: add gt beside jumptab; name node as a prerequisite of the checks or drop it from doctor.
  - Also: Makefile
  - Category: design
  - Added: 2026-11-18

  From docs/backlog/docs/examples.md.md (4):

  ## The action handler wiring omits the description

  - Where: the action handler wiring list of `docs/examples.md` (line 27 at `leader-layout`) does not say that `register` now takes a short description, at most 32 characters, checked by `test/use_cases_actions.rb`. Quality advisory of `leader-layout`.
  - Why it matters: an author wiring a handler by hand learns of the description only from a failing test.
  - Fix outline: add the description to the wiring sentence for the by-hand path.
  - Also: test/use_cases_actions.rb
  - Category: design
  - Added: 2026-11-05

  ### Split the golden table-test sentence in docs/examples.md:55

  - Location: docs/examples.md:55 (quality advisory, docs clarity).
  - Why: the inserted clause about `t.cases` when every input is an array literal, so the block indexes a typed array, turns the golden table-test sentence into a run-on list.
  - Fix: move `cases` into its own sentence after the one describing `t.table`.
  - Category: design
  - Added: 2026-11-14

  ### docs/examples.md:31 golden ex-command paragraph omits the palette description (quality, docs currency)

  - Where: docs/examples.md:31 and its wiring list at docs/examples.md:33.
  - Why: task 2.3 of architecture-tidy is done, but the golden ex-command paragraph and its wiring still describe register(table) without the palette description the registration now carries, nor the generator's TODO placeholder that must be replaced by hand.
  - Fix: say SyntaxCommandHandler registers itself with its description in self.register(table), and add the description to the wiring list as a by-hand step.
  - Category: design
  - Added: 2026-11-15

  ### The examples' action kinds omit :search

  - Location: docs/examples.md:25. Sprint-6 sweep, quality advisory. Queue item `tools-docs-tidy`.
  - Why: SearchHandler registers the search kind and CommandGrammar reads it.
  - Fix outline: add it to the list with what it reads.
  - Category: design
  - Added: 2026-11-15

  From docs/backlog/docs/plugins.md.md (5):

  ### Plugin docs, SyntaxCache, and comment layout

  - Location: docs/plugins.md:70, carat/domain/syntax_cache.rb:42, carat/use_cases/plugins/buffer_requests.rb:49 (sprint-4 sweep, quality).
  - Why: the segment priority list omits progress 35; SyntaxCache calls super() then assigns, unlike LineCache; comments mis-indented or past the wrap width (also window_requests.rb:69, status_bar.rb:16, tab_bar.rb:15, frame.rb:15 and :31).
  - Fix: add the priority, pass members to super by keyword, rewrap.
  - Also: carat/domain/syntax_cache.rb, carat/use_cases/plugins/buffer_requests.rb
  - Category: plugins
  - Added: 2026-11-14

  ### plugins.md names the wrong run_program message for non-UTF-8 output
  - Location: docs/plugins.md:79
  - Why: the run_program row says it fails with "cannot run git" for non-UTF-8 output, but the message is "git answered bytes that are not UTF-8".
  - Fix: name both messages.
  - Category: plugins
  - Added: 2026-11-16

  ### the api_version history stops at 2.15 while Carat::PluginApi::VERSION is at docs/plugins.md:23 (sprint-30 sweep quality, note 35)

  - Location: docs/plugins.md:23
  - Why: the api_version history stops at 2.15 while Carat::PluginApi::VERSION is 2.16 (float_prompt, #314), so the one place a plugin author reads what each minor added misses the newest
  - Fix: append Version 2.16 adds float_prompt, which attaches the open prompt to one of the plugin's floats
  - Category: plugins
  - Added: 2026-11-23

  ### the grep picker paragraph says each preview line and at docs/plugins.md:134 (sprint-30 sweep quality, note 36)

  - Location: docs/plugins.md:134
  - Why: the grep picker paragraph says each preview line and the title go through safe and the matched line carries the list's '> ' prefix, but the sanitizer is now Finder::SafeText.of and the finder's MARK is the bar '▎ ' (plugin.rb:46; PROMPT is '> ')
  - Fix: name SafeText.of and the bar mark
  - Category: plugins
  - Added: 2026-11-23

  ### version history skips 2.16 (float_prompt, which the request table at at docs/plugins.md:23 (sprint-32 sweep quality, note 65)
  - Location: docs/plugins.md:23
  - Why: version history skips 2.16 (float_prompt, which the request table at line 111 dates 2.16) between 2.15 and 2.17
  - Fix: add a Version 2.16 sentence naming float_prompt
  - Category: quality

  From docs/backlog/docs/spinel-notes.md.md (5):

  ## A blank line splits the Known miscompilations list in the Spinel notes

  - Where: `docs/spinel-notes.md:482`, before the two items `spinel-bump` added for f34005bf. Quality advisory at spinel-bump.
  - Why it matters: Markdown renders the two new items as a separate list, so they read as apart from the Known miscompilations section.
  - Fix outline: remove the blank line.
  - Category: design
  - Added: 2026-11-10

  ### docs/spinel-notes.md:47: the compile-time check of a Spinel bump has no place in the bump procedure

  The new rule that a bump past 2440954d1 is checked for compile time is not in the bump procedure: the SPINEL_REF comment (Makefile:16) and the CLAUDE.md Commands toolchain bullet still say only after make check passes, nothing measures compile seconds (analysis-budget only warns on analysis ms), and Makefile:79 still cites 22 to 26 s of analysis against the 47.2 s and 106.7 s spinel-compile-time measured. Why: the next bump can reintroduce the regression unnoticed. Fix: name the compile-time comparison (test-build and diagnose seconds) in the SPINEL_REF comment and the CLAUDE.md toolchain bullet, or record test-build seconds as a metric, and refresh Makefile:79.
  - Merged: ### docs/spinel-notes.md:47: the Spinel regression bullet mixes terms, stale advice, and dated figures
  - Location: docs/spinel-notes.md:47 and the comment at carat/testing.rb:52 (merged at the sprint-11 grooming from four quality advisories on the one bullet).
  - Why: the bullet calls the rebuilt structure both the position map and the load record; it still advises an element reader (Array[untyped], Integer) -> T although a bare reader given an untyped argument narrows nothing; it records 125 runner rebuilds at 93d7883b without saying why the bump was accepted against the old pin's 39; and it names a pin ("stays at its parent 6af548c9") and grows a dated figure per bump, so every bump makes it false (the pin is c0502112 since #151).
  - Fix outline: rewrite the bullet once: one term, load record, as SP_TIMING names it (also in carat/testing.rb:52); the reader must narrow with is_a?(Array) as Carat::Json.element does; keep the rule (no [] on an untyped receiver; read through Testing#cell, Testing#cases, Carat::Json.field, element, reach) and the current figures only, saying compile time (test-build 169 s, diagnose 219 s) met the target; "6af548c9, its parent, is the newest commit without it"; leave the pin to SPINEL_REF and the history to the archived changes.
  - Also: Makefile, CLAUDE.md, carat/testing.rb
  - Category: design
  - Added: 2026-11-14

  ### docs/spinel-notes.md:55: the open notes were not rechecked at the new pin 6af548c9

  The header (line 3) says open notes are rechecked when the pin is bumped, but this pin move leaves lines 15-16 and 48-61 at Rechecked at f34005bf or new at f34005bf, and the f34005bf workarounds cited in docs/architecture.md:197, carat/domain/mode.rb:58, carat/ports/file_port.rb:41, and carat/plugin_api.rb:657 are not said to hold at 6af548c9. Why: a note that no longer holds keeps a workaround alive or hides a pitfall. Fix: recheck the open notes at 6af548c9 in a follow-up and update their Rechecked lines.
  - Also: docs/architecture.md, carat/domain/mode.rb, carat/ports/file_port.rb, carat/plugin_api.rb
  - Category: design
  - Added: 2026-11-14

  ### docs/spinel-notes.md:21: the byteindex IndexError rule describes a commit after the pin without a recheck marker

  The file's opening says each note holds at the pinned compiler, but the byteindex IndexError rule now describes 84aa303b1, after the pin 6af548c9, with no recheck marker like the other notes about other commits. Why: a reader takes it as true at the pin, which it is not. Fix: mark it as not at the pin and rechecked when a bump passes 84aa303b1, the reason Utf8.boundary is kept.
  - Category: design
  - Added: 2026-11-14

  ### Spinel now enforces private_constant, so its backlog entry is fixed by the pin
  - Location: docs/spinel-notes.md, Known miscompilations (the `private_constant` note); the backlog entry "Spinel compiles private_constant without enforcing it"
  - Why: since Spinel ae6a3602, in the pin from 2f6c2486 and at 13ec4862, a read of a private constant from another class raises `NameError`, as CRuby's does (a reduced probe read it at 0d1a7ca3 and raised at 2f6c2486), so the backlog entry describes a defect the pin no longer has; the `lint` rule stays because carat's layering asks for it whatever the compiler does, so no workaround code is to be dropped.
  - Fix: the planner's grooming closes the backlog entry as fixed, citing this change; nothing in carat's code changes.
  none
  - Category: design
  - Added: 2026-11-22

## Task 5: The CI workflows' backlog is triaged and its live entries fixed

- Source: 3 backlog files, 13 entries: docs/backlog/_github/workflows/main.yml.md (6); docs/backlog/_github/workflows/open-pr.yml.md (4); docs/backlog/_github/workflows/scan.yml.md (3); docs/queue-backlog.md Pool item 9, `ci-trust-lows` (its sweep Low 1, scan.yml:25's entry, here; the line narrowed to Lows 2 and 3)
- Heading: ### The compile cache key is written three times across the CI workflows; ### The check steps of main.yml are copied from ci.yml; ### The main workflow's compile probe ignores the measurement tool; ### A redundant ref test in the main workflow's Keep and Save steps; ### The main workflow skips the release build on a build-input-only equal-tree merge; ### The compile-cache key is written three times at .github/workflows/main.yml:52 (sprint-28 sweep quality, note 53); ## pr-by-tag quality advisory at .github/workflows/open-pr.yml:40; ### Actions pinned to mutable tags beside a token; ### Workflow actions are pinned by movable tags; ### Actions/checkout is pinned by the mutable tag v4 in the job that holds (sprint-20 sweep security Low (4), open-pr.yml:46); ## A pull request can still run its own scan workflow; ### A pull request's own scan.yml runs its scan; ### actions referenced by mutable tag (actions/checkout@v4, actions/cache@v4 in scan.yml, ci.yml at .github/workflows/scan.yml:25 (sprint-32 sweep security Low (5), note 1)
- Where: .github/workflows/main.yml:1 to :161 (161 lines at 2e10ebe), its entries citing :47, :52, :95, :151, :155 as of their writing; .github/workflows/open-pr.yml:1 to :88 (88 lines at 2e10ebe), its entries citing :40, :45, :46, :48 as of their writing; .github/workflows/scan.yml:1 to :49 (49 lines at 2e10ebe), its entries citing :13, :21, :25 as of their writing; the security entries, first in the task: ### The main workflow skips the release build on a build-input-only equal-tree merge; ### Actions pinned to mutable tags beside a token; ### Workflow actions are pinned by movable tags; ### Actions/checkout is pinned by the mutable tag v4 in the job that holds (sprint-20 sweep security Low (4), open-pr.yml:46); ## A pull request can still run its own scan workflow; ### A pull request's own scan.yml runs its scan; ### actions referenced by mutable tag (actions/checkout@v4, actions/cache@v4 in scan.yml, ci.yml at .github/workflows/scan.yml:25 (sprint-32 sweep security Low (5), note 1); ci.yml's backlog file is in the plan-backlog-sweeps run's file sweeps, not here
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row reading the workflow file (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (13):
  From docs/backlog/_github/workflows/main.yml.md (6):

  ### The compile cache key is written three times across the CI workflows

  - Location: .github/workflows/main.yml:52
  - Why: the key expression is written twice in main.yml (probe and restore) and again in ci.yml, so a drift silently makes the probe never hit (every push compiles) or pull requests miss main's units (quality advisory, ci-time-tidy-b).
  - Fix: compute the key once in a step output used by both steps, and add a tools_test case that the key text in ci.yml equals main.yml's.
  - Category: pipeline
  - Added: 2026-11-16

  ### The check steps of main.yml are copied from ci.yml

  - Location: .github/workflows/main.yml:95
  - Why: the check steps (doctor, no-cruby, docs-lint, tools, config-current, test) are copied from ci.yml, so a check added to one workflow is easily missed in the other (quality advisory, ci-time-tidy-b).
  - Fix: a tools_test case that every check step name of main.yml exists in ci.yml with the same run line, or a composite action both jobs use.
  - Category: pipeline
  - Added: 2026-11-16

  ### The main workflow's compile probe ignores the measurement tool

  - Location: .github/workflows/main.yml:47
  - Why: the probe keys only on Ruby sources, so an equal-tree push that changes only tools/metrics.sh or the Makefile's budgets skips main's measurement and pull requests keep comparing with one made by the old tool; the design names build flags only (quality advisory, ci-time-tidy-b).
  - Fix: add hashFiles of Makefile and tools/metrics.sh to the compile cache key in both workflows, or probe the measurement entry separately.
  - Also: tools/metrics.sh, Makefile
  - Category: pipeline
  - Added: 2026-11-16

  ### A redundant ref test in the main workflow's Keep and Save steps

  - Location: .github/workflows/main.yml:151
  - Why: the Keep and Save steps test github.ref == 'refs/heads/main' beside github.event_name == 'push', which the main-only push trigger already implies (quality advisory, ci-time-tidy-b).
  - Fix: drop the ref test.
  - Category: pipeline
  - Added: 2026-11-16

  ### The main workflow skips the release build on a build-input-only equal-tree merge

  - Location: .github/workflows/main.yml:47, tools/ci_scope.sh:45, .github/workflows/main.yml:155 (sprint-8 review, quality blocking, and security Low (5)); queued as `ci-workflow-tidy`.
  - Why: the compile gate reads a lookup-only probe keyed on the .rb sources only, so an equal-tree squash merge that changes only the Makefile, tools/metrics.sh, bench/, spin.toml, or config/ skips the release build, its smoke test, and main's measurement; pull requests never build the release binary, so a broken `make build` merges unbuilt, where every push to main built it before sprint 8.
  - Fix: in the equal-tree branch still list the squash commit's paths and compile when one is a build input; a tools-test case for a Makefile-only equal-tree push with cached units.
  - Also: tools/ci_scope.sh, Makefile, tools/metrics.sh, spin.toml
  - Category: security
  - Added: 2026-11-16

  ### The compile-cache key is written three times at .github/workflows/main.yml:52 (sprint-28 sweep quality, note 53)

  - Location: .github/workflows/main.yml:52, :91; .github/workflows/ci.yml:101
  - Why: the probe means something only while it equals the restore key.
  - Fix: compute the key once per job and reuse it.
  - Also: .github/workflows/ci.yml
  - Category: pipeline
  - Added: 2026-11-22

  From docs/backlog/_github/workflows/open-pr.yml.md (4):

  ## pr-by-tag quality advisory at .github/workflows/open-pr.yml:40

  - Where: `.github/workflows/open-pr.yml:40`. Delivery review of `pr-by-tag` (quality advisory) at 742ba5f.
  - Why it matters: the comment says a branch cannot weaken the checks of its own title and body, but the workflow file and the tools/pr_tag.sh that calls main's gates are the tagged commit's, so a branch can skip them.
  - Fix outline: reword it to say main's gates sit beside the scan workflow's base-commit scanner, as design.md Risks already admits.
  - Category: pipeline
  - Added: 2026-11-11

  ### Actions pinned to mutable tags beside a token

  - Location: .github/workflows/open-pr.yml:45, ci.yml, main.yml (sprint-8 sweep, security Low (5)); queued in `ci-hardening`.
  - Why: actions/checkout is pinned to the v4 tag in the job that later reads PR_TOKEN.
  - Fix: pin every action to a full commit hash.
  - Category: security
  - Added: 2026-11-16

  ### Workflow actions are pinned by movable tags

  - Location: .github/workflows/open-pr.yml:48 and every workflow (sweep, security Low (5)).
  - Why: actions/checkout and actions/cache are pinned by the tag v4, here in the job of environment AI that holds PR_TOKEN.
  - Fix outline: pin every action to a full commit hash.
  - Category: security
  - Added: 2026-11-17

  ### Actions/checkout is pinned by the mutable tag v4 in the job that holds (sprint-20 sweep security Low (4), open-pr.yml:46)

  - Location: `.github/workflows/open-pr.yml:46`
  - Why: actions/checkout is pinned by the mutable tag v4 in the job that holds PR_TOKEN (also ci.yml, main.yml, scan.yml, actions/cache), so a moved tag runs foreign code beside the token
  - Fix: pin every action by full commit hash with the tag in a comment
  - Category: security
  - Added: 2026-11-19

  From docs/backlog/_github/workflows/scan.yml.md (3):

  ## A pull request can still run its own scan workflow

  - Where: `.github/workflows/scan.yml:21` and the README's description of the pull request scan. Security Low (4) of the `remove-commit-hooks` review, raised again as Low (7) after its package step.
  - Why it matters: a `pull_request` run uses the pull request's own workflow file, so a pull request that edits `scan.yml` back to `sh tools/pr_scan.sh` runs its own, possibly weakened, scanner and passes, contrary to the claim that a pull request cannot weaken its own check; the comment's promise holds for edits to `tools/*.sh` only. Not a regression: before that change the check was wholly under the pull request's control.
  - Fix outline: have the merge gate (`tools/gates.sh` pre-merge, its content check) run the scanner from `origin/main`, copied with `git show origin/main:tools/scan_text.sh` into a temporary directory, or have the merger refuse a pull request that changes `.github/workflows/scan.yml`, `tools/scan_text.sh`, `tools/rules.sh`, or `tools/pr_scan.sh` without explicit review, with a `tools/tools_test.sh` case; either way narrow the `scan.yml` comment and the README to what the base checkout guarantees.
  - Also: tools/pr_scan.sh, tools/gates.sh, tools/scan_text.sh, tools/rules.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-11

  ### A pull request's own scan.yml runs its scan

  - Location: .github/workflows/scan.yml:13 (sprint-8 sweep, security Low (7)); queued in `ci-hardening`.
  - Why: the pull_request event runs the pull request's copy of scan.yml, so a pull request editing it passes its own scan despite the base scanner.
  - Fix: run the scan from the base's workflow reading the head only as data, or have the merge gate refuse a scan.yml change without the user's approval.
  - Category: security
  - Added: 2026-11-16

  ### actions referenced by mutable tag (actions/checkout@v4, actions/cache@v4 in scan.yml, ci.yml at .github/workflows/scan.yml:25 (sprint-32 sweep security Low (5), note 1)
  - Location: .github/workflows/scan.yml:25
  - Why: actions referenced by mutable tag (actions/checkout@v4, actions/cache@v4 in scan.yml, ci.yml, main.yml) while open-pr.yml pins by commit, so a moved upstream tag runs unreviewed code in CI
  - Fix: pin every uses line to a full commit sha with the tag as a comment, as open-pr.yml does
  - Category: security

## Task 6: The agent settings' backlog is triaged and its live entries fixed

- Source: 1 backlog file, 1 entry: docs/backlog/_claude/settings.json.md (1)
- Heading: ## The contributor can edit the agent files of its own run
- Where: .claude/settings.json:1 to :18 (18 lines at 2e10ebe); the security entry, first in the task: ## The contributor can edit the agent files of its own run
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh guard row on the settings (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, the security entries first; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from docs/backlog/_claude/settings.json.md (1):
  ## The contributor can edit the agent files of its own run

  - Where: the agent files under `.claude/agents/`, whose hook lines name each agent's guard profile and which the contributor's file tools may write. What remains of the periodic security Low (6) at 8c340cd after `guard-allowlist` made every hook run `origin/main`'s guard and refuse on any failure.
  - Why it matters: if the harness reads an agent file from the working tree when the workflow starts that agent, an edit on the branch (a hook line removed, a profile widened) applies to the later agents of the same run before any review.
  - Fix outline: have the workflow compare `.claude/agents/` and `.claude/settings.json` with `origin/main` before it starts each agent and stop on a difference the brief does not name, or refuse the contributor's edits of them unless a record only the workflow writes names them; add a `tools/tools_test.sh` case. Queued in the backlog-items change of `docs/queue.md` (review triggers).
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

## Task 7: The OpenSpec specs' backlog is triaged and its live entries fixed

- Source: 8 backlog files, 11 entries: docs/backlog/openspec/specs/buffer-tabs/spec.md.md (2); docs/backlog/openspec/specs/color-themes/spec.md.md (1); docs/backlog/openspec/specs/command-palette/spec.md.md (2); docs/backlog/openspec/specs/config-files/spec.md.md (2); docs/backlog/openspec/specs/definitions/spec.md.md (1); docs/backlog/openspec/specs/git-status/spec.md.md (1); docs/backlog/openspec/specs/leader-keys/spec.md.md (1); docs/backlog/openspec/specs/plugin-host/spec.md.md (1)
- Heading: ### The scenario "The ascii icons give the ascii gem and separator" keeps a name that no longer fits; ### Stale first-tab scenarios of the buffer-tabs spec; ### The color-themes requirement lists a stale count of groups; ## The palette-pad-crash scenarios drift from their tests; ### openspec/specs/command-palette/spec.md:9 wide-key scenarios name another action than the test; ### openspec/specs/config-files/spec.md:27 quoting scenario uses a refused formatter key (quality, spec drift); ### The unsupported language setting scenario names a file its test does not parse; ## No test covers :wa over a modified read-only buffer and a writable one; ### The git-status spec still says the segment shows on activation before any buffer opens (plugin-lazy-activate quality); ## Docs and spec drift found by the periodic review at 186ddfb; ### plugin-host spec lacks a scenario for cutting before a character
- Where: openspec/specs/buffer-tabs/spec.md:1 to :154 (154 lines at 2e10ebe); openspec/specs/color-themes/spec.md:1 to :380 (380 lines at 2e10ebe); openspec/specs/command-palette/spec.md:1 to :154 (154 lines at 2e10ebe), its entries citing :9, :87, :102, :128, :141 as of their writing; openspec/specs/config-files/spec.md:1 to :373 (373 lines at 2e10ebe), its entries citing :27, :233 as of their writing; openspec/specs/definitions/spec.md:1 to :174 (174 lines at 2e10ebe); openspec/specs/git-status/spec.md:1 to :148 (148 lines at 2e10ebe), its entries citing :34, :387 as of their writing; openspec/specs/leader-keys/spec.md:1 to :103 (103 lines at 2e10ebe), its entries citing :43, :49, :527 as of their writing; openspec/specs/plugin-host/spec.md:1 to :1156 (1,156 lines at 2e10ebe), its entries citing :4 as of their writing
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the spec_validate gate or a test row naming the corrected scenario (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 8 backlog files (11):
  From docs/backlog/openspec/specs/buffer-tabs/spec.md.md (2):

  ### The scenario "The ascii icons give the ascii gem and separator" keeps a name that no longer fits
  - Location: openspec/specs/buffer-tabs/spec.md, the scenario of that name
  - Why: a MODIFIED block must keep the current scenario's title, so this change could not rename it though it now asserts no gem
  - Fix: a later change renames the scenario in the spec, its test comment in test/adapters_tab_bar.rb, and its task text together
  - Also: test/adapters_tab_bar.rb
  - Category: pipeline
  - Added: 2026-11-21

  ### Stale first-tab scenarios of the buffer-tabs spec
  - Location: `openspec/specs/buffer-tabs/spec.md`, the scenarios "One file has the row under 2" and "The open file's modified mark follows its name under 2".
  - Why: they read row 0 as "  • a.txt" and "  • a.txt ●", a dot before the name the tabs dropped with the file icon, so the spec disagrees with "A tab is a name and a mark, with no icon" and the shipped row.
  - Fix: a delta spec modifying the requirement "Buffer tabs take the top row from two buffers or two tab pages" with "  a.txt" and "  a.txt ●", and the test that names them.
  - Category: pipeline
  - Added: 2026-11-24

  From docs/backlog/openspec/specs/color-themes/spec.md.md (1):

  ### The color-themes requirement lists a stale count of groups
  - Location: `openspec/specs/color-themes/spec.md`, the requirement "The editor's own highlights are groups too".
  - Why: it names a count of highlight groups that no longer matches `Domain::Highlight` (TabLineName is id 69 and the syntax groups moved up by one), so a reader cannot check the list against the code.
  - Fix: replace the number with a statement that every group of `Domain::Highlight` is drawn by each theme, and let `test/domain_theme.rb` hold the count.
  - Also: test/domain_theme.rb
  - Category: pipeline
  - Added: 2026-11-23

  From docs/backlog/openspec/specs/command-palette/spec.md.md (2):

  ## The palette-pad-crash scenarios drift from their tests

  - Where: `openspec/specs/command-palette/spec.md` lines 87 to 92 bind `window.split` while `test/editor_palette.rb` line 141 binds `insert.newline`; `openspec/specs/key-hints/spec.md` line 102 remaps `<leader>xa` while `test/editor_key_hints.rb` line 128 sets a group name for `<leader>xy`, since a project file reads no remap, at 6141633. Quality advisory of `palette-pad-crash`. Queue item `menu-hints`.
  - Why it matters: a scenario is meant to describe the setup its test runs; a reader who reproduces the scenario takes a path the test never covers.
  - Fix outline: word the palette scenarios after `insert.newline` and the hint scenario after a group name of fifty wide characters whose widest row is 77 of 78 cells, through a proposal.
  - Also: test/editor_palette.rb, openspec/specs/key-hints/spec.md, test/editor_key_hints.rb
  - Category: pipeline
  - Added: 2026-11-09

  ### openspec/specs/command-palette/spec.md:9 wide-key scenarios name another action than the test

  Spec and test drift (cited at the change's delta spec, now synced into the main spec): the scenarios A key of wide characters and A key with combining marks bind window.split, but test/editor_palette.rb:250 binds insert.newline. Fix: make the scenarios name insert.newline (or the test bind window.split).
  - Also: test/editor_palette.rb
  - Category: pipeline
  - Added: 2026-11-14

  From docs/backlog/openspec/specs/config-files/spec.md.md (2):

  ### openspec/specs/config-files/spec.md:27 quoting scenario uses a refused formatter key (quality, spec drift)

  - Where: openspec/specs/config-files/spec.md:27, scenario A quoted word, and its row at test/domain_rc_parser.rb:42.
  - Why: the scenario still uses a language.ruby.formatter line, which Config now refuses as not supported yet, so the main spec illustrates quoting with a setting it rejects.
  - Fix: add a MODIFIED scenario to a delta spec using a still-read key such as language.ruby.lsp ruby-lsp "--config my file.yml", and change the matching row at test/domain_rc_parser.rb:42.
  - Also: test/domain_rc_parser.rb
  - Category: pipeline
  - Added: 2026-11-15

  ### The unsupported language setting scenario names a file its test does not parse

  - Location: openspec/specs/config-files/spec.md:233 (scenario "A language setting not supported yet") against test/domain_rc_parser.rb:100. Sprint-6 review, quality advisory. Queue item `tools-docs-tidy`.
  - Why: the scenario expects the user file's label while the test parses a trusted `.caratrc` and checks `.caratrc:1`, so the scenario is not proven as written.
  - Fix outline: give the test the user file's label, or word the scenario by the trusted file.
  - Also: test/domain_rc_parser.rb
  - Category: pipeline
  - Added: 2026-11-15

  From docs/backlog/openspec/specs/definitions/spec.md.md (1):

  ## No test covers :wa over a modified read-only buffer and a writable one

  - Where: the definitions spec requirement on read-only targets (`openspec/specs/definitions/spec.md`) says `:wa` and `:wqa` still write the other modified buffers, and `test/adapters_definitions.rb` has no row for it. Quality advisory in `gd-ghost-tab`.
  - Why it matters: a `:wa` that stops at the first E45 would leave the user's writable edits unsaved without a failing test.
  - Fix outline: add a scenario and a row that modifies `a.rb` and the read-only target, runs `:wa`, and asserts `a.rb` is written while E45 is reported for the read-only one.
  - Also: test/adapters_definitions.rb
  - Category: pipeline
  - Added: 2026-11-10

  From docs/backlog/openspec/specs/git-status/spec.md.md (1):

  ### The git-status spec still says the segment shows on activation before any buffer opens (plugin-lazy-activate quality)
  - Location: openspec/specs/git-status/spec.md:34, openspec/specs/plugin-host/spec.md:387
  - Why: the scenario "The segment shows on activation" stays in the main spec though git_signs now activates only after the first frame and test/editor_git_signs.rb replaced its test with "Git runs only after the first frame"; the binding-conflict requirement still says "a plugin activated before it" while conflicts are now decided at prepare_all.
  - Fix: add a git-status delta that removes or modifies the scenario, and reword the conflict requirement to "prepared".
  - Also: openspec/specs/plugin-host/spec.md, test/editor_git_signs.rb
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/specs/leader-keys/spec.md.md (1):

  ## Docs and spec drift found by the periodic review at 186ddfb

  - Where: `openspec/specs/leader-keys/spec.md` line 43 and its scenario at line 49 still say `<leader>ff` shows "Not implemented: file.find"; `docs/codebase-map.md` line 527 (PluginHost omits `follow_prompt`), 617 and 582 (the gateway entry and the area 17 Flow omit the definition request), 465 (DisplayWidth lists the dead `of_char`, omits `code_cells`), 466 (DecodedLine omits `size`), 502 (Keywords omits `value?`), 565 (Tree omits `root`, `marked`, `expanded?`, `count`, `node`). Periodic quality at 186ddfb, queued in `docs-index`.
  - Why it matters: a source-of-truth spec contradicts the code, and the map is where a change starts.
  - Fix outline: a MODIFIED delta of `leader-keys` saying `<leader>ff` opens the finder, and the names added or dropped.
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-10

  From docs/backlog/openspec/specs/plugin-host/spec.md.md (1):

  ### plugin-host spec lacks a scenario for cutting before a character
  - Location: openspec/specs/plugin-host/spec.md (from the archived change git-signs-status-a, delta spec line 4)
  - Why: the requirement cuts before a character the limit would split, but no scenario names that and the test at test/drivers_process_runner.rb:62 names none.
  - Fix: add a scenario such as 'Long output is cut before a character' and label the driver test with it.
  - Also: test/drivers_process_runner.rb
  - Category: pipeline
  - Added: 2026-11-16

## Task 8: The archived changes' backlog is triaged and closed

- Source: 21 backlog files, 23 entries: docs/backlog/openspec/changes/archive/2026-11-06-periodic-review-caps/design.md.md (1); docs/backlog/openspec/changes/archive/2026-11-14-guard-ref-pin/tasks.md.md (1); docs/backlog/openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-15-ux-pass/design.md.md (3); docs/backlog/openspec/changes/archive/2026-11-16-rework-guards/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-16-rework-guards/tasks.md.md (1); docs/backlog/openspec/changes/archive/2026-11-16-scout-focus/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-16-sprint-10-records/design.md.md (1); docs/backlog/openspec/changes/archive/2026-11-16-sprint-10-records/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-17-sprint-11-records/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-17-windows-tabs-tidy/tasks.md.md (1); docs/backlog/openspec/changes/archive/2026-11-18-background-default/specs/color-themes/spec.md.md (1); docs/backlog/openspec/changes/archive/2026-11-18-pipeline-diet-b/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-18-pipeline-diet/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-18-sign-colors/tasks.md.md (1); docs/backlog/openspec/changes/archive/2026-11-18-sprint-16-records/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-19-delivery-guards/design.md.md (1); docs/backlog/openspec/changes/archive/2026-11-19-delivery-guards/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-19-quality-first-pass/proposal.md.md (1); docs/backlog/openspec/changes/archive/2026-11-19-quality-first-pass/tasks.md.md (1)
- Heading: ## The periodic review caps design names the wrong owner of the overrun notes; ### Reword the superseded task 1.1 of guard-ref-pin; ## Header claimed regenerated in the archived spinel-untyped-bump-b (openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md:11); ### openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md:1 the change mixed fixes with a build change; ### The ux-pass start timings have no saved evidence; ### The ux-pass screen headers name only the last keys written; ### The ux-pass finding 6 reproduction names the wrong file; ### The archived proposal omits init's merged-run exception; ### Task 1.3 names a test no case carries; ### scout-focus proposal omits the pack-currency rule; ### Records change steps outside groom to fix the queues and docs-lint (quality advisory); ### sprint-10-records proposal miscounts the sprint's changes (quality advisory); ## sprint-11-records proposal miscounts the removed groom headings; ### The windows-tabs-tidy artifacts and a comment describe a close_window clear that never shipped; ### Background delta spec removes and re-adds the requirement instead of modifying it; ### Proposal names README pipeline step 8 as changed; ### The proposal and the contributor disagree on when reviewed-edits runs (pipeline-diet quality); ### Task 5.2 of sign-colors describes the superseded shown-layer scan; ## Records proposal names a file the diff does not touch; ### Design decision on findings is stale; ### Proposal docs currency; ### Proposal still words the old miss rule; ### Task 1.2 names a test that does not exist
- Where: openspec/changes/archive/2026-11-06-periodic-review-caps/design.md:1 to :26 (26 lines at 2e10ebe), its entries citing :20, :96 as of their writing; openspec/changes/archive/2026-11-14-guard-ref-pin/tasks.md:1 to :15 (15 lines at 2e10ebe), its entries citing :5 as of their writing; openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md:1 to :45 (45 lines at 2e10ebe), its entries citing :11 as of their writing; openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md:1 to :46 (46 lines at 2e10ebe), its entries citing :1 as of their writing; openspec/changes/archive/2026-11-15-ux-pass/design.md:1 to :93 (93 lines at 2e10ebe), its entries citing :19, :52, :66 as of their writing; openspec/changes/archive/2026-11-16-rework-guards/proposal.md:1 to :42 (42 lines at 2e10ebe), its entries citing :12 as of their writing; openspec/changes/archive/2026-11-16-rework-guards/tasks.md:1 to :19 (19 lines at 2e10ebe), its entries citing :7 as of their writing; openspec/changes/archive/2026-11-16-scout-focus/proposal.md:1 to :43 (43 lines at 2e10ebe), its entries citing :10 as of their writing; openspec/changes/archive/2026-11-16-sprint-10-records/design.md:1 to :21 (21 lines at 2e10ebe), its entries citing :13 as of their writing; openspec/changes/archive/2026-11-16-sprint-10-records/proposal.md:1 to :36 (36 lines at 2e10ebe), its entries citing :5 as of their writing; openspec/changes/archive/2026-11-17-sprint-11-records/proposal.md:1 to :34 (34 lines at 2e10ebe), its entries citing :9 as of their writing; openspec/changes/archive/2026-11-17-windows-tabs-tidy/tasks.md:1 to :22 (22 lines at 2e10ebe), its entries citing :13 as of their writing; openspec/changes/archive/2026-11-18-background-default/specs/color-themes/spec.md:1 to :34 (34 lines at 2e10ebe), its entries citing :1 as of their writing; openspec/changes/archive/2026-11-18-pipeline-diet-b/proposal.md:1 to :38 (38 lines at 2e10ebe), its entries citing :13 as of their writing; openspec/changes/archive/2026-11-18-pipeline-diet/proposal.md:1 to :43 (43 lines at 2e10ebe), its entries citing :13 as of their writing; openspec/changes/archive/2026-11-18-sign-colors/tasks.md:1 to :34 (34 lines at 2e10ebe), its entries citing :22 as of their writing; openspec/changes/archive/2026-11-18-sprint-16-records/proposal.md:1 to :36 (36 lines at 2e10ebe), its entries citing :25 as of their writing; openspec/changes/archive/2026-11-19-delivery-guards/design.md:1 to :15 (15 lines at 2e10ebe), its entries citing :9 as of their writing; openspec/changes/archive/2026-11-19-delivery-guards/proposal.md:1 to :34 (34 lines at 2e10ebe), its entries citing :16 as of their writing; openspec/changes/archive/2026-11-19-quality-first-pass/proposal.md:1 to :33 (33 lines at 2e10ebe), its entries citing :9 as of their writing; openspec/changes/archive/2026-11-19-quality-first-pass/tasks.md:1 to :14 (14 lines at 2e10ebe), its entries citing :6 as of their writing; an archived change is a record of history and is never rewritten, so its entries close as gone, or as moved when the defect lives on in a kept file (named with that file's row), never by editing the archive
- Accepted when: each of the 23 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, none for an archived record, which is history and not changed; a defect that lives on in a kept file is fixed with that file's row (make test-one T=test/NAME.rb, or the tools test) that fails before its fix, an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules) recorded whole in docs/sprints/deferred.md for after Glass warm round 2 instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 21 backlog files (23):
  From docs/backlog/openspec/changes/archive/2026-11-06-periodic-review-caps/design.md.md (1):

  ## The periodic review caps design names the wrong owner of the overrun notes

  - Where: `openspec/changes/archive/2026-11-06-periodic-review-caps/design.md` line 20, against `.claude/workflows/periodic-review.js` lines 96 to 97 and `.claude/workflows/deliver-change.js`. Quality advisory of `periodic-review-caps`.
  - Why it matters: the decision says the periodic result returns the cap and the delivery workflow notes overruns with its `overCap`, but the periodic workflow writes the overrun notes itself and returns `over`, and the delivery workflow only logs them, so the archived record misleads the next change to this code.
  - Fix outline: add a note to the next change touching the periodic workflow's caps that corrects the decision (the archived design is not edited), or move the noting into the delivery workflow so the design holds.
  - Also: .claude/workflows/periodic-review.js, .claude/workflows/deliver-change.js
  - Category: pipeline
  - Added: 2026-11-07

  From docs/backlog/openspec/changes/archive/2026-11-14-guard-ref-pin/tasks.md.md (1):

  ### Reword the superseded task 1.1 of guard-ref-pin

  - Location: openspec/changes/archive/2026-11-14-guard-ref-pin/tasks.md:5 (quality advisory, docs currency).
  - Why: task 1.1 still describes the superseded design (config-free git ls-remote, a local fetch without writing a ref, the guard read at that commit), which task 1.3 replaced, so the archived change contradicts the hook lines.
  - Fix: reword 1.1 to the temporary-repository fetch, or mark it superseded by 1.3.
  - Category: pipeline
  - Added: 2026-11-14

  From docs/backlog/openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md.md (1):

  ## Header claimed regenerated in the archived spinel-untyped-bump-b (openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md:11)

  - Location: openspec/changes/archive/2026-11-15-spinel-untyped-bump-b/proposal.md:11, also its :29 Impact, design.md:7, and tasks.md:6.
  - Why: quality advisory, docs currency: they say the vendored header tools/spinel/spinel_rt_responds_generated.h is regenerated and changed, but commit 7d6e154 leaves it byte for byte the 6af548c9 one and the diff has no header change.
  - Fix outline: say the header was regenerated at 93d7883b and came out unchanged, and drop it from Impact (in the next note that cites the pin, since the archive records the change as it was).
  - Also: tools/spinel/spinel_rt_responds_generated.h
  - Category: pipeline
  - Added: 2026-11-15

  From docs/backlog/openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md.md (1):

  ### openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md:1 the change mixed fixes with a build change

  - Where: openspec/changes/archive/2026-11-15-spinel-warnings/proposal.md:1 (proposal.md of spinel-warnings before its archive).
  - Why: the branch mixes fixes (the test/lint.rb require, the tab_request and utf8 warnings) with a build change (every target fails on a warning), needing both fix and build types in one squash commit (quality advisory, one logical change per pull request).
  - Fix: name the fixes as the enabling part of the build change in the pull request text, or split the lint and warning fixes out next time.
  - Also: test/lint.rb
  - Category: pipeline
  - Added: 2026-11-15

  From docs/backlog/openspec/changes/archive/2026-11-15-ux-pass/design.md.md (3):

  ### The ux-pass start timings have no saved evidence

  - Location: `openspec/changes/archive/2026-11-15-ux-pass/design.md:52`.
  - Why: the two start rows of the timing table (6.5 to 10 ms, 632 ms; 7 to 10 ms, 8 ms, 260 to 520 ms with the server) cite no recorded run: first-start, first-file, and empty-new-file record first byte none and settled none, and `timings.txt` has only `start greet.rb settled 10.8 ms`; quality advisory from ux-pass.
  - Fix: add the start runs to `timings.txt` or drop the figures that were not recorded.
  - Category: pipeline
  - Added: 2026-11-15

  ### The ux-pass screen headers name only the last keys written

  - Location: `openspec/changes/archive/2026-11-15-ux-pass/design.md:19`, `openspec/changes/archive/2026-11-15-ux-pass/tasks.md:5`.
  - Why: a screen header names only the last keys sent (`empty-explorer-help` says `keys: ?`, not `<Space>e` then `?`) and the start screens leave the keys empty with times none, so the claim that each header names its keys does not hold alone; quality advisory from ux-pass.
  - Fix: write the full key sequence from the named start in each header, or say in the design that the screen list carries it.
  - Also: openspec/changes/archive/2026-11-15-ux-pass/tasks.md
  - Category: pipeline
  - Added: 2026-11-15

  ### The ux-pass finding 6 reproduction names the wrong file

  - Location: `openspec/changes/archive/2026-11-15-ux-pass/design.md:66`.
  - Why: finding 6's reproduction starts on `notes.txt`, but its evidence `time-insert-char` is `greet.rb` with the canned server (row 23 shows `greet.rb` and `fake-lsp`), so following it does not reproduce the screen; quality advisory from ux-pass.
  - Fix: name `greet.rb` and the keys the screen records in the reproduction and in the backlog entry of finding 6.
  - Category: pipeline
  - Added: 2026-11-15

  From docs/backlog/openspec/changes/archive/2026-11-16-rework-guards/proposal.md.md (1):

  ### The archived proposal omits init's merged-run exception
  - Location: openspec/changes/archive/2026-11-16-rework-guards/proposal.md:12
  - Why: Docs currency: the proposal says init refuses any run state with merged set, while the design and the code resume a merged run the close has not closed.
  - Fix: Add that exception to the proposal's sentence.
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-16-rework-guards/tasks.md.md (1):

  ### Task 1.3 names a test no case carries
  - Location: openspec/changes/archive/2026-11-16-rework-guards/tasks.md:7
  - Why: Task 1.3 names the test "workflow: the review fix round pushes once more", which no tools_test.sh case carries; the push is proved by "workflow: a passed resume pushes a head past the recorded push as the review fix".
  - Fix: Name the existing test in the task.
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-16-scout-focus/proposal.md.md (1):

  ### scout-focus proposal omits the pack-currency rule

  - Location: openspec/changes/archive/2026-11-16-scout-focus/proposal.md:10
  - Why: What Changes and the Cases bullet (line 13) omit the fix round's rule that a pack is current only when its Locations: line covers every location, which design.md and tasks.md 1.4 and 2.2 carry.
  - Fix: add a What Changes bullet for PACK_CURRENT and scout.md step 3 and name its cases in the Cases bullet.
  - Category: pipeline
  - Added: 2026-11-16

  From docs/backlog/openspec/changes/archive/2026-11-16-sprint-10-records/design.md.md (1):

  ### Records change steps outside groom to fix the queues and docs-lint (quality advisory)

  - Location: openspec/changes/archive/2026-11-16-sprint-10-records/design.md:13 (written as openspec/changes/sprint-10-records/design.md:13)
  - Why: one clear way: the records change hand-copied the delivery plan's feature queue over groom's copy (the sprint plan still named the merged git-signs-trust) and hand-edited a folded entry and an ignored plan file so docs-lint passes, steps outside groom.
  - Fix: make groom prefer build/plan/CHANGE/queue-*.md when present (or plan-apply copy both lanes for a records change) and refuse or de-backtick a nonexistent path while folding, with tools-test cases.
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-16-sprint-10-records/proposal.md.md (1):

  ### sprint-10-records proposal miscounts the sprint's changes (quality advisory)

  - Location: openspec/changes/archive/2026-11-16-sprint-10-records/proposal.md:5 (written as openspec/changes/sprint-10-records/proposal.md:5)
  - Why: it says sprint 10 closed with its five changes merged, while the sprint-10 row of docs/sprints.tsv records size 6 with six changes, so the archived record disagrees with the sprints file.
  - Fix: say six changes, backlog-lane-split being the user-approved place beyond the five.
  - Also: docs/sprints.tsv
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-17-sprint-11-records/proposal.md.md (1):

  ## sprint-11-records proposal miscounts the removed groom headings

  - Location: openspec/changes/archive/2026-11-17-sprint-11-records/proposal.md:9
  - Why: it says groom removes the 22 headings of build/plan/groom.txt from docs/backlog.md, but only 20 are removed there; the last two duplicates were repeated copies inside the removed findings file of ux-fixes-a.
  - Fix: say 20 headings from docs/backlog.md and 2 duplicate copies in the ux-fixes-a findings file.
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-17-windows-tabs-tidy/tasks.md.md (1):

  ### The windows-tabs-tidy artifacts and a comment describe a close_window clear that never shipped
  - Location: openspec/changes/archive/2026-11-17-windows-tabs-tidy/tasks.md:13, design.md ('The previous window never names the current one'), carat/use_cases/windows/close_other_windows.rb:10, carat/domain/buffer_list.rb:369
  - Why: task 3.1 (marked done) and the design describe a BufferList#close_window clear of tab.previous when it equals the new current window and a test 'closing into the previous window clears it', neither in the diff (buffer_list.rb:369 unchanged), so <C-w>s<C-w>c still leaves previous == current and the new comment 'the window kept is never the previous' is false; the design also gives the integer minimum as -4_611_686_018_427_387_903 - 1 where the test uses -2^63.
  - Fix: implement the close_window clear with its editor_windows row, or correct the comment to the shipped behavior and record the design's integer minimum as -2^63.
  - Also: carat/use_cases/windows/close_other_windows.rb, carat/domain/buffer_list.rb
  - Category: pipeline
  - Added: 2026-11-17

  From docs/backlog/openspec/changes/archive/2026-11-18-background-default/specs/color-themes/spec.md.md (1):

  ### Background delta spec removes and re-adds the requirement instead of modifying it
  - Location: openspec/changes/archive/2026-11-18-background-default/specs/color-themes/spec.md:1 (quality advisory, raised at openspec/changes/background-default/specs/color-themes/spec.md:1)
  - Why: one clear way: the delta removes 'The background option chooses who paints the background' and adds a renamed copy repeating three of its four scenarios word for word, where only the default and one scenario changed, so the history reads as a new requirement rather than a changed default.
  - Fix: a MODIFIED block under the existing header with the new default, the painted-by-default scenario in place of Transparent by default, and the two named-kept scenarios; the contributor tried a MODIFIED block in a scratch copy and openspec validate refused it for dropping 'Transparent by default' (design.md records it), so a follow-up first checks whether the validator allows a modified requirement to drop a scenario, else closes this finding.
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/changes/archive/2026-11-18-pipeline-diet-b/proposal.md.md (1):

  ### Proposal names README pipeline step 8 as changed
  - Location: openspec/changes/archive/2026-11-18-pipeline-diet-b/proposal.md:13 and :195
  - Why: the proposal names README pipeline step 8 as changed but the diff leaves step 8 as it was; raised twice by the quality review, merged here.
  - Fix: drop step 8 from the list or say why it stays.
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/changes/archive/2026-11-18-pipeline-diet/proposal.md.md (1):

  ### The proposal and the contributor disagree on when reviewed-edits runs (pipeline-diet quality)
  - Location: openspec/changes/archive/2026-11-18-pipeline-diet/proposal.md:13 (was openspec/changes/pipeline-diet/proposal.md:13), .claude/agents/contributor.md:49
  - Why: docs drift: the proposal says the package step runs reviewed-edits before each commit, while .claude/agents/contributor.md:49 runs it once in step 4 before the push, after the records commits.
  - Fix: state one rule in both (before each commit, or once before the push with a restoring commit).
  - Also: .claude/agents/contributor.md
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/changes/archive/2026-11-18-sign-colors/tasks.md.md (1):

  ### Task 5.2 of sign-colors describes the superseded shown-layer scan
  - Location: openspec/changes/archive/2026-11-18-sign-colors/tasks.md:22 (task 5.2, reviewed as openspec/changes/sign-colors/tasks.md:22)
  - Why: docs currency: task 5.2 still calls Buffer#shown_layer_index private and says sign_at and sign_group_at read the shown layer once, while task 6.2 made it public and the presenter now does the one scan, so the archived record misdescribes the code.
  - Fix: reword 5.2 to name the shared scan, or note that 6.2 supersedes it.
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/changes/archive/2026-11-18-sprint-16-records/proposal.md.md (1):

  ## Records proposal names a file the diff does not touch

  - Location: openspec/changes/archive/2026-11-18-sprint-16-records/proposal.md:25, tasks.md:7
  - Why: Impact (and task 1.2) names docs/metrics-feature.tsv, which the diff does not touch.
  - Fix: drop it from Impact and say in task 1.2 that only docs/metrics-backlog.tsv gains a row.
  - Also: docs/metrics-feature.tsv, docs/metrics-backlog.tsv
  - Category: pipeline
  - Added: 2026-11-18

  From docs/backlog/openspec/changes/archive/2026-11-19-delivery-guards/design.md.md (1):

  ### Design decision on findings is stale
  - Location: openspec/changes/archive/2026-11-19-delivery-guards/design.md:9
  - Why: the findings decision still lists headings with git grep at the base, not at the fork point of the base and HEAD
  - Fix: say the fork point and that a moved main not yet merged is ignored
  - Category: pipeline
  - Added: 2026-11-19

  From docs/backlog/openspec/changes/archive/2026-11-19-delivery-guards/proposal.md.md (1):

  ### Proposal docs currency
  - Location: openspec/changes/archive/2026-11-19-delivery-guards/proposal.md:16 and :19
  - Why: it says CLAUDE.md is unchanged at its size budget, but the branch edits its push allowance (CLAUDE.md:41), and line 16 repeats the --pr-text push twice
  - Fix: say CLAUDE.md is updated, the push allowance names the text fix push, and drop the repeated clause on line 16
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-19

  From docs/backlog/openspec/changes/archive/2026-11-19-quality-first-pass/proposal.md.md (1):

  ### Proposal still words the old miss rule
  - Location: openspec/changes/archive/2026-11-19-quality-first-pass/proposal.md:9
  - Why: What Changes still says lines the diff since the last review did not change and names only firstPassMiss, not that a miss is only a new finding nor the qualitySplit helper; it (and tasks.md:5) still says the first pass reads every file of the diff to its end.
  - Fix: word bullets 9 to 11 as the agent file and tasks 2.1 and 2.2 do, and say each changed hunk is read with its enclosing function.
  - Category: pipeline
  - Added: 2026-11-19

  From docs/backlog/openspec/changes/archive/2026-11-19-quality-first-pass/tasks.md.md (1):

  ### Task 1.2 names a test that does not exist
  - Location: openspec/changes/archive/2026-11-19-quality-first-pass/tasks.md:6
  - Why: task 1.2 names a test, a blocking quality finding on unchanged lines is noted as a first-pass miss, that tools/tools_test.sh does not contain.
  - Fix: name the existing tests (a first-pass miss is noted only for a new marked finding; the quality handler notes first-pass misses only when the prior list is the last review's).
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-19
