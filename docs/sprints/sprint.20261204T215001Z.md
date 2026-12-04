# Sprint 20261204T215001Z

Decisions: the user's requests of 2026-12-04 ("Create a new plan to sweep more backlog stuff what's the top 10 files with most stuff to fix?", then "So we can plan three times the same idea, each plan will get the others top 10", then "For the ones that will affect the glass warmer, set on hold and add other files") plan three sweep sprints, one sprint file each, written in one run: docs/sprints/sprint.20261204T215000Z.md (sweep two), docs/sprints/sprint.20261204T215001Z.md (sweep three), and docs/sprints/sprint.20261204T215002Z.md (sweep four), each holding ten backlog files, the files with the most entries on main (2e10ebe, counting every ## and ### entry) among those Glass warm round 2 will not touch, no split, on the recipe of the first sweep (docs/sprints/sprint.20261204T002453Z.md) and the tools sprint (docs/sprints/sprint.20261203T225535Z.md): one task per backlog file, in the order given; this file is sweep three (change backlog-sweep-three, branch chore/backlog-sweep-three): docs/backlog/carat/adapters/key_decoder.rb.md (11), docs/backlog/carat/use_cases/definitions/visit_target.rb.md (10), docs/backlog/docs/queue-backlog.md.md (9), docs/backlog/carat/use_cases/ex/tab_command_handler.rb.md (9), docs/backlog/carat/use_cases/complete_command_line.rb.md (9), docs/backlog/carat/domain/walker.rb.md (9), docs/backlog/docs/queue-feature.md.md (8), docs/backlog/carat/use_cases/plugins/plugin_host.rb.md (8), docs/backlog/carat/use_cases/dispatcher.rb.md (8), docs/backlog/_github/workflows/ci.yml.md (8): 89 entries, each moved here whole and its backlog file removed; each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, since facet-polish, tools-backlog, the first sweep, features, containers and Glass warm round 2 may land first, so each Where line gives the file's lines at planning and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules), or whose fix needs a file held for round 2 while round 2 has not merged (the planner's reading of the user's hold), is recorded in docs/sprints/deferred.md for after round 2 instead of fixed here; on hold until Glass warm round 2 merges (the user's decision, recorded in docs/queue-feature.md's Decisions and at the top of docs/queue-backlog.md), their backlog files left where they are: docs/backlog/carat/adapters/frame_presenter.rb.md (41), docs/backlog/docs/compatibility.md.md (16), docs/backlog/carat/use_cases/plugins/window_requests.rb.md (16), docs/backlog/carat/plugins/git_signs/plugin.rb.md (16), docs/backlog/carat/domain/command_grammar.rb.md (13), docs/backlog/carat/plugins/finder/plugin.rb.md (12), docs/backlog/carat/plugins/explorer/plugin.rb.md (12), docs/backlog/carat/use_cases/discovery/follow_palette.rb.md (10), docs/backlog/carat/adapters/tab_bar.rb.md (10), docs/backlog/carat/adapters/status_bar.rb.md (10), docs/backlog/carat/adapters/editor_assembly.rb.md (10), docs/backlog/carat/plugin_api.rb.md (9), docs/backlog/carat/plugins/explorer/tree.rb.md (7), docs/backlog/carat/adapters/input_controller.rb.md (7), docs/backlog/carat/domain/themes.rb.md (6), docs/backlog/carat/domain/status_slots.rb.md (6), the code facet-polish changes (round 2 re-skins the same surfaces) plus the theme, icon, colour, and explorer-row files, the next sweep's candidates after round 2 merges; ties broken by the orchestrating session, as the user allowed it to decide (core code before tests and workflows; at 6, test/adapters_hover.rb and .github/workflows/main.yml stay in the backlog); ordering: the three go on track A in order (two, three, four) after the first sweep (docs/sprints/sprint.20261204T002453Z.md) and deferred (docs/sprints/sprint.20261203T220602Z.md); workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint; recorded in docs/queue-feature.md's Decisions; delivered under the overlap rule the user set on 2026-12-04 (no code shared with a running delivery beyond docs/, openspec/, Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh and README.md); from docs/queue-backlog.md, `paste-tidy`, whose parts are task 1's paste entries and sweep notes 10 and 11 and the first sweep's task 6 (sweep 6, 7, 8 and its normal-mode paste heading), leaves Pool item 7 (its queue line in task 1's Entry), and the items naming entries both here and elsewhere are narrowed to what is left: `use-case-dups` (25, task 4; 26, task 5), `cmdline-tidy` (its two headings, task 5), `domain-names-tidy` (59, task 6), `plugin-host-tidy-b` (35 and 36, task 8), `domain-tidy` (12, task 9), and `ci-trust-lows` (its ci.yml:36 part, sweep Low 2, task 10; Low 1, scan.yml, left); the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md) is narrowed to leave out the thirty backlog files of the three sweeps, which close their own v1 entries; tools/workflow_test.sh's v1-records row, which named docs/backlog/carat/drivers/process_runner.rb.md as a kept backlog file, names two held backlog files instead, and the tools/tools_test.sh case running that group is renamed, as the cases gate asks of a changed tool script.

## Task 1: The key decoder's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/adapters/key_decoder.rb.md (11 entries); docs/queue-backlog.md Pool item 7, `paste-tidy` (its sweep 10 and 11 and "### A paste that never ends keeps the decoder in the paste", whose entries are in this file; its HandleKey parts, sweep 6, 7, 8 and "### Pasted text in normal and the other modes does nothing", are in the first sweep's task 6; it leaves the queue, its queue line below)
- Heading: ## The key decoder repeats the letter finals; ### The key decoder repeats final-byte cases and loses a key after invalid UTF-8; ### csi_key repeats ss3_key's final-byte cases; ### KeyDecoder#csi_key repeats ss3_key's finals; ### Csi_key repeats ss3_key's mapping of the finals A, B, C, D, H, F, P, Q, (sprint-20 sweep quality, key_decoder.rb:148); ### carat/adapters/key_decoder.rb:193: duplication: ss3_key repeats the arrow, Home, End, and F1-F4 (sprint-22 sweep quality); ### carat/adapters/key_decoder.rb:220: decode_utf8 consumes the whole expected length of an invalid (sprint-22 sweep quality); ### KeyDecoder#ss3_key repeats csi_key's letter finals (sprint-24 sweep quality); ### A paste that never ends keeps the decoder in the paste; ### the class comment says every control byte of a at carat/adapters/key_decoder.rb:213 (sprint-30 sweep quality, note 10); ### a paste whose end mark never arrives keeps @pasting at carat/adapters/key_decoder.rb:163 (sprint-30 sweep quality, note 11)
- Where: carat/adapters/key_decoder.rb:1 to :358 (358 lines at planning, 2e10ebe), :3 (Carat), :4 (Adapters), :19 (KeyDecoder), :53 (flush), :190 (decode_paste), :252 (csi_key), :283 (tilde_key), :308 (ss3_key), :327 (decode_utf8); the entries cite :143 to :220 as of their writing; the security sprint (merged, #360) guarded pastes in it; carat/adapters/input_controller.rb, held for Glass warm round 2; test/adapters_key_decoder.rb, test/adapters_key_decoder_split.rb
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_key_decoder.rb row (make test-one T=test/adapters_key_decoder.rb) that fails before its fix: the key after an invalid UTF-8 sequence kept, a paste whose end mark never arrives ended by a bound so the decoder leaves the paste; the letter finals shared by csi_key and ss3_key (seven headings) fixed once, the others closed as duplicates; the class comment's control-byte sentence matched to the code; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/adapters/key_decoder.rb.md (11), then the queue line of `paste-tidy`:
  ## The key decoder repeats the letter finals

  - Where: `carat/adapters/key_decoder.rb` line 143 (csi_key) against line 186 (ss3_key) at c1b3a12 (periodic quality). Queued in item 46.
  - Why it matters: ten finals are listed twice and can drift.
  - Fix outline: csi_key keeps 126 and hands every other final to ss3_key.
  - Category: editor
  - Added: 2026-11-09

  ### The key decoder repeats final-byte cases and loses a key after invalid UTF-8

  - Location: carat/adapters/key_decoder.rb:148 and :212 (sprint-4 sweep, quality advisory).
  - Why: csi_key copies ss3_key's ten cases; a lead byte followed by a non-continuation (C3 41) consumes the whole length, losing the ASCII key.
  - Fix: csi_key handles 126 and passes the rest to ss3_key; on an invalid sequence emit U+FFFD for the lead byte alone.
  - Category: editor
  - Added: 2026-11-14

  ### csi_key repeats ss3_key's final-byte cases
  - Location: carat/adapters/key_decoder.rb:148 and 193-206
  - Why: ten final-byte cases copied word for word. Folded into input-core-tidy.
  - Fix: handle 126 in csi_key and answer ss3_key(final) for the rest.
  - Category: editor
  - Added: 2026-11-17

  ### KeyDecoder#csi_key repeats ss3_key's finals

  - Location: carat/adapters/key_decoder.rb:148 (sweep, quality).
  - Why: csi_key repeats the letter finals A to D, H, F, P to S of ss3_key.
  - Fix outline: keep the 126 tilde branch and send the rest to ss3_key(final).
  - Category: editor
  - Added: 2026-11-17

  ### Csi_key repeats ss3_key's mapping of the finals A, B, C, D, H, F, P, Q, (sprint-20 sweep quality, key_decoder.rb:148)

  - Location: `carat/adapters/key_decoder.rb:148`
  - Why: csi_key repeats ss3_key's mapping of the finals A, B, C, D, H, F, P, Q, R, S
  - Fix: have csi_key handle 126 through tilde_key and fall back to ss3_key(final) for the rest
  - Category: editor
  - Added: 2026-11-19

  ### carat/adapters/key_decoder.rb:193: duplication: ss3_key repeats the arrow, Home, End, and F1-F4 (sprint-22 sweep quality)

  - Location: `carat/adapters/key_decoder.rb:193`
  - Why: duplication: ss3_key repeats the arrow, Home, End, and F1-F4 table of csi_key (:148)
  - Fix: one private letter_key(final) that csi_key falls back to after the tilde case
  - Category: editor
  - Added: 2026-11-20

  ### carat/adapters/key_decoder.rb:220: decode_utf8 consumes the whole expected length of an invalid (sprint-22 sweep quality)

  - Location: `carat/adapters/key_decoder.rb:220`
  - Why: decode_utf8 consumes the whole expected length of an invalid sequence, so a stray lead byte followed by an ASCII key (bytes C3 61) swallows the a
  - Fix: check each continuation byte (& 0xC0 == 0x80) and on a bad one emit U+FFFD consuming only the lead, with an adapters_key_decoder case
  - Category: editor
  - Added: 2026-11-20

  ### KeyDecoder#ss3_key repeats csi_key's letter finals (sprint-24 sweep quality)

  - Location: `carat/adapters/key_decoder.rb:193`
  - Why: the ten letter finals are written twice.
  - Fix: csi_key handles 126 and delegates every other final to ss3_key.
  - Category: editor
  - Added: 2026-11-21

  ### A paste that never ends keeps the decoder in the paste
  - Location: carat/adapters/key_decoder.rb, decode_paste and flush.
  - Why: a terminal that sends the start mark and loses the end mark leaves every later byte read as pasted text, in which Escape and Ctrl-C are dropped, so the user cannot leave insert mode; ending the paste on an idle timeout would instead let a slow paste's remainder run as commands. A pasted end mark inside the text, which terminals strip, would end the paste early.
  - Fix: end a paste after a long idle timeout (several seconds) with a message, or accept a key chord such as the quit chord inside a paste.
  - Category: editor
  - Added: 2026-11-23

  ### the class comment says every control byte of a at carat/adapters/key_decoder.rb:213 (sprint-30 sweep quality, note 10)

  - Location: carat/adapters/key_decoder.rb:213
  - Why: the class comment says every control byte of a paste is dropped, but the C1 controls U+0080 to U+009F (0xC2 0x80 to 0x9F) pass into the buffer as pasted characters; line 176 is also left unwrapped
  - Fix: drop code points 0x80 to 0x9F in decode_paste as RecentFilesText.usable? does, with a decoder row, and rewrap the comment
  - Category: editor
  - Added: 2026-11-23

  ### a paste whose end mark never arrives keeps @pasting at carat/adapters/key_decoder.rb:163 (sprint-30 sweep quality, note 11)

  - Location: carat/adapters/key_decoder.rb:163
  - Why: a paste whose end mark never arrives keeps @pasting set for the rest of the session, so every later key, Escape included, becomes pasted text and the editor cannot leave insert mode or quit
  - Fix: end the paste on the escape timeout flush after an idle gap, with a test
  - Category: editor
  - Added: 2026-11-23

  The queue item, whole, from docs/queue-backlog.md Pool item 7, which leaves the queue (the rest of the line kept):
  "`paste-tidy` (T6, estimated medium, Input and idle)"

## Task 2: VisitTarget's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/definitions/visit_target.rb.md (10 entries)
- Heading: ## gd inside a focused float works on the float; ## A symlinked working directory opens the edited file read-only; ## The definition column walk copies the gateway's UTF-16 walk; ## listed_for recomputes the target's absolute path per buffer; ## Two class comments of the definitions change are wrapped unevenly; ## VisitTarget keeps a dead parameter and a copied read; ## The gd peek and finder preview show code unhighlighted; ## VisitTarget's comment omits jumptab and scans the list three times; ## VisitTarget pushes a cross-file jump that enter already recorded; ### utf16_offset duplicates the UTF-16 unit scan of VisitTarget#column_of (carat/use_cases/definitions/visit_target.rb:204) at carat/adapters/json_rpc_language_gateway.rb:1132 (sprint-30 sweep quality, note 63)
- Where: carat/use_cases/definitions/visit_target.rb:1 to :221 (221 lines at planning, 2e10ebe), :19 (Carat), :20 (UseCases), :35 (VisitTarget), :60 (call), :72 (jump), :95 (view), :115 (peek), :142 (listed_for), :156 (open_path), :165 (inside?), :174 (absolute), :181 (read), :188 (place), :195 (clamp), :204 (column_of); the entries cite :27 to :204 as of their writing; carat/adapters/json_rpc_language_gateway.rb (the UTF-16 walk, whose own entries are in the first sweep's task 2); carat/domain/buffer_list.rb (listed_for); the reading-view navigation sprint (docs/sprints/sprint.20261204T152749Z.md) and the first sweep also name it; the peek-highlight entry names the finder preview, carat/plugins/finder/plugin.rb, held for Glass warm round 2; test/adapters_definitions.rb
- Accepted when: each of the 10 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/adapters_definitions.rb row (make test-one T=test/adapters_definitions.rb) that fails before its fix: gd inside a focused float acting on the float, a symlinked working directory opening the edited file writable, a cross-file jump recorded once; the UTF-16 walk shared with the gateway (two headings, one fixed, one closed as its duplicate), the dead parameter and the copied read removed, listed_for computing the absolute path once; the comments wrapped; the gd peek and finder preview highlight entry, a change to the look, recorded in docs/sprints/deferred.md for after Glass warm round 2; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/definitions/visit_target.rb.md (10):
  ## gd inside a focused float works on the float

  - Where: `carat/use_cases/definitions/visit_target.rb` lines 70 and 83 at fafe59c, `jump` and `place`, which use `state.window`, the focused float when one is entered, while `RequestDefinition` asks at `state.tab.layout_window`. Quality advisory in `definitions`; the Ctrl-O and Ctrl-I part was fixed in the change, `WalkJumps` doing nothing while a float has the focus.
  - Why it matters: `gd` inside an entered hover float pushes the float's scratch buffer onto the jump list and loads the target into the float, since `BufferList#load` shows into `tabs.window`.
  - Fix outline: refuse `definition.*` while a float is focused, as `WalkJumps` does, or close the focused float first and work on the layout window, with a row pressing `gd` in an entered hover float.
  - Category: editor
  - Added: 2026-11-10

  ## A symlinked working directory opens the edited file read-only

  - Where: `carat/use_cases/definitions/visit_target.rb` line 166 at fafe59c, `absolute`, and `inside?` at line 160, which compare against the working directory as given. Quality advisory in `definitions`.
  - Why it matters: with a symlinked working directory and a server answering resolved paths, a target in the edited file compares unequal and fails `inside?`, so `gd` opens a read-only duplicate view instead of jumping.
  - Fix outline: also compare against the resolved working directory, with a row for a symlinked working directory.
  - Category: editor
  - Added: 2026-11-10

  ## The definition column walk copies the gateway's UTF-16 walk

  - Where: `carat/use_cases/definitions/visit_target.rb` line 196, `column_of`, against `JsonRpcLanguageGateway#utf16_offset` and `#utf16_length` (lines 1111 and 1157); the cursor-float widest-row loop in `show_completion_docs.rb` line 100 and `show_key_hints.rb` line 128 beside the entry "Definition float and row clamp copy other use cases". Periodic quality at 8d8832f, queued in `definitions-tidy`.
  - Why it matters: two UTF-16 walks drift apart on multibyte text; the float loop has four copies.
  - Fix outline: one domain UTF-16 helper used by both, with multibyte rows; one owner for the float sizing.
  - Category: editor
  - Added: 2026-11-10

  ## listed_for recomputes the target's absolute path per buffer

  - Where: `listed_for` in `carat/use_cases/definitions/visit_target.rb` line 142 at 75fa4fd, which calls `absolute(path)`, a join and a normalize, on every iteration of its loop over the listed buffers. Quality advisory in `periodic-blockers-a`.
  - Why it matters: the target path does not change inside the loop, so each listed buffer costs one more join and normalize, and the allocations grow with the buffer list on every `gd` and peek.
  - Fix outline: compute the target's absolute path once before the loop and compare each buffer's path against it.
  - Category: editor
  - Added: 2026-11-10

  ## Two class comments of the definitions change are wrapped unevenly

  - Where: `carat/use_cases/definitions/visit_target.rb` line 28 (line 29 stops at 45 columns) and `carat/use_cases/buffers/list_buffers.rb` line 16 (runs to 88 columns against the 72 to 75 of its block). Quality advisory in `gd-ghost-tab`.
  - Why it matters: the ragged block reads as an unfinished edit and breaks the file's wrap width, as in the comments entry above.
  - Fix outline: rewrap both class comments evenly at the width of their block.
  - Also: carat/use_cases/buffers/list_buffers.rb
  - Category: editor
  - Added: 2026-11-10

  ## VisitTarget keeps a dead parameter and a copied read

  - Where: `carat/use_cases/definitions/visit_target.rb:93` (`view` never reads `state`) and `:101` against `:116` (probe, refusal, read, and E484 twice).
  - Why it matters: dead code and one rule kept in two places.
  - Fix outline: drop the parameter; one private helper reading a target within a limit. Queue item `definitions-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## The gd peek and finder preview show code unhighlighted

  - Where: `carat/use_cases/definitions/visit_target.rb:132`; `carat/use_cases/syntax/highlight_view.rb:43`; `carat/adapters/frame_presenter.rb:647`. Periodic quality.
  - Why it matters: the peek's filetype is set but nothing reads it, so the peek is plain.
  - Fix outline: highlight floats' visible rows and paint their tokens, with a row in `test/adapters_definitions.rb`, or drop the assignment. Queue item `definitions-tidy`.
  - Also: carat/use_cases/syntax/highlight_view.rb, carat/adapters/frame_presenter.rb, test/adapters_definitions.rb
  - Category: editor
  - Added: 2026-11-10

  ## VisitTarget's comment omits jumptab and scans the list three times

  - Where: `carat/use_cases/definitions/visit_target.rb:27` and `:83`. Periodic quality advisory.
  - Why it matters: the class comment never mentions `option.jumptab replace`; `listed_for` runs up to three times a jump (see the existing `listed_for` entry).
  - Fix outline: one comment sentence; pass the held buffer into `view` and `open_path`. Queue item `definitions-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## VisitTarget pushes a cross-file jump that enter already recorded

  - Where: `carat/use_cases/definitions/visit_target.rb:87`, against `BufferList#enter` reached through `OpenFile` or `view`. Quality advisory of `jump-list`.
  - Why it matters: for a jump to another file `enter` already pushed the same entry, so this push only re-appends it, and after a reused startup buffer it records an entry under the id the target took.
  - Fix outline: push explicitly only in the same-file case and leave cross-file jumps to `enter`, with a row asserting one entry per cross-file `gd`. Queue item `definitions-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ### utf16_offset duplicates the UTF-16 unit scan of VisitTarget#column_of (carat/use_cases/definitions/visit_target.rb:204) at carat/adapters/json_rpc_language_gateway.rb:1132 (sprint-30 sweep quality, note 63)

  - Location: carat/adapters/json_rpc_language_gateway.rb:1132
  - Why: utf16_offset duplicates the UTF-16 unit scan of VisitTarget#column_of (carat/use_cases/definitions/visit_target.rb:204), beside Domain::Utf8.utf16_length
  - Fix: move both conversions (byte offset and code point column of a UTF-16 offset) into Domain::Utf8 and call them from both places
  - Also: carat/adapters/json_rpc_language_gateway.rb
  - Category: editor
  - Added: 2026-11-23

## Task 3: The backlog queue's backlog is triaged and its live entries fixed

- Source: docs/backlog/docs/queue-backlog.md.md (9 entries)
- Heading: ### Lane queues state a stale insert acceptance figure (quality advisory); ## Committed queue still lists a merged security-first item; ## New Pool drops items with no Decisions line; ### use-case-surface-c and -d acceptance asks for an analysis-time comparison that decides nothing (use-case-surface-b retro 4); ### Two queue items do not cite the headings folded for them; ### Feature scouts cost about a quarter of a run's tool calls (cmdline-editing evidence, near-same as the `scout-prune` pool item of docs/queue-backlog.md, to be merged into it); ### Backlog items check-at-head and self-check-drop; ### backlog.md stale queue reference for review-trust-lows-b; ### Backlog Pool item 1 marks its Sprint 30 place beside planner-loop, which no queue names
- Where: docs/queue-backlog.md:1 to :33 (33 lines at planning, 2e10ebe), :7 (Sprint 33), :11 (Pool), :25 (Decisions); the entries cite :3 to :30 as of their writing; most entries are about workflow v1's records, scouts, and Pool items the v1 removal (2573b13, #343) dropped; tools/docs_lint.sh (the queue rule, QUEUE_BUDGET_BACKLOG); docs/queue-backlog.md is also edited by every plan, this one among them
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, every entry about a removed v1 record, scout, lane, or Pool item closed as gone, naming the v1 removal (2573b13, #343) or the change that dropped it; a docs-lint row in tools/tools_test.sh (make check-stage S=tools-test) that fails before its fix where a rule can read the entry (a stale acceptance figure, a security-first item already merged, an item citing none of its headings), else the queue line quoted before and after in the design; make docs-lint passes; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/docs/queue-backlog.md.md (9):
  ### Lane queues state a stale insert acceptance figure (quality advisory)

  - Location: docs/queue-backlog.md:3 and docs/queue-feature.md:3
  - Why: both lane queues accept with insert 32.0 held, but every metrics row since #153 records insert=26.0, so a regression of six allocations passes the stated acceptance.
  - Fix: have the planner write the current figures (insert 26.0) or point to metrics-compare instead of numbers.
  - Also: docs/queue-feature.md
  - Category: pipeline
  - Added: 2026-11-17

  ## Committed queue still lists a merged security-first item

  - Location: docs/queue-backlog.md:22
  - Why: the committed queue still lists moved-review-carry under Security first though it merged as #199, relying on the package step's plan-apply to drop it.
  - Fix: confirm plan-apply removes the section before the merge, or have groom drop queue items already merged.
  - Category: pipeline
  - Added: 2026-11-18

  ## New Pool drops items with no Decisions line

  - Location: docs/queue-backlog.md:30, docs/backlog.md:137, 1017, 1168
  - Why: the new Pool drops plugin-host-tidy batch 2 part b (PluginUi, bars comments, in_window, move_float), plugin-host-move, package-advisory-edit, lint-own-queue-paths, plan-skip-placed, scout-pack-reuse, and merge-cap-ci-wait with no Decisions line, their headings left in docs/backlog.md.
  - Fix: the next planner run states each drop or puts the items back in the Pool.
  - Category: pipeline
  - Added: 2026-11-18

  ### use-case-surface-c and -d acceptance asks for an analysis-time comparison that decides nothing (use-case-surface-b retro 4)
  - Location: `docs/queue-backlog.md` Pool 7 (`use-case-surface-c`, `-d`), its acceptance line.
  - Why: use-case-surface-b's implement phase (111,761/68, 41.6 percent of output tokens, 40.5 percent of calls) built a detached worktree of main to compare analysis time; the runner root read 107.0 s on main, 96.8 s on the branch, 128.7 s in the check's metrics stage, a 33 percent spread, while rounds (2 and 2) and allocations (equal in 8 scenarios) decided the benchmark gate.
  - Fix: drop the analysis-time comparison from the c and d acceptance, or take both sides from figures the check already records; accepted when part c's contributor builds no second tree of main and its pull request still states rounds and allocations against main.
  - Category: pipeline
  - Added: 2026-11-20

  ### Two queue items do not cite the headings folded for them
  - Location: docs/queue-backlog.md:17 (groom-findings-refs, Pool 5) and :18 (records-bench-skip, Pool 6)
  - Why: the headings 'groom folds findings entries that still name the findings files it deletes (sprint-22-records retro note 4)' and 'A records-only change still runs the benchmark and rebuilds the lane (sprint-22-records retro note 3)' are not in their Backlog lists, so those deliveries are not handed them and leave them open.
  - Fix: add each heading to its item's Backlog list in the next plan.
  - Category: pipeline
  - Added: 2026-11-21

  ### Feature scouts cost about a quarter of a run's tool calls (cmdline-editing evidence, near-same as the `scout-prune` pool item of docs/queue-backlog.md, to be merged into it)

  - Location: the scout and areas phases of `.claude/workflows/deliver-change.js`; cmdline-editing note 4.
  - Why: scout 51 of 219 calls (23.3 percent) and 72,557 of 481,005 output (15.1 percent) plus areas 5 calls, 5,750 output, for 3 packs, none reused; feature scouts 28 to 45 calls in the last 5; implement still 73 to 92 calls against 46 in the no-scout runs contributor-tier-high and backlog-records-rule.
  - Fix: as `scout-prune`; accepted when across the next 10 feature runs scout plus areas stays under 10 percent of tool calls (or is merged away) while implement calls do not rise above the no-scout runs' level.
  - Also: .claude/workflows/deliver-change.js
  - Category: pipeline
  - Added: 2026-11-21

  ### Backlog items check-at-head and self-check-drop
  - Location: docs/queue-backlog.md Pool 11 (check-at-head, self-check-drop), folded by the plan of contributor-self-check
  - Why: this change settles check-at-head as far as its brief names it: the checker's check backs the head the contributor's own passing check recorded (backedCommit), so the stages passed there are skipped; self-check-drop's text could not be read during the delivery (no agent reads the backlog), so it is not named as settled and is kept here to come back.
  - Fix: the sprint planner compares self-check-drop's entry with this change's diff and either closes it with this change as evidence or queues what is left.
  - Category: pipeline
  - Added: 2026-11-21

  ### backlog.md stale queue reference for review-trust-lows-b

  - Location: the folded review-trust-lows-b entries say queued in review-trust-lows-b (docs/queue-backlog.md Sprint 24), but it merged as #268.
  - Why it matters: the reference points at a queue Sprint 24 left.
  - Fix outline: point them at review-trust-lows-c and pipeline-lows-a (Pool 3, Pool 1) when merged.
  - Category: pipeline
  - Added: 2026-11-21

  ### Backlog Pool item 1 marks its Sprint 30 place beside planner-loop, which no queue names

  - Location: docs/queue-backlog.md, Pool item 1 ("For Sprint 30, beside `planner-loop`"), written by sprint-28-records on the user's answer of 2026-11-22.
  - Why: the user's wording was kept, but neither lane queue holds an item named planner-loop, so the planner of sprint 29 cannot tell what the two moved items sit beside; the records change may not add a queue item of its own.
  - Fix: in the sprint-29 planning, queue planner-loop with its sizing or reword Pool item 1 without it.
  - Category: pipeline
  - Added: 2026-11-22

## Task 4: The tab ex commands' backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/ex/tab_command_handler.rb.md (9 entries); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 25, whose entry is in this file; the line narrowed)
- Heading: ## Ex commands that take no argument ignore one; ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:101; ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:71; ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:45; ### Three ex handlers spell digits? apart; ### Handlers repeat small helpers (sprint-18 sweep quality); ### Carat/use_cases/ex/buffer_command_handler.rb (sprint-20 sweep quality, tab_command_handler.rb:102,); ### Carat/use_cases/ex/buffer_command_handler.rb (sprint-20 sweep quality, tab_command_handler.rb:45,); ### duplication: digits? is copied byte for byte in buffer_command_handler.rb:102 and at carat/use_cases/ex/tab_command_handler.rb:102 (sprint-32 sweep quality, note 25)
- Where: carat/use_cases/ex/tab_command_handler.rb:1 to :114 (114 lines at planning, 2e10ebe), :12 (Carat), :13 (UseCases), :20 (TabCommandHandler), :39 (call), :102 (digits?); the entries cite :38 to :102 as of their writing; carat/use_cases/ex/buffer_command_handler.rb:102 and carat/use_cases/ex/history_command_handler.rb (the digits? copies, the second in sweep four's task 2, docs/sprints/sprint.20261204T215002Z.md); test/use_cases_ex.rb, test/editor_tabs.rb
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/use_cases_ex.rb or test/editor_tabs.rb row (make test-one T=test/use_cases_ex.rb) that fails before its fix: an ex command that takes no argument refusing one as Neovim does (E488); digits? defined once and shared by the ex handlers (five headings), the others closed as duplicates; the three tab-keys advisories re-pointed and fixed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/ex/tab_command_handler.rb.md (9):
  ## Ex commands that take no argument ignore one

  - Where: `carat/use_cases/ex/tab_command_handler.rb:38` (`:tabn 3`), `file_command_handler.rb:41` and `:45` (`:q x`, `:qa x`), `window_command_handler.rb` (`:close x`, `:only x`), `history_command_handler.rb:44` and `:45` (`:redo x`, `:undolist x`).
  - Why it matters: Neovim refuses with E488; `:tabn N` acts though `docs/compatibility.md:446` says it is not implemented.
  - Fix outline: one ExHandler helper answering E488 as LspStart does, Not implemented for `:tabn N`, table rows in `use_cases_ex`. Queue item `buffer-list-tidy`.
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-10

  ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:101

  - Why: duplication, architecture section 5 (logic several use cases share moves into the domain): digits? is the third copy, beside BufferCommandHandler#digits? and HistoryCommandHandler.digits?.
  - Fix: move one digits? into a domain helper and call it from the three ex handlers.
  - Category: editor
  - Added: 2026-11-12

  ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:71

  - Why: the magic args.bytesize <= 9 is repeated at :82 and mirrors BufferCommandHandler#number_in's own 9-digit cut.
  - Fix: one shared number-argument helper (or a named constant) that both handlers use.
  - Category: editor
  - Added: 2026-11-12

  ## tab-keys quality advisory at carat/use_cases/ex/tab_command_handler.rb:45

  - Why: duplication: a sixth inline "E488: Trailing characters" literal while this change moved E475 into Messages.invalid_argument.
  - Fix: add Domain::Messages.trailing_characters(text) and use it here and in the other ex handlers.
  - Category: editor
  - Added: 2026-11-12

  ### Three ex handlers spell digits? apart

  - Location: carat/use_cases/ex/tab_command_handler.rb:102, buffer_command_handler.rb:102, history_command_handler.rb:67 (sweep, quality).
  - Why: three copies of one check.
  - Fix outline: one domain predicate the three call.
  - Category: editor
  - Added: 2026-11-17

  ### Handlers repeat small helpers (sprint-18 sweep quality)
  - Location: `carat/use_cases/ex/tab_command_handler.rb:102`, `buffer_command_handler.rb:102`, `history_command_handler.rb:61`, `carat/domain/json.rb:72` (`digits?` four times); `carat/use_cases/search/global_command.rb:82` and `substitute_lines.rb:112` (`remember`); `carat/domain/keymap.rb:321` (`name_group` repeats `bind_text`, `:200`); `carat/adapters/input_controller.rb:134`; `carat/use_cases/files/save_all.rb:33`.
  - Why it matters: copies change apart.
  - Fix outline: one domain digit predicate, one shared pattern-recording step, one keymap parse helper, one handle call, one branch.
  - Also: carat/domain/json.rb, carat/use_cases/search/global_command.rb, carat/domain/keymap.rb, carat/adapters/input_controller.rb, carat/use_cases/files/save_all.rb
  - Category: editor
  - Added: 2026-11-18

  ### Carat/use_cases/ex/buffer_command_handler.rb (sprint-20 sweep quality, tab_command_handler.rb:102,)

  - Location: `carat/use_cases/ex/tab_command_handler.rb:102,`
  - Why: carat/use_cases/ex/buffer_command_handler.rb:102, carat/use_cases/ex/history_command_handler.rb:61 duplication (shared logic belongs in the domain, architecture 5): three copies of the same ASCII-digits predicate digits?
  - Fix: keep one domain function (for example ExGrammar.digits? beside letter?) and call it from the three handlers
  - Also: carat/use_cases/ex/buffer_command_handler.rb, carat/use_cases/ex/history_command_handler.rb
  - Category: editor
  - Added: 2026-11-19

  ### Carat/use_cases/ex/buffer_command_handler.rb (sprint-20 sweep quality, tab_command_handler.rb:45,)

  - Location: `carat/use_cases/ex/tab_command_handler.rb:45,`
  - Why: carat/use_cases/ex/buffer_command_handler.rb:79, carat/use_cases/ex/lsp_start_command_handler.rb:27, carat/use_cases/ex/lsp_restart_command_handler.rb:26, carat/domain/substitute_args.rb:89, carat/domain/register_count.rb:62 duplication: six places build the literal 'E488: Trailing characters: ...', while E16 and invalid_argument live in Domain::Messages
  - Fix: add Messages.trailing_characters(text) and call it from all six
  - Also: carat/use_cases/ex/buffer_command_handler.rb, carat/use_cases/ex/lsp_start_command_handler.rb, carat/use_cases/ex/lsp_restart_command_handler.rb, carat/domain/substitute_args.rb, carat/domain/register_count.rb
  - Category: editor
  - Added: 2026-11-19

  ### duplication: digits? is copied byte for byte in buffer_command_handler.rb:102 and at carat/use_cases/ex/tab_command_handler.rb:102 (sprint-32 sweep quality, note 25)
  - Location: carat/use_cases/ex/tab_command_handler.rb:102
  - Why: duplication: digits? is copied byte for byte in buffer_command_handler.rb:102 and history_command_handler.rb:61 (self.digits?)
  - Fix: one domain helper (for example a digits? on ExGrammar or RegisterCount) the three handlers call
  - Category: quality

## Task 5: The command-line completion's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/complete_command_line.rb.md (9 entries); docs/queue-backlog.md Pool item 10, `use-case-dups` (its sweep 26, whose entry is in this file; the line narrowed), Pool item 11, `cmdline-tidy` (its two headings in this file, the Tab cycling and the popup column; the line narrowed to its three others)
- Heading: ### The completion popup's float close is written twice; ### A command-name popup is not under the typed word; ### Tab cycling in the command-line menu depends on the popup being open (sprint-25 review quality); ### The completion popup's column is an arithmetic puzzle (sprint-25 review quality); ### duplication: collect_themes repeats the prefix-filter loop of collect_names (166-178) at carat/use_cases/complete_command_line.rb:182 (sprint-26 sweep quality, note 20); ### cleverness: col = 1 + text_width(...) - 1 - at carat/use_cases/complete_command_line.rb:305 (sprint-26 sweep quality, note 21); ### collect_names and collect_themes are one loop at carat/use_cases/complete_command_line.rb:166 (sprint-28 sweep quality, note 27); ### joined duplicates PluginApi::Paths.join (plugin_api.rb:368), which ListTree already uses at carat/use_cases/complete_command_line.rb:237 (sprint-30 sweep quality, note 25); ### duplication: collect_names and collect_themes (line 182) are the same prefix-filter at carat/use_cases/complete_command_line.rb:166 (sprint-32 sweep quality, note 26)
- Where: carat/use_cases/complete_command_line.rb:1 to :347 (347 lines at planning, 2e10ebe), :21 (Carat), :22 (UseCases), :42 (CompleteCommandLine), :74 (call), :105 (move), :166 (collect_names), :182 (collect_themes), :237 (joined), :270 (close), :282 (show); the entries cite :73 to :305 as of their writing; the facet sprint (docs/sprints/sprint.20261202T093540Z.md) changes its empty-state text near :47; carat/plugin_api.rb (PluginApi::Paths.join, held for Glass warm round 2 and only called here); test/editor_cmdline_complete.rb
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_cmdline_complete.rb row (make test-one T=test/editor_cmdline_complete.rb) that fails before its fix: a command-name popup under the typed word, Tab cycling the menu with the popup closed; collect_names and collect_themes one loop (four headings) and the popup column written plainly (three headings), the others closed as duplicates; joined replaced by a call of PluginApi::Paths.join, plugin_api.rb unchanged; the float close written once; a placement fix that changes the look recorded in docs/sprints/deferred.md for after Glass warm round 2; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/complete_command_line.rb.md (9):
  ### The completion popup's float close is written twice
  - Location: carat/use_cases/complete_command_line.rb `close` and carat/use_cases/close_cmdline_menu.rb `call`
  - Why: both close the popup's float and zero its id; a change to how the popup closes must be made in two places.
  - Fix: give CloseCmdlineMenu a keep-matches variant or move the float close into one private helper both reach, then let CompleteCommandLine call it on the cycle path.
  - Also: carat/use_cases/close_cmdline_menu.rb
  - Category: editor
  - Added: 2026-11-21

  ### A command-name popup is not under the typed word
  - Location: carat/use_cases/complete_command_line.rb `show`, carat/domain/float_window.rb `place` (MARGIN)
  - Why: an editor-anchored float keeps one cell of margin, so for a word at the start of the line the popup's text starts at column 3 instead of column 1, under the colon's neighbour, unlike Neovim's pum.
  - Fix: add a placement for the command line (an anchor or a margin flag on FloatSpec) that lets the box touch column 0, and align the text with the word's first cell.
  - Also: carat/domain/float_window.rb
  - Category: editor
  - Added: 2026-11-21

  ### Tab cycling in the command-line menu depends on the popup being open (sprint-25 review quality)
  - Location: `carat/use_cases/complete_command_line.rb:73`
  - Why: `CmdlineMenu#showing?` (popup open) stands in for "menu active"; when `show` returns early (screen_rows under 5, screen_cols under 8, or `open_float` refusing) float_id stays 0, so the next `<Tab>` completes afresh from the inserted match instead of cycling: a user-visible bug on a short or narrow screen, found by the sprint-25 review in cmdline-completion.
  - Fix: decide cycling on the menu's own state (a current match with a non-negative start, or an active flag), not on the popup; accepted when a test on a 4-row screen cycles through 3 matches with `<Tab>`.
  - Category: bug

  ### The completion popup's column is an arithmetic puzzle (sprint-25 review quality)
  - Location: `carat/use_cases/complete_command_line.rb:274`
  - Why: `col = 1 + text_width(...) - 1 - PAD`: the prompt colon and the border cancel, which the reader must work out.
  - Fix: write `text_width(...) - PAD` with a one-line comment naming the two terms; accepted when the popup frame rows are unchanged.
  - Category: quality

  ### duplication: collect_themes repeats the prefix-filter loop of collect_names (166-178) at carat/use_cases/complete_command_line.rb:182 (sprint-26 sweep quality, note 20)

  - Location: carat/use_cases/complete_command_line.rb:182
  - Why: duplication: collect_themes repeats the prefix-filter loop of collect_names (166-178) line for line over another list
  - Fix: one private collect_prefixed(names, typed) called with ExTable#full_names and Domain::Themes::NAMES
  - Category: editor
  - Added: 2026-11-22

  ### cleverness: col = 1 + text_width(...) - 1 - at carat/use_cases/complete_command_line.rb:305 (sprint-26 sweep quality, note 21)

  - Location: carat/use_cases/complete_command_line.rb:305
  - Why: cleverness: col = 1 + text_width(...) - 1 - PAD, the +1 and -1 cancel
  - Fix: col = Domain::DisplayWidth.text_width(state.cmdline[0, name_start].to_s, 0) - Domain::FloatWindow::PAD
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### the popup column is written 1 + width - at carat/use_cases/complete_command_line.rb:305 (sprint-30 sweep quality, note 27)
  - Location: carat/use_cases/complete_command_line.rb:305
  - Why: the popup column is written 1 + width - 1 - PAD, where the +1 and -1 cancel and hide which cell each stands for
  - Fix: compute width - PAD once with a comment naming the colon cell and the border

  ### collect_names and collect_themes are one loop at carat/use_cases/complete_command_line.rb:166 (sprint-28 sweep quality, note 27)

  - Location: carat/use_cases/complete_command_line.rb:166, :182
  - Why: the same prefix-filter loop twice.
  - Fix: one private collect_prefixed(names, typed).
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### collect_names and collect_themes (line 182) are the same prefix at carat/use_cases/complete_command_line.rb:166 (sprint-30 sweep quality, note 26)
  - Location: carat/use_cases/complete_command_line.rb:166
  - Why: collect_names and collect_themes (line 182) are the same prefix filter over a list of names
  - Fix: one private collect_prefixed(names, typed) called with ExTable#full_names and Themes::NAMES

  ### joined duplicates PluginApi::Paths.join (plugin_api.rb:368), which ListTree already uses at carat/use_cases/complete_command_line.rb:237 (sprint-30 sweep quality, note 25)

  - Location: carat/use_cases/complete_command_line.rb:237
  - Why: joined duplicates PluginApi::Paths.join (plugin_api.rb:368), which ListTree already uses
  - Fix: call PluginApi::Paths.join and delete joined
  - Category: editor
  - Added: 2026-11-23


  ### duplication: collect_names and collect_themes (line 182) are the same prefix-filter at carat/use_cases/complete_command_line.rb:166 (sprint-32 sweep quality, note 26)
  - Location: carat/use_cases/complete_command_line.rb:166
  - Why: duplication: collect_names and collect_themes (line 182) are the same prefix-filter loop over different name lists
  - Fix: one private collect_prefixed(names, typed) called with ExTable#full_names and Themes::NAMES
  - Category: quality

## Task 6: The walker's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/walker.rb.md (9 entries); docs/queue-backlog.md Pool item 10, `domain-names-tidy` (its sweep 59, whose entry is in this file; the line narrowed)
- Heading: ## Walker depends on Motions through require order; ## Domain motion and text-object structure; ### Small core code nits from the sweep; ### Walker and Motions require each other through code_class; ### Motion code keeps a require cycle, a dead store, and a cls name (sprint-14 sweep quality); ### Motions.code_class hides a require cycle, bare class numbers, and cls names (sprint-16 sweep quality); ### Walker#char_class calls Motions.code_class without requiring motions.rb, while motions.rb requires at carat/domain/walker.rb:62 (sprint-30 sweep quality, note 48); ### the class comment says it is used only while at carat/domain/walker.rb:12 (sprint-30 sweep quality, note 52); ### Walker calls Motions.code_class, but motions.rb requires walker.rb and walker.rb does at carat/domain/walker.rb:63 (sprint-32 sweep quality, note 59)
- Where: carat/domain/walker.rb:1 to :77 (77 lines at planning, 2e10ebe), :5 (Carat), :6 (Domain), :15 (Walker), :56 (char_class); the entries cite :12 to :63 as of their writing; carat/domain/motions.rb (code_class and its require of walker.rb, sweep two's task 4, docs/sprints/sprint.20261204T215000Z.md); carat/domain/text_objects.rb (sweep two's task 10); test/editor_motions.rb, test/editor_text_objects.rb
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the require cycle between Walker and Motions (five headings, some perhaps fixed by sweep two's tasks 4 and 10 and then closed citing their rows) broken once, with a test/lint.rb row that fails before its fix (a file calling a module it does not require); the class comment matched to its callers; the dead store and the motion-structure entry re-pointed and fixed or closed as covered; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/walker.rb.md (9):
  ## Walker depends on Motions through require order

  - Where: `carat/domain/walker.rb` line 63 calls `Motions.code_class` without requiring `motions.rb`, which requires `walker.rb`, at b0dd342. Periodic quality. Queued in the backlog item batch beside the ProcessRunner entry.
  - Why it matters: a hidden require cycle that works only by load order.
  - Fix outline: move the class lookup into `Walker` or `Utf8` and call it there from `Motions`, `TextObjects`, and `FindMatch`.
  - Category: editor
  - Added: 2026-11-07

  ## Domain motion and text-object structure

  - Where: `carat/domain/walker.rb` line 63 calls `Motions.code_class` while `motions.rb` requires `walker.rb` (a cycle held by load order), and line 11's comment omits the bracket objects; `carat/domain/text_objects.rb` line 252 builds a Walker with no require, line 86 and `carat/domain/runs.rb` name a local `cls`; `carat/domain/motions.rb` line 197 and 228 repeat an edge refusal and row clamp, line 579 a dead store; `carat/use_cases/delete_lines.rb` line 28 copies `Operate#delete`'s linewise placement (`operate.rb` line 142, also `global_command.rb` line 150); `carat/domain/operators.rb` lines 172 and 251 copy the effective shift width rule. Periodic quality at 8d8832f, queued in item 37. Raised again at ce6abdb (`walker.rb:63` and `text_objects.rb:252`, the require cycle; periodic quality), queue item `editing-counts`: move `code_class` into a module the four files require.
  - Why it matters: the cycle breaks under a changed require order, and each copied rule drifts.
  - Fix outline: move the character classes into one module both require; rename `cls` to `char_class`; one row-clamp helper; an `Options#shift_width` beside `tab_width`.
  - Also: carat/domain/text_objects.rb, carat/domain/runs.rb, carat/domain/motions.rb, carat/use_cases/delete_lines.rb, carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-10

  ### Small core code nits from the sweep

  - Location: carat/domain/walker.rb:63 (calls Motions.code_class without requiring motions.rb, a cycle hidden by load order), carat/domain/runs.rb:18 and text_objects.rb:86 (`cls`), carat/use_cases/handle_key.rb:384 and search/find_match.rb:68 (bare key codes 40, 44, 47, 63), carat/adapters/input_controller.rb:128 (both branches call handle), carat/use_cases/completion/show_completion.rb:96 (`[0]` then clear), carat/domain/range.rb:4 (stale comment), carat/domain/buffer.rb:472 (blanks public) (sprint-8 sweep, quality); queued in `editing-dedup-b`.
  - Why: a hidden require cycle, a named abbreviation, magic numbers, duplication, an idiom against the codebase, a false comment, and needless public surface.
  - Fix: a small CharClass module the three callers require; `char_class`; named Domain::Key constants; one handle call; `Array.new(0, 0)`; drop the sentence; move blanks below private.
  - Also: carat/domain/runs.rb, carat/use_cases/handle_key.rb, carat/adapters/input_controller.rb, carat/use_cases/completion/show_completion.rb, carat/domain/range.rb, carat/domain/buffer.rb
  - Category: editor
  - Added: 2026-11-16

  ### Walker and Motions require each other through code_class

  - Location: carat/domain/walker.rb:63, carat/use_cases/find_match.rb:134 (sweep, quality).
  - Why: Walker calls Motions.code_class while motions.rb requires walker.rb, a hidden circular dependency; find_match.rb copies blank?.
  - Fix outline: move code_class and blank? into a small character-class module both require.
  - Category: editor
  - Added: 2026-11-17

  ### Motion code keeps a require cycle, a dead store, and a cls name (sprint-14 sweep quality)

  - Location: carat/domain/walker.rb:63 and carat/domain/text_objects.rb:252 (Motions.code_class used without its require, a cycle with motions.rb); carat/domain/motions.rb:599 (row = top overwritten in every branch); carat/domain/text_objects.rb:86 and carat/domain/runs.rb:90 (cls).
  - Why: load-order reliance, dead code, and the abbreviation CLAUDE.md's naming rule cites as wrong.
  - Fix outline: a small domain module for code_class and blank? both require; drop the store; rename to char_class. Queued in `motions-search-tidy`.
  - Also: carat/domain/text_objects.rb, carat/domain/motions.rb, carat/domain/runs.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-17

  ### Motions.code_class hides a require cycle, bare class numbers, and cls names (sprint-16 sweep quality)

  - Location: carat/domain/walker.rb:63, carat/domain/text_objects.rb:86, carat/domain/runs.rb:18, carat/use_cases/search/find_match.rb:136 and :141.
  - Why: Walker and TextObjects call Motions.code_class without requiring motions, which requires walker; find_match compares the class to a bare 2 and repeats class 0's blank test; locals and a parameter are named cls, which CLAUDE.md names as the bad example.
  - Fix outline: move code_class into a small CharClass module that motions, text_objects, walker, and find_match require, with BLANK, PUNCTUATION, and KEYWORD constants; rename cls to char_class.
  - Also: carat/domain/text_objects.rb, carat/domain/runs.rb, carat/use_cases/search/find_match.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-18

  ### Walker#char_class calls Motions.code_class without requiring motions.rb, while motions.rb requires at carat/domain/walker.rb:62 (sprint-30 sweep quality, note 48)

  - Location: carat/domain/walker.rb:62
  - Why: hidden dependency cycle: Walker#char_class calls Motions.code_class without requiring motions.rb, while motions.rb requires walker.rb, and TextObjects and FindMatch reach into Motions for the same rule
  - Fix: move code_class and blank? into one small domain module that walker.rb, motions.rb, text_objects.rb, and find_match.rb require
  - Category: editor
  - Added: 2026-11-23

  ### the class comment says it is used only while at carat/domain/walker.rb:12 (sprint-30 sweep quality, note 52)

  - Location: carat/domain/walker.rb:12
  - Why: doc drift: the class comment says it is used only while a word motion runs, but TextObjects.find_opener and find_closer walk with it too
  - Fix: say it serves the word motions and the bracket text objects
  - Category: editor
  - Added: 2026-11-23

  ### Walker calls Motions.code_class, but motions.rb requires walker.rb and walker.rb does at carat/domain/walker.rb:63 (sprint-32 sweep quality, note 59)
  - Location: carat/domain/walker.rb:63
  - Why: Walker calls Motions.code_class, but motions.rb requires walker.rb and walker.rb does not require motions, so the two files depend on each other and it works only by load order; text_objects.rb:255 also uses Walker without requiring walker.rb
  - Fix: move code_class (and blank?) into a small domain module that walker, motions, text_objects, find_match, and command_line_text require
  - Category: quality

## Task 7: The feature queue's backlog is triaged and its live entries fixed

- Source: docs/backlog/docs/queue-feature.md.md (8 entries)
- Heading: ### Queue entries keep stale line references after their change edits the named code; ### The Sprint 17 feature decision still places tab-close-d at place 1; ## Findings of tab-close-d after its package step; ### The feature lane queue names the retired docs/backlog.md; ### The lane queues exceed QUEUE_BUDGET on main; ### The lane queues exceeded their shared budget on main after #277; ### The feature queue still points at docs/backlog.md after the per-file move; ### A delivery's package step rewrote the feature queue to an older plan (tab-name-parent planner)
- Where: docs/queue-feature.md:1 to :35 (35 lines at planning, 2e10ebe), :5 (Sprint 33), :9 (Pool), :25 (Decisions); the entries cite :3 to :30 as of their writing; most entries are about the retired docs/backlog.md, the shared queue budget later split into the lanes, and v1 package steps; tools/docs_lint.sh (QUEUE_BUDGET_FEATURE, 6,976 bytes, which the feature queue nears); docs/queue-feature.md is also edited by every plan, this one among them
- Accepted when: each of the 8 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, every entry about the retired docs/backlog.md, the shared budget, or a v1 package step closed as gone, naming the change that removed it; a docs-lint row in tools/tools_test.sh (make check-stage S=tools-test) that fails before its fix where a rule can read the entry (stale line references in a queue item, a decision placing a delivered item), else the queue text quoted before and after in the design; make docs-lint passes; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/docs/queue-feature.md.md (8):
  ### Queue entries keep stale line references after their change edits the named code

  - Location: docs/queue-feature.md:7 (the `ruby-structure-remove` entry), test/lint.rb (the named-path check)
  - Why: the delivery had to unquote the two paths it removes so lint's path check passes, leaving the entry's line references (plugin.rb:86 and :111, tokenizer.rb:820, test/plugins_ruby.rb:145) pointing at code that no longer exists, and a delivery editing its own planner-written queue entry bypasses plan-apply.
  - Fix: leave queue entries to plan-apply and have the lint path check skip docs/queue-*.md entries whose change is the branch's own, or drop the stale line numbers from queue entries.
  - Also: test/lint.rb, test/plugins_ruby.rb
  - Category: pipeline
  - Added: 2026-11-17

  ### The Sprint 17 feature decision still places tab-close-d at place 1
  - Location: `docs/queue-feature.md:30`.
  - Why: the merge resolution of tab-close-d removed it from the Sprint 17 list, but the decision still places tab-close-d and vim-folds-b at places 1 and 2 and vim-line-commands-c third, while the list holds vim-folds-b at 1 and vim-line-commands-c at 2 (tab-close-d late finding at 5982df4f5353, quality advisory).
  - Fix: say tab-close-d merged from place 1, vim-folds-b and vim-line-commands-c now at places 1 and 2.
  - Category: pipeline
  - Added: 2026-11-18

  ## Findings of tab-close-d after its package step

  - quality advisory docs/queue-feature.md:30 docs currency: the merge resolution removed tab-close-d from the Sprint 17 list, but the decision still places tab-close-d and vim-folds-b at places 1 and 2 and vim-line-commands-c third, while the list now has vim-folds-b at 1 and vim-line-commands-c at 2; fix: say tab-close-d merged from place 1, vim-folds-b and vim-line-commands-c now at places 1 and 2
  - quality advisory the removed findings file of tab-close-d one clear way: the three new entries drop the backticks around paths and the trailing periods the file's earlier entries (lines 1 to 10) use; fix: backtick the locations and end each Location, Why, and Fix line with a period as above
  - Category: pipeline
  - Added: 2026-11-18

  ### The feature lane queue names the retired docs/backlog.md

  - Location: `docs/queue-feature.md:3` ("folded findings are in `docs/backlog.md`"); `RETIRED_QUEUE` in `tools/docs_lint.sh`.
  - Why: a backlog-lane change may not edit the feature lane's files, so the line stays and docs-lint allows the retired path in a lane queue; the allowance should not outlive the line.
  - Fix: the next feature-lane plan writes `docs/backlog/`; then remove `RETIRED_QUEUE` and its grep from `check_paths`, with its two `docs_lint:` lane-queue cases.
  - Also: tools/docs_lint.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The lane queues exceed QUEUE_BUDGET on main

  - Location: `docs/queue-feature.md` (6,884 bytes) and `docs/queue-backlog.md` (11,413 bytes) at 7f96588, against `QUEUE_BUDGET=17969` in `tools/docs_lint.sh`.
  - Why: `make docs-lint` fails its queue check on main itself (18,297 bytes), before and after this change, so every branch's docs-lint stage is red until a plan shortens the queues.
  - Fix: the next plan folds or shortens queue text (decisions of merged items first) to fit 17,969 bytes, never dropping a finding.
  - Also: docs/queue-backlog.md, tools/docs_lint.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The lane queues exceeded their shared budget on main after #277
  - Location: `docs/queue-feature.md`, `docs/queue-backlog.md`, budget `tools/docs_lint.sh:62` (QUEUE_BUDGET 17969)
  - Why: at 7f96588 the two queues were 18,297 bytes together, so docs-lint fails on main and on every lane branch until one lane trims its queue; backlog-per-file trimmed only backlog-lane text (the merged backlog-records-rule's exception and three of its decisions), leaving the feature queue untouched as its brief requires.
  - Fix: have plan-apply or the merger's gate refuse a queue rewrite that leaves both lane queues over the shared budget, so a lane's merge cannot push the other lane over it.
  - Also: docs/queue-backlog.md, tools/docs_lint.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The feature queue still points at docs/backlog.md after the per-file move
  - Location: `docs/queue-feature.md:3` ("folded findings are in `docs/backlog.md`").
  - Why: `backlog-per-file` removes `docs/backlog.md` for `docs/backlog/<path>.md` files, and the feature lane's file is outside the backlog lane, so its pointer names a path that no longer exists.
  - Fix: the next feature-lane plan or the sprint records change rewrites the line to name `docs/backlog/`.
  - Category: pipeline
  - Added: 2026-11-21

  ### A delivery's package step rewrote the feature queue to an older plan (tab-name-parent planner)

  - Location: `docs/queue-feature.md` at 69e59b6 (#330, explorer-rows), against 092d282; `build/plan/tab-focus-mark/queue-feature.md`.
  - Why: explorer-rows ran with no plan directory of its own, and its squash commit set the feature queue to the tab-focus-mark plan less its own line: `## Sprint 32` became `## Sprint 31`, the full `ui-groups-c` item and Pool 1 to 3 (`sidebar-head-tidy`, `tab-float-mark`, `explorer-look`) and the sprint-32 decisions were lost; only a later planner's diff against history caught it.
  - Fix: the backlog lane's `plan-apply-stale` (Pool 17): plan-apply refuses a lane queue from a plan directory not the change's own, or one whose base blob differs from the lane's HEAD; a tools-test case with a stale plan fails before.
  - Category: pipeline
  - Added: 2026-11-24

## Task 8: The plugin host's backlog is triaged, its run_program trust entry first, and its live entries fixed

- Source: docs/backlog/carat/use_cases/plugins/plugin_host.rb.md (8 entries); docs/queue-backlog.md Pool item 7, `plugin-host-tidy-b` (its sweep 35 and 36, whose entries are in this file; the line narrowed)
- Heading: ### PluginHost builds what EditorAssembly should share; ### PluginHost decides run_program trust once at activation; ### PluginHost builds its own ResolveInside; ### carat/use_cases/plugins/plugin_host.rb:84: PluginHost builds its own ResolveInside, MakePath, RenamePath, DeletePath, and (sprint-22 sweep quality); ### PluginHost builds its own file use cases (sprint-24 sweep quality); ### follow_prompt takes the state the host holds (sprint-24 sweep quality); ### builds its own ResolveInside (and wires MakePath, RenamePath, DeletePath, ListTree) at carat/use_cases/plugins/plugin_host.rb:84 (sprint-32 sweep quality, note 35); ### entry, count, errors, enabled?, reason, and describe only delegate to at carat/use_cases/plugins/plugin_host.rb:154 (sprint-32 sweep quality, note 36)
- Where: carat/use_cases/plugins/plugin_host.rb:1 to :283 (283 lines at planning, 2e10ebe), :43 (Carat), :44 (UseCases), :59 (PluginHost), :163 (entry), :168 (count), :173 (errors), :178 (enabled?), :183 (reason), :188 (describe), :240 (follow_prompt); the entries cite :73 to :233 as of their writing; carat/adapters/editor_assembly.rb (which should build what the host shares; its backlog file is held for Glass warm round 2, the file itself shared under the overlap rule); the tools sprint also names plugin_host.rb; test/use_cases_plugins.rb, test/use_cases_plugin_hardening.rb
- Accepted when: each of the 8 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the security entry first (run_program trust decided at each call, not once at activation: a test/use_cases_plugin_hardening.rb row, make test-one T=test/use_cases_plugin_hardening.rb, where a root that loses trust after activation refuses run_program, failing before its fix); ResolveInside and the file use cases built once by the assembly and handed to the host (five headings) fixed once, the others closed as duplicates; the delegating readers and follow_prompt's state parameter removed or given a reason in the design; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/plugins/plugin_host.rb.md (8):
  ### PluginHost builds what EditorAssembly should share

  - Location: carat/use_cases/plugins/plugin_host.rb:73 and :78, carat/adapters/editor_assembly.rb:431 (sprint-8 sweep, quality, found twice); queued in `plugin-host-tidy`.
  - Why: PluginHost builds its own ResolveInside, MakePath, RenamePath, DeletePath, ListTree, registry, router, events, and families, so test/adapters_assembly.rb cannot check they share one instance.
  - Fix: build them in the assembly, pass them in, and extend the one-instance check.
  - Also: carat/adapters/editor_assembly.rb, test/adapters_assembly.rb
  - Category: plugins
  - Added: 2026-11-16

  ### PluginHost decides run_program trust once at activation

  - Location: carat/use_cases/plugins/plugin_host.rb:110. Sprint-11 review, security Low (3).
  - Why: the trust flag comes from TrustedRoots.cover? in activate_all and never again; no attack today since the editor has no chdir, but a later :cd or configuration reload changing the working directory or the roots would keep the old decision and could run git in an untrusted directory.
  - Fix outline: decide trust at each run_program call, or again wherever the working directory or the roots change, with a test changing the roots after activation.
  - Category: security
  - Added: 2026-11-17

  ### PluginHost builds its own ResolveInside

  - Location: carat/use_cases/plugins/plugin_host.rb:80, carat/adapters/editor_assembly.rb:433 (sweep, quality).
  - Why: two instances against the one-shared-instance rule.
  - Fix outline: pass the assembly's resolve_inside as a keyword and assert it in test/adapters_assembly.rb.
  - Also: carat/adapters/editor_assembly.rb, test/adapters_assembly.rb
  - Category: plugins
  - Added: 2026-11-17

  ### carat/use_cases/plugins/plugin_host.rb:84: PluginHost builds its own ResolveInside, MakePath, RenamePath, DeletePath, and (sprint-22 sweep quality)

  - Location: `carat/use_cases/plugins/plugin_host.rb:84`
  - Why: PluginHost builds its own ResolveInside, MakePath, RenamePath, DeletePath, and ListTree while EditorAssembly builds a second ResolveInside (carat/adapters/editor_assembly.rb:469): two instances of one use case, and core wiring outside EditorAssembly, against CLAUDE.md (built once in EditorAssembly, the only place that wires the core)
  - Fix: build them in EditorAssembly and pass them in, as probe_path already is
  - Also: carat/adapters/editor_assembly.rb, CLAUDE.md
  - Category: plugins
  - Added: 2026-11-20

  ### PluginHost builds its own file use cases (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/plugin_host.rb:84`, `carat/adapters/editor_assembly.rb:469`
  - Why: a second ResolveInside, MakePath, RenamePath, DeletePath, and ListTree, against the one-instance rule the assembly test checks.
  - Fix: build them in the assembly and pass them as keywords.
  - Also: carat/adapters/editor_assembly.rb
  - Category: plugins
  - Added: 2026-11-21

  ### follow_prompt takes the state the host holds (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/plugin_host.rb:233`, `carat/use_cases/handle_key.rb:175`
  - Why: it re-checks prompt_live the caller checked, and the map's PluginHost list omits six methods.
  - Fix: drop the parameter and one check, and list the methods.
  - Also: carat/use_cases/handle_key.rb
  - Category: plugins
  - Added: 2026-11-21

  ### builds its own ResolveInside (and wires MakePath, RenamePath, DeletePath, ListTree) at carat/use_cases/plugins/plugin_host.rb:84 (sprint-32 sweep quality, note 35)
  - Location: carat/use_cases/plugins/plugin_host.rb:84
  - Why: builds its own ResolveInside (and wires MakePath, RenamePath, DeletePath, ListTree) while EditorAssembly builds another ResolveInside at carat/adapters/editor_assembly.rb:484, against everything shared built once in EditorAssembly
  - Fix: build it once in the assembly and pass it to PluginHost
  - Category: quality

  ### entry, count, errors, enabled?, reason, and describe only delegate to at carat/use_cases/plugins/plugin_host.rb:154 (sprint-32 sweep quality, note 36)
  - Location: carat/use_cases/plugins/plugin_host.rb:154
  - Why: entry, count, errors, enabled?, reason, and describe only delegate to the registry the host also exposes as a reader, two ways to reach it
  - Fix: keep one (callers use host.registry, or drop the reader)
  - Category: quality

## Task 9: The dispatcher's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/dispatcher.rb.md (8 entries); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 12, whose entry is in this file; the line narrowed)
- Heading: ### The tab width fallback is copied in ten places; ### Six sites recompute Options#tab_width; ### Six sites re-implement tab_width and two clamp_col (sprint-14 sweep quality); ### The tabstop fallback is copied beside Options#tab_width (sprint-16 sweep quality); ### The tab width and shift width fallbacks are hand-written at ten sites (sprint-18 sweep quality); ### Six use cases restate Options#tab_width (sprint-24 sweep quality); ### The tab width fallback is written inline in nine places at carat/use_cases/dispatcher.rb:114 (sprint-28 sweep quality, notes 2, 23); ### an action no handler takes reports Not implemented as a at carat/use_cases/dispatcher.rb:62 (sprint-32 sweep quality, note 12)
- Where: carat/use_cases/dispatcher.rb:1 to :148 (148 lines at planning, 2e10ebe), :13 (Carat), :14 (UseCases), :28 (Dispatcher), :59 (call); the entries cite :62 to :114 as of their writing; carat/domain/options.rb (Options#tab_width, which the copies restate); the copy sites the entries list, carat/use_cases/leave_insert.rb, carat/use_cases/repeat_last.rb, carat/domain/operators.rb (sweep four's task 5, docs/sprints/sprint.20261204T215002Z.md); the security sprint (merged, #360) named dispatcher.rb; test/use_cases_ex.rb, test/editor_normal.rb
- Accepted when: each of the 8 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the tab width fallback (seven headings, nine or ten sites) replaced by Options#tab_width at every site once, with a test/lint.rb row refusing the inline tabstop fallback that fails before its fix, the others closed as duplicates; an action no handler takes reported as a failure, not as a successful Not implemented, with a row that fails before its fix; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/dispatcher.rb.md (8):
  ### The tab width fallback is copied in ten places

  - Location: carat/use_cases/dispatcher.rb:112, arrange_view.rb:43, repeat_last.rb:104, insert_tab.rb:25, leave_insert.rb:69, adapters/frame_presenter.rb:216, domain/operators.rb:172, :251, :272, display_width.rb:57 (sprint-8 sweep, quality); queued in `editing-dedup-a`.
  - Why: `tabstop > 0 ? tabstop : 8` repeats Options#tab_width (carat/domain/options.rb:131), on the per-key path too, and Options already keeps tabstop at 1 or more.
  - Fix: call options.tab_width, passing the width into the domain helpers.
  - Also: carat/domain/options.rb
  - Category: editor
  - Added: 2026-11-16

  ### Six sites recompute Options#tab_width

  - Location: carat/use_cases/dispatcher.rb:112, leave_insert.rb:69, repeat_last.rb:104, arrange_view.rb:43, insert_tab.rb:25, carat/adapters/frame_presenter.rb:216 (sweep, quality, three notes).
  - Why: each spells tabstop > 0 ? tabstop : 8, a copy of Options#tab_width (carat/domain/options.rb:131).
  - Fix outline: call options.tab_width at each site.
  - Also: carat/adapters/frame_presenter.rb, carat/domain/options.rb
  - Category: editor
  - Added: 2026-11-17

  ### Six sites re-implement tab_width and two clamp_col (sprint-14 sweep quality)

  - Location: carat/use_cases/dispatcher.rb:112, repeat_last.rb:104, arrange_view.rb:43, insert_tab.rb:25, leave_insert.rb:69, carat/adapters/frame_presenter.rb:216; clamp at carat/use_cases/operate.rb:204 and repeat_last.rb:116.
  - Why: each restates Options#tab_width or EditorState#clamp_col, so a change to either rule misses copies.
  - Fix outline: call options.tab_width and state.clamp_col and delete the copies. Queued in `editing-dedup-a`.
  - Also: carat/adapters/frame_presenter.rb, carat/use_cases/operate.rb
  - Category: editor
  - Added: 2026-11-17

  ### The tabstop fallback is copied beside Options#tab_width (sprint-16 sweep quality)

  - Location: carat/use_cases/dispatcher.rb:112, repeat_last.rb:104, arrange_view.rb:47, insert_tab.rb:25, leave_insert.rb:69, carat/domain/operators.rb:172, :251, :272, carat/domain/display_width.rb:57; Options#tab_width at options.rb:131.
  - Why: "tabstop > 0 ? tabstop : 8" is spelled in 9 places while the visual use cases already call tab_width, so the fallback can drift.
  - Fix outline: call options.tab_width, or pass it in, at each site.
  - Also: carat/domain/operators.rb, carat/domain/display_width.rb
  - Category: editor
  - Added: 2026-11-18

  ### The tab width and shift width fallbacks are hand-written at ten sites (sprint-18 sweep quality)
  - Location: `carat/use_cases/dispatcher.rb:114`, `repeat_last.rb:104`, `leave_insert.rb:71`, `arrange_view.rb:47`, `insert_tab.rb:25`, `carat/adapters/frame_presenter.rb:218`, `carat/domain/operators.rb:172`, `:251`, `:272`, `carat/domain/display_width.rb:57`.
  - Why it matters: `tabstop > 0 ? tabstop : 8` repeats `Options#tab_width` (`options.rb:135`), dead since tabstop is validated from 1.
  - Fix outline: call `options.tab_width`, and pass one resolved shift width (an `Options#shift_width`) to Operators.
  - Also: carat/adapters/frame_presenter.rb, carat/domain/operators.rb, carat/domain/display_width.rb
  - Category: editor
  - Added: 2026-11-18

  ### Six use cases restate Options#tab_width (sprint-24 sweep quality)

  - Location: `carat/use_cases/dispatcher.rb:114`, `repeat_last.rb:105`, `arrange_view.rb:50`, `insert_tab.rb:25`, `leave_insert.rb:71`, `carat/adapters/frame_presenter.rb:241`
  - Why: `tabstop > 0 ? tabstop : 8` repeats the rule `Options#tab_width` (`carat/domain/options.rb:157`) names.
  - Fix: call `state.options.tab_width` in each.
  - Also: carat/adapters/frame_presenter.rb, carat/domain/options.rb
  - Category: editor
  - Added: 2026-11-21

  ### The tab width fallback is written inline in nine places at carat/use_cases/dispatcher.rb:114 (sprint-28 sweep quality, notes 2, 23)

  - Location: carat/use_cases/dispatcher.rb:114, repeat_last.rb:105, arrange_view.rb:50, insert_tab.rb:25, leave_insert.rb:71, display_width.rb:57, carat/domain/operators.rb:172, :320, :341
  - Why: `tabstop > 0 ? tabstop : 8` restates Options#tab_width, the one rule.
  - Fix: call state.options.tab_width, passing the width where only the tabstop is passed.
  - Also: carat/domain/operators.rb
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### the tab-width rule tabstop > 0 ? tabstop  at carat/use_cases/dispatcher.rb:114 (sprint-26 sweep quality, note 4)
  - Location: carat/use_cases/dispatcher.rb:114
  - Why: the tab-width rule tabstop > 0 ? tabstop : 8 is repeated instead of Options#tab_width, also in repeat_last.rb:105, leave_insert.rb:71, insert_tab.rb:25, arrange_view.rb:50, and frame_presenter.rb:243 (operators.rb:172, :320, :341 and display_width.rb:57 repeat it over plain integers)
  - Fix: call state.options.tab_width wherever an Options is at hand, and one helper for the integer form
  - Merged: ### carat/use_cases/dispatcher.rb:114: duplication: re-derives the tab width as tabstop > 0 (sprint-22 sweep quality)
  - Location: `carat/use_cases/dispatcher.rb:114`
  - Why: duplication: re-derives the tab width as tabstop > 0 ? tabstop : 8, which Options#tab_width already answers; the same expression repeats in repeat_last.rb:105, arrange_view.rb:50, insert_tab.rb:25, leave_insert.rb:71, operators.rb:172/320/341, display_width.rb:57, frame_presenter.rb:236
  - Fix: call state.options.tab_width (and a shift_width reader for the operators) at every site
  - Also reported: sprint-22 sweep note 26 (leave_insert.rb:71, repeat_last.rb:105, operators.rb:340)
  - Merged: ### Duplicates Options#tab_width (sprint-20 sweep quality, dispatcher.rb:114)
  - Location: `carat/use_cases/dispatcher.rb:114`
  - Why: duplicates Options#tab_width (tabstop > 0 ? tabstop : 8), as do arrange_view.rb:50, insert_tab.rb:25, leave_insert.rb:71, repeat_last.rb:105, and adapters/frame_presenter.rb:236, and Options.width_problem already keeps tabstop at 1 or more, so the fallback is dead
  - Fix: call state.options.tab_width at each site
  - Merged: ### Tabstop > 0 ? tabstop (sprint-20 sweep quality, dispatcher.rb:114)
  - Location: `carat/use_cases/dispatcher.rb:114`
  - Why: tabstop > 0 ? tabstop : 8 repeats Options#tab_width (carat/domain/options.rb:135), as do repeat_last.rb:105, arrange_view.rb:50, insert_tab.rb:25, leave_insert.rb:71, operators.rb:172/251/272, and display_width.rb:57
  - Fix: call state.options.tab_width (or pass it) at each site
  - Also: carat/domain/options.rb
  - Merged: ### the tabstop > 0 guard is dead: Options refuses at carat/use_cases/dispatcher.rb:114 (sprint-30 sweep quality, note 12)
  - Location: carat/use_cases/dispatcher.rb:114
  - Why: the tabstop > 0 guard is dead: Options refuses a tabstop below 1 from a line and from :set
  - Fix: pass state.options.tabstop


  ### an action no handler takes reports Not implemented as a at carat/use_cases/dispatcher.rb:62 (sprint-32 sweep quality, note 12)
  - Location: carat/use_cases/dispatcher.rb:62
  - Why: an action no handler takes reports Not implemented as a success, so it is drawn and kept as a plain message, not an error
  - Fix: Outcome.failure, or say in the class comment why it is not an error
  - Category: quality

## Task 10: The CI workflow's backlog is triaged, its token and pin entries first, and its live entries fixed

- Source: docs/backlog/_github/workflows/ci.yml.md (8 entries); docs/queue-backlog.md Pool item 9, `ci-trust-lows` (its ci.yml:36 part, sweep Low 2, whose entry is in this file; the line narrowed to Low 1, scan.yml)
- Heading: ## CI actions are pinned by tag; ## The CI checkout keeps the job token for every later step; ## delivery-speed quality advisory at .github/workflows/ci.yml:26; ### CI checkout keeps GITHUB_TOKEN while pull request targets run; ### Checkout keeps the default persist-credentials, leaving the read-only (sprint-20 sweep security Low (3), ci.yml:36); ### ci, main, and scan workflows pin their actions by tag; ### The CI checkout keeps the job token in .git/config at .github/workflows/ci.yml:36 (sprint-28 sweep security Low (4), note 19); ### the checkout keeps the default persist-credentials, so the job token at .github/workflows/ci.yml:36 (sprint-32 sweep security Low (4), note 2)
- Where: .github/workflows/ci.yml:1 to :193 (193 lines at planning, 2e10ebe), :8 (job pull_request), :22 (job spin), :36 (uses: actions/checkout@v4), :71 (uses: actions/cache@v4), :98 (uses: actions/cache@v4), :184 (uses: actions/cache/restore@v4); the entries cite :26 to :36 as of their writing; .github/workflows/main.yml and .github/workflows/scan.yml (the same pins; their backlog files stay); tools/tools_test.sh (the two workflows' cases, near :184); the tools sprint also names ci.yml
- Accepted when: each of the 8 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the security entries first (the checkout given persist-credentials: false, six headings fixed once; the actions pinned by full commit with the tag in a comment, two headings fixed once), each with a tools/tools_test.sh case on .github/workflows/ci.yml (make check-stage S=tools-test) that fails before its fix; the delivery-speed advisory re-pointed and fixed; the other headings closed as duplicates; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/_github/workflows/ci.yml.md (8):
  ## CI actions are pinned by tag

  - Where: `.github/workflows/ci.yml` (line 36 `actions/checkout@v4`, and the same at lines 65, 91, 175, and 192, with `actions/cache@v4` and its `restore` and `save` forms). Low finding of the periodic security review at 66fd52b; at eb63fb4 the periodic security review found line 24 too, Low (3). Raised again at bff9a02 (#96): periodic security Low (6) at `.github/workflows/ci.yml:36`; queue item `ci-hardening`.
  - Why it matters: a tag can be moved to other code, so a compromised action release would run in CI with the repository's token.
  - Fix outline: pin each action to a full commit hash with the tag in a comment, and say in `CLAUDE.md` or the Makefile note how the pins are bumped.
  - Also: CLAUDE.md, Makefile
  - Category: security
  - Added: 2026-11-03

  ## The CI checkout keeps the job token for every later step

  - Where: `.github/workflows/ci.yml` line 36, `actions/checkout`. Periodic security Low (4) at 8d8832f, queued in `ci-hardening`.
  - Why it matters: every later step runs the pull request's own Makefile and scripts with the read-only token in `.git/config`.
  - Fix outline: set `persist-credentials: false`, since `tools/ci_scope.sh` uses the token through `gh`.
  - Also: Makefile, tools/ci_scope.sh
  - Category: security
  - Added: 2026-11-10

  ## delivery-speed quality advisory at .github/workflows/ci.yml:26

  - Where: `.github/workflows/ci.yml:26`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: the comment says every other stage runs only here, but docs-lint, dev-build, test-build, test-run, bench-budget, and metrics run in the checker too, and the line was left unwrapped.
  - Fix outline: say CI runs every stage but diagnose and gates, rewrapped.
  - Category: pipeline
  - Added: 2026-11-11

  ### CI checkout keeps GITHUB_TOKEN while pull request targets run

  - Location: .github/workflows/ci.yml:36 (sweep, security Low (6)).
  - Why: the checkout keeps GITHUB_TOKEN in .git/config while the pull request's own make targets run.
  - Fix outline: persist-credentials: false on the checkout; the scope step already reads through GH_TOKEN.
  - Category: security
  - Added: 2026-11-17

  ### Checkout keeps the default persist-credentials, leaving the read-only (sprint-20 sweep security Low (3), ci.yml:36)

  - Location: `.github/workflows/ci.yml:36`
  - Why: checkout keeps the default persist-credentials, leaving the read-only GITHUB_TOKEN in .git/config while later steps run the pull request's code (main.yml:34 likewise)
  - Fix: set persist-credentials: false, the scope step already gets GH_TOKEN through env
  - Category: security
  - Added: 2026-11-19

  ### ci, main, and scan workflows pin their actions by tag
  - Location: `.github/workflows/ci.yml` (`actions/checkout@v4`, `actions/cache@v4`), `.github/workflows/main.yml` (the same), `.github/workflows/scan.yml` (`actions/checkout@v4`)
  - Why: review-trust-lows-b pinned only open-pr, the job holding PR_TOKEN; a moved tag still runs in the other jobs, which hold the cache and the scan's verdict, though no token beyond GITHUB_TOKEN.
  - Fix: pin each by the commit its tag names (`git ls-remote` of the action's repository), the tag in a comment, and extend the open-pr pin test of `tools/tools_test.sh` to every workflow.
  - Also: .github/workflows/main.yml, .github/workflows/scan.yml, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The CI checkout keeps the job token in .git/config at .github/workflows/ci.yml:36 (sprint-28 sweep security Low (4), note 19)

  - Location: .github/workflows/ci.yml:36
  - Why: the default persist-credentials stores the token (contents, pull-requests, checks read) where the pull request's Makefile and code run.
  - Fix: persist-credentials false; the scope step already passes GH_TOKEN through env.
  - Also: Makefile
  - Category: security
  - Added: 2026-11-22
  - Merged: ### actions/checkout keeps the job token in .git/config (persist-credentials default) at .github/workflows/ci.yml:36 (sprint-26 sweep security Low (3), note 19)
  - Location: .github/workflows/ci.yml:36
  - Why: actions/checkout keeps the job token in .git/config (persist-credentials default) while make runs the pull request's code; the token is read-only, but nothing needs it after checkout
  - Fix: set persist-credentials: false on the checkout step

  ### the checkout keeps the default persist-credentials, so the job token at .github/workflows/ci.yml:36 (sprint-32 sweep security Low (4), note 2)
  - Location: .github/workflows/ci.yml:36
  - Why: the checkout keeps the default persist-credentials, so the job token sits in .git/config while pull request code runs through make; it is read-only (contents: read) but needlessly exposed
  - Fix: set persist-credentials: false on the ci.yml and main.yml checkouts and pass GH_TOKEN only to the scope step that needs it
  - Category: security
