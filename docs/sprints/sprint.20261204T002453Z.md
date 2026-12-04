# Sprint 20261204T002453Z

Decisions: the user's request of 2026-12-04 plans one more sweep sprint holding ten backlog files in this one sprint, chosen per file (the files with the most entries), no split, the scope confirmed as written (the user's words: "per file, these files, one sprint"), on the recipe of the tools sprint (docs/sprints/sprint.20261203T225535Z.md): one task per backlog file, in the user's order, docs/backlog/docs/codebase-map.md.md (73; triaged against the map the architecture sprint, docs/sprints/sprint.20261203T120216Z.md, rewrites), docs/backlog/carat/adapters/json_rpc_language_gateway.rb.md (63), docs/backlog/_general.md (61; a live entry tied to one file may be fixed or moved to that file's backlog), docs/backlog/Makefile.md (43), docs/backlog/docs/architecture.md.md (30; against the rewritten architecture), docs/backlog/carat/use_cases/handle_key.rb.md (30), docs/backlog/CLAUDE.md.md (22; CLAUDE.md was rewritten in #342), docs/backlog/carat/domain/keymap.rb.md (21), docs/backlog/carat/domain/buffer_list.rb.md (17), docs/backlog/bench/run.sh.md (17): 377 entries, each moved here whole and its backlog file removed; each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, so each Where line gives the file's lines at planning (522f852) and the lines the entries cite; left out on purpose: carat/adapters/frame_presenter.rb (the facet sprint is changing it now) and carat/drivers/process_runner.rb (the git, containers, and deferred sprints change it), their backlog files kept; delivered on track A after the security sprint (docs/sprints/sprint.20261203T220600Z.md), which also touches json_rpc_language_gateway.rb (path_of, its task 5), handle_key.rb (its task 4, key-input-lows), and bench/run.sh, and before the deferred sprint (docs/sprints/sprint.20261203T220602Z.md); the delivery order, recorded in the Decisions of docs/queue-feature.md: architecture and map (docs/sprints/sprint.20261203T120216Z.md), README (docs/sprints/sprint.20261203T223853Z.md), tools (docs/sprints/sprint.20261203T225535Z.md), facet (docs/sprints/sprint.20261202T093540Z.md), git (docs/sprints/sprint.20261202T134859Z.md), security, this sweep (this file), features (docs/sprints/sprint.20261203T220601Z.md), deferred, containers (docs/sprints/sprint.20261203T220603Z.md), run as tracks (A: architecture, README, tools, security, sweep, deferred; B: facet, features; C: git, containers); from docs/queue-backlog.md, `tools-bugs`, whose last part (its Makefile:209 part, sweep 1) is an entry of Makefile.md, leaves Pool item 9 (its queue line in task 4's Entry), and the items naming entries both here and elsewhere are narrowed to what is left: `bench-scenarios` (its bench/run.sh parts, sweep 34, 75, 47, 76, here; bench/profile.sh:27, sweep 88, left), `tools-lows-c` (sweep 4 and 16, Makefile.md, here; 49 left), `plugin-host-tidy-b` (sweep 37, CLAUDE.md.md, here), and in Pool item 10 `domain-names-tidy` (11, handle_key.rb.md), `keymap-grammar-tidy` (9, keymap.rb.md), `map-currency` (18, 30 to 32, 63, 83, 85, codebase-map.md.md; its 19 was in docs/backlog/tools/gates.sh.md and went to the tools sprint; 65 left), `testing-tidy` (78, CLAUDE.md.md), and `lsp-gateway-split` (45, 70 to 73, json_rpc_language_gateway.rb.md; 44 left); feature Pool item 12's `bidi-controls`, which the gateway entry "## Definition target paths keep decoded control bytes" names as its owner, names no gateway part on its line and stays as it is; the deferred sprint's task 1 (Close the backlog entries left on removed v1 code) no longer covers these ten files, narrowed there, and this sprint closes their v1 entries; the architecture sprint cites docs/backlog/docs/architecture.md.md and docs/backlog/docs/codebase-map.md.md without moving them, so its delivery finds their entries here (tasks 5 and 1), and any entry it closes is closed here as fixed by it; docs/spinel-notes.md's open note citing the Makefile.md entry on build/carat.rbs now cites task 4 of this file; tools/workflow_test.sh's v1-records row, which named docs/backlog/CLAUDE.md.md, Makefile.md, and _general.md as backlog files kept for the planner, names the backlog files of the two files left out on purpose instead, and the tools/tools_test.sh case running that group is renamed, as the cases gate asks of a changed tool script.

## Task 1: The codebase map's backlog is triaged against the rewritten map and its live entries fixed

- Source: docs/backlog/docs/codebase-map.md.md (73 entries); docs/queue-backlog.md Pool item 10, `map-currency` (its sweep 18, 30 to 32, 63, 83, and 85, whose entries are in this file; the line narrowed to 65)
- Heading: ## The delivered-changes list stops at pull request 46; ## The map's Designs lines omit the last features; ## Icons sit in the explorer's map area; ## Map method lists lag the code; ## The map's area 8 omits the completion popup; ## The map's palette lines drift from the code; ## The map's bullets lag Messages, Options, the plugin API, and two tools; ## The map's agent_guard.sh bullet omits two helpers; ## The map's area 10 Flow names the wrong handlers; ## The map misses SymbolRequest methods and the breadcrumbs test; ## The map omits Layout and search methods other files call; ## The map names EditorState's show twice and lacks Tree readers; ## The map and architecture lag plugin API 2.4, FormatDocs, and Config; ## Map entries miss the definitions change's names; ## Docs drift found by the periodic review at 8d8832f; ## Map entries miss names of indent-guides and older changes; ## The code map is behind the code; ## The map misses the definition follow-ups, Paths names, and PluginEntry#attach; ## Docs drift found at 9a92265; ## delivery-speed quality advisory at docs/codebase-map.md:46; ## tab-keys quality advisory at docs/codebase-map.md:125; ## Docs drift found at 8b9bf6a; ### docs/codebase-map.md:170 editor_palette test description is stale; ### The map's areas 8, 13, and 15 drift from the code; ### docs/codebase-map.md:599 the corrected environment sentence reads ambiguously; ### docs/codebase-map.md:51 the tools_test.sh entry omits the Spinel warning cases; ### The BufferRequest map entry omits two targets; ### The CommandGrammar and ActionTable map bullets omit public methods; ### The map omits public methods in several areas; ### Code map entries lack the git-signs-status-a methods; ### The map and architecture lag the plugin API, ProcessPort, StatusSlots, and DisplayWidth; ### The Messages map entry lists half its messages; ### The BufferRequest and SwitchBuffer map entries drift; ### The docs give PluginApi 2.6 against the code's 2.7; ### Area 13 map entries omit LineCache#size and two StatusSlots methods; ### The map and architecture give PluginApi 2.6 against 2.8 (sprint-14 sweep quality); ### The map says check_queue allows 0 to 2 backlog sprint items (sprint-16 sweep quality); ### The map omits docs.toggle_reading (sprint-16 sweep quality); ### The code map gives the backlog lane's sprint share as 0 to 2; ### The code map's explorer flow names open_in_tab (sprint-17 review quality); ### The code map says the backlog lane's sprint holds 0 to 2 items; ### groom description overstates the refusal of a later removal of a merged heading; ### Codebase map omits the bracket pair for a folded window; ### Code map Grep line omits public class methods; ### Map drift (sprint-20 sweep quality, codebase-map.md:362); ### The matcher.rb entry lists score, span_score, key, and index_of, but (sprint-20 sweep quality, codebase-map.md:569); ### Map drift (sprint-20 sweep quality, codebase-map.md:306); ### Map drift (sprint-20 sweep quality, codebase-map.md:331); ### Map drift (sprint-20 sweep quality, codebase-map.md:336); ### Map drift (sprint-20 sweep quality, codebase-map.md:543); ### docs/codebase-map.md:232: method lists of areas 7-11 drift from the code (sprint-22 sweep quality); ### docs/codebase-map.md:509: says 65 UI groups and then the popup match (sprint-22 sweep quality); ### docs/codebase-map.md:645: the FakeProcesses method list leaves out script (carat/doubles/fake_processes.rb:54), which (sprint-22 sweep quality); ### docs/codebase-map.md:483: area 13 lists Frame's methods but omits the public (sprint-22 sweep quality); ### The area 11 map lines omit the zR and zM names (sprint-24 sweep quality); ### The area 13 flow omits the guides and whitespace marks (sprint-24 sweep quality); ### The map's gates entry omits the findings gate (sprint-24 sweep quality); ### The map's run_state entry is one 10,700-character line (sprint-24 sweep quality); ### The code map and the docs-lint header lag the code at docs/codebase-map.md:126 (sprint-28 sweep quality, notes 15, 25, 44, 45); ### the KeyDecoder entry says a CSI modifier is read at docs/codebase-map.md:148 (sprint-30 sweep quality, note 13); ### the Options entry omits slot_size, guide_code, scope_guide_code, and guide_char? at docs/codebase-map.md:102 (sprint-30 sweep quality, note 15); ### says ProbePath is the one call of FilePort#stat, but at docs/codebase-map.md:449 (sprint-30 sweep quality, note 28); ### area 13's flow says the presenter paints the buffer at docs/codebase-map.md:485 (sprint-30 sweep quality, note 37); ### the header (and docs/codebase-map.md:56) says a sprint holds 0 at tools/docs_lint.sh:23 (sprint-30 sweep quality, note 54); ### the MemoryFiles line omits its public directory? and unwritable at docs/codebase-map.md:708 (sprint-30 sweep quality, note 68); ### the AnsiTerminal line says the environment reads but HOME at docs/codebase-map.md:636 (sprint-30 sweep quality, note 76); ### the Options entry omits the public guide_code, scope_guide_code, guide_char?, and at docs/codebase-map.md:103 (sprint-32 sweep quality, note 18); ### map drift: the Buffer entry omits its public tabless?, display_name at docs/codebase-map.md:265 (sprint-32 sweep quality, note 30); ### map drift: the BufferRequest entry lists targets without :tab and at docs/codebase-map.md:392 (sprint-32 sweep quality, note 31); ### map drift: public methods other areas call are missing from at docs/codebase-map.md:367 (sprint-32 sweep quality, note 32); ### map drift: area 15 gives PluginApi VERSION 2.16, the code at docs/codebase-map.md:562 (sprint-32 sweep quality, note 63); ### duplication in the map: the Finder::Grep entry restates SafeText's whole at docs/codebase-map.md:588 (sprint-32 sweep quality, note 83); ### map drift: the EditorHarness method list omits redraw, state, buffer at docs/codebase-map.md:712 (sprint-32 sweep quality, note 85)
- Where: docs/codebase-map.md:1 to :793 (793 lines at 522f852), its areas :32 (1. Build and CI), :71 (2. Toolchain), :89 (3. Configuration), :117 (4. Composition and state), :144 (5. Grammar and keymap), :188 (6. Motions and text objects), :230 (7. Operators and registers), :261 (8. Edit path), :306 (9. Undo and repeat), :336 (10. Visual modes), :363 (11. Windows and tabs), :413 (12. Ex commands), :486 (13. Rendering), :523 (14. Syntax highlighting), :558 (15. Plugin host and API), :612 (16. Explorer plugin), :634 (17. Ports, drivers, and language services), :714 (18. Tests and benchmarks), :749 (Delivered changes); the entries cite :46 to :712 as of their writing; the architecture sprint (docs/sprints/sprint.20261203T120216Z.md) rewrites the map first, by feature, with class descriptions in place of the method lists, so most method-list drift entries name text that will be gone at delivery; the entries on v1 tools (the gates entry's findings gate, the run_state entry, groom, check_queue's lane shares, the agent_guard.sh helpers) name code the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344) took; test/lint.rb:684 (MAP), :689 (map_spans), :715 (map_problems), :744 (map_methods), :825 (map_method_problems), :1722 and :1727 (the code map rule rows); tools/docs_lint.sh:169 (check_paths)
- Accepted when: each of the 73 entries is accounted for in the change's tasks.md and design: every entry whose text no longer exists in the map at the delivery's base (the method lists the architecture sprint replaced, the v1 tool entries, the Delivered changes lines it rewrote) closed as gone, naming the architecture-and-map change or the v1 removal (2573b13, #343); an entry the architecture sprint fixed closed citing its row; every live entry re-pointed in the design at the map's current lines; every live entry fixed test first, a test/lint.rb code map rule row (make test-one T=test/lint.rb) or a docs-lint row in tools/tools_test.sh that fails before its fix, or, for a wording fix no rule can read, the map line quoted before and after in the design; headings recording one drift (the PluginApi version, four times; the backlog lane's share, three times) fixed once, the others closed as its duplicates; `make docs-lint` and `make check-stage S=test-run` pass
- Entry: the backlog entries, whole, from docs/backlog/docs/codebase-map.md.md (73):
  ## The delivered-changes list stops at pull request 46

  - Where: the Delivered changes list closing `docs/codebase-map.md`, whose last numbered line is `#46 buffer-search`: lines 623 to 625 list `pipeline-speed`, `pipeline-speed-b`, and `pipeline-speed-c` without their numbers (#48, #49, #51), and #47, #50, and #52 to #82 are missing. Periodic quality advisories at 598cf1b, f31f4e8, d386c74, 3a99ddd, 803fe6e (notes 24 and 25), and 7711421 (note 22).
  - Why it matters: the list `CLAUDE.md` names as the record of delivered changes misses thirty-three merged pull requests and cannot be matched to three others.
  - Fix outline: number the three lines and add #47, #50, and #52 to #82, with the check `docs-index` asks for: every merged pull request of `docs/metrics.tsv` appears in the list. Queued in `docs-index`.
  - Also: CLAUDE.md
  - Category: design
  - Added: 2026-11-04

  ## The map's Designs lines omit the last features

  - Where: the Designs lines of `docs/codebase-map.md` (line 523 at 3a99ddd and the others): area 16 lacks `explorer-folder-toggle` and `theme-tokens`, areas 3 and 13 lack `theme-tokens`, and areas 13 and 17 lack `start-screen`. Periodic quality at 3a99ddd; `completion-request` added `completion` and `diagnostics-display` to areas 13 and 17 (periodic quality at 5722559); at b76b722 area 5 (line 166) names no design of discoverability, quick-docs, or parameter-info, and area 3 (line 101) omits discoverability and layout-slots. At 31919d9 (periodic quality): `docs/codebase-map.md` line 117 names `show` twice, line 121 lists Messages without E444 and `unsaved_buffer`, Designs lines 279, 383, 389, and 437 miss completion, window, slot, breadcrumbs, `:LspStart`, `:LspRestart`, `:messages`, lsp-diagnostics, and feedback, and `docs/architecture.md` line 137 gives EditorState without the message, its error flag, and the history.
  - Why it matters: the Designs line is where a change finds the archived decisions of its area, so a reader of these areas misses why the code looks as it does.
  - Fix outline: add each change with the sections that touch the area, drop the second `show`, name the missing entries, and add the message history to the architecture's section 4, within the budgets. Queued in `architecture-drift`; the 31919d9 part in `docs-index`.
  - Also: docs/architecture.md
  - Category: design
  - Added: 2026-11-05

  ## Icons sit in the explorer's map area

  - Where: `docs/codebase-map.md:545` (periodic quality at 5722559).
  - Why it matters: `carat/domain/icons.rb` and `test/domain_icons.rb` are in area 16, but the explorer never calls `Icons`; its callers are the bars, the gateway's signs, the plugin requests, and the completion kind icons.
  - Fix outline: move both entries to area 13 Rendering.
  - Also: carat/domain/icons.rb, test/domain_icons.rb
  - Category: design
  - Added: 2026-11-07

  ## Map method lists lag the code

  - Where: `docs/codebase-map.md:502`, 438, 435, 614 (periodic quality at 5722559); also lines 151, 185 to 188, and 285 at c1b3a12 (periodic quality, docs-index): the `LastChange` bullet omits `split` and `unmeasure`, and the other two lag their files' method lists. At 38628bb also `docs/codebase-map.md` lines 223, 292, and 320 (periodic quality); at b76b722 also PaintedRows, Frame, FakeTerminal, EditorHarness (lines 450 to 638), Layout, TabList, BufferList, and FloatLayer (lines 256 to 355) miss public methods.
  - Why it matters: `PluginApi::Paths` omits `absolute`, `StatusSlots` omits `set_lsp` and `label`, `FramePresenter` omits `float_group`, `EditorHarness` omits `completions`; a reader trusting the map misses the methods.
  - Fix outline: add the missing names at each line. Queued in `docs-index`.
  - Category: design
  - Added: 2026-11-07

  ## The map's area 8 omits the completion popup

  - Where: `docs/codebase-map.md` line 236 at cd87445: area 8's What and Flow lines never mention the six popup files (lines 257 to 265), its Designs line (269) omits `completion` and `completion-request`, its Bench line names no completion scenario. Periodic quality at cd87445, again after 5722559.
  - Why it matters: a change to the popup finds neither its flow nor its decisions in the map.
  - Fix outline: name the popup in What, add one Flow sentence and the two designs, or move the completion files to an area of their own. Queued in `completion-tidy`.
  - Category: design
  - Added: 2026-11-07

  ## The map's palette lines drift from the code

  - Where: `docs/codebase-map.md` line 160 (ex commands said to get a key), area 6 (the search description lists), line 189 (`compile_substitute`), and lines 386 and 415 (the palette path in area 12's Flow), at 38628bb (periodic quality). Queued in `docs-index`.
  - Why it matters: a reader trusting the map misses the palette's ex command path and the description lists.
  - Fix outline: correct line 160, name the lists and the method, and add the palette path to the Flow line.
  - Category: design
  - Added: 2026-11-09

  ## The map's bullets lag Messages, Options, the plugin API, and two tools

  - Where: `docs/codebase-map.md` line 119 (Messages without E444 and `unsaved_buffer`), line 94 (Options without `range_problem`, `slot_size`, and the three layout sizes), line 513 (VERSION 2.3, the code 2.4), line 44 (the check entry without `runner_finish`), and line 579 (AnsiTerminal named the only environment reader, while `DiskFiles#home` reads HOME), at b76b722. Periodic quality. Queue item `docs-index`. Raised again at ce6abdb (periodic quality): line 94 also omits `guide_code`, `guide_char?`, and the indentguides members.
  - Why it matters: the map is the start of every change and states facts the code contradicts.
  - Fix outline: add the names, say 2.4 or name the constant without a number, and say the terminal driver's only environment reads.
  - Category: design
  - Added: 2026-11-09

  ## The map's agent_guard.sh bullet omits two helpers

  - Where: `docs/codebase-map.md` line 48 at 847851d: no `local_origin` nor `worktree_name`, both added or used by `pinned-main`. Periodic quality. Queue item `docs-index`.
  - Why it matters: the bullet names the guard's other helpers, so a reader misses two refusals.
  - Fix outline: add `local_origin` to the git clause and `worktree_name` beside `worktree`.
  - Category: design
  - Added: 2026-11-09

  ## The map's area 10 Flow names the wrong handlers

  - Where: `docs/codebase-map.md` lines 316 and 320 at 847851d. Periodic quality. Queue item `docs-index`.
  - Why it matters: `SwapVisualEnds` is `SelectionHandler`'s, `ExtendVisual` is `TextObjectHandler`'s, and the five operators reach their use cases through `OperatorHandler`; the selection line omits `Selection#numbered_delete?`, `as`, and `line_start`, which architecture section 5 names.
  - Fix outline: name the handler per use case and add the three methods.
  - Category: design
  - Added: 2026-11-09

  ## The map misses SymbolRequest methods and the breadcrumbs test

  - Where: `docs/codebase-map.md` line 591 and the render and language areas' Tests lines at the `breadcrumbs` change; quality advisory of `breadcrumbs`.
  - Why it matters: the entry omits `count` and `name_at`, and the Tests lines do not name `test/editor_breadcrumbs.rb` though it covers `winbar.rb`, `symbol_outline.rb`, and `symbol_request.rb`.
  - Fix outline: add the two methods to the entry and the test to both areas' Tests lines.
  - Also: test/editor_breadcrumbs.rb
  - Category: design
  - Added: 2026-11-09

  ## The map omits Layout and search methods other files call

  - Where: `docs/codebase-map.md` line 349 (Layout without `leaf_showing`, `leaf_number`, `leaf_count`, `node`, `node_count`, `window_at`), line 189 (VimPattern without `compile_substitute`), line 194 (LastSearch without `any?`, `end_preview`), line 195 (SearchPrompt without `close`, `prefix`), at 7711421. Periodic quality. Queue item `docs-index`. Raised again at ce6abdb (periodic quality): `Layout#leaf_number`, `leaf_count`, and `window_at` are still missing.
  - Why it matters: callers look up a method the map does not name.
  - Fix outline: name them on those lines.
  - Category: design
  - Added: 2026-11-09

  ## The map names EditorState's show twice and lacks Tree readers

  - Where: `docs/codebase-map.md` line 117 (a second `show` before `list_message?`) and line 558 (area 16's Tree line without `expanded?`, `root`, `marked`, `count`, `node`), at 5e4c140. Periodic quality. Queue item `docs-index`.
  - Why it matters: the map is where every agent starts.
  - Fix outline: drop the second `show`; name the readers or say the list is the operations only.
  - Raised again as "The map lists EditorState#show twice": Where: `docs/codebase-map.md` line 117 (area 4) at 3895e21. Periodic quality advisory. Queue item `docs-index`. Why it matters: the method list is checked by `test/lint.rb`, and a doubled name hides a missing one. Fix outline: drop the second `show`.
  - Also: test/lint.rb
  - Category: design
  - Added: 2026-11-09

  ## The map and architecture lag plugin API 2.4, FormatDocs, and Config

  - Where, at df4654c: `docs/codebase-map.md` line 92 (Config lacks `count`), line 517 (VERSION 2.3, `carat/plugin_api.rb` line 12 is 2.4), line 523 and the area 15 and 16 bullets (PluginHost, Paths, PluginEntries, PluginEntry, Tree methods); `docs/architecture.md` line 181 (5.3 lacks `FormatDocs`, `MarkdownText`, `DocsText`). Periodic quality. Queue item `docs-index`.
  - Why it matters: CLAUDE.md keeps both in sync; drift here caused 9 of 47 quality blockers.
  - Fix outline: update the bullets and the 5.3 docs line.
  - Also: carat/plugin_api.rb, docs/architecture.md, CLAUDE.md
  - Category: design
  - Added: 2026-11-09

  ## Map entries miss the definitions change's names

  - Where: `docs/codebase-map.md` line 523 at fafe59c, the `path_info.rb` entry, which does not name `refusal` and `BUFFER_LIMIT`, and line 612, the `json_rpc_language_gateway.rb` entry, which does not name `textDocument/definition`. Quality advisory in `definitions`.
  - Why it matters: the map is where a change starts; a missing name sends the next reader searching.
  - Fix outline: add both to their entries.
  - Category: design
  - Added: 2026-11-10

  ## Docs drift found by the periodic review at 8d8832f

  - Where: `docs/codebase-map.md` line 140 (InputController omits ShowDefinition), 150 (HandleKey omits FollowDefinition), 117 (EditorState lists `show` twice), 520 (area 15 says plugin API 2.3, `carat/plugin_api.rb` line 12 is 2.4), 523 and 624 (PathInfo omits `refusal` and `BUFFER_LIMIT`, DefinitionRequest omits `clear_targets`, `target_count`, `LIMIT`, `OWNER`), the buffer.rb line (omits `display_name`, `path_text`, `byte_count`, `signs?`, `transaction_size`; `Buffer#blanks` at `carat/domain/buffer.rb` line 457 public but used only inside); `docs/architecture.md` line 167 (no OpenCompletionPopup), 178 (no OpenFloat, CloseFloat, ListBuffers, SwitchBuffer, DeleteBuffer); `README.md` line 9 and CLAUDE.md Stack name no `node`, which `make doctor` (Makefile line 173) needs for `tools/tools_test.sh` line 2030. Queued in `docs-index`.
  - Why it matters: the map and the architecture are where a change starts, and a clone following the README fails its first `make check` stage.
  - Fix outline: add the names, drop the duplicate, write 2.4, move `blanks` below `private`, and name `node` or say why it is outside the prerequisites.
  - Also: carat/plugin_api.rb, carat/domain/buffer.rb, docs/architecture.md, README.md, CLAUDE.md, Makefile, tools/tools_test.sh
  - Category: design
  - Added: 2026-11-10

  ## Map entries miss names of indent-guides and older changes

  - Where: `docs/codebase-map.md:325` (Selection: `numbered_delete?`, `as`, `line_start`), 144, 148, and 196 (Keymap, CommandGrammar, LastSearch), 299 (UndoTree), and area 11 (`FloatSpec#cursor_anchored?`, `FloatWindow#id`). Periodic quality at ce6abdb; the Options and Layout gaps are folded into their map entries; queue item `docs-index`.
  - Why it matters: the map is kept current and agents plan from it.
  - Fix outline: add each name to its line.
  - Category: design
  - Added: 2026-11-10

  ## The code map is behind the code

  - Where: `docs/codebase-map.md` line 584 (area 17 Flow says every port method raises, but `FilePort#stat` answers a value); lines 523 and 532 (`Paths` omits `absolute`, `PluginEntry` omits `attach` and `full_command`). Periodic quality at e49f63d.
  - Why it matters: agents start from the map and the architecture.
  - Fix outline: update each sentence and list. Queue item: `docs-index`.
  - Category: design
  - Added: 2026-11-10

  ## The map misses the definition follow-ups, Paths names, and PluginEntry#attach

  - Where: `docs/codebase-map.md:141`, `:151`, `:526`, `:535`. Periodic quality advisory.
  - Why it matters: the pump and HandleKey lines omit ShowDefinition and FollowDefinition; Paths omits `absolute` and `segments`.
  - Fix outline: add the names. Queue item `docs-index`.
  - Category: design
  - Added: 2026-11-10

  ## Docs drift found at 9a92265

  - Where: `docs/codebase-map.md:118` (EditorState names `show` twice); `docs/codebase-map.md:443` (area 12 claims every ex spelling, but no buffer-list command row is in `test/use_cases_ex.rb`); `docs/architecture.md:326` (plugin API 2.0 against 2.5 in `carat/plugin_api.rb:12` and `docs/plugins.md:23`); `carat.rb:2` (says `bin/*.rb` require only it, while `bin/carat-gen-config.rb:11` requires two files directly). Periodic quality.
  - Why it matters: agents plan from these documents.
  - Fix outline: correct each, or add the spelling rows. Queue item `docs-index`.
  - Also: test/use_cases_ex.rb, docs/architecture.md, carat/plugin_api.rb, docs/plugins.md, carat.rb, bin/carat-gen-config.rb
  - Category: design
  - Added: 2026-11-10

  ## delivery-speed quality advisory at docs/codebase-map.md:46

  - Where: `docs/codebase-map.md:46`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: the set entry now reads a commit hash;, phase with its parenthesis never closed after drop_backup was removed.
  - Fix outline: write commit hash), phase.
  - Category: design
  - Added: 2026-11-11

  ## tab-keys quality advisory at docs/codebase-map.md:125

  - Why: map currency: the messages.rb entry does not name the new E16 and invalid_argument, and the buffer_request.rb entry at :383 does not list the new :tab target.
  - Fix: add them to both entries.
  - Category: design
  - Added: 2026-11-12

  ## Docs drift found at 8b9bf6a

  - Where: `docs/codebase-map.md` line 161 (BufferHandler omits `buffer.alternate`), 125 (Messages omits E16, E444, invalid_argument, unsaved_buffer), 121 (show twice), 47 (a stray `;,`), 364 (FloatWindow omits frame_width and text_room), 464 (StatusSlots omits set_lsp and label), 331 and 303 (Selection and LastChange methods); `README.md:5` lacks `%` and `<C-^>`; `docs/architecture.md:126` lacks `%` and `{count}%`. Sprint-2 review and sweep.
  - Why it matters: the map and README lag jump-motions, tab-keys, and float-edges.
  - Fix outline: update those lines. Pool item `docs-index`.
  - Also: README.md, docs/architecture.md
  - Category: design
  - Added: 2026-11-14

  ### docs/codebase-map.md:170 editor_palette test description is stale

  Docs currency: the Tests line still describes test/editor_palette.rb as opening, filtering, selection, and running, without the row layout and match marking it now covers. Fix: add the columns, caret keys, and match groups to that description.
  - Also: test/editor_palette.rb
  - Category: design
  - Added: 2026-11-14

  ### The map's areas 8, 13, and 15 drift from the code

  - Location: docs/codebase-map.md:251, :231, :420, :529, :464, :47, :121 (sprint-4 sweep, quality).
  - Why: area 8 omits completion; Registers.unnamed?, ExHandler#ranged?, Paths.absolute, StatusSlots#set_lsp unnamed; the run_state bullet has an unclosed parenthesis; the editor_state bullet names show twice.
  - Fix: correct each line.
  - Category: design
  - Added: 2026-11-14

  ### docs/codebase-map.md:599 the corrected environment sentence reads ambiguously

  - Where: docs/codebase-map.md:599.
  - Why: the sentence reads 'the environment reads but the HOME of DiskFiles#home', which is hard to parse.
  - Fix: write 'the only environment reads besides the HOME that DiskFiles#home reads'.
  - Category: design
  - Added: 2026-11-15

  ### docs/codebase-map.md:51 the tools_test.sh entry omits the Spinel warning cases

  - Where: docs/codebase-map.md:51, the tools/tools_test.sh entry.
  - Why: the entry lists what it tests but not the new Spinel warning cases on the build targets with a stub toolchain (stub_make), which its header and make help now name (quality advisory, docs currency).
  - Fix: add 'the Spinel warning check on the build targets with a stub toolchain (stub_make)' to the entry.
  - Also: tools/tools_test.sh
  - Category: design
  - Added: 2026-11-15

  ### The BufferRequest map entry omits two targets

  - Location: docs/codebase-map.md:383 and :161. Sprint-6 sweep, quality advisory. Queue item `tools-docs-tidy`.
  - Why: SwitchBuffer also takes the tab and alternate targets (buffer_request.rb, tab_handler.rb:36, buffer_handler.rb:43) and line 161 omits buffer.alternate.
  - Fix outline: list both targets and the action.
  - Category: design
  - Added: 2026-11-15

  ### The CommandGrammar and ActionTable map bullets omit public methods

  - Location: docs/codebase-map.md:152 and :157. Sprint-6 sweep, quality advisory. Queue item `tools-docs-tidy`.
  - Why: HandleKey calls pattern, wants_pattern?, char, digit?, and digit, and the table's count and handler_at are public, none listed.
  - Fix outline: list them.
  - Category: design
  - Added: 2026-11-15

  ### The map omits public methods in several areas

  - Location: docs/codebase-map.md:232 (Registers, Selection, ExTable, Layout, BufferList), :99 (Options), :153 (CommandGrammar), :530 and :536 (PluginApi::Paths, PluginHost, PluginRegistry) (sprint-8 sweep, quality); queued in `architecture-docs`.
  - Why: entries miss methods callers use, so the map misleads a scout.
  - Fix: bring the method lists in line with the code.
  - Category: design
  - Added: 2026-11-16

  ### Code map entries lack the git-signs-status-a methods
  - Location: docs/codebase-map.md:547, 608, 617, 629
  - Why: the map is not current: file_requests.rb lacks run_program, process_port.rb and process_runner.rb lack capture, fake_processes.rb lacks script, capture, and captured.
  - Fix: add them to the four entries.
  - Category: design
  - Added: 2026-11-16

  ### The map and architecture lag the plugin API, ProcessPort, StatusSlots, and DisplayWidth
  - Location: docs/codebase-map.md:531, :547, :608, :617, :465, :476; docs/architecture.md:330, :275
  - Why: VERSION 2.6 where carat/plugin_api.rb:12 is 2.7; FileRequests omits run_program; Paths omits absolute and segments; ProcessPort and ProcessRunner omit capture and section 6/7 still plans Open3.capture3; StatusSlots omits set_lsp and label; DisplayWidth omits code_cells. Folded into architecture-docs.
  - Fix: name each in its entry and describe capture in the architecture.
  - Also: docs/architecture.md, carat/plugin_api.rb
  - Category: design
  - Added: 2026-11-17

  ### The Messages map entry lists half its messages

  - Location: docs/codebase-map.md:127 (sweep, quality).
  - Why: it omits E16, E444, unsaved_buffer, and invalid_argument.
  - Fix outline: list them all.
  - Category: design
  - Added: 2026-11-17

  ### The BufferRequest and SwitchBuffer map entries drift

  - Location: docs/codebase-map.md:385, :387 (sweep, quality).
  - Why: buffer_request.rb:3 also has :tab and :alternate; switch_buffer.rb:9 handles Ctrl-^ and E23, all unlisted.
  - Fix outline: add both targets, Ctrl-^, and E23.
  - Category: design
  - Added: 2026-11-17

  ### The docs give PluginApi 2.6 against the code's 2.7

  - Location: docs/codebase-map.md:532, docs/architecture.md:330, carat/plugin_api.rb:12 (sweep, quality, two notes).
  - Why: the map and section 9 say 2.6; the code and docs/plugins.md:23 say 2.7; the map's Paths list omits absolute.
  - Fix outline: say 2.7 in both and add absolute.
  - Also: docs/architecture.md, carat/plugin_api.rb, docs/plugins.md
  - Category: design
  - Added: 2026-11-17

  ### Area 13 map entries omit LineCache#size and two StatusSlots methods

  - Location: docs/codebase-map.md:478, :466 (sweep, quality).
  - Why: size (line_cache.rb:50), set_lsp and label (status_slots.rb:45, :86) are unlisted.
  - Fix outline: list them.
  - Category: design
  - Added: 2026-11-17

  ### The map and architecture give PluginApi 2.6 against 2.8 (sprint-14 sweep quality)

  - Location: docs/codebase-map.md:535, docs/architecture.md:330, against carat/plugin_api.rb:12.
  - Why: map drift; the Paths list also omits absolute, which the explorer, WindowRequests, and VisitTarget call.
  - Fix outline: set both to 2.8 and add absolute. Queued in `architecture-docs`.
  - Also: docs/architecture.md, carat/plugin_api.rb
  - Category: design
  - Added: 2026-11-17

  ### The map says check_queue allows 0 to 2 backlog sprint items (sprint-16 sweep quality)

  - Location: docs/codebase-map.md:55, against tools/docs_lint.sh:161.
  - Why: since sprint-size-six the lint allows 3 in each lane, so the map misleads.
  - Fix outline: say 0 to 3 in each lane.
  - Also: tools/docs_lint.sh
  - Category: design
  - Added: 2026-11-18

  ### The map omits docs.toggle_reading (sprint-16 sweep quality)

  - Location: docs/codebase-map.md:649, carat/use_cases/actions/docs_handler.rb.
  - Why: the entry names docs.hover and docs.pin only.
  - Fix outline: list docs.toggle_reading.
  - Also: carat/use_cases/actions/docs_handler.rb
  - Category: design
  - Added: 2026-11-18

  ### The code map gives the backlog lane's sprint share as 0 to 2
  - Location: `docs/codebase-map.md:55`, `tools/docs_lint.sh:183`
  - Why: the map's `tools/docs_lint.sh` entry says a `## Sprint` of 0 to 2 items in the backlog lane, while the lint checks `backlog:3` since the 3 + 3 sprint of sprint-17 (`docs/goals.md`), so an agent reading the map plans one backlog item too few.
  - Fix: say 0 to 3 in the backlog lane in the map entry; accepted when the entry matches the lane shares `check_queue` reads.
  - Also: tools/docs_lint.sh, docs/goals.md
  - Category: design
  - Added: 2026-11-18

  ### The code map's explorer flow names open_in_tab (sprint-17 review quality)

  - Where: `docs/codebase-map.md:584` at 522a0e1.
  - Why it matters: the flow says the explorer opens files through `open_file`, `open_in_split`, and `open_in_tab`, but `carat/plugins/explorer/plugin.rb` calls `open_as_tab` and `open_in_tree_window`, so a reader follows a name that is not called.
  - Fix outline: name the requests the plugin calls. Fold into `explorer-tidy` if it touches the map, else a docs tidy.
  - Also: carat/plugins/explorer/plugin.rb
  - Category: design
  - Added: 2026-11-18

  ### The code map says the backlog lane's sprint holds 0 to 2 items

  - Location: docs/codebase-map.md:55, tools/docs_lint.sh:23 (its header, check_lane)
  - Why: sprint-size-six made a sprint 3 features and 3 backlog items, so the map's "0 to 2" for the backlog lane's `## Sprint` is stale and misleads a reader of the lane rules (the planner's note on backlog-throughput).
  - Fix: say 0 to 3 in the map line and confirm `check_lane` in tools/docs_lint.sh enforces the same bound, with a docs-lint case.
  - Also: tools/docs_lint.sh
  - Category: design
  - Added: 2026-11-18

  ### groom description overstates the refusal of a later removal of a merged heading
  - Location: docs/codebase-map.md:48 (tools/run_state.sh:2642)
  - Why: docs currency: the groom description says neither a merged entry's kept nor its merged heading is removed by another line, but groom refuses a merged line only when an earlier line already removes its heading, so a later listed or fixed line naming the same merged heading still passes (quality advisory at 65a5758220b7).
  - Fix: say the merged heading is refused when an earlier line removes it, or refuse any later removal of a merged heading in groom with a tools_test case.
  - Also: tools/run_state.sh
  - Category: design
  - Added: 2026-11-18

  ### Codebase map omits the bracket pair for a folded window
  - Location: docs/codebase-map.md:474
  - Why: the frame_presenter entry says a folded window records no scroll and draws no guides but not that it draws no MatchParen pair, which this change adds.
  - Fix: end the sentence with 'and no bracket pair'.
  - Category: design
  - Added: 2026-11-19

  ### Code map Grep line omits public class methods
  - Location: docs/codebase-map.md:568, the Grep line
  - Why: it lists the public methods but not the class methods no_strings and no_ints (nor utf8_size), so the map is stale
  - Fix: add no_strings, no_ints, and utf8_size to the method list
  - Category: design
  - Added: 2026-11-19

  ### Map drift (sprint-20 sweep quality, codebase-map.md:362)

  - Location: `docs/codebase-map.md:362`
  - Why: map drift: the area 11 Window entry leaves out open_cursor_folds (carat/domain/window.rb:117, added in #225 and called by ArrangeView and RepeatLast), and the Folds entry at line 394 leaves out folded?, which every fold path checks first
  - Fix: add both to their entries
  - Also: carat/domain/window.rb
  - Category: design
  - Added: 2026-11-19

  ### The matcher.rb entry lists score, span_score, key, and index_of, but (sprint-20 sweep quality, codebase-map.md:569)

  - Location: `docs/codebase-map.md:569`
  - Why: the matcher.rb entry lists score, span_score, key, and index_of, but Matcher.lower is now called from grep.rb (lines 140, 142) as part of its surface
  - Fix: list lower in the map entry
  - Category: design
  - Added: 2026-11-19

  ### Map drift (sprint-20 sweep quality, codebase-map.md:306)

  - Location: `docs/codebase-map.md:306`
  - Why: map drift: the LastChange method list omits unmeasure and split, which dispatcher.rb:117 and :103 call
  - Fix: add both to the area 9 line
  - Category: design
  - Added: 2026-11-19

  ### Map drift (sprint-20 sweep quality, codebase-map.md:331)

  - Location: `docs/codebase-map.md:331`
  - Why: map drift: the area 10 Flow says VisualModeHandler runs SwapVisualEnds and ExtendVisual and SelectionHandler runs one use case per operator, but SwapVisualEnds runs from SelectionHandler (selection_handler.rb:113), ExtendVisual from TextObjectHandler, and d, y, c, >, < from OperatorHandler (operator_handler.rb:44-48)
  - Fix: rewrite the Flow sentence and list text_object_handler and operator_handler as callers
  - Category: design
  - Added: 2026-11-19

  ### Map drift (sprint-20 sweep quality, codebase-map.md:336)

  - Location: `docs/codebase-map.md:336`
  - Why: map drift: the Selection method list omits numbered_delete?, line_start, and as, which the visual use cases call
  - Fix: add them to the area 10 line
  - Category: design
  - Added: 2026-11-19

  ### Map drift (sprint-20 sweep quality, codebase-map.md:543)

  - Location: `docs/codebase-map.md:543`
  - Why: map drift: PluginApi::Paths lists normalize, join, dirname, basename, relative, inside? but not absolute (used by VisitTarget and GitSigns) or segments; line 549 PluginHost omits follow_prompt, flush, describe, action_names, reason; line 643 FakeProcesses omits script, which the git tests use
  - Fix: add the missing names to the three entries
  - Category: design
  - Added: 2026-11-19

  ### docs/codebase-map.md:232: method lists of areas 7-11 drift from the code (sprint-22 sweep quality)

  - Location: `docs/codebase-map.md:232`
  - Why: method lists of areas 7-11 drift from the code: Operators omits ascii_recase and indent_width; line 233 says eight OperatorKind names where there are nine with FOLD; Selection (336) omits numbered_delete?, as, line_start; Layout (365) omits window_at, node, node_count, leaf_count, leaf_number, leaf_showing; TabList (372) omits tab_at, tab_count; Window (363) omits open_cursor_folds; Folds (395) omits count, empty?, folded?, first_of, last_of, closed?, open_all, close_all, next_fold_row, open_fold_row; LastChange (307) omits unmeasure, split
  - Fix: bring the lists in line with each file's public methods
  - Category: design
  - Added: 2026-11-20

  ### docs/codebase-map.md:509: says 65 UI groups and then the popup match (sprint-22 sweep quality)

  - Location: `docs/codebase-map.md:509`
  - Why: says 65 UI groups and then the popup match and extra groups, Added, Changed, Removed, LineNrFifth, and MsgDim, but ids 0 to 64 (carat/domain/highlight.rb:18-82) are 65 groups that already include those
  - Fix: say 65 UI groups (ids 0 to 64) ending with the popup groups, Added, Changed, Removed, LineNrFifth, and MsgDim
  - Also: carat/domain/highlight.rb
  - Category: design
  - Added: 2026-11-20

  ### docs/codebase-map.md:645: the FakeProcesses method list leaves out script (carat/doubles/fake_processes.rb:54), which (sprint-22 sweep quality)

  - Location: `docs/codebase-map.md:645`
  - Why: the FakeProcesses method list leaves out script (carat/doubles/fake_processes.rb:54), which tests use to set capture output
  - Fix: add script to the list
  - Also: carat/doubles/fake_processes.rb
  - Category: design
  - Added: 2026-11-20

  ### docs/codebase-map.md:483: area 13 lists Frame's methods but omits the public (sprint-22 sweep quality)

  - Location: `docs/codebase-map.md:483`
  - Why: area 13 lists Frame's methods but omits the public put_digits, put_number, hl_at, width_at, same_cells?, scroll_count, text_rows, index, and digits; area 17 likewise omits DefinitionRequest clear_targets and target_count (line 656) and SymbolRequest name_at (629), and area 15 PluginHost action_names and reason (550)
  - Fix: add them to the lists
  - Category: design
  - Added: 2026-11-20

  ### The area 11 map lines omit the zR and zM names (sprint-24 sweep quality)

  - Location: `docs/codebase-map.md:395`, `:396`, `:397`, `:363`
  - Why: the Folds, ChangeFolds, FoldHandler, and Window lines omit open_all, close_all, next_fold_row, open_fold_row, folded?, zR, zM, fold.open_all, fold.close_all, and open_cursor_folds.
  - Fix: add the names to the four lines.
  - Category: design
  - Added: 2026-11-21

  ### The area 13 flow omits the guides and whitespace marks (sprint-24 sweep quality)

  - Location: `docs/codebase-map.md:471`
  - Why: the Flow sentence leaves out IndentGuides#paint and WhitespaceMarks#paint over each file row.
  - Fix: add both.
  - Category: design
  - Added: 2026-11-21

  ### The map's gates entry omits the findings gate (sprint-24 sweep quality)

  - Location: `docs/codebase-map.md:49`
  - Why: gate_findings runs in static, pre-push, and merge.
  - Fix: add findings to the list.
  - Category: design
  - Added: 2026-11-21

  ### The map's run_state entry is one 10,700-character line (sprint-24 sweep quality)

  - Location: `docs/codebase-map.md:48`
  - Why: it restates the script header, so every area 1 reader pays for it and the 157 KB map outgrows a start.
  - Fix: list the command names and point to the header.
  - Category: design
  - Added: 2026-11-21

  ### The code map and the docs-lint header lag the code at docs/codebase-map.md:126 (sprint-28 sweep quality, notes 15, 25, 44, 45)

  - Location: docs/codebase-map.md:126 (EditorState lacks replace_cmdline, cmdline_position, cmdline_position=), :422 (Replacement lacks too_long?, MAX_BYTES, TOO_LONG), :339 (Selection lacks numbered_delete?), :50 (gates.sh lacks findings), :56; tools/docs_lint.sh:23
  - Why: the map names public methods and gates; the docs-lint header and map say a backlog sprint holds 0 to 2 items while check_queue passes 3.
  - Fix: add the names; say 0 to 3 in each lane.
  - Also: tools/docs_lint.sh
  - Category: design
  - Added: 2026-11-22
  - Merged: ### the EditorState entry omits replace_cmdline and cmdline_position and its at docs/codebase-map.md:126 (sprint-30 sweep quality, note 14)
  - Location: docs/codebase-map.md:126
  - Why: area 4 drift: the EditorState entry omits replace_cmdline and cmdline_position and its writer, the Messages entry omits E16, E444, E477, E490, REPORT, unsaved_buffer, and invalid_argument; carat/domain/editor_state.rb:13 and 16 are unwrapped comment lines
  - Fix: update the entries and rewrap
  - Also: carat/domain/editor_state.rb

  ### the KeyDecoder entry says a CSI modifier is read at docs/codebase-map.md:148 (sprint-30 sweep quality, note 13)

  - Location: docs/codebase-map.md:148
  - Why: area 5 drift: the KeyDecoder entry says a CSI modifier is read only for Ctrl on the page keys, but arrow_key reads Shift and Ctrl on Left and Right; the Key entry omits PASTED, pasted?, and unmodified; the HandleKey entry omits the paste path
  - Fix: update the three entries
  - Category: design
  - Added: 2026-11-23

  ### the Options entry omits slot_size, guide_code, scope_guide_code, and guide_char? at docs/codebase-map.md:102 (sprint-30 sweep quality, note 15)

  - Location: docs/codebase-map.md:102
  - Why: area 3 drift: the Options entry omits slot_size, guide_code, scope_guide_code, and guide_char?
  - Fix: name them in the entry
  - Category: design
  - Added: 2026-11-23

  ### says ProbePath is the one call of FilePort#stat, but at docs/codebase-map.md:449 (sprint-30 sweep quality, note 28)

  - Location: docs/codebase-map.md:449
  - Why: says ProbePath is the one call of FilePort#stat, but carat/use_cases/files/list_tree.rb:69 and carat/use_cases/complete_command_line.rb:213 call @files.stat directly
  - Fix: reword the map line to name ProbePath as the one stat of OpenFile and the plugin file operations, or route the other two through it
  - Also: carat/use_cases/files/list_tree.rb, carat/use_cases/complete_command_line.rb
  - Category: design
  - Added: 2026-11-23

  ### area 13's flow says the presenter paints the buffer at docs/codebase-map.md:485 (sprint-30 sweep quality, note 37)

  - Location: docs/codebase-map.md:485
  - Why: area 13's flow says the presenter paints the buffer tabs row when BufferList#tab_row?, but FramePresenter now asks TabBar#showing? (frame_presenter.rb:232, since #318), and the tab_bar.rb entry at line 494 does not list showing?
  - Fix: name TabBar#showing? in the flow and add showing? to the tab_bar.rb entry
  - Category: design
  - Added: 2026-11-23

  ### the header (and docs/codebase-map.md:56) says a sprint holds 0 at tools/docs_lint.sh:23 (sprint-30 sweep quality, note 54)

  - Location: tools/docs_lint.sh:23
  - Why: doc drift: the header (and docs/codebase-map.md:56) says a sprint holds 0 to 2 items in the backlog lane, but check_queue (tools/docs_lint.sh:235) allows 3 in each lane, the 3 + 3 decision
  - Fix: say 0 to 3 in each lane in both places
  - Also: tools/docs_lint.sh
  - Category: design
  - Added: 2026-11-23

  ### the MemoryFiles line omits its public directory? and unwritable at docs/codebase-map.md:708 (sprint-30 sweep quality, note 68)

  - Location: docs/codebase-map.md:708
  - Why: the MemoryFiles line omits its public directory? and unwritable, and the FakeProcesses line (664) omits script
  - Fix: list them
  - Category: design
  - Added: 2026-11-23

  ### the AnsiTerminal line says the environment reads but HOME at docs/codebase-map.md:636 (sprint-30 sweep quality, note 76)

  - Location: docs/codebase-map.md:636
  - Why: the AnsiTerminal line says the environment reads but HOME of DiskFiles#home are its own, but ProcessRunner#program_path now reads PATH
  - Fix: name PATH in ProcessRunner beside HOME
  - Category: design
  - Added: 2026-11-23

  ### the Options entry omits the public guide_code, scope_guide_code, guide_char?, and at docs/codebase-map.md:103 (sprint-32 sweep quality, note 18)
  - Location: docs/codebase-map.md:103
  - Why: the Options entry omits the public guide_code, scope_guide_code, guide_char?, and slot_size, and the InputController entry (codebase-map.md:150) omits ShowDefinition at the idle tick
  - Fix: add them to the two entries
  - Category: quality

  ### map drift: the Buffer entry omits its public tabless?, display_name at docs/codebase-map.md:265 (sprint-32 sweep quality, note 30)
  - Location: docs/codebase-map.md:265
  - Why: map drift: the Buffer entry omits its public tabless?, display_name, path_text, byte_count, signs?, and layer_at, which other layers call
  - Fix: add them to the entry
  - Category: quality

  ### map drift: the BufferRequest entry lists targets without :tab and at docs/codebase-map.md:392 (sprint-32 sweep quality, note 31)
  - Location: docs/codebase-map.md:392
  - Why: map drift: the BufferRequest entry lists targets without :tab and :alternate, which buffer_request.rb and SwitchBuffer handle (SwitchBuffer, line 394, also omits the alternate buffer and E23), and the Delivered changes buffer-list row (line 771) still lists the alternate buffer as left
  - Fix: add both targets and E23, and drop the alternate buffer from the left items
  - Category: quality

  ### map drift: public methods other areas call are missing from at docs/codebase-map.md:367 (sprint-32 sweep quality, note 32)
  - Location: docs/codebase-map.md:367
  - Why: map drift: public methods other areas call are missing from their entries: Window#open_cursor_folds, BufferList#drop_slot_folds, Folds#open_all, close_all, next_fold_row, open_fold_row, Layout#leaf_showing, sidebar?, leaf_number
  - Fix: name them in the Window, BufferList, Folds, and Layout entries
  - Category: quality

  ### map drift: area 15 gives PluginApi VERSION 2.16, the code at docs/codebase-map.md:562 (sprint-32 sweep quality, note 63)
  - Location: docs/codebase-map.md:562
  - Why: map drift: area 15 gives PluginApi VERSION 2.16, the code (carat/plugin_api.rb:12) and docs/plugins.md say 2.17, and the Paths list omits absolute (used by VisitTarget, named in area 17) and segments
  - Fix: write 2.17 and add absolute and segments to the Paths list
  - Category: quality

  ### duplication in the map: the Finder::Grep entry restates SafeText's whole at docs/codebase-map.md:588 (sprint-32 sweep quality, note 83)
  - Location: docs/codebase-map.md:588
  - Why: duplication in the map: the Finder::Grep entry restates SafeText's whole sanitizing rule, which the next entry (589) states again, so the two drift apart on the next change
  - Fix: say Grep shows its rows through SafeText.of and keep the rule in the SafeText entry alone
  - Category: quality

  ### map drift: the EditorHarness method list omits redraw, state, buffer at docs/codebase-map.md:712 (sprint-32 sweep quality, note 85)
  - Location: docs/codebase-map.md:712
  - Why: map drift: the EditorHarness method list omits redraw, state, buffer, plugins, quit?, window_index, windows, buffer_paths, and message_row, which tests call, so the area no longer says what the harness offers
  - Fix: list every public method, or say and the rest as the Host entry does
  - Category: quality

## Task 2: The language gateway's backlog is triaged against the gateway on main and its live entries fixed

- Source: docs/backlog/carat/adapters/json_rpc_language_gateway.rb.md (63 entries); docs/queue-backlog.md Pool item 10, `lsp-gateway-split` (its sweep 45 and 70 to 73, whose entries are in this file; the line narrowed to 44)
- Heading: ## Completion text edits ignore their range; ## An incomplete completion answer is never asked again; ## The typed part before the cursor is computed twice; ## Completion-request style and docs advisories; ## The completion resolve timeout restarts with every pick; ## The gateway repeats the markdown size limit as a literal; ## Completion resolve state outlives a switch of completion language; ## A server crash during a resolve has no test; ## Plaintext hover text is read as markdown; ## The hover poll keeps a return that never fires; ## The signature gateway's forget and activeSignature paths are untested; ## K shows an older request's hover answer at the new anchor; ## A signature parameter label is marked inside the method name; ## The gateway times out requests two ways; ## A restarted server is never asked again for the same text's symbols; ## The progress segment bounds its percent twice and follows any server; ## Definition target paths keep decoded control bytes; ## File URI decoding is hand-rolled inside the language gateway; ## The definition ask copies the hover ask in the gateway; ## The definition answer loop stops before LIMIT targets are kept; ## The completion send slices the cursor-prefix line twice; ## cancel_request's comment names the running server; ## The language gateway is one 1373-line class; ### The language gateway's copies and relative URIs; ### The language gateway is one class of 1,373 lines (architecture-review M1); ### carat/adapters/json_rpc_language_gateway.rb:469 receive reads the same fields in many branches; ### carat/adapters/json_rpc_language_gateway.rb:1065 signed reads each bound twice; ### A crash then :LspStart never asks the new server for the outline; ### send_symbols decides the winbar apart from ArrangeView; ### markdown_of reads the value field twice; ### The language gateway holds a URI codec, UTF-16 walkers, and missing requires; ### The gateway repeats its request send, cancel, and start paths; ### Incremental sync misses a reload that only changes the line ending; ### UTF-16 counts by lead byte desynchronize incremental sync on invalid UTF-8; ### send_change repeats remember and the didChange envelope per sync kind; ### The incremental-sync text diff lives in the 1438-line gateway; ### The gateway repeats the UTF-8 continuation-byte test; ### The gateway's six cancel wrappers share one body; ### The gateway holds three UTF-16 walks and a URI codec (sprint-14 sweep quality); ### path_of validates UTF-8 by hand (sprint-16 sweep quality); ### The language gateway repeats send, cancel, receive, and start bodies (sprint-16 sweep quality); ### UTF-16 conversions live in three places (sprint-16 sweep quality); ### Untrusted text is cut at a byte limit without a character boundary (sprint-16 sweep quality); ### The language server gateway holds every request kind in one class (sprint-18 sweep quality); ### Duplication (sprint-20 sweep quality, json_rpc_language_gateway.rb:1116); ### Public method used only inside the class (sprint-20 sweep quality, json_rpc_language_gateway.rb:281); ### The language gateway's root check does not resolve symlinks; ### Requests for a buffer outside the working directory are sent though it was never opened; ### carat/adapters/json_rpc_language_gateway.rb:1320: sync resets @root on every call, so FilePort#cwd is (sprint-22 sweep quality); ### carat/adapters/json_rpc_language_gateway.rb:228: the waiting? comment lists completion, documentation, hover, signature, and (sprint-22 sweep quality); ### carat/adapters/json_rpc_language_gateway.rb:270: stop queues shutdown and exit, then ProcessRunner#stop sends TERM (sprint-22 sweep quality); ### Removal of the byte basename heading dropped the gateway File.basename calls; ### one adapter of 1539 lines and about 110 methods at carat/adapters/json_rpc_language_gateway.rb:1 (sprint-26 sweep quality, note 34); ### Two blank lines in a row after the completion item method at carat/adapters/json_rpc_language_gateway.rb:1175 (sprint-27 review quality, note 7); ### utf16_offset repeats VisitTarget#column_of at carat/adapters/json_rpc_language_gateway.rb:1132 (sprint-28 sweep quality, note 35); ### The gateway holds a URI codec and a line diff at carat/adapters/json_rpc_language_gateway.rb:817 (sprint-28 sweep quality, note 36); ### uri_of joins a relative buffer path to cwd without at carat/adapters/json_rpc_language_gateway.rb:1488 (sprint-30 sweep quality, note 62); ### the waiting? comment lists completion, docs, hover, signature, and at carat/adapters/json_rpc_language_gateway.rb:226 (sprint-30 sweep quality, note 65); ### path_of decodes percent-escaped UTF-8 by hand (lead size, continuation, overlong at carat/adapters/json_rpc_language_gateway.rb:838 (sprint-32 sweep quality, note 45); ### duplication: send_definition and send_hover (881) are the same 23 lines at carat/adapters/json_rpc_language_gateway.rb:733 (sprint-32 sweep quality, note 70); ### a 1536-line adapter with 13 collaborators serving the lifecycle, sync at carat/adapters/json_rpc_language_gateway.rb:142 (sprint-32 sweep quality, note 71); ### naming: the completion canceller is the bare cancel beside cancel_hover at carat/adapters/json_rpc_language_gateway.rb:636 (sprint-32 sweep quality, note 72); ### record internals written from outside: resolve and resolved (723-724) assign at carat/adapters/json_rpc_language_gateway.rb:700 (sprint-32 sweep quality, note 73)
- Where: carat/adapters/json_rpc_language_gateway.rb:1 to :1536 (1,536 lines at 522f852, 1,373 when the first size entry was written), :93 (the class), :142 (initialize, 13 collaborators), :210 (start), :226 to :230 (the waiting? comment and waiting?), :240 (restart), :256 (stop), :374 (root_line), :393 (trusted?), :492 (receive), :585 (forget_completion), :600 (complete), :636 (cancel, the completion canceller), :681 (resolve), :707 (cancel_resolve), :717 (resolved), :733 (send_definition), :773 (defined), :793 (add_target), :817 (path_of), :858 (escaped), :869 (hex_value), :881 (send_hover), :917 (hovered), :928 (hover_text), :949 (markdown_of), :967 (send_symbols), :1008 (send_signature), :1050 (cancel_request), :1077 (signed), :1123 (index_in), :1216 (progress), :1297 (bounded), :1312 (sync), :1360 (inside_root?), :1392 (send_change), :1426 (ranged_change), :1472 (continuation?), :1487 (uri_of), :1513 to :1530 (request, notify, deliver); the entries cite :142 to :1488 as of their writing; the security sprint (docs/sprints/sprint.20261203T220600Z.md) task 5 changes path_of (:817) first, for the same decoded control bytes as the entry "## Definition target paths keep decoded control bytes"; carat/use_cases/definitions/visit_target.rb (column_of, the UTF-16 walk the gateway repeats); carat/drivers/process_runner.rb (stop's TERM, left out of this sweep, read only); test/adapters_language_gateway.rb, test/adapters_definitions.rb, test/adapters_hover.rb, test/adapters_signature.rb, test/editor_lsp.rb (the rows)
- Accepted when: each of the 63 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; the decoded-control-bytes entry closed citing the security sprint's row when that sprint fixed it, else fixed here; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a row of test/adapters_language_gateway.rb or the other gateway tests (make test-one T=test/NAME.rb) that fails before its fix, the security entries first (completion resolve state outliving a switch of completion language, decoded control bytes in definition target paths, the root check not resolving symlinks); the structure entries recorded by many sweeps (the one class of 1,536 lines, the URI codec, the three UTF-16 walks, the repeated send, cancel, receive, and start bodies, the six cancel wrappers) grouped into one heading per defect, each fixed once, the others closed as its duplicates, an extraction held by the gateway rows unchanged; `make check-stage S=test-run` and `make bench-budget` pass
- Entry: the backlog entries, whole, from docs/backlog/carat/adapters/json_rpc_language_gateway.rb.md (63):
  ## Completion text edits ignore their range

  - Where: `candidate_of` in `carat/adapters/json_rpc_language_gateway.rb` (line 519 at 376d264), which takes `textEdit.newText` and drops the edit's range, while the menu replaces only the word from `FuzzyMatch.word_start`. Quality advisory in `completion-request`; the design leaves range edits out of scope.
  - Why it matters: an edit whose range starts before the word, such as ruby-lsp's `@ivar` or `Foo::Bar` constant edits, inserts `@@foo` or `Foo::Foo::Bar`.
  - Fix outline: use `newText` only when the edit's range starts at the word's start column (else `insertText`, else the label) now; later carry the range in `CompletionItem` and apply it through the `Buffer` primitives, with gateway and editor rows for both edits.
  - Category: ide
  - Added: 2026-11-07

  ## An incomplete completion answer is never asked again

  - Where: `completed` in `carat/adapters/json_rpc_language_gateway.rb` (line 492 at 376d264), which ignores `isIncomplete` and keeps the first `CompletionList::LIMIT` items, and `answer_for?`, which serves that list to every longer word at the same start. Quality advisory in `completion-request`; the design's non-goal.
  - Why it matters: a match outside the first 200 items of an incomplete answer is never offered, however much more of the word is typed.
  - Fix outline: record `isIncomplete` in `Domain::CompletionRequest` and ask again when the typed part grows past an incomplete answer, with a gateway row.
  - Category: ide
  - Added: 2026-11-07

  ## The typed part before the cursor is computed twice

  - Where: `carat/adapters/json_rpc_language_gateway.rb` (line 463 at 376d264) repeats `ShowCompletion`'s slice, `word_start`, `byteslice`, and `col - length` (`carat/use_cases/completion/show_completion.rb`, lines 74 to 77), and `carat/use_cases/completion/complete_word.rb` line 47 at 8d8832f is a third copy. Quality advisory in `completion-request` and `word-completion`.
  - Why it matters: a change to how the word is found must be made in all three places or the request and the menu disagree on the word.
  - Fix outline: one domain helper (for example in `FuzzyMatch`) answering the typed part and its start column before a column, used by both, with a table row.
  - Also: carat/use_cases/completion/show_completion.rb, carat/use_cases/completion/complete_word.rb
  - Category: ide
  - Added: 2026-11-07

  ## Completion-request style and docs advisories

  - Where: the `result.is_a?(Hash)` guards of `initialized` in `carat/adapters/json_rpc_language_gateway.rb` (lines 417 and 423 at 376d264); the comment of `complete` in the same file (line 441) and the class comment of `carat/doubles/fixed_completions.rb` (line 10), each with a line past the file's wrap; `until_sent` in `test/adapters_server_completions.rb` (line 263), which returns at once because the first request is already sent; the `LanguageServicePort` row of `docs/architecture.md` (line 204), which omits `start`. Quality advisories in `completion-request`.
  - Why it matters: `receive` now crashes the server unless the result is a Hash, so the guards are dead and mislead; the long lines break the files' wrap; the test's wait is a no-op and the `10.times` fallback does the waiting; the architecture row disagrees with the port and the map.
  - Fix outline: read `result["serverInfo"]` and `result["capabilities"]` directly; rewrap both comment paragraphs; wait until `count_of` reaches 2 with a bounded helper and drop the no-op call; add `start(state)` to the row.
  - Also: carat/doubles/fixed_completions.rb, test/adapters_server_completions.rb, docs/architecture.md
  - Category: ide
  - Added: 2026-11-07

  ## The completion resolve timeout restarts with every pick

  - Where: `carat/adapters/json_rpc_language_gateway.rb` line 562 at 925d759 (558 at d46ecff), which measures the resolve timeout from `docs.due`, which a new pick resets. Quality advisory in `completion-docs`, raised again at d46ecff. At c1b3a12 the cursor's screen row is recomputed at seven sites (periodic note at `carat/use_cases/completion/show_completion.rb` line 167), the hover and signature floats included.
  - Why it matters: every new pick during the flight moves `docs.due` forward, so a server that never answers is not cancelled while the selection keeps moving.
  - Fix outline: keep the send time (or a deadline) of the request in flight and time it out from that, with a case in `test/adapters_server_completions.rb` that keeps moving the selection. Queued in `completion-docs-tidy`.
  - Also: carat/use_cases/completion/show_completion.rb, test/adapters_server_completions.rb
  - Category: ide
  - Added: 2026-11-07

  ## The gateway repeats the markdown size limit as a literal

  - Where: `DOCUMENT_LIMIT` in `carat/adapters/json_rpc_language_gateway.rb` line 60 at 925d759 repeats `MarkdownText::RAW_LIMIT` (16_384). Quality advisory in `completion-docs`.
  - Why it matters: two literals for one bound drift apart when one is changed.
  - Fix outline: use `Domain::MarkdownText::RAW_LIMIT` in the gateway, or say in a comment why the two differ. Queued in `completion-docs-tidy`.
  - Category: ide
  - Added: 2026-11-07

  ## Completion resolve state outlives a switch of completion language

  - Where: `complete` in `carat/adapters/json_rpc_language_gateway.rb` line 498 at d46ecff, which sets `ask.language` to the new request's server but leaves `@items` and `docs` alone, and `resolve`, `cancel_resolve`, and the answer match (lines 552 to 558), which read `@completion.language`. Low (3) finding of the security review of `completion-docs`, and a quality advisory there.
  - Why it matters: after a completion request for a file of another type, a pending pick can send server A's raw completion item to server B as `completionItem/resolve`, the `$/cancelRequest` for A's request id reaches B, and A's real answer is dropped; a minor cross-server leak between servers that can already read the workspace, plus a misrouted cancel.
  - Fix outline: record the answer's language in `CompletionDocs` in `completed` and use it for `resolve`, `cancel_resolve`, and the answer match, or call `cancel_resolve` then clear `docs` and `@items` in `complete` before `ask.language` changes; add a case in `test/adapters_server_completions.rb` that completes in two file types with a resolve in flight. Queued in `completion-docs-tidy`.
  - Also: test/adapters_server_completions.rb
  - Category: security
  - Added: 2026-11-07

  ## A server crash during a resolve has no test

  - Where: `forget_completion` in `carat/adapters/json_rpc_language_gateway.rb` line 455 at d46ecff, which now resets `docs.sent_id` and drops the language from `@resolvers`. Quality advisory in `completion-docs`.
  - Why it matters: the crash path of the resolve flow can regress, leaving `waiting?` true or sending a resolve to a restarted server, without a test failing.
  - Fix outline: in `test/adapters_server_completions.rb`, crash the server while a resolve is in flight and assert `waiting?` is false and no resolve is sent after. Queued in `completion-docs-tidy`.
  - Also: test/adapters_server_completions.rb
  - Category: ide
  - Added: 2026-11-07

  ## Plaintext hover text is read as markdown

  - Where: the MarkupContent reader in `carat/adapters/json_rpc_language_gateway.rb` line 706 at 78078ad. Quality advisory in `quick-docs`.
  - Why it matters: a MarkupContent of kind `plaintext` is passed to `MarkdownText` as markdown, so underscores, asterisks, and backslashes in plain hover text (identifiers such as `snake_case_name`) are taken as markup; the client advertises `plaintext`, so a server may answer with it.
  - Fix outline: wrap a `plaintext` value in a fence before `MarkdownText` reads it, with a row in the hover contents table.
  - Category: ide
  - Added: 2026-11-07

  ## The hover poll keeps a return that never fires

  - Where: `return if ask.sent == ask.want` in `carat/adapters/json_rpc_language_gateway.rb` line 646 at 41297d6. Quality advisory in `quick-docs`.
  - Why it matters: after the in-flight block the equal case has already returned, so the line is dead and suggests a path the poll does not have.
  - Fix outline: drop the line, with the hover rows of `test/adapters_hover.rb` unchanged.
  - Also: test/adapters_hover.rb
  - Category: ide
  - Added: 2026-11-07

  ## The signature gateway's forget and activeSignature paths are untested

  - Where: `forget_server` (the signature ask, `forget_signature` before periodic-blockers-a; line 526 at d73f03f) in `carat/adapters/json_rpc_language_gateway.rb` (dropping the language and the request in flight on a crash, `:LspStop`, or `:LspRestart`) and the in-range `activeSignature` choice at line 818, at c59a43d. Quality advisory in `parameter-info`.
  - Why it matters: a server crash with a signature request in flight, or a server that names a later signature as active, takes a path no test runs, so a stale request or the wrong signature could ship unnoticed.
  - Fix outline: add rows to `test/adapters_signature.rb` for a server crashing while a signature request is in flight and for an answer with `activeSignature` 1 of two signatures.
  - Also: test/adapters_signature.rb
  - Category: ide
  - Added: 2026-11-07

  ## K shows an older request's hover answer at the new anchor

  - Where: `hovered` in `carat/adapters/json_rpc_language_gateway.rb` line 674 at b0dd342; `test/adapters_hover.rb` covers only an answer arriving after the cancel. Periodic quality, blocking. Queued in `hover-tidy`.
  - Why it matters: K at one position, a cursor move, and K again while the first request is in flight: the first answer drained in the next poll before the cancel is marked arrived, so `ShowHover` shows the old position's documentation at the new anchor and keeps it when the new request times out.
  - Fix outline: drop an answer whose request is not the one last asked, as the completion path does for its serial, with a hover row queuing the first answer after the second K and before its idle tick.
  - Also: test/adapters_hover.rb
  - Category: ide
  - Added: 2026-11-07

  ## A signature parameter label is marked inside the method name

  - Where: `carat/adapters/json_rpc_language_gateway.rb` line 835 at c1b3a12, the string-label branch of the signature marking (periodic quality blocking). Queued in `signature-tidy`.
  - Why it matters: ruby-lsp sends string labels, and a parameter whose name occurs in the method name is highlighted inside the name (each(e) marks the e of each), so parameter info points at the wrong text.
  - Fix outline: search for the label only after the signature's opening parenthesis and after the previous parameter's match, with no mark when absent, and a `test/adapters_signature.rb` row for each(e).
  - Also: test/adapters_signature.rb
  - Category: ide
  - Added: 2026-11-09

  ## The gateway times out requests two ways

  - Where: `carat/adapters/json_rpc_language_gateway.rb` lines 523 and 604 (completion and resolve cancel at due plus a limit) against 662 and 768 (hover and signature keep a deadline), at 38628bb (periodic quality). Queued in `lsp-client-tidy`.
  - Why it matters: the 1,127-line class grows a send, cancel, and answer path per request kind, and the next kind (`breadcrumbs`, `definitions`) adds a third copy.
  - Fix outline: one deadline per request record set when sent, and one shared send, cancel, and timeout path.
  - Category: ide
  - Added: 2026-11-09

  ## A restarted server is never asked again for the same text's symbols

  - Where: `forget_server` (the symbol ask, `forget_symbols` before periodic-blockers-a; line 526 at d73f03f) in `carat/adapters/json_rpc_language_gateway.rb`; quality advisory of `breadcrumbs`.
  - Why it matters: it clears the request in flight but keeps `asked_buffer` and `asked_changes`, so after a crash and restart the winbar shows no symbols until an edit or a buffer switch.
  - Fix outline: reset the asked text (`asked_changes = -1`) in `forget_server`, with an `editor_breadcrumbs` row for a restart.
  - Category: ide
  - Added: 2026-11-09

  ## The progress segment bounds its percent twice and follows any server

  - Where: `carat/adapters/json_rpc_language_gateway.rb` lines 1037 to 1045 (`set_progress`), against `show` at line 398, and `carat/domain/status_slots.rb` line 63, at 31919d9. Quality advisories of `feedback`; periodic quality at 31919d9. Queue item `messages-tidy`.
  - Why it matters: the percent is bounded in three places; and any running server's `$/progress` overwrites the title and label, while `show` follows only the current buffer's server, so a second server's report can relabel the current one's indexing, or be wiped in the same poll and restart the bar's step.
  - Fix outline: `server.percent = given if given >= 0` and one clamp; call `set_progress` only for the server `show` follows, or keep the progress per server, with an `editor_messages` row for two servers reporting at once.
  - Also: carat/domain/status_slots.rb
  - Category: ide
  - Added: 2026-11-09

  ## Definition target paths keep decoded control bytes

  - Where: `carat/adapters/json_rpc_language_gateway.rb` line 789 at fafe59c, `path_of`, which refuses a raw or escaped NUL but keeps a decoded `%0A` or `%1B`. Security Low (5) and quality advisory in `definitions`. Owned by queue item 13, `bidi-controls`. Raised again at bff9a02 (#96): decoded C0 and C1 bytes, periodic security Low (4) at `carat/adapters/json_rpc_language_gateway.rb:789`; queue item `bidi-controls`.
  - Why it matters: a hostile language server can put a newline or ESC into a target path, which reaches the read-only and E484 message text (split into extra message lines by `TextLines.split`), the buffer path shown in the tab label and the status line (an outside target now opens as a read-only file buffer since `gd-ghost-tab`), the float title, and a pick-list buffer line that then holds a newline, breaking the one-line invariant. `Frame#put_from` replaces every control with U+FFFD, so no escape sequence reaches the terminal.
  - Fix outline: in `path_of`, return "" when a decoded byte is below 0x20 or is 0x7F, as a NUL is refused (or pass the path through `Domain::ControlText.strip` before it is stored), with rows in the escapes test of `test/adapters_definitions.rb` for a URI holding `%0A` and `%1B`.
  - Also: test/adapters_definitions.rb
  - Category: security
  - Added: 2026-11-10

  ## File URI decoding is hand-rolled inside the language gateway

  - Where: `carat/adapters/json_rpc_language_gateway.rb` lines 789 to 850 at fafe59c, `path_of`, `escaped`, and `hex_value`, far from `uri_of`; `test/adapters_definitions.rb` line 338 covers only `%2E` and `%00`. Quality advisories in `definitions`.
  - Why it matters: about twenty lines validate UTF-8 by hand (lead size, continuation bytes, overlongs, surrogates, range, `pack("U")`) in an adapter of over 1200 lines, and that multibyte branch has no test, so a regression in it would pass the suite.
  - Fix outline: move the decoding into a domain value (a `FileUri` with `path_of` beside the encoding of `uri_of`) tested in a domain test; decode each escape to its byte and refuse unless `out.valid_encoding?`, as `OpenFile` already relies on; add rows for a `%C3%A9` path that opens and an overlong `%C0%AE` and a surrogate `%ED%A0%80` that are skipped.
  - Also: test/adapters_definitions.rb
  - Category: ide
  - Added: 2026-11-10

  ## The definition ask copies the hover ask in the gateway

  - Where: `send_definition` (line 690) and `send_hover` (line 837) in `carat/adapters/json_rpc_language_gateway.rb` at d73f03f, which still differ only by their record, its offer predicate, and the method name; `Domain::DefinitionRequest` repeats `HoverRequest`'s anchor, serial, deadline, and languages fields. The cancel, forget, position-params, and running-server steps are shared since `periodic-blockers-a`. Quality advisories in `definitions` and `periodic-blockers-a`.
  - Why it matters: a fix to the replace-or-overdue check or the field writes of one send (such as the stale-answer defect queued in `hover-tidy`) has to be made in both. One private helper over both records is not possible as they stand: Spinel types a parameter once for the whole program (`docs/spinel-notes.md`, Signatures and inference), so a record parameter taking both would be `untyped` and widen every call on it.
  - Fix outline: a shared anchored-ask record in the domain that `HoverRequest` and `DefinitionRequest` both hold, so one private send in the gateway takes that record and the method name, with the hover and definition request rows unchanged.
  - Also: docs/spinel-notes.md
  - Category: ide
  - Added: 2026-11-10

  ## The definition answer loop stops before LIMIT targets are kept

  - Where: `carat/adapters/json_rpc_language_gateway.rb` line 753 at fafe59c, `defined`, which reads only the first `DefinitionRequest::LIMIT` entries of an answer even when some were skipped as non-file, while `DefinitionRequest#add_target` caps the kept targets again. Quality advisory in `definitions`.
  - Why it matters: an answer whose first entries are not files drops file targets that follow, and the cap is held in two places.
  - Fix outline: scan a bounded number of entries larger than `LIMIT` (or until `LIMIT` are kept) and keep the one cap in `add_target`, with a row whose first entries are non-file.
  - Category: ide
  - Added: 2026-11-10

  ## The completion send slices the cursor-prefix line twice

  - Where: `complete` in `carat/adapters/json_rpc_language_gateway.rb` line 583 at 75fa4fd, which already holds the line up to the cursor, while `position_params` slices the line again. Quality advisory in `periodic-blockers-a`. Raised again at ce6abdb (lines 576 and 1024; periodic quality), queue item `lsp-client-tidy`.
  - Why it matters: one more string is allocated per completion send, on the typing path.
  - Fix outline: let `position_params` take the prefix line (or the column computed from it) when the caller has it, or accept the one string and drop this entry.
  - Category: ide
  - Added: 2026-11-10

  ## cancel_request's comment names the running server

  - Where: the comment of `cancel_request` in `carat/adapters/json_rpc_language_gateway.rb` line 1003 at 75fa4fd, which says the running server though the method looks up `server_for`, now beside `running_server`. Quality advisory in `periodic-blockers-a`. Raised again at ce6abdb (periodic quality), queue item `lsp-client-tidy`.
  - Why it matters: the comment points the reader at `running_server`, the other lookup, so a later change could pick the wrong one.
  - Fix outline: say the language's server in the comment.
  - Raised again as "cancel_request's comment names the running server but asks any": Where: `carat/adapters/json_rpc_language_gateway.rb:1006`. Why it matters: the comment and the lookup (`server_for` beside `running_server`) disagree. Fix outline: call `running_server` or reword the comment. Queue item `lsp-client-tidy`.
  - Category: ide
  - Added: 2026-11-10

  ## The language gateway is one 1373-line class

  - Where: `carat/adapters/json_rpc_language_gateway.rb:1`. Periodic quality.
  - Why it matters: 80 methods and every request kind in one class, which every new request grows.
  - Fix outline: one sender and reader per request kind over a small shared collaborator built in `EditorAssembly`. Queue item `lsp-client-tidy`.
  - Category: ide
  - Added: 2026-11-10

  ### The language gateway's copies and relative URIs

  - Location: carat/adapters/json_rpc_language_gateway.rb:267, :837, :232, :1328 (sprint-4 sweep, quality).
  - Why: listed is public for two private callers; send_hover and the cancels copy send_definition; restart copies start's tail; uri_of keeps ./ segments, so one file syncs under two URIs.
  - Fix: make listed private; one sender and canceller if Spinel types them; one launch helper; build the URI from PluginApi::Paths.absolute with a test.
  - Category: ide
  - Added: 2026-11-14

  ### The language gateway is one class of 1,373 lines (architecture-review M1)

  Location: `carat/adapters/json_rpc_language_gateway.rb`. Why: lifecycle, document sync, diagnostics, progress, and five request kinds share one class, so every language feature edits it, and `docs/architecture.md` section 9.3 expects the plugin gateway to reuse framing and process handling that are woven into the language protocol. Fix outline: extract a JSON-RPC session (ids, pending requests, cancellation, framing over `ProcessPort`) and one small class per request kind, before `plugin-protocol` (roadmap item 13).
  - Also: docs/architecture.md
  - Category: ide
  - Added: 2026-11-15

  ### carat/adapters/json_rpc_language_gateway.rb:469 receive reads the same fields in many branches

  - Quality advisory, duplication: receive reads Json.field(value, "id") in seven branches of its elsif chain and Json.field(value, "result") in six.
  - Fix: read id = Json.field(value, "id") once after name and compare each branch against it.
  - Category: ide
  - Added: 2026-11-15

  ### carat/adapters/json_rpc_language_gateway.rb:1065 signed reads each bound twice

  - Quality advisory, duplication: signed reads Json.element(part, 0) and Json.element(part, 1) twice each.
  - Fix: read the two bounds into locals once and test is_a?(Integer) on them.
  - Category: ide
  - Added: 2026-11-15

  ### A crash then :LspStart never asks the new server for the outline

  - Location: carat/adapters/json_rpc_language_gateway.rb:537 (`forget_server`, called from the crash at :451 and from stop; start at :188). Sprint-6 review, quality. Queue item `gateway-split-a`.
  - Why: `forget_server` clears the symbol request's sent id but keeps the text last asked (`SymbolRequest#asked?`), so after a crash with a symbol request in flight the new server is never asked for the unchanged text and the outline stays stale; winbar-outline fixed only the restart path.
  - Fix outline: forget the symbol request in `forget_server` when its language matches, drop the separate forget from restart, and add a `test/editor_breadcrumbs.rb` case for a crash then `:LspStart`.
  - Also: test/editor_breadcrumbs.rb
  - Category: ide
  - Added: 2026-11-15

  ### send_symbols decides the winbar apart from ArrangeView

  - Location: carat/adapters/json_rpc_language_gateway.rb:931 (`send_symbols` reads `TabPage#winbar?`). Sprint-6 review, quality. Queue item `gateway-split-a`.
  - Why: `ArrangeView#reserve_winbars` is the one place that decides (`Window#winbar`), so symbols are asked for a one-row layout window or a scratch buffer that shows no winbar.
  - Fix outline: return unless the layout window's winbar flag is set.
  - Category: ide
  - Added: 2026-11-15

  ### markdown_of reads the value field twice

  - Location: carat/adapters/json_rpc_language_gateway.rb:910 and :911. Sprint-6 review, quality advisory. Queue item `gateway-split-a`.
  - Why: duplication: `Json.field(part, "value")` is read twice.
  - Fix outline: read it once into a local, then check its class and convert it.
  - Category: ide
  - Added: 2026-11-15

  ### The language gateway holds a URI codec, UTF-16 walkers, and missing requires

  - Location: carat/adapters/json_rpc_language_gateway.rb:774 and :1328 (URI codec), :1089 and :1135 with carat/use_cases/definitions/visit_target.rb:204 (three UTF-16 walkers), :1 and carat/drivers/process_runner.rb:1 and carat/use_cases/plugins/plugin_registry.rb:1 (names constants they do not require) (sprint-8 sweep, quality); queued in `gateway-split-a`.
  - Why: the 1,374-line gateway keeps conversions no protocol state needs, three copies of one walk, and compiles alone only through carat.rb's order.
  - Fix: Domain modules for the file URI and UTF-16 with table tests, the gateway and VisitTarget calling them; add the require_relative lines.
  - Also: carat/use_cases/definitions/visit_target.rb, carat/drivers/process_runner.rb, carat/use_cases/plugins/plugin_registry.rb, carat.rb
  - Category: ide
  - Added: 2026-11-16

  ### The gateway repeats its request send, cancel, and start paths

  - Location: carat/adapters/json_rpc_language_gateway.rb:691 and :838 (send_definition and send_hover alike), :594, :665, :719, :865, :945, :998 (six cancels), :222 (restart repeats start), :268 (listed public), :208 (waiting? comment) (sprint-8 sweep, quality); queued in `gateway-split-b`.
  - Why: 22 duplicated lines, six copies of one cancel, a repeated start tail, and public surface only the class calls.
  - Fix: one cursor-request send and cancel path, one private start tail, listed below private, the comment completed.
  - Category: ide
  - Added: 2026-11-16

  ### Incremental sync misses a reload that only changes the line ending
  - Location: carat/adapters/json_rpc_language_gateway.rb:1356
  - Why: an :e! reload that only changes the line ending (OpenFile sets line_ending, open_file.rb:60) leaves the stored lines equal, so under sync kind 2 nothing is sent and the server keeps the old terminators, mixed after later ranged edits (positions stay right).
  - Fix: store the line ending sent beside the remembered texts and replace the whole document when it changed.
  - Category: ide
  - Added: 2026-11-17

  ### UTF-16 counts by lead byte desynchronize incremental sync on invalid UTF-8
  - Location: carat/adapters/json_rpc_language_gateway.rb:1146 (utf16_length), :1100 (utf16_offset), :1385 (ranged_change); carat/use_cases/definitions/visit_target.rb:204
  - Why: a stray 0x80-0xBF byte counts 0 units and a lone 0xF0-0xFF byte 2, while Carat::Json sends each illegal byte as one U+FFFD (1 unit), so in a file that is not valid UTF-8 each ranged didChange after such a byte corrupts the server's copy of the line. Queued in lsp-sync-fixes.
  - Fix: one domain helper walking Utf8.size_at and code_at, 2 units only above 0xFFFF, used by the gateway and VisitTarget, with a replayed sync row over a line holding 0xB0 and 0xFC.
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: ide
  - Added: 2026-11-17

  ### send_change repeats remember and the didChange envelope per sync kind
  - Location: carat/adapters/json_rpc_language_gateway.rb:1335
  - Why: kinds 1 and 2 repeat remember and the notify, and the kinds are bare literals. Queued in lsp-sync-fixes.
  - Fix: compute the content change by a named kind, then remember and notify once.
  - Category: ide
  - Added: 2026-11-17

  ### The incremental-sync text diff lives in the 1438-line gateway

  - Location: carat/adapters/json_rpc_language_gateway.rb:1331 (ranged_change, shared_head, shared_tail, continuation?, content_change). Sprint-11 review, quality advisory, architecture layers 3 and 5.
  - Why: a pure text-diff algorithm sits inside a 1438-line adapter, tested only end to end.
  - Fix outline: move the diff into a Domain module (for example a line delta between the sent lines and the buffer's) with its own table test, keeping only the JSON shaping in the gateway.
  - Category: ide
  - Added: 2026-11-17

  ### The gateway repeats the UTF-8 continuation-byte test

  - Location: carat/adapters/json_rpc_language_gateway.rb:1377, inlined again at :1074 and :1119. Sprint-11 review, quality advisory.
  - Why: the & 0xC0 == 0x80 test is written three times beside Domain::Utf8 (boundary, size_at), which holds the same knowledge.
  - Fix outline: add a Utf8 continuation predicate and use it at all three places.
  - Category: ide
  - Added: 2026-11-17

  ### The gateway's six cancel wrappers share one body

  - Location: carat/adapters/json_rpc_language_gateway.rb:601, :672, :726, :872, :952, :1005 (sweep, quality).
  - Why: each is cancel_request then sent_id = 0.
  - Fix outline: cancel_request returns 0 and the call sites assign it.
  - Category: ide
  - Added: 2026-11-17

  ### The gateway holds three UTF-16 walks and a URI codec (sprint-14 sweep quality)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1116, :1162, :801, :1440; carat/use_cases/definitions/visit_target.rb:204.
  - Why: three hand-rolled UTF-16 code unit walks over one lead-byte rule inside a 1486-line adapter.
  - Fix outline: one domain UTF-16 module and a URI value, used by both callers. Queued in `gateway-split-a`.
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: ide
  - Added: 2026-11-17

  ### path_of validates UTF-8 by hand (sprint-16 sweep quality)

  - Location: carat/adapters/json_rpc_language_gateway.rb:801 (path_of).
  - Why: lead byte sizes, continuation, overlong, and surrogate checks are written out after percent decoding.
  - Fix outline: append decoded bytes to a binary string and accept it only when valid_encoding? as UTF-8. Pool item `lsp-tidy`.
  - Category: ide
  - Added: 2026-11-18

  ### The language gateway repeats send, cancel, receive, and start bodies (sprint-16 sweep quality)

  - Location: carat/adapters/json_rpc_language_gateway.rb:865 and :718 (send_hover, send_definition), :494 to :505 (receive), :621, :746, :892, :972, :1025 (cancels), :201 and :235 (start, restart).
  - Why: one body is copied per request kind and the start messages twice.
  - Fix outline: one send_at_cursor, one cancel over the requests' shared readers, a request table for receive, a private launch_shown. Pool item `lsp-tidy`.
  - Category: ide
  - Added: 2026-11-18

  ### UTF-16 conversions live in three places (sprint-16 sweep quality)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1116 and :1162, carat/use_cases/definitions/visit_target.rb:204.
  - Why: each walks lead bytes by hand.
  - Fix outline: Domain::Utf8 utf16_length, utf16_offset, column_of_units called from both. Pool item `lsp-tidy`.
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: ide
  - Added: 2026-11-18

  ### Untrusted text is cut at a byte limit without a character boundary (sprint-16 sweep quality)

  - Location: carat/adapters/json_rpc_language_gateway.rb:926, :943, :1141; ProcessRunner#cut_point (process_runner.rb:155) and MarkdownText.gather carry their own back-off.
  - Why: an answer at the cap shows a trailing U+FFFD, and three cuts differ from the two that back off.
  - Fix outline: one Utf8.cut(text, limit) backing off continuation bytes, used by all five. Pool item `lsp-tidy`.
  - Category: ide
  - Added: 2026-11-18

  ### The language server gateway holds every request kind in one class (sprint-18 sweep quality)
  - Location: `carat/adapters/json_rpc_language_gateway.rb:1` (1486 lines, 87 methods).
  - Why it matters: lifecycle, sync, and five request kinds each carry their own send, cancel, and answer code.
  - Fix outline: a collaborator per request kind sharing `cancel_request` and `position_params`.
  - Category: ide
  - Added: 2026-11-18

  ### Duplication (sprint-20 sweep quality, json_rpc_language_gateway.rb:1116)

  - Location: `carat/adapters/json_rpc_language_gateway.rb:1116`
  - Why: duplication: UTF-16 to UTF-8 conversion lives three times, utf16_offset (1116) and utf16_length (1162) here and column_of in carat/use_cases/definitions/visit_target.rb:204, each re-deriving the 0xF0 two-unit rule
  - Fix: one domain helper (Domain::Utf8 units_of and offset_of_units, or a Utf16 module) used by the gateway and VisitTarget, with its own table test
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: ide
  - Added: 2026-11-19

  ### Public method used only inside the class (sprint-20 sweep quality, json_rpc_language_gateway.rb:281)

  - Location: `carat/adapters/json_rpc_language_gateway.rb:281`
  - Why: public method used only inside the class: listed(uri) is called only by diagnostics (275) and apply (1260)
  - Fix: move it below private
  - Category: ide
  - Added: 2026-11-19

  ### The language gateway's root check does not resolve symlinks
  - Location: carat/adapters/json_rpc_language_gateway.rb:1368 (security Low, confidence 3)
  - Why: inside_root? checks the buffer path lexically and does not resolve links, so a symlink inside the project that points outside it counts as inside and, when the user opens it, the file's text goes to the server in didOpen; impact is small since the server only starts on its own under a trusted root and runs the project's code anyway.
  - Fix: optionally resolve the path with File.realpath once, when the buffer is first opened (the definitions' project check already does this), and cache the result per URI so the idle tick stays off the disk.
  - Category: security
  - Added: 2026-11-20

  ### Requests for a buffer outside the working directory are sent though it was never opened
  - Location: carat/adapters/json_rpc_language_gateway.rb `complete`, `send_hover`, `send_definition`, `send_signature`, and `send_symbols` (each checks only that the buffer has a path)
  - Why: since lsp-tidy a buffer outside the working directory is never opened on the server, yet a completion, hover, definition, signature, or symbol request still names its URI; the server answers for a document it was never sent, usually with an error or nothing, and it learns the path
  - Fix: have `running_server` or the request senders skip a buffer the server has no version for (`server.versions[uri]` nil), with a test that K and gd in an outside file send no request
  - Category: ide
  - Added: 2026-11-20

  ### carat/adapters/json_rpc_language_gateway.rb:1320: sync resets @root on every call, so FilePort#cwd is (sprint-22 sweep quality)

  - Location: `carat/adapters/json_rpc_language_gateway.rb:1320`
  - Why: sync resets @root on every call, so FilePort#cwd is read once per running server per idle tick, though head_of's comment (line 336) relies on the working directory never changing (there is no :cd)
  - Fix: read the working directory once and drop the per-sync reset
  - Category: ide
  - Added: 2026-11-20

  ### carat/adapters/json_rpc_language_gateway.rb:228: the waiting? comment lists completion, documentation, hover, signature, and (sprint-22 sweep quality)

  - Location: `carat/adapters/json_rpc_language_gateway.rb:228`
  - Why: the waiting? comment lists completion, documentation, hover, signature, and symbol asks but not the definition ask its expression checks
  - Fix: name the definition ask
  - Category: ide
  - Added: 2026-11-20

  ### carat/adapters/json_rpc_language_gateway.rb:270: stop queues shutdown and exit, then ProcessRunner#stop sends TERM (sprint-22 sweep quality)

  - Location: `carat/adapters/json_rpc_language_gateway.rb:270`
  - Why: stop queues shutdown and exit, then ProcessRunner#stop sends TERM at once (process_runner.rb:95), so the server never answers shutdown before TERM and the graceful requests are effectively dead
  - Fix: wait briefly for the shutdown answer before stopping, or drop the two requests and document TERM as the stop
  - Category: ide
  - Added: 2026-11-20

  ### Removal of the byte basename heading dropped the gateway File.basename calls
  - Location: docs/backlog.md:230, the removed heading '## Three copies of the byte basename'; carat/adapters/json_rpc_language_gateway.rb (File.basename calls near :394, :408, :425)
  - Why: syntax-tidy left the gateway calls out of scope and they still stand, so the removal dropped that part of the entry.
  - Fix: re-add a short entry for the gateway's File.basename calls, or record why they need no change.
  - Category: ide
  - Added: 2026-11-21

  ### one adapter of 1539 lines and about 110 methods at carat/adapters/json_rpc_language_gateway.rb:1 (sprint-26 sweep quality, note 34)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1
  - Why: one adapter of 1539 lines and about 110 methods holds the server lifecycle, document sync, diagnostics, and five request kinds, each with its own near-identical send, cancel, and answer trio (cancel :628, cancel_resolve :699, cancel_definition :753, cancel_hover :900, cancel_symbols :980, cancel_signature :1033)
  - Fix: move each request kind into its own adapter collaborator sharing request, cancel_request, and running_server through a small session object built in EditorAssembly
  - Category: ide
  - Added: 2026-11-22
  - Merged: ### the gateway is 1536 lines with 91 methods, one at carat/adapters/json_rpc_language_gateway.rb:1 (sprint-30 sweep quality, note 42)
  - Location: carat/adapters/json_rpc_language_gateway.rb:1
  - Why: the gateway is 1536 lines with 91 methods, one class serving the lifecycle, sync, diagnostics, progress, completion, resolve, hover, signature help, document symbols, and definitions; each new request kind grows it
  - Fix: move each request kind's send, answer, and cancel into its own adapter collaborator over the shared request and running_server helpers
  - Merged: ### one 1536-line class holds lifecycle, document sync, diagnostics, and at carat/adapters/json_rpc_language_gateway.rb:1 (sprint-30 sweep quality, note 64)
  - Location: carat/adapters/json_rpc_language_gateway.rb:1
  - Why: one 1536-line class holds lifecycle, document sync, diagnostics, and five request kinds (completion, resolve, hover, definition, signature, symbols) plus URI encoding and decoding (817-874, 1487-1507)
  - Fix: extract the file URI codec into a domain module and the per-request send/answer pairs into collaborators like SymbolOutline, one at a time

  ### Two blank lines in a row after the completion item method at carat/adapters/json_rpc_language_gateway.rb:1175 (sprint-27 review quality, note 7)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1175
  - Why: removing utf16_length left two consecutive blank lines, against the file's style.
  - Fix: remove one.
  - Category: ide
  - Added: 2026-11-22

  ### utf16_offset repeats VisitTarget#column_of at carat/adapters/json_rpc_language_gateway.rb:1132 (sprint-28 sweep quality, note 35)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1132; carat/use_cases/definitions/visit_target.rb:204
  - Why: two UTF-16 units to position walks beside Domain::Utf8.utf16_length.
  - Fix: one Domain::Utf8 converter used by both.
  - Also: carat/use_cases/definitions/visit_target.rb
  - Category: ide
  - Added: 2026-11-22

  ### The gateway holds a URI codec and a line diff at carat/adapters/json_rpc_language_gateway.rb:817 (sprint-28 sweep quality, note 36)

  - Location: carat/adapters/json_rpc_language_gateway.rb:817 (path_of, escaped, hex_value, uri_of, unreserved?; ranged_change, shared_head, shared_tail, continuation?)
  - Why: 1536 lines; pure logic tested only through the gateway.
  - Fix: move both to domain modules with their own tests.
  - Category: ide
  - Added: 2026-11-22

  ### uri_of joins a relative buffer path to cwd without at carat/adapters/json_rpc_language_gateway.rb:1488 (sprint-30 sweep quality, note 62)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1488
  - Why: uri_of joins a relative buffer path to cwd without resolving . and .. segments, while inside_root? (1362) uses PluginApi::Paths.absolute and path_of refuses dot segments; a buffer opened as ./x.rb is announced as a file URI with a ./ segment, so a server echoing a normalized URI or that URI itself may not match it; it also reads @files.cwd per buffer per idle tick, against sync's comment (1310) that the working directory is read at most once a sync
  - Fix: build the URI from PluginApi::Paths.absolute(@root or a once-read cwd, path) and add a gateway test with a ./ path
  - Category: ide
  - Added: 2026-11-23

  ### the waiting? comment lists completion, docs, hover, signature, and at carat/adapters/json_rpc_language_gateway.rb:226 (sprint-30 sweep quality, note 65)

  - Location: carat/adapters/json_rpc_language_gateway.rb:226
  - Why: the waiting? comment lists completion, docs, hover, signature, and symbols but not the definition ask the code checks
  - Fix: name the definition ask in the comment
  - Category: ide
  - Added: 2026-11-23

  ### path_of decodes percent-escaped UTF-8 by hand (lead size, continuation, overlong at carat/adapters/json_rpc_language_gateway.rb:838 (sprint-32 sweep quality, note 45)
  - Location: carat/adapters/json_rpc_language_gateway.rb:838
  - Why: path_of decodes percent-escaped UTF-8 by hand (lead size, continuation, overlong, surrogate checks), duplicating Domain::Utf8
  - Fix: unescape to bytes, then validate them with Utf8
  - Category: quality

  ### duplication: send_definition and send_hover (881) are the same 23 lines at carat/adapters/json_rpc_language_gateway.rb:733 (sprint-32 sweep quality, note 70)
  - Location: carat/adapters/json_rpc_language_gateway.rb:733
  - Why: duplication: send_definition and send_hover (881) are the same 23 lines but for the ask, its offers?/hovers? predicate, and the method name, and cancel, cancel_hover, cancel_definition, cancel_symbols, cancel_signature, and cancel_resolve are one shape six times
  - Fix: one private send_at_cursor taking the ask, the offered flag, and the method, and one cancel per ask through a shared reader pair, or split each request kind into its own adapter
  - Category: quality

  ### a 1536-line adapter with 13 collaborators serving the lifecycle, sync at carat/adapters/json_rpc_language_gateway.rb:142 (sprint-32 sweep quality, note 71)
  - Location: carat/adapters/json_rpc_language_gateway.rb:142
  - Why: a 1536-line adapter with 13 collaborators serving the lifecycle, sync, diagnostics, progress, completion, resolve, hover, definition, signature, and symbols; every new request kind grows it further
  - Fix: move each request kind (sender, canceller, answer reader) into its own class under adapters/ the gateway delegates to, the lifecycle and sync staying
  - Category: quality

  ### naming: the completion canceller is the bare cancel beside cancel_hover at carat/adapters/json_rpc_language_gateway.rb:636 (sprint-32 sweep quality, note 72)
  - Location: carat/adapters/json_rpc_language_gateway.rb:636
  - Why: naming: the completion canceller is the bare cancel beside cancel_hover, cancel_definition, cancel_symbols, cancel_signature, and cancel_resolve
  - Fix: rename it cancel_completion
  - Category: quality

  ### record internals written from outside: resolve and resolved (723-724) assign at carat/adapters/json_rpc_language_gateway.rb:700 (sprint-32 sweep quality, note 73)
  - Location: carat/adapters/json_rpc_language_gateway.rb:700
  - Why: record internals written from outside: resolve and resolved (723-724) assign docs.known[index] and docs.texts[index] directly instead of through CompletionDocs methods, so the record's states are spelled in the adapter
  - Fix: add CompletionDocs#asked(index) and #resolve_text(index, text) and call them
  - Category: quality

## Task 3: The general backlog is triaged, its v1 entries closed and its live entries fixed or moved to their file

- Source: docs/backlog/_general.md (61 entries, the entries naming no single file)
- Heading: ## Spinel's slab release stalls keys on transparent huge pages; ## The pipeline has no replay benchmark; ## Diagnostic columns are UTF-16 units; ## The diagnostics display leaves out navigation, the full text, and colors; ## An image-viewer plugin is under discussion; ## The package step adds a backlog entry that already exists; ## The blocking quality finding of the periodic review at 2f54bb5 is unmarked; ## Backlog entries are duplicated; ## Copies in editing, substitute, and buffer-list code; ## A pin bump has no way to build and bench its base at its own pin; ## Backlog duplicates found at #96; ## Three backlog findings are entered twice; ## The squash body keeps a superseded security line; ## Small tidy-ups at bd86828 still holds two duplicate clauses; ## pr-by-tag quality advisory at tools/pr_tag.sh:131; ## Findings of float-edges at its package step; ## Findings of palette-rows (quality advisories); ## Findings of top-rows; ## Findings of spinel-compile-time; ## Findings of untyped-elephant, non-blocking; ## Findings of the sprint-4 review and sweep; ## Findings of architecture-review at review; ## Findings of the sprint-5 review; ## Findings of architecture-tidy's review; ## Non-blocking findings of spinel-untyped-bump; ## Findings of spinel-warnings; ## Findings of the sprint-6 review and sweep; ## Findings of the sprint-7 review; ## Findings of the sprint-8 review and sweep; ## FloatSpec offset bound test finding is folded but unqueued; ## Backlog holds the already fixed stale insert acceptance figure entry; ## Findings append can duplicate a heading on a retried delivery; ## Three folded headings appear twice from the markdown-reading-c double append; ## Quality advisory on the markdown-reading-c double append is folded twice; ### The groom appends the benchmark-phase and groom-output entries three times; ### The groomed.md entries repeat the folded retro notes; ### Folded headings follow the previous entry with no blank line; ### Three sprint-12-records findings use level-two headings; ### A folded entry is already resolved and its Location lines are stale; ### One blocking quality round costs a third of a medium budget (merge-record-check retro 8, overrun 6); ## The folded heading after the merger entry lacks a blank line; ### A base defect a contributor names is not recorded; ### The tab-close-d findings entries drop the file's backticks and periods; ### The tab-close-d findings entries break the file's format (tab-close-d late finding); ### A tab-close-d findings entry is folded twice into the backlog; ### Two fold format entries are covered by a third; ### The guide-colors retro entries are folded twice into the backlog; ### Folded backlog entries lack the blank lines around their headings; ### Findings file holds a fixed entry and a stale duplicate; ### Closing-loop retro entries folded twice verbatim; ### Quality first-pass entries removed as fixed before their acceptance was met; ### Folded headings follow the previous entry's Fix line with no blank line; ### Folded Correction entry points at a removed findings file; ### Duplicate file finder path sanitizing entries after the fold; ### The second groom-stale-prune finding lacks a blank line and names an absolute path; ### backlog.md repeats of earlier review-trust-lows-b headings; ### sprint-24-records repeats entry names no headings; ### Backlog entries resolved by tabs-only-dot; ### Backlog entries resolved by tabs-only-dot remain listed; ### Findings file for tabs-only-dot repeats the scenario-title entry; ### The state file is written through a link and without a lock
- Where: docs/backlog/_general.md (436 lines at 522f852); most entries are about workflow v1's records and steps (the groom, findings files, folded headings, the one docs/backlog.md, the run state, the package and merge steps, retros, the squash body, the merger entry), which the v1 removal (2573b13, #343) and the split of docs/backlog.md into one file per source file removed; its one security-tagged heading, "### Duplicate file finder path sanitizing entries after the fold", is about entries of the retired docs/backlog.md, now under docs/backlog/carat/plugins/finder/; the live ones name code across the tree: Spinel's slab release on transparent huge pages (the toolchain, docs/spinel-notes.md), the replay benchmark (bench/), diagnostic columns in UTF-16 units and the diagnostics display (carat/adapters/json_rpc_language_gateway.rb, carat/domain/diagnostic.rb, carat/domain/diagnostic_list.rb), the image-viewer plugin under discussion, copies in editing, substitute, and buffer-list code, a pin bump's base build at its own pin (the Makefile's toolchain targets), the FloatSpec offset bound test (carat/domain/float_spec.rb), the state file written through a link and without a lock (carat/use_cases/files/save_recent_files.rb); tools/docs_lint.sh:74 and :75 (RETIRED_V1, RETIRED, the retired paths the backlog may still name)
- Accepted when: each of the 61 entries is accounted for in the change's tasks.md and design: every entry on removed v1 workflow, records, or the one backlog file closed as gone, naming the v1 removal (2573b13, #343) or the change that split docs/backlog.md (the security-tagged duplicate finder entries closed so when the finder's path entry stands once in its file's backlog, else that duplicate merged there); a live entry tied to one file either fixed here test first or moved whole to that file's backlog under docs/backlog/, each move listed in the design (an entry tied to one of the nine other files of this sprint, whose backlog files are removed, fixed here or by that file's task); a live entry naming no single file fixed test first, a row that fails before its fix, or, when it records an open question rather than a defect (the image-viewer plugin), moved to docs/sprints/deferred.md with the question named; `make docs-lint` passes
- Entry: the backlog entries, whole, from docs/backlog/_general.md (61):
  ## Spinel's slab release stalls keys on transparent huge pages

  - Where: Spinel's runtime, `lib/sp_slab.c` at the pinned `SPINEL_REF`: at the end of a full collection every entirely free slab chunk beyond a small reserve is handed back with `madvise(MADV_DONTNEED)`, and arenas are marked `MADV_HUGEPAGE`, so the next allocation that needs a chunk faults in a fresh huge page.
  - Why it matters: on a host whose huge page defragmentation is `madvise` that fault stalls for compaction, and single keys take 8 to 12 ms although the collection itself is under 2 ms; with `SPINEL_SLAB_HUGE=0` the slowest keys of the `make bench` scenarios drop to 1.2 to 2.0 ms (medians of the slowest key are 0.68, 1.67, and 1.46 ms for `l h`, `j`, and typing, against maxima of 2.29, 2.35, and 11.97 ms with huge pages on). The `render-core` target of no key over 2 ms is missed because of it.
  - Fix outline: report it upstream to Spinel with the benchmark and the `SPINEL_SLAB_HUGE=0` measurement, asking for released chunks to be kept for a while or for huge pages to be skipped for small heaps; until then, a workaround is to keep released chunks resident (a larger per-worker reserve) if Spinel exposes it, or to document `SPINEL_SLAB_HUGE=0` for interactive use, and bump `SPINEL_REF` in its own change once the runtime changes. Rechecked at f34005bf: still open, `lib/sp_slab.c` still releases with `MADV_DONTNEED` on `MADV_HUGEPAGE` arenas.
  - Category: editor
  - Added: 2026-11-01

  ## The pipeline has no replay benchmark

  - Where: the pipeline as a whole; its only measures are the per-run rows of `docs/metrics.tsv`. From the user's insights review in the brief of `pipeline-speed-c`.
  - Why it matters: a workflow change is judged on the next live runs, whose changes differ, so its effect on tokens and rounds is mixed with the change's own size; a replay of a fixed past change would isolate it, but at about 1M total tokens per replay, near a medium budget each, a self-tuning loop of replays costs more than the runs it would tune.
  - Fix outline: once the per-run figures settle, replay one small recorded change at a pinned commit after a workflow change that claims a saving, and compare its total tokens, calls, and rounds with the recorded row; no automatic tuning loop.
  - Category: pipeline
  - Added: 2026-11-04

  ## Diagnostic columns are UTF-16 units

  - Where: `JsonRpcLanguageGateway#diagnostic_of` at `lsp-diagnostics`: `Diagnostic#col` keeps the server's `character`, counted in UTF-16 units, the protocol's default.
  - Why it matters: on a line with characters outside the ASCII range the column differs from the code point column the editor uses, so a jump would land on the wrong character. `diagnostics-display` draws by row only (the sign and the message row), so nothing reads the column yet.
  - Fix outline: convert with the line's text when a position is used, or negotiate `utf-32` through `general.positionEncodings`, in the later `definitions` change, whose jumps are the first to read a column, with a row on a line holding a character outside the BMP.
  - Category: pipeline
  - Added: 2026-11-07

  ## The diagnostics display leaves out navigation, the full text, and colors

  - Where: `diagnostics-display` (`Buffer#set_diagnostics`, `FramePresenter#paint_diagnostic`). Left out of the change by its proposal.
  - Why it matters: Neovim users expect `]d` and `[d` to move between diagnostics and a float with the full message of several lines; the signs are drawn in the one `SignColumn` group, not in `DiagnosticSignError` and its siblings, so an error and a hint differ only by glyph; signs keep the icon set in force when they were published until the next publish.
  - Fix outline: two motions over the buffer's marks bound in the five modes; a float showing the message; a group per mark in `SignLayer`, compared in `PaintedRows`; signs redrawn when `icons` changes. Each with a table row.
  - Category: ide
  - Added: 2026-11-07

  ## An image-viewer plugin is under discussion

  - Where: none yet; a proposal under discussion with the user, moved out of `docs/queue.md` when the queue reached its budget, and parked, not scheduled, at `queue-handoff`.
  - Why it matters: five formats, block characters from its own decoder, kitty and iTerm2 where available, bounded parsing, a size cap, only base64 or cells sent. GNOME Terminal shows neither protocol, so it needs the plugin's own PNG decoder.
  - Fix outline: queue it as a T5 item when the user approves, sized from the plugin rows of `docs/metrics.tsv`.
  - Category: pipeline
  - Added: 2026-11-09

  ## The package step adds a backlog entry that already exists

  - Where: the contributor's package step; the `palette_add_plugin` entry was recorded twice (folded at 186ddfb). Periodic quality at 186ddfb, blocking, queued in `periodic-blockers-b` (the compaction itself is `backlog-compaction`).
  - Why it matters: a repeat hides what is left and double-counts a tidy item.
  - Fix outline: have the package step search the backlog for the same file and method before adding an entry.
  - Category: pipeline
  - Added: 2026-11-10

  ## The blocking quality finding of the periodic review at 2f54bb5 is unmarked

  - Where: the periodic quality review at 2f54bb5 reported 1 blocking and 48 advisory findings (17 of 18 areas covered), but the run state of `implement-contracts-c` keeps its 38 findings as `note.12` to `note.49` without saying which one blocked. Queued in `periodic-blockers-b`.
  - Why it matters: a blocking finding has to be fixed in its own change; while it is unmarked, the change cannot show it was fixed.
  - Fix outline: find the blocking finding in the review's result, fix it with a test row, and remove its entry; if the result cannot be found, take it from the next periodic review.
  - Category: pipeline
  - Added: 2026-11-10

  ## Backlog entries are duplicated

  - Where: `docs/backlog.md:209` and 2742 (the `Options#apply` duplication), 899 and 2111 (copies of `EditorState#clamp_col`). Periodic quality at ce6abdb; queue item `backlog-compaction`.
  - Why it matters: one entry per finding; duplicates grow the file every planner and reviewer reads.
  - Fix outline: fold each pair into one entry listing every location.
  - Category: pipeline
  - Added: 2026-11-10

  ## Copies in editing, substitute, and buffer-list code

  - Where: the tabstop-or-8 fallback in `dispatcher.rb` line 111, `repeat_last.rb` line 104, `leave_insert.rb` line 69, `insert_tab.rb` line 22, `arrange_view.rb` line 42 (`Options#tab_width` exists); private `clamp` in `operate.rb` line 202 and `repeat_last.rb` line 116 (`EditorState#clamp_col`); `change_selection.rb` line 41 repeating `Operate#change`; dead `tabstop_of` in `extend_visual.rb` line 53; `remember` in `global_command.rb` line 81 and `substitute_lines.rb` line 113; the group append in `replacement.rb` lines 99 and 127; `digits?` in `history_command_handler.rb` line 65 and `buffer_command_handler.rb` line 98; `beside_side_windows?` in `files/quit.rb` line 66; `list_buffers.rb` line 74 asking `shown?` twice; `any_modified?` and `redo_seq` used only by tests. Periodic quality at e49f63d.
  - Why it matters: each copy can drift from its original.
  - Fix outline: one owner per behavior, dead code removed. Queue items: `editing-counts` (fallbacks, clamps, change, dead code), `substitute-tidy` (remember, group append), `buffer-list-tidy` (digits, shown, unused methods), `slots-tidy` (quit).
  - Category: pipeline
  - Added: 2026-11-10

  ## A pin bump has no way to build and bench its base at its own pin

  - Where: the benchmark agent's base build and `make toolchain` with `PREFIX`. `spinel-bump` retrospective.
  - Why it matters: in #95 the benchmark's documented step failed on main and it built a base toolchain by hand (14 calls, 9,929 tokens), and the contributor rebuilt the old toolchain in a scratch path inside a capped implement start.
  - Fix outline: one documented way to build the base at its pin; acceptance: the next pin bump compares base and change with no hand-built toolchain. Queue item: `check-runner-safety`.
  - Category: pipeline
  - Added: 2026-11-10

  ## Backlog duplicates found at #96

  - Where: `docs/backlog.md:2498`, `:2948`, `:3290` (resize with no subscriber three times, `leave` twice); `:1241` and `:3594` (the group count twice).
  - Why it matters: the backlog grows by repetition (397,565 bytes).
  - Fix outline: fold each into one entry listing every location. Queue item `backlog-compaction`.
  - Category: pipeline
  - Added: 2026-11-10

  ## Three backlog findings are entered twice

  - Where: `docs/backlog.md:2255` and `:3702`, `:2580` and `:2742`, `:3468` and `:3690`. Periodic quality.
  - Why it matters: one finding per entry.
  - Fix outline: fold each pair. Queue item `backlog-compaction`.
  - Category: pipeline
  - Added: 2026-11-10

  ## The squash body keeps a superseded security line

  - Where: the package and merge steps; retrospective note 13 of `url-email-guard`.
  - Why it matters: #100's body reported the first security review after the fix round superseded it.
  - Fix outline: none prescribed; accepted when the merger refuses a body whose security line differs from the last recorded review. Queue item `merge-gate-tidy`.
  - Category: pipeline
  - Added: 2026-11-11

  ## Small tidy-ups at bd86828 still holds two duplicate clauses

  - Where: `docs/backlog.md`, the `Small tidy-ups found at bd86828` entry, its `plugin_events.rb:142` resize clause and its `spec_validate.sh:129` preview clause. Quality advisory of the `backlog-compaction` review.
  - Why it matters: both clauses repeat standalone entries, the duplicates the `backlog-compaction` design says move to those entries, as was done for the df4654c entry.
  - Fix outline: in the periodic review's backlog step, move both clauses to their standalone entries as Also listed bullets and drop them from the tidy-ups entry.
  - Category: plugins
  - Added: 2026-11-11

  ## pr-by-tag quality advisory at tools/pr_tag.sh:131

  - Where: tools/pr_tag.sh:131 (removed by pr-on-push). Delivery review of `pr-by-tag` (quality advisory) at 742ba5f.
  - Why it matters: an ls-remote failure in wait becomes empty refs, so a wait that never read origin ends with 'no pull request's head is', naming the wrong cause.
  - Fix outline: remember the failure and refuse with 'origin cannot be read' as push does.
  - Category: pipeline
  - Added: 2026-11-11

  ## Findings of float-edges at its package step
  - Category: design
  - Added: 2026-11-14

  ## Findings of palette-rows (quality advisories)
  - Category: design
  - Added: 2026-11-14

  ## Findings of top-rows
  - Category: design
  - Added: 2026-11-14

  ## Findings of spinel-compile-time
  - Category: code-quality
  - Added: 2026-11-14

  ## Findings of untyped-elephant, non-blocking
  - Category: design
  - Added: 2026-11-14

  ## Findings of the sprint-4 review and sweep
  - Category: pipeline
  - Added: 2026-11-14

  ## Findings of architecture-review at review
  - Category: design
  - Added: 2026-11-15

  ## Findings of the sprint-5 review
  - Category: pipeline
  - Added: 2026-11-15

  ## Findings of architecture-tidy's review
  - Category: design
  - Added: 2026-11-15

  ## Non-blocking findings of spinel-untyped-bump
  - Category: code-quality
  - Added: 2026-11-15

  ## Findings of spinel-warnings
  - Category: code-quality
  - Added: 2026-11-15

  ## Findings of the sprint-6 review and sweep
  - Category: pipeline
  - Added: 2026-11-15

  ## Findings of the sprint-7 review
  - Category: pipeline
  - Added: 2026-11-15

  ## Findings of the sprint-8 review and sweep
  - Category: pipeline
  - Added: 2026-11-16

  ## FloatSpec offset bound test finding is folded but unqueued

  - Location: docs/backlog.md:6657; carat test float_spec.rb:61
  - Why: "FloatSpec writes its offset bound test twice" is folded but unqueued while its sibling from the same delivery (the 83-column scroll_request.rb line) is pulled into windows-buffers-tidy.
  - Fix: add the float_spec.rb:61 heading to that item's Backlog list, or say why it waits.
  - Category: pipeline
  - Added: 2026-11-17

  ## Backlog holds the already fixed stale insert acceptance figure entry

  - Location: docs/backlog.md:6601
  - Why: the folded entry "Lane queues state a stale insert acceptance figure" is already fixed by sprint-11-records (both queues now say insert 26.0 at line 3), so the backlog holds a done item.
  - Fix: have the next sprint's groom remove it as fixed, or have the planner list such headings in groom.txt when its queues fix them.
  - Category: pipeline
  - Added: 2026-11-17

  ## Findings append can duplicate a heading on a retried delivery

  - Location: the removed findings file of ux-fixes-a (removed by groom)
  - Why: it held the ProcessPort and benchmark-phase entries twice each, appended twice by a retried or resumed delivery, and only the planner hand-listing them as duplicates kept them out of the backlog.
  - Fix: make the findings append (or groom when folding) skip a heading already present, with a tools-test case.
  - Category: pipeline
  - Added: 2026-11-17

  ## Three folded headings appear twice from the markdown-reading-c double append

  - Location: docs/backlog.md:6775
  - Why: the headings "Quality fails its first pass on about half the runs", "A resumed run records 0 output tokens for the phases done before the resume", and "A check pass after a fix round costs more than a first pass" were folded twice from the markdown-reading-c findings file's double append, which groom.txt did not list as repeats, so the backlog carries duplicate entries.
  - Fix: have the next sprint grooming list the three as repeats so groom drops the second copies.
  - Category: pipeline
  - Added: 2026-11-17

  ## Quality advisory on the markdown-reading-c double append is folded twice

  - Location: docs/backlog.md:6787 and docs/backlog.md:6790
  - Why: the same quality advisory on the markdown-reading-c double append is folded twice in near-identical words, so the backlog holds a duplicate entry.
  - Fix: keep one entry at the next grooming.
  - Category: code-quality
  - Added: 2026-11-17

  ### The groom appends the benchmark-phase and groom-output entries three times

  - Location: docs/backlog.md:7218
  - Why: the entries 'The benchmark phase measures records and docs-only runs that build nothing it measures' and 'Groom output needs a hand edit and draws the records runs' quality advisories' are appended verbatim twice (:7200/:7205 and :7218/:7223) and a third time as sprint-12-records retro notes 4 and 5 (:7268 on), the groom double-append the backlog already records (duplication).
  - Fix: list the copies at :7218-7227 and :7268 on as duplicates at the next grooming and have groom not append both a groomed.md entry and the folded finding of the same note.
  - Category: pipeline
  - Added: 2026-11-17

  ### The groomed.md entries repeat the folded retro notes

  - Location: docs/backlog.md:7176
  - Why: the groomed.md entries at :7176-7198 (contributor self-check checklist, post-review prose edit, in-run budget line, scout packs, advisory classes) repeat the folded retro notes at :7228-7251 in near-identical words (duplication).
  - Fix: keep one of each pair at the next grooming (backlog-dups).
  - Category: pipeline
  - Added: 2026-11-17

  ### Folded headings follow the previous entry with no blank line

  - Location: docs/backlog.md:7176
  - Why: the folded headings at :7176, :7209, and :7218 follow the previous entry with no blank line (format).
  - Fix: have folded_backlog put one blank line before every folded heading, as the queued groom entry says.
  - Category: pipeline
  - Added: 2026-11-17

  ### Three sprint-12-records findings use level-two headings

  - Location: docs/backlog.md:7253
  - Why: the three sprint-12-records findings at :7253, :7259, and :7265 use level-two headings while every other entry is level three (format).
  - Fix: make them level-three headings and have the findings append keep the entry level.
  - Category: pipeline
  - Added: 2026-11-17

  ### A folded entry is already resolved and its Location lines are stale

  - Location: docs/backlog.md:7253
  - Why: the folded entry on the three doubled headings is already resolved by this groom (groom.txt drops the duplicates), and the Location lines of :7253-7265 (docs/backlog.md:6775, :6787, :6790, :6751, :6765, :6861) point at pre-groom lines that now hold other entries (docs currency).
  - Fix: list it as fixed at the next grooming and have findings name a heading instead of a backlog line number.
  - Category: code-quality
  - Added: 2026-11-17

  ### One blocking quality round costs a third of a medium budget (merge-record-check retro 8, overrun 6)

  - Location: the rework round of the delivery workflow; the checker phase.
  - Why: output rose from 129,569 at the first check pass to 210,601 at the second (+81,032, 27.6% of 294,037) for a rename in 3 shell helpers, crossing medium's 200,000 output; check 46,390 output in 12 calls over 2 passes against 2,431 to 6,411 on first-pass rows.
  - Fix outline: accepted when over 5 rows with one rework round the round adds at most 40,000 output and check stays under 10,000 per pass. Queued in `check-skip`.
  - Category: pipeline
  - Added: 2026-11-17

  ## The folded heading after the merger entry lacks a blank line

  - Location: docs/backlog.md:7360 (format).
  - Why: the folded heading 'The merger returns pending before its 30-minute CI wait ends' follows the previous entry's Fix line with no blank line; the known groom defect recurs and make docs-lint does not catch it.
  - Fix: insert one blank line before it, and let folded_backlog put a blank line before every folded heading, as the queued groom entry says.
  - Category: pipeline
  - Added: 2026-11-17

  ### A base defect a contributor names is not recorded
  - Location: the contributor's return and the removed findings file of CHANGE; git-signs-transport retro note 7.
  - Why: 1 base defect reported (the test file above), 0 recorded.
  - Fix: the contributor appends a named pre-existing defect to its findings file; accepted when the next such defect appears there.
  - Category: pipeline
  - Added: 2026-11-18

  ### The tab-close-d findings entries drop the file's backticks and periods
  - Location: the tab-close-d findings file, line 11 (folded into this file).
  - Why: the three late entries drop the backticks around paths and the trailing periods the file's earlier entries (lines 1 to 10) use, two formats in one file (tab-close-d late finding at 5982df4f5353, quality advisory).
  - Fix: backtick the locations and end each Location, Why, and Fix line with a period as the earlier entries do.
  - Category: design
  - Added: 2026-11-18

  ### The tab-close-d findings entries break the file's format (tab-close-d late finding)
  - Location: the tab-close-d findings file, line 11 (folded into this file).
  - Why: the three entries added at packaging drop the backticks around paths and the trailing periods the file's earlier entries (lines 1 to 10) use, two formats in one file.
  - Fix: backtick the locations and end each Location, Why, and Fix line with a period, as above them.
  - Category: design
  - Added: 2026-11-18

  ### A tab-close-d findings entry is folded twice into the backlog
  - Location: docs/backlog.md:8156, docs/backlog.md:8020
  - Why: quality advisory, duplication: "The tab-close-d findings entries break the file's format" at :8156 repeats the entry at :8020 (same finding, Location, Why, and Fix under another heading), which the groom triage missed.
  - Fix: list the :8156 heading as a duplicate in the next sprint's groom.txt.
  - Category: pipeline
  - Added: 2026-11-18

  ### Two fold format entries are covered by a third
  - Location: docs/backlog.md:8066, docs/backlog.md:8072, docs/backlog.md:8171
  - Why: quality advisory, duplication: "Fold adds a level-one heading per findings file" (:8066) and "Folded headings lack a blank line before them" (:8072) are covered by "Groom's fold keeps producing format defects" (:8171).
  - Fix: groom the two into the :8171 entry at the next grooming.
  - Category: code-quality
  - Added: 2026-11-18

  ### The guide-colors retro entries are folded twice into the backlog

  - Location: `docs/backlog.md:8396`, `:8401`, `:8406` repeating `:8377`, `:8382`, `:8387`; the `:8361`-area facet-palette and sprint-17-records entries (sprint-18-records quality review, raised twice)
  - Why: the three guide-colors retro entries came in twice from facet-palette's findings file, and with the facet-palette and sprint-17-records entries make four near-same notes on advisory-only rounds.
  - Fix: list the second copies as duplicate and merge the advisory-only notes into one in the next `groom.txt`.
  - Category: pipeline
  - Added: 2026-11-19

  ### Folded backlog entries lack the blank lines around their headings

  - Location: `docs/backlog.md:8372`, `:8396`, `:8460` (`:8461` in the second review pass) and most added entries (sprint-18-records quality review, raised twice)
  - Why: the entries lack the blank line after the heading and before the next heading, the same format defect groom's fold keeps producing.
  - Fix: fold into the existing "Groom's fold keeps producing format defects" entry, or have groom normalize blank lines when folding.
  - Category: pipeline
  - Added: 2026-11-19

  ### Findings file holds a fixed entry and a stale duplicate
  - Location: the removed findings file of finder-grep, the entries Grep helper duplication with the plugin and No bench scenario for the grep search
  - Why: the duplication entry is fixed and the older bench entry (its Why still says it sorts every match) is superseded by the No grep scenario entry, so the file holds a fixed entry and a stale duplicate
  - Fix: drop the fixed duplication entry and the older bench entry, keeping the new one (a grooming step, as no agent removes entries during a delivery)
  - Category: pipeline
  - Added: 2026-11-19

  ### Closing-loop retro entries folded twice verbatim
  - Location: docs/backlog.md:8754 repeats :8709, and :8759 repeats :8714 (the closing-loop retro 10 and 11 entries).
  - Why: finder-grep's findings file held them twice, and groom merged near-same notes but not exact repeats, so the backlog carries duplicates.
  - Fix: list :8754 and :8759 as repeats in the next groom, and have groom drop an exact heading repeat within one fold.
  - Category: code-quality
  - Added: 2026-11-20

  ### Quality first-pass entries removed as fixed before their acceptance was met
  - Location: docs/backlog.md:6524 (origin/main :6524 "Quality fails its first pass on about half the runs", :8091 "The contributor returns work the quality review blocks on its first pass").
  - Why: the two entries are removed as fixed while their acceptance (7 or 8 first passes of the next 10) is unmet; the sprint-20 quality first pass is 1 of 7.
  - Fix: keep one merged entry open until the measure is met, or fold its acceptance into the calibration decision.
  - Category: pipeline
  - Added: 2026-11-20

  ### Folded headings follow the previous entry's Fix line with no blank line
  - Location: docs/backlog.md:8704, :8709, :8720.
  - Why: the defect groom-fold-format already tracks; the folded headings run into the previous entry.
  - Fix: groom-fold-format puts a blank line before each folded heading.

  none
  - Category: design
  - Added: 2026-11-20

  ### Folded Correction entry points at a removed findings file
  - Location: docs/backlog.md, the folded 'Correction' entry whose Location names the removed check-runner-safety findings file
  - Why: the Location names a file this change removes, so it points at no file
  - Fix: point it at the backlog entry '### Shared state a check stage can still write without failing the check'
  - Merged: ### Backlog Correction entry names a removed findings file
  - Location: docs/backlog.md:9262, the folded Correction entry whose Location names the removed findings file of check-runner-safety, which this change removes.
  - Why: the Location points at no file once the findings file is gone.
  - Fix: point it at the backlog entry "Shared state a check stage can still write without failing the check".
  - Merged: ### Backlog Correction entry location still stale after the fix round
  - Location: docs/backlog.md:9262, the folded Correction entry naming the removed findings file of check-runner-safety, still present; the fix commit recorded it here instead of fixing it in the change's own file.
  - Why: the Location points at no file.
  - Fix: point it at the backlog entry "Shared state a check stage can still write without failing the check" and drop the entry recorded above.
  - Category: pipeline
  - Added: 2026-11-20

  ### Duplicate file finder path sanitizing entries after the fold
  - Location: docs/backlog.md, 'File finder rows and preview title show the listed path unsanitized', beside '### The file finder shows paths as the file lists them', the security Low bullet restating it, and two quality advisories about lines of the removed finder-grep-preview findings file
  - Why: the fold kept near-same entries and two advisories about removed lines, so the backlog repeats itself
  - Fix: merge the unsanitized-path entry and the security Low bullet into '### The file finder shows paths as the file lists them' keeping the security Low (5) rating and the U+202E test outline, and drop the two advisories about the removed findings file
  - Merged: ### Backlog finder path entries duplicated after the fold
  - Location: docs/backlog.md:9364, "File finder rows and preview title show the listed path unsanitized", beside its near-same "The file finder shows paths as the file lists them" (9359), restated by the security Low bullet at 9370, with two quality advisories at 9371-9372 about lines of the removed findings/finder-grep-preview.md.
  - Why: one problem is listed three times and two advisories cite a file that no longer exists.
  - Fix: merge 9364 and 9370 into 9359 keeping the security Low (5) rating and the U+202E test outline, and drop 9371-9372.
  - Merged: ### Backlog finder path duplication still present after the fix round
  - Location: docs/backlog.md:9359-9372, the file finder unsanitized-path entries and the two advisories about the removed findings/finder-grep-preview.md; the fix commit recorded it here instead of fixing it.
  - Why: the same problem stays listed three times beside advisories citing a removed file.
  - Fix: merge 9364 and 9370 into 9359 keeping the security Low (5) rating and the U+202E test outline, drop 9371-9372, and drop the entry recorded above.
  - Category: security
  - Added: 2026-11-20

  ### The second groom-stale-prune finding lacks a blank line and names an absolute path

  - Location: the removed findings file of groom-stale-prune, the second entry (reported by two quality review passes, unchanged between them).
  - Why: it has no blank line after its heading, unlike the first entry and the other findings files, and it names the absolute checkout path of build/metrics/current.tsv, which ties the note to one machine.
  - Fix: in the grooming that folds this file in, add the blank line after the heading and name the path relative to the main checkout (build/metrics/current.tsv).
  - Category: design
  - Added: 2026-11-21

  ### backlog.md repeats of earlier review-trust-lows-b headings

  - Location: the three review-trust-lows-b headings folded at the end of docs/backlog.md repeat earlier entries.
  - Why it matters: repeats inflate the backlog and the next grooming.
  - Fix outline: merge each into its earlier heading in the next grooming, or have groom merge an exact-heading repeat.
  - Category: design
  - Added: 2026-11-21

  ### sprint-24-records repeats entry names no headings

  - Location: the removed findings file of sprint-24-records, the repeats entry names only the three headings at the end of docs/backlog.md, not which headings they are nor the earlier entries they repeat (the review-trust-lows-b headings folded at the end of docs/backlog.md repeat the entries near lines 3905, 4026, and 4564).
  - Why it matters: the next grooming must rediscover the three headings and their earlier twins before merging them.
  - Fix outline: in the next grooming, list each folded review-trust-lows-b heading beside the earlier heading it repeats, and merge each pair.
  - Category: pipeline
  - Added: 2026-11-21

  ### Backlog entries resolved by tabs-only-dot
  - Location: the backlog entries "The ascii gem and the ascii modified mark are both `*`" and "tab_boundary? takes a digit after a gem as a tab boundary"
  - Why: this change removes ASCII_GEM and tab_boundary?, so both entries are fixed
  - Fix: groom removes both as fixed by tabs-only-dot
  - Category: design
  - Added: 2026-11-21

  ### Backlog entries resolved by tabs-only-dot remain listed
  - Location: the backlog entries 'The ascii gem and the ascii modified mark are both *' and 'tab_boundary? takes a digit after a gem'
  - Why: ASCII_GEM and tab_boundary? were removed by this change, so both entries are stale.
  - Fix: groom removes both as fixed by tabs-only-dot.
  - Category: design
  - Added: 2026-11-21

  ### Findings file for tabs-only-dot repeats the scenario-title entry
  - Location: the removed findings file of tabs-only-dot, the earlier entry about the scenario keeping a name that no longer fits and the later 'The MODIFIED scenario title still says gem'
  - Why: two entries share the location and fix; the proposed new title, spec path, and test line are folded into the entry above.
  - Fix: groom keeps one entry and drops the other as a repeat.
  - Category: code-quality
  - Added: 2026-11-21

  ### The state file is written through a link and without a lock
  - Location: carat/use_cases/files/save_recent_files.rb
  - Why: `FilePort#write` follows a symbolic link at the state file and two editors ending together leave the later one's list. The file is in the user's own home and holds a convenience list, so neither loses anything that matters.
  - Fix: write a temporary file and rename it over the state file, and merge the file's current paths with the list at save.
  - Category: design
  - Added: 2026-11-23

## Task 4: The Makefile's backlog is triaged and its live entries fixed

- Source: docs/backlog/Makefile.md (43 entries); docs/queue-backlog.md Pool item 9, `tools-bugs` (its Makefile:209 part, sweep 1, its last part; it leaves the queue, its queue line below), Pool item 3, `tools-lows-c` (its sweep 4 and 16; the line narrowed to 49)
- Heading: ## make types leaves build/carat.rbs that a later spin build warns about; ## Spinel f34005bf miscompiles versioned entries and case constants; ## Spinel loses the types of an array destructured inside a method; ## Spinel answers a method's argument for some string returns; ## The docs of tools-test and /review lag the workflows; ## The Makefile's header, compile recipes, and docs-lint help drift; ## The .PHONY list leaves out metrics; ## toolchain-clean deletes all of tmp/ and ignores its overrides; ## Tooling copies and help gaps found by the periodic review at 2f54bb5; ## Stale places in the Makefile, CLAUDE.md, the rules script, and carat.rb; ## The analysis budget warns on every build and passes a non-numeric rounds value; ## Docs drift found at bd86828; ## The toolchain checkout's git config is unchecked; ## delivery-speed quality advisory at Makefile:398; ### The development compile is copied in three targets; ### toolchain-clean removes all of tmp; ### make help and tool headers drift from the code; ### Makefile:317 the Spinel warning recipe is repeated in every compile target; ### Makefile:248 make build no longer streams the standard error of spin build; ### Makefile:87 BUILD_BINS lists the binaries by hand; ### make snapshots ignores a crashing test; ### make types leaves build/carat.rbs that breaks every later compile; ### Spinel warnings print twice in each guarded compile target; ### The Makefile comment on the CI stages reads unclearly; ### toolchain-clean deletes every lane worktree under tmp; ### The tools-test help line omits four scripts; ### .PHONY leaves out metrics and metrics-compare (sprint-16 sweep quality); ### The grep scenario runs twice in the fast stages; ### The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory); ### Makefile:212: spinel-rev resolves a branch or tag name though SPINEL_REF (sprint-22 sweep quality); ### Makefile:440: the tools-test help lists the scripts it tests but (sprint-22 sweep quality); ### Makefile:140: the OpenSpec version 2.1.1 is spelled out in four (sprint-22 review quality); ### toolchain-clean deletes every lane worktree under tmp (sprint-24 sweep quality); ### The command-line popup's allocation budget is measured, not gated; ### toolchain-clean runs rm -rf tmp, which also deletes every at Makefile:209 (sprint-26 sweep quality, note 1); ### The lh maximum of 100 is four times its figure of 25.0; ### grep is printed by bench-budget without a maximum; ### The finder budget adds about 25 seconds to bench-budget; ### make toolchain-clean removes every kept lane worktree at Makefile:213 (sprint-28 sweep quality, note 1); ### Makefile help and names lag the targets at Makefile:445 (sprint-28 sweep quality, notes 48, 49, 50); ### A Spinel bump or Makefile build flag change skips the benchmark agent; ### toolchain-clean runs rm -rf tmp, which removes every lane worktree at Makefile:213 (sprint-32 sweep quality, note 4); ### make doctor fails without node and checks neither git nor at Makefile:228 (sprint-32 sweep quality, note 16)
- Where: Makefile:1 to :522 (522 lines at 522f852), :91 (BUILD_BINS, by hand), :119 (CHECK_STAGES), :128 (FAST_STAGES), :144 and :145 (OPENSPEC_PACKAGE, OPENSPEC, the pin with no lockfile), :191 (toolchain), :202 (spinel-header), :212 and :213 (toolchain-clean, whose rm -rf tmp also deletes every worktree under tmp/, the deliveries' tmp/.deliver-CHANGE among them), :216 (spinel-rev), :226 (doctor, failing without node), :242 (no-cruby), :262 (build), :277 (dev-build), :345 (snapshots), :377 (bench), :387 (bench-budget), :401 and :405 (metrics, metrics-compare), :419 (types, leaving build/carat.rbs), :445 and :446 (tools-test and its help line), :516 (help), :522 (.PHONY, without metrics and metrics-compare); the entries cite :87 to :445 as of their writing, several on the v1 lanes (kept lane worktrees, check clones), tools/run_state.sh, the benchmark agent, and /review, gone with the v1 removal (2573b13, #343); the Spinel entries (f34005bf miscompiles, an array destructured inside a method, a method's argument answered for some string returns) against the pin at delivery; docs/spinel-notes.md:73 (the open note on build/carat.rbs, which cites the first entry here); docs/conventions.md (the command list); tools/tools_test.sh (the make target cases)
- Accepted when: each of the 43 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the lanes, check clones, run_state.sh, the benchmark agent, /review) closed as gone, naming the v1 removal (2573b13, #343); a Spinel entry closed when the pinned Spinel no longer shows it, with the reproduction run named, else kept as a reproduction in docs/spinel-notes.md; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row on the make target (or a make check-stage run recorded in the design) that fails before its fix, the security entries first (the toolchain checkout's git config unchecked, the OpenSpec pin's transitive dependencies unpinned); toolchain-clean, recorded seven times, fixed once to remove only SPINEL_SRC, PREFIX, and what it owns, the others closed as its duplicates; the same for build/carat.rbs, .PHONY, and the tools-test help line, each recorded more than once; docs/spinel-notes.md's open note updated with the outcome; `make check-stage S=tools-test`, `make docs-lint`, and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/Makefile.md (43):
  ## make types leaves build/carat.rbs that a later spin build warns about

  - Where: the `types` target in the `Makefile` writes `build/carat.rbs` with `--emit-rbs`, inside the tree `spin` scans.
  - Why it matters: `spinel_rbs_extract` reports a parse failure on the emitted file at every later `spin build`, `spin test`, and `make snapshots`, because of a doubled namespace separator in the class names it writes; the noise hides real warnings and the file has to be deleted by hand. Observed during the Struct change and again during the command grammar change.
  - Fix outline: have the `types` target write the file outside the `spin` source tree, or delete it after printing.
  - Category: pipeline
  - Added: 2026-10-28
  - Merged: ### make types leaves a signature file that breaks the next compile
  - Location: Makefile:414 (`types` writes `$(TYPES_RBS)`, build/carat.rbs)
  - Why: after `make types`, `make test-one` fails with "spinel_rbs_extract: parse failed in build/carat.rbs, expected a token pCOLON" and refuses to compile, since the `--rbs` scan of the project directory reads the emitted file, whose class names such as `Carat::::Domain::::Range` do not parse; a contributor who inspects the inferred types must delete the file by hand before any build.
  - Fix: write the types output outside the scanned tree (under tmp/.types or a hidden build directory the `--rbs` scan skips), or delete it at the end of the `types` recipe after printing it.
  none

  ## Spinel f34005bf miscompiles versioned entries and case constants

  - Where: the pinned Spinel (`SPINEL_REF` in the `Makefile`), new between 001419ff and f34005bf: the version entries of `src/call_plan.c` (#9898) and the constant readers of `case`/`when`; worked around in `carat/use_cases/plugins/plugin_entry.rb` (`attach`), `carat/domain/mode.rb` (`visual_kind`), `Host#icon` and `Host#stat` in `carat/plugin_api.rb`, and `FilePort#stat` in `carat/ports/file_port.rb`.
  - Why it matters: without the workarounds the release build does not compile (an entry's parameter typed from the argument's class, not the dispatched signature), charwise visual selections read as none (a `when` on a constant whose name another scope defines with another type folds to false), and `make diagnose` reports unresolved readers (an entry's return joins a raising base's `nil`); `docs/spinel-notes.md`, Known miscompilations, has the mechanism.
  - Fix outline: report each upstream with its reduced probe (the `when` probe: two modules defining `VISUAL` as a Symbol and an Integer, a `case` on the Symbol), then drop the workarounds in the bump that carries the fix. The `when` defect bisects to Spinel ade8cfe2; the versioned-entry defects have no reduced probe yet (a one-file probe of the plugin shape compiles at both pins), so the report names the carat build that shows them. `PluginEntry#attach(host)` (`carat/use_cases/plugins/plugin_entry.rb:51`) is a one-value setter not named `link=`, kept only because the Struct writer does not upcast (quality advisory at spinel-bump): the bump that clears this entry drops it for `self.link=`.
  - Also: carat/use_cases/plugins/plugin_entry.rb, carat/domain/mode.rb, carat/plugin_api.rb, carat/ports/file_port.rb, docs/spinel-notes.md
  - Category: pipeline
  - Added: 2026-11-10

  ## Spinel loses the types of an array destructured inside a method

  - Where: the pinned Spinel (`SPINEL_REF` in the `Makefile`); seen in the test helpers `setup` of `test/use_cases_plugins.rb`, `editor` of `test/use_cases_plugin_files.rb`, and `run` of `test/domain_grammar.rb`, which returned `[a, b, ...]` for the caller to destructure (`state, host, keymap, files, ex = setup(...)`).
  - Why it matters: at the top level of a program those locals kept their types, but once the `test-build` change moved each test's statements into a method, they became poly: in `test/use_cases_plugins.rb` the generated C did not compile (`expected statement before ')'` at each `state.cursor.row = 1`), and in the other two spinel-doctor reported unresolved calls on poly receivers. A minimal program with three values of three classes kept its types, so the trigger is not yet isolated. The helpers now return an object with typed readers, which is the convention in `CLAUDE.md`; production code has no such destructuring.
  - Fix outline: restore the array return of `setup` in `test/use_cases_plugins.rb` and reduce it to a minimal reproduction (five values from a helper, destructured twenty times inside one method, one of them an attribute chain assigned through), report it upstream to Spinel, and drop the convention once a `SPINEL_REF` bump compiles it typed. Rechecked at f34005bf: the reduced probe keeps its types at both 001419ff and f34005bf, so only reverting a helper decides it.
  - Also: test/use_cases_plugins.rb, test/use_cases_plugin_files.rb, test/domain_grammar.rb, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-03

  ## Spinel answers a method's argument for some string returns

  - Where: the pinned Spinel (`SPINEL_REF` in the `Makefile`); seen in `carat/domain/rc_value.rb` and `carat/domain/config.rb` during the `caratrc-config` change. `RcValue.expectation(kind)`, written as a `case` whose branches were string literals, answered the kind itself when called with a literal; `RcValue.text(words, kind)`, written as `words.empty? ? "" : words[0].to_s`, answered the kind; and `SCOPES.include?(line.scope)` answered false for a scope the array holds, while the same call through a local answered true.
  - Why it matters: each is silent wrong code, not a compile error; only the table tests caught them. The three places are rewritten (guard returns, a local for the first word, a local for the scope), but the same shapes elsewhere could be affected.
  - Fix outline: reduce each to a minimal program (a module function with a literal-branch `case` called with a literal; a ternary of `""` and an indexed `to_s` in a two-parameter method; a constant array's `include?` of a reader called on a `Data` value; a guard `return path if slash.nil?` before `path.byteslice(...).to_s`, which answered the path inside the whole program in `PluginApi::Paths.basename` during `utf8-input-safety` though not in a small probe), report them upstream, and recheck them when `SPINEL_REF` is bumped. Rechecked at f34005bf: the four reduced shapes answer correctly at both pins, so only reverting the rewritten places decides it.
  - Also: carat/domain/rc_value.rb, carat/domain/config.rb
  - Category: pipeline
  - Added: 2026-11-03

  ## The docs of tools-test and /review lag the workflows

  - Where: the `tools-test` help line of the `Makefile` (line 355 at 594dd35) lists the shell tools but not the workflow helpers it now runs with node; `.claude/commands/review.md` (line 8) says the quality reviewer reviews the whole tree; the guard case of `tools/tools_test.sh` (line 1000) still uses `tmp/.review-quality` while the workflow names `tmp/.review-quality-N`. Quality advisories in `partial-results`.
  - Why it matters: `make help` and `/review` describe what no longer runs, and the guard case tests a path the workflow no longer uses.
  - Fix outline: add the workflows' pure helpers (node) to the help line, say the security reviewer and three quality starts over the code map areas in `review.md`, and use `tmp/.review-quality-1` in the guard case.
  - Also: .claude/commands/review.md, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-07

  ## The Makefile's header, compile recipes, and docs-lint help drift

  - Where: `Makefile` line 3, the compile recipe at lines 221, 255, and 312, and the docs-lint help at line 359, at 38628bb (periodic quality). Queued in `run-budgets-tidy`.
  - Why it matters: the header says every target wraps spin or OpenSpec while seven call spinel; three targets copy one timing recipe; the help omits the queue budget and check.
  - Fix outline: correct the header, one recipe for the three, and name the queue budget in the help.
  - Raised again at 6a0db20 (periodic quality, note 45): `Makefile:238`, `:272`, `:329`. Owner: queue item `run-budgets-tidy`.
  - Raised again as "The Makefile repeats its timed compile and misdescribes gates": Where: `Makefile:241`, `:275`, `:332`, `:383`. Periodic quality advisory. Fix outline: one `define timed_compile`; describe static as the gates that need no run state, here and in CLAUDE.md. Queue item `check-skip`.
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-09

  ## The .PHONY list leaves out metrics

  - Where: `Makefile` line 432, at b76b722. Periodic quality. Queue item `run-budgets-tidy`. Raised again at ce6abdb, `metrics-compare` missing too (periodic quality). Raised again at be4b63a (owner `check-skip`).
  - Why it matters: a file or directory named `metrics` at the top would make `make metrics` answer up to date and skip the measurement the check stage records.
  - Fix outline: add `metrics` and `metrics-compare` to `.PHONY`.
  - Category: pipeline
  - Added: 2026-11-09

  ## toolchain-clean deletes all of tmp/ and ignores its overrides

  - Where: `toolchain-clean` in the `Makefile` line 158, its help line 156, and `README.md` line 20 at 847851d. Periodic quality. Queue item `check-runner-safety`.
  - Why it matters: it removes the scout packs and the merge-gates and review worktrees, leaving stale worktree records, yet ignores the `SPINEL_SRC` and `PREFIX` overrides that `docs/architecture.md` section 2 says it removes.
  - Fix outline: remove only the two toolchain paths, and say so in the help line and the README row.
  - Also: README.md, docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-09

  ## Tooling copies and help gaps found by the periodic review at 2f54bb5

  - Where: the timed development compile recipe copied in `dev-build`, `test-build`, and `bench-budget` (`Makefile` lines 221, 255, 312); the `make help` variables line omits `ALLOC_BUDGET`, `SCENARIOS`, `ANALYSIS_ROOTS`, `ANALYSIS_ROUNDS`, `ANALYSIS_MS`, `BASE_METRICS`, `S`, and the generator variables (line 430); the `usage` function in `tools/run_state.sh` (line 1460) shares its name with the `usage` command, and `push` (line 1555) has no argument-count check; `docs/codebase-map.md` line 48 leaves `sort_form` and `uniq_form` out of the guard's form list. Periodic quality at 2f54bb5. Queued in `run-budgets-tidy` and `docs-index`.
  - Why it matters: three copies drift, and `make help` and the map fail to name what CLAUDE.md says they name.
  - Fix outline: one `define` macro for the recipe; every variable a target reads in the help line; rename the function `print_usage` and refuse a second `push` argument; name both forms in the map.
  - Also: tools/run_state.sh, docs/codebase-map.md, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-10

  ## Stale places in the Makefile, CLAUDE.md, the rules script, and carat.rb

  - Where: `Makefile` line 19 (the `SPINEL_REF` comment sends the header regeneration to the toolchain target, not `spinel-header`); `CLAUDE.md` line 21 and `tools/rules.sh` line 34 (the allowed URL is in the shared Spinel checkout recipe, not the toolchain target); the CLAUDE.md buffer text bullet (`LeaveInsert` opens no transaction, it closes the insert session the dispatcher left open); `carat.rb` line 332 (`carat/adapters/indent_guides.rb` missing from the production require graph). Periodic quality at e49f63d.
  - Why it matters: each sends a reader to the wrong place, and the require graph header says every file is pulled in once.
  - Fix outline: correct each sentence and add the require. Queue item: `docs-index`.
  - Also: CLAUDE.md, carat.rb, tools/rules.sh, carat/adapters/indent_guides.rb
  - Category: pipeline
  - Added: 2026-11-10

  ## The analysis budget warns on every build and passes a non-numeric rounds value

  - Where: `Makefile:78` (22 to 26 s and `ANALYSIS_MS` 45000, also `docs/architecture.md` line 346, against 39.0 s and 92.3 s at #95); `tools/analysis_budget.sh:67` (the rounds test errors and passes on a non-number). Periodic quality at 9a92265.
  - Why it matters: a warning on every build carries no signal, and a broken figure passes.
  - Fix outline: refresh the threshold per root, and refuse a non-numeric value with a case. Queue item `run-budgets-tidy`.
  - Also: docs/architecture.md, tools/analysis_budget.sh
  - Category: pipeline
  - Added: 2026-11-10

  ## Docs drift found at bd86828

  - Where: `Makefile:385` and :389 (the tools-test help omits the scanner and the pull request scan; docs-lint omits secrets); `README.md:15` (no `make spinel-rev` row); `docs/codebase-map.md:331`, 360, 421 (Selection, Layout, ExTable methods missing; `HistoryCommandHandler.digits?` listed public). Periodic quality.
  - Why it matters: agents plan from these documents.
  - Fix outline: correct each. Queue item `docs-index`.
  - Also: README.md, docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-11

  ## The toolchain checkout's git config is unchecked

  - Where: `Makefile:145` (`spinel_checkout` runs git in `tmp/.spinel`), linked writable into check clones at `tools/run_state.sh:529`. Periodic security Low (4) at d0d783c.
  - Why it matters: a stage can plant `core.fsmonitor` in `tmp/.spinel/.git/config` that the next `make toolchain` or `spinel-header` runs.
  - Fix outline: run its git with `GIT_CONFIG_GLOBAL=/dev/null` and refuse a `RISKY_CONFIG` key in that config, or stop linking `tmp/.spinel` into the check clone. Queue item `check-runner-safety`.
  - Also: tools/run_state.sh
  - Category: security
  - Added: 2026-11-11

  ## delivery-speed quality advisory at Makefile:398

  - Where: `Makefile:398`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: the check help still calls CHECK_STAGES everything a push needs, while a push now needs FAST_STAGES and CI runs the rest.
  - Fix outline: call it every stage, the checker's and CI's.
  - Category: pipeline
  - Added: 2026-11-11

  ### The development compile is copied in three targets

  - Location: Makefile:245, :279, :336 (sprint-4 sweep, quality advisory).
  - Why: dev-build, test-build, and bench-budget repeat SP_TIMING, the timing filter, the failure message, and UNIT_SUMMARY.
  - Fix: one define dev_compile called by the three.
  - Category: pipeline
  - Added: 2026-11-14

  ### toolchain-clean removes all of tmp

  - Location: Makefile:182 (sprint-4 sweep, quality advisory).
  - Why: `rm -rf tmp` also deletes linked worktrees and tmp/scout, leaving stale worktree records, against its help text.
  - Fix: remove SPINEL_SRC and PREFIX only, or run git worktree prune after.
  - Category: pipeline
  - Added: 2026-11-14

  ### make help and tool headers drift from the code

  - Location: Makefile:454 and :379, tools/tools_test.sh:2-12, tools/docs_lint.sh:19, tools/gates.sh:36 and :62, tools/run_state.sh:137 (sprint-4 sweep, quality advisory).
  - Why: help omits ten variables and three tested scripts; docs_lint says 1 to 5 sprint items where it accepts 0 to 5; gates omits FAST_STAGES; run_state's usage splits the review-due entry around ci-stages and tokens.
  - Fix: correct each text.
  - Also: tools/tools_test.sh, tools/docs_lint.sh, tools/gates.sh, tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-14

  ### Makefile:317 the Spinel warning recipe is repeated in every compile target

  - Where: Makefile:317, and the build, test-one, bench, types, and gen-config targets, with near copies in dev-build, test-build, and bench-budget.
  - Why: the same capture-stderr, keep-status, copy-back, fail-on-status, check recipe is copied target by target, so a fix to one copy drifts from the others (quality advisory, duplication).
  - Fix: one script mode, for example sh tools/spinel_warnings.sh run LABEL LOG -- CMD..., keeping the status and the check in one place.
  - Also: tools/spinel_warnings.sh
  - Category: pipeline
  - Added: 2026-11-15

  ### Makefile:248 make build no longer streams the standard error of spin build

  - Where: Makefile:248, the build target.
  - Why: make build now holds all of spin build's standard error until it exits, so Spinel and cc errors of the minute-long release build no longer stream and an interrupted build shows none (quality advisory, behavior).
  - Fix: tee standard error into BUILD_LOG while keeping spin's status.
  - Category: pipeline
  - Added: 2026-11-15

  ### Makefile:87 BUILD_BINS lists the binaries by hand

  - Where: Makefile:87.
  - Why: BUILD_BINS spells out build/bin/carat-gen-config beside GEN_CONFIG_BIN and lists the binaries by hand while spin build compiles every bin/*.rb, so a new bin/*.rb that warns keeps its binary and a second make build passes silently (quality advisory, duplication and drift).
  - Fix: BUILD_BINS ?= $(patsubst bin/%.rb,build/bin/%,$(wildcard bin/*.rb)) and GEN_CONFIG_BIN built from it or the reverse.
  - Category: pipeline
  - Added: 2026-11-15

  ### make snapshots ignores a crashing test

  - Location: Makefile:303. Sprint-6 sweep, quality. Queue item `tools-docs-tidy`.
  - Why: the runner's exit status per test is ignored, so a crash's output becomes its snapshot with only a manual diff review before a commit.
  - Fix outline: note each nonzero exit and exit 1 after the loop.
  - Category: pipeline
  - Added: 2026-11-15

  ### make types leaves build/carat.rbs that breaks every later compile

  - Location: Makefile types target, build/carat.rbs read by spin --rbs
  - Why: after make types, every later Spinel compile reads the stale build/carat.rbs and fails until the file is deleted
  - Fix: write the types output outside the path spin reads, or delete it at the end of the target, with a tools_test case
  - Category: pipeline
  - Added: 2026-11-15

  ### Spinel warnings print twice in each guarded compile target

  - Location: Makefile:254, and the build, dev-build, test-build, test-one, bench, bench-budget, types, and gen-config targets (sprint-7 review, quality, shell output).
  - Why: each guarded target echoes its whole log to standard error, then tools/spinel_warnings.sh check prints the same warning lines again, so every Spinel warning shows twice and a reader counts it twice.
  - Fix outline: leave the warning lines out of the echoed log, or have check print only its summary line. Queue item `tools-docs-tidy`.
  - Also: tools/spinel_warnings.sh
  - Category: pipeline
  - Added: 2026-11-15

  ### The Makefile comment on the CI stages reads unclearly

  - Location: Makefile:122
  - Why: the comment 'Every other stage runs once, in CI, on every pull request, but build on main.' reads unclearly (quality advisory, ci-time-tidy-b).
  - Fix: '... on every pull request, except build, which runs on a push to main (.github/workflows/main.yml).'
  - Also: .github/workflows/main.yml
  - Category: pipeline
  - Added: 2026-11-16

  ### toolchain-clean deletes every lane worktree under tmp

  - Location: Makefile:203; docs/architecture.md:33; README.md:21 (sweep, quality, blocking).
  - Why: toolchain-clean runs rm -rf tmp, which also deletes each stopped delivery's worktree tmp/.lane-CHANGE (uncommitted work kept for its resume), tmp/.merge-gates, the review worktrees, and tmp/scout, leaving dangling worktree records; it ignores the SPINEL_SRC and PREFIX overrides the architecture says it honors.
  - Fix outline: remove only "$(SPINEL_SRC)" and "$(PREFIX)", and say so in its help line and README.md:21.
  - Also: docs/architecture.md, README.md
  - Category: pipeline
  - Added: 2026-11-17

  ### The tools-test help line omits four scripts

  - Location: Makefile:433 (sweep, quality).
  - Why: it leaves out open_pr.sh, scan_text.sh, pr_scan.sh, and rules.sh.
  - Fix outline: name them, or say every script under tools/.
  - Category: pipeline
  - Added: 2026-11-17

  ### .PHONY leaves out metrics and metrics-compare (sprint-16 sweep quality)

  - Location: Makefile:510 (targets at :389, :393).
  - Why: a file named metrics would quietly stop make metrics.
  - Fix outline: add both targets to .PHONY.
  - Category: pipeline
  - Added: 2026-11-18

  ### The grep scenario runs twice in the fast stages
  - Location: Makefile:387 (bench-budget), tools/metrics.sh (measure)
  - Why: make bench-budget prints the grep scenario's figures and make metrics now measures the same scenario at the same keys, so each check spends the grep runs over 150,000 lines twice.
  - Fix: drop the grep line of bench-budget, since make metrics records and compares the figure, and update its help text, the map, and the Makefile's stage notes.
  - Also: tools/metrics.sh
  - Category: pipeline
  - Added: 2026-11-20

  ### The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory)
  - Location: Makefile:139 and :140 (`OPENSPEC_PACKAGE`), tools/spec_validate.sh:18, tools/agent_guard.sh:902; the design's residual-risk sentence (archived design.md:11, tasks.md:22).
  - Why: pinning `@fission-ai/openspec@2.1.1` fixes only the top-level package; with no lockfile, npx resolves the package's dependency ranges afresh on a cold cache, so a hijacked dependency of OpenSpec could still run code in the contributor or checker session that holds the push credentials. Reported at d388c4a, again at ee4ce6c (which added CLAUDE.md as a fourth place the pin must match, no lockfile), and at d005798 (which only reworded the design to say the risk is recorded for a later change); this entry is that record.
  - Fix: commit a package.json and a package-lock.json with integrity hashes for OpenSpec under tools/, install it with `npm ci --ignore-scripts`, and run the installed binary instead of npx in the Makefile, tools/spec_validate.sh, the guard's allowlist, and CLAUDE.md's OpenSpec line, keeping the tools-test pin comparison over the new form.
  - Also: tools/spec_validate.sh, tools/agent_guard.sh, CLAUDE.md
  - Category: security
  - Added: 2026-11-20

  ### Makefile:212: spinel-rev resolves a branch or tag name though SPINEL_REF (sprint-22 sweep quality)

  - Location: `Makefile:212`
  - Why: spinel-rev resolves a branch or tag name though SPINEL_REF is a pinned commit, and prints nothing with exit 0 when ls-remote finds no ref, leaving CI an empty cache key
  - Fix: drop the branch path (speculative), or fail on an empty answer
  - Category: pipeline
  - Added: 2026-11-20

  ### Makefile:440: the tools-test help lists the scripts it tests but (sprint-22 sweep quality)

  - Location: `Makefile:440`
  - Why: the tools-test help lists the scripts it tests but leaves out tools/open_pr.sh, tools/scan_text.sh, tools/pr_scan.sh, and tools/rules.sh, which tools_test.sh covers
  - Fix: name them, or say every script under tools/
  - Also: tools/open_pr.sh, tools/scan_text.sh, tools/pr_scan.sh, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-20

  ### Makefile:140: the OpenSpec version 2.1.1 is spelled out in four (sprint-22 review quality)

  - Location: `Makefile:140`
  - Why: the OpenSpec version 2.1.1 is spelled out in four files (Makefile OPENSPEC_PACKAGE, tools/spec_validate.sh:18, tools/agent_guard.sh:902, CLAUDE.md:194) and kept equal only by a tools test (one way to do each thing)
  - Fix: have make spec-validate pass OPENSPEC_CMD built from $(OPENSPEC_PACKAGE) so spec_validate.sh needs no literal, leaving only the guard and CLAUDE.md to mirror it
  - Also reported: sprint-22 sweep note 20 (tools/spec_validate.sh:18)


  none
  - Also: tools/spec_validate.sh, tools/agent_guard.sh, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-20

  ### toolchain-clean deletes every lane worktree under tmp (sprint-24 sweep quality)

  - Location: `Makefile:209`
  - Why: `rm -rf tmp` deletes the kept worktrees of stopped runs with their uncommitted work, the review and merge-gate worktrees, and the scout packs, leaves stale worktree records, and ignores the SPINEL_SRC and PREFIX overrides `docs/architecture.md` section 2 promises.
  - Fix: remove `$(SPINEL_SRC)` and `$(PREFIX)` only and correct the README row and the help line.
  - Also: docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-21

  ### The command-line popup's allocation budget is measured, not gated
  - Location: Makefile `bench-budget`, bench/keys.rb `cmdline-tab`
  - Why: `bench-budget` fails only on `lh`; the popup scenario measured 79.5 objects per key, under the budget of 100, but a later change could raise it unnoticed.
  - Fix: add `sh bench/run.sh --budget cmdline-tab $(ALLOC_BUDGET)` to `bench-budget`, with the CLAUDE.md line the Makefile rule asks for.
  - Also: bench/keys.rb, bench/run.sh, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-21

  ### toolchain-clean runs rm -rf tmp, which also deletes every at Makefile:209 (sprint-26 sweep quality, note 1)

  - Location: Makefile:209
  - Why: toolchain-clean runs rm -rf tmp, which also deletes every delivery lane worktree tmp/.lane-<change> (kept on a stop, with its uncommitted work), the review and merge-gate worktrees, and the scout packs, leaving stale git worktree records, while its help line, the README, CLAUDE.md, and docs/architecture.md section 2 say it removes the Spinel checkout and the toolchain; it also misses an overridden SPINEL_SRC or PREFIX
  - Fix: rm -rf "$(SPINEL_SRC)" "$(PREFIX)" only (plus any cache it owns), and keep the help line and README row saying exactly that
  - Also: CLAUDE.md, docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-22

  ### The lh maximum of 100 is four times its figure of 25.0
  - Location: `Makefile:25` (`ALLOC_BUDGET`), `bench/run.sh --budget lh`.
  - Why: the picker maxima fail a doubled figure, but the cursor scenario's maximum would pass one doubled twice (25.0 to 50.0, even to 99), so a regression of the cursor scenario's allocations goes unseen up to 4 times.
  - Fix: lower `ALLOC_BUDGET` to about 40 (1.6 times the figure) in a change that also reads the recorded figures of `lh` over several runs.
  - Also: bench/run.sh
  - Category: pipeline
  - Added: 2026-11-22

  ### grep is printed by bench-budget without a maximum
  - Location: `Makefile` (`bench-budget`, the last `bench/run.sh grep` line), `bench/run.sh`.
  - Why: grep allocates 774.4 objects a key in each recent measurement and has no budget, so a doubled figure passes, as the float, finder, and palette figures no longer do.
  - Fix: add `grep:1200` to `PICKER_BUDGETS` (about 1.6 times 774.4), run at 20 and 120 keys as the line does now, and drop the printing-only line or keep it for the time per key.
  - Also: bench/run.sh
  - Category: pipeline
  - Added: 2026-11-22

  ### The finder budget adds about 25 seconds to bench-budget
  - Location: `Makefile` (`bench-budget`, `PICKER_BUDGETS`), `bench/keys.rb` (`FINDER_FILES`, 10,000).
  - Why: the finder scenario builds a 10,000-file fixture for each run, and `--budget` runs it twice at the development flags, which is the longest part of the stage.
  - Fix: run the finder budget at a smaller file count through an environment variable of `bench/keys.rb` and keep the full count for `make bench`, after checking that the allocations per key at that count match the full one.
  - Also: bench/keys.rb
  - Category: pipeline
  - Added: 2026-11-22

  ### make toolchain-clean removes every kept lane worktree at Makefile:213 (sprint-28 sweep quality, note 1)

  - Location: Makefile:213; README.md:11, :21; docs/architecture.md:33
  - Why: `rm -rf tmp` removes each `tmp/.lane-CHANGE` kept on a stop with its uncommitted work, the review worktrees, and leaves dangling git worktree records; it ignores the SPINEL_SRC and PREFIX overrides, while the README and architecture say it removes the two toolchain directories only.
  - Fix: remove only SPINEL_SRC and PREFIX; correct the help line and README.md:21.
  - Also: README.md, docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-22

  ### Makefile help and names lag the targets at Makefile:445 (sprint-28 sweep quality, notes 48, 49, 50)

  - Location: Makefile:29, :332, :445, :520
  - Why: tools-test help names a subset of what tools_test.sh covers; the Variables line omits ALLOC_BUDGET, PICKER_BUDGETS, SCENARIOS, BASE_METRICS, TIME_TOLERANCE; test-one spells ONE_DIR seven times; PICKER_BUDGETS holds lh-float, not a picker.
  - Fix: list them; one ONE_BIN variable; rename to SCENARIO_BUDGETS with the help, ci.yml comment, and tools case.
  - Category: pipeline
  - Added: 2026-11-22

  ### A Spinel bump or Makefile build flag change skips the benchmark agent
  - Location: `.claude/workflows/deliver-change.js` (`benchWithoutRuby`) and `tools/lane_facts.sh` (the `ruby` fact)
  - Why: the brief names only `carat/`, `bin/`, `bench/`, `config/`, and `carat.rb` as Ruby code, so a diff of the `Makefile` (`SPINEL_REF`, build flags) or `tools/spinel/` alone reads `ruby no` and records the bench review with no agent, though a new compiler or flag can change allocations and rounds; CI's metrics stage still compares them on the pull request.
  - Fix: add `Makefile`, `tools/spinel/`, and `tools/metrics.sh` to the pattern of the `ruby` fact (and its tools-test cases), or keep the gate when the `Makefile` diff touches `SPINEL_REF`.
  - Also: .claude/workflows/deliver-change.js, tools/lane_facts.sh, carat.rb, tools/metrics.sh
  - Category: pipeline
  - Added: 2026-11-23


  ### toolchain-clean runs rm -rf tmp, which removes every lane worktree at Makefile:213 (sprint-32 sweep quality, note 4)
  - Location: Makefile:213
  - Why: toolchain-clean runs rm -rf tmp, which removes every lane worktree tmp/.lane-<change> (kept on a stop with its work), the review worktrees, and tmp/.merge-gates, leaving their git worktree entries dangling, and ignores the SPINEL_SRC and PREFIX overrides, while README.md:11 and docs/architecture.md:33 say it removes the two toolchain directories
  - Fix: rm -rf "$(SPINEL_SRC)" "$(PREFIX)" and correct the help line and the README table row
  - Category: quality

  ### make doctor fails without node and checks neither git nor at Makefile:228 (sprint-32 sweep quality, note 16)
  - Location: Makefile:228
  - Why: make doctor fails without node and checks neither git nor curl, while CLAUDE.md Stack and docs/architecture.md:33 say a clone needs a C compiler, make, git, and curl
  - Fix: check git, curl, and make, and either document node as the tools-test js dependency or report it as optional
  - Category: quality

  The queue line, whole, from docs/queue-backlog.md Pool item 9, whose second item, `tools-bugs`, leaves the queue (the line kept with `ci-trust-lows` alone):
  "9. `ci-trust-lows` (sweep Lows 1 to 3, its ci_scope.sh:99 part planned into docs/sprints/sprint.20261203T225535Z.md), `tools-bugs` (its Makefile:209 part, sweep 1; its open_pr.sh:138, metrics.sh:110, and spec_validate.sh:26 parts planned into the same sprint) (T1, estimated medium each, critical b, reason: one guard edit at a time)."

## Task 5: The architecture's backlog is triaged against the rewritten architecture and its live entries fixed

- Source: docs/backlog/docs/architecture.md.md (30 entries)
- Heading: ## The architecture lists only some of OpenFile's responses; ## The architecture omits the global marks from the splice; ## Section 11 names only some of the documents and no agent or CI directory; ## The architecture gives the plugin API as 2.0; ## The architecture's InputController and FramePresenter bullets omit the start screen; ## Section 7 of the architecture omits startscreen and reducedmotion; ## The roadmap asks for a CRuby sample plugin; ## The architecture names no float; ## The architecture omits the language service start, trusted roots, and the writer thread; ## Architecture section 4 names no completion domain object; ## The architecture's RequestDefinition line was reworded out of scope; ## The architecture's hover sentence reads as a wait for idle; ## Roadmap item 10 lost the changes that delivered it; ## Vim messages are spelled in several files; ## The architecture's group example names a bound prefix; ## The architecture's Options and :set lines drift; ## Architecture section 10 omits the map method-list lint rule; ## Docs drift: option list, UI group count, a doubled map entry, run-together parentheticals; ### Floats have no place in the architecture (architecture-review M4); ### docs/architecture.md:29 the Makefile statement is still contradicted by the Makefile; ### docs/architecture.md:174 the ex command list still omits registered commands; ### docs/architecture.md:180 the (planned) markers do not cite their roadmap item; ### docs/architecture.md:271 the one-shot runner is marked as future twice; ### The architecture's section 10 omits the Spinel warning gate; ### The ProcessPort row still names capture(argv); ### The architecture names no one-shot ProcessRunner path (sprint-13 quality); ### The architecture's Options entry and scope list drift from the code (sprint-18 sweep quality); ### The TerminalPort row rewords main's Driver and Test double cells; ### docs/architecture.md:331: says the plugin API is 2.9 in PluginApi::VERSION, but (sprint-22 sweep quality); ### docs/architecture.md stood over its docs-lint budget on main
- Where: docs/architecture.md:1 to :444 (444 lines at 522f852), its sections :5 (1. Goals and non-goals), :30 (2. Runtime and compiler), :50 (3. Clean Architecture layers), :99 (4. Entities), :159 (5. Use cases), :198 (6. Ports), :219 (7. Configuration and key maps), :255 (8. Interface adapters and drivers), :286 (9. Plugins), :339 (10. Testing strategy), :361 (11. Repository layout), :405 (12. Roadmap), :427 (13. Decisions and alternatives); the entries cite :29 to :398 and section numbers as of their writing; the architecture sprint (docs/sprints/sprint.20261203T120216Z.md) rewrites the file first, by feature, renumbering its sections and moving detail to docs/codebase-map.md, docs/conventions.md, and docs/spinel-notes.md, so the entries are read against the rewritten file on main at delivery; test/lint.rb:889 (ARCHITECTURE) and :945 to :955 (the port table rule of section 6); tools/docs_lint.sh:57 (the architecture's budget of 90,000 bytes)
- Accepted when: each of the 30 entries is accounted for in the change's tasks.md and design: every entry whose text the rewrite removed or replaced closed as gone, naming the architecture-and-map change, and an entry the rewrite fixed closed citing its row; every live entry re-pointed in the design at the rewritten file's lines and sections; every live entry fixed test first, a test/lint.rb row (the port table rule, or a rule the rewrite added) or a docs-lint row in tools/tools_test.sh that fails before its fix, or, for prose no rule can read, the line quoted before and after in the design; the plugin API version entries fixed once against PluginApi::VERSION; `make docs-lint` and `make check-stage S=test-run` pass, the file within its budget
- Entry: the backlog entries, whole, from docs/backlog/docs/architecture.md.md (30):
  ## The architecture lists only some of OpenFile's responses

  - Where: `docs/architecture.md` section 5.2 (line 171) lists `E37`, `E212`, and `E492` as the responses of the file use cases. Advisory of the periodic quality review at 389c118.
  - Why it matters: `OpenFile` also refuses a directory, a non-regular file, and a file over 64 MiB with `E484` and Vim's messages, and the binding document should say so.
  - Fix outline: name those responses in that line, making room within the document's budget. Queued as `file-access-tidy`.
  - Category: design
  - Added: 2026-11-03

  ## The architecture omits the global marks from the splice

  - Where: `docs/architecture.md` section 4.1 (line 146 at 76fa78b), which says every splice moves the sign layers through `LineSplice.shift_marks`. Quality advisory of `buffer-global`.
  - Why it matters: the splice now moves the buffer's `GlobalMarks` too, so a reader of the section misses why a global finds its marked lines after an edit moved them.
  - Fix outline: name the global marks beside the sign layers in that sentence. Queued in `global-tidy`.
  - Category: design
  - Added: 2026-11-05

  ## Section 11 names only some of the documents and no agent or CI directory

  - Where: the tree of `docs/architecture.md` section 11 (its `docs/` line near line 398), now the stated home of the layout detail `CLAUDE.md` dropped in `docs-currency`. Quality advisory at 13473da.
  - Why it matters: its `docs/` line names 4 of the 12 documents, one of them, `plugin-protocol.md`, not yet written, and the tree omits `.claude/`, `.github/`, and `dist/`, so neither file lists where the documents, the agents, and CI live.
  - Fix outline: list the documents and the `.claude/`, `.github/`, and `dist/` directories in the tree, or have the Layout section of `CLAUDE.md` point to the map for `docs/`.
  - Also: CLAUDE.md
  - Category: design
  - Added: 2026-11-05

  ## The architecture gives the plugin API as 2.0

  - Where: the plugin API version sentence of `docs/architecture.md` (line 321 at `theme-tokens`) and its `syntax_group` and `tokenize` bullets near lines 295 to 296, while `carat/plugin_api.rb` (line 12) and `docs/plugins.md` (line 23) give 2.3 at 803fe6e. Periodic quality at 4c65f4e and 803fe6e. Raised again at 38628bb (periodic quality). Queued in `architecture-drift`.
  - Why it matters: the binding architecture lists changes only through 1.3 and misses 2.1's file-icon groups in `syntax_group` and tokens and a scratch buffer's syntax named after its plugin, 2.2's `set_segment` and `PluginApi::FileIcons`, and 2.3's floats (`open_float`, `move_float`, `close_float`, `FloatOptions`), so a plugin author reading it targets an older API.
  - Fix outline: say 2.3 and add the 2.1, 2.2, and 2.3 additions to the version sentence and to the `syntax_group`, `tokenize`, and window request bullets, within the file's budget.
  - Also: carat/plugin_api.rb, docs/plugins.md
  - Category: design
  - Added: 2026-11-05

  ## The architecture's InputController and FramePresenter bullets omit the start screen

  - Where: the binding `InputController` and `FramePresenter` bullets of `docs/architecture.md` (lines 247 and 252 at `start-screen`); only the `TerminalPort` row (line 198) was updated. Periodic quality at 5ac9674.
  - Why it matters: the controller now shortens its read timeout for the next frame, advances the start screen in `tick`, and dismisses it on a key, and the presenter paints `StartArt` over the current window and repaints every row after it, none of which the binding document says.
  - Fix outline: one clause in each bullet, within the file's budget.
  - Category: design
  - Added: 2026-11-05

  ## Section 7 of the architecture omits startscreen and reducedmotion

  - Where: the flag options of the option scope in section 7 of `docs/architecture.md` (line 236 at 5b128b5), while `config/default.caratrc` (lines 31 and 32), `README.md` (line 66), and `docs/compatibility.md` carry both. Periodic quality at 5b128b5.
  - Why it matters: the binding document lists fewer options than the code accepts, so a change planned from it misses two.
  - Fix outline: add both to the flag list within the file's budget, beside the start-screen bullets.
  - Also: config/default.caratrc, README.md, docs/compatibility.md
  - Category: design
  - Added: 2026-11-05

  ## The roadmap asks for a CRuby sample plugin

  - Where: roadmap item 13 of `docs/architecture.md` (line 405 at 5b128b5), and line 314, which invites CRuby process plugins. Periodic quality at 5b128b5.
  - Why it matters: the hard rules forbid running or testing anything with a CRuby interpreter, so the item cannot be delivered as written.
  - Fix outline: make the sample a Spinel-compiled program or a shell script, and say CRuby process plugins are the author's choice, never built or tested here.
  - Category: design
  - Added: 2026-11-05

  ## The architecture names no float

  - Where: `docs/architecture.md` at 803fe6e: the Window, Layout, TabPage bullet (line 129), the Frame bullet (line 130), section 5.3 (line 177), and the ArrangeView bullet (line 178). Periodic quality advisory.
  - Why it matters: the binding architecture omits `FloatSpec`, `FloatWindow`, `FloatLayer`, `TabPage#window` answering the focused float first, `OpenFloat`, `CloseFloat`, float placement, and the float key.
  - Fix outline: add the three entities to section 4, the two use cases and the placement to section 5.3, and the key to the Frame bullet, within the file's budget. Queued in `architecture-drift`.
  - Category: design
  - Added: 2026-11-07

  ## The architecture omits the language service start, trusted roots, and the writer thread

  - Where: `docs/architecture.md` at eb63fb4: the section 6 port table (line 203), the section 7 Scopes sentence (line 236), and the service threads bullet (line 268); `docs/codebase-map.md` lines 567 and 577. Periodic quality at eb63fb4.
  - Why it matters: `LanguageServicePort` declares `start`, which `:LspStart` calls, but the table and the map omit it; the Scopes sentence omits `language.trusted_roots`, its word format, and that only the defaults and the user file set it; the bullet names only the reader thread while the code starts a reader and a writer per child.
  - Fix outline: add `start(state)` to the table row and both map lines, `trusted_roots` to the Scopes sentence, and the writer thread to the bullet, within the file's budget. Queued in `architecture-drift`.
  - Also: docs/codebase-map.md
  - Category: design
  - Added: 2026-11-07

  ## Architecture section 4 names no completion domain object

  - Where: `docs/architecture.md:92` (periodic quality at 5722559).
  - Why it matters: `CompletionMenu`, `CompletionItem`, `CompletionList`, and `FuzzyMatch` are missing from Entities though section 5.1 names their use cases.
  - Fix outline: one section 4 bullet for the four within the file's budget, in the queued `architecture-drift` change.
  - Category: design
  - Added: 2026-11-07

  ## The architecture's RequestDefinition line was reworded out of scope

  - Where: `docs/architecture.md` line 180 at 925d759, reworded by `completion-docs` with no connection to completion documentation. Quality advisory in `completion-docs`.
  - Why it matters: an unrelated rewording widens the change and hides what the architecture said before.
  - Fix outline: restore the original sentence and keep only the `CompletionPort` and `ShowCompletionDocs` edits. Queued in `completion-docs-tidy`.
  - Category: design
  - Added: 2026-11-07

  ## The architecture's hover sentence reads as a wait for idle

  - Where: `docs/architecture.md` line 181 at 78078ad, "sends RequestHover's ask and reads the answer when idle". Quality advisory in `quick-docs`.
  - Why it matters: it reads as if the answer waits for idle, while the gateway sends the ask at the next idle tick and reads only the answer to the request in flight.
  - Fix outline: reword it to "which sends RequestHover's ask at the next idle tick and reads only its answer".
  - Category: design
  - Added: 2026-11-07

  ## Roadmap item 10 lost the changes that delivered it

  - Where: item 10 of the roadmap in `docs/architecture.md` line 405 at c59a43d, which now reads `Delivered but go-to-definition (map).`. Quality advisory in `parameter-info`.
  - Why it matters: the other items keep the changes that delivered them, this one drops `lsp-diagnostics` and `diagnostics-display`, and `(map)` does not say what it points to.
  - Fix outline: restore the delivering changes, add `completion`, `quick-docs`, and `parameter-info`, and name go-to-definition as what remains.
  - Category: design
  - Added: 2026-11-07

  ## Vim messages are spelled in several files

  - Where: E477 in `delete_command_handler.rb` line 34, `substitute_command_handler.rb` line 37, `global_command_handler.rb` line 35; E488 in five files; E486, E492, E32, E33, E363, E474, E939 in two or more, at b0dd342. Periodic quality. Queued in the backlog item batch.
  - Why it matters: `docs/architecture.md` section 5 puts a message several use cases need in `Domain::Messages`; copies drift from Neovim's text.
  - Fix outline: constants or builders in `Domain::Messages` called from every site.
  - Raised again as "Eight Vim messages are spelled in more than one file": Where: `KNOWN_REPEATED_MESSAGES` in `test/lint.rb`: E32 (`file_command_handler.rb`, `save_file.rb`), E33 (`vim_pattern.rb`, `substitute_lines.rb`), E474 (`history_command_handler.rb`, `messages_command_handler.rb`), E477 (the delete, global, and substitute command handlers), E484 (`path_info.rb`, `visit_target.rb`, `open_file.rb`), E486 (`find_match.rb`, `substitute_lines.rb`), E488 (`register_count.rb`, `substitute_args.rb`, and the buffer, LspRestart, and LspStart command handlers), E939 (`register_count.rb`, `substitute_lines.rb`). Recorded by `implement-contracts-c`, queued in `messages-tidy`. Why it matters: a wording fix can reach one copy and miss the others; lint refuses a new repeat but keeps these listed. Fix outline: one `Domain::Messages` constant or function per message, called from every file, and the line removed from `KNOWN_REPEATED_MESSAGES` (lint fails on a listed message that no longer repeats).
  - Also: test/lint.rb
  - Category: design
  - Added: 2026-11-07

  ## The architecture's group example names a bound prefix

  - Where: `docs/architecture.md` line 230 at d828abb, the section 7 example. Quality advisory in `discoverability`.
  - Why it matters: the example names `keymap.group <leader>w windows` while the same example binds `keymap.normal <leader>w :w<CR>`, so that prefix is bound and its hints never show, since a bound prefix resolves by `timeoutlen`.
  - Fix outline: name a group for an unbound prefix in the example, such as `keymap.group <leader>f files`.
  - Category: design
  - Added: 2026-11-09

  ## The architecture's Options and :set lines drift

  - Where: `docs/architecture.md` line 113 (the Options bullet) and line 174 (section 5.2), at b76b722. Periodic quality. Queue item `architecture-drift`. Raised again at be4b63a (owner `docs-index`).
  - Why it matters: the bullet lists `wrap` and `clipboard` as members, which are only checked keys of `Options::KINDS`, and omits `theme`, `background`, `syntax_on`, `startscreen`, and `reducedmotion`; section 5.2 lists `setlocal`, which has no handler, and says `:set` handles filetype and syntax only.
  - Fix outline: list the members as `carat/domain/options.rb` declares them, the options `:set` handles, and drop `setlocal` until a handler exists.
  - Also: carat/domain/options.rb
  - Category: design
  - Added: 2026-11-09

  ## Architecture section 10 omits the map method-list lint rule

  - Where: `docs/architecture.md` line 343 at the `implement-contracts-b` change, which lists what `test/lint.rb` checks as the code map's coverage only. Quality advisory of `implement-contracts-b`.
  - Why it matters: the lint test now also checks the map's method lists, so a reader of section 10 misses why a renamed method fails lint.
  - Fix outline: say the code map's coverage and method lists.
  - Also: test/lint.rb
  - Category: design
  - Added: 2026-11-09

  ## Docs drift: option list, UI group count, a doubled map entry, run-together parentheticals

  - Where: `docs/architecture.md:241` omits `jumptab`, `indentguides.char`, `startscreen`, and `reducedmotion`, which `carat/domain/options.rb:82` accepts; `docs/codebase-map.md:493` and `docs/architecture.md:106` say 49 UI groups and `docs/compatibility.md:510` says 41, while `carat/domain/highlight.rb:66-69` has 52; `docs/codebase-map.md:120` lists `EditorState#show` twice; `docs/codebase-map.md:48` runs two parentheticals together. Periodic quality and #102 package advisories at d0d783c.
  - Why it matters: the docs an agent reads disagree with the code.
  - Fix outline: name the options (or point at `docs/compatibility.md`) within the byte budget, say 52 in the three docs, drop the second `show`, merge the parentheticals. Queue item `docs-index`.
  - Also: carat/domain/options.rb, docs/codebase-map.md, docs/compatibility.md, carat/domain/highlight.rb
  - Category: design
  - Added: 2026-11-11

  ### Floats have no place in the architecture (architecture-review M4)

  Location: `docs/architecture.md` sections 4, 5.3, and 8.2; the code has `Domain::FloatWindow`, `Domain::CompletionMenu`, `UseCases::OpenFloat` and `CloseFloat`, `Highlight::FLOAT_LAYER`, and plugin API 2.3 and 2.6. Why: floats carry documentation, definitions, signature help, the finder, the key hints, and the palette, yet the architecture mentions them only in passing, so where a new overlay belongs is not written down. Fix outline: a short paragraph on floats in section 4 (record, group layer, plugin ownership) and section 8.2 (painting order), within the budget by pointing to the map for lists.
  - Category: design
  - Added: 2026-11-15

  ### docs/architecture.md:29 the Makefile statement is still contradicted by the Makefile

  - Where: docs/architecture.md:29, and the section 11 tree line that repeats it.
  - Why: the toolchain target runs git and builds Spinel with make, and doctor and no-cruby run inline shell, so not every target calls spin, spinel, OpenSpec, or a tools/ script as the corrected sentence says.
  - Fix: name the toolchain build among what the targets run, or say most targets call those and the toolchain recipe fetches and builds Spinel.
  - Also: Makefile
  - Category: design
  - Added: 2026-11-15

  ### docs/architecture.md:174 the ex command list still omits registered commands

  - Where: docs/architecture.md:174.
  - Why: the list the design calls corrected leaves out wqa and xa among the file commands, and vnew, bf, and bl among the buffer and window commands, which ExTable DESCRIPTIONS names.
  - Fix: add them, or say the list is a sample and point to docs/compatibility.md for the full set.
  - Also: docs/compatibility.md
  - Category: design
  - Added: 2026-11-15

  ### docs/architecture.md:180 the (planned) markers do not cite their roadmap item

  - Where: docs/architecture.md:180, 374, 379, and 392.
  - Why: the change's design (design.md:20) says planned pieces are marked (planned) with the roadmap item where there is one, but no marker cites its item: FormatBuffer and git_signs are item 14, the plugin gateway and plugin-protocol.md item 13.
  - Fix: append the item number to each marker, or drop that clause from the design.
  - Category: design
  - Added: 2026-11-15

  ### docs/architecture.md:271 the one-shot runner is marked as future twice

  - Where: docs/architecture.md:271, and the layout line at docs/architecture.md:379.
  - Why: 'will run ... (planned)' marks the one-shot runner as future twice, and the edited layout line now sits one column right of the tree's description column.
  - Fix: drop 'will' to match the other (planned) markers and realign the column.
  - Category: design
  - Added: 2026-11-15

  ### The architecture's section 10 omits the Spinel warning gate

  - Location: docs/architecture.md:351, the diagnose bullet of section 10 (sprint-7 review, quality, docs currency).
  - Why: section 10 describes make diagnose and the build machinery but not that a Spinel warning now fails every compile target, nor that diagnose runs Spinel through tools/spinel_warnings.sh because spinel-doctor --quiet hides warnings; only docs/spinel-notes.md says it, and the architecture is binding.
  - Fix outline: one sentence in the diagnose bullet of section 10. Queue item `tools-docs-tidy`.
  - Also: tools/spinel_warnings.sh, docs/spinel-notes.md
  - Category: design
  - Added: 2026-11-15

  ### The ProcessPort row still names capture(argv)
  - Location: docs/architecture.md:213
  - Why: the port takes capture(argv, environment) since #160, so the binding architecture table misstates the port.
  - Fix: name the environment argument in the row.
  - Category: design
  - Added: 2026-11-17

  ### The architecture names no one-shot ProcessRunner path (sprint-13 quality)
  - Location: docs/architecture.md:275, :431; carat/drivers/process_runner.rb:93.
  - Why: the rewritten line names only the language server path and a planned Open3.capture3 formatter, and the table only Open3, while ProcessRunner#capture already runs short commands with spawn and no shell.
  - Fix: name capture as the one-shot path; Open3 stays planned only for a tool needing stdin_data. Queue item `architecture-docs`.
  - Also: carat/drivers/process_runner.rb
  - Category: design
  - Added: 2026-11-17

  ### The architecture's Options entry and scope list drift from the code (sprint-18 sweep quality)
  - Location: `docs/architecture.md:118`, `:245`; `carat/domain/options.rb:40`.
  - Why it matters: the entry names wrap and clipboard as members and omits gt, theme, background, syntax_on, startscreen, reducedmotion, indentguides_char; the scope list omits startscreen, reducedmotion, jumptab, gt, indentguides.char.
  - Fix outline: list the Struct members and the KINDS scopes as the code declares them.
  - Also: carat/domain/options.rb
  - Category: design
  - Added: 2026-11-18

  ### The TerminalPort row rewords main's Driver and Test double cells
  - Location: docs/architecture.md:206 (quality advisory, reported twice, still present at the head)
  - Why: the TerminalPort row's Driver and Test double cells, rewritten in the fix, no longer say how background is answered (AnsiTerminal asks OSC 11 at its first read; FakeTerminal answers unknown) and reword main's unchanged text.
  - Fix: keep main's Driver and Test double cells and append only the background clauses.
  - Category: design
  - Added: 2026-11-20

  ### docs/architecture.md:331: says the plugin API is 2.9 in PluginApi::VERSION, but (sprint-22 sweep quality)

  - Location: `docs/architecture.md:331`
  - Why: says the plugin API is 2.9 in PluginApi::VERSION, but carat/plugin_api.rb:12 is "2.10" and docs/plugins.md:23 says 2.10
  - Fix: update the architecture to 2.10
  - Also: carat/plugin_api.rb, docs/plugins.md
  - Category: design
  - Added: 2026-11-20

  ### docs/architecture.md stood over its docs-lint budget on main
  - Location: docs/architecture.md, the configuration section's trust bullet and the line-check bullet; tools/docs_lint.sh BUDGETS.
  - Why: the merge of the project-file trust fix left the file 8 bytes over its 88064-byte budget, so make docs-lint, a stage of the check, failed for every later change; this change trimmed 9 bytes of wording to get under it.
  - Fix: keep the file under budget by trimming wording at the change that grows it, and have the merge gate run docs-lint on the pull request's head so a budget overrun fails before the merge.
  - Also: tools/docs_lint.sh
  - Category: design
  - Added: 2026-11-22

## Task 6: HandleKey's backlog is triaged after the key-input lows and its live entries fixed

- Source: docs/backlog/carat/use_cases/handle_key.rb.md (30 entries); docs/queue-backlog.md Pool item 10, `domain-names-tidy` (its sweep 11, whose entry is in this file; the line narrowed to 7, 8, 57, 59)
- Heading: ## A multi-key keymap.completion line loads and never fires; ## The completion layer is looked up twice per key and ShowCompletion runs twice per typed character; ## The signature request is passed beside the use case that holds it; ## The signature trigger tests bare key codes; ## HandleKey takes the definition record beside its follower; ## Signature help compares bare key codes; ## HandleKey reaches the plugin UI through the plugins; ## menu-hints quality advisory at carat/use_cases/handle_key.rb:145; ### The timeout path's magic numbers and dead clear; ### A broken key sequence drops a bound shorter prefix; ### Timeout follow-ups beyond hover have no test; ### HandleKey's step and complete drop the queue dispatch returns; ### HandleKey clears a message twice and uses bare codes; ### The signature trigger compares bare key codes (sprint-16 sweep quality); ### HandleKey's queue rule and signature triggers (sprint-18 sweep quality); ### The clear_message inside the list_message? branch is redundant (sprint-20 sweep quality, handle_key.rb:237); ### The signature trigger compares code with the bare numbers 40 and 44 (sprint-20 sweep quality, handle_key.rb:391); ### carat/use_cases/handle_key.rb:259: step (and complete at :284) drops the queue dispatch (sprint-22 sweep quality); ### carat/use_cases/handle_key.rb:237: dead code: the clear_message inside the list_message? branch is (sprint-22 sweep quality); ### carat/use_cases/handle_key.rb:391: magic numbers 40 and 44 for the signature triggers (sprint-22 sweep quality); ### HandleKey clears the message twice and compares bare key codes (sprint-24 sweep quality); ### step clears the message inside the list_message? branch and at carat/use_cases/handle_key.rb:253 (sprint-26 sweep quality, note 5); ### step and complete drop the queue dispatch returns at carat/use_cases/handle_key.rb:275 (sprint-28 sweep quality, note 3); ### Bare byte literals 40 and 44 at carat/use_cases/handle_key.rb:407 (sprint-28 sweep quality, note 4); ### Pasted text in normal and the other modes does nothing; ### paste drops the Outcome of InsertText, which insert_literal reports at carat/use_cases/handle_key.rb:187 (sprint-30 sweep quality, note 6); ### a pasted code skips the pending keys: a typed at carat/use_cases/handle_key.rb:160 (sprint-30 sweep quality, note 7); ### paste does nothing in replace mode, where Neovim overwrites at carat/use_cases/handle_key.rb:182 (sprint-30 sweep quality, note 8); ### step clears the message twice (inside the list_message? branch at carat/use_cases/handle_key.rb:276 (sprint-30 sweep quality, note 9); ### the signature trigger compares key codes with the bare numbers at carat/use_cases/handle_key.rb:430 (sprint-32 sweep quality, note 11)
- Where: carat/use_cases/handle_key.rb:1 to :438 (438 lines at 522f852), :83 (HandleKey), :119 (initialize, 24 keyword collaborators, the signature request and the definition record beside their use cases), :158 (call), :182 (paste, which drops InsertText's Outcome and does nothing outside insert), :202 (follow), :218 (timeout, its magic numbers and dead clear), :249 (lookup), :268 (grammar_mode?), :274 (step, the queue dispatch returns and the clear_message inside the list_message? branch), :315 (completion_key?), :321 (complete), :333 (dispatch), :351 (resume), :396 (replay), :417 (insert_literal), :428 (the signature triggers compared with the bare codes 40 and 44); the entries cite :145 to :430 as of their writing, and :495 and :504 past its end; the security sprint (docs/sprints/sprint.20261203T220600Z.md) task 4, key-input-lows, changes :186 (a pasted newline), :274 (step's queue dispatch returns), :301 (a lone prefix waiting), and :351 first, and moved two headings of this file ("### a pasted newline in insert mode goes through call(state ..." and "### HandleKey#step drops the queue dispatch returns (sprint-24 sweep quality)"), whose duplicates stay here; carat/adapters/editor_assembly.rb (its wiring); test/editor_normal.rb, test/editor_insert.rb, test/editor_lsp.rb (the key path rows)
- Accepted when: each of the 30 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the change that removed it; the duplicates of the security sprint's key-input-lows (step's dropped queue dispatch returns, the paste path) closed citing its rows when that sprint fixed them; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_*.rb row (make test-one T=test/NAME.rb) that fails before its fix: a multi-key keymap.completion line that fires, a broken key sequence keeping a bound shorter prefix, a timeout follow-up beyond hover, a paste in normal and replace mode as Neovim does it; the repeated entries (the bare codes 40 and 44, the double clear_message, and the dropped dispatch returns, each recorded several times) fixed once each, the others closed as its duplicates; `make check-stage S=test-run` and `make bench-budget` pass, `lh`, `j`, and `insert` held
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/handle_key.rb.md (30):
  ## A multi-key keymap.completion line loads and never fires

  - Where: `completion_key?` in `carat/use_cases/handle_key.rb` (line 201 at 334d899) answers only a single-key `:match`, while `Keymap#add_checked` accepts any `keymap.completion` line. Quality advisory in `completion`.
  - Why it matters: a multi-key completion binding, or a single key that also starts a longer one, loads with no reported problem and silently does nothing, against the rule that every configuration problem is reported as `file:line: message`.
  - Fix outline: report such `keymap.completion` lines as `file:line` problems in `add_checked`, with a configuration test row.
  - Category: editor
  - Added: 2026-11-07

  ## The completion layer is looked up twice per key and ShowCompletion runs twice per typed character

  - Where: `carat/use_cases/handle_key.rb` line 166 at cd87445 (`completion_key?` at line 201, then `complete` at line 208, each allocating `[code]`; `insert_literal` line 313, then `call` line 102). Periodic quality at cd87445, again after 5722559.
  - Why it matters: two lookups and two popup refreshes per key on the insert hot path, the line sliced twice.
  - Fix outline: look up once and dispatch that match; run ShowCompletion once per key, and ShowCompletionDocs with it, which `completion-docs` added beside it and which also runs twice per typed character (quality advisory in `completion-docs` at `carat/use_cases/completion/show_completion.rb` line 72 at 925d759). Queued in `completion-tidy`.
  - Also: carat/use_cases/completion/show_completion.rb
  - Category: editor
  - Added: 2026-11-07

  ## The signature request is passed beside the use case that holds it

  - Where: the `signature:` keyword of `HandleKey` in `carat/use_cases/handle_key.rb` line 88 and of `InputController` in `carat/adapters/input_controller.rb` line 48 at c59a43d, while the same constructors read the hover request from its use case (`follow_hover.hover`, `show_hover.hover`). Quality advisory in `parameter-info`.
  - Why it matters: two ways to reach the same kind of shared request in one constructor, so a reader cannot tell which is the rule; the hover entry above asks the opposite direction for hover, so both should end the same way.
  - Fix outline: settle one way for hover and signature together: either drop the `signature:` keywords and read `follow_signature.signature` and `show_signature.signature`, removing their two assembly rows, or pass both requests from `EditorAssembly` as the hover entry proposes.
  - Also: carat/adapters/input_controller.rb
  - Category: editor
  - Added: 2026-11-07

  ## The signature trigger tests bare key codes

  - Where: `carat/use_cases/handle_key.rb` line 336 at c1b3a12. Queued in `signature-tidy`.
  - Why it matters: codes 40 and 44 hide the characters the text already holds.
  - Fix outline: compare the text with ( and , directly.
  - Category: editor
  - Added: 2026-11-09

  ## HandleKey takes the definition record beside its follower

  - Where: `carat/use_cases/handle_key.rb` lines 105 to 129 at fafe59c, which take both `definition:` and `follow_definition:`, where the hover is read as `follow_hover.hover`. Quality advisories in `definitions`.
  - Why it matters: the extra keyword duplicates wiring the follower already holds and widens the constructor and `EditorAssembly`'s call.
  - Fix outline: set `@definition = follow_definition.definition` and drop the keyword from `HandleKey` and `EditorAssembly`, keeping `test/adapters_assembly.rb`'s shared-instance check.
  - Also: test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-10

  ## Signature help compares bare key codes

  - Where: `carat/use_cases/handle_key.rb` line 364, the literals 40 and 44 for `(` and `,`. Periodic quality at 8d8832f, queued in `signature-tidy`. Raised again at ce6abdb (line 379; periodic quality): a private constant beside `MAX_REPLAYS`, membership tested there.
  - Why it matters: bare codes hide which characters trigger signature help.
  - Fix outline: name them as key constants or compare the character.
  - Category: editor
  - Added: 2026-11-10

  ## HandleKey reaches the plugin UI through the plugins

  - Where: `carat/use_cases/handle_key.rb` line 117, which takes the shared `PluginUi` through `plugins.plugin_ui` instead of a `plugin_ui:` keyword from `EditorAssembly`, and keeps it with no reader. Quality review of `file-finder`.
  - Why it matters: unlike `palette:`, `signature:`, and the other shared records, `test/adapters_assembly.rb` cannot check that `HandleKey` holds the one instance.
  - Fix outline: pass `plugin_ui:` from `EditorAssembly`, add a reader, and check it in `test/adapters_assembly.rb`.
  - Also: test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-10

  ## menu-hints quality advisory at carat/use_cases/handle_key.rb:145

  Location: `carat/use_cases/handle_key.rb:145`. Why: one way to do each thing; `HandleKey` still guards with `@key_hints.showing?` before `HideKeyHints#call`, which checks `showing?` itself, while `ShowKeyHints` now calls it with no guard. Fix outline: call `@hide_key_hints.call(state)` without the guard, so the check lives only in `HideKeyHints`.
  - Category: editor
  - Added: 2026-11-14

  ### The timeout path's magic numbers and dead clear

  - Location: carat/use_cases/handle_key.rb:378 and :224 (sprint-4 sweep, quality advisory).
  - Why: `code == 40 || code == 44` spells ( and , as numbers; clear_message inside the list_message? branch repeats the unconditional call at :227.
  - Fix: named constants; drop the inner call.
  - Category: editor
  - Added: 2026-11-14

  ### A broken key sequence drops a bound shorter prefix

  - Location: carat/use_cases/handle_key.rb:253, the timeout comment at :166. Sprint-6 sweep, quality. Queue item `input-core-tidy`.
  - Why: when pending keys stop matching, or time out at a prefix, every pending key is dropped even when a shorter prefix is bound (with `a` bound beside `abc`, typing `abx` loses the `a` action), where Vim fires the longest bound prefix and replays the rest.
  - Fix outline: dispatch the longest bound prefix and push the remaining keys back on the queue, with a table test in test/editor_leader.rb.
  - Also: test/editor_leader.rb
  - Category: editor
  - Added: 2026-11-15

  ### Timeout follow-ups beyond hover have no test

  - Location: `carat/use_cases/handle_key.rb:198` (the timeout path) and `test/editor_leader.rb`.
  - Why: the timeout now also runs the completion, definition, and palette follow-ups, but only the hover follow-up has a test, so a regression in the others would pass; quality advisory from core-correctness.
  - Fix: add a timeout row in which a resolved binding closes or refreshes the completion menu or the palette.
  - Also: test/editor_leader.rb
  - Category: editor
  - Added: 2026-11-15

  ### HandleKey's step and complete drop the queue dispatch returns
  - Location: carat/use_cases/handle_key.rb:252, :277 (dispatch 281-286)
  - Why: dispatch says the caller assigns its returned queue because of the open Spinel pitfall on appends to a passed empty array; a remap reached in timeout's step loop, whose queue began as a [] literal, may lose its keys. Folded into input-core-tidy.
  - Fix: keep the replay queue in one instance field cleared per call and timeout.
  - Category: editor
  - Added: 2026-11-17

  ### HandleKey clears a message twice and uses bare codes

  - Location: carat/use_cases/handle_key.rb:230, :384 (sweep, quality).
  - Why: the list_message? branch clears a message line 233 clears anyway; :384 uses the bare codes 40 and 44 for ( and ,.
  - Fix outline: drop the first clear and name the two codes.
  - Category: editor
  - Added: 2026-11-17

  ### The signature trigger compares bare key codes (sprint-16 sweep quality)

  - Location: carat/use_cases/handle_key.rb:384 (code == 40 || code == 44).
  - Why: magic numbers for ( and , hide what triggers parameter info.
  - Fix outline: name them as constants in Key or as private constants.
  - Category: editor
  - Added: 2026-11-18

  ### HandleKey's queue rule and signature triggers (sprint-18 sweep quality)
  - Location: `carat/use_cases/handle_key.rb:259`, `:284`, `:391`.
  - Why it matters: `dispatch` says its caller must assign the returned queue, yet `step` and `complete` discard it; `code == 40 || code == 44` are unnamed.
  - Fix outline: state the rule once and apply it, or narrow the comment; named constants for ( and ,.
  - Category: editor
  - Added: 2026-11-18

  ### The clear_message inside the list_message? branch is redundant (sprint-20 sweep quality, handle_key.rb:237)

  - Location: `carat/use_cases/handle_key.rb:237`
  - Why: the clear_message inside the list_message? branch is redundant: line 240 clears the message unconditionally
  - Fix: keep only the early return for CR and Space in that branch
  - Merged: ### Step calls state.clear_message twice when a list message shows (sprint-20 sweep quality, handle_key.rb:237)
  - Location: `carat/use_cases/handle_key.rb:237`
  - Why: step calls state.clear_message twice when a list message shows (lines 237 and 240)
  - Fix: drop the first call and keep the early return for CR and Space
  - Category: editor
  - Added: 2026-11-19

  ### The signature trigger compares code with the bare numbers 40 and 44 (sprint-20 sweep quality, handle_key.rb:391)

  - Location: `carat/use_cases/handle_key.rb:391`
  - Why: the signature trigger compares code with the bare numbers 40 and 44
  - Fix: name them (a private SIGNATURE_TRIGGERS constant or Key constants for ( and ,)
  - Merged: ### The magic numbers 40 and 44 stand for (sprint-20 sweep quality, handle_key.rb:391)
  - Location: `carat/use_cases/handle_key.rb:391`
  - Why: the magic numbers 40 and 44 stand for ( and ,
  - Fix: name them (a private_constant list of signature trigger codes) as the comment above describes them
  - Category: editor
  - Added: 2026-11-19

  ### carat/use_cases/handle_key.rb:259: step (and complete at :284) drops the queue dispatch (sprint-22 sweep quality)

  - Location: `carat/use_cases/handle_key.rb:259`
  - Why: step (and complete at :284) drops the queue dispatch returns, while the comment at :288-292 says the caller must assign it because Spinel loses appends to an array created as []; timeout and dispatch itself assign it
  - Fix: assign queue = dispatch(...) in step and complete (or reword the contract to say when in-place is safe) so the three callers agree
  - Category: editor
  - Added: 2026-11-20

  ### carat/use_cases/handle_key.rb:237: dead code: the clear_message inside the list_message? branch is (sprint-22 sweep quality)

  - Location: `carat/use_cases/handle_key.rb:237`
  - Why: dead code: the clear_message inside the list_message? branch is repeated unconditionally at :240
  - Fix: keep only the early return in the branch
  - Category: editor
  - Added: 2026-11-20

  ### carat/use_cases/handle_key.rb:391: magic numbers 40 and 44 for the signature triggers (sprint-22 sweep quality)

  - Location: `carat/use_cases/handle_key.rb:391`
  - Why: magic numbers 40 and 44 for the signature triggers ( and ,
  - Fix: name them (Key constants or a private SIGNATURE_TRIGGERS) as Key::CR and Key::SPACE are named
  - Category: editor
  - Added: 2026-11-20

  ### HandleKey clears the message twice and compares bare key codes (sprint-24 sweep quality)

  - Location: `carat/use_cases/handle_key.rb:236`, `:391`
  - Why: the list-message path calls `state.clear_message` twice, and line 391 compares with bare 40 and 44.
  - Fix: clear once and name the `(` and `,` codes as constants.
  - Category: editor
  - Added: 2026-11-21

  ### step clears the message inside the list_message? branch and at carat/use_cases/handle_key.rb:253 (sprint-26 sweep quality, note 5)

  - Location: carat/use_cases/handle_key.rb:253
  - Why: step clears the message inside the list_message? branch and again on the next line, so the inner clear_message is dead
  - Fix: drop the inner call and keep the early return
  - Category: editor
  - Added: 2026-11-22

  ### step and complete drop the queue dispatch returns at carat/use_cases/handle_key.rb:275 (sprint-28 sweep quality, note 3)

  - Location: carat/use_cases/handle_key.rb:275, :300, :306; docs/spinel-notes.md
  - Why: dispatch says its caller must assign the returned queue because appends to an array created as [] can be lost on the pinned Spinel, and the cited pitfall is not in docs/spinel-notes.md; a remap replayed after a timeout relies on the in-place unshift.
  - Fix: a test of a key-sequence binding that replays another after a timeout, then thread the queue through step or correct the comment and add the pitfall.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-22

  ### Bare byte literals 40 and 44 at carat/use_cases/handle_key.rb:407 (sprint-28 sweep quality, note 4)

  - Location: carat/use_cases/handle_key.rb:407
  - Why: 40 and 44 stand for `(` and `,` with no name.
  - Fix: private constants or Key constants.
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### the signature triggers are the bare code points 40 at carat/use_cases/handle_key.rb:407 (sprint-26 sweep quality, note 6)
  - Location: carat/use_cases/handle_key.rb:407
  - Why: the signature triggers are the bare code points 40 and 44, and options.rb:234, :495, :504 scan listchars for bare 44 and 58, where Key names CR and SPACE and RcParser names NEWLINE
  - Fix: name the bytes (OPEN_PAREN, COMMA, COLON) beside the existing constants

  ### Pasted text in normal and the other modes does nothing
  - Location: carat/use_cases/handle_key.rb, paste.
  - Why: Neovim puts pasted text in at the cursor in normal mode, and in the visual modes replaces the selection; here the paste is ignored outside insert mode and the command line, which is safe but a missing feature.
  - Fix: add a paste use case that puts the text as a charwise put after the cursor in normal mode and replaces the selection in the visual modes, called from paste for those modes.
  - Category: editor
  - Added: 2026-11-23

  ### paste drops the Outcome of InsertText, which insert_literal reports at carat/use_cases/handle_key.rb:187 (sprint-30 sweep quality, note 6)

  - Location: carat/use_cases/handle_key.rb:187
  - Why: paste drops the Outcome of InsertText, which insert_literal reports, so a refused paste (a buffer that cannot be modified) shows no message
  - Fix: report(state, @insert_text.call(...)) as insert_literal does, or share one helper with insert_literal
  - Category: editor
  - Added: 2026-11-23

  ### a pasted code skips the pending keys: a typed at carat/use_cases/handle_key.rb:160 (sprint-30 sweep quality, note 7)

  - Location: carat/use_cases/handle_key.rb:160
  - Why: a pasted code skips the pending keys: a typed prefix of a multi-key insert or cmdline binding (a user jk) stays pending and is inserted by the timeout after the pasted text, reversing the order
  - Fix: resolve the pending keys (timeout) before the first pasted code, with a test
  - Category: editor
  - Added: 2026-11-23

  ### paste does nothing in replace mode, where Neovim overwrites at carat/use_cases/handle_key.rb:182 (sprint-30 sweep quality, note 8)

  - Location: carat/use_cases/handle_key.rb:182
  - Why: paste does nothing in replace mode, where Neovim overwrites with the pasted text, and docs/compatibility.md does not say so
  - Fix: paste through the replace path in Mode::REPLACE or record the gap in the compatibility row
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-23

  ### step clears the message twice (inside the list_message? branch at carat/use_cases/handle_key.rb:276 (sprint-30 sweep quality, note 9)

  - Location: carat/use_cases/handle_key.rb:276
  - Why: step clears the message twice (inside the list_message? branch and again at line 279)
  - Fix: one state.clear_message before the CR and Space check
  - Category: editor
  - Added: 2026-11-23

  ### the signature trigger compares key codes with the bare numbers at carat/use_cases/handle_key.rb:430 (sprint-32 sweep quality, note 11)
  - Location: carat/use_cases/handle_key.rb:430
  - Why: the signature trigger compares key codes with the bare numbers 40 and 44 for ( and ,
  - Fix: private constants OPEN_PAREN and COMMA, as MAX_REPLAYS is
  - Category: quality

## Task 7: The CLAUDE.md backlog is triaged against the rewritten CLAUDE.md and its live entries fixed

- Source: docs/backlog/CLAUDE.md.md (22 entries); docs/queue-backlog.md Pool item 7, `plugin-host-tidy-b` (its sweep 37, whose entry is in this file; the line narrowed to 35, 36, 38, 86, 87), Pool item 10, `testing-tidy` (its sweep 78, whose entry is in this file; the line narrowed to 66, 67, 77, 79, 80)
- Heading: ## Every agent start receives all of CLAUDE.md; ## The roadmap's progress is readable nowhere in one place; ## CLAUDE.md cites the wrong architecture section for concerns; ## The docs gate keeps two overlapping CLAUDE.md checks; ## The docs credit the periodic review with backlog edits it never makes; ### Backlog entry for the stale build/carat.rbs drifts from the entry format (docs/backlog.md:5701); ## CLAUDE.md lost a rule and misstates the start inputs to fit its budget; ### The README and CLAUDE.md still say CI runs every other stage on the pull request; ### CLAUDE.md's Sprints bullet omits the beyond-the-sprint mark; ### CLAUDE.md sits 9 bytes under its docs budget; ### CLAUDE.md and planner.md have no bytes left for review fixes; ### The CLAUDE.md planner bullet names only build/plan/CHANGE/; ### Process text of the closing loop is absent from CLAUDE.md and docs/goals.md; ### Docs drift (sprint-20 review quality, CLAUDE.md:41); ### CLAUDE.md:247: the coding conventions still say shared objects are kept (sprint-22 review quality); ### gate_docs checks CLAUDE.md twice: at :292 for a target at tools/gates.sh:292 (sprint-26 sweep quality, note 47); ### Carat::Testing.new(name) takes a positional argument although CLAUDE.md lists Carat::Testing at carat/testing.rb:13 (sprint-26 sweep quality, note 54); ### CLAUDE.md has 16 bytes of room under its docs-lint budget; ### The main session's standing rules are prose with no enforcement; ### doctor fails without node, while CLAUDE.md Stack (line 213) at Makefile:228 (sprint-30 sweep quality, note 16); ### positional constructor initialize(root, show_hidden, ignore) though CLAUDE.md requires keyword constructors at carat/plugins/explorer/tree.rb:23 (sprint-32 sweep quality, note 37); ### drift between CLAUDE.md and lint: CLAUDE.md lists Carat::Testing among the at carat/testing.rb:13 (sprint-32 sweep quality, note 78)
- Where: CLAUDE.md:1 to :36 (36 lines, 2,757 bytes at 522f852, rewritten in #342 to its sections :5 (Hard rules), :18 (Git), :25 (Workflow), :33 (Commands)); the entries cite :1, :9, and :41 and :204 to :319 of the old file, which held the stack, the coding conventions, the sprints, the planner bullets, the status line, and the start inputs, now in docs/conventions.md, docs/workflow.md, and docs/architecture.md, or gone with the v1 removal (2573b13, #343: docs/goals.md, the closing loop, the periodic review, build/plan/CHANGE/); tools/docs_lint.sh:55 (CLAUDE.md's budget of 4,096 bytes); tools/gates.sh:197 (gate_docs, which an entry says checks CLAUDE.md twice); carat/testing.rb:13 (Carat::Testing.new, positional); carat/plugins/explorer/tree.rb (its positional constructor); test/lint.rb (the keyword constructor rule and its exceptions)
- Accepted when: each of the 22 entries is accounted for in the change's tasks.md and design: every entry whose text left CLAUDE.md in #342 closed as gone, naming #342, or re-pointed at the file that holds the rule now (docs/conventions.md, docs/workflow.md) when the defect lives on there; every entry on v1 records or steps closed as gone, naming the v1 removal (2573b13, #343); every live entry fixed test first, a docs-lint or tools/tools_test.sh row, or a test/lint.rb row for the code entries (Carat::Testing's positional argument, the explorer tree's positional constructor), that fails before its fix; the budget entries closed against CLAUDE.md's size at delivery; CLAUDE.md within its 4,096 bytes; `make docs-lint`, `make check-stage S=test-run`, and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/CLAUDE.md.md (22):
  ## Every agent start receives all of CLAUDE.md

  - Where: every agent of `.claude/agents/`, the readers that never edit included; the harness injects `CLAUDE.md` (30,534 bytes) into each custom agent's start, and no frontmatter setting of an agent file leaves it out. Found by `agent-inputs`.
  - Why it matters: input dominates a run's tokens (1.0M to 1.6M total against 0.24M to 0.40M output), and a run starts about ten agents, the checker, merger, and benchmark reading rules they never apply.
  - Fix outline: cut `CLAUDE.md` to the rules every agent needs, moving the rest to the agent files, the map, or the notes, within the 27,648 bytes `docs-currency` set; if the harness gains a setting that leaves it out of an agent, use it for the agents that never edit. Queued in `docs-index` (queue item 29), since `docs-currency` is archived.
  - Category: pipeline
  - Added: 2026-11-04

  ## The roadmap's progress is readable nowhere in one place

  - Where: the Status line of `CLAUDE.md` (line 9), which since `docs-currency` points to `docs/architecture.md` section 12, and section 12, which marks only items 4, 5, 7, 8, and 12 as delivered. Quality advisory of `docs-currency` at 19e41a9.
  - Why it matters: items 1, 2, 3, 6 (but `:g` and `:v`), 11, and the configuration files of 9 are done too, so an agent planning from section 12 sees less progress than there is, and the short list that said so left `CLAUDE.md`.
  - Fix outline: mark each delivered item, and the delivered half of 6, 7, 9, and 12, in section 12, or restore the short item list to the Status line.
  - Also: docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-05

  ## CLAUDE.md cites the wrong architecture section for concerns

  - Where: the concerns bullet of Coding conventions in `CLAUDE.md` (line 247 at 78078ad) cites `docs/architecture.md` section 5.4, but the concerns rule is the last bullet of section 5.3 (`docs/architecture.md` line 184). Quality advisory in `quick-docs`.
  - Why it matters: an agent following the citation reads the wrong section and misses the concerns rule.
  - Fix outline: cite section 5.3 in `CLAUDE.md`, or move the concerns bullet under 5.4.
  - Also: docs/architecture.md
  - Category: pipeline
  - Added: 2026-11-07

  ## The docs gate keeps two overlapping CLAUDE.md checks

  - Where: `gate_docs` in `tools/gates.sh` line 236 and the `process_change` check at line 265, at 3895e21. Periodic quality advisory. Queue item `implement-contracts-c`.
  - Why it matters: the added-files check takes no proposal escape and the newer one takes the stays escape, so one file can pass one and fail the other, and the header does not say which wins.
  - Fix outline: fold the added-files check into `process_change`, or state in the header that additions take no escape.
  - Also: tools/gates.sh
  - Category: pipeline
  - Added: 2026-11-09

  ## The docs credit the periodic review with backlog edits it never makes

  - Where: `CLAUDE.md:208` and `README.md:192`. Quality advisory of the `backlog-compaction` review.
  - Why it matters: both say the periodic review merges duplicate entries and clears fixed ones, but the periodic reviewers never edit and `/review` fixes nothing, so until `periodic-council` lands nothing does.
  - Fix outline: say the periodic quality review reports duplicates and fixed entries and the backlog step of `periodic-council` applies them.
  - Also: README.md
  - Category: pipeline
  - Added: 2026-11-11

  ### Backlog entry for the stale build/carat.rbs drifts from the entry format (docs/backlog.md:5701)

  - Location: docs/backlog.md:5701, the entry the mit-license change added.
  - Why: it uses '- Fix:' where entries use '- Fix outline:', and its Location gives no line and unquoted paths, against the entry format CLAUDE.md asks for (location, why, fix outline). Found by the quality review of mit-license (advisory).
  - Fix outline: at sprint grooming, change it to '- Location: Makefile:405 (types), build/carat.rbs read by spin --rbs.' and '- Fix outline: ...'.
  - Also: Makefile
  - Category: pipeline
  - Added: 2026-11-15

  ## CLAUDE.md lost a rule and misstates the start inputs to fit its budget

  - Location: CLAUDE.md:204
  - Why: the edit drops the rule 'Tasks of one domain may share a change' and rewords open-pr's role, unrelated to the brief, to fit the 30720-byte budget (now 30718), and 'every start given only the brief' misstates that starts also get packs, findings, and logs.
  - Fix: restore the rule, say 'every start given the brief', and make room elsewhere.
  - Source: quality advisory, brief-only-relay.
  - Category: pipeline
  - Added: 2026-11-15

  ### The README and CLAUDE.md still say CI runs every other stage on the pull request

  - Location: README.md:189, CLAUDE.md:231
  - Why: the checker paragraph says CI runs the rest of CHECK_STAGES on the pull request, and CLAUDE.md that the Makefile records why CI leaves out two, but build now runs only on a push to main (quality advisory, ci-time-tidy-b).
  - Fix: say the pull request runs the rest but the release build, which main.yml runs after the merge, and name the third stage in CLAUDE.md.
  - Also: README.md, Makefile
  - Category: pipeline
  - Added: 2026-11-16

  ### CLAUDE.md's Sprints bullet omits the beyond-the-sprint mark

  - Location: CLAUDE.md:213, README.md:196 (sprint-8 review, quality); queued in `hook-one-place`.
  - Why: the bullet says the sprint closes at the fifth merge review-due counts and never names the mark it now leaves out; only README.md and run_state.sh name it.
  - Fix: add the mark to the Sprints bullet and to planner.md.
  - Also: README.md
  - Category: pipeline
  - Added: 2026-11-16

  ### CLAUDE.md sits 9 bytes under its docs budget
  - Location: CLAUDE.md:1 (tools/docs_lint.sh budget of 30720 bytes)
  - Why: CLAUDE.md is 30711 of its 30720 bytes after rework-guards trimmed unrelated lines (the hotfix and release branch examples, the Stack PATH note) to fit, so the next addition fails docs-lint.
  - Fix: Move detail to the notes docs CLAUDE.md already points to rather than trimming more examples.
  - Also: tools/docs_lint.sh
  - Category: pipeline
  - Added: 2026-11-17

  ### CLAUDE.md and planner.md have no bytes left for review fixes
  - Location: `CLAUDE.md`, `.claude/agents/planner.md` against docs-lint's limits (planner-split-rule retro note 6).
  - Why: CLAUDE.md 30,714 of 30,720 bytes, planner.md 8,189 of 8,192; the split rule left out of CLAUDE.md and 2 of 4 quality advisories deferred for want of bytes.
  - Fix: free space by removing repetition, limits unchanged; accepted when the next change touching them lands planner-split-rule quality advisories 3 and 4 and the split rule with docs-lint passing.
  - Also: .claude/agents/planner.md
  - Category: pipeline
  - Added: 2026-11-17

  ### The CLAUDE.md planner bullet names only build/plan/CHANGE/
  - Location: CLAUDE.md:205
  - Why: the planner bullet says the planner writes into build/plan/CHANGE/, but its sprint mode and /plan write to build/plan/ (planner.md:25, sprint-planning.js:9), so the bullet misplaces the sprint plan.
  - Fix: "into build/plan/ (CHANGE/ in a delivery)" when the bytes allow, with the user's approval, since the wording was approved verbatim.
  - Category: pipeline
  - Added: 2026-11-17

  ### Process text of the closing loop is absent from CLAUDE.md and docs/goals.md
  - Location: `CLAUDE.md` Agents section (30,713 of 30,720 bytes) and `docs/goals.md` line about own-file advisories fixed in place within the rounds.
  - Why: both describe advisories as fixed in place or recorded; the closing loop adds one last start after the rounds, described only in README.md and `docs/contributor-notes.md`.
  - Fix: when budget allows, one sentence in the CLAUDE.md contributor bullet and the planner's goals text naming `close-advisories`, once its recorded figures show whether it stays.
  - Also: docs/goals.md, README.md, docs/contributor-notes.md
  - Category: pipeline
  - Added: 2026-11-19

  ### Docs drift (sprint-20 review quality, CLAUDE.md:41)

  - Location: `CLAUDE.md:41`
  - Why: docs drift: 'Push once, plus one per CI fix, review fix, moved main, text fix' reads as one push per review fix, moved main, and text fix, while run_state.sh push allows one of each of those three a run and one per CI fix
  - Fix: 'plus one per CI fix and one review-fix, moved-main, and text-fix push a run'
  - Category: pipeline
  - Added: 2026-11-19

  ### CLAUDE.md:247: the coding conventions still say shared objects are kept (sprint-22 review quality)

  - Location: `CLAUDE.md:247`
  - Why: the coding conventions still say shared objects are kept in a reader so test/adapters_assembly.rb can check every holder got the one instance, with no mention that use cases under READERLESS_DIRS (discovery/, windows/) have no reader and are checked through the wiring ledger (docs drift)
  - Fix: add a clause naming READERLESS_DIRS and the @wiring.record convention, or point to docs/examples.md, which describes it
  - Also: test/adapters_assembly.rb, docs/examples.md
  - Category: pipeline
  - Added: 2026-11-20

  ### gate_docs checks CLAUDE.md twice: at :292 for a target at tools/gates.sh:292 (sprint-26 sweep quality, note 47)

  - Location: tools/gates.sh:292
  - Why: gate_docs checks CLAUDE.md twice: at :292 for a target change or an added or removed agent, command, or workflow file, with no proposal escape, and at :319 for any process file, with the stays escape, so one change can fail twice for one missing file and the escape CLAUDE.md documents does not reach the first
  - Fix: one check that names which changes admit the escape
  - Also: tools/gates.sh
  - Category: pipeline
  - Added: 2026-11-22

  ### Carat::Testing.new(name) takes a positional argument although CLAUDE.md lists Carat::Testing at carat/testing.rb:13 (sprint-26 sweep quality, note 54)

  - Location: carat/testing.rb:13
  - Why: Carat::Testing.new(name) takes a positional argument although CLAUDE.md lists Carat::Testing among the behavior classes whose constructors take required keywords; lint's constructor rule skips it only because the file is in no layer (test/lint.rb:1354)
  - Fix: state the exemption in CLAUDE.md Coding conventions, or make it initialize(name:) across the tests
  - Also: carat/testing.rb, test/lint.rb
  - Category: pipeline
  - Added: 2026-11-22
  - Merged: ### Testing.new(name) takes a positional argument while CLAUDE.md Coding conventions at carat/testing.rb:13 (sprint-26 sweep quality, note 32)
  - Location: carat/testing.rb:13
  - Why: Testing.new(name) takes a positional argument while CLAUDE.md Coding conventions list Carat::Testing among the behavior classes whose constructors take required keywords; test/lint.rb:1354 checks only layer files, so the exemption (also for carat/plugins/) is undocumented drift
  - Fix: state the exemption for carat/testing.rb and plugin classes in CLAUDE.md, or switch to name: across the 125 call sites
  - Also: carat/testing.rb, test/lint.rb

  ### CLAUDE.md has 16 bytes of room under its docs-lint budget
  - Location: `CLAUDE.md` (30,704 bytes), `tools/docs_lint.sh:58` (30,720).
  - Why: the session-rules section was paid for by deleting restated prose, and the next addition to `CLAUDE.md` fails `make docs-lint` until more prose is cut or the budget is raised, which is a reviewed decision of its own.
  - Fix: move rule detail that binds only a workflow or an agent from `CLAUDE.md` into `docs/goals.md` or `docs/contributor-notes.md` where it has no budget, or raise the budget in its own change.
  - Also: tools/docs_lint.sh, docs/goals.md, docs/contributor-notes.md
  - Category: pipeline
  - Added: 2026-11-22

  ### The main session's standing rules are prose with no enforcement
  - Location: `CLAUDE.md` Main session, `docs/goals.md` Main session; the tooling side of rule 2 is the queued `plan-brief-amend`.
  - Why: nothing refuses a brief amended after its run started, a cost report naming only one token figure, or a skipped step of the after-merge routine; and after a resume under the same run id `tokens` refuses the run as already counted (`resume-tokens-id`), so rules 3 and 6 can only say the figure is unrecorded.
  - Fix: `plan-brief-amend` for rule 2, `resume-tokens-id` and `stopped-total-unset` for the totals; a check that the after-merge routine's steps are recorded in the run state.
  - Also: docs/goals.md
  - Category: pipeline
  - Added: 2026-11-22

  ### doctor fails without node, while CLAUDE.md Stack (line 213) at Makefile:228 (sprint-30 sweep quality, note 16)

  - Location: Makefile:228
  - Why: doctor fails without node, while CLAUDE.md Stack (line 213) says a clone needs a C compiler, make, git, and curl, and area 2 of the map does not name node; doctor also does not check spinel-doctor, which toolchain installs
  - Fix: name node (the tools-test js helpers) in Stack and area 2 or report it as optional, and add spinel-doctor to the loop
  - Also: Makefile
  - Category: pipeline
  - Added: 2026-11-23

  ### positional constructor initialize(root, show_hidden, ignore) though CLAUDE.md requires keyword constructors at carat/plugins/explorer/tree.rb:23 (sprint-32 sweep quality, note 37)
  - Location: carat/plugins/explorer/tree.rb:23
  - Why: positional constructor initialize(root, show_hidden, ignore) though CLAUDE.md requires keyword constructors, and test/lint.rb:1355 exempts plugins without CLAUDE.md saying so
  - Fix: take root:, show_hidden:, ignore: or document the plugin exemption
  - Category: quality

  ### drift between CLAUDE.md and lint: CLAUDE.md lists Carat::Testing among the at carat/testing.rb:13 (sprint-32 sweep quality, note 78)
  - Location: carat/testing.rb:13
  - Why: drift between CLAUDE.md and lint: CLAUDE.md lists Carat::Testing among the behavior classes whose constructors take required keywords, but Testing.new(name) is positional because test/lint.rb:1355 applies the keyword rule only to layer files and records (so carat/testing.rb and plugin classes escape it)
  - Fix: make it initialize(name:) and widen the rule to carat/testing.rb, or state the exemption in CLAUDE.md Coding conventions
  - Category: quality

## Task 8: The keymap's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/keymap.rb.md (21 entries); docs/queue-backlog.md Pool item 10, `keymap-grammar-tidy` (its sweep 9, whose entry is in this file; the line narrowed to 10)
- Heading: ## Keymap exposes helpers and the map misses methods; ## A disabled plugin's group names stay in the keymap; ## A plugin's keymap.pick line is silently ignored; ## The pick keymap binds a line refused as an unknown action; ## Keymap repeats its key checks and trie walk; ## A key-sequence mapping value loads unchecked; ### Keymap#bind has no caller; ### Keymap unbind descends the trie twice; ### Keymap#holder_of repeats node_at's walk; ### Small surface and wording tidy of the sweep (sprint-14 sweep quality); ### Keymap and ControlText rely on another file's require (sprint-16 sweep quality); ### Keymap#name_group repeats bind_text's parse (sprint-16 sweep quality); ### Bind_text accepts a key-sequence value without parsing it (sprint-20 sweep quality, keymap.rb:199); ### Keymap#bind has no caller in carat/, bin/, test/, or bench/ yet is (sprint-20 sweep quality, keymap.rb:223); ### Apply is public but only add_lines and add_checked call it, and the (sprint-20 sweep quality, keymap.rb:173); ### The walk from root (sprint-20 sweep quality, keymap.rb:246); ### carat/domain/keymap.rb:90: leader_problem refuses only an empty parse, so keymap.leader ab (sprint-22 sweep quality); ### carat/domain/keymap.rb:246: duplication: the walk of the trie by codes is (sprint-22 sweep quality); ### carat/domain/keymap.rb:318: duplication: name_group repeats bind_text (:199) parse, empty-key, and MAX_KEYS (sprint-22 sweep quality); ### holder_of repeats node_at's walk at carat/domain/keymap.rb:211 (sprint-28 sweep quality, note 5); ### name_group repeats bind_text's notation parse, empty-key, and MAX_KEYS checks (keymap.rb:165-168) at carat/domain/keymap.rb:283 (sprint-32 sweep quality, note 9)
- Where: carat/domain/keymap.rb:1 to :366 (366 lines at 522f852), :20 (Keymap), :45 (action_name?), :57 (MAX_KEYS), :65 (pick_from), :83 (from_lines), :96 (add_lines), :119 (add_checked), :138 (apply, public with two callers), :143 (the leader check through Config.leader_problem), :164 (bind_text, a key-sequence value unparsed), :188 (bind, no caller), :193 (bind_owned), :211 (holder_of, repeating node_at's walk), :225 (remove_owner), :238 (node_at), :252 (group_of), :259 (lookup), :283 (name_group, repeating bind_text's parse, empty-key, and MAX_KEYS checks), :313 (unbind, descending the trie twice), :340 (clear_owner); the entries cite :90 to :318 as of their writing; carat/domain/keymap_node.rb, carat/domain/config.rb (leader_problem), carat/domain/control_text.rb (the require it relies on); the plugin paths for a disabled plugin's group names and a plugin's keymap.pick line (carat/use_cases/plugins/); the sprint-14 tidy entry also names carat/adapters/frame_presenter.rb and carat/drivers/process_runner.rb, left out of this sweep, whose parts go to their files' backlogs; test/domain_keymap.rb (the rows)
- Accepted when: each of the 21 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the change that removed it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_keymap.rb row (or a plugin row for the keymap.pick and disabled-plugin entries) that fails before its fix: a disabled plugin's group names gone, a plugin's keymap.pick line applied or refused with a message, a pick binding of an unknown action refused, a key-sequence value checked at load, a leader of two keys refused; the repeated walks and parses (holder_of and unbind against node_at, name_group against bind_text, each recorded several times) merged once, the others closed as duplicates; the parts of the sprint-14 tidy entry on frame_presenter.rb and process_runner.rb moved whole to docs/backlog/carat/adapters/frame_presenter.rb.md and docs/backlog/carat/drivers/process_runner.rb.md, listed in the design; `make check-stage S=test-run` and `make bench-budget` pass
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/keymap.rb.md (21):
  ## Keymap exposes helpers and the map misses methods

  - Where: `apply`, `bind_text`, and `holder_of` in `carat/domain/keymap.rb` lines 141, 162, and 205 are public with no outside caller; `leader_problem` and `no_actions` are missing from the map's `Keymap` entry; the `CommandGrammar` entry (`docs/codebase-map.md` line 146) omits `digit?`, `digit`, `char`, `wants_pattern?`, and `pattern`; the `Paths` list (line 503) omits `absolute` (`carat/plugin_api.rb` line 356), at b0dd342. Periodic quality. Queued in `docs-index`. Raised again at ce6abdb (periodic quality, `keymap.rb` 173 `apply` and 242 `holder_of` copying `node_at`), adding `bind` at 223 with no caller and `name_group` at 314 copying `bind_text`'s checks at 200: remove `bind` and its map mention, a private `keys_problem`; queue item: the backlog batches. Raised again at be4b63a.
  - Why it matters: the map is the entry point for every change; missing methods send a reader to the code.
  - Fix outline: make the three instance methods private and name the missing methods in their entries.
  - Also: docs/codebase-map.md, carat/plugin_api.rb
  - Category: editor
  - Added: 2026-11-07

  ## A disabled plugin's group names stay in the keymap

  - Where: `name_group` in `carat/domain/keymap.rb` line 285 at d828abb. Quality advisory in `discoverability`.
  - Why it matters: the group name ignores the line's owner, so `remove_owner` keeps a disabled plugin's group names and a prefix it shared still shows that title over the key hints.
  - Fix outline: record the owner with each group name and drop it in `remove_owner`, or refuse `keymap.group` from a plugin, with a row in `test/editor_key_hints.rb`.
  - Also: test/editor_key_hints.rb
  - Category: editor
  - Added: 2026-11-09

  ## A plugin's keymap.pick line is silently ignored

  - Where: `carat/domain/keymap.rb` line 181 at fafe59c, `apply`, which checks a `keymap.pick` line on a throwaway keymap whatever its owner, while `pick_from` binds only the configuration's lines. Quality advisory in `definitions`.
  - Why it matters: a plugin manifest line `keymap.pick ...` is accepted without a problem and has no effect, so its author gets no report.
  - Fix outline: refuse it as "a plugin cannot set keymap.pick" when the owner is not empty, as `keymap.leader` is refused, with a row in `test/domain_keymap.rb`.
  - Also: test/domain_keymap.rb
  - Category: editor
  - Added: 2026-11-10

  ## The pick keymap binds a line refused as an unknown action

  - Where: `carat/domain/keymap.rb` line 100, `pick_from`, and `test/domain_keymap.rb` line 194. Periodic quality at 8d8832f, queued in `definitions-tidy`.
  - Why it matters: `keymap.pick zq foo.bar` is reported as unknown yet bound, answering Not implemented, against the test's comment.
  - Fix outline: bind only the pick lines the action check accepted, and assert `zq` is unbound in the pick keymap.
  - Also: test/domain_keymap.rb
  - Category: editor
  - Added: 2026-11-10

  ## Keymap repeats its key checks and trie walk

  - Where: `carat/domain/keymap.rb:314` (`name_group` repeats `bind_text`'s checks at 200 to 203; `holder_of` 242, `node_at` 269, `lookup` 290 each walk the trie). Periodic quality at 9a92265.
  - Why it matters: three copies of one walk drift apart when a key form is added.
  - Fix outline: one private key parser and one private walk used by all. Queue item: backlog batches (copies).
  - Category: editor
  - Added: 2026-11-10

  ## A key-sequence mapping value loads unchecked

  - Where: `carat/domain/keymap.rb:185` stores a non-action value unparsed; `carat/use_cases/handle_key.rb:353` replays it with `KeyNotation.parse(sequence, "")`. Periodic quality at d0d783c, the review's one blocking finding (the run state does not mark which; this one breaks CLAUDE.md Stack's `file:line` rule).
  - Why it matters: `keymap.normal <leader>s <leader>w` and any value with an unknown `<Name>` load with no `file:line` problem and fail only when pressed, as Bad mapping.
  - Fix outline: parse a non-action value with the leader when the line is applied, report its error on the line, and store the expanded sequence, with `test/editor_leader.rb` rows for `<leader>` in a replay and for an unknown name. Queue item `periodic-blockers-b`.
  - Also: carat/use_cases/handle_key.rb, CLAUDE.md, test/editor_leader.rb
  - Category: editor
  - Added: 2026-11-11

  ### Keymap#bind has no caller

  - Location: carat/domain/keymap.rb:223; docs/codebase-map.md area 5. Sprint-6 sweep, quality. Queue item `input-core-tidy`.
  - Why: dead code the map still lists; only `bind_owned` and `bind_text` are used.
  - Fix outline: remove the method and its map mention.
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-15

  ### Keymap unbind descends the trie twice

  - Location: `carat/domain/keymap.rb:359` (`unbind`).
  - Why: `unbind` re-walks the trie from the root for every depth it prunes, a second descent duplicating the first; quality advisory from core-correctness.
  - Fix: collect the visited nodes in an array while descending and prune from it deepest first.
  - Category: editor
  - Added: 2026-11-15

  ### Keymap#holder_of repeats node_at's walk

  - Location: carat/domain/keymap.rb:246, :273 (sweep, quality).
  - Why: holder_of copies the trie walk of node_at.
  - Fix outline: node = node_at(mode, codes), then the owner or "".
  - Category: editor
  - Added: 2026-11-17

  ### Small surface and wording tidy of the sweep (sprint-14 sweep quality)

  - Location: carat/domain/keymap.rb:173 (apply public, two private callers); carat/adapters/frame_presenter.rb:320 (display_col with one internal caller); carat/use_cases/docs/format_docs.rb:36 and carat/domain/markdown_text.rb:261 (a bare positional framed flag beside two caps); carat/use_cases/plugins/window_requests.rb:30, file_requests.rb:25, carat/drivers/process_runner.rb:19 (mis-wrapped class comments); carat/use_cases/plugins/file_requests.rb:141 (the 2-second capture deadline spelled beside ProcessRunner::CAPTURE_SECONDS).
  - Why: needless public surface, unclear call sites, and a constant two places must keep equal.
  - Fix outline: make the helpers private, pass one layout value, rewrap, declare the deadline once on the port. Queued in `input-core-tidy`, `ui-code-tidy`, `markdown-reading-e`, `plugin-host-tidy`, `process-capture-hardening`.
  - Also: carat/adapters/frame_presenter.rb, carat/use_cases/docs/format_docs.rb, carat/domain/markdown_text.rb, carat/use_cases/plugins/window_requests.rb, carat/drivers/process_runner.rb, carat/use_cases/plugins/file_requests.rb
  - Category: editor
  - Added: 2026-11-17

  ### Keymap and ControlText rely on another file's require (sprint-16 sweep quality)

  - Location: carat/domain/keymap.rb:1 (KeyNotation, Mode), carat/domain/control_text.rb:1 (Utf8.size_at).
  - Why: both work only because of the order in carat.rb, breaking the layer rule's explicit requires.
  - Fix outline: add require_relative of key_notation and mode to keymap.rb and of utf8 to control_text.rb.
  - Also: carat/domain/control_text.rb, carat.rb
  - Category: editor
  - Added: 2026-11-18

  ### Keymap#name_group repeats bind_text's parse (sprint-16 sweep quality)

  - Location: carat/domain/keymap.rb:318
  - Why: the notation parse, empty-key check, and MAX_KEYS check are copied from bind_text.
  - Fix outline: one private helper returning the parsed codes or the problem, used by both.
  - Category: editor
  - Added: 2026-11-18

  ### Bind_text accepts a key-sequence value without parsing it (sprint-20 sweep quality, keymap.rb:199)

  - Location: `carat/domain/keymap.rb:199`
  - Why: bind_text accepts a key-sequence value without parsing it, so a bad sequence in a configuration line is reported only when pressed (HandleKey 'Bad mapping', handle_key.rb:367), never as file:line at load as every other configuration problem is
  - Fix: parse the value with KeyNotation.parse in apply when it is not an action name and return its error
  - Category: editor
  - Added: 2026-11-19

  ### Keymap#bind has no caller in carat/, bin/, test/, or bench/ yet is (sprint-20 sweep quality, keymap.rb:223)

  - Location: `carat/domain/keymap.rb:223`
  - Why: Keymap#bind has no caller in carat/, bin/, test/, or bench/ yet is named in docs/codebase-map.md area 5; dead code
  - Fix: remove bind and its map mention (bind_owned covers it)
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-19

  ### Apply is public but only add_lines and add_checked call it, and the (sprint-20 sweep quality, keymap.rb:173)

  - Location: `carat/domain/keymap.rb:173`
  - Why: apply is public but only add_lines and add_checked call it, and the map's keymap line lists neither apply, bind_text, holder_of, leader_problem, nor no_actions
  - Fix: move apply under private and name the public helpers in docs/codebase-map.md area 5
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-19

  ### The walk from root (sprint-20 sweep quality, keymap.rb:246)

  - Location: `carat/domain/keymap.rb:246`
  - Why: the walk from root(mode) along codes is written four times (holder_of, node_at, lookup, unbind), and lookup inserts an empty root for an unbound mode
  - Fix: have lookup and holder_of walk through node_at (which already answers an empty node) and keep one loop
  - Category: editor
  - Added: 2026-11-19

  ### carat/domain/keymap.rb:90: leader_problem refuses only an empty parse, so keymap.leader ab (sprint-22 sweep quality)

  - Location: `carat/domain/keymap.rb:90`
  - Why: leader_problem refuses only an empty parse, so keymap.leader ab is accepted though its message says takes one key and leader_from (:68) promises one key
  - Fix: refuse parsed.codes.length != 1 (or reword the message and comment if a multi-key leader is meant), with a domain_keymap case
  - Category: editor
  - Added: 2026-11-20

  ### carat/domain/keymap.rb:246: duplication: the walk of the trie by codes is (sprint-22 sweep quality)

  - Location: `carat/domain/keymap.rb:246`
  - Why: duplication: the walk of the trie by codes is written five times (bind_owned :228, holder_of, node_at :273, lookup :294, unbind :348)
  - Fix: one private find_node(mode, codes) returning nil when the keys lead nowhere, used by the four read-only walks
  - Category: editor
  - Added: 2026-11-20

  ### carat/domain/keymap.rb:318: duplication: name_group repeats bind_text (:199) parse, empty-key, and MAX_KEYS (sprint-22 sweep quality)

  - Location: `carat/domain/keymap.rb:318`
  - Why: duplication: name_group repeats bind_text (:199) parse, empty-key, and MAX_KEYS checks and messages
  - Fix: one private parse_keys(keys, leader) returning the codes or the problem
  - Category: editor
  - Added: 2026-11-20


  ### holder_of repeats node_at's walk at carat/domain/keymap.rb:211 (sprint-28 sweep quality, note 5)

  - Location: carat/domain/keymap.rb:211, :238
  - Why: two copies of one trie walk.
  - Fix: node = node_at(mode, codes); return "" when its value is nil, else node.owner.
  - Category: editor
  - Added: 2026-11-22

  ### name_group repeats bind_text's notation parse, empty-key, and MAX_KEYS checks (keymap.rb:165-168) at carat/domain/keymap.rb:283 (sprint-32 sweep quality, note 9)
  - Location: carat/domain/keymap.rb:283
  - Why: name_group repeats bind_text's notation parse, empty-key, and MAX_KEYS checks (keymap.rb:165-168), and the trie walk is written four times (holder_of, node_at, lookup, unbind)
  - Fix: one private parse_keys returning the codes or the problem, and one private walk returning the node or nil
  - Category: quality

## Task 9: The buffer list's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/buffer_list.rb.md (17 entries)
- Heading: ## BufferList keeps any_modified? and number_of with no production caller; ## BufferList#first_unsaved takes a boolean flag argument; ## BufferList#step_from is hard to verify and exposes file_count for it; ## Closing a tab page's last window keeps its hidden slots' views; ## BufferList's comments and hand_tab's guards predate unlisted buffers; ## first_file and last_file are one scan written twice; ## BufferList's comments call its unlisted buffers listed, and the unsaved rule has ten copies; ## BufferList decides reuse twice, and :e and :x ignore the scratch rule; ### BufferList#enter duplicates the jump guard of Window#record_jump (`jump-motions` quality advisory); ### lone_file_window? is evaluated once per window instead of once per tab page; ### lone_file_window? reads only the tab page yet lives on BufferList (sprint-13 quality); ### BufferList#withdraw saves a cursor no one reads (sprint-13 quality); ### close_tab walks the tab page's slots twice; ### Carat/domain/undo_tree.rb (sprint-20 sweep quality, buffer_list.rb:382,); ### A buffer opened before a working directory change resolves against a later base; ### close_window, when it removes a tab page with its at carat/domain/buffer_list.rb:402 (sprint-30 sweep quality, note 21); ### drop_slot_folds is public but used only inside BufferList, and at carat/domain/buffer_list.rb:416 (sprint-30 sweep quality, note 23)
- Where: carat/domain/buffer_list.rb:1 to :598 (598 lines at 522f852), :27 (BufferList), :79 (number_of), :133 (any_modified?), :142 (first_unsaved, its boolean flag), :151 and :162 (first_file, last_file, one scan twice), :185 (step_from), :225 (file_count), :249 (replacement_for), :364 (enter, the jump guard of Window#record_jump), :380 (hand_tab), :396 (close_window), :416 (drop_slot_folds, public), :429 (close_tab, walking the slots twice), :489 (withdraw, the cursor no one reads), :538 (lone_file_window?), :549 (note_recent), :586 (reusable?), :592 (blank?); the entries cite :382 to :416 as of their writing; carat/domain/window.rb (record_jump); carat/use_cases/ex/file_command_handler.rb (:e and :x and the scratch rule); the hidden slots' views of a closed tab page's last window; test/domain_buffer_list.rb (the rows)
- Accepted when: each of the 17 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the change that removed it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_buffer_list.rb row (or an editor row for :e and :x) that fails before its fix: closing a tab page's last window dropping its hidden slots' views, :e and :x following the scratch rule, a buffer opened before a working directory change keeping its base; the comments matching unlisted buffers, the reuse decided once, the unsaved rule in one place; `make check-stage S=test-run` and `make bench-budget` pass
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/buffer_list.rb.md (17):
  ## BufferList keeps any_modified? and number_of with no production caller

  - Where: `any_modified?` (line 115 at cd87445) in `carat/domain/buffer_list.rb`, still named in the map's `buffer_list.rb` line, and `number_of` (line 61), whose only caller is `test/domain_buffer_list.rb` line 169. Quality advisory of `buffer-list`; reworded by the periodic quality review at cd87445.
  - Why it matters: `Quit` and `QuitAll` now use `first_unsaved`, so `any_modified?` is dead code, and `number_of` returns a list position that is no longer the buffer number, which misleads a future caller.
  - Fix outline: remove both, use `modified_buffer.nil?` in the tests, and drop `any_modified?` from the map. Queued in `docs-index`.
  - Also: test/domain_buffer_list.rb
  - Category: editor
  - Added: 2026-11-05

  ## BufferList#first_unsaved takes a boolean flag argument

  - Where: `first_unsaved(hidden_only)` in `carat/domain/buffer_list.rb` (line 124 at `buffer-list`), called by `Quit` and `QuitAll`. Quality advisory of `buffer-list`.
  - Why it matters: a flag argument hides two behaviors behind one name; `Quit` reaches it with one file window whose buffer `:quit` already checked, so `first_unsaved(false)` equals `hidden_modified` there.
  - Fix outline: have `Quit` call `@buffers.hidden_modified` and drop the parameter, leaving `first_unsaved` for `QuitAll`. Queued as `buffer-list-structure` in `docs/queue.md`.
  - Category: editor
  - Added: 2026-11-05

  ## BufferList#step_from is hard to verify and exposes file_count for it

  - Where: `step_from` (line 145 at `buffer-list`) and `file_count` (line 169) in `carat/domain/buffer_list.rb`. Quality advisory of `buffer-list`.
  - Why it matters: a modulo shortcut combined with a sentinel-reset loop makes `:bn` and `:bp` with a count hard to check by reading, and `file_count` is public only for it.
  - Fix outline: gather the file-buffer indices once and index them modulo their count from the target's position, and make `file_count` private or fold it in, keeping the `test/domain_buffer_list.rb` rows. Since `bars`, `BufferList#tab_row?` and the buffer tabs also count file buffers, so `file_count` stays public or gives way to a shared walk. Queued as `buffer-list-structure` in `docs/queue.md`.
  - Also: test/domain_buffer_list.rb
  - Category: editor
  - Added: 2026-11-05

  ## Closing a tab page's last window keeps its hidden slots' views

  - Where: `close_window` in `carat/domain/buffer_list.rb` line 280, unlike `close_tab` at line 304, at b76b722. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: `:q` or `:close` on the only window of a tab page with a hidden sidebar removes the tab page through `remove_tab` without releasing the slot's views, so the plugin's scratch buffer stays listed and unshown.
  - Fix outline: route the single-leaf path through `close_tab` or one shared tab-removal helper that releases kept slot buffers, with an `editor_slots` row closing the tab page by `:q`.
  - Category: editor
  - Added: 2026-11-09

  ## BufferList's comments and hand_tab's guards predate unlisted buffers

  - Where: `carat/domain/buffer_list.rb:8`, `:59`, `:65`, `:77`, `:279`; `docs/architecture.md:132`. Periodic quality.
  - Why it matters: the comments call every buffer held listed; `hand_tab`'s three guards and its reorder have no domain row, and its modified guard is unreachable behind E37.
  - Fix outline: reword the comments and the architecture entry; a table row per guard and for a target before and after the buffer left; state the modified guard as an invariant or drop it. Queue item `buffer-list-tidy`.
  - Also: docs/architecture.md
  - Category: editor
  - Added: 2026-11-10

  ## first_file and last_file are one scan written twice

  - Where: `carat/domain/buffer_list.rb:131`; `carat/use_cases/buffers/switch_buffer.rb:36`. Quality advisory of `jump-list`.
  - Why it matters: two copies of one scan, and `SwitchBuffer#call` re-tests the target in a ternary inside the `elsif` that already chose it.
  - Fix outline: one `BufferList` method taking the direction, or separate `:first` and `:last` branches in `SwitchBuffer`. Queue item `buffer-list-tidy`.
  - Also: carat/use_cases/buffers/switch_buffer.rb
  - Category: editor
  - Added: 2026-11-10

  ## BufferList's comments call its unlisted buffers listed, and the unsaved rule has ten copies

  - Where: `carat/domain/buffer_list.rb:8` (class comment, `for_path`, `with_id`, and map area 8 say listed buffers, though `hand_tab` leaves unlisted ones in it; OpenFile names the result listed); `modified? && !scratch?` at `walk_jumps.rb:37`, `visit_target.rb:80`, `quit.rb:42` and `:51`, `save_all.rb:31`, `switch_buffer.rb:43`, `list_buffers.rb:88`, `window_requests.rb:163`, `buffer_list.rb:108` and `:233`. Periodic quality at 9a92265.
  - Why it matters: callers read a list as listed buffers only; the rule changes in one place and not the others.
  - Fix outline: reword to buffers listed or not, and one Buffer predicate with a domain row. Queue item `buffer-list-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## BufferList decides reuse twice, and :e and :x ignore the scratch rule

  - Where: `carat/domain/buffer_list.rb:303` (`enter` repeats `load`'s reuse test at 283); `carat/use_cases/ex/file_command_handler.rb:95` (`:e` refuses an edited scratch buffer with E37) and :77 (`:x` tries to write it). Periodic quality at bd86828.
  - Why it matters: two reuse rules can drift; the nine copies of `modified? && !scratch?` are how two sites missed it.
  - Fix outline: one reuse decision and one unsaved predicate at every site, with a `test/editor_cmdline.rb` row for `:e` from an edited scratch window. Queue item `buffer-list-tidy`.
  - Also: carat/use_cases/ex/file_command_handler.rb, test/editor_cmdline.rb
  - Category: editor
  - Added: 2026-11-11

  ### BufferList#enter duplicates the jump guard of Window#record_jump (`jump-motions` quality advisory)

  - Location: `carat/domain/buffer_list.rb:315` (`enter`).
  - Why it matters: enter pushes old.id, row, and col itself behind an 'unless old.id == 0' guard that the new Window#record_jump already holds, so the two jump-recording paths can drift apart.
  - Fix outline: replace the push with 'current.record_jump unless target.id == 0 && reusable?(old)', keeping the editor_jumps cases green.
  - Category: editor
  - Added: 2026-11-12

  ### lone_file_window? is evaluated once per window instead of once per tab page

  - Location: carat/domain/buffer_list.rb:423
  - Why: `lone_file_window?(tabs.tab_at(t))` runs for every window of the inner loop though it depends only on the tab page, so the walk repeats a per-tab-page test once per window (performance).
  - Fix: compute it once per tab page before the window loop and reuse the value inside it.
  - Category: editor
  - Added: 2026-11-17

  ### lone_file_window? reads only the tab page yet lives on BufferList (sprint-13 quality)
  - Location: carat/domain/buffer_list.rb:475, :423; carat/use_cases/files/quit.rb:87.
  - Why: lone_file_window?(page) reads only file_window_count and layout.leaf_count, Quit#beside_side_windows? restates the rule with its own loop, and :423 evaluates it per window though it depends only on the tab page.
  - Fix: TabPage#lone_file_window? called by Quit, DeleteBuffer, and close_windows_of, once per tab page. Queue item `windows-buffers-walk`.
  - Also: carat/use_cases/files/quit.rb
  - Category: editor
  - Added: 2026-11-17

  ### BufferList#withdraw saves a cursor no one reads (sprint-13 quality)
  - Location: carat/domain/buffer_list.rb:449.
  - Why: remember(window) runs on target just before it leaves the list, and neither alternate_of nor a reopen reaches a removed buffer: a dead write.
  - Fix: drop the remember call, keep show plus restore. Queue item `windows-buffers-walk`.
  - Category: editor
  - Added: 2026-11-17

  ### close_tab walks the tab page's slots twice
  - Location: carat/domain/buffer_list.rb:408
  - Why: close_tab collects the kept view windows' buffers (lines 407-412) and again walks the slots in drop_slot_folds (line 413), a duplication (quality advisory).
  - Fix: drop each kept view window's folds in the existing loop and call drop_slot_folds only from close_window.
  - Category: editor
  - Added: 2026-11-19

  ### Carat/domain/undo_tree.rb (sprint-20 sweep quality, buffer_list.rb:382,)

  - Location: `carat/domain/buffer_list.rb:382,`
  - Why: carat/domain/undo_tree.rb:111, carat/use_cases/ex/ex_table.rb:86, carat/domain/window.rb:182 public helpers used only inside their own class: drop_slot_folds, head_of, handler_at, and scroll_folded have no outside caller
  - Fix: move them under private (BufferList and UndoTree already have private sections) and drop scroll_folded from the area 11 map entry
  - Also: carat/domain/undo_tree.rb, carat/use_cases/ex/ex_table.rb, carat/domain/window.rb
  - Category: editor
  - Added: 2026-11-19

  ### A buffer opened before a working directory change resolves against a later base
  - Location: `carat/domain/buffer_list.rb` (`note_recent`, `base`), `carat/use_cases/files/open_file.rb`
  - Why: `base` is the working directory of the last `OpenFile`, so a buffer opened under one directory and shown again after a later open under another is recorded against the newer base. The editor has no `:cd`, so the directory does not change in a real run; the file double's `move_to` is the only way.
  - Fix: let a buffer carry its absolute path (or the directory it was opened in) so `note_recent` needs no base, when a `:cd` or `:lcd` command is added.
  - Also: carat/use_cases/files/open_file.rb
  - Category: editor
  - Added: 2026-11-23

  ### close_window, when it removes a tab page with its at carat/domain/buffer_list.rb:402 (sprint-30 sweep quality, note 21)

  - Location: carat/domain/buffer_list.rb:402
  - Why: close_window, when it removes a tab page with its last window, drops the kept slots folds but never releases the kept slots buffers, unlike close_tab (lines 441-453), so after :q closes a tab page whose sidebar is hidden the plugin view scratch buffer stays in the list unshown
  - Fix: release each kept slot view buffer in that branch through one helper shared with close_tab, with a test in test/editor_slots.rb
  - Also: test/editor_slots.rb
  - Category: editor
  - Added: 2026-11-23

  ### drop_slot_folds is public but used only inside BufferList, and at carat/domain/buffer_list.rb:416 (sprint-30 sweep quality, note 23)

  - Location: carat/domain/buffer_list.rb:416
  - Why: drop_slot_folds is public but used only inside BufferList, and its per-slot loop repeats in close_tab (line 442) and TabList#drop_kept (tab_list.rb:187)
  - Fix: move it below private and walk the kept slots in one place
  - Category: editor
  - Added: 2026-11-23

## Task 10: The benchmark runner's backlog is triaged and its live entries fixed

- Source: docs/backlog/bench/run.sh.md (17 entries); docs/queue-backlog.md Pool item 2, `bench-scenarios` (its bench/run.sh parts, sweep 34, 75, 47, and 76; the line narrowed to bench/profile.sh:27, sweep 88)
- Heading: ## The benchmark reuses one temporary report path; ## The bench scenario list has drifted from the scenarios; ### make bench skips four scenarios; ### make bench without SCENARIOS skips four scenarios; ### The default scenario list, documented as every scenario when none is (sprint-20 sweep quality, run.sh:69); ### tools-test cannot exercise bench/run.sh; ### make bench leaves five scenarios unrun (sprint-24 sweep quality); ### bench/run.sh leaves its report in TMPDIR on an early exit (sprint-24 sweep quality); ### the default scenario list omits lh-float, lh-winbar, n, palette at bench/run.sh:69 (sprint-26 sweep quality, note 31); ### TOOLS_RE does not match bench/run.sh, which tools-test now reads; ### An empty PICKER_BUDGETS passes bench-budget without checking a picker; ### The benchmark's report file is left behind at bench/run.sh:24 (sprint-28 review quality note 2, sweep notes 10, 34); ### REPORT is made by mktemp at start but removed at bench/run.sh:5 (sprint-30 sweep quality, note 46); ### the usage says every scenario runs when none is at bench/run.sh:13 (sprint-30 sweep quality, note 69); ### the mktemp report file is made before the missing-binary at bench/run.sh:25 (sprint-30 sweep quality, note 70); ### blocking: the default scenario list omits lh-winbar, n, and cmdline-tab at bench/run.sh:88 (sprint-32 sweep quality, note 34); ### mktemp runs before the BIN check with no trap, so at bench/run.sh:25 (sprint-32 sweep quality, note 47)
- Where: bench/run.sh:1 to :97 (97 lines at 522f852), :13 to :19 (the usage, "every scenario when none is named"), :22 (BIN), :25 (REPORT made by mktemp before the BIN check, with no trap, one path reused by name), :41 (per_key), :71 (--budgets), :86 and :87 (the default scenario list, without lh-winbar, n, cmdline-tab, grep, and others bench/keys.rb defines); the entries cite :5 to :88 as of their writing; bench/keys.rb (the scenarios); Makefile:377 to :399 (bench, bench-budget, the picker budgets); tools/rules.sh:94 (TOOLS_RE, which does not match bench/run.sh, a rules.sh line the tools sprint also edits); tools/tools_test.sh (where a bench/run.sh case goes); the security sprint (docs/sprints/sprint.20261203T220600Z.md) task 4 runs the benchmark first for its allocations per key
- Accepted when: each of the 17 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the change that removed it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row on bench/run.sh with a stub binary that fails before its fix, the security entry first (the reused temporary report path: a private report made after the binary check and removed by a trap on every exit); the default scenario list equal to bench/keys.rb's, a row comparing the two; an empty picker budget refused by bench-budget; the repeated entries (the skipped scenarios, the report left behind, each recorded several times) fixed once each, the others closed as duplicates; `make check-stage S=tools-test`, `make bench-budget`, and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/bench/run.sh.md (17):
  ## The benchmark reuses one temporary report path

  - Where: `bench/run.sh` (line 22, `REPORT=$(mktemp "${TMPDIR:-/tmp}/carat-bench-alloc.XXXXXX")`), deleted after the first scenario and reused by name for the later ones, with no trap, and created before the binary check. Low finding of the periodic security review at 66fd52b.
  - Why it matters: on a shared `/tmp` another user can plant a symlink at the freed name, which `SPINEL_ALLOC_REPORT` then writes through.
  - Fix outline: create the file with `mktemp` inside each `per_key` call, or make a private `mktemp -d` directory removed by a `trap`, after the binary check.
  - Category: security
  - Added: 2026-11-03

  ## The bench scenario list has drifted from the scenarios

  - Where: `bench/run.sh` line 69 at cd87445 copies the `SCENARIOS` of `bench/keys.rb` line 104 and omits `lh-float`, `lh-winbar`, and `n` (`file-finder` added `finder` to it). Periodic quality at cd87445, refreshed at 8d8832f; folded into `docs-index`.
  - Why it matters: `make bench` never runs area 13's float benchmark or `n`, so a regression there goes unmeasured.
  - Fix outline: take the names from the bench binary or one shared list, with a case that every scenario runs. Queued in the backlog items worth a change.
  - Raised again as "The palette bench scenario is not in the default list": Where: `bench/run.sh` line 69, the default scenario list, against `bench/keys.rb` line 145 (`palette`), named in the discovery area's Bench line since `float-frame`. Quality advisory of `float-frame`. Why it matters: `make bench` without `SCENARIOS` never measures the palette, so a regression in its refiltering goes unseen. Fix outline: add `palette` to the default list if it is meant to run by default, or say in the map why it is opt-in. Queue item `run-budgets-tidy`.
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-07

  ### make bench skips four scenarios

  - Location: bench/run.sh:69, bench/keys.rb:118, 119, 143, 145 (sprint-4 sweep, quality).
  - Why: the default list is a hand copy that left out lh-float, lh-winbar, n, and palette, though the header says every scenario runs.
  - Fix: loop over the names build/bench/keys prints, or add the four.
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-14

  ### make bench without SCENARIOS skips four scenarios

  - Location: bench/run.sh:69, bench/keys.rb (sweep, quality).
  - Why: run.sh copies bench/keys.rb's SCENARIOS and lacks lh-float, lh-winbar, n, and palette.
  - Fix outline: let bench/keys.rb print its names for run.sh, or add the four.
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-17

  ### The default scenario list, documented as every scenario when none is (sprint-20 sweep quality, run.sh:69)

  - Location: `bench/run.sh:69`
  - Why: the default scenario list, documented as every scenario when none is named, omits lh-float, lh-winbar, n, and palette from bench/keys.rb SCENARIOS (named in the Bench lines of map areas 5, 6, and 13), so make bench without SCENARIOS silently skips them; a second hand-kept list of names drifts
  - Fix: have bench/keys print its scenario names (a --list argument) and loop over that, removing the list from run.sh
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-19

  ### tools-test cannot exercise bench/run.sh
  - Location: tools/rules.sh:97 (TOOLS_RE), bench/run.sh
  - Why: a tools-test case that reads bench/run.sh fails the check that TOOLS_RE covers every path tools-test reads, so the benchmark runner's per-key arithmetic and its budget mode have no test; grep-long-files kept the grep key counts in tools/metrics.sh for that reason.
  - Fix: add bench/run.sh to TOOLS_RE in its own change (an edit of the merge gate's rules goes first, alone), then add tools-test cases over a fake benchmark binary for per_key and --budget.
  - Also: tools/rules.sh, tools/metrics.sh
  - Category: code-quality
  - Added: 2026-11-20

  ### make bench leaves five scenarios unrun (sprint-24 sweep quality)

  - Location: `bench/run.sh:69`, `bench/keys.rb`
  - Why: the default list omits lh-float, lh-winbar, n, palette, and grep, though the help and the map say every scenario runs.
  - Fix: loop over the names `bench/keys.rb` defines.
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-21

  ### bench/run.sh leaves its report in TMPDIR on an early exit (sprint-24 sweep quality)

  - Location: `bench/run.sh:22`
  - Why: the report is made before the binary check and removed only by per_key.
  - Fix: create it after the check and remove it from an EXIT trap.
  - Category: code-quality
  - Added: 2026-11-21

  ### the default scenario list omits lh-float, lh-winbar, n, palette at bench/run.sh:69 (sprint-26 sweep quality, note 31)

  - Location: bench/run.sh:69
  - Why: the default scenario list omits lh-float, lh-winbar, n, palette, cmdline-tab, and grep, though its usage at :13 and make bench's help say every scenario runs when none is named, so make bench silently skips the float, winbar, and grep scenarios the map's areas 13 and 15 name
  - Fix: have bench/keys print its SCENARIOS names and use them as the default, or add the six names
  - Category: code-quality
  - Added: 2026-11-22
  - Merged: ### bench/run.sh:69: the default scenario list (documented as every scenario when (sprint-22 sweep quality)
  - Location: `bench/run.sh:69`
  - Why: the default scenario list (documented as every scenario when none is named, and the one make bench runs without SCENARIOS) leaves out lh-float, lh-winbar, n, palette, and grep, which bench/keys.rb defines
  - Fix: have bench/keys.rb print its SCENARIOS names (for example with a --list argument) and loop over that output, so the list cannot fall out of date
  - Also: bench/keys.rb
  - Merged: ### lh-winbar and n stay out of the default scenario list at bench/run.sh:69 (picker-speed plan, rest of sprint-26 sweep quality note 31)
  - Location: `bench/run.sh:69`; scenarios at `bench/keys.rb:123` (`lh-winbar`), `:147` (`n`).
  - Why: the sprint-26 heading names four scenarios the default list omits; picker-speed's item covers `lh-float` and `palette` only, so `lh-winbar` and `n` still run only when named and no budget covers them.
  - Fix: run both by default with a budget; accepted when `make bench` runs them and `bench-budget` fails on a doubled figure.

  ### TOOLS_RE does not match bench/run.sh, which tools-test now reads
  - Location: `tools/rules.sh:98` (`TOOLS_RE`), `tools/tools_test.sh` (the bench/run.sh section).
  - Why: `tools-test` now runs `bench/run.sh` over a fake program, but a change to that file alone does not match `TOOLS_RE`, so the scoped check skips `tools-test` for it. The test finds the runner from the tools directory's parent without the `$here/../` spelling that the coverage test scans, since an edit of `tools/rules.sh` goes first and alone, so the gap is left open on purpose.
  - Fix: add `bench/run[.]sh$` to `TOOLS_RE` in its own change, then spell the path in the test as `$here/../bench/run.sh` so the coverage test checks it.
  - Also: tools/rules.sh, tools/tools_test.sh
  - Category: code-quality
  - Added: 2026-11-22

  ### An empty PICKER_BUDGETS passes bench-budget without checking a picker
  - Location: `bench/run.sh` (`--budgets`), `Makefile` (`PICKER_BUDGETS`).
  - Why: `make bench-budget PICKER_BUDGETS=` runs `--budgets ""`, which checks no scenario and exits 0, so an override can turn the gate off without a message.
  - Fix: refuse an empty list in `--budgets` with exit 2 and a message, with a `tools/tools_test.sh` case.
  - Also: Makefile, tools/tools_test.sh
  - Category: code-quality
  - Added: 2026-11-22


  ### The benchmark's report file is left behind at bench/run.sh:24 (sprint-28 review quality note 2, sweep notes 10, 34)

  - Location: bench/run.sh:23, :24, :72
  - Why: REPORT is made by mktemp before the argument checks and never removed on --budgets, the missing-binary exit, or a failed run under set -e, so each `make bench-budget` leaves a file in TMPDIR; per_key removes it after the first scenario and later runs re-create it by name; --budgets passes an empty pair list and dies unbound when it is missing. Also: "## The benchmark reuses one temporary report path".
  - Fix: a trap removing it on EXIT, drop the rm in per_key; refuse a missing or empty list with exit 2 and a usage line.
  - Category: code-quality
  - Added: 2026-11-22

  ### REPORT is made by mktemp at start but removed at bench/run.sh:5 (sprint-30 sweep quality, note 46)

  - Location: bench/run.sh:5
  - Why: REPORT is made by mktemp at start but removed only inside per_key, so the missing-binary exit, a failing --budget, and every --budgets run (whose parent never calls per_key and whose children each make their own) leave a carat-bench-alloc file in the temporary directory
  - Fix: trap 'rm -f "$REPORT"' EXIT after the mktemp, or make the file inside per_key
  - Category: code-quality
  - Added: 2026-11-23

  ### the usage says every scenario runs when none is at bench/run.sh:13 (sprint-30 sweep quality, note 69)

  - Location: bench/run.sh:13
  - Why: the usage says every scenario runs when none is named, but the default list at line 88 is a hard-coded subset that leaves out lh-winbar, n, cmdline-tab, and grep of SCENARIOS in bench/keys.rb, and drifts as scenarios are added
  - Fix: correct the usage text or ask the binary for its scenario names (keys.rb accepts all) instead of repeating them
  - Also: bench/keys.rb
  - Category: code-quality
  - Added: 2026-11-23

  ### the mktemp report file is made before the missing-binary at bench/run.sh:25 (sprint-30 sweep quality, note 70)

  - Location: bench/run.sh:25
  - Why: the mktemp report file is made before the missing-binary check and never removed by a trap, so an early exit, a failing run under set -e, and every --budgets parent (which only re-invokes itself) leave a carat-bench-alloc file in TMPDIR
  - Fix: trap 'rm -f "$REPORT"' EXIT after the mktemp, or make it inside per_key
  - Category: code-quality
  - Added: 2026-11-23

  ### blocking: the default scenario list omits lh-winbar, n, and cmdline-tab at bench/run.sh:88 (sprint-32 sweep quality, note 34)
  - Location: bench/run.sh:88
  - Why: blocking: the default scenario list omits lh-winbar, n, and cmdline-tab, which bench/keys.rb:111 SCENARIOS declares, so make bench with no SCENARIOS (documented as every scenario) never measures them
  - Fix: keep one list (keys.rb prints its names on a list argument and run.sh reads them) or add the three names
  - Merged: sprint-32 sweep note 75, the same finding
  - Category: quality

  ### mktemp runs before the BIN check with no trap, so at bench/run.sh:25 (sprint-32 sweep quality, note 47)
  - Location: bench/run.sh:25
  - Why: mktemp runs before the BIN check with no trap, so exit 2 or a failed run leaves the temp report
  - Fix: create it after the check with trap 'rm -f "$REPORT"' EXIT
  - Merged: sprint-32 sweep note 76, the same finding
  - Category: quality
